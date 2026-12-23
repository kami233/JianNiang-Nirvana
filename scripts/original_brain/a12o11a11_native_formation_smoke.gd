extends SceneTree
# Test harness only. Production page and focus-cancellation logic are unchanged.
class InputFence:
    extends Node
    const TEST_DEVICE: int=912011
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
            print("A12O11A11_BLOCKED "+JSON.stringify(row))
        get_viewport().set_input_as_handled()
    func _notification(what: int) -> void:
        if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
            focus_out+=1
            print("A12O11A11_FOCUS_OUT "+str(focus_out))
        elif what==NOTIFICATION_APPLICATION_FOCUS_IN:
            focus_in+=1
            print("A12O11A11_FOCUS_IN "+str(focus_in))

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
        push_error("A12O11A11_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A11_CHECK_PASS "+tag);return true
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
    if not delta.is_empty(): print("A12O11A11_DIFF "+delta)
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
            push_error("A12O11A11_CHECK_FAIL WATCHDOG");finish(3))
    call_deferred("_run")
func page() -> Control: return main.get("native_page_layer") as Control
func owner() -> RefCounted: return main.get("_a5_ui_account") as RefCounted
func tap(n: Node,id: String) -> bool:
    if not is_instance_valid(n): return false
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    if not is_instance_valid(b) or b.disabled: return false
    b.pressed.emit();return true
func screenshot(stem: String) -> bool:
    var dest: String=OS.get_environment("JN_O11A11_CAPTURE")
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
func center(p: Control,slot: int) -> Vector2:
    var c: Control=p.call("_cell",slot) as Control
    return c.get_global_transform_with_canvas()*(c.size*0.5)
func push_test_mouse(e: InputEvent) -> void:
    e.device=InputFence.TEST_DEVICE
    sent+=1
    if root.get_child(root.get_child_count()-1)!=input_fence:
        push_error("A12O11A11_FENCE_NOT_LAST")
    root.push_input(e,true)
    if input_fence.seen!=sent:
        push_error("A12O11A11_INJECTED_ROUTE_MISMATCH sent="+str(sent)+" seen="+str(input_fence.seen))
func mouse_button(pos: Vector2,down: bool) -> void:
    var e:=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down;e.position=pos;e.global_position=pos;e.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
    push_test_mouse(e)
func mouse_move(pos: Vector2,previous: Vector2) -> void:
    var e:=InputEventMouseMotion.new();e.position=pos;e.global_position=pos;e.relative=pos-previous;e.button_mask=MOUSE_BUTTON_MASK_LEFT
    push_test_mouse(e)
func inject_unmarked_noise(a: Vector2,b: Vector2) -> void:
    var motion:=InputEventMouseMotion.new();motion.device=0;motion.position=b;motion.global_position=b;motion.relative=b-a;motion.button_mask=MOUSE_BUTTON_MASK_LEFT
    root.push_input(motion,true)
    var release:=InputEventMouseButton.new();release.device=0;release.button_index=MOUSE_BUTTON_LEFT;release.pressed=false;release.position=b;release.global_position=b;release.button_mask=0
    root.push_input(release,true)
func move_drag(p: Control,src: int,dst: int) -> void:
    var a: Vector2=center(p,src);var b: Vector2=center(p,dst)
    mouse_button(a,true);mouse_move(b,a);mouse_button(b,false)
func owns(iid: int,slot: int,gear: int) -> bool:
    var c: Dictionary=card(owner().call("account_view"),iid)
    for sl in c["m_slots"]:
        if int(sl["m_slot_idx"])==slot: return int(sl["m_fabao"]["m_fabao_inst_id"])==gear
    return gear==0
func queue_page(p: Control) -> Control: return p.get("_queue") as Control
func q_clean(q: Control) -> bool:
    return int(q.get("_source"))==-1 and not bool(q.get("_moved")) and not is_instance_valid(q.get("_ghost")) and not is_instance_valid(q.get("_hidden")) and not is_instance_valid(q.get("_placeholder"))
func q_slots(q: Control,expected: Array) -> bool:
    if q.call("report")["slot_iids"]!=expected: return false
    for i in range(6):
        var c: Control=q.call("_cell",i)
        if not is_instance_valid(c): return false
        if i==1 and not q.call("is_support"):
            if c.visible: return false
        elif int(c.get_meta("instance_id",-1))!=int(expected[i]) and not (expected[i]==0 and int(c.get_meta("instance_id",-1))==-1): return false
    return true
