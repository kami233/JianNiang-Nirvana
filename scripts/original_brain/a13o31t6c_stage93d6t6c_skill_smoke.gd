extends SceneTree
const Skill=preload("res://scripts/original_brain/original_skill_callback_stage93d6t6c.gd")
const Stack=preload("res://scripts/original_brain/original_skill_status_stack_stage93d6t6c.gd")
const Consumer=preload("res://scripts/original_brain/original_skill_consumer_stage93d6t6c.gd")
const Decoder=preload("res://scripts/original_brain/original_fight_report_parser_stage93d6t6a.gd")
var checks: int=0
func _initialize() -> void:
    create_timer(60.0,true,false,true).timeout.connect(func(): quit(3))
    call_deferred("_run")
func same(a: Variant,b: Variant) -> bool:
    if a is Dictionary and b is Dictionary:
        if a.size()!=b.size(): return false
        for k in a:
            if not b.has(k) or not same(a[k],b[k]): return false
        return true
    if a is Array and b is Array:
        if a.size()!=b.size(): return false
        for i in range(a.size()):
            if not same(a[i],b[i]): return false
        return true
    if (a is int or a is float) and (b is int or b is float): return float(a)==float(b)
    return typeof(a)==typeof(b) and a==b
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T6C_CHECK_FAIL "+tag);quit(2);return false
    checks+=1;print("93D6T6C_CHECK_PASS "+tag);return true
func data(name: String) -> Variant:
    return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment(name)))
func fighter(c: RefCounted,pos: int) -> Dictionary:
    for row in c.call("snapshot")["fighter"]["fighters"]:
        if int(row["data"]["m_pos"])==pos: return row
    return {}
