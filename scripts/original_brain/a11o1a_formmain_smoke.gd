extends SceneTree
var checks: int=0
func _initialize() -> void:
    create_timer(65).timeout.connect(func(): push_error("A11O1A_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O1A_CHECK_FAIL "+tag); quit(2); return false
    checks+=1; print("A11O1A_CHECK_PASS "+tag); return true
func shot(label: String) -> bool:
    var d: String=OS.get_environment("JN_A11O1A_CAPTURE_DIR")
    if d.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(d.path_join(label+".png"))==OK
func _run() -> void:
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not check(is_instance_valid(entry) and entry.visible and not entry.disabled,"ORIGINAL_BOTTOM_ENTRY"): return
    entry.pressed.emit(); await process_frame
    var page: Control=main.get("native_page_layer") as Control
    if not check(is_instance_valid(page) and page.name=="NativePage_FormMain_A11O1A","ACTIVE_FORMMAIN_NOT_OLD_CHILD"): return
    var panel: Control=page.get_node("UIFormMain") as Control
    var cover: Control=panel.get_node("idEquipContent") as Control
    var inner: Control=cover.get_node("idFabaoCover") as Control
    var r: Dictionary=page.call("report")
    if not check(r["scope"]=="FORMATION_UNAVAILABLE" and r["selected"]==-1 and r["cell_count"]==0 and r["slots"].size()==6 and r["missing"].is_empty(),"UNKNOWN_NO_INVENTED_FORMATION"): return
    if not check(panel.size==Vector2(640,1028) and cover.size==Vector2(640,647) and inner.size==Vector2(577,483) and is_equal_approx(cover.position.y,224.5),"SOURCE_PARENT_SIZES_AND_OFFSETS"): return
    if not await shot("FormMain_unbound"): quit(2); return
    var fixture: Array=[{"instance_id":90001,"card_id":156502004,"level":5,"gear":{0:{"id":221111001,"instance_id":99001,"level":1,"enchant":0}}},{"instance_id":90002,"card_id":121101001,"level":1,"gear":{}}]
    var frozen: Array=fixture.duplicate(true)
    if not check(page.call("bind_fixture",fixture,5),"DETACHED_SOURCE_CATALOG_FIXTURE"): return
    await process_frame; await process_frame
    inner=cover.get_node("idFabaoCover") as Control; r=page.call("report")
    var roster: Control=panel.get_node("idEquipUp/idTitleView") as Control
    if not check(r["selected"]==90001 and r["cell_count"]==6 and r["missing"].is_empty() and roster.position==Vector2(90,3) and is_equal_approx(roster.size.x,441.6) and roster.size.y==110,"ROSTER_AND_PINNED_TEXTURES"): return
    var centers: Array=[Vector2(60,32),Vector2(60,184),Vector2(60,334),Vector2(519,32),Vector2(519,184),Vector2(519,334)]
    var correct: bool=true
    for i in range(6):
        var slot: Control=inner.get_node("idItem"+str(i+1)) as Control
        correct=correct and slot.visible and slot.size==Vector2(110,110) and slot.position+slot.size*0.5==centers[i]
        correct=correct and (slot.find_child("idLock",true,false)!=null)==(i>0)
    if not check(correct and inner.find_child("idItem1",true,false).find_child("idHeadImage",true,false)!=null,"SIX_SLOT_LUA_CENTERS_AND_LOCKS"): return
    var clip: Control=inner.get_node("idPortraitClip") as Control
    var crop: TextureRect=clip.get_node("idMainCard/idHeadImg") as TextureRect
    if not check(clip.clip_contents and clip.size==Vector2(260,400) and crop.texture is AtlasTexture and (crop.texture as AtlasTexture).region.size==Vector2(180,260) and inner.get_node("idName").text=="宁海号","SOURCE_PORTRAIT_CROP_AND_NAME"): return
    if not check((inner.get_node("idFabaoEquip") as BaseButton).disabled and (cover.get_node("idLianGong") as BaseButton).disabled and not (panel.get_node("idListBtn") as BaseButton).disabled and not r["gameplay_authorized"],"TRANSACTIONS_FENCED_QUEUE_ENTRY_ENABLED"): return
    if not await shot("FormMain_six_slots"): quit(2); return
    var next: BaseButton=roster.get_node("idTitleCells/FormCell_1/idSprite") as BaseButton
    next.pressed.emit(); await process_frame; await process_frame
    inner=cover.get_node("idFabaoCover") as Control; r=page.call("report")
    var first: Control=inner.get_node("idItem1") as Control; var second: Control=inner.get_node("idItem2") as Control
    var hidden: bool=true
    for i in range(3,7): hidden=hidden and not (inner.get_node("idItem"+str(i)) as Control).visible
    if not check(r["selected"]==90002 and r["missing"].is_empty() and r["slots"].size()==2 and first.position+first.size*0.5==Vector2(60,184) and second.position+second.size*0.5==Vector2(519,184) and hidden and inner.get_node("idName").text=="加富尔伯爵号","TWO_SLOT_OVERRIDE_AND_REAL_ROSTER_CLICK"): return
    if not await shot("FormMain_two_slots"): quit(2); return
    var dup: Array=[fixture[0],fixture[0]]
    if not check(not page.call("bind_fixture",dup,5) and fixture==frozen and page.call("report")["selected"]==90002,"DUPLICATE_REJECT_NO_MUTATION"): return
    (panel.get_node("idClose") as BaseButton).pressed.emit(); await process_frame; await process_frame
    if not check(main.get("native_page_layer")==null,"CLOSE_RETURNS_FORMAL_SHELL"): return
    entry.pressed.emit(); await process_frame
    var reopened: Control=main.get("native_page_layer") as Control
    if not check(is_instance_valid(reopened) and reopened.call("report")["scope"]=="FORMATION_UNAVAILABLE" and reopened.call("report")["selected"]==-1 and reopened.call("report")["master_blocked"]==14,"REOPEN_NO_FIXTURE_LEAK"): return
    main.queue_free(); await process_frame; await process_frame
    print("A11O1A_FORMMAIN_SMOKE_PASS checks=13 master_blocked=14"); quit(0)
