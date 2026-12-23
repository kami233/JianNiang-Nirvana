extends SceneTree
const Handoff = preload("res://scripts/original_brain/original_persistent_master_handoff_stage90cb.gd")
const LegacyOwner = preload("res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd")
const Store = preload("res://scripts/original_brain/original_persistent_player_store_stage90cb.gd")
const FIXTURE = {"packet":{"m_GetGoldMask":5,"m_MyExplitionInfo":{"m_info":[]},"m_MyId":123,"m_activity":0,"m_activity_set":{"m_activities":[{"m_activity_data":"50;90;0&100&2&3&6071,1,2#7011,1,5|","m_activity_id":4},{"m_activity_data":"1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,7,5,6","m_activity_id":1}]},"m_batch_fight_times":0,"m_buy_card_slot_times":0,"m_buy_fabao_slot_times":0,"m_camp":0,"m_camp_war_pve_points":0,"m_camp_war_pve_restore_seconds_left":0,"m_camp_war_pvp_points":0,"m_camp_war_pvp_restore_seconds_left":0,"m_card_book":[129,255],"m_card_id_creation":0,"m_card_set":{"m_cards":[{"m_NowDamagedState":2,"m_NowHp":321,"m_NowMaxHp":456,"m_bt_level":0,"m_card_id":156502004,"m_card_inst_id":901,"m_exp":0,"m_level":30,"m_protected":false,"m_slots":[{"m_fabao":{"m_enchant_exp":0,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200,"m_fabao_id":231111001,"m_fabao_inst_id":702,"m_level":6},"m_slot_idx":0}]},{"m_NowDamagedState":2,"m_NowHp":3000,"m_NowMaxHp":4000,"m_bt_level":0,"m_card_id":151102002,"m_card_inst_id":902,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}]},"m_cardbook_damagestatus":[3,0],"m_charge_ranking_list_seconds_left":0,"m_christmas_begin_time":"a","m_christmas_end_time":"b","m_christmas_mask":[1,2],"m_client_guide_data":"","m_client_guide_step":0,"m_continue_charge_begin_time":"c","m_continue_charge_end_time":"d","m_continue_login_days":0,"m_continuecharge_info":{"m_chargeinfo":[{"m_charged_num":10,"misCanGet":[true,false]}],"m_continuecharge_num":2,"m_cur_day":1},"m_continuecharge_num":0,"m_copy_map_reset_cost":0,"m_copy_map_reset_times":0,"m_copy_map_rewards_taken_flags":[129,1],"m_copy_map_stars":[228,27],"m_country_fight_map_stars":{"m_country_map_stars":[{"m_country_one_map_stars":[1,2,3],"m_scene_id":999}]},"m_country_fight_times":4,"m_disable_say":false,"m_dynamic_shop_queried":false,"m_dynamic_shop_refresh_times":0,"m_energy":0,"m_energy_buy_times":0,"m_energy_recv_times":0,"m_energy_restore_seconds_left":0,"m_energy_sent_times":0,"m_energy_taken":false,"m_exp":0,"m_explition_rob_times":3,"m_exploit":0,"m_fabao_book":[65,160],"m_fabao_set":{"m_fabaos":[{"m_enchant_exp":30,"m_enchant_level":1,"m_enchant_prop_id1":151,"m_enchant_prop_id2":200,"m_enchant_prop_id3":0,"m_fabao_id":221111001,"m_fabao_inst_id":701,"m_level":3},{"m_enchant_exp":0,"m_enchant_level":0,"m_enchant_prop_id1":0,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0,"m_fabao_id":237300001,"m_fabao_inst_id":703,"m_level":1}]},"m_fight_counter_set":{"m_fight_counters":[{"m_fight_idx":0,"m_fight_times":5,"m_reset_times":1,"m_scene_id":10001}]},"m_first_card_id":145101001,"m_first_fabao_id":221111001,"m_first_time_charge":false,"m_first_time_level2_roll_card":false,"m_first_time_level3_roll_card":false,"m_form_set":{"m_forms":[{"m_form_idx":0,"m_slots":[{"m_card_inst_id":901,"m_pos":0},{"m_card_inst_id":902,"m_pos":1}]}]},"m_free_dynamic_shop_refresh_times":0,"m_get_vip_card":false,"m_gold":17,"m_has_daily_or_weekly_rewards":false,"m_hatch_info":{"m_begin_time":123,"m_quantity":2,"m_target_item_id":7011},"m_icon":145101001,"m_icon_list":[145101001],"m_is_get_today_gold":true,"m_jing_ji_times":0,"m_ju_bao_pen_seconds_left":0,"m_ju_bao_pen_step":0,"m_level":12,"m_level2_copy_map_rewards_taken_flags":[2],"m_level2_copy_map_stars":[255],"m_level2_ongoing_copy_map_id":0,"m_level2_ongoing_fight_idx":0,"m_level2_roll_card_cd":0,"m_level3_roll_burst_left":0,"m_level3_roll_card_cd":0,"m_mail_box":{"m_mails":[{"m_content":"舰娘,hello,world","m_item_list":"opaque_test_attachment","m_msg_id":"test-mail","m_quantity":0,"m_read_time":"","m_send_time":"","m_sender_icon":0,"m_sender_id":3,"m_taken":false}]},"m_maintain_data":{"m_cards":[]},"m_money":12345,"m_money_buy_cost":0,"m_money_buy_times":0,"m_month_card_times_left":0,"m_month_card_used":false,"m_name":"O10C_TEST","m_next_explition_card_type":"12345,0|23451,1|34512,0|45123,1","m_num_card_slots":8,"m_num_fabao_slots":8,"m_offline_item_set":{"m_items":[{"m_item_id":8001,"m_quantity":99}]},"m_ongoing_copy_map_id":0,"m_ongoing_fight_idx":0,"m_order_num":"","m_other_item_set":{"m_items":[{"m_item_id":8001,"m_quantity":3},{"m_item_id":655101001,"m_quantity":2}]},"m_prestige":0,"m_priesthood":0,"m_priesthood_rewards_received":false,"m_recipe_set":{"m_recipe_ids":[10001,10002]},"m_reputation":0,"m_reset_search_times":0,"m_rob_times":2,"m_rob_times_restore_left":17,"m_rp":0,"m_search_times":8,"m_search_times_restore_left":0,"m_server_guide_step":0,"m_sign_in_step":0,"m_signed_in":false,"m_speed":0,"m_task_set":{"m_tasks":[{"m_ongoing_step":2,"m_task_id":14},{"m_ongoing_step":3,"m_task_id":5}]},"m_timed_shop_seconds_left":0,"m_total_gold_charged":1200,"m_trade_infos":{"m_trade_info":[]},"m_vip_gift_taken_set":{"m_gift_ids":[]},"m_waitmaintain_data":{"m_cards":[]},"m_yuanzhengbi":30},"enhance":{"kind":"EQUIPMENT_RESPONSE_V1","wire":{"dest":122,"packet":{"m_IsAuto":true,"m_card_inst_id":0,"m_fabao_inst_id":701,"m_from_card":false},"request_code":1058,"response_code":9002005,"result":{"m_cost_money":120,"m_level_add":[1,2]},"seq":1,"tx_id":"CB_ENHANCE"}}}
var passed: int=0
var finished: bool=false
var account: RefCounted
func check(ok: bool, tag: String) -> bool:
    if not ok:
        finished=true
        push_error("A12O10CB_CHECK_FAIL "+tag)
        if account!=null: account.call("close_account")
        quit(2)
        return false
    passed+=1
    print("A12O10CB_CHECK_PASS "+tag)
    return true
