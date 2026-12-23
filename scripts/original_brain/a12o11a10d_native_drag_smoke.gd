extends SceneTree
# Test harness only. Production page and focus-cancellation logic are unchanged.
class InputFence:
    extends Node
    const TEST_DEVICE: int=912010
    var seen: int=0
    var blocked: int=0
    var focus_out: int=0
    var focus_in: int=0
    func _input(event: InputEvent) -> void:
        if event.device==TEST_DEVICE and (event is InputEventMouseButton or event is InputEventMouseMotion):
            seen+=1
            return
        blocked+=1
        # Do not log physical keyboard contents. Limit desktop noise logs.
        if blocked<=12:
            var row: Dictionary={"count":blocked,"type":event.get_class(),"device":event.device}
            if event is InputEventMouse:
                row["position"]=[event.position.x,event.position.y]
                row["mask"]=int(event.button_mask)
            print("A12O11A10DH_BLOCKED "+JSON.stringify(row))
        get_viewport().set_input_as_handled()
    func _notification(what: int) -> void:
        if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
            focus_out+=1
            print("A12O11A10DH_FOCUS_OUT "+str(focus_out))
        elif what==NOTIFICATION_APPLICATION_FOCUS_IN:
            focus_in+=1
            print("A12O11A10DH_FOCUS_IN "+str(focus_in))

var main: Node
var input_fence: InputFence
var sent: int=0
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
        push_error("A12O11A10D_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A10D_CHECK_PASS "+tag);return true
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
    if not delta.is_empty(): print("A12O11A10D_DIFF "+delta)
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
            push_error("A12O11A10D_CHECK_FAIL WATCHDOG");finish(3))
    call_deferred("_run")
func page() -> Control: return main.get("native_page_layer") as Control
func owner() -> RefCounted: return main.get("_a5_ui_account") as RefCounted
func tap(n: Node,id: String) -> bool:
    if not is_instance_valid(n): return false
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    if not is_instance_valid(b) or b.disabled: return false
    b.pressed.emit();return true
