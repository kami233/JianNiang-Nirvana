extends SceneTree
var main: Node
var account: RefCounted
var store: RefCounted
var done: bool=false
var count: int=0
var mode: String
func _initialize() -> void:
    create_timer(180.0,true,false,true).timeout.connect(func():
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
        push_error("93D6T5B3B_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T5B3B_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func page() -> Control: return main.get("native_page_layer") as Control
func node_button(p: Node,id: String) -> BaseButton: return p.find_child(id,true,false) as BaseButton
func tap(p: Node,id: String) -> bool:
    var b: BaseButton=node_button(p,id)
    if b==null or b.disabled: return false
    b.pressed.emit();return true
func entry() -> bool:
    var b: BaseButton=main.get("quick_buttons").get("idZhenXing") as BaseButton
    if b==null: b=main.get("button_nodes").get("idZhenXing") as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit();return is_instance_valid(page())
func select_cell(i: int) -> bool:
    var c: Node=page().find_child("FormCell_"+str(i),true,false)
    return c!=null and tap(c,"idSprite")
func growth() -> Control: return page().get("_t5b3b_evolve_page") as Control
func rep() -> Dictionary: return growth().call("evolve_report93")
func raw_card(iid: int) -> Dictionary:
    for c in head()["state"]["cards"]:
        if int(c["m_card_inst_id"])==iid: return c
    return {}
func attrs() -> Dictionary:
    var p: Dictionary=account.call("attributes",902)
    return {"hp":int(p.get("hp",0)),"att":int(p.get("att",0)),"def":int(p.get("def",0))}
func power_ok(expected: int) -> bool:
    var d: Dictionary=page().call("relation_power_report93")
    var l: Label=page().find_child("idZhandouli",true,false) as Label
    print("93D6T5B3B_PAGE "+JSON.stringify(d))
    return int(d.get("iid",0))==902 and int(d.get("generation",0))==int(head()["generation"]) and d.get("token","")==head()["token"] and int(d.get("power",0))==expected and l!=null and l.text==str(expected)
func _run() -> void:
    mode=OS.get_environment("JN_O13_T5B3B_MODE")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var h: Dictionary=head()
    if not check(int(h["generation"])==(211 if mode=="COMMIT" else 213) and store.call("t5b3b_scope") and not account.call("support93_ui_scope"),"HEAD"): return
    if mode=="COMMIT":
        if not check(same(attrs(),{"hp":4880,"att":4311,"def":1623}) and account.call("t5b3b_entry",902) and not account.call("t5b3b_entry",901),"BASE"): return
        var spec: Dictionary=account.call("growth93_d4_spec",902)
        if not check(int(spec.get("recipe_id",0))==10030 and int(spec["target"])==151102102 and int(spec["material_cfg"])==151102002 and int(spec["money"])==3000 and int(spec["main_level"])==1 and int(spec["material_level"])==1,"SOURCE_RECIPE"): return
        if not check(entry() and select_cell(0) and power_ok(952),"FORM_ENTRY"): return
        if not check(tap(page(),"idTupo") and is_instance_valid(growth()) and rep()["quote"].is_empty() and rep()["missing"].is_empty() and node_button(growth(),"idCardUpgrade").disabled,"NO_STOCK_PAGE"): return
        if not check(tap(growth(),"idWinClose") and not is_instance_valid(growth()) and same(h,head()),"CANCEL_NO_WRITE"): return
        var r: Dictionary=account.call("growth93_d4_provision_test","A10B_T5B3B_STOCK_211",211,str(h["token"]))
        if not check(r.get("published",false) and int(head()["generation"])==212 and not raw_card(13005).is_empty(),"STOCK"): return
        if not check(page().call("_refresh_account",902) and tap(page(),"idTupo") and is_instance_valid(growth()) and rep()["missing"].is_empty(),"NATIVE_ENTRY"): return
        h=head()
        if not check(same(rep()["candidates"],[13005]) and int(rep()["quote"].get("recipe_id",0))==10030,"QUOTE"): return
        var packet: Dictionary=store.call("t5b3b_packet")
        var bad_packet: Dictionary=packet.duplicate(true);bad_packet["m_make_item"]["m_recipe_id"]=10031
        if not check(account.call("growth93_d4_quote",bad_packet,212,str(h["token"])).is_empty() and account.call("growth93_d4_quote",packet,211,str(h["token"])).is_empty() and account.call("growth93_d4_quote",packet,212,"stale").is_empty(),"PACKET_FENCE"): return
        if not check(tap(growth(),"idItem1") and is_instance_valid(growth().get("picker93")),"PICKER"): return
        var picker: Control=growth().get("picker93") as Control
        var cell: Node=picker.find_child("CardInstance_13005",true,false)
        if not check(cell!=null and tap(cell,"idRowTap") and int(rep()["selected"])==13005 and same(h,head()),"SELECT"): return
        if not check(tap(growth(),"idCardUpgrade") and not rep()["request"].is_empty() and same(h,head()),"ISSUE"): return
        var ticket: String=str(rep()["request"]["ticket"])
        if not check(account.call("growth93_d4_issue",packet,212,str(h["token"])).is_empty() and same(h,head()),"BUSY"): return
        var bad: Dictionary=growth().call("accept_evolve93",ticket+"bad",1164,122,1,null)
        if not check(not bad.get("published",false) and same(h,head()),"WRONG_TICKET"): return
        bad=growth().call("accept_evolve93",ticket,1164,122,1,{})
        if not check(not bad.get("published",false) and same(h,head()),"WRONG_BODY"): return
        bad=growth().call("accept_evolve93",ticket,1164,122,2,null)
        if not check(not bad.get("published",false) and same(h,head()) and rep()["request"].is_empty(),"NG_NO_WRITE"): return
        if not check(tap(growth(),"idCardUpgrade") and not rep()["request"].is_empty(),"REISSUE"): return
        ticket=str(rep()["request"]["ticket"])
        r=growth().call("accept_evolve93",ticket,1164,122,1,null)
        if not check(r.get("published",false) and int(head()["generation"])==213 and rep()["published"],"COMMIT"): return
        if not check(int(raw_card(902)["m_card_id"])==151102102 and int(raw_card(902)["m_level"])==4 and raw_card(13005).is_empty() and same(h["state"]["forms"],head()["state"]["forms"]) and int(head()["state"]["resources"]["m_money"])==1742,"ASSETS"): return
        if not check(is_instance_valid(growth().get("result93")) and tap(growth(),"idGetPrize"),"RESULT"): return
        bad=account.call("growth93_d4_accept",ticket,1164,122,1,null)
        if not check(not bad.get("published",false) and int(head()["generation"])==213,"LATE"): return
        if not check(same(attrs(),{"hp":5638,"att":4692,"def":1822}),"GROWN_ATTR"): return
        if not check(tap(growth(),"idWinClose") and not is_instance_valid(growth()) and power_ok(1041),"RETURN"): return
    else:
        if not check(int(raw_card(902)["m_card_id"])==151102102 and int(raw_card(902)["m_level"])==4 and raw_card(13005).is_empty(),"DISK_CARD"): return
        if not check(same(attrs(),{"hp":5638,"att":4692,"def":1822}) and int(h["state"]["resources"]["m_money"])==1742,"DISK_ATTR"): return
        if not check(entry() and select_cell(0) and power_ok(1041),"DISK_FORM"): return
        if not check(not account.call("t5b3b_entry",902) and same(h,head()),"DISK_FENCE"): return
    print("93D6T5B3B_PASS mode="+mode+" checks="+str(count));finish(0)
