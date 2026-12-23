extends SceneTree
const Reader=preload("res://scripts/original_brain/original_formmain_relation_power_stage93d6t5b.gd")
const Power=preload("res://scripts/original_brain/original_formation_power_readonly_stage93d6t5.gd")
var main: Node
var account: RefCounted
var store: RefCounted
var done: bool=false
var count: int=0
var mode: String
func _initialize() -> void:
    create_timer(150.0,true,false,true).timeout.connect(func():
        if not done: finish(3))
    call_deferred("_run")
func finish(code: int) -> void:
    if done: return
    done=true
    if is_instance_valid(main):
        main.call("_close_native_page")
        if main.get("_a5_ui_account")!=null and not main.call("detach_a5_test_ui"): code=2
        main.queue_free()
    quit(code)
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T5B1_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T5B1_CHECK_PASS "+tag);return true
func page() -> Control: return main.get("native_page_layer") as Control
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func entry() -> bool:
    if is_instance_valid(page()): return false
    var b: BaseButton=main.get("quick_buttons").get("idZhenXing") as BaseButton
    if b==null: b=main.get("button_nodes").get("idZhenXing") as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit();return is_instance_valid(page())
func select_cell(i: int) -> bool:
    var cell: Node=page().find_child("FormCell_"+str(i),true,false)
    if cell==null: return false
    var b: BaseButton=cell.find_child("idSprite",true,false) as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit();return true
func validate_page(iid: int,expected: Dictionary,h: Dictionary) -> bool:
    var d: Dictionary=page().call("relation_power_report93")
    print("93D6T5B1_PAGE "+JSON.stringify(d))
    if d.is_empty() or int(d.get("iid",0))!=iid or int(d.get("generation",0))!=int(h["generation"]) or d.get("token","")!=h["token"]: return false
    for k in ["card_id","power","relations","equipment"]:
        if not same(d[k],expected[k]): return false
    var cap: Label=page().find_child("idZhandouli",true,false) as Label
    if cap==null or cap.text!=str(int(expected["power"])) or cap.get_theme_font_size("font_size")!=35 or cap.get_theme_color("font_color")!=Color("ffeba3"): return false
    var rows: Array=expected["relations"]
    for i in range(4):
        var r: Dictionary=rows[i] if i<rows.size() else {}
        var l: Label=page().find_child("idJiban"+str(i+1),true,false) as Label
        if l==null or l.text!=("["+str(r["name"])+"]" if not r.is_empty() else "") or l.get_theme_font_size("font_size")!=25 or l.get_theme_color("font_color")!=Color("ffd15f" if r.get("second",false) else "afafaf"): return false
    var eq: RichTextLabel=page().find_child("idZhuangbei1",true,false) as RichTextLabel
    if expected["equipment"].is_empty():
        if eq!=null: return false
    else:
        var e: Dictionary=expected["equipment"][0]
        if eq==null or eq.get_parsed_text().strip_edges()!="• "+str(e["parts"][0]["text"]) or eq.get_meta("source_link","")!=e["source"] or not same(eq.get_meta("source_parts",[]),e["parts"]) or eq.get_theme_color("default_color")!=Color("ffd15f" if e["active"] else "afafaf"): return false
        if eq.position.x!=285 or eq.size.x!=230 or not is_equal_approx(eq.position.y+eq.get_theme_font("normal_font").get_height(25)*0.5,617.0) or eq.get_theme_font_size("normal_font_size")!=25 or eq.get_theme_constant("line_separation")!=15 or eq.get_meta("navigation_ready",true): return false
    return page().call("report").get("missing",[]).is_empty() and same(h,account.call("account_view"))
func buttons_magic(expected: bool) -> bool:
    for id in ["idLianGong","idTupo","idBtnForm"]:
        var b: BaseButton=page().find_child(id,true,false) as BaseButton
        if b==null or b.disabled!=(not expected or id=="idBtnForm"): return false
        if expected and id!="idBtnForm" and (b.get_meta("source_route","")!="PeiYang" or not b.get_meta("entry_read_only",false)): return false
    return true
func magic_open(id: String,h: Dictionary) -> bool:
    var b: BaseButton=page().find_child(id,true,false) as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit()
    var v: Control=page().get("_t5b1_growth_page") as Control
    if not is_instance_valid(v) or not v.is_visible_in_tree() or page().get("_panel").visible: return false
    var rep: Dictionary=v.get("cultivation_report93")
    if int(rep.get("selected",0))!=935 or int(rep.get("generation",0))!=int(h["generation"]): return false
    if not v.call("quote93",2004,{"m_card_inst_id":935,"mitem_id":7018}).is_empty(): return false
    v.call("submit93",2004,{"m_card_inst_id":935,"mitem_id":7018})
    return v.call("hatch_report93")["pending"].is_empty() and same(h,account.call("account_view"))
