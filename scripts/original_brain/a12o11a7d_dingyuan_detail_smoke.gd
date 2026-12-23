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
        push_error("A12O11A7D_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A7D_CHECK_PASS "+tag);return true
# Compare value trees, not engine container equality. No ignored fields or float tolerance.
# A mismatch returns its first exact field path; unsupported reference values fail closed.
func first_diff(a: Variant,b: Variant,path: String="$",depth: int=0) -> String:
    if depth>96: return path+":DEPTH_LIMIT"
    var ta: int=typeof(a)
    var tb: int=typeof(b)
    if ta!=tb:
        if ta in [TYPE_INT,TYPE_FLOAT] and tb in [TYPE_INT,TYPE_FLOAT]:
            var integer: int=int(a) if ta==TYPE_INT else int(b)
            var number: float=float(a) if ta==TYPE_FLOAT else float(b)
            if is_finite(number) and number==floor(number) and number>=-9007199254740991.0 and number<=9007199254740991.0 and int(number)==integer: return ""
        return path+":TYPE expected="+type_string(ta)+" actual="+type_string(tb)
    if ta==TYPE_DICTIONARY:
        if a.size()!=b.size(): return path+":KEY_COUNT expected="+str(a.size())+" actual="+str(b.size())
        for key in a:
            if not b.has(key): return path+"["+str(key)+"]:MISSING_KEY"
            var d: String=first_diff(a[key],b[key],path+"["+str(key)+"]",depth+1)
            if not d.is_empty(): return d
        return ""
    if ta==TYPE_ARRAY:
        if a.size()!=b.size(): return path+":ARRAY_SIZE expected="+str(a.size())+" actual="+str(b.size())
        for i in range(a.size()):
            var d: String=first_diff(a[i],b[i],path+"["+str(i)+"]",depth+1)
            if not d.is_empty(): return d
        return ""
    if ta in [TYPE_OBJECT,TYPE_CALLABLE,TYPE_SIGNAL,TYPE_RID]: return path+":REFERENCE_TYPE_UNSUPPORTED "+type_string(ta)
    if ta==TYPE_FLOAT and (not is_finite(float(a)) or not is_finite(float(b))): return path+":NONFINITE"
    if a!=b: return path+":VALUE expected="+str(a)+" actual="+str(b)
    return ""
func same_tree(a: Variant,b: Variant,label: String) -> bool:
    var delta: String=first_diff(a,b,label)
    if not delta.is_empty(): print("A12O11A7D_DIFF "+delta)
    return delta.is_empty()
func comparator_self_test() -> bool:
    var a: Dictionary={"n":[{"lv":30,"protected":false,"gear":{"id":702,"v":0.0378}}],"keys":{0:"zero",8:"eight"}}
    var b: Dictionary=a.duplicate(true)
    if not first_diff(a,b).is_empty(): return false
    b["n"][0]["lv"]=999
    if not first_diff(a,b).begins_with("$[n][0][lv]:VALUE"): return false
    b=a.duplicate(true);b["n"][0]["protected"]=0
    if not first_diff(a,b).begins_with("$[n][0][protected]:TYPE"): return false
    b=a.duplicate(true);b["n"][0]["gear"]["v"]=0.0379
    if first_diff(a,b).is_empty(): return false
    b=a.duplicate(true);b["n"][0]["lv"]=30.0
    if not first_diff(a,b).is_empty(): return false
    b=a.duplicate(true);b["keys"].erase(8);b["keys"][9]="eight"
    if first_diff(a,b).is_empty(): return false
    if not first_diff({"a":1,"b":2},{"b":2,"a":1}).is_empty(): return false
    if first_diff([1,2],[2,1]).is_empty(): return false
    if first_diff(1.0,"1").is_empty() or first_diff(true,1).is_empty(): return false
    return true
func _initialize() -> void:
    create_timer(120.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("A12O11A7D_CHECK_FAIL WATCHDOG");finish(3))
    call_deferred("_run")
