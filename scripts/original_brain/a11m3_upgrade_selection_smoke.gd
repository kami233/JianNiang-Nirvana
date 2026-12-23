extends SceneTree
const Port=preload("res://scripts/original_brain/original_upgrade_projection_stage79.gd")
const Assistant=preload("res://scripts/original_brain/original_assistant_upgrade_projection_stage79c.gd")
const Select=preload("res://scripts/original_brain/original_upgrade_material_selection_stage79d.gd")
const MATERIAL="UIFabaoUpgradeBody/idMaterialBlock/idMaterials/idItem1/idMaterialTap"
const MODIFY="UIFabaoUpgradeBody/idMaterialBlock/idFabaoCreate"
var checks: int=0
var geometry_checks: int=0
func _initialize() -> void:
    create_timer(90).timeout.connect(func(): push_error("A11M3_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11M3_CHECK_FAIL "+tag); quit(2); return false
    checks+=1; print("A11M3_CHECK_PASS "+tag); return true
func geo(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11M3A_CHECK_FAIL "+tag); quit(2); return false
    geometry_checks+=1; print("A11M3A_CHECK_PASS "+tag); return true
func center(n: Control) -> Vector2:
    return n.position+n.size*0.5
func bottom(n: Control) -> float:
    return n.position.y+n.size.y
func source_font(n: Label,fs: int) -> bool:
    return n.get_theme_font("font").resource_path=="res://legacy_res/UIFont/fzzy.ttf" and n.get_theme_font_size("font_size")==fs
func thirds(n: NinePatchRect) -> bool:
    if n==null or n.texture==null: return false
    var t: Vector2=n.texture.get_size()
    return n.get_patch_margin(SIDE_LEFT)==int(floor(t.x/3.0)) and n.get_patch_margin(SIDE_RIGHT)==int(floor(t.x/3.0)) and n.get_patch_margin(SIDE_TOP)==int(floor(t.y/3.0)) and n.get_patch_margin(SIDE_BOTTOM)==int(floor(t.y/3.0))
func mapped_axis(x: float,src: float,dst: float,a: float,b: float) -> float:
    if x<=a: return x
    if x>=src-b: return dst-(src-x)
    return a+(x-a)*(dst-a-b)/maxf(1.0,src-a-b)
func alpha_geometry(n: NinePatchRect) -> Dictionary:
    var im: Image=n.texture.get_image() if n.texture!=null else null
    if im==null or im.is_empty(): return {"ok":false,"reason":"NO_IMAGE"}
    if im.is_compressed() and im.decompress()!=OK: return {"ok":false,"reason":"IMAGE_DECOMPRESS"}
    var used: Rect2i=im.get_used_rect()
    var l: float=n.get_patch_margin(SIDE_LEFT); var r: float=n.get_patch_margin(SIDE_RIGHT)
    var t: float=n.get_patch_margin(SIDE_TOP); var b: float=n.get_patch_margin(SIDE_BOTTOM)
    if used.size.x<=0 or used.size.y<=0 or n.size.x<l+r or n.size.y<t+b: return {"ok":false,"reason":"INVALID_ALPHA_OR_PATCH"}
    var x0: float=mapped_axis(used.position.x,im.get_width(),n.size.x,l,r)
    var x1: float=mapped_axis(used.end.x,im.get_width(),n.size.x,l,r)
    var y0: float=mapped_axis(used.position.y,im.get_height(),n.size.y,t,b)
    var y1: float=mapped_axis(used.end.y,im.get_height(),n.size.y,t,b)
    return {"ok":true,"source_alpha":str(used),"mapped_alpha":str(Rect2(x0,y0,x1-x0,y1-y0)),"x0":x0,"x1":x1}
func tap(n: Node,path: String) -> bool:
    if not is_instance_valid(n): return false
    var b: BaseButton=n.get_node_or_null(path) as BaseButton
    if b==null or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit(); return true
func shot(label: String) -> bool:
    var d: String=OS.get_environment("JN_A11M3_CAPTURE_DIR")
    if d.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(d.path_join(label+".png"))==OK
func row(id: int,iid: int,lv: int,host: int=0) -> Dictionary:
    var c: Dictionary=Port.new().call("config",id)
    return {"instance_id":iid,"config":c,"fabao":{"m_fabao_id":id,"m_fabao_inst_id":iid,"m_level":lv,"m_host":host if host>0 else -1,"m_enchant_level":0,"power":int(floor(float(c["power"])+lv*float(c["power_grow"]))),"color":c["color"],"element_type":c["element_type"],"range":c["range"],"num":c["num"],"skill":c["skill"]},"location":{"where":"EQUIPPED" if host>0 else "BAG","card":host},"host_name":"宁海号" if host>0 else "","host_color":"orange" if host>0 else "white"}
func ar(id: int,iid: int,host: int=0) -> Dictionary:
    var p: RefCounted=Assistant.new(); p.call("assistant_source")
    var c: Dictionary=p.get("contract")["configs"][str(id)]
    return {"instance_id":iid,"fabao":{"m_fabao_id":id,"m_fabao_inst_id":iid,"m_level":1,"m_enchant_level":0,"element_type":c["element_type"],"color":c["color"]},"location":{"where":"EQUIPPED" if host>0 else "BAG","card":host},"host_name":"宁海号" if host>0 else "","host_color":"orange" if host>0 else ""}
func pick(v: Control,iid: int) -> bool:
    var selector: Control=v.get("_m3_selector") as Control
    return tap(selector,"UIFabaoList/idView/idChildView/MaterialInstance_"+str(iid)+"/idSelectMaterial")
func _run() -> void:
    var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A11M3_MATERIAL_CONFIG_SOURCE.json"))
    if not check(raw["configs"].size()==486,"CONFIG_486"): return
    var own: Dictionary=row(221111001,101,20)
    var inv: Array=[own,row(221111001,202,1),row(221111001,203,20),row(221111001,204,20,901)]
    var frozen: Array=inv.duplicate(true)
    var q: Dictionary=Port.new().call("project",own,inv,{},12,5000)
    var a: Dictionary=Select.resolve(q,[202]); var b: Dictionary=Select.resolve(q,[204]); var c: Dictionary=Select.resolve(q,[203])
    if not check(a["gate"]=="MATERIAL_LEVEL_INSUFFICIENT" and b["gate"]=="EQUIPPED_MATERIAL_CONFIRMATION_PENDING" and c["gate"]=="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED" and c["fabao_ids"]==[203,101],"SELECTED_LEVEL_HOST_AND_REQUEST"): return
    if not check(not Select.resolve(q,[101])["ok"] and not Select.resolve(q,[203,203])["ok"] and not Select.resolve(q,[999])["ok"] and inv==frozen,"REJECT_SELF_DUPLICATE_UNKNOWN"): return
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var entry: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    if not check(entry!=null,"FORMAL_ENTRY"): return
    entry.pressed.emit(); await process_frame
    var p: Control=main.get("native_page_layer") as Control
    p.set("_all_rows",inv.duplicate(true)); p.call("bind_upgrade_fixture",12,5000,{}); await process_frame
    var cell: Node=p.find_child("FabaoInstance_101",true,false)
    if not check(tap(cell,"idFuMo"),"ORDINARY_REAL_CELL"): return
    await process_frame
    var v: Control=p.get("_upgrade_detail") as Control
    if not check(tap(v,MATERIAL) and is_instance_valid(v.get("_m3_selector")),"MATERIAL_LIST_OPENS"): return
    await process_frame; await process_frame
    var s: Control=v.get("_m3_selector") as Control
    var rows: Array=s.get("entries"); var ids: Array=[]
    for r in rows: ids.append(int(r["fabao"]["m_fabao_inst_id"]))
    if not check(ids.size()==3 and ids[2]==202 and ids.has(203) and ids.has(204) and not v.get_node("UIFabaoUpgradeBody").visible,"ORDER_AND_HIDE_PARENT"): return
    var sp: Control=s.get_node("UIFabaoList") as Control
    var fv: ScrollContainer=sp.get_node("idTitleView") as ScrollContainer
    var sv: ScrollContainer=sp.get_node("idView") as ScrollContainer
    var ft: Control=sp.get_node("idBottom") as Control
    var ct: Control=sp.get_node("idCountSprite") as Control
    print("A11M3A_LIST_GEOMETRY "+JSON.stringify({"panel":str(sp.get_rect()),"filter":str(fv.get_rect()),"list":str(sv.get_rect()),"footer":str(ft.get_rect()),"count":str(ct.get_rect()),"source":sp.get_meta("source_geometry")}))
    if not geo(fv.position==Vector2(24,27) and fv.size==Vector2(590,43) and sv.position==Vector2(0,78) and bottom(fv)<=sv.position.y,"FILTER_ANCHOR_NO_FIRST_ROW_OCCLUSION"): return
    if not geo(sp.position==Vector2(0,233) and is_equal_approx(sp.size.y,s.size.y-316) and is_equal_approx(bottom(ft)+sp.position.y,s.size.y) and bottom(sv)<=ct.position.y+0.01 and bottom(ct)<=ft.position.y+0.01,"FOOTER_COUNT_SCROLL_SAFE_AREA"): return
    var f0: Label=fv.get_node("idFilterNode/FabaoClass_0/idFuncName") as Label
    var f1: Label=fv.get_node("idFilterNode/FabaoClass_1/idFuncName") as Label
    if not geo(source_font(f0,24) and source_font(f1,24) and f0.get_theme_color("font_color")==Color("FFEABD") and f1.get_theme_color("font_color")==Color("FFD15F"),"SOURCE_SELECTED_FILTER_COLOR_FONT"): return
    var al: TextureRect=sp.get_node("idLeftJianTou") as TextureRect
    var arw: TextureRect=sp.get_node("idRightJianTou") as TextureRect
    if not geo(al.texture!=null and al.texture.resource_path=="res://legacy_res/UIPlay/arrow-left.png" and arw.texture==al.texture and arw.flip_h and not al.flip_h and is_equal_approx(float(al.get_meta("source_rest_x"))+al.size.x,34) and is_equal_approx(float(arw.get_meta("source_rest_x")),604) and is_equal_approx(center(al).y,49.5) and is_equal_approx(center(arw).y,49.5),"SOURCE_FILTER_ARROWS_AND_MIRROR"): return
    var all_rows: bool=true
    for id in ids:
        var rn: Control=sv.get_node("idChildView/MaterialInstance_"+str(id)) as Control
        var power: Label=rn.get_node("idPower") as Label
        var ran: Label=rn.get_node("idSkillRange") as Label
        var sk: Label=rn.get_node("idSkillMsg") as Label
        all_rows=all_rows and rn.size==Vector2(640,128) and source_font(power,25) and source_font(ran,20) and source_font(sk,20) and is_equal_approx(bottom(power),83) and is_equal_approx(bottom(ran),113) and is_equal_approx(bottom(sk),113)
    if not geo(all_rows,"CELL_SOURCE_TTF_BOTTOM_ANCHORS"): return
    var ok_btn: Control=ft.get_node("idOk") as Control
    if not geo(center(ok_btn)==Vector2(540,65) and ok_btn.size==Vector2(174,68) and is_equal_approx(center(ft.get_node("idMaterialSelectedLab") as Control).y,40) and is_equal_approx(center(ft.get_node("idMaterialNeedLab") as Control).y,80),"SOURCE_FOOTER_CHILD_COORDINATES"): return
    if not check(tap(s,"UIFabaoList/idBottom/idOk") and s.get("last_message")=="你选择的材料数量不对" and is_instance_valid(v.get("_m3_selector")),"EMPTY_CONFIRM_REFUSED"): return
    if not await shot("UpgradeMaterial_selector"): quit(2); return
    if not check(pick(v,202) and v.get("_m3_selector")==null and v.get_node("UIFabaoUpgradeBody").visible and v.call("report")["selected_material_ids"]==[202],"SINGLE_TAP_RETURNS"): return
    if not check(tap(v,MODIFY) and v.get("last_intent")=="MATERIAL_LEVEL_INSUFFICIENT","SELECTED_LOW_LEVEL_BLOCKED"): return
    if not tap(v,MATERIAL): quit(2); return
    s=v.get("_m3_selector") as Control
    if not check(s!=null and s.get("selected")==[202] and tap(s,"UIFabaoList/idWinClose") and v.call("report")["selected_material_ids"]==[202],"CANCEL_PRESERVES_SELECTION"): return
    if not tap(v,MATERIAL) or not pick(v,204): quit(2); return
    if not check(tap(v,MODIFY) and is_instance_valid(v.get("_m3_confirm")),"EQUIPPED_CONFIRM_OPENS"): return
    var dlg: Control=v.get("_m3_confirm") as Control
    if not check(dlg.get_node("idDialog/idContent").text=="材料中的装备已经被装备,\n你确定改造吗？","SOURCE_CONFIRM_TEXT"): return
    var dp: Control=dlg.get_node("idDialog") as Control
    var frame: NinePatchRect=dp.get_node("idDialogFrame") as NinePatchRect
    var decor: NinePatchRect=dp.get_node("idBottomDecor") as NinePatchRect
    var yes: Control=dp.get_node("idOk") as Control
    var no: Control=dp.get_node("idExtern") as Control
    var close: Control=dp.get_node("idCloseBtn") as Control
    var body: Label=dp.get_node("idContent") as Label
    print("A11M3A_DIALOG_GEOMETRY "+JSON.stringify({"root":str(dlg.size),"frame":str(frame.get_rect()),"panel":str(dp.get_rect()),"title":str((dp.get_node("idBottomBack") as Control).get_rect()),"body":str(body.get_rect()),"decor":str(decor.get_rect()),"ok":str(yes.get_rect()),"cancel":str(no.get_rect()),"close":str(close.get_rect())}))
    if not geo(dp.size==Vector2(534,400) and center(dp)==dlg.size*0.5 and frame.position==Vector2.ZERO and frame.size==dp.size and thirds(frame),"DIALOG_SOURCE_SIZE_DEFAULT_THIRDS"): return
    if not geo(decor.position==Vector2(43,333.5) and decor.size==Vector2(448,57) and thirds(decor) and center(yes)==Vector2(177,362) and center(no)==Vector2(357,362) and yes.size==Vector2(174,68) and no.size==yes.size,"DIALOG_LUA_BUTTONS_AND_DECOR"): return
    var title_bg: Control=dp.get_node("idBottomBack") as Control
    if not geo(center(close)==Vector2(483,14) and close.size==Vector2(75,77) and is_equal_approx(bottom(title_bg),16) and center(body).is_equal_approx(Vector2(275,170)) and source_font(body,25),"DIALOG_TITLE_CLOSE_AND_PLAIN_TEXT_ANCHORS"): return
    var alpha: Dictionary=alpha_geometry(frame)
    print("A11M3A_DIALOG_ALPHA_BOUNDS "+JSON.stringify(alpha))
    if not geo(bool(alpha.get("ok",false)) and float(alpha.get("x0",9999))<=center(yes).x and float(alpha.get("x1",-1))>=center(no).x,"DIALOG_TEXTURE_ALPHA_COVERS_ACTION_CENTERS"): return
    if not await shot("UpgradeMaterial_equipped_confirm"): quit(2); return
    if not check(tap(dlg,"idDialog/idExtern") and v.get("_m3_confirm")==null and v.get("last_intent")=="EQUIPPED_MATERIAL_CONFIRMATION_CANCELLED","CONFIRM_CANCEL"): return
    if not tap(v,MODIFY): quit(2); return
    dlg=v.get("_m3_confirm") as Control
    if not tap(dlg,"idDialog/idOk"): quit(2); return
    var request: Dictionary=v.call("report")["request_preview"]
    if not check(request.get("confirmed",false) and request["fabao_ids"]==[204,101] and not request["sent"] and not request["gameplay_authorized"],"CONFIRM_ACCEPT_NO_SEND"): return
    if not tap(v,MATERIAL) or not pick(v,203): quit(2); return
    if not check(tap(v,MODIFY) and v.get("_m3_confirm")==null and v.get("last_intent")=="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED","BAG_SELECTION_NO_CONFIRM"): return
    if not tap(v,"idWinClose"): quit(2); return
    await process_frame
    p.set("_all_rows",[own.duplicate(true)]); p.call("bind_upgrade_fixture",12,5000,{}); await process_frame
    cell=p.find_child("FabaoInstance_101",true,false)
    if not tap(cell,"idFuMo"): quit(2); return
    await process_frame; v=p.get("_upgrade_detail") as Control
    if not check(tap(v,MATERIAL) and is_instance_valid(v.get("material_modal")) and v.get("_m3_selector")==null,"NO_CANDIDATE_CONFIG_DESC"): return
    var modal: Control=v.get("material_modal") as Control
    if not check(int(modal.get_meta("source_config_id"))==221111001 and int(modal.get_meta("source_virtual_level"))==20 and modal.get_node("idFBDescLayer/idHeadImage_fabao").visible,"SOURCE_CONFIG_LEVEL"): return
    if not await shot("UpgradeMaterial_no_candidate"): quit(2); return
    if not tap(modal,"idFBDescLayer/idBack"): quit(2); return
    await process_frame; await process_frame
    if not check(not is_instance_valid(modal) and v.is_visible_in_tree() and tap(v,"idWinClose"),"CONFIG_RETURN"): return
    await process_frame
    if not tap(p,"UIFabaoTabs/idClose"): quit(2); return
    await process_frame
    main.set("_a11i_fixture_level",13); var ab: BaseButton=main.get("quick_buttons").get("idZhuShou") as BaseButton; ab.pressed.emit(); await process_frame
    var ap: Control=main.get("native_page_layer") as Control
    var ai: Array=[ar(237100101,101),ar(237100001,201),ar(237100001,202),ar(237100001,203),ar(237100001,204,901)]
    var af: Array=ai.duplicate(true)
    ap.call("bind_validation_rows",ai); ap.call("bind_assistant_upgrade_fixture",13,0,{}); await process_frame
    if not tap(ap.find_child("AssistantInstance_101",true,false),"idFuMo"): quit(2); return
    await process_frame; v=ap.get("_detail") as Control
    if not check(tap(v,MATERIAL) and is_instance_valid(v.get("material_modal")) and v.get("_m3_selector")==null,"ASSISTANT_CONFIG_EVEN_WITH_FOUR"): return
    modal=v.get("material_modal") as Control
    if not check(int(modal.get_meta("source_config_id"))==237100001 and int(modal.get_meta("source_virtual_level"))==1,"ASSISTANT_BASE_CONFIG"): return
    if not await shot("AssistantUpgrade_material_config"): quit(2); return
    if not tap(modal,"idFBDescLayer/idBack"): quit(2); return
    await process_frame; await process_frame
    if not check(tap(v,MODIFY) and is_instance_valid(v.get("_m3_confirm")),"FOURTH_EQUIPPED_CONFIRM"): return
    if not tap(v.get("_m3_confirm"),"idDialog/idOk"): quit(2); return
    request=v.call("report")["request_preview"]
    if not check(request["material_ids"].size()==4 and request["material_ids"].has(204) and request["fabao_ids"].back()==101 and request["confirmed"] and not request["sent"] and ai==af and inv==frozen,"FOUR_IDS_NO_WRITE"): return
    if not tap(v,"idWinClose"): quit(2); return
    await process_frame
    if not tap(ap,"UIAssistant/idWinClose"): quit(2); return
    await process_frame
    if not check(main.get("native_page_layer")==null,"FORMAL_CLOSE"): return
    main.queue_free(); await process_frame
    print("A11M3_UPGRADE_MATERIAL_SMOKE_PASS checks=%d configs=486 master_blocked=14"%checks)
    print("A11M3A_GEOMETRY_SMOKE_PASS checks=%d master_blocked=14"%geometry_checks); quit(0)
