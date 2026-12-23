extends SceneTree
const Store=preload("res://scripts/original_brain/original_signin_card_reward_store_stage91a4.gd")
const WIRE={"day":3,"month":11,"receipt":{"body":{"m_gain_gold":{"m_gold":0},"m_gain_item_batch":{"m_gain_items":[{"m_item_id":156502004,"m_item_inst_id":905,"m_level":1,"m_type":0}]},"m_gain_money":{"m_money":0}},"dest":122,"packet":{"m_step":2},"request":1350,"response":9002018,"tx_id":"A4S_0123456789abcdef0123456789abcdef"},"snapshot":{"body":{"m_GetGoldMask":5,"m_MyExplitionInfo":{"m_info":[]},"m_MyId":123,"m_activity":0,"m_activity_set":{"m_activities":[{"m_activity_data":"50;90;0&100&2&3&6071,1,2#7011,1,5|","m_activity_id":4},{"m_activity_data":"1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,7,5,6","m_activity_id":1}]},"m_batch_fight_times":0,"m_buy_card_slot_times":0,"m_buy_fabao_slot_times":0,"m_camp":0,"m_camp_war_pve_points":0,"m_camp_war_pve_restore_seconds_left":0,"m_camp_war_pvp_points":0,"m_camp_war_pvp_restore_seconds_left":0,"m_card_book":[135,255],"m_card_id_creation":0,"m_card_set":{"m_cards":[{"m_NowDamagedState":3,"m_NowHp":300,"m_NowMaxHp":456,"m_bt_level":0,"m_card_id":156502004,"m_card_inst_id":901,"m_exp":0,"m_level":30,"m_protected":false,"m_slots":[{"m_fabao":{"m_enchant_exp":0,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200,"m_fabao_id":231111001,"m_fabao_inst_id":702,"m_level":6},"m_slot_idx":0}]},{"m_NowDamagedState":2,"m_NowHp":2800,"m_NowMaxHp":4000,"m_bt_level":0,"m_card_id":151102002,"m_card_inst_id":902,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},{"m_NowDamagedState":2,"m_NowHp":450,"m_NowMaxHp":620,"m_bt_level":0,"m_card_id":156502004,"m_card_inst_id":903,"m_exp":7,"m_level":1,"m_protected":true,"m_slots":[]},{"m_NowDamagedState":0,"m_NowHp":597,"m_NowMaxHp":601,"m_bt_level":0,"m_card_id":156502004,"m_card_inst_id":904,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},{"m_NowDamagedState":0,"m_NowHp":597,"m_NowMaxHp":603,"m_bt_level":0,"m_card_id":156502004,"m_card_inst_id":905,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}]},"m_cardbook_damagestatus":[3,0,1],"m_charge_ranking_list_seconds_left":0,"m_christmas_begin_time":"a","m_christmas_end_time":"b","m_christmas_mask":[1,2],"m_client_guide_data":"","m_client_guide_step":7,"m_continue_charge_begin_time":"c","m_continue_charge_end_time":"d","m_continue_login_days":0,"m_continuecharge_info":{"m_chargeinfo":[{"m_charged_num":10,"misCanGet":[true,false]}],"m_continuecharge_num":2,"m_cur_day":1},"m_continuecharge_num":0,"m_copy_map_reset_cost":0,"m_copy_map_reset_times":0,"m_copy_map_rewards_taken_flags":[129,1],"m_copy_map_stars":[228,27],"m_country_fight_map_stars":{"m_country_map_stars":[{"m_country_one_map_stars":[1,2,3],"m_scene_id":999}]},"m_country_fight_times":4,"m_disable_say":false,"m_dynamic_shop_queried":false,"m_dynamic_shop_refresh_times":0,"m_energy":0,"m_energy_buy_times":0,"m_energy_recv_times":0,"m_energy_restore_seconds_left":0,"m_energy_sent_times":0,"m_energy_taken":false,"m_exp":0,"m_explition_rob_times":3,"m_exploit":0,"m_fabao_book":[67,161],"m_fabao_set":{"m_fabaos":[{"m_enchant_exp":30,"m_enchant_level":1,"m_enchant_prop_id1":151,"m_enchant_prop_id2":200,"m_enchant_prop_id3":0,"m_fabao_id":221111001,"m_fabao_inst_id":701,"m_level":6},{"m_enchant_exp":0,"m_enchant_level":0,"m_enchant_prop_id1":0,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0,"m_fabao_id":237300001,"m_fabao_inst_id":703,"m_level":1},{"m_enchant_exp":0,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0,"m_fabao_id":237300001,"m_fabao_inst_id":704,"m_level":1},{"m_enchant_exp":0,"m_enchant_level":0,"m_enchant_prop_id1":151,"m_enchant_prop_id2":31,"m_enchant_prop_id3":51,"m_fabao_id":221111001,"m_fabao_inst_id":705,"m_level":1},{"m_enchant_exp":0,"m_enchant_level":0,"m_enchant_prop_id1":151,"m_enchant_prop_id2":31,"m_enchant_prop_id3":51,"m_fabao_id":221111001,"m_fabao_inst_id":706,"m_level":1}]},"m_fight_counter_set":{"m_fight_counters":[{"m_fight_idx":0,"m_fight_times":5,"m_reset_times":1,"m_scene_id":10001}]},"m_first_card_id":145101001,"m_first_fabao_id":221111001,"m_first_time_charge":false,"m_first_time_level2_roll_card":false,"m_first_time_level3_roll_card":false,"m_form_set":{"m_forms":[{"m_form_idx":0,"m_slots":[{"m_card_inst_id":901,"m_pos":0},{"m_card_inst_id":902,"m_pos":1}]}]},"m_free_dynamic_shop_refresh_times":0,"m_get_vip_card":false,"m_gold":31,"m_has_daily_or_weekly_rewards":false,"m_hatch_info":{"m_begin_time":123,"m_quantity":2,"m_target_item_id":7011},"m_icon":145101001,"m_icon_list":[145101001],"m_is_get_today_gold":true,"m_jing_ji_times":0,"m_ju_bao_pen_seconds_left":0,"m_ju_bao_pen_step":0,"m_level":12,"m_level2_copy_map_rewards_taken_flags":[2],"m_level2_copy_map_stars":[255],"m_level2_ongoing_copy_map_id":0,"m_level2_ongoing_fight_idx":0,"m_level2_roll_card_cd":0,"m_level3_roll_burst_left":0,"m_level3_roll_card_cd":0,"m_mail_box":{"m_mails":[{"m_content":"舰娘,hello,world","m_item_list":"opaque_test_attachment","m_msg_id":"test-mail","m_quantity":0,"m_read_time":"","m_send_time":"","m_sender_icon":0,"m_sender_id":3,"m_taken":false}]},"m_maintain_data":{"m_cards":[]},"m_money":12365,"m_money_buy_cost":0,"m_money_buy_times":0,"m_month_card_times_left":0,"m_month_card_used":false,"m_name":"O10C_TEST","m_next_explition_card_type":"12345,0|23451,1|34512,0|45123,1","m_num_card_slots":8,"m_num_fabao_slots":8,"m_offline_item_set":{"m_items":[{"m_item_id":8001,"m_quantity":99}]},"m_ongoing_copy_map_id":0,"m_ongoing_fight_idx":0,"m_order_num":"","m_other_item_set":{"m_items":[{"m_item_id":8001,"m_quantity":14},{"m_item_id":655101001,"m_quantity":3}]},"m_prestige":0,"m_priesthood":0,"m_priesthood_rewards_received":false,"m_recipe_set":{"m_recipe_ids":[10001,10002,1221111001]},"m_reputation":0,"m_reset_search_times":0,"m_rob_times":2,"m_rob_times_restore_left":17,"m_rp":0,"m_search_times":8,"m_search_times_restore_left":0,"m_server_guide_step":0,"m_sign_in_step":3,"m_signed_in":true,"m_speed":0,"m_task_set":{"m_tasks":[{"m_ongoing_step":2,"m_task_id":14},{"m_ongoing_step":3,"m_task_id":5}]},"m_timed_shop_seconds_left":0,"m_total_gold_charged":1200,"m_trade_infos":{"m_trade_info":[]},"m_vip_gift_taken_set":{"m_gift_ids":[]},"m_waitmaintain_data":{"m_cards":[]},"m_yuanzhengbi":30},"dest":122,"request_code":1050,"response_code":9002001},"tx_id":"A4S_0123456789abcdef0123456789abcdef"}
var checks: int=0
var main: Node
var finished: bool=false
func finish(code: int) -> void:
    if finished: return
    finished=true
    if is_instance_valid(main):
        main.call("_close_native_page")
        if main.get("_a5_ui_account")!=null: main.call("detach_a5_test_ui")
        main.queue_free()
    quit(code)
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A12O11A5_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A5_CHECK_PASS "+tag);return true
func _initialize() -> void:
    create_timer(120.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("A12O11A5_CHECK_FAIL WATCHDOG");finish(3))
    call_deferred("_run")
