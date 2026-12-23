extends SceneTree
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner = preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Port = preload("res://scripts/original_brain/original_card_hp_repair_sync_stage31.gd")
const Gate = preload("res://scripts/original_brain/original_card_hp_repair_sync_gate_stage31.gd")
var port: RefCounted = Port.new()
var passed: int = 0
func _ok(v: bool, label: String) -> bool:
    if v:
        passed += 1
        print("A9Q_CHECK_PASS "+label)
        return true
    push_error("A9Q_HP_REPAIR_SYNC_SMOKE_FAILED "+label)
    print(JSON.stringify(port.call("snapshot")))
    quit(1)
    return false
func _initialize() -> void:
    call_deferred("_run")
func _snap() -> Dictionary:
    return port.call("snapshot")
func _row(inst: int) -> Dictionary:
    return _snap()["view"].get(inst,{})
func _slot(pos: int) -> Dictionary:
    return _snap()["maintain"][pos]
func _event_count() -> int:
    return (_snap()["events"] as Array).size()
func _sync_row(inst: int, hp: int, state: int, wire_max: int) -> Dictionary:
    return {"m_card_inst_id":inst,"m_card_NowHp":hp,"m_NowDamagedState":state,"m_NowMaxHp":wire_max}
func _maintain_row(pos: int, inst: int, remain: int, hp_init: int) -> Dictionary:
    return {"m_slot":pos,"m_card_inst_id":inst,"m_remain_second":remain,"m_Hp_Init_":hp_init}
func _wait_row(pos: int, inst: int, opened: bool) -> Dictionary:
    return {"m_idx":pos,"m_card_inst_id":inst,"m_slot_opened":opened}
func _reply(code: int, active: Array, waiting: Array) -> bool:
    return bool(port.call("apply_decoded_maintenance_reply",code,active,waiting))
func _tick(pending: bool = false, ui_open: bool = false, anim: Dictionary = {}) -> Array:
    return port.call("manual_tick",pending,ui_open,anim)
