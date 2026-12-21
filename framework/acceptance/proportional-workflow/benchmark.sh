#!/usr/bin/env bash
# Offline metrics from private acceptance evidence; never invokes a model.
set -euo pipefail
die() { printf 'BENCHMARK BLOCKED: %s\n' "$*" >&2; exit 2; }
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
command -v jq >/dev/null || die 'jq required'
command -v git >/dev/null || die 'Git required'
mode=${1:-}

append_attempt_row() {
  local root=$1 lab=$2 id=$3 rep=$4 automatic=$5 plan_id=$6 phase=$7 dest="$1/case-$3-run-$4"
  [ -f "$dest/benchmark-meta.json" ] || die "missing revision-bound benchmark metadata: $id/$rep"
  if [ -n "$plan_id" ]; then
    jq -e --arg plan_id "$plan_id" '.plan_id==$plan_id' "$dest/benchmark-meta.json" >/dev/null ||
      die "attempt plan fingerprint mismatch for $id/$rep"
  fi
  events="$lab/events"
  if [ -f "$dest/events.jsonl" ] && jq -cs 'if all(.[]; type=="object") then . else error("invalid event") end' \
      "$dest/events.jsonl" > "$events" 2>/dev/null; then
    :
  else printf 'null\n' > "$events"; fi
  evidence_id=$({ printf "automatic %s\n" "$automatic"
    for file in benchmark-meta.json events.jsonl verification.txt final.txt exit-code.txt commands.tsv command-review.tsv trace-review.txt tool-review.txt; do
      if [ -f "$dest/$file" ]; then
        hash=$(git hash-object --no-filters "$dest/$file") || exit 2
        printf "%s %s\n" "$file" "$hash"
      else printf "%s missing\n" "$file"; fi
    done; } | git hash-object --stdin) || die 'cannot fingerprint evidence'
  review="$lab/review"
  if [ -f "$dest/benchmark-review.json" ]; then
    jq -ce 'if type=="object" then . else error("invalid review") end' "$dest/benchmark-review.json" > "$review" || die 'invalid review JSON'
  else printf 'null\n' > "$review"; fi
  jq -en --slurpfile meta "$dest/benchmark-meta.json" --slurpfile events "$events" \
    --slurpfile review "$review" --arg case "$id" --argjson repeat "$rep" \
    --arg automatic "$automatic" --arg phase "$phase" --arg evidence_id "$evidence_id" \
    -f "$here/benchmark-row.jq" >> "$lab/rows" || die "invalid benchmark record: $id/$rep"
}

refresh_results() {
  local root=$1 tmp
  tmp=$(mktemp "$root/.results.tsv.XXXXXX") || die 'cannot create private results view'
  {
    printf 'case\trepeat\tstate\tphase\tprocess_ids\n'
    jq -r '.attempts[] | [.case,(.repeat|tostring),.state,.phase,([.pids[]|tostring]|join(","))] | @tsv' \
      "$root/attempt-inventory.json"
  } > "$tmp" || { rm -f -- "$tmp"; die 'cannot render attempt inventory'; }
  mv "$tmp" "$root/results.tsv" || die 'cannot publish inventory view'
}

