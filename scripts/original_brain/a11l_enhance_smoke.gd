extends SceneTree
const Receipt=preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Equipment=preload("res://scripts/original_brain/original_formal_equipment_response_journal_stage63.gd")
const Enhance=preload("res://scripts/original_brain/original_enhance_projection_stage78.gd")
var checks: int=0
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11L_CHECK_FAIL "+label); quit(2); return false
    checks+=1; print("A11L_CHECK_PASS "+label); return true
func _initialize() -> void:
    create_timer(55.0).timeout.connect(func(): push_error("A11L_CHECK_FAIL WATCHDOG"); quit(3))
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
    var dir: String=OS.get_environment("JN_A11L_CAPTURE_DIR")
    if dir.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(dir.path_join(label+".png"))==OK
func _run() -> void:
    var port: RefCounted=Enhance.new()
    if not check(port.call("cost",1)==20 and port.call("cost",2)==21 and port.call("cost",19)==1334 and port.call("cost",40)==16020 and port.call("cost",98)==386954,"SOURCE_COST"): return
    if not check(port.call("gate","green",20,1,0)=="QUALITY_CAP" and port.call("gate","blue",40,100,999999)=="QUALITY_CAP" and port.call("gate","purple",70,100,999999)=="QUALITY_CAP" and port.call("gate","orange",99,100,999999)=="QUALITY_CAP" and port.call("gate","white",1,100,999999)=="QUALITY_OR_LEVEL_UNQUALIFIED","SOURCE_QUALITY_CAPS"): return
    if not check(port.call("gate","green",12,6,999999)=="PLAYER_DOUBLE_CAP" and port.call("gate","green",11,6,999999)=="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED" and port.call("gate","green",1,-1,100)=="PLAYER_LEVEL_UNQUALIFIED" and port.call("gate","green",1,6,-1)=="MONEY_UNQUALIFIED" and port.call("gate","green",1,6,19)=="MONEY_INSUFFICIENT" and port.call("gate","green",1,6,20)=="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED","DOUBLE_LEVEL_AND_MONEY_BOUNDARIES"): return
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var button: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    if not check(button!=null,"FORMAL_EQUIPMENT_ENTRY"): return
    button.pressed.emit(); await process_frame
    var p: Control=main.get("native_page_layer") as Control
    if p==null: check(false,"FORMAL_PAGE_MISSING"); return
    var receipt: RefCounted=Receipt.new()
    var state: Dictionary=blank(2026,11)
    for day in range(1,4):
        state=claim(receipt,state,day)
        if state.is_empty(): check(false,"FIXTURE_RECEIPT"); return
    var gear: RefCounted=Equipment.new()
    var gain: Dictionary=gear.call("prepare",state,receipt.call("card_state_projection",state),"guide0","GUIDE_GAIN",{"guide_id":0,"code":9002013,"m_type":1,"m_item_id":221111001,"m_item_inst_id":101,"m_level":1})
    if not gain.get("ok",false): check(false,"FIXTURE_GEAR"); return
    var snap: Dictionary={"ok":true,"exists":true,"state":gain["state"]}
    var frozen: Dictionary=snap.duplicate(true)
    p.call("bind_snapshot",snap)
    await process_frame
    var cell: Control=p.find_child("FabaoInstance_101",true,false) as Control
    if not check(cell!=null and cell.get_node("idLianGong").disabled,"UNQUALIFIED_ENTRY_FENCED"): return
    p.call("bind_enhance_fixture",6,20)
    await process_frame
    cell=p.find_child("FabaoInstance_101",true,false) as Control
    if cell==null or not press(cell,"idLianGong"): check(false,"SOURCE_CELL"); return
    await process_frame
    var v: Control=p.get("_enhance_detail") as Control
    if not check(is_instance_valid(v) and not p.get_node("UIFabaoTabs").visible and v.call("report").get("missing")==[],"REAL_CELL_OPENS_READONLY_DETAIL"): return
    var b: Control=v.get_node("UIFabaoEnhanceBody/idContent") as Control
    var q: Dictionary=v.get("projection")
    if not check(q["power"]==84 and q["power_delta"]==4 and q["next_power"]==88 and b.get_node("idPower/idOldValue").text=="84" and b.get_node("idPower/idAddValue").text=="+4" and not b.get_node("idPower/idNewValue").visible,"SOURCE_POWER_DELTA_NOT_REPLACEMENT"): return
    # Let Godot finish deferred minimum-size updates, then measure every XML
    # witness independently. No short-circuit loss of failing geometry evidence.
    await process_frame
    await process_frame
    var outer: Control=b.get_parent() as Control
    var head: Control=b.get_node("idHeadImage") as Control
    var enhance_button: Control=b.get_node("idEnhance") as Control
    var auto_button: Control=b.get_node("idAutoEnhance") as Control
    var desc: Label=b.get_node("idDescTitle/idDesc") as Label
    var desc_title: Label=b.get_node("idDescTitle") as Label
    var tests: Dictionary={
        "panel_size":b.size==Vector2(580,688),
        "panel_position":b.position==Vector2(30,0),
        "outer_y":is_equal_approx(outer.position.y,343.3125),
        "portrait_center":head.position+Vector2(55,55)==Vector2(135,133.5),
        "enhance_size":enhance_button.size==Vector2(174,64),
        "auto_size":auto_button.size==Vector2(174,64),
        "desc_size":desc.size==Vector2(380,120),
        "desc_position":desc.position==Vector2(115,0),
        "desc_wrap":desc.autowrap_mode==TextServer.AUTOWRAP_WORD_SMART and desc.clip_text,
        "desc_text_preserved":desc.text==str(q["info"]["desc"])
    }
    print("A11LA_GEOMETRY "+JSON.stringify({
        "checks":tests,"panel_size":str(b.size),"panel_position":str(b.position),
        "outer_position":str(outer.position),"portrait_center":str(head.position+Vector2(55,55)),
        "enhance_size":str(enhance_button.size),"auto_size":str(auto_button.size),
        "desc_size":str(desc.size),"desc_position":str(desc.position),
        "desc_minimum_size":str(desc.get_combined_minimum_size()),
        "desc_title_size":str(desc_title.size),"desc_line_count":desc.get_line_count(),
        "desc_clip_text":desc.clip_text,"desc_autowrap_mode":desc.autowrap_mode
    }))
    var geom: bool=true
    for key in tests:
        if not bool(tests[key]):
            geom=false
            print("A11LA_GEOMETRY_MISMATCH "+str(key))
    if not check(geom,"SOURCE_XML_GEOMETRY"): return
    var fonts: bool=true
    for path in ["idName","idPower/idAddValue","idSkillNameTitle/idSkillName","idRateTitle/idRate","idDescTitle/idDesc","idMoney/idNeedMoney"]:
        var l: Label=b.get_node(path) as Label
        fonts=fonts and l.get_theme_font("font").resource_path=="res://legacy_res/UIFont/fzzy.ttf" and l.get_theme_font_size("font_size")==25
    fonts=fonts and b.get_node("idAutoEnhance/idText").get_theme_font("font").resource_path=="res://legacy_res/UIFont/25haohan.fnt" and b.get_node("idHeadImage/idLevel").get_theme_font("font").resource_path=="res://legacy_res/UIFont/a11g2/20fangzheng.fnt"
    if not check(fonts and b.get_node("idSkillNameTitle/idSkillName").text=="伤害" and b.get_node("idRateTitle/idRate").text=="平常" and b.get_node("idSuitForDescTitle/idSuitForDesc").text=="战列舰、护卫舰、巡洋舰","SOURCE_TEXT_AND_FONTS"): return
    if not await capture("EnhanceDetail_ready"): quit(2); return
    if not check(press(b,"idEnhance") and v.get("last_intent")=="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED" and v.get("last_request")["m_IsAuto"]==false and v.get("last_request")["m_from_card"]==false and v.get("last_request")["m_card_inst_id"]==0 and v.get("last_request")["m_cost"]==20 and v.get("last_request")["sent"]==false,"SINGLE_SOURCE_INTENT_NO_SEND"): return
    if not check(press(b,"idAutoEnhance") and v.get("last_request")["m_IsAuto"]==true and v.get("last_request")["sent"]==false and v.get("fb")["m_level"]==1 and snap==frozen,"AUTO_SOURCE_INTENT_NO_WRITE"): return
    var hostq: Dictionary=q.duplicate(true); hostq["host"]=901
    var host_request: Dictionary=port.call("request",hostq,false)
    if not check(host_request["m_from_card"] and host_request["m_card_inst_id"]==901 and host_request["wire_code"]==1058 and host_request["wire_destination"]==122,"EQUIPPED_PACKET_SHAPE_ONLY"): return
    if not press(v,"idWinClose"): check(false,"BACK"); return
    await process_frame
    if not check(not is_instance_valid(v) and p.get("_enhance_detail")==null and p.get_node("UIFabaoTabs").visible and p.get("_research_page")==1,"RETURN_OWNED_LIST"): return
    p.call("bind_enhance_fixture",6,19); await process_frame
    cell=p.find_child("FabaoInstance_101",true,false) as Control
    if cell==null or not press(cell,"idLianGong"): check(false,"SHORTAGE_CELL"); return
    v=p.get("_enhance_detail") as Control
    if not is_instance_valid(v): check(false,"SHORTAGE_VIEW_MISSING"); return
    b=v.get_node("UIFabaoEnhanceBody/idContent") as Control
    if not check(b.get_node("idMoney/idNeedMoney").get_theme_color("font_color")==Color("FF0000") and press(b,"idEnhance") and v.get("last_intent")=="MONEY_INSUFFICIENT" and v.get("last_request").is_empty(),"INSUFFICIENT_RESOURCES_NO_INTENT"): return
    if not await capture("EnhanceDetail_shortage"): quit(2); return
    if not press(v,"idWinClose"): check(false,"BACK_2"); return
    await process_frame
    if not press(p,"UIFabaoTabs/idClose"): check(false,"CLOSE_TABS"); return
    await process_frame
    if not check(not is_instance_valid(p) and snap==frozen,"FORMAL_CLOSE_NO_WRITE"): return
    main.queue_free(); await process_frame
    print("A11L_ENHANCE_SMOKE_PASS checks=15 master_blocked=14")
    quit(0)
