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
        push_error("A12O11A7B_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A7B_CHECK_PASS "+tag);return true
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
    if not delta.is_empty(): print("A12O11A7B_DIFF "+delta)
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
            push_error("A12O11A7B_CHECK_FAIL WATCHDOG");finish(3))
    call_deferred("_run")
func page() -> Control: return main.get("native_page_layer") as Control
func owner() -> RefCounted: return main.get("_a5_ui_account") as RefCounted
func tap(n: Node,id: String) -> bool:
    if not is_instance_valid(n): return false
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    if not is_instance_valid(b) or b.disabled: return false
    b.pressed.emit();return true
func screenshot(stem: String) -> bool:
    var dest: String=OS.get_environment("JN_O11A7B_CAPTURE")
    if dest.is_empty(): return true
    await create_timer(2.0).timeout
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(dest.path_join(stem+".png"))==OK
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A7B_MODE")
    if not check(mode in ["OPEN","REOPEN"],"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    if not check(owner()==null,"DEFAULT_UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND_V13"): return
    var before: Dictionary=owner().call("account_view")
    if not check(int(before["generation"])==13,"HEAD_V13"): return
    if not check(tap(main,"idJianJi"),"ROSTER_ENTRY"): return
    await process_frame
    var roster: Control=page()
    var ding: Node=roster.find_child("CardInstance_902",true,false)
    var head: TextureRect=ding.find_child("idHeadImage",true,false) as TextureRect if is_instance_valid(ding) else null
    if not check(is_instance_valid(head) and head.texture!=null and head.texture.resource_path=="res://legacy_res/Cards/head/151102002.png","DINGYUAN_HEAD_IMPORTED"): return
    OS.unset_environment("JN_O11A7B_EXPLICIT_TEST")
    main.call("_open_a11o1a_formmain")
    OS.set_environment("JN_O11A7B_EXPLICIT_TEST","1")
    if not check(page()==roster,"EXPLICIT_GATE"): return
    main.call("_close_native_page");await process_frame
    var entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not check(is_instance_valid(entry) and not entry.disabled,"FORMMAIN_ENTRY"): return
    entry.pressed.emit()
    await process_frame
    var p: Control=page()
    if not check(is_instance_valid(p) and p.call("report").get("scope")=="A7B_V13_FORMMAIN_READONLY","FORMMAIN_OWNER"): return
    var r: Dictionary=p.call("report")
    if not check(r["token"]==before["token"] and int(r["generation"])==13 and not r["gameplay_authorized"],"TOKEN_SCOPE"): return
    if not check(r["display_ids"]==[901,902,0,0,0,904] and int(r["cell_count"])==6,"SOURCE_PADDED_STRIP"): return
    if not check(r["selected"]==901 and r["missing"].is_empty(),"FIRST_SELECTION"): return
    var cells: Node=p.find_child("idTitleCells",true,false)
    if not check(cells.get_child_count()==6 and cells.get_child(5).has_node("idFormType") and cells.get_child(0).has_node("idFriendType"),"SOURCE_MAIN_SUPPORT_MARKS"): return
    if not check(cells.get_child(2).get_node("idSprite").disabled and cells.get_child(3).get_node("idSprite").disabled and cells.get_child(4).get_node("idSprite").disabled,"EMPTY_CELLS_READONLY"): return
    if not check(cells.get_child(4).get_node("idOpenLevel").text=="15级开启","LEVEL_LOCK"): return
    var gear: Control=p.find_child("idItem1",true,false) as Control
    var pic: TextureRect=gear.get_node_or_null("idHeadImage") as TextureRect
    if not check(is_instance_valid(pic) and pic.texture!=null and pic.texture.resource_path=="res://legacy_res/Fabaos/MiniFabaos/251111001.png" and gear.get_node("idLevel").text=="6","EQUIPPED_BLUE_ART"): return
    if not check(gear.has_node("idKaiFaLevelDi") and r["slots"][0]["equipped"],"EQUIPPED_SLOT"): return
    if not check(p.find_child("idFabaoEquip",true,false).disabled and p.find_child("idListBtn",true,false).disabled and not p.call("bind_fixture",[],12) and not p.call("bind_wearing_inventory_fixture",[]),"WRITE_AND_QUEUE_FENCE"): return
    if not check(not p.call("_gesture_available"),"GESTURE_FENCE"): return
    var witnessed: Array=[]
    for i in [0,1,5]:
        if i!=0:
            if not tap(cells.get_child(i),"idSprite"): finish(2);return
            await process_frame
        var scroll: ScrollContainer=p.find_child("idTitleView",true,false) as ScrollContainer
        if i==5 and is_instance_valid(scroll): scroll.ensure_control_visible(cells.get_child(i))
        r=p.call("report")
        var iid: int=int(r["selected"])
        var stats: Dictionary=owner().call("ui_attributes",iid)
        var labels: Array=[]
        for k in ["idValueHp","idValueAtt","idValueDef"]:
            var label: Label=p.find_child(k,true,false) as Label
            labels.append(label.text if is_instance_valid(label) else "")
        var expected: Array=["血量: "+str(stats["hp"]),"攻击: "+str(stats["att"]),"防御: "+str(stats["def"])]
        if labels!=expected or not r["missing"].is_empty() or iid!=[901,902,904][witnessed.size()]:
            print("A12O11A7B_RENDER_DIFF "+JSON.stringify({"iid":iid,"labels":labels,"expected":expected,"missing":r["missing"]}));finish(2);return
        var portrait: TextureRect=p.find_child("idHeadImg",true,false) as TextureRect
        var atlas: AtlasTexture=portrait.texture as AtlasTexture if is_instance_valid(portrait) else null
        var art: String=atlas.atlas.resource_path if atlas!=null and atlas.atlas!=null else ""
        var expected_art: String="res://legacy_res/Cards/Alats/"+["156502004_2.png","151102002_1.png","156502004_0.png"][witnessed.size()]
        if art!=expected_art:
            print("A12O11A7B_ART_DIFF "+art+" expected="+expected_art);finish(2);return
        witnessed.append({"iid":iid,"labels":labels,"slots":r["slots"],"portrait":art})
        if not await screenshot("FormMain_V13_"+str(iid)): finish(2);return
    if not check(witnessed.size()==3,"THREE_SOURCE_ATTR_SELECTIONS"): return
    if not check(same_tree(before,owner().call("account_view"),"account_after_form"),"ACCOUNT_UNCHANGED"): return
    if not check(tap(p,"idClose"),"NATIVE_CLOSE"): return
    await process_frame
    if not check(page()==null,"RETURN_MAIN"): return
    if not check(tap(main,"idJianJi"),"ROSTER_RETURN"): return
    await process_frame
    if not check(page().call("report")["token"]==before["token"],"ROSTER_SAME_TOKEN"): return
    main.call("_close_native_page");await process_frame
    if not check(main.call("detach_a5_test_ui"),"DETACH_OWNER"): return
    if not check(owner()==null,"DEFAULT_OWNER_RESTORED"): return
    print("A12O11A7B_WITNESS "+JSON.stringify({"generation":13,"token":before["token"],"rows":witnessed,"readonly":true}))
    print("A12O11A7B_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
