extends SceneTree
var scene: Node
var account: RefCounted
var page: Control
var count: int=0
var done: bool=false
var visual: bool=false
func _initialize() -> void:
    create_timer(150.0,true,false,true).timeout.connect(func():
        if not done: finish(3))
    call_deferred("_run")
func finish(code: int) -> void:
    if done: return
    done=true
    if is_instance_valid(scene):
        scene.call("_close_native_page")
        if scene.get("_a5_ui_account")!=null and not scene.call("detach_a5_test_ui"): code=2
        scene.queue_free()
    quit(code)
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6R_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6R_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func report() -> Dictionary: return page.call("cultivation_view93")
func view() -> Dictionary: return report()["projection"]
func enabled(id: String) -> bool:
    var b: BaseButton=page.find_child(id,true,false) as BaseButton
    return is_instance_valid(b) and not b.disabled and b.is_visible_in_tree()
func hit(id: String) -> bool:
    if not enabled(id): return false
    var b: BaseButton=page.find_child(id,true,false) as BaseButton
    b.pressed.emit();return true
func select_card() -> bool:
    var n: Node=page.find_child("CultCard_935",true,false)
    if n==null: return false
    var b: BaseButton=n.find_child("idCultSelect",true,false) as BaseButton
    if b==null or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit();return true
func accept(code: int,ack: int,body: Variant,ticket: String="") -> Dictionary:
    var actual: String=ticket if not ticket.is_empty() else str(report()["pending"].get("ticket",""))
    return page.call("accept_hatch93",actual,code,122,ack,body)
func card935(iid: int=935) -> Dictionary:
    for c in head()["state"]["cards"]:
        if int(c["m_card_inst_id"])==iid: return c
    return {}
func stock(item: int) -> int: return int(head()["state"]["resources"]["items"].get(str(item),0))
func shot(id: String) -> bool:
    if id!="__NO_OLD_SHOT__": return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(OS.get_environment("JN_O13_STAGE93D6N_SHOTS").path_join(id+".png"))==OK
func result_checks() -> bool:
    var layer: Control=page.get("result93") as Control
    if not check(is_instance_valid(layer) and layer.name=="UICardUpgradeResult" and page.get("result_error93")=="","RESULT_OPEN"): return false
    var data: Dictionary=page.get("result_witness93")
    if not check(data["old_id"]==158301002 and data["new_id"]==158301102 and data["iid"]==935 and data["level"]==25 and data["old"]=={"hp":7285,"att":16827,"def":2073} and data["new"]=={"hp":8008,"att":18500,"def":2275},"RESULT_SOURCE_VALUES"): return false
    var panel: Control=layer.get_node("Panel") as Control
    var title: TextureRect=panel.get_node("idTitleSprite") as TextureRect
    if not check(panel.size==Vector2(537,400) and panel.position==Vector2(51.5,369) and title.texture.resource_path=="res://legacy_res/UIPlay/CardUpgrade/text-peiyangchenggong.png" and not panel.get_node("idShare").visible and not panel.get_node("idWei").visible and panel.get_node_or_null("idGetPrize")!=null,"RESULT_SOURCE_GEOMETRY"): return false
    for key in ["idHp","idAtt","idDef"]:
        var row: Control=panel.get_node(key) as Control
        if row.modulate.a!=0.0: return check(false,"RESULT_START_OPACITY")
    if not check(true,"RESULT_START_OPACITY"): return false
    var hp: Control=panel.get_node("idHp") as Control
    var att: Control=panel.get_node("idAtt") as Control
    var defense: Control=panel.get_node("idDef") as Control
    if not check(hp.position==Vector2(89,200) and att.position==Vector2(89,250) and defense.position==Vector2(89,300) and hp.get_node("idValue").text=="7285" and hp.get_node("idNewValue").text=="8008" and att.get_node("idValue").text=="16827" and att.get_node("idNewValue").text=="18500" and defense.get_node("idValue").text=="2073" and defense.get_node("idNewValue").text=="2275","RESULT_NATIVE_ROWS"): return false
    var h: Dictionary=head().duplicate(true)
    page.call("switch_cultivation93",false);page.call("close93")
    if not check(head()==h and is_instance_valid(layer) and report()["active"],"RESULT_MODAL_FENCE"): return false
    await create_timer(2.3).timeout
    if not check(is_equal_approx(hp.modulate.a,1.0) and is_equal_approx(att.modulate.a,1.0) and is_equal_approx(defense.modulate.a,1.0) and not panel.get_node("idWei").visible and absf(panel.get_node("idEffect").rotation_degrees)>0.0,"RESULT_TIMELINE_END"): return false
    if visual:
        await process_frame
        await RenderingServer.frame_post_draw
        var img: Image=root.get_texture().get_image()
        if img==null or img.save_png(OS.get_environment("JN_O13_STAGE93D6N_SHOTS").path_join("CultivationResult.png"))!=OK: return check(false,"RESULT_SHOT")
    if not check(true,"RESULT_SHOT"): return false
    if not check(hit("idGetPrize") and not is_instance_valid(page.get("result93")) and head()==h and report()["active"],"RESULT_CLOSE_NO_WRITE"): return false
    return true

