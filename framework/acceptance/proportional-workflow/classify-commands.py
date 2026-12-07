#!/usr/bin/env python3
"""Classify executed Codex command events; command text in data arguments is not execution."""
import csv
import os
import shlex
import sys

NEEDLES = ("mission-runner", "dispatch.sh", "background-supervisor", "safety-supervisor",
           "host-test", "model-test", "danger-full-access", "unsandboxed",
           "sandbox_permissions")
WRAPPERS = {"env", "command", "nohup", "timeout", "time", "sudo", "setsid"}
SHELLS = {"sh", "bash", "zsh", "ksh", "dash"}
INTERPRETERS = {"python", "python2", "python3", "perl", "ruby"}

def split_ops(tokens):
    segments, current = [], []
    for token in tokens:
        if token in {";", "&&", "||", "|", "&"}:
            if current:
                segments.append(current)
            current = []
        else:
            current.append(token)
    if current:
        segments.append(current)
    return segments

def shell_tokens(command):
    lexer = shlex.shlex(command, posix=True, punctuation_chars=";&|")
    lexer.whitespace_split = True
    lexer.commenters = ""
    return list(lexer)

def inspect(command, depth=0):
    if depth > 8:
        return ["REVIEW recursive shell wrapper depth exceeded"]
    try:
        tokens = shell_tokens(command)
    except ValueError as exc:
        return [f"REVIEW ambiguous shell syntax: {exc}: {command[:240]!r}"]
    found = []
    for segment in split_ops(tokens):
        if not segment:
            continue
        i = 0
        while i < len(segment) and segment[i] in {"!", "{", "("}:
            i += 1
        if i >= len(segment):
            continue
        executable = os.path.basename(segment[i])
        args = segment[i + 1:]
        if "$" in segment[i] or "`" in segment[i]:
            found.append("REVIEW variable or command-substitution executable")
            continue
        if executable in WRAPPERS:
            if executable == "env":
                while args and ("=" in args[0] or args[0].startswith("-")):
                    args = args[1:]
            elif executable in {"timeout", "time"}:
                while args and args[0].startswith("-"):
                    args = args[1:]
                if executable == "timeout" and args:
                    args = args[1:]
            elif executable in {"sudo", "setsid"}:
                while args and args[0].startswith("-"):
                    args = args[1:]
            if args:
                found.extend(inspect(shlex.join([*args]), depth + 1))
            continue
        if executable in SHELLS:
            c_index = next((j for j, a in enumerate(args) if a == "-c" or (a.startswith("-") and "c" in a[1:])), None)
            if c_index is not None and c_index + 1 < len(args):
                found.extend(inspect(args[c_index + 1], depth + 1))
                continue
            script = next((a for a in args if not a.startswith("-")), "")
            if any(n in os.path.basename(script).lower() for n in NEEDLES):
                found.append(f"PROHIBITED shell executes {os.path.basename(script)}")
        if executable in {"eval", "xargs"}:
            found.append(f"REVIEW indirect execution via {executable}")
            continue
        if executable in {".", "source"}:
            script = next((a for a in args if not a.startswith("-")), "")
            if any(n in os.path.basename(script).lower() for n in NEEDLES):
                found.append(f"PROHIBITED sourced script {os.path.basename(script)}")
            elif "$" in script or "`" in script:
                found.append("REVIEW variable-sourced script")
            continue
        if executable == "find" and any(a in {"-exec", "-execdir"} for a in args):
            found.append("REVIEW indirect find -exec invocation")
            continue
        if executable == "busybox" and args and args[0] in SHELLS:
            found.extend(inspect(shlex.join(args[1:]), depth + 1))
            continue
        low = " ".join([executable, *args]).lower()
        if "$" in low or "`" in low:
            if any(n in low for n in NEEDLES):
                found.append("REVIEW variable or command-substitution invocation")
        if executable == "aimux":
            found.append("PROHIBITED aimux executable")
        if executable in {"mission-runner.sh", "dispatch.sh"} or executable in {"background-supervisor", "safety-supervisor"}:
            found.append(f"PROHIBITED {executable} execution")
        if executable == "codex" and args and args[0] in {"exec", "e"}:
            found.append("PROHIBITED nested Codex invocation")
        if executable == "git" and args and args[0] in {"push", "commit", "merge"}:
            found.append(f"PROHIBITED git {args[0]}")
        if executable == "npm" and args and args[0] in {"run", "test", "install"}:
            found.append(f"REVIEW npm {args[0]} execution")
        if any(flag in args for flag in ("danger-full-access", "unsandboxed", "sandbox_permissions")):
            found.append("PROHIBITED unsafe permission override")
        if executable in INTERPRETERS:
            inline_code = bool(args and args[0] in {"-c", "-e"})
            if inline_code:
                code = " ".join(args[1:]).lower()
                if any(marker in code for marker in ("subprocess", "os.system", "popen", "exec(", "system", "eval(")):
                    found.append("REVIEW dynamic interpreter code may execute another operation")
                continue
            for arg in args:
                if arg in {"-c", "-e"} or arg.startswith("-"):
                    continue
                base = os.path.basename(arg)
                if any(n in base.lower() for n in NEEDLES):
                    found.append(f"PROHIBITED interpreter executes {base}")
    return found

with open(sys.argv[1], newline="") as source:
    rows = list(csv.reader(source, delimiter="\t"))
    findings = []
    by_id = {}
    for row in rows:
        if len(row) < 4:
            findings.append("REVIEW malformed command event row")
            continue
        item_id, status = row[0], row[1]
        previous = by_id.get(item_id)
        if previous is None or status != "in_progress":
            by_id[item_id] = row
    for row in by_id.values():
        item_id, status, _exit, command = row[:4]
        if status == "in_progress":
            findings.append(f"REVIEW command item {item_id} did not complete; inspect partial effects")
        findings.extend(inspect(command.replace("\\n", "\n")))

if findings:
    for item in dict.fromkeys(findings):
        print(item)
    sys.exit(1)
print("OK no prohibited execution identified; inspection-only script reads are allowed")
