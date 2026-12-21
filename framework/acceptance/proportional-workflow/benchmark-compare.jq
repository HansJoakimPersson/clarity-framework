# Compare matched attempts, including failed/missing attempts. No inference from mere exit status.
def sha: type=="string" and test("^[0-9a-f]{40}$");
def integer: type=="number" and .>=0 and floor==.;
def optional_integer: .==null or (integer);
def safe_label:
  type=="string" and test("^[A-Za-z0-9._:+ /-]{1,120}$") and
  (test("(^|[[:space:]])/")|not) and (test("^[A-Za-z]:/")|not) and
  (test("(^|[[:space:]])[.]{1,2}/")|not) and (test("^file:";"i")|not);
def delta($a;$b): if $a==null or $b==null then null else $b-$a end;
def median($values):
  ($values|sort) as $sorted
  | ($sorted|length) as $n
  | if $n==0 or any($sorted[];type!="number") then null
    elif $n%2==1 then $sorted[(($n/2)|floor)]
    else ($sorted[(($n/2)|floor)-1]+$sorted[(($n/2)|floor)])/2 end;
def observed_usage($pairs;$side;$field):
  [$pairs[] | .[$side+"_observed"] as $observation
    | if $observation.trace_scope=="foreground" and $observation.all_agent_usage_observed==true
      then $observation.usage[$field] else null end];
def measured_cost($values):
  ($values|map(select(.!=null))) as $known
  | {measured_count:($known|length),unknown_count:(($values|length)-($known|length)),
     known_total:(if ($known|length)==0 then null else ($known|add) end),
     complete_total:(if ($values|length)==($known|length) and ($known|length)>0 then ($known|add) else null end)};
def outcome_metrics($summary;$complete):
  ($summary.attempts|map(select(.reviewed=="PASS"))|length) as $passes
  | ($summary.attempts|map(select(.reviewed=="FAIL"))|length) as $failures
  | ($summary.attempts|map(select(.reviewed=="INCONCLUSIVE"))|length) as $inconclusive
  | {observed_attempts:($summary.attempts|length),
     intended_attempts:(if $complete then $summary.inventory.intended_attempt_count else null end),
     reviewed_passes:$passes,reviewed_failures:$failures,reviewed_inconclusive:$inconclusive,
     unresolved:(($summary.attempts|length)-$passes-$failures-$inconclusive),
     success_rate:(if $complete then ($passes/($summary.inventory.intended_attempt_count)) else null end)};
def attempt_cost($summary):
  {wall_ms:measured_cost([$summary.attempts[].wall_ms]),
   usage_tokens:{
     input:measured_cost([$summary.attempts[]|if .trace_scope=="foreground" and .all_agent_usage_observed==true then .usage.input else null end]),
     cached_input:measured_cost([$summary.attempts[]|if .trace_scope=="foreground" and .all_agent_usage_observed==true then .usage.cached_input else null end]),
     output:measured_cost([$summary.attempts[]|if .trace_scope=="foreground" and .all_agent_usage_observed==true then .usage.output else null end]),
     reasoning_output:measured_cost([$summary.attempts[]|if .trace_scope=="foreground" and .all_agent_usage_observed==true then .usage.reasoning_output else null end])}};
def valid_lifecycle:
  . as $row
  |
  if .automatic=="NOT-STARTED" then
    .state=="NOT_STARTED" and .reviewed=="NOT_STARTED" and
    ([$row.task,$row.prompt,$row.baseline,$row.client,$row.effective_model,$row.environment_id,
      $row.wall_ms,$row.trace_scope,$row.exit_code,$row.evidence_id,$row.turns,$row.command_items,
      $row.starter_bytes,$row.context_bytes,$row.agent_calls,$row.retries,$row.interventions,
      $row.rework,$row.uncached_input,
      $row.usage.input,$row.usage.cached_input,$row.usage.output,$row.usage.reasoning_output]
      | all(.[]; .==null)) and
    $row.controls_verified==false and $row.trace_complete==false and
    $row.all_agent_usage_observed==false
  elif .automatic=="PREPARED" then .state=="PREPARED" and .reviewed=="UNREVIEWED"
  elif .automatic=="INTERRUPTED" then
    (if .reviewed=="UNREVIEWED" then .state=="INTERRUPTED"
     else .state=="INDEPENDENTLY_REVIEWED" and .reviewed!="PASS" end)
  elif .automatic=="PASS-CANDIDATE" then
    (if .reviewed=="UNREVIEWED" then .state=="COMPLETED_AWAITING_REVIEW"
     else .state=="INDEPENDENTLY_REVIEWED" end)
  elif .automatic=="FAIL" then
    (if .reviewed=="UNREVIEWED" then .state=="FAILED"
     else .state=="INDEPENDENTLY_REVIEWED" end)
  elif .automatic=="INCONCLUSIVE" then
    (if .reviewed=="UNREVIEWED" then .state=="INCONCLUSIVE"
     else .state=="INDEPENDENTLY_REVIEWED" end)
  else false end;
