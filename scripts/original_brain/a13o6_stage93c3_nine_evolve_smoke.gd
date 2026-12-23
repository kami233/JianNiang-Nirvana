extends SceneTree
var main: Node
var account: RefCounted
var store: RefCounted
var checks: int=0
var finished: bool=false
var mode: String=""
var cap: String=""
func _initialize() -> void:
    create_timer(240.0,true,false,true).timeout.connect(func():
        if not finished: finish(3))
    call_deferred("_run")
func finish(code: int) -> void:
    if finished: return
    finished=true
    if is_instance_valid(main):
        main.call("_close_native_page")
        if main.get("_a5_ui_account")!=null:
            if not main.call("detach_a5_test_ui"): code=2
        main.queue_free()
    quit(code)
func check(ok: bool,tag: String,detail: Variant=null) -> bool:
    if not ok:
        push_error("93C3_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    checks+=1;print("93C3_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func tap(n: Node,id: String) -> bool:
    if not is_instance_valid(n): return false
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    if not is_instance_valid(b) or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit();return true
func label_text(n: Node,id: String) -> String:
    var l: Label=n.find_child(id,true,false) as Label
    return l.text if is_instance_valid(l) else "MISSING"
func shot(stem: String) -> bool:
    if cap.is_empty(): return true
    var t: int=Time.get_ticks_usec()
    await process_frame;await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    var ok: bool=img!=null and not img.is_empty() and img.save_png(cap.path_join(stem+".png"))==OK
    print("93C3_SHOT "+stem+" ms="+str(float(Time.get_ticks_usec()-t)/1000.0));return ok
func unchanged(v: Dictionary) -> bool:
    var a: Dictionary=head()
    return a.get("token")==v.get("token") and same(a["state"],v["state"])
func report(p: Node) -> Dictionary: return p.call("evolve_report93")
func disabled(n: Node,id: String) -> bool:
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    return is_instance_valid(b) and b.disabled

const STEPS=[{"cost":6000,"generation":103,"main":156502104,"material":909,"max":70,"name":"宁海号+2","new":[834,420,211],"old":[722,363,182],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[909,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10988}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93C3_EVOLVE_104"}},"recipe_id":10988,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":909,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":6000,"wire":{"tx_id":"A10B_93C3_SETUP_103"}},"target":156502204},{"cost":9000,"generation":105,"main":156502204,"material":910,"max":75,"name":"宁海号+3","new":[964,485,244],"old":[834,420,211],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[910,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10989}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93C3_EVOLVE_106"}},"recipe_id":10989,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":910,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":9000,"wire":{"tx_id":"A10B_93C3_SETUP_105"}},"target":156502304},{"cost":12000,"generation":107,"main":156502304,"material":911,"max":80,"name":"宁海号+4","new":[1112,559,282],"old":[964,485,244],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[911,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10990}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93C3_EVOLVE_108"}},"recipe_id":10990,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":911,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":12000,"wire":{"tx_id":"A10B_93C3_SETUP_107"}},"target":156502404},{"cost":24000,"generation":109,"main":156502404,"material":912,"max":85,"name":"宁海号+5","new":[1285,644,327],"old":[1112,559,282],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[912,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10991}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93C3_EVOLVE_110"}},"recipe_id":10991,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":912,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":24000,"wire":{"tx_id":"A10B_93C3_SETUP_109"}},"target":156502504},{"cost":27000,"generation":111,"main":156502504,"material":913,"max":90,"name":"宁海号+6","new":[1484,745,378],"old":[1285,644,327],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[913,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10992}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93C3_EVOLVE_112"}},"recipe_id":10992,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":913,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":27000,"wire":{"tx_id":"A10B_93C3_SETUP_111"}},"target":156502604},{"cost":30000,"generation":113,"main":156502604,"material":914,"max":95,"name":"宁海号+7","new":[1715,860,437],"old":[1484,745,378],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[914,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10993}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93C3_EVOLVE_114"}},"recipe_id":10993,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":914,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":30000,"wire":{"tx_id":"A10B_93C3_SETUP_113"}},"target":156502704},{"cost":33000,"generation":115,"main":156502704,"material":915,"max":99,"name":"宁海号+8","new":[1981,994,503],"old":[1715,860,437],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[915,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10994}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93C3_EVOLVE_116"}},"recipe_id":10994,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":915,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":33000,"wire":{"tx_id":"A10B_93C3_SETUP_115"}},"target":156502804},{"cost":36000,"generation":117,"main":156502804,"material":916,"max":99,"name":"宁海号+9","new":[2288,1147,583],"old":[1981,994,503],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[916,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10995}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93C3_EVOLVE_118"}},"recipe_id":10995,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":916,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":36000,"wire":{"tx_id":"A10B_93C3_SETUP_117"}},"target":156502904}]
func row93(iid: int) -> Dictionary:
    for c in head()["state"]["cards"]:
        if int(c["m_card_inst_id"])==iid: return c
    return {}
func attr93(iid: int) -> Array:
    var a: Dictionary=account.call("attributes",iid)
    return [int(a["hp"]),int(a["att"]),int(a["def"])] if a.get("ok",false) else []
