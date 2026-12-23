extends SceneTree
const FormalMain=preload("res://scripts/main.gd")
const Store=preload("res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd")
const Replay=preload("res://scripts/original_brain/original_equipment_resource_replay_stage87b.gd")
const Catalog=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const ENHANCE_PATH="UIFabaoEnhanceBody/idContent/"
var total: int=0
var done: bool=false
func _initialize() -> void:
    create_timer(180.0).timeout.connect(_watchdog)
    call_deferred("_run")
func _watchdog() -> void:
    if not done:
        push_error("A11O9FEC_CHECK_FAIL WATCHDOG")
        quit(3)
func check(ok: bool,tag: String,detail: Variant=null) -> bool:
    if not ok:
        done=true
        push_error("A11O9FEC_CHECK_FAIL "+tag+" "+JSON.stringify(detail))
        quit(2)
        return false
    total+=1
    print("A11O9FEC_CHECK_PASS "+tag)
    return true
func same(a: Variant,b: Variant) -> bool:
    return bool(Store.new().call("_same",a,b))
func tap(node: Node,path: String) -> bool:
    if not is_instance_valid(node): return false
    var b: BaseButton=node.get_node_or_null(path) as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit()
    return true
func cell(page: Control,iid: int) -> Control:
    return page.find_child("FabaoInstance_"+str(iid),true,false) as Control if is_instance_valid(page) else null
func page_of(main: Node) -> Control:
    return main.get("native_page_layer") as Control
func pending(main: Node) -> Dictionary:
    return main.call("o8b_pending_request")
func answer(main: Node,t: Dictionary,code: int,body: Variant=null) -> Dictionary:
    return main.call("o8b_accept_isolated_response",str(t.get("ticket","")),int(t.get("request_code",0)),122,code,body)
func current(path: String) -> Dictionary:
    var r: RefCounted=Store.new()
    if not r.call("attach",path): return {}
    return r.call("load_latest")
func iid_at(page: Control,slot: int) -> int:
    if not is_instance_valid(page): return -1
    var card: Dictionary=page.call("_wearing_card")
    return int(card.get("gear",{}).get(slot,{}).get("instance_id",-1))
func candidate_of(page: Control) -> Control:
    return page.get("_wearing_page") as Control
func candidate_click(v: Control,iid: int) -> bool:
    if not is_instance_valid(v): return false
    var cell_node: Control=v.get("cells").get(iid) as Control
    return tap(cell_node,"idItemPutUpBtn")
func bcenter(page: Control,slot: int) -> Vector2:
    var cell_node: Control=page.call("_gesture_cell",slot)
    return cell_node.get_global_transform_with_canvas()*(cell_node.size*0.5)
func bmouse(point: Vector2,down: bool) -> void:
    var e:=InputEventMouseButton.new(); e.button_index=MOUSE_BUTTON_LEFT; e.position=point; e.global_position=point; e.pressed=down; e.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
    root.push_input(e,true)
func bdrag(page: Control,src: int,dst: int) -> void:
    var a: Vector2=bcenter(page,src); var b: Vector2=bcenter(page,dst)
    bmouse(a,true)
    var e:=InputEventMouseMotion.new(); e.position=b; e.global_position=b; e.button_mask=MOUSE_BUTTON_MASK_LEFT
    root.push_input(e,true); bmouse(b,false)
func unload_button(page: Control) -> BaseButton:
    return (page.get("_cover") as Control).find_child("idFabaoEquip",true,false) as BaseButton
func ticket_matches(t: Dictionary,step: Dictionary,g: int) -> bool:
    var w: Dictionary=step["wire"]
    return t.get("request_code")==w["request_code"] and t.get("generation")==g and t.get("dest")==122 and same(t.get("packet"),w["packet"])
func committed(r: Dictionary,step: Dictionary,g: int,path: String) -> bool:
    return r.get("ok",false) and r.get("published",false) and r.get("generation")==g and same(r.get("state"),step["state"]) and same(r.get("event_intents"),step["events"]) and same(current(path).get("state"),step["state"])
func roster_ok(main: Node,path: String) -> bool:
    var bridge: RefCounted=main.get("_fe_bridge")
    var view: Dictionary=bridge.call("read_state")
    var latest: Dictionary=current(path)
    if not view.get("ok",false) or not latest.get("ok",false): return false
    var rows: Array=view["roster"]
    var cards: Array=latest["state"]["cards"]
    if rows.size()!=1 or cards.size()!=2 or view["generation"]!=latest["generation"] or view["token"]!=latest["token"]: return false
    for i in range(rows.size()):
        var c: Dictionary=cards[i]
        var r: Dictionary=rows[i]
        if r["instance_id"]!=int(c["m_card_inst_id"]) or r["card_id"]!=int(c["m_card_id"]) or r["level"]!=int(c["m_level"]) or r["gear"].size()!=c["m_slots"].size(): return false
        for sl in c["m_slots"]:
            var g: Dictionary=sl["m_fabao"]
            var expected: Dictionary={"id":int(g["m_fabao_id"]),"instance_id":int(g["m_fabao_inst_id"]),"level":int(g["m_level"]),"enchant":int(g.get("m_enchant_level",-1))}
            if not same(r["gear"].get(int(sl["m_slot_idx"])),expected): return false
    return true
