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
        push_error("93D6P_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6P_CHECK_PASS "+tag);return true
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
    if not visual or id!="PersistedMaterialPicker": return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(OS.get_environment("JN_O13_STAGE93D6N_SHOTS").path_join(id+".png"))==OK
func _run() -> void:
    var mode: String=OS.get_environment("JN_O13_STAGE93D6N_MODE");visual=OS.get_environment("JN_O13_STAGE93D6N_VISUAL")=="1"
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    scene=load("res://Main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(scene.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=scene.get("_a5_ui_account") as RefCounted
    if not check(int(head()["generation"])==(202 if mode=="COMMIT" else 204) and int(head()["master_blocked"])==14 and not head()["real_player_bound"],"HEAD"): return
    if mode=="COMMIT":
        var h: Dictionary=head().duplicate(true)
        if not check(card935(10002).is_empty() and not card935(10001).is_empty(),"SEED_EXACT"): return
        var old_material: Dictionary=card935(10001).duplicate(true)
        var r: Dictionary=account.call("magic93_j_provision_test",202,str(h["token"]))
        if not check(r.get("published",false) and int(head()["generation"])==203 and int(card935(10002)["m_level"])==2 and card935(10001)==old_material,"STOCK_COMMIT"): return
        if not check(head()["state"]["forms"]==h["state"]["forms"] and head()["state"]["resources"]==h["state"]["resources"] and not account.call("magic93_j_provision_test",202,str(h["token"])).get("published",false),"STOCK_SCOPE"): return
    var quick: Dictionary=scene.get("quick_buttons");var entry: BaseButton=quick.get("idFenJie") as BaseButton
    if not check(entry!=null and not entry.disabled,"ENTRY"): return
    entry.pressed.emit();page=scene.get("native_page_layer") as Control
    if not check(is_instance_valid(page) and page.name=="UIPeiYang" and hit("idPage2") and hit("idSelectPeiYangBtn") and select_card(),"CULT_PAGE"): return
    if mode=="COMMIT":
        var h: Dictionary=head().duplicate(true)
        if not check(view()["phase"]=="MATERIAL" and view()["material_candidates"]==2 and view()["packet"]["m_make_item"]["m_card_inst_id"]==[10002,935],"SOURCE_DEFAULT_HIGHEST"): return
        if not check(hit("idMaterialCardTap") and report()["material_picker"]["rows"]==[10002,10001],"REAL_TWO_ROWS"): return
        var picker: Control=page.get("material_picker93") as Control
        if not check(await shot("PersistedMaterialPicker"),"SHOT"): return
        (picker.find_child("idWinClose",true,false) as BaseButton).pressed.emit()
        if not check(head()==h and report()["material_picker"].is_empty() and view()["packet"]["m_make_item"]["m_card_inst_id"]==[10002,935],"CANCEL_NO_WRITE"): return
        if not check(hit("idMaterialCardTap"),"REOPEN_PICKER"): return
        picker=page.get("material_picker93") as Control
        var row: Control=picker.find_child("CardInstance_10001",true,false) as Control
        (row.find_child("idRowTap",true,false) as BaseButton).pressed.emit()
        if not check(view()["selected_material"]==10001 and view()["packet"]["m_make_item"]["m_card_inst_id"]==[10001,935] and head()==h,"EXPLICIT_SECOND"): return
        if not check(hit("idPeiYang") and report()["pending"]["packet"]["m_make_item"]["m_card_inst_id"]==[10001,935],"NATIVE_1164"): return
        var ticket: String=str(report()["pending"]["ticket"])
        if not check(not accept(1164,1,null,"WRONG").get("published",false) and head()==h,"WRONG_TICKET"): return
        if not check(accept(1164,1,null).get("published",false) and int(head()["generation"])==204,"COMMIT"): return
        if not check(not accept(1164,1,null,ticket).get("published",false) and int(head()["generation"])==204,"DUPLICATE"): return
    if not check(int(card935()["m_card_id"])==158301102 and card935(10001).is_empty() and int(card935(10002)["m_level"])==2,"EXACT_CONSUMPTION"): return
    if not check(int(head()["state"]["resources"]["m_money"])==2542 and view()["phase"]=="FEED" and view()["cap"]==30 and report()["missing"].is_empty(),"FINAL_RESOURCES_AND_VIEW"): return
    if not check(hit("idPage1") and hit("idNewClose") and scene.get("native_page_layer")==null,"RETURN_MAIN"): return
    print("93D6P_PASS mode="+mode+" checks="+str(count));finish(0)
