extends SceneTree

const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Port = preload("res://scripts/original_brain/original_scbaseinfo_camp_plunder_stage12.gd")
const Readiness = preload("res://scripts/original_brain/original_scbaseinfo_timer_readiness_stage12.gd")
const TOKEN = "A8X_EXPLICIT_ISOLATED_SOURCE_FIXTURE_ONLY"

var _heard: Array[String] = []

func _fail(reason: String) -> void:
    push_error("A8X_MODEL_SMOKE_FAILED " + reason)
    quit(2)

func _pve(_v: Variant = null) -> void:
    _heard.append("Event_PVEPoints_Changed")
func _pvp(_v: Variant = null) -> void:
    _heard.append("Event_PVPPoints_Changed")
func _plunder(_v: Variant = null) -> void:
    _heard.append("Event_PlunderTimes_Changed")

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var readiness: Dictionary = Readiness.new().audit_readiness()
    if not bool(readiness.get("valid", false)) or bool(readiness.get("activation_allowed", true)) or int(readiness.get("master_gate_blocked", -1)) != 14:
        _fail("MASTER_GATE_MUST_STAY_LOCKED")
        return
    var record: RefCounted = Record.new()
    var port: RefCounted = Port.new()
    if bool(port.call("configure_rehearsal", record, null, TOKEN)):
        _fail("UNBOUND_RECORD_ACCEPTED")
        return
    var packet: Dictionary = {"m_camp_war_pve_points": 2,
        "m_camp_war_pve_restore_seconds_left": 1,
        "m_camp_war_pvp_points": 8,
        "m_camp_war_pvp_restore_seconds_left": 1,
        "m_onlineTime": 0}
    var private_plunder: Dictionary = {"m_rob_times": 22, "m_rob_times_restore_left": 0}
    record.call("bind_packet_reference", packet)
    if bool(port.call("configure_rehearsal", record, private_plunder, "INVALID")):
        _fail("BAD_TOKEN_ACCEPTED")
        return
    if not bool(port.call("configure_rehearsal", record, private_plunder, TOKEN)):
        _fail("SOURCE_FIXTURE_CONFIG_REFUSED")
        return
    if bool(port.call("configure_rehearsal", record, private_plunder, TOKEN)):
        _fail("DOUBLE_CONFIG_ACCEPTED")
        return
    record.call("add_listener", "Event_PVEPoints_Changed", Callable(self, "_pve"))
    record.call("add_listener", "Event_PVPPoints_Changed", Callable(self, "_pvp"))
    record.call("add_listener", "Event_PlunderTimes_Changed", Callable(self, "_plunder"))
    if not bool(port.call("tick_cross_branches_rehearsal")):
        _fail("TICK1_FAILED")
        return
    var expected: Array[String] = ["Event_PVEPoints_Changed", "Event_PVPPoints_Changed", "Event_PlunderTimes_Changed"]
    var live: Dictionary = port.call("status")
    if _heard != expected or live.get("events") != expected:
        _fail("EVENT_ORDER_WRONG_TICK1" + str(_heard))
        return
    if int(packet["m_camp_war_pve_points"]) != 3 or int(packet["m_camp_war_pve_restore_seconds_left"]) != 1800 or int(packet["m_camp_war_pvp_points"]) != 9 or int(packet["m_camp_war_pvp_restore_seconds_left"]) != 1800 or int(private_plunder["m_rob_times"]) != 23 or int(private_plunder["m_rob_times_restore_left"]) != 600:
        _fail("SOURCED_PVE_PVP_PLUNDER_RESTORATION_VALUES_WRONG")
        return
    packet["m_camp_war_pve_points"] = 4
    packet["m_camp_war_pve_restore_seconds_left"] = 1
    packet["m_camp_war_pvp_points"] = 9
    packet["m_camp_war_pvp_restore_seconds_left"] = 1
    private_plunder["m_rob_times"] = 24
    private_plunder["m_rob_times_restore_left"] = 1
    if not bool(port.call("tick_cross_branches_rehearsal")):
        _fail("TICK2_FAILED")
        return
    if int(packet["m_camp_war_pve_points"]) != 5 or int(packet["m_camp_war_pve_restore_seconds_left"]) != 0 or int(packet["m_camp_war_pvp_points"]) != 10 or int(packet["m_camp_war_pvp_restore_seconds_left"]) != 0 or int(private_plunder["m_rob_times"]) != 24 or int(private_plunder["m_rob_times_restore_left"]) != 0:
        _fail("CAMP_CAP_OR_PLUNDER_1_TO_ZERO_WRONG")
        return
    packet["m_camp_war_pve_points"] = 5
    packet["m_camp_war_pve_restore_seconds_left"] = 1
    packet["m_camp_war_pvp_points"] = 10
    packet["m_camp_war_pvp_restore_seconds_left"] = 1
    private_plunder["m_rob_times"] = 24
    private_plunder["m_rob_times_restore_left"] = 0
    var before: int = _heard.size()
    if not bool(port.call("tick_cross_branches_rehearsal")):
        _fail("TICK3_FAILED")
        return
    # Source PVE positive cap is 10 rather than the PVE display/recovery max 5.
    if int(packet["m_camp_war_pve_points"]) != 6 or int(packet["m_camp_war_pve_restore_seconds_left"]) != 0 or int(packet["m_camp_war_pvp_points"]) != 10 or int(private_plunder["m_rob_times"]) != 25 or int(private_plunder["m_rob_times_restore_left"]) != 0:
        _fail("PVE_5_TO_6_OR_PLUNDER_CEILING_SOURCE_SEMANTICS_LOST")
        return
    if _heard.size() != before + 2 or _heard[before] != "Event_PVEPoints_Changed" or _heard[before + 1] != "Event_PlunderTimes_Changed":
        _fail("PVP_CAP_MUST_NOT_EMIT_EVENT")
        return
    packet["m_camp_war_pve_points"] = 10
    packet["m_camp_war_pve_restore_seconds_left"] = 1
    before = _heard.size()
    if not bool(port.call("tick_cross_branches_rehearsal")) or int(packet["m_camp_war_pve_points"]) != 10 or int(packet["m_camp_war_pve_restore_seconds_left"]) != 0 or _heard.size() != before + 1:
        _fail("POSITIVE_ADD_GUARD_AT_10_NOT_RESPECTED")
        return
    packet["m_camp_war_pve_points"] = 2
    packet["m_camp_war_pve_restore_seconds_left"] = 1
    packet["m_camp_war_pvp_points"] = "BAD"
    packet["m_camp_war_pvp_restore_seconds_left"] = 1
    before = _heard.size()
    if bool(port.call("tick_cross_branches_rehearsal")) or int(packet["m_camp_war_pve_restore_seconds_left"]) != 1 or int(packet["m_camp_war_pve_points"]) != 2 or _heard.size() != before:
        _fail("BAD_PVP_INPUT_CAUSED_PARTIAL_PVE_WRITE")
        return
    packet["m_camp_war_pvp_points"] = 8
    private_plunder["m_rob_times_restore_left"] = null
    packet["m_camp_war_pve_restore_seconds_left"] = 0
    packet["m_camp_war_pvp_restore_seconds_left"] = 0
    before = _heard.size()
    if not bool(port.call("tick_cross_branches_rehearsal")) or _heard.size() != before:
        _fail("NIL_PRIVATE_PLUNDER_MUST_SKIP_ENTIRE_BRANCH")
        return
    var at_899: Dictionary = port.call("inspect_online_dependency", {"m_onlineTime": 899})
    var at_nil: Dictionary = port.call("inspect_online_dependency", {})
    var at_zero: Dictionary = port.call("inspect_online_dependency", {"m_onlineTime": 0})
    if bool(at_899.get("safe_for_A8W", true)) or not bool(at_899.get("requires_option_manager", false)) or bool(at_nil.get("safe_for_A8W", true)) or not bool(at_nil.get("may_require_chat", false)) or not bool(at_zero.get("safe_for_A8W", false)):
        _fail("ANTI_ADDICTION_DEPENDENCY_PREVIEW_INCORRECT")
        return
    var stat: Dictionary = port.call("status")
    if int(stat.get("blocked_ticks", -1)) != 1 or int(stat.get("ticks", -1)) != 5 or bool(stat.get("A8V_Timer_connected", true)) or int(stat.get("master_gate_blocked", -1)) != 14:
        _fail("ISOLATION_AND_GATE_STATUS_WRONG " + str(stat))
        return
    print("A8X_SCBASEINFO_CAMP_PLUNDER_SMOKE_PASS pve_cap_guard=10 pve_recovery_max=5 pvp_max=10 restore_sec=1800 plunder_cap=25 plunder_sec=600 no_partial_preflight=1")
    print("A8X_BOUNDARY isolated_cross_branches_only=1 antiaddiction_ledger_only=1 no_A8V_timer_hook=1 no_real_player=1 no_master=1 no_GM=1 no_save=1 no_main=1")
    quit(0)
