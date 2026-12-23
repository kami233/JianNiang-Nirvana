extends RefCounted

# Source audit: Model/Base/EventDispatcher.lua vs A8M dispatcher; A8Z event
# callbacks can change m_info while its next actions are already precomputed.
# No arbitrary listener callback can be transactionally rolled back here.
const Ready14 = preload("res://scripts/original_brain/original_scbaseinfo_timer_readiness_stage14.gd")
const Ready10 = preload("res://scripts/original_brain/original_scbaseinfo_lifecycle_readiness_stage10.gd")

const SourceEvents = [
    "Event_CardRoll_Changed", "Event_TimedShop_Changed", "Event_JuBaoPen_Changed",
    "Event_RankingCharge_Changed", "Event_PVEPoints_Changed",
    "Event_PVPPoints_Changed", "Event_PlunderTimes_Changed",
]

func audit_event_boundary(record: RefCounted, plan: Dictionary) -> Dictionary:
    var base: Dictionary = Ready14.new().audit_readiness()
    var lifecycle: Dictionary = Ready10.new().audit_readiness()
    var ready: bool = bool(base.get("valid", false)) and not bool(base.get("activation_allowed", true)) and int(base.get("master_gate_blocked", -1)) == 14
    ready = ready and bool(lifecycle.get("valid", false)) and not bool(lifecycle.get("activation_allowed", true))
    if not ready or record == null or not record.has_method("is_packet_bound") or not bool(record.call("is_packet_bound")):
        return {"valid": false, "reason": "SOURCE_READINESS_OR_PACKET_MISSING", "production_allowed": false}
    if not bool(plan.get("safe", false)):
        return {"valid": false, "reason": "FULL_TICK_PREFLIGHT_FAILED", "production_allowed": false}
    var bus: RefCounted = record.get("_dispatcher")
    if bus == null or not bus.has_method("listener_count"):
        return {"valid": false, "reason": "A8M_EVENT_GRAPH_NOT_INSPECTABLE", "production_allowed": false}
    var counts: Dictionary = {}
    var risky: Array[String] = []
    for name in plan.get("events", []):
        var event_name: String = String(name)
        if not SourceEvents.has(event_name):
            return {"valid": false, "reason": "UNEXPECTED_SOURCE_EVENT_" + event_name, "production_allowed": false}
        if not counts.has(event_name):
            var count: int = int(bus.call("listener_count", event_name))
            counts[event_name] = count
            if count > 0:
                risky.append(event_name)
    return {"valid": true, "counts": counts, "untrusted_callback_events": risky,
        "no_callbacks_in_isolated_snapshot": risky.is_empty(),
        "event_callback_rollback_guaranteed": false,
        "production_allowed": false, "A8V_Timer_connected": false,
        "master_gate_blocked": 14,
        "reason": "CALLBACKS_CAN_MUTATE_LATER_PLANNED_FIELDS" if not risky.is_empty() else "EMPTY_ISOLATED_LISTENER_GRAPH_IS_NOT_PRODUCTION_ATTESTATION"}

func audit_timer_owner(owner: Node) -> Dictionary:
    if owner == null or not owner.has_method("status"):
        return {"valid": false, "production_allowed": false, "reason": "A8V_OWNER_NOT_PRESENT"}
    var s: Dictionary = owner.call("status")
    if not s.has("receive_unsubscribe_source_unresolved") or not s.has("timer_running"):
        return {"valid": false, "production_allowed": false, "reason": "A8V_OWNER_STATUS_CONTRACT_MISSING"}
    return {"valid": true, "source_timer_running": bool(s["timer_running"]),
        "receive_unsubscribe_source_unresolved": bool(s["receive_unsubscribe_source_unresolved"]),
        "real_tick_attached": false, "production_allowed": false,
        "reason": "A8V_TIMER_OWNERSHIP_HAS_NOT_BEEN_TRANSFERRED"}
