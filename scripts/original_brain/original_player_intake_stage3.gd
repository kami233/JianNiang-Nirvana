extends RefCounted

# Isolated original-brain data intake stage. Caller MUST supply an actual decoded
# SSGetMyPlayer packet; this script does not network, load GM/save, or fake data.
# Staging is NOT running SCBaseInfo.OnLoaded or the 14 master components.
const RecordScript = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const ApiScript = preload("res://scripts/original_brain/original_baseinfo_api_stage2.gd")
const NestedGateScript = preload("res://scripts/original_brain/original_nested_packet_gate_stage3.gd")
const CONTRACT_PATH: String = "res://legacy_ui/original_brain/A8M_SOURCE_CONTRACT.json"

var _record: RefCounted = null
var _api: RefCounted = null
var _nested: RefCounted = null
var _init_plan: Array = []
var _ready: bool = false
var last_error: String = "NOT_CONFIGURED"

func configure() -> bool:
    if _record != null:
        last_error = "STAGED_PACKET_MUST_BE_DISCARDED_FIRST"
        return false
    _ready = false
    _init_plan.clear()
    var f: FileAccess = FileAccess.open(CONTRACT_PATH, FileAccess.READ)
    if f == null:
        last_error = "A8M_CONTRACT_MISSING"
        return false
    var value: Variant = JSON.parse_string(f.get_as_text())
    if typeof(value) != TYPE_DICTIONARY:
        last_error = "A8M_CONTRACT_MALFORMED"
        return false
    var master: Variant = (value as Dictionary).get("master", null)
    if typeof(master) != TYPE_DICTIONARY:
        last_error = "A8M_MASTER_MISSING"
        return false
    var loaded: Variant = (master as Dictionary).get("onget_onloaded_active", null)
    if typeof(loaded) != TYPE_ARRAY or loaded.size() != 14:
        last_error = "MASTER_NOT_14"
        return false
    var commented: Variant = (master as Dictionary).get("onget_onloaded_commented", null)
    if typeof(commented) != TYPE_ARRAY or commented.size() != 1:
        last_error = "MASTER_COMMENTED_COMPONENT_MISMATCH"
        return false
    _nested = NestedGateScript.new()
    if not bool(_nested.call("configure")):
        last_error = "NESTED_GATE_INVALID_" + str(_nested.get("last_error"))
        return false
    _init_plan = loaded.duplicate(true)
    _ready = true
    last_error = "UNBOUND"
    return true

func stage_decoded_packet(packet: Dictionary) -> bool:
    if not _ready:
        last_error = "NOT_CONFIGURED"
        return false
    if _record != null:
        last_error = "ALREADY_STAGED"
        return false
    var nested_report: Dictionary = _nested.call("audit_packet", packet)
    if not bool(nested_report.get("valid", false)):
        last_error = "NESTED_REJECTED_" + str(nested_report.get("error", "UNKNOWN"))
        return false
    # Existing A8N API validates all 112 roots and 85 primitive wire types.
    var temp_record: RefCounted = RecordScript.new()
    var temp_api: RefCounted = ApiScript.new()
    if not bool(temp_api.call("configure")):
        last_error = "A8N_CONFIGURE_FAILED_" + str(temp_api.get("last_error"))
        return false
    temp_record.call("bind_packet_reference", packet)
    if not bool(temp_api.call("attach_verified_record", temp_record)):
        last_error = "A8N_REJECTED_" + str(temp_api.get("last_error"))
        temp_api.call("detach")
        return false
    # Only now is the same dictionary reference retained. No OnLoaded/event.
    _record = temp_record
    _api = temp_api
    last_error = "STAGED_NOT_ACTIVATED"
    return true

func is_staged() -> bool:
    return _record != null and _api != null

func is_game_model_activated() -> bool:
    # No SCItem/SCCard/etc adapters or original side-effect system exist yet.
    return false

func get_original_onloaded_plan() -> Array:
    return _init_plan.duplicate(true)

func discard_staged_packet() -> void:
    if _api != null:
        _api.call("detach")
    _api = null
    _record = null
    last_error = "UNBOUND"
