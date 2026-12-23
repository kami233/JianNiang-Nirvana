extends SceneTree
const Port = preload("res://scripts/original_brain/original_master_interval_state_stage47.gd")
var passed: int = 0
var port: RefCounted
func _ok(v: bool, label: String) -> bool:
    if v:
        passed += 1
        print("A10G_CHECK_PASS " + label)
        return true
    push_error("A10G_MASTER_INTERVAL_SMOKE_FAILED " + label)
    if port != null: print("A10G_FORENSICS " + JSON.stringify(port.call("report")))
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
    return d
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
    var data: Dictionary = _data()
    var before: Dictionary = data.duplicate(true)
    port = Port.new()
    if not _ok(not port.call("run_once") and not port.call("prepare_fixture",data),"BYPASS_BLOCKED"): return
    var bad: Dictionary = data.duplicate(true)
    bad["m_waitmaintain_data"]["m_cards"][0]["m_slot_opened"] = 1
    if not _ok(not port.call("prepare_interval_fixture",bad) and port.call("report")["events"].is_empty(),"BAD_INTERVAL_INPUT_NO_EVENTS"): return
    port.call("close_fixture")
    port = Port.new()
    if not _ok(port.call("prepare_interval_fixture",data,2) and not port.call("prepare_interval_fixture",data),"PREPARE_ONCE"): return
    var wire: Dictionary = port.get("_wire")
    var owner: RefCounted = port.get("_owner")
    var pure: RefCounted = port.get("_pure")
    var remaining: RefCounted = port.get("_remaining")
    var rec: RefCounted = port.get("_record")
    var bus: RefCounted = port.get("_bus")
    if not _ok(not is_same(data,wire) and is_same(rec.get("m_info"),wire) and not port.get("_guard").call("is_packet_bound"),"ONE_PRIVATE_ROOT_GUARD_UNBOUND"): return
    if not _ok(is_same(owner.get("_cards"),wire["m_card_set"]["m_cards"]) and is_same(owner.get("_bag"),wire["m_fabao_set"]["m_fabaos"]) and is_same(owner.get("_forms_wire"),wire["m_form_set"]["m_forms"]),"OWNER_RAW_ARRAY_IDENTITY"): return
    var pw: Dictionary = pure.get("_wire")
    var rw: Dictionary = remaining.get("_wire")
    if not _ok(is_same(pw["m_mails"],wire["m_mail_box"]["m_mails"]) and is_same(pw["m_counters"],wire["m_fight_counter_set"]["m_fight_counters"]) and is_same(pw["m_cardbook_damagestatus"],wire["m_cardbook_damagestatus"]),"PURE_RAW_ALIAS"): return
    if not _ok(is_same(rw["m_tasks"],wire["m_task_set"]["m_tasks"]) and is_same(rw["m_activities"],wire["m_activity_set"]["m_activities"]) and is_same(rw["m_country_fight_map_stars"],wire["m_country_fight_map_stars"]),"REMAINING_RAW_ALIAS"): return
    if not _ok(port.call("run_once"),"UNIFIED_STARTUP_AND_INTERVALS"): return
    var r: Dictionary = port.call("report")
    if not _ok(r["completed"] == Port.ORDER and r["events"].size()==90 and r["intervals_visited"]==range(15) and r["source_intervals_partial"]==[0,1,4,13,14] and r["source_intervals_not_fully_executed"]==15,"ORDER_COVERAGE_NOT_FULL_INTERVAL_CERTIFICATION"): return
    if not _ok(r["search_events"].size()==1 and r["search_events"][0]["completed"]==Port.ORDER.slice(0,13) and r["search_events"][0]["value"]==8 and r["search_events"][0]["nil_args"],"SEARCH_EVENT_BEFORE_BATTLE"): return
    if not _ok(wire["m_speed_fight"]==2 and r["base_fields"]["m_yzb"]==30 and r["base_fields"]["m_expedition_rob_times"]==3 and r["base_fields"]["getGoldMask"]==5,"SOURCE_FIELD_RENAME_AND_SPEED_FALLBACK"): return
    var fields: Dictionary = port.get("_interval_base")
    if not _ok(is_same(fields["m_christmas_mask"],wire["m_christmas_mask"]) and is_same(fields["m_MyExplitionInfo"],wire["m_MyExplitionInfo"]) and is_same(fields["m_hatch_info"],wire["m_hatch_info"]) and is_same(port.get("_icon_list"),wire["m_icon_list"]),"SOURCE_SIDE_FIELDS_REFERENCE"): return
    var act: Dictionary = port.get("_interval_active")
    if not _ok(act["continueChargeInfo"]==wire["m_continuecharge_info"]["m_chargeinfo"] and not is_same(act["continueChargeInfo"],wire["m_continuecharge_info"]["m_chargeinfo"]) and not is_same(act["continueChargeInfo"][0]["misCanGet"],wire["m_continuecharge_info"]["m_chargeinfo"][0]["misCanGet"]) and act["continueChargeNum"]==2 and act["continueCurDay"]==1,"CONTINUE_CHARGE_DEEP_COPY"): return
    var card: Dictionary = owner.call("card_alias",901)
    if not _ok(is_same(card,wire["m_card_set"]["m_cards"][0]) and card["hp"]==569 and is_same(owner.call("lookup_fabao",702),card["m_slots"][0]["m_fabao"]) and owner.call("runtime_form",1)=={1:901},"CARD_FABAO_FORM_SHARED_TRUTH"): return
    if not _ok(wire["m_mail_box"]["m_mails"][0]["m_content"]=="hello,world" and wire["m_activity_set"]["m_activities"][0]["m_activity_detail"]["consumed"]==50,"MAIL_ACTIVITY_MUTATE_PRIVATE_ROOT"): return
    if not _ok(r["repair_intents"]==[[1,901,8,400,true]] and r["wait_maintain_projection"]==[{"m_card_inst_id":901,"m_slot_opened":true,"m_idx":2}] and not is_same(port.get("_wait_maintain")[0],wire["m_waitmaintain_data"]["m_cards"][0]),"REPAIR_INTENT_AND_WAIT_COPY_ONLY"): return
    if not _ok(r["deferred_calls"][0]==["DeskTop.setZOrder",[-2]] and r["deferred_calls"][-2][0]=="AskForSync" and not port.call("can_activate_master") and data==before,"EXTERNAL_FENCE_CALLER_UNCHANGED"): return
    if not _ok(not port.call("run_once") and port.call("report")["search_events"].size()==1,"REPLAY_BLOCKED"): return
    if not _ok(port.call("close_fixture") and bus.call("listener_count","Event_SearchTimes_Changed")==0 and port.get("_interval_base").is_empty() and rec.get("m_info")==null,"SCOPED_TEARDOWN"): return
    port = Port.new()
    data["m_speed_fight"] = 0
    if not _ok(port.call("prepare_interval_fixture",data,2) and port.call("run_once") and port.get("_wire")["m_speed_fight"]==0,"LUA_ZERO_SPEED_TRUTH"): return
    port.call("close_fixture")
    port = Port.new()
    if not _ok(port.call("prepare_interval_fixture",data,2,true) and not port.call("run_once"),"EARLY_FAILURE"): return
    r = port.call("report")
    if not _ok(r["intervals_visited"]==[0] and r["search_events"].is_empty() and r["events"]==["Event_BaseInfo_Changed"] and r["completed"].is_empty() and not port.call("run_once"),"FAILURE_NO_LATER_INTERVALS"): return
    if not _ok(port.call("close_fixture"),"FAILURE_TEARDOWN"): return
    print("A10G_MASTER_INTERVAL_SMOKE_PASS checks="+str(passed)+" models=14 loader_events=90 search_events=1 partial_intervals=5 master_blocked=14")
    quit(0)
