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
        push_error("A12O11A9A_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A9A_CHECK_PASS "+tag);return true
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
    if not delta.is_empty(): print("A12O11A9A_DIFF "+delta)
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
            push_error("A12O11A9A_CHECK_FAIL WATCHDOG");finish(3))
    call_deferred("_run")
func page() -> Control: return main.get("native_page_layer") as Control
func owner() -> RefCounted: return main.get("_a5_ui_account") as RefCounted
func tap(n: Node,id: String) -> bool:
    if not is_instance_valid(n): return false
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    if not is_instance_valid(b) or b.disabled: return false
    b.pressed.emit();return true
func screenshot(stem: String) -> bool:
    var dest: String=OS.get_environment("JN_O11A9A_CAPTURE")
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
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A9A_MODE")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    if not check(owner()==null,"DEFAULT_UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND_OWNER"): return
    var first: Dictionary=owner().call("account_view")
    var gen: int=17 if mode=="COMMIT" else 18
    if not check(int(first["generation"])==gen and not first["real_player_bound"] and first["master_blocked"]==14,"HEAD"): return
    var body: Dictionary={"m_card_inst_id":901,"m_fabao_inst_id":702,"m_from_card_inst_id":0,"m_from_card":false,"m_slot_idx":0}
    if not check(not owner().call("submit_test","bad",[],gen,first["token"]).get("ok",false) and not owner().call("confirm_equip",body,gen,"bad").get("ok",false),"DIRECT_AND_STALE_DENIED"): return
    var entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not check(is_instance_valid(entry) and not entry.disabled,"NATIVE_ENTRY"): return
    entry.pressed.emit();await process_frame
    var p: Control=page()
    if not check(is_instance_valid(p) and p.call("report")["scope"]=="A9A_FORMMAIN_WEARING_ONLY" and p.call("report")["token"]==first["token"],"PAGE_OWNER"): return
    var r: Dictionary=p.call("report")
    if not check(r["selected"]==901 and r["display_ids"]==[901,902,0,0,0,904] and r["missing"].is_empty() and not r["gameplay_authorized"],"SOURCE_FORM"): return
    if not check(stats_match(p,901) and not p.call("_gesture_available") and not p.call("bind_fixture",[],12) and not p.call("bind_wearing_inventory_fixture",[]),"SOURCE_STATS_AND_FENCE"): return
    if mode=="COMMIT":
        if not check(not r["slots"][0]["equipped"] and r["wearing_authorized"],"EMPTY_TARGET"): return
        if not check(await screenshot("FormMain_V17_Empty"),"CAPTURE_BEFORE"): return
        var slot: Control=p.find_child("idItem1",true,false) as Control
        if not check(tap(slot,"idWearingTap"),"NATIVE_SLOT_ENTRY"): return
        await process_frame
        var v: Control=p.get("_wearing_page") as Control
        if not check(is_instance_valid(v) and v.name=="NativePage_WearingCandidates_A11O2A" and not p.get("_panel").visible,"CANDIDATE_OWNER"): return
        var list_report: Dictionary=v.call("report")
        print("A12O11A9A_CANDIDATE_WITNESS "+JSON.stringify(list_report))
        if not check(list_report["slot"]==0 and list_report["card"]==901 and list_report["kind"]=="jp" and list_report["ids"]==[702,701,705,706] and not list_report["occupied"] and p.call("report")["missing"].is_empty(),"SOURCE_CANDIDATE_ORDER"): return
        var rows: Dictionary=v.get("cells")
        if not check(rows.size()==4 and not disabled(rows[702],"idItemPutUpBtn") and disabled(rows[701],"idItemPutUpBtn") and disabled(rows[705],"idItemPutUpBtn") and disabled(rows[706],"idItemPutUpBtn") and disabled(rows[702],"idDetailTap"),"SCOPE_BUTTONS"): return
        var pic: TextureRect=rows[702].find_child("idHeadImage",true,false) as TextureRect
        if not check(pic!=null and pic.texture!=null and pic.texture.resource_path.ends_with("/251111001.png") and rows[702].find_child("idKaiFaLevel1",true,false)!=null,"BLUE_ICON_AND_STAR"): return
        v.call("choose",701)
        v.set_meta("a9a_token","stale");v.call("choose",702);v.set_meta("a9a_token",first["token"])
        if not check(same_tree(first,owner().call("account_view"),"open_list") and p.get("_wearing_page")==v,"LIST_NO_WRITE"): return
        if not check(await screenshot("Wearing_V17_Candidates"),"CAPTURE_LIST"): return
        if not check(tap(v,"idWinClose"),"NATIVE_CANCEL"): return
        await process_frame
        if not check(not is_instance_valid(p.get("_wearing_page")) and p.get("_panel").visible and same_tree(first,owner().call("account_view"),"cancel"),"CANCEL_UNCHANGED"): return
        if not check(tap(slot,"idWearingTap"),"NATIVE_REOPEN_LIST"): return
        await process_frame;v=p.get("_wearing_page") as Control;rows=v.get("cells")
        var bad: Dictionary=body.duplicate(true);bad["m_fabao_inst_id"]=701
        if not check(not owner().call("confirm_equip",bad,17,first["token"]).get("ok",false) and same_tree(first,owner().call("account_view"),"wrong_candidate"),"WRONG_CANDIDATE_DENIED"): return
        if not check(tap(rows[702],"idItemPutUpBtn"),"NATIVE_EQUIP_CLICK"): return
        await process_frame
        var final_view: Dictionary=owner().call("account_view")
        var expected: Dictionary=first["state"].duplicate(true)
        var gear: Dictionary=expected["bag"].pop_back();expected["cards"][0]["m_slots"].append({"m_slot_idx":0,"m_fabao":gear})
        if not check(int(final_view["generation"])==18 and same_tree(expected,final_view["state"],"v18_state"),"V18_EXACT"): return
        r=p.call("report")
        if not check(r["last_receipt"]["published"] and r["last_receipt"]["event_intents"]==["Event_FabaoList_Changed","Event_Card_Changed"] and r["token"]==final_view["token"] and not is_instance_valid(p.get("_wearing_page")) and p.get("_panel").visible,"RECEIPT_AND_REFRESH"): return
    var final: Dictionary=owner().call("account_view")
    r=p.call("report")
    var slots: Array=card(final,901)["m_slots"]
    if not check(int(final["generation"])==18 and slots.size()==1 and int(slots[0]["m_fabao"]["m_fabao_inst_id"])==702 and final["state"]["bag"].size()==5,"ASSET_OWNER"): return
    if not check(r["slots"][0]["equipped"] and not r["wearing_authorized"] and disabled(p,"idFabaoEquip") and r["selected"]==901 and r["token"]==final["token"],"REFRESHED_SLOT"): return
    var attrs: Dictionary=owner().call("attributes",901)
    if not check(stats_match(p,901) and attrs["gear"]["equipped"] and [attrs["hp"],attrs["att"],attrs["def"]]==[1538,758,404],"REFRESHED_ATTRIBUTES"): return
    if not check(not owner().call("confirm_equip",body,17,first["token"]).get("ok",false) and same_tree(final,owner().call("account_view"),"repeat"),"REPEAT_NO_WRITE"): return
    if not check(await screenshot("FormMain_V18_Equipped" if mode=="COMMIT" else "FormMain_V18_Reopen"),"CAPTURE_AFTER"): return
    if not check(tap(p,"idClose"),"NATIVE_CLOSE"): return
    await process_frame
    if not check(page()==null,"CLOSED"): return
    entry.pressed.emit();await process_frame;p=page()
    if not check(is_instance_valid(p) and p.call("report")["token"]==final["token"] and stats_match(p,901) and p.call("report")["slots"][0]["equipped"],"NATIVE_REOPEN"): return
    if not check(same_tree(final,owner().call("account_view"),"after_reopen"),"ACCOUNT_UNCHANGED"): return
    var witness: Dictionary={"generation":18,"token":final["token"],"state":final["state"],"master_raw":final["master"]["raw"],"attrs":owner().call("attributes",901),"labels":labels(p)}
    main.call("_close_native_page");await process_frame
    if not check(main.call("detach_a5_test_ui") and owner()==null,"DEFAULT_RESTORED"): return
    print("A12O11A9A_WITNESS "+JSON.stringify(witness))
    print("A12O11A9A_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
