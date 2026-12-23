extends RefCounted
# Local diagnostic scheduler. Not Cocos StepValueTrack or native Receiver certification.
var _page: WeakRef
var _ticket: int=0
var _frame: float=0.0
var _duration: float=0.0
var _end: float=0.0
var _cursor: int=0
var _schedule: Array=[]
var _trace: Array=[]
var _route: Dictionary={}
var _targets: Array=[]
var _root_done: bool=false
var _done: bool=false
var _fault: bool=false
func begin_local(page: Control,ticket: int) -> bool:
    if OS.get_environment("JN_O13_T8L7D2_EXPLICIT_TEST")!="1" or _page!=null or not is_instance_valid(page):return false
    var s: Dictionary=page.call("snapshot")
    if s["phase"]!="ACTIVE" or s["mode"]!="OBSERVED" or int(s["ticket"])!=ticket:return false
    var a: Dictionary=s["clock"]["active"];var r: Dictionary=a["route"]
    var typ: int=int(s["clock"]["runtime"]["active"]["action"]["m_action_type"])
    if typ not in [10,11] or int(r["variant"])!=4 or r["root_clock_supported"] or a["targets"].is_empty():return false
    var w: Dictionary=r["receiver_window"]
    var dur: float=float(w["parent_duration"]);var fps: float=float(w["fps"])
    if fps!=30.0 or dur!=(150.0 if typ==11 else 145.0):return false
    var names: Array=["dingshen" if typ==11 else "pojia","hurt","kill"]
    var frames: Array=[0.96,0.95,0.99]
    if r["events"].size()!=3:return false
    var schedule: Array=[];var at: float=0.0
    for i in range(3):
        var ev: Dictionary=r["events"][i]
        if ev["name"]!=names[i] or not is_equal_approx(float(ev["t"]),float(frames[i])):return false
        at=maxf(at,float(ev["t"])*dur)
        schedule.append({"name":ev["name"],"source_t":float(ev["t"]),"frame":at})
    if typ==11 and (r["receiver_policy"].get("handler","")!="EffectStatusChanged" or float(w["offset"])!=132.0 or float(w["duration"])!=334.0):return false
    if typ==10 and (not r["receiver_policy"].is_empty() or float(w["offset"])!=120.0 or float(w["duration"])!=335.0):return false
    if not page.call("begin_art_f2",ticket) or not page.call("sample_art_f2",ticket,0.0):return false
    _page=weakref(page);_ticket=ticket;_duration=dur;_route=r.duplicate(true);_targets=a["targets"].duplicate();_schedule=schedule
    # Only a route with a logical receiver callback waits for the extended window.
    # Root art is clipped by existing sampler; receiver visual tail is NOT certified.
    _end=maxf(dur,float(w["offset"])+float(w["duration"])) if not r["receiver_policy"].is_empty() else dur
    return true
func fail_local() -> bool:
    _fault=true;return false
func advance_frames(delta: float) -> bool:
    if _page==null or _done or _fault or not is_finite(delta) or delta<=0.0 or delta>1.0:return false
    var page: Control=_page.get_ref() as Control
    if not is_instance_valid(page):return fail_local()
    var s: Dictionary=page.call("snapshot")
    if s["phase"]!="ACTIVE" or int(s["ticket"])!=_ticket:return fail_local()
    var target: float=minf(_frame+delta,_end)
    if not page.call("tick_float_d",(target-_frame)/30.0):return fail_local()
    _frame=target
    if not _root_done:
        if not page.call("sample_art_f2",_ticket,minf(_frame,_duration)):return fail_local()
        while _cursor<_schedule.size() and _frame>=float(_schedule[_cursor]["frame"]):
            var ev: Dictionary=_schedule[_cursor]
            if not page.call("root_order_f1",_ticket,_route["cast"],ev["source_t"],ev["name"]):return fail_local()
            _trace.append({"kind":"root","name":ev["name"],"source_t":ev["source_t"],"frame":ev["frame"]});_cursor+=1
        if _frame>=_duration:
            if _cursor!=3 or not page.call("end_root_f1",_ticket,_route["cast"]):return fail_local()
            _root_done=true;_trace.append({"kind":"root_end","frame":_duration})
            var p: Dictionary=_route["receiver_policy"]
            if not p.is_empty():
                for i in range(1,_targets.size()+1):
                    if not page.call("enter_order_f1",_ticket,i,_route["receiver"],p["node"],p["handler"]):return fail_local()
                    _trace.append({"kind":"enter","index":i,"frame":_duration})
    if _frame>=_end:
        var p: Dictionary=_route["receiver_policy"]
        if not p.is_empty():
            for i in range(1,_targets.size()+1):
                if not page.call("leave_order_f1",_ticket,i,_route["receiver"],p["node"],p["handler"]):return fail_local()
                _trace.append({"kind":"leave","index":i,"frame":_end})
        if not page.call("finish_order_f1",_ticket):return fail_local()
        _trace.append({"kind":"finish","frame":_end});_done=true
    return true
func report_local() -> Dictionary:
    return {"ticket":_ticket,"frame":_frame,"duration":_duration,"end":_end,"cursor":_cursor,"root_done":_root_done,"done":_done,"fault":_fault,"trace":_trace.duplicate(true),"native_receiver_end_certified":false,"native_order_certified":false,"settlement_authorized":false}
