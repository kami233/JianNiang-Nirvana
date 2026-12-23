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
        push_error("A12O11A6_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A6_CHECK_PASS "+tag);return true
func _initialize() -> void:
    create_timer(120.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("A12O11A6_CHECK_FAIL WATCHDOG");finish(3))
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
    var dest: String=OS.get_environment("JN_O11A6_CAPTURE")
    if dest.is_empty(): return true
    await create_timer(2.0).timeout
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(dest.path_join(stem+".png"))==OK
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A6_MODE")
    if not check(mode in ["OPEN","REOPEN"],"MODE"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    if not check(main.get("_a5_ui_account")==null,"DEFAULT_UNBOUND"): return
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND_V12"): return
    var first: Dictionary=owner().call("account_view")
    if not check(int(first.get("generation",0))==12 and int(first["state"]["packet_context"]["m_level"])==12,"OWNER_HEAD"): return
    if not check(tap(main,"idJianJi"),"FORMAL_ROSTER_ENTRY"): return
    await process_frame
    var p: Control=page()
    if not check(is_instance_valid(p) and p.call("report").get("scope")=="A6_ISOLATED_UI_TEST" and p.call("report").get("token")==first["token"] and p.find_child("idTotalNum",true,false).text=="5/8","ROSTER_TOKEN"): return
    if not check(not p.call("bind_owned_detail_fixture",{"exists":true},{}).get("ok",true) and not p.call("bind_source_detail_fixture",{"exists":true},{}).get("ok",true) and not p.call("bind_equipment_detail_fixture",{"exists":true},{}).get("ok",true),"LEGACY_FIXTURE_DENIED"): return
    OS.unset_environment("JN_O11A6_EXPLICIT_TEST")
    var denied: Dictionary=p.call("detail_read",905)
    OS.set_environment("JN_O11A6_EXPLICIT_TEST","1")
    if not check(denied.get("reason")=="A6_SCOPE_DENIED","EXPLICIT_DETAIL_GATE"): return
    var original_token: String=p.get("_a5_token")
    p.set("_a5_token","stale_test_only")
    denied=p.call("detail_read",905)
    p.set("_a5_token",original_token)
    if not check(denied.get("reason")=="A6_STALE_ROSTER","STALE_TOKEN_DENIED"): return
    if not check(not owner().call("submit_test","A6_DENIED",[],12,first["token"]).get("ok",true),"DIRECT_WRITE_DENIED"): return
    p.call("_instance_request",999)
    if not check(p.get("_owned_detail")==null and p.get("_last_route").get("reason")=="A6_INSTANCE_NOT_FOUND","UNKNOWN_INSTANCE_DENIED"): return
    var d901: Dictionary=p.call("detail_read",901)
    var d902: Dictionary=p.call("detail_read",902)
    if not check(d901.get("reason")=="A6_ATTRIBUTES_UNAVAILABLE" and d902.get("reason")=="A6_ATTRIBUTES_UNAVAILABLE" and d901["attributes"].get("reason")=="SUPPORT_FORM_NOT_SUPPLIED" and d902["attributes"].get("reason")=="SUPPORT_FORM_NOT_SUPPLIED","FORMATION_ATTR_FENCE"): return
    var d903: Dictionary=p.call("detail_read",903)
    if not check(d903.get("reason")=="A6_DAMAGE_PROTECTION_RENDERER_PENDING" and d903["packet"]["m_NowHp"]==450 and d903["packet"]["m_NowMaxHp"]==620 and d903["packet"]["m_protected"]==true and d903["packet"]["m_NowDamagedState"]==2 and d903["packet"]["m_exp"]==7,"DAMAGED_PROTECTED_PACKET"): return
    if not check(card_tap(p,903) and p.get("_owned_detail")==null and p.get("_last_route").get("reason")=="A6_DAMAGE_PROTECTION_RENDERER_PENDING","DAMAGE_VISUAL_FENCE"): return
    var d904: Dictionary=p.call("detail_read",904)
    var d905: Dictionary=p.call("detail_read",905)
    if not check(d904.get("render_ok",false) and d905.get("render_ok",false) and d904["packet"]["m_NowMaxHp"]==601 and d905["packet"]["m_NowMaxHp"]==603 and d904["card_id"]==d905["card_id"] and d904["instance_id"]!=d905["instance_id"],"DISTINCT_SAME_CONFIG"): return
    var copy: Dictionary=d905.duplicate(true)
    d905["packet"]["m_NowHp"]=0;d905["attributes"]["hp"]=0
    if not check(p.call("detail_read",905)==copy and owner().call("account_view")==first,"DETACHED_READ"): return
    var contract: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A11C_CARDDESC_SOURCE_IDENTITY.json"))
    var lang: Dictionary=contract["languages"]
    var witnesses: Array=[]
    for iid in [904,905]:
        if not card_tap(p,iid):
            push_error("A12O11A6_CHECK_FAIL SOURCE_CELL_TAP "+str(iid));finish(2);return
        for frame in range(8): await process_frame
        var view: Control=p.get("_owned_detail") as Control
        if not is_instance_valid(view):
            push_error("A12O11A6_CHECK_FAIL SOURCE_DETAIL_OPEN "+str(iid)+" "+JSON.stringify(p.get("_last_route")));finish(2);return
        var rec: Dictionary=view.call("instance_report")
        var identity: Dictionary=view.call("identity_report")
        var art: Control=view.get("card_root_node") as Control
        var pic: TextureRect=art.get_node_or_null("OriginalTexture") as TextureRect if is_instance_valid(art) else null
        var native: Dictionary=view.get("native_nodes")
        var tab: Button=native["idPage2"].get_node("NativeButtonInput") as Button
        var close: Button=native["idNewClose"].get_node("NativeButtonInput") as Button
        var correct: bool=rec["instance_id"]==iid and rec["packet"]["m_NowMaxHp"]==(601 if iid==904 else 603) and rec["token"]==first["token"] and view.get_meta("a11b_instance_id")==iid and view.get_meta("a6_scope")=="A6_ISOLATED_INSTANCE_DETAIL" and p.get("_last_route").get("instance_id")==iid and not p.get_node("UICardTabs").visible
        var text_ok: bool=bound(view,0,"idTujian_zi_A_01",identity["name"]) and bound(view,1,"idLV","Lv.1") and bound(view,1,"idTujian_zi_A_07",lang["UI_CARDDESC_10"]+"597") and bound(view,1,"idTujian_zi_A_08",lang["UI_CARDDESC_11"]+"301") and bound(view,1,"idTujian_zi_A_09",lang["UI_CARDDESC_12"]+"150")
        var art_ok: bool=is_instance_valid(pic) and pic.texture!=null and view.get("native_art_loaded") and pic.texture.resource_path=="res://legacy_res/"+str(identity["portrait"]).trim_prefix("Res/")
        var source_story: bool=bound(view,1,"idTujian_zi_A_22",identity["card_story"]["c_from"]) and bound(view,1,"idTujian_zi_A_23",identity["card_story"]["c_story"])
        view.call("next_by_original_swipe",1)
        var fences: bool=tab.disabled and view.get("current_page")==1 and view.get("_a8c_binding")==null and not view.has_meta("a10n_card_preview") and not main.call("detach_a5_test_ui")
        var other: int=905 if iid==904 else 904
        p.call("_instance_request",other)
        var modal_ok: bool=p.get("_owned_detail")==view and p.get("_last_route").get("instance_id")==iid
        var shot_ok: bool=true
        if mode=="OPEN": shot_ok=await screenshot("CardDetail_V12_"+str(iid))
        close.pressed.emit();await process_frame
        var returned: bool=page()==p and p.get("_owned_detail")==null and p.get_node("UICardTabs").visible and p.find_child("idTotalNum",true,false).text=="5/8"
        witnesses.append({"iid":iid,"packet":rec["packet"],"attrs":{"hp":rec["attributes"]["hp"],"att":rec["attributes"]["att"],"def":rec["attributes"]["def"]},"token":rec["token"],"correct":correct,"text_ok":text_ok,"art_ok":art_ok,"story":source_story,"fences":fences,"modal":modal_ok,"capture":shot_ok,"returned":returned})
    if not check(witnesses.size()==2 and witnesses[0]["correct"] and witnesses[1]["correct"],"TWO_FORMAL_INSTANCE_ROUTES"): return
    if not check(witnesses[0]["text_ok"] and witnesses[1]["text_ok"],"SOURCE_INSTANCE_TEXT"): return
    if not check(witnesses[0]["art_ok"] and witnesses[1]["art_ok"],"SOURCE_PORTRAIT"): return
    if not check(witnesses[0]["story"] and witnesses[1]["story"],"SOURCE_STORY"): return
    if not check(witnesses[0]["fences"] and witnesses[1]["fences"],"EQUIPMENT_AND_GAMEPLAY_FENCE"): return
    if not check(witnesses[0]["modal"] and witnesses[1]["modal"],"MODAL_INSTANCE_STABLE"): return
    if not check(witnesses[0]["returned"] and witnesses[1]["returned"],"NATIVE_CLOSE_SAME_ROSTER"): return
    if not check(witnesses[0]["capture"] and witnesses[1]["capture"],"CAPTURES"): return
    if not check(owner().call("account_view")==first,"ACCOUNT_UNCHANGED"): return
    if not check(tap(p,"idClose"),"ROSTER_CLOSE"): return
    await process_frame
    if not check(page()==null and main.call("detach_a5_test_ui") and owner()==null,"LEASE_RELEASE"): return
    if not check(tap(main,"idJianJi"),"DEFAULT_REENTRY"): return
    await process_frame
    if not check(page().call("report").get("scope")=="LOCAL_RECEIPT_ONLY","DEFAULT_OWNER_RESTORED"): return
    if not check(tap(page(),"idClose"),"DEFAULT_CLOSE"): return
    await process_frame
    print("A12O11A6_WITNESS "+JSON.stringify({"generation":12,"token":first["token"],"rows":witnesses,"blocked":[901,902,903],"real_player_bound":false}))
    main.queue_free();await process_frame;main=null
    print("A12O11A6_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
