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
        push_error("A12O11A7E_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A7E_CHECK_PASS "+tag);return true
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
    if not delta.is_empty(): print("A12O11A7E_DIFF "+delta)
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
            push_error("A12O11A7E_CHECK_FAIL WATCHDOG");finish(3))
    call_deferred("_run")
func page() -> Control: return main.get("native_page_layer") as Control
func owner() -> RefCounted: return main.get("_a5_ui_account") as RefCounted
func tap(n: Node,id: String) -> bool:
    if not is_instance_valid(n): return false
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    if not is_instance_valid(b) or b.disabled: return false
    b.pressed.emit();return true
func screenshot(stem: String) -> bool:
    var dest: String=OS.get_environment("JN_O11A7E_CAPTURE")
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
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A7E_MODE")
    if not check(mode in ["OPEN","REOPEN"],"MODE"): return
    if not check(comparator_self_test(),"COMPARATOR"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    if not check(owner()==null,"DEFAULT_UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND_V13"): return
    var first: Dictionary=owner().call("account_view").duplicate(true)
    var token: String=first["token"]
    if not check(int(first["generation"])==13,"HEAD_V13"): return
    var entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not check(is_instance_valid(entry) and not entry.disabled,"FORMMAIN_ENTRY"): return
    entry.pressed.emit();await process_frame
    var p: Control=page()
    if not check(is_instance_valid(p) and p.call("report").get("scope")=="A7E_V13_FORMMAIN_READONLY" and p.call("report")["token"]==token,"FORMMAIN_OWNER"): return
    var r: Dictionary=p.call("report")
    if not check(r["display_ids"]==[901,902,0,0,0,904] and not r["global_form_count_known"] and not r["gameplay_authorized"],"PAIR_ONLY"): return
    if not check(not p.call("set_queue_fixture",{},8) and not p.call("bind_fixture",[],12) and not p.call("_gesture_available"),"LEGACY_AND_WRITE_FENCE"): return
    if not check(not p.call("open_test_formbattle",901,0,0,"bad") and not p.call("open_test_formbattle",901,1,0,token) and not p.call("open_test_formbattle",901,0,1,token) and not p.call("open_test_formbattle",999,0,0,token),"BATTLE_CONTEXT_DENIED"): return
    if not check(tap(p,"idListBtn"),"NATIVE_QUEUE_ENTRY"): return
    await create_timer(0.45).timeout;await process_frame
    var q: Control=p.get("_queue") as Control
    if not check(is_instance_valid(q) and q.call("report")["scope"]=="A7E_PARTIAL_PAIR_READONLY" and q.call("report")["token"]==token and q.call("report")["missing"].is_empty(),"QUEUE_OWNER"): return
    var qr: Dictionary=q.call("report");var qmain: Dictionary=qr.duplicate(true)
    if not check(qr["form_id"]==0 and qr["slot_iids"]==[901,902,0,0,0,0] and qr["hidden_iids"]==[902] and qr["pair_offset"]==8 and not qr["global_form_count_known"],"SOURCE_HIDDEN_SLOT_DATA"): return
    var board: Node=q.find_child("xxx",true,false);var hidden: Control=board.get_node("idForm2") as Control
    if not check(not hidden.visible and hidden.get_meta("instance_id")==902 and hidden.get_meta("cocos_center")==Vector2(9999,9999) and hidden.get_node_or_null("idTap")==null,"SOURCE_OFFSCREEN_NOT_MOVED"): return
    if not check(art(board.get_node("idForm1"))=="res://legacy_res/Cards/Alats/156502004_2.png","QUEUE_DAMAGED_ART"): return
    if not check(disabled(p,"idDef") and not q.call("setup",{},12,0,false) and not p.call("open_test_formbattle",901,0,0,token),"UNKNOWN_DEFENSE_AND_MODAL_FENCE"): return
    q.call("change_form",1);q.call("change_form",9);q.call("_select_iid",902)
    if not check(same_tree(qr,q.call("report"),"unknown_form_after"),"UNKNOWN_ROUTE_DENIED"): return
    if not check(await screenshot("Queue_V13_Main"),"CAPTURE_MAIN"): return
    if not check(tap(q,"idBtnFriend"),"NATIVE_SUPPORT_SWITCH"): return
    await process_frame;qr=q.call("report");var qsupport: Dictionary=qr.duplicate(true)
    if not check(qr["form_id"]==8 and qr["slot_iids"]==[904,0,0,0,0,0] and qr["hidden_iids"].is_empty() and qr["token"]==token and qr["missing"].is_empty(),"SUPPORT_EXACT"): return
    board=q.find_child("xxx",true,false)
    if not check(art(board.get_node("idForm1"))=="res://legacy_res/Cards/Alats/156502004_0.png" and disabled(board.get_node("idForm1"),"idTap") and board.get_node("idForm1/idOpenLevel").text=="30级解锁","SUPPORT_SOURCE_LOCK"): return
    if not check(disabled(board.get_node("idForm2"),"idTap") and disabled(q,"idBtnChange"),"QUEUE_WRITE_FENCE"): return
    if not check(await screenshot("Queue_V13_Support"),"CAPTURE_SUPPORT"): return
    if not check(tap(q,"idBtnMain"),"NATIVE_MAIN_SWITCH"): return
    await process_frame;qr=q.call("report")
    if not check(qr["form_id"]==0 and qr["slot_iids"]==[901,902,0,0,0,0],"RETURN_EXACT_PAIR"): return
    board=q.find_child("xxx",true,false)
    if not check(tap(board.get_node("idForm1"),"idTap") and q.call("report")["selected"]==901,"NATIVE_SELECT_901"): return
    if not check(tap(p,"idClose"),"NATIVE_QUEUE_CLOSE"): return
    await create_timer(0.45).timeout;await process_frame
    if not check(not is_instance_valid(p.get("_queue")) and p.call("report")["display_ids"]==[901,902,0,0,0,904] and p.call("report")["selected"]==901,"FORMMAIN_RETURN_SAME_MEMBERS"): return
    if not check(same_tree(first,owner().call("account_view"),"after_queue"),"QUEUE_ACCOUNT_UNCHANGED"): return
    if not check(p.call("open_test_formbattle",901,0,0,token),"EXPLICIT_FORMBATTLE_CONTEXT"): return
    await process_frame
    var b: Control=p.get("_battle_view") as Control
    var br: Dictionary=b.call("report")
    if not check(br["scope"]=="A7E_FORMBATTLE_EXPLICIT_READONLY" and br["selected"]==901 and br["token"]==token and br["form_id"]==0 and not br["option_persisted"] and not br["gameplay_authorized"] and br["missing"].is_empty(),"BATTLE_OWNER"): return
    if not check(br["fit"]==1 and is_equal_approx(float(br["rate"]),0.2) and br["slots"][0]["equipped"] and art(b)=="res://legacy_res/Cards/Alats/156502004_2.png","BATTLE_GEAR_AND_ART"): return
    var cell: Node=b.find_child("idItem1",true,false);var gear: TextureRect=cell.get_node("idHeadImage") as TextureRect
    if not check(gear.texture.resource_path=="res://legacy_res/Fabaos/MiniFabaos/251111001.png" and cell.get_node("idLevel").text=="6" and disabled(b,"idFabaoEquip") and not b.call("_gesture_available"),"BATTLE_WRITE_FENCE"): return
    var battles: Array=[]
    for iid in [901,902]:
        if iid==902:
            if not tap(b,"idRightBtn"):finish(2);return
            await process_frame
        br=b.call("report")
        var stats: Dictionary=owner().call("ui_attributes",iid);var labels: Array=[]
        for k in ["idValueHp","idValueAtt","idValueDef"]:
            var lbl: Label=b.find_child(k,true,false) as Label
            labels.append(lbl.text if lbl!=null else "")
        var expected: Array=["血量："+str(stats["hp"]),"攻击："+str(stats["att"]),"防御："+str(stats["def"])]
        var portrait: String=art(b)
        if br["selected"]!=iid or labels!=expected or portrait!=("res://legacy_res/Cards/Alats/156502004_2.png" if iid==901 else "res://legacy_res/Cards/Alats/151102002_1.png") or not br["missing"].is_empty():
            print("A12O11A7E_BATTLE_DIFF "+JSON.stringify({"iid":iid,"report":br,"labels":labels,"expected":expected,"portrait":portrait}));finish(2);return
        battles.append({"iid":iid,"labels":labels,"portrait":portrait,"slots":br["slots"],"rate":br["rate"],"fit":br["fit"],"effect":br["effect"]})
        if not await screenshot("FormBattle_V13_"+str(iid)):finish(2);return
    if not check(battles.size()==2 and battles[1]["slots"].size()==6 and battles[1]["slots"][0]["locked"]==false and battles[1]["slots"][1]["locked"]==true,"BATTLE_TWO_INSTANCE_SOURCE_ATTRS"): return
    if not check(tap(b,"idRightBtn") and b.call("report")["selected"]==901 and tap(b,"idLeftBtn") and b.call("report")["selected"]==902,"SAME_FORM_ARROW_WRAP"): return
    if not check(not b.call("bind_context",[],12,901,0) and not b.call("bind_wearing_inventory_fixture",[]) and not p.call("open_test_formbattle",902,0,0,token),"BATTLE_DIRECT_BIND_AND_REENTRY_DENIED"): return
    if not check(tap(b,"idClose"),"BATTLE_NATIVE_CLOSE"): return
    await process_frame
    if not check(not is_instance_valid(p.get("_battle_view")) and p.get_node("UIFormMain").visible and p.call("report")["token"]==token,"BATTLE_RETURN_FORMMAIN"): return
    if not check(same_tree(first,owner().call("account_view"),"after_battle"),"ACCOUNT_UNCHANGED"): return
    if not check(tap(p,"idClose"),"FORMMAIN_CLOSE"): return
    await process_frame
    if not check(page()==null and tap(main,"idJianJi"),"RETURN_FORMAL_ROSTER"): return
    await process_frame
    if not check(page().call("report")["token"]==token,"ROSTER_SAME_TOKEN"): return
    main.call("_close_native_page");await process_frame
    if not check(main.call("detach_a5_test_ui") and owner()==null,"DEFAULT_OWNER_RESTORED"): return
    print("A12O11A7E_WITNESS "+JSON.stringify({"generation":13,"token":token,"main":qmain,"support":qsupport,"battle":battles,"readonly":true,"global_form_count_known":false,"option_persisted":false}))
    print("A12O11A7E_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