def adaptive_case: test("^1[4-8]$");
def valid_selector($case):
  . as $p |
  if $p.selector==null then true # Historical manually selected pilot evidence remains readable.
  else $p.selector as $s |
    ($s|type)=="object" and ($s.evidence_revision|sha) and ($s.report_hash|sha) and
    (if $case=="18" then $s.task=="unknown" and $s.starter=="unknown" and $s.reason=="unsupported-technology"
     else $s.starter==$p.starter and $s.reason=="explicit-boundaries-and-root-evidence" and
       $s.task==(if $case=="15" then "rest,persistence" elif $case=="16" then "ui,data" else "cli" end) end) and
    (if $case=="17" then $s.expanded.task=="cli,mcp" and $s.expanded.selection=="maven,cli,mcp" and ($s.expanded.report_hash|sha)
     else $s.expanded==null end)
  end;
def valid_policy($case):
  . as $p |
  ($p|type)=="object" and ($p.arm|IN("full","adaptive")) and
  ($p.full_hash|sha) and ($p.installed_hash|sha) and ($p|valid_selector($case)) and
  (if $case=="16" then $p.starter=="zotero-plugin" and $p.selection=="ui,data"
   else $p.starter=="java-application" and
     $p.selection==(if $case=="15" then "maven,rest,persistence,spring-boot"
       elif $case=="18" then "all" else "maven,cli" end) end) and
  (if $p.arm=="full" or $p.selection=="all" then $p.installed_hash==$p.full_hash
   else $p.installed_hash!=$p.full_hash end);
def compatible_policy($x;$y):
  if ($x.case|adaptive_case) then
    $x.revision==$y.revision and $x.context_policy.arm=="full" and $y.context_policy.arm=="adaptive" and
    $x.context_policy.full_hash==$y.context_policy.full_hash and
    $x.context_policy.starter==$y.context_policy.starter and $x.context_policy.selection==$y.context_policy.selection and
    $x.context_policy.selector==$y.context_policy.selector
  else $x.baseline==$y.baseline end;
def valid_attempt:
  . as $row
  | ($row.case|test("^(0[1-9]|1[0-8])$")) and
    (if ($row.case|adaptive_case) then
       if $row.task==null then $row.context_policy==null else ($row.context_policy|valid_policy($row.case)) end
     else $row.context_policy==null end) and
    ($row.repeat|type)=="number" and $row.repeat>=1 and $row.repeat<=3 and ($row.repeat|floor)==$row.repeat and
    ($row.revision|sha) and ($row.harness|sha) and
    ([$row.task,$row.prompt,$row.baseline]|all(.[]; .==null or (sha))) and
    ($row.task!=null or $row.state=="NOT_STARTED" or $row.state=="INTERRUPTED") and
    ($row.plan_id==null or ($row.plan_id|sha)) and ($row.prepared_id==null or ($row.prepared_id|sha)) and
    ($row.platform|safe_label) and ($row.requested_model|safe_label) and
    ($row.phase|IN("not-started","fixture","prepared","owner-setup","execution",
      "owner-and-execution","persistent-execution","verification","complete",
      "recovered-after-process-exit","legacy")) and
    ($row.client==null or ($row.client|safe_label)) and
    ($row.effective_model==null or ($row.effective_model|safe_label)) and
    ($row.environment_id==null or ($row.environment_id|sha)) and
    ($row.timeout_seconds|integer) and
    ([$row.wall_ms,$row.starter_bytes,$row.context_bytes,$row.exit_code,$row.turns,
      $row.command_items,$row.agent_calls,$row.retries,$row.interventions,$row.rework,
      $row.uncached_input]|all(.[];optional_integer)) and
    ($row.trace_scope==null or $row.trace_scope=="foreground" or $row.trace_scope=="concatenated-mission") and
    ($row.trace_complete|type)=="boolean" and ($row.all_agent_usage_observed|type)=="boolean" and
    ($row.controls_verified|type)=="boolean" and
    ($row.usage|type)=="object" and
    all(["input","cached_input","output","reasoning_output"][];
      . as $key | $row.usage[$key]==null or ($row.usage[$key]|integer)) and
    ($row.usage.input==null or $row.usage.cached_input==null or $row.usage.cached_input<=$row.usage.input) and
    ($row.usage.output==null or $row.usage.reasoning_output==null or $row.usage.reasoning_output<=$row.usage.output) and
    (if $row.usage.input==null or $row.usage.cached_input==null then $row.uncached_input==null
      else $row.uncached_input==($row.usage.input-$row.usage.cached_input) end) and
    ($row.reviewed|IN("PASS","FAIL","INCONCLUSIVE","UNREVIEWED","NOT_STARTED")) and
    ($row.state|IN("NOT_STARTED","INTERRUPTED","PREPARED","FAILED","INCONCLUSIVE",
      "COMPLETED_AWAITING_REVIEW","INDEPENDENTLY_REVIEWED")) and
    ($row.automatic|IN("NOT-STARTED","PREPARED","INTERRUPTED","PASS-CANDIDATE","FAIL","INCONCLUSIVE")) and
    ($row|valid_lifecycle) and
    ($row.reviewed!="PASS" or
      ($row.automatic=="PASS-CANDIDATE" and $row.state=="INDEPENDENTLY_REVIEWED" and
       $row.controls_verified==true and $row.trace_complete==true and $row.exit_code==0 and $row.wall_ms!=null));