func screenshot(stem: String) -> bool:
    var dest: String=OS.get_environment("JN_O11A10D_CAPTURE")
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
    print("A12O11A10D_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"master_raw":v["master"]["raw"],"attrs":a,"selected":selected,"labels":labels(p),"report_token":r["token"],"event_intents":r["last_receipt"]["event_intents"]}))
    return int(v["generation"])==gen and r["token"]==v["token"] and int(r["selected"])==selected and r["missing"].is_empty() and not r["gameplay_authorized"] and not is_instance_valid(list_page(p)) and stats_match(p,selected) and same_tree(v,owner().call("account_view"),"proof_readonly")
func center(p: Control,slot: int) -> Vector2:
    var c: Control=p.call("_gesture_cell",slot) as Control
    return c.get_global_transform_with_canvas()*(c.size*0.5)
func push_test_mouse(e: InputEvent) -> void:
    e.device=InputFence.TEST_DEVICE
    sent+=1
    if root.get_child(root.get_child_count()-1)!=input_fence:
        push_error("A12O11A10DH_FENCE_NOT_LAST")
    root.push_input(e,true)
    if input_fence.seen!=sent:
        push_error("A12O11A10DH_INJECTED_ROUTE_MISMATCH sent="+str(sent)+" seen="+str(input_fence.seen))
func mouse_button(pos: Vector2,down: bool) -> void:
    var e:=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down;e.position=pos;e.global_position=pos;e.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
    push_test_mouse(e)
func mouse_move(pos: Vector2,previous: Vector2) -> void:
    var e:=InputEventMouseMotion.new();e.position=pos;e.global_position=pos;e.relative=pos-previous;e.button_mask=MOUSE_BUTTON_MASK_LEFT
    push_test_mouse(e)
func input_snapshot(p: Control) -> Dictionary:
    return {"source":int(p.get("_drag_source")),"moved":bool(p.get("_drag_moved")),"ghost":is_instance_valid(p.get("_drag_ghost")),"available":bool(p.call("_gesture_available")),"binding":p.get("_drag_binding").duplicate(true),"sent":sent,"seen":input_fence.seen,"blocked":input_fence.blocked,"focus_out":input_fence.focus_out,"focus_in":input_fence.focus_in,"window_focused":root.has_focus()}
func press_ok(row: Dictionary) -> bool:
    return row["source"]==0 and not row["moved"] and not row["ghost"] and row["available"] and not row["binding"].is_empty() and row["sent"]==row["seen"]
func inject_unmarked_noise(a: Vector2,b: Vector2) -> void:
    var motion:=InputEventMouseMotion.new();motion.device=0;motion.position=b;motion.global_position=b;motion.relative=b-a;motion.button_mask=MOUSE_BUTTON_MASK_LEFT
    root.push_input(motion,true)
    var release:=InputEventMouseButton.new();release.device=0;release.button_index=MOUSE_BUTTON_LEFT;release.pressed=false;release.position=b;release.global_position=b;release.button_mask=0
    root.push_input(release,true)
func move_drag(p: Control,src: int,dst: int) -> void:
    var a: Vector2=center(p,src);var b: Vector2=center(p,dst)
    mouse_button(a,true);mouse_move(b,a);mouse_button(b,false)
func clean(p: Control) -> bool:
    return int(p.get("_drag_source"))==-1 and not is_instance_valid(p.get("_drag_ghost")) and p.get("_drag_hidden").is_empty() and p.get("_drag_binding").is_empty()
func owns(iid: int,slot: int,gear: int) -> bool:
    var c: Dictionary=card(owner().call("account_view"),iid)
    for sl in c["m_slots"]:
        if int(sl["m_slot_idx"])==slot: return int(sl["m_fabao"]["m_fabao_inst_id"])==gear
    return gear==0
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A10D_MODE")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    # Reverse tree input traversal: last root child fences unmarked events before the page.
    input_fence=InputFence.new();input_fence.name="A10DH_AutomatedInputFence";root.add_child(input_fence)
    await process_frame
    if not OS.get_environment("JN_O11A10D_CAPTURE").is_empty():
        root.grab_focus()
        await create_timer(0.35).timeout
        await process_frame
    print("A12O11A10DH_WINDOW "+JSON.stringify({"capture":not OS.get_environment("JN_O11A10D_CAPTURE").is_empty(),"focused":root.has_focus(),"device":InputFence.TEST_DEVICE,"fence_last":root.get_child(root.get_child_count()-1)==input_fence}))
    if not check(owner()==null,"DEFAULT_UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND_OWNER"): return
    var first: Dictionary=owner().call("account_view")
    var gen: int=39 if mode=="COMMIT" else 42
    if not check(int(first["generation"])==gen and not first["real_player_bound"] and first["master_blocked"]==14,"HEAD"): return
    if not check(not owner().call("submit_test","bad",[],gen,first["token"]).get("ok",false),"DIRECT_FENCE"): return
    var entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not check(is_instance_valid(entry) and not entry.disabled,"NATIVE_ENTRY"): return
    entry.pressed.emit();await process_frame
    var p: Control=page()
    if not check(is_instance_valid(p) and p.call("report")["scope"]=="A10D_FORMMAIN_DRAG_TEST" and p.call("report")["token"]==first["token"] and p.call("_gesture_available"),"PAGE_OWNER"): return
    if not check(p.call("report")["display_ids"]==[901,902,0,0,0,904] and stats_match(p,901) and clean(p),"SOURCE_FORM"): return
    if mode=="COMMIT":
        if not check(select_member(p,5,904),"SUPPORT_SELECT"): return
        move_drag(p,0,2);await process_frame
        if not check(clean(p) and owns(904,0,702) and same_tree(first,owner().call("account_view"),"locked_target"),"LOCKED_TARGET_RESTORE"): return
        if not check(select_member(p,0,901),"MAIN_SELECT"): return
        var a: Vector2=center(p,0)
        mouse_button(a,true);mouse_button(a,false);await process_frame
        if not check(is_instance_valid(list_page(p)) and clean(p) and same_tree(first,owner().call("account_view"),"tap"),"VIEWPORT_TAP"): return
        var v: Control=list_page(p)
        if not check(v.get("cells").has(702) and not disabled(v.get("cells")[702],"idItemPutUpBtn") and choose_row(p,702),"CROSS_LIST_TRANSFER"): return
        await process_frame
        if not check(proof(p,40,901) and owns(901,0,702) and owns(904,0,0),"V40_REFRESH"): return
        var stable: Dictionary=owner().call("account_view")
        var drag_body: Dictionary={"m_card_inst_id":901,"m_fabao_inst_id":702,"m_from_card_inst_id":901,"m_from_card":true,"m_slot_idx":2}
        if not check(not owner().call("confirm_drag",drag_body,40,"stale").get("ok",false) and same_tree(stable,owner().call("account_view"),"stale"),"STALE_DRAG_DENIED"): return
        a=center(p,0);var b: Vector2=center(p,2);var c: Vector2=center(p,5)
        if not check(p.call("_gesture_hit",a)==0 and p.call("_gesture_hit",b)==2 and p.call("_gesture_hit",c)==5,"ACTUAL_CELL_HIT"): return
        mouse_button(a,true)
        var immediate: Dictionary=input_snapshot(p)
        # Fault injection: a desktop motion + release must never reach the drag handler.
        inject_unmarked_noise(a,b)
        var after_noise: Dictionary=input_snapshot(p)
        await process_frame
        var after_frame: Dictionary=input_snapshot(p)
        print("A12O11A10DH_PRESS_WITNESS "+JSON.stringify({"immediate":immediate,"after_noise":after_noise,"after_frame":after_frame}))
        if not check(press_ok(immediate) and press_ok(after_noise) and press_ok(after_frame) and after_noise["blocked"]>=immediate["blocked"]+2 and after_noise["sent"]==immediate["sent"] and same_tree(stable,owner().call("account_view"),"press_noise"),"PRESS_TRACKED"): return
        var local_transform: Transform2D=(p.get("_cover") as Control).get_global_transform_with_canvas()
        var tiny: Vector2=(local_transform*Vector2(9,0)-local_transform.origin)+a
        mouse_move(tiny,a);await process_frame
        if not check(not p.get("_drag_moved") and not is_instance_valid(p.get("_drag_ghost")),"BELOW_THRESHOLD"): return
        var crossing: Vector2=(local_transform*Vector2(10.1,0)-local_transform.origin)+a
        mouse_move(crossing,tiny);await process_frame
        if not check(p.get("_drag_moved") and is_instance_valid(p.get("_drag_ghost")) and not p.get("_drag_hidden").is_empty(),"GHOST_THRESHOLD"): return
        mouse_move(a,crossing);await process_frame
        if not check(p.get("_drag_moved") and is_instance_valid(p.get("_drag_ghost")),"STICKY_THRESHOLD"): return
        mouse_button(a,false);await process_frame
        if not check(clean(p) and same_tree(stable,owner().call("account_view"),"same_slot") and not is_instance_valid(list_page(p)),"SAME_SLOT_RESTORE"): return
        move_drag(p,0,5);await process_frame
        if not check(clean(p) and owns(901,0,702) and same_tree(stable,owner().call("account_view"),"wrong_type"),"WRONG_TYPE_RESTORE"): return
        var outside: Vector2=Vector2(5,5)
        if not check(int(p.call("_gesture_hit",outside))==-1,"OUTSIDE_HIT"): return
        mouse_button(a,true);mouse_move(outside,a);mouse_button(outside,false);await process_frame
        if not check(clean(p) and same_tree(stable,owner().call("account_view"),"outside"),"OUTSIDE_RESTORE"): return
        move_drag(p,2,0);await process_frame
        if not check(clean(p) and same_tree(stable,owner().call("account_view"),"empty"),"EMPTY_SOURCE_RESTORE"): return
        mouse_button(a,true);mouse_move(b,a);await process_frame
        if not check(is_instance_valid(p.get("_drag_ghost")),"FOCUS_GHOST"): return
        p.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT);mouse_button(b,false);await process_frame
        if not check(clean(p) and same_tree(stable,owner().call("account_view"),"focus"),"FOCUS_CANCEL_NO_WRITE"): return
        mouse_button(a,true);mouse_move(b,a);await process_frame
        if not check(is_instance_valid(p.get("_drag_ghost")) and same_tree(stable,owner().call("account_view"),"before_release"),"GHOST_NO_WRITE"): return
        var ghost_before: Dictionary=input_snapshot(p)
        var captured: bool=await screenshot("V40_Drag_Ghost")
        var ghost_after: Dictionary=input_snapshot(p)
        print("A12O11A10DH_GHOST_WITNESS "+JSON.stringify({"before":ghost_before,"after":ghost_after,"captured":captured}))
        if not check(captured and ghost_before["source"]==0 and ghost_before["moved"] and ghost_before["ghost"] and ghost_after["source"]==0 and ghost_after["moved"] and ghost_after["ghost"] and ghost_after["sent"]==ghost_after["seen"] and ghost_before["focus_out"]==ghost_after["focus_out"] and same_tree(stable,owner().call("account_view"),"capture_ghost"),"CAPTURE_GHOST"): return
        mouse_button(b,false);await process_frame
        if not check(clean(p) and proof(p,41,901) and owns(901,0,0) and owns(901,2,702),"V41_DRAG_REFRESH"): return
        if not check(await screenshot("V41_Slot2"),"CAPTURE_SLOT2"): return
        move_drag(p,2,0);await process_frame
        if not check(clean(p) and proof(p,42,901) and owns(901,0,702) and owns(901,2,0),"V42_REVERSE_REFRESH"): return
        if not check(await screenshot("V42_Slot0"),"CAPTURE_SLOT0"): return
    else:
        if not check(proof(p,42,901) and owns(901,0,702) and owns(904,0,0),"V42_REOPEN"): return
        if not check(await screenshot("V42_Reopen"),"CAPTURE_REOPEN"): return
    var final: Dictionary=owner().call("account_view")
    if not check(select_member(p,1,902),"DINGYUAN_SELECT"): return
    var locked: Vector2=center(p,2);mouse_button(locked,true);mouse_button(locked,false);await process_frame
    if not check(clean(p) and not is_instance_valid(list_page(p)) and same_tree(final,owner().call("account_view"),"locked"),"LOCKED_SOURCE_DENIED"): return
    if not check(select_member(p,5,904) and select_member(p,0,901),"SUPPORT_REFRESH"): return
    if not check(tap(p,"idClose"),"NATIVE_CLOSE"): return
    await process_frame
    if not check(page()==null,"CLOSED"): return
    entry.pressed.emit();await process_frame;p=page()
    if not check(is_instance_valid(p) and p.call("report")["token"]==final["token"] and owns(901,0,702) and stats_match(p,901) and clean(p),"NATIVE_REOPEN"): return
    if not check(same_tree(final,owner().call("account_view"),"after_reopen"),"ACCOUNT_UNCHANGED"): return
    main.call("_close_native_page");await process_frame
    print("A12O11A10DH_INPUT_SUMMARY "+JSON.stringify({"sent":sent,"seen":input_fence.seen,"blocked":input_fence.blocked,"focus_out":input_fence.focus_out,"focus_in":input_fence.focus_in}))
    if not check(main.call("detach_a5_test_ui") and owner()==null and sent>0 and sent==input_fence.seen,"DEFAULT_RESTORED"): return
    print("A12O11A10D_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
