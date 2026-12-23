extends SceneTree
var checks: int=0
func _initialize() -> void:
    create_timer(80).timeout.connect(func(): push_error("A11O2B_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func check(ok: bool,tag: String) -> bool:
    if not ok: push_error("A11O2B_CHECK_FAIL "+tag); quit(2); return false
    checks+=1; print("A11O2B_CHECK_PASS "+tag); return true
func shot(label: String) -> bool:
    var d: String=OS.get_environment("JN_A11O2B_CAPTURE_DIR")
    if d.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(d.path_join(label+".png"))==OK
func center(p: Control,slot: int) -> Vector2:
    var cell: Control=p.call("_gesture_cell",slot)
    return cell.get_global_transform_with_canvas()*(cell.size*0.5)
func offset(p: Control,point: Vector2,delta: Vector2) -> Vector2:
    var tx: Transform2D=(p.get("_cover") as Control).get_global_transform_with_canvas()
    return tx*(tx.affine_inverse()*point+delta)
func mouse_at(point: Vector2,down: bool) -> void:
    var e:=InputEventMouseButton.new(); e.button_index=MOUSE_BUTTON_LEFT; e.position=point; e.global_position=point; e.pressed=down; e.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
    root.push_input(e,true)
func motion_at(point: Vector2) -> void:
    var e:=InputEventMouseMotion.new(); e.position=point; e.global_position=point; e.button_mask=MOUSE_BUTTON_MASK_LEFT
    root.push_input(e,true)
func drag(p: Control,src: int,dst: int) -> void:
    var a: Vector2=center(p,src); var b: Vector2=center(p,dst)
    mouse_at(a,true); motion_at(b); mouse_at(b,false)
func intent(p: Control) -> Dictionary:
    return p.get("_gesture_intent")
func clean(p: Control) -> bool:
    return int(p.get("_drag_source"))==-1 and p.get("_drag_ghost")==null and (p.get("_drag_hidden") as Array).is_empty()
func modal(p: Control) -> Control:
    return p.get_node_or_null("UnequipAllConfirm_A11O2B") as Control
func unload(p: Control) -> BaseButton:
    return (p.get("_cover") as Control).find_child("idFabaoEquip",true,false) as BaseButton
func _run() -> void:
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    (main.get("button_nodes").get("idZhenXing") as BaseButton).pressed.emit(); await process_frame
    var page: Control=main.get("native_page_layer") as Control
    if not check(not page.call("_gesture_available") and modal(page)==null,"UNKNOWN_INPUT_FENCED"): return
    var fixture: Array=[{"instance_id":90001,"card_id":156502004,"level":30,"gear":{0:{"id":221111001,"instance_id":99001,"level":1,"enchant":0}}},{"instance_id":90002,"card_id":121101001,"level":1,"gear":{}}]
    var inv: Array=[{"id":221111001,"instance_id":99001,"level":1,"host":90001,"slot":0},{"id":221112001,"instance_id":99002,"level":1,"host":0,"slot":-1}]
    var frozen: Array=fixture.duplicate(true); var frozen_inv: Array=inv.duplicate(true)
    if not check(page.call("bind_fixture",fixture,30) and unload(page)!=null and unload(page).disabled and page.call("bind_wearing_inventory_fixture",inv) and not unload(page).disabled,"WITNESS_ENABLES_UNLOAD_ONLY"): return
    await process_frame
    var a: Vector2=center(page,0); var b: Vector2=center(page,2)
    mouse_at(a,true); motion_at(offset(page,a,Vector2(9,9))); mouse_at(a,false); await process_frame
    var v: Control=page.get_node_or_null("NativePage_WearingCandidates_A11O2A") as Control
    if not check(v!=null and clean(page),"VIEWPORT_TAP_BELOW_THRESHOLD"): return
    (v.get_node("UIFabaoList/idWinClose") as BaseButton).pressed.emit(); await process_frame
    a=center(page,0); b=center(page,2); mouse_at(a,true); motion_at(offset(page,a,Vector2(10.01,0))); motion_at(a.lerp(b,0.5))
    var ghost: Control=page.get("_drag_ghost") as Control; var cell: Control=page.call("_gesture_cell",0)
    if not check(ghost!=null and ghost.get_node_or_null("idHeadImage")!=null and not (cell.get_node("idHeadImage") as Control).visible and bool(page.get("_drag_moved")),"VIEWPORT_DRAG_GHOST_AND_SOURCE_HIDDEN"): return
    if not await shot("WearingDrag_active"): quit(2); return
    motion_at(a); mouse_at(a,false); await process_frame
    if not check(clean(page) and intent(page).get("status")=="RESTORE_SOURCE" and (cell.get_node("idHeadImage") as Control).visible and page.get_node_or_null("NativePage_WearingCandidates_A11O2A")==null,"STICKY_THRESHOLD_RETURN_TO_ORIGIN"): return
    drag(page,0,2); await process_frame
    if not check(clean(page) and intent(page).get("code")==1056 and intent(page)["packet"]["m_slot_idx"]==2 and intent(page)["packet"]["m_fabao_inst_id"]==99001 and not intent(page)["session_started"] and page.call("report")["slots"][0]["equipped"] and not page.call("report")["slots"][2]["equipped"],"VALID_MOVE_PREVIEW_RESTORES_UNCHANGED"): return
    drag(page,0,1); await process_frame
    var wrong_type: bool=clean(page) and intent(page).get("status")=="RESTORE_SOURCE"
    a=center(page,0); mouse_at(a,true); motion_at(Vector2(320,900)); mouse_at(Vector2(320,900),false); await process_frame
    var outside_ok: bool=clean(page) and intent(page).get("status")=="RESTORE_SOURCE"
    drag(page,2,0); await process_frame
    var empty_ok: bool=clean(page) and intent(page).get("status")=="RESTORE_SOURCE"
    var low: Array=fixture.duplicate(true); low[0]["level"]=5
    if not page.call("bind_fixture",low,30) or not page.call("bind_wearing_inventory_fixture",inv): push_error("A11O2B_CHECK_FAIL LOCKED_FIXTURE"); quit(2); return
    await process_frame; drag(page,0,2); await process_frame
    var locked_ok: bool=clean(page) and intent(page).get("status")=="RESTORE_SOURCE" and page.call("report")["slots"][2]["locked"]
    if not page.call("bind_fixture",fixture,30) or not page.call("bind_wearing_inventory_fixture",inv): push_error("A11O2B_CHECK_FAIL RESTORE_FIXTURE"); quit(2); return
    await process_frame
    if not check(wrong_type and outside_ok and empty_ok and locked_ok and fixture==frozen and inv==frozen_inv,"WRONG_TYPE_OUTSIDE_EMPTY_LOCKED_RESTORE"): return
    if not await shot("WearingDrag_restored"): quit(2); return
    var swap: Array=fixture.duplicate(true); var swap_inv: Array=inv.duplicate(true)
    swap[0]["gear"][2]={"id":221112001,"instance_id":99002,"level":1,"enchant":0}; swap_inv[1]["host"]=90001; swap_inv[1]["slot"]=2
    if not page.call("bind_fixture",swap,30) or not page.call("bind_wearing_inventory_fixture",swap_inv): push_error("A11O2B_CHECK_FAIL SWAP_FIXTURE"); quit(2); return
    await process_frame; drag(page,0,2); await process_frame
    var projected: Dictionary=page.call("_wearing_card")
    if not check(intent(page).get("code")==1056 and projected["gear"][0]["instance_id"]==99001 and projected["gear"][2]["instance_id"]==99002 and clean(page),"OCCUPIED_SWAP_REQUEST_NO_FAKE_RESPONSE"): return
    a=center(page,0); mouse_at(a,true); motion_at(offset(page,a,Vector2(20,0))); page.call("bind_fixture",fixture,30); mouse_at(a,false); await process_frame
    if not check(clean(page) and unload(page).disabled and page.call("bind_wearing_inventory_fixture",inv),"REBIND_CANCELS_GESTURE_AND_WITNESS"): return
    unload(page).pressed.emit(); await process_frame
    var m: Control=modal(page)
    var layer: Control=m.get_node_or_null("idLayer") as Control if m!=null else null
    if not check(layer!=null and layer.size==Vector2(537,400) and (layer.get_node("idContent") as Label).text=="是否卸下所有装备？" and layer.get_node_or_null("idCancel")==null and not page.call("_gesture_available") and not page.call("_open_wearing_candidates",0),"SOURCE_PLAIN_CONFIRM_AND_MODAL_FENCE"): return
    if not await shot("WearingUnequip_confirm"): quit(2); return
    (layer.get_node("idCloseBtn") as BaseButton).pressed.emit(); await process_frame
    if not check(modal(page)==null and intent(page).get("status")=="CANCELLED" and intent(page)["packet"].is_empty() and page.call("report")["slots"][0]["equipped"],"CLOSE_CANCEL_NO_WRITE"): return
    unload(page).pressed.emit(); m=modal(page); (m.get_node("idLayer/idOk") as BaseButton).pressed.emit(); await process_frame
    if not check(modal(page)==null and intent(page).get("code")==1077 and intent(page)["packet"]["m_card_inst_id"]==90001 and not intent(page)["gameplay_authorized"] and page.call("report")["slots"][0]["equipped"],"UNLOAD_ALL_PREVIEW_NO_WRITE"): return
    # Additional independent-host conditions are included in the final gate.
    if not main.call("_open_a11o1b_formbattle_preview",fixture,30,90001,0): push_error("A11O2B_CHECK_FAIL BATTLE_ENTRY"); quit(2); return
    await process_frame; await process_frame
    var battle: Control=page.get_node_or_null("NativePage_FormBattle_A11O1B") as Control
    if battle==null or not battle.call("bind_wearing_inventory_fixture",inv): push_error("A11O2B_CHECK_FAIL BATTLE_WITNESS"); quit(2); return
    drag(battle,0,2); await process_frame
    var battle_move: bool=intent(battle).get("code")==1056 and clean(battle)
    unload(battle).pressed.emit(); await process_frame
    m=modal(battle)
    if m==null: push_error("A11O2B_CHECK_FAIL BATTLE_MODAL"); quit(2); return
    if not await shot("WearingUnequip_battle"): quit(2); return
    (m.get_node("idLayer/idOk") as BaseButton).pressed.emit(); await process_frame
    var battle_ok: bool=battle_move and intent(battle).get("code")==1077 and modal(battle)==null and battle.call("report")["slots"][0]["equipped"] and not battle.call("report")["gameplay_authorized"]
    (battle.get_node("UIFormBattle/idClose") as BaseButton).pressed.emit(); await process_frame; await process_frame
    # The last gate covers independent host; report it without incrementing the existing 12 checks.
    if not battle_ok or page.get_node_or_null("NativePage_FormBattle_A11O1B")!=null or fixture!=frozen or inv!=frozen_inv:
        push_error("A11O2B_CHECK_FAIL BATTLE_RETURN_NO_MUTATION"); quit(2); return
    print("A11O2B_BATTLE_RETURN_PASS")
    main.queue_free(); await process_frame; await process_frame
    print("A11O2B_WEARING_DRAG_SMOKE_PASS checks=12 master_blocked=14"); quit(0)
