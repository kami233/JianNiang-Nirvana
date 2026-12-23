extends SceneTree

const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Port = preload("res://scripts/original_brain/original_scbaseinfo_full_timer_stage14.gd")
const Readiness = preload("res://scripts/original_brain/original_scbaseinfo_timer_readiness_stage14.gd")
const TOKEN: String = "A8Z_EXPLICIT_ISOLATED_FULL_TICK_FIXTURE_ONLY"
var heard: Array[String] = []

func _fail(reason: String) -> void:
    push_error("A8Z_FULL_TIMER_SMOKE_FAILED " + reason)
    quit(2)

func _card(_v: Variant = null) -> void:
    heard.append("Event_CardRoll_Changed")
func _shop(_v: Variant = null) -> void:
    heard.append("Event_TimedShop_Changed")
func _pen(_v: Variant = null) -> void:
    heard.append("Event_JuBaoPen_Changed")
func _rank(_v: Variant = null) -> void:
    heard.append("Event_RankingCharge_Changed")
func _pve(_v: Variant = null) -> void:
    heard.append("Event_PVEPoints_Changed")
func _pvp(_v: Variant = null) -> void:
    heard.append("Event_PVPPoints_Changed")
func _plunder(_v: Variant = null) -> void:
    heard.append("Event_PlunderTimes_Changed")

func _initialize() -> void:
    call_deferred("_run")

func _listen(record: RefCounted) -> void:
    for name_and_callback in [
        ["Event_CardRoll_Changed", Callable(self, "_card")],
        ["Event_TimedShop_Changed", Callable(self, "_shop")],
        ["Event_JuBaoPen_Changed", Callable(self, "_pen")],
        ["Event_RankingCharge_Changed", Callable(self, "_rank")],
        ["Event_PVEPoints_Changed", Callable(self, "_pve")],
        ["Event_PVPPoints_Changed", Callable(self, "_pvp")],
        ["Event_PlunderTimes_Changed", Callable(self, "_plunder")],
    ]:
        record.call("add_listener", name_and_callback[0], name_and_callback[1])

