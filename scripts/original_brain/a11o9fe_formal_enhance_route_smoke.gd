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
        push_error("A11O9FE_CHECK_FAIL WATCHDOG")
        quit(3)
func check(ok: bool,tag: String,detail: Variant=null) -> bool:
    if not ok:
        done=true
        push_error("A11O9FE_CHECK_FAIL "+tag+" "+JSON.stringify(detail))
        quit(2)
        return false
    total+=1
    print("A11O9FE_CHECK_PASS "+tag)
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
    return main.call("o8b_accept_isolated_response",str(t.get("ticket","")),1058,122,code,body)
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
func _run() -> void:
    var mode: String=OS.get_environment("JN_O9FE_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_fd")
    var c: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O9FE_PLAN")))
    if not check(c is Dictionary and mode in ["COMMIT","REOPEN"],"PLAN"): return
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
    if not check(main.call("bind_o9fe_test_account",path) and main.get("_o7d_writer")==null and main.get("_o8b_gate")==null,"EXPLICIT_BIND_ONLY"): return
    if not check(not main.call("bind_o7c_isolated_journal",path,30,[1]) and not main.call("bind_o9fe_test_account",path),"SECOND_OWNER_DENIED"): return
    var proof: Dictionary=projection_witness(main,path)
    print("A11O9FE1_PROJECTION_WITNESS "+JSON.stringify(proof))
    if not check(proof.get("ok",false),"READ_MODEL_CONTRACT",proof): return
    entry.pressed.emit()
    await process_frame
    var page: Control=page_of(main)
    if mode=="REOPEN":
        if not check(rendered_contract(page) and page.get_meta("o7c_generation",0)==3 and visible_level(page,102,6) and visible_level(page,103,6) and page.get("_enhance_fixture_money")==12105 and same(current(path).get("state"),c["final"]) and pending(main).is_empty(),"REOPEN_FORMAL_STATE"): return
    else:
        if not check(rendered_contract(page) and page.get_meta("o7c_generation",0)==1 and visible_level(page,102,3) and page.get("_enhance_fixture_money")==12345,"FORMAL_ENTRY_V1"): return
        var child: Control=open_enhance(page,102)
        if not check(is_instance_valid(child),"FORMAL_CHILD"): return
        var fake: Control=Control.new()
        page.add_child(fake)
        var forged: Dictionary={"code":1058,"dest":122,"sent":false,"gameplay_authorized":false,"packet":c["wire"]["packet"]}
        var rejected: Dictionary=main.call("_o8c_begin_from_list",page,fake,forged)
        fake.free()
        if not check(not rejected.get("ok",false) and pending(main).is_empty(),"WRONG_CHILD_DENIED"): return
        if not check(tap(child,ENHANCE_PATH+"idAutoEnhance"),"FORMAL_BUTTON"): return
        var t: Dictionary=pending(main)
        if not check(t.get("request_code")==1058 and same(t.get("packet"),c["wire"]["packet"]) and t.get("generation")==1 and same(current(path).get("state"),c["initial"]),"UI_PENDING_NO_ASSET_WRITE",t): return
        if not check(tap(child,ENHANCE_PATH+"idAutoEnhance") and same(pending(main),t),"DOUBLE_CLICK_DENIED"): return
        if not check(not main.call("o8b_accept_isolated_response","wrong",1058,122,9002005,c["wire"]["result"]).get("ok",false) and same(pending(main),t),"WRONG_RESPONSE_DENIED"): return
        var r: Dictionary=answer(main,t,9002005,c["wire"]["result"])
        await process_frame
        await process_frame
        if not check(r.get("ok",false) and r.get("published",false) and r.get("generation")==2 and same(r.get("state"),c["expected"]) and page_of(main)==page and not is_instance_valid(child) and rendered_contract(page) and visible_level(page,102,6) and page.get("_enhance_fixture_money")==12225 and page.get_meta("o7c_generation",0)==2,"SAME_FORMAL_PAGE_REFRESH",r): return
        if not check(not answer(main,t,9002005,c["wire"]["result"]).get("ok",false) and pending(main).is_empty() and current(path).get("generation")==2,"DUPLICATE_ACK_NO_WRITE"): return
        child=open_enhance(page,103)
        if not check(is_instance_valid(child) and tap(child,ENHANCE_PATH+"idAutoEnhance"),"SECOND_FORMAL_REQUEST"): return
        t=pending(main)
        if not check(t.get("generation")==2 and same(t.get("packet"),c["first_wire"]["packet"]),"SECOND_DURABLE_TICKET",t): return
        page.emit_signal("close_requested")
        await process_frame
        await process_frame
        if not check(not is_instance_valid(page) and same(pending(main),t) and not main.call("detach_o9fe_test_account"),"CLOSED_PAGE_PENDING_SURVIVES"): return
        r=answer(main,t,9002005,c["first_wire"]["result"])
        if not check(r.get("ok",false) and r.get("generation")==3 and same(r.get("state"),c["final"]) and pending(main).is_empty(),"LATE_ACK_ATOMIC",r): return
        entry.pressed.emit()
        await process_frame
        page=page_of(main)
        if not check(rendered_contract(page) and visible_level(page,102,6) and visible_level(page,103,6) and page.get("_enhance_fixture_money")==12105 and page.get_meta("o7c_generation",0)==3,"REENTRY_CURRENT_STATE"): return
    page.emit_signal("close_requested")
    await process_frame
    await process_frame
    if not check(main.call("detach_o9fe_test_account") and main.get("_fe_bridge")==null and main.get("_o7c_session")==null and main.get("_o8b_gate")==null,"DETACH_AND_RELEASE"): return
    main.queue_free()
    await process_frame
    await process_frame
    done=true
    print("A11O9FE_PASS mode="+mode+" checks="+str(total)+" master_blocked=14")
    quit(0)
