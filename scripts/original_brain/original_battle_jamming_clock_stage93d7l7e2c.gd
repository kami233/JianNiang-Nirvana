extends RefCounted
# Local diagnostic root-event clock. No native StepValueTrack / receiver / audio claim.
const Composition=preload("res://scripts/original_brain/original_battle_jamming_composition_stage93d7l7e2b.gd")
var _page: WeakRef
var _ticket: int=-1
var _path: String=""
var _frame: float=0.0
var _cursor: int=0
var _schedule: Array=[]
var _trace: Array=[]
var _done: bool=false
var _fault: bool=false
var _single_receiver_key: String="6"
func begin_local(page: Control,ticket: int) -> bool:
    if _page!=null or not is_instance_valid(page) or OS.get_environment("JN_O13_T8L7E2C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8F_WRITE")!="0" or OS.get_environment("JN_O13_T8K4_WRITE")!="0":return false
    if page.get_meta("result_entry_route_k7","")!="REPORT_PREVIEW" or page.get_parent()==null or page.get_parent().get("_a5_ui_account")!=null or not page.call("allowed_order_f1",ticket,"OBSERVED"):return false
    var s: Dictionary=page.call("snapshot")
    if s["phase"]!="ACTIVE" or s["mode"]!="OBSERVED" or int(s["ticket"])!=ticket:return false
    var gear: int=Composition.current_gear_e2b(s)
    if OS.get_environment("JN_O13_T8L7E2S2B3C3B_EXPLICIT_TEST")=="1":
        if not page.has_method("jam1_gear_authorized_s2b3c3b") or not page.call("jam1_gear_authorized_s2b3c3b",ticket,gear):return false
    elif gear!=224411001:return false
    var a: Dictionary=s["clock"]["active"];var r: Dictionary=a["route"];var w: Dictionary=r["receiver_window"]
    if not str(r["cast"]).ends_with("/TLJamming_1") or r["root_clock_supported"] or not r["receiver_policy"].is_empty() or not a["policy"].is_empty() or a["targets"].is_empty():return false
    if float(w["fps"])!=30.0 or float(w["parent_duration"])!=150.0 or float(w["offset"])!=95.0 or float(w["duration"])!=434.0:return false
    if r["events"].size()!=3 or not a["seen_frames"].is_empty() or a["root_ended"]:return false
    var names: Array=["chenmo","hurt","kill"];var times: Array=[0.95,0.8,0.99];var schedule: Array=[];var at: float=0.0
    for i in range(3):
        var ev: Dictionary=r["events"][i]
        if ev["name"]!=names[i] or not is_equal_approx(float(ev["t"]),float(times[i])):return false
        at=maxf(at,float(times[i])*150.0)
        schedule.append({"name":names[i],"source_t":times[i],"frame":at})
    # Q2 subclasses keep their historical default marker witness; only this
    # variant-1 begin path acquires the single receiver from the active report.
    if page.has_method("mixed_gate_s3b3b") and page.call("mixed_gate_s3b3b"):
        var keys: Dictionary=Composition.geometry_keys_s4b2(s["clock"]["runtime"]["active"]["action"]["m_fighter_pos"],a["targets"],true)
        if keys.is_empty():return false
        _single_receiver_key=keys["receiver"]
    _page=weakref(page);_ticket=ticket;_path=str(r["cast"]);_schedule=schedule
    return true
func fail_local() -> bool:
    _fault=true;return false
func hp_local(page: Control) -> Dictionary:
    var hp: Dictionary={}
    for row in page.call("_runtime")["fighter"]["fighters"]:hp[str(int(row["data"]["m_pos"]))]=int(row["data"]["m_hp"])
    return hp
func advance_frames(delta: float) -> bool:
    if _page==null or _done or _fault or not is_finite(delta) or delta<=0.0 or delta>1.0:return false
    var page: Control=_page.get_ref() as Control
    if not is_instance_valid(page):return fail_local()
    var s: Dictionary=page.call("snapshot")
    if s["phase"]!="ACTIVE" or int(s["ticket"])!=_ticket or s["mode"]!="OBSERVED" or OS.get_environment("JN_O13_T8L7E2C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8F_WRITE")!="0" or OS.get_environment("JN_O13_T8K4_WRITE")!="0":return fail_local()
    var target: float=minf(_frame+delta,150.0)
    while _cursor<_schedule.size() and target>=float(_schedule[_cursor]["frame"]):
        var ev: Dictionary=_schedule[_cursor];var at: float=float(ev["frame"])
        if at>_frame and not page.call("tick_float_d",(at-_frame)/30.0):return fail_local()
        _frame=at
        var before: Dictionary=hp_local(page)
        if not page.call("root_order_f1",_ticket,_path,ev["source_t"],ev["name"]):return fail_local()
        var buffs: Dictionary=page.call("buff_report_g")["buffs"]
        _trace.append({"kind":"root","name":ev["name"],"source_t":ev["source_t"],"frame":at,"hp_before":before,"hp_after":hp_local(page),"marked":buffs.has(_single_receiver_key)})
        _cursor+=1
    if target>_frame and not page.call("tick_float_d",(target-_frame)/30.0):return fail_local()
    _frame=target
    if _frame>=150.0:
        if _cursor!=3 or not page.call("end_root_f1",_ticket,_path):return fail_local()
        _trace.append({"kind":"root_end","frame":150.0})
        if not page.call("finish_order_f1",_ticket):return fail_local()
        _trace.append({"kind":"finish","frame":150.0});_done=true
    return true
func report_local() -> Dictionary:
    return {"ticket":_ticket,"frame":_frame,"cursor":_cursor,"done":_done,"fault":_fault,"trace":_trace.duplicate(true),"native_order_certified":false,"native_receiver_end_certified":false,"visual_sync_certified":false,"audio_playback_certified":false,"settlement_authorized":false}
