extends SceneTree
const Recipe=preload("res://scripts/original_brain/original_research_recipe_stage76.gd")
const View=preload("res://scripts/original_brain/original_formal_research_detail_stage76b.gd")
const Item=preload("res://scripts/original_brain/original_research_itemdesc_stage76c.gd")
var checks: int=0
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11J3_CHECK_FAIL "+label); quit(2); return false
    checks+=1; print("A11J3_CHECK_PASS "+label); return true
func press(p: Node,id: String) -> bool:
    var b: BaseButton=p.find_child(id,true,false) as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit(); return true
func text(p: Node,id: String) -> String:
    var l: Label=p.find_child(id,true,false) as Label
    return l.text if l!=null else "<missing>"
func font_ok(p: Node,id: String,path: String,fs: int) -> bool:
    var l: Label=p.find_child(id,true,false) as Label
    return l!=null and l.has_theme_font_override("font") and l.get_theme_font("font").resource_path==path and l.get_theme_font_size("font_size")==fs
# A11J3A: UIItemBase/idBack is a sprite; the popup's own idBack is a button.
# Use the inherited popup's exact direct-child path; never rename source IDs.
func press_itemdesc_close(modal: Control) -> bool:
    if not is_instance_valid(modal):
        print("A11J3A_CLOSE_ROUTE missing_modal")
        return false
    var icon_back: Node=modal.get_node_or_null("idFBDescLayer/idHeadImage/idBack")
    var close_node: Node=modal.get_node_or_null("idFBDescLayer/idBack")
    var close_button: BaseButton=close_node as BaseButton
    var ok: bool=icon_back is TextureRect and close_button!=null and not close_button.disabled and close_button.is_visible_in_tree() and close_button.pressed.get_connections().size()>0
    print("A11J3A_CLOSE_ROUTE icon_class=",icon_back.get_class() if icon_back!=null else "MISSING"," close_class=",close_node.get_class() if close_node!=null else "MISSING"," exact_path=idFBDescLayer/idBack ready=",ok)
    if not ok: return false
    close_button.pressed.emit()
    return true
func capture(label: String) -> bool:
    var dir: String=OS.get_environment("JN_A11J3_CAPTURE_DIR")
    if dir.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(dir.path_join(label+".png"))==OK
func _initialize() -> void:
    create_timer(55.0).timeout.connect(func(): push_error("A11J3_CHECK_FAIL WATCHDOG"); quit(3))
    call_deferred("_run")
