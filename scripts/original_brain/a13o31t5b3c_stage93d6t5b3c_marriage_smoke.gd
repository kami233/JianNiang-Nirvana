extends SceneTree
var main: Node
var account: RefCounted
var store: RefCounted
var done: bool=false
var count: int=0
var mode: String
func _initialize() -> void:
    create_timer(1500.0,true,false,true).timeout.connect(func():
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
        push_error("93D6T5B3C_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T5B3C_CHECK_PASS "+tag);return true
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
    print("93D6T5B3C_PAGE "+JSON.stringify(d))
    return int(d.get("iid",0))==902 and int(d.get("generation",0))==int(head()["generation"]) and d.get("token","")==head()["token"] and int(d.get("power",0))==expected and l!=null and l.text==str(expected)
func step_check(ok: bool,tag: String,recipe: int) -> bool:
    return check(ok,tag+"_"+str(recipe))
func _run() -> void:
    mode=OS.get_environment("JN_O13_T5B3C_MODE")
    if not check(mode in ["COMMIT_A","COMMIT_B","REOPEN"],"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var h: Dictionary=head()
    var first: int=213 if mode=="COMMIT_A" else (231 if mode=="COMMIT_B" else 251)
    var last: int=231 if mode=="COMMIT_A" else 251
    var start_cid: int=151102102 if mode=="COMMIT_A" else (151102012 if mode=="COMMIT_B" else 151102022)
    var start_power: int=1041 if mode=="COMMIT_A" else (1556 if mode=="COMMIT_B" else 4367)
    if not check(int(h["generation"])==first and store.call("t5b3c_scope") and account.call("t5b3c_read_scope") and not account.call("support93_ui_scope"),"HEAD"): return
    if not check(int(raw_card(902)["m_card_id"])==start_cid and int(raw_card(902)["m_level"])==4 and int(h["state"]["resources"]["m_money"])==1742,"BASE"): return
    if not check(entry() and select_cell(0) and power_ok(start_power),"FORM_ENTRY"): return
    if mode=="REOPEN":
        if not check(same(attrs(),{"hp":41949,"att":22981,"def":12893}) and same(h,head()) and not account.call("t5b3b_entry",902),"TERMINAL"): return
        print("93D6T5B3C_PASS mode="+mode+" checks="+str(count));finish(0);return
    for gen in range(first,last,2):
        h=head()
        var step: Dictionary=store.call("t5b3c_step",gen)
        var recipe: int=int(step["recipe"]);var mid: int=int(step["material"]);var is_marry: bool=step["kind"]!="evolve"
        var spec: Dictionary=account.call("growth93_d4_spec",902)
        if not step_check(int(h["generation"])==gen and account.call("t5b3b_entry",902) and not account.call("t5b3b_entry",901) and int(raw_card(902)["m_card_id"])==int(step["main_cfg"]) and int(spec.get("recipe_id",0))==recipe and int(spec.get("target",0))==int(step["target"]) and spec.get("kind")==step["kind"] and int(spec.get("money",-1))==int(step["stock"]["money"]) and same(spec.get("items"),step["stock"]["items"]),"SPEC",recipe): return
        var button: BaseButton=node_button(page(),"idTupo")
        var caption: String="订 婚" if step["kind"]=="engagement" else ("结 婚" if step["kind"]=="wedding" else "突 破")
        if not step_check(button!=null and not button.disabled and button.get_meta("source_route","")==("CardMarry" if is_marry else "CardUpgrade") and (button.get_node("idText") as Label).text==caption and account.call("growth93_d4_quote",step["packet"],gen,str(h["token"])).is_empty(),"ENTRY",recipe): return
        var r: Dictionary=account.call("growth93_d4_provision_test",step["stock"]["wire"]["tx_id"],gen,str(h["token"]))
        if not step_check(r.get("published",false) and int(head()["generation"])==gen+1 and same(h["state"]["forms"],head()["state"]["forms"]),"STOCK",recipe): return
        h=head()
        var bad_packet: Dictionary=step["packet"].duplicate(true);bad_packet["m_make_item"]["m_recipe_id"]=recipe+1
        if not step_check(account.call("growth93_d4_quote",bad_packet,gen+1,str(h["token"])).is_empty() and account.call("growth93_d4_quote",step["packet"],gen+1,"stale").is_empty() and not account.call("growth93_d4_quote",step["packet"],gen+1,str(h["token"])).is_empty(),"QUOTE",recipe): return
        if not step_check(page().call("_refresh_account",902) and tap(page(),"idTupo") and is_instance_valid(growth()),"NATIVE",recipe): return
        var v: Control=growth();var ticket: String=""
        if is_marry:
            var mr: Dictionary=v.call("marriage_report93")
            if not step_check(mr["missing"].is_empty() and mr["spec"]["kind"]==step["kind"] and int(mr["iid"])==902 and tap(v,"idYes"),"SELECT",recipe): return
            ticket=str(v.call("marriage_report93")["intent"].get("ticket",""))
        else:
            if not step_check(rep()["missing"].is_empty() and same(rep()["candidates"],[mid]) and tap(v,"idItem1"),"SELECT",recipe): return
            var picker: Control=v.get("picker93") as Control
            var cell: Node=picker.find_child("CardInstance_"+str(mid),true,false) if is_instance_valid(picker) else null
            if cell==null or not tap(cell,"idRowTap") or int(rep()["selected"])!=mid or not tap(v,"idCardUpgrade"):
                check(false,"PICKER_"+str(recipe));return
            ticket=str(rep()["request"].get("ticket",""))
        if not step_check(not ticket.is_empty() and same(h,head()) and account.call("growth93_d4_issue",step["packet"],gen+1,str(h["token"])).is_empty(),"ISSUE",recipe): return
        var method: String="accept_marry93" if is_marry else "accept_evolve93"
        var bad: Dictionary=v.call(method,ticket+"bad",1164,122,1,null)
        if not step_check(not bad.get("published",false) and same(h,head()),"CORRELATION",recipe): return
        r=v.call(method,ticket,1164,122,1,null)
        if not step_check(r.get("published",false) and int(head()["generation"])==gen+2 and int(raw_card(902)["m_card_id"])==int(step["target"]) and int(raw_card(902)["m_level"])==4,"COMMIT",recipe): return
        if not step_check((mid==0 or raw_card(mid).is_empty()) and same(h["state"]["forms"],head()["state"]["forms"]) and int(head()["state"]["resources"]["m_money"])==1742 and same(attrs(),step["attr"]),"ASSETS_ATTR",recipe): return
        if not is_marry:
            if not is_instance_valid(v.get("result93")) or not tap(v,"idGetPrize") or not tap(v,"idWinClose"):
                check(false,"RESULT_"+str(recipe));return
        if not step_check(not is_instance_valid(growth()) and power_ok(int(step["power"])),"RETURN",recipe): return
        bad=account.call("growth93_d4_accept",ticket,1164,122,1,null)
        if not step_check(not bad.get("published",false) and int(head()["generation"])==gen+2,"LATE",recipe): return
        print("93D6T5B3C_STEP "+JSON.stringify({"recipe":recipe,"kind":step["kind"],"generation":gen+2,"card_id":int(raw_card(902)["m_card_id"]),"attributes":attrs(),"power":step["power"]}))
        await process_frame
    if not check(int(head()["generation"])==last and (account.call("t5b3b_entry",902) if last==231 else not account.call("t5b3b_entry",902)),"END"): return
    print("93D6T5B3C_PASS mode="+mode+" checks="+str(count));finish(0)
