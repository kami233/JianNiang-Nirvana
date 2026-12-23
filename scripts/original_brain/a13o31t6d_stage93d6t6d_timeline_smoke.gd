extends SceneTree
const Clock=preload("res://scripts/original_brain/original_skill_timeline_stage93d6t6d.gd")
const Decoder=preload("res://scripts/original_brain/original_fight_report_parser_stage93d6t6a.gd")
var runtime: RefCounted=Clock.new()
var base_report: Dictionary={}
var checks: int=0
func _initialize() -> void:
    create_timer(60.0,true,false,true).timeout.connect(func(): quit(3))
    call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T6D_CHECK_FAIL "+tag);quit(2);return false
    checks+=1;print("93D6T6D_CHECK_PASS "+tag);return true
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
    var c: Variant=data("JN_O13_T6D_CONTRACT")
    var oracle: Variant=data("JN_O13_T6D_LUA")
    var norm: Variant=data("JN_O13_T6B_CASES")
    if not ck(c is Dictionary and c["routes"].size()==12 and c["documents"].size()==94 and oracle is Dictionary and oracle["routes"].size()==68 and oracle["receivers"].size()==11 and norm is Array and norm.size()==63,"CASESET"): return
    for entry in oracle["routes"]:
        var typ: int=int(entry["action"]);var att: Variant=entry["att_type"];var got: Dictionary=Clock.route(typ,att)
        var tag: String="ROUTE_"+str(typ)+"_"+("NIL" if att==null else str(int(att)))
        if typ==1:
            if not ck(got.is_empty(),tag): return
        else:
            var row: Dictionary=c["routes"][str(typ)];var key: String="1" if att==null or not row["variants"].has(str(int(att))) else str(int(att));var expected: Dictionary=row["variants"][key].duplicate(true)
            expected["variant"]=int(key);expected["class"]=row["class"]
            if not ck(same(got,expected) and got["cast"]==entry["result"]["cast"] and got["receiver"]==entry["result"]["receiver"],tag): return
    if not ck(Clock.route(0).is_empty() and Clock.route(12).is_empty() and Clock.route(72).is_empty(),"UNKNOWN_ROUTE"): return
    var bad: Dictionary=Clock.route(11,4)
    if not ck(not bad["root_clock_supported"] and bad["events"][0]["name"]=="dingshen" and bad["events"][1]["name"]=="hurt" and float(bad["events"][0]["t"])>float(bad["events"][1]["t"]),"UNSORTED_SOURCE_RETAINED"): return
    var equal: Dictionary=Clock.route(10,3)
    if not ck(not equal["root_clock_supported"] and equal["events"][0]["name"]=="pojia" and equal["events"][0]["t"]==equal["events"][1]["t"],"SAME_FRAME_FENCE"): return
    if not ck(not Clock.route(4,1)["root_clock_supported"] and not Clock.route(6,1)["root_clock_supported"] and not Clock.route(71,1)["root_clock_supported"],"UNPROVEN_ROUTES_FENCE"): return
    if not ck(Clock.route(8,1)["events"].is_empty() and Clock.route(9,4)["events"].is_empty() and Clock.route(11,1)["receiver_policy"].is_empty() and Clock.route(3,3)["receiver_policy"].is_empty(),"COMMENT_AND_EARLY_RETURN_FENCE"): return
    var source: Dictionary=Decoder.parse_report(str(norm[0]["raw"]))["report"]
    var immutable: Dictionary=source.duplicate(true)
    if not ck(runtime.call("prepare",source) and same(snap()["runtime"]["fighter"],norm[0]["expected"]["init"]),"ARCH_PREPARE"): return
    var before: Dictionary=snap()
    if not ck(not advance(0.9) and not begin(-1,0) and same(before,snap()),"NO_ACTIVE_FENCE"): return
    if not ck(begin(0,0,1) and hp(7)==7280 and not finish(),"ARCH_BEGIN"): return
    var first_ticket: int=ticket()
    if not ck(advance(0.59) and hp(7)==7280 and snap()["notices"].is_empty(),"BEFORE_HURT"): return
    if not ck(advance(0.6) and hp(7)==0 and not snap()["runtime"]["dead"]["7"] and snap()["notices"].size()==1,"HURT_AT_THRESHOLD"): return
    before=snap()
    if not ck(advance(0.6) and same(before,snap()) and not advance(0.59) and not runtime.call("advance",first_ticket+1,1.0) and same(before,snap()),"IDEMPOTENT_AND_STALE_CLOCK"): return
    if not ck(advance(0.98) and not snap()["runtime"]["dead"]["7"] and not finish(),"BEFORE_KILL"): return
    if not ck(advance(0.99) and snap()["runtime"]["dead"]["7"] and not finish(),"KILL_SEPARATE"): return
    if not ck(advance(1.0) and finish() and not finish(),"END_ONCE"): return
    var all_ok: bool=true;var rounds: Array=norm[0]["expected"]["norm"]["m_rounds"]
    for ri in range(rounds.size()):
        for ai in range(rounds[ri].size()):
            if ri==0 and ai==0: continue
            all_ok=all_ok and begin(ri,ai,1) and not runtime.call("advance",first_ticket,1.0) and advance(1.0) and finish()
    if not ck(all_ok and hp(0)==30437 and int(runtime.call("fighter_at",0)["data"]["m_resultHP"])==30437 and snap()["runtime"]["dead"]=={"0":false,"7":true,"8":true,"9":true} and same(source,immutable),"ARCH_CLOCK_REPLAY"): return
    for n in norm:
        if n["tag"]=="REVERSE_QUEUE": base_report=n["report"].duplicate(true)
    if not ck(not base_report.is_empty(),"FIXTURE_SOURCE"): return
    var gear: Dictionary=act(3,[{"m_type":4,"m_defender_pos":6,"m_hp_hurt":23,"m_critical":1}])
    if not ck(prepare_actions([gear]) and begin(0,1,1) and idx(0)==1 and hp(6)==80,"GEAR_BEGIN"): return
    if not ck(advance(0.79) and hp(6)==80 and advance(0.8) and hp(6)==57 and idx(0)==1,"GEAR_HURT_THRESHOLD"): return
    if not ck(advance(1.0) and idx(0)==1 and finish() and idx(0)==2,"GEAR_END_CURSOR"): return
    var absorb: Dictionary=act(5,[{"m_type":10,"m_defender_pos":6}],0,{"m_hp_cure":19,"m_critical":1})
    if not ck(prepare_actions([absorb]) and begin(0,1,999) and advance(0.79) and hp(0)==80 and idx(6)==1,"RECRUIT_BEFORE"): return
    if not ck(advance(0.8) and hp(0)==99 and idx(6)==0 and idx(0)==1 and advance(1.0) and finish() and idx(0)==2,"RECRUIT_FROM_TRACK"): return
    var silence: Dictionary=act(7,[{"m_type":4,"m_defender_pos":6},{"m_type":4,"m_defender_pos":6}])
    var trigger: Dictionary=act(3,[{"m_type":4,"m_defender_pos":0,"m_hp_hurt":7}],6,{"m_triggers":[{"m_type":1,"m_trigger_hurt":5,"m_critical":0}]})
    if not ck(prepare_actions([silence,trigger]) and begin(0,1,3),"RECEIVER_BEGIN"): return
    var st: Dictionary=snap()["active"]
    before=snap()
    if not ck(not runtime.call("receiver_leave",ticket(),1,"WRONG",st["policy"]["node"],st["policy"]["handler"]) and not runtime.call("receiver_leave",ticket(),1,st["route"]["receiver"],"WRONG",st["policy"]["handler"]) and not runtime.call("receiver_leave",ticket(),1,st["route"]["receiver"],st["policy"]["node"],"WRONG") and not leave(0) and not leave(3) and same(before,snap()),"RECEIVER_IDENTITY_FENCE"): return
    if not ck(advance(1.0) and stack(6,"SSDisableUseFaBao").is_empty() and not finish() and idx(0)==1,"NO_SYNTHETIC_LEAVE"): return
    if not ck(leave(1) and stack(6,"SSDisableUseFaBao")==[102] and not finish(),"RECEIVER_FIRST"): return
    before=snap()
    if not ck(not leave(1) and same(before,snap()) and leave(2) and stack(6,"SSDisableUseFaBao")==[102,102] and snap()["runtime"]["stacks"]["6"]["events"]==[{"kind":"disappear","id":102}],"DUPLICATE_RESULT_ROWS"): return
    var receiver_ticket: int=ticket()
    if not ck(finish() and idx(0)==2 and not runtime.call("receiver_leave",receiver_ticket,2,st["route"]["receiver"],st["policy"]["node"],st["policy"]["handler"]),"RECEIVER_END_FENCE"): return
    if not ck(begin(0,2,1) and hp(6)==75 and stack(6,"SSDisableUseFaBao")==[102] and stack(6,"SSDisableAttack").is_empty(),"STATUS_TRIGGER_FROM_RECEIVER"): return
    if not ck(advance(1.0) and hp(0)==73 and finish(),"NEXT_ACTION_USES_STACK"): return
    for v in [1,3,4]:
        var shield: Dictionary=act(9,[{"m_type":1,"m_defender_pos":6,"m_hp_recruit":20,"m_critical":0}])
        var ok: bool=prepare_actions([shield]) and begin(0,1,v) and advance(1.0) and hp(6)==80 and not finish() and leave(1)
        var expected_shield: int={1:1,3:2,4:3}[v]
        ok=ok and stack(6,"SSDisableAttack")==[102] and stack(6,"SSDisableUseFaBao").is_empty() and int(snap()["notices"].back()["shield_visual_request"])==expected_shield and hp(6)==80 and finish()
        if not ck(ok,"SHIELD_"+str(v)): return
    var blocked: Dictionary=act(11,[{"m_type":4,"m_defender_pos":6,"m_hp_hurt":23}],0,{"m_triggers":[{"m_type":1,"m_trigger_hurt":5}]})
    if not ck(prepare_actions([blocked]),"AMBIGUOUS_PREPARE"): return
    before=snap()
    if not ck(not begin(0,1,4) and same(before,snap()) and hp(0)==80 and idx(0)==1,"AMBIGUOUS_BEFORE_MUTATION"): return
    var malformed: Dictionary=act(3,[{"m_type":4,"m_defender_pos":6}])
    if not ck(prepare_actions([malformed]),"MALFORMED_PREPARE"): return
    before=snap()
    if not ck(not begin(0,1,1) and same(before,snap()),"CALLBACK_PREFLIGHT"): return
    var killed: Dictionary=act(2,[],0,{"m_type":1,"m_triggers":[{"m_type":2,"m_trigger_hurt":999,"m_critical":1,"m_drop_item_id":8004}]})
    if not ck(prepare_actions([killed]) and begin(0,1,1) and hp(0)==0 and snap()["runtime"]["dead"]["0"] and snap()["active"]["skip"] and finish() and idx(0)==1 and snap()["notices"].is_empty(),"KILLED_NO_TIMELINE"): return
    var no_effect: Dictionary={"m_action_type":3,"m_fighter_pos":0,"m_action_data":{"m_type":3}}
    if not ck(prepare_actions([no_effect]) and begin(0,1,1) and snap()["active"]["skip"] and finish() and idx(0)==1,"ABSENT_EFFECT_NO_TIMELINE"): return
    if not ck(prepare_actions([gear]) and begin(0,1,1),"DETACHED_PREPARE"): return
    before=snap();var detached: Dictionary=snap();detached["active"]["events"].clear();detached["runtime"]["fighter"]["fighters"].clear()
    if not ck(same(before,snap()) and not runtime.call("prepare",{}) and not begin(0,1,1) and same(before,snap()) and advance(1.0) and finish(),"DETACHED_AND_BUSY_FENCE"): return
    var variants: Variant=data("JN_O13_T6D_VARIANTS")
    if not ck(variants is Array and variants.size()==40,"VARIANT_CASESET"): return
    for entry in variants:
        var ok: bool=prepare_actions([entry["action"]])
        var prior: Dictionary=snap()
        var start: bool=begin(0,1,entry["att_type"]) if ok else false
        if not entry["supported"]:
            ok=ok and not start and same(prior,snap())
        else:
            ok=ok and start and advance(1.0)
            if ok and not entry["expected"]["stack"].is_empty():
                ok=not finish() and leave(1)
                for key in entry["expected"]["stack"]:
                    ok=ok and same(stack(6,key),entry["expected"]["stack"][key])
                ok=ok and int(snap()["notices"].back()["shield_visual_request"])==int(entry["expected"]["shield"])
            ok=ok and finish() and same(snap()["runtime"]["events"],entry["expected"]["ops"])
        if not ck(ok,str(entry["tag"])): return
    print("93D6T6D_PASS checks="+str(checks)+" route_cases=68 variants=40")
    quit(0)
