extends SceneTree
const Port=preload("res://scripts/original_brain/original_formal_fabaodesc_projection_stage73.gd")
var checks: int=0
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O5E_CHECK_FAIL "+tag); quit(2); return false
    checks+=1; print("A11O5E_CHECK_PASS "+tag); return true
func _initialize() -> void:
    create_timer(100).timeout.connect(func(): push_error("A11O5E_CHECK_FAIL WATCHDOG"); quit(3))
    call_deferred("_run")
func press(p: Node,id: String) -> bool:
    if p==null: return false
    var b: BaseButton=p.find_child(id,true,false) as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit(); return true
func shot(tag: String) -> bool:
    var dir: String=OS.get_environment("JN_A11O5E_CAPTURE_DIR")
    if dir.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(dir.path_join(tag+".png"))==OK
func link(v: Control) -> RichTextLabel:
    return v.find_child("idGetPathLink",true,false) as RichTextLabel
func scroll_to_link(v: Control) -> void:
    var s: ScrollContainer=v.find_child("idDescView",true,false) as ScrollContainer
    s.scroll_vertical=182
    await process_frame
func mouse_at(p: Vector2,down: bool) -> void:
    var e:=InputEventMouseButton.new(); e.button_index=MOUSE_BUTTON_LEFT; e.position=p; e.global_position=p; e.pressed=down; e.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
    root.push_input(e,true)
func click_link(v: Control) -> void:
    var n: RichTextLabel=link(v)
    var p: Vector2=n.get_global_transform_with_canvas()*Vector2(48,16)
    var m:=InputEventMouseMotion.new(); m.position=p; m.global_position=p; root.push_input(m,true)
    mouse_at(p,true); mouse_at(p,false)
    await process_frame
func active(v: Control) -> Control:
    return v.get("link_research") as Control
