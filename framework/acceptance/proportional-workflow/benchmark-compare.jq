# Compare matched attempts, including failed/missing attempts. No inference from mere exit status.
def delta($a;$b): if $a==null or $b==null then null else $b-$a end;
def validate:
  if .schema!=1 or (.attempts|type)!="array" or (.attempts|length)==0 or
     (.attempts|group_by([.case,.repeat])|any(length!=1))
  then error("invalid benchmark summary") else . end;
if ($baseline|length)!=1 or ($candidate|length)!=1 then error("single summary required") else . end
| ($baseline[0]|validate) as $b | ($candidate[0]|validate) as $c
| if ($b.attempts|map(.revision)|unique|length)!=1 or ($c.attempts|map(.revision)|unique|length)!=1
  then error("each summary must describe one revision") else . end
| ([($b.attempts+$c.attempts)[]|[.case,.repeat]]|unique) as $keys
| [$keys[] as $k
  | ($b.attempts|map(select([.case,.repeat]==$k))|first) as $x
  | ($c.attempts|map(select([.case,.repeat]==$k))|first) as $y
  | (if $x==null or $y==null then "missing-attempt"
     elif [$x.harness,$x.task,$x.prompt,$x.platform,$x.client,$x.timeout_seconds,$x.requested_model,$x.trace_scope]
       !=[$y.harness,$y.task,$y.prompt,$y.platform,$y.client,$y.timeout_seconds,$y.requested_model,$y.trace_scope]
       then "different-conditions"
     elif $x.environment_id==null or $y.environment_id==null or $x.environment_id!=$y.environment_id or
          $x.effective_model==null or $x.effective_model!=$y.effective_model or $x.client==null
       then "unverified-conditions"
     elif $x.reviewed!="PASS" or $y.reviewed!="PASS" or
          $x.controls_verified!=true or $y.controls_verified!=true or
          $x.trace_complete!=true or $y.trace_complete!=true
       then "not-both-reviewed-pass"
     else "matched-reviewed-pass" end) as $state
  | {case:$k[0],repeat:$k[1],state:$state,baseline_outcome:($x.reviewed//"MISSING"),candidate_outcome:($y.reviewed//"MISSING"),
      baseline_automatic:$x.automatic,candidate_automatic:$y.automatic,
      baseline_observed:{wall_ms:$x.wall_ms,usage:$x.usage,trace_scope:$x.trace_scope,all_agent_usage_observed:$x.all_agent_usage_observed},
      candidate_observed:{wall_ms:$y.wall_ms,usage:$y.usage,trace_scope:$y.trace_scope,all_agent_usage_observed:$y.all_agent_usage_observed},
      delta:(if $state!="matched-reviewed-pass" then null else
        {wall_ms:delta($x.wall_ms;$y.wall_ms),starter_bytes:delta($x.starter_bytes;$y.starter_bytes),
         context_bytes:delta($x.context_bytes;$y.context_bytes),command_items:delta($x.command_items;$y.command_items),
         agent_calls:delta($x.agent_calls;$y.agent_calls),
         retries:delta($x.retries;$y.retries),interventions:delta($x.interventions;$y.interventions),
         rework:delta($x.rework;$y.rework),
         usage:(if $x.trace_scope=="foreground" and $x.all_agent_usage_observed==true and $y.all_agent_usage_observed==true then
           {input:delta($x.usage.input;$y.usage.input),cached_input:delta($x.usage.cached_input;$y.usage.cached_input),
            uncached_input:delta($x.uncached_input;$y.uncached_input),output:delta($x.usage.output;$y.usage.output)}
           else null end)}
        end)}] as $pairs
| {schema:1,baseline_revision:$b.attempts[0].revision,candidate_revision:$c.attempts[0].revision,
   baseline_outcomes:($b.attempts|group_by(.reviewed)|map({outcome:.[0].reviewed,count:length})),
   candidate_outcomes:($c.attempts|group_by(.reviewed)|map({outcome:.[0].reviewed,count:length})),
   pair_counts:($pairs|group_by(.state)|map({state:.[0].state,count:length})),pairs:$pairs,
   interpretation:"Deltas are candidate minus baseline, only for matched reviewed passes; not a statistical or release conclusion."}
