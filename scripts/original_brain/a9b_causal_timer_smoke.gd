extends SceneTree

const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Port = preload("res://scripts/original_brain/original_scbaseinfo_causal_timer_stage16.gd")
const Ready = preload("res://scripts/original_brain/original_scbaseinfo_timer_readiness_stage16.gd")
const TOKEN: String = "A9B_EXPLICIT_ISOLATED_CAUSAL_TIMER_FIXTURE_ONLY"
var heard: Array[String] = []
var packet: Dictionary = {}
var private_state: Dictionary = {}

func _fail(reason: String) -> void:
    push_error("A9B_CAUSAL_TIMER_SMOKE_FAILED " + reason)
    quit(2)

func _card_priority_early(_args: Variant = null) -> void:
    heard.append("card_early")

func _card_mutate_later(_args: Variant = null) -> void:
    heard.append("card_mutates_level3_99")
    packet["m_level3_roll_card_cd"] = 99

func _timed_mutate_online(_args: Variant = null) -> void:
    heard.append("shop_mutates_online_10")
    packet["m_onlineTime"] = 10

func _pve_mutate_points(_args: Variant = null) -> void:
    heard.append("pve_mutates_points_6")
    packet["m_camp_war_pve_points"] = 6

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var ready: Dictionary = Ready.new().audit_readiness()
    if not bool(ready.get("valid", false)) or bool(ready.get("production_ready", true)) or int(ready.get("master_gate_blocked", -1)) != 14:
        _fail("READINESS_MASTER_FENCE_INCOMPLETE")
        return
    var record: RefCounted = Record.new()
    packet = {"m_level2_roll_card_cd": 1, "m_level3_roll_card_cd": 2,
        "m_timed_shop_seconds_left": 1, "m_ju_bao_pen_seconds_left": 1,
        "m_charge_ranking_list_seconds_left": 1,
        "m_camp_war_pve_restore_seconds_left": 1, "m_camp_war_pve_points": 2,
        "m_camp_war_pvp_restore_seconds_left": 1, "m_camp_war_pvp_points": 8,
        "m_onlineTime": 0, "m_antAddiction": 0}
    private_state = {"m_rob_times": 22, "m_rob_times_restore_left": 0}
    record.call("bind_packet_reference", packet)
    var port: RefCounted = Port.new()
    if bool(port.call("configure_rehearsal", record, private_state, {"ANTI_ADDICTION": false}, "WRONG")):
        _fail("TOKEN_FENCE_FAILED")
        return
    if not bool(port.call("configure_rehearsal", record, private_state, {"ANTI_ADDICTION": false}, TOKEN)):
        _fail("VALID_FIXTURE_SETUP_FAILED")
        return
    if bool(port.call("configure_rehearsal", record, private_state, {"ANTI_ADDICTION": false}, TOKEN)):
        _fail("DOUBLE_CONFIGURATION_ACCEPTED")
        return
    var c1: int = int(record.call("add_listener", "Event_CardRoll_Changed", Callable(self, "_card_priority_early"), -10))
    var c2: int = int(record.call("add_listener", "Event_CardRoll_Changed", Callable(self, "_card_mutate_later"), 10))
    record.call("add_listener", "Event_TimedShop_Changed", Callable(self, "_timed_mutate_online"))
    record.call("add_listener", "Event_PVEPoints_Changed", Callable(self, "_pve_mutate_points"))
    var plan: Dictionary = port.call("inspect_next_tick")
    if not bool(plan.get("safe", false)) or not bool(plan.get("callbacks_may_mutate_future_fields", false)) or bool(plan.get("production_allowed", true)):
        _fail("CALLBACK_SOURCE_BOUNDARY_NOT_DETECTED")
        return
    if not bool(port.call("tick_rehearsal")):
        _fail("CAUSAL_REHEARSAL_FAILED " + str(port.get("last_error")))
        return
    if heard != ["card_early", "card_mutates_level3_99", "shop_mutates_online_10", "pve_mutates_points_6"]:
        _fail("EVENT_PRIORITY_OR_IMMEDIATE_ORDER_WRONG " + str(heard))
        return
    if packet["m_level2_roll_card_cd"] != 0 or packet["m_level3_roll_card_cd"] != 98:
        _fail("STALE_SNAPSHOT_OVERWRITE_NOT_FIXED " + str(packet["m_level3_roll_card_cd"]))
        return
    if packet["m_camp_war_pve_points"] != 6 or packet["m_camp_war_pve_restore_seconds_left"] != 0:
        _fail("POST_EVENT_PVE_GETTER_NOT_FRESH")
        return
    if packet["m_camp_war_pvp_points"] != 9 or packet["m_camp_war_pvp_restore_seconds_left"] != 1800:
        _fail("PVP_BRANCH_WRONG")
        return
    if packet["m_onlineTime"] != 11 or private_state["m_rob_times"] != 23 or private_state["m_rob_times_restore_left"] != 600:
        _fail("ONLINE_OR_PLUNDER_MUST_READ_FRESH_STATE")
        return
    var expected: Array[String] = ["Event_CardRoll_Changed", "Event_TimedShop_Changed", "Event_JuBaoPen_Changed", "Event_RankingCharge_Changed", "Event_PVEPoints_Changed", "Event_PVPPoints_Changed", "Event_PlunderTimes_Changed"]
    if port.call("status").get("events") != expected:
        _fail("SOURCE_ORDER_EVENTS_WRONG " + str(port.call("status").get("events")))
        return
    record.call("remove_listener", "Event_CardRoll_Changed", c1)
    record.call("remove_listener", "Event_CardRoll_Changed", c2)
    # Second fixture: no callback mutation, both roll cooldowns expire in the
    # same second. The original emits Event_CardRoll_Changed TWICE.
    var record2: RefCounted = Record.new()
    var p2: Dictionary = {"m_level2_roll_card_cd": 1, "m_level3_roll_card_cd": 1, "m_onlineTime": 0, "m_antAddiction": 0}
    record2.call("bind_packet_reference", p2)
    var port2: RefCounted = Port.new()
    if not bool(port2.call("configure_rehearsal", record2, null, {"ANTI_ADDICTION": false}, TOKEN)) or not bool(port2.call("tick_rehearsal")):
        _fail("DOUBLE_CARD_SOURCE_BRANCH_FAILED")
        return
    if port2.call("status").get("events") != ["Event_CardRoll_Changed", "Event_CardRoll_Changed"] or p2["m_level3_roll_card_cd"] != 0:
        _fail("DOUBLE_CARD_EVENT_COLLAPSED")
        return
    # Initial 900-second UI prerequisite must be detected BEFORE any writes.
    var minor: RefCounted = Record.new()
    var minor_packet: Dictionary = {"m_level2_roll_card_cd": 1, "m_onlineTime": 899, "m_antAddiction": 0}
    minor.call("bind_packet_reference", minor_packet)
    var minor_port: RefCounted = Port.new()
    if not bool(minor_port.call("configure_rehearsal", minor, null, {"ANTI_ADDICTION": true}, TOKEN)):
        _fail("MINOR_SETUP_FAILED")
        return
    if bool(minor_port.call("tick_rehearsal")) or minor_packet["m_level2_roll_card_cd"] != 1 or minor_packet["m_onlineTime"] != 899:
        _fail("INITIAL_EXTERNAL_PREFLIGHT_PARTIAL_WRITE")
        return
    var status: Dictionary = port.call("status")
    if int(status.get("ticks", -1)) != 1 or bool(status.get("production_ready", true)) or bool(status.get("A8V_Timer_connected", true)) or bool(status.get("real_callbacks_rollback_guaranteed", true)):
        _fail("REAL_PLAYER_PRODUCTION_GATE_INCORRECT")
        return
    print("A9B_CAUSAL_TIMER_SMOKE_PASS source_branches=9 immediate_events=PASS callback_write_99_to_98=PASS fresh_camp_post_event=PASS fresh_online=PASS duplicate_card_events=2 initial_external_preflight=BLOCKED master_blocked=14")
    print("A9B_BOUNDARY isolated_only=1 callback_rollback_unproven=1 A8V_timer_unhooked=1 no_real_listener_graph=1 no_OptionManager=1 no_master=1 no_real_player=1 no_GM=1 no_save=1 no_main=1 no_HUD=1")
    quit(0)
