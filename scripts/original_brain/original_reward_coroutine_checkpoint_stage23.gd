extends RefCounted

# No coroutine starts; this stage model prevents receipt/queued from being
# mistaken for applied inventory or durable grant confirmation.
const RecordScript = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const RouterScript = preload("res://scripts/original_brain/original_reward_model_route_gate_stage23.gd")
var _router: RefCounted = RouterScript.new()
var _record: RefCounted = null
var _opened: bool = false
var _session_token: int = 0
var _plan: Dictionary = {}
var _history: Array = []
var _stage: String = "CLOSED"

func open_rehearsal(record: RefCounted) -> bool:
    if _opened or record == null or record.get_script() != RecordScript:
        return false
    if bool(record.call("is_packet_bound")) or record.get("m_info") != null or not bool(_router.call("contract_valid")):
        return false
    _opened = true
    _record = record
    _stage = "READY"
    return true

func receive_confirmed_buy_reply(token: int, packet: Dictionary) -> Dictionary:
    if not _opened or _record == null or _record.get("m_info") != null or bool(_record.call("is_packet_bound")):
        return {"ok": false, "reason": "PLAYER_OR_REHEARSAL_FORBIDDEN"}
    if _stage != "READY" or token <= _session_token:
        return {"ok": false, "reason": "DUPLICATE_OR_STALE_BUY_CONFIRMATION"}
    var proposed: Dictionary = _router.call("plan_reply", packet)
    if not bool(proposed.get("ok", false)):
        return proposed
    _session_token = token
    _plan = proposed.duplicate(true)
    _stage = "COROUTINE_INTENT_ONLY"
    _history.append({"kind": "BUY_REPLY_PARSED", "token": token, "count": proposed["source_reply_count"]})
    _history.append({"kind": "GAIN_ITEM_BATCH_START_COROUTINE_INTENT", "token": token, "executed": false})
    _history.append({"kind": "REWARD_PERSISTENCE_UNPROVEN", "token": token, "all_models_mutated": false})
    return {"ok": true, "stage": _stage, "receipt_acknowledged": true, "coroutine_scheduled_in_original": true,
        "coroutine_started_here": false, "rewards_applied": false, "reward_count": proposed["source_reply_count"]}

func planned_routes() -> Array:
    return (_plan.get("routes", []) as Array).duplicate(true)

func history() -> Array:
    return _history.duplicate(true)

func stage() -> String:
    return _stage

func rewards_fully_applied() -> bool:
    return false

func can_complete_real_award() -> bool:
    return false

func close_rehearsal() -> void:
    _record = null
    _opened = false
    _plan.clear()
    _stage = "CLOSED"