func _run() -> void:
    var mode: String=OS.get_environment("JN_O9FEC_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_fd")
    var c: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O9FEC_PLAN")))
    if not check(c is Dictionary and mode in ["COMMIT","REOPEN"],"PLAN"): return
    var steps: Array=c["steps"]
    if mode=="COMMIT":
        var writer: RefCounted=Store.new()
        if not check(writer.call("attach",path) and writer.call("acquire") and writer.call("genesis",c["initial"]).get("ok",false) and writer.call("release"),"GENESIS"): return
    var main: Node=load("res://Main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not check(entry!=null and main.get_script()==FormalMain and main.get("_fe_bridge")==null and main.get("_o8b_gate")==null,"DEFAULT_UNBOUND"): return
    OS.set_environment("JN_O9FE_EXPLICIT_TEST","0")
    if not check(not main.call("bind_o9fe_test_account",path),"OPT_IN_REQUIRED"): return
    OS.set_environment("JN_O9FE_EXPLICIT_TEST","1")
    if mode=="COMMIT":
        OS.set_environment("JN_O9FEC_EXPLICIT_FORM","0")
        if not check(main.call("bind_o9fe_test_account",path) and not main.get("_fe_bridge").call("form_enabled"),"OLD_SCOPE_DEFAULT"): return
        entry.pressed.emit(); await process_frame
        if not check(not is_instance_valid(page_of(main)) and main.call("detach_o9fe_test_account"),"OLD_FORM_ENTRY_BLOCKED"): return
    OS.set_environment("JN_O9FEC_EXPLICIT_FORM","1")
    if not check(main.call("bind_o9fe_test_account",path) and main.get("_fe_bridge").call("form_enabled") and main.get("_o7d_writer")==null and main.get("_o8b_gate")==null,"EXCLUSIVE_FORM_BIND"): return
    if not check(roster_ok(main,path),"ROSTER_FROM_FORM_ZERO"): return
    entry.pressed.emit(); await process_frame
    var page: Control=page_of(main)
    if mode=="REOPEN":
        if not check(is_instance_valid(page) and page.get_meta("o7c_generation",0)==5 and iid_at(page,0)==-1 and iid_at(page,2)==102 and pending(main).is_empty() and same(current(path).get("state"),steps[3]["state"]),"REOPEN_EXACT"): return
    else:
        if not check(is_instance_valid(page) and page.get_meta("o7c_generation",0)==1 and iid_at(page,0)==101 and iid_at(page,2)==-1,"FORMAL_ENTRY"): return
        var slot: Control=page.call("_gesture_cell",2)
        if not check(tap(slot,"idWearingTap"),"CANDIDATE_ENTRY"): return
        await process_frame
        var v: Control=candidate_of(page)
        var blocked_click: bool=candidate_click(v,102)
        var blocked_intent: Dictionary=v.get("last_intent") if is_instance_valid(v) else {}
        print("A11O9FEC1_DUPLICATE_WITNESS "+JSON.stringify(blocked_intent))
        if not check(blocked_click and blocked_intent.get("status")=="无法穿戴相同装备" and blocked_intent.get("packet",{})=={} and pending(main).is_empty() and same(current(path).get("state"),c["initial"]) and iid_at(page,0)==101 and iid_at(page,2)==-1,"DUPLICATE_CONFIG_DENIED",blocked_intent): return
        var back: BaseButton=v.find_child("idWinClose",true,false) as BaseButton
        var back_ok: bool=back!=null and not back.disabled
        if back_ok: back.pressed.emit()
        await process_frame; await process_frame
        if not check(back_ok and not is_instance_valid(v) and pending(main).is_empty(),"DENIED_CANDIDATE_CLOSE"): return
        slot=page.call("_gesture_cell",0)
        if not check(tap(slot,"idWearingTap"),"REPLACEMENT_CANDIDATE_ENTRY"): return
        await process_frame
        v=candidate_of(page)
        if not check(candidate_click(v,102),"CANDIDATE_BUTTON"): return
        var t: Dictionary=pending(main)
        print("A11O9FEC1_REPLACEMENT_WITNESS "+JSON.stringify({"intent":v.get("last_intent") if is_instance_valid(v) else {},"pending":t,"last":main.get("_o8b_last")}))
        if not check(ticket_matches(t,steps[0],1) and same(current(path).get("state"),c["initial"]) and iid_at(page,0)==101 and iid_at(page,2)==-1,"WEAR_PENDING",t): return
        if not check(candidate_click(v,102) and same(pending(main),t),"DOUBLE_CLICK_DENIED"): return
        var bad: Dictionary=main.call("o8b_accept_isolated_response","wrong-ticket",1056,122,1)
        if not check(not bad.get("ok",false) and same(pending(main),t) and same(current(path).get("state"),c["initial"]),"WRONG_TICKET_DENIED"): return
        bad=answer(main,t,1,{"m_money":999999})
        if not check(not bad.get("ok",false) and same(pending(main),t) and same(current(path).get("state"),c["initial"]),"MOVE_BODY_DENIED"): return
        var r: Dictionary=answer(main,t,1)
        await process_frame; await process_frame
        if not check(committed(r,steps[0],2,path) and page_of(main)==page and not is_instance_valid(v) and iid_at(page,0)==102 and iid_at(page,2)==-1 and pending(main).is_empty(),"WEAR_REFRESH",r): return
        if not check(not answer(main,t,1).get("ok",false) and current(path).get("generation")==2,"WEAR_DUPLICATE_DENIED"): return
        var btn: BaseButton=unload_button(page)
        if not check(btn!=null and not btn.disabled,"UNLOAD_ENTRY"): return
        btn.pressed.emit(); await process_frame
        var modal: Control=page.get("_unload_modal") as Control
        if not check(tap(modal,"idLayer/idCloseBtn") and pending(main).is_empty() and iid_at(page,0)==102 and iid_at(page,2)==-1,"UNLOAD_CANCEL"): return
        await process_frame
        btn.pressed.emit(); await process_frame
        modal=page.get("_unload_modal") as Control
        if not check(tap(modal,"idLayer/idOk"),"UNLOAD_CONFIRM"): return
        t=pending(main)
        if not check(ticket_matches(t,steps[1],2) and same(current(path).get("state"),steps[0]["state"]),"UNLOAD_PENDING",t): return
        r=answer(main,t,1); await process_frame; await process_frame
        if not check(committed(r,steps[1],3,path) and page_of(main)==page and page.call("_wearing_card")["gear"].is_empty(),"UNLOAD_REFRESH",r): return
        slot=page.call("_gesture_cell",0)
        if not check(tap(slot,"idWearingTap"),"SECOND_CANDIDATE"): return
        await process_frame
        v=candidate_of(page)
        if not check(candidate_click(v,102),"SECOND_BUTTON"): return
        t=pending(main)
        if not check(ticket_matches(t,steps[2],3),"SECOND_PENDING",t): return
        page.emit_signal("close_requested"); await process_frame; await process_frame
        if not check(not is_instance_valid(page) and same(pending(main),t) and not main.call("detach_o9fe_test_account"),"CLOSE_PRESERVES_REQUEST"): return
        r=answer(main,t,1)
        if not check(committed(r,steps[2],4,path) and pending(main).is_empty(),"LATE_WEAR_COMMIT",r): return
        entry.pressed.emit(); await process_frame
        page=page_of(main)
        if not check(is_instance_valid(page) and iid_at(page,0)==102 and iid_at(page,2)==-1 and page.get_meta("o7c_generation",0)==4,"REENTRY_CURRENT_STATE"): return
        bdrag(page,0,2); await process_frame
        t=pending(main)
        if not check(ticket_matches(t,steps[3],4) and iid_at(page,0)==102 and same(current(path).get("state"),steps[2]["state"]),"DRAG_PENDING",t): return
        r=answer(main,t,1); await process_frame; await process_frame
        if not check(committed(r,steps[3],5,path) and page_of(main)==page and iid_at(page,0)==-1 and iid_at(page,2)==102 and pending(main).is_empty(),"DRAG_REFRESH",r): return
        if not check(roster_ok(main,path) and not answer(main,t,1).get("ok",false) and current(path).get("generation")==5,"FINAL_ROSTER_AND_DUPLICATE"): return
    page.emit_signal("close_requested"); await process_frame; await process_frame
    if not check(main.call("detach_o9fe_test_account") and main.get("_fe_bridge")==null and main.get("_o7c_session")==null and main.get("_o8b_gate")==null,"DETACH_RELEASE"): return
    main.queue_free(); await process_frame; await process_frame
    done=true
    print("A11O9FEC_PASS mode="+mode+" checks="+str(total)+" master_blocked=14")
    quit(0)
