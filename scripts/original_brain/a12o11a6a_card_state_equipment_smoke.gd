extends SceneTree
var main: Node
var checks: int=0
var finished: bool=false
func finish(code: int) -> void:
    if finished: return
    finished=true
    if is_instance_valid(main):
        main.call("_close_native_page")
        if main.get("_a5_ui_account")!=null: main.call("detach_a5_test_ui")
        main.queue_free()
    quit(code)
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A12O11A6A_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A6A_CHECK_PASS "+tag);return true
func _initialize() -> void:
    create_timer(120.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("A12O11A6A_CHECK_FAIL WATCHDOG");finish(3))
    call_deferred("_run")
func page() -> Control: return main.get("native_page_layer") as Control
func owner() -> RefCounted: return main.get("_a5_ui_account") as RefCounted
func tap(n: Node,id: String) -> bool:
    if not is_instance_valid(n): return false
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    if not is_instance_valid(b) or b.disabled: return false
    b.pressed.emit();return true
func card_tap(p: Control,iid: int) -> bool:
    return tap(p.find_child("CardInstance_"+str(iid),true,false),"idSprite")
func bound(view: Control,fx_idx: int,key: String,expected: String) -> bool:
    var fx: Array=view.get("_fx_nodes")
    if fx.size()!=2: return false
    var node: Node=fx[fx_idx].call("_original_node",key)
    var lbl: Label=node.find_child("A7J_LuaBound_"+key,false,false) as Label if is_instance_valid(node) else null
    return is_instance_valid(lbl) and lbl.text==expected and view.get("info_source_bindings").get(key,{}).get("bound",false)
