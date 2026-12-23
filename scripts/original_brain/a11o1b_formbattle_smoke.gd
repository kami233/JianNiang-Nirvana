extends SceneTree
var checks: int=0
var added: int=0
var geometry_checks: int=0
func _initialize() -> void:
    create_timer(65).timeout.connect(func(): push_error("A11O1B_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O1B_CHECK_FAIL "+tag); quit(2); return false
    checks+=1; print("A11O1B_CHECK_PASS "+tag); return true
func extra(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O1BA_CHECK_FAIL "+tag); quit(2); return false
    added+=1; print("A11O1BA_CHECK_PASS "+tag); return true
func geometry(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O1BB_CHECK_FAIL "+tag); quit(2); return false
    geometry_checks+=1; print("A11O1BB_CHECK_PASS "+tag); return true
func shell_state(main: Node) -> Dictionary:
    var state: Dictionary={}
    for n in main.get_children():
        if not n is CanvasItem: continue
        var role: String=main.call("_a11o1bb_shell_role",n)
        if not role.is_empty(): state[n.get_instance_id()]={"visible":n.visible,"z":n.z_index,"role":role}
    return state
func shot(label: String) -> bool:
    var d: String=OS.get_environment("JN_A11O1B_CAPTURE_DIR")
    if d.is_empty(): return true
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(d.path_join(label+".png"))==OK
func _run() -> void:
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var fixture: Array=[{"instance_id":90001,"card_id":156502004,"level":5,"gear":{0:{"id":221111001,"instance_id":99001,"level":1,"enchant":0}}},{"instance_id":90002,"card_id":121101001,"level":1,"gear":{}}]
    var frozen: Array=fixture.duplicate(true)
    if not check(not main.call("_open_a11o1b_formbattle_preview",fixture,5,90001,0),"NO_HOST_NO_PUBLIC_ENTRY"): return
    var entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    var shell_before_formmain: Dictionary=shell_state(main)
    entry.pressed.emit(); await process_frame
    var prior: Control=main.get("native_page_layer") as Control
    var original_panel: Control=prior.get_node("UIFormMain") as Control
    var shell_before: Dictionary=shell_state(main)
    if not check(not main.call("_open_a11o1b_formbattle_preview",fixture,5,123456,0) and original_panel.visible and prior.get_node_or_null("NativePage_FormBattle_A11O1B")==null,"INVALID_INSTANCE_NO_OVERLAY"): return
    if not check(main.call("_open_a11o1b_formbattle_preview",fixture,5,90001,0),"FORMAL_INTERNAL_CONTEXT_ROUTE"): return
    await process_frame; await process_frame
    var page: Control=prior.get_node("NativePage_FormBattle_A11O1B") as Control
    var host: Control=page.get_node("UIFormBattle") as Control
    var desc: Control=host.get_node("idDescView") as Control
    var child: Control=desc.get_node("idPage_2") as Control
    var inner: Control=child.get_node("idFabaoCover") as Control
    var report: Dictionary=page.call("report")
    var bg: TextureRect=page.get_node_or_null("idFormDi") as TextureRect
    if not geometry(bg!=null and bg.texture!=null and bg.texture.resource_path=="res://legacy_res/UIPlay/FormMain/FormMain_bk.jpg" and bg.texture.get_size()==Vector2(640,1138) and bg.position==Vector2.ZERO and bg.size==Vector2(640,1138) and bg.z_index==-1 and bg.is_visible_in_tree() and bg.get_meta("source_owner")=="BottomMenu.setidFormDiVisible","SOURCE_BACKGROUND_FULL_CANVAS"): return
    var current: Dictionary=shell_state(main)
    var hidden_count: int=0; var primary_count: int=0; var scope_ok: bool=current.size()==shell_before.size()
    for id in shell_before:
        if not current.has(id): scope_ok=false; continue
        var before: Dictionary=shell_before[id]; var now: Dictionary=current[id]
        if before["role"]=="hidden":
            hidden_count+=1; scope_ok=scope_ok and not bool(now["visible"]) and now["z"]==before["z"]
        else:
            primary_count+=1; scope_ok=scope_ok and now["visible"]==before["visible"] and int(now["z"])==300+int(before["z"]) and int(now["z"])>299
    print("A11O1BB_SHELL_STATE "+JSON.stringify({"hidden":hidden_count,"primary":primary_count,"scope_ok":scope_ok,"background_size":[bg.size.x,bg.size.y]}))
    if not geometry(scope_ok and hidden_count>=11 and primary_count>=5,"SHELL_HIDDEN_AND_PRIMARY_DRAW_ORDER"): return
    if not check(not original_panel.visible and main.get("native_page_layer")==prior and not main.call("_open_a11o1b_formbattle_preview",fixture,5,90002,1),"HOST_RETAINED_ONE_OVERLAY"): return
    if not check(host.position==Vector2(0,34) and host.size==Vector2(640,1028) and desc.size==Vector2(640,918) and child.position==Vector2(0,271) and child.size==Vector2(640,647) and inner.position==Vector2(31.5,22) and inner.size==Vector2(577,483) and not (child.get_node("idMainTitle") as Control).visible,"SOURCE_HOST_CHILD_GEOMETRY_TITLE_HIDDEN"): return
    if not check(report["form_id"]==0 and report["selected"]==90001 and report["missing"].is_empty() and report["scope"]=="DETACHED_BATTLE_CONTEXT","INSTANCE_FORM_CONTEXT_AND_TEXTURES"): return
    var ok: bool=true
    for i in range(6):
        var slot: Control=inner.get_node("idItem"+str(i+1)) as Control
        ok=ok and slot.visible and slot.size==Vector2(110,110) and (slot.find_child("idLock",true,false)!=null)==(i>0)
    if not check(ok and report["fit"]==1 and is_equal_approx(float(report["rate"]),0.2) and report["effect"]=="破甲专精+5% (1/6)" and report["special"]=="红旗","SOURCE_RATE_FIT_SPECIAL_AND_LOCKS"): return
    var crop: TextureRect=inner.get_node("idMainCard/idHeadImg") as TextureRect
    if not check(crop.texture is AtlasTexture and (crop.texture as AtlasTexture).region.size==Vector2(180,260) and inner.get_node("idName").text=="宁海号" and inner.get_node("idMainCard").position==Vector2(191.5,16.5),"INDEPENDENT_PORTRAIT_MENU_SOURCE"): return
    var summary: Control=child.get_node("idSummary") as Control
    var effect_label: Label=summary.get_node("idEffect") as Label
    var rate_label: Label=summary.get_node("idRate") as Label
    var special_label: Label=summary.get_node("idSpecialCard") as Label
    var unload: BaseButton=inner.get_node("idFabaoEquip") as BaseButton
    var six_ok: Dictionary={"rate_text":rate_label.text=="20%","effect_color":effect_label.get_theme_color("font_color")==Color("66fe0a"),"special_color":special_label.get_theme_color("font_color")==Color("808080"),"unload_disabled":unload.disabled,"transaction_blocked":not report["gameplay_authorized"]}
    print("A11O1BA_SUMMARY_SIX "+JSON.stringify({"rate_text":rate_label.text,"effect_color":effect_label.get_theme_color("font_color").to_html(false),"special_color":special_label.get_theme_color("font_color").to_html(false),"unload_disabled":unload.disabled,"gameplay_authorized":report["gameplay_authorized"],"checks":six_ok}))
    if not check(not six_ok.values().has(false),"SOURCE_SUMMARY_AND_TRANSACTION_FENCE"): return
    var format_cases: Array=[[0.0,"0%"],[0.2,"20%"],[0.125,"12.5%"],[0.0025,"0.25%"],[0.1+0.2,"30%"],[1.25,"125%"],[0.201,"20.1%"]]
    var formats_ok: bool=true
    for sample in format_cases:
        var actual: String=page.call("_format_rate_percent",float(sample[0]))
        print("A11O1BA_RATE_CASE "+JSON.stringify({"rate":sample[0],"expected":sample[1],"actual":actual}))
        formats_ok=formats_ok and actual==str(sample[1])
    if not extra(formats_ok,"RATE_INTEGER_FRACTION_SUM_AND_UNCLAMPED"): return
    if not await shot("FormBattle_six_slots"): quit(2); return
    (inner.get_node("idLeftBtn") as BaseButton).pressed.emit(); await process_frame; await process_frame
    report=page.call("report")
    var first: Control=inner.get_node("idItem1") as Control; var second: Control=inner.get_node("idItem2") as Control
    var hidden: bool=true
    for i in range(3,7): hidden=hidden and not (inner.get_node("idItem"+str(i)) as Control).visible
    if not check(report["selected"]==90002 and report["form_id"]==0 and report["slots"].size()==2 and first.position+first.size*0.5==Vector2(60,184) and second.position+second.size*0.5==Vector2(519,184) and hidden and report["effect"]=="攻击+28% (0/2)","LEFT_WRAP_TWO_SLOT_ZERO_FIT"): return
    var zero_effect: Label=summary.get_node("idEffect") as Label
    var zero_rate: Label=summary.get_node("idRate") as Label
    var zero_special: Label=summary.get_node("idSpecialCard") as Label
    var zero_ok: Dictionary={"effect_color":zero_effect.get_theme_color("font_color")==Color("808080"),"rate_text":zero_rate.text=="0%","special_empty":report["special"]=="","unload_absent":inner.get_node_or_null("idFabaoEquip")==null,"resources_present":report["missing"].is_empty()}
    print("A11O1BA_SUMMARY_ZERO "+JSON.stringify({"rate_text":zero_rate.text,"effect_text":zero_effect.text,"effect_color":zero_effect.get_theme_color("font_color").to_html(false),"special_text":zero_special.text,"unload_absent":inner.get_node_or_null("idFabaoEquip")==null,"missing":report["missing"],"checks":zero_ok}))
    if not check(not zero_ok.values().has(false),"ZERO_FIT_FULL_POTENTIAL_GRAY"): return
    if not extra(zero_effect.text==report["effect"] and zero_special.text=="" and not report["gameplay_authorized"],"ZERO_CONTEXT_TEXT_AND_LOCK"): return
    if not geometry(is_instance_valid(bg) and bg.is_visible_in_tree() and shell_state(main)==current,"SWITCH_PRESERVES_ONE_BACKGROUND_AND_SCOPE"): return
    if not await shot("FormBattle_two_slots"): quit(2); return
    (inner.get_node("idRightBtn") as BaseButton).pressed.emit(); await process_frame
    if not check(page.call("report")["selected"]==90001 and fixture==frozen,"RIGHT_WRAP_NO_INPUT_MUTATION"): return
    (host.get_node("idClose") as BaseButton).pressed.emit(); await process_frame; await process_frame
    if not check(original_panel.visible and prior.get_node_or_null("NativePage_FormBattle_A11O1B")==null and prior.call("report")["scope"]=="FORMATION_UNAVAILABLE","CLOSE_RESTORES_UNCHANGED_FORMMAIN"): return
    if not geometry(shell_state(main)==shell_before and main.get("_a11o1bb_shell_owner")==null and main.get("_a11o1bb_shell_snapshot").is_empty(),"BACK_RESTORES_PRIOR_SHELL_EXACTLY"): return
    if not await shot("FormBattle_return_FormMain"): quit(2); return
    if not check(main.call("_open_a11o1b_formbattle_preview",fixture,5,90002,3) and prior.get_node("NativePage_FormBattle_A11O1B").call("report")["form_id"]==3,"REOPEN_EXPLICIT_NEW_CONTEXT"): return
    main.call("_close_native_page"); await process_frame; await process_frame
    if not geometry(shell_state(main)==shell_before_formmain and main.get("_a11o1bb_shell_owner")==null and main.get("_a11o1bb_shell_snapshot").is_empty() and main.get("_a11o2ba_formmain_owner")==null and main.get("_a11o2ba_formmain_snapshot").is_empty(),"OUTER_CLOSE_RESTORES_SCOPE_NO_LEAK"): return
    main.queue_free(); await process_frame; await process_frame
    print("A11O1B_FORMBATTLE_SMOKE_PASS checks=14 master_blocked=14")
    print("A11O1BA_RATE_FORMAT_SMOKE_PASS legacy=14 added=2 master_blocked=14")
    print("A11O1BB_BACKGROUND_SMOKE_PASS legacy=16 added=5 master_blocked=14"); quit(0)
