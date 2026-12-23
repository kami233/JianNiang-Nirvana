extends RefCounted

const Stage9 = preload("res://scripts/original_brain/original_scbaseinfo_stage9_readiness.gd")
const Stage10 = preload("res://scripts/original_brain/original_scbaseinfo_lifecycle_stage10.gd")

func audit_readiness() -> Dictionary:
    var prior: Dictionary = Stage9.new().call("audit_readiness")
    var node: Node = Stage10.new()
    var ok: bool = bool(prior.get("valid", false)) and not bool(prior.get("activation_allowed", true)) and int(prior.get("master_gate_blocked", 0)) == 14 and not bool(node.call("is_master_component_activated"))
    node.free()
    return {
        "valid": ok,
        "activation_allowed": false,
        "master_gate_blocked": 14,
        "stage9_order_rehearsal_available": true,
        "stage10_activate_deactivate_rehearsal_available": true,
        "one_second_heartbeat_port_available": true,
        "real_notification_receive_connected": false,
        "real_resetpoint_handler_connected": false,
        "full_UpdateTimer_mutations_connected": false,
        "base_receive_cleanup_owner_resolved": false,
        "scbaseinfo_production_ready": false,
        "error": "SOURCE_RECEIVE_OWNER_AND_TIMER_MUTATIONS_UNRESOLVED",
    }
