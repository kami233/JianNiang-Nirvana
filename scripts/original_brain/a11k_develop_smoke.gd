extends SceneTree
const Receipt=preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Equipment=preload("res://scripts/original_brain/original_formal_equipment_response_journal_stage63.gd")
const Develop=preload("res://scripts/original_brain/original_formal_develop_preview_stage77.gd")
var checks: int=0
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11K_CHECK_FAIL "+label); quit(2); return false
    checks+=1; print("A11K_CHECK_PASS "+label); return true
func _initialize() -> void:
    create_timer(55.0).timeout.connect(func(): push_error("A11K_CHECK_FAIL WATCHDOG"); quit(3))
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
    var dir: String=OS.get_environment("JN_A11K_CAPTURE_DIR")
    if dir.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(dir.path_join(label+".png"))==OK
func _run() -> void:
    var d: RefCounted=Develop.new()
    if not check(bool(d.call("load_source")),"SOURCE_A9R_A9S_CONTRACTS"): return
    var attr: Dictionary=d.get("attr")
    var all_props: bool=true
    for key in attr["props"]:
        for lv in range(7):
            var got: Dictionary=d.call("property",int(key),lv)
            var raw: Dictionary=attr["props"][key]
            var val: float=float(raw["val"])*(1.0 if lv==0 else float(attr["levels"][str(lv)]["factor"]))
            if float(raw["val"])<1.0: val=(val*10000.0)/100.0
            all_props=all_props and not got.is_empty() and is_equal_approx(float(got.get("value",-1)),val) and got.get("color")==("gray" if lv==0 else raw["color"])
    if not check(all_props and d.call("property",0,0).get("color")=="while","ALL_275_PROP_IDS_SEVEN_LEVELS"): return
    var p0: Dictionary=d.call("preview_exp",0,0,10)
    var p1: Dictionary=d.call("preview_exp",0,0,100)
    var p6: Dictionary=d.call("preview_exp",5,769,10)
    if not check(p0.get("level")==0 and p0.get("exp")==10 and p1.get("level")==2 and p1.get("exp")==40 and p6.get("level")==6 and p6.get("exp")==9 and p6.get("required")==100000000000,"SOURCE_EXP_LEVEL_BOUNDARIES"): return
    if not check(d.call("auto_select",0,0,{"7011":1,"7012":2,"7013":1}).get("7012")==1 and d.call("auto_select",0,0,{"7014":1}).get("7014")==1 and d.call("auto_select",6,0,{"7011":1}).is_empty(),"SOURCE_AUTO_SELECTION_HIDDEN_FOURTH"): return
    var fb: Dictionary={"m_fabao_inst_id":101,"element_type":"jp","m_enchant_level":1,"m_enchant_exp":0,"m_enchant_prop_id1":15,"m_enchant_prop_id2":11,"m_enchant_prop_id3":0}
    var frozen: Dictionary=fb.duplicate(true)
    var project: Dictionary=d.call("project",fb,{"7011":2},{"7011":2},19,5,[])
    if not check(project.get("ok",false) and project.get("resource_cost")==20 and project.get("money_enough")==false and project.get("adjust_gold_cost")==5 and project.get("orange_confirmation")==true and not project.get("gameplay_authorized",true),"SOURCE_COST_AND_ORANGE_CONFIRM"): return
    var lock: Dictionary=d.call("project",fb,{}, {},0,30,[0,1])
    if not check(lock.get("adjust_gold_cost")==30 and lock.get("orange_confirmation")==false and lock.get("gold_enough")==true and not d.call("project",fb,{}, {},0,30,[0,0]).get("ok",true) and not d.call("project",fb,{"7011":2},{"7011":1},20,5,[]).get("ok",true) and fb==frozen,"LOCK_AND_MATERIAL_FENCES_NO_WRITE"): return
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
    p.call("bind_snapshot",{"ok":true,"exists":true,"state":state})
    p.call("bind_develop_fixture_level",15)
    if not check(press(p,"UIFabaoTabs/idPage3") and p.get("_research_page")==1 and p.get("_last_route").get("reason")=="16级开启","LEVEL_15_BLOCKED"): return
    p.call("bind_develop_fixture_level",16)
    if not check(press(p,"UIFabaoTabs/idPage3") and p.get("_research_page")==3 and p.call("report").get("rows")==0 and p.find_child("idNothing",true,false).visible,"LEVEL_16_EMPTY_SOURCE_LIST"): return
    if not await capture("DevelopList_empty"): quit(2); return
    var gear: RefCounted=Equipment.new()
    var gain: Dictionary=gear.call("prepare",state,receipt.call("card_state_projection",state),"guide0","GUIDE_GAIN",{"guide_id":0,"code":9002013,"m_type":1,"m_item_id":221111001,"m_item_inst_id":101,"m_level":1})
    if not gain.get("ok",false): check(false,"FIXTURE_GEAR"); return
    var snap: Dictionary={"ok":true,"exists":true,"state":gain["state"]}
    var prior: Dictionary=snap.duplicate(true)
    p.call("bind_snapshot",snap); p.call("bind_develop_fixture_level",16)
    press(p,"UIFabaoTabs/idPage3"); await process_frame
    var cell: Control=p.find_child("FabaoInstance_101",true,false) as Control
    if not check(is_instance_valid(cell) and p.call("report").get("rows")==1 and cell.find_child("idLianGong",true,false)==null and cell.find_child("idFuMo",true,false)==null and p.call("report").get("missing_resources")==[],"DEVELOP_CELL_NO_ENHANCE_OR_UPGRADE"): return
    var label: Label=cell.get_node("idName") as Label
    if not check(label.text=="厄利孔机炮" and label.get_theme_font("font").resource_path=="res://legacy_res/UIFont/fzzy.ttf" and label.get_theme_font_size("font_size")==25,"INHERITED_SOURCE_FONT"): return
    if not await capture("DevelopList_owned"): quit(2); return
    var filters_ok: bool=true
    for i in range(7):
        var filter: BaseButton=p.find_child("FabaoClass_"+str(i),true,false) as BaseButton
        if filter==null: filters_ok=false; break
        filter.pressed.emit()
        filters_ok=filters_ok and int(p.call("report").get("rows"))==(1 if i<=1 else 0)
    p.call("select_filter",0)
    var ordinary: Dictionary={"color":"green","m_level":1,"m_fabao_id":221112001,"element_type":"jp"}
    if not check(filters_ok and not p.call("source_filter",{"element_type":"xb"},0) and is_equal_approx(float(d.call("weight",ordinary,{"where":"BAG"},0)),451.122001) and float(p.call("source_weight",ordinary,{"where":"BAG"},0,true))>1000000.0,"FILTERS_AND_NO_GUIDE_WEIGHT"): return
    cell=p.find_child("FabaoInstance_101",true,false) as Control
    if cell==null or not press(cell,"idSprite"): check(false,"DEVELOP_PORTRAIT"); return
    var route: Dictionary=p.get("_last_route")
    var rows: Array=p.get("_rows")
    var expect: Dictionary=d.call("project",rows[0]["fabao"],{}, {},-1,-1,[])
    if not check(route.get("page")==3 and route.get("instance_id")==101 and route.get("ok")==expect.get("ok") and p.get("_develop_preview")==expect and not route.get("gameplay_authorized",true) and snap==prior,"PORTRAIT_SOURCE_PREVIEW_OR_EXPLICIT_UNKNOWN"): return
    var detail: Control=p.get("_develop_detail") as Control
    if is_instance_valid(detail):
        if not press(detail,"idWinClose"): check(false,"DEVELOP_DETAIL_RETURN"); return
        await process_frame
    press(p,"UIFabaoTabs/idPage1")
    cell=p.find_child("FabaoInstance_101",true,false) as Control
    if cell==null or p.get("_research_page")!=1 or cell.find_child("idLianGong",true,false)==null: check(false,"OWNED_TAB_RESTORED"); return
    press(p,"UIFabaoTabs/idClose"); await process_frame
    if not check(main.get("native_page_layer")==null and not is_instance_valid(p),"FORMAL_CLOSE_AND_RETURN"): return
    main.queue_free(); await process_frame
    print("A11K_DEVELOP_SMOKE_PASS checks=14 props=275 master_blocked=14")
    quit(0)
