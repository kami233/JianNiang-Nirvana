extends RefCounted

# Stage 5 audits cross-model references BEFORE calling Stage 4 intake.
# Stage 4 still owns the one and only A8M player record.
const Stage4 = preload("res://scripts/original_brain/original_player_intake_stage4.gd")
const CrossGate = preload("res://scripts/original_brain/original_cross_model_gate_stage5.gd")
var _stage4: RefCounted = null
var _cross: RefCounted = null
var last_error: String = "UNCONFIGURED"
var last_report: Dictionary = {}

func configure() -> bool:
    if _stage4 != null:
        last_error = "ALREADY_CONFIGURED"
        return false
    var checker: RefCounted = CrossGate.new()
    if not bool(checker.call("configure")):
        last_error = "CROSS_GATE_CONFIGURE_FAILED_" + str(checker.get("last_error"))
        return false
    var intake: RefCounted = Stage4.new()
    if not bool(intake.call("configure")):
        last_error = "STAGE4_CONFIGURE_FAILED_" + str(intake.get("last_error"))
        return false
    _cross = checker
    _stage4 = intake
    last_report = {}
    last_error = "UNBOUND"
    return true

func audit_decoded_packet(packet: Dictionary) -> Dictionary:
    if _cross == null:
        last_error = "NOT_CONFIGURED"
        return {"valid":false, "error":last_error}
    last_report = _cross.call("audit_packet",packet)
    last_error = str(last_report.get("error", "UNKNOWN"))
    return last_report

func stage_decoded_packet(packet: Dictionary) -> bool:
    if _stage4 == null or _cross == null:
        last_error = "NOT_CONFIGURED"
        return false
    if bool(_stage4.call("is_staged")):
        last_error = "ALREADY_STAGED"
        return false
    var report: Dictionary = audit_decoded_packet(packet)
    if not bool(report.get("valid", false)):
        last_error = "CROSS_REFERENCE_REJECTED_" + str(report.get("error", "UNKNOWN"))
        return false
    if not bool(_stage4.call("stage_decoded_packet",packet)):
        last_error = "STAGE4_REJECTED_" + str(_stage4.get("last_error"))
        return false
    last_error = "STAGED_REFERENCES_PRECHECKED_NOT_ACTIVATED"
    return true

func get_original_onloaded_plan() -> Array:
    return [] if _stage4 == null else _stage4.call("get_original_onloaded_plan")

func is_staged() -> bool:
    return _stage4 != null and bool(_stage4.call("is_staged"))

func is_game_model_activated() -> bool:
    return false

func discard_staged_packet() -> void:
    if _stage4 != null:
        _stage4.call("discard_staged_packet")
    last_report = {}
    last_error = "UNBOUND"
