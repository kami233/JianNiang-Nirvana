extends SceneTree

const Lifecycle = preload("res://scripts/original_brain/original_scbaseinfo_lifecycle_stage10.gd")
const Readiness = preload("res://scripts/original_brain/original_scbaseinfo_lifecycle_readiness_stage10.gd")
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")

var _adapter_trace: Array[String] = []
var _subscription: Callable

func _fail(msg: String) -> void:
    push_error("A8V_LIFECYCLE_SMOKE_FAILED " + msg)
    quit(2)

func _begin_receive(name: String, channel: String, code: int, callback: Callable) -> String:
    _adapter_trace.append("StartReceive:" + name + ":" + channel + ":" + str(code))
    _subscription = callback
    return "MOCK_RECEIVE_ONLY"

func _remove_master_event(name: String, handler: Variant) -> void:
    _adapter_trace.append("RemoveMasterListener:" + name + ":" + ("NULL" if handler == null else "NON_NULL"))

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var ready: Dictionary = Readiness.new().call("audit_readiness")
    if not bool(ready.get("valid", false)) or bool(ready.get("activation_allowed", true)) or int(ready.get("master_gate_blocked", 0)) != 14:
        _fail("SOURCE_MASTER_LOCK_BROKEN")
        return
    var record: RefCounted = Record.new()
    if bool(record.call("is_packet_bound")):
        _fail("A8M_RECORD_SHOULD_START_UNBOUND")
        return
    var port: Node = Lifecycle.new()
    root.add_child(port)
    if not bool(port.call("configure_isolated", record, {"m_acc_name": "ISOLATED_ONLY"}, Callable(self, "_begin_receive"), Callable(self, "_remove_master_event"))):
        _fail("CONFIGURATION_FAILED")
        return
    if not bool(port.call("activate_isolated")) or bool(port.call("activate_isolated")):
        _fail("SOURCE_ACTIVATE_NOT_ONCE")
        return
    var current: Dictionary = port.call("status")
    if not bool(current.get("timer_running", false)) or not bool(current.get("receiver_registered", false)) or not bool(current.get("global_reference_preserved_like_source", false)):
        _fail("ONACTIVATE_SOURCE_OWNERS_MISSING")
        return
    if _adapter_trace != ["StartReceive:NTEnterResetPointNotify:Main:9002014"]:
        _fail("START_RECEIVE_ORDER_MISMATCH")
        return
    if not _subscription.is_valid():
        _fail("ISOLATED_RECEIVER_CALLBACK_MISSING")
        return
    _subscription.call({"fake_notify": true})
    if int(port.call("status").get("blocked_reset_notify_count", -1)) != 1:
        _fail("RESETPOINT_UNSAFE_CALLBACK_NOT_BLOCKED")
        return
    await create_timer(1.20).timeout
    current = port.call("status")
    if int(current.get("one_second_tick_count", 0)) < 1 or int(current.get("blocked_timer_mutating_ticks", -1)) != 0:
        _fail("NULL_PACKET_TIMER_GUARD_FAILED " + str(current))
        return
    # A8M record can hold a unit fixture. A8V must NOT modify it even when
    # a timer fires, until all source timer branches are implemented.
    var fixture: Dictionary = {"m_level2_roll_card_cd": 3, "m_name": "ISOLATED_ONLY"}
    record.call("bind_packet_reference", fixture)
    await create_timer(1.20).timeout
    current = port.call("status")
    if int(current.get("blocked_timer_mutating_ticks", 0)) < 1 or int(fixture["m_level2_roll_card_cd"]) != 3:
        _fail("BOUND_PACKET_TIMER_WRITES_MUST_REMAIN_LOCKED")
        return
    if not bool(port.call("deactivate_source_literal")) or bool(port.call("deactivate_source_literal")):
        _fail("SOURCE_DEACTIVATE_NOT_ONCE")
        return
    current = port.call("status")
    if bool(current.get("timer_running", true)) or not bool(current.get("receive_unsubscribe_source_unresolved", false)) or not bool(current.get("global_reference_preserved_like_source", false)) or bool(current.get("master_activated", true)):
        _fail("SOURCE_EXIT_BOUNDARY_FALSE_GREEN")
        return
    if _adapter_trace != [
        "StartReceive:NTEnterResetPointNotify:Main:9002014",
        "RemoveMasterListener:Event_ResetPoint_Enter:NULL",
    ]:
        _fail("ORIGINAL_REMOVE_HANDLER_OR_ORDER_MISMATCH " + str(_adapter_trace))
        return
    var expected: Array = [
        "ReceiveEnterResetPointNotify",
        "_G.GBaseInfo=self [ISOLATED_PROXY_ONLY]",
        "m_data=Model.DBLogin.s_instance [ISOLATED_REFERENCE_ONLY]",
        "scheduleScriptFunc(UpdateTimer,1,false) [HEARTBEAT_ONLY]",
        "GMaster:RemoveListener(Event_ResetPoint_Enter,m_handlerEvent1=null)",
        "scheduler:unscheduleScriptEntry(m_timerEntry)",
    ]
    if port.call("trace") != expected:
        _fail("SOURCE_LIFECYCLE_TRACE_MISMATCH " + str(port.call("trace")))
        return
    print("A8V_SCBASEINFO_LIFECYCLE_SMOKE_PASS activate_steps=4 deactivate_steps=2 heartbeat=1 unbound_guard=1 notify_unsafe_blocked=1 master_locked=14")
    print("A8V_BOUNDARY isolated_mock_receives_only=1 original_unsubscribe_unresolved=1 full_UpdateTimer_unported=1 no_real_player=1 no_GM=1 no_save=1 no_main=1")
    port.free()
    quit(0)
