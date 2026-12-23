extends SceneTree
const Port=preload("res://scripts/original_brain/original_assistant_upgrade_projection_stage79c.gd")
var checks: int=0
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11M2_CHECK_FAIL "+label); quit(2); return false
    checks+=1; print("A11M2_CHECK_PASS "+label); return true
func _initialize() -> void:
    create_timer(45).timeout.connect(func(): push_error("A11M2_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func row(id: int,iid: int,host: int=0) -> Dictionary:
    var p: RefCounted=Port.new(); p.call("assistant_source")
    var c: Dictionary=p.get("contract")["configs"][str(id)]
    return {"instance_id":iid,"fabao":{"m_fabao_id":id,"m_fabao_inst_id":iid,"m_level":1,"m_enchant_level":0,"element_type":c["element_type"],"color":c["color"]},"location":{"where":"EQUIPPED" if host>0 else "BAG","card":host},"host_name":"宁海号" if host>0 else "","host_color":"orange" if host>0 else ""}
func tap(p: Node,path: String) -> bool:
    var b: BaseButton=p.get_node_or_null(path) as BaseButton
    if b==null or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit(); return true
func shot(label: String) -> bool:
    var d: String=OS.get_environment("JN_A11M2_CAPTURE_DIR")
    if d.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(d.path_join(label+".png"))==OK
func _run() -> void:
    var port: RefCounted=Port.new()
    if not check(bool(port.call("assistant_source")),"SOURCE_CONTRACT"): return
    var c: Dictionary=port.get("contract"); var single: int=0; var cross: int=0; var valid: bool=true
    for k in c["edges"]:
        var e: Dictionary=c["edges"][k]; var x: Dictionary=row(int(k),10); var q: Dictionary=port.call("project",x,[x],{},12,0)
        if not q.get("ok",false): valid=false; break
        valid=valid and q["now_cap"]==1 and q["target_cap"]==1 and q["cost"]==0 and float(q["power_delta"])>0 and not q["satisfy"]
        if q["multi_material"]: cross+=1; valid=valid and int(e["materials"][0]["num"])==2
        else: single+=1; valid=valid and int(e["materials"][0]["num"])==4 and q["candidates"].is_empty()
    if not check(valid and single==162 and cross==12,"ALL_174_SOURCE_ROUTES"): return
    var own: Dictionary=row(237100101,101); var base: Dictionary=row(237100001,201)
    var inv: Array=[own,base,row(237100001,202),row(237100001,203),row(237100001,204,901),row(237100101,205),base.duplicate(true)]
    var frozen: Array=inv.duplicate(true)
    var q: Dictionary=port.call("project",own,inv,{},13,0)
    if not check(q["candidates"].size()==4 and int(q["material"]["item_id"])==237100001 and q["satisfy"] and q["gate"]=="EQUIPPED_MATERIAL_CONFIRMATION_PENDING","BASE_ID_DEDUP_AND_FOURTH_EQUIPPED"): return
    if not check(is_equal_approx(float(q["old_power"]),100.8) and is_equal_approx(float(q["target_power"]),151.2) and is_equal_approx(float(q["power_delta"]),50.4) and q["now"]["stat_label"]=="攻击:","SOURCE_ENCHANT_LEVEL_ONE_VALUES"): return
    var low: Dictionary=port.call("project",own,inv,{},11,0)
    if not check(not low["ok"] and inv==frozen,"LEVEL_AND_DETACHED_INPUT"): return
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var btn: BaseButton=main.get("quick_buttons").get("idZhuShou") as BaseButton
    if not check(btn!=null,"FORMAL_ASSISTANT_ENTRY"): return
    main.set("_a11i_fixture_level",13); btn.pressed.emit(); await process_frame
    var page: Control=main.get("native_page_layer") as Control
    if not check(is_instance_valid(page) and page.name=="NativePage_Assistant_A11I","FORMAL_LIST"): return
    page.call("bind_validation_rows",inv.slice(0,6)); await process_frame
    var cell: Control=page.find_child("AssistantInstance_101",true,false) as Control
    if not check(cell!=null and (cell.get_node("idFuMo") as BaseButton).disabled,"UNQUALIFIED_MODIFY_BLOCKED"): return
    page.call("bind_assistant_upgrade_fixture",13,0,{}); await process_frame
    cell=page.find_child("AssistantInstance_101",true,false) as Control
    if not check(cell!=null and tap(cell,"idFuMo"),"REAL_CELL_ROUTE"): return
    await process_frame
    var view: Control=page.get("_detail") as Control
    if not check(is_instance_valid(view) and view.name=="NativePage_AssistantUpgrade_A11M2" and not page.get_node("UIAssistant").visible and view.get_node("idFullWinTitle").text=="船宝宝","SOURCE_TITLE_AND_HOST"): return
    var top: Node=view.get_node("UIFabaoUpgradeBody/idComparison"); var a: Node=top.get_node("Current"); var b: Node=top.get_node("Target")
    var left: Label=a.get_node("idNowPowerObj") as Label; var right: Label=b.get_node("idPowerObjLab") as Label
    var lv: Label=a.get_node("idNowEquieLevelLab") as Label; var rv: Label=b.get_node("idEquieLevelLab") as Label
    var stat_ok: bool=left.text=="攻击:" and right.text=="攻击:" and left.get_node("idNowPower").text=="100.8" and right.get_node("idPower").text=="100.8" and right.get_node("idPower/idAddPower").text=="+50.4"
    var line_ok: bool=lv.get_node("idEquieLevelPrefix").text+lv.get_node("idNowEquieLevel").text=="1/1" and rv.get_node("idEquieLevelPrefix").text+rv.get_node("idEquieLevel").text=="1/1" and rv.get_node("idEquieLevel").get_theme_color("font_color")==Color("FFFBF0")
    for lab in [lv,rv,left,right]:
        for child in lab.get_children():
            if child is Label: line_ok=line_ok and absf(lab.get_global_rect().get_center().y-child.get_global_rect().get_center().y)<0.1
    if not check(stat_ok and line_ok and not a.get_node("idNowFabao/idLevel").visible and not b.get_node("idMainFabao/idLevel").visible and not a.get_node("idNowFabao/idKaiFaLevelDi").visible and a.get_node("idNowFabao/idGaiZaoLevel").visible,"ASSISTANT_LABELS_BASELINE_HIDDEN_LEVELS"): return
    var mat: Node=view.get_node("UIFabaoUpgradeBody/idMaterialBlock/idMaterials/idItem1")
    if not check(int(mat.get_meta("item_id"))==237100001 and mat.get_node("idNum").text=="4/" and mat.get_node("idSecondNum").text=="4" and not mat.get_node("idGaiZaoLevel").visible,"FOUR_BASE_MATERIALS"): return
    if not await shot("AssistantUpgrade_ready"): quit(2); return
    if not check(tap(view,"UIFabaoUpgradeBody/idMaterialBlock/idFabaoCreate") and view.get("last_intent")=="EQUIPPED_MATERIAL_CONFIRMATION_PENDING" and not view.call("report")["gameplay_authorized"],"EQUIPPED_INTENT_NO_SEND"): return
    if not check(tap(view,"idWinClose") and page.get("_detail")==null and page.get_node("UIAssistant").visible,"RETURN_SAME_ASSISTANT_LIST"): return
    await process_frame
    var cross_row: Dictionary=row(237100901,301)
    page.call("bind_validation_rows",[cross_row]); page.call("bind_assistant_upgrade_fixture",13,0,{"441000005":2}); await process_frame
    cell=page.find_child("AssistantInstance_301",true,false) as Control
    if cell==null or not tap(cell,"idFuMo"): push_error("A11M2_CHECK_FAIL CROSS_ENTRY"); quit(2); return
    await process_frame
    view=page.get("_detail") as Control
    if not check(is_instance_valid(view) and view.get("projection")["multi_material"] and view.get("projection")["satisfy"] and view.get("projection")["target"]["color"]=="purple","CROSS_QUALITY_TRANSISTOR"): return
    mat=view.get_node("UIFabaoUpgradeBody/idMaterialBlock/idMaterials/idItem1")
    if not check(mat.get_node_or_null("idMaterialLevel")==null and mat.get_node("idNum").text=="2/" and mat.get_node("idSecondNum").text=="2" and view.get_node("UIFabaoUpgradeBody/idMaterialBlock/idMaterials/idItem2").get_meta("empty"),"CROSS_ONE_ITEM_OTHER_FOUR_EMPTY"): return
    if not await shot("AssistantUpgrade_cross"): quit(2); return
    if not check(tap(mat,"idMaterialTap") and is_instance_valid(view.get("material_modal")),"TRANSISTOR_ITEMDESC"): return
    await process_frame
    var modal: Control=view.get("material_modal") as Control
    if not await shot("AssistantUpgrade_transistor"): quit(2); return
    if not check(tap(modal,"idFBDescLayer/idBack"),"EXACT_MODAL_CLOSE"): return
    await process_frame; await process_frame
    if not check(not is_instance_valid(modal) and view.is_visible_in_tree() and view.get("projection")["satisfy"] and inv==frozen,"NO_WRITE_MODAL_RETURN"): return
    if not tap(view,"idWinClose"): quit(2); return
    await process_frame
    page.call("bind_assistant_upgrade_fixture",13,0,{}); await process_frame
    cell=page.find_child("AssistantInstance_301",true,false) as Control
    if cell==null or not tap(cell,"idFuMo"): quit(2); return
    await process_frame
    view=page.get("_detail") as Control
    if not check(is_instance_valid(view) and (view.get_node("UIFabaoUpgradeBody/idMaterialBlock/idFabaoCreate") as BaseButton).disabled,"SHORTAGE_BUTTON_DISABLED"): return
    if not await shot("AssistantUpgrade_shortage"): quit(2); return
    tap(view,"idWinClose"); await process_frame
    page.call("refresh_real"); await process_frame
    if not check(not page.call("report")["fixture"] and page.get("_assistant_upgrade_level")==-1 and not page.call("report")["gameplay_authorized"],"REAL_REFRESH_FENCE"): return
    tap(page,"UIAssistant/idWinClose"); await process_frame
    if not check(main.get("native_page_layer")==null,"FORMAL_CLOSE"): return
    main.queue_free(); await process_frame
    print("A11M2_ASSISTANT_UPGRADE_SMOKE_PASS checks=%d routes=174 master_blocked=14"%checks); quit(0)
