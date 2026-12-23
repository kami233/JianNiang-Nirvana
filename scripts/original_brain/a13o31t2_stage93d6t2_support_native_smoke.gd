extends SceneTree
var main: Node
var account: RefCounted
var store: RefCounted
var count: int=0
var done: bool=false
var mode: String
func _initialize() -> void:
    create_timer(210.0,true,false,true).timeout.connect(func():
        if not done: finish(3))
    call_deferred("_run")
func finish(code: int) -> void:
    if done: return
    done=true
    if is_instance_valid(main):
        main.call("_close_native_page")
        if main.get("_a5_ui_account")!=null and not main.call("detach_a5_test_ui"): code=2
        main.queue_free()
    quit(code)
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T2_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T2_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func attrs(iid: int) -> Dictionary: return account.call("ui_attributes",iid)
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func page() -> Control: return main.get("native_page_layer") as Control
func queue() -> Control: return page().get("_queue") as Control if is_instance_valid(page()) else null
func picker() -> Control: return page().get("_member_page") as Control if is_instance_valid(page()) else null
func button(n: Node,id: String) -> BaseButton:
    return n.find_child(id,true,false) as BaseButton if is_instance_valid(n) else null
func tap(n: Node,id: String) -> bool:
    var b: BaseButton=button(n,id)
    if not is_instance_valid(b) or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit();return true
func entry() -> bool:
    if is_instance_valid(page()): return false
    var b: BaseButton=main.get("quick_buttons").get("idZhenXing") as BaseButton
    if b==null: b=main.get("button_nodes").get("idZhenXing") as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit();return is_instance_valid(page())
func open_queue() -> bool:
    if not tap(page(),"idListBtn"): return false
    await create_timer(0.26).timeout;await process_frame
    return is_instance_valid(queue()) and bool(queue().get("_ready_input"))
func close_queue() -> bool:
    if not tap(page(),"idClose"): return false
    await create_timer(0.26).timeout;await process_frame
    return not is_instance_valid(queue()) and is_instance_valid(page())
func close_page() -> void:
    main.call("_close_native_page");await process_frame;await process_frame
func support_view(wanted: int) -> bool:
    var q: Control=queue()
    if not is_instance_valid(q) or not q.call("is_support"): return false
    var r: Dictionary=q.call("report")
    if not same(r.get("slot_iids",[]),[wanted,0,0,0,0,0]) or not r.get("missing",[]).is_empty(): return false
    for i in range(1,7):
        var c: Control=q.call("_cell",i-1) as Control
        if c==null or not c.visible: return false
        if (c.get_node_or_null("idOpenLevel")!=null)!=(i>1): return false
    var a: Label=q.find_child("idAttAdd",true,false) as Label
    var d: Label=q.find_child("idDefAdd",true,false) as Label
    return a!=null and d!=null and a.text==("+1850" if wanted else "+0") and d.text==("+341" if wanted else "+0")
func main_attr(wanted: bool) -> bool:
    var a: Dictionary=attrs(901);var d: Dictionary=attrs(902);var m: Dictionary=attrs(935)
    print("93D6T2_ATTR "+JSON.stringify({"901":a,"902":d,"935":m}))
    return a.get("ok",false) and d.get("ok",false) and m.get("ok",false) and a["hp"]==2820 and d["hp"]==4289 and a["att"]==(2528 if wanted else 678) and d["att"]==(4017 if wanted else 2167) and a["def"]==(723 if wanted else 382) and d["def"]==(1431 if wanted else 1090) and m["att"]==18500 and m["def"]==2275
func click_row(iid: int) -> bool:
    var p: Control=picker()
    if not is_instance_valid(p): return false
    return tap(p.find_child("CardInstance_"+str(iid),true,false),"idRowTap")
func list_ok(wanted: bool) -> bool:
    var p: Control=picker()
    if not is_instance_valid(p): return false
    var r: Dictionary=p.call("report")
    print("93D6T2_PICKER "+JSON.stringify(r))
    return p.get("_member_form")==8 and r["missing"].is_empty() and r["rows"].size()==6 and r["enabled"]==[935] and same(r["draft"],[935] if wanted else []) and r["footer"].size()==6 and r["go_disabled"]
func shot(stem: String) -> bool:
    var dst: String=OS.get_environment("JN_O13_STAGE93D6T2_SHOTS")
    if dst.is_empty(): return true
    await process_frame;await RenderingServer.frame_post_draw
    return root.get_texture().get_image().save_png(dst.path_join(stem+".png"))==OK
