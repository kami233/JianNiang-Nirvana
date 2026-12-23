extends SceneTree

const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Port = preload("res://scripts/original_brain/original_scbaseinfo_online_stage13.gd")
const Readiness = preload("res://scripts/original_brain/original_scbaseinfo_timer_readiness_stage13.gd")
const TOKEN = "A8Y_EXPLICIT_ISOLATED_ONLINE_FIXTURE_ONLY"

func _fail(s: String) -> void:
    push_error("A8Y_MODEL_SMOKE_FAILED " + s)
    quit(2)

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var ready: Dictionary = Readiness.new().audit_readiness()
    if not bool(ready.get("valid", false)) or bool(ready.get("activation_allowed", true)) or int(ready.get("master_gate_blocked", -1)) != 14:
        _fail("LIFECYCLE_FENCE_INVALID")
        return
    var r: RefCounted = Record.new()
    var p: RefCounted = Port.new()
    if bool(p.call("configure_rehearsal", r, {"ANTI_ADDICTION": false}, TOKEN)):
        _fail("UNBOUND_RECORD_ACCEPTED")
        return
    var data: Dictionary = {"m_onlineTime": 899, "m_antAddiction": 0}
    r.call("bind_packet_reference", data)
    if bool(p.call("configure_rehearsal", r, {}, TOKEN)) or bool(p.call("configure_rehearsal", r, {"ANTI_ADDICTION": "false"}, TOKEN)):
        _fail("OPTION_SNAPSHOT_VALIDATION_FAILED")
        return
    if bool(p.call("configure_rehearsal", r, {"ANTI_ADDICTION": false}, "INVALID")):
        _fail("INVALID_FIXTURE_TOKEN_ACCEPTED")
        return
    if not bool(p.call("configure_rehearsal", r, {"ANTI_ADDICTION": false}, TOKEN)) or bool(p.call("configure_rehearsal", r, {"ANTI_ADDICTION": false}, TOKEN)):
        _fail("DOUBLE_CONFIG_OR_VALID_CONFIG_FAILED")
        return
    var plan: Dictionary = p.call("inspect_next_tick")
    if not bool(plan.get("safe", false)) or not bool(plan.get("option_called", false)):
        _fail("899_TO_900_OPTION_MUST_BE_CHECKED")
        return
    if not bool(p.call("tick_online_rehearsal")) or int(data["m_onlineTime"]) != 900:
        _fail("899_TO_900_OPTION_FALSE")
        return
    plan = p.call("inspect_next_tick")
    if not bool(plan.get("safe", false)) or bool(plan.get("option_called", true)):
        _fail("900_TO_901_MUST_NOT_QUERY_OPTION")
        return
    if not bool(p.call("tick_online_rehearsal")) or int(data["m_onlineTime"]) != 901:
        _fail("900_TO_901_INCREMENT_FAILED")
        return
    data["m_onlineTime"] = null
    if not bool(p.call("tick_online_rehearsal")) or int(data["m_onlineTime"]) != 0:
        _fail("NIL_ONLINE_TIME_MUST_START_AT_ZERO")
        return
    if not bool(p.call("tick_online_rehearsal")) or int(data["m_onlineTime"]) != 1:
        _fail("LUA_ZERO_MUST_BE_TRUTHY_NEXT_SECOND")
        return
    data["m_onlineTime"] = -1
    if bool(p.call("tick_online_rehearsal")) or int(data["m_onlineTime"]) != -1:
        _fail("INVALID_ONLINE_TIME_MODIFIED")
        return
    var minor_record: RefCounted = Record.new()
    var minor_info: Dictionary = {"m_onlineTime": 899, "m_antAddiction": 0}
    minor_record.call("bind_packet_reference", minor_info)
    var enabled: RefCounted = Port.new()
    if not bool(enabled.call("configure_rehearsal", minor_record, {"ANTI_ADDICTION": true}, TOKEN)):
        _fail("EXPLICIT_TRUE_OPTION_REFUSED")
        return
    plan = enabled.call("inspect_next_tick")
    if bool(plan.get("safe", true)) or plan.get("reason") != "REQUIRES_REAL_SHOW_ANTI_ADDICTION":
        _fail("MILESTONE_MINOR_MUST_BLOCK_UI")
        return
    if bool(enabled.call("tick_online_rehearsal")) or int(minor_info["m_onlineTime"]) != 899:
        _fail("UI_BLOCK_MUST_NOT_WRITE_PARTIAL_TIME")
        return
    minor_info["m_onlineTime"] = null
    plan = enabled.call("inspect_next_tick")
    if bool(plan.get("safe", true)) or plan.get("reason") != "REQUIRES_REAL_UICHAT_ADD_MESSAGE":
        _fail("NIL_MINOR_MUST_BLOCK_CHAT")
        return
    if bool(enabled.call("tick_online_rehearsal")) or minor_info["m_onlineTime"] != null:
        _fail("CHAT_BLOCK_MUST_NOT_CREATE_ZERO")
        return
    minor_info["m_antAddiction"] = 2
    if not bool(enabled.call("tick_online_rehearsal")) or int(minor_info["m_onlineTime"]) != 0:
        _fail("NIL_ADULT_NO_CHAT_AND_START_ZERO")
        return
    minor_info["m_onlineTime"] = 899
    if not bool(enabled.call("tick_online_rehearsal")) or int(minor_info["m_onlineTime"]) != 900:
        _fail("ADULT_AT_900_MUST_ADVANCE")
        return
    minor_info["m_antAddiction"] = null
    minor_info["m_onlineTime"] = 1799
    if not bool(enabled.call("tick_online_rehearsal")) or int(minor_info["m_onlineTime"]) != 1800:
        _fail("NIL_ANTIADDICTION_STATUS_DEFAULT_TWO")
        return
    minor_info["m_antAddiction"] = 0
    minor_info["m_onlineTime"] = 900
    if not bool(enabled.call("tick_online_rehearsal")) or int(minor_info["m_onlineTime"]) != 901:
        _fail("NONMILESTONE_DOES_NOT_CALL_OPTION")
        return
    var state: Dictionary = enabled.call("status")
    if int(state.get("blocked_ticks", -1)) != 2 or bool(state.get("A8V_Timer_connected", true)) or int(state.get("master_gate_blocked", -1)) != 14:
        _fail("STAGE_BOUNDARY_NOT_ENFORCED")
        return
    print("A8Y_ONLINE_ANTIADDICTION_SMOKE_PASS milestone=900 nil_to_zero=1 lua_zero_truthy=1 option_override=1 blocked_ui=1 blocked_chat=1 no_partial_write=1")
    print("A8Y_BOUNDARY isolated_online_only=1 no_real_OptionManager=1 no_real_UIChat=1 no_AntiAddiction_UI=1 no_A8V_timer_hook=1 master_blocked=14")
    quit(0)