func _run() -> void:
    var mode: String=OS.get_environment("JN_O13_STAGE93D6N_MODE");visual=OS.get_environment("JN_O13_STAGE93D6N_VISUAL")=="1"
    var case_id: String=OS.get_environment("JN_O13_STAGE93D6Q2_CASE")
    if not check(mode in ["COMMIT","REOPEN"] and case_id in ["SINGLE","DUAL"],"MODE"): return
    scene=load("res://Main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(scene.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=scene.get("_a5_ui_account") as RefCounted
    var store: RefCounted=account.get("_store") as RefCounted
    if not check(int(head()["generation"])==(202 if mode=="COMMIT" else 204) and int(head()["master_blocked"])==14 and not head()["real_player_bound"] and account.call("magic93_q2_enabled"),"HEAD"): return
    if mode=="COMMIT":
        var h: Dictionary=head().duplicate(true)
        if not check(account.call("magic93_q2_provision_test",202,str(h["token"])).get("published",false) and int(head()["generation"])==203,"SETUP_COMMIT"): return
        if not check(head()["state"]["resources"]==h["state"]["resources"] and not account.call("magic93_q2_provision_test",202,str(h["token"])).get("published",false),"SETUP_FENCE"): return
    var quick: Dictionary=scene.get("quick_buttons");var entry: BaseButton=quick.get("idFenJie") as BaseButton
    if not check(entry!=null and not entry.disabled,"ENTRY"): return
    entry.pressed.emit();page=scene.get("native_page_layer") as Control
    if not check(is_instance_valid(page) and page.name=="UIPeiYang" and hit("idPage2") and hit("idSelectPeiYangBtn") and select_card(),"CULT_PAGE"): return
    if mode=="COMMIT":
        var h: Dictionary=head().duplicate(true);var raw: Dictionary=view()["packet"]
        if not check(view()["phase"]=="MATERIAL" and raw["m_forms"].size()==(2 if case_id=="DUAL" else 1) and raw["m_make_item"]["m_card_inst_id"]==[10001,935],"SOURCE_FORMS"): return
        var normalized: Dictionary=raw.duplicate(true);normalized["m_forms"]=[]
        if not check((store.call("magic93_j_offer",h["state"],normalized) as Dictionary).is_empty() and (account.call("magic93_j_issue",1164,raw,203,str(h["token"])) as Dictionary).is_empty(),"OLD_AND_CONFIRM_FENCE"): return
        if not check(hit("idPeiYang") and is_instance_valid(page.get("q2_confirm93")) and report()["pending"].is_empty() and head()==h,"CONFIRM_OPEN"): return
        var dlg: Control=page.get("q2_confirm93") as Control
        var txt: Label=dlg.find_child("idRichContent",true,false) as Label
        if not check(txt!=null and txt.text=="材料中的舰娘已在编队中,确定突破吗？" and dlg.find_child("idCancel",true,false)==null and dlg.find_child("idOk",true,false)!=null,"SOURCE_DIALOG"): return
        if not check(await shot("InFormConfirmation"),"SHOT"): return
        if not check(hit("idCloseBtn") and not is_instance_valid(page.get("q2_confirm93")) and head()==h and report()["pending"].is_empty(),"CANCEL_NO_WRITE"): return
        if not check(hit("idPeiYang") and hit("idOk") and report()["pending"]["packet"]==raw and head()==h,"CONFIRMED_1164"): return
        var ticket: String=str(report()["pending"]["ticket"])
        if not check(not accept(1164,1,null,"WRONG").get("published",false) and not accept(1054,1,null).get("published",false) and head()==h,"WRONG_CORRELATION"): return
        if not check(not accept(1164,2,{}).get("published",false) and not accept(1164,1,{}).get("published",false) and head()==h,"WRONG_BODY"): return
        if not check(not accept(1164,2,null).get("published",false) and report()["pending"].is_empty() and not accept(1164,1,null,ticket).get("published",false) and head()==h,"NG_AND_LATE"): return
        if not check(hit("idPeiYang") and hit("idOk") and report()["pending"]["packet"]==raw,"REISSUE"): return
        ticket=str(report()["pending"]["ticket"])
        if not check(not is_instance_valid(page.get("result93")),"NO_PREMATURE_RESULT"): return
        var result: Dictionary=accept(1164,1,null)
        if not check(result.get("published",false) and int(head()["generation"])==204,"ATOMIC_COMMIT"): return
        if not check(not accept(1164,1,null,ticket).get("published",false) and int(head()["generation"])==204,"DUPLICATE"): return
        if not await result_checks(): return
    if not check(int(card935()["m_card_id"])==158301102 and card935(10001).is_empty(),"MATERIAL_CONSUMED"): return
    if not check(store.call("_same",head()["state"]["forms"],[{"m_form_idx":0,"m_slots":[{"m_card_inst_id":902,"m_pos":0},{"m_card_inst_id":901,"m_pos":2}]},{"m_form_idx":8,"m_slots":[{"m_card_inst_id":904,"m_pos":0}]}]),"FORMS_NO_DANGLING"): return
    var bag: Array=head()["state"]["bag"];var found: int=0
    for gear in bag:
        if int(gear["m_fabao_inst_id"])==713: found+=1
    if not check(found==1 and (case_id!="DUAL" or int(bag[-1]["m_fabao_inst_id"])==713),"GEAR_RETURN"): return
    if not check(int(head()["state"]["resources"]["m_money"])==2542 and view()["phase"]=="FEED" and view()["cap"]==30 and report()["missing"].is_empty(),"FINAL_RESOURCES_AND_VIEW"): return
    if not check(not is_instance_valid(page.get("result93")),"NO_REOPEN_RESULT"): return
    if not check(hit("idPage1") and hit("idNewClose") and scene.get("native_page_layer")==null,"RETURN_MAIN"): return
    print("93D6R_PASS mode="+mode+" checks="+str(count));finish(0)
