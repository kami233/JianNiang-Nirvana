extends RefCounted

# A8Z: isolated complete source-order SCBaseInfo.UpdateTimer rehearsal.
# A8W (countdowns), A8X (camp/plunder) and A8Y (online/option)
# are the already-tested semantic owners; this port composes the same source
# behavior with ONE preflight BEFORE any of the nine source branches execute.
# Do not mount to A8V Timer, SCMaster, real GBaseInfo, GM or UI.
const Readiness = preload("res://scripts/original_brain/original_scbaseinfo_timer_readiness_stage13.gd")
const Online = preload("res://scripts/original_brain/original_scbaseinfo_online_stage13.gd")
const Token: String = "A8Z_EXPLICIT_ISOLATED_FULL_TICK_FIXTURE_ONLY"
const CountdownFields = [
    "m_level2_roll_card_cd", "m_level3_roll_card_cd",
    "m_timed_shop_seconds_left", "m_ju_bao_pen_seconds_left",
    "m_charge_ranking_list_seconds_left",
]
const CountdownEvents = [
    "Event_CardRoll_Changed", "Event_CardRoll_Changed",
    "Event_TimedShop_Changed", "Event_JuBaoPen_Changed",
    "Event_RankingCharge_Changed",
]
const CampFields = [
    ["m_camp_war_pve_restore_seconds_left", "m_camp_war_pve_points", "Event_PVEPoints_Changed", 5],
    ["m_camp_war_pvp_restore_seconds_left", "m_camp_war_pvp_points", "Event_PVPPoints_Changed", 10],
]
const CampPositiveAddGuard: int = 10
const CampRestoreSeconds: int = 1800
const PlunderCount: int = 25
const PlunderRestoreSeconds: int = 600

var _record: RefCounted = null
var _private: Variant = null
var _online: RefCounted = null
var _configured: bool = false
var _ticks: int = 0
var _blocked_ticks: int = 0
var _events: Array[String] = []
var last_error: String = "NOT_CONFIGURED"

func _fail(reason: String) -> bool:
    last_error = reason
    return false

func configure_rehearsal(record: RefCounted, plunder_private: Variant, option_snapshot: Dictionary, token: String) -> bool:
    if _configured:
        return _fail("ALREADY_CONFIGURED")
    if token != Token:
        return _fail("EXPLICIT_ISOLATED_FIXTURE_TOKEN_REQUIRED")
    var ready: Dictionary = Readiness.new().audit_readiness()
    if not bool(ready.get("valid", false)) or bool(ready.get("activation_allowed", true)) or int(ready.get("master_gate_blocked", -1)) != 14:
        return _fail("A8R_MASTER_LOCK_NOT_PRESENT")
    if record == null or not record.has_method("is_packet_bound") or not record.has_method("dispatch_event") or not bool(record.call("is_packet_bound")):
        return _fail("A8M_BOUND_PLAYER_RECORD_REQUIRED")
    if plunder_private != null and typeof(plunder_private) != TYPE_DICTIONARY:
        return _fail("PRIVATE_PLUNDER_STATE_MUST_BE_DICTIONARY_OR_NIL")
    var online_port: RefCounted = Online.new()
    if not bool(online_port.call("configure_rehearsal", record, option_snapshot, "A8Y_EXPLICIT_ISOLATED_ONLINE_FIXTURE_ONLY")):
        return _fail("A8Y_ONLINE_OPTION_SNAPSHOT_REQUIRED")
    _record = record # Same m_info; no clone and no second owner.
    _private = plunder_private
    _online = online_port
    _configured = true
    last_error = "ISOLATED_CONFIGURED_NO_LIVE_TIMER_HOOK"
    return true

func _action(target: String, field: String, value: int, event_name: String = "") -> Dictionary:
    return {"target": target, "field": field, "value": value, "event": event_name}

