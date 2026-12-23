extends RefCounted

# A9B: original causal read -> write -> immediate dispatch, isolated rehearsal.
# A8Z validates the complete initial tick; A9A proved that executing its
# precomputed actions can clobber a later field changed by a callback.
# Here actions are recomputed branch by branch from the SAME m_info Dictionary.
# Revalidation is NOT transactional callback rollback. Never mount this to A8V.
const Full14 = preload("res://scripts/original_brain/original_scbaseinfo_full_timer_stage14.gd")
const Boundary15 = preload("res://scripts/original_brain/original_timer_event_boundary_stage15.gd")
const Online13 = preload("res://scripts/original_brain/original_scbaseinfo_online_stage13.gd")
const Token: String = "A9B_EXPLICIT_ISOLATED_CAUSAL_TIMER_FIXTURE_ONLY"
const Countdowns = [
    ["m_level2_roll_card_cd", "Event_CardRoll_Changed"],
    ["m_level3_roll_card_cd", "Event_CardRoll_Changed"],
    ["m_timed_shop_seconds_left", "Event_TimedShop_Changed"],
    ["m_ju_bao_pen_seconds_left", "Event_JuBaoPen_Changed"],
    ["m_charge_ranking_list_seconds_left", "Event_RankingCharge_Changed"],
]
const Camps = [
    ["m_camp_war_pve_restore_seconds_left", "m_camp_war_pve_points", "Event_PVEPoints_Changed", 5],
    ["m_camp_war_pvp_restore_seconds_left", "m_camp_war_pvp_points", "Event_PVPPoints_Changed", 10],
]
const RestoreSeconds: int = 1800
const CampAddGuard: int = 10
const PlunderMax: int = 25
const PlunderSeconds: int = 600

var _record: RefCounted = null
var _private: Variant = null
var _upstream: RefCounted = null
var _online: RefCounted = null
var _configured: bool = false
var _busy: bool = false
var _ticks: int = 0
var _blocked_ticks: int = 0
var _events: Array[String] = []
var _nontransactional_failure: bool = false
var last_error: String = "NOT_CONFIGURED"

func _fail(reason: String) -> bool:
    last_error = reason
    return false

func configure_rehearsal(record: RefCounted, private_plunder: Variant, option_snapshot: Dictionary, token: String) -> bool:
    if _configured:
        return _fail("ALREADY_CONFIGURED")
    if token != Token:
        return _fail("EXPLICIT_ISOLATED_FIXTURE_TOKEN_REQUIRED")
    if record == null or not record.has_method("is_packet_bound") or not bool(record.call("is_packet_bound")):
        return _fail("BOUND_A8M_PACKET_REQUIRED")
    if private_plunder != null and typeof(private_plunder) != TYPE_DICTIONARY:
        return _fail("INVALID_PRIVATE_PLUNDER_TYPE")
    var upstream: RefCounted = Full14.new()
    if not bool(upstream.call("configure_rehearsal", record, private_plunder, option_snapshot, "A8Z_EXPLICIT_ISOLATED_FULL_TICK_FIXTURE_ONLY")):
        return _fail("A8Z_FULL_SOURCE_PREFLIGHT_NOT_READY")
    var online: RefCounted = Online13.new()
    if not bool(online.call("configure_rehearsal", record, option_snapshot, "A8Y_EXPLICIT_ISOLATED_ONLINE_FIXTURE_ONLY")):
        return _fail("A8Y_ONLINE_SOURCE_PORT_NOT_READY")
    _record = record
    _private = private_plunder
    _upstream = upstream
    _online = online
    _configured = true
    last_error = "ISOLATED_CAUSAL_REHEARSAL_CONFIGURED"
    return true

func inspect_next_tick() -> Dictionary:
    if not _configured or _busy or _record == null:
        return {"safe": false, "reason": "NOT_CONFIGURED_OR_REENTRANT", "production_allowed": false}
    var source_plan: Dictionary = _upstream.call("inspect_next_tick")
    if not bool(source_plan.get("safe", false)):
        return {"safe": false, "reason": String(source_plan.get("reason", "A8Z_PREFLIGHT_FAILED")), "production_allowed": false}
    var boundary: Dictionary = Boundary15.new().audit_event_boundary(_record, source_plan)
    if not bool(boundary.get("valid", false)) or bool(boundary.get("production_allowed", true)):
        return {"safe": false, "reason": "A9A_SOURCE_EVENT_BOUNDARY_NOT_READY", "production_allowed": false}
    return {"safe": true, "branch_count": 9, "initial_plan_only": true,
        "callbacks_may_mutate_future_fields": not bool(boundary.get("no_callbacks_in_isolated_snapshot", false)),
        "real_callback_rollback": false, "production_allowed": false,
        "owner_handoff": false, "master_blocked": 14}

func _abort_after_start(reason: String) -> bool:
    # An arbitrary callback might already have fired: NEVER claim rollback.
    _busy = false
    _nontransactional_failure = true
    return _fail("NONTRANSACTIONAL_CALLBACK_OR_RUNTIME_FAILURE_" + reason)

func _emit(event_name: String) -> bool:
    if not bool(_record.call("dispatch_event", event_name)):
        return false
    _events.append(event_name)
    return true