func _run() -> void:
    var record: RefCounted = Record.new()
    var owner: RefCounted = Owner.new()
    var gate: RefCounted = Gate.new()
    if not _ok(bool(owner.call("open_isolated",record)),"A9N_OPEN"): return
    var cards: Array = [
        {"m_card_id":145101001,"m_card_inst_id":901,"m_level":1,"m_slots":[],"m_NowHp":400,"m_NowDamagedState":2},
        {"m_card_id":151102002,"m_card_inst_id":902,"m_level":1,"m_slots":[],"m_NowHp":3000,"m_NowDamagedState":3},
        {"m_card_id":151102013,"m_card_inst_id":903,"m_level":1,"m_slots":[{"m_slot_idx":1,"m_fabao":{"m_fabao_id":221111001,"m_fabao_inst_id":701,"m_level":1}}],"m_NowHp":2000,"m_NowDamagedState":2}]
    var forms: Array = [{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":901},{"m_pos":1,"m_card_inst_id":902}]},{"m_form_idx":8,"m_slots":[]}]
    if not _ok(bool((owner.call("stage_isolated_subset",cards,[],forms) as Dictionary).get("ok",false)) and bool((owner.call("run_source_onloaded_subset") as Dictionary).get("ok",false)),"A9N_SUBSET"): return
    var a: Dictionary = owner.call("card_alias",901)
    var b: Dictionary = owner.call("card_alias",902)
    var gear_card: Dictionary = owner.call("card_alias",903)
    if not _ok(bool(port.call("open_fixture",record,owner,0,0)),"HP_FIXTURE_OPEN"): return
    if not _ok(_row(901)["max_hp"] == 642 and _row(901)["now_hp"] == 400 and _row(902)["max_hp"] == 4289,"BASE_HP_VIEW"): return
    if not _ok(port.call("source_helper_hp",1000.0,0.25,0.5,false,0.125,100.0) == 1875 and port.call("source_helper_hp",1000.0,0.25,0.5,true,0.125,100.0) == 2062,"DISTINCT_HP_HELPER_FORMULAS"): return
    if not _ok(port.call("source_normal_time",1,"purple",400,642) == 11 and port.call("source_normal_time",0,"purple",400,642) == -1,"SOURCE_REPAIR_DURATION"): return
    var duration_cases: Array = [[1,11],[30,13],[31,20],[50,34],[51,52],[70,99],[71,139],[90,249],[91,326],[100,418]]
    for pair in duration_cases:
        if not _ok(port.call("source_normal_time",int(pair[0]),"orange",500,1000) == int(pair[1]),"DURATION_LEVEL_BOUNDARY_"+str(pair[0])): return
    var start: Dictionary = _snap()
    if not _ok(not _reply(9004160,[_maintain_row(0,903,5,2000)],[]) and (port.call("repair_max_hp",903) as Dictionary).get("reason") == "ENCHANT_AGGREGATES_NOT_CLOSED" and gear_card["m_NowHp"] == 2000 and _snap() == start,"EQUIPPED_REPAIR_FENCE"): return
    if not _ok(not bool(port.call("sync_decoded_rows",[_sync_row(901,350,3,999),_sync_row(902,100,256,999)])) and a["m_NowHp"] == 400 and _event_count() == 0,"MALFORMED_SYNC_BLOCKED_BEFORE_WRITES"): return
    if not _ok(bool(port.call("sync_decoded_rows",[_sync_row(901,700,2,99999),_sync_row(99999,1,1,1),_sync_row(902,2800,3,99)])),"SYNC_KNOWN_UNKNOWN_ROWS"): return
    if not _ok(a["m_NowHp"] == 700 and a["m_NowDamagedState"] == 2 and b["m_NowHp"] == 2800 and _event_count() == 2 and _row(901)["max_hp"] == 642 and not a.has("m_NowMaxHp"),"SYNC_NO_CLAMP_WIRE_MAX_IGNORED_PER_CARD_EVENT"): return
    if not _ok(is_same(a,owner.call("card_alias",901)),"SAME_CARD_ALIAS"): return
    if not _ok(bool(port.call("sync_decoded_rows",[_sync_row(901,400,2,642)])),"SYNC_RESET_FIXTURE"): return
    var count: int = _event_count()
    if not _ok(_reply(9004162,[_maintain_row(0,901,8,400)],[_wait_row(0,902,true)]) and _slot(0)["m_norTime"] == 11 and is_equal_approx(float(_slot(0)["m_hpAddS"]),22.0) and a["m_NowHp"] == 466,"COMBINED_WAIT_FIRST_ACTIVE_HP_PROGRESS"): return
    var j: Array = _snap()["journal"]
    if not _ok(j[-2]["kind"] == "WAIT_ROW_UPDATED" and j[-1]["kind"] == "MAINTAIN_ROW_UPDATED" and _event_count() == count+1,"COMBINED_ORDER_ONE_EVENT"): return
    if not _ok(_row(901)["display_state"] == 4 and _row(902)["display_state"] == 4 and a["m_NowDamagedState"] == 2 and b["m_NowDamagedState"] == 3,"REPAIR_STATE_DISPLAY_ONLY"): return
    count = _event_count()
    var refreshes: int = _snap()["refreshes"]
    if not _ok(_tick().is_empty() and a["m_NowHp"] == 488 and _slot(0)["m_remain_second"] == 7 and _event_count() == count and _snap()["refreshes"] == refreshes and _row(901)["now_hp"] == 466,"TICK_NO_EVENT_NO_AUTO_REFRESH"): return
    for i in range(7):
        _tick()
    if not _ok(a["m_NowHp"] == 642 and _slot(0)["m_remain_second"] == 0 and _slot(0)["m_card_inst_id"] == 901,"TIMER_HP_CLAMP_SLOT_RETAINED_AT_ZERO"): return
    if not _ok(_tick().is_empty() and _slot(0)["m_remain_second"] == -1,"MINUS_ONE_STILL_NO_REQUEST"): return
    if not _ok(_tick(true).is_empty() and _slot(0)["m_remain_second"] == -2 and _slot(0)["m_card_inst_id"] == 901,"PENDING_SESSION_SUPPRESSES_REQUEST"): return
    if not _ok(_tick(false,true,{0:1}).is_empty(),"ANIMATION_RUNNING_SUPPRESSES_REQUEST"): return
    var intents: Array = _tick(false,true,{0:0})
    if not _ok(intents.size() == 1 and intents[0]["kind"] == "WEIXIU_OVER_ANIMATION_INTENT","REPAIR_UI_ANIMATION_INTENT"): return
    intents = _tick(false,true,{0:2})
    if not _ok(intents.size() == 1 and intents[0]["kind"] == "TAKE_BACK_SESSION_INTENT" and _slot(0)["m_card_inst_id"] == 901,"TAKE_BACK_INTENT_NOT_AUTO_CLEAR"): return
    if not _ok(bool(port.call("refresh_view")) and _row(901)["display_state"] == 1 and a["m_NowDamagedState"] == 2,"FULL_HP_DISPLAY_OVERRIDE_ONLY"): return
    # Direct quick session's caller callback is not the similarly named queue helper.
    start = _snap()
    if not _ok(bool(port.call("direct_quick_ack_projection",1)) and _snap()["wait"] == start["wait"] and _snap()["maintain"] == start["maintain"] and _event_count() == (start["events"] as Array).size() and b["m_NowHp"] == 2800,"DIRECT_QUICK_ACK_NO_FAKE_HEAL_OR_QUEUE_POP"): return
    if not _ok(_reply(9004160,[_maintain_row(0,0,0,0)],[]) and _slot(0)["m_card_inst_id"] == 0 and _slot(0)["m_hpAddS"] == 0 and a["m_NowHp"] == 642 and bool(port.call("in_wait",902)),"SERVER_REPLY_CLEARS_ONLY_REPORTED_SLOT"): return
    if not _ok(_reply(9004161,[],[_wait_row(0,902,false)]) and not bool(port.call("in_wait",902)) and _row(902)["display_state"] == 3,"CLOSED_WAIT_NOT_IN_REPAIR"): return
    # A slot may receive server data but VIP gate controls displayed membership.
    if not _ok(_reply(9004160,[_maintain_row(2,902,11,2800)],[]) and not bool(port.call("in_maintain",902)) and _row(902)["display_state"] == 3,"VIP_GATED_MEMBERSHIP"): return
    if not _ok(_reply(9004160,[_maintain_row(2,0,0,0)],[]),"CLEAR_VIP_SLOT_FROM_REPLY"): return
    count = _event_count()
    if not _ok(_reply(2,[],[]) and _event_count() == count+1,"OPNG_CALLBACK_TAIL_EVENT"): return
    refreshes = _snap()["refreshes"]
    if not _ok(bool(port.call("set_view_context","weixiu",false)) and bool(port.call("sync_decoded_rows",[_sync_row(901,320,3,642)])) and _snap()["refreshes"] == refreshes and a["m_NowHp"] == 320,"SPECIAL_FORM_SUPPRESSES_VIEW_NOT_MODEL_SYNC"): return
    if not _ok(bool(port.call("set_view_context","",true)) and bool(port.call("sync_decoded_rows",[_sync_row(901,300,3,642)])) and _snap()["refreshes"] == refreshes and a["m_NowHp"] == 300,"IN_FIGHT_VIEW_GUARD"): return
    if not _ok(bool(port.call("set_view_context","",false)) and bool(port.call("sync_decoded_rows",[_sync_row(901,400,2,642)])) and _row(901)["now_hp"] == 400,"RESUME_VIEW_ON_NEXT_EVENT"): return
    if not _ok(_reply(9004160,[_maintain_row(0,901,12,400)],[]) and a["m_NowHp"] == 378,"UPDATE_POS_MSG_NOT_CLAMPED_OR_MAXED"): return
    if not _ok(bool(gate.call("audit",record,owner,port)) and not bool(gate.call("can_release_master")),"MASTER_14_LOCK"): return
    port.call("close_fixture")
    count = _event_count()
    if not _ok(not bool(port.call("sync_decoded_rows",[_sync_row(901,123,1,642)])) and _tick().is_empty() and _event_count() == count and a["m_NowHp"] == 378,"CLOSED_FENCE"): return
    owner.call("close_isolated")
    if not _ok(record.get("m_info") == null and not bool(record.call("is_packet_bound")),"RECORD_UNBOUND"): return
    print("A9Q_HP_REPAIR_SYNC_SMOKE_PASS checks=%d sync=PASS repair_tick=PASS callback_order=PASS state_projection=PASS enchant_unclosed=BLOCKED master_blocked=14" % passed)
    print("A9Q_BOUNDARY DECODED_FIXTURE_CALLBACK_ONLY no_real_hp_write no_real_repair no_real_timer no_real_network no_real_UI no_master no_real_player no_GM no_save no_main no_HUD")
    quit(0)
