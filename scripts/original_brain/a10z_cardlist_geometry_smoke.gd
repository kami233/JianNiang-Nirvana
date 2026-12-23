extends SceneTree
const Receipt = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Assets = preload("res://scripts/original_brain/original_formal_receipt_asset_owner_stage60.gd")
const Journal = preload("res://scripts/original_brain/original_formal_card_state_journal_stage62.gd")
var checks: int=0
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A10Z_CHECK_FAIL "+label)
        quit(2)
        return false
    checks+=1
    print("A10Z_CHECK_PASS "+label)
    return true
func _initialize() -> void:
    call_deferred("_run")
func blank(y: int,m: int) -> Dictionary:
    return {"year":y,"month":m,"step":0,"signed_in":false,"last_claim_day":0,"items":{},"gold":0,"money":0,"schema":1}
func claim(port: RefCounted,s: Dictionary,day: int) -> Dictionary:
    s=s.duplicate(true)
    s["signed_in"]=false
    var row: Dictionary=port.call("_source_row",int(s["month"]),int(s["step"])+1)
    if row.is_empty(): return {}
    var cid: int=int(row["item_id"])
    var typ: int=int(row["runtime_type"])
    var qty: int=int(row["local_quantity"])
    var n: Dictionary=s.duplicate(true)
    n["step"]=int(n["step"])+1
    n["signed_in"]=true
    n["last_claim_day"]=day
    if typ==3: n["money"]=int(n["money"])+qty
    elif typ==4: n["gold"]=int(n["gold"])+qty
    else: n["items"][str(cid)]=int(n["items"].get(str(cid),0))+qty
    var p: Dictionary=port.call("prepare",s,n,cid,typ,qty,day)
    return p.get("state",{}) if p.get("ok",false) else {}
