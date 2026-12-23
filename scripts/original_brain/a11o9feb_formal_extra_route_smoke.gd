extends SceneTree
const FormalMain=preload("res://scripts/main.gd")
const Store=preload("res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd")
const Replay=preload("res://scripts/original_brain/original_equipment_resource_replay_stage87b.gd")
const Catalog=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const ENHANCE_PATH="UIFabaoEnhanceBody/idContent/"
var total: int=0
var done: bool=false
func _initialize() -> void:
    create_timer(180.0).timeout.connect(_watchdog)
    call_deferred("_run")
func _watchdog() -> void:
    if not done:
        push_error("A11O9FEB_CHECK_FAIL WATCHDOG")
        quit(3)
func check(ok: bool,tag: String,detail: Variant=null) -> bool:
    if not ok:
        done=true
        push_error("A11O9FEB_CHECK_FAIL "+tag+" "+JSON.stringify(detail))
        quit(2)
        return false
    total+=1
    print("A11O9FEB_CHECK_PASS "+tag)
    return true
func same(a: Variant,b: Variant) -> bool:
    return bool(Store.new().call("_same",a,b))
func tap(node: Node,path: String) -> bool:
    if not is_instance_valid(node): return false
    var b: BaseButton=node.get_node_or_null(path) as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit()
    return true
func cell(page: Control,iid: int) -> Control:
    return page.find_child("FabaoInstance_"+str(iid),true,false) as Control if is_instance_valid(page) else null
func page_of(main: Node) -> Control:
    return main.get("native_page_layer") as Control
func pending(main: Node) -> Dictionary:
    return main.call("o8b_pending_request")
func answer(main: Node,t: Dictionary,code: int,body: Variant=null) -> Dictionary:
    return main.call("o8b_accept_isolated_response",str(t.get("ticket","")),int(t.get("request_code",0)),122,code,body)
func current(path: String) -> Dictionary:
    var r: RefCounted=Store.new()
    if not r.call("attach",path): return {}
    return r.call("load_latest")
func open_enhance(page: Control,iid: int) -> Control:
    if not tap(cell(page,iid),"idLianGong"): return null
    return page.get("_enhance_detail") as Control
func visible_level(page: Control,iid: int,lv: int) -> bool:
    var c: Control=cell(page,iid)
    if not is_instance_valid(c): return false
    var label: Node=c.get_node_or_null("idSprite/idLevel")
    return label!=null and label.get("text")==str(lv)
# Verify the entire old list projection contract, not just the first missing key.
func projection_witness(main: Node,path: String) -> Dictionary:
    var latest: Dictionary=current(path)
    var bridge: RefCounted=main.get("_fe_bridge")
    var view: Dictionary=bridge.call("read_state")
    if not latest.get("ok",false) or not view.get("ok",false): return {"ok":false,"reason":"READ_FAILED","view":view}
    var state: Dictionary=latest["state"]
    var wire: Dictionary=Store.new().call("_wire_snapshot",state)
    var reference: Dictionary=Replay.new().call("replay",{"version":1,"scope":Replay.RESOURCE_SCOPE,"snapshot":wire,"responses":[]})
    if not reference.get("ok",false): return {"ok":false,"reason":"REFERENCE_REPLAY","reference":reference}
    var raw_by_id: Dictionary={}
    for g in wire["m_fabao_set"]["m_fabaos"]: raw_by_id[int(g["m_fabao_inst_id"])]=g
    for card in wire["m_card_set"]["m_cards"]:
        for sl in card["m_slots"]:
            var g: Dictionary=sl["m_fabao"]
            raw_by_id[int(g["m_fabao_inst_id"])]=g
    var expected: Dictionary={}
    for rr in reference["rows"]:
        var fb: Dictionary=rr["fabao"].duplicate(true)
        var iid: int=int(fb["m_fabao_inst_id"])
        var raw: Dictionary=raw_by_id[iid]
        for key in ["m_enchant_level","m_enchant_exp","m_enchant_prop_id1","m_enchant_prop_id2","m_enchant_prop_id3"]:
            if raw.has(key): fb[key]=int(raw[key])
            else: fb.erase(key)
        expected[iid]={"fabao":fb,"location":rr["location"]}
    var seen: Dictionary={}
    var witness: Array=[]
    var cat: RefCounted=Catalog.new()
    for row in view["rows"]:
        var iid: int=int(row["instance_id"])
        if seen.has(iid) or not expected.has(iid): return {"ok":false,"reason":"ROW_ID","id":iid}
        seen[iid]=true
        var fb: Dictionary=row["fabao"]
        if not same(fb,expected[iid]["fabao"]) or not same(row["location"],expected[iid]["location"]): return {"ok":false,"reason":"ROW_PROJECTION","actual":row,"expected":expected[iid]}
        var cfg: Dictionary=cat.call("config","Fabaos",int(fb["m_fabao_id"]))
        if not same(row["config"],cfg): return {"ok":false,"reason":"CONFIG_PROJECTION","id":iid}
        witness.append({"iid":iid,"level":fb["m_level"],"element_type":fb["element_type"],"power":fb["power"],"color":fb["color"],"location":row["location"]})
    var after: Dictionary=current(path)
    var ok: bool=seen.size()==expected.size() and view["inventory"].size()==seen.size() and view["generation"]==latest["generation"] and view["token"]==latest["token"] and same(after,latest)
    return {"ok":ok,"rows":witness,"generation":latest["generation"]}
