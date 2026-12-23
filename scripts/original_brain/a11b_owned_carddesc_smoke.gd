extends SceneTree
const Receipt = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Assets = preload("res://scripts/original_brain/original_formal_receipt_asset_owner_stage60.gd")
const CardState = preload("res://scripts/original_brain/original_formal_card_state_journal_stage62.gd")
const Equipment = preload("res://scripts/original_brain/original_formal_equipment_response_journal_stage63.gd")
var checks: int=0
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11B_CHECK_FAIL "+label)
        quit(2)
        return false
    checks+=1
    print("A11B_CHECK_PASS "+label)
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
func profile(level: int) -> Dictionary:
    return {"m_name":"A11B验收","m_level":level,"m_exp":32,"m_money":12345,"m_gold":678,"m_energy":100,"m_total_gold_charged":5000,"m_num_card_slots":144,"m_icon":0}

func tap(page: Control,iid: int) -> void:
    var cell: Node=page.find_child("CardInstance_"+str(iid),true,false)
    if is_instance_valid(cell): cell.find_child("idSprite",true,false).pressed.emit()

func field_match(view: Control,expected: Dictionary) -> bool:
    if not is_instance_valid(view): return false
    var fx: Array=view.get("_fx_nodes")
    var fields: Dictionary=view.get("info_source_bindings")
    if fx.size()!=2: return false
    for key in expected:
        var owner: Node=fx[1].call("_original_node",key)
        var lbl: Label=owner.find_child("A7J_LuaBound_"+str(key),false,false) as Label if is_instance_valid(owner) else null
        if not is_instance_valid(lbl) or lbl.text!=expected[key] or fields.get(key,{}).get("origin")!="A11B_LOCAL_INSTANCE_ATTRIBUTES": return false
    return not view.has_meta("a10n_card_preview")

