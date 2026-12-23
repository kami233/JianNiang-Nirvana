extends "res://scripts/original_brain/original_skill_timeline_stage93d6t6d.gd"
# Explicit observed dispatch only. No inference of native StepValueTrack order.
static func observer_eligible(r: Dictionary) -> bool:
    if r.is_empty() or r.get("root_clock_supported",true): return false
    var issues: Array=r.get("issues",[])
    if not issues.has("NON_STRICT_FRAME_ORDER"): return false
    for issue in issues:
        if issue not in ["NON_STRICT_FRAME_ORDER","RECEIVER_WINDOW_OVERRUN","RECEIVER_LIFECYCLE_OBSERVATION_REQUIRED"]: return false
    return true

# GetDuration() inputs are measured/supplied by the caller. A missing XML
# duration is NOT silently treated as zero; actual engine scaling not simulated.
static func attachment_plan(action_type: int, att_type: Variant, durations: Array) -> Dictionary:
    var r: Dictionary=route(action_type,att_type)
    if r.is_empty() or r.get("issues",[]).has("MISSING_DIRECT_XML"): return {}
    var w: Dictionary=r.get("receiver_window",{})
    if w.is_empty() or not str(w.get("duration","")).is_valid_float(): return {}
    var rd: float=float(w["duration"])
    if not is_finite(rd) or rd<0.0: return {}
    var entries: Array=[]
    for i in range(durations.size()):
        var raw: Variant=durations[i]
        if not (raw is float or raw is int) or not is_finite(float(raw)): return {}
        entries.append({"index":i+1,"path":r["receiver"],"before":float(raw),"method":"ScaleWithDuration" if float(raw)>0.0 else "SetDuration","duration":rd})
    return {"entries":entries,"window":w.duplicate(true),"overrun_unresolved":r["issues"].has("RECEIVER_WINDOW_OVERRUN")}

func begin_observed(round_idx: int,action_idx: int,att_type: Variant=null) -> bool:
    if not _ready or _fault or not _active.is_empty(): return false
    var rounds: Array=_report["m_rounds"]
    if round_idx<0 or round_idx>=rounds.size() or action_idx<0 or action_idx>=rounds[round_idx].size(): return false
    var a: Dictionary=rounds[round_idx][action_idx]
    var typ: int=int(a["m_action_type"]);var pos: int=int(a["m_fighter_pos"])
    var caster: Dictionary=fighter_at(pos)
    if caster.is_empty(): return false
    var r: Dictionary=route(typ,att_type)
    if not observer_eligible(r): return false
    var bp: Dictionary=Skill.plan(a,"begin",_runtime.call("snapshot")["stacks"][str(pos)]["stacks"][Skill.status_type(typ)])
    if r.is_empty() or bp.is_empty(): return false
    var skip: bool=bp["killed"] or not a["m_action_data"].has("m_effects")
    var targets: Array=[];var gid: Variant=null
    var events: Array=[];var policy: Dictionary={}
    if not skip:
        if not observer_eligible(r): return false
        events=r["events"];policy=r["receiver_policy"]
        var effects: Variant=a["m_action_data"].get("m_effects")
        if not effects is Array: return false
        for e in effects:
            if not e is Dictionary or not Skill.valid_pos(e.get("m_defender_pos")) or not Fighter.safe_int(e.get("m_type")): return false
            var target: int=int(e["m_defender_pos"])
            if fighter_at(target).is_empty(): return false
            targets.append(target)
        for e in events:
            if Skill.plan(a,e["name"]).is_empty(): return false
        if Skill.plan(a,"end").is_empty(): return false
        if not policy.is_empty() and not targets.is_empty():
            # SkillStatus.InitFromAction uses the current equipment ID before PlayEnd.
            if not caster.has("index") or int(caster["index"])<=0 or int(caster["index"])>caster["data"]["m_fabaos"].size(): return false
            gid=int(caster["data"]["m_fabaos"][int(caster["index"])-1]["m_fabao_id"])
            if not Fighter.safe_int(gid): return false
    if not _runtime.call("begin_action",round_idx,action_idx): return false
    _serial+=1
    _active={"ticket":_serial,"consumer_serial":int(_runtime.call("snapshot")["serial"]),"route":r,"events":events,"policy":policy,"targets":targets,"gear_id":gid,"received":[],"cursor":0,"progress":0.0,"skip":skip}
    _active["observation_mode"]=true
    _active["seen_frames"]=[]
    _active["root_ended"]=false
    _active["receiver_entered"]=[]
    return true

func advance(ticket: int,progress: float) -> bool:
    if _active.get("observation_mode",false): return false
    return super.advance(ticket,progress)

func observe_root(ticket: int,path: String,frame_t: float,name: String) -> bool:
    if not _active.get("observation_mode",false) or _fault or _active["skip"] or _active["root_ended"] or ticket!=int(_active["ticket"]) or path!=_active["route"]["cast"] or not is_finite(frame_t): return false
    # frame_t is the source frame identity supplied by the observer adapter,
    # not a claim about the native callback's raw time unit.
    var events: Array=_active["events"]
    var match_index: int=-1
    for i in range(events.size()):
        if events[i]["name"]==name and is_equal_approx(float(events[i]["t"]),frame_t):
            if match_index!=-1: return false
            match_index=i
    if match_index<0 or _active["seen_frames"].has(match_index): return false
    if not _runtime.call("event",name,int(_active["consumer_serial"])):
        _fault=true;return false
    _active["seen_frames"].append(match_index)
    _active["cursor"]=int(_active["cursor"])+1
    _notices.append({"kind":"observed_root_event","ticket":ticket,"name":name,"t":events[match_index]["t"],"source_index":match_index})
    return true

func observe_root_end(ticket: int,path: String) -> bool:
    if not _active.get("observation_mode",false) or _fault or _active["skip"] or ticket!=int(_active["ticket"]) or path!=_active["route"]["cast"] or _active["root_ended"] or _active["seen_frames"].size()!=_active["events"].size(): return false
    _active["root_ended"]=true;_active["progress"]=1.0
    return true

func observe_receiver_enter(ticket: int,receiver_index: int,path: String,node: String,handler: String) -> bool:
    if not _active.get("observation_mode",false) or _fault or _active["skip"] or ticket!=int(_active["ticket"]): return false
    var p: Dictionary=_active["policy"]
    if p.is_empty() or path!=_active["route"]["receiver"] or node!=p["node"] or handler!=p["handler"] or receiver_index<1 or receiver_index>_active["targets"].size() or _active["receiver_entered"].has(receiver_index): return false
    _active["receiver_entered"].append(receiver_index)
    return true

func receiver_leave(ticket: int,receiver_index: int,path: String,node: String,handler: String) -> bool:
    if _active.get("observation_mode",false) and not _active["receiver_entered"].has(receiver_index): return false
    return super.receiver_leave(ticket,receiver_index,path,node,handler)

func finish_observed(ticket: int) -> bool:
    if _active.get("observation_mode",false) and not _active["skip"] and not _active["root_ended"]: return false
    return super.finish_observed(ticket)
