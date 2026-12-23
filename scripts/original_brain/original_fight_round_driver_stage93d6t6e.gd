extends RefCounted
# One detached report/session. Never invokes SCFight.Settling or player writes.
const Observer=preload("res://scripts/original_brain/original_skill_observer_stage93d6t6d1.gd")
const Norm=preload("res://scripts/original_brain/original_fight_normalization_stage93d6t6b.gd")
const Skill=preload("res://scripts/original_brain/original_skill_callback_stage93d6t6c.gd")
const Fighter=preload("res://scripts/original_brain/original_fighter_state_stage93d6t6b.gd")
var _clock: RefCounted=Observer.new()
var _report: Dictionary={}
var _config: Dictionary={}
var _phase: String="NEW"
var _round: int=0
var _action: int=0
var _ticket: int=0
var _mode: String=""
var _trace: Array=[]
var _blocked: String=""
func prepare(report: Dictionary,config: Dictionary) -> bool:
    if _phase!="NEW": return false
    for group in ["Cards","Fabaos"]:
        if not config.get(group) is Dictionary: return false
        for k in config[group]:
            if not Fighter.safe_int(config[group][k]): return false
    var normalized: Dictionary=Norm.normalize(report)
    if normalized.is_empty() or not _clock.call("prepare",report): return false
    _report=normalized;_config=config.duplicate(true);_phase="INTRO";return true
func _record(kind: String,extra: Dictionary={}) -> void:
    var r: Dictionary={"kind":kind,"round":_round,"action":_action};r.merge(extra,true);_trace.append(r)
func _stop(reason: String) -> bool:
    _blocked=reason;_phase="BLOCKED";_record("blocked",{"reason":reason});return false
func _countdowns() -> Dictionary:
    var runtime: Dictionary=_clock.call("snapshot")["runtime"]
    var values: Dictionary={}
    for row in runtime["fighter"]["fighters"]:
        var pos: String=str(int(row["data"]["m_pos"]))
        if runtime["dead"][pos]: continue
        var i: int=int(row.get("index",0));var value: Variant=null
        if i>0: value=int(row["data"]["m_fabaos"][i-1]["m_round"])+1-_round
        values[pos]=value
    return values
func acknowledge_intro() -> bool:
    if _phase!="INTRO": return false
    _record("intro_end");_phase="ROUND_READY";return true
func step() -> bool:
    var rounds: Array=_report.get("m_rounds",[])
    match _phase:
        "ROUND_READY":
            if _round>=rounds.size():
                _phase="TAIL";_record("tail_wait",{"seconds":1.2});return true
            _round+=1;_action=0;_record("round_begin",{"label":str(_round)+"/30","countdowns":_countdowns()});_phase="ACTION_READY";return true
        "ACTION_READY":
            var actions: Array=rounds[_round-1]
            if _action>=actions.size():
                _record("round_end");_phase="ROUND_READY";return true
            var a: Dictionary=actions[_action];var typ: int=int(a["m_action_type"]);var pos: int=int(a["m_fighter_pos"])
            if Skill.route(typ).is_empty():
                _action+=1;_record("action_skipped",{"type":typ,"pos":pos});return true
            var caster: Dictionary=_clock.call("fighter_at",pos)
            if caster.is_empty(): return _stop("MISSING_CASTER")
            var rt: Dictionary=_clock.call("snapshot")["runtime"]
            var bp: Dictionary=Skill.plan(a,"begin",rt["stacks"][str(pos)]["stacks"][Skill.status_type(typ)])
            if bp.is_empty(): return _stop("INVALID_BEGIN")
            var skip: bool=bp["killed"] or not a["m_action_data"].has("m_effects")
            var att: Variant=null
            if not skip:
                var group: String="Cards" if typ==2 else "Fabaos"
                var cid: int=int(caster["data"]["m_card_id"])
                if typ!=2:
                    var index: int=int(caster.get("index",0))
                    if index<=0: return _stop("MISSING_CURRENT_GEAR")
                    cid=int(caster["data"]["m_fabaos"][index-1]["m_fabao_id"])
                if not _config[group].has(str(cid)): return _stop("CONFIG_NOT_ADMITTED")
                att=_config[group][str(cid)]
            var route: Dictionary=Observer.route(typ,att)
            if route.is_empty(): return _stop("NO_ROUTE")
            _mode="SKIP" if skip else "CLOCK" if route["root_clock_supported"] else "OBSERVED" if Observer.observer_eligible(route) else "BLOCKED"
            if _mode=="BLOCKED": return _stop("ROUTE_FENCED")
            var ok: bool=_clock.call("begin_observed" if _mode=="OBSERVED" else "begin",_round-1,_action,att)
            if not ok: return _stop("BEGIN_REJECTED")
            _ticket=int(_clock.call("snapshot")["ticket"]);_phase="ACTIVE";_record("action_begin",{"index":_action+1,"type":typ,"pos":pos,"variant":route["variant"],"mode":_mode,"ticket":_ticket});return true
    return false
func advance(ticket: int,progress: float) -> bool:
    return _phase=="ACTIVE" and _mode=="CLOCK" and ticket==_ticket and bool(_clock.call("advance",ticket,progress))
func observe_root(ticket: int,path: String,t: float,name: String) -> bool:
    return _phase=="ACTIVE" and _mode=="OBSERVED" and ticket==_ticket and bool(_clock.call("observe_root",ticket,path,t,name))
func observe_root_end(ticket: int,path: String) -> bool:
    return _phase=="ACTIVE" and _mode=="OBSERVED" and ticket==_ticket and bool(_clock.call("observe_root_end",ticket,path))
func receiver_enter(ticket: int,i: int,path: String,node: String,handler: String) -> bool:
    return _phase=="ACTIVE" and _mode=="OBSERVED" and ticket==_ticket and bool(_clock.call("observe_receiver_enter",ticket,i,path,node,handler))
func receiver_leave(ticket: int,i: int,path: String,node: String,handler: String) -> bool:
    return _phase=="ACTIVE" and _mode!="SKIP" and ticket==_ticket and bool(_clock.call("receiver_leave",ticket,i,path,node,handler))
func finish(ticket: int) -> bool:
    if _phase!="ACTIVE" or ticket!=_ticket or not _clock.call("finish_observed",ticket): return false
    _action+=1;_record("action_end",{"ticket":ticket});_phase="ACTION_READY";_mode="";return true
func acknowledge_tail(seconds: float) -> bool:
    if _phase!="TAIL" or not is_finite(seconds) or seconds<1.2: return false
    _phase="PLAYBACK_COMPLETE";_record("playback_complete");return true
func snapshot() -> Dictionary:
    return {"phase":_phase,"round":_round,"action":_action,"ticket":_ticket,"mode":_mode,"blocked":_blocked,"trace":_trace.duplicate(true),"clock":_clock.call("snapshot") if _phase!="NEW" else {},"settlement_authorized":false}
