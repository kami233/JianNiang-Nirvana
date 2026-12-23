extends SceneTree
const Port = preload("res://scripts/original_brain/original_component_registry_stage51.gd")
var port: Port
var passed: int = 0
func _ok(v: bool, label: String) -> bool:
    if v:
        passed += 1
        print("A10K_CHECK_PASS " + label)
        return true
    push_error("A10K_COMPONENT_REGISTRY_SMOKE_FAILED " + label)
    print(JSON.stringify(port.registry_report()))
    quit(1)
    return false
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
    d["m_task_set"]["m_tasks"] = [{"m_task_id":14,"m_ongoing_step":2},{"m_task_id":5,"m_ongoing_step":3}]
    d["m_activity_set"]["m_activities"].append({"m_activity_id":1,"m_activity_data": "1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,7,5,6"})
    return d
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
    var data: Dictionary = _data()
    var before: Dictionary = data.duplicate(true)
    port = Port.new()
    if not _ok(not port.begin_login_fixture() and not port.run_once() and port.component_runtime_fixture("SCMaster")==null,"ENTRY_FENCE"): return
    if not _ok(port.prepare_repair_fixture(data) and not port.prepare_repair_fixture(data),"PREPARE_ONCE"): return
    var r: Dictionary = port.registry_report()
    if not _ok(r["order"].size()==20 and r["order"][0]=="SCBaseInfo" and r["order"][-1]=="SCMaster" and not r["native_activation_order_verified"],"XML_REGISTRY"): return
    if not _ok(r["base_ports"]==13 and port.component_endpoint_fixture("SCBaseInfo")==null and port.component_endpoint_fixture("SCFightCounter")==null,"BASE_PORT_BOUNDARY"): return
    if not _ok(port.component_runtime_fixture("SCUnknown")==null and port.component_runtime_fixture("SCFriend")==null and port.component_runtime_fixture("SCRepair")==null,"MISSING_RUNTIME_NOT_FAKED"): return
    var master: RefCounted = port.component_endpoint_fixture("SCMaster")
    var item: RefCounted = port.component_endpoint_fixture("SCItem")
    var task: RefCounted = port.component_endpoint_fixture("SCTask")
    if not _ok(master!=null and item!=null and task!=null and not is_same(master,item) and not is_same(item,task),"INDEPENDENT_ENDPOINTS"): return
    if not _ok(not port.run_once() and port.begin_login_fixture() and not port.begin_login_fixture(),"LOGIN_DUPLICATE_BLOCKED"): return
    var login: Dictionary = master.get("sessions")["SSGetMyPlayer"]
    if not _ok(login["starts"]==1 and login["connection"]=="Main" and login["packet_send"]["m_bReconnect"]==false and master.get("net_refs")==1,"LOGIN_PENDING"): return
    if not _ok(port.run_once() and not port.run_once(),"INTEGRATED_LOAD_ONCE"): return
    r = port.report()
    if not _ok(r["completed"]==Port.ORDER and r["events"].size()==90 and r["search_events"].size()==1 and r["repair_runtime"]["restored"],"MODELS_EVENTS_REPAIR"): return
    if not _ok(master.get("sessions").is_empty() and login["stops"]==0 and master.get("net_refs")==0 and port.owner_report()["live_leases"]==11,"LOGIN_REMOVE_WITHOUT_STOP"): return
    if not _ok(is_same(port.component_runtime_fixture("SCMaster"),port) and is_same(port.component_runtime_fixture("SCCard"),port.get("_owner")) and is_same(port.component_runtime_fixture("SCFabao"),port.component_runtime_fixture("SCForm")),"ACTUAL_FLEET_RUNTIME"): return
    if not _ok(is_same(port.component_runtime_fixture("SCRepair"),port.get("_login_repair")) and is_same(port.component_runtime_fixture("SCBaseInfo"),port.get("_record")) and is_same(port.component_runtime_fixture("SCItem"),port.get("_item")),"ACTUAL_MODEL_RUNTIME"): return
    var a: Dictionary = item.call("endpoint","a")
    var b: Dictionary = task.call("endpoint","b")
    if not _ok(port.start_component_session_fixture("SCItem","same",a) and port.start_component_session_fixture("SCTask","same",b) and port.registry_report()["private_net_refs"]==2,"SAME_NAME_SCOPED"): return
    if not _ok(not port.finish_component_session_fixture("SCItem","same",b) and item.get("net_refs")==1 and task.get("net_refs")==1,"FOREIGN_COMPLETION_BLOCKED"): return
    var c: Dictionary = item.call("endpoint","c")
    if not _ok(port.start_component_session_fixture("SCItem","same",c) and a["stops"]==1 and b["stops"]==0 and not port.finish_component_session_fixture("SCItem","same",a),"STALE_COMPLETION_BLOCKED"): return
    if not _ok(port.finish_component_session_fixture("SCItem","same",c) and c["stops"]==0 and not port.finish_component_session_fixture("SCItem","same",c) and port.registry_report()["private_net_refs"]==1,"COMPLETE_ONCE"): return
    if not _ok(not port.start_component_session_fixture("SCMaster","SSGetMyPlayer",a) and not port.start_component_session_fixture("SCBaseInfo","x",a),"RESERVED_AND_UNAVAILABLE"): return
    if not _ok(port.emit_reset_fixture() and port.owner_report()["callbacks"].size()==3,"RESET_RUNTIME_REUSED"): return
    var receiver: Dictionary = task.call("endpoint","receiver")
    if not _ok(task.call("start_receive","notify",receiver) and port.registry_report()["private_net_refs"]==1,"RECEIVER_SCOPED"): return
    if not _ok(port.close_fixture() and b["stops"]==1 and receiver["stops"]==1 and task.get("net_refs")==0 and port.owner_report()["live_leases"]==0,"ASSEMBLY_CLEANUP"): return
    if not _ok(not port.close_fixture() and port.component_runtime_fixture("SCCard")==null and port.component_endpoint_fixture("SCTask")==null and not port.emit_reset_fixture() and data==before and not port.can_activate_master(),"CLOSED_FENCE"): return
    port = Port.new()
    if not _ok(port.prepare_repair_fixture(data,1,true) and port.begin_login_fixture(true) and not port.run_once() and not port.run_once(),"PARTIAL_FAILURE_NO_REPLAY"): return
    master = port.get("_registry")["SCMaster"]["endpoint"]
    login = master.get("sessions")["SSGetMyPlayer"]
    if not _ok(port.registry_report()["phase"]=="FAILED" and login["packet_send"]["m_bReconnect"]==true and master.get("net_refs")==1 and port.close_fixture() and login["stops"]==1 and master.get("net_refs")==0 and data==before,"FAILED_LOGIN_CLEANUP"): return
    print("A10K_COMPONENT_REGISTRY_SMOKE_PASS checks=",passed," components=20 master_blocked=14")
    quit(0)