func magic_close(h: Dictionary,expected: Dictionary) -> bool:
    var v: Control=page().get("_t5b1_growth_page") as Control
    if not is_instance_valid(v): return false
    var back: BaseButton=v.find_child("idNewClose",true,false) as BaseButton
    if back==null or back.disabled: return false
    back.pressed.emit()
    var r: Dictionary=page().call("relation_power_report93")
    return not is_instance_valid(page().get("_t5b1_growth_page")) and page().get("_panel").visible and int(r.get("iid",0))==935 and int(r.get("power",0))==int(expected["power"]) and same(h,account.call("account_view"))
func shot(name_: String) -> bool:
    var path: String=OS.get_environment("JN_O13_T5B1_SHOTS")
    if path.is_empty(): return true
    await process_frame;await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(path.path_join(name_+".png"))==OK
func _run() -> void:
    mode=OS.get_environment("JN_O13_STAGE93D6T4_MODE")
    var oracle: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T5B1_ORACLE")))
    if not check(mode in ["BASE","GROWN"] and oracle is Dictionary,"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var h: Dictionary=account.call("account_view");var gen: int=205 if mode=="BASE" else 212;var token: String=str(h.get("token",""))
    if not check(int(h.get("generation",0))==gen and token.length()==64 and store.call("support93_t3_scope") and not account.call("support93_ui_scope"),"HEAD"): return
    var ref_: Dictionary=oracle[str(gen)]["cards"]
    var reader: RefCounted=Reader.new()
    if not check(reader.call("read",account,gen-1,token,901).is_empty() and reader.call("read",account,gen,"0".repeat(64),901).is_empty() and reader.call("read",account,gen,token,0).is_empty(),"STALE_FENCE"): return
    var old: RefCounted=Power.new()
    for iid in [901,902]:
        var p: Dictionary=old.call("read",account,gen,token,iid)
        if not check(p.get("ok",false) and int(p["cap"])==int(ref_[str(iid)]["power"]),"OLD_POWER_"+str(iid)): return
    var support: Dictionary=reader.call("read",account,gen,token,935)
    var ok: bool=not support.is_empty() and int(support.get("power",0))==int(ref_["935"]["power"])
    if ok:
        for k in ["hp","att","def"]: ok=ok and int(support["power_attributes"][k])==int(oracle[str(gen)]["support"]["power_attrs"][k])
    if not check(ok,"SUPPORT_POWER_CONTEXT"): return
    if not check(entry(),"NATIVE_ENTRY"): return
    if not check(select_cell(0) and validate_page(902,ref_["902"],h),"PAGE_902"): return
    if not check(buttons_magic(false),"ORDINARY_FENCE"): return
    if not check(await shot("RelationPower_Dingyuan"),"SHOT_902"): return
    if not check(select_cell(1) and validate_page(901,ref_["901"],h),"PAGE_901"): return
    if not check(await shot("RelationPower_Ninghai"),"SHOT_901"): return
    if not check(select_cell(5) and validate_page(935,ref_["935"],h),"PAGE_935"): return
    if not check(buttons_magic(true),"MAGIC_BUTTON_STATE"): return
    if not check(await shot("RelationPower_Kraken"),"SHOT_935"): return
    if not check(magic_open("idLianGong",h),"MAGIC_UPGRADE_NAV"): return
    if not check(await shot("MagicCultivationFromForm"),"MAGIC_SHOT"): return
    if not check(magic_close(h,ref_["935"]),"MAGIC_UPGRADE_RETURN"): return
    if not check(magic_open("idTupo",h),"MAGIC_TUPO_NAV"): return
    if not check(magic_close(h,ref_["935"]),"MAGIC_TUPO_RETURN"): return
    if not check(select_cell(1) and validate_page(901,ref_["901"],h),"RESELECT_901"): return
    main.call("_close_native_page");await process_frame;await process_frame
    if not check(entry() and select_cell(1) and validate_page(901,ref_["901"],h),"REOPEN_PAGE"): return
    # Detached positive projection, using exactly the T5A double-HP membership graph.
    var rel: RefCounted=reader.get("relation") as RefCounted
    var raw: Dictionary=rel.call("raw",156502004)
    var forms: Dictionary={"0":[{"inst_id":901,"card_id":156502004},{"inst_id":902,"card_id":156502005}],"8":[{"inst_id":903,"card_id":146502004}]}
    var positive: Array=reader.call("display_rows",raw,901,forms);var actual: Dictionary={}
    for r in positive:
        var item: Dictionary=r.duplicate(true);var key: String=str(item["group"]);item.erase("group");actual[key]=item
    if not check(same(actual,oracle["positive"]) and positive.size()==3 and positive[0]["second"] and positive[1]["second"] and not positive[2]["second"],"ACTIVE_PROJECTION"): return
    var eq: Array=reader.call("equipment_rows",raw,{"m_slots":[{"m_fabao":{"m_fabao_id":226542001}}]})
    if not check(eq.size()==1 and eq[0]["active"] and eq[0]["parts"][0]["route"]=="CREATE_226542001","EQUIPMENT_MATCH_PROJECTION"): return
    if not check(same(h,account.call("account_view")),"READ_NO_WRITE"): return
    print("93D6T5B1_PASS mode="+mode+" checks="+str(count));finish(0)
