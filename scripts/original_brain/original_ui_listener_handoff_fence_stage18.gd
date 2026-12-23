extends RefCounted

# A9D: a deliberately non-permissive live handoff fence.
# The temporary lease demo cannot prove Cocos UI callbacks or lifecycle safe.
const SourceAudit = preload("res://scripts/original_brain/original_timer_listener_effect_gate_stage17.gd")
const Lease = preload("res://scripts/original_brain/original_ui_listener_quarantine_lease_stage18.gd")

func audit_handoff(record: RefCounted, bridge: RefCounted) -> Dictionary:
    var source: Dictionary = SourceAudit.new().source_snapshot()
    if not bool(source.get("valid", false)):
        return {"valid": false, "production_ready": false, "reason": "A9C_SOURCE_LEDGER_MISSING"}
    if bridge == null or not bridge.has_method("source_snapshot"):
        return {"valid": false, "production_ready": false, "reason": "A9D_BRIDGE_MISSING"}
    var own: Dictionary = bridge.call("source_snapshot")
    if not bool(own.get("valid", false)):
        return {"valid": false, "production_ready": false, "reason": "A9D_LIFECYCLE_LEDGER_INVALID"}
    var counts: Dictionary = own["counts"]
    var active: int = int(bridge.call("active_lease_tokens"))
    var a8m: Dictionary = bridge.call("introspect_a8m_counts", record)
    return {"valid": bool(a8m.get("valid", false)),
        "source_owners": int(counts.get("owners", -1)),
        "source_all_registrations": int(counts.get("all_registrations", -1)),
        "source_timer_registrations": int(counts.get("timer_registrations", -1)),
        "source_potential_orphans": int(counts.get("potential_source_orphans", -1)),
        "quarantine_active_tokens": active, "A8M_listener_count": int(a8m.get("total", -1)),
        "original_lua_owners_attested": false, "live_ui_callback_effects_attested": false,
        "live_Timer_ownership_attested": false, "callbacks_reversible": false,
        "A8V_Timer_connected": false, "master_blocked": 14, "production_ready": false,
        "reason": "QUARANTINE_ONLY_NOT_REAL_UI_OR_TIMER_HANDOFF"}

func may_forward_ui_callback(_owner: String, _event_name: String) -> bool:
    return false