func _initialize() -> void:
    create_timer(120.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("A12O10CB_CHECK_FAIL WATCHDOG")
            quit(3))
    call_deferred("_run")
func _run() -> void:
    for key in ["JN_O10A_EXPLICIT_TEST","JN_O10B_EXPLICIT_TEST","JN_O10C_EXPLICIT_TEST","JN_O10CA_EXPLICIT_TEST"]: OS.set_environment(key,"1")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_account")
    var mode: String=OS.get_environment("JN_O10CB_MODE")
    var packet: Dictionary=FIXTURE["packet"].duplicate(true)
    var ops: Array=[FIXTURE["enhance"].duplicate(true)]
    var resource: Array=[{"domain":"m_money","delta":100},{"domain":"m_gold","delta":-2},{"domain":"items","id":8001,"delta":2}]
    account=Handoff.new()
    if mode=="COMMIT":
        OS.unset_environment("JN_O10CB_EXPLICIT_TEST")
        if not check(not account.call("create_test_account",path,123,packet),"EXPLICIT_SCOPE_REQUIRED"): return
        OS.set_environment("JN_O10CB_EXPLICIT_TEST","1")
        if not check(not account.call("open_test_account",path,123),"ABSENT_NO_AUTO_GENESIS"): return
        var bad: Dictionary=packet.duplicate(true)
        bad.erase("m_money")
        if not check(not account.call("create_test_account",path,123,bad) and not FileAccess.file_exists(path.path_join("commit_000001.json")),"INCOMPLETE_NO_GENESIS"): return
        bad=packet.duplicate(true)
        bad["m_maintain_data"]["m_cards"].append({"m_card_inst_id":901,"m_remain_second":120,"m_Hp_Init_":321,"m_slot":0})
        if not check(not account.call("create_test_account",path,123,bad) and not FileAccess.file_exists(path.path_join("commit_000001.json")),"REPAIR_FENCE_NO_GENESIS"): return
        if not check(not account.call("create_test_account",path,124,packet),"WRONG_ID_NO_GENESIS"): return
        if not check(account.call("create_test_account",path,123,packet),"GENESIS_AND_MASTER"): return
        var v: Dictionary=account.call("account_view")
        if not check(v["generation"]==1 and v["master"]["money"]==12345 and v["master"]["gold"]==17 and v["master"]["bag"][0]["m_level"]==3,"GENESIS_VIEW"): return
        if not check(v["state"]["packet_context"].size()==104 and not v["state"]["packet_context"].has("m_money") and not v["state"]["packet_context"].has("m_card_set"),"SINGLE_ASSET_STORAGE"): return
        var contender: RefCounted=Handoff.new()
        if not check(not contender.call("open_test_account",path,123),"SECOND_WRITER_DENIED"): return
        var token: String=v["token"]
        v["master"]["money"]=0
        v["state"]["resources"]["m_money"]=0
        if not check(account.call("account_view")["master"]["money"]==12345 and account.call("account_view")["state"]["resources"]["m_money"]==12345,"DETACHED_VIEWS"): return
        var r: Dictionary=account.call("submit_test","CB_BAD",[{"domain":"m_money","delta":-999999}],1,token)
        if not check(not r.get("ok",false) and account.call("account_view")["token"]==token,"INVALID_DELTA_NO_PUBLICATION"): return
        r=account.call("submit_test","CB_RESOURCE",resource,0,token)
        if not check(not r.get("ok",false) and account.call("account_view")["token"]==token,"STALE_DENIED"): return
        r=account.call("submit_test","CB_RESOURCE",resource,1,token)
        if not check(r.get("published",false) and r["generation"]==2,"RESOURCE_COMMIT"): return
        v=account.call("account_view")
        if not check(v["master"]["money"]==12445 and v["master"]["gold"]==15 and v["master"]["item8001"]==5 and v["state"]["resources"]["items"]["8001"]==5,"RESOURCE_MODEL_REFRESH"): return
        var old_token: String=v["token"]
        var bad_ops: Array=ops.duplicate(true)
        bad_ops[0]["wire"]["result"]["m_cost_money"]=999999
        r=account.call("submit_test","CB_ENHANCE",bad_ops,2,old_token)
        if not check(not r.get("ok",false) and r.get("reason")=="EQUIPMENT_ENHANCE_BALANCE_OR_RANGE" and account.call("account_view")["token"]==old_token,"BAD_ENHANCE_DENIED"): return
        var full_state: Dictionary=v["state"].duplicate(true)
        var raw_core: Dictionary=full_state.duplicate(true)
        raw_core.erase("packet_context")
        var old_reject: Dictionary=LegacyOwner.new().call("_derive",raw_core,ops)
        print("A12O10CB1_LEGACY_WITNESS ",JSON.stringify(old_reject))
        if not check(not old_reject.get("ok",false) and old_reject.get("reason")=="EQUIPMENT_CARD_ROW_INVALID","LEGACY_FULL_CARD_DENIED"): return
        var pure: RefCounted=Store.new()
        var candidate: Dictionary=pure.call("_derive",full_state,ops)
        print("A12O10CB1_COMPAT_WITNESS ",JSON.stringify({"ok":candidate.get("ok",false),"reason":candidate.get("reason",""),"published":candidate.get("published",false)}))
        if not check(candidate.get("ok",false) and not candidate.get("published",false) and pure.call("_same",candidate["state"]["cards"],full_state["cards"]) and pure.call("_same",candidate["state"]["packet_context"],full_state["packet_context"]) and candidate["state"]["resources"]["m_money"]==12325 and candidate["state"]["bag"][0]["m_level"]==6 and account.call("account_view")["token"]==old_token,"COMPAT_PREVIEW_PRESERVES_FULL_CARD"): return
        r=account.call("submit_test","CB_ENHANCE",ops,2,old_token)
        print("A12O10CB1_COMMIT_WITNESS ",JSON.stringify({"ok":r.get("ok",false),"reason":r.get("reason",""),"published":r.get("published",false),"generation":r.get("generation",0)}))
        if not check(r.get("ok",false) and r.get("published",false) and r["generation"]==3,"EQUIPMENT_COMMIT"): return
        v=account.call("account_view")
        if not check(v["master"]["money"]==12325 and v["master"]["bag"][0]["m_level"]==6 and v["master"]["bag"][0]["m_fabao_inst_id"]==701,"EQUIPMENT_MODEL_REFRESH"): return
        if not check(v["master"]["raw"]["m_offline_item_set"]==packet["m_offline_item_set"] and v["master"]["raw"]["m_mail_box"]==packet["m_mail_box"] and v["master"]["raw"]["m_activity_set"]==packet["m_activity_set"] and v["master"]["cards"][0]["m_NowHp"]==321 and v["master"]["form1"]=={1:901,2:902},"CONTEXT_AND_HP_PRESERVED"): return
        if not check(v["master"]["aliases"]["base"] and v["master"]["aliases"]["cards"] and v["master"]["catalog_witness"]["bag_aliases"] and v["master"]["event_owner"]["live_leases"]==11,"CURRENT_MASTER_ALIASES"): return
        r=account.call("submit_test","CB_ENHANCE",ops,2,old_token)
        if not check(r.get("ok",false) and r.get("duplicate",false) and not r.get("published",false) and account.call("account_view")["token"]==v["token"],"DUPLICATE_NO_REFRESH_OR_DEBIT"): return
        if not check(not account.call("submit_test","CB_ENHANCE",bad_ops,2,old_token).get("ok",false),"TX_CONFLICT_DENIED"): return
        if not check(account.call("close_account") and account.call("account_view").is_empty(),"CLOSE_AND_RELEASE"): return
    elif mode=="REOPEN":
        OS.set_environment("JN_O10CB_EXPLICIT_TEST","1")
        if not check(not account.call("open_test_account",path,124),"WRONG_ACCOUNT_DENIED"): return
        if not check(not account.call("create_test_account",path,123,packet),"NO_SECOND_GENESIS"): return
        if not check(account.call("open_test_account",path,123),"REOPEN_FROM_DISK"): return
        var v: Dictionary=account.call("account_view")
        if not check(v["generation"]==3 and v["master"]["money"]==12325 and v["master"]["gold"]==15 and v["master"]["item8001"]==5,"LATEST_RESOURCE_MODEL"): return
        if not check(v["master"]["bag"][0]["m_level"]==6 and v["master"]["bag"][0]["m_fabao_inst_id"]==701 and v["master"]["cards"][0]["m_NowHp"]==321,"LATEST_EQUIPMENT_MODEL"): return
        if not check(v["master"]["raw"]["m_mail_box"]==packet["m_mail_box"] and v["master"]["raw"]["m_offline_item_set"]==packet["m_offline_item_set"] and v["master"]["catalog_witness"]["repair_absent"],"REOPEN_CONTEXT_FENCE"): return
        var r: Dictionary=account.call("submit_test","CB_RESOURCE",resource,1,"historical")
        if not check(r.get("duplicate",false) and not r.get("published",false) and account.call("account_view")["token"]==v["token"],"HISTORICAL_ACK_NO_WRITE"): return
        if not check(account.call("close_account") and account.call("account_view").is_empty(),"REOPEN_RELEASE"): return
    else:
        push_error("A12O10CB_CHECK_FAIL MODE")
        quit(2)
        return
    finished=true
    print("A12O10CB_PASS mode=",mode," checks=",passed," master_blocked=14")
    quit(0)