func _fresh_int_or_nil(d: Dictionary, key: String) -> bool:
    var value: Variant = d.get(key, null)
    return value == null or (typeof(value) == TYPE_INT and int(value) >= 0)

func tick_rehearsal() -> bool:
    var ready: Dictionary = inspect_next_tick()
    if not bool(ready.get("safe", false)):
        _blocked_ticks += 1
        return _fail(String(ready.get("reason", "INITIAL_PREFLIGHT_BLOCKED")))
    _busy = true
    var info: Dictionary = _record.get("m_info") # original shared Dictionary, no snapshot commit
    # 1..5: read EACH countdown only when this source branch is reached.
    for entry in Countdowns:
        var key: String = String(entry[0])
        if not _fresh_int_or_nil(info, key):
            return _abort_after_start("CALLBACK_CHANGED_COUNTDOWN_TYPE_" + key)
        var raw: Variant = info.get(key, null)
        if raw != null and int(raw) > 0:
            info[key] = int(raw) - 1
            if int(info[key]) == 0 and not _emit(String(entry[1])):
                return _abort_after_start("EVENT_DISPATCH_" + String(entry[1]))
    # 6..7: source AddCampWarPVE/PVPPoints(1), immediate event, then
    # re-read GetCampWar...Points() AFTER the listener for restart decision.
    for camp in Camps:
        var timer_key: String = String(camp[0])
        var points_key: String = String(camp[1])
        var event_name: String = String(camp[2])
        var display_cap: int = int(camp[3])
        if not _fresh_int_or_nil(info, timer_key):
            return _abort_after_start("CALLBACK_CHANGED_CAMP_TIMER_TYPE_" + timer_key)
        var raw_timer: Variant = info.get(timer_key, null)
        if raw_timer == null or int(raw_timer) <= 0:
            continue
        if not _fresh_int_or_nil(info, points_key) or info.get(points_key, null) == null:
            return _abort_after_start("CALLBACK_CHANGED_CAMP_POINTS_TYPE_" + points_key)
        info[timer_key] = int(raw_timer) - 1
        if int(info[timer_key]) == 0:
            if int(info[points_key]) < CampAddGuard:
                info[points_key] = int(info[points_key]) + 1
                if not _emit(event_name):
                    return _abort_after_start("EVENT_DISPATCH_" + event_name)
            if not _fresh_int_or_nil(info, points_key) or info.get(points_key, null) == null:
                return _abort_after_start("CALLBACK_CHANGED_POST_EVENT_CAMP_POINTS_TYPE_" + points_key)
            if int(info[points_key]) < display_cap:
                info[timer_key] = RestoreSeconds
    # 8: plunder runs every second while private timer is not nil.
    if _private != null:
        var priv: Dictionary = _private
        if not priv.has("m_rob_times_restore_left"):
            return _abort_after_start("PRIVATE_TIMER_MISSING")
        var rest: Variant = priv["m_rob_times_restore_left"]
        if rest != null:
            if not _fresh_int_or_nil(priv, "m_rob_times_restore_left") or not _fresh_int_or_nil(priv, "m_rob_times") or priv.get("m_rob_times", null) == null:
                return _abort_after_start("CALLBACK_CHANGED_PLUNDER_STATE_TYPE")
            if int(rest) > 0:
                priv["m_rob_times_restore_left"] = int(rest) - 1
            else:
                priv["m_rob_times_restore_left"] = PlunderSeconds
                priv["m_rob_times"] = int(priv["m_rob_times"]) + 1
            if int(priv["m_rob_times"]) >= PlunderMax:
                priv["m_rob_times"] = PlunderMax
                priv["m_rob_times_restore_left"] = 0
            if not _emit("Event_PlunderTimes_Changed"):
                return _abort_after_start("EVENT_DISPATCH_Event_PlunderTimes_Changed")
    # 9: online branch MUST read latest online time after prior listeners.
    # Real UI dependency changes after callbacks cannot be atomically undone;
    # such callbacks are rehearsal-only until a production effect fence exists.
    var online_plan: Dictionary = _online.call("inspect_next_tick")
    if not bool(online_plan.get("safe", false)):
        return _abort_after_start("ONLINE_LATE_EXTERNAL_DEPENDENCY_" + String(online_plan.get("reason", "UNKNOWN")))
    info["m_onlineTime"] = int(online_plan["next"])
    _ticks += 1
    _busy = false
    last_error = "ISOLATED_CAUSAL_SOURCE_ORDER_NO_STALE_SNAPSHOT_WRITE"
    return true

func status() -> Dictionary:
    return {"configured": _configured, "ticks": _ticks, "blocked_ticks": _blocked_ticks,
        "events": _events.duplicate(), "last_error": last_error,
        "nontransactional_runtime_failure_possible": _nontransactional_failure,
        "immediate_callbacks": true, "fresh_reads_per_branch": true,
        "production_ready": false, "master_gate_blocked": 14,
        "A8V_Timer_connected": false, "real_OptionManager_connected": false,
        "real_callbacks_rollback_guaranteed": false, "real_player_bound": false,
        "GM_or_save_modified": false}
