extends SceneTree
const Receipt=preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Equipment=preload("res://scripts/original_brain/original_formal_equipment_response_journal_stage63.gd")
const Detail=preload("res://scripts/original_brain/original_formal_develop_detail_stage77a.gd")
var checks: int=0
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11O4A_CHECK_FAIL "+label); quit(2); return false
    checks+=1; print("A11O4A_CHECK_PASS "+label); return true
func _initialize() -> void:
    create_timer(70.0).timeout.connect(func(): push_error("A11O4A_CHECK_FAIL WATCHDOG"); quit(3))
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
    var dir: String=OS.get_environment("JN_A11O4A_CAPTURE_DIR")
    if dir.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    if img==null or img.save_png(dir.path_join(label+".png"))!=OK: return false
    if label=="DevelopReset_orange_confirm": return check_caption_ink(img,label)
    return true
func check_caption_ink(img: Image,label: String) -> bool:
    # Same 640x1138 design canvas and fixed source panel/button geometry as O4.
    # Exclude texture edges and inspect near-white glyph fill, not black outline.
    var sx: float=float(img.get_width())/640.0
    var sy: float=float(img.get_height())/1138.0
    if sx<=0.0 or sy<=0.0 or absf(sx/sy-1.0)>0.02:
        push_error("A11O4A_CHECK_FAIL unexpected capture aspect"); return false
    var lo:=Vector2i(img.get_width(),img.get_height())
    var hi:=Vector2i(-1,-1)
    var count: int=0
    for y in range(roundi(716.0*sy),roundi(760.0*sy)):
        for x in range(roundi(258.0*sx),roundi(387.0*sx)):
            var c: Color=img.get_pixel(x,y)
            var mn: float=minf(c.r,minf(c.g,c.b))
            var mx: float=maxf(c.r,maxf(c.g,c.b))
            if mn>185.0/255.0 and mx-mn<35.0/255.0:
                lo.x=mini(lo.x,x); lo.y=mini(lo.y,y)
                hi.x=maxi(hi.x,x); hi.y=maxi(hi.y,y); count+=1
    if count<20 or hi.x<=lo.x or hi.y<=lo.y:
        push_error("A11O4A_CHECK_FAIL caption ink not found "+label); return false
    var center: Vector2=(Vector2(lo)+Vector2(hi))*0.5
    var delta:=Vector2(center.x/sx-320.0,center.y/sy-735.0)
    print("A11O4A_INK "+JSON.stringify({"shot":label,"pixels":count,"bbox":[lo.x,lo.y,hi.x,hi.y],"delta_logical":[delta.x,delta.y]}))
    if absf(delta.x)>7.0 or absf(delta.y)>8.0:
        push_error("A11O4A_CHECK_FAIL caption ink off center "+label); return false
    print("A11O4A_VISUAL_INK_PASS "+label)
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
    p.call("bind_snapshot",snap); p.call("bind_develop_fixture_level",23)
    p.call("bind_develop_detail_fixture",{"7011":3,"7012":2,"7013":1,"7014":1},25,30)
    if not check(press(p,"UIFabaoTabs/idPage3") and p.get("_research_page")==3,"SOURCE_DEVELOP_TAB"): return
    var cell: Control=p.find_child("FabaoInstance_101",true,false) as Control
    if cell==null or not press(cell,"idSprite"): check(false,"SOURCE_CELL"); return
    await process_frame
    var v: Control=p.get("_develop_detail") as Control
    if not check(is_instance_valid(v) and not p.get_node("UIFabaoTabs").visible and v.call("report").get("missing")==[],"FORMAL_DEVELOP_ENTRY"): return
    var f: Dictionary=v.get("fb").duplicate(true)
    var cfg: Dictionary=v.get("_result_config").duplicate(true)
    if not check(press(v,"UIFabaoEnchantBody/idProps/idResetBlock") and v.get("last_intent")=="NOT_DEVELOPED","LV0_BLOCK"): return
    if not press(v,"idWinClose"): check(false,"LV0_CLOSE"); return
    await process_frame
    # Explicit detached developed instance, not a save or synthetic server response.
    f["m_enchant_level"]=1; f["m_enchant_exp"]=0; f["m_host"]=-1
    f["m_enchant_prop_id1"]=102; f["m_enchant_prop_id2"]=112; f["m_enchant_prop_id3"]=105
    v=Detail.new(); p.add_child(v)
    if not check(v.call("configure",{"fabao":f,"config":cfg},{"7011":3,"7012":2,"7013":1,"7014":1},25,30,23),"DETACHED_LEVEL1_FIXTURE"): return
    p.set("_develop_detail",v); p.get_node("UIFabaoTabs").hide(); v.connect("close_requested",Callable(p,"_close_develop_detail"))
    var props: Control=v.get_node("UIFabaoEnchantBody/idProps") as Control
    var frozen: Dictionary=v.get("fb").duplicate(true)
    v.set("player_level",22); v.call("_adjust")
    if not check(v.get("last_intent")=="RESET_LEVEL_23" and v.get("_reset_modal")==null,"LEVEL_23_GATE"): return
    v.set("player_level",23); v.set("gold",-1); v.call("_adjust")
    if not check(v.get("last_intent")=="GOLD_UNQUALIFIED","UNKNOWN_GOLD_FENCE"): return
    v.set("gold",4); v.call("_adjust")
    if not check(v.get("last_intent")=="GOLD_INSUFFICIENT","INSUFFICIENT_GOLD_FENCE"): return
    v.set("gold",30); v.call("_update")
    var plan: Dictionary=v.call("_reset_plan")
    if not check(plan.get("quoted_gold")==5 and plan.get("orange_confirmation") and plan.get("effect_rows")==[1,2,3] and plan.get("packet",{}).get("m_lock_prop_idx1")==-1,"ZERO_LOCK_SOURCE_QUOTE"): return
    if not check(press(props,"idLock1") and v.call("_reset_plan").get("quoted_gold")==15 and press(props,"idLock2"),"ONE_LOCK_COST"): return
    plan=v.call("_reset_plan")
    if not check(plan.get("quoted_gold")==30 and plan.get("effect_rows")==[3] and plan.get("orange_confirmation") and props.get_node("idLock3").disabled,"TWO_LOCK_DISABLED_ORANGE_STILL_WARNS"): return
    if not check(press(props,"idReset") and is_instance_valid(v.get("_reset_modal")),"ORANGE_CONFIRM_OPENS"): return
    await process_frame
    var modal: Control=v.get("_reset_modal") as Control
    var layer: Control=modal.get_node("idLayer") as Control
    var body: Label=layer.get_node("idContent") as Label
    var ok: TextureButton=layer.get_node("idOk") as TextureButton
    var label: Label=ok.get_node("idText") as Label
    if not check(layer.size==Vector2(537,400) and body.text=="你有橙色属性未锁定，是否调整？" and (body.position+body.size*0.5).is_equal_approx(Vector2(276.5,170)) and layer.get_node_or_null("idCancel")==null,"SOURCE_SHORT_TEXT_AND_ONE_BUTTON"): return
    if not check(label.text=="确 定" and label.position==Vector2.ZERO and label.size==ok.size and label.horizontal_alignment==HORIZONTAL_ALIGNMENT_CENTER and label.vertical_alignment==VERTICAL_ALIGNMENT_CENTER and ok.position==Vector2(181.5,332),"CENTERED_BITMAP_BUTTON"): return
    if not await capture("DevelopReset_orange_confirm"): quit(2); return
    v.call("_lock",0); v.call("_adjust")
    if not check(v.get("locked")==[0,1] and v.get("_reset_modal")==modal and v.call("report")["reset_preview"].is_empty() and not v.call("preview_develop_result_fixture",2),"MODAL_FENCES"): return
    if not check(press(layer,"idCloseBtn") and v.get("_reset_modal")==null and v.get("last_intent")=="RESET_CONFIRM_CANCELLED" and v.call("report")["reset_preview"].is_empty(),"CANCEL_NO_REQUEST"): return
    if not press(props,"idReset"): check(false,"REOPEN"); return
    v.set("gold",29)
    if not check(press(v.get("_reset_modal").get_node("idLayer"),"idOk") and v.get("last_intent")=="RESET_CONFIRM_STALE" and v.call("report")["reset_preview"].is_empty(),"STALE_QUOTE_REJECTED"): return
    v.set("gold",30); v.call("_update"); press(props,"idReset")
    if not check(press(v.get("_reset_modal").get_node("idLayer"),"idOk") and v.get("last_intent")=="RESET_TRANSACTION_BLOCKED","ACCEPT_PREVIEW_ONLY"): return
    var req: Dictionary=v.call("report")["reset_preview"]
    if not check(req.get("code")==1451 and req.get("dest")==122 and req.get("packet",{}).size()==5 and not req["packet"]["m_from_card"] and req["packet"]["m_card_inst_id"]==0 and req["packet"]["m_lock_prop_idx1"]==0 and req["packet"]["m_lock_prop_idx2"]==1 and not req["packet"].has("m_cost") and req["effect_rows"]==[3] and not req["sent"],"EXACT_WIRE_AND_EFFECT_TARGETS"): return
    press(props,"idLock1"); press(props,"idLock2"); press(props,"idLock3")
    if not check(v.get("locked")==[2] and press(props,"idReset") and v.get("_reset_modal")==null and v.call("report")["reset_preview"].get("quoted_gold")==15 and v.call("report")["reset_preview"].get("effect_rows")==[1,2],"ORANGE_LOCKED_DIRECT_PREVIEW"): return
    if not await capture("DevelopReset_locked"): quit(2); return
    if not check(v.get("fb")==frozen and v.get("gold")==30 and snap==prior and not v.call("report")["gameplay_authorized"],"NO_MUTATION"): return
    if not check(press(v,"idWinClose"),"RETURN_FORMAL_LIST"): return
    await process_frame
    print("A11O4A_RESET_SMOKE_PASS checks="+str(checks)+" master_blocked=14")
    main.queue_free(); await process_frame; quit(0)