func rendered_contract(page: Control) -> bool:
    if not is_instance_valid(page): return false
    var rows: Array=page.get("_all_rows")
    if rows.size()!=4: return false
    for row in rows:
        var fb: Dictionary=row["fabao"]
        var iid: int=int(row["instance_id"])
        var node: Control=cell(page,iid)
        if not is_instance_valid(node) or not visible_level(page,iid,int(fb["m_level"])): return false
        var power: Node=node.get_node_or_null("idPower")
        if power==null or power.get("text")!=str(int(fb["power"])) or node.get_node_or_null("idSprite/idType")==null: return false
    return true
const MATERIAL_PATH="UIFabaoEnchantBody/idMaterials/"
const PROP_PATH="UIFabaoEnchantBody/idProps/"
func fabao(page: Control,iid: int) -> Dictionary:
    if not is_instance_valid(page): return {}
    for row in page.get("_all_rows"):
        if int(row["instance_id"])==iid: return row["fabao"]
    return {}
func ticket_matches(t: Dictionary,w: Dictionary,g: int) -> bool:
    return t.get("request_code")==w["request_code"] and t.get("generation")==g and t.get("dest")==122 and same(t.get("packet"),w["packet"])
func committed(r: Dictionary,step: Dictionary,g: int,path: String) -> bool:
    return r.get("ok",false) and r.get("published",false) and r.get("generation")==g and same(r.get("state"),step["state"]) and same(r.get("event_intents"),step["events"]) and same(current(path).get("state"),step["state"])