func _run() -> void:
    mode=OS.get_environment("JN_O13_STAGE93C3_MODE")
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame;await process_frame
    if not check(main.get("_a5_ui_account")==null and mode in ["COMMIT","REOPEN"],"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var start: Dictionary=head()
    if not check(int(start["generation"])==(119 if mode=="REOPEN" else 103) and int(start["master_blocked"])==14 and not start["real_player_bound"],"HEAD"): return
    var button: BaseButton=main.get("quick_buttons").get("idJianJi") as BaseButton
    if button==null: button=main.get("button_nodes").get("idJianJi") as BaseButton
    if button!=null and not button.disabled: button.pressed.emit()
    var roster: Control=main.get("native_page_layer") as Control
    if not check(is_instance_valid(roster) and roster.find_child("CardInstance_905",true,false)!=null,"ROSTER_ENTRY"): return
    if mode=="COMMIT":
        for step in STEPS:
            var g: int=int(step["generation"]);var iid: int=int(step["material"]);var v: Dictionary=head()
            var tag: String="R"+str(step["recipe_id"])+"_"
            if not check(int(v["generation"])==g and int(row93(905)["m_card_id"])==int(step["main"]) and attr93(905)==step["old"],tag+"START"): return
            if not check(not account.call("provision_evolve93_c3_test",g,"wrong_token").get("ok",false) and unchanged(v),tag+"STALE_SETUP"): return
            var seeded: Dictionary=account.call("provision_evolve93_c3_test",g,str(v["token"]))
            if not check(seeded.get("published",false) and int(head()["generation"])==g+1 and not row93(iid).is_empty(),tag+"STOCK",seeded.get("reason")): return
            v=head();roster.call("refresh_real")
            if not check(tap(roster,"idPage2") and roster.get("_evolve93_tab"),tag+"TAB"): return
            if not check(tap(roster.find_child("CardInstance_905",true,false),"idSprite"),tag+"ENTRY"): return
            var p: Control=roster.get("_evolve93_page") as Control
            if not check(is_instance_valid(p) and report(p)["missing"].is_empty() and report(p)["old"]==step["old"] and report(p)["new"]==step["new"] and label_text(p,"idCostMoney")==str(step["cost"]) and label_text(p,"idNewLevelMax")==str(step["max"]),tag+"PREVIEW"): return
            if not check(tap(p,"idItem1"),tag+"PICKER"): return
            var pick: Control=p.get("picker93") as Control
            if not check(is_instance_valid(pick) and tap(pick.find_child("CardInstance_"+str(iid),true,false),"idRowTap") and report(p)["selected"]==iid and not disabled(p,"idCardUpgrade") and report(p)["quote"].get("recipe_id")==step["recipe_id"],tag+"SELECT"): return
            if not check(tap(p,"idCardUpgrade"),tag+"TOUCH"): return
            var pending: Dictionary=report(p)["request"]
            if not check(pending.get("request_code")==1164 and pending.get("dest")==122 and same(pending.get("packet"),step["op"]["wire"]["packet"]),tag+"NATIVE_1164",pending): return
            var ticket: String=str(pending["ticket"])
            if not check(not p.call("accept_evolve93",ticket,1164,122,1,{}).get("ok",false) and unchanged(v),tag+"BAD_ACK"): return
            var result: Dictionary=p.call("accept_evolve93",ticket,1164,122,1,null)
            if not check(result.get("published",false) and int(head()["generation"])==g+2 and report(p)["published"],tag+"COMMIT",result.get("reason")): return
            var window: Control=p.get("result93") as Control
            if not check(is_instance_valid(window) and label_text(window,"idNewName")==step["name"] and label_text(window,"idResultNew0")==str(step["new"][0]) and report(p)["missing"].is_empty(),tag+"RESULT"): return
            if not check(tap(window,"idGetPrize") and tap(p,"idWinClose") and tap(roster,"idPage1"),tag+"RETURN"): return
            if not check(int(row93(905)["m_card_id"])==int(step["target"]) and int(row93(905)["m_level"])==2 and int(row93(905)["m_exp"])==150 and attr93(905)==step["new"] and row93(iid).is_empty() and head()["state"]["cards"].size()==5 and int(head()["state"]["resources"]["m_money"])==2542 and attr93(901)==[2820,708,404],tag+"STATE"): return
    var v: Dictionary=head();var r: Dictionary=row93(905);var a: Dictionary=account.call("attributes",905)
    if not check(int(r["m_card_id"])==156502904 and int(r["m_level"])==2 and int(r["m_exp"])==150 and int(r["m_NowHp"])==597 and int(r["m_NowMaxHp"])==603 and r["m_slots"].is_empty(),"FINAL_CARD"): return
    if not check(attr93(905)==STEPS[-1]["new"] and attr93(901)==[2820,708,404],"FINAL_ATTR"): return
    if not check(label_text(roster.find_child("CardInstance_905",true,false),"idName")=="宁海号+9","FINAL_ROSTER"): return
    var detail: Dictionary=roster.call("detail_read",905)
    if not check(detail.get("render_ok",false) and detail.get("token")==v["token"] and same(detail.get("attributes"),a),"FINAL_DETAIL",detail.get("reason")): return
    if not check(tap(roster,"idPage2") and disabled(roster.find_child("CardInstance_905",true,false),"idSprite") and tap(roster,"idPage1"),"MARRIAGE_FENCE"): return
    if not check(main.get("_a5_ui_account")==account and account.get("_store")==store and int(v["generation"])==119 and int(v["master_blocked"])==14 and not v["real_player_bound"],"SAME_OWNER"): return
    print("93C3_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"attrs":a,"formation":account.call("attributes",901)}))
    print("93C3_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
