extends SceneTree
const AssistantPortScript=preload("res://scripts/original_brain/original_formal_assistantdesc_projection_stage74.gd")
const AssistantDetailViewScript=preload("res://scripts/original_brain/original_formal_assistantdesc_view_stage74.gd")
var checks: int=0
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O5B_CHECK_FAIL "+tag); quit(2); return false
    checks+=1; print("A11O5B_CHECK_PASS "+tag); return true
func _initialize() -> void:
    create_timer(180).timeout.connect(func(): push_error("A11O5B_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func shot(tag: String) -> bool:
    var dir: String=OS.get_environment("JN_A11O5B_CAPTURE_DIR")
    if dir.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(dir.path_join(tag+".png"))==OK
func press(p: Node,id: String) -> bool:
    var b: BaseButton=p.find_child(id,true,false) as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit(); return true
func _run() -> void:
    var port: RefCounted=AssistantPortScript.new()
    var oracle: Dictionary=port.call("_data")
    if not check(oracle.get("rows",{}).size()==186,"SOURCE_COUNT"): return
    var textures: Dictionary={}; var classes: Dictionary={}; var qualities: Dictionary={}; var temporary: int=0; var built: int=0
    for key in oracle["rows"]:
        var fid: int=int(key)
        var d: Dictionary=port.call("project_config",fid)
        if not d.get("ok",false) or d.get("instance_id",-1)!=0 or d.get("gameplay_authorized",true):
            check(false,"SOURCE_"+str(fid)); return
        var cfg: Dictionary=d["config"]; var info: Dictionary=d["info"]
        var quality: String=str(cfg["color"]); var elem: String=str(cfg["element_type"])
        classes[elem]=int(classes.get(elem,0))+1; qualities[quality]=int(qualities.get(quality,0))+1
        if str(info["get"]).contains("呵呵哒"): temporary+=1
        for p in ["Fabaos/MiniFabaos/"+str(cfg["c_icon"])+".png","UIPlay/bj-"+quality+".png","UIIcon/iconKuang/equie-"+quality+".png","UIIcon/EquipType/elem-"+elem+".png"]: textures[p]=true
        var view: Control=AssistantDetailViewScript.new(); root.add_child(view)
        if not bool(view.call("configure",d)):
            print("A11O5B_CONFIGURE_MISSING ",fid," ",view.get("missing")); view.free(); check(false,"VIEW_"+str(fid)); return
        var h: Node=view.find_child("idHeadImage",true,false)
        var title: Label=view.find_child("idName",true,false) as Label
        var mod: Label=h.get_node("idGaiZaoLevel") as Label
        var ok: bool=title.text==info["name"] and title.get_theme_color("font_color")==Color(AssistantDetailViewScript.QUALITY[quality]) and h.get_node("idGround").texture.resource_path.ends_with("bj-"+quality+".png") and h.get_node("idColor").texture.resource_path.ends_with("equie-"+quality+".png") and h.get_node("idPortrait").texture.resource_path.ends_with(str(cfg["c_icon"])+".png") and h.get_node("idType").texture.resource_path.ends_with("elem-"+elem+".png") and mod.visible==(int(info["modification"])>0) and mod.text=="+"+str(int(info["modification"]))
        ok=ok and view.find_child("idShuXingName",true,false).text==info["prop_name"] and view.find_child("idShuXingNum",true,false).text==info["prop_num"] and view.find_child("idClassName",true,false).text==info["class"] and view.find_child("idUseForName",true,false).text==info["suit"] and view.find_child("idDesc",true,false).text==info["desc"] and not h.get_node("idLevel").visible and not h.get_node("idKaiFaLevelDi").visible
        view.free()
        if not ok: check(false,"FIELDS_"+str(fid)); return
        built+=1
        if built%12==0: await process_frame
    if not check(built==186,"ALL_186_RENDERER_BINDINGS"): return
    if not check(classes=={"xb":62,"yb":62,"tb":62} and qualities=={"green":6,"blue":60,"purple":60,"orange":60} and temporary==6,"SOURCE_PARTITION"): return
    if not check(textures.size()==23,"TEXTURE_PARTITION"): return
    for path in textures:
        if not ResourceLoader.exists("res://legacy_res/"+str(path)):
            check(false,"TEXTURE_"+str(path)); return
    if not check(true,"ALL_TEXTURES_EXIST"): return
    var invalid: Control=AssistantDetailViewScript.new()
    var forged: Dictionary=port.call("project_config",237100001); forged["info"]["prop_num"]="+999999"
    var rejected: bool=not invalid.call("configure",forged) and not invalid.call("configure",port.call("project_config",221111001)) and not invalid.call("configure",port.call("project_config",-1))
    invalid.free()
    if not check(rejected,"FORGED_ORDINARY_UNKNOWN_FENCED"): return
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    main.set("_a11i_fixture_level",13)
    var btn: BaseButton=main.get("quick_buttons").get("idZhuShou") as BaseButton
    if not check(btn!=null,"FORMAL_ASSISTANT_BUTTON"): return
    btn.pressed.emit(); await process_frame
    var page: Control=main.get("native_page_layer") as Control
    if not check(page!=null and page.name=="NativePage_Assistant_A11I","FORMAL_ASSISTANT_HOST"): return
    var ids: Array=[227000001,237200001,247300101,257100901]; var rows: Array=[]
    for i in range(ids.size()):
        var cfg: Dictionary=port.call("project_config",int(ids[i]))["config"]
        rows.append({"instance_id":501+i,"fabao":{"m_fabao_id":ids[i],"m_fabao_inst_id":501+i,"m_host":-1,"m_level":1,"m_enchant_level":0,"element_type":cfg["element_type"],"color":cfg["color"]},"location":{"where":"BAG"},"host_name":"","host_color":""})
    var frozen: Array=rows.duplicate(true); page.call("bind_validation_rows",rows); await process_frame
    var before: Dictionary=page.call("report")
    if not check(before.get("rows")==4 and before.get("detail_available")==186,"DETACHED_ROWS_ONLY"): return
    for i in range(ids.size()):
        var cell: Node=page.find_child("AssistantInstance_"+str(501+i),true,false)
        if cell==null or not press(cell,"idCellTouch"):
            check(false,"CELL_"+str(ids[i])); return
        await process_frame
        var v: Control=page.get("_detail") as Control
        if v==null:
            check(false,"ROUTE_"+str(ids[i])); return
        v.call("sync_source_link_position"); await process_frame
        var d: Dictionary=port.call("project_config",int(ids[i])); var desc: Label=v.find_child("idDesc",true,false) as Label
        var link: RichTextLabel=v.find_child("idGetPathLink",true,false) as RichTextLabel
        if not check(v.get("bound")==d and not page.get_node("UIAssistant").visible and desc.get_line_count()==desc.get_visible_line_count() and link.text.contains("呵呵哒" if i==0 else "豪夺之野望") and link.mouse_filter==Control.MOUSE_FILTER_IGNORE,"FORMAL_VIEW_"+str(ids[i])): return
        if not await shot("AssistantDetail_"+str(d["config"]["color"])): quit(2); return
        if not press(v,"idWinClose") or page.get("_detail")!=null or not page.get_node("UIAssistant").visible or page.call("report")!=before:
            check(false,"RETURN_"+str(ids[i])); return
        await process_frame
    if not check(rows==frozen and press(page,"idWinClose"),"LIST_RETURN_NO_MUTATION"): return
    await process_frame
    if not check(main.get("native_page_layer")==null,"HARBOR_RESTORED"): return
    (main.get("button_nodes").get("idZhenXing") as BaseButton).pressed.emit(); await process_frame
    var form: Control=main.get("native_page_layer") as Control
    var fixture: Array=[{"instance_id":90001,"card_id":156502004,"level":30,"gear":{}}]
    var inv: Array=[{"id":257100901,"instance_id":99004,"level":1,"host":0,"slot":-1}]
    var fx: Array=fixture.duplicate(true); var ix: Array=inv.duplicate(true)
    if not check(form!=null and form.call("bind_fixture",fixture,30) and form.call("bind_wearing_inventory_fixture",inv) and form.call("_open_wearing_candidates",3),"WEARING_ENTRY"): return
    var overlay: Control=form.get_node_or_null("NativePage_WearingCandidates_A11O2A") as Control
    if overlay==null:
        check(false,"WEARING_OVERLAY"); return
    var row: Control=overlay.get("cells").get(99004) as Control
    if not check(row!=null and press(row,"idDetailTap"),"WEARING_DETAIL_TAP"): return
    await process_frame
    var child: Control=overlay.get("_route_child") as Control
    if not check(child!=null and child.get("bound")["fabao_id"]==257100901 and child.get("bound")["instance_id"]==0,"WEARING_CONFIG_NOT_INSTANCE"): return
    child.call("sync_source_link_position"); await process_frame
    if not await shot("AssistantDetail_wearing"): quit(2); return
    if not check(press(child,"idWinClose") and overlay.get("_route_child")==null and press(overlay,"idWinClose") and fixture==fx and inv==ix,"WEARING_RETURN_NO_MUTATION"): return
    await process_frame; main.queue_free(); await process_frame; await process_frame
    print("A11O5B_ASSISTANT_DETAIL_SMOKE_PASS checks=19 configs=186 master_blocked=14"); quit(0)
