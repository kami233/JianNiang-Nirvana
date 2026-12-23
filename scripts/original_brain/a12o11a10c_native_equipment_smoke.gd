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
        push_error("A12O11A10C_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A10C_CHECK_PASS "+tag);return true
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
    if not delta.is_empty(): print("A12O11A10C_DIFF "+delta)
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
    create_timer(240.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("A12O11A10C_CHECK_FAIL WATCHDOG");finish(3))
    call_deferred("_run")
func page() -> Control: return main.get("native_page_layer") as Control
func owner() -> RefCounted: return main.get("_a5_ui_account") as RefCounted
func tap(n: Node,id: String) -> bool:
    if not is_instance_valid(n): return false
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    if not is_instance_valid(b) or b.disabled: return false
    b.pressed.emit();return true
func screenshot(stem: String) -> bool:
    var dest: String=OS.get_environment("JN_O11A10C_CAPTURE")
    if dest.is_empty(): return true
    await create_timer(2.0).timeout
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(dest.path_join(stem+".png"))==OK
func art(n: Node) -> String:
    if not is_instance_valid(n): return ""
    var pic: TextureRect=n.find_child("idHeadImg",true,false) as TextureRect
    var atlas: AtlasTexture=pic.texture as AtlasTexture if pic!=null else null
    return atlas.atlas.resource_path if atlas!=null and atlas.atlas!=null else ""
func disabled(n: Node,id: String) -> bool:
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    return b!=null and b.disabled
func card(v: Dictionary,iid: int) -> Dictionary:
    for c in v["state"]["cards"]:
        if int(c["m_card_inst_id"])==iid: return c
    return {}
func labels(p: Control) -> Array:
    var a: Array=[]
    for k in ["idValueHp","idValueAtt","idValueDef"]:
        var l: Label=p.find_child(k,true,false) as Label
        a.append(l.text if l!=null else "")
    return a
func stats_match(p: Control,iid: int) -> bool:
    var a: Dictionary=owner().call("attributes",iid)
    return a.get("ok",false) and labels(p)==["血量: "+str(a["hp"]),"攻击: "+str(a["att"]),"防御: "+str(a["def"])]
func select_member(p: Control,cell: int,iid: int) -> bool:
    var c: Node=p.find_child("FormCell_"+str(cell),true,false)
    return tap(c,"idSprite") and int(p.call("report")["selected"])==iid and stats_match(p,iid)
func slot_open(p: Control,slot: int) -> bool:
    return tap(p.find_child("idItem"+str(slot+1),true,false),"idWearingTap")
func list_page(p: Control) -> Control: return p.get("_wearing_page") as Control
func choose_row(p: Control,iid: int) -> bool:
    var v: Control=list_page(p)
    if not is_instance_valid(v): return false
    var rows: Dictionary=v.get("cells")
    return rows.has(iid) and tap(rows[iid],"idItemPutUpBtn")
