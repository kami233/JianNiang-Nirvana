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
func card935() -> Dictionary:
    for c in head()["state"]["cards"]:
        if int(c["m_card_inst_id"])==935: return c
    return {}
func stock(item: int) -> int: return int(head()["state"]["resources"]["items"].get(str(item),0))
func shot(id: String) -> bool:
    if id!="__NO_OLD_SHOT__": return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(OS.get_environment("JN_O13_STAGE93D6N_SHOTS").path_join(id+".png"))==OK
func food_labels() -> bool:
    for i in range(1,5):
        var n: Label=page.find_child("idHGItem"+str(i)+"Lab",true,false) as Label
        if n==null or n.text!="+"+str([1,2,5,10][i-1]) or not n.is_visible_in_tree(): return false
    return page.find_child("idHGItem5",true,false)!=null and page.find_child("idHaoGanDuBuButtonsLayer5",true,false)==null
func selector_hp_witness(mode: String) -> bool:
    var row: Control=page.find_child("CultCard_935",true,false) as Control
    if not is_instance_valid(row): return false
    var timer: Control=row.get_node_or_null("idXueLiangProgress") as Control
    var icon: TextureRect=row.get_node_or_null("idHpImg") as TextureRect
    var att: Label=row.get_node_or_null("idAtt") as Label
    var defense: Label=row.get_node_or_null("idDef") as Label
    if timer==null or icon==null or att==null or defense==null: return false
    var hp: Label=timer.get_node_or_null("idHp") as Label
    var under: TextureRect=timer.get_node_or_null("HpUnderlay") as TextureRect
    var fill: TextureProgressBar=timer.get_node_or_null("HpFill") as TextureProgressBar
    if hp==null or under==null or fill==null or under.texture==null or fill.texture_progress==null: return false
    var expected_max: int=7123 if mode=="COMMIT" else 8008
    var expected_att: String="16233" if mode=="COMMIT" else "18500"
    var expected_def: String="2001" if mode=="COMMIT" else "2275"
    var anchor: Vector2=hp.position+Vector2(0,hp.size.y*0.5)
    var row_anchor: Vector2=timer.position+anchor
    var label_bottom: float=timer.position.y+hp.position.y+hp.size.y
    print("93D6NH_HP_WITNESS "+JSON.stringify({"mode":mode,"hp":hp.text,"attack":att.text,"defense":defense.text,"hp_anchor":str(row_anchor),"hp_rect":str(hp.get_global_rect()),"attack_rect":str(att.get_global_rect()),"bar_ratio":fill.ratio,"icon_rect":str(icon.get_rect())}))
    return hp.text=="1701/"+str(expected_max) and att.text==expected_att and defense.text==expected_def and hp.is_visible_in_tree() and hp.get_line_count()==1 and hp.get_visible_line_count()==1 and timer.size.is_equal_approx(Vector2(185,4)) and (timer.position+timer.size*0.5).is_equal_approx(Vector2(277,79)) and anchor.is_equal_approx(Vector2(3,-11)) and hp.size.y>=hp.get_combined_minimum_size().y and label_bottom<att.position.y and icon.size.is_equal_approx(Vector2(34,34)) and (icon.position+Vector2(icon.size.x*0.5,icon.size.y)).is_equal_approx(Vector2(166,88)) and under.texture.resource_path=="res://legacy_res/UIProgress/exp_card_con.png" and (under.position+under.size*0.5).is_equal_approx(timer.size*0.5) and fill.texture_progress.resource_path=="res://legacy_res/UIProgress/exp_card_bg.png" and fill.size.is_equal_approx(timer.size) and fill.position.is_equal_approx(Vector2.ZERO) and fill.fill_mode==TextureProgressBar.FILL_LEFT_TO_RIGHT and is_equal_approx(fill.value,1701.0) and is_equal_approx(fill.max_value,float(expected_max)) and is_equal_approx(fill.ratio,1701.0/float(expected_max))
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
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    scene=load("res://Main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(scene.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=scene.get("_a5_ui_account") as RefCounted
    if not check(int(head()["generation"])==(201 if mode=="COMMIT" else 203) and int(head()["master_blocked"])==14 and not head()["real_player_bound"],"PRIVATE_HEAD"): return
    var quick: Dictionary=scene.get("quick_buttons");var entry: BaseButton=quick.get("idFenJie") as BaseButton
    if not check(entry!=null and not entry.disabled,"FORMAL_ENTRY"): return
    entry.pressed.emit();page=scene.get("native_page_layer") as Control
    if not check(is_instance_valid(page) and page.name=="UIPeiYang" and page.call("hatch_report93")["missing"].is_empty(),"SAME_PAGE"): return
    var hatch: Dictionary=head()["state"]["packet_context"]["m_hatch_info"].duplicate(true)
    if not check(hit("idPage2") and view()["phase"]=="SELECT" and hit("idSelectPeiYangBtn"),"CULT_ENTRY"): return
    if not check(page.find_child("CultCard_935",true,false)!=null and page.find_child("CultCard_901",true,false)==null,"SOURCE_DOMAIN"): return
    if not check(hit("idClassPage2") and page.find_child("CultCard_935",true,false)==null,"MONSTER_FILTER"): return
    if not check(hit("idClassPage3") and page.find_child("CultCard_935",true,false)!=null and report()["missing"].is_empty(),"BOSS_FILTER"): return
    await process_frame
    if not check(selector_hp_witness(mode),"SELECTOR_HP_SOURCE_ANCHOR_AND_VALUES"): return
    if not check(await shot("CultivationSelector"),"SHOT_SELECTOR"): return
    if not check(select_card() and view()["selected"]==935 and report()["missing"].is_empty(),"SELECT_INSTANCE"): return
    if mode=="COMMIT":
        if not check(view()["phase"]=="FEED" and view()["level"]==24 and view()["cap"]==25 and view()["exp"]==0,"FEED_STATE"): return
        if not check(view()["stats"]=={"hp":7123,"att":16233,"def":2001},"SOURCE_BASE_STATS"): return
        if not check(food_labels() and enabled("idHaoGanDuBuButtonsLayer4"),"FOOD_LABELS"): return
        if not check(await shot("CultivationFeed"),"SHOT_FEED"): return
        var before_food: int=stock(7018)
        if not check(hit("idHaoGanDuBuButtonsLayer4") and report()["pending"].get("request_code")==2004 and report()["pending"].get("packet")=={"m_card_inst_id":935,"mitem_id":7018},"NATIVE_2004"): return
        if not check(not enabled("idPage1") and not enabled("idNewClose") and not enabled("idHaoGanDuBuButtonsLayer4"),"PENDING_FENCE"): return
        var feed: Dictionary={"m_new_level":25,"m_new_exp":0}
        if not check(not accept(2004,9009221,feed,"WRONG").get("ok",false) and int(head()["generation"])==201,"WRONG_TICKET"): return
        if not check(accept(2004,9009221,feed).get("published",false) and int(head()["generation"])==202 and stock(7018)==before_food-1,"FEED_COMMIT"): return
        if not check(view()["phase"]=="MATERIAL" and view()["level"]==25 and view()["recipe_id"]==12049 and view()["material_slots"]==5 and page.find_child("idHaoganDuButtons",true,false)==null and enabled("idPeiYang"),"MAX_MATERIAL_SWITCH"): return
        if not check(view()["packet"]["m_make_item"]["m_card_inst_id"]==[10001,935] and (page.find_child("idCostMoney",true,false) as Label).text=="2000","MATERIAL_AND_COST"): return
        if not check(await shot("CultivationMaterial"),"SHOT_MATERIAL"): return
        var h_before: Dictionary=head().duplicate(true)
        if not check(hit("idMaterialCardTap") and report()["material_picker"].get("rows",[])==[10001] and report()["material_picker"].get("missing",[]).is_empty(),"MATERIAL_PICKER_SOURCE_ROWS"): return
        print("93D6O_MATERIAL_WITNESS "+JSON.stringify(report()["material_picker"]))
        var picker: Control=page.get("material_picker93") as Control
        if not check(picker.find_child("idGo",true,false)==null and picker.find_child("idLianGong",true,false)==null and picker.find_child("idChuanDai",true,false)==null and (picker.find_child("idMainTitle",true,false) as Label).text=="选择材料","MATERIAL_SOURCE_MODE"): return
        if not check(await shot("CultivationMaterialPicker"),"SHOT_PICKER"): return
        (picker.find_child("idOk",true,false) as BaseButton).pressed.emit()
        if not check(is_instance_valid(page.get("material_picker93")) and (picker.find_child("idMaterialMessage",true,false) as Label).text=="你选择的材料数量不对" and head()==h_before,"EMPTY_OK_NO_WRITE"): return
        (picker.find_child("idWinClose",true,false) as BaseButton).pressed.emit()
        if not check(report()["material_picker"].is_empty() and view()["selected_material"]==0 and head()==h_before,"MATERIAL_CANCEL_NO_WRITE"): return
        if not check(hit("idMaterialCardTap"),"MATERIAL_REOPEN"): return
        picker=page.get("material_picker93") as Control
        var row: Control=picker.find_child("CardInstance_10001",true,false) as Control
        if not check(row!=null and row.find_child("idRowTap",true,false)!=null,"MATERIAL_EXACT_CELL"): return
        (row.find_child("idRowTap",true,false) as BaseButton).pressed.emit()
        if not check(report()["material_picker"].is_empty() and view()["selected_material"]==10001 and view()["packet"]["m_make_item"]["m_card_inst_id"]==[10001,935] and head()==h_before,"SINGLE_TAP_EXPLICIT_SELECTION"): return
        if not check(hit("idMaterialCardTap"),"MATERIAL_REOPEN_SELECTED"): return
        picker=page.get("material_picker93") as Control
        if not check(report()["material_picker"].get("initial",0)==10001 and (picker.find_child("idCheckBoxSelect",true,false) as Control).visible,"SELECTION_RESTORED"): return
        # A two-row read-only rendering fixture, not a second account or
        # fabricated persisted ledger. It cannot reach c93_material_choose.
        var real_rows: Dictionary=picker.get("material_rows")
        var a: Dictionary=real_rows[10001].duplicate(true)
        var b: Dictionary=a.duplicate(true);b["instance_id"]=10002
        var preview: Control=preload("res://scripts/original_brain/original_cultivation_material_picker_stage93d6o.gd").new();page.add_child(preview)
        var picked: Array=[];preview.connect("material_selected",func(iid: int): picked.append(iid))
        if not check(preview.call("bind_material_rows",[a,b],0) and preview.call("report")["rows"]==[10001,10002],"MULTI_VIEW_FIXTURE_ROWS"): return
        var alt: Control=preview.find_child("CardInstance_10002",true,false) as Control
        (alt.find_child("idRowTap",true,false) as BaseButton).pressed.emit()
        if not check(picked==[10002] and head()==h_before and view()["selected_material"]==10001,"MULTI_VIEW_FIXTURE_SELECT_SECOND"): return
        page.remove_child(preview);preview.queue_free()
        # Attempt a non-roster material through the real parent callback;
        # it must not replace the chosen instance or issue a request.
        page.call("c93_material_choose",10002,935,int(head()["generation"]),str(head()["token"]))
        if not check(report()["material_picker"].is_empty() and view()["selected_material"]==10001 and report()["pending"].is_empty() and head()==h_before,"FOREIGN_MATERIAL_REJECT"): return
        if not check(hit("idMaterialCardTap"),"MATERIAL_REOPEN_STALE"): return
        page.call("c93_material_choose",10001,935,int(head()["generation"])-1,str(head()["token"]))
        if not check(report()["material_picker"].is_empty() and view()["selected_material"]==10001 and head()==h_before,"STALE_SELECTION_REJECT"): return

        if not check(hit("idPeiYang") and report()["pending"].get("request_code")==1164 and report()["pending"]["packet"]["m_make_item"]["m_card_inst_id"]==[10001,935],"NATIVE_1164"): return
        var ticket: String=str(report()["pending"]["ticket"])
        if not check(not accept(1164,9009221,feed).get("ok",false) and int(head()["generation"])==202,"WRONG_ACK"): return
        if not check(not is_instance_valid(page.get("result93")) and page.get("phase_bubble93")==null,"NO_PREMATURE_RESULT"): return
        if not check(accept(1164,1,null).get("published",false) and int(head()["generation"])==203,"EVOLVE_COMMIT"): return
        if not check(not accept(1164,1,null,ticket).get("ok",false) and int(head()["generation"])==203,"DUPLICATE_ACK"): return
        if not await result_checks(): return
    if not check(int(card935()["m_card_id"])==158301102 and int(card935()["m_level"])==25 and view()["phase"]=="FEED" and view()["cap"]==30 and view()["selected"]==935,"FINAL_STAGE"): return
    if not check(page.call("c93_card",10001).is_empty() and head()["state"]["packet_context"]["m_hatch_info"]==hatch and report()["missing"].is_empty() and report()["pending"].is_empty(),"ASSET_AND_HATCH"): return
    if not check(await shot("CultivationAfter"),"SHOT_AFTER"): return
    if not check(not is_instance_valid(page.get("result93")) and page.get("phase_bubble93")==null,"NO_REOPEN_RESULT"): return
    if not check(hit("idPage1") and not report()["active"] and page.call("hatch_report93")["missing"].is_empty(),"RETURN_HATCH_TAB"): return
    if not check(hit("idNewClose") and scene.get("native_page_layer")==null,"RETURN_MAIN"): return
    print("93D6R_PASS mode="+mode+" checks="+str(count));finish(0)
