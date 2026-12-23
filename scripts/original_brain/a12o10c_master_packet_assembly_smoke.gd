extends SceneTree
const Bridge = preload("res://scripts/original_brain/original_master_packet_assembly_stage90c.gd")
const LOAD_ORDER = ["SCBaseInfo","SCItem","SCChip","SCRecipe","SCFightCounter","SCFightStar","SCCard","SCFabao","SCForm","SCTask","SCMail","SCActive","SCBook","SCBattle"]
const FIXTURE = {"m_server_guide_step":0,"m_client_guide_step":0,"m_client_guide_data":"","m_disable_say":false,"m_name":"O10C_TEST","m_icon":145101001,"m_camp":0,"m_card_id_creation":0,"m_level":12,"m_exp":0,"m_activity":0,"m_money":12345,"m_gold":17,"m_energy":0,"m_speed":0,"m_prestige":0,"m_priesthood":0,"m_exploit":0,"m_reputation":0,"m_total_gold_charged":1200,"m_first_time_charge":false,"m_rp":0,"m_ongoing_copy_map_id":0,"m_ongoing_fight_idx":0,"m_level2_ongoing_copy_map_id":0,"m_level2_ongoing_fight_idx":0,"m_num_card_slots":8,"m_num_fabao_slots":8,"m_buy_card_slot_times":0,"m_buy_fabao_slot_times":0,"m_energy_restore_seconds_left":0,"m_energy_buy_times":0,"m_copy_map_reset_times":0,"m_copy_map_reset_cost":0,"m_camp_war_pve_points":0,"m_camp_war_pvp_points":0,"m_camp_war_pve_restore_seconds_left":0,"m_camp_war_pvp_restore_seconds_left":0,"m_continue_login_days":0,"m_level3_roll_burst_left":0,"m_level2_roll_card_cd":0,"m_level3_roll_card_cd":0,"m_first_time_level2_roll_card":false,"m_first_time_level3_roll_card":false,"m_order_num":"","m_month_card_used":false,"m_month_card_times_left":0,"m_priesthood_rewards_received":false,"m_energy_sent_times":0,"m_energy_recv_times":0,"m_jing_ji_times":0,"m_dynamic_shop_queried":false,"m_free_dynamic_shop_refresh_times":0,"m_dynamic_shop_refresh_times":0,"m_sign_in_step":0,"m_signed_in":false,"m_batch_fight_times":0,"m_money_buy_times":0,"m_money_buy_cost":0,"m_has_daily_or_weekly_rewards":false,"m_timed_shop_seconds_left":0,"m_ju_bao_pen_seconds_left":0,"m_ju_bao_pen_step":0,"m_energy_taken":false,"m_charge_ranking_list_seconds_left":0,"m_card_set":{"m_cards":[{"m_card_inst_id":901,"m_card_id":145101001,"m_level":1,"m_bt_level":0,"m_exp":0,"m_protected":false,"m_NowHp":400,"m_NowDamagedState":2,"m_NowMaxHp":1000,"m_slots":[{"m_slot_idx":1,"m_fabao":{"m_fabao_inst_id":702,"m_fabao_id":221111001,"m_level":1,"m_enchant_exp":0,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200}}]},{"m_card_inst_id":902,"m_card_id":151102002,"m_level":1,"m_bt_level":0,"m_exp":0,"m_protected":false,"m_NowHp":3000,"m_NowDamagedState":2,"m_NowMaxHp":4000,"m_slots":[]}]},"m_fabao_set":{"m_fabaos":[{"m_fabao_inst_id":701,"m_fabao_id":221111001,"m_level":2,"m_enchant_exp":0,"m_enchant_level":0,"m_enchant_prop_id1":0,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0}]},"m_form_set":{"m_forms":[{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":901}]}]},"m_fight_counter_set":{"m_fight_counters":[{"m_scene_id":10001,"m_fight_idx":0,"m_fight_times":5,"m_reset_times":1}]},"m_other_item_set":{"m_items":[{"m_item_id":8001,"m_quantity":3},{"m_item_id":655101001,"m_quantity":2}]},"m_offline_item_set":{"m_items":[{"m_item_id":8001,"m_quantity":99}]},"m_task_set":{"m_tasks":[{"m_task_id":14,"m_ongoing_step":2},{"m_task_id":5,"m_ongoing_step":3}]},"m_first_card_id":145101001,"m_card_book":[129,255],"m_first_fabao_id":221111001,"m_fabao_book":[65,160],"m_mail_box":{"m_mails":[{"m_msg_id":"test-mail","m_sender_id":3,"m_sender_icon":0,"m_quantity":0,"m_content":"舰娘,hello,world","m_send_time":"","m_read_time":"","m_taken":false,"m_item_list":"opaque_test_attachment"}]},"m_copy_map_stars":[228,27],"m_copy_map_rewards_taken_flags":[129,1],"m_level2_copy_map_stars":[255],"m_level2_copy_map_rewards_taken_flags":[2],"m_recipe_set":{"m_recipe_ids":[10001,10002]},"m_activity_set":{"m_activities":[{"m_activity_id":4,"m_activity_data":"50;90;0&100&2&3&6071,1,2#7011,1,5|"},{"m_activity_id":1,"m_activity_data":"1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,7,5,6"}]},"m_vip_gift_taken_set":{"m_gift_ids":[]},"m_maintain_data":{"m_cards":[]},"m_waitmaintain_data":{"m_cards":[]},"m_cardbook_damagestatus":[3,0],"m_search_times":8,"m_search_times_restore_left":0,"m_reset_search_times":0,"m_GetGoldMask":5,"m_rob_times":2,"m_rob_times_restore_left":17,"m_continuecharge_num":0,"m_continuecharge_info":{"m_continuecharge_num":2,"m_chargeinfo":[{"m_charged_num":10,"misCanGet":[true,false]}],"m_cur_day":1},"m_get_vip_card":false,"m_is_get_today_gold":true,"m_continue_charge_begin_time":"c","m_continue_charge_end_time":"d","m_explition_rob_times":3,"m_next_explition_card_type":"12345,0|23451,1|34512,0|45123,1","m_MyExplitionInfo":{"m_info":[]},"m_yuanzhengbi":30,"m_country_fight_times":4,"m_country_fight_map_stars":{"m_country_map_stars":[{"m_scene_id":999,"m_country_one_map_stars":[1,2,3]}]},"m_trade_infos":{"m_trade_info":[]},"m_MyId":123,"m_hatch_info":{"m_target_item_id":7011,"m_quantity":2,"m_begin_time":123},"m_icon_list":[145101001],"m_christmas_begin_time":"a","m_christmas_end_time":"b","m_christmas_mask":[1,2]}
var passed: int=0
var finished: bool=false
var bridge: RefCounted
func check(ok: bool, tag: String) -> bool:
    if not ok:
        finished=true
        push_error("A12O10C_CHECK_FAIL "+tag)
        if bridge!=null: print("A12O10C_FORENSICS "+JSON.stringify(bridge.call("assembly_report")))
        quit(2)
        return false
    passed+=1
    print("A12O10C_CHECK_PASS "+tag)
    return true
func _initialize() -> void:
    create_timer(90.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("A12O10C_CHECK_FAIL WATCHDOG")
            quit(3))
    call_deferred("_run")
func ack(g: RefCounted,p: Dictionary,code: int,body: Variant) -> bool:
    if p.is_empty(): return false
    return g.call("accept_response",p["session"],p["ticket"],p["request"],p["dest"],code,body)
func login_to_player(g: RefCounted,session: String,uid: int) -> Dictionary:
    if not g.call("begin_assembly_test",session,uid): return {}
    var login: Dictionary={"m_login_ok":{"m_login_str":"SYNTHETIC_ONLY","m_ip":"TEST_ONLY_NO_NETWORK","m_port":1,"m_extra_datas":[]}}
    if not ack(g,g.call("issue_request"),9000001,login): return {}
    if not ack(g,g.call("issue_request"),9001001,{"m_need_create_player":false}): return {}
    if not ack(g,g.call("issue_request"),1,null): return {}
    return g.call("issue_request")
func _run() -> void:
    OS.set_environment("JN_O10A_EXPLICIT_TEST","1")
    OS.set_environment("JN_O10B_EXPLICIT_TEST","1")
    OS.unset_environment("JN_O10C_EXPLICIT_TEST")
    bridge=Bridge.new()
    var b: Dictionary=FIXTURE.duplicate(true)
    var before: Dictionary=b.duplicate(true)
    if not check(not bridge.call("begin_assembly_test","O10A_TEST_C",123) and not bridge.call("assemble_once") and bridge.call("private_view").is_empty(),"DEFAULT_DENIED"): return
    OS.set_environment("JN_O10C_EXPLICIT_TEST","1")
    if not check(not bridge.call("assemble_once") and bridge.call("issue_request").is_empty(),"NO_DIRECT_ASSEMBLY"): return
    var p: Dictionary=login_to_player(bridge,"O10A_TEST_C",123)
    if not check(p.get("request")==1050 and bridge.call("assembly_report")["phase"]=="BOOTSTRAP","CORRELATED_BOOTSTRAP"): return
    if not check(not bridge.call("assemble_once") and bridge.call("private_view").is_empty(),"NO_EARLY_MODELS"): return
    var bad: Dictionary=b.duplicate(true)
    bad.erase("m_gold")
    if not check(not ack(bridge,p,9002001,bad) and not bridge.call("assemble_once"),"MISSING_FIELD_BLOCKED"): return
    bad=b.duplicate(true)
    bad["m_MyId"]=124
    if not check(not ack(bridge,p,9002001,bad),"FOREIGN_PLAYER_BLOCKED"): return
    if not check(not bridge.call("accept_response",p["session"],p["ticket"]+1,p["request"],p["dest"],9002001,b),"FOREIGN_TICKET_BLOCKED"): return
    if not check(ack(bridge,p,9002001,b) and bridge.call("assembly_report")["phase"]=="READY" and bridge.call("private_view").is_empty(),"VALIDATED_PACKET_READY"): return
    if not check(not ack(bridge,p,9002001,b) and bridge.call("issue_request").is_empty(),"NO_RESPONSE_REPLAY"): return
    b["m_money"]=1
    if not check(bridge.call("assemble_once"),"ACTUAL_REGISTRY_ASSEMBLED"): return
    var v: Dictionary=bridge.call("private_view")
    if not check(v["raw"]==before and v["money"]==12345 and v["gold"]==17 and v["player_id"]==123,"RAW_PACKET_DETACHED"): return
    if not check(v["startup"]["completed"]==LOAD_ORDER and v["startup"]["events"].size()==90 and v["startup"]["intervals_visited"].size()==15,"SOURCE_LOAD_ORDER_AND_EVENTS"): return
    if not check(v["registry"]["order"].size()==20 and v["registry"]["base_ports"]==13 and v["registry"]["private_net_refs"]==0,"DECLARATIONS_AND_ENDPOINTS"): return
    if not check(v["event_owner"]["live_leases"]==11 and v["startup"]["search_events"].size()==1,"SCOPED_EVENT_LEASES"): return
    var aliases_ok: bool=true
    for value in v["aliases"].values():
        if value!=true: aliases_ok=false
    if not check(aliases_ok,"SHARED_RUNTIME_REFERENCES"): return
    if not check(v["cards"].size()==2 and v["bag"].size()==1 and v["cards"][0]["m_slots"][0]["m_fabao"]["m_fabao_inst_id"]==702 and v["bag"][0]["m_fabao_inst_id"]==701 and v["form1"]=={1:901},"FLEET_INSTANCE_OWNERSHIP"): return
    if not check(v["cards"][0]["m_NowHp"]==400 and v["cards"][1]["m_NowHp"]==3000,"NO_IMPLICIT_HP_HEAL"): return
    if not check(v["item8001"]==3 and v["raw"]["m_offline_item_set"]["m_items"][0]["m_quantity"]==99,"OFFLINE_ASSETS_NOT_CREDITED"): return
    var models: Dictionary=v["models"]
    if not check(models["SCFightCounter"]["m_counters"][10001][1]==5 and models["SCFightCounter"]["m_resetcounters"][10001][1]==1,"COUNTER_SOURCE_INDEX"): return
    if not check(models["SCFightStar"]["m_stars"][0][0]==0 and models["SCFightStar"]["m_stars"][0][1]==1 and models["SCFightStar"]["m_takens"][0]==1,"STAR_AND_REWARD_BITS"): return
    if not check(models["SCMail"]["m_mails"][0]["m_sender_name"]=="舰娘" and models["SCMail"]["m_mails"][0]["m_content"]=="hello,world" and v["raw"]["m_mail_box"]["m_mails"][0]["m_content"]=="舰娘,hello,world","MAIL_RAW_AND_LOADED_SEPARATE"): return
    if not check(models["SCBook"]["m_card_book"][145101001]==1 and models["SCBook"]["m_card_book"][145101002]==0 and models["SCBook"]["m_fabao_book"][1]==1,"BOOK_SOURCE_BITS"): return
    if not check(models["SCTask"]["m_tasks"][0]["m_ongoing_step"]==2 and models["SCActive"]["m_activities"][1]["m_activity_detail"]["m_leftwater"]==7,"TASK_AND_ACTIVITY_LOADED"): return
    if not check(v["startup"]["repair_runtime"]["restored"] and v["startup"]["repair_intents"].is_empty(),"EMPTY_REPAIR_RESTORED"): return
    if not check(v["unimplemented_runtime"]==["SCFriend","SCSelectLimitedBattle","SCSociatyInfo","SCIconList"] and models["SCBattle"].is_empty(),"UNPORTED_RUNTIME_EXPLICIT"): return
    v["raw"]["m_money"]=0
    v["cards"][0]["m_NowHp"]=0
    if not check(bridge.call("private_view")["raw"]==before and bridge.call("private_view")["cards"][0]["m_NowHp"]==400,"READ_VIEW_IS_DETACHED"): return
    if not check(not bridge.call("assemble_once") and not bridge.call("begin_assembly_test","O10A_TEST_REPLAY",123),"ASSEMBLY_ONCE"): return
    var r: Dictionary=bridge.call("assembly_report")
    if not check(not r["global_model_assembly_certified"] and not r["real_player_bound"] and not r["migration_authorized"] and r["master_blocked"]==14,"REAL_AUTHORITY_FENCE"): return
    if not check(bridge.call("close_assembly") and bridge.call("private_view").is_empty(),"NORMAL_CLOSE"): return
    r=bridge.call("assembly_report")
    if not check(r["cleanup"]["closed"] and r["cleanup"]["registry_phase"]=="CLOSED" and r["cleanup"]["master_net_refs"]==0 and r["cleanup"]["live_leases"]==0 and r["cleanup"]["record_released"],"NORMAL_RELEASE_WITNESS"): return
    if not check(not bridge.call("close_assembly") and not ack(bridge,p,9002001,b) and not bridge.call("assemble_once"),"CLOSED_NO_REPLAY"): return
    bridge=Bridge.new()
    b=before.duplicate(true)
    b["m_MyId"]=124
    b["m_money"]=24680
    p=login_to_player(bridge,"O10A_TEST_C_SECOND",124)
    if not check(ack(bridge,p,9002001,b) and bridge.call("assemble_once") and bridge.call("private_view")["player_id"]==124 and bridge.call("private_view")["money"]==24680,"SECOND_ACCOUNT_ISOLATION"): return
    if not check(bridge.call("close_assembly"),"SECOND_ACCOUNT_CLOSE"): return
    bridge=Bridge.new()
    p=login_to_player(bridge,"O10A_TEST_C_FAILURE",123)
    if not check(ack(bridge,p,9002001,before) and not bridge.call("assemble_once",1,true),"ACTUAL_LOADER_FAILURE"): return
    r=bridge.call("assembly_report")
    if not check(r["phase"]=="FAILED_CLOSED" and r["last_error"].begins_with("RUN:") and r["failed_trace"]["registry"]["phase"]=="FAILED" and r["cleanup"]["master_net_refs"]==0 and r["cleanup"]["live_leases"]==0 and r["cleanup"]["record_released"],"PARTIAL_FAILURE_CLEANUP"): return
    if not check(not bridge.call("assemble_once") and bridge.call("private_view").is_empty() and not ack(bridge,p,9002001,before),"FAILED_NO_RETRY"): return
    bridge=Bridge.new()
    bad=before.duplicate(true)
    bad["m_activity_set"]["m_activities"][0]["m_activity_data"]="malformed"
    p=login_to_player(bridge,"O10A_TEST_C_BAD_ACTIVITY",123)
    if not check(ack(bridge,p,9002001,bad) and not bridge.call("assemble_once"),"SHAPE_VALID_SEMANTIC_FAILURE"): return
    r=bridge.call("assembly_report")
    if not check(r["phase"]=="FAILED_CLOSED" and r["last_error"].begins_with("PREPARE:") and bridge.call("private_view").is_empty(),"SEMANTIC_FAILURE_NOT_PUBLISHED"): return
    finished=true
    print("A12O10C_PASS checks=",passed," master_blocked=14")
    quit(0)
