extends SceneTree

const Stage9 = preload("res://scripts/original_brain/original_scbaseinfo_onloaded_adapter_stage9.gd")
const Readiness = preload("res://scripts/original_brain/original_scbaseinfo_stage9_readiness.gd")
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")

class TestAccount:
    extends RefCounted
    var log: Array
    func _init(trace_ref: Array) -> void:
        log = trace_ref
    func setLevel(value: int) -> void:
        log.append("TDCCAccount.setLevel:" + str(value))
    func setAccountName(value: String) -> void:
        log.append("TDCCAccount.setAccountName:" + value)

var events: Array[String] = []
var trace: Array = []

func _fail(reason: String) -> void:
    push_error("A8U_SCBASEINFO_SMOKE_FAILED " + reason)
    quit(2)

func _on_base_event(_args: Variant) -> void:
    events.append("Event_BaseInfo_Changed")
    trace.append("Event_BaseInfo_Changed")

func _sdk() -> void:
    trace.append("SDKLogin.OnEnterGame")

func _pay() -> void:
    trace.append("SCPay.OnEnterGame")

func _tdcc_set_account(account: String) -> RefCounted:
    trace.append("TDCCAccount.setAccount:" + account)
    return TestAccount.new(trace)

func _initialize() -> void:
    var ready: Dictionary = Readiness.new().call("audit_readiness")
    if not bool(ready.get("valid", false)) or bool(ready.get("activation_allowed", true)) or int(ready.get("master_gate_blocked", 0)) != 14 or int(ready.get("isolated_port_count", 0)) != 3:
        _fail("MASTER_OR_PREVIOUS_PORT_STATUS_INVALID")
        return
    var record: RefCounted = Record.new()
    var listener: int = int(record.call("add_listener", "Event_BaseInfo_Changed", Callable(self, "_on_base_event")))
    if listener <= 0:
        _fail("EVENT_LISTENER_UNAVAILABLE")
        return
    var port: RefCounted = Stage9.new()
    var hooks: Dictionary = {
        "sdk_on_enter": Callable(self, "_sdk"),
        "pay_on_enter": Callable(self, "_pay"),
        "tdcc_set_account": Callable(self, "_tdcc_set_account"),
    }
    if bool(port.call("configure_rehearsal", record, "test_account", true, true, hooks)):
        _fail("ACCEPTED_UNBOUND_M_INFO")
        return
    # Isolated synthetic unit fixture. Not an actual SSGetMyPlayer packet and
    # never exposed to the formal JN_NIRVANA gameplay or GM.
    record.call("bind_packet_reference", {"m_level": 12, "m_name": "ISOLATED_TEST_ONLY"})
    if bool(port.call("configure_rehearsal", record, "test_account", true, true, {"tdcc_set_account": Callable(self, "_tdcc_set_account")})):
        _fail("MISSING_REQUIRED_SDK_AND_PAY_ADAPTER_ACCEPTED")
        return
    if not bool(port.call("configure_rehearsal", record, "test_account", true, true, hooks)):
        _fail("VALID_REHEARSAL_CONFIGURATION_REJECTED")
        return
    if not bool(port.call("rehearse_onloaded_once")):
        _fail("SOURCE_ORDER_REHEARSAL_FAILED")
        return
    var expected: Array = [
        "Event_BaseInfo_Changed", "SDKLogin.OnEnterGame",
        "SCPay.OnEnterGame", "TDCCAccount.setAccount:test_account",
        "TDCCAccount.setLevel:12", "TDCCAccount.setAccountName:ISOLATED_TEST_ONLY",
    ]
    if trace != expected:
        _fail("SOURCE_CALL_ORDER_MISMATCH " + str(trace))
        return
    if events.size() != 1 or bool(port.call("rehearse_onloaded_once")) or bool(port.call("is_master_component_activated")):
        _fail("DUPLICATE_ONLOADED_OR_FALSE_MASTER_ACTIVATION")
        return
    if str(port.call("status").get("state", "")) != "REHEARSAL_COMPLETE_ONLY":
        _fail("UNEXPECTED_STATE_AFTER_REHEARSAL")
        return
    # Conditional original handlers absent: skip them, but still require TDCC.
    var record_optional: RefCounted = Record.new()
    record_optional.call("bind_packet_reference", {"m_level": 1, "m_name": "OPTIONAL_TEST"})
    var alt: RefCounted = Stage9.new()
    if not bool(alt.call("configure_rehearsal", record_optional, "acc", false, false, {"tdcc_set_account": Callable(self, "_tdcc_set_account")})):
        _fail("OPTIONAL_SOURCE_HANDLERS_NOT_OPTIONAL")
        return
    if not bool(alt.call("rehearse_onloaded_once")):
        _fail("OPTIONAL_REHEARSAL_FAILED")
        return
    if alt.call("trace") != ["Event_BaseInfo_Changed", "TDCCAccount.setAccount", "TDCCAccount.setLevel", "TDCCAccount.setAccountName"]:
        _fail("SKIPPED_SOURCE_HANDLER_ORDER_WRONG")
        return
    print("A8U_SCBASEINFO_ISOLATED_SMOKE_PASS source_steps=6 optional_handlers=2 base_event_first=1 tdcc_order=3 once_only=1 master_blocked=14")
    print("A8U_BOUNDARY isolated_mock_callbacks_only=1 no_real_SDK=1 no_real_payment=1 no_TDCC=1 no_OnActivate=1 no_real_player=1 no_GM=1 no_save=1 no_main=1")
    quit(0)