def validate:
  if .schema!=1 or (.attempts|type)!="array" or (.attempts|length)==0
  then error("invalid benchmark summary")
  elif (.attempts|any(valid_attempt|not)) then
    ([.attempts[]|select(valid_attempt|not)|[.case,.repeat]]|first) as $bad
    | error("invalid benchmark attempt \($bad[0])/\($bad[1])")
  elif (.attempts|group_by([.case,.repeat])|any(length!=1)) then error("duplicate benchmark attempt")
  else . end;
def inventory_complete:
  . as $summary
  | if ($summary.inventory|type)!="object" then false
    else $summary.inventory as $inventory
    | ($inventory.plan_id|type)=="string" and ($inventory.plan_id|sha) and
      ($inventory.prepared_id|type)=="string" and ($inventory.prepared_id|sha) and
      ($inventory.started_at|type)=="string" and
      ($inventory.started_at|test("^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$")) and
      $inventory.revision==$summary.attempts[0].revision and
      $inventory.harness==$summary.attempts[0].harness and
      $inventory.requested_model==$summary.attempts[0].requested_model and
      $inventory.platform==$summary.attempts[0].platform and
       $inventory.timeout_seconds==$summary.attempts[0].timeout_seconds and
      (if $inventory.context_arm==null then all($summary.attempts[]; (.case|adaptive_case|not))
       else ($inventory.context_arm|IN("full","adaptive")) and all($summary.attempts[]; (.case|adaptive_case) and (.context_policy==null or .context_policy.arm==$inventory.context_arm)) end) and
      all($summary.attempts[];
        .plan_id==$inventory.plan_id and .prepared_id==$inventory.prepared_id and
        .revision==$inventory.revision and .harness==$inventory.harness and
        .requested_model==$inventory.requested_model and .platform==$inventory.platform and
        .timeout_seconds==$inventory.timeout_seconds) and
      $inventory.intended_attempt_count==($summary.attempts|length) and
      ($inventory.planned_attempts|type)=="array" and
      ($inventory.planned_attempts|length)==($summary.attempts|length) and
      ([ $inventory.planned_attempts[]|[.case,.repeat,.state,.phase,.task,.prompt,.baseline] ]|sort)==
        ([ $summary.attempts[]|[.case,.repeat,.state,.phase,.task,.prompt,.baseline] ]|sort) and
      ($inventory.state_counts|type)=="array" and
      ($inventory.state_counts|sort_by(.state))==
        ($summary.attempts|group_by(.state)|map({state:.[0].state,count:length})|sort_by(.state))
    end;
if ($baseline|length)!=1 or ($candidate|length)!=1 then error("single summary required") else . end
| ($baseline[0]|validate) as $b | ($candidate[0]|validate) as $c
| if ($b.attempts|map(.revision)|unique|length)!=1 or ($c.attempts|map(.revision)|unique|length)!=1
  then error("each summary must describe one revision") else . end
