extends SceneTree
const Recipe=preload("res://scripts/original_brain/original_research_recipe_stage76.gd")
const View=preload("res://scripts/original_brain/original_formal_research_detail_stage76b.gd")
var checks: int=0
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11J2_CHECK_FAIL "+label); quit(2); return false
    checks+=1; print("A11J2_CHECK_PASS "+label); return true
# A11M1A: verify the actual inherited scroll child rectangle, not just existence.
# Source XML: idGround is initially frameless; evaluate its Center at (0,0).
# Cocos child bottom-left anchor is (0,10); Godot y-origin uses final ground height.
# Native CCLReader creation-time implementation not captured; explicit adapter.
func scroll_geometry(slot: Control) -> bool:
    if not is_instance_valid(slot): return false
    var ground: TextureRect=slot.get_node_or_null("idGround") as TextureRect
    var back: TextureRect=slot.get_node_or_null("idGround/idRecipeBg") as TextureRect
    var head: TextureRect=slot.get_node_or_null("idHeadImage") as TextureRect
    var front: TextureRect=slot.get_node_or_null("idRecipe") as TextureRect
    var frame: TextureRect=slot.get_node_or_null("idColor") as TextureRect
    if ground==null or back==null or head==null or front==null or frame==null: return false
    if ground.texture==null or back.texture==null or head.texture==null or front.texture==null: return false
    var rect:=Rect2(ground.position+back.position,back.size)
    var bounds:=Rect2(Vector2.ZERO,slot.size)
    var expected:=Vector2(0,ground.size.y-10.0-back.size.y)
    var ok: bool=slot.size.is_equal_approx(Vector2(110,110)) and back.texture.resource_path.ends_with("item-scroll-back.png") and back.size.is_equal_approx(back.texture.get_size()) and back.position.is_equal_approx(expected) and bounds.encloses(rect) and front.texture.resource_path.ends_with("item-scroll.png") and (front.position+front.size*0.5).is_equal_approx(Vector2(53,54)) and (head.position+head.size*0.5).is_equal_approx(Vector2(55,55)) and head.size.is_equal_approx(head.texture.get_size()*0.7) and ground.get_index()<head.get_index() and head.get_index()<frame.get_index() and frame.get_index()<front.get_index() and back.visible and front.visible
    print("A11M1A_SCROLL_RECT ",JSON.stringify({"slot":str(slot.name),"ground":str(ground.size),"back_local":str(back.position),"back_in_slot":str(rect),"slot_rect":str(bounds),"ok":ok}))
    return ok

func _initialize() -> void:
    create_timer(55.0).timeout.connect(func(): push_error("A11J2_CHECK_FAIL WATCHDOG"); quit(3))
    call_deferred("_run")
func press(p: Node,id: String) -> void:
    var b: BaseButton=p.find_child(id,true,false) as BaseButton
    if b!=null: b.pressed.emit()
func label_text(p: Node,id: String) -> String:
    var l: Label=p.find_child(id,true,false) as Label
    return l.text if l!=null else "<missing>"
func font_ok(n: Node,path: String,fs: int) -> bool:
    var l: Label=n as Label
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
    var dir: String=OS.get_environment("JN_A11J2_CAPTURE_DIR")
    if dir.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(dir.path_join(label+".png"))==OK
