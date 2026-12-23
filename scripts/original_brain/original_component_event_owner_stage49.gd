extends "res://scripts/original_brain/original_master_repair_lifecycle_stage48.gd"

# Private activation-listener subset, NOT execution of original component tree.
# A8M tokens are scoped to their dispatcher; do not pass them across owners.
const OWNER_CONTRACT = "res://legacy_ui/original_brain/A10I_COMPONENT_EVENT_OWNER_SOURCE_CONTRACT.json"
const RESET_EVENT = "Event_ResetPoint_Enter"
const DISCONNECT_EVENT = "Event_Main_Disconnected"
var _owner_buses: Dictionary = {}
var _routes: Array = []
var _task_types: Dictionary = {}
var _leases: Array = []
var _owner_trace: Array = []
var _callback_trace: Array = []
var _owner_phase: String = "UNCONFIGURED"

func prepare_repair_fixture(packet: Dictionary, option_speed: int = 1, account_failure: bool = false) -> bool:
    if _phase != "UNCONFIGURED": return _fail("PREPARE_ONCE_ONLY")
    var c: Variant = JSON.parse_string(FileAccess.get_file_as_string(OWNER_CONTRACT))
    if not (c is Dictionary) or c.get("stage") != "A10I" or c.get("master_blocked") != 14 or c.get("activation_allowed") != false or c.get("listener_routes", []).size() != 11 or c.get("task_types", {}).size() != 9:
        return _preflight_fail("OWNER_CONTRACT")
    if not super.prepare_repair_fixture(packet, option_speed, account_failure): return false
    _routes = c["listener_routes"]
    _task_types = c["task_types"]
    for key in ["GBaseInfo", "GMaster", "Model.DBLogin.s_instance", "GIconList", "GSociatyInfo", "GFightCounter", "GTask", "GActive"]:
        _owner_buses[key] = Bus.new()
    _owner_phase = "PREPARED_PRIVATE"
    return true

func owner_bus(owner_name: String) -> RefCounted:
    return _owner_buses.get(owner_name)

func run_once() -> bool:
    if _owner_phase != "PREPARED_PRIVATE": return _fail("OWNER_NOT_PREPARED")
    if not super.run_once(): return false
    # Harness attaches these listeners AFTER loaded state is available. Source
    # component tree activation order is not yet certified; no real OnActivate.
    for row in _routes:
        var dispatcher: RefCounted = owner_bus(row["owner"])
        var token: int = int(dispatcher.call("add_listener", row["event"], Callable(self, "_owner_callback").bind(row["model"], row["event"])))
        if token <= 0: return _run_fail("OWNER_LISTENER_ATTACH")
        var lease: Dictionary = row.duplicate()
        lease["token"] = token
        lease["active"] = true
        _leases.append(lease)
        _owner_trace.append(["REGISTER", row["model"], row["owner"], row["event"]])
    _owner_phase = "ATTACHED_PRIVATE"
    return true

func _activity_one() -> Dictionary:
    var states: Dictionary = _remaining.get("_models")
    for row in states.get("SCActive", {}).get("m_activities", []):
        if row.get("m_activity_id") == 1: return row.get("m_activity_detail", {})
    return {}

func _reset_ready() -> bool:
    if _owner_phase != "ATTACHED_PRIVATE" or _phase != "COMPLETE_INTERVAL_PRIVATE_ONLY": return false
    var states: Dictionary = _remaining.get("_models")
    for row in states.get("SCTask", {}).get("m_tasks", []):
        if row.has("m_task_id") and not _task_types.has(str(row["m_task_id"])): return false
    var detail: Dictionary = _activity_one()
    return typeof(detail.get("m_leftwater")) == TYPE_INT

func emit_reset_fixture() -> bool:
    # Not the upstream OnEnterResetPointNotify: Form 6/7 and BaseInfo.DailyReset remain pending.
    if not _reset_ready(): return _fail("RESET_DEPENDENCY_NOT_READY")
    return owner_bus("GBaseInfo").call("dispatch_event", RESET_EVENT)

func emit_disconnect_fixture() -> bool:
    if _owner_phase != "ATTACHED_PRIVATE" or _phase != "COMPLETE_INTERVAL_PRIVATE_ONLY": return false
    return owner_bus("Model.DBLogin.s_instance").call("dispatch_event", DISCONNECT_EVENT)

func _owner_callback(_args: Variant, model: String, event_name: String) -> void:
    if _owner_phase != "ATTACHED_PRIVATE": return
    if event_name == RESET_EVENT:
        if not _reset_ready(): return
        if model == "SCFightCounter":
            var states: Dictionary = _pure.get("_models")
            var counter: Dictionary = states[model]
            for key in ["m_counters", "m_resetcounters"]:
                for scene in counter[key]:
                    for fight in counter[key][scene]: counter[key][scene][fight] = 0
            _callback_trace.append([model, "DailyReset"])
            owner_bus("GFightCounter").call("dispatch_event", "Event_FightCounter_Changed")
        elif model == "SCTask":
            var states: Dictionary = _remaining.get("_models")
            for row in states[model]["m_tasks"]:
                if row.has("m_task_id") and _task_types.get(str(row["m_task_id"])) == "login": row["m_ongoing_step"] = 0
            _callback_trace.append([model, "DailyReset"])
            owner_bus("GTask").call("dispatch_event", "Event_TaskList_Changed")
        elif model == "SCActive":
            var detail: Dictionary = _activity_one()
            detail["m_leftwater"] += 1
            _callback_trace.append([model, "AddActive1LeftWater", 1])
            owner_bus("GActive").call("dispatch_event", "Event_ActiveList_Changed", 1)
    else:
        # The remaining 8 routes certify ownership only; no fake session cleanup,
        # application state, avatar UI or guild callback execution.
        _callback_trace.append([model, "CALLBACK_DEFERRED", event_name])

func _release_on(lease: Dictionary, requested_owner: String) -> bool:
    if not lease["active"]: return true
    if requested_owner != lease["owner"]:
        _owner_trace.append(["SOURCE_WRONG_OWNER_NOOP", lease["model"], lease["owner"], requested_owner])
        return false
    owner_bus(requested_owner).call("remove_listener", lease["event"], lease["token"])
    lease["active"] = false
    _owner_trace.append(["REMOVE", lease["model"], requested_owner, lease["event"]])
    return true

func source_remove_fixture() -> bool:
    if _owner_phase != "ATTACHED_PRIVATE": return false
    # Preserve observed Lua wrong-owner removal outcome, not full OnDeactivate.
    for lease in _leases: _release_on(lease, lease["remove_owner"])
    _owner_phase = "SOURCE_REMOVALS_OBSERVED"
    return true

func owner_report() -> Dictionary:
    var live: int = 0
    for lease in _leases:
        if lease["active"]: live += 1
    return {"phase": _owner_phase, "routes": _routes.size(), "live_leases": live, "trace": _owner_trace.duplicate(true), "callbacks": _callback_trace.duplicate(true), "activation_allowed": false, "master_blocked": 14}

func close_fixture() -> bool:
    if _phase == "RUNNING_PRIVATE": return false
    # Migration safety teardown uses recorded real owners, never clears other listeners.
    for lease in _leases: _release_on(lease, lease["owner"])
    _owner_phase = "CLOSED"
    _owner_buses.clear()
    return super.close_fixture()
