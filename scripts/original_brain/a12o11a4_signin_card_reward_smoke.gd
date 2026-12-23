extends SceneTree
const Account=preload("res://scripts/original_brain/original_signin_card_reward_handoff_stage91a4.gd")
const Store=preload("res://scripts/original_brain/original_signin_card_reward_store_stage91a4.gd")
const Book=preload("res://scripts/original_brain/original_card_book_roundtrip_stage91a3a.gd")
const TX="A4S_0123456789abcdef0123456789abcdef"
const TX0="A4E_0123456789abcdef0123456789abcdef"
const WIRE={"tx_id":"A4S_0123456789abcdef0123456789abcdef","month":11,"day":3,"receipt":{"tx_id":"A4S_0123456789abcdef0123456789abcdef","request":1350,"dest":122,"packet":{"m_step":2},"response":9002018,"body":{"m_gain_item_batch":{"m_gain_items":[{"m_type":0,"m_item_id":156502004,"m_item_inst_id":905,"m_level":1}]},"m_gain_gold":{"m_gold":0},"m_gain_money":{"m_money":0}}},"snapshot":{"request_code":1050,"response_code":9002001,"dest":122,"body":{"m_GetGoldMask":5,"m_MyExplitionInfo":{"m_info":[]},"m_MyId":123,"m_activity":0,"m_activity_set":{"m_activities":[{"m_activity_data":"50;90;0&100&2&3&6071,1,2#7011,1,5|","m_activity_id":4},{"m_activity_data":"1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,7,5,6","m_activity_id":1}]},"m_batch_fight_times":0,"m_buy_card_slot_times":0,"m_buy_fabao_slot_times":0,"m_camp":0,"m_camp_war_pve_points":0,"m_camp_war_pve_restore_seconds_left":0,"m_camp_war_pvp_points":0,"m_camp_war_pvp_restore_seconds_left":0,"m_card_book":[135,255],"m_card_id_creation":0,"m_card_set":{"m_cards":[{"m_NowDamagedState":3,"m_NowHp":300,"m_NowMaxHp":456,"m_bt_level":0,"m_card_id":156502004,"m_card_inst_id":901,"m_exp":0,"m_level":30,"m_protected":false,"m_slots":[{"m_fabao":{"m_enchant_exp":0,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200,"m_fabao_id":231111001,"m_fabao_inst_id":702,"m_level":6},"m_slot_idx":0}]},{"m_NowDamagedState":2,"m_NowHp":2800,"m_NowMaxHp":4000,"m_bt_level":0,"m_card_id":151102002,"m_card_inst_id":902,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},{"m_NowDamagedState":2,"m_NowHp":450,"m_NowMaxHp":620,"m_bt_level":0,"m_card_id":156502004,"m_card_inst_id":903,"m_exp":7,"m_level":1,"m_protected":true,"m_slots":[]},{"m_NowDamagedState":0,"m_NowHp":597,"m_NowMaxHp":601,"m_bt_level":0,"m_card_id":156502004,"m_card_inst_id":904,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},{"m_card_inst_id":905,"m_card_id":156502004,"m_level":1,"m_bt_level":0,"m_exp":0,"m_protected":false,"m_NowHp":597,"m_NowDamagedState":0,"m_NowMaxHp":603,"m_slots":[]}]},"m_cardbook_damagestatus":[3,0,1],"m_charge_ranking_list_seconds_left":0,"m_christmas_begin_time":"a","m_christmas_end_time":"b","m_christmas_mask":[1,2],"m_client_guide_data":"","m_client_guide_step":7,"m_continue_charge_begin_time":"c","m_continue_charge_end_time":"d","m_continue_login_days":0,"m_continuecharge_info":{"m_chargeinfo":[{"m_charged_num":10,"misCanGet":[true,false]}],"m_continuecharge_num":2,"m_cur_day":1},"m_continuecharge_num":0,"m_copy_map_reset_cost":0,"m_copy_map_reset_times":0,"m_copy_map_rewards_taken_flags":[129,1],"m_copy_map_stars":[228,27],"m_country_fight_map_stars":{"m_country_map_stars":[{"m_country_one_map_stars":[1,2,3],"m_scene_id":999}]},"m_country_fight_times":4,"m_disable_say":false,"m_dynamic_shop_queried":false,"m_dynamic_shop_refresh_times":0,"m_energy":0,"m_energy_buy_times":0,"m_energy_recv_times":0,"m_energy_restore_seconds_left":0,"m_energy_sent_times":0,"m_energy_taken":false,"m_exp":0,"m_explition_rob_times":3,"m_exploit":0,"m_fabao_book":[67,161],"m_fabao_set":{"m_fabaos":[{"m_enchant_exp":30,"m_enchant_level":1,"m_enchant_prop_id1":151,"m_enchant_prop_id2":200,"m_enchant_prop_id3":0,"m_fabao_id":221111001,"m_fabao_inst_id":701,"m_level":6},{"m_enchant_exp":0,"m_enchant_level":0,"m_enchant_prop_id1":0,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0,"m_fabao_id":237300001,"m_fabao_inst_id":703,"m_level":1},{"m_enchant_exp":0,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0,"m_fabao_id":237300001,"m_fabao_inst_id":704,"m_level":1},{"m_enchant_exp":0,"m_enchant_level":0,"m_enchant_prop_id1":151,"m_enchant_prop_id2":31,"m_enchant_prop_id3":51,"m_fabao_id":221111001,"m_fabao_inst_id":705,"m_level":1},{"m_enchant_exp":0,"m_enchant_level":0,"m_enchant_prop_id1":151,"m_enchant_prop_id2":31,"m_enchant_prop_id3":51,"m_fabao_id":221111001,"m_fabao_inst_id":706,"m_level":1}]},"m_fight_counter_set":{"m_fight_counters":[{"m_fight_idx":0,"m_fight_times":5,"m_reset_times":1,"m_scene_id":10001}]},"m_first_card_id":145101001,"m_first_fabao_id":221111001,"m_first_time_charge":false,"m_first_time_level2_roll_card":false,"m_first_time_level3_roll_card":false,"m_form_set":{"m_forms":[{"m_form_idx":0,"m_slots":[{"m_card_inst_id":901,"m_pos":0},{"m_card_inst_id":902,"m_pos":1}]}]},"m_free_dynamic_shop_refresh_times":0,"m_get_vip_card":false,"m_gold":31,"m_has_daily_or_weekly_rewards":false,"m_hatch_info":{"m_begin_time":123,"m_quantity":2,"m_target_item_id":7011},"m_icon":145101001,"m_icon_list":[145101001],"m_is_get_today_gold":true,"m_jing_ji_times":0,"m_ju_bao_pen_seconds_left":0,"m_ju_bao_pen_step":0,"m_level":12,"m_level2_copy_map_rewards_taken_flags":[2],"m_level2_copy_map_stars":[255],"m_level2_ongoing_copy_map_id":0,"m_level2_ongoing_fight_idx":0,"m_level2_roll_card_cd":0,"m_level3_roll_burst_left":0,"m_level3_roll_card_cd":0,"m_mail_box":{"m_mails":[{"m_content":"舰娘,hello,world","m_item_list":"opaque_test_attachment","m_msg_id":"test-mail","m_quantity":0,"m_read_time":"","m_send_time":"","m_sender_icon":0,"m_sender_id":3,"m_taken":false}]},"m_maintain_data":{"m_cards":[]},"m_money":12365,"m_money_buy_cost":0,"m_money_buy_times":0,"m_month_card_times_left":0,"m_month_card_used":false,"m_name":"O10C_TEST","m_next_explition_card_type":"12345,0|23451,1|34512,0|45123,1","m_num_card_slots":8,"m_num_fabao_slots":8,"m_offline_item_set":{"m_items":[{"m_item_id":8001,"m_quantity":99}]},"m_ongoing_copy_map_id":0,"m_ongoing_fight_idx":0,"m_order_num":"","m_other_item_set":{"m_items":[{"m_item_id":8001,"m_quantity":14},{"m_item_id":655101001,"m_quantity":3}]},"m_prestige":0,"m_priesthood":0,"m_priesthood_rewards_received":false,"m_recipe_set":{"m_recipe_ids":[10001,10002,1221111001]},"m_reputation":0,"m_reset_search_times":0,"m_rob_times":2,"m_rob_times_restore_left":17,"m_rp":0,"m_search_times":8,"m_search_times_restore_left":0,"m_server_guide_step":0,"m_sign_in_step":3,"m_signed_in":true,"m_speed":0,"m_task_set":{"m_tasks":[{"m_ongoing_step":2,"m_task_id":14},{"m_ongoing_step":3,"m_task_id":5}]},"m_timed_shop_seconds_left":0,"m_total_gold_charged":1200,"m_trade_infos":{"m_trade_info":[]},"m_vip_gift_taken_set":{"m_gift_ids":[]},"m_waitmaintain_data":{"m_cards":[]},"m_yuanzhengbi":30}}}
const ELIG={"tx_id":"A4E_0123456789abcdef0123456789abcdef","request_code":1050,"response_code":9002001,"dest":122,"body":{"m_GetGoldMask":5,"m_MyExplitionInfo":{"m_info":[]},"m_MyId":123,"m_activity":0,"m_activity_set":{"m_activities":[{"m_activity_data":"50;90;0&100&2&3&6071,1,2#7011,1,5|","m_activity_id":4},{"m_activity_data":"1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,7,5,6","m_activity_id":1}]},"m_batch_fight_times":0,"m_buy_card_slot_times":0,"m_buy_fabao_slot_times":0,"m_camp":0,"m_camp_war_pve_points":0,"m_camp_war_pve_restore_seconds_left":0,"m_camp_war_pvp_points":0,"m_camp_war_pvp_restore_seconds_left":0,"m_card_book":[131,255],"m_card_id_creation":0,"m_card_set":{"m_cards":[{"m_NowDamagedState":3,"m_NowHp":300,"m_NowMaxHp":456,"m_bt_level":0,"m_card_id":156502004,"m_card_inst_id":901,"m_exp":0,"m_level":30,"m_protected":false,"m_slots":[{"m_fabao":{"m_enchant_exp":0,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200,"m_fabao_id":231111001,"m_fabao_inst_id":702,"m_level":6},"m_slot_idx":0}]},{"m_NowDamagedState":2,"m_NowHp":2800,"m_NowMaxHp":4000,"m_bt_level":0,"m_card_id":151102002,"m_card_inst_id":902,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},{"m_NowDamagedState":2,"m_NowHp":450,"m_NowMaxHp":620,"m_bt_level":0,"m_card_id":156502004,"m_card_inst_id":903,"m_exp":7,"m_level":1,"m_protected":true,"m_slots":[]},{"m_NowDamagedState":0,"m_NowHp":597,"m_NowMaxHp":601,"m_bt_level":0,"m_card_id":156502004,"m_card_inst_id":904,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}]},"m_cardbook_damagestatus":[3,0,1],"m_charge_ranking_list_seconds_left":0,"m_christmas_begin_time":"a","m_christmas_end_time":"b","m_christmas_mask":[1,2],"m_client_guide_data":"","m_client_guide_step":7,"m_continue_charge_begin_time":"c","m_continue_charge_end_time":"d","m_continue_login_days":0,"m_continuecharge_info":{"m_chargeinfo":[{"m_charged_num":10,"misCanGet":[true,false]}],"m_continuecharge_num":2,"m_cur_day":1},"m_continuecharge_num":0,"m_copy_map_reset_cost":0,"m_copy_map_reset_times":0,"m_copy_map_rewards_taken_flags":[129,1],"m_copy_map_stars":[228,27],"m_country_fight_map_stars":{"m_country_map_stars":[{"m_country_one_map_stars":[1,2,3],"m_scene_id":999}]},"m_country_fight_times":4,"m_disable_say":false,"m_dynamic_shop_queried":false,"m_dynamic_shop_refresh_times":0,"m_energy":0,"m_energy_buy_times":0,"m_energy_recv_times":0,"m_energy_restore_seconds_left":0,"m_energy_sent_times":0,"m_energy_taken":false,"m_exp":0,"m_explition_rob_times":3,"m_exploit":0,"m_fabao_book":[67,161],"m_fabao_set":{"m_fabaos":[{"m_enchant_exp":30,"m_enchant_level":1,"m_enchant_prop_id1":151,"m_enchant_prop_id2":200,"m_enchant_prop_id3":0,"m_fabao_id":221111001,"m_fabao_inst_id":701,"m_level":6},{"m_enchant_exp":0,"m_enchant_level":0,"m_enchant_prop_id1":0,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0,"m_fabao_id":237300001,"m_fabao_inst_id":703,"m_level":1},{"m_enchant_exp":0,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0,"m_fabao_id":237300001,"m_fabao_inst_id":704,"m_level":1},{"m_enchant_exp":0,"m_enchant_level":0,"m_enchant_prop_id1":151,"m_enchant_prop_id2":31,"m_enchant_prop_id3":51,"m_fabao_id":221111001,"m_fabao_inst_id":705,"m_level":1},{"m_enchant_exp":0,"m_enchant_level":0,"m_enchant_prop_id1":151,"m_enchant_prop_id2":31,"m_enchant_prop_id3":51,"m_fabao_id":221111001,"m_fabao_inst_id":706,"m_level":1}]},"m_fight_counter_set":{"m_fight_counters":[{"m_fight_idx":0,"m_fight_times":5,"m_reset_times":1,"m_scene_id":10001}]},"m_first_card_id":145101001,"m_first_fabao_id":221111001,"m_first_time_charge":false,"m_first_time_level2_roll_card":false,"m_first_time_level3_roll_card":false,"m_form_set":{"m_forms":[{"m_form_idx":0,"m_slots":[{"m_card_inst_id":901,"m_pos":0},{"m_card_inst_id":902,"m_pos":1}]}]},"m_free_dynamic_shop_refresh_times":0,"m_get_vip_card":false,"m_gold":31,"m_has_daily_or_weekly_rewards":false,"m_hatch_info":{"m_begin_time":123,"m_quantity":2,"m_target_item_id":7011},"m_icon":145101001,"m_icon_list":[145101001],"m_is_get_today_gold":true,"m_jing_ji_times":0,"m_ju_bao_pen_seconds_left":0,"m_ju_bao_pen_step":0,"m_level":12,"m_level2_copy_map_rewards_taken_flags":[2],"m_level2_copy_map_stars":[255],"m_level2_ongoing_copy_map_id":0,"m_level2_ongoing_fight_idx":0,"m_level2_roll_card_cd":0,"m_level3_roll_burst_left":0,"m_level3_roll_card_cd":0,"m_mail_box":{"m_mails":[{"m_content":"舰娘,hello,world","m_item_list":"opaque_test_attachment","m_msg_id":"test-mail","m_quantity":0,"m_read_time":"","m_send_time":"","m_sender_icon":0,"m_sender_id":3,"m_taken":false}]},"m_maintain_data":{"m_cards":[]},"m_money":12365,"m_money_buy_cost":0,"m_money_buy_times":0,"m_month_card_times_left":0,"m_month_card_used":false,"m_name":"O10C_TEST","m_next_explition_card_type":"12345,0|23451,1|34512,0|45123,1","m_num_card_slots":8,"m_num_fabao_slots":8,"m_offline_item_set":{"m_items":[{"m_item_id":8001,"m_quantity":99}]},"m_ongoing_copy_map_id":0,"m_ongoing_fight_idx":0,"m_order_num":"","m_other_item_set":{"m_items":[{"m_item_id":8001,"m_quantity":14},{"m_item_id":655101001,"m_quantity":3}]},"m_prestige":0,"m_priesthood":0,"m_priesthood_rewards_received":false,"m_recipe_set":{"m_recipe_ids":[10001,10002,1221111001]},"m_reputation":0,"m_reset_search_times":0,"m_rob_times":2,"m_rob_times_restore_left":17,"m_rp":0,"m_search_times":8,"m_search_times_restore_left":0,"m_server_guide_step":0,"m_sign_in_step":2,"m_signed_in":false,"m_speed":0,"m_task_set":{"m_tasks":[{"m_ongoing_step":2,"m_task_id":14},{"m_ongoing_step":3,"m_task_id":5}]},"m_timed_shop_seconds_left":0,"m_total_gold_charged":1200,"m_trade_infos":{"m_trade_info":[]},"m_vip_gift_taken_set":{"m_gift_ids":[]},"m_waitmaintain_data":{"m_cards":[]},"m_yuanzhengbi":30}}
const PACKET=WIRE["snapshot"]["body"]
var account: RefCounted=Account.new()
var active: bool=false
var finished: bool=false
var checks: int=0
func finish(code: int) -> void:
    if finished: return
    finished=true
    if active: account.call("close_account")
    quit(code)
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A12O11A4_CHECK_FAIL "+label);finish(2);return false
    checks+=1;print("A12O11A4_CHECK_PASS "+label);return true
