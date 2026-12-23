extends RefCounted

# R0.10A8W: SOURCE-ORDERED isolated SCBaseInfo.UpdateTimer tick rehearsal.
# Not hooked to A8V Timer or formal GBaseInfo. Does NOT enable Master.
# m_info is the A8M record's SAME Dictionary reference, not a page-local copy.
const Readiness = preload("res://scripts/original_brain/original_scbaseinfo_lifecycle_readiness_stage10.gd")
const FIELDS = [
    "m_level2_roll_card_cd", "m_level3_roll_card_cd",
    "m_timed_shop_seconds_left", "m_ju_bao_pen_seconds_left",
    "m_charge_ranking_list_seconds_left",
]
const EVENTS = [
    "Event_CardRoll_Changed", "Event_CardRoll_Changed",
    "Event_TimedShop_Changed", "Event_JuBaoPen_Changed",
    "Event_RankingCharge_Changed",
]

var _record: RefCounted = null
var _isolated_plunder_state: Variant = null
var _configured: bool = false
var _ticks: int = 0
var _blocked_ticks: int = 0
var _dispatched_events: Array[String] = []
var last_error: String = "NOT_CONFIGURED"

func _fail(reason: String) -> bool:
    last_error = reason
    return false

func configure_rehearsal(record: RefCounted, plunder_private_state: Variant, test_fixture_token: String) -> bool:
    if _configured:
        return _fail("ALREADY_CONFIGURED")
    if test_fixture_token != "A8W_EXPLICIT_ISOLATED_TEST_FIXTURE_ONLY":
        return _fail("ISOLATED_TEST_FIXTURE_TOKEN_REQUIRED")
    var ready: Dictionary = Readiness.new().audit_readiness()
    if not bool(ready.get("valid", false)) or bool(ready.get("activation_allowed", true)) or int(ready.get("master_gate_blocked", -1)) != 14:
        return _fail("A8R_MASTER_LOCK_MISSING")
    if record == null or not record.has_method("is_packet_bound") or not record.has_method("dispatch_event"):
        return _fail("A8M_PACKET_RECORD_AND_DISPATCHER_REQUIRED")
    if not bool(record.call("is_packet_bound")):
        return _fail("UNBOUND_PLAYER_PACKET")
    # Lua nil means plunder branch does not run. An initialized private
    # plunder counter depends on other missing source owners and is blocked.
    _record = record
    _isolated_plunder_state = plunder_private_state
    _configured = true
    last_error = "CONFIGURED_REHEARSAL_ONLY"
    return true

func _preflight(info: Dictionary) -> String:
    if _isolated_plunder_state != null:
        return "PLUNDER_PRIVATE_STATE_UNRESOLVED_NO_PARTIAL_WRITES"
    for f in FIELDS:
        if info.has(f) and info[f] != null:
            if typeof(info[f]) != TYPE_INT or int(info[f]) < 0:
                return "INVALID_PROTOCOL_TIMER_VALUE_" + f
    # Both camp-war branches can invoke GBaseInfo points setters and time
    # getters at zero. Block the full tick whenever their timers are active.
    for f in ["m_camp_war_pve_restore_seconds_left", "m_camp_war_pvp_restore_seconds_left"]:
        if info.has(f) and info[f] != null:
            if typeof(info[f]) != TYPE_INT or int(info[f]) < 0:
                return "INVALID_CAMP_WAR_TIMER_" + f
            if int(info[f]) > 0:
                return "CAMP_WAR_MODEL_DEPENDENCY_NOT_PORTED_" + f
    if not info.has("m_onlineTime") or info["m_onlineTime"] == null:
        return "ONLINE_TIME_NIL_OPTION_AND_CHAT_DEPENDENCY_UNRESOLVED"
    if typeof(info["m_onlineTime"]) != TYPE_INT or int(info["m_onlineTime"]) < 0:
        return "INVALID_ONLINE_TIME_PROTOCOL_VALUE"
    if (int(info["m_onlineTime"]) + 1) % 900 == 0:
        return "ANTI_ADDICTION_OPTION_DEPENDENCY_AT_900_SECOND_BOUNDARY"
    return ""

func tick_rehearsal() -> bool:
    if not _configured or _record == null or not bool(_record.call("is_packet_bound")):
        return _fail("PACKET_NOT_CONFIGURED_OR_UNBOUND")
    var info: Dictionary = _record.get("m_info")
    var reason: String = _preflight(info)
    if reason != "":
        _blocked_ticks += 1
        return _fail(reason)
    for n in range(FIELDS.size()):
        var f: String = FIELDS[n]
        # Lua nil is false, Lua numeric zero is truthy but >0 is false.
        if info.has(f) and info[f] != null and int(info[f]) > 0:
            info[f] = int(info[f]) - 1
            if int(info[f]) == 0:
                var event_name: String = EVENTS[n]
                _dispatched_events.append(event_name)
                if not bool(_record.call("dispatch_event", event_name)):
                    return _fail("EVENT_DISPATCH_REJECTED_" + event_name)
    # Source has the online time branch after camp-war and plunder.
    # Only reached if preflight proved no anti-addiction side effect this tick.
    info["m_onlineTime"] = int(info["m_onlineTime"]) + 1
    _ticks += 1
    last_error = "REHEARSAL_TICK_PASSED_NOT_MASTER_CONNECTED"
    return true

func status() -> Dictionary:
    return {
        "configured": _configured,
        "isolated_only": true,
        "ticks": _ticks,
        "blocked_ticks": _blocked_ticks,
        "events": _dispatched_events.duplicate(),
        "last_error": last_error,
        "A8V_heartbeat_connected": false,
        "master_onloaded_blocked": 14,
        "GM_or_save_modified": false,
        "production_GBaseInfo_bound": false,
    }
