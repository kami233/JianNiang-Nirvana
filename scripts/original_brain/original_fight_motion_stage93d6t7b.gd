extends "res://scripts/original_brain/original_fight_page_stage93d6t7a.gd"
# Source-keyframe presentation subset; no native Cocos rotationX/Y, water atlas,
# Chuji clipping, sound or full sink effect certification. Never writes assets/state.
var _motion: Dictionary={}
var _docs: Dictionary={}
var _slots: Dictionary={}
var _clock_on: bool=false
var _intro_time: float=0.0
var _intro_end: float=0.0
var _phase_b: String="NEW"
var _action_time: float=0.0
var _action_ticket: int=0
var _tail: float=0.0
var _hp_accum: float=0.0
var _events_b: Array=[]
var _elapsed: float=0.0
var _fault_b: String=""

func sample_b(frames: Array,t: float) -> Variant:
    if frames.is_empty(): return 0.0
    if t<=float(frames[0][0]): return frames[0][1]
    for i in range(1,frames.size()):
        if t<=float(frames[i][0]):
            var a: Array=frames[i-1];var b: Array=frames[i];var p: float=(t-float(a[0]))/(float(b[0])-float(a[0]))
            if a[1] is Array:
                var v: Array=[]
                for j in range(a[1].size()): v.append(lerpf(float(a[1][j]),float(b[1][j]),p))
                return v
            return lerpf(float(a[1]),float(b[1]),p)
    return frames.back()[1]
func track_b(d: Dictionary,k: String,t: float) -> float:
    return float(sample_b(d["tracks"].get(k,[]),t))
func configure_motion_b(m: Dictionary,docs: Dictionary) -> bool:
    if not _prepared or _phase_b!="NEW" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1": return false
    for k in ["TLFightInit_1","TLFightInit_2","TLFightInit_3","TLFightInit_4","TLFightInit_5","TLFightInit_6","TLMonsterInit","TLIdle","TLHitColored"]:
        if not m.has(k): return false
    _motion=m.duplicate(true);_docs=docs.duplicate(true)
    var ally: Array=[];var enemy: Array=[]
    for i in range(12):
        if not _bars.has(str(i)): continue
        if i<6: ally.append(i)
        else: enemy.append(i)
    for i in range(maxi(ally.size(),enemy.size())):
        for side in [ally,enemy]:
            if i>=side.size(): continue
            var pos: int=int(side[i]);var key: String=str(pos);var name_b: String="TLFightInit_"+str(pos+1) if pos<6 else "TLMonsterInit"
            var d: Dictionary=_motion[name_b];var start: float=float(i)/6.0;var end: float=start+float(d["duration"])/float(d["fps"])
            var cell: Control=_cells[key];var row: Dictionary=_row_b(key)
            _slots[key]={"start":start,"end":end,"name":name_b,"base_scale":cell.scale.x,"hp":int(row["data"]["m_hp"]),"hurt_age":-1.0,"dead_age":-1.0,"launched":false,"hidden":false}
            _intro_end=maxf(_intro_end,end);cell.hide()
    _phase_b="ENTRY_MOTION";return true
func _row_b(key: String) -> Dictionary:
    for row in _runtime()["fighter"]["fighters"]:
        if str(int(row["data"]["m_pos"]))==key: return row
    return {}
func _record_b(kind: String,extra: Dictionary={}) -> void:
    var r: Dictionary={"kind":kind,"time":_elapsed};r.merge(extra,true);_events_b.append(r)
func _fail_b(reason: String) -> void:
    _fault_b=reason;_phase_b="BLOCKED";_clock_on=false;_record_b("blocked",{"reason":reason})
func enable_clock_b(value: bool) -> bool:
    if _phase_b in ["NEW","BLOCKED","COMPLETE"]: return false
    _clock_on=value;return true
func _process(delta: float) -> void:
    if _clock_on: advance_motion_b(minf(delta,1.0/60.0))
func _pose_b(key: String) -> void:
    var s: Dictionary=_slots[key];var cell: Control=_cells[key];var d: Dictionary=_motion[s["name"]];var base: float=float(s["base_scale"])
    var stand: Vector2=cell.get_meta("standPos")-Vector2(66,80)
    if _intro_time<float(s["start"]): return
    if not s["launched"]:
        s["launched"]=true;cell.show();_record_b("entry_launch",{"pos":int(key),"source":s["name"],"scheduled":s["start"]})
    if _intro_time<float(s["end"]):
        var frame: float=(_intro_time-float(s["start"]))*float(d["fps"])
        cell.position=stand+Vector2(track_b(d,"NodePosX",frame),-track_b(d,"NodePosY",frame))
        cell.scale=Vector2(base+track_b(d,"NodeScaleX",frame),base+track_b(d,"NodeScaleY",frame))
        # Independent Cocos X/Y rotation retained in witness, not conflated with Godot rotation.
        cell.set_meta("source_rotation_xy",[track_b(d,"NodeRotationX",frame),track_b(d,"NodeRotationY",frame)])
    else:
        cell.position=stand;cell.set_meta("source_rotation_xy",[0.0,0.0])
        var idle_frame: float=fposmod((_intro_time-float(s["end"]))*24.0,50.0)
        var idle: float=track_b(_motion["TLIdle"],"NodeScale",idle_frame)
        cell.scale=Vector2.ONE*(base+idle)
