extends SceneTree
var checks: int=0
func _initialize() -> void:
    create_timer(100).timeout.connect(func(): push_error("A11O3A_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func check(ok: bool,tag: String) -> bool:
    if not ok: push_error("A11O3A_CHECK_FAIL "+tag); quit(2); return false
    checks+=1; print("A11O3A_CHECK_PASS "+tag); return true
func shot(label: String) -> bool:
    var d: String=OS.get_environment("JN_A11O3A_CAPTURE_DIR")
    if d.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(d.path_join(label+".png"))==OK
func view(p: Control) -> Control:
    return p.get_node_or_null("NativePage_WearingResearch_A11O3A") as Control
func tap(n: Node,path: String) -> bool:
    var b: BaseButton=n.get_node_or_null(path) as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit(); return true
func shell(main: Node) -> Dictionary:
    var result: Dictionary={}
    for item in main.get_children():
        if item is CanvasItem and not str(main.call("_a11o1bb_shell_role",item)).is_empty(): result[str(item.get_instance_id())]=[item.visible,item.z_index]
    return result
func _run() -> void:
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var harbor: Dictionary=shell(main)
    (main.get("button_nodes").get("idZhenXing") as BaseButton).pressed.emit(); await process_frame
    var page: Control=main.get("native_page_layer") as Control
    if not check(not page.call("_open_wearing_candidates",1) and view(page)==null,"UNKNOWN_INVENTORY_FENCED"): return
    var fixture: Array=[{"instance_id":90001,"card_id":156502004,"level":30,"gear":{0:{"id":221111001,"instance_id":99001,"level":1,"enchant":0}}},{"instance_id":90002,"card_id":121101001,"level":1,"gear":{0:{"id":231111001,"instance_id":99003,"level":1,"enchant":0}}}]
    var inv: Array=[{"id":221111001,"instance_id":99001,"level":1,"host":90001,"slot":0},{"id":231111001,"instance_id":99003,"level":1,"host":90002,"slot":0}]
    var frozen: Array=fixture.duplicate(true); var frozen_inv: Array=inv.duplicate(true)
    if not check(page.call("bind_fixture",fixture,30) and page.call("bind_wearing_inventory_fixture",inv),"DETACHED_COMPLETE_INVENTORY"): return
    var prior: Dictionary=shell(main); var slot: int=1
    var cell: Control=page.call("_gesture_cell",slot) as Control
    if not check(page.call("wearing_route_preview",slot)=="RESEARCH_LIST" and cell!=null and tap(cell,"idWearingTap") and view(page)!=null and not (page.get("_panel") as Control).visible,"REAL_EMPTY_SLOT_ENTRY"): return
    var v: Control=view(page); var r: Dictionary=v.call("report"); var kind: String=str(page.call("_wearing_card")["slots"][slot]["type"])
    var expected: int=int({"jp":10,"fj":8,"gr":6,"yl":10,"hd":6,"dd":8}.get(kind,0))
    var ids: Array=r["ids"]
    if not check(expected>0 and ids.size()==expected and r["kind"]==kind and r["slot"]==slot and r["card"]==90001 and r["mode"]=="SOURCE_SLOT_RESEARCH" and not r["gameplay_authorized"],"SOURCE_TYPE_AND_CARD_CONTEXT"): return
    var panel: Control=v.get_node("UIFabaoList") as Control; var bar: Control=panel.get_node("idFilterNode") as Control; var scroll: Control=panel.get_node("idView") as Control
    if not check((panel.get_node("idMainTitle") as Label).text=="研 制" and panel.get_node_or_null("idLayer")==null and bar.position.y==27 and scroll.position.y==78 and scroll.size.y==714 and not bar.get_meta("source_touch_enabled") and not (panel.get_node("idBottom") as Control).visible,"SOURCE_DEFAULT_GEOMETRY_AND_FILTER_LOCK"): return
    var cells: Dictionary=v.get("cells"); var fid: int=int(ids.back()); var row: Control=cells[fid] as Control
    if not check(row.get_node_or_null("idItemPutUpBtn")==null and row.get_node_or_null("idSprite/idDetailTap")==null and (row.get_node("idRecipeTap") as BaseButton).disabled and (row.get_node("idCreateNotEnough") as Label).text=="未核验" and not v.call("open_recipe",fid) and not v.call("open_recipe",1),"UNKNOWN_STOCK_AND_FOREIGN_RECIPE_FENCES"): return
    var nav: Array=v.get("_nav_snapshot"); var nav_ok: bool=not nav.is_empty()
    for n in nav:
        if not is_instance_valid(n["node"]) or n["node"].z_index!=n["raised"]: nav_ok=false
    if not check(nav_ok and not page.call("_open_wearing_candidates",slot),"NAV_SCOPE_AND_ONE_OVERLAY"): return
    await process_frame
    if not await shot("SlotResearch_unknown"): quit(2); return
    var port: RefCounted=v.get("_recipes"); var recipe: Dictionary=port.call("recipe",fid); var stock: Dictionary={}
    for m in recipe["materials"]: stock[str(int(m["item_id"]))]=int(m["num"])
    var frozen_stock: Dictionary=stock.duplicate(true)
    if not check(v.call("bind_research_stock_fixture",10000,stock) and v.call("report")["ids"][0]==fid and v.call("report")["stock_known"],"READY_RECIPE_SOURCE_WEIGHT"): return
    cells=v.get("cells"); row=cells[fid] as Control
    if not check((row.get_node("idCreateNotEnough") as Label).text=="可研制" and not (row.get_node("idRecipeTap") as BaseButton).disabled and float(v.call("source_research_weight",recipe["config"],3))>float(v.call("source_research_weight",recipe["config"],4))+1499.0,"READY_LABEL_AND_WEIGHT_DELTA"): return
    await process_frame
    if not await shot("SlotResearch_ready"): quit(2); return
    if not check(tap(row,"idRecipeTap") and is_instance_valid(v.get("_route_child")) and not panel.visible,"CERTIFIED_FIVE_SLOT_DETAIL_ROUTE"): return
    var detail: Control=v.get("_route_child") as Control
    if not check(detail.call("report")["id"]==fid and detail.get("bound")["materials"].size()==5 and not detail.call("report")["gameplay_authorized"] and not v.call("open_recipe",fid),"DETAIL_ID_AND_TRANSACTION_FENCE"): return
    await process_frame
    if not await shot("SlotResearch_detail"): quit(2); return
    var report: Dictionary=v.call("report")
    if not check(tap(detail,"idWinClose") and v.get("_route_child")==null and panel.visible and v.call("report")==report and tap(v,"UIFabaoList/idWinClose") and view(page)==null and (page.get("_panel") as Control).visible and shell(main)==prior,"EXACT_LIST_AND_MAIN_RETURN"): return
    await process_frame
    if not check(main.call("_open_a11o1b_formbattle_preview",fixture,30,90001,0),"INDEPENDENT_HOST_CONTEXT"): return
    await process_frame; await process_frame
    var battle: Control=page.get_node_or_null("NativePage_FormBattle_A11O1B") as Control
    if not check(battle!=null and battle.call("bind_wearing_inventory_fixture",inv) and battle.call("_open_wearing_candidates",slot) and view(battle)!=null and view(battle).call("report")["kind"]==kind,"INDEPENDENT_RESEARCH_ROUTE"): return
    v=view(battle); await process_frame
    if not await shot("SlotResearch_battle"): quit(2); return
    v.call("close_page"); await process_frame
    if not check(battle.call("wearing_route_preview",3)=="RESEARCH_LIST" and battle.call("_open_wearing_candidates",3) and view(battle)!=null and view(battle).call("report")["ids"].is_empty() and view(battle).get_node_or_null("UIFabaoList/idView/idChildView2")!=null,"ASSISTANT_EMPTY_SOURCE_NO_FAKE_RECIPES"): return
    v=view(battle); await process_frame
    if not await shot("SlotResearch_assistant_empty"): quit(2); return
    v.call("close_page"); await process_frame
    if not tap(battle,"UIFormBattle/idClose"): quit(2); return
    await process_frame; await process_frame
    if not page.call("_open_wearing_candidates",slot): quit(2); return
    main.call("_close_native_page"); await process_frame; await process_frame
    if not check(main.get("native_page_layer")==null and shell(main)==harbor and fixture==frozen and inv==frozen_inv and stock==frozen_stock,"OUTER_CLOSE_RESTORES_HARBOR_NO_MUTATION"): return
    main.queue_free(); await process_frame; await process_frame
    print("A11O3A_RESEARCH_ROUTE_SMOKE_PASS checks=16 master_blocked=14"); quit(0)
