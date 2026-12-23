extends SceneTree
const Receipt=preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Equipment=preload("res://scripts/original_brain/original_formal_equipment_response_journal_stage63.gd")
const Develop=preload("res://scripts/original_brain/original_formal_develop_preview_stage77.gd")
var checks: int=0
var added_checks: int=0
func extra(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11O4H_CHECK_FAIL "+label); quit(2); return false
    added_checks+=1; print("A11O4H_CHECK_PASS "+label); return true
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11O4_CHECK_FAIL "+label); quit(2); return false
    checks+=1; print("A11O4_CHECK_PASS "+label); return true
func _initialize() -> void:
    create_timer(70.0).timeout.connect(func(): push_error("A11O4_CHECK_FAIL WATCHDOG"); quit(3))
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
func press(p: Node,path: String) -> bool:
    var b: BaseButton=p.get_node_or_null(path) as BaseButton
    if not is_instance_valid(b) or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit(); return true
func capture(label: String) -> bool:
    var dir: String=OS.get_environment("JN_A11O4_CAPTURE_DIR")
    if dir.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    if img==null or img.save_png(dir.path_join(label+".png"))!=OK: return false
    if label=="DevelopResult_first" or label=="DevelopResult_complete":
        return check_caption_ink(img,label)
    return true
func check_caption_ink(img: Image,label: String) -> bool:
    # Same 640x1138 design canvas and fixed source panel/button geometry as O4.
    # Exclude texture edges and inspect near-white glyph fill, not black outline.
    var sx: float=float(img.get_width())/640.0
    var sy: float=float(img.get_height())/1138.0
    if sx<=0.0 or sy<=0.0 or absf(sx/sy-1.0)>0.02:
        push_error("A11O4H_CHECK_FAIL unexpected capture aspect"); return false
    var lo:=Vector2i(img.get_width(),img.get_height())
    var hi:=Vector2i(-1,-1)
    var count: int=0
    for y in range(roundi(712.0*sy),roundi(756.0*sy)):
        for x in range(roundi(258.0*sx),roundi(387.0*sx)):
            var c: Color=img.get_pixel(x,y)
            var mn: float=minf(c.r,minf(c.g,c.b))
            var mx: float=maxf(c.r,maxf(c.g,c.b))
            if mn>185.0/255.0 and mx-mn<35.0/255.0:
                lo.x=mini(lo.x,x); lo.y=mini(lo.y,y)
                hi.x=maxi(hi.x,x); hi.y=maxi(hi.y,y); count+=1
    if count<20 or hi.x<=lo.x or hi.y<=lo.y:
        push_error("A11O4H_CHECK_FAIL caption ink not found "+label); return false
    var center: Vector2=(Vector2(lo)+Vector2(hi))*0.5
    var delta:=Vector2(center.x/sx-320.0,center.y/sy-731.0)
    print("A11O4H_INK "+JSON.stringify({"shot":label,"pixels":count,"bbox":[lo.x,lo.y,hi.x,hi.y],"delta_logical":[delta.x,delta.y]}))
    if absf(delta.x)>7.0 or absf(delta.y)>8.0:
        push_error("A11O4H_CHECK_FAIL caption ink off center "+label); return false
    print("A11O4H_VISUAL_INK_PASS "+label)
    return true
func _run() -> void:
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var button: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    if not check(button!=null,"FORMAL_EQUIPMENT_ENTRY"): return
    button.pressed.emit(); await process_frame
    var p: Control=main.get("native_page_layer") as Control
    if p==null: check(false,"FORMAL_PAGE_MISSING"); return
    var receipt: RefCounted=Receipt.new()
    var state: Dictionary=blank(2026,11)
    for day in range(1,4):
        state=claim(receipt,state,day)
        if state.is_empty(): check(false,"FIXTURE_RECEIPT"); return
    var gear: RefCounted=Equipment.new()
    var gain: Dictionary=gear.call("prepare",state,receipt.call("card_state_projection",state),"guide0","GUIDE_GAIN",{"guide_id":0,"code":9002013,"m_type":1,"m_item_id":221111001,"m_item_inst_id":101,"m_level":1})
    if not gain.get("ok",false): check(false,"FIXTURE_GEAR"); return
    var snap: Dictionary={"ok":true,"exists":true,"state":gain["state"]}
    var prior: Dictionary=snap.duplicate(true)
    p.call("bind_snapshot",snap); p.call("bind_develop_fixture_level",16)
    p.call("bind_develop_detail_fixture",{"7011":3,"7012":2,"7013":1,"7014":1},25,30)
    if not check(press(p,"UIFabaoTabs/idPage3") and p.get("_research_page")==3,"SOURCE_DEVELOP_TAB"): return
    var cell: Control=p.find_child("FabaoInstance_101",true,false) as Control
    if cell==null or not press(cell,"idSprite"): check(false,"SOURCE_CELL"); return
    await process_frame
    var v: Control=p.get("_develop_detail") as Control
    if not check(is_instance_valid(v) and not p.get_node("UIFabaoTabs").visible and v.call("report").get("missing")==[],"FORMAL_DEVELOP_ENTRY"): return
    var mat: Control=v.get_node("UIFabaoEnchantBody/idMaterials") as Control
    if not check(press(mat,"idEnchantAuto") and press(mat,"idEnchant") and v.get("last_intent")=="ENCHANT_TRANSACTION_BLOCKED" and v.get("_result_modal")==null and not v.get("_result_pending"),"ACTUAL_DEVELOP_STILL_BLOCKED"): return
    var frozen: Dictionary=v.call("report")
    var fb: Dictionary=v.get("fb").duplicate(true)
    if not check(v.call("preview_develop_result_fixture",0),"SAME_LEVEL_PREVIEW_ACCEPTED"): return
    await create_timer(0.4).timeout
    if not check(v.get("_result_pending") and v.get("_result_modal")==null,"SAME_LEVEL_DELAY"): return
    await create_timer(0.55).timeout
    if not check(not v.get("_result_pending") and v.get("last_intent")=="FIXTURE_DEVELOP_SUCCESS_NO_LEVEL_CHANGE" and v.get("_result_modal")==null,"SAME_LEVEL_NO_RESULT"): return
    if not check(not v.call("preview_develop_result_fixture",7) and v.call("preview_develop_result_fixture",1),"LEVEL_CHANGE_AND_RANGE_FENCE"): return
    var r: Control=v.get("_result_modal") as Control
    if not check(is_instance_valid(r) and not r.visible and not v.call("preview_develop_result_fixture",1),"HIDDEN_DURING_DELAY_SINGLE_MODAL"): return
    await create_timer(0.95).timeout
    if not check(r.visible and r.get("started") and r.call("report")["missing"].is_empty(),"RESULT_OPEN_AFTER_DELAY"): return
    var panel: Control=r.get_node("idResultPanel") as Control
    var pair: Control=panel.get_node("idContent/idPair") as Control
    var rows: Array=r.get("rows")
    if not check(panel.size==Vector2(537,400) and panel.position==Vector2(51.5,369) and pair.get_node("idFabao").position==Vector2(70,-20) and pair.get_node("idNewFabao").position==Vector2(280,-20),"SOURCE_PANEL_AND_PORTRAITS"): return
    if not check(not pair.get_node("idFabao/idKaiFaLevelDi/idKaiFaLevel1").visible and pair.get_node("idNewFabao/idKaiFaLevelDi/idKaiFaLevel1").visible and pair.get_node("idName").text==pair.get_node("idNewName").text,"SAME_GEAR_OLD_NEW_STARS"): return
    if not check(rows[0].modulate.a>0.0 and rows[1].modulate.a==0.0 and rows[2].modulate.a==0.0,"FIRST_FADE_ONLY"): return
    var props: Array=r.call("report")["values"]
    var port: RefCounted=Develop.new(); port.call("load_source")
    var correct: bool=true
    for i in range(3):
        var pid: int=int(fb["m_enchant_prop_id"+str(i+1)])
        var a: Dictionary=port.call("property",pid,0); var b2: Dictionary=port.call("property",pid,1)
        correct=correct and props[i]["old"]==r.call("_value",a) and props[i]["new"]==r.call("_value",b2) and rows[i].get_node("idNewValue").get_theme_color("font_color")==Color("9BE651") and rows[i].get_node("idValue").get_theme_color("font_color")==Color("FFFBF0") and rows[i].get_node("idTypeStr").get_theme_color("font_color")==Color("FFD15F")
    if not check(correct,"SOURCE_OLD_NEW_VALUES_FIXED_COLORS"): return
    if not await capture("DevelopResult_first"): quit(2); return
    await create_timer(0.6).timeout
    if not check(is_equal_approx(rows[0].modulate.a,1.0) and rows[1].modulate.a>0.0 and rows[2].modulate.a==0.0,"SECOND_FADE_STAGGER"): return
    await create_timer(1.0).timeout
    if not check(rows[0].modulate.a==1.0 and rows[1].modulate.a==1.0 and rows[2].modulate.a==1.0 and absf(r.get("halo").rotation_degrees)>0.0,"ALL_ROWS_REVEALED_HALO_ROTATES"): return
    var ok: TextureButton=panel.get_node_or_null("idGetPrize") as TextureButton
    var caption: Label=ok.get_node_or_null("idText") as Label if is_instance_valid(ok) else null
    if not extra(is_instance_valid(ok) and is_instance_valid(caption) and ok.position==Vector2(181.5,328) and ok.size==Vector2(174,68) and caption.position.is_equal_approx(Vector2.ZERO) and caption.size.is_equal_approx(ok.size) and caption.horizontal_alignment==HORIZONTAL_ALIGNMENT_CENTER and caption.vertical_alignment==VERTICAL_ALIGNMENT_CENTER and caption.mouse_filter==Control.MOUSE_FILTER_IGNORE,"SOURCE_BUTTON_BOX_AND_TEXT_CENTER"): return
    var f: Font=caption.get_theme_font("font")
    print("A11O4H_BUTTON "+JSON.stringify({"rect":str(ok.get_global_rect()),"caption_rect":str(caption.get_global_rect()),"minimum":str(caption.get_combined_minimum_size()),"text":caption.text,"font":f.resource_path if f!=null else ""}))
    if not extra(caption.text=="确 定" and f!=null and f.resource_path=="res://legacy_res/UIFont/a11g2/30haohan.fnt" and f.has_char(30830) and f.has_char(23450) and caption.get_theme_font_size("font_size")==30 and caption.get_theme_color("font_color")==Color("FFFFFF") and ok.texture_normal.resource_path.ends_with("/btn-1-nor.png") and ok.texture_pressed.resource_path.ends_with("/btn-1-sel.png") and ok.texture_disabled.resource_path.ends_with("/btn-1-dis.png"),"SOURCE_BITMAP_TEXT_SPACE_AND_STATES"): return
    if not await capture("DevelopResult_complete"): quit(2); return
    if not check(press(panel,"idGetPrize") and v.get("_result_modal")==null,"CONFIRM_CLOSE"): return
    await process_frame; await process_frame
    if not check(not is_instance_valid(r) and v.get("fb")==fb and v.call("report")["projection"]==frozen["projection"] and snap==prior and not v.call("report")["gameplay_authorized"],"RETURN_NO_WRITE"): return
    if not await capture("DevelopResult_return"): quit(2); return
    if not check(press(v,"idWinClose"),"FORMAL_BACK"): return
    await process_frame
    print("A11O4_DEVELOP_RESULT_SMOKE_PASS checks=19 master_blocked=14")
    print("A11O4H_BUTTON_ALIGNMENT_SMOKE_PASS legacy=19 added=2 master_blocked=14")
    main.queue_free(); await process_frame; quit(0)
