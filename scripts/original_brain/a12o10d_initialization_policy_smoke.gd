extends SceneTree
const Gate = preload("res://scripts/original_brain/original_initialization_policy_gate_stage90d.gd")
const RAW = "{\"account_id\":123,\"namespace\":\"O10D_TEST\",\"packet\":{\"m_GetGoldMask\":5,\"m_MyExplitionInfo\":{\"m_info\":[]},\"m_MyId\":123,\"m_activity\":0,\"m_activity_set\":{\"m_activities\":[{\"m_activity_data\":\"50;90;0&100&2&3&6071,1,2#7011,1,5|\",\"m_activity_id\":4},{\"m_activity_data\":\"1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,7,5,6\",\"m_activity_id\":1}]},\"m_batch_fight_times\":0,\"m_buy_card_slot_times\":0,\"m_buy_fabao_slot_times\":0,\"m_camp\":0,\"m_camp_war_pve_points\":0,\"m_camp_war_pve_restore_seconds_left\":0,\"m_camp_war_pvp_points\":0,\"m_camp_war_pvp_restore_seconds_left\":0,\"m_card_book\":[129,255],\"m_card_id_creation\":0,\"m_card_set\":{\"m_cards\":[{\"m_NowDamagedState\":2,\"m_NowHp\":321,\"m_NowMaxHp\":456,\"m_bt_level\":0,\"m_card_id\":156502004,\"m_card_inst_id\":901,\"m_exp\":0,\"m_level\":30,\"m_protected\":false,\"m_slots\":[{\"m_fabao\":{\"m_enchant_exp\":0,\"m_enchant_level\":1,\"m_enchant_prop_id1\":600,\"m_enchant_prop_id2\":75,\"m_enchant_prop_id3\":200,\"m_fabao_id\":231111001,\"m_fabao_inst_id\":702,\"m_level\":6},\"m_slot_idx\":0}]},{\"m_NowDamagedState\":2,\"m_NowHp\":3000,\"m_NowMaxHp\":4000,\"m_bt_level\":0,\"m_card_id\":151102002,\"m_card_inst_id\":902,\"m_exp\":0,\"m_level\":1,\"m_protected\":false,\"m_slots\":[]}]},\"m_cardbook_damagestatus\":[3,0],\"m_charge_ranking_list_seconds_left\":0,\"m_christmas_begin_time\":\"a\",\"m_christmas_end_time\":\"b\",\"m_christmas_mask\":[1,2],\"m_client_guide_data\":\"\",\"m_client_guide_step\":0,\"m_continue_charge_begin_time\":\"c\",\"m_continue_charge_end_time\":\"d\",\"m_continue_login_days\":0,\"m_continuecharge_info\":{\"m_chargeinfo\":[{\"m_charged_num\":10,\"misCanGet\":[true,false]}],\"m_continuecharge_num\":2,\"m_cur_day\":1},\"m_continuecharge_num\":0,\"m_copy_map_reset_cost\":0,\"m_copy_map_reset_times\":0,\"m_copy_map_rewards_taken_flags\":[129,1],\"m_copy_map_stars\":[228,27],\"m_country_fight_map_stars\":{\"m_country_map_stars\":[{\"m_country_one_map_stars\":[1,2,3],\"m_scene_id\":999}]},\"m_country_fight_times\":4,\"m_disable_say\":false,\"m_dynamic_shop_queried\":false,\"m_dynamic_shop_refresh_times\":0,\"m_energy\":0,\"m_energy_buy_times\":0,\"m_energy_recv_times\":0,\"m_energy_restore_seconds_left\":0,\"m_energy_sent_times\":0,\"m_energy_taken\":false,\"m_exp\":0,\"m_explition_rob_times\":3,\"m_exploit\":0,\"m_fabao_book\":[65,160],\"m_fabao_set\":{\"m_fabaos\":[{\"m_enchant_exp\":30,\"m_enchant_level\":1,\"m_enchant_prop_id1\":151,\"m_enchant_prop_id2\":200,\"m_enchant_prop_id3\":0,\"m_fabao_id\":221111001,\"m_fabao_inst_id\":701,\"m_level\":3},{\"m_enchant_exp\":0,\"m_enchant_level\":0,\"m_enchant_prop_id1\":0,\"m_enchant_prop_id2\":0,\"m_enchant_prop_id3\":0,\"m_fabao_id\":237300001,\"m_fabao_inst_id\":703,\"m_level\":1}]},\"m_fight_counter_set\":{\"m_fight_counters\":[{\"m_fight_idx\":0,\"m_fight_times\":5,\"m_reset_times\":1,\"m_scene_id\":10001}]},\"m_first_card_id\":145101001,\"m_first_fabao_id\":221111001,\"m_first_time_charge\":false,\"m_first_time_level2_roll_card\":false,\"m_first_time_level3_roll_card\":false,\"m_form_set\":{\"m_forms\":[{\"m_form_idx\":0,\"m_slots\":[{\"m_card_inst_id\":901,\"m_pos\":0},{\"m_card_inst_id\":902,\"m_pos\":1}]}]},\"m_free_dynamic_shop_refresh_times\":0,\"m_get_vip_card\":false,\"m_gold\":17,\"m_has_daily_or_weekly_rewards\":false,\"m_hatch_info\":{\"m_begin_time\":123,\"m_quantity\":2,\"m_target_item_id\":7011},\"m_icon\":145101001,\"m_icon_list\":[145101001],\"m_is_get_today_gold\":true,\"m_jing_ji_times\":0,\"m_ju_bao_pen_seconds_left\":0,\"m_ju_bao_pen_step\":0,\"m_level\":12,\"m_level2_copy_map_rewards_taken_flags\":[2],\"m_level2_copy_map_stars\":[255],\"m_level2_ongoing_copy_map_id\":0,\"m_level2_ongoing_fight_idx\":0,\"m_level2_roll_card_cd\":0,\"m_level3_roll_burst_left\":0,\"m_level3_roll_card_cd\":0,\"m_mail_box\":{\"m_mails\":[{\"m_content\":\"舰娘,hello,world\",\"m_item_list\":\"opaque_test_attachment\",\"m_msg_id\":\"test-mail\",\"m_quantity\":0,\"m_read_time\":\"\",\"m_send_time\":\"\",\"m_sender_icon\":0,\"m_sender_id\":3,\"m_taken\":false}]},\"m_maintain_data\":{\"m_cards\":[]},\"m_money\":12345,\"m_money_buy_cost\":0,\"m_money_buy_times\":0,\"m_month_card_times_left\":0,\"m_month_card_used\":false,\"m_name\":\"O10C_TEST\",\"m_next_explition_card_type\":\"12345,0|23451,1|34512,0|45123,1\",\"m_num_card_slots\":8,\"m_num_fabao_slots\":8,\"m_offline_item_set\":{\"m_items\":[{\"m_item_id\":8001,\"m_quantity\":99}]},\"m_ongoing_copy_map_id\":0,\"m_ongoing_fight_idx\":0,\"m_order_num\":\"\",\"m_other_item_set\":{\"m_items\":[{\"m_item_id\":8001,\"m_quantity\":3},{\"m_item_id\":655101001,\"m_quantity\":2}]},\"m_prestige\":0,\"m_priesthood\":0,\"m_priesthood_rewards_received\":false,\"m_recipe_set\":{\"m_recipe_ids\":[10001,10002]},\"m_reputation\":0,\"m_reset_search_times\":0,\"m_rob_times\":2,\"m_rob_times_restore_left\":17,\"m_rp\":0,\"m_search_times\":8,\"m_search_times_restore_left\":0,\"m_server_guide_step\":0,\"m_sign_in_step\":0,\"m_signed_in\":false,\"m_speed\":0,\"m_task_set\":{\"m_tasks\":[{\"m_ongoing_step\":2,\"m_task_id\":14},{\"m_ongoing_step\":3,\"m_task_id\":5}]},\"m_timed_shop_seconds_left\":0,\"m_total_gold_charged\":1200,\"m_trade_infos\":{\"m_trade_info\":[]},\"m_vip_gift_taken_set\":{\"m_gift_ids\":[]},\"m_waitmaintain_data\":{\"m_cards\":[]},\"m_yuanzhengbi\":30},\"provenance\":{\"m_GetGoldMask\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_MyExplitionInfo\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_MyId\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_activity\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_activity_set\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_batch_fight_times\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_buy_card_slot_times\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_buy_fabao_slot_times\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_camp\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_camp_war_pve_points\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_camp_war_pve_restore_seconds_left\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_camp_war_pvp_points\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_camp_war_pvp_restore_seconds_left\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_card_book\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_card_id_creation\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_card_set\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_cardbook_damagestatus\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_charge_ranking_list_seconds_left\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_christmas_begin_time\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_christmas_end_time\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_christmas_mask\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_client_guide_data\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_client_guide_step\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_continue_charge_begin_time\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_continue_charge_end_time\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_continue_login_days\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_continuecharge_info\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_continuecharge_num\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_copy_map_reset_cost\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_copy_map_reset_times\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_copy_map_rewards_taken_flags\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_copy_map_stars\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_country_fight_map_stars\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_country_fight_times\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_disable_say\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_dynamic_shop_queried\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_dynamic_shop_refresh_times\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_energy\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_energy_buy_times\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_energy_recv_times\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_energy_restore_seconds_left\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_energy_sent_times\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_energy_taken\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_exp\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_explition_rob_times\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_exploit\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_fabao_book\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_fabao_set\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_fight_counter_set\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_first_card_id\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_first_fabao_id\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_first_time_charge\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_first_time_level2_roll_card\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_first_time_level3_roll_card\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_form_set\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_free_dynamic_shop_refresh_times\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_get_vip_card\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_gold\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_has_daily_or_weekly_rewards\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_hatch_info\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_icon\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_icon_list\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_is_get_today_gold\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_jing_ji_times\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_ju_bao_pen_seconds_left\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_ju_bao_pen_step\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_level\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_level2_copy_map_rewards_taken_flags\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_level2_copy_map_stars\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_level2_ongoing_copy_map_id\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_level2_ongoing_fight_idx\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_level2_roll_card_cd\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_level3_roll_burst_left\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_level3_roll_card_cd\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_mail_box\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_maintain_data\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_money\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_money_buy_cost\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_money_buy_times\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_month_card_times_left\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_month_card_used\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_name\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_next_explition_card_type\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_num_card_slots\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_num_fabao_slots\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_offline_item_set\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_ongoing_copy_map_id\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_ongoing_fight_idx\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_order_num\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_other_item_set\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_prestige\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_priesthood\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_priesthood_rewards_received\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_recipe_set\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_reputation\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_reset_search_times\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_rob_times\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_rob_times_restore_left\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_rp\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_search_times\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_search_times_restore_left\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_server_guide_step\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_sign_in_step\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_signed_in\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_speed\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_task_set\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_timed_shop_seconds_left\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_total_gold_charged\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_trade_infos\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_vip_gift_taken_set\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_waitmaintain_data\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\",\"m_yuanzhengbi\":\"CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS\"},\"provider\":\"LOCAL_TEST_POLICY\",\"scope\":\"O10D_SYNTHETIC_POLICY_ONLY\"}"
const APPROVED_HASH = "dbccd66740c2c80b4822725ab652fcc098d362effaf07b8ebc3c23bf29b28b7d"
var gate: RefCounted
var passed: int=0
var finished: bool=false
func check(ok: bool, tag: String) -> bool:
    if not ok:
        finished=true
        push_error("A12O10D_CHECK_FAIL "+tag)
        if gate!=null: gate.call("close_policy_account")
        quit(2)
        return false
    passed+=1
    print("A12O10D_CHECK_PASS "+tag)
    return true
