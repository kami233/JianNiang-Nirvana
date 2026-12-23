extends RefCounted

# Non-activating gate: source-ordered causal rehearsal is available, while
# arbitrary callback effects, OptionManager and A8V live Timer remain blocked.
const Old = preload("res://scripts/original_brain/original_scbaseinfo_timer_readiness_stage14.gd")
const Boundary = preload("res://scripts/original_brain/original_timer_event_boundary_stage15.gd")
const Causal = preload("res://scripts/original_brain/original_scbaseinfo_causal_timer_stage16.gd")

func audit_readiness() -> Dictionary:
    var base: Dictionary = Old.new().audit_readiness()
    var port: RefCounted = Causal.new()
    var ev: RefCounted = Boundary.new()
    var valid: bool = bool(base.get("valid", false)) and not bool(base.get("activation_allowed", true)) and int(base.get("master_gate_blocked", -1)) == 14
    valid = valid and port.has_method("inspect_next_tick") and port.has_method("tick_rehearsal") and ev.has_method("audit_event_boundary")
    return {"valid": valid, "activation_allowed": false, "master_gate_blocked": 14,
        "causal_revalidation_available": true, "full_source_order": true,
        "callback_rollback_guaranteed": false, "real_listener_graph_attested": false,
        "real_OptionManager_connected": false, "A8V_Timer_connected": false,
        "production_ready": false, "reason": "ISOLATED_CALLBACK_CAUSAL_REHEARSAL_NOT_LIVE"}
