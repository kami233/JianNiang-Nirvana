extends SceneTree
const Receipt=preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Equipment=preload("res://scripts/original_brain/original_formal_equipment_response_journal_stage63.gd")
const Develop=preload("res://scripts/original_brain/original_formal_develop_preview_stage77.gd")
var checks: int=0
var added_checks: int=0
func extra(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11K2_CHECK_FAIL "+label); quit(2); return false
    added_checks+=1; print("A11K2_CHECK_PASS "+label); return true
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11K1_CHECK_FAIL "+label); quit(2); return false
    checks+=1; print("A11K1_CHECK_PASS "+label); return true
func _initialize() -> void:
    create_timer(55.0).timeout.connect(func(): push_error("A11K1_CHECK_FAIL WATCHDOG"); quit(3))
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
    var dir: String=OS.get_environment("JN_A11K2_CAPTURE_DIR")
    if dir.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(dir.path_join(label+".png"))==OK
func _run() -> void:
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
    var prior: Dictionary=snap.duplicate(true)
    p.call("bind_snapshot",snap); p.call("bind_develop_fixture_level",16)
    p.call("bind_develop_detail_fixture",{"7011":3,"7012":2,"7013":1,"7014":1},25,30)
    if not check(press(p,"UIFabaoTabs/idPage3") and p.get("_research_page")==3,"SOURCE_DEVELOP_TAB"): return
    var cell: Control=p.find_child("FabaoInstance_101",true,false) as Control
    if cell==null or not press(cell,"idSprite"): check(false,"SOURCE_CELL"); return
    await process_frame
    var v: Control=p.get("_develop_detail") as Control
    if not check(is_instance_valid(v) and not p.get_node("UIFabaoTabs").visible and v.call("report").get("missing")==[],"REAL_CELL_OPENS_SOURCE_DETAIL"): return
    var b: Control=v.get_node("UIFabaoEnchantBody") as Control
    var mat: Control=b.get_node("idMaterials") as Control
    var prop: Control=b.get_node("idProps") as Control
    var frozen: Dictionary=v.get("fb").duplicate(true)
    var initial: Dictionary=v.call("report")["projection"]
    var geom: bool=b.position==Vector2(0,367) and b.get_node("idSummary").size==Vector2(580,211) and prop.position==Vector2(30,216) and mat.position==Vector2(30,382)
    for i in range(3):
        var n: Control=mat.get_node("idItem"+str(i+1))
        geom=geom and n.position+Vector2(55,55)==Vector2(124+160*i,105) and int(n.get_meta("item_id"))==7011+i
    if not check(geom and not mat.get_node("idItem4").visible,"XML_LUA_GEOMETRY_THREE_VISIBLE"): return
    var fonts: bool=true
    for path in ["idSummary/idName","idProps/idEnchantProp1","idProps/idNeedGold","idMaterials/idEnchantLevel","idMaterials/idNeedMoney","idMaterials/idItem1/idNum"]:
        var l: Label=b.get_node(path) as Label
        fonts=fonts and l!=null and l.get_theme_font("font").resource_path=="res://legacy_res/UIFont/fzzy.ttf"
    if not check(fonts and b.get_node("idMainTitle").get_theme_font("font").resource_path=="res://legacy_res/UIFont/a11g2/30haohan.fnt" and mat.get_node("idEnchantAuto/idText").get_theme_font("font").resource_path=="res://legacy_res/UIFont/25haohan.fnt","SOURCE_TTF_BMFONT"): return
    if not check(initial["level"]==0 and prop.get_node("idLock1").disabled and prop.get_node("idLock2").disabled and prop.get_node("idLock3").disabled and prop.get_node("idReset").disabled and mat.get_node("idFullExpProgress").visible,"CURRENT_LV0_LOCKS_AND_PROGRESS"): return
    if not extra(prop.get_node("idEnchantProp1").text.begins_with("装备伤害+") and prop.get_node("idEnchantProp2").text.begins_with("装备暴击伤害+"),"SOURCE_NAMES_NOT_SHORTENED"): return
    var num: Label=mat.get_node("idItem1/idNum") as Label
    if not extra(is_equal_approx(num.position.x+num.size.x/2.0,50.0),"UNSELECTED_INHERITED_X50"): return
    if not await capture("DevelopDetail_initial"): quit(2); return
    if not check(press(mat,"idItem1/idMaterialTap") and v.get("projection")["resource_cost"]==10 and v.get("projection")["preview"]["exp"]==10 and mat.get_node("idItem1/idSub").visible and mat.get_node("idItem1/idNum").text=="1/3" and mat.get_node("idExpProgress").visible,"ADD_AND_PREVIEW_PROGRESS"): return
    if not extra(num.text=="1/3" and is_equal_approx(num.position.x+num.size.x/2.0,55.0) and mat.get_node("idItem1/idSecondNum").text=="","DEVELOP_SUBCLASS_SINGLE_LABEL_X55"): return
    var bar: TextureProgressBar=mat.get_node("idExpProgress") as TextureProgressBar
    if not extra(bar.value<50.0,"PREVIEW_NOT_INSTANT"): return
    await create_timer(0.18).timeout
    if not extra(is_equal_approx(bar.value,50.0),"SOURCE_100MS_PROGRESS_TARGET"): return
    if not check(press(mat,"idItem1/idSub") and v.get("projection")["resource_cost"]==0 and not mat.get_node("idItem1/idSub").visible and press(mat,"idEnchantAuto") and v.get("projection")["resource_cost"]==20 and v.get("projection")["preview"]["level"]==1 and v.get("projection")["props"]==initial["props"],"SUB_AUTO_CURRENT_PROPS_UNCHANGED"): return
    await create_timer(0.18).timeout
    if not extra(num.text=="2/3" and is_equal_approx(num.position.x+num.size.x/2.0,55.0) and is_zero_approx(bar.value),"PREVIEW_DECREASE_RESET_AND_CENTER"): return
    if not await capture("DevelopDetail_selected"): quit(2); return
    if not check(press(mat,"idEnchant") and v.get("last_intent")=="ENCHANT_TRANSACTION_BLOCKED" and press(prop,"idResetBlock") and v.get("last_intent")=="RESET_LEVEL_23" and v.get("fb")==frozen and snap==prior,"REAL_TRANSACTION_AND_LEVEL_FENCES"): return
    if not press(v,"idWinClose"): check(false,"CLOSE_BUTTON"); return
    await process_frame
    if not check(not is_instance_valid(v) and p.get("_develop_detail")==null and p.get_node("UIFabaoTabs").visible and p.get("_research_page")==3,"CLOSE_RESTORES_DEVELOP_LIST"): return
    # Explicit detached fixture of an already developed gear. Never write owner or save.
    var rows: Array=p.get("_rows").duplicate(true)
    rows[0]["fabao"]["m_enchant_level"]=1
    rows[0]["fabao"]["m_enchant_exp"]=0
    p.set("_rows",rows)
    p.call("bind_develop_fixture_level",23)
    p.call("bind_develop_detail_fixture",{"7011":0,"7012":0,"7013":0,"7014":1},0,30)
    cell=p.find_child("FabaoInstance_101",true,false) as Control
    if cell==null or not press(cell,"idSprite"): check(false,"DEVELOPED_CELL"); return
    v=p.get("_develop_detail") as Control
    if not is_instance_valid(v): check(false,"DEVELOPED_DETAIL"); return
    prop=v.get_node("UIFabaoEnchantBody/idProps") as Control; mat=v.get_node("UIFabaoEnchantBody/idMaterials") as Control
    var before_popup: Dictionary=v.call("report")
    if not press(mat,"idItem1/idMaterialTap"): extra(false,"EMPTY_TICKET_TAP"); return
    var modal: Control=v.get("_material_modal") as Control
    if not extra(is_instance_valid(modal) and modal.get("source_item_id")==7011 and modal.get_node("idFBDescLayer/idName").text=="低级开发券" and not modal.get_node("idFBDescLayer/idCount").visible and modal.get_node_or_null("idFBDescLayer/idHeadImage/idRecipe")==null and int(modal.get_node("idFBDescLayer/idView/idItemView").get_meta("row_count"))==3,"ZERO_STOCK_ITEMDESC_SOURCE_TYPE3"): return
    if not await capture("DevelopDetail_empty_ticket"): quit(2); return
    if not extra(press(mat,"idItem2/idMaterialTap") and v.get("_material_modal")==modal and press(modal,"idFBDescLayer/idBack"),"ONE_MODAL_EXACT_CLOSE"): return
    await process_frame
    await process_frame
    if not extra(not is_instance_valid(modal) and v.get("_material_modal")==null and v.is_visible_in_tree() and v.call("report")["projection"]==before_popup["projection"] and v.call("report")["selected"]==before_popup["selected"],"MODAL_RETURN_SAME_DEVELOP_STATE"): return
    if not check(press(prop,"idLock1") and v.get("projection")["adjust_gold_cost"]==15 and press(prop,"idLock2") and v.get("projection")["adjust_gold_cost"]==30 and prop.get_node("idLock3").disabled and press(prop,"idLock1") and not prop.get_node("idLock3").disabled and v.get("projection")["adjust_gold_cost"]==15,"TWO_LOCK_LIMIT_AND_SOURCE_PRICES"): return
    if not await capture("DevelopDetail_locks"): quit(2); return
    if not check(press(mat,"idEnchantAuto") and v.get("selected").get("7014")==1 and v.get("projection")["resource_cost"]==10000 and not mat.get_node("idItem4").visible and v.get("projection")["money_enough"]==false and press(mat,"idEnchant") and v.get("last_intent")=="MONEY_INSUFFICIENT" and snap==prior and not v.call("report")["gameplay_authorized"],"HIDDEN_FOURTH_AND_NO_WRITE"): return
    # Detached fixture only: source max-level auto resets selected before refusing.
    var fixture: Dictionary=v.get("fb").duplicate(true)
    fixture["m_enchant_level"]=6; fixture["m_enchant_exp"]=0
    v.set("fb",fixture)
    if not extra(press(mat,"idEnchantAuto") and v.get("selected").is_empty() and v.get("last_intent")=="MAX_LEVEL" and not mat.get_node("idProgressText").visible and mat.get_node("idLevelMax").visible and snap==prior,"MAX_LEVEL_AUTO_CLEARS_PREVIEW_ONLY"): return
    if not press(v,"idWinClose"): check(false,"FINAL_CLOSE_DETAIL"); return
    await process_frame
    press(p,"UIFabaoTabs/idClose"); await process_frame
    if main.get("native_page_layer")!=null or is_instance_valid(p): push_error("A11K1_CHECK_FAIL FORMAL_CLOSE"); quit(2); return
    main.queue_free(); await process_frame
    if checks!=12 or added_checks!=10: push_error("A11K2_CHECK_FAIL COUNT_DRIFT"); quit(2); return
    print("A11K1_DEVELOP_DETAIL_SMOKE_PASS checks=12 materials=3 master_blocked=14")
    print("A11K2_DEVELOP_OVERRIDE_SMOKE_PASS legacy=12 added=10 master_blocked=14")
    quit(0)
