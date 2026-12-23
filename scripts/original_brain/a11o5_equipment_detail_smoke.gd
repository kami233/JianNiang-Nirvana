extends SceneTree
const Port=preload("res://scripts/original_brain/original_formal_fabaodesc_projection_stage73.gd")
const View=preload("res://scripts/original_brain/original_formal_fabaodesc_view_stage73.gd")
var checks: int=0
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O5_CHECK_FAIL "+tag); quit(2); return false
    checks+=1; print("A11O5_CHECK_PASS "+tag); return true
func _initialize() -> void:
    create_timer(110).timeout.connect(func(): push_error("A11O5_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func shot(tag: String) -> bool:
    var dir: String=OS.get_environment("JN_A11O5_CAPTURE_DIR")
    if dir.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(dir.path_join(tag+".png"))==OK
func _run() -> void:
    var port: RefCounted=Port.new()
    var oracle: Dictionary=port.call("_data")
    if not check(oracle.get("rows",{}).size()==1816 and oracle.get("source_errors",{}).size()==104 and oracle.get("excluded_aux",[]).size()==186,"SOURCE_PARTITION"): return
    var textures: Dictionary={}; var count: int=0
    for key in oracle["rows"]:
        var d: Dictionary=port.call("project_config",int(key),1,0)
        if not d.get("ok",false) or int(d["power"])!=int(d["info"]["power_lv1"]) or d["props"].size()!=3:
            check(false,"PROJECTION_"+str(key)); return
        var c: Dictionary=d["config"]
        for path in ["Fabaos/MiniFabaos/"+str(c["c_icon"])+".png","UIPlay/bj-"+str(c["color"])+".png","UIIcon/iconKuang/equie-"+str(c["color"])+".png","UIIcon/EquipType/elem-"+str(c["element_type"])+".png"]: textures[path]=true
        count+=1
    if not check(count==1816,"ALL_1816_SOURCE_PROJECTIONS"): return
    for path in textures:
        if not ResourceLoader.exists("res://legacy_res/"+str(path)):
            check(false,"TEXTURE_"+str(path)); return
    if not check(textures.size()==62,"ALL_PINNED_TEXTURE_PATHS"): return
    for key in oracle["source_errors"]:
        if port.call("project_config",int(key),1).get("ok",true):
            check(false,"SOURCE_ERROR_"+str(key)); return
    if not check(not port.call("project_config",237100001,1).get("ok",true) and not port.call("project_config",-1,1).get("ok",true),"SOURCE_ERRORS_ASSISTANTS_UNKNOWN_FENCED"): return
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var btn: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    if not check(btn!=null,"FORMAL_EQUIPMENT_ENTRY"): return
    btn.pressed.emit(); await process_frame
    var page: Control=main.get("native_page_layer") as Control
    if not check(page!=null and page.name=="NativePage_FabaoTabs_A11F","FORMAL_LIST_HOST"): return
    var baseline: Dictionary=page.call("report")
    var ids: Array=[231111101, 245141101, 254411101, 223311101, 232211101, 256511101]
    for fid in ids:
        var d: Dictionary=port.call("project_config",int(fid),1,1)
        if not bool(page.call("_open_detail",d)):
            check(false,"VIEW_OPEN_"+str(fid)); return
        await process_frame
        var v: Control=page.get("_detail") as Control
        var c: Dictionary=d["config"]; var head: Node=v.find_child("idHeadImage",true,false)
        var level: Label=head.get_node("idGaiZaoLevel") as Label
        var title: Label=v.find_child("idName",true,false) as Label
        var elem: String=str(c["element_type"]); var color: String=str(c["color"])
        if not check(v.get("missing").is_empty() and title.text==c["name"] and title.get_theme_color("font_color")==Color(View.QUALITY[color]) and head.get_node("idGround").texture.resource_path.ends_with("bj-"+color+".png") and head.get_node("idColor").texture.resource_path.ends_with("equie-"+color+".png") and head.get_node("idType").texture.resource_path.ends_with("elem-"+elem+".png") and head.get_node("idPortrait").texture.resource_path.ends_with(str(c["c_icon"])+".png") and level.visible and level.text=="+1" and v.find_child("idElemType",true,false).get_node("idOldValue").text==View.ELEMENT[elem] and v.find_child("idSpecailCards",true,false).text==d["info"]["special"] and v.find_child("idSkillDesc",true,false).text==d["info"]["skill_desc"],"VIEW_"+str(fid)): return
        if not await shot("EquipmentDetail_"+elem): quit(2); return
        if elem=="dd":
            var scroll: ScrollContainer=v.find_child("idDescView",true,false) as ScrollContainer
            scroll.scroll_vertical=182; await process_frame
            if not await shot("EquipmentDetail_dd_scroll"): quit(2); return
        (v.get_node("idWinClose") as BaseButton).pressed.emit(); await process_frame
        if page.get("_detail")!=null or not page.get_node("UIFabaoTabs").visible or page.call("report")!=baseline:
            check(false,"RETURN_"+str(fid)); return
    if not check(not page.call("_open_detail",port.call("project_config",221111201,1)) and not page.call("_open_detail",port.call("project_config",221112201,1)) and page.get("_detail")==null,"UNRESOLVED_NO_VIEW"): return
    (page.find_child("idClose",true,false) as BaseButton).pressed.emit(); await process_frame
    (main.get("button_nodes").get("idZhenXing") as BaseButton).pressed.emit(); await process_frame
    var host: Control=main.get("native_page_layer") as Control
    var cards: Array=[{"instance_id":90001,"card_id":156502004,"level":30,"gear":{0:{"id":231111101,"instance_id":99001,"level":1,"enchant":1}}}]
    var inv: Array=[{"id":231111101,"instance_id":99001,"level":1,"host":90001,"slot":0}]
    var frozen: Array=cards.duplicate(true); var frozen_inv: Array=inv.duplicate(true)
    if not check(host.call("bind_fixture",cards,30) and host.call("bind_wearing_inventory_fixture",inv) and host.call("_open_wearing_candidates",0),"NON_GUIDE_WEARING_ENTRY"): return
    var list: Control=host.get_node_or_null("NativePage_WearingCandidates_A11O2A") as Control
    var tap: BaseButton=list.get_node_or_null("UIFabaoList/idLayer/idSprite/idDetailTap") as BaseButton
    if not check(tap!=null and not tap.disabled,"NON_GUIDE_DETAIL_TAP"): return
    tap.pressed.emit(); await process_frame
    var detail: Control=list.get("_route_child") as Control
    if not check(detail!=null and detail.get("bound")["fabao_id"]==231111101 and detail.get("bound")["instance_id"]==99001 and not detail.get("bound")["gameplay_authorized"],"NON_GUIDE_REAL_ROUTE"): return
    (detail.get_node("idWinClose") as BaseButton).pressed.emit(); await process_frame
    if not check(list.get("_route_child")==null and list.get_node("UIFabaoList").visible and cards==frozen and inv==frozen_inv,"RETURN_NO_MUTATION"): return
    main.queue_free(); await process_frame; await process_frame
    print("A11O5_EQUIPMENT_DETAIL_SMOKE_PASS checks="+str(checks)+" configs=1816 master_blocked=14"); quit(0)
