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
        push_error("93B2_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    checks+=1;print("93B2_CHECK_PASS "+tag);return true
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
    print("93B2_SHOT "+stem+" ms="+str(float(Time.get_ticks_usec()-t)/1000.0));return ok
func unchanged(v: Dictionary) -> bool:
    var a: Dictionary=head()
    return a.get("token")==v.get("token") and same(a["state"],v["state"])
func report(p: Node) -> Dictionary: return p.call("growth_report93")
func white_deferred() -> bool:
    return OS.get_environment("JN_O13_STAGE93B2_MISSING_WHITE_HEAD")=="1"
func portrait_state(n: Node,id: String,blank: bool) -> bool:
    if not is_instance_valid(n): return false
    var row: Node=n.find_child(id,true,false)
    if not is_instance_valid(row): return false
    var img: TextureRect=row.find_child("idHeadImage",true,false) as TextureRect
    return is_instance_valid(img) and (img.texture==null if blank else img.texture!=null)
func _run() -> void:
    mode=OS.get_environment("JN_O13_STAGE93B2_MODE");cap=OS.get_environment("JN_O13_STAGE93B2_CAPTURE")
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame;await process_frame
    if not check(main.get("_a5_ui_account")==null and mode in ["COMMIT","REOPEN","VISUAL"],"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var start: Dictionary=head()
    if not check(int(start["generation"])==(101 if mode=="REOPEN" else 100) and int(start["master_blocked"])==14 and not start["real_player_bound"],"HEAD"): return
    var button: BaseButton=main.get("quick_buttons").get("idJianJi") as BaseButton
    if button==null: button=main.get("button_nodes").get("idJianJi") as BaseButton
    if button!=null and not button.disabled: button.pressed.emit()
    var roster: Control=main.get("native_page_layer") as Control
    if not check(is_instance_valid(roster) and roster.find_child("CardInstance_905",true,false)!=null,"ROSTER_ENTRY"): return
    if not check(tap(roster.find_child("CardInstance_905",true,false),"idLianGong"),"UPGRADE_BUTTON"): return
    var p: Control=roster.get("_eat93_page") as Control
    if not check(is_instance_valid(p) and report(p)["missing"].is_empty() and report(p)["main"]==905 and not roster.get_node("UICardTabs").visible,"EATCARD_PAGE",report(p) if is_instance_valid(p) else {}): return
    if mode!="REOPEN":
        if not check(report(p)["eligible"]==[906,907] and report(p)["selected"].is_empty() and label_text(p,"idGetPrize")=="0" and label_text(p,"idCostMoney")=="0","EMPTY_STATE"): return
        if not check(p.find_child("MaterialSlot_10",true,false)!=null and p.find_child("idMainCard",true,false).get_meta("iid")==905,"TEN_SLOTS_MAIN"): return
        if mode=="COMMIT":
            if not check(tap(p,"idAutoSelect") and report(p)["selected"]==[907] and label_text(p,"idGetPrize")=="150" and label_text(p,"idCostMoney")=="100" and unchanged(start),"AUTO_WHITELIST"): return
            if not check((p.find_child("idEatCard",true,false) as BaseButton).disabled,"ONE_CARD_WRITE_FENCED"): return
            if not check(tap(p,"MaterialSlot_1"),"AUTO_PICKER"): return
            var cancel_picker: Control=p.get("_picker93") as Control
            if not check(is_instance_valid(cancel_picker) and tap(cancel_picker.find_child("CardInstance_906",true,false),"idRowTap") and tap(cancel_picker,"idWinClose") and report(p)["selected"]==[907] and unchanged(start),"PICKER_CANCEL"): return
            # Reset the draft via the picker itself, preserving the native order of the historical receipt.
            if not check(tap(p,"MaterialSlot_1"),"REOPEN_PICKER"): return
            var reset: Control=p.get("_picker93") as Control
            if not check(tap(reset.find_child("CardInstance_907",true,false),"idRowTap") and tap(reset,"idGo") and report(p)["selected"].is_empty(),"DRAFT_CLEAR"): return
        if not check(tap(p,"MaterialSlot_1"),"MATERIAL_ENTRY"): return
        var picker: Control=p.get("_picker93") as Control
        if not check(is_instance_valid(picker) and picker.call("picker_report93")["ids"]==[906,907] and picker.call("picker_report93")["missing"]==(["Cards/head/111101001.png"] if white_deferred() else []),"MATERIAL_FILTER"): return
        if not check(portrait_state(picker,"CardInstance_906",white_deferred()) and portrait_state(picker,"CardInstance_907",false) and portrait_state(roster,"CardInstance_906",white_deferred()),"MATERIAL_PORTRAIT_STATE"): return
        if not check(tap(picker.find_child("CardInstance_906",true,false),"idRowTap") and tap(picker.find_child("CardInstance_907",true,false),"idRowTap") and picker.call("picker_report93")["gain"]==300 and unchanged(start),"PICKER_DRAFT"): return
        if not check(await shot("EatCard_Materials"),"MATERIAL_SHOT"): return
        if not check(tap(picker,"idGo") and report(p)["selected"]==[906,907] and unchanged(start),"PICKER_CONFIRM"): return
        if not check(portrait_state(p,"MaterialSlot_1",white_deferred()) and portrait_state(p,"MaterialSlot_2",false) and report(p)["missing"]==(["Cards/head/111101001.png"] if white_deferred() else []),"SLOT_PORTRAIT_STATE"): return
        if not check(label_text(p,"idGetPrize")=="300" and label_text(p,"idCostMoney")=="200" and label_text(p,"idLevelPreView")=="-> 2","SOURCE_PREVIEW"): return
        if not check(label_text(p.find_child("idHp",true,false),"idAddValue")=="+27" and label_text(p.find_child("idAtt",true,false),"idAddValue")=="+13" and label_text(p.find_child("idDef",true,false),"idAddValue")=="+8","ATTR_PREVIEW"): return
        if not check(await shot("EatCard_Before"),"BEFORE_SHOT"): return
        if not check(tap(p,"idEatCard"),"UPGRADE_TOUCH"): return
        var intent: Dictionary=report(p)["request"]
        if not check(intent.get("request_code")==1055 and intent.get("dest")==122 and same(intent.get("packet"),{"m_card_inst_id":905,"m_target_card_inst_id":[906,907]}) and unchanged(start),"NATIVE_1055",intent): return
        if mode=="COMMIT":
            if not check(not p.call("accept_receipt93","wrong",1055,122,9002010,{"m_new_level":2,"m_new_exp":150}).get("ok",false) and unchanged(start),"WRONG_TICKET_DENIED"): return
            if not check(not p.call("accept_receipt93",str(intent["ticket"]),1055,122,9002010,{"m_new_level":2,"m_new_exp":151}).get("ok",false) and unchanged(start),"WRONG_ACK_DENIED"): return
        var done: Dictionary=p.call("accept_receipt93",str(intent["ticket"]),1055,122,9002010,{"m_new_level":2,"m_new_exp":150})
        if not check(done.get("published",false) and report(p)["published"],"COMMIT_9002010",done.get("reason")): return
        if not check(report(p)["selected"].is_empty() and report(p)["request"].is_empty() and report(p)["eligible"].is_empty(),"SELECTION_REFRESH"): return
    if not check(report(p)["level"]==2 and report(p)["exp"]==150 and label_text(p,"idLevel")=="2" and label_text(p,"idExpProgressText")=="150/200","LEVEL_EXP_REFRESH"): return
    if not check(label_text(p.find_child("idHp",true,false),"idOldValue")=="624" and label_text(p.find_child("idAtt",true,false),"idOldValue")=="314" and label_text(p.find_child("idDef",true,false),"idOldValue")=="158","ATTR_REFRESH"): return
    if not check((p.find_child("idEatCard",true,false) as BaseButton).disabled,"WRITE_FENCE"): return
    if not check(await shot("EatCard_After"),"AFTER_SHOT"): return
    if not check(tap(p,"idWinClose") and not is_instance_valid(roster.get("_eat93_page")) and roster.get_node("UICardTabs").visible,"RETURN_ROSTER"): return
    if not check(roster.find_child("CardInstance_906",true,false)==null and roster.find_child("CardInstance_907",true,false)==null and label_text(roster.find_child("CardInstance_905",true,false),"idLevel")=="2","ROSTER_REFRESH"): return
    var detail: Dictionary=roster.call("detail_read",905);var a: Dictionary=account.call("attributes",905);var old: Dictionary=account.call("attributes",901)
    if not check(detail.get("render_ok",false) and detail.get("token")==head()["token"] and same(detail.get("attributes"),a),"DETAIL_PARITY"): return
    if not check([int(old["hp"]),int(old["att"]),int(old["def"])]==[2820,708,404] and int(head()["state"]["resources"]["m_money"])==2542 and int(head()["generation"])==101,"UNCHANGED_FORMATION_MONEY"): return
    if not check(main.get("_a5_ui_account")==account and account.get("_store")==store and int(head()["master_blocked"])==14 and not head()["real_player_bound"],"SAME_OWNER"): return
    print("93B2_WITNESS "+JSON.stringify({"generation":head()["generation"],"token":head()["token"],"state":head()["state"],"attrs":a,"formation":old}))
    print("93B2_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14");finish(0)
