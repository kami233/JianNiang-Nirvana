extends SceneTree
const CatalogScript=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const BridgeScript=preload("res://scripts/original_brain/original_equipment_ui_bridge_stage87c.gd")
const JournalScript=preload("res://scripts/original_brain/original_equipment_resource_journal_stage87b.gd")
const DetailProjectionScript=preload("res://scripts/original_brain/original_formal_fabaodesc_projection_stage73.gd")
var checks: int=0
var cap_checks: int=0
func gear(iid: int,cfg: int=221111001,lv: int=3) -> Dictionary:
    return {"m_fabao_inst_id":iid,"m_fabao_id":cfg,"m_level":lv,"m_enchant_level":1,"m_enchant_exp":30,"m_enchant_prop_id1":151,"m_enchant_prop_id2":200,"m_enchant_prop_id3":0}
func fixture() -> Dictionary:
    return {"version":1,"scope":"ISOLATED_EQUIPMENT_RESOURCE_REPLAY_V1","snapshot":{
        "m_card_set":{"m_cards":[{"m_card_id":156502004,"m_card_inst_id":1,"m_level":30,"m_NowHp":7,"m_slots":[{"m_slot_idx":0,"m_fabao":gear(101)}]},{"m_card_id":156502005,"m_card_inst_id":2,"m_level":12,"m_NowHp":8,"m_slots":[{"m_slot_idx":0,"m_fabao":gear(104)}]}]},
        "m_fabao_set":{"m_fabaos":[gear(102),gear(103),gear(105,257100601,1)]},
        "m_other_item_set":{"m_items":[{"m_item_id":8001,"m_quantity":3},{"m_item_id":617101001,"m_quantity":2},{"m_item_id":7011,"m_quantity":2},{"m_item_id":7012,"m_quantity":1}]},"m_money":12345,"m_gold":17},"responses":[]}
func enhance(seq: int=1) -> Dictionary:
    return {"seq":seq,"tx_id":"resource:%d"%seq,"request_code":1058,"dest":122,"response_code":9002005,"packet":{"m_from_card":false,"m_card_inst_id":0,"m_fabao_inst_id":102,"m_IsAuto":true},"result":{"m_cost_money":120,"m_level_add":[1,2]}}
func develop(seq: int=2) -> Dictionary:
    return {"seq":seq,"tx_id":"resource:%d"%seq,"request_code":1450,"dest":122,"response_code":9003530,"packet":{"m_from_card":false,"m_card_inst_id":0,"m_fabao_inst_id":102,"m_materials":[{"m_item_id":7011,"m_quantity":2},{"m_item_id":7012,"m_quantity":0},{"m_item_id":7013,"m_quantity":0},{"m_item_id":7014,"m_quantity":0}]},"result":{"m_final_exp":10,"m_final_level":2},"context":{"m_cost":20,"m_old_enchant_level":1}}
func reset(seq: int=3) -> Dictionary:
    return {"seq":seq,"tx_id":"resource:%d"%seq,"request_code":1451,"dest":122,"response_code":9003531,"packet":{"m_from_card":false,"m_card_inst_id":0,"m_fabao_inst_id":102,"m_lock_prop_idx1":0,"m_lock_prop_idx2":-1},"result":{"m_prop_id1":151,"m_prop_id2":201,"m_prop_id3":152,"m_cost":15}}
func equip(seq: int=4) -> Dictionary:
    return {"seq":seq,"tx_id":"resource:%d"%seq,"request_code":1056,"dest":122,"response_code":1,"packet":{"m_card_inst_id":1,"m_slot_idx":2,"m_fabao_inst_id":102,"m_from_card_inst_id":0,"m_from_card":false}}
func appended(d: Dictionary,op: Dictionary) -> Dictionary:
    var next_doc: Dictionary=d.duplicate(true)
    next_doc["responses"].append(op)
    return next_doc
func commit_next(j: RefCounted,r: Dictionary,op: Dictionary) -> Dictionary:
    return j.call("commit",appended(r["document"],op),int(r["generation"]),str(r["token"]))
func put(path: String,raw: String) -> bool:
    var f: FileAccess=FileAccess.open(path,FileAccess.WRITE)
    if f==null: return false
    f.store_string(raw)
    f.flush()
    var err: int=f.get_error()
    f.close()
    return err==OK
