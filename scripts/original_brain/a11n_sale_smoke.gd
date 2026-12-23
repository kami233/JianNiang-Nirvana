extends SceneTree
const Sale=preload("res://scripts/original_brain/original_equipment_sale_stage80.gd")
const Port=preload("res://scripts/original_brain/original_upgrade_projection_stage79.gd")
var checks: int=0
var added: int=0
var n1: int=0
func check_n1(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11N1_CHECK_FAIL "+tag); quit(2); return false
    n1+=1; print("A11N1_CHECK_PASS "+tag); return true
func _initialize() -> void:
    create_timer(60).timeout.connect(func(): push_error("A11N_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11N_CHECK_FAIL "+tag); quit(2); return false
    checks+=1; print("A11N_CHECK_PASS "+tag); return true
func check_extra(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11NA_CHECK_FAIL "+tag); quit(2); return false
    added+=1; print("A11NA_CHECK_PASS "+tag); return true
func row(id: int,iid: int,lv: int,host: int=0) -> Dictionary:
    var c: Dictionary=Port.new().call("config",id)
    return {"instance_id":iid,"config":c,"fabao":{"m_fabao_id":id,"m_fabao_inst_id":iid,"m_level":lv,"m_host":host if host>0 else -1,"m_enchant_level":0,"power":int(floor(float(c["power"])+lv*float(c["power_grow"]))),"color":c["color"],"element_type":c["element_type"],"range":c["range"],"num":c["num"],"skill":c["skill"]},"location":{"where":"EQUIPPED" if host>0 else "BAG","card":host},"host_name":"宁海号" if host>0 else "","host_color":"orange" if host>0 else "white"}
func tap(n: Node,path: String) -> bool:
    var b: BaseButton=n.get_node_or_null(path) as BaseButton
    if b==null or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit(); return true
func shot(label: String) -> bool:
    var d: String=OS.get_environment("JN_A11N_CAPTURE_DIR")
    if d.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(d.path_join(label+".png"))==OK
func _run() -> void:
    var port: RefCounted=Sale.new()
    if not check(bool(port.call("load_source")) and port.get("contract")["prices"]["green"]["1"]==15 and port.get("contract")["prices"]["blue"]["1"]==60,"SOURCE_404_PRICE_ROWS"): return
    var a: Dictionary=row(221111001,101,1); var b: Dictionary=row(231111001,102,1); var c: Dictionary=row(221111001,103,20,901)
    var ass: Dictionary=a.duplicate(true); ass["instance_id"]=104; ass["fabao"]["m_fabao_inst_id"]=104; ass["fabao"]["element_type"]="xb"
    var inv: Array=[b,c,ass,a]; var frozen: Array=inv.duplicate(true)
    var sorted: Array=port.call("rows",inv,0)
    if not check(sorted.size()==2 and int(sorted[0]["instance_id"])==101 and int(sorted[1]["instance_id"])==102,"SOURCE_EXCLUDE_EQUIPPED_ASSISTANT_ASCENDING"): return
    # Synthetic detached type probes; not claimed to be six source configs.
    # Vary only the element string to isolate the numeric/string boundary.
    var probes: Array=[]
    var codes: Array=["jp","fj","gr","yl","hd","dd"]
    for j in range(codes.size()):
        var probe: Dictionary=a.duplicate(true)
        probe["instance_id"]=1001+j; probe["fabao"]["m_fabao_inst_id"]=1001+j
        probe["fabao"]["element_type"]=codes[j]; probes.append(probe)
    var probe_before: Array=probes.duplicate(true)
    var all_rows: Array=port.call("rows",probes,0)
    var base_weight: float=50.0+221111001.0*0.000001+0.001
    var all_ok: bool=all_rows.size()==6
    for j in range(all_rows.size()):
        all_ok=all_ok and int(all_rows[j]["instance_id"])==1001+j and is_equal_approx(float(all_rows[j]["weight"]),base_weight)
    if not check_extra(all_ok,"NUMERIC_ALL_NO_MATCH_BONUS"): return
    var matched: bool=true
    for j in range(codes.size()):
        var subset: Array=port.call("rows",probes,codes[j])
        var correct: bool=subset.size()==1
        if correct:
            correct=int(subset[0]["instance_id"])==1001+j and is_equal_approx(float(subset[0]["weight"]),base_weight-10000.0)
        matched=matched and correct and is_equal_approx(float(port.call("weight",probes[j],codes[(j+1)%6])),base_weight)
    if not check_extra(matched,"SIX_STRING_FILTERS_AND_EXACT_WEIGHTS"): return
    var invalid_ok: bool=true
    for invalid in ["0", "", "xb", 1, 0.0, null, false]:
        invalid_ok=invalid_ok and (port.call("rows",probes,invalid) as Array).is_empty() and is_equal_approx(float(port.call("weight",probes[0],invalid)),base_weight)
    if not check_extra(invalid_ok and probes==probe_before,"INVALID_FILTERS_FAIL_CLOSED_NO_MUTATION"): return
    var q: Dictionary=port.call("quote",inv,[101,102]); var white: Dictionary=a.duplicate(true); white["fabao"]["color"]="white"
    if not check(q["ok"] and q["money"]==75 and q["high_quality"] and not q["sent"] and not port.call("quote",inv,[103])["ok"] and not port.call("quote",inv,[101,101])["ok"] and not port.call("quote",[white],[101])["ok"],"QUOTE_AND_MISSING_PRICE_FENCES"): return
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var entry: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    if not check(entry!=null,"FORMAL_ENTRY"): return
    entry.pressed.emit(); await process_frame
    var p: Control=main.get("native_page_layer") as Control
    p.set("_all_rows",inv.duplicate(true)); p.call("bind_research_fixture",4,{})
    if not check(tap(p,"UIFabaoTabs/idPage4") and not p.get("_last_route").get("ok",true),"LEVEL4_BLOCKED"): return
    p.call("bind_research_fixture",5,{})
    if not check(tap(p,"UIFabaoTabs/idPage4") and p.call("report").get("page")==4 and p.call("report").get("rows")==2,"LEVEL5_FORMAL_SALE"): return
    await process_frame; await process_frame
    var panel: Control=p.get_node("UIFabaoTabs/UIFabaoList") as Control
    var footer: Control=panel.get_node("idBottom") as Control
    var view: Control=panel.get_node("idView") as Control
    var count: Control=panel.get_node("idCountSprite") as Control
    var cell: Control=view.get_node("idChildView/FabaoInstance_101") as Control
    if not check(view.position.y+view.size.y<=count.position.y+0.01 and count.position.y+count.size.y<=footer.position.y+0.01 and footer.position.y+footer.size.y<=panel.size.y+0.01 and cell.find_child("idLianGong",true,false)==null and cell.find_child("idFuMo",true,false)==null and cell.get_node("idSellMoney").text=="资源:15" and cell.get_node("idSellMoney").get_theme_font("font").resource_path=="res://legacy_res/UIFont/fzzy.ttf","SOURCE_CELL_AND_SAFE_FOOTER"): return
    if not await shot("EquipmentSale_list"): quit(2); return
    if not check(tap(cell,"idSaleCellTouch") and p.call("report")["selected"]==[101] and p.call("report")["quote"]["money"]==15 and tap(footer,"idOk") and p.call("report")["intent"]["reason"]=="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED","ROW_SELECTION_LOW_QUALITY_INTENT"): return
    p.call("select_filter",2)
    var empty_filter: bool=int(p.call("report")["rows"])==0 and p.call("report")["selected"]==[101]
    p.call("select_filter",1)
    var cannon_filter: bool=int(p.call("report")["rows"])==2 and p.call("report")["selected"]==[101]
    p.call("select_filter",0)
    if not check_extra(empty_filter and cannon_filter and int(p.call("report")["rows"])==2 and p.call("report")["selected"]==[101],"FORMAL_FILTER_ROUNDTRIP_PRESERVES_SELECTION"): return
    if not check(p.call("report")["selected"]==[101] and tap(footer,"idFilter"),"CATEGORY_PRESERVES_SELECTION_SCREEN_OPENS"): return
    var modal: Control=p.get("_sale_modal") as Control
    await process_frame; await process_frame
    if not check(is_instance_valid(modal) and modal.get_node("idLayer").size==Vector2(537,400) and modal.get_node("idLayer/idTitle/idTitleText").get_theme_font("font").resource_path=="res://legacy_res/UIFont/30haowei.fnt" and tap(modal,"idLayer/idXuanZeQB") and p.get("_sale_screen_colors").size()==3 and tap(modal,"idLayer/idXuanZeQB") and p.get("_sale_screen_colors").is_empty() and tap(modal,"idLayer/idErXing") and tap(modal,"idLayer/idSanXing"),"SOURCE_THREE_QUALITY_SCREEN"): return
    if not await shot("EquipmentSale_screening"): quit(2); return
    if not check(tap(modal,"idLayer/idQueRen") and p.call("report")["selected"]==[101,102] and p.call("report")["quote"]["money"]==75 and tap(footer,"idOk") and p.call("report")["intent"]["reason"]=="HIGH_QUALITY_CONFIRMATION_PENDING" and not p.call("report")["intent"]["sent"],"SCREEN_REPLACES_AND_HIGH_QUALITY_FENCED"): return
    var confirm: Control=p.get("_sale_modal") as Control
    if not is_instance_valid(confirm) or confirm.name!="SaleConfirm_A11N1" or not tap(confirm,"idLayer/idCloseBtn"):
        push_error("A11N1_CHECK_FAIL OLD_ROUTE_CANCEL"); quit(2); return
    if not check_n1(not is_instance_valid(p.get("_sale_modal")) and p.call("report")["selected"]==[101,102] and p.call("report")["intent"]["reason"]=="HIGH_QUALITY_CONFIRMATION_CANCELLED","CANCEL_PRESERVES_SELECTION"): return
    if not await shot("EquipmentSale_selected"): quit(2); return
    if not check_n1(tap(footer,"idOk") and is_instance_valid(p.get("_sale_modal")),"HIGH_QUALITY_REOPEN"): return
    confirm=p.get("_sale_modal") as Control
    var layer: Control=confirm.get_node("idLayer") as Control
    var ok: Control=layer.get_node("idOk") as Control
    var close: Control=layer.get_node("idCloseBtn") as Control
    var rich: Label=layer.get_node("idRichContent") as Label
    await process_frame; await process_frame
    if not check_n1(layer.size==Vector2(537,400) and layer.position==(p.size-layer.size)*0.5 and ok.position+ok.size*0.5==Vector2(268.5,366) and close.position+close.size*0.5==Vector2(488.5,10) and layer.get_node_or_null("idCancel")==null and layer.get_node_or_null("idExtern")==null,"SOURCE_DEFAULT_ONE_OK_GEOMETRY"): return
    if not check_n1(rich.text=="出售的装备中含有高品质装备，是否出售？" and rich.size==Vector2(330,200) and rich.position==Vector2(108.5,90) and rich.get_theme_font("font").resource_path=="res://legacy_res/UIFont/fzzy.ttf" and layer.get_node("idBottomBack/idTitleLab").text=="提 示" and ok.get_node("idText").text=="确 定","SOURCE_RICH_TEXT_LANG_AND_FONT"): return
    p.call("select_filter",2); tap(footer,"idFilter"); tap(footer,"idOk")
    if not check_n1(p.get("_sale_modal")==confirm and p.call("report")["selected"]==[101,102] and p.call("report")["filter"]==0,"MODAL_ONE_INSTANCE_AND_LIST_LOCK"): return
    if not await shot("EquipmentSale_high_quality_confirm"): quit(2); return
    if not check_n1(tap(confirm,"idLayer/idOk") and not is_instance_valid(p.get("_sale_modal")) and p.call("report")["intent"]["reason"]=="HIGH_QUALITY_CONFIRMED_TRANSACTION_BLOCKED" and not p.call("report")["intent"]["sent"] and p.call("report")["intent"]["packet_preview"]["m_fabao_inst_ids"]==[101,102],"CONFIRM_INTENT_NO_SEND"): return
    tap(footer,"idOk"); confirm=p.get("_sale_modal") as Control
    var changed: Array=frozen.duplicate(true)
    changed[0]["location"]["where"]="EQUIPPED"; changed[0]["fabao"]["m_host"]=901
    p.set("_all_rows",changed)
    if not check_n1(tap(confirm,"idLayer/idOk") and p.call("report")["intent"]["reason"]=="STALE_CONFIRMATION_BLOCKED" and not p.call("report")["intent"]["sent"],"STALE_OCCUPANCY_BLOCKED"): return
    p.set("_all_rows",frozen.duplicate(true))
    if not check(tap(p,"UIFabaoTabs/idPage1") and not is_instance_valid(p.get("_sale_footer")) and inv==frozen and p.get("_all_rows")==frozen and tap(p,"UIFabaoTabs/idClose"),"RETURN_NO_WRITE"): return
    await process_frame
    var assistant_entry: BaseButton=main.get("quick_buttons").get("idZhuShou") as BaseButton
    main.set("_a11i_fixture_level",13); assistant_entry.pressed.emit(); await process_frame
    var ap: Control=main.get("native_page_layer") as Control
    if not check_n1(is_instance_valid(ap) and ap.name=="NativePage_Assistant_A11I","FORMAL_ASSISTANT_ENTRY"): return
    var source: Dictionary=ap.get("_source")
    var arows: Array=[]
    for j in range(4):
        var id: int=[237100001,237200001,237300001,237100101][j]
        var cfg: Dictionary=source["rows"][str(id)]
        arows.append({"instance_id":201+j,"fabao":{"m_fabao_id":id,"m_fabao_inst_id":201+j,"m_host":901 if j==3 else -1,"m_level":1,"m_enchant_level":0,"element_type":cfg["element_type"],"color":cfg["color"]},"location":{"where":"EQUIPPED" if j==3 else "BAG"},"host_name":"宁海号" if j==3 else "","host_color":"orange" if j==3 else ""})
    arows.append(a.duplicate(true)); var afrozen: Array=arows.duplicate(true)
    ap.call("bind_validation_rows",arows); tap(ap,"UIAssistant/idPage2"); await process_frame; await process_frame
    var af: Control=ap.get_node("UIAssistant/idBottom") as Control
    var av: Control=ap.get_node("UIAssistant/idView") as Control
    var ac: Control=ap.get_node("UIAssistant/idCountSprite") as Control
    if not check_n1(ap.call("report")["rows"]==3 and av.position.y+av.size.y<=ac.position.y+0.01 and ac.position.y+ac.size.y<=af.position.y+0.01 and af.position.y+af.size.y<=ap.get_node("UIAssistant").size.y+0.01,"ASSISTANT_EXCLUSION_AND_SAFE_FOOTER"): return
    if not check_n1(tap(ap,"UIAssistant/idView/idChildView/AssistantInstance_201/idCellTouch") and ap.call("report")["selected"]==[201] and ap.call("report")["sale_quote"]["money"]==60 and tap(af,"idOk") and not is_instance_valid(ap.get("_sale_modal")) and ap.call("report")["sale_intent"]["reason"]=="ASSISTANT_CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED" and not ap.call("report")["sale_intent"]["sent"],"ASSISTANT_BLUE_DIRECT_NO_CONFIRM_NO_SEND"): return
    tap(af,"idFilter"); var ascreen: Control=ap.get("_sale_modal") as Control
    if not check_n1(is_instance_valid(ascreen) and tap(ascreen,"idLayer/idErXing") and tap(ascreen,"idLayer/idClose") and ap.call("report")["selected"]==[201],"ASSISTANT_SCREEN_CANCEL_PRESERVES"): return
    tap(af,"idFilter"); ascreen=ap.get("_sale_modal") as Control
    if not check_n1(is_instance_valid(ascreen) and tap(ascreen,"idLayer/idSanXing"),"ASSISTANT_SOURCE_SCREEN"): return
    if not await shot("AssistantSale_screening"): quit(2); return
    if not check_n1(tap(ascreen,"idLayer/idQueRen") and ap.call("report")["selected"]==[201,202,203] and ap.call("report")["sale_quote"]["money"]==180 and af.get_node("idSellMoney").text=="180","ASSISTANT_SCREEN_REPLACES_AND_QUOTES"): return
    if not await shot("AssistantSale_selected"): quit(2); return
    if not check_n1(tap(ap,"UIAssistant/idClassPage2") and ap.call("report")["selected"].is_empty() and af.get_node("idSellMoney").text=="0" and tap(af,"idOk") and ap.call("report")["sale_intent"]["reason"]=="EMPTY_SELECTION" and not ap.call("report")["sale_intent"].has("packet_preview"),"ASSISTANT_CLASS_RESET_AND_EMPTY_BLOCK"): return
    if not check_n1(arows==afrozen and ap.get("_all_rows")==afrozen and not ap.call("report")["gameplay_authorized"] and tap(ap,"UIAssistant/idWinClose"),"ASSISTANT_NO_MUTATION_FORMAL_CLOSE"): return
    await process_frame
    main.queue_free(); await process_frame
    if checks!=12 or added!=4 or n1!=15:
        push_error("A11NA_CHECK_FAIL COUNT_DRIFT"); quit(2); return
    print("A11N_SALE_SMOKE_PASS checks=12 prices=404 master_blocked=14")
    print("A11NA_FILTER_TYPE_SMOKE_PASS legacy=12 added=4 master_blocked=14")
    print("A11N1_SALE_CLOSURE_SMOKE_PASS legacy=16 added=15 master_blocked=14")
    quit(0)
