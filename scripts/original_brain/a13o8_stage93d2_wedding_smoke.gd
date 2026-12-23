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
        push_error("93D2_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    checks+=1;print("93D2_CHECK_PASS "+tag);return true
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
    print("93D2_SHOT "+stem+" ms="+str(float(Time.get_ticks_usec()-t)/1000.0));return ok
func unchanged(v: Dictionary) -> bool:
    var a: Dictionary=head()
    return a.get("token")==v.get("token") and same(a["state"],v["state"])
func report(p: Node) -> Dictionary: return p.call("evolve_report93")
func disabled(n: Node,id: String) -> bool:
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    return is_instance_valid(b) and b.disabled

const STEPS=[{"cost":3000,"generation":141,"main":156502024,"material":926,"max":99,"name":"宁海号+1","new":[12192,6133,3113],"old":[10557,5309,2696],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[926,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11007}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_EVOLVE_142"}},"recipe_id":11007,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":926,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":3000,"wire":{"tx_id":"A10B_93D2_EVOLVE_SETUP_141"}},"target":156502124},{"cost":6000,"generation":143,"main":156502124,"material":927,"max":99,"name":"宁海号+2","new":[14081,7085,3596],"old":[12192,6133,3113],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[927,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11008}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_EVOLVE_144"}},"recipe_id":11008,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":927,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":6000,"wire":{"tx_id":"A10B_93D2_EVOLVE_SETUP_143"}},"target":156502224},{"cost":9000,"generation":145,"main":156502224,"material":928,"max":99,"name":"宁海号+3","new":[16265,8184,4153],"old":[14081,7085,3596],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[928,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11009}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_EVOLVE_146"}},"recipe_id":11009,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":928,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":9000,"wire":{"tx_id":"A10B_93D2_EVOLVE_SETUP_145"}},"target":156502324},{"cost":12000,"generation":147,"main":156502324,"material":929,"max":99,"name":"宁海号+4","new":[18785,9454,4797],"old":[16265,8184,4153],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[929,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11010}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_EVOLVE_148"}},"recipe_id":11010,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":929,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":12000,"wire":{"tx_id":"A10B_93D2_EVOLVE_SETUP_147"}},"target":156502424},{"cost":24000,"generation":149,"main":156502424,"material":930,"max":99,"name":"宁海号+5","new":[21696,10920,5541],"old":[18785,9454,4797],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[930,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11011}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_EVOLVE_150"}},"recipe_id":11011,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":930,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":24000,"wire":{"tx_id":"A10B_93D2_EVOLVE_SETUP_149"}},"target":156502524},{"cost":27000,"generation":151,"main":156502524,"material":931,"max":99,"name":"宁海号+6","new":[25059,12613,6400],"old":[21696,10920,5541],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[931,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11012}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_EVOLVE_152"}},"recipe_id":11012,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":931,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":27000,"wire":{"tx_id":"A10B_93D2_EVOLVE_SETUP_151"}},"target":156502624},{"cost":30000,"generation":153,"main":156502624,"material":932,"max":99,"name":"宁海号+7","new":[28944,14568,7393],"old":[25059,12613,6400],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[932,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11013}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_EVOLVE_154"}},"recipe_id":11013,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":932,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":30000,"wire":{"tx_id":"A10B_93D2_EVOLVE_SETUP_153"}},"target":156502724},{"cost":33000,"generation":155,"main":156502724,"material":933,"max":99,"name":"宁海号+8","new":[33432,16826,8539],"old":[28944,14568,7393],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[933,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11014}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_EVOLVE_156"}},"recipe_id":11014,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":933,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":33000,"wire":{"tx_id":"A10B_93D2_EVOLVE_SETUP_155"}},"target":156502824},{"cost":36000,"generation":157,"main":156502824,"material":934,"max":99,"name":"宁海号+9","new":[38613,19433,9862],"old":[33432,16826,8539],"op":{"kind":"STAGE93C3_EVOLVE_ACK_V1","wire":{"dest":122,"packet":{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[934,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11015}},"request_code":1164,"response_code":1,"result":null,"tx_id":"A10B_93D2_EVOLVE_158"}},"recipe_id":11015,"setup":{"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004,"m_card_inst_id":934,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5},"kind":"STAGE93C3_TEST_STOCK_V1","money":36000,"wire":{"tx_id":"A10B_93D2_EVOLVE_SETUP_157"}},"target":156502924}]
func row93(iid: int) -> Dictionary:
    for c in head()["state"]["cards"]:
        if int(c["m_card_inst_id"])==iid: return c
    return {}
func attr93(iid: int) -> Array:
    var a: Dictionary=account.call("attributes",iid)
    return [int(a["hp"]),int(a["att"]),int(a["def"])] if a.get("ok",false) else []
func _run() -> void:
    mode=OS.get_environment("JN_O13_STAGE93D2_MODE")
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame;await process_frame
    if not check(main.get("_a5_ui_account")==null and mode in ["COMMIT","REOPEN"],"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var start: Dictionary=head()
    if not check(int(start["generation"])==(159 if mode=="REOPEN" else 139) and int(start["master_blocked"])==14 and not start["real_player_bound"],"HEAD"): return
    var button: BaseButton=main.get("quick_buttons").get("idJianJi") as BaseButton
    if button==null: button=main.get("button_nodes").get("idJianJi") as BaseButton
    if button!=null and not button.disabled: button.pressed.emit()
    var roster: Control=main.get("native_page_layer") as Control
    if not check(is_instance_valid(roster) and roster.find_child("CardInstance_905",true,false)!=null,"ROSTER_ENTRY"): return
    if mode=="COMMIT":
        var prior: Dictionary=head()
        if not check(attr93(905)==[9397,4720,2406] and account.call("marry93_d2_quote",{"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11006}},139,str(prior["token"])).is_empty(),"WEDDING_STOCK_GATE"): return
        if not check(not account.call("provision_marry93_d2_test",139,"bad_token").get("ok",false) and unchanged(prior),"WEDDING_STALE_SETUP"): return
        var provision: Dictionary=account.call("provision_marry93_d2_test",139,str(prior["token"]))
        if not check(provision.get("published",false) and int(head()["generation"])==140,"WEDDING_STOCK",provision): return
        prior=head()
        var packet: Dictionary={"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":11006}}
        var q: Dictionary=account.call("marry93_d2_quote",packet,140,str(prior["token"]))
        if not check(q.get("recipe_id")==11006 and q.get("cost")==0 and q.get("target_id")==156502024,"WEDDING_QUOTE",q): return
        var wrong: Dictionary=packet.duplicate(true);wrong["m_make_item"]["m_card_inst_id"]=[903,905]
        if not check(account.call("marry93_d2_quote",wrong,140,str(prior["token"])).is_empty(),"WEDDING_WRONG_CARD"): return
        var intent: Dictionary=account.call("marry93_d2_issue",packet,140,str(prior["token"]))
        if not check(intent.get("request_code")==1164 and intent.get("dest")==122 and same(intent.get("packet"),packet),"WEDDING_NATIVE_1164"): return
        var wedding_ticket: String=str(intent["ticket"])
        if not check(not account.call("marry93_d2_accept",wedding_ticket,1164,122,1,{}).get("ok",false) and unchanged(prior),"WEDDING_BAD_ACK"): return
        var ack: Dictionary=account.call("marry93_d2_accept",wedding_ticket,1164,122,1,null)
        if not check(ack.get("published",false) and int(head()["generation"])==141,"WEDDING_COMMIT",ack): return
        var post: Dictionary=head()
        if not check(not account.call("marry93_d2_accept",wedding_ticket,1164,122,1,null).get("ok",false) and unchanged(post),"WEDDING_DUPLICATE"): return
        if not check(int(row93(905)["m_card_id"])==156502024 and attr93(905)==[10557,5309,2696] and int(post["state"]["resources"]["m_money"])==2542 and post["state"]["cards"].size()==5 and attr93(901)==[2820,708,404],"WEDDING_STATE"): return
        roster.call("refresh_real")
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
    if not check(int(r["m_card_id"])==156502924 and int(r["m_level"])==2 and int(r["m_exp"])==150 and int(r["m_NowHp"])==597 and int(r["m_NowMaxHp"])==603 and r["m_slots"].is_empty(),"FINAL_CARD"): return
    if not check(attr93(905)==STEPS[-1]["new"] and attr93(901)==[2820,708,404],"FINAL_ATTR"): return
    if not check(label_text(roster.find_child("CardInstance_905",true,false),"idName")=="宁海号+9","FINAL_ROSTER"): return
    var detail: Dictionary=roster.call("detail_read",905)
    if not check(detail.get("render_ok",false) and detail.get("token")==v["token"] and same(detail.get("attributes"),a),"FINAL_DETAIL",detail.get("reason")): return
    if not check(tap(roster,"idPage2") and disabled(roster.find_child("CardInstance_905",true,false),"idSprite") and tap(roster,"idPage1"),"FINAL_MAX_FENCE"): return
    if not check(main.get("_a5_ui_account")==account and account.get("_store")==store and int(v["generation"])==159 and int(v["master_blocked"])==14 and not v["real_player_bound"],"SAME_OWNER"): return
    print("93D2_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"attrs":a,"formation":account.call("attributes",901)}))
    print("93D2_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
