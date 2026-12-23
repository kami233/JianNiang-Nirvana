extends RefCounted

# Only one data object. Stage 4 wraps (does NOT fork/clone) Stage 3.
# A real decoded SSGetMyPlayer dictionary must be provided explicitly.
const Stage3 = preload("res://scripts/original_brain/original_player_intake_stage3.gd")
const DeepGate = preload("res://scripts/original_brain/original_deep_packet_gate_stage4.gd")
var _stage3: RefCounted = null
var _deep: RefCounted = null
var last_error: String = "NOT_CONFIGURED"

func configure() -> bool:
    if _stage3 != null:
        last_error = "ALREADY_CONFIGURED"
        return false
    var deep: RefCounted = DeepGate.new()
    if not bool(deep.call("configure")):
        last_error = "DEEP_CONFIGURE_FAILED_" + str(deep.get("last_error"))
        return false
    var stage3: RefCounted = Stage3.new()
    if not bool(stage3.call("configure")):
        last_error = "STAGE3_CONFIGURE_FAILED_" + str(stage3.get("last_error"))
        return false
    _deep = deep
    _stage3 = stage3
    last_error = "UNBOUND"
    return true

func stage_decoded_packet(packet: Dictionary) -> bool:
    if _stage3 == null or _deep == null:
        last_error = "NOT_CONFIGURED"
        return false
    if bool(_stage3.call("is_staged")):
        last_error = "ALREADY_STAGED"
        return false
    var result: Dictionary = _deep.call("audit_packet", packet)
    if not bool(result.get("valid", false)):
        last_error = "DEEP_REJECTED_" + str(result.get("error", "UNKNOWN"))
        return false
    if not bool(_stage3.call("stage_decoded_packet", packet)):
        last_error = "STAGE3_REJECTED_" + str(_stage3.get("last_error"))
        return false
    last_error = "STAGED_DEEP_VERIFIED_NOT_ACTIVATED"
    return true

func is_staged() -> bool:
    return _stage3 != null and bool(_stage3.call("is_staged"))

func is_game_model_activated() -> bool:
    return false

func get_original_onloaded_plan() -> Array:
    return [] if _stage3 == null else _stage3.call("get_original_onloaded_plan")

func discard_staged_packet() -> void:
    if _stage3 != null:
        _stage3.call("discard_staged_packet")
    last_error = "UNBOUND"
