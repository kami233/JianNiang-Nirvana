extends SceneTree
const Receipt=preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Equipment=preload("res://scripts/original_brain/original_formal_equipment_response_journal_stage63.gd")
const Upgrade=preload("res://scripts/original_brain/original_upgrade_projection_stage79.gd")
var checks: int=0
var extra_checks: int=0
var multi_checks: int=0
func multi_check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11M1_CHECK_FAIL "+label); quit(2); return false
    multi_checks+=1; print("A11M1_CHECK_PASS "+label); return true
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11M_CHECK_FAIL "+label); quit(2); return false
    checks+=1; print("A11M_CHECK_PASS "+label); return true
func extra(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11M_CHECK_FAIL A11MA_"+label); quit(2); return false
    extra_checks+=1; print("A11MA_CHECK_PASS "+label); return true
func row_geometry(top: Control,target: bool) -> bool:
    var col: Control=top.get_node("Target" if target else "Current") as Control
    var parent: Label=col.get_node("idEquieLevelLab" if target else "idNowEquieLevelLab") as Label
    var prefix: Label=parent.get_node("idEquieLevelPrefix") as Label
    var suffix: Label=parent.get_node("idEquieLevel" if target else "idNowEquieLevel") as Label
    var up: Label=col.get_node("idEquieUpgerLab" if target else "idNowEquieUpgerLab") as Label
    var a: Rect2=parent.get_global_rect(); var b: Rect2=prefix.get_global_rect(); var c: Rect2=suffix.get_global_rect(); var d: Rect2=up.get_global_rect()
    var source: Dictionary=parent.get_meta("source_richlabel",{})
    print("A11MA_ROW ",JSON.stringify({"target":target,"parent":str(a),"prefix":str(b),"suffix":str(c),"upgrade":str(d),"text":prefix.text+suffix.text,"source":source}))
    return source.get("y")==-18 and source.get("width")==550 and source.get("anchor")==[0,1] and absf(a.get_center().y-b.get_center().y)<0.1 and absf(a.get_center().y-c.get_center().y)<0.1 and absf(a.end.x-b.position.x)<0.1 and absf(b.end.x-c.position.x)<0.1 and b.end.y<=d.position.y+0.1 and c.end.y<=d.position.y+0.1 and prefix.get_theme_font("font")==parent.get_theme_font("font") and suffix.get_theme_font("font")==parent.get_theme_font("font") and prefix.get_theme_font_size("font_size")==25 and suffix.get_theme_font_size("font_size")==25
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
    create_timer(100.0).timeout.connect(func(): push_error("A11M_CHECK_FAIL WATCHDOG"); quit(3))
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
func press(p: Node,path: String) -> bool:
    var b: BaseButton=p.get_node_or_null(path) as BaseButton
    if not is_instance_valid(b) or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit(); return true
func capture(label: String) -> bool:
    var dir: String=OS.get_environment("JN_A11M_CAPTURE_DIR")
    if dir.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(dir.path_join(label+".png"))==OK
func fixture_row(id: int,iid: int,lv: int,host: int=0) -> Dictionary:
    var port: RefCounted=Upgrade.new()
    var c: Dictionary=port.call("config",id)
    return {"instance_id":iid,"config":c,"fabao":{"m_fabao_id":id,"m_fabao_inst_id":iid,"m_level":lv,"m_host":host if host>0 else -1,"m_enchant_level":0,"power":int(floor(float(c["power"])+lv*float(c["power_grow"]))),"color":c["color"],"element_type":c["element_type"],"range":c["range"],"num":c["num"],"skill":c["skill"]},"location":{"where":"EQUIPPED" if host>0 else "BAG","card":host},"host_name":"","host_color":"white"}
func _run() -> void:
    var port: RefCounted=Upgrade.new()
    if not check(bool(port.call("load_source")),"SOURCE_CONTRACT_LOAD"): return
    var edge: Dictionary=port.call("route",221111001)
    var count: int=0; var multi: int=0; var valid: bool=true
    var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A11M_UPGRADE_SOURCE.json"))
    for key in raw["edges"]:
        var e: Dictionary=port.call("route",int(key)); var a: Dictionary=port.call("config",int(key)); var b: Dictionary=port.call("config",int(e["target_id"]))
        valid=valid and not b.is_empty() and int(a["upgrade_id"])==int(e["target_id"])
        if e["single_equipment_view"]:
            count+=1; valid=valid and e["materials"].size()==1 and int(e["materials"][0]["item_id"])==int(key) and int(e["materials"][0]["num"])==1
            var r: Dictionary=fixture_row(int(key),101,1)
            var q: Dictionary=port.call("project",r,[r],{},12,0)
            valid=valid and bool(q.get("ok",false)) and q.get("candidates",[]).is_empty()
        else: multi+=1
    if not check(valid and count==480 and multi==144,"SOURCE_624_EDGES_480_SINGLE"): return
    if not check(int(edge["target_id"])==221111101 and int(edge["recipe_id"])==1221111101 and int(edge["money"])==5000 and int(edge["materials"][0]["item_level"])==20,"SOURCE_SELF_DEDUCTION"): return
    var own: Dictionary=fixture_row(221111001,101,20); var low: Dictionary=fixture_row(221111001,202,1); var full: Dictionary=fixture_row(221111001,203,20)
    var equipped: Dictionary=fixture_row(221111001,204,20,901)
    var q: Dictionary=port.call("project",own,[own],{},12,5000)
    if not check(q["old_power"]==84 and q["target_power"]==164 and q["power_delta"]==80 and q["level"]==20 and not q["satisfy"] and q["candidates"].is_empty(),"SOURCE_LV1_POWER_EXCLUDES_SELF"): return
    q=port.call("project",own,[own,low],{},12,5000)
    if not check(q["satisfy"] and q["warning"] and q["gate"]=="MATERIAL_LEVEL_INSUFFICIENT","QUANTITY_SEPARATE_FROM_LEVEL"): return
    q=port.call("project",own,[own,low,full],{},12,5000)
    var eq: Dictionary=port.call("project",own,[own,equipped],{},12,5000)
    if not check(q["candidates"][0]["instance_id"]==203 and q["gate"]=="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED" and eq["gate"]=="EQUIPPED_MATERIAL_CONFIRMATION_PENDING","SOURCE_SORT_AND_EQUIPPED_CONFIRM"): return
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var entry: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    if not check(entry!=null,"FORMAL_EQUIPMENT_ENTRY"): return
    entry.pressed.emit(); await process_frame
    var p: Control=main.get("native_page_layer") as Control
    if p==null: check(false,"FORMAL_PAGE_MISSING"); return
    var receipt: RefCounted=Receipt.new(); var state: Dictionary=blank(2026,11)
    for day in range(1,4):
        state=claim(receipt,state,day)
        if state.is_empty(): check(false,"FIXTURE_RECEIPT"); return
    var gear: RefCounted=Equipment.new()
    var gain: Dictionary=gear.call("prepare",state,receipt.call("card_state_projection",state),"guide0","GUIDE_GAIN",{"guide_id":0,"code":9002013,"m_type":1,"m_item_id":221111001,"m_item_inst_id":101,"m_level":1})
    if not gain.get("ok",false): check(false,"FIXTURE_GEAR"); return
    var snap: Dictionary={"ok":true,"exists":true,"state":gain["state"]}; var frozen: Dictionary=snap.duplicate(true)
    p.call("bind_snapshot",snap); await process_frame
    var cell: Control=p.find_child("FabaoInstance_101",true,false) as Control
    if cell==null: check(false,"MISSING_CELL"); return
    var blocked: bool=cell.get_node("idFuMo").disabled
    p.call("bind_upgrade_fixture",11,5000,{}); await process_frame
    cell=p.find_child("FabaoInstance_101",true,false) as Control
    if not check(blocked and cell!=null and cell.get_node("idFuMo").disabled,"LEVEL_11_AND_UNQUALIFIED_BLOCKED"): return
    p.call("bind_upgrade_fixture",12,5000,{}); await process_frame
    cell=p.find_child("FabaoInstance_101",true,false) as Control
    if cell==null or not press(cell,"idFuMo"): check(false,"OPEN_CELL"); return
    await process_frame
    var v: Control=p.get("_upgrade_detail") as Control
    if not check(is_instance_valid(v) and not p.get_node("UIFabaoTabs").visible and v.call("report").get("missing")==[],"FORMAL_CELL_OPENS_SOURCE_DETAIL"): return
    var top: Control=v.get_node("UIFabaoUpgradeBody/idComparison") as Control
    var bottom: Control=v.get_node("UIFabaoUpgradeBody/idMaterialBlock") as Control
    var fonts: bool=true
    for path in ["Current/idNowName","Target/idName","Target/idPowerObjLab/idPower/idAddPower"]:
        var l: Label=top.get_node(path) as Label
        fonts=fonts and l.get_theme_font("font").resource_path=="res://legacy_res/UIFont/fzzy.ttf" and l.get_theme_font_size("font_size")==25
    var geometry: bool=top.size==Vector2(580,380) and bottom.size==Vector2(579,303) and is_equal_approx(top.get_parent().position.y,352.132)
    var menu: Control=bottom.get_node("idMaterials") as Control
    for i in range(5):
        var n: Control=menu.get_node("idItem"+str(i+1)) as Control
        geometry=geometry and n.size==Vector2(110,110) and is_equal_approx(n.position.x+55,[68,179,290,400,511][i])
    if not check(geometry and fonts and bottom.get_node("idFabaoCreate").size==Vector2(174,68) and top.get_node("Target/idMainFabao/idHeadImage").material!=null,"SOURCE_GEOMETRY_FONTS_GRAY_TARGET"): return
    if not extra(row_geometry(top,false) and row_geometry(top,true),"BOTH_LEVEL_ROWS_SHARED_BASELINE_NO_OVERLAP"): return
    var left: Label=top.get_node("Current/idNowEquieLevelLab/idNowEquieLevel") as Label
    var right: Label=top.get_node("Target/idEquieLevelLab/idEquieLevel") as Label
    if not extra(left.get_theme_color("font_color")==Color("FFFBF0") and right.get_theme_color("font_color")==Color("97FF52") and left.text=="20" and right.text=="20","SOURCE_RICH_RUN_COLORS_AND_VALUES"): return
    var palette: Dictionary={"white":"BDFFF1","green":"66FE0A","blue":"02DEFF","purple":"FD6BFF","orange":"FFD94A"}
    var palette_ok: bool=true
    for col in palette:
        palette_ok=palette_ok and str(v.call("_color",col))==palette[col]
    if not extra(palette_ok and top.get_node("Current/idNowName").get_theme_color("font_color")==Color("66FE0A") and top.get_node("Target/idName").get_theme_color("font_color")==Color("66FE0A"),"SOURCE_NODEEXTEND_PALETTE"): return
    var order_ok: bool=true
    for path in ["Current/idNowFabao","Target/idMainFabao"]:
        var portrait: Control=top.get_node(path) as Control
        order_ok=order_ok and portrait.get_node("idHeadImage").get_index()<portrait.get_node("idKaiFaLevelDi").get_index() and portrait.get_node("idKaiFaLevelDi").get_index()<portrait.get_node("idColor").get_index() and portrait.get_node("idColor").get_index()<portrait.get_node("idType").get_index() and portrait.get_node("idType").get_index()<portrait.get_node("idLevel").get_index()
    if not extra(order_ok,"SOURCE_PORTRAIT_DRAW_ORDER"): return
    if not check(bottom.get_node("idFabaoCreate").disabled and bottom.get_node("idMaterials/idItem1/idNum").text=="0/" and bottom.get_node("idMaterials/idItem1/idSecondNum").text=="1" and not bottom.get_node("idLvNotEnough").visible and snap==frozen,"MISSING_MATERIAL_DISABLED"): return
    if not press(v,"idWinClose"): check(false,"CLOSE_MISSING"); return
    await process_frame
    if not check(not is_instance_valid(v) and p.get("_upgrade_detail")==null and p.get_node("UIFabaoTabs").visible,"RETURN_FORMAL_LIST"): return
    # Detached extra candidate ONLY for visual and source callback exercise.
    # Original journal remains limited to one verified guide equipment. No gain packet or state write.
    var original_rows: Array=p.get("_all_rows"); var detached: Array=original_rows.duplicate(true)
    # Explicit test-only LV20 current instance; production journal remains unchanged.
    detached[0]["fabao"]["m_level"]=20; detached[0]["fabao"]["power"]=160
    detached.append(full.duplicate(true)); p.set("_all_rows",detached)
    p.call("bind_upgrade_fixture",12,5000,{}); await process_frame
    cell=p.find_child("FabaoInstance_101",true,false) as Control
    if cell==null or not press(cell,"idFuMo"): check(false,"OPEN_READY"); return
    v=p.get("_upgrade_detail") as Control
    if not is_instance_valid(v): check(false,"READY_MISSING"); return
    bottom=v.get_node("UIFabaoUpgradeBody/idMaterialBlock") as Control
    await process_frame
    top=v.get_node("UIFabaoUpgradeBody/idComparison") as Control
    var lprefix: Label=top.get_node("Current/idNowEquieLevelLab/idEquieLevelPrefix") as Label
    var rprefix: Label=top.get_node("Target/idEquieLevelLab/idEquieLevelPrefix") as Label
    if not extra(row_geometry(top,false) and row_geometry(top,true) and lprefix.text=="20/" and rprefix.text=="1/","READY_TWO_DIGIT_LEVEL_BASELINE"): return
    if not await capture("UpgradeDetail_ready"): check(false,"CAPTURE_READY"); return
    if not check(press(bottom,"idFabaoCreate") and v.get("last_intent")=="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED" and snap==frozen and v.call("report").get("gameplay_authorized")==false,"READY_INTENT_ONLY_NO_WRITE"): return
    if not press(v,"idWinClose"): check(false,"CLOSE_READY"); return
    await process_frame
    detached=original_rows.duplicate(true); detached[0]["fabao"]["m_level"]=20; detached[0]["fabao"]["power"]=160; detached.append(low.duplicate(true)); p.set("_all_rows",detached)
    p.call("bind_upgrade_fixture",12,4999,{}); await process_frame
    cell=p.find_child("FabaoInstance_101",true,false) as Control
    if cell==null or not press(cell,"idFuMo"): check(false,"OPEN_SHORTAGE"); return
    v=p.get("_upgrade_detail") as Control
    if not is_instance_valid(v): check(false,"SHORTAGE_MISSING"); return
    bottom=v.get_node("UIFabaoUpgradeBody/idMaterialBlock") as Control
    if not await capture("UpgradeDetail_shortage"): check(false,"CAPTURE_SHORTAGE"); return
    var shortage: bool=bottom.get_node("idLvNotEnough").visible and bottom.get_node("idMoneyLB/idCostMoney").get_theme_color("font_color")==Color("FF0000") and press(bottom,"idFabaoCreate") and v.get("last_intent")=="MONEY_INSUFFICIENT"
    if not press(v,"idWinClose"): check(false,"CLOSE_SHORTAGE"); return
    await process_frame
    # M1: all 144 multi-material edges are proven against the frozen recipe
    # projection. New UI is exercised through the formal list with detached rows.
    var multi_ok: bool=true
    var item_ids: Dictionary={}
    for key in raw["edges"]:
        var e: Dictionary=port.call("route",int(key))
        if e["single_equipment_view"]: continue
        var rr: Dictionary=fixture_row(int(key),301,20)
        var stock: Dictionary={}
        for m in e["materials"]:
            stock[str(int(m["item_id"]))]=int(m["num"])
            item_ids[str(int(m["item_id"]))]=true
        var qq: Dictionary=port.call("project",rr,[rr],stock,12,int(e["money"]))
        multi_ok=multi_ok and qq.get("ok",false) and qq.get("multi_material",false) and qq.get("satisfy",false) and not qq.get("warning",true) and qq.get("materials",[]).size()==4 and qq.get("gate")=="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED"
        if qq.get("ok",false):
            for material in qq["materials"]:
                multi_ok=multi_ok and int(material["require_level"])==0 and int(material["type"])==2
                var cfg: Dictionary=material["item_config"]
                var path: String=("Fabaos/MiniFabaos/" if int(cfg["c_item_type"])==16 else "Items/MiniItems/")+str(cfg["c_icon"])+".png"
                multi_ok=multi_ok and ResourceLoader.exists("res://legacy_res/"+path)
    if not multi_check(multi_ok and item_ids.size()==153,"ALL_144_FOUR_SLOTS_153_ITEMS"): return
    var cross: Dictionary=fixture_row(221111101,301,20)
    var cross_edge: Dictionary=port.call("route",221111101)
    var stock_ok: Dictionary={}
    for m in cross_edge["materials"]: stock_ok[str(int(m["item_id"]))]=int(m["num"])
    var stock_before: Dictionary=stock_ok.duplicate(true)
    var cross_before: Dictionary=cross.duplicate(true)
    var cq: Dictionary=port.call("project",cross,[cross],stock_ok,12,10000)
    if not multi_check(cq.get("satisfy",false) and cq.get("cost")==10000 and cq.get("now_cap")==20 and cq.get("target_cap")==40 and cq.get("old_power")==164 and not cq.get("warning",true),"SOURCE_GREEN_TO_BLUE_COST_AND_CAPS"): return
    var low_stock: Dictionary=stock_ok.duplicate(true); low_stock["431111001"]=0
    var shortage_q: Dictionary=port.call("project",cross,[cross],low_stock,12,10000)
    var money_q: Dictionary=port.call("project",cross,[cross],stock_ok,12,9999)
    if not multi_check(not shortage_q.get("satisfy",true) and not shortage_q.get("warning",true) and shortage_q.get("gate")=="MATERIAL_INSUFFICIENT" and money_q.get("satisfy",false) and money_q.get("gate")=="MONEY_INSUFFICIENT","STOCK_AND_MONEY_GATES_SEPARATE"): return
    p.set("_all_rows",[cross.duplicate(true)]); p.call("bind_upgrade_fixture",12,10000,stock_ok); await process_frame
    cell=p.find_child("FabaoInstance_301",true,false) as Control
    if cell==null or not press(cell,"idFuMo"): multi_check(false,"OPEN_MULTI_FORMAL_CELL"); return
    await process_frame
    v=p.get("_upgrade_detail") as Control
    if not multi_check(is_instance_valid(v) and not p.get_node("UIFabaoTabs").visible and v.call("report").get("missing")==[],"FORMAL_CELL_OPENS_MULTI_DETAIL"): return
    top=v.get_node("UIFabaoUpgradeBody/idComparison") as Control
    bottom=v.get_node("UIFabaoUpgradeBody/idMaterialBlock") as Control
    menu=bottom.get_node("idMaterials") as Control
    var slots_ok: bool=true
    for i in range(4):
        var slot: Control=menu.get_node("idItem"+str(i+1)) as Control
        var mat: Dictionary=cross_edge["materials"][i]
        var qty1: Label=slot.get_node("idNum") as Label
        var qty2: Label=slot.get_node("idSecondNum") as Label
        slots_ok=slots_ok and int(slot.get_meta("item_id"))==int(mat["item_id"]) and int(slot.get_meta("require_level"))==0 and qty1.text==str(int(mat["num"]))+"/" and qty2.text==str(int(mat["num"])) and slot.get_node_or_null("idMaterialLevel")==null and slot.get_node_or_null("idCanDo")==null and qty1.get_theme_font("font").resource_path=="res://legacy_res/UIFont/fzzy.ttf" and qty1.get_theme_font_size("font_size")==24 and absf(qty1.get_global_rect().end.x-qty2.get_global_rect().position.x)<0.1 and absf(qty1.get_global_rect().get_center().y-qty2.get_global_rect().get_center().y)<0.1
    if not multi_check(slots_ok and menu.get_node("idItem5").get_meta("empty",false) and menu.get_node_or_null("idItem5/idHeadImage")==null and not bottom.get_node("idLvNotEnough").visible,"FOUR_MATERIAL_SLOTS_NO_LEVEL_AND_EMPTY_FIFTH"): return
    var scroll: Control=menu.get_node("idItem1") as Control
    var powder: Control=menu.get_node("idItem2") as Control
    var sl: TextureRect=scroll.get_node("idHeadImage") as TextureRect
    var normal: TextureRect=powder.get_node("idHeadImage") as TextureRect
    if not multi_check(scroll.get_node_or_null("idGround/idRecipeBg")!=null and scroll.get_node("idRecipe").texture.resource_path.ends_with("item-scroll.png") and powder.get_node_or_null("idGround/idRecipeBg")==null and powder.get_node("idRecipe").texture.resource_path.ends_with("item-liang.png") and sl.size.is_equal_approx(sl.texture.get_size()*0.7) and normal.size.is_equal_approx(normal.texture.get_size()),"SOURCE_SCROLL_AND_REFINEMENT_INHERITANCE"): return
    var lcap: Label=top.get_node("Current/idNowEquieLevelLab/idNowEquieLevel") as Label
    var rcap: Label=top.get_node("Target/idEquieLevelLab/idEquieLevel") as Label
    if not multi_check(row_geometry(top,false) and row_geometry(top,true) and lcap.text=="20" and rcap.text=="40" and top.get_node("Current/idNowPowerObj").text=="威  力:" and top.get_node("Target/idPowerObjLab").text=="威  力:","MA_BASELINE_AND_SOURCE_POWER_SPACES_PRESERVED"): return
    if not scroll_geometry(scroll): multi_check(false,"A11M1A_READY_SCROLL_GEOMETRY"); return
    print("A11M1A_CHECK_PASS BLUE_SCROLL_READY_CONTAINED")
    if not await capture("UpgradeCross_ready"): multi_check(false,"CAPTURE_CROSS_READY"); return
    if not press(scroll,"idMaterialTap"): multi_check(false,"OPEN_SCROLL_MODAL"); return
    await process_frame
    var modal: Control=v.get("material_modal") as Control
    if not multi_check(is_instance_valid(modal) and int(modal.get("source_item_id"))==431111001 and modal.get_node_or_null("idFBDescLayer/idBack") is BaseButton and not modal.get_meta("gameplay_authorized",true),"SOURCE_BLUEPRINT_ITEMDESC_MODAL"): return
    if not await capture("UpgradeCross_blueprint"): multi_check(false,"CAPTURE_CROSS_BLUEPRINT"); return
    if not press(modal,"idFBDescLayer/idBack"): multi_check(false,"CLOSE_MODAL"); return
    await process_frame; await process_frame
    if is_instance_valid(modal) or not press(powder,"idMaterialTap"): multi_check(false,"OPEN_MATERIAL_MODAL"); return
    await process_frame
    modal=v.get("material_modal") as Control
    if not is_instance_valid(modal) or int(modal.get("source_item_id"))!=431000001 or not press(modal,"idFBDescLayer/idBack"): multi_check(false,"MATERIAL_MODAL_CLOSE"); return
    await process_frame; await process_frame
    if not multi_check(not is_instance_valid(modal) and v.is_visible_in_tree() and v.get("projection")==cq and press(bottom,"idFabaoCreate") and v.get("last_intent")=="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED" and stock_ok==stock_before and cross==cross_before and snap==frozen,"MATERIAL_MODAL_RETURN_NO_WRITE"): return
    if not press(v,"idWinClose"): multi_check(false,"CLOSE_MULTI_READY"); return
    await process_frame
    p.call("bind_upgrade_fixture",12,9999,low_stock); await process_frame
    cell=p.find_child("FabaoInstance_301",true,false) as Control
    if cell==null or not press(cell,"idFuMo"): multi_check(false,"OPEN_MULTI_SHORTAGE"); return
    await process_frame
    v=p.get("_upgrade_detail") as Control
    if not is_instance_valid(v): multi_check(false,"SHORTAGE_DETAIL_MISSING"); return
    bottom=v.get_node("UIFabaoUpgradeBody/idMaterialBlock") as Control
    if not scroll_geometry(bottom.get_node_or_null("idMaterials/idItem1") as Control): multi_check(false,"A11M1A_SHORTAGE_SCROLL_GEOMETRY"); return
    print("A11M1A_CHECK_PASS BLUE_SCROLL_SHORTAGE_CONTAINED")
    if not await capture("UpgradeCross_shortage"): multi_check(false,"CAPTURE_CROSS_SHORTAGE"); return
    if not multi_check(bottom.get_node("idFabaoCreate").disabled and not bottom.get_node("idLvNotEnough").visible and bottom.get_node("idMoneyLB/idCostMoney").get_theme_color("font_color")==Color("FF0000") and bottom.get_node("idMaterials/idItem1/idNum").text=="0/" and press(v,"idWinClose"),"CROSS_SHORTAGE_VISUAL_AND_RETURN"): return
    await process_frame
    p.set("_all_rows",original_rows); p.call("bind_upgrade_fixture",-1,-1,{})
    if not press(p,"UIFabaoTabs/idClose"): check(false,"CLOSE_FORMAL"); return
    await process_frame
    if not check(shortage and not is_instance_valid(p) and snap==frozen,"SHORTAGE_WARNING_AND_FORMAL_CLOSE_NO_WRITE"): return
    main.queue_free(); await process_frame
    print("A11M_UPGRADE_SMOKE_PASS checks=14 master_blocked=14")
    print("A11MA_UPGRADE_BASELINE_SMOKE_PASS legacy=14 added=5 master_blocked=14")
    print("A11M1_CROSS_UPGRADE_SMOKE_PASS legacy=19 added=10 routes=144 master_blocked=14")
    print("A11M1A_SCROLL_GEOMETRY_SMOKE_PASS checks=2 master_blocked=14")
    quit(0)