func page() -> Control: return main.get("native_page_layer") as Control
func button(n: Node,id: String) -> BaseButton:
    if not is_instance_valid(n): return null
    return n.find_child(id,true,false) as BaseButton
func tap(n: Node,id: String) -> bool:
    var b: BaseButton=button(n,id)
    if not is_instance_valid(b) or b.disabled: return false
    b.pressed.emit();return true
func marked(n: Node,day: int,key: String) -> bool:
    var cell: Node=n.find_child("SignInDay%02d"%day,true,false)
    if not is_instance_valid(cell): return false
    var m: CanvasItem=cell.find_child(key,true,false) as CanvasItem
    return is_instance_valid(m) and m.visible
func runtime() -> Node: return page().get_node_or_null("R010A6_SignInRuntime") if is_instance_valid(page()) else null
func state() -> Dictionary:
    var a: RefCounted=main.get("_a5_ui_account") as RefCounted
    return a.call("ui_state") if a!=null else {}
func owner() -> RefCounted: return main.get("_a5_ui_account") as RefCounted
func ids(p: Control) -> Array:
    var result: Array=[]
    for row in p.get("_rows"): result.append(int(row["instance_id"]))
    result.sort();return result
func screenshot(stem: String) -> bool:
    var dest: String=OS.get_environment("JN_O11A5_CAPTURE")
    if dest.is_empty(): return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(dest.path_join(stem+".png"))==OK
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A5_MODE")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    if not check(WIRE["receipt"]["packet"]["m_step"]==2 and WIRE["month"]==11 and WIRE["day"]==3,"FIXTURE"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    var pair: Dictionary=WIRE.duplicate(true) if mode=="COMMIT" else {}
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    if not check(main.get("_a5_ui_account")==null,"DEFAULT_UNBOUND"): return
    OS.unset_environment("JN_O11A5_EXPLICIT_TEST")
    if not check(not main.call("bind_a5_test_ui",path,pair),"EXPLICIT_GATE"): return
    OS.set_environment("JN_O11A5_EXPLICIT_TEST","1")
    if not check(not main.call("bind_a5_test_ui",path+"_wrong",pair),"PATH_GATE"): return
    if not check(main.call("bind_a5_test_ui",path,pair),"BIND_OWNER"): return
    var first: Dictionary=state()
    if not check(first.get("generation",0)==(11 if mode=="COMMIT" else 12) and first.get("capacity",0)==8,"INITIAL_GENERATION"): return
    if not check(not owner().call("submit_test",str(WIRE["tx_id"]),[{"kind":"A4_SIGNIN_LOGIN_PAIR_V1","wire":WIRE}],int(first["generation"]),str(first["token"])).get("ok",false) and state()==first,"DIRECT_WRITE_BLOCKED"): return
    if not check(tap(main,"idJianJi"),"FORMAL_ROSTER_ENTRY"): return
    await process_frame
    var p: Control=page()
    if not check(is_instance_valid(p) and p.name=="NativePage_CardTabs_A10X" and p.call("report").get("scope")=="A5_ISOLATED_UI_TEST" and p.call("report").get("token")==first["token"],"ROSTER_OWNER"): return
    if not check(ids(p)==([901,902,903,904] if mode=="COMMIT" else [901,902,903,904,905]) and p.find_child("idTotalNum",true,false).text==("4/8" if mode=="COMMIT" else "5/8"),"INITIAL_ROSTER"): return
    p.call("bind_snapshot",{"ok":true,"exists":true,"state":{}})
    if not check(p.call("report").get("token")==first["token"] and ids(p).size()==(4 if mode=="COMMIT" else 5),"LEGACY_RECEIPT_REJECTED"): return
    if not check(not main.call("detach_a5_test_ui"),"ACTIVE_PAGE_DETACH_DENIED"): return
    if not check(tap(p,"idClose"),"ROSTER_CLOSE"): return
    await process_frame
    if not check(page()==null and tap(main,"idChenkIn2"),"FORMAL_SIGNIN_ENTRY"): return
    await process_frame
    var rt: Node=runtime()
    if not check(is_instance_valid(rt) and rt.call("a5_report").get("scope")=="A5_ISOLATED_UI_TEST" and not rt.call("a5_report").get("legacy_receipt_loaded",true),"SIGNIN_OWNER"): return
    if not check(page().find_child("labTitle_SignIn",true,false).text=="11月签到奖励" and is_instance_valid(page().find_child("SignInDay30",true,false)) and not is_instance_valid(page().find_child("SignInDay31",true,false)),"NOVEMBER_PAGE"): return
    if not check(marked(page(),1,"idTaken") and marked(page(),2,"idTaken") and marked(page(),3,"idTaken")== (mode=="REOPEN") and marked(page(),3,"idCanTake")== (mode=="COMMIT") and not marked(page(),4,"idCanTake"),"INITIAL_SIGNIN_MARKERS"): return
    if mode=="COMMIT":
        if not check(await screenshot("SignIn_V11_Eligible"),"ELIGIBLE_CAPTURE"): return
        if not check(tap(page(),"SignInDay03"),"SOURCE_DAY3_CLICK"): return
        await process_frame
        var r: Dictionary=rt.call("a5_report")
        if not check(r["last"].get("ok",false) and r["last"].get("published",false) and r["last"].get("event_intents",[])==["Event_SignIn_Changed","Event_SignIn_Changed"] and is_instance_valid(page().find_child("A6D_Native_RP",true,false)),"CLICK_ATOMIC_COMMIT"): return
        if not check(state().get("generation",0)==12 and state().get("step",0)==3 and state().get("signed_in",false),"V12_OWNER_HEAD"): return
        if not check(await screenshot("SignIn_V12_Reward"),"REWARD_CAPTURE"): return
    if not check(marked(page(),3,"idTaken") and not marked(page(),3,"idCanTake") and not marked(page(),4,"idCanTake"),"TAKEN_MARKERS"): return
    var after: Dictionary=state()
    if not check(not owner().call("click_signin",3).get("ok",false) and state()==after,"DUPLICATE_CLICK_FENCE"): return
    if not check(tap(page(),"idWinClose_SignIn"),"SIGNIN_CLOSE"): return
    await process_frame
    if not check(page()==null and tap(main,"idJianJi"),"ROSTER_REENTRY"): return
    await process_frame
    p=page()
    if not check(is_instance_valid(p) and ids(p)==[901,902,903,904,905] and p.call("report").get("token")==after["token"] and p.find_child("idTotalNum",true,false).text=="5/8","FIVE_DISTINCT_INSTANCES"): return
    var new_cell: Control=p.find_child("CardInstance_905",true,false) as Control
    if not check(is_instance_valid(new_cell) and new_cell.find_child("idName",true,false).text=="宁海号" and new_cell.find_child("idLevel",true,false).text=="1","NEW_CARD_RENDERED"): return
    var card: Dictionary={}
    for row in p.get("_rows"):
        if row["instance_id"]==905: card=row
    if not check(card.get("m_NowHp",0)==597 and card.get("m_NowMaxHp",0)==603 and card.get("attributes",{}).get("ok",false) and card["attributes"]["hp"]==597,"PACKET_VS_SOURCE_HP"): return
    if not check(new_cell.find_child("idHp",true,false).text=="597/597" and new_cell.find_child("idAtt",true,false).text=="301" and new_cell.find_child("idDef",true,false).text=="150","SOURCE_STATS_RENDERED"): return
    if not check(button(new_cell,"idLianGong").disabled and button(new_cell,"idChuanDai").disabled and tap(new_cell,"idSprite") and p.get("_last_route").get("instance_id")==905 and not p.get("_last_route").get("ok",true),"DETAIL_GAMEPLAY_FENCE"): return
    print("A12O11A5_UI_WITNESS "+JSON.stringify({"ids":ids(p),"report":p.call("report"),"new_row":card,"state":after}))
    if not check(await screenshot("Roster_V12_Five_Instances"),"ROSTER_CAPTURE"): return
    if not check(tap(p,"idClose"),"FINAL_ROSTER_CLOSE"): return
    await process_frame
    if not check(main.call("detach_a5_test_ui") and main.get("_a5_ui_account")==null,"LEASE_RELEASE"): return
    if not check(tap(main,"idJianJi"),"LEGACY_REENTRY"): return
    await process_frame
    if not check(page().call("report").get("scope")=="LOCAL_RECEIPT_ONLY","DEFAULT_OWNER_RESTORED"): return
    if not check(tap(page(),"idClose"),"LEGACY_CLOSE"): return
    await process_frame
    main.queue_free();await process_frame;main=null
    print("A12O11A5_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
