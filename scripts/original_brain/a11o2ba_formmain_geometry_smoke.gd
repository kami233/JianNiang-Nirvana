extends SceneTree
var checks: int=0
func _initialize() -> void:
    create_timer(80).timeout.connect(func(): push_error("A11O2BA_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func check(ok: bool,tag: String) -> bool:
    if not ok: push_error("A11O2BA_CHECK_FAIL "+tag); quit(2); return false
    checks+=1; print("A11O2BA_CHECK_PASS "+tag); return true
func shell_state(main: Node) -> Dictionary:
    var state: Dictionary={}
    for n in main.get_children():
        if not n is CanvasItem: continue
        var role: String=main.call("_a11o1bb_shell_role",n)
        if not role.is_empty(): state[n.get_instance_id()]={"visible":n.visible,"z":n.z_index,"role":role}
    return state
func shot(label: String) -> bool:
    var d: String=OS.get_environment("JN_A11O2BA_CAPTURE_DIR")
    if d.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(d.path_join(label+".png"))==OK
func _run() -> void:
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var initial: Dictionary=shell_state(main)
    var entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    entry.pressed.emit(); await process_frame
    var page: Control=main.get("native_page_layer") as Control
    var panel: Control=page.get_node("UIFormMain") as Control
    var active: Dictionary=shell_state(main); var ok: bool=initial.size()==active.size(); var primary: int=0; var hidden: int=0
    for id in initial:
        if not active.has(id): ok=false; continue
        var a: Dictionary=initial[id]; var b: Dictionary=active[id]
        if a["role"]=="primary":
            primary+=1; ok=ok and b["visible"]==a["visible"] and int(b["z"])==300+int(a["z"])
        else:
            hidden+=1; ok=ok and not b["visible"] and b["z"]==a["z"]
    print("A11O2BA_MAIN_SHELL "+JSON.stringify({"primary":primary,"hidden":hidden,"scope_ok":ok}))
    if not check(ok and primary>=5 and hidden>=11 and main.get("_a11o2ba_formmain_owner")==page,"FORMMAIN_SOURCE_SHELL_SCOPE"): return
    var fixture: Array=[{"instance_id":90001,"card_id":156502004,"level":30,"gear":{0:{"id":221111001,"instance_id":99001,"level":1,"enchant":0}}},{"instance_id":90002,"card_id":121101001,"level":1,"gear":{}}]
    var frozen: Array=fixture.duplicate(true)
    if not check(page.call("bind_fixture",fixture,30),"DETACHED_FIXTURE"): return
    await process_frame; await process_frame
    var roster: ScrollContainer=panel.get_node("idEquipUp/idTitleView") as ScrollContainer
    var cells: Control=roster.get_node("idTitleCells") as Control
    if not check(roster.position==Vector2(90,3) and roster.size.is_equal_approx(Vector2(441.6,110)) and roster.get_global_rect().position.y==37.0 and cells.get_node("FormCell_0").size==Vector2(110,110),"SOURCE_ROSTER_RECT"): return
    var cell: Control=cells.get_node("FormCell_0") as Control
    var badge: TextureRect=cell.get_node_or_null("idFriendType") as TextureRect
    var selected: Control=cell.get_node_or_null("idSelect") as Control
    if not check(badge!=null and badge.texture!=null and badge.texture.resource_path.ends_with("/zhuli.png") and badge.position+badge.size*0.5==Vector2(90,87) and selected!=null and selected.get_index()>badge.get_index() and cells.get_node("FormCell_2").get_node_or_null("idFriendType")==null and cells.get_node("FormCell_2").get_node_or_null("idFormType")==null,"SOURCE_OCCUPIED_MAIN_EMPTY_AND_SELECTION"): return
    var full: Array=fixture.duplicate(true)
    for i in range(2,6):
        var row: Dictionary=fixture[1].duplicate(true); row["instance_id"]=90001+i; full.append(row)
    if not page.call("bind_fixture",full,30): push_error("A11O2BA_CHECK_FAIL FULL_FIXTURE"); quit(2); return
    await process_frame; await process_frame
    var support: TextureRect=cells.get_node_or_null("FormCell_5/idFormType") as TextureRect
    if not check(support!=null and support.texture!=null and support.texture.resource_path.ends_with("/zhiyuan.png") and support.position+support.size*0.5==Vector2(90,87) and page.call("report")["missing"].is_empty(),"SOURCE_SUPPORT_BADGE"): return
    if not await shot("FormMain_roster_aligned"): quit(2); return
    roster.scroll_horizontal=220; await process_frame
    if not await shot("FormMain_roster_support"): quit(2); return
    if not page.call("bind_fixture",fixture,30): quit(2); return
    await process_frame
    (panel.get_node("idListBtn") as BaseButton).pressed.emit(); await create_timer(0.28).timeout; await process_frame
    if not check(main.get("_a11o1bb_shell_owner")!=null and main.get("_a11o2ba_formmain_owner")==page,"NESTED_QUEUE_SCOPE"): return
    (panel.get_node("idClose") as BaseButton).pressed.emit(); await create_timer(0.28).timeout; await process_frame
    if not check(shell_state(main)==active and main.get("_a11o1bb_shell_owner")==null and roster.position==Vector2(90,3),"QUEUE_RETURN_PRESERVES_MAIN_SCOPE"): return
    (panel.get_node("idClose") as BaseButton).pressed.emit(); await process_frame; await process_frame
    if not check(shell_state(main)==initial and main.get("native_page_layer")==null and main.get("_a11o2ba_formmain_owner")==null and main.get("_a11o2ba_formmain_snapshot").is_empty() and fixture==frozen,"OUTER_CLOSE_RESTORES_HARBOR"): return
    if not await shot("FormMain_return_harbor"): quit(2); return
    main.queue_free(); await process_frame; await process_frame
    print("A11O2BA_FORMMAIN_GEOMETRY_SMOKE_PASS checks=8 master_blocked=14"); quit(0)
