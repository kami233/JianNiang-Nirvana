extends SceneTree
const Receipt = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Assets = preload("res://scripts/original_brain/original_formal_receipt_asset_owner_stage60.gd")
const CardState = preload("res://scripts/original_brain/original_formal_card_state_journal_stage62.gd")
const Equipment = preload("res://scripts/original_brain/original_formal_equipment_response_journal_stage63.gd")
var checks: int=0
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11E_CHECK_FAIL "+label)
        quit(2)
        return false
    checks+=1
    print("A11E_CHECK_PASS "+label)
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
    return {"m_name":"A11C验收","m_level":level,"m_exp":32,"m_money":12345,"m_gold":678,"m_energy":100,"m_total_gold_charged":5000,"m_num_card_slots":144,"m_icon":0}

func tap(page: Control,iid: int) -> void:
    var cell: Node=page.find_child("CardInstance_"+str(iid),true,false)
    if is_instance_valid(cell): cell.find_child("idSprite",true,false).pressed.emit()

const IdentityPath = "res://legacy_ui/original_brain/A11C_CARDDESC_SOURCE_IDENTITY.json"

func bound(view: Control,fx_idx: int,key: String,expected: String) -> bool:
    var fx: Array=view.get("_fx_nodes")
    if fx.size()!=2: return false
    var node: Node=fx[fx_idx].call("_original_node",key)
    var lbl: Label=node.find_child("A7J_LuaBound_"+key,false,false) as Label if is_instance_valid(node) else null
    return is_instance_valid(lbl) and lbl.text==expected and view.get("info_source_bindings").get(key,{}).get("bound",false)

func capture(name_value: String) -> bool:
    var dir: String=OS.get_environment("JN_A11E_CAPTURE_DIR")
    if dir.is_empty(): return true
    var img: Image=root.get_texture().get_image()
    if img==null or img.save_png(dir.path_join(name_value+".png"))!=OK: return false
    print("A11E_SCREENSHOT_CAPTURED "+name_value)
    return true

