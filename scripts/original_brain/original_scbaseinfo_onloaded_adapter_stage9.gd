extends RefCounted

# A8U: isolated source-order rehearsal of SCBaseInfo.OnLoaded.
# This is NOT the real SDK/Payment/TDCC bridge; no Master activation is exposed.
# Order from base_sign/Model/Play/Master/SCBaseInfo.lua:
#   Event_BaseInfo_Changed -> optional SDKLogin.OnEnterGame
#   -> optional SCPay.OnEnterGame -> TDCCAccount:setAccount
#   -> tdAccount:setLevel -> tdAccount:setAccountName.
const A8TReadiness = preload("res://scripts/original_brain/original_model_port_readiness_stage8.gd")

var _status: String = "UNCONFIGURED"
var last_error: String = "NOT_CONFIGURED"
var _record: RefCounted = null
var _account_name: String = ""
var _handlers: Dictionary = {}
var _sdk_exists: bool = false
var _pay_exists: bool = false
var _trace: Array[String] = []

func _fail(reason: String) -> bool:
    last_error = reason
    return false

func _callable_ok(v: Variant) -> bool:
    if typeof(v) != TYPE_CALLABLE:
        return false
    var cb: Callable = v
    return cb.is_valid()

func audit_master_lock() -> Dictionary:
    var gate: RefCounted = A8TReadiness.new()
    var state: Dictionary = gate.call("audit_readiness")
    return {
        "valid": bool(state.get("valid", false)) and not bool(state.get("activation_allowed", true)) and int(state.get("master_gate_blocked", 0)) == 14 and int(state.get("isolated_port_count", -1)) == 3,
        "master_blocked": 14,
        "activation_allowed": false,
        "stage9_isolated_only": true,
    }

func configure_rehearsal(record: RefCounted, account_name: String, sdk_method_exists: bool, pay_method_exists: bool, handlers: Dictionary) -> bool:
    if _status != "UNCONFIGURED":
        return _fail("ALREADY_CONFIGURED")
    if not bool(audit_master_lock().get("valid", false)):
        return _fail("A8R_A8T_MASTER_LOCK_INVALID")
    if record == null or not record.has_method("is_packet_bound") or not record.has_method("dispatch_base_info_changed_only"):
        return _fail("A8M_RECORD_REQUIRED")
    if not bool(record.call("is_packet_bound")):
        return _fail("RECORD_HAS_NO_PACKET")
    var data: Variant = record.get("m_info")
    if typeof(data) != TYPE_DICTIONARY:
        return _fail("M_INFO_NOT_DICTIONARY")
    var packet: Dictionary = data
    if not packet.has("m_level") or typeof(packet["m_level"]) != TYPE_INT or not packet.has("m_name") or typeof(packet["m_name"]) != TYPE_STRING:
        return _fail("LEVEL_OR_NAME_WRONG_TYPE")
    if account_name.is_empty():
        return _fail("DBLOGIN_ACCOUNT_NOT_AVAILABLE")
    if not _callable_ok(handlers.get("tdcc_set_account", null)):
        return _fail("TDCC_FACTORY_NOT_BOUND")
    if sdk_method_exists and not _callable_ok(handlers.get("sdk_on_enter", null)):
        return _fail("SDK_METHOD_EXISTS_BUT_HANDLER_MISSING")
    if pay_method_exists and not _callable_ok(handlers.get("pay_on_enter", null)):
        return _fail("PAY_METHOD_EXISTS_BUT_HANDLER_MISSING")
    # The existence booleans are supplied explicitly; if original optional
    # functions do not exist, OnLoaded skips them, rather than fabricating them.
    _record = record
    _account_name = account_name
    _handlers = handlers.duplicate()
    _sdk_exists = sdk_method_exists
    _pay_exists = pay_method_exists
    _status = "READY_ISOLATED"
    last_error = "READY_TEST_ADAPTERS_ONLY"
    return true

func rehearse_onloaded_once() -> bool:
    if _status != "READY_ISOLATED":
        return _fail("REHEARSAL_NOT_READY_OR_ALREADY_CONSUMED")
    _status = "RUNNING_ISOLATED"
    # Original first side effect, before SDK and payment calls.
    _trace.append("Event_BaseInfo_Changed")
    if not bool(_record.call("dispatch_base_info_changed_only")):
        _status = "PARTIAL_FAILURE_NO_RETRY"
        return _fail("BASEINFO_DISPATCH_FAILED")
    if _sdk_exists:
        _trace.append("SDKLogin.OnEnterGame")
        (_handlers["sdk_on_enter"] as Callable).call()
    if _pay_exists:
        _trace.append("SCPay.OnEnterGame")
        (_handlers["pay_on_enter"] as Callable).call()
    _trace.append("TDCCAccount.setAccount")
    var td_account: Variant = (_handlers["tdcc_set_account"] as Callable).call(_account_name)
    if typeof(td_account) != TYPE_OBJECT or td_account == null:
        _status = "PARTIAL_FAILURE_NO_RETRY"
        return _fail("TDCC_ACCOUNT_CREATION_FAILED_AFTER_SIDE_EFFECTS")
    if not td_account.has_method("setLevel") or not td_account.has_method("setAccountName"):
        _status = "PARTIAL_FAILURE_NO_RETRY"
        return _fail("TDCC_ACCOUNT_SETTERS_MISSING_AFTER_SIDE_EFFECTS")
    var data: Dictionary = _record.get("m_info")
    _trace.append("TDCCAccount.setLevel")
    td_account.call("setLevel", data["m_level"])
    _trace.append("TDCCAccount.setAccountName")
    td_account.call("setAccountName", data["m_name"])
    _status = "REHEARSAL_COMPLETE_ONLY"
    last_error = "NOT_A_REAL_GAME_INITIALIZATION"
    return true

func trace() -> Array:
    return _trace.duplicate()

func status() -> Dictionary:
    return {
        "state": _status,
        "last_error": last_error,
        "isolated_test_only": true,
        "real_sdk_pay_tdcc_connected": false,
        "onactivate_implemented": false,
        "master_activated": false,
        "master_14_blocked": true,
        "trace": _trace.duplicate(),
    }

func is_master_component_activated() -> bool:
    return false