func screenshot(stem: String) -> bool:
    var dest: String=OS.get_environment("JN_O11A6A_CAPTURE")
    if dest.is_empty(): return true
    await create_timer(2.0).timeout
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(dest.path_join(stem+".png"))==OK
const StateView=preload("res://scripts/original_brain/original_a6a_card_state_equipment_view_stage91a6a.gd")
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A6A_MODE")
    if not check(mode in ["OPEN","REOPEN"],"MODE"): return
    var admitted: bool=OS.get_environment("JN_O11A6A_ADMITTED_ART")=="1"
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    if not check(main.get("_a5_ui_account")==null,"DEFAULT_UNBOUND"): return
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND_V12"): return
    var first: Dictionary=owner().call("account_view")
    if not check(int(first.get("generation",0))==12,"OWNER_HEAD"): return
    if not check(tap(main,"idJianJi"),"FORMAL_ROSTER_ENTRY"): return
    await process_frame
    var p: Control=page()
    if not check(is_instance_valid(p) and p.call("report").get("scope")=="A6A_ISOLATED_UI_TEST" and p.call("report").get("token")==first["token"] and p.find_child("idTotalNum",true,false).text=="5/8","ROSTER_TOKEN"): return
    OS.unset_environment("JN_O11A6A_EXPLICIT_TEST")
    var denied: Dictionary=p.call("detail_read",905)
    OS.set_environment("JN_O11A6A_EXPLICIT_TEST","1")
    if not check(denied.get("reason")=="A6A_SCOPE_DENIED","EXPLICIT_GATE"): return
    if not check(not p.call("bind_equipment_detail_fixture",{"exists":true},{}).get("ok",true),"LEGACY_FIXTURE_DENIED"): return
    var old_token: String=p.get("_a5_token");p.set("_a5_token","stale_test_only")
    denied=p.call("detail_read",905);p.set("_a5_token",old_token)
    if not check(denied.get("reason")=="A6_STALE_ROSTER","STALE_TOKEN_DENIED"): return
    if not check(not owner().call("submit_test","A6A_DENIED",[],12,first["token"]).get("ok",true),"DIRECT_WRITE_DENIED"): return
    p.call("_instance_request",999)
    if not check(p.get("_owned_detail")==null and p.get("_last_route").get("reason")=="A6_INSTANCE_NOT_FOUND","UNKNOWN_INSTANCE_DENIED"): return
    if not check(p.call("detail_read",901).get("reason")=="A6_ATTRIBUTES_UNAVAILABLE" and p.call("detail_read",902).get("reason")=="A6_ATTRIBUTES_UNAVAILABLE","FORMATION_ATTR_FENCE"): return
    if not check(StateView.portrait_path("156502004",0).ends_with("_0.png") and StateView.portrait_path("156502004",1).ends_with("_0.png") and StateView.portrait_path("156502004",2).ends_with("_1.png") and StateView.portrait_path("156502004",3).ends_with("_2.png"),"SOURCE_DAMAGE_MAP"): return
    var d903: Dictionary=p.call("detail_read",903)
    if not check(d903["packet"]["m_protected"]==true and int(d903["packet"]["m_NowDamagedState"])==2 and int(d903["packet"]["m_NowHp"])==450 and int(d903["packet"]["m_NowMaxHp"])==620,"DAMAGED_PACKET"): return
    var damage_ok: bool=d903.get("render_ok",false)==admitted
    if not admitted:
        damage_ok=damage_ok and d903.get("reason")=="A6A_EXACT_DAMAGE_ART_PENDING" and card_tap(p,903) and p.get("_owned_detail")==null
    if not check(damage_ok,"EXACT_DAMAGE_ART_GATE"): return
    var ids: Array=[904,905]
    if admitted: ids.push_front(903)
    var contract: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A11C_CARDDESC_SOURCE_IDENTITY.json"))
    var langs: Dictionary=contract["languages"]
    var witnesses: Array=[]
    for iid_raw in ids:
        var iid: int=int(iid_raw)
        var d: Dictionary=p.call("detail_read",iid)
        if not card_tap(p,iid): push_error("A12O11A6A_CHECK_FAIL TAP "+str(iid));finish(2);return
        for frame in range(8): await process_frame
        var view: Control=p.get("_owned_detail") as Control
        if not is_instance_valid(view): push_error("A12O11A6A_CHECK_FAIL OPEN "+str(iid)+" "+JSON.stringify(p.get("_last_route")));finish(2);return
        var state: Dictionary=view.call("state_report")
        var rec: Dictionary=view.call("instance_report")
        var right: bool=state.get("ok",false) and state["iid"]==iid and state["token"]==first["token"] and rec["instance_id"]==iid and rec["packet"]==d["packet"] and view.get_meta("a6a_scope")=="A6A_ISOLATED_STATE_EQUIPMENT" and not p.get_node("UICardTabs").visible
        right=right and bound(view,1,"idLV","Lv.1") and bound(view,1,"idTujian_zi_A_07",langs["UI_CARDDESC_10"]+str(int(d["attributes"]["hp"]))) and bound(view,1,"idTujian_zi_A_08",langs["UI_CARDDESC_11"]+str(int(d["attributes"]["att"]))) and bound(view,1,"idTujian_zi_A_09",langs["UI_CARDDESC_12"]+str(int(d["attributes"]["def"])))
        var portrait_ok: bool=state["portrait"]=="res://legacy_res/Cards/Alats/156502004_"+("1" if iid==903 else "0")+".png" and view.get("native_art_loaded")
        var protect_ok: bool=state["protected"]==(iid==903) and state["protect_visible"]==(iid!=903) and state["unprotect_visible"]==(iid==903) and state["holder_visible"] and state["labels"]==["保 护","解除保护"] and state["read_only"]
        var native: Dictionary=view.get("native_nodes")
        var button: Button=native["idUnProtect" if iid==903 else "idProtect"].get_node("A6A_ReadOnlyInput") as Button
        button.pressed.emit()
        var read_only: bool=owner().call("account_view")==first and view.call("state_report")==state
        var shot_ok: bool=true
        if mode=="OPEN" and iid in [903,905]: shot_ok=await screenshot("CardState_V12_"+str(iid))
        var tab: Button=native["idPage2"].get_node("NativeButtonInput") as Button
        var tab_ok: bool=not tab.disabled
        if tab_ok: tab.pressed.emit()
        for frame in range(8): await process_frame
        var gear: Dictionary=view.call("equipment_report")
        var eq_state: Dictionary=view.call("state_report")
        var slot_ok: bool=gear.get("ok",false) and gear.get("slots",[]).size()==6 and gear.get("gameplay_authorized",true)==false and view.get("source_inherit_slots").size()==6
        if slot_ok:
            for j in range(6):
                var slot: Dictionary=gear["slots"][j]
                var source: Dictionary=d["slots"][j]
                var native_slot: Control=view.get("native_nodes").get("idSlot"+str(j+1),null)
                var prefab: Control=native_slot.get_node_or_null("SourceUIFabaoBase_idSlot"+str(j+1)) as Control if is_instance_valid(native_slot) else null
                if not is_instance_valid(prefab): slot_ok=false;break
                var nodes: Dictionary=prefab.get("source_ids")
                var lock_node: Control=nodes["idLock"]
                var level_label: Label=nodes["idOpenLevel"].get_node("A11D_Bound_idOpenLevel") as Label
                var icon: TextureRect=nodes["idSlotType"].get_node("SourceTexture") as TextureRect
                var expected_text: String="" if source["open"] else str(int(source["source_rule"]["level_req"]))+langs["UI_CARDDESC_1"]
                slot_ok=slot_ok and lock_node.visible==slot["locked"] and level_label.text==expected_text and icon.texture!=null and icon.texture.resource_path=="res://legacy_res/UIIcon/EquipType/elem-"+str(source["source_rule"]["type"])+".png" and nodes["idSlotType"].get_meta("a11d_gray") and not nodes["idHeadImage"].visible and not nodes["idLevel"].visible and not nodes["idAdd"].visible
                slot_ok=slot_ok and slot["slot"]==j and slot["locked"]==(not source["open"]) and not slot["equipped"] and slot["instance_id"]==0 and slot["type"]==source["source_rule"]["type"] and slot["level_text"]=="" and slot["active_loop"]=="OFF"
        var rule_all: Dictionary=d["desc"]["slotList"]
        slot_ok=slot_ok and bound(view,1,"idZhuangbei_zi_A_01","0%") and bound(view,1,"idZhuangbei_zi_A_02",contract["buff_text"][rule_all["type"]]+str(int(floor(float(rule_all["val"])*100.0)))+"% (0/6)")
        var eq_ok: bool=tab_ok and eq_state.get("ok",false) and eq_state["page"]==3 and eq_state["portrait"]==state["portrait"] and not eq_state["holder_visible"] and not eq_state["protect_visible"] and not eq_state["unprotect_visible"] and eq_state["read_only"]
        var shot2: bool=true
        if mode=="OPEN" and iid==905: shot2=await screenshot("CardEquipment_V12_905")
        native=view.get("native_nodes")
        var back: Button=native["idPage1"].get_node("NativeButtonInput") as Button
        var back_ok: bool=not back.disabled
        if back_ok: back.pressed.emit()
        for frame in range(8): await process_frame
        var returned_state: Dictionary=view.call("state_report")
        back_ok=back_ok and returned_state==state
        view.call("next_by_original_swipe",1);await process_frame
        var swipe: bool=view.get("current_page")==3
        view.call("next_by_original_swipe",-1);await process_frame
        swipe=swipe and view.call("state_report")==state
        p.call("_instance_request",904 if iid!=904 else 905)
        var modal: bool=p.get("_owned_detail")==view and p.get("_last_route").get("instance_id")==iid and not main.call("detach_a5_test_ui")
        native=view.get("native_nodes")
        var close: Button=native["idNewClose"].get_node("NativeButtonInput") as Button
        close.pressed.emit();await process_frame
        var returned: bool=page()==p and p.get("_owned_detail")==null and p.get_node("UICardTabs").visible
        var w: Dictionary={"iid":iid,"state":state,"equipment":gear,"right":right,"portrait_ok":portrait_ok,"protect_ok":protect_ok,"read_only":read_only,"eq_ok":eq_ok,"slot_ok":slot_ok,"back_ok":back_ok,"swipe":swipe,"modal":modal,"returned":returned,"captures":shot_ok and shot2}
        print("A12O11A6A_ROW "+JSON.stringify(w));witnesses.append(w)
    var flags: Dictionary={"right":true,"portrait_ok":true,"protect_ok":true,"read_only":true,"eq_ok":true,"slot_ok":true,"back_ok":true,"swipe":true,"modal":true,"returned":true,"captures":true}
    for w in witnesses:
        for k in flags.keys(): flags[k]=flags[k] and w[k]
    if not check(witnesses.size()==ids.size() and flags["right"],"INSTANCE_ROUTES"): return
    if not check(flags["portrait_ok"],"SOURCE_PORTRAITS"): return
    if not check(flags["protect_ok"],"PROTECTION_STATE"): return
    if not check(flags["read_only"],"PROTECTION_NO_WRITE"): return
    if not check(flags["eq_ok"],"EQUIPMENT_TAB_AND_PROTECT_HIDDEN"): return
    if not check(flags["slot_ok"],"SIX_SOURCE_SLOTS"): return
    if not check(flags["back_ok"],"DETAIL_TAB_STATE_RESTORED"): return
    if not check(flags["swipe"],"TWO_PAGE_SWIPE"): return
    if not check(flags["modal"],"MODAL_INSTANCE_STABLE"): return
    if not check(flags["returned"],"NATIVE_CLOSE_SAME_ROSTER"): return
    if not check(flags["captures"],"CAPTURES"): return
    if not check(owner().call("account_view")==first,"ACCOUNT_UNCHANGED"): return
    if not check(tap(p,"idClose"),"ROSTER_CLOSE"): return
    await process_frame
    if not check(page()==null and main.call("detach_a5_test_ui") and owner()==null,"LEASE_RELEASE"): return
    if not check(tap(main,"idJianJi"),"DEFAULT_REENTRY"): return
    await process_frame
    if not check(page().call("report").get("scope")=="LOCAL_RECEIPT_ONLY","DEFAULT_OWNER_RESTORED"): return
    if not check(tap(page(),"idClose"),"DEFAULT_CLOSE"): return
    await process_frame
    print("A12O11A6A_WITNESS "+JSON.stringify({"generation":12,"token":first["token"],"rows":witnesses,"admitted":admitted,"blocked":[901,902] if admitted else [901,902,903],"real_player_bound":false}))
    main.queue_free();await process_frame;main=null
    print("A12O11A6A_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
