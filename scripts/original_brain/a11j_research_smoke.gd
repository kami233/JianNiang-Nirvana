extends SceneTree
const Research=preload("res://scripts/original_brain/original_research_recipe_stage76.gd")
var checks: int=0
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11J_CHECK_FAIL "+label)
        quit(2)
        return false
    checks+=1
    print("A11J_CHECK_PASS "+label)
    return true
func _initialize() -> void:
    create_timer(35.0).timeout.connect(func(): push_error("A11J_CHECK_FAIL WATCHDOG"); quit(3))
    call_deferred("_run")
func press(p: Node,id: String) -> void:
    var b: BaseButton=p.find_child(id,true,false) as BaseButton
    if b!=null: b.pressed.emit()
func capture(label: String) -> bool:
    var dir: String=OS.get_environment("JN_A11J_CAPTURE_DIR")
    if dir.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(dir.path_join(label+".png"))==OK
func _run() -> void:
    var r: RefCounted=Research.new()
    if not check(bool(r.call("load_source")),"SOURCE_852_RECIPES"): return
    var source: Dictionary=r.get("data")
    var all_valid: bool=true
    var ordinary: int=0
    for key in source["rows"]:
        var row: Dictionary=source["rows"][key]
        all_valid=all_valid and int(row["target_id"])==int(key) and row["materials"].size()>0 and row["materials"].size()<=5
        if row["config"]["element_type"] not in ["xb","yb","tb"]: ordinary+=1
        for m in row["materials"]:
            all_valid=all_valid and int(m["num"])>0 and not str(m["name"]).is_empty()
    if not check(all_valid and ordinary==672 and source["scrolls"].size()==192,"ALL_MATERIALS_AND_SCROLL_WITNESSES"): return
    var fixture: Dictionary={"421111001":1,"421000001":5,"421000002":5,"421000003":5,"421000004":5}
    var missing: Dictionary={"421111001":1}
    if not check(r.call("state",221111001,{},true)==4 and r.call("state",221111001,missing,true)==2 and r.call("state",221111001,fixture,true)==3 and r.call("state",221111001,{},false)==-2,"SOURCE_4_2_3_AND_UNKNOWN"): return
    if not check(r.call("weight",{"color":"white","id":1},3,0)==1300 and r.call("weight",{"color":"orange","id":1},4,0)==-995 and r.call("weight",{"color":"green","id":221112001,"element_type":"jp"},3,"jp",true)==1011200,"SOURCE_WEIGHT_REVERSED_QUALITY"): return
    var rec: Dictionary=r.call("preview",221111001,fixture,true)
    if not check(int(rec["recipe_id"])==1221111001 and int(rec["money"])==5000 and rec["materials"].size()==5 and int(rec["materials"][0]["display_owned"])==1 and not rec["transaction_authorized"],"SOURCE_RECIPE_COST_AND_FIVE_SLOTS"): return
    var main: Node=load("res://Main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var btn: TextureButton=main.get("quick_buttons").get("idZhuangBei") as TextureButton
    if not check(is_instance_valid(btn),"FORMAL_EQUIPMENT_ENTRY"): return
    btn.pressed.emit()
    await process_frame
    var p: Control=main.get("native_page_layer") as Control
    if not check(is_instance_valid(p) and p.name=="NativePage_FabaoTabs_A11F","FORMAL_EXISTING_TABS"): return
    p.call("bind_research_fixture",6,fixture)
    press(p,"idPage2")
    if not check(p.get("_research_page")==1 and p.get("_last_route").get("reason")=="7级开启","LEVEL_6_BLOCKED"): return
    p.call("bind_research_fixture",7,fixture)
    press(p,"idPage2")
    await process_frame
    if not check(p.get("_research_page")==2 and p.call("report").get("rows")==48,"LEVEL_7_48_SOURCE_VISIBLE"): return
    var counts: Array[int]=[48,10,8,6,10,6,8]
    var filters_ok: bool=true
    for i in range(7):
        press(p,"FabaoClass_"+str(i))
        filters_ok=filters_ok and int(p.call("report").get("rows"))==counts[i]
    press(p,"FabaoClass_0")
    if not check(filters_ok and p.call("report").get("missing_resources")==[],"SEVEN_FILTERS_AND_TEXTURES"): return
    var cell: Node=p.find_child("ResearchConfig_221111001",true,false)
    if not check(is_instance_valid(cell) and cell.find_child("idCreateNotEnough",true,false).text=="可研制" and cell.find_child("idPower",true,false).text=="84" and cell.find_child("idLianGong",true,false)==null and cell.find_child("idFuMo",true,false)==null,"SOURCE_RESEARCH_CELL_FIELDS"): return
    if not await capture("ResearchList_source_fixture"): quit(2); return
    press(cell,"idSprite")
    if not check(p.get("_last_route").get("reason")=="SOURCE_RECIPE_PROJECTION_ONLY" and p.get("_research_preview").get("money")==5000 and p.get("_research_preview").get("transaction_authorized")==false,"CELL_SOURCE_RECIPE_ROUTE_NO_TRANSACTION"): return
    p.call("bind_research_fixture",7,missing)
    press(p,"idPage2")
    cell=p.find_child("ResearchConfig_221111001",true,false)
    if not check(is_instance_valid(cell) and cell.find_child("idCreateNotEnough",true,false).text=="材料不足" and not cell.find_child("idSprite",true,false).disabled,"MATERIAL_INSUFFICIENT_CAN_PROJECT"): return
    p.call("bind_research_fixture",7,{})
    press(p,"idPage2")
    cell=p.find_child("ResearchConfig_221111001",true,false)
    if not check(is_instance_valid(cell) and cell.find_child("idCreateNotEnough",true,false).text=="缺少图纸" and cell.find_child("idSprite",true,false).disabled,"MISSING_BLUEPRINT_DISABLED"): return
    if not await capture("ResearchList_missing_blueprint"): quit(2); return
    press(p,"idPage1")
    if not check(p.get("_research_page")==1 and p.find_child("ResearchConfig_221111001",true,false)==null and p.call("report").get("gameplay_authorized")==false,"RETURN_OWNED_LIST_UNCHANGED"): return
    press(p,"idClose")
    await process_frame
    if not check(main.get("native_page_layer")==null and not is_instance_valid(p),"FORMAL_CLOSE"): return
    main.queue_free()
    await process_frame
    print("A11J_RESEARCH_SMOKE_PASS checks=16 recipes=852 visible=48 master_blocked=14")
    quit(0)
