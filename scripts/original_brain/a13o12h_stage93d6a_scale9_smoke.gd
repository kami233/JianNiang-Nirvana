extends SceneTree
var main: Node
var account: RefCounted
var store: RefCounted
var checks: int=0
var finished: bool=false
var mode: String=""
var cap: String=""
func _initialize() -> void:
    create_timer(180.0,true,false,true).timeout.connect(func():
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
        push_error("93D6A_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    checks+=1;print("93D6A_CHECK_PASS "+tag);return true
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
    print("93D6A_SHOT "+stem+" ms="+str(float(Time.get_ticks_usec()-t)/1000.0));return ok
func unchanged(v: Dictionary) -> bool:
    var a: Dictionary=head()
    return a.get("token")==v.get("token") and same(a["state"],v["state"])
func report(p: Node) -> Dictionary: return p.call("evolve_report93")
func disabled(n: Node,id: String) -> bool:
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    return is_instance_valid(b) and b.disabled
func card_row(iid: int) -> Dictionary:
    for c in head()["state"]["cards"]:
        if int(c["m_card_inst_id"])==iid: return c
    return {}
func attr_vec(iid: int) -> Array:
    var a: Dictionary=account.call("attributes",iid)
    return [int(a["hp"]),int(a["att"]),int(a["def"])] if a.get("ok",false) else []
func font_ok(n: Node,id: String) -> bool:
    var l: Label=n.find_child(id,true,false) as Label
    return is_instance_valid(l) and l.get_theme_font("font").resource_path=="res://legacy_res/UIFont/fzzy.ttf"
func result_geometry_ok(result: Control) -> bool:
    var panel: Control=result.get_node_or_null("idResultPanel") as Control
    if panel==null: return false
    var back: NinePatchRect=panel.get_node_or_null("idBack") as NinePatchRect
    var decor: TextureRect=panel.get_node_or_null("idDecor") as TextureRect
    var btn: TextureButton=panel.get_node_or_null("idGetPrize") as TextureButton
    if back==null or decor==null or btn==null or back.texture==null or decor.texture==null: return false
    var actual: Array=[back.get_patch_margin(SIDE_LEFT),back.get_patch_margin(SIDE_RIGHT),back.get_patch_margin(SIDE_TOP),back.get_patch_margin(SIDE_BOTTOM)]
    print("93D6AH_GEOMETRY "+JSON.stringify({"margins":actual,"panel":[panel.size.x,panel.size.y],"decor":[decor.position.x,decor.position.y,decor.size.x,decor.size.y],"button":[btn.position.x,btn.position.y,btn.size.x,btn.size.y]}))
    return panel.position.is_equal_approx(Vector2(51.5,369)) and panel.size.is_equal_approx(Vector2(537,400)) and back.position.is_equal_approx(Vector2.ZERO) and back.size.is_equal_approx(panel.size) and back.texture.get_size().is_equal_approx(Vector2(248,230)) and actual==[83,83,77,77] and decor.texture.get_size().is_equal_approx(Vector2(448,57)) and decor.size.is_equal_approx(Vector2(448,57)) and decor.position.is_equal_approx(Vector2(44.5,336)) and btn.size.is_equal_approx(Vector2(174,68)) and (btn.position+btn.size*0.5).is_equal_approx(Vector2(268.5,365))
func _run() -> void:
    mode=OS.get_environment("JN_O13_STAGE93D6A_MODE");cap=OS.get_environment("JN_O13_STAGE93D6A_CAPTURE")
    var spec: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_STAGE93D6A_CASE")))
    if not check(spec is Dictionary and mode in ["COMMIT","REOPEN","VISUAL"],"SPEC"): return
    var iid: int=int(spec["main"]);var step: Dictionary=spec["step"];var row: Dictionary=step["row"];var material: int=int(step["material"])
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame;await process_frame
    if not check(main.get("_a5_ui_account")==null,"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var start: Dictionary=head()
    if not check(int(start["generation"])==(161 if mode=="REOPEN" else 159) and int(start["master_blocked"])==14 and not start["real_player_bound"],"HEAD"): return
    if mode!="REOPEN":
        var stock: Dictionary=account.call("growth93_d4_provision_test",step["setup"]["wire"]["tx_id"],159,str(start["token"]))
        if not check(stock.get("published",false) and int(head()["generation"])==160,"STOCK",stock.get("reason")): return
    var button: BaseButton=main.get("quick_buttons").get("idJianJi") as BaseButton
    if button==null: button=main.get("button_nodes").get("idJianJi") as BaseButton
    if button!=null and not button.disabled: button.pressed.emit()
    var roster: Control=main.get("native_page_layer") as Control
    if not check(is_instance_valid(roster) and roster.find_child("CardInstance_"+str(iid),true,false)!=null,"ROSTER_ENTRY"): return
    if not check(font_ok(roster.find_child("CardInstance_"+str(iid),true,false),"idName"),"ROSTER_FONT"): return
    if mode!="REOPEN":
        var before: Dictionary=head()
        if not check(tap(roster,"idPage2") and roster.get("_evolve93_tab") and roster.find_child("CardInstance_"+str(iid),true,false)!=null,"GENERIC_TAB"): return
        if not check(roster.find_child("CardInstance_905",true,false)==null,"TERMINAL_FILTER"): return
        if not check(tap(roster.find_child("CardInstance_"+str(iid),true,false),"idSprite"),"PORTRAIT_ENTRY"): return
        var p: Control=roster.get("_evolve93_page") as Control
        if not check(is_instance_valid(p) and p.get("generic93") and report(p)["missing"].is_empty(),"NATIVE_PAGE",report(p) if is_instance_valid(p) else {}): return
        if not check(label_text(p,"idName")==spec["old_name"] and label_text(p,"idNewName")==spec["new_name"] and label_text(p,"idNewLevelMax")==str(int(row["cap"])),"DUAL_CARD"): return
        if not check(same(report(p)["old"],spec["old_preview"]) and same(report(p)["new"],spec["new_preview"]) and label_text(p,"idCostMoney")==str(int(row["money"])),"SOURCE_PREVIEW",report(p)): return
        if not check(font_ok(p,"idName") and font_ok(p,"idCostMoney") and font_ok(p,"idValue"),"PAGE_FONT"): return
        var keys: Array=row["items"].keys();keys.sort()
        for i in range(4):
            var slot: Node=p.find_child("idItem"+str(i+2),true,false)
            if not check(slot!=null and int(slot.get_meta("item_id",0))==int(keys[i]) and label_text(p,"idNum"+str(i+2))==str(int(row["items"][keys[i]]))+"/"+str(int(row["items"][keys[i]])),"MATERIAL_"+str(i+1)): return
        if not check(tap(p,"idItem1"),"PICKER_ENTRY"): return
        var picker: Control=p.get("picker93") as Control
        if not check(is_instance_valid(picker) and picker.find_child("CardInstance_"+str(material),true,false)!=null and picker.find_child("CardInstance_"+str(iid),true,false)==null,"PICKER_DOMAIN"): return
        if not check(tap(picker.find_child("CardInstance_"+str(material),true,false),"idRowTap") and p.get("picker93")==null and report(p)["selected"]==material and not disabled(p,"idCardUpgrade"),"PICKER_SELECT"): return
        if not check(int(report(p)["quote"].get("recipe_id",0))==int(row["recipe_id"]) and int(report(p)["quote"].get("material_iid",0))==material and unchanged(before),"OWNER_QUOTE"): return
        if not check(tap(p,"idCardUpgrade"),"TOUCH"): return
        var pending: Dictionary=report(p)["request"]
        if not check(pending.get("request_code")==1164 and pending.get("dest")==122 and same(pending.get("packet"),step["op"]["wire"]["packet"]),"NATIVE_1164",pending): return
        var ticket: String=str(pending["ticket"])
        if mode=="COMMIT":
            if not check(not p.call("accept_evolve93",ticket,1164,122,1,{}).get("ok",false) and unchanged(before),"BAD_ACK"): return
        var ack: Dictionary=p.call("accept_evolve93",ticket,1164,122,1,null)
        if not check(ack.get("published",false) and int(head()["generation"])==161 and report(p)["published"],"COMMIT",ack.get("reason")): return
        var result: Control=p.get("result93") as Control
        if not check(is_instance_valid(result) and label_text(result,"idNewName")==spec["new_name"] and label_text(result,"idResultNew0")==str(int(spec["new_preview"][0])) and font_ok(result,"idResultNew0") and report(p)["missing"].is_empty(),"RESULT"): return
        if not check(result_geometry_ok(result),"RESULT_GEOMETRY"): return
        if not check(await shot("Result"),"RESULT_SHOT"): return
        if not check(tap(result,"idGetPrize") and tap(p,"idWinClose") and roster.get("_evolve93_page")==null,"RETURN_TAB"): return
        if not check(tap(roster,"idPage1") and not roster.get("_evolve93_tab"),"RETURN_ROSTER"): return
    var h: Dictionary=head();var current: Dictionary=card_row(iid)
    if not check(int(current.get("m_card_id",0))==int(row["target"]) and int(current.get("m_level",0))==2 and int(current.get("m_exp",-1))==0 and card_row(material).is_empty(),"FINAL_CARD"): return
    if not check(same(attr_vec(iid),step["attrs"]) and same(attr_vec(901),[2820,708,404]),"MASTER_ATTR",attr_vec(iid)): return
    if not check(label_text(roster.find_child("CardInstance_"+str(iid),true,false),"idName")==spec["new_name"] and roster.find_child("CardInstance_"+str(material),true,false)==null,"ROSTER_REFRESH"): return
    if not check(int(h["state"]["resources"]["m_money"])==2542 and main.get("_a5_ui_account")==account and account.get("_store")==store,"SAME_OWNER"): return
    print("93D6A_WITNESS "+JSON.stringify({"generation":int(h["generation"]),"state":h["state"],"token":h["token"],"attrs":attr_vec(iid)}))
    print("93D6A_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14");finish(0)