func _run() -> void:
    print("A11J3_STEP ALL_MATERIAL_SOURCE_METADATA_AND_RESOURCES")
    var c: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(View.SOURCE))
    var source: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A8S_ORIGINAL_ITEM_RECIPE_CONTRACT.json"))
    if not check(c["materials"].size()==52 and source["item_metadata"].size()==569,"SOURCE_52_MATERIAL_CONFIGS"): return
    # Headless direct instantiation inside the formal project. No extra project.
    var probe:=Control.new(); probe.size=Vector2(640,1138); root.add_child(probe)
    var all_ok: bool=true
    var fonts_ok: bool=true
    var rows_ok: bool=true
    var count: int=0
    var regex:=RegEx.new(); regex.compile("【(.*?)】(.*?)【(.*?)】")
    for key in c["materials"]:
        var v: Control=Item.new(); probe.add_child(v)
        var expected: Dictionary=source["item_metadata"][key]
        if not bool(v.call("configure_research_item",probe,int(key))):
            print("A11J3_ITEM_RESOURCE_FAIL "+key+" "+JSON.stringify(v.get("resources_missing")))
            probe.remove_child(v); v.free(); all_ok=false; continue
        var card: Control=v.get("content").get_node("idHeadImage") as Control
        var head: TextureRect=card.get_node("idHeadImage") as TextureRect
        var is_scroll: bool=int(expected["c_item_type"])==16
        var expected_icon: String="res://legacy_res/"+("Fabaos/MiniFabaos/" if is_scroll else "Items/MiniItems/")+str(expected["c_icon"])+".png"
        all_ok=all_ok and text(v,"idName")==expected["name"] and text(v,"idDesc")==" "+str(expected["c_desc"]) and head.texture!=null and head.texture.resource_path==expected_icon and card.has_node("idRecipeBg")==is_scroll and not v.find_child("idCount",true,false).visible and not v.find_child("idCountDes",true,false).visible and text(card,"idNum")==""
        fonts_ok=fonts_ok and font_ok(v,"idName",Item.RESEARCH_BODY,25) and font_ok(v,"idDesc",Item.RESEARCH_BODY,20) and font_ok(v,"idTitle",Item.RESEARCH_TITLE,30)
        var list: VBoxContainer=v.find_child("idItemView",true,false) as VBoxContainer
        var matches: Array=regex.search_all(str(expected["c_get"]))
        rows_ok=rows_ok and int(list.get_meta("row_count",-1))==matches.size()
        for i in range(matches.size()):
            var node: Node=list.get_child(i)
            rows_ok=rows_ok and str(node.get_meta("t_link",""))==matches[i].get_string(1) and str(node.get_meta("t_name",""))==matches[i].get_string(2) and font_ok(node,"idHeadDesc",Item.RESEARCH_BODY,25)
            if matches[i].get_string(1)!="": rows_ok=rows_ok and font_ok(node,"ButtonLabel","res://legacy_res/UIFont/25haohan.fnt",25)
        count+=1
        probe.remove_child(v); v.free()
    probe.free()
    if not check(all_ok and count==52,"ALL_52_SOURCE_METADATA_ICON_AND_HIDDEN_COUNT"): return
    if not check(fonts_ok,"ITEMDESC_SOURCE_FONTS"): return
    if not check(rows_ok,"ALL_SOURCE_LINK_ROWS_AND_CELL_FONTS"): return
    print("A11J3_STEP FORMAL_ENTRY")
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var button: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    if not check(button!=null,"FORMAL_EQUIPMENT_ENTRY"): return
    button.pressed.emit(); await process_frame
    var p: Control=main.get("native_page_layer") as Control
    if p==null: check(false,"FORMAL_PAGE_MISSING"); return
    var fixture: Dictionary={"421111001":1,"421000001":5,"421000002":5,"421000003":5,"421000004":5}
    p.call("bind_research_fixture",7,fixture); p.call("bind_research_money_fixture",5000); press(p,"idPage2"); await process_frame
    var cell: Node=p.find_child("ResearchConfig_221111001",true,false)
    if cell==null or not press(cell,"idSprite"): check(false,"FORMAL_CELL_MISSING"); return
    await process_frame
    var view: Control=p.get("_research_detail") as Control
    if not check(view!=null,"FORMAL_RESEARCH_DETAIL"): return
    var prior: Dictionary=view.get("bound").duplicate(true)
    var slot: Node=view.find_child("idItem1",true,false)
    press(slot,"idMaterialTap"); await process_frame
    var modal: Control=view.get("child_detail") as Control
    if not check(modal!=null and int(modal.get("source_item_id"))==421111001 and str(modal.get("route"))=="ItemDesc" and view.get("last_intent").get("route")=="ITEMDESC_SOURCE_READONLY","BLUEPRINT_REAL_BUTTON_ROUTE"): return
    if not await capture("ResearchInteraction_blueprint"): quit(2); return
    press(slot,"idMaterialTap")
    if not check(is_same(modal,view.get("child_detail")) and view.get("last_intent").get("route")=="ITEMDESC_ALREADY_OPEN","SINGLE_MODAL_GUARD"): return
    if not press_itemdesc_close(modal): check(false,"BLUEPRINT_CLOSE_BUTTON_PATH"); return
    await process_frame; await process_frame
    var modal_released: bool=not is_instance_valid(modal)
    var owner_clear: bool=not bool(view.call("_has_child_detail"))
    var recipe_same: bool=view.get("bound")==prior
    print("A11J3A_RETURN_STATE released=",modal_released," owner_clear=",owner_clear," view_visible=",view.is_visible_in_tree()," recipe_same=",recipe_same)
    if not check(modal_released and owner_clear and view.is_visible_in_tree() and recipe_same,"BLUEPRINT_CLOSE_RETURNS_SAME_RECIPE"): return
    press(view.find_child("idItem2",true,false),"idMaterialTap"); await process_frame
    modal=view.get("child_detail") as Control
    if not check(modal!=null and int(modal.get("source_item_id"))==421000001 and text(modal,"idName")=="黑火药","MATERIAL_REAL_BUTTON_ROUTE"): return
    if not await capture("ResearchInteraction_material"): quit(2); return
    var path_button: BaseButton=modal.find_child("idGo",true,false) as BaseButton
    if path_button==null: check(false,"SOURCE_LINK_BUTTON_MISSING"); return
    path_button.pressed.emit(); await process_frame; await process_frame
    var request: Dictionary=view.get_meta("a11j3_last_path_request",{})
    if not check(not is_instance_valid(modal) and request.get("target")=="XIANDING" and request.get("action")=="BLOCKED_DESTINATION_NOT_QUALIFIED" and not request.get("gameplay_authorized",true),"SOURCE_LINK_INTENT_CLOSE_NO_FAKE_NAVIGATION"): return
    press(view,"idTargetFabaoTap"); await process_frame
    var target: Control=view.get("child_detail") as Control
    if not check(target!=null and target.get("bound").get("mode")=="CONFIG_PREVIEW" and int(target.get("bound").get("level",0))==1 and text(target,"idName")=="厄利孔机炮","CERTIFIED_TARGET_CONFIG_PREVIEW"): return
    if not await capture("ResearchInteraction_target"): quit(2); return
    press(target,"idWinClose"); await process_frame; await process_frame
    if not check(not is_instance_valid(target) and view.get("bound")==prior and view.visible,"TARGET_CLOSE_PRESERVES_RECIPE"): return
    press(view,"idRouteTap"); await process_frame
    var report: Dictionary=view.call("report")
    if not check(report.get("selected_route_index")==1 and report.get("route_selection_count")==1 and report.get("visible_route_count")==1 and report.get("route_ids")==[221111001] and view.get("bound")==prior,"BASE_ROUTE_REAL_BUTTON_RESELECT"): return
    var other_id: int=0
    for id in c["default_ids"]:
        if int(id)!=221111001: other_id=int(id); break
    var r: RefCounted=Recipe.new(); r.call("load_source")
    var rec: Dictionary=r.call("recipe",other_id); var qty: Dictionary={}
    for item in rec["materials"]: qty[str(int(item["item_id"]))]=int(item["num"])
    var other: Control=View.new(); root.add_child(other)
    if not bool(other.call("configure",r.call("preview",other_id,qty,true),int(rec["money"]))): check(false,"OTHER_RECIPE_CONFIGURE"); return
    press(other,"idTargetFabaoTap")
    var other_report: Dictionary=other.call("report")
    var other_target: Control=other.get("child_detail") as Control
    if not check(is_instance_valid(other_target) and int(other_target.get("bound").get("fabao_id",0))==other_id and text(other_target,"idName")==rec["config"]["name"] and other.get("last_intent").get("route")=="FABAO_DESC_CONFIG_PREVIEW" and other_report.get("visible_route_count")==1,"QUALIFIED_OTHER_TARGET_AND_BASE_ROUTE"): return
    press(other_target,"idWinClose"); await process_frame; await process_frame
    if is_instance_valid(other_target) or other.get("child_detail")!=null: push_error("A11J3_CHECK_FAIL OTHER_TARGET_RETURN"); quit(2); return
    other.free()
    var craft: BaseButton=view.find_child("idFabaoCreate",true,false) as BaseButton
    if not check(craft.disabled and not craft.get_meta("transaction_authorized",true) and not report.get("gameplay_authorized",true) and report.get("master_blocked")==14,"TRANSACTION_AND_MASTER_STILL_FENCED"): return
    press(view,"idWinClose"); await process_frame; await process_frame
    if p.get("_research_detail")!=null or not p.get_node("UIFabaoTabs").visible: check(false,"LIST_RETURN"); return
    press(p,"idPage1"); press(p,"idClose"); await process_frame
    if not check(main.get("native_page_layer")==null and not is_instance_valid(p),"FORMAL_CLOSE"): return
    main.queue_free(); await process_frame
    print("A11J3_RESEARCH_INTERACTION_SMOKE_PASS checks=17 materials=52 master_blocked=14")
    quit(0)
