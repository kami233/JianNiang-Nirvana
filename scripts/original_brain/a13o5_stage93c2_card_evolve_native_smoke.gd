extends SceneTree
var main: Node
var account: RefCounted
var store: RefCounted
var checks: int=0
var finished: bool=false
var mode: String=""
var cap: String=""
func _initialize() -> void:
    create_timer(120.0,true,false,true).timeout.connect(func():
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
        push_error("93C2_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    checks+=1;print("93C2_CHECK_PASS "+tag);return true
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
    print("93C2_SHOT "+stem+" ms="+str(float(Time.get_ticks_usec()-t)/1000.0));return ok
func unchanged(v: Dictionary) -> bool:
    var a: Dictionary=head()
    return a.get("token")==v.get("token") and same(a["state"],v["state"])
func report(p: Node) -> Dictionary: return p.call("evolve_report93")
func disabled(n: Node,id: String) -> bool:
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    return is_instance_valid(b) and b.disabled
func _run() -> void:
    mode=OS.get_environment("JN_O13_STAGE93C2_MODE");cap=OS.get_environment("JN_O13_STAGE93C2_CAPTURE")
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame;await process_frame
    if not check(main.get("_a5_ui_account")==null and mode in ["COMMIT","REOPEN","VISUAL"],"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var start: Dictionary=head()
    if not check(int(start["generation"])==(103 if mode=="REOPEN" else 102) and int(start["master_blocked"])==14 and not start["real_player_bound"],"HEAD"): return
    var button: BaseButton=main.get("quick_buttons").get("idJianJi") as BaseButton
    if button==null: button=main.get("button_nodes").get("idJianJi") as BaseButton
    if button!=null and not button.disabled: button.pressed.emit()
    var roster: Control=main.get("native_page_layer") as Control
    if not check(is_instance_valid(roster) and roster.find_child("CardInstance_905",true,false)!=null,"ROSTER_ENTRY"): return
    if mode!="REOPEN":
        if not check(tap(roster,"idPage2") and roster.get("_evolve93_tab") and roster.find_child("CardInstance_905",true,false)!=null,"BREAKTHROUGH_TAB"): return
        if not check(tap(roster.find_child("CardInstance_905",true,false),"idSprite"),"PORTRAIT_ENTRY"): return
        var p: Control=roster.get("_evolve93_page") as Control
        if not check(is_instance_valid(p) and report(p)["missing"].is_empty() and not roster.get_node("UICardTabs").visible,"NATIVE_PAGE",report(p) if is_instance_valid(p) else {}): return
        if not check(label_text(p,"idName")=="宁海号" and label_text(p,"idNewName")=="宁海号+1" and label_text(p,"idLevel")=="Lv.2/60" and label_text(p,"idNewLevelMax")=="65","DUAL_CARD"): return
        if not check(report(p)["old"]==[624,314,158] and report(p)["new"]==[722,363,182] and label_text(p,"idCostMoney")=="3000","SOURCE_PREVIEW"): return
        if not check(label_text(p,"idNum1")=="4/1" and label_text(p,"idNum2")=="5/5" and label_text(p,"idNum3")=="5/5" and label_text(p,"idNum4")=="5/5" and label_text(p,"idNum5")=="5/5","FIVE_MATERIALS"): return
        if not check(report(p)["candidates"]==[901,903,904,908] and disabled(p,"idCardUpgrade"),"DEFAULT_FENCED"): return
        if not check(tap(p,"idItem1"),"MATERIAL_ENTRY"): return
        var pick: Control=p.get("picker93") as Control
        if not check(is_instance_valid(pick) and pick.find_child("CardInstance_901",true,false)!=null and pick.find_child("CardInstance_903",true,false)!=null and pick.find_child("CardInstance_904",true,false)!=null and pick.find_child("CardInstance_908",true,false)!=null and pick.find_child("CardInstance_905",true,false)==null,"CANDIDATE_DOMAIN"): return
        if not check(pick.find_child("CardInstance_903",true,false).find_child("idProtected",true,false)!=null and pick.find_child("CardInstance_904",true,false).find_child("idUsed",true,false)!=null and pick.find_child("idGo",true,false)==null,"PICKER_MARKERS"): return
        if not check(await shot("Evolve_Materials"),"MATERIAL_SHOT"): return
        if mode=="COMMIT":
            if not check(tap(pick,"idWinClose") and p.get("picker93")==null and report(p)["selected"]==0 and unchanged(start),"PICKER_CANCEL"): return
            if not check(tap(p,"idItem1"),"PICKER_REOPEN"): return
            pick=p.get("picker93") as Control
            if not check(tap(pick.find_child("CardInstance_903",true,false),"idRowTap") and p.get("picker93")==null and report(p)["selected"]==903 and disabled(p,"idCardUpgrade") and unchanged(start),"PROTECTED_FENCE"): return
            if not check(tap(p,"idItem1"),"PICKER_REOPEN2"): return
            pick=p.get("picker93") as Control
        if not check(tap(pick.find_child("CardInstance_908",true,false),"idRowTap") and p.get("picker93")==null and report(p)["selected"]==908 and not disabled(p,"idCardUpgrade"),"SINGLE_TAP_SELECTION"): return
        if not check(report(p)["quote"].get("recipe_id")==10987 and report(p)["quote"].get("material")==908 and report(p)["quote"].get("cost")==3000 and unchanged(start),"OWNER_QUOTE"): return
        if not check(await shot("Evolve_Before"),"BEFORE_SHOT"): return
        if not check(tap(p,"idCardUpgrade"),"EVOLVE_TOUCH"): return
        var pending: Dictionary=report(p)["request"]
        if not check(pending.get("request_code")==1164 and pending.get("dest")==122 and pending.get("packet",{}).get("m_make_item",{}).get("m_card_inst_id")==[908,905] and pending["packet"]["m_make_item"]["m_recipe_id"]==10987 and disabled(p,"idCardUpgrade"),"NATIVE_1164",pending): return
        var ticket: String=str(pending["ticket"])
        if mode=="COMMIT":
            if not check(not p.call("accept_evolve93","wrong",1164,122,1,null).get("ok",false) and not p.call("accept_evolve93",ticket,1164,122,1,{}).get("ok",false) and unchanged(start),"WRONG_ACK_DENIED"): return
        var r: Dictionary=p.call("accept_evolve93",ticket,1164,122,1,null)
        if not check(r.get("published",false) and report(p)["published"] and int(head()["generation"])==103,"COMMIT_1164",r.get("reason")): return
        var result: Control=p.get("result93") as Control
        if not check(is_instance_valid(result) and label_text(result,"idNewName")=="宁海号+1" and label_text(result,"idResultNew0")=="722" and label_text(result,"idResultNew1")=="363" and label_text(result,"idResultNew2")=="182" and report(p)["missing"].is_empty(),"SOURCE_RESULT"): return
        if not check(disabled(p,"idCardUpgrade") and report(p)["request"].is_empty() and report(p)["selected"]==0,"RESULT_LOCK"): return
        if not check(await shot("Evolve_Result"),"RESULT_SHOT"): return
        if not check(tap(result,"idGetPrize") and p.get("result93")==null,"RESULT_CONFIRM"): return
        if not check(tap(p,"idWinClose") and roster.get("_evolve93_page")==null and roster.get("_evolve93_tab"),"RETURN_TAB"): return
        if not check(tap(roster,"idPage1") and not roster.get("_evolve93_tab"),"RETURN_ROSTER"): return
    var v: Dictionary=head();var row: Dictionary={}
    for c in v["state"]["cards"]:
        if int(c["m_card_inst_id"])==905: row=c
    if not check(int(row.get("m_card_id",0))==156502104 and int(row["m_level"])==2 and int(row["m_exp"])==150,"CONFIG_LEVEL_EXP"): return
    var a: Dictionary=account.call("attributes",905)
    if not check(a.get("ok",false) and [int(a["hp"]),int(a["att"]),int(a["def"]) ]==[722,363,182],"ATTR_PARITY",a): return
    if not check(roster.find_child("CardInstance_908",true,false)==null and label_text(roster.find_child("CardInstance_905",true,false),"idName")=="宁海号+1","ROSTER_REFRESH"): return
    var detail: Dictionary=roster.call("detail_read",905)
    if not check(detail.get("render_ok",false) and detail.get("token")==v["token"] and same(detail.get("attributes"),a),"DETAIL_PARITY",detail.get("reason")): return
    var old: Dictionary=account.call("attributes",901)
    if not check([int(old["hp"]),int(old["att"]),int(old["def"]) ]==[2820,708,404] and int(v["state"]["resources"]["m_money"])==2542,"FORMATION_MONEY"): return
    if not check(main.get("_a5_ui_account")==account and account.get("_store")==store and int(v["master_blocked"])==14 and not v["real_player_bound"],"SAME_OWNER"): return
    print("93C2_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"attrs":a,"formation":old}))
    print("93C2_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
