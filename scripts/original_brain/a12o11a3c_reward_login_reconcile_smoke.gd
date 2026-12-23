extends SceneTree
const Account=preload("res://scripts/original_brain/original_reward_login_reconcile_handoff_stage91a3c.gd")
const Store=preload("res://scripts/original_brain/original_reward_login_reconcile_store_stage91a3c.gd")
const Book=preload("res://scripts/original_brain/original_card_book_roundtrip_stage91a3a.gd")
const TX="A3C_0123456789abcdef0123456789abcdef"
const WIRE={"tx_id":"A3C_0123456789abcdef0123456789abcdef","receipt":{"tx_id":"A3C_0123456789abcdef0123456789abcdef","request":1383,"dest":122,"packet":{"m_guide_id":2},"response":9002013,"body":{"m_gain_items":[{"m_type":0,"m_item_id":156502004,"m_item_inst_id":904,"m_level":1},{"m_type":1,"m_item_id":221111001,"m_item_inst_id":706,"m_level":1},{"m_type":2,"m_item_id":8001,"m_item_inst_id":2,"m_level":1}]}},"snapshot":{"request_code":1050,"response_code":9002001,"dest":122,"body":{"m_GetGoldMask":5,"m_MyExplitionInfo":{"m_info":[]},"m_MyId":123,"m_activity":0,"m_activity_set":{"m_activities":[{"m_activity_data":"50;90;0&100&2&3&6071,1,2#7011,1,5|","m_activity_id":4},{"m_activity_data":"1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,7,5,6","m_activity_id":1}]},"m_batch_fight_times":0,"m_buy_card_slot_times":0,"m_buy_fabao_slot_times":0,"m_camp":0,"m_camp_war_pve_points":0,"m_camp_war_pve_restore_seconds_left":0,"m_camp_war_pvp_points":0,"m_camp_war_pvp_restore_seconds_left":0,"m_card_book":[131,255],"m_card_id_creation":0,"m_card_set":{"m_cards":[{"m_NowDamagedState":3,"m_NowHp":300,"m_NowMaxHp":456,"m_bt_level":0,"m_card_id":156502004,"m_card_inst_id":901,"m_exp":0,"m_level":30,"m_protected":false,"m_slots":[{"m_fabao":{"m_enchant_exp":0,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200,"m_fabao_id":231111001,"m_fabao_inst_id":702,"m_level":6},"m_slot_idx":0}]},{"m_NowDamagedState":2,"m_NowHp":2800,"m_NowMaxHp":4000,"m_bt_level":0,"m_card_id":151102002,"m_card_inst_id":902,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},{"m_NowDamagedState":2,"m_NowHp":450,"m_NowMaxHp":620,"m_bt_level":0,"m_card_id":156502004,"m_card_inst_id":903,"m_exp":7,"m_level":1,"m_protected":true,"m_slots":[]},{"m_card_inst_id":904,"m_card_id":156502004,"m_level":1,"m_bt_level":0,"m_exp":0,"m_protected":false,"m_NowHp":597,"m_NowDamagedState":0,"m_NowMaxHp":601,"m_slots":[]}]},"m_cardbook_damagestatus":[3,0,1],"m_charge_ranking_list_seconds_left":0,"m_christmas_begin_time":"a","m_christmas_end_time":"b","m_christmas_mask":[1,2],"m_client_guide_data":"","m_client_guide_step":7,"m_continue_charge_begin_time":"c","m_continue_charge_end_time":"d","m_continue_login_days":0,"m_continuecharge_info":{"m_chargeinfo":[{"m_charged_num":10,"misCanGet":[true,false]}],"m_continuecharge_num":2,"m_cur_day":1},"m_continuecharge_num":0,"m_copy_map_reset_cost":0,"m_copy_map_reset_times":0,"m_copy_map_rewards_taken_flags":[129,1],"m_copy_map_stars":[228,27],"m_country_fight_map_stars":{"m_country_map_stars":[{"m_country_one_map_stars":[1,2,3],"m_scene_id":999}]},"m_country_fight_times":4,"m_disable_say":false,"m_dynamic_shop_queried":false,"m_dynamic_shop_refresh_times":0,"m_energy":0,"m_energy_buy_times":0,"m_energy_recv_times":0,"m_energy_restore_seconds_left":0,"m_energy_sent_times":0,"m_energy_taken":false,"m_exp":0,"m_explition_rob_times":3,"m_exploit":0,"m_fabao_book":[67,161],"m_fabao_set":{"m_fabaos":[{"m_enchant_exp":30,"m_enchant_level":1,"m_enchant_prop_id1":151,"m_enchant_prop_id2":200,"m_enchant_prop_id3":0,"m_fabao_id":221111001,"m_fabao_inst_id":701,"m_level":6},{"m_enchant_exp":0,"m_enchant_level":0,"m_enchant_prop_id1":0,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0,"m_fabao_id":237300001,"m_fabao_inst_id":703,"m_level":1},{"m_enchant_exp":0,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0,"m_fabao_id":237300001,"m_fabao_inst_id":704,"m_level":1},{"m_enchant_exp":0,"m_enchant_level":0,"m_enchant_prop_id1":151,"m_enchant_prop_id2":31,"m_enchant_prop_id3":51,"m_fabao_id":221111001,"m_fabao_inst_id":705,"m_level":1},{"m_fabao_inst_id":706,"m_fabao_id":221111001,"m_level":1,"m_enchant_exp":0,"m_enchant_level":0,"m_enchant_prop_id1":151,"m_enchant_prop_id2":31,"m_enchant_prop_id3":51}]},"m_fight_counter_set":{"m_fight_counters":[{"m_fight_idx":0,"m_fight_times":5,"m_reset_times":1,"m_scene_id":10001}]},"m_first_card_id":145101001,"m_first_fabao_id":221111001,"m_first_time_charge":false,"m_first_time_level2_roll_card":false,"m_first_time_level3_roll_card":false,"m_form_set":{"m_forms":[{"m_form_idx":0,"m_slots":[{"m_card_inst_id":901,"m_pos":0},{"m_card_inst_id":902,"m_pos":1}]}]},"m_free_dynamic_shop_refresh_times":0,"m_get_vip_card":false,"m_gold":31,"m_has_daily_or_weekly_rewards":false,"m_hatch_info":{"m_begin_time":123,"m_quantity":2,"m_target_item_id":7011},"m_icon":145101001,"m_icon_list":[145101001],"m_is_get_today_gold":true,"m_jing_ji_times":0,"m_ju_bao_pen_seconds_left":0,"m_ju_bao_pen_step":0,"m_level":12,"m_level2_copy_map_rewards_taken_flags":[2],"m_level2_copy_map_stars":[255],"m_level2_ongoing_copy_map_id":0,"m_level2_ongoing_fight_idx":0,"m_level2_roll_card_cd":0,"m_level3_roll_burst_left":0,"m_level3_roll_card_cd":0,"m_mail_box":{"m_mails":[{"m_content":"舰娘,hello,world","m_item_list":"opaque_test_attachment","m_msg_id":"test-mail","m_quantity":0,"m_read_time":"","m_send_time":"","m_sender_icon":0,"m_sender_id":3,"m_taken":false}]},"m_maintain_data":{"m_cards":[]},"m_money":12365,"m_money_buy_cost":0,"m_money_buy_times":0,"m_month_card_times_left":0,"m_month_card_used":false,"m_name":"O10C_TEST","m_next_explition_card_type":"12345,0|23451,1|34512,0|45123,1","m_num_card_slots":8,"m_num_fabao_slots":8,"m_offline_item_set":{"m_items":[{"m_item_id":8001,"m_quantity":99}]},"m_ongoing_copy_map_id":0,"m_ongoing_fight_idx":0,"m_order_num":"","m_other_item_set":{"m_items":[{"m_item_id":8001,"m_quantity":14},{"m_item_id":655101001,"m_quantity":3}]},"m_prestige":0,"m_priesthood":0,"m_priesthood_rewards_received":false,"m_recipe_set":{"m_recipe_ids":[10001,10002,1221111001]},"m_reputation":0,"m_reset_search_times":0,"m_rob_times":2,"m_rob_times_restore_left":17,"m_rp":0,"m_search_times":8,"m_search_times_restore_left":0,"m_server_guide_step":0,"m_sign_in_step":1,"m_signed_in":true,"m_speed":0,"m_task_set":{"m_tasks":[{"m_ongoing_step":2,"m_task_id":14},{"m_ongoing_step":3,"m_task_id":5}]},"m_timed_shop_seconds_left":0,"m_total_gold_charged":1200,"m_trade_infos":{"m_trade_info":[]},"m_vip_gift_taken_set":{"m_gift_ids":[]},"m_waitmaintain_data":{"m_cards":[]},"m_yuanzhengbi":30}}}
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
        push_error("A12O11A3C_CHECK_FAIL "+label);finish(2);return false
    checks+=1;print("A12O11A3C_CHECK_PASS "+label);return true