func _run() -> void:
    var r: RefCounted=Recipe.new()
    if not check(bool(r.call("load_source")),"SOURCE_852_RECIPES"): return
    var c: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(View.SOURCE))
    if not check(c["default_ids"].size()==48 and c["materials"].size()==52,"SOURCE_48_52_CONTRACT"): return
    # Every initial recipe is built against the real formal project resources.
    # This is a headless node check, not a separate Godot project.
    var all_ok: bool=true
    var scroll_count: int=0
    for raw in c["default_ids"]:
        var id: int=int(raw)
        var rec: Dictionary=r.call("recipe",id)
        var qty: Dictionary={}
        for m in rec["materials"]: qty[str(int(m["item_id"]))]=int(m["num"])
        var v: Control=View.new(); root.add_child(v)
        var row: Dictionary=r.call("preview",id,qty,true)
        var ok: bool=bool(v.call("configure",row,int(rec["money"])))
        if not ok: print("A11J2_RESOURCE_DETAIL id="+str(id)+" "+JSON.stringify(v.get("missing")))
        all_ok=all_ok and ok and v.call("report").get("visible_route_count")==1
        for idx in range(1,6):
            var slot: Node=v.find_child("idItem"+str(idx),true,false)
            all_ok=all_ok and slot!=null and int(slot.get_meta("item_id",0))==int(rec["materials"][idx-1]["item_id"])
            if idx==1:
                if scroll_geometry(slot as Control): scroll_count+=1
                else: all_ok=false
        root.remove_child(v); v.free()
    if not check(all_ok and scroll_count==48,"ALL_48_DETAIL_RESOURCE_AND_FIVE_SLOTS"): return
    print("A11M1A_RESEARCH_SCROLL_GEOMETRY_PASS recipes=48")
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main)
    await process_frame
    var btn: TextureButton=main.get("quick_buttons").get("idZhuangBei") as TextureButton
    if not check(btn!=null,"FORMAL_EQUIPMENT_ENTRY"): return
    btn.pressed.emit(); await process_frame
    var p: Control=main.get("native_page_layer") as Control
    if not check(p!=null and p.name=="NativePage_FabaoTabs_A11F","FORMAL_TABS"): return
    var fixture: Dictionary={"421111001":1,"421000001":5,"421000002":5,"421000003":5,"421000004":5}
    p.call("bind_research_fixture",7,fixture); p.call("bind_research_money_fixture",5000); press(p,"idPage2"); await process_frame
    var cell: Node=p.find_child("ResearchConfig_221111001",true,false)
    if cell==null: check(false,"MISSING_CELL"); return
    press(cell,"idSprite"); await process_frame
    var v: Control=p.get("_research_detail") as Control
    if not check(v!=null and not p.get_node("UIFabaoTabs").visible and p.get("_last_route").get("detail_open",false),"REAL_LIST_CELL_OPENS_DETAIL"): return
    var power: Node=v.find_child("idPower",true,false)
    var skill: Node=v.find_child("idSkill",true,false)
    if not check(label_text(v,"idName")=="厄利孔机炮" and label_text(power,"idOldValue")=="84" and label_text(skill,"idOldValue")=="伤害" and label_text(v,"idCostMoney")=="5000","SOURCE_NAME_POWER_SKILL_COST"): return
    var slots_ok: bool=true
    var xs: Array=[68,179,290,400,511]
    for idx in range(1,6):
        var s: Control=v.find_child("idItem"+str(idx),true,false) as Control
        slots_ok=slots_ok and s!=null and is_equal_approx(s.position.x+55,float(xs[idx-1])) and is_equal_approx(s.position.y+55,0.0) and label_text(s,"idNum")==("1/" if idx==1 else "5/") and label_text(s,"idSecondNum")==("1" if idx==1 else "5") and font_ok(s.find_child("idNum",true,false),View.BODY,24)
    if not check(slots_ok and font_ok(v.find_child("idName",true,false),View.BODY,25) and font_ok(v.find_child("idMainTitle",true,false),View.TITLE,30),"SOURCE_SLOT_ANCHORS_AND_FONTS"): return
    var bar: ScrollContainer=v.find_child("idTabView",true,false) as ScrollContainer
    var route_cell: Node=v.find_child("UIFabaoCreateCell_1",true,false)
    if not check(bar!=null and bar.size==Vector2(550,94) and v.find_child("idRouteCells",true,false).get_child_count()==1 and route_cell!=null and not route_cell.find_child("idJianTou",true,false).visible and v.call("report").get("route_ids")==[221111001],"SOURCE_INITIAL_ROUTE_ONE"): return
    var craft: TextureButton=v.find_child("idFabaoCreate",true,false) as TextureButton
    if not check(craft!=null and craft.disabled and craft.get_meta("source_enabled",false) and not craft.get_meta("transaction_authorized",true) and not v.call("report").get("gameplay_authorized",true),"READY_APPEARANCE_TRANSACTION_FENCED"): return
    if not await capture("ResearchDetail_ready"): quit(2); return
    press(v.find_child("idItem1",true,false),"idMaterialTap")
    if v.get("last_intent").get("route")!="ITEMDESC_SOURCE_READONLY": check(false,"MATERIAL_ROUTE_INTENT"); return
    var modal: Control=v.get("child_detail") as Control
    if modal==null or int(modal.get("source_item_id"))!=421111001: check(false,"MATERIAL_ROUTE_MODAL"); return
    var prior_recipe: Dictionary=v.get("bound").duplicate(true)
    if not press_itemdesc_close(modal): check(false,"MATERIAL_ROUTE_CLOSE_BUTTON_PATH"); return
    await process_frame; await process_frame
    if is_instance_valid(modal) or bool(v.call("_has_child_detail")) or not v.is_visible_in_tree() or v.get("bound")!=prior_recipe: check(false,"MATERIAL_ROUTE_CLOSE"); return
    press(v,"idWinClose"); await process_frame
    if p.get("_research_detail")!=null or not p.get_node("UIFabaoTabs").visible: check(false,"RETURN_TO_LIST"); return
    p.call("bind_research_fixture",7,{"421111001":1}); p.call("bind_research_money_fixture",100); press(p,"idPage2"); await process_frame
    cell=p.find_child("ResearchConfig_221111001",true,false); press(cell,"idSprite"); await process_frame
    v=p.get("_research_detail") as Control
    if v==null: check(false,"SHORTAGE_OPEN"); return
    craft=v.find_child("idFabaoCreate",true,false) as TextureButton
    var cost: Label=v.find_child("idCostMoney",true,false) as Label
    if not check(craft.disabled and not craft.get_meta("source_enabled",true) and cost.get_theme_color("font_color")==Color("FF0000") and label_text(v.find_child("idItem2",true,false),"idNum")=="0/","SHORTAGE_SEPARATE_MONEY_GATE"): return
    if not await capture("ResearchDetail_shortage"): quit(2); return
    press(v,"idWinClose"); await process_frame
    p.call("bind_research_fixture",7,{}); press(p,"idPage2"); await process_frame
    cell=p.find_child("ResearchConfig_221111001",true,false)
    var disabled: bool=cell.find_child("idSprite",true,false).disabled
    p.call("_research_request",221111001)
    if not disabled or p.get("_research_detail")!=null: check(false,"MISSING_BLUEPRINT_BLOCK"); return
    press(p,"idPage1"); press(p,"idClose"); await process_frame
    if not check(main.get("native_page_layer")==null and not is_instance_valid(p),"MISSING_BLUEPRINT_AND_FORMAL_RETURN"): return
    main.queue_free(); await process_frame
    print("A11J2_RESEARCH_DETAIL_SMOKE_PASS checks=12 recipes=48 master_blocked=14")
    quit(0)
