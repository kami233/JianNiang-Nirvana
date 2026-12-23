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
        push_error("93D6B_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    checks+=1;print("93D6B_CHECK_PASS "+tag);return true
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
    print("93D6B_SHOT "+stem+" ms="+str(float(Time.get_ticks_usec()-t)/1000.0));return ok
func unchanged(v: Dictionary) -> bool:
    var a: Dictionary=head()
    return a.get("token")==v.get("token") and same(a["state"],v["state"])
func report(p: Node) -> Dictionary: return p.call("marriage_report93")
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
func _run() -> void:
    mode=OS.get_environment("JN_O13_STAGE93D6B_MODE");cap=OS.get_environment("JN_O13_STAGE93D6B_CAPTURE")
    var spec: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_STAGE93D6B_CASE")))
    if not check(spec is Dictionary and mode in ["COMMIT","REOPEN","VISUAL"],"SPEC"): return
    var iid: int=int(spec["main"]);var step: Dictionary=spec["step"];var row: Dictionary=step["row"];var wedding: bool=spec["kind"]=="wedding"
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame;await process_frame
    if not check(main.get("_a5_ui_account")==null,"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var start: Dictionary=head()
    if not check(int(start["generation"])==int(spec["end"])-(0 if mode=="REOPEN" else 1) and int(start["master_blocked"])==14 and not start["real_player_bound"],"HEAD"): return
    var button: BaseButton=main.get("quick_buttons").get("idJianJi") as BaseButton
    if button==null: button=main.get("button_nodes").get("idJianJi") as BaseButton
    if button!=null and not button.disabled: button.pressed.emit()
    var roster: Control=main.get("native_page_layer") as Control
    if not check(is_instance_valid(roster) and roster.find_child("CardInstance_"+str(iid),true,false)!=null,"ROSTER_ENTRY"): return
    if not check(tap(roster.find_child("CardInstance_"+str(iid),true,false),"idSprite"),"DETAIL_ENTRY"): return
    var detail: Control=roster.get("_owned_detail") as Control
    if not check(is_instance_valid(detail) and detail.has_method("marriage_report93"),"DETAIL_NATIVE"): return
    if mode!="REOPEN":
        var before: Dictionary=head();var detail_report: Dictionary=report(detail)
        if not check(detail_report.get("ok",false) and detail_report["cfg"]==int(row["main"]) and detail_report["button"] and detail_report["hearts"]==(8 if wedding else 0) and detail_report["flower"]==wedding and not detail_report["ring"],"BEFORE_SIGN",detail_report): return
        if not check(label_text(detail,"idMarriageText")==("结 婚" if wedding else "订 婚"),"ENTRY_TEXT"): return
        if not check(tap(detail,"MarriageInput93"),"MARRY_ENTRY"): return
        var modal: Control=roster.get("_marry93_page") as Control
        if not check(is_instance_valid(modal) and report(modal)["missing"].is_empty() and report(modal)["spec"]["recipe_id"]==row["recipe_id"],"NATIVE_MODAL"): return
        if not check(tap(modal,"idCancel") and roster.get("_marry93_page")==null and unchanged(before),"CANCEL_UNCHANGED"): return
        if not check(tap(detail,"MarriageInput93"),"REOPEN_MODAL"): return
        modal=roster.get("_marry93_page") as Control
        if not check(is_instance_valid(modal) and not disabled(modal,"idYes"),"READY"): return
        var panel: Control=modal.get_node("MarriagePanel") as Control
        if not check(panel.position==Vector2(70,369) and panel.size==Vector2(500,400) and (panel.get_node("idYes") as Control).scale==Vector2(0.8,0.8),"GEOMETRY"): return
        var keys: Array=row["items"].keys();keys.sort()
        for i in range(2):
            var cell: Node=panel.get_node("idItem"+str(i+1))
            if not check(int(cell.get_meta("item_id"))==int(keys[i]) and int(cell.get_meta("owned"))==1 and int(cell.get_meta("required"))==1 and font_ok(cell,"idNum") and font_ok(cell,"idSecondNum"),"MATERIAL_"+str(i+1)): return
        if not check(await shot("Marry_Before"),"BEFORE_SHOT"): return
        if not check(tap(modal,"idYes"),"TOUCH"): return
        var pending: Dictionary=report(modal)["intent"]
        if not check(pending.get("request_code")==1164 and pending.get("dest")==122 and same(pending.get("packet"),step["op"]["wire"]["packet"]),"NATIVE_1164",pending): return
        var ticket: String=str(pending["ticket"])
        if mode=="COMMIT":
            if not check(not modal.call("accept_marry93",ticket,1164,122,1,{}).get("ok",false) and unchanged(before),"BAD_ACK"): return
        var ack: Dictionary=modal.call("accept_marry93",ticket,1164,122,1,null)
        if not check(ack.get("published",false) and int(head()["generation"])==int(spec["end"]) and roster.get("_marry93_page")==null,"COMMIT",ack.get("reason")): return
        detail=roster.get("_owned_detail") as Control
        if not check(is_instance_valid(detail) and detail.has_method("marriage_report93"),"REFRESH_DETAIL"): return
    var post: Dictionary=report(detail)
    if not check(post.get("ok",false) and post["cfg"]==int(row["target"]) and post["hearts"]==0 and not post["button"] and not post["flower"] and not post["ring"] and post["flower_bg"]==(not wedding) and post["ring_bg"]==wedding,"AFTER_SIGN",post): return
    if mode!="REOPEN":
        if not check(await shot("Marry_After"),"AFTER_SHOT"): return
    var current: Dictionary=card_row(iid);var h: Dictionary=head()
    if not check(int(current.get("m_card_id",0))==int(row["target"]) and int(current["m_level"])==2 and int(current["m_exp"])==0,"FINAL_CARD"): return
    if not check(same(attr_vec(iid),step["attrs"]) and same(attr_vec(901),[2820,708,404]),"MASTER_ATTR",attr_vec(iid)): return
    if not check(int(h["state"]["resources"]["m_money"])==2542 and main.get("_a5_ui_account")==account and account.get("_store")==store,"SAME_OWNER"): return
    print("93D6B_WITNESS "+JSON.stringify({"generation":int(h["generation"]),"state":h["state"],"token":h["token"],"attrs":attr_vec(iid)}))
    print("93D6B_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14");finish(0)