func _run() -> void:
    var ready: Dictionary = Readiness.new().audit_readiness()
    if not bool(ready.get("valid", false)) or bool(ready.get("activation_allowed", true)) or int(ready.get("master_gate_blocked", -1)) != 14:
        _fail("MASTER_LOCK_MUST_REMAIN_14")
        return
    var record: RefCounted = Record.new()
    var port: RefCounted = Port.new()
    if bool(port.call("configure_rehearsal", record, null, {"ANTI_ADDICTION": false}, TOKEN)):
        _fail("UNBOUND_RECORD_ACCEPTED")
        return
    var info: Dictionary = {
        "m_level2_roll_card_cd": 1, "m_level3_roll_card_cd": 1,
        "m_timed_shop_seconds_left": 1, "m_ju_bao_pen_seconds_left": 1,
        "m_charge_ranking_list_seconds_left": 1,
        "m_camp_war_pve_points": 2, "m_camp_war_pve_restore_seconds_left": 1,
        "m_camp_war_pvp_points": 8, "m_camp_war_pvp_restore_seconds_left": 1,
        "m_onlineTime": 0, "m_antAddiction": 0,
    }
    var private_state: Dictionary = {"m_rob_times": 22, "m_rob_times_restore_left": 0}
    record.call("bind_packet_reference", info)
    if bool(port.call("configure_rehearsal", record, private_state, {"ANTI_ADDICTION": false}, "WRONG")):
        _fail("INVALID_TOKEN_ACCEPTED")
        return
    if not bool(port.call("configure_rehearsal", record, private_state, {"ANTI_ADDICTION": false}, TOKEN)):
        _fail("VALID_SOURCE_FIXTURE_REFUSED")
        return
    if bool(port.call("configure_rehearsal", record, private_state, {"ANTI_ADDICTION": false}, TOKEN)):
        _fail("DOUBLE_CONFIG_ACCEPTED")
        return
    _listen(record)
    var plan: Dictionary = port.call("inspect_next_tick")
    if not bool(plan.get("safe", false)) or plan.get("branch_order", []).size() != 9:
        _fail("FULL_SOURCE_BRANCH_PLAN_INVALID")
        return
    if not bool(port.call("tick_rehearsal")):
        _fail("SOURCE_TICK_1_REFUSED " + str(port.get("last_error")))
        return
    var expected: Array[String] = [
        "Event_CardRoll_Changed", "Event_CardRoll_Changed",
        "Event_TimedShop_Changed", "Event_JuBaoPen_Changed", "Event_RankingCharge_Changed",
        "Event_PVEPoints_Changed", "Event_PVPPoints_Changed", "Event_PlunderTimes_Changed",
    ]
    if heard != expected or port.call("status").get("events") != expected:
        _fail("FULL_SOURCE_EVENT_ORDER_OR_DUPLICATE_CARD_EVENTS_WRONG " + str(heard))
        return
    for field in ["m_level2_roll_card_cd", "m_level3_roll_card_cd", "m_timed_shop_seconds_left", "m_ju_bao_pen_seconds_left", "m_charge_ranking_list_seconds_left"]:
        if int(info[field]) != 0:
            _fail("COUNTDOWN_NOT_ZERO_" + field)
            return
    if int(info["m_camp_war_pve_points"]) != 3 or int(info["m_camp_war_pve_restore_seconds_left"]) != 1800 or int(info["m_camp_war_pvp_points"]) != 9 or int(info["m_camp_war_pvp_restore_seconds_left"]) != 1800 or int(private_state["m_rob_times"]) != 23 or int(private_state["m_rob_times_restore_left"]) != 600 or int(info["m_onlineTime"]) != 1:
        _fail("FULL_TICK_PVE_PVP_PLUNDER_ONLINE_WRONG")
        return
    if not bool(port.call("tick_rehearsal")) or heard.size() != 9 or int(info["m_onlineTime"]) != 2 or int(private_state["m_rob_times_restore_left"]) != 599:
        _fail("SECOND_TICK_PLUNDER_EVENT_EACH_SECOND")
        return
    # Preserve PVE 10-vs-5 discrepancy; PVP at 10 does NOT add or dispatch.
    info["m_camp_war_pve_points"] = 5
    info["m_camp_war_pve_restore_seconds_left"] = 1
    info["m_camp_war_pvp_points"] = 10
    info["m_camp_war_pvp_restore_seconds_left"] = 1
    private_state["m_rob_times_restore_left"] = null
    if not bool(port.call("tick_rehearsal")) or int(info["m_camp_war_pve_points"]) != 6 or int(info["m_camp_war_pve_restore_seconds_left"]) != 0 or int(info["m_camp_war_pvp_points"]) != 10 or heard.size() != 10 or heard[9] != "Event_PVEPoints_Changed":
        _fail("PVE_5_TO_6_PVP_10_NO_EVENT")
        return
    # Late online external dependence must refuse BEFORE ANY countdown change.
    var minor: RefCounted = Record.new()
    var minor_info: Dictionary = {"m_level2_roll_card_cd": 1, "m_camp_war_pve_points": 2, "m_camp_war_pve_restore_seconds_left": 1, "m_onlineTime": 899, "m_antAddiction": 0}
    minor.call("bind_packet_reference", minor_info)
    var minor_private: Dictionary = {"m_rob_times": 20, "m_rob_times_restore_left": 0}
    var minor_port: RefCounted = Port.new()
    if not bool(minor_port.call("configure_rehearsal", minor, minor_private, {"ANTI_ADDICTION": true}, TOKEN)):
        _fail("MINOR_FIXTURE_REFUSED")
        return
    plan = minor_port.call("inspect_next_tick")
    if bool(plan.get("safe", true)) or not String(plan.get("reason", "")).contains("REQUIRES_REAL_SHOW_ANTI_ADDICTION"):
        _fail("900_SECOND_UI_DEPENDENCY_NOT_BLOCKED")
        return
    if bool(minor_port.call("tick_rehearsal")) or int(minor_info["m_level2_roll_card_cd"]) != 1 or int(minor_info["m_camp_war_pve_restore_seconds_left"]) != 1 or int(minor_private["m_rob_times"]) != 20 or int(minor_info["m_onlineTime"]) != 899:
        _fail("900_SECOND_CAUSED_PARTIAL_WRITES")
        return
    minor_info["m_onlineTime"] = null
    if bool(minor_port.call("tick_rehearsal")) or int(minor_info["m_level2_roll_card_cd"]) != 1 or minor_info["m_onlineTime"] != null:
        _fail("NIL_ONLINE_CHAT_DEPENDENCY_CAUSED_PARTIAL_WRITES")
        return
    minor_info["m_onlineTime"] = 0
    minor_info["m_camp_war_pve_points"] = "INVALID"
    if bool(minor_port.call("tick_rehearsal")) or int(minor_info["m_level2_roll_card_cd"]) != 1 or int(minor_private["m_rob_times"]) != 20:
        _fail("INVALID_CAMP_POINTS_CAUSED_PARTIAL_WRITES")
        return
    if int(minor_port.call("status").get("blocked_ticks", -1)) != 3:
        _fail("BLOCKED_TICK_COUNT_WRONG")
        return
    var final_state: Dictionary = port.call("status")
    if int(final_state.get("ticks", -1)) != 3 or bool(final_state.get("A8V_Timer_connected", true)) or int(final_state.get("master_gate_blocked", -1)) != 14:
        _fail("PRODUCTION_BOUNDARY_NOT_RESPECTED")
        return
    print("A8Z_FULL_TIMER_SMOKE_PASS branches=9 source_events=8 same_second_card_events=2 plunder_event_each_second=1 pve_5_to_6=1 offline_dependency_atomic_preflight=1 blocked=3")
    print("A8Z_BOUNDARY isolated_full_rehearsal_only=1 no_A8V_Timer_hook=1 no_master=1 no_real_player=1 no_GM=1 no_save=1 no_main=1 no_HUD=1")
    quit(0)
