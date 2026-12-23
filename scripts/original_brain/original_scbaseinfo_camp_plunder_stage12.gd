extends RefCounted

# R0.10A8X: isolated, source-ordered CAMP PVE/PVP and PLUNDER restoration.
# This is NOT the complete UpdateTimer. Not connected to A8V Timer or live player.
const Readiness = preload("res://scripts/original_brain/original_scbaseinfo_timer_readiness_stage11.gd")
const FIXTURE_TOKEN = "A8X_EXPLICIT_ISOLATED_SOURCE_FIXTURE_ONLY"
const RESTORE_SECONDS: int = 1800 # Original SCBaseInfo GetCampWarMax*RestoreTime = 30*60
const PLUNDER_COUNT: int = 25 # Model.GameValues LUEDUO_COUNT
const PLUNDER_SECONDS: int = 600 # Model.GameValues LUEDUO_LEFTTIME

var _record: RefCounted = null
var _private_state: Variant = null
var _configured: bool = false
var _ticks: int = 0
var _blocked: int = 0
var _events: Array[String] = []
var last_error: String = "NOT_CONFIGURED"

func _fail(s: String) -> bool:
    last_error = s
    return false

func configure_rehearsal(record: RefCounted, private_state: Variant, token: String) -> bool:
    if _configured:
        return _fail("ALREADY_CONFIGURED")
    if token != FIXTURE_TOKEN:
        return _fail("EXPLICIT_FIXTURE_TOKEN_REQUIRED")
    var r: Dictionary = Readiness.new().audit_readiness()
    if not bool(r.get("valid", false)) or bool(r.get("activation_allowed", true)) or int(r.get("master_gate_blocked", -1)) != 14:
        return _fail("A8R_MASTER_LOCK_NOT_PRESENT")
    if record == null or not record.has_method("is_packet_bound") or not record.has_method("dispatch_event"):
        return _fail("A8M_PLAYER_RECORD_REQUIRED")
    if not bool(record.call("is_packet_bound")):
        return _fail("UNBOUND_PLAYER_PACKET")
    if private_state != null and typeof(private_state) != TYPE_DICTIONARY:
        return _fail("PRIVATE_PLUNDER_STATE_MUST_BE_DICTIONARY_OR_NIL")
    _record = record
    _private_state = private_state # keep reference; source private state is NOT m_info
    _configured = true
    last_error = "CONFIGURED_ISOLATED_ONLY"
    return true

func _preflight(info: Dictionary) -> String:
    # Check all relevant input shapes BEFORE any state mutations.
    for pair in [
        ["m_camp_war_pve_restore_seconds_left", "m_camp_war_pve_points"],
        ["m_camp_war_pvp_restore_seconds_left", "m_camp_war_pvp_points"],
    ]:
        var sec: String = pair[0]
        var points: String = pair[1]
        if info.has(sec) and info[sec] != null:
            if typeof(info[sec]) != TYPE_INT or int(info[sec]) < 0:
                return "INVALID_CAMP_TIMER_" + sec
            if int(info[sec]) > 0:
                if not info.has(points) or typeof(info[points]) != TYPE_INT or int(info[points]) < 0:
                    return "INVALID_CAMP_POINTS_" + points
    if _private_state != null:
        var priv: Dictionary = _private_state
        if not priv.has("m_rob_times_restore_left"):
            return "PRIVATE_PLUNDER_SECONDS_MISSING"
        if priv["m_rob_times_restore_left"] != null:
            if not priv.has("m_rob_times") or typeof(priv["m_rob_times"]) != TYPE_INT or int(priv["m_rob_times"]) < 0:
                return "INVALID_PRIVATE_PLUNDER_COUNT"
            if typeof(priv["m_rob_times_restore_left"]) != TYPE_INT or int(priv["m_rob_times_restore_left"]) < 0:
                return "INVALID_PRIVATE_PLUNDER_SECONDS"
    return ""

func _emit(event_name: String) -> bool:
    _events.append(event_name)
    return bool(_record.call("dispatch_event", event_name))

