extends "res://scripts/original_brain/original_battle_special_clock_stage93d7l7d2.gd"
# E2P: exact no-logical-receiver variants. Inherit D2 progression, not native certification.
const ROUTES_P: Dictionary={"10/3":{"cast":"Model/Fight/Skill/SkillAttack/Missile/TLDaodan_LV2","events":[{"name":"pojia","t":0.8},{"name":"hurt","t":0.8},{"name":"kill","t":0.99}],"issues":["NON_STRICT_FRAME_ORDER"],"receiver":"Model/Fight/Skill/SkillAttack/Missile/TLDaodan_LV2_Receiver","receiver_policy":{},"receiver_window":{"duration":"35","fps":"30","offset":"125","parent_duration":"165"},"root_clock_supported":false},"11/1":{"cast":"Model/Fight/Skill/SkillAttack/Torpedo/TLTorpedo_B","events":[{"name":"dingshen","t":0.95},{"name":"hurt","t":0.94},{"name":"kill","t":0.99}],"issues":["NON_STRICT_FRAME_ORDER","RECEIVER_WINDOW_OVERRUN"],"receiver":"Model/Fight/Skill/SkillAttack/Torpedo/TLTorpedo_B_Receiver","receiver_policy":{},"receiver_window":{"duration":"434","fps":"30","offset":"110","parent_duration":"150"},"root_clock_supported":false},"11/2":{"cast":"Model/Fight/Skill/SkillAttack/Torpedo/TLTorpedo_B","events":[{"name":"dingshen","t":0.95},{"name":"hurt","t":0.94},{"name":"kill","t":0.99}],"issues":["NON_STRICT_FRAME_ORDER","RECEIVER_WINDOW_OVERRUN"],"receiver":"Model/Fight/Skill/SkillAttack/Torpedo/TLTorpedo_B_Receiver","receiver_policy":{},"receiver_window":{"duration":"434","fps":"30","offset":"110","parent_duration":"150"},"root_clock_supported":false},"11/3":{"cast":"Model/Fight/Skill/SkillAttack/Torpedo/TLTorpedo_B","events":[{"name":"dingshen","t":0.95},{"name":"hurt","t":0.94},{"name":"kill","t":0.99}],"issues":["NON_STRICT_FRAME_ORDER","RECEIVER_WINDOW_OVERRUN"],"receiver":"Model/Fight/Skill/SkillAttack/Torpedo/TLTorpedo_B_Receiver","receiver_policy":{},"receiver_window":{"duration":"434","fps":"30","offset":"110","parent_duration":"150"},"root_clock_supported":false}}
func begin_local(page: Control,ticket: int) -> bool:
    if OS.get_environment("JN_O13_T8L7E2P_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8L7D2_EXPLICIT_TEST")!="1" or _page!=null or not is_instance_valid(page):return false
    var s: Dictionary=page.call("snapshot")
    if s["phase"]!="ACTIVE" or s["mode"]!="OBSERVED" or int(s["ticket"])!=ticket:return false
    var a: Dictionary=s["clock"]["active"];var r: Dictionary=a["route"]
    var typ: int=int(s["clock"]["runtime"]["active"]["action"]["m_action_type"])
    var key: String=str(typ)+"/"+str(int(r["variant"]))
    if not ROUTES_P.has(key) or a["targets"].is_empty() or not a["policy"].is_empty():return false
    var expected: Dictionary=ROUTES_P[key]
    if r["cast"]!=expected["cast"] or r["receiver"]!=expected["receiver"] or r["root_clock_supported"] or not r["receiver_policy"].is_empty():return false
    var w: Dictionary=r["receiver_window"];var ew: Dictionary=expected["receiver_window"]
    for field in ["parent_duration","duration","offset","fps"]:
        if float(w[field])!=float(ew[field]):return false
    var dur: float=float(w["parent_duration"])
    if r["events"].size()!=3:return false
    var schedule: Array=[];var at: float=0.0
    for i in range(3):
        var ev: Dictionary=r["events"][i];var want: Dictionary=expected["events"][i]
        if ev["name"]!=want["name"] or not is_equal_approx(float(ev["t"]),float(want["t"])):return false
        at=maxf(at,float(ev["t"])*dur)
        schedule.append({"name":ev["name"],"source_t":float(ev["t"]),"frame":at})
    if not page.call("begin_art_f2",ticket) or not page.call("sample_art_f2",ticket,0.0):return false
    _page=weakref(page);_ticket=ticket;_duration=dur;_route=r.duplicate(true);_targets=a["targets"].duplicate();_schedule=schedule
    _end=dur
    return true
func advance_frames(delta: float) -> bool:
    if OS.get_environment("JN_O13_T8L7E2P_EXPLICIT_TEST")!="1":return fail_local()
    return super.advance_frames(delta)