func _present_changes_b() -> void:
    var rt: Dictionary=_runtime()
    for key in _slots:
        var s: Dictionary=_slots[key];var row: Dictionary=_row_b(key);var hp: int=int(row["data"]["m_hp"])
        if hp<int(s["hp"]):
            s["hurt_age"]=0.0;_record_b("hurt_tint",{"pos":int(key),"from":s["hp"],"to":hp})
        s["hp"]=hp
        if rt["dead"][key] and float(s["dead_age"])<0.0:
            s["dead_age"]=0.0;_record_b("death_begin",{"pos":int(key)})
func _effects_b(dt: float) -> void:
    for key in _slots:
        var s: Dictionary=_slots[key];var cell: Control=_cells[key]
        if float(s["hurt_age"])>=0.0:
            s["hurt_age"]=float(s["hurt_age"])+dt
            var frame: float=minf(float(s["hurt_age"])*24.0,7.0)
            var v: Array=sample_b(_motion["TLHitColored"]["tracks"]["NodeColor"],frame)
            var c:=Color(clampf(1.0+float(v[0])/255.0,0,1),clampf(1.0+float(v[1])/255.0,0,1),clampf(1.0+float(v[2])/255.0,0,1),1)
            for id in ["idColor","idHeadImage"]: (cell.get_node(id) as CanvasItem).self_modulate=c
            if frame>=7.0: s["hurt_age"]=-1.0
        if float(s["dead_age"])>=0.0 and not s["hidden"]:
            s["dead_age"]=float(s["dead_age"])+dt
            if float(s["dead_age"])>=0.06:
                s["hidden"]=true;cell.hide();_record_b("death_hide",{"pos":int(key),"age":s["dead_age"]})
func start_replay_b() -> bool:
    # Deliberate preview authorization: not a claim that TLChuji completed.
    if _phase_b!="ENTRY_READY" or not preview_intro(): return false
    _phase_b="REPLAY";_record_b("explicit_preview_intro_ack");return true
func _replay_b(dt: float) -> void:
    var s: Dictionary=snapshot();var phase: String=s["phase"]
    if phase=="TAIL":
        _tail+=dt
        if _tail>=1.2:
            if not preview_tail(_tail): _fail_b("TAIL_REJECTED");return
            _phase_b="COMPLETE";_record_b("playback_complete");_clock_on=false
        return
    if phase in ["ROUND_READY","ACTION_READY"]:
        if not preview_step(): _fail_b("STEP_REJECTED")
        return
    if phase!="ACTIVE": _fail_b("UNEXPECTED_PHASE");return
    var active: Dictionary=s["clock"]["active"];var ticket: int=int(s["ticket"])
    if ticket!=_action_ticket:
        _action_ticket=ticket;_action_time=0.0
    if s["mode"]=="SKIP":
        if not _driver.call("finish",ticket): _fail_b("SKIP_REJECTED")
        else: _refresh(false);_present_changes_b()
        return
    if s["mode"]!="CLOCK" or not active["policy"].is_empty(): _fail_b("OBSERVATION_REQUIRED");return
    var doc: Dictionary=_docs.get(str(active["route"]["cast"]),{})
    if doc.is_empty() or not str(doc["root"].get("duration","")).is_valid_float() or not str(doc["fps"]).is_valid_float(): _fail_b("DURATION_MISSING");return
    var duration: float=float(doc["root"]["duration"])/float(doc["fps"])
    if duration<=0.0: _fail_b("DURATION_INVALID");return
    _action_time+=dt
    if not preview_advance(ticket,minf(_action_time/duration,1.0)): _fail_b("ADVANCE_REJECTED");return
    _present_changes_b()
    if _action_time>=duration:
        if not _driver.call("finish",ticket): _fail_b("FINISH_REJECTED");return
        _refresh(false);_present_changes_b();_record_b("logical_action_end",{"ticket":ticket,"duration":duration})
func advance_motion_b(dt: float) -> bool:
    if _phase_b in ["NEW","BLOCKED","COMPLETE"] or not is_finite(dt) or dt<0.0 or dt>0.25: return false
    _elapsed+=dt;_intro_time+=dt
    for key in _slots:
        if not _slots[key]["hidden"]: _pose_b(key)
    _effects_b(dt)
    _hp_accum+=dt
    while _hp_accum>=0.01:
        tick_hp();_hp_accum-=0.01
    if _phase_b=="ENTRY_MOTION" and _intro_time>=_intro_end:
        _phase_b="ENTRY_READY";_record_b("entry_motion_end")
    elif _phase_b=="REPLAY": _replay_b(dt)
    return _phase_b!="BLOCKED"
func motion_report_b() -> Dictionary:
    var poses: Dictionary={}
    for key in _slots:
        var cell: Control=_cells[key];var tint: Color=(cell.get_node("idHeadImage") as CanvasItem).self_modulate
        poses[key]={"position":[cell.position.x,cell.position.y],"stand":[cell.get_meta("standPos").x-66,cell.get_meta("standPos").y-80],"scale":[cell.scale.x,cell.scale.y],"visible":cell.visible,"tint":[tint.r,tint.g,tint.b],"source_rotation_xy":cell.get_meta("source_rotation_xy",[0,0]),"state":_slots[key].duplicate(true)}
    return {"phase":_phase_b,"elapsed":_elapsed,"intro_end":_intro_end,"clock_on":_clock_on,"events":_events_b.duplicate(true),"poses":poses,"fault":_fault_b,"driver":snapshot(),"settlement_authorized":false}
