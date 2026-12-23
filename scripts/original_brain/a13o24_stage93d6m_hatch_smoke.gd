extends SceneTree
var scene: Node
var account: RefCounted
var page: Control
var count: int=0
var done: bool=false
var visual: bool=false
func _initialize() -> void:
    create_timer(180.0,true,false,true).timeout.connect(func():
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
        push_error("93D6M_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6M_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func report() -> Dictionary: return page.call("hatch_report93")
func phase() -> String: return str(report()["projection"]["phase"])
func hit(id: String) -> bool:
    var b: BaseButton=page.find_child(id,true,false) as BaseButton
    if b==null or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit();return true
func enabled(id: String) -> bool:
    var b: BaseButton=page.find_child(id,true,false) as BaseButton
    return b!=null and not b.disabled and b.is_visible_in_tree()
func accept(code: int,ack: int,body: Dictionary) -> Dictionary:
    return page.call("accept_hatch93",str(report()["pending"].get("ticket","")),code,122,ack,body)
func shot(id: String) -> bool:
    if not visual or (OS.get_environment("JN_O13_STAGE93D6MH_SELECTOR_ONLY")=="1" and id!="Selector"): return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and img.save_png(OS.get_environment("JN_O13_STAGE93D6M_SHOTS").path_join(id+".png"))==OK
func quantity_geometry(row: Control,have: int,need: int) -> bool:
    if row==null: return false
    var caption: Label=row.get_node_or_null("idQuantityCaption") as Label
    var owned: Label=row.get_node_or_null("idHasNum") as Label
    var needed: Label=row.get_node_or_null("idNeedNum") as Label
    if caption==null or owned==null or needed==null: return false
    return caption.text=="数量:" and owned.text==str(have) and needed.text=="/"+str(need) and is_equal_approx(caption.position.x,440.0) and is_equal_approx(owned.position.x+owned.size.x,560.0) and is_equal_approx(needed.position.x,560.0) and is_equal_approx(caption.position.y+caption.size.y*0.5,24.0) and is_equal_approx(owned.position.y+owned.size.y*0.5,24.0) and is_equal_approx(needed.position.y+needed.size.y*0.5,24.0) and owned.horizontal_alignment==HORIZONTAL_ALIGNMENT_RIGHT and caption.horizontal_alignment==HORIZONTAL_ALIGNMENT_LEFT and needed.horizontal_alignment==HORIZONTAL_ALIGNMENT_LEFT and caption.get_theme_color("font_color").is_equal_approx(Color("FFFDF5")) and owned.get_theme_color("font_color").is_equal_approx(Color("FFD15F" if have>=need else "FF3636")) and needed.get_theme_color("font_color").is_equal_approx(Color("FFD15F")) and caption.get_theme_font_size("font_size")==25 and owned.get_theme_font_size("font_size")==25 and needed.get_theme_font_size("font_size")==25
func quantity_cases() -> bool:
    var actual: Control=page.find_child("Core_648201002",true,false) as Control
    if not quantity_geometry(actual,3,3): return false
    var probe:=Control.new();page.add_child(probe);probe.hide()
    page.call("selector_quantity93",probe,321,3)
    var wide_ok: bool=quantity_geometry(probe,321,3)
    page.remove_child(probe);probe.free()
    var low:=Control.new();page.add_child(low);low.hide()
    page.call("selector_quantity93",low,1,3)
    var low_ok: bool=quantity_geometry(low,1,3)
    page.remove_child(low);low.free()
    if wide_ok and low_ok: print("93D6MH_QUANTITY_GEOMETRY PASS 3/3 321/3 1/3")
    return wide_ok and low_ok
func _run() -> void:
    var case_id: String=OS.get_environment("JN_O13_STAGE93D6M_CASE");var mode: String=OS.get_environment("JN_O13_STAGE93D6M_MODE");visual=OS.get_environment("JN_O13_STAGE93D6M_VISUAL")=="1"
    if not check(case_id in ["BEGIN_CLAIM","MUTATION"] and mode in ["COMMIT","REOPEN"],"MODE"): return
    scene=load("res://Main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(scene.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=scene.get("_a5_ui_account") as RefCounted
    var expected_gen: int=160 if case_id=="BEGIN_CLAIM" else 164
    if mode=="REOPEN": expected_gen=162 if case_id=="BEGIN_CLAIM" else 165
    if not check(int(head()["generation"])==expected_gen and int(head()["master_blocked"])==14 and not head()["real_player_bound"],"PRIVATE_HEAD"): return
    var quick: Dictionary=scene.get("quick_buttons");var entry: BaseButton=quick.get("idFenJie") as BaseButton
    if not check(entry!=null and not entry.disabled,"FORMAL_ENTRY"): return
    entry.pressed.emit();page=scene.get("native_page_layer") as Control
    if not check(is_instance_valid(page) and page.name=="UIPeiYang","NATIVE_PAGE"): return
    if not check(report()["missing"].is_empty(),"ASSETS"): return
    if mode=="COMMIT" and case_id=="BEGIN_CLAIM":
        if not check(phase()=="IDLE" and enabled("idSelectFuHuaBtn"),"IDLE"): return
        if not check(await shot("Idle"),"SHOT_IDLE"): return
        if not check(hit("idSelectFuHuaBtn") and page.find_child("UIFuHuaSelect",true,false)!=null,"SELECTOR"): return
        if not check(report()["missing"].is_empty() and quantity_cases(),"CORE_ROW"): return
        if not check(await shot("Selector"),"SHOT_SELECTOR"): return
        if not check(hit("idCoreSelect") and report()["pending"].get("request_code")==2001,"NATIVE_2001"): return
        var begin_body: Dictionary={"m_target_item_id":148201002,"m_quantity":0,"m_begin_time":1700000000}
        if not check(not accept(2001,9002006,begin_body).get("ok",false) and int(head()["generation"])==160,"WRONG_ACK"): return
        if not check(accept(2001,9009220,begin_body).get("published",false) and int(head()["generation"])==161,"BEGIN_COMMIT"): return
        if not check(phase()=="INCUBATING" and int(report()["projection"]["remaining"])==3600 and not enabled("idGet"),"T3600"): return
        if not check(page.call("set_test_time93",1700000001) and int(report()["projection"]["remaining"])==3599,"T3599"): return
        if not check(await shot("Incubating"),"SHOT_INCUBATING"): return
        if not check(page.call("set_test_time93",1700003599) and not enabled("idGet"),"T1"): return
        if not check(page.call("set_test_time93",1700003600) and phase()=="READY" and enabled("idGet"),"T0"): return
        if not check(await shot("Ready"),"SHOT_READY"): return
        if not check(hit("idGet") and report()["pending"].get("request_code")==2003,"NATIVE_2003"): return
        var claim_body: Dictionary={"m_type":0,"m_item_id":148201002,"m_item_inst_id":935,"m_level":1}
        if not check(accept(2003,9002006,claim_body).get("published",false) and int(head()["generation"])==162,"CLAIM_COMMIT"): return
    elif mode=="COMMIT":
        if not check(phase()=="INCUBATING" and enabled("idJiaBtn") and not enabled("idJianBtn"),"MUTATION_IDLE"): return
        for n in range(1,4):
            if not check(hit("idJiaBtn") and int(report()["projection"]["percent"])==n*5,"PLUS_"+str(n)): return
        if not check(await shot("Mutation15"),"SHOT_MUTATION"): return
        if not check(hit("idUse") and report()["pending"].get("request_code")==2002,"NATIVE_2002"): return
        var mutation_body: Dictionary={"m_target_item_id":148201002,"m_quantity":3,"m_begin_time":1700007200}
        if not check(accept(2002,9009220,mutation_body).get("published",false) and int(head()["generation"])==165,"MUTATION_COMMIT"): return
        if not check(await shot("MutationLocked"),"SHOT_LOCKED"): return
    if case_id=="BEGIN_CLAIM":
        if not check(phase()=="IDLE" and int(head()["generation"])==162,"FINAL_IDLE"): return
    else:
        if not check(phase()=="INCUBATING" and int(report()["projection"]["used"])==3 and int(report()["projection"]["stock"])==3,"FINAL_MUTATION"): return
        if not check(not enabled("idJiaBtn") and not enabled("idJianBtn") and not enabled("idUse"),"LOCKED"): return
    if not check(report()["missing"].is_empty() and report()["pending"].is_empty(),"FINAL_PAGE"): return
    if not check(hit("idNewClose") and scene.get("native_page_layer")==null,"RETURN"): return
    print("93D6M_PASS case="+case_id+" mode="+mode+" checks="+str(count));finish(0)