func _initialize() -> void:
    create_timer(90.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("A12O11A3C_CHECK_FAIL WATCHDOG");finish(3))
    call_deferred("_run")
func view() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return bool(Store.new().call("_same",a,b))
func submit(tx: String,w: Dictionary,v: Dictionary) -> Dictionary:
    return account.call("submit_test",tx,[{"kind":"A3C_REWARD_LOGIN_PAIR_V1","wire":w}],int(v["generation"]),str(v["token"]))
func unchanged(v: Dictionary) -> bool:
    var now: Dictionary=view()
    return not now.is_empty() and now["token"]==v["token"] and same(now["state"],v["state"])
func map_exact(actual: Dictionary,expected: Dictionary) -> bool:
    if actual.size()!=expected.size(): return false
    for key in expected:
        if not actual.has(int(key)) or actual[int(key)]!=expected[key]: return false
    return true
func book_exact(v: Dictionary) -> bool:
    var m: Dictionary=v["master"]["models"]["SCBook"]
    var d: Dictionary=Book.new().call("decode",PACKET["m_card_book"],PACKET["m_fabao_book"],PACKET["m_first_card_id"])
    return d.get("ok",false) and map_exact(m["m_card_book"],d["card_book"]) and map_exact(m["m_fabao_book"],d["fabao_book"]) and same(m["m_cardbook_damagestatus"],PACKET["m_cardbook_damagestatus"]) and m["m_first_card_id"]==PACKET["m_first_card_id"] and m["m_first_fabao_id"]==PACKET["m_first_fabao_id"] and not m["m_card_book"].has(35) and m["m_card_book"][145101001]==1 and m["m_card_book"][145101002]==1