func _run() -> void:
    var main: Node=load("res://Main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var btn: TextureButton=main.get("quick_buttons").get("idJianJi")
    if not check(is_instance_valid(btn),"FORMAL_QUICK_BUTTON"): return
    btn.pressed.emit()
    await process_frame
    var page: Control=main.get("native_page_layer")
    if not check(is_instance_valid(page) and page.name=="NativePage_CardTabs_A10X","FORMAL_CARDTABS_ENTRY"): return
    var real: Dictionary=page.call("report")
    if not check(real.get("scope")=="LOCAL_RECEIPT_ONLY" and real.get("master_blocked")==14,"REAL_ASSET_SCOPE"): return
    print("A10Z_REAL_CARDLIST_STATUS "+JSON.stringify(real))
    for i in range(1,5):
        var tab: TextureButton=page.find_child("idPage"+str(i),true,false) as TextureButton
        if not check(is_instance_valid(tab),"SOURCE_TAB_"+str(i)): return
        tab.pressed.emit()
    if not check(page.get("_last_route").get("reason")=="ORIGINAL_TAB_NOT_IMPLEMENTED","OTHER_TABS_BLOCKED"): return
    var port: RefCounted=Receipt.new()
    var s: Dictionary=blank(2026,11)
    for day in range(1,4):
        s=claim(port,s,day)
        if s.is_empty(): break
    if not check(not s.is_empty(),"SOURCE_RECEIPT_FIXTURE"): return
    s=port.call("preserve_on_rollover",blank(2027,11),s)
    for day in range(1,4):
        s=claim(port,s,day)
        if s.is_empty(): break
    if not check(not s.is_empty(),"SECOND_YEAR_RECEIPT"): return
    var snap: Dictionary={"ok":true,"exists":true,"state":s}
    var frozen: Dictionary=snap.duplicate(true)
    page.call("bind_snapshot",snap)
    await process_frame
    var rows: Array=page.get("_rows")
    var ids: RefCounted=Assets.new()
    var a: int=ids.call("local_card_id",2026,11,3)
    var b: int=ids.call("local_card_id",2027,11,3)
    if not check(rows.size()==2 and rows[0]["instance_id"]==a and rows[1]["instance_id"]==b and rows[0]["card_id"]==156502004 and rows[1]["card_id"]==156502004,"DISTINCT_INSTANCE_ROWS"): return
    var cell: Control=page.find_child("CardInstance_"+str(a),true,false) as Control
    if not check(is_instance_valid(cell) and cell.custom_minimum_size==Vector2(640,128) and cell.find_child("idName",true,false).text=="宁海号" and cell.find_child("idLevel",true,false).text=="1","SOURCE_CELL_BINDINGS"): return
    if not check(cell.find_child("idAtt",true,false).text=="301" and cell.find_child("idDef",true,false).text=="150" and cell.find_child("idHp",true,false)==null,"ATTRIBUTES_AND_UNKNOWN_HP"): return
    if not check(cell.find_child("idLianGong",true,false).disabled and cell.find_child("idChuanDai",true,false).disabled,"GAMEPLAY_BUTTONS_BLOCKED"): return
    cell.find_child("idSprite",true,false).pressed.emit()
    if not check(page.get("_last_route").get("instance_id")==a and not page.get("_last_route").get("ok",true),"INSTANCE_TAP_FENCE"): return
    var other: Control=page.find_child("CardInstance_"+str(b),true,false) as Control
    other.find_child("idSprite",true,false).pressed.emit()
    if not check(page.get("_last_route").get("instance_id")==b and snap==frozen,"SECOND_INSTANCE_NO_WRITE"): return
    if not check(page.call("report").get("missing_resources",[]).is_empty(),"ROW_RESOURCE_CLOSURE"): return
    var claims: Dictionary=s["a10s_asset_receipts"]["claims"]
    var journal: RefCounted=Journal.new()
    var prepared: Dictionary=journal.call("prepare",s,claims,"visual:level",a,"LEVEL_EXP",{"level":5,"exp":123})
    if not check(prepared.get("ok",false),"SOURCE_LEVEL_FIXTURE"): return
    prepared=journal.call("prepare",prepared["state"],claims,"visual:hp",a,"CURRENT_HP",{"hp":321})
    if not check(prepared.get("ok",false),"SOURCE_HP_FIXTURE"): return
    page.call("bind_snapshot",{"ok":true,"exists":true,"state":prepared["state"]})
    await process_frame
    await process_frame
    cell=page.find_child("CardInstance_"+str(a),true,false) as Control
    other=page.find_child("CardInstance_"+str(b),true,false) as Control
    if not check(cell.find_child("idHp",true,false).text=="321/705" and other.find_child("idHp",true,false)==null,"HP_KNOWN_VS_UNKNOWN"): return
    var clip: Control=cell.find_child("idHpClip",true,false) as Control
    var fill: TextureRect=cell.find_child("idHpFill",true,false) as TextureRect
    if not check(clip.clip_contents and is_equal_approx(clip.size.x,fill.texture.get_width()*321.0/705.0) and fill.size==fill.texture.get_size(),"HP_CROP_NOT_STRETCH"): return
    if not check(page.call("report").get("missing_resources",[]).is_empty(),"HP_RESOURCE_CLOSURE"): return
    # Source geometry assertions on the real formal cells, including both known and unknown HP.
    var upgrade: TextureButton=cell.find_child("idLianGong",true,false) as TextureButton
    var stars_ok: bool=true
    for i in range(5):
        var star: TextureRect=cell.find_child("idStarCon"+str(i+1),true,false) as TextureRect
        var star2: TextureRect=other.find_child("idStarCon"+str(i+1),true,false) as TextureRect
        if star==null or star2==null:
            stars_ok=false
            break
        var center: Vector2=Vector2(390+22*i,23)
        stars_ok=stars_ok and star.position+star.size*0.5==center and star2.position+star2.size*0.5==center and not star.get_rect().intersects(upgrade.get_rect())
    if not check(stars_ok,"SOURCE_STARS_TOP_ROW_NO_BUTTON_OVERLAP"): return
    var icon: TextureRect=cell.find_child("idHpImg",true,false) as TextureRect
    var icon2: TextureRect=other.find_child("idHpImg",true,false) as TextureRect
    if not check(icon!=null and icon.texture!=null and icon2!=null and icon2.texture!=null and icon.size.is_equal_approx(icon.texture.get_size()*0.85) and (icon.position+Vector2(icon.size.x*0.5,icon.size.y)).is_equal_approx(Vector2(166,88)) and icon2.position.is_equal_approx(icon.position),"SOURCE_HP_ICON_ANCHOR_SCALE"): return
    var prestige: Control=page.find_child("idPrestigeLabel",true,false) as Control
    if not check(prestige!=null and not prestige.visible and not prestige.find_child("idPrestigeImg",true,false).is_visible_in_tree(),"SOURCE_PRESTIGE_HIDDEN"): return
    var name_label: Label=cell.find_child("idName",true,false) as Label
    if not check(name_label.get_theme_constant("outline_size")==1 and name_label.get_theme_color("font_outline_color")==Color.BLACK,"SOURCE_NAME_STROKE_ADAPTER"): return
    if not check(upgrade.disabled and cell.find_child("idChuanDai",true,false).disabled and page.call("report").get("owned_detail")=="BLOCKED" and page.call("report").get("player_level")=="UNKNOWN","NO_FAKE_AUTHORIZATION"): return
    var capture: String=OS.get_environment("JN_A10Z_SCREENSHOT")
    if not capture.is_empty():
        # Same formal Main.tscn and button route; memory-only fixture. No alternate project.
        await RenderingServer.frame_post_draw
        var img: Image=root.get_texture().get_image()
        if not check(img!=null and not img.is_empty() and img.save_png(capture)==OK,"FORMAL_SCREENSHOT"): return
        print("A10Z_SCREENSHOT_SAVED "+capture)
    page.call("bind_snapshot",{"ok":false})
    if not check(page.call("report").get("rows")==0 and not page.call("report").get("ok",true),"INVALID_SNAPSHOT_CLEARS_ROWS"): return
    page.call("refresh_real")
    await process_frame
    print("A10Z_RESOURCE_CLOSURE "+JSON.stringify(page.call("report")))
    page.find_child("idClose",true,false).pressed.emit()
    await process_frame
    if not check(main.get("native_page_layer")==null,"FORMAL_CLOSE"): return
    main.queue_free()
    await process_frame
    print("A10Z_CARDLIST_GEOMETRY_SMOKE_PASS checks=%d master_blocked=14"%checks)
    quit(0)
