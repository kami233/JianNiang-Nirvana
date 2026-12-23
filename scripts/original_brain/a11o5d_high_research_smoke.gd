extends SceneTree
const HighResearchScript=preload("res://scripts/original_brain/original_high_research_stage85d.gd")
var checks: int=0
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O5D_CHECK_FAIL "+tag); quit(2); return false
    checks+=1; print("A11O5D_CHECK_PASS "+tag); return true
func press(p: Node,id: String) -> bool:
    if p==null: return false
    var b: BaseButton=p.find_child(id,true,false) as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit(); return true
func capture(label: String) -> bool:
    var dir: String=OS.get_environment("JN_A11O5D_CAPTURE_DIR")
    if dir.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(dir.path_join(label+".png"))==OK
func slot(v: Node,i: int) -> Node:
    return v.find_child("idItem"+str(i),true,false)
func current(v: Control) -> int:
    return int(v.get("bound").get("target_id",0))
func _initialize() -> void:
    create_timer(100.0).timeout.connect(func(): push_error("A11O5D_CHECK_FAIL WATCHDOG"); quit(3))
    call_deferred("_run")
func _run() -> void:
    var host:=Control.new(); host.size=Vector2(640,1138); root.add_child(host)
    var bad: Control=HighResearchScript.new(); host.add_child(bad)
    if not check(not bad.configure_high_preview(237100001,{},true,true,0),"ASSISTANT_SCOPE_FENCE"): return
    bad.free()
    var v: Control=HighResearchScript.new(); host.add_child(v)
    if not check(v.configure_high_preview(251111401,{},false,false,-1),"UNKNOWN_STOCK_PAGE"): return
    await process_frame
    if not check(current(v)==251111401 and slot(v,1).get_meta("owned")==-1 and slot(v,1).find_child("idNum",true,false).text=="?/" and v.find_child("idFabaoCreate",true,false).disabled,"UNKNOWN_STOCK_AND_TRANSACTION_FENCE"): return
    if not press(slot(v,1),"idMaterialTap"): check(false,"UNKNOWN_TAP"); return
    await process_frame
    if not check(current(v)==251111401 and v.get("last_intent").get("route")=="UNKNOWN_STOCK","UNKNOWN_NO_DESCENT"): return
    v.free()
    v=HighResearchScript.new(); host.add_child(v)
    var fixture: Dictionary={}
    var snapshot: Dictionary=fixture.duplicate(true)
    if not check(v.configure_high_preview(251111401,fixture,true,true,40000),"ORANGE_SOURCE_ENTRY"): return
    await process_frame
    var edge: Node=slot(v,1)
    if not check(edge.get_meta("item_id")==251111301 and edge.get_meta("required")==2 and edge.get_meta("item_level")==99 and edge.find_child("idColor",true,false).texture.resource_path.ends_with("prop-orange.png") and slot(v,2).get_meta("empty",false) and slot(v,5).get_meta("empty",false),"ONE_MATERIAL_AND_FOUR_EMPTY_SLOTS"): return
    if not await capture("HighResearch_orange"): check(false,"CAPTURE_ORANGE"); return
    var traversed: int=0
    for i in range(1,14):
        if not press(slot(v,1),"idMaterialTap"): check(false,"DESCENT_TAP_"+str(i)); return
        await process_frame; await process_frame
        if int(v.report().get("visible_route_count",0))!=i+1 or not v.report().get("ok",false): check(false,"DESCENT_STEP_"+str(i)); return
        traversed+=1
        if current(v)==231111001:
            if not await capture("HighResearch_mixed"): check(false,"CAPTURE_MIXED"); return
    if not check(traversed==13 and current(v)==221111001 and int(v.report()["visible_route_count"])==14,"FULL_14_NODE_DESCENT"): return
    if not await capture("HighResearch_chain"): check(false,"CAPTURE_CHAIN"); return
    var earlier: Node=v.find_child("UIFabaoCreateCell_1",true,false)
    if not press(earlier,"idRouteTap"): check(false,"ROUTE_TAP"); return
    await process_frame; await process_frame
    if not check(current(v)==251111401 and v.report()["visible_route_count"]==1 and v.find_child("UIFabaoCreateCell_2",true,false)==null,"PREFIX_TRUNCATION"): return
    v.free()
    v=HighResearchScript.new(); host.add_child(v)
    if not check(v.configure_high_preview(231111001,{"221111101:1":1,"221111101:20":0},true,true,10000),"MIXED_MATERIAL_ENTRY"): return
    await process_frame
    if not check(slot(v,1).get_meta("item_id")==221111101 and slot(v,2).get_meta("item_id")==431111001 and slot(v,5).get_meta("item_id")==431000003 and v.find_child("idLvNotEnough",true,false).visible,"MIXED_SOURCE_AND_LEVEL_WARNING"): return
    if not press(slot(v,1),"idMaterialTap"): check(false,"SELECT_TAP"); return
    if not check(v.get("last_intent").get("route")=="SELECT_EQUIPMENT_MATERIAL_PREVIEW_ONLY" and current(v)==231111001,"ENOUGH_MATERIAL_SELECT_PREVIEW"): return
    if not press(slot(v,2),"idMaterialTap"): check(false,"ITEM_TAP"); return
    await process_frame
    var modal: Control=v.get("child_detail") as Control
    if not check(is_instance_valid(modal) and modal.get("source_item_id")==431111001,"HIGH_BLUEPRINT_DETAIL"): return
    if not await capture("HighResearch_blueprint"): check(false,"CAPTURE_BLUEPRINT"); return
    var close: BaseButton=modal.get_node_or_null("idFBDescLayer/idBack") as BaseButton
    if close==null: check(false,"MODAL_CLOSE"); return
    close.pressed.emit(); await process_frame; await process_frame
    if not check(not is_instance_valid(modal) and current(v)==231111001 and v.report()["visible_route_count"]==1 and fixture==snapshot and not v.report()["gameplay_authorized"],"RETURN_NO_MUTATION"): return
    host.free(); print("A11O5D_HIGH_RESEARCH_SMOKE_PASS checks=13 master_blocked=14"); quit(0)