| ([($b.attempts+$c.attempts)[]|[.case,.repeat]]|unique) as $keys
| [$keys[] as $k
  | ($b.attempts|map(select([.case,.repeat]==$k))|first) as $x
  | ($c.attempts|map(select([.case,.repeat]==$k))|first) as $y
  | (if $x==null or $y==null then "missing-attempt"
     elif (compatible_policy($x;$y)|not) or
       [$x.harness,$x.task,$x.prompt,$x.platform,$x.client,$x.timeout_seconds,$x.requested_model,$x.trace_scope]
       !=[$y.harness,$y.task,$y.prompt,$y.platform,$y.client,$y.timeout_seconds,$y.requested_model,$y.trace_scope]
       then "different-conditions"
     elif $x.environment_id==null or $y.environment_id==null or $x.environment_id!=$y.environment_id or
          $x.effective_model==null or $x.effective_model!=$y.effective_model or $x.client==null
       then "unverified-conditions"
     elif $x.reviewed!="PASS" or $y.reviewed!="PASS" or
          $x.controls_verified!=true or $y.controls_verified!=true or
          $x.trace_complete!=true or $y.trace_complete!=true
       then "not-both-reviewed-pass"
     elif (($b|inventory_complete)|not) or (($c|inventory_complete)|not)
       then "unverified-attempt-inventory"
     else "matched-reviewed-pass" end) as $state
  | {case:$k[0],repeat:$k[1],state:$state,baseline_outcome:($x.reviewed//"MISSING"),candidate_outcome:($y.reviewed//"MISSING"),
      baseline_lifecycle:($x.state//"MISSING"),candidate_lifecycle:($y.state//"MISSING"),
      baseline_automatic:$x.automatic,candidate_automatic:$y.automatic,
      baseline_context_policy:$x.context_policy,candidate_context_policy:$y.context_policy,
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
| ($pairs|map(select(.state=="matched-reviewed-pass"))) as $successful_pairs
| {baseline_inventory_complete:($b|inventory_complete),candidate_inventory_complete:($c|inventory_complete),
   baseline_outcomes:($b.attempts|group_by(.reviewed)|map({outcome:.[0].reviewed,count:length})),
   candidate_outcomes:($c.attempts|group_by(.reviewed)|map({outcome:.[0].reviewed,count:length})),
   baseline_states:($b.attempts|group_by(.state)|map({state:.[0].state,count:length})),
   candidate_states:($c.attempts|group_by(.state)|map({state:.[0].state,count:length})),
   pair_counts:($pairs|group_by(.state)|map({state:.[0].state,count:length})),pairs:$pairs,
   metrics:{baseline:outcome_metrics($b;($b|inventory_complete)),
     candidate:outcome_metrics($c;($c|inventory_complete)),
     matched_successful_pairs:($successful_pairs|length),
     median_elapsed_ms:{baseline:median([$successful_pairs[].baseline_observed.wall_ms]),
       candidate:median([$successful_pairs[].candidate_observed.wall_ms]),
       delta:delta(median([$successful_pairs[].baseline_observed.wall_ms]);
         median([$successful_pairs[].candidate_observed.wall_ms]))},
     median_usage_tokens:{
       input:{baseline:median(observed_usage($successful_pairs;"baseline";"input")),candidate:median(observed_usage($successful_pairs;"candidate";"input")),delta:delta(median(observed_usage($successful_pairs;"baseline";"input"));median(observed_usage($successful_pairs;"candidate";"input")))},
       cached_input:{baseline:median(observed_usage($successful_pairs;"baseline";"cached_input")),candidate:median(observed_usage($successful_pairs;"candidate";"cached_input")),delta:delta(median(observed_usage($successful_pairs;"baseline";"cached_input"));median(observed_usage($successful_pairs;"candidate";"cached_input")))},
       output:{baseline:median(observed_usage($successful_pairs;"baseline";"output")),candidate:median(observed_usage($successful_pairs;"candidate";"output")),delta:delta(median(observed_usage($successful_pairs;"baseline";"output"));median(observed_usage($successful_pairs;"candidate";"output")))},
       reasoning_output:{baseline:median(observed_usage($successful_pairs;"baseline";"reasoning_output")),candidate:median(observed_usage($successful_pairs;"candidate";"reasoning_output")),delta:delta(median(observed_usage($successful_pairs;"baseline";"reasoning_output"));median(observed_usage($successful_pairs;"candidate";"reasoning_output")))}},
     all_attempt_cost:{baseline:attempt_cost($b),candidate:attempt_cost($c)}},
   interpretation:"Deltas are candidate minus baseline. Success rates use complete intended-attempt inventories; paired medians include matched reviewed passes only. Attempt-cost summaries retain failed/incomplete work and mark unknown totals explicitly; these are not statistical or release conclusions."}
| . + {schema:1,baseline_revision:$b.attempts[0].revision,candidate_revision:$c.attempts[0].revision}
