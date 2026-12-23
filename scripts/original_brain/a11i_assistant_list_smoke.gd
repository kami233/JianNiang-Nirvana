extends SceneTree
var checks: int=0
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11I_CHECK_FAIL "+label)
        quit(2)
        return false
    checks+=1
    print("A11I_CHECK_PASS "+label)
    return true
func _initialize() -> void:
    create_timer(30.0).timeout.connect(func(): push_error("A11I_CHECK_FAIL WATCHDOG"); quit(3))
    call_deferred("_run")
func capture(label: String) -> bool:
    var dir: String=OS.get_environment("JN_A11I_CAPTURE_DIR")
    if dir.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(dir.path_join(label+".png"))==OK
func press(p: Node,id: String) -> void:
    var b: BaseButton=p.find_child(id,true,false) as BaseButton
    if b!=null: b.pressed.emit()
func _run() -> void:
    print("A11I_STEP FORMAL_MAIN")
    var main: Node=load("res://Main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var buttons: Dictionary=main.get("quick_buttons")
    var btn: TextureButton=buttons.get("idZhuShou") as TextureButton
    if not check(is_instance_valid(btn),"FORMAL_ASSISTANT_ENTRY"): return
    main.set("_a11i_fixture_level",12)
    btn.pressed.emit()
    if not check(main.get("native_page_layer")==null and main.get("_a11i_last_entry").get("reason")=="13级开启","SOURCE_LEVEL_12_BLOCKED"): return
    main.set("_a11i_fixture_level",13)
    btn.pressed.emit()
    await process_frame
    var page: Control=main.get("native_page_layer") as Control
    if not check(is_instance_valid(page) and page.name=="NativePage_Assistant_A11I" and main.get("_a11i_fixture_level")==-1,"SOURCE_LEVEL_13_ENTRY_ONE_SHOT"): return
    var source: Dictionary=page.get("_source")
    var all_valid: bool=source.get("rows",{}).size()==186 and int(source.get("gate_level",0))==13
    var class_counts: Array[int]=[0,0,0]
    for key in source.get("rows",{}):
        var cfg: Dictionary=source["rows"][key]
        var elem: String=str(cfg["element_type"])
        var cls: int=["xb","yb","tb"].find(elem)
        if cls<0:
            all_valid=false
            continue
        class_counts[cls]+=1
        var candidate: Dictionary={"fabao":cfg,"location":{"where":"BAG"}}
        for filter in range(4):
            all_valid=all_valid and page.call("source_accept",candidate,1,filter)==(filter==0 or filter==cls+1)
        for rel in ["Fabaos/MiniFabaos/"+str(cfg["c_icon"])+".png","UIIcon/Enchant/"+str(cfg["prop_icon"]),"UIPlay/bj-"+str(cfg["color"])+".png","UIIcon/iconKuang/equie-"+str(cfg["color"])+".png","UIIcon/EquipType/elem-"+elem+".png"]:
            all_valid=all_valid and page.call("_tex",rel)!=null
    if not check(all_valid and class_counts==[62,62,62],"ALL_SOURCE_CONFIGS_FILTERS_TEXTURE_LOAD"): return
    page.call("bind_validation_rows",[])
    await process_frame
    if not check(page.find_child("idNothing",true,false).visible and page.call("report").get("rows")==0,"EMPTY_SOURCE_MESSAGE"): return
    if not await capture("AssistantList_empty"): quit(2); return
    var rows: Array=[]
    var ids: Array[int]=[237200001,237100001,237100101,237300001,237100002]
    for j in range(ids.size()):
        var cfg: Dictionary=source["rows"][str(ids[j])]
        rows.append({"instance_id":101+j,"fabao":{"m_fabao_id":ids[j],"m_fabao_inst_id":101+j,"m_host":901 if j>=3 else -1,"m_level":1,"m_enchant_level":0,"element_type":cfg["element_type"],"color":cfg["color"]},"location":{"where":"EQUIPPED" if j>=3 else "BAG"},"host_name":"宁海号" if j>=3 else "","host_color":"orange" if j>=3 else ""})
    rows.insert(0,{"instance_id":99,"fabao":{"m_fabao_id":221111001,"element_type":"jp"},"location":{"where":"BAG"}})
    var frozen: Array=rows.duplicate(true)
    page.call("bind_validation_rows",rows)
    await process_frame
    var view_rows: Array=page.get("_rows")
    if not check(view_rows.size()==5 and int(view_rows[0]["instance_id"])==101 and int(view_rows[4]["instance_id"])==105,"BAG_THEN_EQUIPPED_NO_SORT_ORDINARY_EXCLUDED"): return
    var cell: Control=page.find_child("AssistantInstance_102",true,false) as Control
    if not check(is_instance_valid(cell) and cell.custom_minimum_size==Vector2(640,128) and cell.find_child("idName",true,false).text=="枪炮君" and cell.find_child("idEncNum",true,false).text=="+50.4" and not cell.find_child("idLevel",true,false).visible and not cell.find_child("idKaiFaLevelDi",true,false).visible and cell.find_child("idFuMo",true,false).disabled,"CELL_SOURCE_FIELDS_AND_HIDDEN_LEVELS"): return
    if not await capture("AssistantList_owned_fixture"): quit(2); return
    var counts: Array[int]=[5,3,1,1]
    var filters_ok: bool=true
    for j in range(4):
        press(page,"idClassPage"+str(j+1))
        filters_ok=filters_ok and int(page.call("report").get("rows"))==counts[j]
    if not check(filters_ok,"FOUR_REAL_FILTER_BUTTONS"): return
    press(page,"idClassPage1")
    var detail_ok: bool=true
    for iid in [101,102,103,104]:
        var c: Node=page.find_child("AssistantInstance_"+str(iid),true,false)
        if c==null: quit(2); return
        press(c,"idCellTouch")
        await process_frame
        var detail: Control=page.get("_detail") as Control
        if not is_instance_valid(detail):
            push_error("A11I_CHECK_FAIL DETAIL_ROUTE "+str(page.get("_last_route")))
            quit(2); return
        detail.call("sync_source_link_position")
        await process_frame
        detail_ok=detail_ok and detail.name=="NativePage_AssistantDesc_A11H" and not page.get_node("UIAssistant").visible and detail.find_child("idUseForName",true,false).text=="所有舰型"
        if iid==102:
            if not await capture("AssistantList_to_detail"): quit(2); return
        press(detail,"idWinClose")
        detail_ok=detail_ok and not detail.is_inside_tree() and page.get_node("UIAssistant").visible
        await process_frame
    if not check(detail_ok,"FOUR_CERTIFIED_DETAILS_REAL_CELL_ROUTE_AND_RETURN"): return
    press(page.find_child("AssistantInstance_105",true,false),"idCellTouch")
    var fifth: Control=page.get("_detail") as Control
    if not check(is_instance_valid(fifth) and fifth.get("bound")["fabao_id"]==237100002 and fifth.get("bound")["instance_id"]==0,"FIFTH_SOURCE_DETAIL_AVAILABLE"): return
    press(fifth,"idWinClose")
    await process_frame
    press(page,"idPage2")
    await process_frame
    if not check(page.call("report").get("rows")==3 and page.find_child("idBottom",true,false).visible and page.find_child("AssistantInstance_104",true,false)==null,"SELL_EXCLUDES_EQUIPPED"): return
    press(page.find_child("AssistantInstance_102",true,false),"idCellTouch")
    var price: int=int(source["prices"]["blue"]["1"])
    if not check(page.call("report").get("selected")==[102] and page.find_child("idBottom",true,false).find_child("idSellMoney",true,false).text==str(price) and not page.find_child("idOk",true,false).disabled and not page.find_child("idFilter",true,false).disabled and not page.call("report")["sale_quote"]["sent"],"SALE_SELECTION_SOURCE_PRICE_NO_WRITE"): return
    if not await capture("AssistantList_sell_fixture"): quit(2); return
    press(page,"idClassPage2")
    if not check(page.call("report").get("selected").is_empty() and page.find_child("idBottom",true,false).find_child("idSellMoney",true,false).text=="0","FILTER_RESETS_SELECTION"): return
    page.call("refresh_real")
    if not check(rows==frozen and not page.call("report").get("fixture") and not page.call("report").get("gameplay_authorized") and page.call("report").get("missing_resources").is_empty(),"DETACHED_FIXTURE_REFRESH_RESOURCES"): return
    press(page,"idWinClose")
    await process_frame
    if not check(main.get("native_page_layer")==null and not is_instance_valid(page),"FORMAL_CLOSE"): return
    main.queue_free()
    await process_frame
    print("A11I_ASSISTANT_LIST_SMOKE_PASS checks=%d configs=186 master_blocked=14"%checks)
    quit(0)