func _run() -> void:
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var btn: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    if btn==null: check(false,"ENTRY_BUTTON"); return
    btn.pressed.emit(); await process_frame
    var page: Control=main.get("native_page_layer") as Control
    if not check(page!=null and page.name=="NativePage_FabaoTabs_A11F","FORMAL_LIST_ENTRY"): return
    var before: Dictionary=page.call("report")
    var port: RefCounted=Port.new()
    var d: Dictionary=port.call("project_config",251111401,1,1)
    if not page.call("_open_detail",d): check(false,"ORANGE_DETAIL"); return
    await process_frame
    var v: Control=page.get("_detail") as Control
    await scroll_to_link(v)
    var l: RichTextLabel=link(v); var scroll: ScrollContainer=v.find_child("idDescView",true,false) as ScrollContainer
    var prior: int=scroll.scroll_vertical
    if not check(l!=null and l.text.contains("[url=source_link:0]") and l.get_parsed_text().contains("装备研制") and l.mouse_filter==Control.MOUSE_FILTER_PASS and l.meta_clicked.get_connections().size()==1,"SOURCE_LINK_META"): return
    l.meta_clicked.emit("CREATE_221111001"); l.meta_clicked.emit("source_link:999")
    if not check(active(v)==null and v.last_link_route.get("reason")=="UNKNOWN_LINK","FORGED_META_FENCE"): return
    if not await shot("AcquisitionLink_detail"): quit(2); return
    await click_link(v)
    var high: Control=active(v)
    if not check(high!=null and high.route_session["target_id"]==251111401 and high.route_session["index"]==1,"VIEWPORT_CREATE_LINK"): return
    if not check(not high.stock_verified and not high.instances_verified and high.find_child("idFabaoCreate",true,false).disabled and not scroll.is_visible_in_tree(),"UNKNOWN_STOCK_MODAL_FENCE"): return
    l.meta_clicked.emit("source_link:0")
    if not check(active(v)==high and v.get_child_count()>0,"DUPLICATE_LINK_FENCE"): return
    if not await shot("AcquisitionLink_high_unknown"): quit(2); return
    if not press(high,"idTargetFabaoTap"): check(false,"TARGET_DETAIL"); return
    await process_frame
    var child: Control=high.get("child_detail") as Control
    if child==null: check(false,"TARGET_DETAIL_MISSING"); return
    link(child).meta_clicked.emit("source_link:0")
    if not check(active(child)==null and child.last_link_route.get("reason")=="RESEARCH_ALREADY_OPEN","SOURCE_SINGLE_WINDOW_FENCE"): return
    if not press(child,"idWinClose") or not press(high,"idWinClose"): check(false,"RETURN_HIGH"); return
    await process_frame; await process_frame
    if not check(active(v)==null and page.get("_detail")==v and scroll.is_visible_in_tree() and scroll.scroll_vertical==prior and v.bound==d,"EXACT_DETAIL_AND_SCROLL_RETURN"): return
    var rows: Array=[{"m_fabao_inst_id":99001,"m_fabao_id":251111301,"m_level":99,"m_host":-1,"m_enchant_level":2},{"m_fabao_inst_id":99002,"m_fabao_id":251111301,"m_level":99,"m_host":88001,"m_enchant_level":2,"host_name":"宁海","host_color":"blue"}]
    var snapshot: Array=rows.duplicate(true)
    if not v.bind_link_inventory_fixture(rows,{},true,40000,99): check(false,"BIND_LINK_FIXTURE"); return
    l.meta_clicked.emit("source_link:0"); await process_frame
    high=active(v)
    if not check(high!=null and high.instances_verified and high.stock_verified,"QUALIFIED_INSTANCE_ROUTE"): return
    if not press(high,"idMaterialTap"): check(false,"MATERIAL_TAP"); return
    await process_frame
    var selector: Control=high.get("child_detail") as Control
    if not check(selector!=null and selector.required==2,"MATERIAL_SELECTOR_FROM_LINK"): return
    if not await shot("AcquisitionLink_select"): quit(2); return
    if not press(selector.find_child("MaterialInstance_99001",true,false),"idSelectMaterial") or not press(selector.find_child("MaterialInstance_99002",true,false),"idSelectMaterial") or not press(selector,"idOk"): check(false,"SELECT_MATERIAL"); return
    await process_frame
    if not press(high,"idFabaoCreate"): check(false,"PREVIEW"); return
    if not check(high.request_preview.get("gate")=="EQUIPPED_CONFIRM" and not high.request_preview.get("sent",true) and rows==snapshot,"REQUEST_PREVIEW_ONLY"): return
    if not press(high.get("confirm_modal") as Control,"idExtern"): check(false,"CANCEL_MODAL"); return
    if not press(high,"idWinClose") or not press(v,"idWinClose"): check(false,"RETURN_DETAIL"); return
    await process_frame
    if not check(page.get("_detail")==null and page.call("report")==before,"LIST_RESTORED"): return
    if not page.call("_open_detail",port.call("project_config",221111001,1,0)): check(false,"BASE_DETAIL"); return
    await process_frame
    v=page.get("_detail") as Control; l=link(v)
    l.meta_clicked.emit("source_link:1")
    if not check(active(v)==null and v.last_link_route.get("reason")=="OTHER_DESTINATION_NOT_QUALIFIED","FB_EXPLICIT_FENCE"): return
    l.meta_clicked.emit("source_link:0"); await process_frame
    high=active(v)
    if not check(high!=null and high.route_session["target_id"]==221111001 and int(high.route_session["recipe"]["show"])==1,"BASE_CREATE_LINK"): return
    if not press(high,"idWinClose") or not press(v,"idWinClose") or not press(page,"idClose"): check(false,"BASE_RETURN"); return
    await process_frame
    (main.get("button_nodes").get("idZhenXing") as BaseButton).pressed.emit(); await process_frame
    var host: Control=main.get("native_page_layer") as Control
    var cards: Array=[{"instance_id":90001,"card_id":156502004,"level":30,"gear":{0:{"id":231111101,"instance_id":99001,"level":1,"enchant":1}}}]
    var inv: Array=[{"id":231111101,"instance_id":99001,"level":1,"host":90001,"slot":0}]
    var fc: Array=cards.duplicate(true); var fi: Array=inv.duplicate(true)
    if not host.call("bind_fixture",cards,30) or not host.call("bind_wearing_inventory_fixture",inv) or not host.call("_open_wearing_candidates",0): check(false,"WEARING_ENTRY"); return
    var list: Control=host.get_node_or_null("NativePage_WearingCandidates_A11O2A") as Control
    var tap: BaseButton=list.get_node_or_null("UIFabaoList/idLayer/idSprite/idDetailTap") as BaseButton
    if tap==null: check(false,"WEARING_TAP"); return
    tap.pressed.emit(); await process_frame
    v=list.get("_route_child") as Control
    if v==null: check(false,"WEARING_DETAIL"); return
    await scroll_to_link(v); await click_link(v)
    high=active(v)
    if not check(high!=null and high.route_session["target_id"]==231111101 and v.bound["instance_id"]==99001,"WEARING_REAL_LINK"): return
    if not await shot("AcquisitionLink_wearing"): quit(2); return
    if not press(high,"idWinClose") or not press(v,"idWinClose") or not press(list,"idWinClose"): check(false,"WEARING_RETURN"); return
    await process_frame
    if not check(cards==fc and inv==fi and rows==snapshot and host.get_node_or_null("NativePage_WearingCandidates_A11O2A")==null,"NO_MUTATION_FINAL_RETURN"): return
    main.queue_free(); await process_frame; await process_frame
    print("A11O5E_ACQUISITION_LINK_SMOKE_PASS checks="+str(checks)+" master_blocked=14"); quit(0)