func page() -> Control: return main.get("native_page_layer") as Control
func owner() -> RefCounted: return main.get("_a5_ui_account") as RefCounted
func tap(n: Node,id: String) -> bool:
    if not is_instance_valid(n): return false
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    if not is_instance_valid(b) or b.disabled: return false
    b.pressed.emit();return true
func screenshot(stem: String) -> bool:
    var dest: String=OS.get_environment("JN_O11A7D_CAPTURE")
    if dest.is_empty(): return true
    await create_timer(2.0).timeout
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(dest.path_join(stem+".png"))==OK
func card_tap(p: Control,iid: int) -> bool:
    return tap(p.find_child("CardInstance_"+str(iid),true,false),"idSprite")
func bound(view: Control,fx_idx: int,key: String,expected: String) -> bool:
    var fx: Array=view.get("_fx_nodes")
    if fx.size()!=2: return false
    var node: Node=fx[fx_idx].call("_original_node",key)
    var lbl: Label=node.find_child("A7J_LuaBound_"+key,false,false) as Label if is_instance_valid(node) else null
    return is_instance_valid(lbl) and lbl.text==expected and view.get("info_source_bindings").get(key,{}).get("bound",false)
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A7D_MODE")
    if not check(mode in ["OPEN","REOPEN"],"MODE"): return
    if not check(comparator_self_test(),"COMPARATOR"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    if not check(owner()==null,"DEFAULT_UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND_V13"): return
    var first: Dictionary=owner().call("account_view").duplicate(true)
    if not check(int(first["generation"])==13,"HEAD_V13"): return
    if not check(tap(main,"idJianJi"),"FORMAL_ROSTER_ENTRY"): return
    await process_frame
    var p: Control=page()
    if not check(is_instance_valid(p) and p.call("report").get("scope")=="A7D_ISOLATED_V13_DETAIL" and p.call("report").get("token")==first["token"],"ROSTER_TOKEN"): return
    OS.unset_environment("JN_O11A7D_EXPLICIT_TEST")
    var denied: Dictionary=p.call("detail_read",902)
    OS.set_environment("JN_O11A7D_EXPLICIT_TEST","1")
    if not check(denied.get("reason")=="A7D_SCOPE_DENIED","EXPLICIT_GATE"): return
    var token: String=p.get("_a5_token");p.set("_a5_token","invalid_token")
    denied=p.call("detail_read",902);p.set("_a5_token",token)
    if not check(denied.get("reason")=="A6_STALE_ROSTER","STALE_TOKEN_DENIED"): return
    if not check(not p.call("bind_equipment_detail_fixture",{},{}).get("ok",true),"LEGACY_FIXTURE_DENIED"): return
    var d: Dictionary=p.call("detail_read",902)
    if not check(d.get("render_ok",false) and int(d["instance_id"])==902 and d["token"]==token,"DINGYUAN_READ"): return
    if not check(int(d["packet"]["m_NowHp"])==2800 and int(d["packet"]["m_NowMaxHp"])==4000 and int(d["packet"]["m_NowDamagedState"])==2 and int(d["level"])==1,"PACKET_EXACT"): return
    if not check(int(d["attributes"]["hp"])==4289 and int(d["attributes"]["att"])==2197 and int(d["attributes"]["def"])==1112,"ATTRIBUTES_EXACT"): return
    var levels: Array=[1,10,25,13,13,13]
    var elements: Array=["jp","yl","jp","xb","yb","tb"]
    var slots_ok: bool=d["slots"].size()==6 and d["equipped_count"]==0
    for i in range(6):
        var row: Dictionary=d["slots"][i]
        slots_ok=slots_ok and int(row["source_rule"]["level_req"])==levels[i] and row["source_rule"]["type"]==elements[i] and row["open"]==(i==0) and not row["equipped"]
    if not check(slots_ok,"SIX_SOURCE_RULES"): return
    var old: Dictionary=d.duplicate(true);d["packet"]["m_NowHp"]=0;d["slots"][0]["source_rule"]["level_req"]=999
    if not check(d["packet"]["m_NowHp"]==0 and d["slots"][0]["source_rule"]["level_req"]==999 and same_tree(old,p.call("detail_read",902),"detail_after") and same_tree(first,owner().call("account_view"),"account_after"),"DETACHED_READ"): return
    d=old
    var all_ok: bool=true
    for iid in [901,902,903,904,905]: all_ok=all_ok and p.call("detail_read",iid).get("render_ok",false)
    if not check(all_ok and not p.call("detail_read",999).get("ok",false),"FIVE_DETAIL_ROUTES"): return
    if not check(card_tap(p,902),"NATIVE_CARD_TAP"): return
    for frame in range(8): await process_frame
    var view: Control=p.get("_owned_detail") as Control
    if not check(is_instance_valid(view) and view.get_meta("a7d_scope","")=="A7D_V13_DINGYUAN_DETAIL" and not p.get_node("UICardTabs").visible,"NATIVE_DETAIL_OPEN"): return
    var state: Dictionary=view.call("state_report")
    if not check(state.get("ok",false) and state["iid"]==902 and state["token"]==token and state["portrait"]=="res://legacy_res/Cards/Alats/151102002_1.png" and state["damage"]==2 and view.get("native_art_loaded"),"SOURCE_DAMAGED_ART"): return
    if not check(state["read_only"] and state["protect_visible"] and not state["unprotect_visible"] and not state["protected"],"PROTECTION_READONLY"): return
    var identity: Dictionary=view.call("identity_report")
    var contract: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A7D_DINGYUAN_IDENTITY.json"))
    if not check(same_tree(identity,contract["records"]["151102002"],"identity"),"IDENTITY_EXACT"): return
    if not check(bound(view,0,"idTujian_zi_A_01","定远号") and bound(view,0,"idTujian_zi_A_02","定远级") and bound(view,0,"idTujian_zi_A_03","战列舰") and bound(view,0,"idTujian_zi_A_04","中国"),"IDENTITY_NATIVE_TEXT"): return
    var arts: Dictionary=view.get("info_asset_bindings").duplicate(true)
    if not check(arts.get("idTujian_qianming",{}).get("bound",false) and arts["idTujian_qianming"]["asset"]=="Res/Cards/huashi/esha.png" and arts.get("idTujian_pinzhi_A",{}).get("bound",false) and arts["idTujian_pinzhi_A"]["asset"]=="Res/UIPlay/Lib/orange.png","SIGNATURE_QUALITY_BOUND"): return
    var langs: Dictionary=contract["languages"]
    if not check(bound(view,1,"idLV","Lv.1") and bound(view,1,"idTujian_zi_A_07",langs["UI_CARDDESC_10"]+"4289") and bound(view,1,"idTujian_zi_A_08",langs["UI_CARDDESC_11"]+"2197") and bound(view,1,"idTujian_zi_A_09",langs["UI_CARDDESC_12"]+"1112"),"SOURCE_STATS_TEXT"): return
    if not check(bound(view,1,"idTujian_zi_A_22",identity["card_story"]["c_from"]) and bound(view,1,"idTujian_zi_A_23",identity["card_story"]["c_story"]),"SOURCE_STORY"): return
    if not check(bound(view,1,"idTujian_zi_A_06",contract["buff_text"]["fabao_hurt+"]+"11%") and bound(view,1,"idTujian_zi_A_16",langs["UI_CARDDESC_14"]+"克虏伯炮]") and bound(view,1,"idTujian_zi_A_17",langs["UI_CARDDESC_13"]+"+50%"),"SOURCE_TALENT_SPECIAL"): return
    if not check(await screenshot("CardState_V13_902"),"DETAIL_CAPTURE"): return
    var tab: Button=view.get("native_nodes")["idPage2"].get_node("NativeButtonInput") as Button
    if not check(not tab.disabled,"EQUIPMENT_TAB_ENABLED"): return
    tab.pressed.emit()
    for frame in range(8): await process_frame
    var gear: Dictionary=view.call("equipment_report")
    var eq_state: Dictionary=view.call("state_report")
    if not check(gear.get("ok",false) and gear["slots"].size()==6 and view.get("source_inherit_slots").size()==6 and not gear["gameplay_authorized"] and eq_state["page"]==3 and not eq_state["holder_visible"],"EQUIPMENT_NATIVE_RENDER"): return
    var empty_ok: bool=true
    for i in range(6):
        var slot: Dictionary=gear["slots"][i]
        empty_ok=empty_ok and not slot["equipped"] and slot["instance_id"]==0 and slot["locked"]==(i!=0) and slot["type"]==elements[i] and slot["open_text"]==(str(levels[i])+langs["UI_CARDDESC_1"] if i!=0 else "")
    if not check(empty_ok,"FIVE_LOCKED_ONE_OPEN"): return
    if not check(bound(view,1,"idZhuangbei_zi_A_01","0%") and bound(view,1,"idZhuangbei_zi_A_02",contract["buff_text"]["att+"]+str(int(floor(float(d["desc"]["slotList"]["val"])*100.0)))+"% (0/6)") and bound(view,1,"idZhuangbei_zi_A_03","克虏伯炮"),"SOURCE_RATE_COMPOSE"): return
    var actual_compose: String=view.get("info_source_bindings")["idZhuangbei_zi_A_02"]["text"]
    if not check(await screenshot("CardEquipment_V13_902"),"EQUIPMENT_CAPTURE"): return
    var back: Button=view.get("native_nodes")["idPage1"].get_node("NativeButtonInput") as Button
    if not check(not back.disabled,"DETAIL_TAB_ENABLED"): return
    back.pressed.emit();await process_frame
    if not check(same_tree(state,view.call("state_report"),"return_state"),"DETAIL_STATE_RESTORED"): return
    view.call("next_by_original_swipe",1);await process_frame
    var swipe: bool=view.get("current_page")==3
    view.call("next_by_original_swipe",-1);await process_frame
    if not check(swipe and same_tree(state,view.call("state_report"),"swipe_state"),"TWO_PAGE_SWIPE"): return
    p.call("_instance_request",901)
    if not check(p.get("_owned_detail")==view and not main.call("detach_a5_test_ui"),"MODAL_INSTANCE_STABLE"): return
    var close: Button=view.get("native_nodes")["idNewClose"].get_node("NativeButtonInput") as Button
    close.pressed.emit();await process_frame
    if not check(page()==p and p.get("_owned_detail")==null and p.get_node("UICardTabs").visible,"NATIVE_CLOSE_SAME_ROSTER"): return
    if not check(card_tap(p,901),"OTHER_DETAIL_ENTRY"): return
    await process_frame
    var other: Control=p.get("_owned_detail") as Control
    if not check(is_instance_valid(other) and other.call("state_report").get("iid")==901,"OTHER_DETAIL_OWNER"): return
    var other_close: Button=other.get("native_nodes")["idNewClose"].get_node("NativeButtonInput") as Button
    other_close.pressed.emit();await process_frame
    if not check(same_tree(first,owner().call("account_view"),"final_account"),"ACCOUNT_UNCHANGED"): return
    if not check(tap(p,"idClose"),"ROSTER_CLOSE"): return
    await process_frame
    if not check(page()==null and main.call("detach_a5_test_ui") and owner()==null,"LEASE_RELEASE"): return
    if not check(tap(main,"idJianJi"),"DEFAULT_REENTRY"): return
    await process_frame
    if not check(page().call("report").get("scope")=="LOCAL_RECEIPT_ONLY","DEFAULT_OWNER_RESTORED"): return
    if not check(tap(page(),"idClose"),"DEFAULT_CLOSE"): return
    await process_frame
    print("A12O11A7D_WITNESS "+JSON.stringify({"generation":13,"token":token,"state":state,"equipment":gear,"attributes":d["attributes"],"identity":identity,"signature":arts["idTujian_qianming"],"compose_text":actual_compose,"readonly":true}))
    main.queue_free();await process_frame;main=null
    print("A12O11A7D_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
