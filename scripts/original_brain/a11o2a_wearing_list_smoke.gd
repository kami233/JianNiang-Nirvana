extends SceneTree
var checks: int=0
var added: int=0
func extra(ok: bool,tag: String) -> bool:
    if not ok: push_error("A11O2AA_CHECK_FAIL "+tag); quit(2); return false
    added+=1; print("A11O2AA_CHECK_PASS "+tag); return true
func _initialize() -> void:
    create_timer(65).timeout.connect(func(): push_error("A11O2A_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func check(ok: bool,tag: String) -> bool:
    if not ok: push_error("A11O2A_CHECK_FAIL "+tag); quit(2); return false
    checks+=1; print("A11O2A_CHECK_PASS "+tag); return true
func shot(label: String) -> bool:
    var d: String=OS.get_environment("JN_A11O2A_CAPTURE_DIR")
    if d.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(d.path_join(label+".png"))==OK
func overlay(p: Control) -> Control:
    return p.get_node_or_null("NativePage_WearingCandidates_A11O2A") as Control
func tap(p: Control,slot: int) -> void:
    var cover: Control=p.get("_cover") as Control
    var hit: BaseButton=cover.find_child("idItem"+str(slot+1),true,false).get_node("idWearingTap") as BaseButton
    hit.pressed.emit()
func back(p: Control) -> void:
    (p.get_node("UIFabaoList/idWinClose") as BaseButton).pressed.emit()
func _run() -> void:
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    (main.get("button_nodes").get("idZhenXing") as BaseButton).pressed.emit(); await process_frame
    var page: Control=main.get("native_page_layer") as Control
    if not check(not page.call("_open_wearing_candidates",0) and overlay(page)==null,"UNKNOWN_FORMATION_NO_FAKE_CANDIDATES"): return
    var fixture: Array=[{"instance_id":90001,"card_id":156502004,"level":30,"gear":{0:{"id":221111001,"instance_id":99001,"level":1,"enchant":0}}},{"instance_id":90002,"card_id":121101001,"level":1,"gear":{0:{"id":231111001,"instance_id":99003,"level":1,"enchant":0}}}]
    var inv: Array=[{"id":221111001,"instance_id":99001,"level":1,"host":90001,"slot":0},{"id":221111001,"instance_id":99002,"level":1,"host":0,"slot":-1},{"id":231111001,"instance_id":99003,"level":1,"host":90002,"slot":0},{"id":237100001,"instance_id":99004,"level":1,"host":0,"slot":-1}]
    var frozen: Array=fixture.duplicate(true); var frozen_inv: Array=inv.duplicate(true)
    if not check(page.call("bind_fixture",fixture,30) and page.call("bind_wearing_inventory_fixture",inv),"EXPLICIT_COMPLETE_WITNESS"): return
    tap(page,0); await process_frame; await process_frame
    var v: Control=overlay(page)
    if not check(v!=null and not (page.get("_panel") as Control).visible and not page.call("_open_wearing_candidates",0),"ACTUAL_SLOT_HIT_ONE_OVERLAY"): return
    var r: Dictionary=v.call("report"); var panel: Control=v.get_node("UIFabaoList") as Control
    if not check(r["ids"]==[99002,99003] and r["occupied"] and panel.get_node_or_null("idLayer")!=null and r["filter_bottom"]==190.0 and r["view_height"]==597.0,"OCCUPIED_MAIN_SOURCE_ORDER_AND_VIEW"): return
    var filter: Control=panel.get_node("idFilterNode") as Control; var scroll: Control=panel.get_node("idView") as Control
    if not check(filter.get_rect().end.y<=scroll.position.y and scroll.get_rect().end.y<=panel.size.y and not (panel.get_node("idBottom") as Control).visible and filter.get_meta("source_touch_enabled")==false and panel.get_node("idBottom/idFabaoEquip").get_child_count()==6,"SOURCE_FILTER_LOCK_AND_HIDDEN_BOTTOM"): return
    var rows: Dictionary=v.get("cells")
    if not check((rows[99003].get_node("idHost") as Label).text=="加富尔伯爵号" and rows[99002].get_node_or_null("idHost")==null and rows[99002].get_node_or_null("idGetOffBtn")==null and (rows[99002].get_node("idItemPutUpBtn/idText") as Label).text=="穿 戴","SOURCE_HOST_AND_CANDIDATE_ACTIONS"): return
    if not await shot("WearingCandidates_occupied"): push_error("A11O2A_CHECK_FAIL CAPTURE_OCCUPIED"); quit(2); return
    (rows[99002].get_node("idItemPutUpBtn") as BaseButton).pressed.emit(); await process_frame
    var intent: Dictionary=v.get("last_intent")
    if not check(intent.get("code",0)==1056 and intent["packet"]["m_slot_idx"]==0 and not intent["session_started"] and overlay(page)==v and page.call("report")["slots"][0]["equipped"] and fixture==frozen and inv==frozen_inv,"EQUIP_PREVIEW_NO_FAKE_RESPONSE"): return
    back(v); await process_frame
    if not check(overlay(page)==null and (page.get("_panel") as Control).visible and page.call("report")["selected"]==90001,"BACK_RESTORES_EXACT_HOST"): return
    tap(page,2); await process_frame; await process_frame
    v=overlay(page); r=v.call("report") if v!=null else {}
    if not check(v!=null and not r["occupied"] and r["filter_bottom"]==65.0 and r["view_height"]==712.0 and r["ids"]==[99002,99003,99001] and v.get_node_or_null("UIFabaoList/idLayer")==null,"EMPTY_SOURCE_LAYOUT_AND_ORDER"): return
    if not await shot("WearingCandidates_empty"): push_error("A11O2A_CHECK_FAIL CAPTURE_EMPTY"); quit(2); return
    rows=v.get("cells"); (rows[99002].get_node("idItemPutUpBtn") as BaseButton).pressed.emit(); await process_frame
    if not check(v.get("last_intent")["status"]=="无法穿戴相同装备" and overlay(page)==v,"DUPLICATE_FAMILY_BLOCKS"): return
    back(v); await process_frame
    tap(page,3); await process_frame; await process_frame
    v=overlay(page); r=v.call("report") if v!=null else {}
    rows=v.get("cells") if v!=null else {}
    var prop_row: Control=rows.get(99004) as Control
    var prop_icon: TextureRect=prop_row.get_node_or_null("idEncSprite") as TextureRect if prop_row!=null else null
    var prop_name: Label=prop_icon.get_node_or_null("idEncName") as Label if prop_icon!=null else null
    var prop_num: Label=prop_name.get_node_or_null("idEncNum") as Label if prop_name!=null else null
    print("A11O2AA_PROP_NODES "+JSON.stringify({"row":prop_row!=null,"icon":prop_icon!=null,"texture":prop_icon!=null and prop_icon.texture!=null,"name":prop_name.text if prop_name!=null else "MISSING","number":prop_num.text if prop_num!=null else "MISSING"}))
    if not check(v!=null and r["assistant"] and r["ids"]==[99004] and v.get_node_or_null("UIFabaoList/idView/idChildView2")!=null and prop_row!=null and prop_row.get_node_or_null("idPower")==null and prop_row.get_node_or_null("idSprite/idLevel")==null and prop_num!=null and prop_num.text=="+50.4","ASSISTANT_SECOND_TEMPLATE_SOURCE_PROP"): return
    if not extra(prop_icon!=null and prop_icon.texture!=null and prop_name!=null and prop_name.text=="攻击" and prop_num!=null and prop_num.text=="+50.4","EXACT_PROPERTY_TREE_AND_TEXTURE"): return
    var catalog: RefCounted=page.get("_catalog")
    var props: Dictionary=v.get("_assistant_props")
    var all_valid: bool=props.size()==186
    for key in props:
        var cfg: Dictionary=catalog.call("config","Fabaos",int(key))
        var normalized: Dictionary=v.call("_assistant_prop",cfg)
        if cfg.is_empty() or normalized.is_empty() or normalized!=props[key]: all_valid=false; break
    if not extra(all_valid,"ALL_186_CATALOG_PROPERTY_KEYS"): return
    var sample: Dictionary=catalog.call("config","Fabaos",237100001)
    sample["id"]=float(237100001)
    var float_prop: Dictionary=v.call("_assistant_prop",sample)
    sample["id"]=237100001
    var int_prop: Dictionary=v.call("_assistant_prop",sample)
    sample["enchant_prop_id1"]=-1
    var invalid_prop: Dictionary=v.call("_assistant_prop",sample)
    if not extra(not float_prop.is_empty() and float_prop==int_prop and invalid_prop.is_empty() and (v.call("_assistant_prop",{}) as Dictionary).is_empty(),"FLOAT_INT_KEYS_AND_INVALID_PROPERTY_FENCE"): return
    if not await shot("WearingCandidates_assistant"): push_error("A11O2A_CHECK_FAIL CAPTURE_ASSISTANT"); quit(2); return
    back(v); await process_frame
    var research_ok: bool=page.call("wearing_route_preview",1)=="RESEARCH_LIST" and page.call("_open_wearing_candidates",1)
    var research: Control=page.get_node_or_null("NativePage_WearingResearch_A11O3A") as Control
    if not check(research_ok and research!=null and overlay(page)==null and research.call("report").get("kind","")==str(page.call("_wearing_card")["slots"][1]["type"]),"RESEARCH_ROUTE_FENCE_NO_WRONG_LIST"): return
    research.call("close_page"); await process_frame
    if not check(main.call("_open_a11o1b_formbattle_preview",fixture,30,90001,0),"INDEPENDENT_HOST_ENTRY"): return
    await process_frame; await process_frame
    var battle: Control=page.get_node_or_null("NativePage_FormBattle_A11O1B") as Control
    if not check(battle!=null and battle.call("bind_wearing_inventory_fixture",inv),"INDEPENDENT_WITNESS"): return
    tap(battle,0); await process_frame; await process_frame
    v=overlay(battle); r=v.call("report") if v!=null else {}
    if not check(v!=null and r["ids"]==[99003,99002] and (v.get_node("UIFabaoList/idMainTitle") as Label).text=="穿    戴" and battle.get("_missing").is_empty() and page.get("_missing").is_empty(),"INDEPENDENT_SOURCE_ORDER_AND_TITLE"): return
    if not await shot("WearingCandidates_battle"): push_error("A11O2A_CHECK_FAIL CAPTURE_BATTLE"); quit(2); return
    back(v); await process_frame
    (battle.get_node("UIFormBattle/idClose") as BaseButton).pressed.emit(); await process_frame; await process_frame
    if not check(page.get_node_or_null("NativePage_FormBattle_A11O1B")==null and fixture==frozen and inv==frozen_inv,"RETURN_NO_MUTATION"): return
    main.queue_free(); await process_frame; await process_frame
    print("A11O2A_WEARING_LIST_SMOKE_PASS checks=16 master_blocked=14")
    print("A11O2AA_ASSISTANT_PROPERTY_SMOKE_PASS legacy=16 added=3 master_blocked=14"); quit(0)