func inspect_next_tick() -> Dictionary:
    # All nine branches are planned on local scalars. This method NEVER writes.
    if not _configured or _record == null or not bool(_record.call("is_packet_bound")):
        return {"safe": false, "reason": "UNCONFIGURED_OR_UNBOUND"}
    var info: Dictionary = _record.get("m_info")
    var actions: Array[Dictionary] = []
    var events: Array[String] = []
    for n in range(CountdownFields.size()):
        var field: String = CountdownFields[n]
        var value: Variant = info.get(field, null)
        if value == null:
            continue
        if typeof(value) != TYPE_INT or int(value) < 0:
            return {"safe": false, "reason": "INVALID_COUNTDOWN_" + field}
        if int(value) > 0:
            var new_value: int = int(value) - 1
            var ev: String = CountdownEvents[n] if new_value == 0 else ""
            actions.append(_action("packet", field, new_value, ev))
            if ev != "":
                events.append(ev)
    # Preserve original PVE then PVP order, including PVE 10-vs-5 distinction.
    for entry in CampFields:
        var timer_field: String = String(entry[0])
        var point_field: String = String(entry[1])
        var event_name: String = String(entry[2])
        var display_cap: int = int(entry[3])
        var timer_value: Variant = info.get(timer_field, null)
        if timer_value == null:
            continue
        if typeof(timer_value) != TYPE_INT or int(timer_value) < 0:
            return {"safe": false, "reason": "INVALID_CAMP_TIMER_" + timer_field}
        if int(timer_value) > 0:
            var point_value: Variant = info.get(point_field, null)
            if typeof(point_value) != TYPE_INT or int(point_value) < 0:
                return {"safe": false, "reason": "INVALID_CAMP_POINTS_" + point_field}
            var rest: int = int(timer_value) - 1
            actions.append(_action("packet", timer_field, rest))
            if rest == 0:
                var points_after: int = int(point_value)
                if points_after < CampPositiveAddGuard:
                    points_after += 1
                    actions.append(_action("packet", point_field, points_after, event_name))
                    events.append(event_name)
                if points_after < display_cap:
                    actions.append(_action("packet", timer_field, CampRestoreSeconds))
    # The source stores plunder in private SCBaseInfo members, not in m_info.
    if _private != null:
        var private_dict: Dictionary = _private
        if not private_dict.has("m_rob_times_restore_left"):
            return {"safe": false, "reason": "PRIVATE_PLUNDER_TIMER_MISSING"}
        var remain: Variant = private_dict["m_rob_times_restore_left"]
        if remain != null:
            if typeof(remain) != TYPE_INT or int(remain) < 0:
                return {"safe": false, "reason": "INVALID_PLUNDER_TIMER"}
            var count_value: Variant = private_dict.get("m_rob_times", null)
            if typeof(count_value) != TYPE_INT or int(count_value) < 0:
                return {"safe": false, "reason": "INVALID_PLUNDER_COUNT"}
            var new_remain: int = int(remain)
            var new_count: int = int(count_value)
            if new_remain > 0:
                new_remain -= 1
            else:
                new_remain = PlunderRestoreSeconds
                new_count += 1
            if new_count >= PlunderCount:
                new_count = PlunderCount
                new_remain = 0
            actions.append(_action("private", "m_rob_times_restore_left", new_remain))
            actions.append(_action("private", "m_rob_times", new_count, "Event_PlunderTimes_Changed"))
            events.append("Event_PlunderTimes_Changed")
    # Online runs LAST in the source. Preflight it FIRST for atomic block.
    var online_plan: Dictionary = _online.call("inspect_next_tick")
    if not bool(online_plan.get("safe", false)):
        return {"safe": false, "reason": "A8Y_" + String(online_plan.get("reason", "UNKNOWN_ONLINE_DEPENDENCY")), "external_effect": online_plan.get("external_effect", "UNKNOWN")}
    actions.append(_action("packet", "m_onlineTime", int(online_plan["next"])))
    return {"safe": true, "actions": actions, "events": events,
        "online_option_called": bool(online_plan.get("option_called", false)),
        "branch_order": ["roll_level2", "roll_level3", "timed_shop", "ju_bao_pen", "charge_ranking", "camp_war_pve", "camp_war_pvp", "plunder", "online_time"]}

func tick_rehearsal() -> bool:
    var plan: Dictionary = inspect_next_tick()
    if not bool(plan.get("safe", false)):
        _blocked_ticks += 1
        return _fail(String(plan.get("reason", "TICK_PRECHECK_FAILED")))
    var info: Dictionary = _record.get("m_info")
    # Source mutation + event dispatch timing: immediately after each source write.
    # Does not claim rollback of arbitrary external event-handler side effects.
    for act in plan["actions"]:
        var data: Dictionary = info
        if act["target"] == "private":
            data = _private
        data[String(act["field"])] = act["value"]
        var event_name: String = String(act["event"])
        if event_name != "":
            if not bool(_record.call("dispatch_event", event_name)):
                return _fail("EVENT_DISPATCH_FAILED_" + event_name)
            _events.append(event_name)
    _ticks += 1
    last_error = "SOURCE_ORDERED_FULL_TICK_ISOLATED_ONLY"
    return true

func status() -> Dictionary:
    return {"configured": _configured, "ticks": _ticks,
        "blocked_ticks": _blocked_ticks, "events": _events.duplicate(),
        "last_error": last_error, "master_gate_blocked": 14,
        "A8V_Timer_connected": false, "real_OptionManager_connected": false,
        "real_UIChat_connected": false, "real_AntiAddiction_UI_connected": false,
        "GM_or_save_modified": false, "real_player_bound": false,
        "production_ready": false}
