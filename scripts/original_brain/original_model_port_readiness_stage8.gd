extends RefCounted

# Stage8 adds third isolated port only; A8R's original 14-model activation lock is unchanged.
const A8R = preload("res://scripts/original_brain/original_model_lifecycle_gate_stage6.gd")
const A8S = preload("res://scripts/original_brain/original_model_port_readiness_stage7.gd")
const Chip = preload("res://scripts/original_brain/original_scchip_port_stage8.gd")
var last_error: String = "UNCONFIGURED"

func audit_readiness() -> Dictionary:
    var base: RefCounted = A8S.new()
    var prev: Dictionary = base.call("audit_readiness")
    var source_gate: RefCounted = A8R.new()
    if not bool(source_gate.call("configure")):
        last_error = "A8R_NOT_CONFIGURED"
        return {"valid": false, "activation_allowed": false, "error": last_error}
    var state: Dictionary = source_gate.call("audit_readiness")
    var order: Array = source_gate.call("get_order")
    if not bool(prev.get("valid", false)) or not bool(state.get("valid", false)) or int(state.get("blocked_count", -1)) != 14:
        last_error = "A8R_A8S_GATE_FAILED"
        return {"valid": false, "activation_allowed": false, "error": last_error}
    if order.size() != 14 or str(order[0]) != "SCBaseInfo" or str(order[1]) != "SCItem" or str(order[2]) != "SCChip" or str(order[3]) != "SCRecipe":
        last_error = "MASTER_LIFECYCLE_ORDER_MISMATCH"
        return {"valid": false, "activation_allowed": false, "error": last_error}
    var port: RefCounted = Chip.new()
    if port.has_method("activate_master") or bool(port.call("is_master_component_activated")):
        last_error = "UNSAFE_ACTIVATION_EXPOSED"
        return {"valid": false, "activation_allowed": false, "error": last_error}
    last_error = "THREE_ISOLATED_PORTS_READY_MASTER_14_STILL_LOCKED"
    return {
        "valid": true,
        "isolated_ported": ["SCItem", "SCChip", "SCRecipe"],
        "isolated_port_count": 3,
        "master_gate_blocked": 14,
        "activation_allowed": false,
        "no_real_player": true,
        "error": last_error
    }
