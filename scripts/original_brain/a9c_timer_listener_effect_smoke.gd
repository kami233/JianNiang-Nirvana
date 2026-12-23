extends SceneTree

const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Guard = preload("res://scripts/original_brain/original_timer_listener_effect_gate_stage17.gd")
const Ready = preload("res://scripts/original_brain/original_timer_listener_readiness_stage17.gd")
var callback_side_effects: int = 0

func _fail(reason: String) -> void:
    push_error("A9C_LISTENER_EFFECT_SMOKE_FAILED " + reason)
    quit(2)

func _simulate_external_ui_effect(_args: Variant = null) -> void:
    callback_side_effects += 1

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var readiness: Dictionary = Ready.new().audit_readiness()
    if not bool(readiness.get("valid", false)) or bool(readiness.get("production_ready", true)):
        _fail("READINESS_INVALID")
        return
    if int(readiness.get("source_listener_registrations", -1)) != 16 or int(readiness.get("source_handle_slot_reuse", -1)) != 3:
        _fail("SOURCE_OWNER_LEDGER_INCOMPLETE")
        return
    var gate: RefCounted = Guard.new()
    var contract: Dictionary = gate.call("source_snapshot")
    if not bool(contract.get("valid", false)) or int(contract.get("event_types", -1)) != 7:
        _fail("SOURCE_SNAPSHOT_WRONG")
        return
    var record: RefCounted = Record.new()
    if bool(record.call("is_packet_bound")):
        _fail("RECORD_MUST_NOT_FABRICATE_PLAYER")
        return
    var before: Dictionary = gate.call("audit_dispatcher", record)
    if not bool(before.get("valid", false)) or int(before.get("active_total", -1)) != 0:
        _fail("EMPTY_DISPATCHER_AUDIT_FAILED")
        return
    if bool(before.get("production_ready", true)) or bool(before.get("real_lua_listener_graph_attested", true)):
        _fail("EMPTY_FIXTURE_CANNOT_CERTIFY_LIVE_GRAPH")
        return
    var tok1: int = int(record.call("add_listener", "Event_CardRoll_Changed", Callable(self, "_simulate_external_ui_effect")))
    var tok2: int = int(record.call("add_listener", "Event_PVEPoints_Changed", Callable(self, "_simulate_external_ui_effect")))
    if tok1 <= 0 or tok2 <= 0:
        _fail("EVENT_ADD_FAILED")
        return
    var active: Dictionary = gate.call("audit_dispatcher", record)
    if int(active.get("active_total", -1)) != 2 or not bool(active.get("known_listeners_blocked", false)):
        _fail("ACTIVE_EVENT_OWNER_NOT_BLOCKED")
        return
    record.call("dispatch_event", "Event_CardRoll_Changed")
    if callback_side_effects != 1:
        _fail("CALLBACK_EXTERNAL_EFFECT_NOT_OBSERVED")
        return
    record.call("remove_listener", "Event_CardRoll_Changed", tok1)
    record.call("remove_listener", "Event_PVEPoints_Changed", tok2)
    var after: Dictionary = gate.call("audit_dispatcher", record)
    if int(after.get("active_total", -1)) != 0 or bool(after.get("production_ready", true)):
        _fail("ZERO_LISTENERS_MUST_NOT_UNLOCK_REAL_TIMER")
        return
    var no_record: Dictionary = gate.call("audit_dispatcher", null)
    if bool(no_record.get("valid", true)) or bool(no_record.get("production_ready", true)):
        _fail("MISSING_RECORD_NOT_REJECTED")
        return
    print("A9C_LISTENER_EFFECT_SMOKE_PASS event_types=7 source_listeners=16 owners=9 slot_reuse=3 active_listener_gate=PASS ui_effect=REPRODUCED master_blocked=14")
    print("A9C_BOUNDARY STATIC_SOURCE_ONLY no_real_listener_ownership no_callback_rollback no_A8V_timer_hook no_real_OptionManager no_master no_real_player no_GM no_save no_main no_HUD")
    quit(0)