func _run() -> void:
    var mode: String=OS.get_environment("JN_O9FEB_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_fd")
    var c: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O9FEB_PLAN")))
    if not check(c is Dictionary and mode in ["COMMIT","REOPEN"],"PLAN"): return
    var steps: Array=c["steps"]
    if mode=="COMMIT":
        var writer: RefCounted=Store.new()
        if not check(writer.call("attach",path) and writer.call("acquire") and writer.call("genesis",c["initial"]).get("ok",false) and writer.call("release"),"GENESIS"): return
    var main: Node=load("res://Main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var entry: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    if not check(entry!=null and main.get_script()==FormalMain and main.get("_fe_bridge")==null and main.get("_o8b_gate")==null,"DEFAULT_UNBOUND"): return
    OS.set_environment("JN_O9FE_EXPLICIT_TEST","0")
    if not check(not main.call("bind_o9fe_test_account",path),"OPT_IN_REQUIRED"): return
    OS.set_environment("JN_O9FE_EXPLICIT_TEST","1")
    if mode=="COMMIT":
        OS.set_environment("JN_O9FEB_EXPLICIT_EXTRA","0")
        if not check(main.call("bind_o9fe_test_account",path) and not main.get("_fe_bridge").call("extra_enabled") and main.call("detach_o9fe_test_account"),"OLD_SCOPE_DEFAULT"): return
    OS.set_environment("JN_O9FEB_EXPLICIT_EXTRA","1")
    if not check(main.call("bind_o9fe_test_account",path) and main.get("_fe_bridge").call("extra_enabled") and main.get("_o7d_writer")==null and main.get("_o8b_gate")==null,"EXCLUSIVE_EXTRA_BIND"): return
    if not check(projection_witness(main,path).get("ok",false),"PROJECTION"): return
    entry.pressed.emit()
    await process_frame
    var page: Control=page_of(main)
    if mode=="REOPEN":
        if not check(is_instance_valid(page) and page.get_meta("o7c_generation",0)==4 and fabao(page,103).is_empty() and fabao(page,102).get("m_enchant_prop_id2")==201 and page.get("_enhance_fixture_money")==12245 and page.get("_develop_gold")==2 and pending(main).is_empty() and same(current(path).get("state"),steps[2]["state"]),"REOPEN_EXACT"): return
    else:
        if not check(rendered_contract(page) and page.get_meta("o7c_generation",0)==1 and tap(page,"UIFabaoTabs/idPage3") and tap(cell(page,102),"idSprite"),"FORMAL_DEVELOP_ENTRY"): return
        var child: Control=page.get("_develop_detail") as Control
        if not check(tap(child,MATERIAL_PATH+"idEnchant") and child.get("last_intent")=="SELECT_MATERIAL" and pending(main).is_empty(),"EMPTY_MATERIAL_DENIED"): return
        if not check(tap(child,MATERIAL_PATH+"idItem1/idMaterialTap") and tap(child,MATERIAL_PATH+"idItem1/idMaterialTap") and tap(child,MATERIAL_PATH+"idEnchant"),"DEVELOP_BUTTON"): return
        var t: Dictionary=pending(main)
        if not check(ticket_matches(t,steps[0]["wire"],1) and child.get("projection").get("resource_cost")==20 and same(current(path).get("state"),c["initial"]),"DEVELOP_PENDING",t): return
        if not check(tap(child,MATERIAL_PATH+"idEnchant") and same(pending(main),t),"DEVELOP_DUPLICATE_CLICK"): return
        var bad: Dictionary=answer(main,t,9003530,{"m_final_exp":11,"m_final_level":2})
        if not check(not bad.get("ok",false) and same(pending(main),t) and same(current(path).get("state"),c["initial"]),"DEVELOP_BAD_RESULT"): return
        var r: Dictionary=answer(main,t,9003530,steps[0]["wire"]["result"])
        await process_frame
        await process_frame
        if not check(committed(r,steps[0],2,path) and page_of(main)==page and not is_instance_valid(child) and page.get("_research_page")==3 and page.get("_develop_money")==12205 and page.get("_develop_owned").get("7011")==0 and fabao(page,102).get("m_enchant_level")==2 and fabao(page,102).get("m_enchant_exp")==10,"DEVELOP_REFRESH",r): return
        if not check(not answer(main,t,9003530,steps[0]["wire"]["result"]).get("ok",false) and pending(main).is_empty() and current(path).get("generation")==2,"DEVELOP_DUPLICATE_ACK"): return
        if not check(tap(cell(page,102),"idSprite"),"FORMAL_RESET_ENTRY"): return
        child=page.get("_develop_detail") as Control
        if not check(tap(child,PROP_PATH+"idLock1") and tap(child,PROP_PATH+"idReset") and is_instance_valid(child.get("_reset_modal")) and pending(main).is_empty(),"RESET_CONFIRM_REQUIRED"): return
        var modal: Control=child.get("_reset_modal") as Control
        if not check(tap(modal,"idLayer/idCloseBtn") and pending(main).is_empty(),"RESET_CANCEL"): return
        await process_frame
        if not check(tap(child,PROP_PATH+"idReset") and tap(child.get("_reset_modal"),"idLayer/idOk"),"RESET_CONFIRM_BUTTON"): return
        t=pending(main)
        if not check(ticket_matches(t,steps[1]["wire"],2) and same(current(path).get("state"),steps[0]["state"]),"RESET_PENDING",t): return
        var wrong: Dictionary=steps[1]["wire"]["result"].duplicate(true)
        wrong["m_prop_id1"]=152
        bad=answer(main,t,9003531,wrong)
        if not check(not bad.get("ok",false) and same(pending(main),t) and same(current(path).get("state"),steps[0]["state"]),"RESET_LOCK_DENIED"): return
        r=answer(main,t,9003531,steps[1]["wire"]["result"])
        await process_frame
        await process_frame
        if not check(committed(r,steps[1],3,path) and page_of(main)==page and not is_instance_valid(child) and page.get("_develop_gold")==2 and fabao(page,102).get("m_enchant_prop_id1")==151 and fabao(page,102).get("m_enchant_prop_id2")==201 and fabao(page,102).get("m_enchant_prop_id3")==152,"RESET_REFRESH",r): return
        if not check(not answer(main,t,9003531,steps[1]["wire"]["result"]).get("ok",false) and pending(main).is_empty() and current(path).get("generation")==3,"RESET_DUPLICATE_ACK"): return
        if not check(tap(page,"UIFabaoTabs/idPage4") and is_instance_valid(cell(page,103)) and not is_instance_valid(cell(page,101)),"FORMAL_SALE_ENTRY"): return
        var footer: Control=page.get("_sale_footer") as Control
        if not check(tap(footer,"idOk") and pending(main).is_empty() and not main.call("_o8d_begin_from_sale",page,false).get("ok",false),"SALE_EMPTY_OR_UNSIGNALED_DENIED"): return
        if not check(tap(cell(page,103),"idSaleCellTouch") and footer.get_node("idSellMoney").text=="40" and tap(footer,"idOk"),"SALE_BUTTON_QUOTE"): return
        t=pending(main)
        if not check(ticket_matches(t,steps[2]["wire"],3) and same(current(path).get("state"),steps[1]["state"]),"SALE_PENDING",t): return
        bad=answer(main,t,1,{"money":999999})
        if not check(not bad.get("ok",false) and same(pending(main),t) and same(current(path).get("state"),steps[1]["state"]),"SALE_BODY_DENIED"): return
        page.emit_signal("close_requested")
        await process_frame
        await process_frame
        if not check(not is_instance_valid(page) and same(pending(main),t) and not main.call("detach_o9fe_test_account"),"SALE_PAGE_EXIT_PRESERVES_REQUEST"): return
        r=answer(main,t,1)
        if not check(committed(r,steps[2],4,path) and pending(main).is_empty(),"SALE_LATE_COMMIT",r): return
        if not check(not answer(main,t,1).get("ok",false) and current(path).get("generation")==4,"SALE_DUPLICATE_ACK"): return
        entry.pressed.emit()
        await process_frame
        page=page_of(main)
        if not check(is_instance_valid(page) and page.get_meta("o7c_generation",0)==4 and fabao(page,103).is_empty() and fabao(page,102).get("m_enchant_prop_id2")==201 and page.get("_enhance_fixture_money")==12245 and page.get("_develop_gold")==2 and projection_witness(main,path).get("ok",false),"FINAL_FORMAL_PROJECTION"): return
    page.emit_signal("close_requested")
    await process_frame
    await process_frame
    if not check(main.call("detach_o9fe_test_account") and main.get("_fe_bridge")==null and main.get("_o7c_session")==null and main.get("_o8b_gate")==null,"DETACH_RELEASE"): return
    main.queue_free()
    await process_frame
    await process_frame
    done=true
    print("A11O9FEB_PASS mode="+mode+" checks="+str(total)+" master_blocked=14")
    quit(0)
