extends "res://scripts/original_brain/original_component_event_owner_stage49.gd"
# Private assembly only. XML is declaration evidence, not native activation order.
const EndpointPort = preload("res://scripts/original_brain/original_component_tree_session_stage50.gd")
const REGISTRY_CONTRACT = "res://legacy_ui/original_brain/A10K_COMPONENT_REGISTRY_SOURCE_CONTRACT.json"
const LOGIN_NAME = "SSGetMyPlayer"
var _registry: Dictionary = {}
var _registry_order: Array = []
var _registry_trace: Array = []
var _registry_phase: String = "NEW"
var _login_endpoint: Dictionary = {}
var _login_reconnect: bool = false

func prepare_repair_fixture(packet: Dictionary, option_speed: int = 1, account_failure: bool = false) -> bool:
    if _registry_phase != "NEW": return _fail("REGISTRY_ONCE")
    var c: Variant = JSON.parse_string(FileAccess.get_file_as_string(REGISTRY_CONTRACT))
    if not (c is Dictionary) or c.get("stage") != "A10K" or c.get("activation_allowed") != false or c.get("native_activation_order_verified") != false or c.get("components", []).size() != 20:
        return _preflight_fail("REGISTRY_CONTRACT")
    if not super.prepare_repair_fixture(packet, option_speed, account_failure): return false
    for row in c["components"]:
        var key: String = row["name"]
        if _registry.has(key): return _preflight_fail("DUPLICATE_COMPONENT")
        var base_port: RefCounted = null
        # Private endpoint adapter only for explicit/inherited base activation.
        if row["OnActivate"]["explicit_base"] or row["OnActivate"]["inherited"]:
            base_port = EndpointPort.new()
            if not base_port.call("configure") or not base_port.call("activate_fixture", false): return _preflight_fail("BASE_PORT")
        _registry[key] = {"source":row,"endpoint":base_port}
        _registry_order.append(key)
    _registry_phase = "PREPARED"
    return true

func component_runtime_fixture(key: String) -> RefCounted:
    if not _registry.has(key) or _registry_phase not in ["PREPARED","RUNNING","COMPLETE"]: return null
    match key:
        "SCBaseInfo": return _record
        "SCItem": return _item
        "SCChip": return _chip
        "SCRecipe": return _recipe
        "SCCard", "SCFabao", "SCForm": return _owner
        "SCFightCounter", "SCMail", "SCBook", "SCBattle": return _pure
        "SCFightStar", "SCTask", "SCActive": return _remaining
        "SCRepair": return _login_repair
        "SCMaster": return self
    return null

func component_endpoint_fixture(key: String) -> RefCounted:
    if not _registry.has(key) or _registry_phase not in ["PREPARED","RUNNING","COMPLETE"]: return null
    return _registry[key]["endpoint"]

func begin_login_fixture(reconnect: bool = false) -> bool:
    if _registry_phase != "PREPARED" or not _login_endpoint.is_empty(): return false
    var ep: RefCounted = component_endpoint_fixture("SCMaster")
    if ep == null or ep.get("sessions").has(LOGIN_NAME): return false
    _login_endpoint = ep.call("endpoint", LOGIN_NAME)
    _login_reconnect = reconnect
    _login_endpoint["packet_send"] = {"m_bReconnect":reconnect}
    if not ep.call("start_session", LOGIN_NAME, _login_endpoint, "Main"): return false
    _registry_trace.append(["LOGIN_STARTED", reconnect])
    return true

func run_once() -> bool:
    if _registry_phase != "PREPARED" or _login_endpoint.is_empty(): return _fail("LOGIN_SESSION_REQUIRED")
    var ep: RefCounted = component_endpoint_fixture("SCMaster")
    if not is_same(ep.get("sessions").get(LOGIN_NAME), _login_endpoint): return _fail("LOGIN_IDENTITY")
    _registry_phase = "RUNNING"
    if not super.run_once():
        _registry_phase = "FAILED"
        _registry_trace.append(["PARTIAL_FAILURE_NO_REPLAY"])
        return false
    # Existing harness loads all models and attaches leases before returning.
    # Complete only on success; external announcement/sync remain deferred.
    if not ep.call("remove_session", LOGIN_NAME):
        _registry_phase = "FAILED"
        return _fail("LOGIN_COMPLETION")
    _registry_trace.append(["LOGIN_COMPLETED"])
    _registry_phase = "COMPLETE"
    return true

func start_component_session_fixture(key: String, session_name: String, endpoint: Dictionary) -> bool:
    if _registry_phase != "COMPLETE" or (key == "SCMaster" and session_name == LOGIN_NAME): return false
    var ep: RefCounted = component_endpoint_fixture(key)
    return ep != null and ep.call("start_session",session_name,endpoint)

func finish_component_session_fixture(key: String, session_name: String, endpoint: Dictionary) -> bool:
    if _registry_phase != "COMPLETE" or (key == "SCMaster" and session_name == LOGIN_NAME): return false
    var ep: RefCounted = component_endpoint_fixture(key)
    if ep == null or not ep.get("sessions").has(session_name) or not is_same(ep.get("sessions")[session_name],endpoint): return false
    return ep.call("remove_session",session_name)

func registry_report() -> Dictionary:
    var ports: int = 0
    var refs: int = 0
    for row in _registry.values():
        var ep: RefCounted = row["endpoint"]
        if ep != null:
            ports += 1
            refs += int(ep.get("net_refs"))
    return {"phase":_registry_phase,"order":_registry_order.duplicate(),"base_ports":ports,"private_net_refs":refs,"trace":_registry_trace.duplicate(true),"master_blocked":14,"native_activation_order_verified":false}

func close_fixture() -> bool:
    if _registry_phase == "RUNNING" or _registry_phase == "CLOSED": return false
    # Safety cleanup is not claimed to be the native derived destructor order.
    for key in _registry_order:
        var ep: RefCounted = _registry[key]["endpoint"]
        if ep != null: ep.call("deactivate_fixture")
    if not super.close_fixture(): return false
    _registry.clear()
    _login_endpoint = {}
    _registry_phase = "CLOSED"
    return true
