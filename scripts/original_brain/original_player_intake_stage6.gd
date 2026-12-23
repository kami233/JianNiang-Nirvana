extends RefCounted

# Stage 6 delegates verified packet staging to Stage 5 and audits lifecycle
# readiness. Neither this wrapper nor the readiness gate calls OnLoaded.
const Stage5 = preload("res://scripts/original_brain/original_player_intake_stage5.gd")
const Lifecycle = preload("res://scripts/original_brain/original_model_lifecycle_gate_stage6.gd")
var _stage5: RefCounted = null
var _lifecycle: RefCounted = null
var last_error: String = "UNCONFIGURED"

func configure() -> bool:
    if _stage5 != null or _lifecycle != null:
        last_error = "ALREADY_CONFIGURED"
        return false
    var gate: RefCounted = Lifecycle.new()
    if not bool(gate.call("configure")):
        last_error = "LIFECYCLE_GATE_REJECTED_" + str(gate.get("last_error"))
        return false
    var intake: RefCounted = Stage5.new()
    if not bool(intake.call("configure")):
        last_error = "STAGE5_REJECTED_" + str(intake.get("last_error"))
        return false
    _stage5 = intake
    _lifecycle = gate
    last_error = "UNBOUND"
    return true

func stage_decoded_packet(packet: Dictionary) -> bool:
    if _stage5 == null or _lifecycle == null:
        last_error = "NOT_CONFIGURED"
        return false
    if not bool(_stage5.call("stage_decoded_packet", packet)):
        last_error = "STAGE5_REJECTED_" + str(_stage5.get("last_error"))
        return false
    # No activation: the source ledger reports missing Godot OnLoaded ports.
    last_error = "STAGED_ONLY_LIFECYCLE_UNIMPLEMENTED"
    return true

func audit_model_lifecycle() -> Dictionary:
    if _lifecycle == null:
        return {"valid": false, "error": "NOT_CONFIGURED", "activation_allowed": false}
    return _lifecycle.call("audit_readiness")

func get_original_onloaded_plan() -> Array:
    if _lifecycle == null:
        return []
    return _lifecycle.call("get_order")

func is_staged() -> bool:
    return _stage5 != null and bool(_stage5.call("is_staged"))

func is_game_model_activated() -> bool:
    return false

func discard_staged_packet() -> void:
    if _stage5 != null:
        _stage5.call("discard_staged_packet")
    last_error = "UNBOUND"
