extends SceneTree
const Receipt = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Assets = preload("res://scripts/original_brain/original_formal_receipt_asset_owner_stage60.gd")
const Equipment = preload("res://scripts/original_brain/original_formal_equipment_response_journal_stage63.gd")
const FabaoDescProjectionScript=preload("res://scripts/original_brain/original_formal_fabaodesc_projection_stage73.gd")
var checks: int=0
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11G_CHECK_FAIL "+label)
        quit(2)
        return false
    checks+=1
    print("A11G_CHECK_PASS "+label)
    return true
func _initialize() -> void:
    call_deferred("_run")
func blank(y: int,m: int) -> Dictionary:
    return {"year":y,"month":m,"step":0,"signed_in":false,"last_claim_day":0,"items":{},"gold":0,"money":0,"schema":1}
func claim(port: RefCounted,s: Dictionary,day: int) -> Dictionary:
    s=s.duplicate(true)
    s["signed_in"]=false
    var row: Dictionary=port.call("_source_row",int(s["month"]),int(s["step"])+1)
    if row.is_empty(): return {}
    var cid: int=int(row["item_id"])
    var typ: int=int(row["runtime_type"])
    var qty: int=int(row["local_quantity"])
    var n: Dictionary=s.duplicate(true)
    n["step"]=int(n["step"])+1
    n["signed_in"]=true
    n["last_claim_day"]=day
    if typ==3: n["money"]=int(n["money"])+qty
    elif typ==4: n["gold"]=int(n["gold"])+qty
    else: n["items"][str(cid)]=int(n["items"].get(str(cid),0))+qty
    var p: Dictionary=port.call("prepare",s,n,cid,typ,qty,day)
    return p.get("state",{}) if p.get("ok",false) else {}
func capture(label: String) -> bool:
    var dir: String=OS.get_environment("JN_A11G_CAPTURE_DIR")
    if dir.is_empty(): return true
    var img: Image=root.get_texture().get_image()
    if img==null or img.save_png(dir.path_join(label+".png"))!=OK: return false
    print("A11G_SCREENSHOT_CAPTURED "+label)
    return true

func profile(level: int) -> Dictionary:
    return {"m_name":"A11G验收","m_level":level,"m_exp":32,"m_money":12345,"m_gold":678,"m_energy":100,"m_total_gold_charged":5000,"m_num_card_slots":144,"m_icon":0}
