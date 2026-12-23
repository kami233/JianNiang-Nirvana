extends SceneTree
const Receipt = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Assets = preload("res://scripts/original_brain/original_formal_receipt_asset_owner_stage60.gd")
const Equipment = preload("res://scripts/original_brain/original_formal_equipment_response_journal_stage63.gd")
var checks: int=0
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11F_CHECK_FAIL "+label)
        quit(2)
        return false
    checks+=1
    print("A11F_CHECK_PASS "+label)
    return true
func _initialize() -> void:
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
func capture(label: String) -> bool:
    var dir: String=OS.get_environment("JN_A11F_CAPTURE_DIR")
    if dir.is_empty(): return true
    var img: Image=root.get_texture().get_image()
    if img==null or img.save_png(dir.path_join(label+".png"))!=OK: return false
    print("A11F_SCREENSHOT_CAPTURED "+label)
    return true

func _run() -> void:
    var main: Node=load("res://Main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var btn: TextureButton=main.get("quick_buttons").get("idZhuangBei")
    if not check(is_instance_valid(btn),"FORMAL_QUICK_BUTTON"): return
    btn.pressed.emit()
    await process_frame
    var page: Control=main.get("native_page_layer")
    if not check(is_instance_valid(page) and page.name=="NativePage_FabaoTabs_A11F","FORMAL_FABAO_ENTRY"): return
    var real: Dictionary=page.call("report")
    print("A11F_REAL_FABAOLIST_STATUS "+JSON.stringify(real))
    if not check(real.get("ok",false) and real.get("master_blocked")==14 and not real.get("gameplay_authorized",true),"REAL_READONLY_SCOPE"): return
    # Stage76: preserve the original locked-tab check with an explicit below-gate fixture.
    page.call("bind_research_fixture",4,{})
    var tabs_ok: bool=true
    for i in range(1,5):
        var tab: TextureButton=page.find_child("idPage"+str(i),true,false) as TextureButton
        if not is_instance_valid(tab):
            tabs_ok=false
            break
        tab.pressed.emit()
        tabs_ok=tabs_ok and page.get("_last_route").get("ok",false)==(i==1)
    if not check(tabs_ok,"FOUR_SOURCE_TABS_FIRST_ONLY"): return
    var oracle: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A11F_FABAOLIST_ORACLE.json"))
    var all_ok: bool=true
    for row in oracle["cases"]:
        var filter: Variant=row["filter"]
        if typeof(filter)==TYPE_FLOAT: filter=int(filter)
        all_ok=all_ok and abs(float(page.call("source_weight",row["fb"],row["loc"],filter,row["guide"]))-float(row["weight"]))<0.0000001 and page.call("source_filter",row["fb"],filter)==row["accept"]
    if not check(all_ok and oracle["cases"].size()==1260,"SOURCE_LUA_FILTER_SORT_ORACLE"): return
    var port: RefCounted=Receipt.new()
    var s: Dictionary=blank(2026,11)
    for day in range(1,4):
        s=claim(port,s,day)
        if s.is_empty(): break
    if not check(not s.is_empty(),"SOURCE_CARD_RECEIPT"): return
    var empty_snap: Dictionary={"ok":true,"exists":true,"state":s}
    page.call("bind_snapshot",empty_snap)
    await process_frame
    if not check(page.call("report").get("rows")==0 and page.find_child("idNothing",true,false).visible,"EMPTY_SOURCE_LIST"): return
    if not OS.get_environment("JN_A11F_CAPTURE_DIR").is_empty():
        await RenderingServer.frame_post_draw
        if not capture("FabaoList_empty"): quit(2); return
    var state_projection: Dictionary=port.call("card_state_projection",s)
    var gear: RefCounted=Equipment.new()
    var gain: Dictionary=gear.call("prepare",s,state_projection,"guide0","GUIDE_GAIN",{"guide_id":0,"code":9002013,"m_type":1,"m_item_id":221111001,"m_item_inst_id":101,"m_level":1})
    if not check(gain.get("ok",false),"GUIDE_RESPONSE_FIXTURE"): return
    var bag_snap: Dictionary={"ok":true,"exists":true,"state":gain["state"]}
    var frozen: Dictionary=bag_snap.duplicate(true)
    page.call("bind_snapshot",bag_snap)
    await process_frame
    var cell: Control=page.find_child("FabaoInstance_101",true,false) as Control
    if not check(page.call("report").get("rows")==1 and page.call("report").get("all_owned")==1 and is_instance_valid(cell),"BAG_INSTANCE_ONCE"): return
    if not check(cell.custom_minimum_size==Vector2(640,128) and cell.find_child("idName",true,false).text=="厄利孔机炮" and cell.find_child("idLevel",true,false).text=="1" and cell.find_child("idPower",true,false).text=="84" and cell.find_child("idHost",true,false).text=="","SOURCE_CELL_FIELDS"): return
    if not check(cell.find_child("idHeadImage",true,false).texture.resource_path=="res://legacy_res/Fabaos/MiniFabaos/251111001.png" and cell.find_child("idSkillRange",true,false).text=="单体" and cell.find_child("idSkillMsg",true,false).text=="伤害" and page.call("report").get("missing_resources")==[],"SOURCE_TEXTURE_RANGE_SKILL"): return
    if not check(cell.find_child("idLianGong",true,false).disabled and cell.find_child("idFuMo",true,false).disabled,"GAMEPLAY_DISABLED"): return
    cell.find_child("idSprite",true,false).pressed.emit()
    if not check(page.get("_last_route").get("instance_id")==101 and not page.get("_last_route").get("ok",true),"DETAIL_TAP_FENCE"): return
    var assets: RefCounted=page.get("_assets")
    var detached: Dictionary=assets.call("equipment_rows")
    detached["rows"][0]["fabao"]["m_level"]=99
    if not check(assets.call("equipment_rows")["rows"][0]["fabao"]["m_level"]==1 and bag_snap==frozen,"DETACHED_QUERY"): return
    if not OS.get_environment("JN_A11F_CAPTURE_DIR").is_empty():
        await RenderingServer.frame_post_draw
        if not capture("FabaoList_bag_guide"): quit(2); return
    var filter_ok: bool=true
    for i in range(7):
        var filter_btn: TextureButton=page.find_child("FabaoClass_"+str(i),true,false) as TextureButton
        if not is_instance_valid(filter_btn):
            filter_ok=false
            break
        filter_btn.pressed.emit()
        filter_ok=filter_ok and page.call("report").get("rows")== (1 if i<=1 else 0) and page.call("report").get("filter")==i
    if not check(filter_ok,"SEVEN_ACTUAL_FILTERS"): return
    if not check(page.find_child("idNothing",true,false).visible and page.find_child("FabaoInstance_101",true,false)==null,"FILTER_EMPTY_NO_STALE_CELL"): return
    page.call("select_filter",0)
    var helper: RefCounted=Assets.new()
    var a: int=helper.call("local_card_id",2026,11,3)
    var equip: Dictionary=gear.call("prepare",gain["state"],state_projection,"equip0","EQUIP",{"card":a,"slot":0,"fabao":101,"from_card":false,"from_id":0})
    if not check(equip.get("ok",false),"EQUIPPED_RESPONSE_FIXTURE"): return
    var equip_snap: Dictionary={"ok":true,"exists":true,"state":equip["state"]}
    page.call("bind_snapshot",equip_snap)
    await process_frame
    cell=page.find_child("FabaoInstance_101",true,false) as Control
    if not check(is_instance_valid(cell) and page.call("report").get("all_owned")==1 and page.call("report").get("rows")==1 and cell.find_child("idHost",true,false).text=="宁海号","EQUIPPED_INSTANCE_ONCE_HOST"): return
    if not OS.get_environment("JN_A11F_CAPTURE_DIR").is_empty():
        await RenderingServer.frame_post_draw
        if not capture("FabaoList_equipped_guide"): quit(2); return
    var leveled: Dictionary=gear.call("prepare",equip["state"],state_projection,"level0","LEVEL",{"fabao":101,"level":4})
    if not check(leveled.get("ok",false),"LEVEL_RESPONSE_FIXTURE"): return
    page.call("bind_snapshot",{"ok":true,"exists":true,"state":leveled["state"]})
    cell=page.find_child("FabaoInstance_101",true,false) as Control
    if not check(is_instance_valid(cell) and cell.find_child("idLevel",true,false).text=="4" and cell.find_child("idPower",true,false).text=="96","LEVEL_FULL_FILL_REBOUND"): return
    var unequip: Dictionary=gear.call("prepare",leveled["state"],state_projection,"unequip0","UNEQUIP",{"card":a,"slot":0,"all":false})
    if not check(unequip.get("ok",false),"UNEQUIP_RESPONSE_FIXTURE"): return
    page.call("bind_snapshot",{"ok":true,"exists":true,"state":unequip["state"]})
    cell=page.find_child("FabaoInstance_101",true,false) as Control
    if not check(is_instance_valid(cell) and page.call("report").get("rows")==1 and cell.find_child("idHost",true,false).text=="" and cell.find_child("idPower",true,false).text=="96","RETURN_BAG_NO_DUPLICATE"): return
    page.call("bind_snapshot",{"ok":false})
    if not check(not page.call("report").get("ok",true) and page.call("report").get("rows")==0 and page.find_child("FabaoInstance_101",true,false)==null,"INVALID_SNAPSHOT_CLEARS_ROWS"): return
    page.call("refresh_real")
    if not check(page.call("report")==real and bag_snap==frozen,"REAL_REFRESH_NO_FIXTURE_WRITE"): return
    var back: TextureButton=page.find_child("idClose",true,false) as TextureButton
    if not check(is_instance_valid(back) and back.is_visible_in_tree() and back.pressed.get_connections().size()==1 and page.find_child("idWinClose",true,false)==null,"ONE_SOURCE_RETURN"): return
    back.pressed.emit()
    await process_frame
    if not check(main.get("native_page_layer")==null and not is_instance_valid(page),"FORMAL_CLOSE"): return
    main.queue_free()
    await process_frame
    print("A11F_FABAOLIST_SMOKE_PASS checks=%d oracle=1260 master_blocked=14"%checks)
    quit(0)
