extends SceneTree

const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const TimerPort = preload("res://scripts/original_brain/original_scbaseinfo_update_timer_stage11.gd")
const Readiness = preload("res://scripts/original_brain/original_scbaseinfo_timer_readiness_stage11.gd")
const TOKEN = "A8W_EXPLICIT_ISOLATED_TEST_FIXTURE_ONLY"

var _heard: Array[String] = []

func _fail(message: String) -> void:
    push_error("A8W_TIMER_SMOKE_FAILED " + message)
    quit(2)

func _event_a(_v: Variant = null) -> void:
    _heard.append("Event_CardRoll_Changed")
func _event_b(_v: Variant = null) -> void:
    _heard.append("Event_TimedShop_Changed")
func _event_c(_v: Variant = null) -> void:
    _heard.append("Event_JuBaoPen_Changed")
func _event_d(_v: Variant = null) -> void:
    _heard.append("Event_RankingCharge_Changed")

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var readiness: Dictionary = Readiness.new().audit_readiness()
    if not bool(readiness.get("valid", false)) or bool(readiness.get("activation_allowed", true)) or int(readiness.get("master_gate_blocked", -1)) != 14:
        _fail("MASTER_LOCK_MUST_REMAIN_14")
        return
    var record: RefCounted = Record.new()
    var port: RefCounted = TimerPort.new()
    if bool(port.call("configure_rehearsal", record, null, TOKEN)):
        _fail("UNBOUND_PACKET_SHOULD_REFUSE")
        return
    var fixture: Dictionary = {
        "m_level2_roll_card_cd": 1,
        "m_level3_roll_card_cd": 1,
        "m_timed_shop_seconds_left": 1,
        "m_ju_bao_pen_seconds_left": 1,
        "m_charge_ranking_list_seconds_left": 1,
        "m_camp_war_pve_restore_seconds_left": 0,
        "m_camp_war_pvp_restore_seconds_left": 0,
        "m_onlineTime": 0,
    }
    record.call("bind_packet_reference", fixture)
    if bool(port.call("configure_rehearsal", record, null, "INVALID")):
        _fail("FIXTURE_TOKEN_SHOULD_REFUSE")
        return
    if not bool(port.call("configure_rehearsal", record, null, TOKEN)):
        _fail("EXPLICIT_FIXTURE_SHOULD_CONFIGURE")
        return
    if bool(port.call("configure_rehearsal", record, null, TOKEN)):
        _fail("DOUBLE_CONFIGURE_NOT_ALLOWED")
        return
    record.call("add_listener", "Event_CardRoll_Changed", Callable(self, "_event_a"))
    record.call("add_listener", "Event_TimedShop_Changed", Callable(self, "_event_b"))
    record.call("add_listener", "Event_JuBaoPen_Changed", Callable(self, "_event_c"))
    record.call("add_listener", "Event_RankingCharge_Changed", Callable(self, "_event_d"))
    if not bool(port.call("tick_rehearsal")):
        _fail("INITIAL_5_COUNTDOWNS_TICK_FAILED")
        return
    var expected: Array[String] = [
        "Event_CardRoll_Changed", "Event_CardRoll_Changed",
        "Event_TimedShop_Changed", "Event_JuBaoPen_Changed",
        "Event_RankingCharge_Changed",
    ]
    var live: Dictionary = port.call("status")
    if _heard != expected or live.get("events") != expected:
        _fail("SOURCE_ZERO_EVENT_ORDER_OR_COUNT_WRONG " + str(_heard))
        return
    for f in ["m_level2_roll_card_cd", "m_level3_roll_card_cd", "m_timed_shop_seconds_left", "m_ju_bao_pen_seconds_left", "m_charge_ranking_list_seconds_left"]:
        if int(fixture[f]) != 0:
            _fail("TIMER_NOT_ZERO_" + f)
            return
    if int(fixture["m_onlineTime"]) != 1:
        _fail("LUA_ZERO_IS_TRUTHY_ONLINE_TIME_MUST_INCREMENT")
        return
    if not bool(port.call("tick_rehearsal")) or int(fixture["m_onlineTime"]) != 2 or _heard.size() != 5:
        _fail("NO_DUPLICATE_EVENTS_WHEN_ALREADY_ZERO")
        return
    fixture["m_level2_roll_card_cd"] = 2
    fixture["m_timed_shop_seconds_left"] = 2
    if not bool(port.call("tick_rehearsal")) or int(fixture["m_level2_roll_card_cd"]) != 1 or int(fixture["m_timed_shop_seconds_left"]) != 1 or _heard.size() != 5:
        _fail("COUNTDOWN_GT1_MUST_NOT_EVENT")
        return
    # Prevent ALL partial changes when reaching anti-addiction check on same tick.
    fixture["m_onlineTime"] = 899
    var before_l2: int = int(fixture["m_level2_roll_card_cd"])
    if bool(port.call("tick_rehearsal")) or int(fixture["m_onlineTime"]) != 899 or int(fixture["m_level2_roll_card_cd"]) != before_l2:
        _fail("ANTI_ADDICTION_BOUNDARY_MUST_ATOMICALLY_BLOCK")
        return
    fixture["m_onlineTime"] = 10
    fixture["m_camp_war_pve_restore_seconds_left"] = 1
    if bool(port.call("tick_rehearsal")) or int(fixture["m_level2_roll_card_cd"]) != before_l2 or int(fixture["m_camp_war_pve_restore_seconds_left"]) != 1:
        _fail("CAMP_WAR_DEPENDENCY_MUST_ATOMICALLY_BLOCK")
        return
    fixture["m_camp_war_pve_restore_seconds_left"] = 0
    fixture.erase("m_onlineTime")
    if bool(port.call("tick_rehearsal")) or int(fixture["m_level2_roll_card_cd"]) != before_l2:
        _fail("NIL_ONLINE_OPTION_CHAT_DEPENDENCY_MUST_BLOCK")
        return
    fixture["m_onlineTime"] = 10
    var plunder_port: RefCounted = TimerPort.new()
    if not bool(plunder_port.call("configure_rehearsal", record, 20, TOKEN)) or bool(plunder_port.call("tick_rehearsal")):
        _fail("PLUNDER_PRIVATE_STATE_MUST_BLOCK")
        return
    if int(fixture["m_level2_roll_card_cd"]) != before_l2 or int(fixture["m_onlineTime"]) != 10:
        _fail("BLOCKED_TICKS_MUTATED_SHARED_PACKET")
        return
    var final_status: Dictionary = port.call("status")
    if int(final_status.get("blocked_ticks", -1)) != 3 or int(final_status.get("ticks", -1)) != 3:
        _fail("TICK_ACCOUNTING_INCORRECT")
        return
    print("A8W_SCBASEINFO_UPDATE_TIMER_SMOKE_PASS countdowns=5 zero_events=5 online_truthy_zero=1 blocked_external=4 master_locked=14")
    print("A8W_BOUNDARY isolated_source_ticks_only=1 no_A8V_timer_hook=1 no_real_player=1 no_GM=1 no_save=1 no_main=1")
    quit(0)
