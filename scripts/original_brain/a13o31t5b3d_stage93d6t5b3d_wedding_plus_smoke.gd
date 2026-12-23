extends SceneTree
var main: Node
var account: RefCounted
var store: RefCounted
var done: bool=false
var count: int=0
var mode: String=""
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
        push_error("93D6T5B3D_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T5B3D_CHECK_PASS "+tag);return true
func step_check(ok: bool,tag: String,recipe: int) -> bool:
    return check(ok,tag+"_"+str(recipe))
func head() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func page() -> Control: return main.get("native_page_layer") as Control
func node_button(p: Node,id: String) -> BaseButton:
    return p.find_child(id,true,false) as BaseButton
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
func growth() -> Control:
    return page().get("_t5b3b_evolve_page") as Control
func rep() -> Dictionary:
    return growth().call("evolve_report93")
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
    print("93D6T5B3D_PAGE "+JSON.stringify(d))
    return int(d.get("iid",0))==902 and int(d.get("generation",0))==int(head()["generation"]) and d.get("token","")==head()["token"] and int(d.get("power",0))==expected and l!=null and l.text==str(expected)
func _run() -> void:
    mode=OS.get_environment("JN_O13_T5B3D_MODE")
    if not check(mode in ["COMMIT_A","REOPEN_MID","COMMIT_B","REOPEN_FINAL"],"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND_UI"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var h: Dictionary=head()
    var expected_head: int=251 if mode=="COMMIT_A" else (261 if mode in ["REOPEN_MID","COMMIT_B"] else 269)
    var start_cid: int=151102022 if mode=="COMMIT_A" else (151102522 if mode in ["REOPEN_MID","COMMIT_B"] else 151102922)
    var start_power: int=4367 if mode=="COMMIT_A" else (7631 if mode in ["REOPEN_MID","COMMIT_B"] else 12008)
    var start_attr: Dictionary={"hp":41949,"att":22981,"def":12893} if mode=="COMMIT_A" else ({"hp":86225,"att":45276,"def":26134} if mode in ["REOPEN_MID","COMMIT_B"] else {"hp":153455,"att":79134,"def":46244})
    var historical_plan: Dictionary=store.call("_t5b3dh_c_step",213)["stock"]
    var historical_tx: String=str(historical_plan["wire"]["tx_id"])
    var history_ok: bool=store.call("growth93_d4_binding",historical_tx,historical_plan,214,true) and not store.call("growth93_d4_binding",historical_tx,historical_plan,214) and store.call("growth93_d4_setup",historical_tx).is_empty() and store.call("t5b3c_step",213).is_empty() and not bool(store.get("_t5b3dh_history_replay"))
    print("93D6T5B3DH_HISTORY "+JSON.stringify({"generation":int(h.get("generation",0)),"historical_read_only":history_ok,"support_read":account.call("support93_ui_read_scope"),"support_write":account.call("support93_ui_scope")}))
    if not check(store.call("t5b3d_scope") and store.call("t5b3b_scope") and not store.call("t5b3c_scope") and history_ok and account.call("support93_ui_read_scope") and not account.call("support93_ui_scope") and store.call("growth93_d4_scope",269) and not store.call("growth93_d4_scope",270),"SCOPE"): return
    if not check(int(h.get("generation",0))==expected_head and not h.get("real_player_bound",true) and int(h.get("master_blocked",0))==14,"HEAD"): return
    if not check(int(raw_card(902).get("m_card_id",0))==start_cid and int(raw_card(902).get("m_level",0))==4 and int(h["state"]["resources"]["m_money"])==1742 and same(attrs(),start_attr),"BASE"): return
    # Preflight all nine immutable index rows before the first stock or receipt write.
    for pre_i in range(9):
        var pre_gen: int=251+pre_i*2
        var pre_step: Dictionary=store.call("t5b3d_step",pre_gen)
        var pre_spec: Dictionary=store.call("growth93_d4_spec",int(pre_step.get("main_cfg",0)))
        if not check(not pre_step.is_empty() and int(pre_spec.get("recipe_id",0))==int(pre_step.get("recipe",0)) and int(pre_spec.get("target",0))==int(pre_step.get("target",0)) and pre_spec.get("kind")=="evolve" and int(pre_spec.get("material_cfg",0))==151102002 and int(pre_spec.get("material_level",0))==1 and int(pre_spec.get("money",-1))==int(pre_step["money"]) and same(pre_spec.get("items",{}),pre_step["items"]),"INDEX_"+str(10050+pre_i)): return
    if not check(entry() and select_cell(0) and power_ok(start_power),"FORM_ENTRY"): return
    if mode=="REOPEN_MID":
        var next_spec: Dictionary=account.call("growth93_d4_spec",902)
        var mid_button: BaseButton=node_button(page(),"idTupo")
        if not check(same(attrs(),start_attr) and account.call("t5b3b_entry",902) and int(next_spec.get("recipe_id",0))==10055 and mid_button!=null and not mid_button.disabled and (mid_button.get_node("idText") as Label).text=="突 破" and same(h,head()),"MID_CONTINUE"): return
        print("93D6T5B3D_PASS mode="+mode+" checks="+str(count));finish(0);return
    if mode=="REOPEN_FINAL":
        var final_button: BaseButton=node_button(page(),"idTupo")
        if not check(same(attrs(),start_attr) and not account.call("t5b3b_entry",902) and account.call("growth93_d4_spec",902).is_empty() and final_button!=null and final_button.disabled and same(h,head()),"TERMINAL"): return
        print("93D6T5B3D_PASS mode="+mode+" checks="+str(count));finish(0);return
    var first_index: int=0 if mode=="COMMIT_A" else 5
    var last_index: int=5 if mode=="COMMIT_A" else 9
    for step_i in range(first_index,last_index):
        var step: Dictionary=store.call("t5b3d_step",251+step_i*2)
        var gen: int=int(step["gen"])
        var recipe: int=int(step["recipe"])
        var mid: int=int(step["material"])
        h=head()
        var spec: Dictionary=account.call("growth93_d4_spec",902)
        if not step_check(int(h["generation"])==gen and account.call("t5b3b_entry",902) and not account.call("t5b3b_entry",901) and int(raw_card(902)["m_card_id"])==int(step["main_cfg"]) and int(spec.get("recipe_id",0))==recipe and int(spec.get("target",0))==int(step["target"]) and spec.get("kind")=="evolve" and int(spec.get("money",-1))==int(step["money"]) and same(spec.get("items"),step["items"]) and same(store.call("t5b3d_step",gen),step),"SPEC",recipe): return
        var button: BaseButton=node_button(page(),"idTupo")
        if not step_check(button!=null and not button.disabled and button.get_meta("source_route","")=="CardUpgrade" and (button.get_node("idText") as Label).text=="突 破" and account.call("growth93_d4_quote",step["packet"],gen,str(h["token"])).is_empty(),"ENTRY",recipe): return
        var base_resources: Dictionary=h["state"]["resources"].duplicate(true)
        var r: Dictionary=account.call("growth93_d4_provision_test",step["stock"]["wire"]["tx_id"],gen,str(h["token"]))
        if not step_check(r.get("published",false) and int(head()["generation"])==gen+1 and same(h["state"]["forms"],head()["state"]["forms"]) and int(head()["state"]["resources"]["m_money"])==1742+int(step["money"]) and int(raw_card(mid).get("m_card_id",0))==151102002,"STOCK",recipe): return
        h=head()
        var bad_packet: Dictionary=step["packet"].duplicate(true);bad_packet["m_make_item"]["m_recipe_id"]=recipe+1
        if not step_check(account.call("growth93_d4_quote",bad_packet,gen+1,str(h["token"])).is_empty() and account.call("growth93_d4_quote",step["packet"],gen+1,"stale").is_empty() and not account.call("growth93_d4_quote",step["packet"],gen+1,str(h["token"])).is_empty(),"QUOTE",recipe): return
        if not step_check(page().call("_refresh_account",902) and tap(page(),"idTupo") and is_instance_valid(growth()),"NATIVE",recipe): return
        var v: Control=growth()
        var ticket: String=""
        if not step_check(rep()["missing"].is_empty() and same(rep()["candidates"],[mid]) and tap(v,"idItem1"),"SELECT",recipe): return
        var picker: Control=v.get("picker93") as Control
        var cell: Node=picker.find_child("CardInstance_"+str(mid),true,false) if is_instance_valid(picker) else null
        if cell==null or not tap(cell,"idRowTap") or int(rep()["selected"])!=mid or not tap(v,"idCardUpgrade"):
            check(false,"PICKER_"+str(recipe));return
        ticket=str(rep()["request"].get("ticket",""))
        if not step_check(not ticket.is_empty() and same(h,head()) and account.call("growth93_d4_issue",step["packet"],gen+1,str(h["token"])).is_empty(),"ISSUE",recipe): return
        var bad: Dictionary=v.call("accept_evolve93",ticket+"bad",1164,122,1,null)
        if not step_check(not bad.get("published",false) and same(h,head()),"CORRELATION",recipe): return
        r=v.call("accept_evolve93",ticket,1164,122,1,null)
        if not step_check(r.get("published",false) and int(head()["generation"])==gen+2 and int(raw_card(902)["m_card_id"])==int(step["target"]) and int(raw_card(902)["m_level"])==4,"COMMIT",recipe): return
        if not step_check(raw_card(mid).is_empty() and same(h["state"]["forms"],head()["state"]["forms"]) and same(h["state"]["bag"],head()["state"]["bag"]) and same(base_resources,head()["state"]["resources"]) and same(attrs(),step["attr"]),"ASSETS_ATTR",recipe): return
        if not is_instance_valid(v.get("result93")) or not tap(v,"idGetPrize") or not tap(v,"idWinClose"):
            check(false,"RESULT_"+str(recipe));return
        if not step_check(not is_instance_valid(growth()) and power_ok(int(step["power"])),"RETURN",recipe): return
        bad=account.call("growth93_d4_accept",ticket,1164,122,1,null)
        if not step_check(not bad.get("published",false) and int(head()["generation"])==gen+2,"LATE",recipe): return
        print("93D6T5B3D_STEP "+JSON.stringify({"recipe":recipe,"generation":gen+2,"card_id":int(raw_card(902)["m_card_id"]),"attributes":attrs(),"power":int(step["power"]),"talent":float(step["talent"])}))
        await process_frame
    var final_generation: int=261 if mode=="COMMIT_A" else 269
    if not check(int(head()["generation"])==final_generation and (account.call("t5b3b_entry",902) if mode=="COMMIT_A" else not account.call("t5b3b_entry",902)),"END"): return
    print("93D6T5B3D_PASS mode="+mode+" checks="+str(count));finish(0)