func _initialize() -> void:
    create_timer(120.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("A12O10D_CHECK_FAIL WATCHDOG")
            quit(3))
    call_deferred("_run")
func approval_for(raw: String) -> Dictionary:
    return {"scope":"O10D_SYNTHETIC_POLICY_ONLY","account_id":123,"policy_sha256":raw.sha256_text()}
func rejected(doc: Dictionary) -> bool:
    var raw: String=JSON.stringify(doc)
    return not gate.call("validate_test_policy",raw,approval_for(raw),123).get("ok",false)
func _run() -> void:
    for key in ["JN_O10A_EXPLICIT_TEST","JN_O10B_EXPLICIT_TEST","JN_O10C_EXPLICIT_TEST","JN_O10CA_EXPLICIT_TEST","JN_O10CB_EXPLICIT_TEST"]: OS.set_environment(key,"1")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_d_123")
    var genesis_path: String=path.path_join("commit_000001.json")
    var mode: String=OS.get_environment("JN_O10D_MODE")
    var approval: Dictionary={"scope":"O10D_SYNTHETIC_POLICY_ONLY","account_id":123,"policy_sha256":APPROVED_HASH}
    var ops: Array=[{"domain":"m_money","delta":100},{"domain":"m_gold","delta":-2},{"domain":"items","id":8001,"delta":2}]
    var doc: Dictionary=JSON.parse_string(RAW)
    gate=Gate.new()
    if mode=="COMMIT":
        OS.unset_environment("JN_O10D_EXPLICIT_TEST")
        if not check(not gate.call("bind_test_policy",path,RAW,approval,123,true).get("ok",false),"DEFAULT_DENIED"): return
        OS.set_environment("JN_O10D_EXPLICIT_TEST","1")
        if not check(RAW.sha256_text()==APPROVED_HASH,"PINNED_FIXTURE_DIGEST"): return
        if not check(not gate.call("bind_test_policy",path,RAW,{},123,true).get("ok",false),"MISSING_APPROVAL_DENIED"): return
        if not check(not gate.call("bind_test_policy",path,RAW+" ",approval,123,true).get("ok",false),"CHANGED_BYTES_DENIED"): return
        var bad: Dictionary=doc.duplicate(true)
        bad["provider"]="ORIGINAL_SERVER"
        if not check(rejected(bad),"UNVERIFIED_PROVIDER_DENIED"): return
        bad=doc.duplicate(true)
        bad["namespace"]="REAL_PLAYER"
        if not check(rejected(bad),"REAL_NAMESPACE_DENIED"): return
        if not check(not gate.call("validate_test_policy",RAW,approval,124).get("ok",false),"WRONG_APPROVAL_ID_DENIED"): return
        bad=doc.duplicate(true)
        bad["packet"]["m_MyId"]=124
        if not check(rejected(bad),"WRONG_PACKET_ID_DENIED"): return
        bad=doc.duplicate(true)
        bad["provenance"].erase("m_money")
        if not check(rejected(bad),"MISSING_PROVENANCE_DENIED"): return
        bad=doc.duplicate(true)
        bad["provenance"]["m_money"]="UNRESOLVED"
        if not check(rejected(bad),"UNRESOLVED_PROVENANCE_DENIED"): return
        bad=doc.duplicate(true)
        bad["packet"].erase("m_money")
        if not check(rejected(bad),"MISSING_FIELD_NOT_ZERO"): return
        bad=doc.duplicate(true)
        bad["packet"]["m_money"]=-1
        if not check(rejected(bad),"INVALID_RANGE_DENIED"): return
        if not check(not gate.call("bind_test_policy",path.get_base_dir().path_join("JN_A11O9D_o9e_cb_d_124"),RAW,approval,123,true).get("ok",false),"WRONG_ROOT_DENIED"): return
        if not check(not gate.call("bind_test_policy",ProjectSettings.globalize_path("res://").path_join("JN_A11O9D_o9e_cb_d_123"),RAW,approval,123,true).get("ok",false),"PROJECT_ROOT_DENIED"): return
        if not check(not gate.call("bind_test_policy",path,RAW,approval,123,false).get("ok",false) and not FileAccess.file_exists(genesis_path),"ABSENT_NO_AUTO_GENESIS"): return
        if not check(gate.call("validate_test_policy",RAW,approval,123).get("ok",false) and not FileAccess.file_exists(genesis_path),"VALID_POLICY_NO_WRITE"): return
        var result: Dictionary=gate.call("bind_test_policy",path,RAW,approval,123,true)
        print("A12O10D_BIND_WITNESS ",result)
        if not check(result.get("ok",false) and FileAccess.file_exists(genesis_path),"EXPLICIT_TEST_GENESIS"): return
        var v: Dictionary=gate.call("policy_view")
        if not check(v.get("generation")==1 and v.get("account_id")==123 and v.get("policy_sha256")==APPROVED_HASH and v["master"]["money"]==12345,"MASTER_BOUND_TO_POLICY"): return
        var other: RefCounted=Gate.new()
        if not check(not other.call("bind_test_policy",path,RAW,approval,123,false).get("ok",false),"SECOND_WRITER_DENIED"): return
        result=gate.call("submit_policy_test","D_RESOURCE",ops,1,v["token"])
        if not check(result.get("ok",false) and result.get("published",false),"RESOURCE_COMMIT"): return
        v=gate.call("policy_view")
        if not check(v["generation"]==2 and v["master"]["money"]==12445 and v["master"]["gold"]==15 and v["master"]["item8001"]==5,"LATEST_MASTER_PROJECTION"): return
        if not check(v["real_player_bound"]==false and v["master_blocked"]==14,"AUTHORITY_REMAINS_TEST_ONLY"): return
        if not check(gate.call("close_policy_account") and gate.call("policy_view").is_empty(),"RELEASE"): return
    elif mode=="REOPEN":
        OS.set_environment("JN_O10D_EXPLICIT_TEST","1")
        if not check(not gate.call("bind_test_policy",path,RAW,{},123,false).get("ok",false),"REOPEN_APPROVAL_REQUIRED"): return
        var bad: Dictionary=doc.duplicate(true)
        bad["packet"]["m_money"]=12346
        var alternate: String=JSON.stringify(bad)
        if not check(gate.call("validate_test_policy",alternate,approval_for(alternate),123).get("ok",false),"OTHER_VALID_TEST_POLICY"): return
        var result: Dictionary=gate.call("bind_test_policy",path,alternate,approval_for(alternate),123,false)
        if not check(result.get("reason")=="D_GENESIS_POLICY_MISMATCH" and gate.call("policy_view").is_empty(),"GENESIS_POLICY_MISMATCH_DENIED"): return
        if not check(not gate.call("bind_test_policy",path,RAW,approval,123,true).get("ok",false),"SECOND_GENESIS_DENIED"): return
        if not check(gate.call("bind_test_policy",path,RAW,approval,123,false).get("ok",false),"REOPEN_APPROVED_GENESIS"): return
        var v: Dictionary=gate.call("policy_view")
        if not check(v["generation"]==2 and v["master"]["money"]==12445 and v["master"]["gold"]==15 and v["master"]["item8001"]==5 and v["master"]["cards"][0]["m_NowHp"]==321,"NO_REINITIALIZATION"): return
        result=gate.call("submit_policy_test","D_RESOURCE",ops,1,"historical")
        if not check(result.get("duplicate",false) and not result.get("published",false),"HISTORICAL_ACK_NO_DEBIT"): return
        if not check(gate.call("close_policy_account") and gate.call("policy_view").is_empty(),"REOPEN_RELEASE"): return
    else:
        push_error("A12O10D_CHECK_FAIL MODE")
        quit(2)
        return
    finished=true
    print("A12O10D_PASS mode=",mode," checks=",passed," master_blocked=14")
    quit(0)