func tick_cross_branches_rehearsal() -> bool:
    if not _configured or _record == null or not bool(_record.call("is_packet_bound")):
        return _fail("RECORD_UNBOUND_OR_NOT_CONFIGURED")
    var info: Dictionary = _record.get("m_info")
    var error: String = _preflight(info)
    if error != "":
        _blocked += 1
        return _fail(error)
    # Source order: PVE, PVP, plunder. This does NOT run five prior countdowns or online.
    for branch in [
        ["m_camp_war_pve_restore_seconds_left", "m_camp_war_pve_points", "Event_PVEPoints_Changed", 5],
        ["m_camp_war_pvp_restore_seconds_left", "m_camp_war_pvp_points", "Event_PVPPoints_Changed", 10],
    ]:
        var sec: String = branch[0]
        var points: String = branch[1]
        var event_name: String = branch[2]
        var max_restore_points: int = branch[3]
        if info.has(sec) and info[sec] != null and int(info[sec]) > 0:
            info[sec] = int(info[sec]) - 1
            if int(info[sec]) == 0:
                # Original AddCampWarPVE/PVPPoints blocks POSITIVE additions only at 10.
                # PVE's GetCampWarMaxPVEPoints returns 5; do NOT unify these two.
                if int(info[points]) < 10:
                    info[points] = int(info[points]) + 1
                    if not _emit(event_name):
                        return _fail("SOURCE_EVENT_REJECTED_" + event_name)
                if int(info[points]) < max_restore_points:
                    info[sec] = RESTORE_SECONDS
    if _private_state != null:
        var priv: Dictionary = _private_state
        # nil disables plunder branch; numeric 0 is truthy in original Lua.
        if priv["m_rob_times_restore_left"] != null:
            if int(priv["m_rob_times_restore_left"]) > 0:
                priv["m_rob_times_restore_left"] = int(priv["m_rob_times_restore_left"]) - 1
            else:
                priv["m_rob_times_restore_left"] = PLUNDER_SECONDS
                priv["m_rob_times"] = int(priv["m_rob_times"]) + 1
            if int(priv["m_rob_times"]) >= PLUNDER_COUNT:
                priv["m_rob_times"] = PLUNDER_COUNT
                priv["m_rob_times_restore_left"] = 0
            if not _emit("Event_PlunderTimes_Changed"):
                return _fail("SOURCE_PLUNDER_EVENT_REJECTED")
    _ticks += 1
    last_error = "ISOLATED_CROSS_BRANCH_TICK_PASSED_NOT_MASTER_CONNECTED"
    return true

func inspect_online_dependency(info: Dictionary) -> Dictionary:
    # Read-only dependency plan; NOT an implemented anti-addiction service.
    # Source always consults OptionManager at the 900s milestone or nil-online branch.
    if not info.has("m_onlineTime") or info["m_onlineTime"] == null:
        return {"requires_option_manager": true, "may_require_chat": true,
                "may_require_antiaddiction_ui": false, "safe_for_A8W": false,
                "reason": "NIL_ONLINE_TIME_OPTION_MANAGER_CHAT_BRANCH"}
    if typeof(info["m_onlineTime"]) != TYPE_INT or int(info["m_onlineTime"]) < 0:
        return {"requires_option_manager": false, "may_require_chat": false,
                "safe_for_A8W": false, "reason": "INVALID_ONLINE_TIME_TYPE"}
    var boundary: bool = (int(info["m_onlineTime"]) + 1) % 900 == 0
    return {"requires_option_manager": boundary, "may_require_chat": false,
            "may_require_antiaddiction_ui": boundary, "safe_for_A8W": not boundary,
            "reason": "OPTION_MANAGER_MILESTONE_UNPORTABLE" if boundary else "SOURCE_NO_OPTION_CALL_THIS_SECOND"}

func status() -> Dictionary:
    return {"configured": _configured, "ticks": _ticks, "blocked_ticks": _blocked,
        "events": _events.duplicate(), "last_error": last_error,
        "plunder_source_state_is_private": true,
        "A8V_Timer_connected": false, "master_gate_blocked": 14,
        "GBaseInfo_production_bound": false, "GM_or_save_modified": false}
