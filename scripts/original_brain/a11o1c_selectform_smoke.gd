extends SceneTree
var checks: int=0
func _initialize() -> void:
    create_timer(65).timeout.connect(func(): push_error("A11O1C_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func check(ok: bool,tag: String) -> bool:
    if not ok: push_error("A11O1C_CHECK_FAIL "+tag); quit(2); return false
    checks+=1; print("A11O1C_CHECK_PASS "+tag); return true
func shot(label: String) -> bool:
    var d: String=OS.get_environment("JN_A11O1C_CAPTURE_DIR")
    if d.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(d.path_join(label+".png"))==OK
func shell_state(main: Node) -> Dictionary:
    var state: Dictionary={}
    for n in main.get_children():
        if not n is CanvasItem: continue
        var role: String=main.call("_a11o1bb_shell_role",n)
        if not role.is_empty(): state[n.get_instance_id()]={"visible":n.visible,"z":n.z_index,"role":role}
    return state
func _run() -> void:
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    entry.pressed.emit(); await process_frame
    var prior: Control=main.get("native_page_layer") as Control
    var panel: Control=prior.get_node("UIFormMain") as Control
    var shell_before: Dictionary=shell_state(main)
    var queue_btn: BaseButton=panel.get_node("idListBtn") as BaseButton
    var back: BaseButton=panel.get_node("idClose") as BaseButton
    if not check(not queue_btn.disabled and queue_btn.visible,"ORIGINAL_QUEUE_ENTRY"): return
    queue_btn.pressed.emit(); await create_timer(0.27).timeout; await process_frame
    var q: Control=panel.get_node("idSelectSpr/idPage_1") as Control
    var body: Control=q.get_node("UISelectForm") as Control
    if not check(q.call("report")["scope"]=="FORMATION_UNAVAILABLE" and q.call("report")["selected"]==-1 and not (body.get_node("idDecoration") as Control).visible and (body.get_node("xxx/idForm1/idTap") as BaseButton).disabled,"UNKNOWN_NOT_EMPTY_FIXTURE"): return
    if not check(q.position==Vector2(0,50) and (panel.get_node("idEquipUp") as Control).position.x==-640.0 and (panel.get_node("idEquipContent") as Control).position.x==-640.0 and not queue_btn.visible,"SOURCE_SLIDE_640_AND_HEADER"): return
    back.pressed.emit(); await create_timer(0.27).timeout; await process_frame
    if not check(panel.get_node_or_null("idSelectSpr")==null and queue_btn.visible and shell_state(main)==shell_before,"RETURN_SCOPE_RESTORED"): return
    var a: Dictionary={"instance_id":90001,"card_id":156502004,"level":5,"gear":{0:{"id":221111001,"instance_id":99001,"level":1,"enchant":0}}}
    var b: Dictionary={"instance_id":90002,"card_id":121101001,"level":1,"gear":{}}
    var forms: Dictionary={0:[a,null,b,null,null,null],1:[a,b,null,null,null,null],8:[null,null,null,null,null,null],9:[null,null,null,null,null,null]}
    var frozen: Dictionary=forms.duplicate(true)
    if not prior.call("bind_fixture",[a,b],5): quit(2); return
    if not prior.call("set_queue_fixture",forms,8): quit(2); return
    queue_btn.pressed.emit(); await create_timer(0.27).timeout; await process_frame
    q=panel.get_node("idSelectSpr/idPage_1") as Control; body=q.get_node("UISelectForm") as Control
    var board: Control=body.get_node("xxx") as Control
    var rc: Dictionary=q.call("report")
    print("A11O1C_QUEUE_REPORT "+JSON.stringify(rc))
    if not check(rc["missing"].is_empty() and rc["selected"]==90001 and not (board.get_node("idForm2") as Control).visible and board.get_node("idForm1").get_meta("cocos_center")==Vector2(-103,238),"ATTACK_SOURCE_CENTERS_AND_SELECTED"): return
    var crop: TextureRect=board.get_node("idForm1/idHeadImg") as TextureRect
    if not check(crop.texture is AtlasTexture and (crop.texture as AtlasTexture).region.size==Vector2(180,260) and crop.size.is_equal_approx(Vector2(180,260)*0.74) and board.get_node_or_null("idForm1/idSelect")!=null,"SOURCE_SCENE_ZERO_PORTRAIT_AND_SELECTION"): return
    if not await shot("SelectForm_attack"): quit(2); return
    (panel.get_node("idDef") as BaseButton).pressed.emit(); await process_frame
    board=body.get_node("xxx") as Control
    if not check(q.call("report")["form_id"]==1 and not (board.get_node("idForm5") as Control).visible and board.get_node("idForm2").get_meta("cocos_center")==Vector2(0,172),"DEFENSE_SOURCE_CENTERS"): return
    (board.get_node("idForm2/idTap") as BaseButton).pressed.emit(); await process_frame
    if not check(q.call("report")["selected"]==90002 and not (body.get_node("idDecoration") as Control).visible,"SELECT_INSTANCE_SETTINGS_HIDE_DECOR"): return
    if not await shot("SelectForm_defense"): quit(2); return
    (body.get_node("idBtnFriend") as BaseButton).pressed.emit(); await process_frame
    board=body.get_node("xxx") as Control
    var locks: bool=true
    for i in range(6): locks=locks and (board.get_node("idForm"+str(i+1)+"/idOpenLevel").text==str((i+3)*10)+"级解锁")
    if not check(q.call("report")["form_id"]==9 and q.call("report")["missing"].is_empty() and locks and panel.get_node_or_null("idAttack")==null,"SUPPORT_SOURCE_LOCKS_AND_NO_MAIN_TAB"): return
    if not await shot("SelectForm_support"): quit(2); return
    (body.get_node("idBtnMain") as BaseButton).pressed.emit(); await process_frame
    if not check(q.call("report")["form_id"]==1 and forms==frozen,"SUPPORT_RETURN_NO_MUTATION"): return
    back.pressed.emit(); await create_timer(0.27).timeout; await process_frame
    if not check(shell_state(main)==shell_before and prior.call("report")["gameplay_authorized"]==false and (panel.get_node("idEquipContent") as Control).position.x==0.0,"RETURN_MAIN_SLIDE_NO_WRITE"): return
    if not check(main.call("_open_a11o1c_formtabs_preview",forms,5,0,8),"EXPLICIT_FORMTABS_CONTEXT"): return
    var tabs: Control=prior.get_node("NativePage_FormTabs_A11O1C") as Control
    var host: Control=tabs.get_node("UIFormTabs") as Control
    body=host.get_node("idDescView/idPage_1") as Control
    (body.get_node("xxx/idForm1/idTap") as BaseButton).pressed.emit(); await process_frame
    var eq: BaseButton=body.get_node("idDecoration/idBtnEquip") as BaseButton
    if not check(eq.is_visible_in_tree() and not eq.disabled and (body.get_node("idSelectForm") as BaseButton).disabled and tabs.call("report")["missing"].is_empty(),"BATTLE_MODE_SOURCE_EQUIP_AND_FENCES"): return
    if not await shot("SelectForm_battle_context"): quit(2); return
    eq.pressed.emit(); await process_frame; await process_frame
    var wear: Control=tabs.get_node_or_null("NativePage_FormBattle_A11O1B") as Control
    if not check(wear!=null and wear.call("report")["selected"]==90001 and wear.call("report")["form_id"]==0 and not host.visible and main.get("_a11o1bb_shell_owner")==tabs and wear.call("report")["missing"].is_empty(),"SELECTFORM_EQUIP_INSTANCE_AND_FORM_CONTEXT"): return
    if not await shot("SelectForm_to_wearing"): quit(2); return
    (wear.get_node("UIFormBattle/idClose") as BaseButton).pressed.emit(); await process_frame; await process_frame
    if not check(host.visible and tabs.call("report")["selected"]==90001 and tabs.get_node_or_null("NativePage_FormBattle_A11O1B")==null and main.get("_a11o1bb_shell_owner")==tabs,"WEARING_RETURN_TO_EXACT_QUEUE"): return
    (host.get_node("idClose") as BaseButton).pressed.emit(); await process_frame; await process_frame
    if not check(panel.visible and shell_state(main)==shell_before and forms==frozen and main.get("_a11o1bb_shell_owner")==null,"FORMTABS_CLOSE_RESTORES_SHELL"): return
    main.queue_free(); await process_frame; await process_frame
    print("A11O1C_SELECTFORM_SMOKE_PASS checks=16 master_blocked=14"); quit(0)