func proof(p: Control,gen: int,selected: int) -> bool:
    var v: Dictionary=owner().call("account_view");var a: Dictionary={}
    for iid in [901,902,903,904,905]: a[str(iid)]=owner().call("attributes",iid)
    var r: Dictionary=p.call("report")
    print("A12O11A10C_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"master_raw":v["master"]["raw"],"attrs":a,"selected":selected,"labels":labels(p),"report_token":r["token"],"event_intents":r["last_receipt"]["event_intents"]}))
    return int(v["generation"])==gen and r["token"]==v["token"] and int(r["selected"])==selected and r["missing"].is_empty() and not r["gameplay_authorized"] and not is_instance_valid(list_page(p)) and stats_match(p,selected) and same_tree(v,owner().call("account_view"),"proof_readonly")
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A10C_MODE")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    if not check(owner()==null,"DEFAULT_UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND_OWNER"): return
    var first: Dictionary=owner().call("account_view")
    var gen: int=35 if mode=="COMMIT" else 39
    if not check(int(first["generation"])==gen and not first["real_player_bound"] and first["master_blocked"]==14,"HEAD"): return
    if not check(not owner().call("submit_test","bad",[],gen,first["token"]).get("ok",false) and not owner().call("confirm_ui",1077,{"m_card_inst_id":901},gen,"bad").get("ok",false),"DIRECT_STALE_FENCE"): return
    var entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not check(is_instance_valid(entry) and not entry.disabled,"NATIVE_ENTRY"): return
    entry.pressed.emit();await process_frame
    var p: Control=page()
    if not check(is_instance_valid(p) and p.call("report")["scope"]=="A10C_FORMMAIN_UNIFIED_TEST" and p.call("report")["token"]==first["token"],"PAGE_OWNER"): return
    if not check(p.call("report")["display_ids"]==[901,902,0,0,0,904] and stats_match(p,901) and not p.call("_gesture_available") and not p.call("bind_fixture",[],12) and not p.call("bind_wearing_inventory_fixture",[]),"SOURCE_FORM_FENCES"): return
    if mode=="COMMIT":
        if not check(slot_open(p,2),"SECOND_GUN_SLOT_ENTRY"): return
        await process_frame
        var v: Control=list_page(p)
        if not check(is_instance_valid(v) and v.get("cells").has(701) and disabled(v.get("cells")[701],"idItemPutUpBtn") and not disabled(v.get("cells")[702],"idItemPutUpBtn"),"DUP_FAMILY_BUTTON_FENCE"): return
        v.call("choose",701)
        if not check(same_tree(first,owner().call("account_view"),"duplicate") and tap(v,"idWinClose"),"DENIED_CANCEL_NO_WRITE"): return
        await process_frame
        if not check(slot_open(p,0),"OCCUPIED_SLOT_ENTRY"): return
        await process_frame;v=list_page(p)
        if not check(is_instance_valid(v) and v.call("report")["occupied"] and v.call("report")["ids"]==[701,706,705] and not disabled(v.get("cells")[701],"idItemPutUpBtn"),"REPLACEMENT_CANDIDATES"): return
        v.set_meta("a10c_token","stale");v.call("choose",701);v.set_meta("a10c_token",first["token"])
        if not check(same_tree(first,owner().call("account_view"),"stale") and list_page(p)==v,"STALE_LIST_DENIED"): return
        if not check(await screenshot("V35_Replacement_List"),"CAPTURE_REPLACEMENT"): return
        if not check(choose_row(p,701),"NATIVE_REPLACEMENT"): return
        await process_frame
        if not check(proof(p,36,901) and int(card(owner().call("account_view"),901)["m_slots"][0]["m_fabao"]["m_fabao_inst_id"])==701,"V36_REFRESH"): return
        if not check(select_member(p,1,902) and slot_open(p,0),"DINGYUAN_SLOT_ENTRY"): return
        await process_frame;v=list_page(p)
        if not check(is_instance_valid(v) and v.call("report")["ids"]==[702,706,705,701] and v.get("cells")[701].find_child("idHost",true,false)!=null and not disabled(v.get("cells")[701],"idItemPutUpBtn"),"CROSS_OWNER_CANDIDATE"): return
        if not check(await screenshot("V36_Cross_Owner_List"),"CAPTURE_CROSS"): return
        if not check(choose_row(p,701),"NATIVE_CROSS_TRANSFER"): return
        await process_frame
        if not check(proof(p,37,902) and card(owner().call("account_view"),901)["m_slots"].is_empty(),"V37_REFRESH"): return
        if not check(select_member(p,0,901) and not p.call("report")["slots"][0]["equipped"] and select_member(p,1,902),"SOURCE_ALSO_REFRESHED"): return
        var before: Dictionary=owner().call("account_view")
        if not check(tap(p,"idFabaoEquip"),"NATIVE_UNLOAD_OPEN"): return
        var modal: Control=p.get("_unload_modal") as Control
        if not check(is_instance_valid(modal) and same_tree(before,owner().call("account_view"),"confirm") and tap(modal,"idCloseBtn"),"UNLOAD_CANCEL"): return
        await process_frame
        if not check(same_tree(before,owner().call("account_view"),"cancel") and tap(p,"idFabaoEquip"),"CANCEL_UNCHANGED"): return
        modal=p.get("_unload_modal") as Control
        if not check(await screenshot("V37_Unload_Confirm"),"CAPTURE_CONFIRM"): return
        if not check(tap(modal,"idOk"),"NATIVE_UNLOAD_CONFIRM"): return
        await process_frame
        if not check(proof(p,38,902) and card(owner().call("account_view"),902)["m_slots"].is_empty(),"V38_REFRESH"): return
        if not check(select_member(p,5,904) and slot_open(p,0),"SUPPORT_SLOT_ENTRY"): return
        await process_frame;v=list_page(p)
        if not check(is_instance_valid(v) and v.call("report")["ids"]==[702,701,706,705] and not disabled(v.get("cells")[702],"idItemPutUpBtn"),"SUPPORT_CANDIDATES"): return
        if not check(choose_row(p,702),"NATIVE_SUPPORT_EQUIP"): return
        await process_frame
        if not check(proof(p,39,904),"V39_REFRESH"): return
        if not check(await screenshot("V39_Support_Equipped"),"CAPTURE_SUPPORT"): return
    else:
        if not check(select_member(p,5,904) and proof(p,39,904),"V39_REOPEN"): return
        if not check(await screenshot("V39_Support_Reopen"),"CAPTURE_REOPEN"): return
    var final: Dictionary=owner().call("account_view")
    if not check(card(final,901)["m_slots"].is_empty() and card(final,902)["m_slots"].is_empty() and int(card(final,904)["m_slots"][0]["m_fabao"]["m_fabao_inst_id"])==702,"FINAL_ASSET_OWNER"): return
    if not check(select_member(p,0,901) and select_member(p,1,902) and select_member(p,5,904),"ALL_VISIBLE_ATTRIBUTES"): return
    if not check(not owner().call("confirm_ui",1077,{"m_card_inst_id":904},38,"stale").get("ok",false) and same_tree(final,owner().call("account_view"),"repeat"),"REPEAT_NO_WRITE"): return
    if not check(tap(p,"idClose"),"NATIVE_CLOSE"): return
    await process_frame
    if not check(page()==null,"CLOSED"): return
    entry.pressed.emit();await process_frame;p=page()
    if not check(is_instance_valid(p) and p.call("report")["token"]==final["token"] and select_member(p,5,904) and p.call("report")["slots"][0]["equipped"],"NATIVE_REOPEN"): return
    if not check(same_tree(final,owner().call("account_view"),"after_reopen"),"ACCOUNT_UNCHANGED"): return
    main.call("_close_native_page");await process_frame
    if not check(main.call("detach_a5_test_ui") and owner()==null,"DEFAULT_RESTORED"): return
    print("A12O11A10C_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
