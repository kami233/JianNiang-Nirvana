extends RefCounted

# A9C: non-activating source listener effect gate. This does NOT prove that the
# current set of live Lua/Cocos subscribers is complete or safe to call.
const CONTRACT_PATH: String = "res://legacy_ui/original_brain/A9C_TIMER_LISTENER_SOURCE_CONTRACT.json"
const EVENTS = ["Event_CardRoll_Changed", "Event_TimedShop_Changed",
    "Event_JuBaoPen_Changed", "Event_RankingCharge_Changed",
    "Event_PVEPoints_Changed", "Event_PVPPoints_Changed", "Event_PlunderTimes_Changed"]

func source_snapshot() -> Dictionary:
    var raw: String = FileAccess.get_file_as_string(CONTRACT_PATH)
    var data: Variant = JSON.parse_string(raw)
    if typeof(data) != TYPE_DICTIONARY:
        return {"valid": false, "reason": "SOURCE_CONTRACT_NOT_READABLE"}
    var c: Dictionary = data
    var count_map: Dictionary = c.get("registration_counts", {})
    var entries: Array = c.get("registrations", [])
    var count: int = 0
    for event_name in EVENTS:
        if not count_map.has(event_name):
            return {"valid": false, "reason": "SOURCE_EVENT_MISSING " + event_name}
        count += int(count_map[event_name])
    var valid: bool = count == 16 and entries.size() == 16 and int(c.get("owner_count", -1)) == 9
    valid = valid and int(c.get("total_registrations", -1)) == 16
    var effects: Array = c.get("callback_ui_effect_evidence", [])
    valid = valid and effects.size() == 16 and int(c.get("observed_ui_paths", -1)) == 16
    for item in effects:
        if not bool((item as Dictionary).get("ui_path_attested", false)):
            valid = false
    return {"valid": valid, "event_types": EVENTS.size(), "registrations": count,
        "owners": int(c.get("owner_count", -1)), "ui_effect_paths": effects.size(), "slot_reuse": (c.get("handle_slot_reuse", []) as Array).size(),
        "production_ready": false, "source_static_only": true}

func audit_dispatcher(record: RefCounted) -> Dictionary:
    var source: Dictionary = source_snapshot()
    if not bool(source.get("valid", false)):
        return {"valid": false, "production_ready": false, "reason": "SOURCE_CONTRACT_INVALID"}
    if record == null or not record.has_method("add_listener") or not record.has_method("dispatch_event"):
        return {"valid": false, "production_ready": false, "reason": "A8M_RECORD_UNAVAILABLE"}
    # Inspect the actual A8M dispatcher owned by this record, not a fake
    # second event bus or a fresh detached dispatcher object.
    var dispatcher: Variant = record.get("_dispatcher")
    if not (dispatcher is RefCounted):
        return {"valid": false, "production_ready": false, "reason": "A8M_DISPATCHER_IDENTITY_UNAVAILABLE"}
    var bus: RefCounted = dispatcher as RefCounted
    if not bus.has_method("listener_count"):
        return {"valid": false, "production_ready": false, "reason": "NO_LISTENER_INTROSPECTION"}
    var active: Dictionary = {}
    var total: int = 0
    for event_name in EVENTS:
        var n: int = int(bus.call("listener_count", event_name))
        active[event_name] = n
        total += n
    var blocked: bool = total != 0
    # A zero-listener A8M fixture is not proof that actual Lua UI owners,
    # OptionManager, the live timer, and callbacks are wired safely.
    return {"valid": true, "active_counts": active, "active_total": total,
        "known_listeners_blocked": blocked, "callback_effects_attested": false,
        "real_lua_listener_graph_attested": false, "A8V_Timer_connected": false,
        "arbitrary_callback_rollback_guaranteed": false, "master_blocked": 14,
        "production_ready": false,
        "reason": "LIVE_OWNER_AND_CALLBACK_EFFECT_CLOSURE_UNPROVEN"}
