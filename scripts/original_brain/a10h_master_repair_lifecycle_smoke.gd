extends SceneTree
const Port = preload("res://scripts/original_brain/original_master_repair_lifecycle_stage48.gd")
var passed: int = 0
var port: RefCounted
var foreign_count: int = 0
func _ok(v: bool, label: String) -> bool:
    if v:
        passed += 1
        print("A10H_CHECK_PASS " + label)
        return true
    push_error("A10H_MASTER_REPAIR_LIFECYCLE_SMOKE_FAILED " + label)
    if port != null: print("A10H_FORENSICS " + JSON.stringify(port.call("report")))
    quit(1)
    return false
func _foreign(_args: Variant) -> void:
    foreign_count += 1
func _data() -> Dictionary:
    var d: Dictionary = {"m_level":12,"m_name":"A10F_PRIVATE_FIXTURE","m_icon":145101001,
        "m_other_item_set":{"m_items":[{"m_item_id":8001,"m_quantity":3},{"m_item_id":655101001,"m_quantity":2},{"m_item_id":999999999,"m_quantity":1}]},
        "m_recipe_set":{"m_recipe_ids":[10001,10002]},
        "m_fight_counter_set":{"m_fight_counters":[{"m_scene_id":10001,"m_fight_idx":0,"m_fight_times":5,"m_reset_times":1}]},
        "m_card_set":{"m_cards":[{"m_card_id":145101001,"m_card_inst_id":901,"m_level":1,"m_slots":[{"m_slot_idx":2,"m_fabao":{"m_fabao_id":221111001,"m_fabao_inst_id":702,"m_level":1}}]}]},
        "m_fabao_set":{"m_fabaos":[{"m_fabao_id":221111001,"m_fabao_inst_id":701,"m_level":2,"m_host":0}]},
        "m_form_set":{"m_forms":[{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":901}]}]},
        "m_task_set":{"m_tasks":[{"m_task_id":1,"m_ongoing_step":2}]},
        "m_mail_box":{"m_mails":[{"m_sender_id":3,"m_content":"舰娘,hello,world"}]},
        "m_activity_set":{"m_activities":[{"m_activity_id":4,"m_activity_data":"50;90;0&100&2&3&6071,1,2#7011,1,5|"}]},
        "m_fabao_book":[65,160],"m_card_book":[129,255],"m_cardbook_damagestatus":[3,0],"m_first_card_id":145101001,"m_first_fabao_id":221111001,
        "m_copy_map_stars":[228,27],"m_level2_copy_map_stars":[255],"m_copy_map_rewards_taken_flags":[129,1],"m_level2_copy_map_rewards_taken_flags":[2],"m_country_fight_map_stars":{"m_country_map_stars":[{"m_scene_id":999,"m_country_one_map_stars":[1,2,3]}]}}
    d.merge({"m_christmas_begin_time":"a","m_christmas_end_time":"b","m_christmas_mask":[1,2],"m_country_fight_times":4,"m_yuanzhengbi":30,"m_explition_rob_times":3,"m_rob_times":2,"m_rob_times_restore_left":17,"m_get_vip_card":false,"m_is_get_today_gold":true,"m_next_explition_card_type":"12345,0|23451,1|34512,0|45123,1","m_MyExplitionInfo":{"m_info":[]},"m_trade_infos":{"m_trade_info":[]},"m_MyId":123,"m_icon_list":[145101001],"m_continuecharge_info":{"m_chargeinfo":[{"m_charged_num":10,"misCanGet":[true,false]}],"m_continuecharge_num":2,"m_cur_day":1},"m_continue_charge_begin_time":"c","m_continue_charge_end_time":"d","m_hatch_info":{"m_target_item_id":7011,"m_quantity":2,"m_begin_time":123},"m_search_times":8,"m_GetGoldMask":5,"m_maintain_data":{"m_cards":[{"m_slot":0,"m_card_inst_id":901,"m_remain_second":8,"m_Hp_Init_":400}]},"m_waitmaintain_data":{"m_cards":[{"m_card_inst_id":901,"m_slot_opened":true,"m_idx":2}]} })
    var c: Dictionary = d["m_card_set"]["m_cards"][0]
    c["m_NowHp"] = 400
    c["m_NowDamagedState"] = 2
    c["m_slots"][0] = {"m_slot_idx":1,"m_fabao":{"m_fabao_id":221111001,"m_fabao_inst_id":702,"m_level":1,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200}}
    d["m_card_set"]["m_cards"].append({"m_card_id":151102002,"m_card_inst_id":902,"m_level":1,"m_slots":[],"m_NowHp":3000,"m_NowDamagedState":2})
    d["m_total_gold_charged"] = 1200
    d["m_maintain_data"]["m_cards"][0]["m_slot"] = 3
    d["m_waitmaintain_data"]["m_cards"] = [{"m_card_inst_id":902,"m_slot_opened":true,"m_idx":2},{"m_card_inst_id":0,"m_slot_opened":false,"m_idx":0}]
    return d
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
    var data: Dictionary = _data()
    var before: Dictionary = data.duplicate(true)
    port = Port.new()
    if not _ok(not port.call("run_once") and not port.call("prepare_interval_fixture",data) and port.call("tick_repair").is_empty(),"ENTRY_FENCE"): return
    var bad: Dictionary = data.duplicate(true)
    bad.erase("m_total_gold_charged")
    if not _ok(not port.call("prepare_repair_fixture",bad) and port.call("report")["events"].is_empty(),"RECHARGE_REQUIRED"): return
    port.call("close_fixture")
    port = Port.new()
    if not _ok(port.call("prepare_repair_fixture",data) and not port.call("prepare_repair_fixture",data),"PREPARE_ONCE"): return
    var bus: RefCounted = port.get("_bus")
    var other_token: int = int(bus.call("add_listener","Event_XueLiang_Changed",Callable(self,"_foreign")))
    if not _ok(port.call("run_once"),"INTEGRATED_STARTUP"): return
    var r: Dictionary = port.call("report")
    var repair: RefCounted = port.get("_login_repair")
    var index: RefCounted = port.get("_live_index")
    var owner: RefCounted = port.get("_owner")
    var wire: Dictionary = port.get("_wire")
    var guard: RefCounted = port.get("_guard")
    var hp: Dictionary = owner.call("card_alias",901)
    var wait_card: Dictionary = owner.call("card_alias",902)
    var repair_state: Dictionary = r["repair_runtime"]
    var slot: Dictionary = repair_state["maintain"][3]
    if not _ok(r["completed"] == Port.ORDER and r["events"].size()==90 and r["search_events"].size()==1 and r["intervals_visited"]==range(15),"STARTUP_91_EVENTS_UNCHANGED"): return
    if not _ok(r["repair_lifecycle"]==["PREPARED_PRIVATE_NO_REAL_ACTIVATE","INDEX_ATTACHED","PRIVATE_REPAIR_OPENED","ACTIVE_THEN_WAIT_RESTORED"] and r["deferred_calls"][-2][0]=="AskForSync","RESTORE_BEFORE_MENU_SYNC_INTENTS"): return
    if not _ok(r["vip"]==4 and repair_state["vip"]==4 and slot["m_needVipLv"]==4 and repair.call("in_maintain",901),"VIP_SOURCE_THRESHOLD"): return
    if not _ok(repair_state["restored"] and slot["m_cardMaxXueLiang"]==829 and slot["m_norTime"]==11 and is_equal_approx(float(slot["m_hpAddS"]),39.0) and hp["m_NowHp"]==517,"SOURCE_REPAIR_FORMULA"): return
    if not _ok(hp["m_NowDamagedState"]==2 and wait_card["m_NowHp"]==3000 and not repair_state["maintain"][0].has("m_Hp_Init_") and not repair_state["maintain"][0].has("m_hpAddS"),"SOURCE_UNTOUCHED_SLOT_FIELDS_AND_DAMAGE"): return
    if not _ok(repair_state["wait"]==data["m_waitmaintain_data"]["m_cards"] and not is_same(repair.get("_wait"),wire["m_waitmaintain_data"]["m_cards"]) and repair.call("in_wait",902),"WAIT_WHOLE_TABLE_WIRE_ORDER"): return
    if not _ok(repair_state["events"].is_empty() and foreign_count==0 and repair_state["login_trace"][-2]==["UpdatePosMsg",4,901,8,400,true] and repair_state["login_trace"][-1]==["Assign:m_waitmaintain_data",2],"LOGIN_NO_RESPONSE_EVENT"): return
    if not _ok(is_same(hp,wire["m_card_set"]["m_cards"][0]) and is_same(hp,index.call("card_by_inst_id",901)) and is_same(owner,repair.get("_owner")) and is_same(bus,repair.get("_bus")) and is_same(repair.get("_exp_info"),wire["m_MyExplitionInfo"]) and index.call("revision")==1,"ONE_OWNER_INDEX_EXPEDITION_BUS"): return
    if not _ok(not repair.call("restore_login",wire["m_maintain_data"]["m_cards"],[]) and not port.call("run_once") and not repair.call("apply_decoded_maintenance_reply",9004161,[],[]) and hp["m_NowHp"]==517,"RESTORE_REPLAY_AND_REPLY_MERGE_BLOCKED"): return
    if not _ok(port.call("tick_repair").is_empty() and hp["m_NowHp"]==556 and index.call("card_by_inst_id",901)["m_NowHp"]==556 and index.call("revision")==1,"MANUAL_TICK_SHARED_HP_NO_TOPOLOGY_CHANGE"): return
    for i in range(8): port.call("tick_repair",true)
    if not _ok(hp["m_NowHp"]==829 and repair.call("login_report")["maintain"][3]["m_remain_second"]==-1,"TICK_CLAMP_AND_MINUS_ONE"): return
    var intents: Array = port.call("tick_repair",false,false,{})
    if not _ok(intents==[{"kind":"TAKE_BACK_SESSION_INTENT","pos":3,"inst":901}] and repair.call("login_report")["maintain"][3]["m_remain_second"]==-2 and repair.call("in_maintain",901),"COMPLETION_INTENT_NOT_RELEASE"): return
    if not _ok(bus.call("listener_count","Event_XueLiang_Changed")==2 and bus.call("listener_count","Event_Maintain_Changed")==1,"SCOPED_OBSERVER_LEASES"): return
    if not _ok(repair.call("sync_decoded_rows",[{"m_card_inst_id":901,"m_card_NowHp":700,"m_NowDamagedState":2,"m_NowMaxHp":9999}]) and hp["m_NowHp"]==700 and foreign_count==1 and repair.call("login_report")["view"][901]["now_hp"]==700,"EXISTING_HP_SYNC_SHARED_BUS"): return
    if not _ok(data==before and not guard.call("is_packet_bound") and not port.call("can_activate_master") and not index.call("can_bind_real_player"),"CALLER_UNCHANGED_MASTER_LOCK"): return
    var exp_ref: Dictionary = wire["m_MyExplitionInfo"]
    if not _ok(port.call("close_fixture") and bus.call("listener_count","Event_XueLiang_Changed")==1 and bus.call("listener_count","Event_Maintain_Changed")==0 and bus.call("listener_count","Event_SearchTimes_Changed")==0 and exp_ref=={"m_info":[]} and index.call("card_by_inst_id",901).is_empty() and port.call("tick_repair").is_empty(),"TEARDOWN_REPAIR_THEN_INDEX_THEN_OWNER"): return
    bus.call("dispatch_event","Event_XueLiang_Changed")
    if not _ok(foreign_count==2 and port.call("report")["repair_lifecycle"].slice(-3)==["REPAIR_LEASES_CLOSED","INDEX_CLOSED","OWNER_AND_STARTUP_CLOSED"],"FOREIGN_LISTENER_PRESERVED"): return
    bus.call("remove_listener","Event_XueLiang_Changed",other_token)
    port = Port.new()
    bad = data.duplicate(true)
    bad["m_total_gold_charged"] = 1199
    if not _ok(port.call("prepare_repair_fixture",bad) and port.call("run_once") and port.call("report")["vip"]==3 and not port.get("_login_repair").call("in_maintain",901) and port.get("_owner").call("card_alias",901)["m_NowHp"]==517,"VIP_GATES_QUERY_NOT_RESTORATION"): return
    port.call("close_fixture")
    port = Port.new()
    bad = data.duplicate(true)
    bad["m_maintain_data"]["m_cards"].append(bad["m_maintain_data"]["m_cards"][0].duplicate(true))
    if not _ok(port.call("prepare_repair_fixture",bad) and not port.call("run_once") and port.call("report")["phase"]=="PARTIAL_FAILURE_NO_RETRY" and port.get("_owner").call("card_alias",901)["m_NowHp"]==400 and port.call("tick_repair").is_empty(),"DUPLICATE_REPAIR_FENCE_NO_HP_WRITE"): return
    if not _ok(port.call("close_fixture"),"PARTIAL_FAILURE_CLOSE"): return
    port = Port.new()
    if not _ok(port.call("prepare_repair_fixture",data,1,true) and not port.call("run_once") and port.get("_login_repair")==null and port.get("_live_index")==null and port.call("close_fixture"),"EARLY_FAILURE_NO_REPAIR_OR_INDEX"): return
    print("A10H_MASTER_REPAIR_LIFECYCLE_SMOKE_PASS checks="+str(passed)+" models=14 events=91 repair_restore=PASS master_blocked=14")
    quit(0)
