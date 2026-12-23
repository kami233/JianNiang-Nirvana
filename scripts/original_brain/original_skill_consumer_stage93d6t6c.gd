extends RefCounted
# Owns a detached T6B runtime, no player, UI, timer, network or ledger.
const Norm=preload("res://scripts/original_brain/original_fight_normalization_stage93d6t6b.gd")
const Skill=preload("res://scripts/original_brain/original_skill_callback_stage93d6t6c.gd")
const Stack=preload("res://scripts/original_brain/original_skill_status_stack_stage93d6t6c.gd")
var _norm: RefCounted=Norm.new()
var _stacks: Dictionary={}
var _dead: Dictionary={}
var _events: Array=[]
var _active: Dictionary={}
var _cursor: int=0
func prepare(report: Dictionary) -> bool:
    var candidate: RefCounted=Norm.new()
    if not candidate.call("prepare",report): return false
    _norm=candidate;_stacks.clear();_dead.clear();_events.clear();_active.clear()
    for row in _norm.call("snapshot")["fighters"]:
        var pos: int=int(row["data"]["m_pos"])
        _stacks[pos]=Stack.new();_dead[pos]=false
    return true
func add_status(pos: int,kind: String,id: int) -> bool:
    # Caller must supply a receiver callback; no guessed status from action id.
    if not _stacks.has(pos): return false
    return bool(_stacks[pos].call("add",kind,id))
func _apply(ops: Array,typ: int) -> bool:
    # plan() has validated all command fields before publication.
    for cmd in ops:
        var pos: int=int(cmd["pos"])
        var f: RefCounted=_norm.call("fighter_at",pos) as RefCounted
        if f==null: continue # original SkillAction wrappers ignore missing Fighter
        match str(cmd["kind"]):
            "hp":
                if not f.call("change_hp",int(cmd["value"])): return false
            "max_hp":
                if not f.call("change_max_hp",int(cmd["value"])): return false
            "finish_gear":
                if not f.call("finish_fabao_action"): return false
            "death": _dead[pos]=true
            "status_pop":
                if not _stacks[pos].call("pop_count",Skill.status_type(typ),int(cmd["value"])): return false
        _events.append(cmd.duplicate(true))
    return true
func begin_action(round_index: int,action_index: int) -> bool:
    if not _active.is_empty(): return false
    var rounds: Array=_norm.call("normalized_report").get("m_rounds",[])
    if round_index<0 or round_index>=rounds.size() or action_index<0 or action_index>=rounds[round_index].size(): return false
    var a: Dictionary=rounds[round_index][action_index]
    var pos: int=int(a["m_fighter_pos"]);var typ: int=int(a["m_action_type"])
    if not _stacks.has(pos) or Skill.route(typ).is_empty(): return false
    var ids: Array=_stacks[pos].call("ids",Skill.status_type(typ))
    var p: Dictionary=Skill.plan(a,"begin",ids)
    if p.is_empty() or not _apply(p["ops"],typ): return false
    _cursor+=1
    _active={"action":a,"killed":p["killed"],"trigger_num":p["trigger_num"],"has_effects":a["m_action_data"].has("m_effects"),"serial":_cursor}
    return true
func event(name: String,serial: int) -> bool:
    if _active.is_empty() or serial!=int(_active["serial"]) or _active["killed"] or not _active["has_effects"] or name in ["begin","end"]: return false
    var a: Dictionary=_active["action"]
    var p: Dictionary=Skill.plan(a,name)
    return not p.is_empty() and _apply(p["ops"],int(a["m_action_type"]))
func finish_action(serial: int) -> bool:
    if _active.is_empty() or serial!=int(_active["serial"]): return false
    if not _active["killed"] and _active["has_effects"]:
        var a: Dictionary=_active["action"]
        var p: Dictionary=Skill.plan(a,"end")
        if p.is_empty() or not _apply(p["ops"],int(a["m_action_type"])): return false
    _active.clear();return true
func snapshot() -> Dictionary:
    var stacks: Dictionary={};var dead: Dictionary={}
    for pos in _stacks:
        stacks[str(pos)]=_stacks[pos].call("snapshot");dead[str(pos)]=_dead[pos]
    return {"fighter":_norm.call("snapshot"),"stacks":stacks,"dead":dead,"events":_events.duplicate(true),"active":_active.duplicate(true),"serial":_cursor}
