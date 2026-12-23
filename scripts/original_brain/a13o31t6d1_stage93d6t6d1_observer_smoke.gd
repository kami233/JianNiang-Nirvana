extends SceneTree
const Clock=preload("res://scripts/original_brain/original_skill_observer_stage93d6t6d1.gd")
const Decoder=preload("res://scripts/original_brain/original_fight_report_parser_stage93d6t6a.gd")
var runtime: RefCounted=Clock.new()
var base_report: Dictionary={}
var checks: int=0
func _initialize() -> void:
    create_timer(60.0,true,false,true).timeout.connect(func(): quit(3))
    call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T6D1_CHECK_FAIL "+tag);quit(2);return false
    checks+=1;print("93D6T6D1_CHECK_PASS "+tag);return true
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
func data(key: String) -> Variant:
    return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment(key)))
func snap() -> Dictionary: return runtime.call("snapshot")
func ticket() -> int: return int(snap()["ticket"])
func hp(pos: int) -> int: return int(runtime.call("fighter_at",pos)["data"]["m_hp"])
func idx(pos: int) -> int: return int(runtime.call("fighter_at",pos).get("index",0))
func stack(pos: int,kind: String) -> Array: return snap()["runtime"]["stacks"][str(pos)]["stacks"][kind]
func begin(a: int,b: int,typ: Variant=null) -> bool: return bool(runtime.call("begin",a,b,typ))
func advance(p: float) -> bool: return bool(runtime.call("advance",ticket(),p))
func finish() -> bool: return bool(runtime.call("finish_observed",ticket()))
func act(typ: int,effects: Array,pos: int=0,extra: Dictionary={}) -> Dictionary:
    var d: Dictionary={"m_type":3,"m_effects":effects}
    d.merge(extra,true)
    return {"m_action_type":typ,"m_fighter_pos":pos,"m_action_data":d}
func prepare_actions(actions: Array) -> bool:
    var r: Dictionary=base_report.duplicate(true)
    r["m_rounds"][0].append_array(actions)
    return bool(runtime.call("prepare",r))
func leave(i: int) -> bool:
    var a: Dictionary=snap()["active"];var p: Dictionary=a["policy"]
    return bool(runtime.call("receiver_leave",ticket(),i,a["route"]["receiver"],p["node"],p["handler"]))
func _run() -> void:
    var cases: Variant=data("JN_O13_T6D1_CASES")
    var norm: Variant=data("JN_O13_T6B_CASES")
    if not ck(cases is Dictionary and cases["attachment"].size()==37 and cases["observations"].size()==20 and norm is Array,"CASESET"): return
    for n in norm:
        if n["tag"]=="REVERSE_QUEUE": base_report=n["report"].duplicate(true)
    if not ck(not base_report.is_empty(),"FIXTURE_SOURCE"): return
    for x in cases["attachment"]:
        var actual: Dictionary=Clock.attachment_plan(int(x["action"]),int(x["att"]),x["inputs"])
        if not ck(same(actual,x["expected"]),str(x["tag"])): return
    if not ck(Clock.attachment_plan(4,1,[1]).is_empty() and Clock.attachment_plan(3,1,["bad"]).is_empty() and Clock.attachment_plan(3,1,[INF]).is_empty() and Clock.attachment_plan(0,1,[]).is_empty(),"ATTACH_FENCES"): return
    for x in cases["observations"]:
        if not ck(prepare_actions([x["action"]]),str(x["tag"])+"_PREPARE"): return
        var before: Dictionary=snap()
        var v: int=int(x["att"])
        var ok: bool=not begin(0,1,v) and same(before,snap()) and runtime.call("begin_observed",0,1,v)
        var a: Dictionary=snap()["active"]
        var t: int=ticket()
        var path: String=str(a.get("route",{}).get("cast",""))
        var p: Dictionary=x["policy"]
        before=snap()
        ok=ok and not advance(1.0) and not finish() and not runtime.call("observe_root_end",t,path) and not runtime.call("observe_root",t+1,path,0.99,"kill") and not runtime.call("observe_root",t,"WRONG",0.99,"kill") and not runtime.call("observe_root",t,path,0.123,"hurt") and same(before,snap())
        var names: Array=[]
        for e in x["events"]:
            var name: String=str(e["name"]);var ft: float=float(e["t"])
            ok=ok and runtime.call("observe_root",t,path,ft,name)
            names.append(name);before=snap()
            ok=ok and not runtime.call("observe_root",t,path,ft,name) and same(before,snap())
        var seen: Array=[]
        for n in snap()["notices"]:
            if n["kind"]=="observed_root_event": seen.append(n["name"])
        ok=ok and seen==names and hp(6)==73 and idx(0)==1 and not finish() and runtime.call("observe_root_end",t,path) and not runtime.call("observe_root_end",t,path)
        if not ck(ok,str(x["tag"])+"_ROOT"): return
        if not p.is_empty():
            var rec: String=a["route"]["receiver"];var node: String=p["node"];var handler: String=p["handler"]
            before=snap()
            ok=not finish() and not leave(1) and not runtime.call("observe_receiver_enter",t,1,rec,"WRONG",handler) and same(before,snap()) and stack(6,p["kind"]).is_empty()
            for i in range(1,3):
                ok=ok and runtime.call("observe_receiver_enter",t,i,rec,node,handler) and not runtime.call("observe_receiver_enter",t,i,rec,node,handler) and leave(i) and not leave(i)
            ok=ok and stack(6,p["kind"])==[102,102]
        if not ck(ok and finish() and idx(0)==2 and same(snap()["runtime"]["events"],x["ops"]) and not runtime.call("observe_root",t,path,0.99,"kill") and not finish(),str(x["tag"])+"_END"): return
    for typ in [4,6]:
        for v in range(1,4):
            var blocked: Dictionary=act(typ,[{"m_type":4,"m_defender_pos":6,"m_hp_hurt":7}],0,{"m_triggers":[{"m_type":1,"m_trigger_hurt":5}]})
            var ok: bool=prepare_actions([blocked]);var before: Dictionary=snap()
            if not ck(ok and not runtime.call("begin_observed",0,1,v) and not begin(0,1,v) and same(before,snap()),"BLOCK_"+str(typ)+"_"+str(v)): return
    var gear: Dictionary=act(3,[{"m_type":4,"m_defender_pos":6,"m_hp_hurt":7}])
    if not ck(prepare_actions([gear]) and not runtime.call("begin_observed",0,1,1) and begin(0,1,1) and advance(1.0) and finish() and hp(6)==73,"INHERITED_CLOCK"): return
    print("93D6T6D1_PASS checks="+str(checks)+" attachment=37 observation=20 blocked=6");quit(0)