func _run() -> void:
    var port: RefCounted=Receipt.new()
    var s: Dictionary=blank(2026,1)
    for month in range(1,13):
        if month>1: s=port.call("preserve_on_rollover",blank(2026,month),s)
        for day in range(1,4):
            s=claim(port,s,day)
            if s.is_empty(): break
        if s.is_empty(): break
    if not check(not s.is_empty(),"TWELVE_MONTH_SOURCE_RECEIPTS"): return
    s=port.call("preserve_on_rollover",blank(2027,11),s)
    for day in range(1,4):
        s=claim(port,s,day)
        if s.is_empty(): break
    if not check(not s.is_empty(),"SECOND_NINGHAI_RECEIPT"): return
    var owner: RefCounted=Assets.new()
    var a: int=owner.call("local_card_id",2026,11,3)
    var b: int=owner.call("local_card_id",2027,11,3)
    var other: int=owner.call("local_card_id",2026,12,3)
    var claims: Dictionary=port.call("_journal",s)["claims"]
    var patch: Dictionary=CardState.new().call("prepare",s,claims,"level-a",a,"LEVEL_EXP",{"level":5,"exp":123})
    if not check(patch.get("ok",false),"LEVEL_FIXTURE_PREPARED"): return
    s=patch["state"]
    patch=CardState.new().call("prepare",s,claims,"hp-a",a,"CURRENT_HP",{"hp":321})
    if not check(patch.get("ok",false),"HP_FIXTURE_PREPARED"): return
    s=patch["state"]
    var snap: Dictionary={"ok":true,"exists":true,"state":s}
    var frozen: Dictionary=snap.duplicate(true)
    if not check(owner.call("load_receipt_snapshot",snap).get("cards")==13,"THIRTEEN_INSTANCES_LOADED"): return
    var good: bool=true
    for iid in owner.call("card_ids"):
        var d: Dictionary=owner.call("owned_detail",iid)
        good=good and d.get("ok",false) and d.get("instance_id")==iid and d.get("config",{}).get("id")==d.get("card_id") and d.get("attributes",{}).get("ok",false) and d.get("gameplay_authorized")==false
    if not check(good,"TWELVE_CONFIGS_DETAIL_PROJECTION"): return
    var da: Dictionary=owner.call("owned_detail",a)
    var db: Dictionary=owner.call("owned_detail",b)
    if not check(da.get("level")==5 and da.get("m_exp")==123 and da.get("m_NowHp")==321 and db.get("level")==1 and not db.has("m_NowHp"),"DISTINCT_INSTANCE_STATES"): return
    var slots: Array=da.get("slots",[])
    if not check(slots.size()==6 and slots[0]["open"] and not slots[1]["open"] and not slots[2]["open"] and slots[2]["source_rule"]["level_req"]==25,"SOURCE_SLOT_RULES"): return
    da["slots"][0]["source_rule"]["level_req"]=99
    if not check(owner.call("owned_detail",a)["slots"][0]["source_rule"]["level_req"]==1 and not owner.call("owned_detail",156502004).get("ok",true),"DETACHED_AND_CONFIG_ID_FENCE"): return
    var main: Node=load("res://Main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var btn: TextureButton=main.get("quick_buttons").get("idJianJi")
    btn.pressed.emit()
    await process_frame
    var page: Control=main.get("native_page_layer")
    if not check(is_instance_valid(page) and page.name=="NativePage_CardTabs_A10X","FORMAL_ENTRY"): return
    page.call("bind_snapshot",snap)
    tap(page,a)
    if not check(not page.get("_last_route").get("ok",true) and page.get("_owned_detail")==null,"NORMAL_ROUTE_STILL_BLOCKED"): return
    page.call("bind_owned_detail_fixture",snap,profile(5))
    tap(page,a)
    if not check(page.get("_last_route").get("reason")=="FIXTURE_SOURCE_GATE_BLOCKED" and page.get("_last_route").get("message")=="7级开启","SOURCE_LEVEL_FIVE_BLOCKED"): return
    page.call("bind_owned_detail_fixture",snap,profile(6))
    tap(page,a)
    await process_frame
    var view: Control=page.get("_owned_detail")
    if not check(is_instance_valid(view) and view.get_meta("a11b_instance_id")==a and page.get("_last_route").get("reason")=="RESPONSE_FIXTURE_ONLY","SOURCE_LEVEL_SIX_FORMAL_DETAIL"): return
    if not check(field_match(view,{"idLV":"Lv.5","idTujian_zi_A_07":"兵力 705","idTujian_zi_A_08":"攻击 353","idTujian_zi_A_09":"防御 182"}),"ACTUAL_LV5_TIMELINE_FIELDS"): return
    for frame in range(6): await process_frame
    view.call("next_by_original_swipe",1)
    var native_tab: Control=view.get("native_nodes").get("idPage2")
    var native_input: Button=native_tab.get_node_or_null("NativeButtonInput") as Button
    if not check(view.get("current_page")==1 and is_instance_valid(native_input) and native_input.disabled,"OWNED_EQUIPMENT_VISUAL_FENCE"): return
    var capture: String=OS.get_environment("JN_A11B_CAPTURE")
    if not capture.is_empty():
        await create_timer(2.0).timeout
        var img: Image=root.get_texture().get_image()
        if img==null or img.save_png(capture)!=OK:
            push_error("A11B_CHECK_FAIL SCREENSHOT_WRITE"); quit(2); return
        print("A11B_SCREENSHOT_CAPTURED")
    var close_input: Button=view.get("native_nodes").get("idNewClose").get_node("NativeButtonInput") as Button
    close_input.pressed.emit()
    await process_frame
    if not check(page.get("_owned_detail")==null and page.get_node("UICardTabs").visible,"RETURN_TO_SAME_LIST"): return
    tap(page,b)
    await process_frame
    view=page.get("_owned_detail")
    if not check(is_instance_valid(view) and view.get_meta("a11b_instance_id")==b and field_match(view,{"idLV":"Lv.1","idTujian_zi_A_07":"兵力 597","idTujian_zi_A_08":"攻击 301","idTujian_zi_A_09":"防御 150"}),"ACTUAL_LV1_NO_CROSS_INSTANCE"): return
    for frame in range(6): await process_frame
    close_input=view.get("native_nodes").get("idNewClose").get_node("NativeButtonInput") as Button
    close_input.pressed.emit()
    await process_frame
    tap(page,other)
    if not check(page.get("_owned_detail")==null and page.get("_last_route").get("reason")=="OWNED_RENDERER_SCOPE_BLOCKED","OTHER_CONFIG_VISUAL_FENCE"): return
    var state_projection: Dictionary=port.call("card_state_projection",s)
    var gear: RefCounted=Equipment.new()
    var gain: Dictionary=gear.call("prepare",s,state_projection,"guide0","GUIDE_GAIN",{"guide_id":0,"code":9002013,"m_type":1,"m_item_id":221111001,"m_item_inst_id":101,"m_level":1})
    if not check(gain.get("ok",false),"GEAR_RESPONSE_FIXTURE"): return
    var equipped: Dictionary=gear.call("prepare",gain["state"],state_projection,"equip0","EQUIP",{"card":a,"slot":0,"fabao":101,"from_card":false,"from_id":0})
    if not check(equipped.get("ok",false),"GEAR_EQUIP_FIXTURE"): return
    var gear_snap: Dictionary={"ok":true,"exists":true,"state":equipped["state"]}
    owner.call("load_receipt_snapshot",gear_snap)
    var gd: Dictionary=owner.call("owned_detail",a)
    if not check(gd.get("ok",false) and gd.get("equipped_count")==1 and gd["slots"][0]["fabao"]["m_fabao_inst_id"]==101 and gd["slots"][0]["fabao"]["power"]==84 and not gd.get("renderer_qualified",true) and owner.call("owned_detail",b).get("equipped_count")==0,"EQUIPPED_DETAIL_PROJECTION"): return
    page.call("bind_owned_detail_fixture",gear_snap,profile(6))
    tap(page,a)
    if not check(page.get("_owned_detail")==null and page.get("_last_route").get("reason")=="OWNED_RENDERER_SCOPE_BLOCKED","EQUIPPED_VISUAL_FENCE"): return
    page.call("refresh_real")
    if not check(page.get("_fixture_profile").is_empty() and page.get("_owned_detail")==null and snap==frozen and page.call("report").get("master_blocked")==14,"REAL_REFRESH_CLEARS_FIXTURE_NO_WRITE"): return
    owner.call("close")
    page.find_child("idClose",true,false).pressed.emit()
    await process_frame
    if not check(main.get("native_page_layer")==null,"FORMAL_CLOSE"): return
    main.queue_free()
    await process_frame
    print("A11B_OWNED_CARDDESC_SMOKE_PASS checks=%d master_blocked=14"%checks)
    quit(0)