func serial(c: RefCounted) -> int: return int(c.call("snapshot")["serial"])
func _run() -> void:
    var cases: Variant=data("JN_O13_T6C_CASES")
    var status: Variant=data("JN_O13_T6C_STATUS")
    var norm: Variant=data("JN_O13_T6B_CASES")
    var routes: Variant=data("JN_O13_T6C_MAP")
    if not ck(cases is Array and cases.size()==134 and status is Dictionary and norm is Array and norm.size()==63 and routes is Dictionary and routes.size()==12,"CASESET"): return
    var dispatch_ok: bool=Skill.route(0)=="" and Skill.route(1)=="" and Skill.route(12)=="" and Skill.route(70)=="" and Skill.route(72)==""
    for k in routes:
        if int(k)>=2: dispatch_ok=dispatch_ok and Skill.route(int(k))==routes[k]
    if not ck(dispatch_ok,"SOURCE_DISPATCH"): return
    for c in cases:
        var actual: Dictionary=Skill.plan(c["action"],str(c["event"]),c["status_ids"])
        if not same(actual,c["expected"]): print("93D6T6C_DIFF "+str(c["tag"])+" GOT="+JSON.stringify(actual)+" EXPECTED="+JSON.stringify(c["expected"]))
        if not ck(same(actual,c["expected"]),"CALLBACK_"+str(c["tag"])): return
    var stack: RefCounted=Stack.new()
    for i in range(status["ops"].size()):
        var o: Array=status["ops"][i]
        var ok: bool=bool(stack.call("add" if o[0]=="add" else "pop_count",str(o[1]),int(o[2])))
        if not ck(ok and same(stack.call("snapshot"),status["expected"][i]),"STACK_"+str(i+1)): return
    var snapshot_stack: Dictionary=stack.call("snapshot")
    var detached: Dictionary=stack.call("snapshot");detached["events"].clear();detached["stacks"]["SSDisableAttack"].append(777)
    if not ck(not stack.call("add","UNKNOWN",1) and not stack.call("pop_count","SSDisableAttack",-1) and same(stack.call("snapshot"),snapshot_stack),"STACK_FENCES"): return
    # Replay explicit hurt/kill/end callbacks on the first source report.
    # This is NOT an inferred original timeline. Compare actual Fighter states.
    var source: Dictionary=Decoder.parse_report(str(norm[0]["raw"]))["report"]
    var immutable: Dictionary=source.duplicate(true)
    var runtime: RefCounted=Consumer.new()
    if not ck(runtime.call("prepare",source) and same(runtime.call("snapshot")["fighter"],norm[0]["expected"]["init"]),"ARCH_PREPARE"): return
    var initial: Dictionary=runtime.call("snapshot")
    if not ck(not runtime.call("event","hurt",0) and not runtime.call("begin_action",-1,0) and same(runtime.call("snapshot"),initial),"NO_ACTIVE_FENCE"): return
    if not ck(runtime.call("begin_action",0,0) and runtime.call("event","hurt",serial(runtime)) and int(fighter(runtime,7)["data"]["m_hp"])==0 and not runtime.call("snapshot")["dead"]["7"],"HP_ZERO_NOT_DEATH"): return
    if not ck(runtime.call("event","kill",serial(runtime)) and runtime.call("snapshot")["dead"]["7"] and runtime.call("finish_action",serial(runtime)),"DEATH_THEN_END"): return
    var old_serial: int=serial(runtime)
    var all_ok: bool=true
    var rounds: Array=norm[0]["expected"]["norm"]["m_rounds"]
    for ri in range(rounds.size()):
        for ai in range(rounds[ri].size()):
            if ri==0 and ai==0: continue
            all_ok=all_ok and runtime.call("begin_action",ri,ai) and not runtime.call("event","hurt",old_serial) and runtime.call("event","hurt",serial(runtime)) and runtime.call("event","kill",serial(runtime)) and runtime.call("finish_action",serial(runtime))
    if not ck(all_ok and int(fighter(runtime,0)["data"]["m_hp"])==30437 and int(fighter(runtime,0)["data"]["m_resultHP"])==30437 and runtime.call("snapshot")["dead"]=={"0":false,"7":true,"8":true,"9":true} and same(source,immutable),"ARCH_EXPLICIT_REPLAY"): return
    # Build a synthetic source report with the prior certified two-fighter queue fixture.
    var report: Dictionary={}
    for c in norm:
        if c["tag"]=="REVERSE_QUEUE": report=c["report"].duplicate(true)
    if not ck(not report.is_empty(),"FIXTURE_SOURCE"): return
    # Keep original generation actions (type 1), insert callback-bearing actions in round 1.
    var gear_action: Dictionary={"m_action_type":3,"m_fighter_pos":0,"m_action_data":{"m_type":3,"m_effects":[{"m_type":4,"m_defender_pos":6,"m_hp_hurt":23,"m_critical":1}],"m_triggers":[{"m_type":1,"m_trigger_hurt":5,"m_critical":0}]}}
    var absorb: Dictionary={"m_action_type":5,"m_fighter_pos":0,"m_action_data":{"m_type":3,"m_effects":[{"m_type":10,"m_defender_pos":6}],"m_hp_cure":19,"m_critical":1}}
    var killed: Dictionary={"m_action_type":2,"m_fighter_pos":0,"m_action_data":{"m_type":1,"m_effects":[],"m_triggers":[{"m_type":2,"m_trigger_hurt":999,"m_critical":1,"m_drop_item_id":8004}]}}
    var invalid: Dictionary={"m_action_type":3,"m_fighter_pos":6,"m_action_data":{"m_type":3,"m_effects":[{"m_type":4,"m_defender_pos":0,"m_hp_hurt":9},{"m_type":4,"m_defender_pos":0}]}}
    report["m_rounds"][0].append(gear_action);report["m_rounds"][0].append(absorb);report["m_rounds"][0].append(killed);report["m_rounds"][0].append(invalid)
    if not ck(runtime.call("prepare",report) and serial(runtime)>old_serial and runtime.call("add_status",0,"SSDisableUseFaBao",101) and runtime.call("add_status",0,"SSDisableUseFaBao",102) and runtime.call("add_status",0,"SSDisableAttack",201),"PRIVATE_REPREPARE"): return
    if not ck(runtime.call("begin_action",0,1) and int(fighter(runtime,0)["data"]["m_hp"])==75 and runtime.call("snapshot")["stacks"]["0"]["stacks"]=={"SSDisableAttack":[201],"SSDisableUseFaBao":[101]},"TRIGGER_TOP_AND_TYPE"): return
    var ticket: int=serial(runtime)
    if not ck(not runtime.call("begin_action",0,2) and not runtime.call("event","hurt",old_serial) and runtime.call("event","hurt",ticket) and int(fighter(runtime,6)["data"]["m_hp"])==57 and int(fighter(runtime,0)["index"])==1,"HURT_NO_GEAR_ADVANCE"): return
    if not ck(runtime.call("finish_action",ticket) and int(fighter(runtime,0)["index"])==2 and not runtime.call("finish_action",ticket),"END_GEAR_ONCE"): return
    if not ck(runtime.call("begin_action",0,2) and runtime.call("event","recruit",serial(runtime)) and int(fighter(runtime,0)["data"]["m_hp"])==94 and not fighter(runtime,6).has("index") and runtime.call("finish_action",serial(runtime)) and int(fighter(runtime,0)["index"])==3,"ABSORB_AND_CURE"): return
    if not ck(runtime.call("begin_action",0,3) and runtime.call("snapshot")["dead"]["0"] and int(fighter(runtime,0)["data"]["m_hp"])==0 and not runtime.call("event","hurt",serial(runtime)) and runtime.call("finish_action",serial(runtime)) and int(fighter(runtime,0)["index"])==3,"KILLED_BLOCKS_ACTION"): return
    if not ck(runtime.call("begin_action",0,4),"MALFORMED_BEGIN"): return
    var pre: Dictionary=runtime.call("snapshot")
    if not ck(not runtime.call("event","hurt",serial(runtime)) and same(runtime.call("snapshot"),pre),"MALFORMED_EVENT_ATOMIC"): return
    var snap: Dictionary=runtime.call("snapshot");snap["events"].clear();snap["fighter"]["fighters"].clear()
    if not ck(same(runtime.call("snapshot"),pre) and not runtime.call("prepare",{}) and same(runtime.call("snapshot"),pre),"DETACHED_AND_FAILED_PREPARE"): return
    print("93D6T6C_PASS checks="+str(checks)+" callbacks=134 stack_steps=9")
    quit(0)
