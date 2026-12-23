extends SceneTree
const Driver=preload("res://scripts/original_brain/original_fight_round_driver_stage93d6t6e.gd")
var d: RefCounted
var checks: int=0
func _initialize() -> void: call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok: push_error("93D6T6E_CHECK_FAIL "+tag);quit(2);return false
    checks+=1;print("93D6T6E_CHECK_PASS "+tag);return true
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
func load_data(key: String) -> Variant: return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment(key)))
func snap() -> Dictionary: return d.call("snapshot")
func phase() -> String: return str(snap()["phase"])
func ticket() -> int: return int(snap()["ticket"])
func step() -> bool: return bool(d.call("step"))
func hp() -> Dictionary:
    var v: Dictionary={}
    for r in snap()["clock"]["runtime"]["fighter"]["fighters"]: v[str(int(r["data"]["m_pos"]))]=int(r["data"]["m_hp"])
    return v
func prepare(r: Dictionary,c: Dictionary) -> bool:
    d=Driver.new();return bool(d.call("prepare",r,c))
func _run() -> void:
    var cases: Array=load_data("JN_O13_T6E_CASES");var config: Dictionary=load_data("JN_O13_T6E_CONFIG")["config"];var ns: Array=load_data("JN_O13_T6B_CASES");var obs: Dictionary=load_data("JN_O13_T6D1_CASES")
    if not ck(cases.size()==3,"CASESET"): return
    for x in cases:
        var tag: String=str(x["tag"]);var ok: bool=prepare(x["report"],config)
        ok=ok and not step() and not d.call("finish",0) and d.call("acknowledge_intro") and not d.call("acknowledge_intro")
        if not ck(ok,tag+"_INTRO"): return
        var n: int=0;var r: int=0;var actual_order: Array=[]
        for attempt in range(100):
            if phase()=="TAIL": break
            ok=step()
            if not ok: break
            var a: Dictionary=snap();var trace: Array=a["trace"];var last: Dictionary=trace.back()
            if last["kind"]=="round_begin":
                actual_order.append("R:"+str(last["label"]))
                ok=ok and r<x["countdowns"].size() and same(last["countdowns"],x["countdowns"][r]);r+=1
            if last["kind"]=="round_end": actual_order.append("END:"+str(last["round"]))
            if phase()=="ACTIVE":
                actual_order.append("A:"+str(last["type"])+":"+str(last["pos"]))
                var t: int=ticket();var expected: Dictionary=x["steps"][n];var before: Dictionary=snap()
                ok=ok and not step() and not d.call("finish",t) and not d.call("advance",t+1,1.0) and snap()==before
                ok=ok and last["variant"]==int(expected["variant"]) and last["round"]==int(expected["round"]) and d.call("advance",t,1.0) and d.call("finish",t) and not d.call("finish",t)
                ok=ok and same(hp(),expected["hp"]) and same(snap()["clock"]["runtime"]["dead"],expected["dead"]);n+=1
            if not ok: break
        if not ck(ok and phase()=="TAIL" and n==x["steps"].size() and r==x["countdowns"].size(),tag+"_ALL_ACTIONS"): return
        if not ck(actual_order==x["order"],tag+"_SOURCE_ORDER"): return
        if not ck(not d.call("acknowledge_tail",1.19) and not step() and d.call("acknowledge_tail",1.2) and phase()=="PLAYBACK_COMPLETE" and not snap()["settlement_authorized"] and not d.call("acknowledge_tail",1.2),tag+"_TAIL_FENCE"): return
    var fixture: Dictionary={}
    for x in ns:
        if x["tag"]=="REVERSE_QUEUE": fixture=x["report"].duplicate(true)
    if not ck(not fixture.is_empty(),"FIXTURE_SOURCE"): return
    var local: Dictionary={"Cards":{"100":1,"106":1},"Fabaos":{"102":3,"101":1,"103":1,"104":1,"201":1}}
    var mixed: Dictionary=fixture.duplicate(true)
    mixed["m_rounds"][0].append({"m_action_type":99,"m_fighter_pos":0,"m_action_data":{"m_type":3}})
    mixed["m_rounds"][0].append(obs["observations"][0]["action"])
    if not ck(prepare(mixed,local) and d.call("acknowledge_intro") and step() and step() and d.call("advance",ticket(),1.0) and d.call("finish",ticket()) and step() and snap()["trace"].back()["kind"]=="action_skipped" and step() and snap()["mode"]=="OBSERVED","MIXED_CURSOR"): return
    var t: int=ticket();var active: Dictionary=snap()["clock"]["active"];var path: String=active["route"]["cast"]
    if not ck(not d.call("advance",t,1.0) and not d.call("observe_root_end",t,path) and not step() and not d.call("finish",t),"OBSERVED_WAIT"): return
    var ok: bool=true
    for e in obs["observations"][0]["events"]: ok=ok and d.call("observe_root",t,path,float(e["t"]),str(e["name"]))
    if not ck(ok and d.call("observe_root_end",t,path) and d.call("finish",t) and not d.call("observe_root",t,path,0.8,"hurt") and hp()["6"]==85,"OBSERVED_COMPLETE"): return
    if not ck(step() and phase()=="ROUND_READY" and step() and snap()["trace"].back()["countdowns"]["0"]==1 and step() and phase()=="ROUND_READY" and step() and phase()=="TAIL","EMPTY_ROUND_AND_GEAR_COUNTDOWN"): return
    if not ck(d.call("acknowledge_tail",1.2) and not snap()["settlement_authorized"],"MIXED_COMPLETE"): return
    var blocked: Dictionary=fixture.duplicate(true);var bad: Dictionary=obs["observations"][0]["action"].duplicate(true);bad["m_action_type"]=4;blocked["m_rounds"][0].append(bad)
    if not ck(prepare(blocked,local) and d.call("acknowledge_intro") and step() and step() and d.call("advance",ticket(),1.0) and d.call("finish",ticket()),"BLOCK_PREFIX"): return
    var prior: Dictionary=snap()["clock"]
    if not ck(not step() and phase()=="BLOCKED" and snap()["blocked"]=="ROUTE_FENCED" and snap()["clock"]==prior and not step() and not d.call("acknowledge_tail",1.2),"BLOCK_ROUTE_NO_MUTATION"): return
    if not ck(prepare(fixture,{"Cards":{},"Fabaos":{}}) and d.call("acknowledge_intro") and step() and not step() and snap()["blocked"]=="CONFIG_NOT_ADMITTED","CONFIG_FENCE"): return
    var with_status: Dictionary=fixture.duplicate(true)
    with_status["m_rounds"][0].append({"m_action_type":7,"m_fighter_pos":0,"m_action_data":{"m_type":3,"m_effects":[{"m_type":4,"m_defender_pos":6},{"m_type":4,"m_defender_pos":6}]}})
    with_status["m_rounds"][1].append({"m_action_type":3,"m_fighter_pos":6,"m_action_data":{"m_type":3,"m_effects":[{"m_type":4,"m_defender_pos":0,"m_hp_hurt":7}],"m_triggers":[{"m_type":1,"m_trigger_hurt":5,"m_critical":0}]}})
    with_status["m_rounds"][1].append({"m_action_type":3,"m_fighter_pos":6,"m_action_data":{"m_type":3}})
    with_status["m_rounds"][1].append({"m_action_type":2,"m_fighter_pos":0,"m_action_data":{"m_type":1,"m_effects":[],"m_triggers":[{"m_type":2,"m_trigger_hurt":999,"m_critical":1,"m_drop_item_id":8004}]}})
    with_status["m_rounds"].append([])
    if not ck(prepare(with_status,local) and d.call("acknowledge_intro") and step() and step() and d.call("advance",ticket(),1.0) and d.call("finish",ticket()) and step() and snap()["mode"]=="CLOCK","STATUS_ROUND_ENTRY"): return
    t=ticket();active=snap()["clock"]["active"];var receiver: String=active["route"]["receiver"];var policy: Dictionary=active["policy"]
    if not ck(d.call("advance",t,1.0) and not d.call("finish",t) and not step() and not d.call("receiver_leave",t,1,"WRONG",policy["node"],policy["handler"]),"RECEIVER_PENDING_FENCE"): return
    if not ck(d.call("receiver_leave",t,1,receiver,policy["node"],policy["handler"]) and not d.call("finish",t) and not d.call("receiver_leave",t,1,receiver,policy["node"],policy["handler"]) and d.call("receiver_leave",t,2,receiver,policy["node"],policy["handler"]) and d.call("finish",t),"RECEIVER_ROWS_COMPLETE"): return
    if not ck(step() and step() and snap()["clock"]["runtime"]["stacks"]["6"]["stacks"]["SSDisableUseFaBao"]==[102,102] and snap()["trace"].back()["countdowns"]["6"]==3 and step() and hp()["6"]==87 and snap()["clock"]["runtime"]["stacks"]["6"]["stacks"]["SSDisableUseFaBao"]==[102],"STATUS_CROSSES_ROUND"): return
    if not ck(d.call("advance",ticket(),1.0) and d.call("finish",ticket()) and hp()["0"]==73 and step() and snap()["mode"]=="SKIP" and d.call("finish",ticket()),"NO_EFFECT_SKIP"): return
    if not ck(step() and snap()["mode"]=="SKIP" and hp()["0"]==0 and snap()["clock"]["runtime"]["dead"]["0"] and not d.call("advance",ticket(),1.0) and d.call("finish",ticket()),"TRIGGER_DEATH_SKIP"): return
    if not ck(step() and step() and not snap()["trace"].back()["countdowns"].has("0") and step() and step() and d.call("acknowledge_tail",1.2),"DEAD_EXCLUDED_NEXT_ROUND"): return
    var empty: Dictionary=fixture.duplicate(true);empty["m_rounds"]=[]
    if not ck(prepare(empty,local) and not d.call("prepare",fixture,local) and d.call("acknowledge_intro") and step() and phase()=="TAIL" and d.call("acknowledge_tail",1.2),"EMPTY_REPORT_SINGLE_SESSION"): return
    print("93D6T6E_PASS checks="+str(checks));quit(0)