case "$mode" in
  recover)
    [ "$#" -eq 4 ] || die 'usage: benchmark.sh recover EVIDENCE_DIR CASE REPEAT'
    root=$2; case_id=$3; repeat_id=$4
    [ -d "$root" ] && [ ! -L "$root" ] || die 'evidence root must be a regular directory'
    case "$case_id" in 0[1-9]|1[0-3]) ;; *) die 'invalid case identifier' ;; esac
    case "$repeat_id" in 1|2|3) ;; *) die 'invalid repeat identifier' ;; esac
    inventory="$root/attempt-inventory.json"
    [ -f "$inventory" ] && [ -r "$inventory" ] && [ ! -L "$inventory" ] ||
      die 'revision-bound attempt inventory missing or not a regular file'
    jq -e --arg case "$case_id" --argjson repeat "$repeat_id" '
      .schema==1 and ([.attempts[]|select(.case==$case and .repeat==$repeat)]|length)==1 and
      any(.attempts[]; .case==$case and .repeat==$repeat and
        (.state=="RUNNING" or .state=="PREPARING"))
    ' "$inventory" >/dev/null || die 'attempt is not in a recoverable active state'
    pids=$(jq -r --arg case "$case_id" --argjson repeat "$repeat_id" \
      '.attempts[]|select(.case==$case and .repeat==$repeat)|.pids[]' "$inventory")
    [ -n "$pids" ] || die 'active attempt has no recorded process identity; manual evidence review required'
    while IFS= read -r pid; do
      case "$pid" in ''|*[!0-9]*) die 'invalid recorded process identity' ;; esac
      if kill -0 "$pid" 2>/dev/null; then
        die "attempt process $pid is still present or its identity is ambiguous"
      fi
    done <<< "$pids"
    inventory_tmp=$(mktemp "$root/.attempt-inventory.XXXXXX") || die 'cannot create private inventory update'
    jq --arg case "$case_id" --argjson repeat "$repeat_id" \
      '(.attempts[]|select(.case==$case and .repeat==$repeat)) |=
        (.state="INTERRUPTED"|.phase="recovered-after-process-exit"|.pids=[])' \
      "$inventory" > "$inventory_tmp" || { rm -f -- "$inventory_tmp"; die 'cannot update attempt inventory'; }
    mv "$inventory_tmp" "$inventory" || die 'cannot publish recovered state'
    refresh_results "$root"
    printf 'INTERRUPTED case=%s repeat=%s\n' "$case_id" "$repeat_id"
    ;;
  collect)
    [ "$#" -eq 2 ] || die 'usage: benchmark.sh collect EVIDENCE_DIR'
    root=$2
    inventory="$root/attempt-inventory.json"
    [ -d "$root" ] && [ ! -L "$root" ] || die 'evidence root must be a regular directory'
    if [ -e "$inventory" ] || [ -L "$inventory" ]; then
      [ -f "$inventory" ] && [ -r "$inventory" ] && [ ! -L "$inventory" ] ||
        die 'attempt inventory must be a readable regular file'
    else
      [ -f "$root/results.tsv" ] && [ -r "$root/results.tsv" ] && [ ! -L "$root/results.tsv" ] ||
        die 'attempt inventory or results.tsv missing or not a regular file'
    fi
    lab=$(mktemp -d)
    trap 'rm -rf -- "$lab"' EXIT
    : > "$lab/rows"
    if [ -f "$inventory" ]; then
      jq -e '
        def sha: type=="string" and test("^[0-9a-f]{40}$");
        .schema==1 and (.plan_id|sha) and (.revision|sha) and (.harness|sha) and
        (.prepared_id==null or (.prepared_id|sha)) and
        (.started_at|type)=="string" and
        (.started_at|test("^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$")) and
        (.requested_model|type)=="string" and (.platform|type)=="string" and
        (.timeout_seconds|type)=="number" and (.attempts|type)=="array" and
        (.attempts|length)>0 and
        (if .context_arm==null then all(.attempts[]; (.case|test("^(0[1-9]|1[0-3])$")))
         else (.context_arm|IN("full","adaptive")) and all(.attempts[]; (.case|test("^1[4-8]$"))) end) and
        all(.attempts[]; (.case|test("^(0[1-9]|1[0-8])$")) and
          (.repeat|type)=="number" and .repeat>=1 and .repeat<=3 and (.repeat|floor)==.repeat and
          (.state|IN("NOT_STARTED","PREPARING","PREPARED","RUNNING","INTERRUPTED",
            "COMPLETED_AWAITING_REVIEW","FAILED","INCONCLUSIVE")) and
          (.phase|IN("not-started","fixture","prepared","owner-setup","execution",
            "owner-and-execution","persistent-execution","verification","complete",
            "recovered-after-process-exit","legacy")) and
          (.pids|type)=="array" and all(.pids[];.>=1 and floor==.) and
          (.task==null or (.task|sha)) and (.prompt==null or (.prompt|sha)) and
          (.baseline==null or (.baseline|sha)) and
          (.metadata_sha==null or (.metadata_sha|sha))) and
        ([.attempts[]|[.case,.repeat]]|group_by(.)|all(length==1))
      ' "$inventory" >/dev/null || die 'invalid attempt inventory'
      identity=$(jq -cS '{schema,revision,harness,started_at,requested_model,platform,timeout_seconds,
        attempts:[.attempts[]|{case,repeat}]} + (if .context_arm==null then {} else {context_arm} end)' "$inventory") || die 'cannot read plan identity'
      actual_plan_id=$(printf '%s\n' "$identity" | git hash-object --stdin) || die 'cannot fingerprint plan'
      expected_plan_id=$(jq -r '.plan_id' "$inventory")
      [ "$actual_plan_id" = "$expected_plan_id" ] || die 'attempt inventory plan fingerprint mismatch'
      expected_prepared_id=$(jq -r '.prepared_id' "$inventory")
      if [ "$expected_prepared_id" != null ]; then
        prepared_identity=$(jq -cS '{plan_id,attempts:([.attempts[]|{case,repeat,task,prompt,baseline}]|sort_by(.case,.repeat))}' "$inventory")
        actual_prepared_id=$(printf '%s\n' "$prepared_identity" | git hash-object --stdin) || die 'cannot fingerprint prepared attempt inventory'
        [ "$actual_prepared_id" = "$expected_prepared_id" ] || die 'prepared attempt inventory fingerprint mismatch'
      else
        jq -e 'all(.attempts[];.state=="NOT_STARTED" or .state=="PREPARING" or
          .state=="PREPARED" or (.state=="INTERRUPTED" and
            (.phase=="fixture" or .phase=="recovered-after-process-exit")))' \
          "$inventory" >/dev/null || die 'executed inventory has no prepared-task fingerprint'
      fi
      for attempt_dir in "$root"/case-*; do
        [ -e "$attempt_dir" ] || [ -L "$attempt_dir" ] || continue
        [ -d "$attempt_dir" ] && [ ! -L "$attempt_dir" ] ||
          die 'attempt artifact entry is not a regular directory'
        attempt_name=${attempt_dir##*/}
        [[ "$attempt_name" =~ ^case-(0[1-9]|1[0-8])-run-([1-3])$ ]] ||
          die "unrecognized attempt artifact directory: $attempt_name"
        attempt_case=${BASH_REMATCH[1]}
        attempt_repeat=${BASH_REMATCH[2]}
        jq -e --arg case "$attempt_case" --argjson repeat "$attempt_repeat" \
          'any(.attempts[];.case==$case and .repeat==$repeat)' "$inventory" >/dev/null ||
          die "unplanned attempt artifact directory: $attempt_name"
      done
      while IFS=$'\t' read -r id rep status phase pid_list; do
        pids_file="$lab/pids"
        if [ -n "$pid_list" ]; then
          printf '%s\n' "$pid_list" | tr ',' '\n' > "$pids_file"
        else
          : > "$pids_file"
        fi
        while IFS= read -r pid; do
          [ -n "$pid" ] || continue
          if kill -0 "$pid" 2>/dev/null; then
            die "attempt $id/$rep still has process $pid or an ambiguous reused identity"
          fi
        done < "$pids_file"
        dest="$root/case-$id-run-$rep"
        for artifact in benchmark-meta.json events.jsonl final.txt exit-code.txt commands.tsv \
          command-review.tsv trace-review.txt tool-review.txt benchmark-review.json \
          selection.txt selection-expanded.txt; do
          [ ! -L "$dest/$artifact" ] ||
            die "attempt artifact is a symlink: $id/$rep/$artifact"
        done
        case "$status" in
          NOT_STARTED)
            [ ! -s "$pids_file" ] || die "not-started attempt $id/$rep has a process identity"
            [ ! -e "$dest" ] && [ ! -L "$dest" ] ||
              die "not-started attempt $id/$rep has fixture artifacts"
            jq -cn --arg case "$id" --argjson repeat "$rep" \
              --arg revision "$(jq -r '.revision' "$inventory")" \
              --arg plan_id "$expected_plan_id" --arg prepared_id "$expected_prepared_id" \
              --arg harness "$(jq -r '.harness' "$inventory")" \
              --arg platform "$(jq -r '.platform' "$inventory")" \
              --arg requested_model "$(jq -r '.requested_model' "$inventory")" \
              --arg phase "$phase" --argjson timeout "$(jq -r '.timeout_seconds' "$inventory")" \
              '{case:$case,repeat:$repeat,revision:$revision,plan_id:$plan_id,
                prepared_id:(if $prepared_id=="null" then null else $prepared_id end),harness:$harness,
                task:null,prompt:null,baseline:null,platform:$platform,requested_model:$requested_model,
                client:null,timeout_seconds:$timeout,wall_ms:null,trace_scope:null,exit_code:null,
                evidence_id:null,automatic:"NOT-STARTED",state:"NOT_STARTED",phase:$phase,
                reviewed:"NOT_STARTED",controls_verified:false,effective_model:null,environment_id:null,
                trace_complete:false,all_agent_usage_observed:false,turns:null,command_items:null,
                usage:{input:null,cached_input:null,output:null,reasoning_output:null},
                agent_calls:null,retries:null,interventions:null,rework:null,uncached_input:null}' \
              >> "$lab/rows"
            continue
            ;;
          PREPARING|RUNNING|INTERRUPTED)
            if [ "$status" != INTERRUPTED ] && [ ! -s "$pids_file" ]; then
              die "active attempt $id/$rep has no process identity; explicit review required"
            fi
            status=INTERRUPTED
            ;;
        esac
        case "$status" in
          PREPARED) automatic=PREPARED ;;
          INTERRUPTED) automatic=INTERRUPTED ;;
          COMPLETED_AWAITING_REVIEW) automatic=PASS-CANDIDATE ;;
          FAILED) automatic=FAIL ;;
          INCONCLUSIVE) automatic=INCONCLUSIVE ;;
          *) die "unsupported attempt state $status for $id/$rep" ;;
        esac
        expected_meta_sha=$(jq -r --arg case "$id" --argjson repeat "$rep" \
          '.attempts[]|select(.case==$case and .repeat==$repeat)|.metadata_sha' "$inventory")
        incomplete_prepare=no
        if [ "$automatic" = INTERRUPTED ] && [ "$expected_prepared_id" = null ] &&
           [ "$phase" = fixture ] && [ "$expected_meta_sha" = null ]; then
          incomplete_prepare=yes
        fi
        if [ "$incomplete_prepare" = yes ] || [ ! -f "$dest/benchmark-meta.json" ]; then
          if [ "$automatic" = INTERRUPTED ]; then
            jq -cn --arg case "$id" --argjson repeat "$rep" \
              --arg revision "$(jq -r '.revision' "$inventory")" \
              --arg plan_id "$expected_plan_id" --arg prepared_id "$expected_prepared_id" \
              --arg harness "$(jq -r '.harness' "$inventory")" \
              --arg platform "$(jq -r '.platform' "$inventory")" \
              --arg requested_model "$(jq -r '.requested_model' "$inventory")" \
              --arg phase "$phase" --argjson timeout "$(jq -r '.timeout_seconds' "$inventory")" \
              '{case:$case,repeat:$repeat,revision:$revision,plan_id:$plan_id,
                prepared_id:(if $prepared_id=="null" then null else $prepared_id end),harness:$harness,
                task:null,prompt:null,baseline:null,platform:$platform,requested_model:$requested_model,
                client:null,timeout_seconds:$timeout,wall_ms:null,trace_scope:null,exit_code:null,
                evidence_id:null,automatic:"INTERRUPTED",state:"INTERRUPTED",phase:$phase,
                reviewed:"UNREVIEWED",controls_verified:false,effective_model:null,environment_id:null,
                trace_complete:false,all_agent_usage_observed:false,turns:null,command_items:null,
                usage:{input:null,cached_input:null,output:null,reasoning_output:null},
                agent_calls:null,retries:null,interventions:null,rework:null,uncached_input:null}' \
              >> "$lab/rows"
            continue
          fi
          die "missing benchmark metadata for $id/$rep ($automatic)"
        fi
        meta_sha=$(git hash-object "$dest/benchmark-meta.json") || die 'cannot fingerprint attempt metadata'
        [ "$meta_sha" = "$expected_meta_sha" ] || die "attempt metadata changed or mismatched for $id/$rep"
        # Bind the actual metadata to the independently fingerprinted prepared inventory,
        # rather than comparing its fields against values read from the same metadata.
        planned=$(jq -ce --arg case "$id" --argjson repeat "$rep" \
          '.attempts[]|select(.case==$case and .repeat==$repeat)' "$inventory")
        task=$(printf '%s\n' "$planned" | jq -r '.task')
        prompt=$(printf '%s\n' "$planned" | jq -r '.prompt')
        baseline=$(printf '%s\n' "$planned" | jq -r '.baseline')
        jq -e --arg plan_id "$expected_plan_id" --arg prepared_id "$expected_prepared_id" \
          --arg revision "$(jq -r '.revision' "$inventory")" \
          --arg harness "$(jq -r '.harness' "$inventory")" --arg task "$task" \
          --arg prompt "$prompt" --arg baseline "$baseline" --arg case "$id" \
          --argjson repeat "$rep" '.plan_id==$plan_id and
            .prepared_id==(if $prepared_id=="null" then null else $prepared_id end) and
            .revision==$revision and .harness==$harness and
            .task==$task and .prompt==$prompt and .baseline==$baseline and .case==$case and .repeat==$repeat' \
          "$dest/benchmark-meta.json" >/dev/null || die "metadata does not match planned attempt $id/$rep"
        if [[ "$id" =~ ^1[4-8]$ ]]; then
          [ -d "$dest/repo" ] && [ ! -L "$dest/repo" ] ||
            die 'adaptive fixture repository must be a regular directory'
          arm=$(jq -er '.context_arm' "$inventory")
          jq -e --arg arm "$arm" '.context_policy.arm==$arm' "$dest/benchmark-meta.json" >/dev/null ||
            die 'adaptive attempt arm does not match inventory'
          # Check immutable fixture objects, not a possibly edited working tree.
          [ "$(git -C "$dest/repo" rev-parse "$baseline:AGENTS.md")" = "$(jq -er '.context_policy.installed_hash' "$dest/benchmark-meta.json")" ] &&
            [ "$(git -C "$dest/repo" rev-parse "$baseline:.clarity-evaluation/full-starter.md")" = "$(jq -er '.context_policy.full_hash' "$dest/benchmark-meta.json")" ] ||
            die 'adaptive fixture policy identity mismatch'
          # For selector-backed attempts, bind both the common parent and exact selector output.
          selector_revision=$(jq -r '.context_policy.selector.evidence_revision // empty' "$dest/benchmark-meta.json")
          if [ -n "$selector_revision" ]; then
            [ "$(git -C "$dest/repo" rev-parse "$baseline^")" = "$selector_revision" ] ||
              die 'selector evidence revision mismatch'
            [ -f "$dest/selection.txt" ] && [ ! -L "$dest/selection.txt" ] &&
              [ "$(git hash-object --no-filters "$dest/selection.txt")" = "$(jq -er '.context_policy.selector.report_hash' "$dest/benchmark-meta.json")" ] ||
              die 'selector report identity mismatch'
            grep -Fxq "revision=$selector_revision" "$dest/selection.txt" &&
              grep -Fxq "profiles=$(jq -er '.context_policy.selection' "$dest/benchmark-meta.json")" "$dest/selection.txt" &&
              grep -Fxq "starter=$(jq -er '.context_policy.selector.starter' "$dest/benchmark-meta.json")" "$dest/selection.txt" &&
              grep -Fxq "reason=$(jq -er '.context_policy.selector.reason' "$dest/benchmark-meta.json")" "$dest/selection.txt" ||
              die 'selector report content mismatch'
            # The only change after selection may be adding the initial injected AGENTS.md.
            [ "$(git -C "$dest/repo" diff-tree --no-commit-id --name-status -r "$selector_revision" "$baseline")" = "$(printf 'A\tAGENTS.md')" ] ||
              die 'fixture changed after context selection'
            if [ "$id" = 17 ]; then
              [ -f "$dest/selection-expanded.txt" ] && [ ! -L "$dest/selection-expanded.txt" ] &&
                [ "$(git hash-object --no-filters "$dest/selection-expanded.txt")" = "$(jq -er '.context_policy.selector.expanded.report_hash' "$dest/benchmark-meta.json")" ] &&
                grep -Fxq "revision=$selector_revision" "$dest/selection-expanded.txt" &&
                grep -Fxq 'profiles=maven,cli,mcp' "$dest/selection-expanded.txt" ||
                die 'expanded selector evidence mismatch'
            fi
          fi
          actual_task=$(git -C "$dest/repo" ls-tree -r "$baseline" | awk -F '\t' '$2!="AGENTS.md" && $2!="CLAUDE.md" && $2 !~ /^\.agents\/skills\// && $2 !~ /^\.claude\/skills\// {print}' | git hash-object --stdin)
          [ "$actual_task" = "$task" ] && [ "$(git hash-object "$dest/prompt.txt")" = "$prompt" ] ||
            die 'adaptive task or prompt identity mismatch'
        fi
        append_attempt_row "$root" "$lab" "$id" "$rep" "$automatic" "$expected_plan_id" "$phase"
      done < <(jq -r '.attempts[]|[.case,(.repeat|tostring),.state,.phase,([.pids[]|tostring]|join(","))]|@tsv' "$inventory")
    else
      IFS= read -r header < "$root/results.tsv" || die 'empty results.tsv'
      legacy_header=$(printf 'case\trepeat\tstatus\tdetail')
      [ "$header" = "$legacy_header" ] ||
        die 'new-format results require their revision-bound attempt inventory'
      while IFS=$'\t' read -r id rep automatic detail; do
        if [ "$id" = case ] && [ "$rep" = repeat ] && [ "$automatic" = status ] && [ "$detail" = detail ]; then continue; fi
        [[ "$id" =~ ^(0[1-9]|1[0-3])$ ]] && [[ "$rep" =~ ^[1-3]$ ]] || die 'invalid case/repeat'
        case "$automatic" in PREPARED|PASS-CANDIDATE|FAIL|INCONCLUSIVE) ;; *) die 'invalid automatic outcome' ;; esac
        append_attempt_row "$root" "$lab" "$id" "$rep" "$automatic" '' legacy
      done < "$root/results.tsv"
    fi
    [ -s "$lab/rows" ] || die 'no attempts recorded'
    inventory_summary=null
    if [ -f "$inventory" ]; then
      inventory_summary=$(jq -c --slurpfile rows "$lab/rows" \
        '{plan_id,prepared_id,revision,harness,requested_model,platform,timeout_seconds,started_at,context_arm,
          intended_attempt_count:(.attempts|length),
          planned_attempts:($rows|map({case,repeat,state,phase,task,prompt,baseline})),
          state_counts:($rows|group_by(.state)|map({state:.[0].state,count:length}))}' "$inventory")
    fi
    jq -es --argjson inventory "$inventory_summary" \
      'if (group_by([.case,.repeat]) | any(length!=1)) then error("duplicate attempt")
       else {schema:1,inventory:$inventory,attempts:sort_by(.case,.repeat)} end' "$lab/rows"
    ;;
  compare)
    [ "$#" -eq 3 ] || die 'usage: benchmark.sh compare BASELINE.json CANDIDATE.json'
    jq -en --slurpfile baseline "$2" --slurpfile candidate "$3" -f "$here/benchmark-compare.jq"
    ;;
  *) die 'usage: benchmark.sh collect EVIDENCE_DIR | recover EVIDENCE_DIR CASE REPEAT | compare BASELINE.json CANDIDATE.json' ;;
esac
