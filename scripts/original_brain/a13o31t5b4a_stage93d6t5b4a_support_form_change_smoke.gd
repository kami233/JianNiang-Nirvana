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
        push_error("93D6T5B4A_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T5B4A_CHECK_PASS "+tag);return true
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
    var a: Dictionary=attrs(904);var d: Dictionary=attrs(902)
    print("93D6T5B4A_ATTR "+JSON.stringify({"904":a,"902":d}))
    return a.get("ok",false) and d.get("ok",false) and a["hp"]==597 and d["hp"]==153455 and a["att"]==(2151 if wanted else 301) and d["att"]==(79134 if wanted else 77284) and a["def"]==(491 if wanted else 150) and d["def"]==(46244 if wanted else 45903)
func power_ok(iid: int,cap: int) -> bool:
    var d: Dictionary=page().call("relation_power_report93")
    var l: Label=page().find_child("idZhandouli",true,false) as Label
    print("93D6T5B4A_PAGE "+JSON.stringify(d))
    return int(d.get("iid",0))==iid and int(d.get("generation",0))==int(head()["generation"]) and d.get("token","")==head()["token"] and int(d.get("power",0))==cap and l!=null and l.text==str(cap)
func click_row() -> bool:
    return tap(picker().get("_cells").get(935),"idRowTap")
func list_ok(wanted: bool) -> bool:
    var r: Dictionary=picker().call("report")
    print("93D6T5B4A_PICKER "+JSON.stringify(r))
    return picker().get("_member_form")==8 and r["missing"].is_empty() and same(r["enabled"],[935]) and same(r["draft"],[935] if wanted else []) and r["go_disabled"]
func assets_ok(before: Dictionary,wanted: bool) -> bool:
    var after: Dictionary=head()["state"]
    for k in before:
        if k!="forms" and not same(before[k],after.get(k)): return false
    return same(before["forms"][0],after["forms"][0]) and same(after["forms"][1]["m_slots"],[{"m_pos":0,"m_card_inst_id":935}] if wanted else [])
func _run() -> void:
    mode=OS.get_environment("JN_O13_T5B4A_MODE")
    if not check(mode in ["REMOVE","ADD","REOPEN"],"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND_UI"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var before: Dictionary=head();var gen: int=int(before["generation"]);var already: bool=mode!="ADD"
    if not check(store.call("t5b4a_scope") and store.call("t5b4a_anchor_ok") and not account.call("t5b4_member_entry") and account.call("support93_ui_read_scope") and account.call("support93_ui_scope")== (mode!="REOPEN") and not before["real_player_bound"] and before["master_blocked"]==14 and gen==int({"REMOVE":271,"ADD":272,"REOPEN":273}[mode]),"HEAD_SCOPE"): return
    if not check(assets_ok(before["state"],already) and main_attr(already),"BASE_ATTR"): return
    if not check(entry() and power_ok(902,12008 if already else 11887),"FORMMAIN_ENTRY"): return
    if not check(await open_queue(),"QUEUE_ENTRY"): return
    if not check(tap(queue(),"idBtnFriend") and support_view(935 if already else 0),"SUPPORT_VIEW"): return
    if mode!="REOPEN":
        if not check(not store.call("commit","A10B_MEMBER_"+str(gen),[],gen,before["token"]).get("ok",false) and account.call("member_ops",[902],gen,before["token"]).is_empty() and same(before,head()),"OLD_WRITE_FENCE"): return
        if not check(not account.call("support93_ui_preview",[901],gen,before["token"]) and not account.call("support93_ui_preview",[] if already else [935],gen,"bad") and same(before,head()),"PREVIEW_FENCE"): return
        if not check(tap(queue(),"idBtnChange") and list_ok(already),"NATIVE_PICKER"): return
        if not check(click_row() and not button(picker(),"idGo").disabled and same(before,head()),"DRAFT_ONLY"): return
        if not check(tap(picker(),"idWinClose") and not is_instance_valid(picker()) and same(before,head()),"CANCEL_NO_WRITE"): return
        var slot: Control=queue().call("_cell",0) as Control
        if not check(tap(slot,"idTap") and list_ok(already) and click_row(),"SLOT_PICKER"): return
        if not check(tap(picker(),"idGo") and not is_instance_valid(picker()) and int(head()["generation"])==gen+1,"NATIVE_1054_COMMIT"): return
        if not check(assets_ok(before["state"],not already) and support_view(0 if already else 935) and main_attr(not already),"QUEUE_REFRESH"): return
    else:
        if not check(button(queue(),"idBtnChange").disabled and not account.call("support93_ui_preview",[],gen,before["token"]) and same(before,head()),"TERMINAL_FENCE"): return
    var wanted: bool=mode!="REMOVE"
    if not check(tap(queue(),"idBtnMain") and not queue().call("is_support"),"RETURN_MAIN_QUEUE"): return
    if not check(await close_queue(),"RETURN_FORMMAIN"): return
    if not check(same(page().call("report")["display_ids"],[902,904,0,0,0,935 if wanted else 0]) and power_ok(902,12008 if wanted else 11887),"FORMMAIN_REFRESH"): return
    if not check(tap(page().find_child("FormCell_1",true,false),"idSprite") and power_ok(904,352 if wanted else 138),"MAIN_POWER"): return
    if not check(store.call("valid_state",head()["state"]) and assets_ok(before["state"],wanted) and main.get("_a5_ui_account")==account,"OWNER_FENCE"): return
    print("93D6T5B4A_PASS mode="+mode+" checks="+str(count));finish(0)
