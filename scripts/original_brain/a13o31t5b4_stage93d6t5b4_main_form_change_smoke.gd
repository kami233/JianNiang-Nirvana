extends SceneTree
var main: Node
var account: RefCounted
var store: RefCounted
var done: bool=false
var count: int=0
var mode: String=""
func _initialize() -> void:
    create_timer(300.0,true,false,true).timeout.connect(func():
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
        push_error("93D6T5B4_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T5B4_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func page() -> Control: return main.get("native_page_layer") as Control
func button(p: Node,id: String) -> BaseButton:
    return p.find_child(id,true,false) as BaseButton if is_instance_valid(p) else null
func tap(p: Node,id: String) -> bool:
    var b: BaseButton=button(p,id)
    if b==null or b.disabled: return false
    b.pressed.emit();return true
func entry() -> bool:
    var b: BaseButton=main.get("quick_buttons").get("idZhenXing") as BaseButton
    if b==null: b=main.get("button_nodes").get("idZhenXing") as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit();return is_instance_valid(page())
func picker() -> Control: return page().get("_member_page") as Control
func open_picker() -> bool:
    return tap(page(),"idBtnForm") and is_instance_valid(picker())
func toggle(iid: int) -> bool:
    var cells: Dictionary=picker().get("_cells")
    if not cells.has(iid): return false
    return tap(cells[iid],"idRowTap")
func raw_card(iid: int) -> Dictionary:
    for c in head()["state"]["cards"]:
        if int(c["m_card_inst_id"])==iid: return c
    return {}
func forms_ok(wanted: Array) -> bool:
    var forms: Array=head()["state"]["forms"]
    return same(forms[0]["m_slots"],wanted) and same(forms[1]["m_slots"],[{"m_pos":0,"m_card_inst_id":935}])
func assets_same(before: Dictionary) -> bool:
    var after: Dictionary=head()["state"]
    for k in before:
        if k!="forms" and not same(before[k],after.get(k)): return false
    return true
func power_ok(iid: int,expected: int) -> bool:
    var d: Dictionary=page().call("relation_power_report93")
    var l: Label=page().find_child("idZhandouli",true,false) as Label
    print("93D6T5B4_PAGE "+JSON.stringify(d))
    return int(d.get("iid",0))==iid and int(d.get("generation",0))==int(head()["generation"]) and d.get("token","")==head()["token"] and int(d.get("power",0))==expected and l!=null and l.text==str(expected)
func _run() -> void:
    mode=OS.get_environment("JN_O13_T5B4_MODE")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND_UI"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var h: Dictionary=head()
    if not check(store.call("t5b4_scope") and store.call("t5b4_anchor_ok") and not account.call("support93_ui_scope") and account.call("support93_ui_read_scope") and not h.get("real_player_bound",true) and int(h.get("master_blocked",0))==14,"SCOPE"): return
    if not check(int(h["generation"])==(269 if mode=="COMMIT" else 271),"HEAD"): return
    var slots: Array=[{"m_pos":0,"m_card_inst_id":902},{"m_pos":2,"m_card_inst_id":901 if mode=="COMMIT" else 904}]
    if not check(forms_ok(slots) and int(raw_card(902)["m_card_id"])==151102922 and raw_card(901)["m_slots"].size()==3,"BASE"): return
    if not check(entry() and power_ok(902,12008),"FORM_ENTRY"): return
    var shown: Dictionary=page().call("report")
    if not check(same(shown["display_ids"],[902,901 if mode=="COMMIT" else 904,0,0,0,935]),"DISPLAY"): return
    if mode=="REOPEN":
        if not check(tap(page().find_child("FormCell_1",true,false),"idSprite") and power_ok(904,352),"NEW_MEMBER_POWER"): return
        var terminal: BaseButton=button(page(),"idBtnForm")
        if not check(terminal!=null and terminal.disabled and not account.call("t5b4_member_entry") and same(h,head()),"TERMINAL"): return
        print("93D6T5B4_PASS mode="+mode+" checks="+str(count));finish(0);return
    var c: Dictionary=account.call("candidates",0,269,h["token"])
    if not check(same(c["selected"],[902,901]) and int(c["limit"])==5,"CANDIDATES"): return
    if not check(account.call("member_ops",[902,904],269,h["token"]).is_empty() and account.call("member_ops",[902],269,"bad_token").is_empty(),"WRONG_SELECTION_TOKEN"): return
    if not check(not store.call("commit","A10B_MEMBER_269",[],269,h["token"]).get("ok",false) and same(h,head()),"WRITE_FENCE"): return
    if not check(open_picker(),"CANCEL_ENTRY"): return
    if not check(toggle(901) and same(picker().call("report")["draft"],[902]),"CANCEL_DRAFT"): return
    if not check(tap(picker(),"idWinClose") and not is_instance_valid(picker()) and same(h,head()),"CANCEL_NO_WRITE"): return
    if not check(open_picker() and toggle(901) and same(picker().call("report")["draft"],[902]),"REMOVE_DRAFT"): return
    if not check(tap(picker(),"idGo") and not is_instance_valid(picker()) and int(head()["generation"])==270,"REMOVE_COMMIT"): return
    if not check(forms_ok([{"m_pos":0,"m_card_inst_id":902}]) and assets_same(h["state"]),"REMOVE_ASSETS"): return
    if not check(power_ok(902,12008) and same(page().call("report")["display_ids"],[902,0,0,0,0,935]),"REMOVE_RETURN"): return
    var h2: Dictionary=head()
    var packet: Array=account.call("member_ops",[902,904],270,h2["token"])
    if not check(packet.size()==1 and same(packet[0]["wire"]["body"],{"m_form":{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":902},{"m_pos":2,"m_card_inst_id":904}]}}),"ORIGINAL_REPAIR"): return
    if not check(open_picker() and toggle(904) and same(picker().call("report")["draft"],[902,904]),"ADD_DRAFT"): return
    if not check(tap(picker(),"idGo") and not is_instance_valid(picker()) and int(head()["generation"])==271,"ADD_COMMIT"): return
    if not check(forms_ok([{"m_pos":0,"m_card_inst_id":902},{"m_pos":2,"m_card_inst_id":904}]) and assets_same(h["state"]),"ADD_ASSETS"): return
    if not check(power_ok(902,12008) and same(page().call("report")["display_ids"],[902,904,0,0,0,935]),"ADD_RETURN"): return
    if not check(tap(page().find_child("FormCell_1",true,false),"idSprite") and power_ok(904,352),"NEW_MEMBER_POWER"): return
    var final: Dictionary=head()
    if not check(not account.call("t5b4_member_entry") and account.call("member_ops",[902],271,final["token"]).is_empty() and not account.call("support93_ui_scope"),"TERMINAL_FENCE"): return
    print("93D6T5B4_PASS mode="+mode+" checks="+str(count));finish(0)