func _run() -> void:
    mode=OS.get_environment("JN_O13_STAGE93D6T2_MODE")
    if not check(mode in ["ADD","REMOVE","REOPEN"],"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    if not check(store.call("support93_t1_scope") and not head()["real_player_bound"] and head()["master_blocked"]==14 and int(head()["generation"])==int({"ADD":203,"REMOVE":205,"REOPEN":206}[mode]),"HEAD_SCOPE"): return
    if mode=="ADD":
        var pre: Dictionary=head()
        var low_ok: bool=entry()
        if low_ok: low_ok=await open_queue()
        if low_ok: low_ok=tap(queue(),"idBtnFriend")
        if not check(low_ok,"LOW_LEVEL_ENTRY"): return
        if not check(button(queue(),"idBtnChange").disabled and not account.call("support93_ui_scope") and same(pre,head()),"LV23_FENCE"): return
        if not check(await close_queue(),"LOW_LEVEL_CLOSE"): return
        await close_page()
        if not check(account.call("support93_provision",203,str(pre["token"])).get("published",false) and int(head()["generation"])==204,"PROVISION"): return
    var before: Dictionary=head()
    var already: bool=mode=="REMOVE"
    if not check(entry(),"FORMMAIN_ENTRY"): return
    if not check(await open_queue(),"QUEUE_ENTRY"): return
    if not check(not queue().call("is_support") and not button(queue(),"idBtnChange").disabled,"MAIN_ENTRY_PRESERVED"): return
    if not check(tap(queue(),"idBtnFriend") and support_view(935 if already else 0),"SUPPORT_SOURCE_VIEW"): return
    if not check(main_attr(already),"BASE_ATTR"): return
    if mode!="REOPEN":
        if not check(tap(queue(),"idBtnChange") and list_ok(already),"NATIVE_PICKER"): return
        if not check(click_row(935) and not button(picker(),"idGo").disabled and same(before,head()),"DRAFT_ONLY"): return
        if not check(tap(picker(),"idWinClose") and not is_instance_valid(picker()) and same(before,head()),"CANCEL_NO_WRITE"): return
        var slot: Control=queue().call("_cell",0) as Control
        if not check(tap(slot,"idTap") and list_ok(already),"SLOT_PICKER"): return
        if not check(click_row(935) and not button(picker(),"idGo").disabled,"DRAFT_REOPEN"): return
        if not check(await shot("SupportMemberPicker"),"PICKER_SHOT"): return
        if not check(tap(picker(),"idGo") and not is_instance_valid(picker()) and int(head()["generation"])==(206 if already else 205),"NATIVE_1054_COMMIT"): return
        if not check(support_view(0 if already else 935) and main_attr(not already),"QUEUE_REFRESH"): return
        if not check(await shot("SupportFormation"),"QUEUE_SHOT"): return
    else:
        if not check(button(queue(),"idBtnChange").disabled and same(before,head()),"FINAL_WRITE_FENCE"): return
    if not check(tap(queue(),"idBtnMain") and not queue().call("is_support"),"RETURN_MAIN_QUEUE"): return
    if not check(await close_queue(),"RETURN_FORMMAIN"): return
    var want: int=935 if mode=="ADD" else 0
    var r: Dictionary=page().call("report")
    if not check(r.get("display_ids",[]).size()==6 and int(r["display_ids"][5])==want and int(r["generation"])==int(head()["generation"]),"FORMMAIN_REFRESH"): return
    if not check(tap(page().find_child("FormCell_1",true,false),"idSprite") and int(page().call("report")["selected"])==901 and (page().find_child("idValueAtt",true,false) as Label).text==("攻击: 2528" if want else "攻击: 678"),"MAIN_ATTR_LABEL"): return
    if mode=="ADD":
        if not check(tap(page().find_child("FormCell_5",true,false),"idSprite") and int(page().call("report")["selected"])==935 and page().call("report")["slots"].is_empty() and page().call("report")["missing"].is_empty(),"MAGIC_ZERO_SLOTS"): return
        if not check(await shot("SupportMagicCard"),"MAGIC_SHOT"): return
    if not check(store.call("valid_state",head()["state"]) and main.get("_a5_ui_account")==account and not head()["real_player_bound"] and head()["master_blocked"]==14,"OWNER_FENCE"): return
    print("93D6T2_PASS mode="+mode+" checks="+str(count));finish(0)