func qproof(q: Control,gen: int,expected: Array) -> bool:
    var v: Dictionary=owner().call("account_view");var r: Dictionary=q.call("report");var a: Dictionary={}
    for iid in [901,902,903,904,905]: a[str(iid)]=owner().call("attributes",iid)
    print("A12O11A11_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"master_raw":v["master"]["raw"],"attrs":a,"queue":r}))
    return int(v["generation"])==gen and r["token"]==v["token"] and r["generation"]==gen and q_slots(q,expected) and r["missing"].is_empty() and not r["global_form_count_known"] and not r["gameplay_authorized"] and q_clean(q) and same_tree(v,owner().call("account_view"),"queue_readonly")
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A11_MODE")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    input_fence=InputFence.new();input_fence.name="A11_AutomatedInputFence";root.add_child(input_fence)
    await process_frame
    if not OS.get_environment("JN_O11A11_CAPTURE").is_empty():
        root.grab_focus();await create_timer(0.35).timeout;await process_frame
    if not check(owner()==null,"DEFAULT_UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND_OWNER"): return
    var first: Dictionary=owner().call("account_view");var gen: int=42 if mode=="COMMIT" else 45
    if not check(int(first["generation"])==gen and not first["real_player_bound"] and first["master_blocked"]==14,"HEAD"): return
    if not check(not owner().call("submit_test","bad",[],gen,first["token"]).get("ok",false),"DIRECT_FENCE"): return
    var entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not check(is_instance_valid(entry) and not entry.disabled,"NATIVE_ENTRY"): return
    entry.pressed.emit();await process_frame
    var p: Control=page();var ordered: Array=[901,902,0,0,0,904] if mode=="COMMIT" else [902,901,0,0,0,904]
    if not check(is_instance_valid(p) and p.call("report")["scope"]=="A11_FORMMAIN_QUEUE_TEST" and p.call("report")["display_ids"]==ordered and p.call("report")["token"]==first["token"],"FORMMAIN_OWNER"): return
    if not check(stats_match(p,ordered[0]) and p.call("_gesture_available"),"EQUIPMENT_OWNER_RETAINED"): return
    if not check(tap(p,"idListBtn"),"NATIVE_QUEUE_ENTRY"): return
    await create_timer(0.3).timeout;await process_frame
    var q: Control=queue_page(p);var initial: Array=[901,0,902,0,0,0] if mode=="COMMIT" else [902,0,901,0,0,0]
    if not check(is_instance_valid(q) and q.get("_ready_input") and q_slots(q,initial) and q.call("report")["token"]==first["token"],"SOURCE_QUEUE"): return
    if not check(disabled(p,"idDef") and disabled(q,"idBtnChange"),"UNKNOWN_ROUTES_FENCED"): return
    if not check(not owner().call("preview_form",0,1,gen,first["token"]).get("ok",false) and not owner().call("preview_form",0,0,gen,first["token"]).get("ok",false) and not owner().call("confirm_form",0,3,gen,"stale").get("ok",false),"PREVIEW_FENCES"): return
    var preview: Dictionary=owner().call("preview_form",0,3,gen,first["token"])
    if not check(preview.get("ok",false) and not preview.get("published",true) and not owner().call("preview_form",3,0,gen,first["token"]).get("ok",false),"PREVIEW_EMPTY_SOURCE_FENCE"): return
    var ops: Array=owner().call("_form_ops",0,3,gen,first["token"]);var store: RefCounted=owner().get("_store")
    var bad: Array=ops.duplicate(true);bad[0]["wire"]["response_code"]=2
    if not check(not store.call("_derive",first["state"],bad).get("ok",false),"FAILED_ACK_DENIED"): return
    bad=ops.duplicate(true);bad[0]["wire"]["body"]["m_form"]["m_slots"][0]["m_card_inst_id"]=999
    if not check(not store.call("_derive",first["state"],bad).get("ok",false),"TAMPERED_BODY_DENIED"): return
    preview["state"]["cards"][0]["m_level"]=999
    if not check(same_tree(first,owner().call("account_view"),"preview_detach"),"PREVIEW_DETACHED"): return
    if mode=="COMMIT":
        var a: Vector2=center(q,0);var b: Vector2=center(q,3)
        if not check(q.call("_hit",a)==0 and q.call("_hit",b)==3,"NATIVE_HIT"): return
        mouse_button(a,true);var blocked: int=input_fence.blocked;inject_unmarked_noise(a,b);await process_frame
        if not check(int(q.get("_source"))==0 and not q.get("_moved") and input_fence.blocked>=blocked+2 and same_tree(first,owner().call("account_view"),"noise"),"PRESS_FENCE"): return
        var t: Transform2D=q.get_global_transform_with_canvas();var tiny: Vector2=a+(t*Vector2(9,0)-t.origin)
        mouse_move(tiny,a);await process_frame
        if not check(not q.get("_moved") and not is_instance_valid(q.get("_ghost")),"BELOW_THRESHOLD"): return
        mouse_move(b,tiny);await process_frame
        if not check(q.get("_moved") and is_instance_valid(q.get("_ghost")) and not q.get("_hidden").visible and same_tree(first,owner().call("account_view"),"ghost"),"GHOST_NO_WRITE"): return
        if not check(await screenshot("V42_Queue_Ghost"),"GHOST_CAPTURE"): return
        if not check(q.get("_moved") and is_instance_valid(q.get("_ghost")),"GHOST_STILL_PRESENT"): return
        mouse_move(a,b);mouse_button(a,false);await process_frame
        if not check(q_clean(q) and q_slots(q,initial) and same_tree(first,owner().call("account_view"),"same_slot"),"SAME_SLOT_RESTORE"): return
        mouse_button(a,true);mouse_move(b,a);q.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT);mouse_button(b,false);await process_frame
        if not check(q_clean(q) and q_slots(q,initial) and same_tree(first,owner().call("account_view"),"focus"),"FOCUS_CANCEL"): return
        var outside: Vector2=q.get_global_transform_with_canvas()*Vector2(620,10)
        mouse_button(a,true);mouse_move(outside,a);mouse_button(outside,false);await process_frame
        if not check(q_clean(q) and q_slots(q,initial) and same_tree(first,owner().call("account_view"),"outside"),"OUTSIDE_RESTORE"): return
        move_drag(q,0,3);await process_frame
        if not check(qproof(q,43,[0,0,902,901,0,0]),"V43_EMPTY_MOVE"): return
        if not check(q.call("report")["receipt"]["event_intents"]==["Event_Form_Changed"],"V43_EVENT"): return
        if not check(await screenshot("V43_Queue_Move"),"V43_CAPTURE"): return
        move_drag(q,3,2);await process_frame
        if not check(qproof(q,44,[0,0,901,902,0,0]),"V44_OCCUPIED_SWAP"): return
        if not check(await screenshot("V44_Queue_Swap"),"V44_CAPTURE"): return
        move_drag(q,3,0);await process_frame
        if not check(qproof(q,45,[902,0,901,0,0,0]),"V45_REORDER"): return
    else:
        if not check(qproof(q,45,[902,0,901,0,0,0]),"V45_REOPEN"): return
    var stable: Dictionary=owner().call("account_view")
    if not check(tap(q,"idBtnFriend"),"SUPPORT_SWITCH"): return
    await process_frame
    if not check(q.call("report")["form_id"]==8 and q_slots(q,[904,0,0,0,0,0]) and disabled(q.call("_cell",0),"idTap"),"SUPPORT_READONLY"): return
    move_drag(q,0,2);await process_frame
    if not check(same_tree(stable,owner().call("account_view"),"support"),"SUPPORT_NO_WRITE"): return
    if not check(tap(q,"idBtnMain"),"MAIN_SWITCH"): return
    await process_frame
    if not check(q_slots(q,[902,0,901,0,0,0]) and same_tree(stable,owner().call("account_view"),"main_switch"),"MAIN_RETAINED"): return
    if not check(await screenshot("V45_Queue_"+mode),"FINAL_QUEUE_CAPTURE"): return
    if not check(tap(p,"idClose"),"QUEUE_BACK"): return
    await create_timer(0.3).timeout;await process_frame
    if not check(not is_instance_valid(queue_page(p)) and p.call("report")["display_ids"]==[902,901,0,0,0,904] and p.call("report")["token"]==stable["token"],"FORMMAIN_REFRESH"): return
    if not check(select_member(p,1,901) and owns(901,0,702) and stats_match(p,901) and p.call("_gesture_available"),"EQUIPMENT_RETAINED"): return
    if not check(await screenshot("V45_FormMain_"+mode),"FINAL_FORMMAIN_CAPTURE"): return
    if not check(same_tree(stable,owner().call("account_view"),"account_final") and input_fence.seen==sent,"ACCOUNT_UNCHANGED"): return
    if not check(tap(p,"idClose"),"NATIVE_CLOSE"): return
    await process_frame
    if not check(not is_instance_valid(page()) and main.call("detach_a5_test_ui"),"OWNER_RELEASE"): return
    print("A12O11A11_INPUT "+JSON.stringify({"sent":sent,"seen":input_fence.seen,"blocked":input_fence.blocked,"focus_out":input_fence.focus_out}))
    print("A12O11A11_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14");finish(0)