func _initialize() -> void:
    create_timer(180).timeout.connect(func(): push_error("A11O7C_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func check(ok: bool,tag: String) -> bool:
    if not ok: push_error("A11O7C_CHECK_FAIL "+tag); quit(2); return false
    checks+=1; print("A11O7C_CHECK_PASS "+tag); return true
# Additional checks retain the original 31-check marker for inherited routes.
func cap_check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O7C_CHECK_FAIL O7CB_"+tag)
        quit(2)
        return false
    cap_checks+=1
    print("A11O7CB_CAP_CHECK_PASS "+tag)
    return true

func fixture_cap_witness(doc: Dictionary) -> bool:
    var catalog: RefCounted=CatalogScript.new()
    var bag: Array=doc["snapshot"]["m_fabao_set"]["m_fabaos"]
    var all_gear: Array=bag.duplicate()
    for card in doc["snapshot"]["m_card_set"]["m_cards"]:
        for entry in card["m_slots"]: all_gear.append(entry["m_fabao"])
    var good: bool=all_gear.size()==5
    var assistant_seen: bool=false
    for g in all_gear:
        var cfg: Dictionary=catalog.call("config","Fabaos",int(g["m_fabao_id"]))
        var limit: int=int(cfg.get("lvlimit",0))
        var lv: int=int(g["m_level"])
        print("A11O7CB_FIXTURE_CAP "+JSON.stringify({"iid":g["m_fabao_inst_id"],"cfg":g["m_fabao_id"],"level":lv,"lvlimit":limit,"element_type":cfg.get("element_type","")}))
        good=good and not cfg.is_empty() and lv>=1 and lv<=limit
        if int(g["m_fabao_inst_id"])==105:
            assistant_seen=int(g["m_fabao_id"])==257100601 and str(cfg.get("element_type",""))=="xb" and limit==1 and lv==1
    return good and assistant_seen

func page_of(main: Node) -> Control:
    return main.get("native_page_layer") as Control
func tap(node: Node,path: String) -> bool:
    if not is_instance_valid(node): return false
    var b: BaseButton=node.get_node_or_null(path) as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit(); return true
func row_of(page: Control,iid: int) -> Dictionary:
    if page==null: return {}
    for row in page.get("_all_rows"):
        if int(row["instance_id"])==iid: return row
    return {}
func cell_of(page: Control,iid: int) -> Control:
    return page.find_child("FabaoInstance_"+str(iid),true,false) as Control if page!=null else null
func close_page(main: Node) -> void:
    var page: Control=page_of(main)
    if page!=null: page.emit_signal("close_requested")
    await process_frame
    await process_frame
func shot(label: String) -> bool:
    var d: String=OS.get_environment("JN_A11O7C_CAPTURE_DIR")
    if d.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(d.path_join(label+".png"))==OK
func _run() -> void:
    if not check(not BridgeScript.new().call("read_state").get("ok",true),"UNATTACHED_READ_FENCE"): return
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var path: String=temp.replace("\\","/").path_join("JN_A11O7B_O7C_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
    var j: RefCounted=JournalScript.new()
    if not check(DirAccess.make_dir_absolute(path)==OK and put(path.path_join("ISOLATED_ONLY.txt"),"A11O7B_TEST_ONLY") and j.call("attach",path),"ISOLATED_JOURNAL_ROOT"): return
    var genesis: Dictionary=fixture()
    if not cap_check(fixture_cap_witness(genesis),"ALL_FIXTURE_LEVELS_WITHIN_SOURCE_CAP"): return
    var receipt: Dictionary=j.call("commit",genesis,0,"")
    if not check(receipt.get("ok",false) and receipt.get("generation")==1,"GENESIS_COMMITTED"): return
    if not check(not BridgeScript.new().call("attach",path,0,[1]) and not BridgeScript.new().call("attach",path,30,[1,1]) and not BridgeScript.new().call("attach",path,30,[999]) and not BridgeScript.new().call("attach",ProjectSettings.globalize_path("res://"),30,[1]),"EXPLICIT_LEVEL_ROSTER_AND_ROOT_FENCES"): return
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var entry: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    var form_entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not check(entry!=null and form_entry!=null and main.get("_o7c_session")==null and main.call("bind_o7c_isolated_journal",path,30,[1]),"FORMAL_ENTRY_AND_EXPLICIT_SESSION"): return
    entry.pressed.emit(); await process_frame
    var page: Control=page_of(main); var row: Dictionary=row_of(page,102); var cell: Control=cell_of(page,102)
    if not check(page!=null and page.get_meta("o7c_generation",0)==1 and page.get("_all_rows").size()==5 and page.get("_rows").size()==4 and row.get("location")=={"where":"BAG"} and cell!=null and cell.get_node("idSprite/idLevel").text=="3","GENESIS_LIST_REAL_NODES"): return
    if not check(tap(cell,"idLianGong"),"INITIAL_ENHANCE_BUTTON"): return
    var view: Control=page.get("_enhance_detail") as Control
    if not check(view!=null and view.get("projection")["level"]==3 and view.get("projection")["money"]==12345 and view.get("projection")["host"]==0,"INITIAL_ENHANCE_SOURCE_BALANCE"): return
    view.call("_request",false)
    if not check(not view.get("last_request").get("sent",true) and j.call("load_latest")["token"]==receipt["token"] and tap(view,"idWinClose"),"PREVIEW_DOES_NOT_COMMIT"): return
    receipt=commit_next(j,receipt,enhance())
    if not check(receipt.get("ok",false) and receipt.get("generation")==2 and page.get_meta("o7c_generation")==1 and cell.get_node("idSprite/idLevel").text=="3","OPEN_PAGE_PINNED_TO_VERSION"): return
    await close_page(main); entry.pressed.emit(); await process_frame
    page=page_of(main); cell=cell_of(page,102)
    if not check(page!=null and page.get_meta("o7c_generation",0)==2 and cell!=null and cell.get_node("idSprite/idLevel").text=="6" and tap(cell,"idLianGong"),"REENTRY_NEW_LEVEL_NODE"): return
    view=page.get("_enhance_detail") as Control
    if not check(view!=null and view.get("projection")["level"]==6 and view.get("projection")["money"]==12225,"REENTRY_NEW_BALANCE"): return
    await process_frame
    if not await shot("StateBridge_enhance"): quit(2); return
    await close_page(main)
    receipt=commit_next(j,receipt,develop())
    if receipt.get("ok",false): receipt=commit_next(j,receipt,reset())
    if not check(receipt.get("ok",false) and receipt.get("generation")==4,"RESOURCE_COMMITS"): return
    entry.pressed.emit(); await process_frame
    page=page_of(main); row=row_of(page,102)
    if not check(page!=null and page.get_meta("o7c_generation",0)==4 and row.get("fabao",{}).get("m_enchant_level")==2 and row["fabao"]["m_enchant_exp"]==10 and row["fabao"]["m_enchant_prop_id2"]==201 and page.get("_develop_owned")["7011"]==0 and page.get("_develop_owned")["7012"]==1 and not page.get("_develop_owned").has("617101001") and page.get("_develop_money")==12205 and page.get("_develop_gold")==2,"COMMITTED_FIELDS_AND_STOCK_SINGLE_SOURCE"): return
    if not check(tap(page,"UIFabaoTabs/idPage3") and tap(cell_of(page,102),"idSprite"),"DEVELOP_ACTUAL_ENTRY"): return
    view=page.get("_develop_detail") as Control
    if not check(view!=null and view.get("projection")["level"]==2 and view.get("projection")["exp"]==10 and view.get("projection")["gold_enough"]==false and view.get("owned")["7011"]==0 and view.get("fb")["m_enchant_prop_id1"]==151 and view.get("fb")["m_enchant_prop_id2"]==201 and view.get("fb")["m_enchant_prop_id3"]==152,"DEVELOP_RENDERER_COMMITTED_STATE"): return
    await process_frame
    if not await shot("StateBridge_develop"): quit(2); return
    if not check(tap(view,"idWinClose") and tap(page,"UIFabaoTabs/idPage1") and tap(cell_of(page,102),"idSprite"),"DETAIL_ACTUAL_ENTRY"): return
    view=page.get("_detail") as Control
    var expected: Dictionary=DetailProjectionScript.new().call("project_config",221111001,6,2,{"enchant_prop_id1":151,"enchant_prop_id2":201,"enchant_prop_id3":152})
    if not check(view!=null and expected.get("ok",false) and view.get("bound")["props"]==expected["props"] and view.get("bound")["instance_id"]==102 and view.get("link_inventory_fixture")["funds"]==12205,"DETAIL_INSTANCE_PROPERTIES_NOT_CONFIG_DEFAULTS"): return
    await close_page(main)
    receipt=commit_next(j,receipt,equip())
    if not check(receipt.get("ok",false) and receipt.get("generation")==5,"EQUIP_COMMIT"): return
    form_entry.pressed.emit(); await process_frame
    page=page_of(main)
    print("A11O7CB_FORM_ENTRY_STATUS "+JSON.stringify(main.get("_o7c_last_status")))
    var card: Dictionary=page.call("_wearing_card") if page!=null else {}
    var slot: Control=page.find_child("idItem3",true,false) as Control if page!=null else null
    if not check(page!=null and page.get_meta("o7c_generation",0)==5 and page.get("_cards").size()==1 and card.get("iid")==1 and card.get("gear",{}).get(2,{}).get("instance_id")==102 and slot!=null and slot.get_node("idLevel").text=="6" and slot.has_node("idKaiFaLevelDi/idKaiFaLevel2") and page.get("_wearing_rows").size()==5,"FORMAL_FORMATION_EXPLICIT_ROSTER_AND_RENDERED_GEAR"): return
    await process_frame
    if not await shot("StateBridge_formation"): quit(2); return
    if not check(tap(slot,"idWearingTap"),"WEARING_ACTUAL_SLOT_ENTRY"): return
    var candidate: Control=page.get_node_or_null("NativePage_WearingCandidates_A11O2A") as Control
    if not check(candidate!=null and candidate.get_meta("o7c_generation",0)==5 and candidate.get("_route_money")==12205 and candidate.get("_route_counts")["7011"]==0 and tap(candidate,"UIFabaoList/idLayer/idLianGong"),"WEARING_STOCK_CONTEXT"): return
    view=candidate.get("_route_child") as Control
    if not check(view!=null and view.get("projection")["instance_id"]==102 and view.get("projection")["host"]==1 and view.get("projection")["money"]==12205 and view.get("projection")["level"]==6,"WEARING_ENHANCE_OWNER_AND_BALANCE"): return
    if not check(tap(view,"idWinClose") and tap(candidate,"UIFabaoList/idWinClose"),"WEARING_RETURN"): return
    # Negative control on the same formal page: do not relax the inherited
    # inventory guard. Reintroduce the old invalid assistant in a detached
    # dictionary only, reject it, then restore the exact pinned V5 state.
    var pinned: Dictionary=page.get("_o7c_state").duplicate(true)
    var invalid_rows: Array=pinned["inventory"].duplicate(true)
    var bad_found: bool=false
    for e in invalid_rows:
        if int(e["instance_id"])==105:
            e["level"]=3
            bad_found=true
    if not cap_check(bad_found and not page.call("bind_wearing_inventory_fixture",invalid_rows) and not bool(page.get("_wearing_known")) and page.get("_wearing_rows").is_empty(),"OLD_ASSISTANT_LV3_REJECTED"): return
    if not cap_check(bool(page.call("bind_o7c_state",pinned)) and page.get_meta("o7c_generation",0)==5 and page.get("_wearing_rows").size()==5 and bool(page.get("_wearing_known")),"VALID_V5_WITNESS_RESTORED"): return
    await close_page(main); entry.pressed.emit(); await process_frame
    page=page_of(main); row=row_of(page,102); cell=cell_of(page,102)
    if not check(page!=null and page.get_meta("o7c_generation",0)==5 and row.get("location")=={"where":"EQUIPPED","card":1,"slot":2} and cell!=null and cell.get_node("idHost").text==row["host_name"] and not row["host_name"].is_empty() and page.get("_o7c_state")["bag_count"]==2,"LIST_FORMATION_SAME_VERSION"): return
    await process_frame
    if not await shot("StateBridge_owned"): quit(2); return
    await close_page(main)
    var latest: String=path.path_join("commit_000005.json")
    var bytes: String=FileAccess.get_file_as_string(latest)
    if not check(j.call("load_latest")["token"]==receipt["token"] and DirAccess.remove_absolute(latest)==OK,"UI_NO_WRITES_AND_TEST_ROLLBACK"): return
    entry.pressed.emit(); await process_frame
    if not check(page_of(main)==null and main.get("_o7c_last_status").get("reason")=="SESSION_ROLLBACK_OR_REWRITE" and put(latest,bytes),"STALE_LOG_NO_FALLBACK"): return
    if not check(put(latest,"{}"),"CORRUPTION_FIXTURE"): return
    form_entry.pressed.emit(); await process_frame
    if not check(page_of(main)==null and not main.get("_o7c_last_status").get("ok",true) and put(latest,bytes) and j.call("load_latest")["token"]==receipt["token"],"CORRUPT_LOG_NO_FALLBACK"): return
    if not check(main.call("detach_o7c_isolated_journal") and main.get("_o7c_session")==null,"DETACH_NO_AUTO_LIVE_BIND"): return
    main.queue_free(); await process_frame; await process_frame
    for f in DirAccess.get_files_at(path): DirAccess.remove_absolute(path.path_join(f))
    if not check(DirAccess.remove_absolute(path)==OK,"ISOLATED_CLEANUP"): return
    if cap_checks!=3:
        push_error("A11O7C_CHECK_FAIL O7CB_CAP_COUNT"); quit(2); return
    print("A11O7CB_CAP_SMOKE_PASS added=3 source_lvlimit=1 master_blocked=14")
    print("A11O7C_UI_BRIDGE_SMOKE_PASS checks=%d master_blocked=14"%checks); quit(0)
