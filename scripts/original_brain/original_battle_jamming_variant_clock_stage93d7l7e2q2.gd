extends "res://scripts/original_brain/original_battle_jamming_clock_stage93d7l7e2c.gd"
# Q2 root consumer only; the Q1 art trees are not yet composed into these routes.
const ROUTES_Q2: Dictionary={"2":{"cast":"Model/Fight/Skill/SkillAttack/Jamming/TLJamming_1","events":[{"name":"chenmo","t":0.95},{"name":"hurt","t":0.8},{"name":"kill","t":0.99}],"issues":["NON_STRICT_FRAME_ORDER","RECEIVER_WINDOW_OVERRUN"],"receiver":"Model/Fight/Skill/SkillAttack/Jamming/TLJamming_1_Receiver","receiver_policy":{},"receiver_window":{"duration":"434","fps":"30","offset":"95","parent_duration":"150"},"root_clock_supported":false},"3":{"cast":"Model/Fight/Skill/SkillAttack/Jamming/TLJamming_LV2","events":[{"name":"chenmo","t":0.96},{"name":"hurt","t":0.8},{"name":"kill","t":0.99}],"issues":["NON_STRICT_FRAME_ORDER","RECEIVER_WINDOW_OVERRUN"],"receiver":"Model/Fight/Skill/SkillAttack/Jamming/TLJamming_LV2_Receiver","receiver_policy":{},"receiver_window":{"duration":"334","fps":"30","offset":"130","parent_duration":"150"},"root_clock_supported":false},"4":{"cast":"Model/Fight/Skill/SkillAttack/Jamming/TLJamming_B","events":[{"name":"chenmo","t":0.96},{"name":"hurt","t":0.8},{"name":"kill","t":0.99}],"issues":["NON_STRICT_FRAME_ORDER","RECEIVER_WINDOW_OVERRUN"],"receiver":"Model/Fight/Skill/SkillAttack/Jamming/TLJamming_B_Receiver","receiver_policy":{},"receiver_window":{"duration":"334","fps":"30","offset":"80","parent_duration":"150"},"root_clock_supported":false}}
const GEARS_Q2: Dictionary={"2":244411001,"3":224441001,"4":244441001}
var gear_q2: int=0
var variant_q2: int=0
func begin_local(page: Control,ticket: int) -> bool:
    if _page!=null or not is_instance_valid(page) or OS.get_environment("JN_O13_T8L7E2Q2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8L7E2C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8F_WRITE")!="0" or OS.get_environment("JN_O13_T8K4_WRITE")!="0":return false
    if page.get_meta("result_entry_route_k7","")!="REPORT_PREVIEW" or page.get_parent()==null or page.get_parent().get("_a5_ui_account")!=null or not page.call("allowed_order_f1",ticket,"OBSERVED"):return false
    var s: Dictionary=page.call("snapshot")
    if s["phase"]!="ACTIVE" or s["mode"]!="OBSERVED" or int(s["ticket"])!=ticket:return false
    var a: Dictionary=s["clock"]["active"];var r: Dictionary=a["route"];var key: String=str(int(r["variant"]))
    if not ROUTES_Q2.has(key) or a["targets"].is_empty() or not a["policy"].is_empty() or not a["seen_frames"].is_empty() or a["root_ended"]:return false
    var gid: int=Composition.current_gear_e2b(s)
    if OS.get_environment("JN_O13_T8L7E2S2B3C3A_EXPLICIT_TEST")=="1":
        if not page.has_method("jam_gear_authorized_s2b3c3a") or not page.call("jam_gear_authorized_s2b3c3a",ticket,gid,key):return false
    elif gid!=int(GEARS_Q2[key]):return false
    var expected: Dictionary=ROUTES_Q2[key]
    if r["cast"]!=expected["cast"] or r["receiver"]!=expected["receiver"] or r["root_clock_supported"] or not r["receiver_policy"].is_empty():return false
    for f in ["fps","parent_duration","offset","duration"]:
        if float(r["receiver_window"][f])!=float(expected["receiver_window"][f]):return false
    if r["events"].size()!=3:return false
    var at: float=0.0;var schedule: Array=[]
    for i in range(3):
        var ev: Dictionary=r["events"][i];var want: Dictionary=expected["events"][i]
        if ev["name"]!=want["name"] or not is_equal_approx(float(ev["t"]),float(want["t"])):return false
        at=maxf(at,float(ev["t"])*150.0)
        schedule.append({"name":ev["name"],"source_t":float(ev["t"]),"frame":at})
    _page=weakref(page);_ticket=ticket;_path=str(r["cast"]);_schedule=schedule;gear_q2=gid;variant_q2=int(key)
    return true
func advance_frames(delta: float) -> bool:
    if OS.get_environment("JN_O13_T8L7E2Q2_EXPLICIT_TEST")!="1":return fail_local()
    return super.advance_frames(delta)
