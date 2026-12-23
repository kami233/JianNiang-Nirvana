extends RefCounted
# Source stack data. Visual disappear/trigger are intents, not actual nodes.
const TYPES=["SSDisableAttack","SSDisableUseFaBao"]
const Fighter=preload("res://scripts/original_brain/original_fighter_state_stage93d6t6b.gd")
var _stacks: Dictionary={"SSDisableAttack":[],"SSDisableUseFaBao":[]}
var _events: Array=[]
func add(kind: String,id: int) -> bool:
    if kind not in TYPES or not Fighter.safe_int(id): return false
    var a: Array=_stacks[kind]
    if not a.is_empty(): _events.append({"kind":"disappear","id":a.back()})
    a.append(id)
    return true
func pop_count(kind: String,n: int) -> bool:
    if kind not in TYPES or n<0 or not Fighter.safe_int(n): return false
    var a: Array=_stacks[kind]
    for i in range(mini(n,a.size())): a.pop_back()
    return true
func ids(kind: String) -> Array:
    return _stacks.get(kind,[]).duplicate()
func snapshot() -> Dictionary:
    return {"stacks":_stacks.duplicate(true),"events":_events.duplicate(true)}
