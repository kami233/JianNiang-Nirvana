extends SceneTree
# R10C-1 on-device verification harness. Test-only: no production code is modified.
# Binds the A11B account onto the R4 GM cloned ledger, opens the real sign-in page
# through the native idChenkIn2 button, taps day 3, and reports the fenced outcome.
const WIRE={"day":3,"month":11,"receipt":{"body":{"m_gain_gold":{"m_gold":0},"m_gain_item_batch":{"m_gain_items":[{"m_item_id":156502004,"m_item_inst_id":905,"m_level":1,"m_type":0}]},"m_gain_money":{"m_money":0}},"dest":122,"packet":{"m_step":2},"request":1350,"response":9002018,"tx_id":"A4S_0123456789abcdef0123456789abcdef"},"snapshot":{"body":{"m_GetGoldMask":5,"m_MyExplitionInfo":{"m_info":[]},"m_MyId":123,"m_activity":0,"m_activity_set":{"m_activities":[{"m_activity_data":"50;90;0&100&2&3&6071,1,2#7011,1,5|","m_activity_id":4},{"m_activity_data":"1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,7,5,6","m_activity_id":1}]},"m_batch_fight_times":0,"m_buy_card_slot_times":0,"m_buy_fabao_slot_times":0,"m_camp":0,"m_camp_war_pve_points":0,"m_camp_war_pve_restore_seconds_left":0,"m_camp_war_pvp_points":0,"m_camp_war_pvp_restore_seconds_left":0,"m_card_book":[135,255],"m_card_id_creation":0,"m_card_set":{"m_cards":[{"m_NowDamagedState":3,"m_NowHp":300,"m_NowMaxHp":456,"m_bt_level":0,"m_card_id":156502004,"m_card_inst_id":901,"m_exp":0,"m_level":30,"m_protected":false,"m_slots":[{"m_fabao":{"m_enchant_exp":0,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200,"m_fabao_id":231111001,"m_fabao_inst_id":702,"m_level":6},"m_slot_idx":0}]},{"m_NowDamagedState":2,"m_NowHp":2800,"m_NowMaxHp":4000,"m_bt_level":0,"m_card_id":151102002,"m_card_inst_id":902,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},{"m_NowDamagedState":2,"m_NowHp":450,"m_NowMaxHp":620,"m_bt_level":0,"m_card_id":156502004,"m_card_inst_id":903,"m_exp":7,"m_level":1,"m_protected":true,"m_slots":[]},{"m_NowDamagedState":0,"m_NowHp":597,"m_NowMaxHp":601,"m_bt_level":0,"m_card_id":156502004,"m_card_inst_id":904,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},{"m_NowDamagedState":0,"m_NowHp":597,"m_NowMaxHp":603,"m_bt_level":0,"m_card_id":156502004,"m_card_inst_id":905,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]}]},"m_cardbook_damagestatus":[3,0,1],"m_cardbook_extra":[],"m_chat_history":[],"m_chapter":0,"m_daily_card_times":0,"m_daily_fabao_times":0,"m_daily_task":{},"m_diamond":0,"m_exp":0,"m_fabao_book":[],"m_fabao_id_creation":0,"m_fabao_set":{"m_fabaos":[{"m_enchant_exp":0,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200,"m_fabao_id":702,"m_fabao_inst_id":702,"m_level":1,"m_slots":[],"m_type":0},{"m_enchant_exp":0,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200,"m_fabao_id":701,"m_fabao_inst_id":701,"m_level":1,"m_slots":[],"m_type":0},{"m_enchant_exp":0,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200,"m_fabao_id":703,"m_fabao_inst_id":703,"m_level":1,"m_slots":[],"m_type":0},{"m_enchant_exp":0,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200,"m_fabao_id":704,"m_fabao_inst_id":704,"m_level":1,"m_slots":[],"m_type":0},{"m_enchant_exp":0,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200,"m_fabao_id":705,"m_fabao_inst_id":705,"m_level":1,"m_slots":[],"m_type":0}]},"m_first_card_id":0,"m_first_fabao_id":0,"m_gold":0,"m_guild_id":0,"m_head_frame":0,"m_icon":0,"m_last_login_time":0,"m_level":1,"m_login_day":0,"m_mail":{},"m_money":0,"m_my_info":{"m_MyId":123,"m_name":"TEST_ONLY","m_head_frame":0,"m_icon":0,"m_level":1,"m_exp":0,"m_vip_level":0,"m_gold":0,"m_money":0,"m_diamond":0,"m_camp":0,"m_chapter":0},"m_nickname":"","m_offline_exp":0,"m_player_info":{"m_MyId":123,"m_name":"TEST_ONLY"},"m_protect_card":false,"m_rank":0,"m_recharge":0,"m_server_id":0,"m_settings":{},"m_sign_in_step":2,"m_signed_in":false,"m_task":{},"m_title":0,"m_vip_exp":0,"m_vip_level":0,"m_week_card_end":0,"m_welfare":{}}}}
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
        push_error("R10C1_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("R10C1_CHECK_PASS "+tag);return true
func _initialize() -> void:
    create_timer(180.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("R10C1_CHECK_FAIL WATCHDOG");finish(3))
    call_deferred("_run")
func owner() -> RefCounted: return main.get("_a5_ui_account") as RefCounted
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
func screenshot(stem: String) -> bool:
    var dest: String=OS.get_environment("JN_O11A5_CAPTURE")
    if dest.is_empty(): return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(dest.path_join(stem+".png"))==OK
func _run() -> void:
    # The R4 GM runner sets the full inherited _enabled chain plus JN_MAINLINE_R9_ROUTE_FIX.
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_MAINLINE_R9_ROUTE_FIX")=="1","R4_ENV"): return
    # Instantiate the real shell; main._ready() binds the A11B account via the R4 GM route.
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    # main._ready() already bound the account with an empty fixture (no _pair).
    if not check(owner()!=null,"ACCOUNT_BOUND"): return
    var v: Dictionary=owner().call("account_view")
    var first: Dictionary=v.duplicate(true)
    if not check(int(first.get("generation",0))>=47 and not first.get("real_player_bound",true) and int(first.get("master_blocked",0))==14,"HEAD_FENCE"): return
    print("R10C1_HEAD "+JSON.stringify({"generation":first["generation"],"token":first["token"],"step":int(first["state"]["packet_context"]["m_sign_in_step"]),"signed_in":bool(first["state"]["packet_context"]["m_signed_in"]),"cards":first["state"]["cards"].size()}))
    # R10C-1 direct fence: any non-A4 op must stay blocked, and the A4 claim must pass
    # the account gate but fail downstream because the ledger head is already signed in.
    var bad: Dictionary=owner().call("submit_test","R10C1_PROBE",[{"kind":"A4_SIGNIN_LOGIN_PAIR_V1","wire":{}}],int(first["generation"]),str(first["token"]))
    # Passing the A11B/A10B gates means the op reached the A4 store, whose pair-binding
    # check fenced the empty wire. This proves the R10C-1 route without any write.
    if not check(not bad.get("ok",false) and bad.get("reason")=="A4_PAIR_BINDING","A4_CHAIN_REACHED"): return
    print("R10C1_A4_GATE "+JSON.stringify(bad))
    var fence: Dictionary=owner().call("submit_test","R10C1_PROBE",[{"kind":"A10B_UNIFIED_EQUIP_ACK_V1","route":"list","wire":{}}],int(first["generation"]),str(first["token"]))
    if not check(not fence.get("ok",false) and fence.get("reason")=="A11_DIRECT_BLOCKED","DIRECT_FENCE"): return
    # Open the real sign-in page through the native main-menu button.
    if not check(tap(main,"idChenkIn2"),"SIGNIN_ENTRY"): return
    await process_frame
    var rt: Node=runtime()
    if not check(is_instance_valid(rt) and rt.call("a5_report").get("scope")=="A5_ISOLATED_UI_TEST","SIGNIN_OWNER"): return
    if not check(page().find_child("labTitle_SignIn",true,false).text=="11月签到奖励" and is_instance_valid(page().find_child("SignInDay30",true,false)),"NOVEMBER_PAGE"): return
    # V218 head already claimed day 3: row is taken, cannot take, and no _pair fixture.
    var row: Dictionary=owner().call("signin_row",11,3)
    if not check(row.get("ok",false) and row.get("taken",false) and not row.get("can_take",true),"ROW_ALREADY_TAKEN"): return
    if not check(marked(page(),3,"idTaken") and not marked(page(),3,"idCanTake"),"TAKEN_MARKERS"): return
    if not check(await screenshot("R10C1_SignIn_Day3_Taken"),"CAPTURE"): return
    # Clicking day 3 must be fenced: no commit, head unchanged.
    if not check(tap(page(),"SignInDay03"),"DAY3_CLICK"): return
    await process_frame
    var r: Dictionary=rt.call("a5_report")
    var last: Dictionary=r.get("last",{})
    if not check(not last.get("ok",true) and str(last.get("reason","")) in ["A5_NOT_CLAIMABLE","A5_CLICK_FENCE"],"CLICK_FENCED"): return
    var after: Dictionary=owner().call("account_view")
    if not check(int(after["generation"])==int(first["generation"]) and str(after["token"])==str(first["token"]) and JSON.stringify(after["state"])==JSON.stringify(first["state"]),"HEAD_UNCHANGED"): return
    # Negative control: on this already-claimed ledger the day-3 fixture cannot bind at all
    # (open_ui_test validates preview_reward, which denies A4_NOT_ELIGIBLE). This proves the
    # eligibility fence without writing.
    if not check(tap(page(),"idWinClose_SignIn"),"SIGNIN_CLOSE"): return
    await process_frame
    var probe: RefCounted=preload("res://scripts/original_brain/original_a11b_member_ui_account_stage91a11b.gd").new()
    if not check(not probe.call("open_ui_test",path,WIRE.duplicate(true)),"FIXTURE_BIND_FENCED"): return
    if not check(owner().call("preview_reward",WIRE["receipt"],11,3).get("reason")=="A4_NOT_ELIGIBLE","OWNER_PREVIEW_FENCED"): return
    if not check(main.call("detach_a5_test_ui") and main.get("_a5_ui_account")==null,"OWNER_RELEASE"): return
    print("R10C1_SMOKE_PASS checks="+str(checks)+" master_blocked=14 real_player_bound=false")
    finish(0)