func _run() -> void:
    var contract: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(IdentityPath))
    var records: Dictionary=contract["records"]
    var langs: Dictionary=contract["languages"]
    if not check(records.size()==12 and langs.size()==24 and contract["buff_text"].size()==43 and langs["UI_CARDDESC_10"]=="血量  ","SOURCE_CONTRACT"): return
    var port: RefCounted=Receipt.new()
    var s: Dictionary=blank(2026,1)
    for month in range(1,13):
        if month>1: s=port.call("preserve_on_rollover",blank(2026,month),s)
        for day in range(1,4):
            s=claim(port,s,day)
            if s.is_empty(): break
        if s.is_empty(): break
    if not check(not s.is_empty(),"TWELVE_MONTH_SOURCE_RECEIPTS"): return
    var owner: RefCounted=Assets.new()
    var a: int=owner.call("local_card_id",2026,11,3)
    var claims: Dictionary=port.call("_journal",s)["claims"]
    var patch: Dictionary=CardState.new().call("prepare",s,claims,"level-a",a,"LEVEL_EXP",{"level":5,"exp":123})
    if not check(patch.get("ok",false),"LEVEL_FIXTURE"): return
    s=patch["state"]
    var snap: Dictionary={"ok":true,"exists":true,"state":s}
    var frozen: Dictionary=snap.duplicate(true)
    if not check(owner.call("load_receipt_snapshot",snap).get("cards")==12,"OWNER_LOAD"): return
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
    if not check(page.get("_owned_detail")==null,"NORMAL_ROUTE_BLOCKED"): return
    page.call("bind_equipment_detail_fixture",snap,profile(5))
    tap(page,a)
    if not check(page.get("_owned_detail")==null and page.get("_last_route").get("reason")=="FIXTURE_SOURCE_GATE_BLOCKED","SOURCE_LEVEL_FIVE_BLOCKED"): return
    page.call("bind_equipment_detail_fixture",snap,profile(6))
    var all_open: bool=true
    var all_slots: bool=true
    var all_labels: bool=true
    var all_close: bool=true
    var visited: Dictionary={}
    for iid in owner.call("card_ids"):
        var d: Dictionary=owner.call("owned_detail",iid)
        var cid: String=str(int(d["card_id"]))
        tap(page,int(iid))
        await process_frame
        var view: Control=page.get("_owned_detail")
        if not is_instance_valid(view) or not view.has_method("equipment_report"):
            push_error("A11E_CHECK_FAIL OPEN_CARD "+cid); quit(2); return
        for frame in range(6): await process_frame
        var tab: Button=view.get("native_nodes")["idPage2"].get_node("NativeButtonInput") as Button
        if tab.disabled:
            push_error("A11E_CHECK_FAIL NATIVE_TAB_DISABLED "+cid); quit(2); return
        tab.pressed.emit()
        await process_frame
        var report: Dictionary=view.call("equipment_report")
        all_open=all_open and view.get("current_page")==3 and report.get("ok",false) and report.get("slots",[]).size()==6 and view.get("source_inherit_slots").size()==6
        if not all_open:
            print("A11D_REPORT "+JSON.stringify(report))
            push_error("A11E_CHECK_FAIL EQUIPMENT_OPEN "+cid); quit(2); return
        var slots: Array=d["slots"]
        var states: Array=report["slots"]
        for i in range(6):
            var sr: Dictionary=states[i]
            var expected: Dictionary=slots[i]
            var rule: Dictionary=expected["source_rule"]
            var slot: Control=view.get("native_nodes")["idSlot"+str(i+1)]
            var prefab: Control=slot.get_node("SourceUIFabaoBase_idSlot"+str(i+1))
            var nodes: Dictionary=prefab.get("source_ids")
            var lock_node: Control=nodes["idLock"]
            var level_label: Label=nodes["idOpenLevel"].get_node("A11D_Bound_idOpenLevel")
            var icon: TextureRect=nodes["idSlotType"].get_node("SourceTexture")
            var expected_text: String="" if expected["open"] else str(int(rule["level_req"]))+langs["UI_CARDDESC_1"]
            all_slots=all_slots and sr["locked"]==(not expected["open"]) and lock_node.visible==sr["locked"] and level_label.text==expected_text and nodes["idSlotType"].get_meta("a11d_gray") and icon.texture.resource_path=="res://legacy_res/UIIcon/EquipType/elem-"+str(rule["type"])+".png" and not nodes["idHeadImage"].visible and not nodes["idLevel"].visible and not nodes["idAdd"].visible and not nodes["idElemActive"].visible and nodes["idElemActive"].get_child_count()==0
        var rule_all: Dictionary=d["desc"]["slotList"]
        all_labels=all_labels and bound(view,1,"idZhuangbei_zi_A_01","0%") and bound(view,1,"idZhuangbei_zi_A_02",contract["buff_text"][rule_all["type"]]+str(int(floor(float(rule_all["val"])*100.0)))+"% (0/6)")
        visited[cid]=true
        if not OS.get_environment("JN_A11E_CAPTURE_DIR").is_empty() and cid in ["153301001","156502004"]:
            await create_timer(2.0).timeout
            if not capture("Equipment_empty_"+cid):
                push_error("A11E_CHECK_FAIL CAPTURE "+cid); quit(2); return
        var back_tab: Button=view.get("native_nodes")["idPage1"].get_node("NativeButtonInput") as Button
        back_tab.pressed.emit()
        await process_frame
        all_close=all_close and view.get("current_page")==1 and bound(view,0,"idTujian_zi_A_01",records[cid]["name"])
        var close_input: Button=view.get("native_nodes")["idNewClose"].get_node("NativeButtonInput") as Button
        close_input.pressed.emit()
        await process_frame
        all_close=all_close and page.get("_owned_detail")==null and page.get_node("UICardTabs").visible
    if not check(visited.size()==12 and all_open,"TWELVE_NATIVE_EQUIPMENT_ROUTES"): return
    if not check(all_slots,"SEVENTY_TWO_SOURCE_SLOT_STATES"): return
    if not check(all_labels,"EMPTY_RATE_AND_COMPOSE_TEXT"): return
    if not check(all_close,"NATIVE_TAB_RETURN_AND_CLOSE"): return
    var state_projection: Dictionary=port.call("card_state_projection",s)
    var gear: RefCounted=Equipment.new()
    var gain: Dictionary=gear.call("prepare",s,state_projection,"guide0","GUIDE_GAIN",{"guide_id":0,"code":9002013,"m_type":1,"m_item_id":221111001,"m_item_inst_id":101,"m_level":1})
    if not check(gain.get("ok",false),"GEAR_RESPONSE_FIXTURE"): return
    var equipped: Dictionary=gear.call("prepare",gain["state"],state_projection,"equip0","EQUIP",{"card":a,"slot":0,"fabao":101,"from_card":false,"from_id":0})
    if not check(equipped.get("ok",false),"GEAR_EQUIP_FIXTURE"): return
    var gear_snap: Dictionary={"ok":true,"exists":true,"state":equipped["state"]}
    var gear_frozen: Dictionary=gear_snap.duplicate(true)
    page.call("bind_equipment_detail_fixture",gear_snap,profile(6))
    tap(page,a)
    await process_frame
    var gear_view: Control=page.get("_owned_detail")
    if not check(is_instance_valid(gear_view) and gear_view.has_method("equipment_report"),"EQUIPPED_INSTANCE_ROUTE"): return
    gear_view.get("native_nodes")["idPage2"].get_node("NativeButtonInput").pressed.emit()
    await process_frame
    var gear_report: Dictionary=gear_view.call("equipment_report")
    if not check(gear_report.get("ok",false) and gear_report["slots"][0]["instance_id"]==101 and gear_report["slots"][0]["matched"],"EQUIPPED_SLOT_MATCH"): return
    var slot1: Control=gear_view.get("native_nodes")["idSlot1"]
    var prefab1: Control=slot1.get_node("SourceUIFabaoBase_idSlot1")
    var nodes1: Dictionary=prefab1.get("source_ids")
    var portrait: TextureRect=nodes1["idHeadImage"].get_node("SourceTexture")
    var level1: Label=nodes1["idLevel"].get_node("A11D_Bound_idLevel")
    var round1: Label=nodes1["idRound"].get_node("A11D_Bound_idRound")
    if not check(portrait.texture.resource_path=="res://legacy_res/Fabaos/MiniFabaos/251111001.png" and nodes1["idHeadImage"].visible and level1.text=="1" and round1.text=="平常" and not nodes1["idSlotType"].get_meta("a11d_gray"),"GUIDE_ICON_LEVEL_RATE"): return
    if not check(nodes1["idKaiFaLevelDi"].visible and not nodes1["idKaiFaLevel1"].visible and not nodes1["idGaiZaoLevel"].visible and not nodes1["idLock"].visible,"SOURCE_ENCHANT_ZERO_AND_MODIFICATION"): return
    if not check(bound(gear_view,1,"idZhuangbei_zi_A_01","20%") and bound(gear_view,1,"idZhuangbei_zi_A_02","破甲专精+5% (1/6)"),"EQUIPPED_TOTAL_RATE_COMPOSE"): return
    var active_owner: Control=nodes1["idElemActive"]
    var loop: Control=active_owner.get_node_or_null("SourceElementLoop_A11E") as Control
    if not check(is_instance_valid(loop) and active_owner.visible and active_owner.get_child_count()==1 and gear_report["slots"][0]["active_loop"]=="SOURCE_LOOP","MATCHED_SLOT_LOOP_OWNER"): return
    var frame8: Dictionary=loop.call("sample_frame",8.0)
    var frame10: Dictionary=loop.call("sample_frame",10.0)
    var frame24: Dictionary=loop.call("sample_frame",24.0)
    var frame25: Dictionary=loop.call("sample_frame",25.0)
    if not check(is_equal_approx(float(frame8["sweep_alpha"]),1.0) and is_equal_approx(float(frame8["rotation"]),-90.0) and is_equal_approx(float(frame10["bottom_alpha"]),115.0/255.0) and is_equal_approx(float(frame10["bottom_x"]),-1.25) and is_equal_approx(float(frame24["sweep_alpha"]),3.0/255.0) and float(frame25["sweep_alpha"])==0.0,"SOURCE_TRACK_BOUNDARIES"): return
    if not check(loop.call("sample_frame",68.0)==frame8 and loop.call("sample_frame",120.0)==loop.call("sample_frame",0.0),"SOURCE_60_FRAME_WRAP"): return
    var contract_report: Dictionary=loop.call("loop_report")
    if not check(contract_report.get("ok",false) and contract_report.get("atlas_size")==Vector2i(840,377) and contract_report.get("mask_threshold")==0.1 and loop.get_child_count()==2,"ATLAS_MASK_AND_TWO_LAYERS"): return
    var before_frame: float=float(loop.get("elapsed"))
    await create_timer(0.12).timeout
    if not check(float(loop.get("elapsed"))>before_frame,"ACTUAL_PROCESS_ADVANCES"): return
    if not OS.get_environment("JN_A11E_CAPTURE_DIR").is_empty():
        await create_timer(2.0).timeout
        loop.set_process(false)
        loop.call("show_frame",8.0)
        await process_frame
        await process_frame
        if not capture("Equipment_element_peak_frame08"):
            push_error("A11E_CHECK_FAIL PEAK_CAPTURE"); quit(2); return
        loop.call("show_frame",35.0)
        await process_frame
        await process_frame
        if not capture("Equipment_element_idle_frame35"):
            push_error("A11E_CHECK_FAIL IDLE_CAPTURE"); quit(2); return
        loop.set_process(true)
        if not capture("Equipment_guide_Ninghai"):
            push_error("A11E_CHECK_FAIL EQUIPPED_CAPTURE"); quit(2); return
    gear_view.call("next_by_original_swipe",-1)
    await process_frame
    if not check(gear_view.get("current_page")==1 and bound(gear_view,1,"idLV","Lv.5"),"SWIPE_BACK_DETAIL"): return
    for frame in range(3): await process_frame
    if not check(not is_instance_valid(loop),"OLD_LOOP_FREED_ON_DETAIL_SWITCH"): return
    gear_view.call("next_by_original_swipe",1)
    await process_frame
    if not check(gear_view.get("current_page")==3 and gear_view.call("equipment_report").get("ok",false),"SWIPE_REOPEN_EQUIPMENT"): return
    var fresh_slot: Control=gear_view.get("native_nodes")["idSlot1"]
    var fresh_nodes: Dictionary=fresh_slot.get_node("SourceUIFabaoBase_idSlot1").get("source_ids")
    var fresh_loop: Control=fresh_nodes["idElemActive"].get_node_or_null("SourceElementLoop_A11E") as Control
    if not check(is_instance_valid(fresh_loop) and fresh_nodes["idElemActive"].get_child_count()==1 and fresh_loop.is_processing(),"REOPEN_SINGLE_FRESH_LOOP"): return
    if not check(not gear_report["gameplay_authorized"] and gear_report["master_blocked"]==14 and gear_snap==gear_frozen and snap==frozen,"NO_GAMEPLAY_WRITE_OR_SNAPSHOT_MUTATION"): return
    page.call("refresh_real")
    if not check(not page.get("_equipment_detail_fixture") and page.get("_owned_detail")==null and page.call("report").get("master_blocked")==14,"REAL_REFRESH_CLEARS_FIXTURE"): return
    # The actual CardList close path removes the view synchronously, then queues it for deletion.
    # Exercise both deferred entry guards on this same detached node before the next frame.
    if not check(is_instance_valid(gear_view) and not gear_view.is_inside_tree() and gear_view.is_queued_for_deletion(),"DETACHED_HEADER_CALLBACK_ENTRY"): return
    gear_view.call("_a8g_close_mainline_duplicate_tabs")
    gear_view.call("_a8h_reconcile_return_source_owner")
    # Drain deferred work, including callbacks that had already awaited a frame.
    for frame in range(4): await process_frame
    if not check(not is_instance_valid(gear_view) and not is_instance_valid(fresh_loop) and page.get("_owned_detail")==null and page.get_node("UICardTabs").visible,"DETACHED_HEADER_CALLBACK_DRAIN"): return
    owner.call("close")
    page.find_child("idClose",true,false).pressed.emit()
    await process_frame
    if not check(main.get("native_page_layer")==null,"FORMAL_CLOSE"): return
    main.queue_free()
    await process_frame
    print("A11E_ELEMENT_LOOP_SMOKE_PASS checks=%d configs=12 master_blocked=14"%checks)
    quit(0)
