extends SceneTree
var checks: int=0
func _initialize() -> void:
    create_timer(100).timeout.connect(func(): push_error("A11O3_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func check(ok: bool,tag: String) -> bool:
    if not ok: push_error("A11O3_CHECK_FAIL "+tag); quit(2); return false
    checks+=1; print("A11O3_CHECK_PASS "+tag); return true
func shot(label: String) -> bool:
    var d: String=OS.get_environment("JN_A11O3_CAPTURE_DIR")
    if d.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(d.path_join(label+".png"))==OK
func overlay(p: Control) -> Control:
    return p.get_node_or_null("NativePage_WearingCandidates_A11O2A") as Control
func child(v: Control) -> Control:
    return v.get("_route_child") as Control
func tap(n: Node,path: String) -> bool:
    var b: BaseButton=n.get_node_or_null(path) as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit(); return true
func _run() -> void:
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    (main.get("button_nodes").get("idZhenXing") as BaseButton).pressed.emit(); await process_frame
    var page: Control=main.get("native_page_layer") as Control
    var fixture: Array=[{"instance_id":90001,"card_id":156502004,"level":30,"gear":{0:{"id":221111001,"instance_id":99001,"level":1,"enchant":0}}},{"instance_id":90002,"card_id":121101001,"level":1,"gear":{0:{"id":231111001,"instance_id":99003,"level":1,"enchant":0}}}]
    var inv: Array=[{"id":221111001,"instance_id":99001,"level":1,"host":90001,"slot":0},{"id":221111001,"instance_id":99002,"level":20,"host":0,"slot":-1},{"id":231111001,"instance_id":99003,"level":1,"host":90002,"slot":0},{"id":237100001,"instance_id":99004,"level":1,"host":0,"slot":-1}]
    var frozen: Array=fixture.duplicate(true); var frozen_inv: Array=inv.duplicate(true)
    if not check(page.call("bind_fixture",fixture,5) and page.call("bind_wearing_inventory_fixture",inv) and page.call("_open_wearing_candidates",0),"FORMAL_DETACHED_LOW_LEVEL"): return
    var v: Control=overlay(page)
    if not check(v!=null and tap(v,"UIFabaoList/idLayer/idSprite/idDetailTap") and child(v)==null and v.get("last_route")["reason"]=="6级开启","DETAIL_LEVEL_GATE"): return
    if not check(tap(v,"UIFabaoList/idLayer/idFuMo") and child(v)==null and v.get("last_route")["reason"]=="装备改造12级开启!","UPGRADE_LEVEL_GATE"): return
    v.call("close_page"); await process_frame
    if not check(page.call("bind_fixture",fixture,30) and page.call("bind_wearing_inventory_fixture",inv) and page.call("_open_wearing_candidates",0),"QUALIFIED_CONTEXT"): return
    v=overlay(page); var panel: Control=v.get_node("UIFabaoList") as Control; var report: Dictionary=v.call("report")
    if not check(tap(v,"UIFabaoList/idLayer/idSprite/idDetailTap") and child(v)!=null and child(v).name=="NativePage_FabaoDesc_A11G" and not panel.visible and child(v).get("bound")["instance_id"]==99001 and child(v).get("bound")["mode"]=="DETACHED_INSTANCE_BASE_PREVIEW","CURRENT_DETAIL_ROUTE"): return
    await process_frame
    if not await shot("WearingInternal_detail"): quit(2); return
    if not check(not v.call("open_internal_route","ENHANCE",99001) and tap(child(v),"idWinClose") and child(v)==null and panel.visible and v.call("report")==report,"DETAIL_RETURN_AND_SINGLE_CHILD"): return
    var row: Control=v.get("cells")[99002] as Control
    if not check(tap(row,"idSprite/idDetailTap") and child(v)==null and v.get("last_route")["reason"]=="INSTANCE_ENCHANT_UNKNOWN" and not v.call("open_internal_route","DETAIL",999999),"UNKNOWN_DETAIL_AND_FOREIGN_ID_FENCE"): return
    if not check(tap(v,"UIFabaoList/idLayer/idLianGong") and child(v)!=null and child(v).name=="NativePage_FabaoEnhance_A11L" and child(v).get("projection")["gate"]=="MONEY_UNQUALIFIED" and child(v).get("projection")["host"]==90001,"ENHANCE_UNKNOWN_MONEY_READONLY"): return
    await process_frame
    if not await shot("WearingInternal_enhance"): quit(2); return
    child(v).call("_request",false)
    if not check(child(v).get("last_request").is_empty() and tap(child(v),"idWinClose") and panel.visible and v.call("report")==report,"ENHANCE_NO_SEND_RETURN"): return
    if not check(tap(v,"UIFabaoList/idLayer/idFuMo") and child(v)==null and v.get("last_route")["reason"]=="MATERIAL_STOCK_UNKNOWN" and not v.call("bind_internal_stock_fixture",-1,{}),"UPGRADE_UNKNOWN_STOCK_FENCE"): return
    if not check(v.call("bind_internal_stock_fixture",10000,{}) and tap(v,"UIFabaoList/idLayer/idFuMo") and child(v)!=null and child(v).name=="NativePage_FabaoUpgrade_A11M" and child(v).get("projection")["instance_id"]==99001 and child(v).get("projection")["candidates"][0]["instance_id"]==99002,"UPGRADE_SOURCE_MATERIAL_ROUTE"): return
    await process_frame
    if not await shot("WearingInternal_upgrade"): quit(2); return
    if not check(tap(child(v),"idWinClose") and panel.visible and v.call("report")==report and tap(v,"UIFabaoList/idWinClose") and overlay(page)==null,"UPGRADE_RETURN_EXACT_LIST_AND_HOST"): return
    await process_frame
    if not check(page.call("_open_wearing_candidates",3),"ASSISTANT_SLOT_ROUTE"): return
    v=overlay(page); row=v.get("cells")[99004] as Control
    if not check(tap(row,"idSprite/idDetailTap") and child(v)!=null and child(v).name=="NativePage_AssistantDesc_A11H" and child(v).get("bound")["mode"]=="CONFIG_PREVIEW" and child(v).get("bound")["instance_id"]==0,"ASSISTANT_CONFIG_NOT_INSTANCE"): return
    await process_frame
    if not await shot("WearingInternal_assistant"): quit(2); return
    if not check(tap(child(v),"idWinClose") and tap(v,"UIFabaoList/idWinClose") and overlay(page)==null and fixture==frozen and inv==frozen_inv,"ASSISTANT_RETURN_NO_MUTATION"): return
    await process_frame
    if not check(main.call("_open_a11o1b_formbattle_preview",fixture,30,90001,0),"INDEPENDENT_CONTEXT"): return
    await process_frame; await process_frame
    var battle: Control=page.get_node_or_null("NativePage_FormBattle_A11O1B") as Control
    if not check(battle!=null and battle.call("bind_wearing_inventory_fixture",inv) and battle.call("_open_wearing_candidates",0),"INDEPENDENT_LIST"): return
    v=overlay(battle)
    if not check(tap(v,"UIFabaoList/idLayer/idLianGong") and child(v)!=null and tap(child(v),"idWinClose") and tap(v,"UIFabaoList/idWinClose") and overlay(battle)==null,"INDEPENDENT_INTERNAL_RETURN"): return
    if not check(tap(battle,"UIFormBattle/idClose") and fixture==frozen and inv==frozen_inv,"NO_MUTATION_FINAL_RETURN"): return
    await process_frame; main.queue_free(); await process_frame; await process_frame
    print("A11O3_WEARING_ROUTES_SMOKE_PASS checks=19 master_blocked=14"); quit(0)