func _initialize() -> void:
    create_timer(90.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("A12O11A4_CHECK_FAIL WATCHDOG");finish(3))
    call_deferred("_run")
func view() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return bool(Store.new().call("_same",a,b))
func submit(tx: String,w: Dictionary,v: Dictionary,kind: String="A4_SIGNIN_LOGIN_PAIR_V1") -> Dictionary:
    return account.call("submit_test",tx,[{"kind":kind,"wire":w}],int(v["generation"]),str(v["token"]))
func unchanged(v: Dictionary) -> bool:
    var now: Dictionary=view()
    return not now.is_empty() and now["token"]==v["token"] and same(now["state"],v["state"])
func map_exact(actual: Dictionary,expected: Dictionary) -> bool:
    if actual.size()!=expected.size(): return false
    for key in expected:
        if not actual.has(int(key)) or actual[int(key)]!=expected[key]: return false
    return true
func packet_exact(v: Dictionary) -> bool:
    return v.get("generation",0)==12 and not v.get("real_player_bound",true) and v.get("master_blocked",0)==14 and same(Store.new().call("packet_from_state",v["state"]),PACKET) and same(v["master"]["raw"],PACKET)
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A4_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    OS.unset_environment("JN_O11A4_EXPLICIT_TEST")
    if not check(not account.call("open_test_account",path,123),"EXPLICIT_FENCE"): return
    OS.set_environment("JN_O11A4_EXPLICIT_TEST","1")
    if not check(not account.call("open_test_account",path,124),"WRONG_ACCOUNT_OPEN"): return
    if not check(account.call("open_test_account",path,123),"ACCOUNT_OPEN"): return
    active=true
    var contender: RefCounted=Account.new()
    if not check(not contender.call("open_test_account",path,123),"SINGLE_WRITER"): return
    var v: Dictionary=view()
    var src: RefCounted=Store.new()
    var count: int=0
    for m in range(1,13):
        for d in range(1,32):
            if not src.call("source_reward",m,d).is_empty(): count+=1
    if not check(count==365 and src.call("source_reward",2,29).is_empty() and src.call("source_reward",11,31).is_empty(),"SOURCE_365_ROWS"): return
    if not check(src.call("source_reward",11,3)=={"item_id":156502004,"item_level":1,"quantity":1,"vip":0,"vip_multiple":1} and src.call("source_reward",10,3)["item_id"]!=156502004,"NOVEMBER_SOURCE_ROW"): return
    if mode=="COMMIT":
        if not check(v["generation"]==10 and v["state"]["packet_context"]["m_sign_in_step"]==1 and v["state"]["packet_context"]["m_signed_in"]==true and v["state"]["cards"].size()==4,"V10_BASELINE"): return
        if not check(not account.call("signin_row",11,3).get("can_take",true) and not account.call("preview_reward",WIRE["receipt"],11,3).get("ok",true) and unchanged(v),"SIGNED_IN_DENIED"): return
        var bad: Dictionary=ELIG.duplicate(true);bad["body"]["m_money"]=12366
        if not check(not submit(TX0,bad,v,"A4_ELIGIBILITY_SNAPSHOT_V1").get("ok",false) and unchanged(v),"ELIG_UNRELATED_DENIED"): return
        bad=ELIG.duplicate(true);bad["body"]["m_MyId"]=124
        if not check(not submit(TX0,bad,v,"A4_ELIGIBILITY_SNAPSHOT_V1").get("ok",false) and unchanged(v),"ELIG_ACCOUNT_DENIED"): return
        var e: Dictionary=submit(TX0,ELIG,v,"A4_ELIGIBILITY_SNAPSHOT_V1")
        if not check(e.get("ok",false) and e.get("published",false) and e.get("event_intents",["BAD"]).is_empty(),"ELIG_ATOMIC_COMMIT"): return
        v=view()
        if not check(v["generation"]==11 and same(v["master"]["raw"],ELIG["body"]) and v["state"]["cards"].size()==4,"V11_FULL_PACKET"): return
        if not check(account.call("signin_row",11,1)["taken"] and account.call("signin_row",11,2)["taken"] and account.call("signin_row",11,3)["can_take"] and account.call("signin_row",11,3)["request_step"]==2 and not account.call("signin_row",11,4)["can_take"],"SOURCE_DAY_GATE"): return
        var p: Dictionary=account.call("preview_reward",WIRE["receipt"],11,3)
        if not check(p.get("ok",false) and not p.get("commit_allowed",true) and p.get("awaiting_full_snapshot",false) and unchanged(v),"SPARSE_PREVIEW_NO_WRITE"): return
        if not check(not account.call("preview_reward",WIRE["receipt"],10,3).get("ok",true) and unchanged(v),"WRONG_MONTH_DENIED"): return
        if not check(not submit(TX,WIRE["receipt"],v,"GUIDE_SIGNIN_RESPONSE_V1").get("ok",false) and unchanged(v),"DIRECT_RECEIPT_WRITE_DENIED"): return
        bad=WIRE.duplicate(true);bad["day"]=4
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"WRONG_DAY_DENIED"): return
        bad=WIRE.duplicate(true);bad["receipt"]["packet"]["m_step"]=3
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"ONE_BASED_STEP_DENIED"): return
        bad=WIRE.duplicate(true);bad["receipt"]["response"]=2
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"FAILED_RESPONSE_DENIED"): return
        bad=WIRE.duplicate(true);bad.erase("snapshot")
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"MISSING_SNAPSHOT_DENIED"): return
        bad=WIRE.duplicate(true);bad["receipt"]["body"]["m_gain_item_batch"]["m_gain_items"].append(bad["receipt"]["body"]["m_gain_item_batch"]["m_gain_items"][0].duplicate(true))
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"VIP_OR_DUPLICATE_GAIN_DENIED"): return
        bad=WIRE.duplicate(true);bad["receipt"]["body"]["m_gain_gold"]["m_gold"]=1
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"UNCONFIGURED_CURRENCY_DENIED"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_card_set"]["m_cards"][-1]["m_card_inst_id"]=906
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"INSTANCE_MISMATCH_DENIED"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_card_set"]["m_cards"][-1]["m_card_inst_id"]=901
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"EXISTING_INSTANCE_COLLISION_DENIED"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_card_set"]["m_cards"][-1]["m_card_id"]=151102002
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"CONFIG_MISMATCH_DENIED"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_card_set"]["m_cards"][-1]["m_level"]=2
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"LEVEL_MISMATCH_DENIED"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_card_set"]["m_cards"][-1].erase("m_NowMaxHp")
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"SPARSE_CARD_DENIED"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_sign_in_step"]=2
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"SIGNIN_STEP_MISMATCH_DENIED"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_signed_in"]=false
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"SIGNIN_FLAG_MISMATCH_DENIED"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_MyId"]=124
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"CLAIM_ACCOUNT_DENIED"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_card_set"]["m_cards"][0]["m_NowHp"]=301
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"OLD_CARD_MUTATION_DENIED"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_other_item_set"]["m_items"][0]["m_quantity"]=15
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"UNRELATED_ITEM_DENIED"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_fabao_book"][0]=0
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"GEAR_BOOK_DRIFT_DENIED"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_card_book"][0]=256
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"INVALID_BOOK_DENIED"): return
        var stale: Dictionary=v.duplicate(true);stale["generation"]=10
        if not check(not submit(TX,WIRE,stale).get("ok",false) and unchanged(v),"STALE_HEAD_DENIED"): return
        var result: Dictionary=submit(TX,WIRE,v)
        if not check(result.get("ok",false) and result.get("published",false) and result.get("event_intents",[])==["Event_SignIn_Changed","Event_SignIn_Changed"],"SIGNIN_PAIR_ATOMIC_COMMIT"): return
        v=view()
    if not check(packet_exact(v),"V12_FULL_PACKET_ROUNDTRIP"): return
    var rows: Dictionary=account.call("roster_read")
    if not check(rows.get("ok",false) and rows.get("generation",0)==12 and rows.get("token","")==v["token"] and rows["rows"].size()==5 and not rows.get("real_ui_owner_switched",true),"PRIVATE_ROSTER_READ"): return
    var ids: Array=[];var ninghai: Array=[]
    for c in rows["rows"]:
        ids.append(int(c["m_card_inst_id"]))
        if int(c["m_card_id"])==156502004: ninghai.append(int(c["m_card_inst_id"]))
    ids.sort();ninghai.sort()
    if not check(ids==[901,902,903,904,905] and ninghai==[901,903,904,905],"DISTINCT_INSTANCE_ROWS"): return
    var card: Dictionary=v["state"]["cards"][-1]
    if not check(card["m_card_inst_id"]==905 and card["m_NowHp"]==597 and card["m_NowMaxHp"]==603 and card["m_level"]==1 and card["m_protected"]==false,"FULL_NEW_CARD_FIELDS"): return
    rows["rows"][-1]["m_NowHp"]=1
    if not check(unchanged(v) and account.call("roster_read").get("ok",false),"DETACHED_ROSTER_NO_WRITE"): return
    var witness: Dictionary=v["master"]["catalog_witness"]
    if not check(witness.get("card_aliases",false) and witness.get("bag_aliases",false) and witness["owners"].get(702,{})=={"where":"EQUIPPED","card":901,"slot":0},"PRIVATE_ASSET_OWNERSHIP"): return
    if not check(account.call("signin_row",11,3)["taken"] and not account.call("signin_row",11,3)["can_take"] and not account.call("signin_row",11,4)["can_take"],"SIGNIN_TAKEN_AND_DAILY_FENCE"): return
    if not check(v["state"]["resources"]["items"]["8001"]==14 and v["state"]["resources"]["m_money"]==12365 and v["state"]["resources"]["m_gold"]==31 and v["state"]["bag"].size()==5,"NO_UNRELATED_ASSET_GAIN"): return
    var book: Dictionary=v["master"]["models"]["SCBook"]
    var d: Dictionary=Book.new().call("decode",PACKET["m_card_book"],PACKET["m_fabao_book"],PACKET["m_first_card_id"])
    if not check(d.get("ok",false) and map_exact(book["m_card_book"],d["card_book"]) and map_exact(book["m_fabao_book"],d["fabao_book"]) and not book["m_card_book"].has(35),"BOOK_SNAPSHOT_ONLY"): return
    var dup: Dictionary=submit(TX,WIRE,v)
    if not check(dup.get("ok",false) and dup.get("duplicate",false) and dup.get("event_intents",["BAD"]).is_empty() and unchanged(v),"DUPLICATE_NO_GAIN"): return
    var conflict: Dictionary=WIRE.duplicate(true);conflict["snapshot"]["body"]["m_card_book"][0]=131
    if not check(not submit(TX,conflict,v).get("ok",false) and unchanged(v),"TX_CONFLICT_DENIED"): return
    var replay: Dictionary=WIRE.duplicate(true);var tx2: String="A4S_1123456789abcdef0123456789abcdef"
    replay["tx_id"]=tx2;replay["receipt"]["tx_id"]=tx2
    if not check(not submit(tx2,replay,v).get("ok",false) and unchanged(v),"NEW_TX_DUPLICATE_DENIED"): return
    var e2: Dictionary=ELIG.duplicate(true);e2["tx_id"]="A4E_1123456789abcdef0123456789abcdef"
    if not check(not submit(e2["tx_id"],e2,v,"A4_ELIGIBILITY_SNAPSHOT_V1").get("ok",false) and unchanged(v),"ELIG_RESET_REPLAY_DENIED"): return
    print("A12O11A4_ROSTER_WITNESS "+JSON.stringify({"ids":ids,"ninghai":ninghai,"new_card":card,"signin":account.call("signin_row",11,3)}))
    if not check(account.call("close_account"),"LEASE_RELEASE"): return
    active=false
    if not check(view().is_empty() and not account.call("roster_read").get("ok",true),"CLOSED_FENCE"): return
    print("A12O11A4_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