func _run() -> void:
    var projection: RefCounted=FabaoDescProjectionScript.new()
    var oracle: Dictionary=projection.call("_data")
    if not check(oracle.get("rows",{}).size()==1816 and oracle.get("excluded_aux",[]).size()==186 and oracle.get("source_errors",{}).size()==104 and oracle.get("counts",{}).get("prop_cases")==1932,"SOURCE_ORACLE_COUNTS"): return
    var config: Dictionary=projection.call("project_config",221111001,1)
    if not check(config.get("ok",false) and config.get("power")==84 and config.get("mode")=="CONFIG_PREVIEW" and config.get("instance_id")==0 and config["info"]["skill"]=="伤害" and config["info"]["range"]=="单体" and config["info"]["rate"]=="平常","CONFIG_PREVIEW_SOURCE_FIELDS"): return
    var up: Dictionary=projection.call("project_config",221111001,4,6)
    if not check(up.get("ok",false) and up.get("power")==96 and up["props"][0]["color"]=="BDFFF1" and up["props"][0]["text"]=="装备伤害+1.3%" and config["props"][0]["color"]=="C8C7C5","SOURCE_ENCHANT_AND_LEVEL"): return
    if not check(not projection.call("project_config",227000001,1).get("ok",true) and not projection.call("project_config",221111201,1).get("ok",true) and not projection.call("project_config",-1,1).get("ok",true),"AUX_MISSING_REFERENCE_UNKNOWN_FENCES"): return
    var main: Node=load("res://Main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var btn: TextureButton=main.get("quick_buttons").get("idZhuangBei")
    if not check(is_instance_valid(btn),"FORMAL_ENTRY_BUTTON"): return
    btn.pressed.emit()
    await process_frame
    var page: Control=main.get("native_page_layer")
    if not check(is_instance_valid(page) and page.name=="NativePage_FabaoTabs_A11F","FORMAL_LIST"): return
    var real: Dictionary=page.call("report")
    var port: RefCounted=Receipt.new()
    var s: Dictionary=blank(2026,11)
    for day in range(1,4): s=claim(port,s,day)
    var state_projection: Dictionary=port.call("card_state_projection",s)
    var gear: RefCounted=Equipment.new()
    var gain: Dictionary=gear.call("prepare",s,state_projection,"guide0","GUIDE_GAIN",{"guide_id":0,"code":9002013,"m_type":1,"m_item_id":221111001,"m_item_inst_id":101,"m_level":1})
    if not check(gain.get("ok",false),"GUIDE_RESPONSE_FIXTURE"): return
    var bag: Dictionary={"ok":true,"exists":true,"state":gain["state"]}
    var frozen: Dictionary=bag.duplicate(true)
    page.call("bind_snapshot",bag)
    var cell: Control=page.find_child("FabaoInstance_101",true,false) as Control
    if not check(is_instance_valid(cell),"BAG_CELL"): return
    cell.find_child("idSprite",true,false).pressed.emit()
    if not check(not page.get("_last_route").get("ok",true) and page.get("_detail")==null,"NORMAL_ROUTE_BLOCKED"): return
    page.call("bind_detail_fixture",bag,profile(5))
    cell=page.find_child("FabaoInstance_101",true,false) as Control
    cell.find_child("idSprite",true,false).pressed.emit()
    if not check(page.get("_last_route").get("message")=="6级开启" and page.get("_detail")==null,"SOURCE_LEVEL_FIVE_BLOCKED"): return
    page.call("bind_detail_fixture",bag,profile(6))
    cell=page.find_child("FabaoInstance_101",true,false) as Control
    cell.find_child("idSprite",true,false).pressed.emit()
    var detail: Control=page.get("_detail")
    if not check(is_instance_valid(detail) and page.get("_last_route").get("ok",false) and not page.get_node("UIFabaoTabs").visible,"SOURCE_LEVEL_SIX_ROUTE"): return
    if not check(detail.get("bound").get("instance_id")==101 and detail.get("bound").get("mode")=="OWNED_INSTANCE" and detail.find_child("idPower",true,false).find_child("idOldValue",true,false).text=="84" and detail.find_child("idName",true,false).text=="厄利孔机炮" and detail.get("missing")==[],"ACTUAL_OWNED_DETAIL_NODES"): return
    if not check(detail.find_child("idSkillName",true,false).text=="伤害" and detail.find_child("idRate",true,false).text=="平常" and detail.find_child("idSpecailCards",true,false).text=="无" and detail.find_child("idPowerRatio",true,false).text=="装备威力+50%" and detail.find_child("idEnchantLevel",true,false).text=="0 级开发","SOURCE_DESCRIPTION_FIELDS"): return
    await process_frame
    await process_frame
    var desc: Label=detail.find_child("idDesc",true,false) as Label
    var dim: Control=detail.find_child("idDescDim",true,false) as Control
    var title: Label=detail.find_child("idFullWinTitle",true,false) as Label
    var section_title: Label=detail.find_child("idMainTitle",true,false) as Label
    var level_label: Label=detail.find_child("idLevel",true,false) as Label
    if not check(desc.get_theme_font("font").resource_path.ends_with("/fzzy.ttf") and desc.get_theme_font_size("font_size")==25,"SOURCE_DEFAULT_TTF_25"): return
    if not check(title.get_theme_font("font").resource_path.ends_with("/30haohan.fnt") and section_title.get_theme_font("font")==title.get_theme_font("font") and title.get_theme_font_size("font_size")==30 and title.get_theme_font("font").has_char(35013),"SOURCE_TITLE_BITMAP_30"): return
    if not check(level_label.get_theme_font("font").resource_path.ends_with("/20fangzheng.fnt") and level_label.get_theme_font_size("font_size")==20 and level_label.get_theme_font("font").has_char(49),"SOURCE_LEVEL_BITMAP_20"): return
    if not check(is_instance_valid(dim) and dim.position.is_equal_approx(Vector2(170,227)) and dim.size.is_equal_approx(Vector2(380,100)) and dim.clip_contents and desc.size.is_equal_approx(Vector2(380,100)),"SOURCE_DESC_DIM_ANCHOR"): return
    if not check(desc.clip_text and desc.autowrap_mode==TextServer.AUTOWRAP_WORD_SMART and desc.get_combined_minimum_size().x<=380 and desc.get_line_count()>=2 and desc.get_line_count()==desc.get_visible_line_count() and desc.text==config["info"]["desc"],"DESC_WRAP_NO_LOST_TEXT"): return
    var enchant: Label=detail.find_child("idEnchantProp1",true,false) as Label
    if not check(enchant.position.is_equal_approx(Vector2(170,86)) and enchant.size.is_equal_approx(Vector2(430,60)) and enchant.get_theme_font("font")==desc.get_theme_font("font"),"SOURCE_ENCHANT_DIM"): return
    var link: RichTextLabel=detail.find_child("idGetPathLink",true,false) as RichTextLabel
    if not check(is_instance_valid(link) and link.size.is_equal_approx(Vector2(453,188)) and link.get_theme_constant("line_separation")==15 and link.get_theme_font("normal_font")==desc.get_theme_font("font") and not link.scroll_active and link.text.contains("[/u]•") and link.text.contains("\n"),"SOURCE_LINK_PAIR_FORMAT"): return
    var viewport: ScrollContainer=detail.find_child("idDescView",true,false) as ScrollContainer
    if not check(viewport.size.is_equal_approx(Vector2(580,688)) and viewport.clip_contents and viewport.get_node("idDescContent").size.is_equal_approx(Vector2(580,870)),"SOURCE_SCROLL_VIEW_CONTENT"): return
    print("A11G2_LAYOUT_REPORT desc_rect=",desc.get_rect()," lines=",desc.get_line_count()," visible_lines=",desc.get_visible_line_count()," font=",desc.get_theme_font("font").resource_path)
    var back: TextureButton=detail.find_child("idWinClose",true,false) as TextureButton
    if not check(is_instance_valid(back) and back.is_visible_in_tree() and back.pressed.get_connections().size()==1 and not page.get_node("UIFabaoTabs").is_visible_in_tree(),"ONE_VISIBLE_BACK_OWNER"): return
    if not OS.get_environment("JN_A11G_CAPTURE_DIR").is_empty():
        await process_frame
        await RenderingServer.frame_post_draw
        if not capture("FabaoDesc_owned_lv1"): quit(2); return
        var scroll: ScrollContainer=detail.find_child("idDescView",true,false) as ScrollContainer
        scroll.scroll_vertical=182
        await process_frame
        await RenderingServer.frame_post_draw
        if not capture("FabaoDesc_owned_scroll"): quit(2); return
    back.pressed.emit()
    if not check(page.get("_detail")==null and page.get_node("UIFabaoTabs").visible and page.find_child("FabaoInstance_101",true,false)==cell,"RETURN_SAME_LIST"): return
    var helper: RefCounted=Assets.new()
    var a: int=helper.call("local_card_id",2026,11,3)
    var equip: Dictionary=gear.call("prepare",gain["state"],state_projection,"equip0","EQUIP",{"card":a,"slot":0,"fabao":101,"from_card":false,"from_id":0})
    if not check(equip.get("ok",false),"EQUIP_RESPONSE_FIXTURE"): return
    var leveled: Dictionary=gear.call("prepare",equip["state"],state_projection,"level0","LEVEL",{"fabao":101,"level":4})
    if not check(leveled.get("ok",false),"LEVEL_RESPONSE_FIXTURE"): return
    page.call("bind_detail_fixture",{"ok":true,"exists":true,"state":leveled["state"]},profile(6))
    cell=page.find_child("FabaoInstance_101",true,false) as Control
    cell.find_child("idSprite",true,false).pressed.emit()
    detail=page.get("_detail")
    if not check(is_instance_valid(detail) and detail.get("bound").get("location",{}).get("where")=="EQUIPPED" and detail.find_child("idPower",true,false).find_child("idOldValue",true,false).text=="96" and detail.find_child("idLevel",true,false).text=="4","EQUIPPED_LEVEL_FOUR_REBIND"): return
    if not OS.get_environment("JN_A11G_CAPTURE_DIR").is_empty():
        await process_frame
        await RenderingServer.frame_post_draw
        if not capture("FabaoDesc_equipped_lv4"): quit(2); return
    page.call("refresh_real")
    if not check(page.get("_detail")==null and page.get("_detail_profile").is_empty() and page.call("report")==real and bag==frozen,"REFRESH_CLEARS_FIXTURE_NO_WRITE"): return
    var list_back: TextureButton=page.find_child("idClose",true,false) as TextureButton
    list_back.pressed.emit()
    await process_frame
    if not check(main.get("native_page_layer")==null and not is_instance_valid(page),"FORMAL_CLOSE"): return
    main.queue_free()
    await process_frame
    print("A11G2_FABAODESC_BLUEPRINT_SMOKE_PASS checks=%d master_blocked=14"%checks)
    quit(0)