func packet_exact(v: Dictionary) -> bool:
    return v.get("generation",0)==10 and not v.get("real_player_bound",true) and v.get("master_blocked",0)==14 and same(Store.new().call("packet_from_state",v["state"]),PACKET) and same(v["master"]["raw"],PACKET)
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A3C_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    OS.unset_environment("JN_O11A3C_EXPLICIT_TEST")
    if not check(not account.call("open_test_account",path,123),"EXPLICIT_FENCE"): return
    OS.set_environment("JN_O11A3C_EXPLICIT_TEST","1")
    if not check(not account.call("open_test_account",path,124),"WRONG_ACCOUNT_OPEN"): return
    if not check(account.call("open_test_account",path,123),"ACCOUNT_OPEN"): return
    active=true
    var contender: RefCounted=Account.new()
    if not check(not contender.call("open_test_account",path,123),"SINGLE_WRITER"): return
    var v: Dictionary=view()
    if mode=="COMMIT":
        if not check(v.get("generation",0)==9 and v["state"]["cards"].size()==3 and v["state"]["bag"].size()==4,"V9_BASELINE"): return
        var p: Dictionary=account.call("preview_reward",WIRE["receipt"])
        if not check(p.get("ok",false) and not p.get("commit_allowed",true) and p.get("awaiting_full_snapshot",false) and unchanged(v),"SPARSE_PREVIEW_NO_WRITE"): return
        if not check(not account.call("submit_test",TX,[{"kind":"GUIDE_SIGNIN_RESPONSE_V1","wire":WIRE["receipt"]}],9,v["token"]).get("ok",false) and unchanged(v),"RECEIPT_ONLY_DENIED"): return
        var bad: Dictionary=WIRE.duplicate(true);bad.erase("snapshot")
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"MISSING_SNAPSHOT_DENIED"): return
        bad=WIRE.duplicate(true);bad["receipt"]["tx_id"]="A3C_1123456789abcdef0123456789abcdef"
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"RECEIPT_TX_MISMATCH"): return
        bad=WIRE.duplicate(true);bad["receipt"]["response"]=2
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"FAILED_REWARD_DENIED"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_card_set"]["m_cards"][-1]["m_card_inst_id"]=905
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"CARD_INSTANCE_MISMATCH"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_card_set"]["m_cards"][-1]["m_card_id"]=151102002
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"CARD_CONFIG_MISMATCH"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_card_set"]["m_cards"][-1]["m_level"]=2
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"CARD_LEVEL_MISMATCH"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_fabao_set"]["m_fabaos"][-1]["m_fabao_inst_id"]=707
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"GEAR_INSTANCE_MISMATCH"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_fabao_set"]["m_fabaos"][-1]["m_fabao_inst_id"]=702
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"EQUIPPED_GEAR_COLLISION"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_card_set"]["m_cards"][-1].erase("m_NowMaxHp")
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"SPARSE_CARD_NOT_PERSISTED"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_other_item_set"]["m_items"][0]["m_quantity"]=16
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"DOUBLE_STACK_DENIED"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_card_set"]["m_cards"][0]["m_NowHp"]=301
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"OLD_CARD_MUTATION_DENIED"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_card_book"][0]=256
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"INVALID_BOOK_DENIED"): return
        bad=WIRE.duplicate(true);bad["snapshot"]["body"]["m_MyId"]=124
        if not check(not submit(TX,bad,v).get("ok",false) and unchanged(v),"WRONG_ACCOUNT_DENIED"): return
        var stale: Dictionary=v.duplicate(true);stale["generation"]=8
        if not check(not submit(TX,WIRE,stale).get("ok",false) and unchanged(v),"STALE_HEAD_DENIED"): return
        var result: Dictionary=submit(TX,WIRE,v)
        if not check(result.get("ok",false) and result.get("published",false) and result.get("event_intents",["UNEXPECTED"]).is_empty(),"PAIR_ATOMIC_COMMIT"): return
        v=view()
    if not check(packet_exact(v),"FULL_PACKET_ROUNDTRIP"): return
    var cards: Array=v["state"]["cards"]
    var new_card: Dictionary=cards[-1]
    if not check(cards.size()==4 and new_card["m_card_inst_id"]==904 and cards[0]["m_card_id"]==new_card["m_card_id"] and new_card["m_NowHp"]==597 and new_card["m_NowMaxHp"]==601 and new_card["m_protected"]==false and new_card["m_exp"]==0,"NEW_CARD_FIELDS_NOT_INFERRED"): return
    if not check(v["state"]["bag"].size()==5 and same(v["state"]["bag"][-1],PACKET["m_fabao_set"]["m_fabaos"][-1]),"ORDINARY_GEAR_PACKET_EXACT"): return
    var witness: Dictionary=v["master"]["catalog_witness"]
    var owners: Dictionary=witness["owners"]
    if not check(witness.get("card_aliases",false) and witness.get("bag_aliases",false) and owners.get(706,{})=={"where":"BAG"} and owners.get(702,{})=={"where":"EQUIPPED","card":901,"slot":0},"PRIVATE_INSTANCE_INDEX_AND_OWNERSHIP"): return
    if not check(book_exact(v),"PRIVATE_BOOK_EXPANSION_EXACT"): return
    var events: Array=v["master"]["startup"]["events"]
    print("A12O11A3C_BOOK_WITNESS "+JSON.stringify({"book":v["master"]["models"]["SCBook"],"card":new_card,"gear":v["state"]["bag"][-1]}))
    if not check(events.count("Event_FabaoBook_Changed")==1 and events.count("Event_CardBook_Changed")==1 and events.find("Event_FabaoBook_Changed")<events.find("Event_CardBook_Changed"),"PRIVATE_BOOK_LOAD_EVENT_ORDER"): return
    var dup: Dictionary=submit(TX,WIRE,v)
    if not check(dup.get("ok",false) and dup.get("duplicate",false) and dup.get("event_intents",["UNEXPECTED"]).is_empty() and unchanged(v),"DUPLICATE_NO_REWARD_OR_WRITE"): return
    var conflict: Dictionary=WIRE.duplicate(true);conflict["snapshot"]["body"]["m_card_book"][0]=129
    if not check(not submit(TX,conflict,v).get("ok",false) and unchanged(v),"TX_CONFLICT_DENIED"): return
    var replay: Dictionary=WIRE.duplicate(true)
    var tx2: String="A3C_1123456789abcdef0123456789abcdef"
    replay["tx_id"]=tx2;replay["receipt"]["tx_id"]=tx2
    if not check(not submit(tx2,replay,v).get("ok",false) and unchanged(v),"NEW_TX_SAME_REWARD_DENIED"): return
    if not check(v["state"]["resources"]["items"]["8001"]==14 and v["state"]["resources"]["m_money"]==12365 and v["state"]["resources"]["m_gold"]==31,"STACK_ONCE_AND_CURRENCY_UNCHANGED"): return
    if not check(account.call("close_account"),"LEASE_RELEASE"): return
    active=false
    if not check(view().is_empty(),"CLOSED_FENCE"): return
    print("A12O11A3C_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
