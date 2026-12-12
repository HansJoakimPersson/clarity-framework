# Summarize only allowlisted metadata; no raw messages, commands or paths are exported.
def sha: type=="string" and test("^[0-9a-f]{40}$");
def integer: type=="number" and .>=0 and floor==.;
def safe_label: type=="string" and test("^[A-Za-z0-9._:+ /-]{1,120}$");
def sum_known($turns; $key):
  if ($turns|length)>0 and all($turns[]; (.usage[$key]|integer))
  then [$turns[].usage[$key]]|add else null end;
if ($meta|length)!=1 or ($events|length)!=1 or ($review|length)!=1 then error("non-singleton input") else . end
| $meta[0] as $m | $events[0] as $e | $review[0] as $r
| if ($m.schema!=1 or $m.case!=$case or $m.repeat!=$repeat or
      ([$m.revision,$m.harness,$m.task,$m.prompt,$m.baseline]|all(.[];sha)|not) or
      ($m.platform|safe_label|not) or ($m.requested_model|safe_label|not) or
      ($m.timeout_seconds|integer|not) or
      ($m.client!=null and ($m.client|safe_label|not)) or
      ($m.wall_ms!=null and ($m.wall_ms|integer|not)) or
      ($m.exit_code!=null and ($m.exit_code|integer|not)) or
      ([$m.starter_bytes,$m.context_bytes]|all(.[];integer)|not) or
      ([$m.trace_scope]|all(.[]; .==null or .=="foreground" or .=="concatenated-mission")|not))
  then error("metadata contract") else . end
| if $r!=null and
    ($r.schema!=1 or $r.revision!=$m.revision or $r.baseline!=$m.baseline or
     $r.harness!=$m.harness or $r.prompt!=$m.prompt or $r.case!=$case or $r.repeat!=$repeat or
     $r.evidence_id!=$evidence_id or
     (["PASS","FAIL","INCONCLUSIVE"]|index($r.outcome)|not) or
     ($r.controls_verified|type)!="boolean" or
     ($r.effective_model!=null and ($r.effective_model|safe_label|not)) or
     ($r.environment_id!=null and ($r.environment_id|sha|not)) or
     ($r.all_agent_usage_observed|type)!="boolean" or
     ([$r.agent_calls,$r.retries,$r.interventions,$r.rework]|all(.[]; .==null or integer)|not))
  then error("review contract") else . end
| if $automatic=="PREPARED" and ($r!=null or $m.wall_ms!=null or $m.exit_code!=null or $e!=null)
  then error("prepared fixture cannot have execution evidence") else . end
| if $r!=null and $r.outcome=="PASS" and
     ($automatic!="PASS-CANDIDATE" or $r.controls_verified!=true)
  then error("pass requires candidate and verified controls") else . end
| (if $e==null then [] else [$e[]|select(.type=="turn.completed")] end) as $turns
| (if $e==null then false else
    ($e|length)>0 and $e[-1].type=="turn.completed" and
    all($e[]; .type!="turn.failed" and .type!="turn.interrupted")
   end) as $complete
| if $r!=null and $r.outcome=="PASS" and ($complete!=true or $m.exit_code!=0 or $m.wall_ms==null)
  then error("reviewed pass requires complete successful execution evidence") else . end
| (if $m.trace_scope=="foreground" then
     {input:sum_known($turns;"input_tokens"),cached_input:sum_known($turns;"cached_input_tokens"),
      output:sum_known($turns;"output_tokens"),reasoning_output:sum_known($turns;"reasoning_output_tokens")}
   else {input:null,cached_input:null,output:null,reasoning_output:null} end) as $usage
| if ($usage.input!=null and $usage.cached_input!=null and $usage.cached_input>$usage.input) or
     ($usage.output!=null and $usage.reasoning_output!=null and $usage.reasoning_output>$usage.output)
  then error("inconsistent usage counters") else . end
| {case:$case,repeat:$repeat,revision:$m.revision,harness:$m.harness,task:$m.task,prompt:$m.prompt,
   platform:$m.platform,baseline:$m.baseline,requested_model:$m.requested_model,
   client:$m.client,timeout_seconds:$m.timeout_seconds,wall_ms:$m.wall_ms,trace_scope:$m.trace_scope,
   starter_bytes:$m.starter_bytes,context_bytes:$m.context_bytes,exit_code:$m.exit_code,evidence_id:$evidence_id,
   automatic:$automatic,reviewed:($r.outcome//"UNREVIEWED"),controls_verified:($r.controls_verified//false),
   effective_model:$r.effective_model,environment_id:$r.environment_id,
   trace_complete:$complete,all_agent_usage_observed:($r.all_agent_usage_observed//false),
   turns:(if $e==null then null else $turns|length end),
   command_items:(if $e==null or $m.trace_scope!="foreground" then null
     else [$e[]|select(.type=="item.completed" and .item.type=="command_execution")]|length end),usage:$usage,
   agent_calls:$r.agent_calls,retries:$r.retries,interventions:$r.interventions,rework:$r.rework,
   uncached_input:(if $usage.input==null or $usage.cached_input==null then null else $usage.input-$usage.cached_input end)}
