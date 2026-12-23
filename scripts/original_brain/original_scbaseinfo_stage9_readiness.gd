extends RefCounted

# Reuse A8T's three certified isolated ports, keep original A8R Master locked.
const A8TReadiness = preload("res://scripts/original_brain/original_model_port_readiness_stage8.gd")
const Stage9 = preload("res://scripts/original_brain/original_scbaseinfo_onloaded_adapter_stage9.gd")

func audit_readiness() -> Dictionary:
    var previous: RefCounted = A8TReadiness.new()
    var state: Dictionary = previous.call("audit_readiness")
    var port: RefCounted = Stage9.new()
    var guard: Dictionary = port.call("audit_master_lock")
    if not bool(state.get("valid", false)) or not bool(guard.get("valid", false)):
        return {"valid": false, "activation_allowed": false, "error": "A8R_A8T_GUARD_FAILED"}
    if bool(port.call("is_master_component_activated")):
        return {"valid": false, "activation_allowed": false, "error": "STAGE9_MASTER_FALSE_POSITIVE"}
    return {
        "valid": true,
        "isolated_ports": ["SCItem", "SCChip", "SCRecipe"],
        "isolated_port_count": 3,
        "scbaseinfo_source_order_rehearsal_available": true,
        "scbaseinfo_production_ready": false,
        "sdk_pay_tdcc_source_adapters_missing": true,
        "onactivate_scheduler_and_resetpoint_unported": true,
        "master_gate_blocked": 14,
        "activation_allowed": false,
        "error": "BASEINFO_EXTERNAL_SIDE_EFFECTS_UNBOUND"
    }
