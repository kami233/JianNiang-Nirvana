extends SceneTree
const A12AStore=preload("res://scripts/original_brain/original_a12_enhance_store_stage91a12.gd")
var main: Node
var checks: int=0
var finished: bool=false
func finish(code: int) -> void:
    if finished: return
    finished=true
    if is_instance_valid(main):
        main.call("_close_native_page")
        if main.get("_a5_ui_account")!=null: main.call("detach_a5_test_ui")
        main.queue_free()
    quit(code)
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A12O11A13A_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A13A_CHECK_PASS "+tag);return true
func _initialize() -> void:
    create_timer(180.0,true,false,true).timeout.connect(func():
        if not finished: finish(3))
    call_deferred("_run")
func same(a: Variant,b: Variant) -> bool: return A12AStore.new().call("_same",a,b)
func owner() -> RefCounted: return main.get("_a5_ui_account") as RefCounted
func view() -> Dictionary: return owner().call("account_view")
func page() -> Control: return main.get("native_page_layer") as Control
func list_page() -> Control: return page()
func detail() -> Control: return list_page().get("_develop_detail") as Control
func tap(n: Node,id: String) -> bool:
    if not is_instance_valid(n): return false
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    if b==null or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit();return true
func witness() -> void:
    var v: Dictionary=view();var attrs: Dictionary={};var gear_views: Dictionary={}
    for i in [901,902,903,904,905]: attrs[str(i)]=owner().call("attributes",i)
    for i in [701,702,703,704,705,706]: gear_views[str(i)]=owner().call("runtime_gear",i)
    print("A12O11A13A_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"master_raw":v["master"]["raw"],"attrs":attrs,"gear":gear_views,"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func capture(stem: String) -> bool:
    var dest: String=OS.get_environment("JN_O11A13A_CAPTURE")
    if dest.is_empty(): return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(dest.path_join(stem+".png"))==OK
func open_list() -> bool:
    var entry: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    if entry==null: entry=main.get("button_nodes").get("idZhuangBei") as BaseButton
    if entry==null or entry.disabled: return false
    entry.pressed.emit()
    return is_instance_valid(page())
func open_gear(iid: int) -> bool:
    return tap(page().find_child("FabaoInstance_"+str(iid),true,false),"idSprite") and is_instance_valid(detail())
func exact_quantity(value: Variant,expected: int) -> bool:
    return (typeof(value)==TYPE_INT or typeof(value)==TYPE_FLOAT) and float(value)==float(expected)
func projection_ok(lv: int,exp: int,cost: int) -> bool:
    var p: Dictionary=detail().get("projection")
    return p.get("ok",false) and int(p["preview"]["level"])==lv and int(p["preview"]["exp"])==exp and int(p["resource_cost"])==cost and detail().get("missing").is_empty()
func star_count(iid: int) -> int:
    var row: Node=page().find_child("FabaoInstance_"+str(iid),true,false)
    if row==null: return -1
    var n: int=0
    for i in range(1,7):
        if row.find_child("idKaiFaLevel"+str(i),true,false).visible: n+=1
    return n
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A13A_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame
    await process_frame
    if not check(main.call("bind_a5_test_ui",path,{}) and owner().call("develop_ui_enabled"),"OWNER"): return
    var v: Dictionary=view();var gen: int=60 if mode=="COMMIT" else 63
    if not check(int(v["generation"])==gen and int(v["master_blocked"])==14 and not v["real_player_bound"],"HEAD"): return
    witness()
    if mode=="COMMIT":
        if not check(open_list(),"LEVEL12_ENTRY"): return
        if not check(tap(page(),"idPage3") and int(page().get("_research_page"))==1 and page().get("_last_route").get("reason")=="16级开启" and same(v,view()),"LEVEL12_FENCE"): return
        if not check(tap(page(),"idClose"),"LEVEL12_CLOSE"): return
        await process_frame
        if not check(not is_instance_valid(page()) and owner().call("provision_a13a_test",60,str(v["token"])).get("ok",false),"TEST_SETUP"): return
        v=view()
        if not check(int(v["generation"])==61 and int(v["state"]["packet_context"]["m_level"])==16 and int(v["state"]["resources"]["items"]["7011"])==11,"SETUP_EXACT"): return
        witness()
        if not check(not owner().call("provision_a13a_test",61,str(v["token"])).get("ok",false) and same(v,view()),"SETUP_ONCE"): return
    if not check(open_list(),"NATIVE_LIST"): return
    if not check(tap(page(),"idPage3") and int(page().get("_research_page"))==3,"DEVELOP_TAB"): return
    var ids: Array=[]
    for row in page().get("_rows"): ids.append(int(row["instance_id"]))
    if not check(ids==[702,701,705,706] and page().get("_all_rows").size()==6,"SOURCE_SORT"): return
    if not check(page().find_child("idPage2",true,false).disabled and page().find_child("idPage4",true,false).disabled and same(v,view()),"OTHER_TAB_FENCE"): return
    if not check(await capture("V"+str(int(v["generation"]))+"_Develop_List"),"CAPTURE_LIST"): return
    if mode=="COMMIT":
        if not check(open_gear(705) and projection_ok(0,0,0),"BAG_DETAIL"): return
        var d: Control=detail()
        if not check(tap(d,"idEnchant") and d.call("pending_test").is_empty() and same(v,view()),"EMPTY_SELECTION"): return
        var item: Node=d.find_child("idItem1",true,false)
        if not check(tap(item,"idMaterialTap") and projection_ok(0,10,10) and same(v,view()),"MANUAL_SELECT"): return
        if not check(tap(item,"idSub") and projection_ok(0,0,0) and same(v,view()),"MANUAL_SUB"): return
        if not check(tap(item,"idMaterialTap") and projection_ok(0,10,10),"MANUAL_RESELECT"): return
        if not check(await capture("V61_Bag_Draft"),"CAPTURE_DRAFT"): return
        if not check(tap(d,"idEnchant"),"BAG_BUTTON"): return
        var ticket: Dictionary=d.call("pending_test")
        if not check(ticket.get("packet")=={"m_from_card":false,"m_card_inst_id":0,"m_fabao_inst_id":705,"m_materials":[{"m_item_id":7011,"m_quantity":1},{"m_item_id":7012,"m_quantity":0},{"m_item_id":7013,"m_quantity":0},{"m_item_id":7014,"m_quantity":0}]} and same(v,view()),"BAG_WIRE"): return
        if not check(tap(d,"idEnchant") and same(ticket,d.call("pending_test")) and not d.call("accept_test","wrong",1450,122,9003530,{"m_final_level":0,"m_final_exp":10}) and same(v,view()),"DUP_WRONG_TICKET"): return
        if not check(not d.call("accept_test",ticket["ticket"],1450,122,2,{}) and d.call("pending_test").is_empty() and same(v,view()),"FAIL_NO_WRITE"): return
        if not check(tap(d,"idEnchant") and not d.call("accept_test",ticket["ticket"],1450,122,9003530,{"m_final_level":0,"m_final_exp":10}),"RETIRED_TICKET"): return
        ticket=d.call("pending_test")
        if not check(not d.call("accept_test",ticket["ticket"],1450,122,9003530,{"m_final_level":1,"m_final_exp":10}) and same(v,view()),"BAD_ACK"): return
        if not check(d.call("accept_test",ticket["ticket"],1450,122,9003530,{"m_final_level":0,"m_final_exp":10}),"ACK_62"): return
        v=view()
        if not check(int(v["generation"])==62 and int(v["state"]["resources"]["m_money"])==10104 and int(v["state"]["resources"]["items"]["7011"])==10 and projection_ok(0,10,0),"ATOMIC_62"): return
        witness()
        await create_timer(1.0).timeout
        if not check(d.get("last_intent")=="DEVELOP_SUCCESS_SAME_LEVEL" and not is_instance_valid(d.get("_result_modal")) and same(v,view()),"SAME_LEVEL_RESULT"): return
        if not check(tap(d,"idWinClose") and star_count(705)==0 and int(page().get("_a12b_generation"))==62,"BAG_REFRESH"): return
        if not check(open_gear(702) and projection_ok(2,0,0),"WORN_DETAIL"): return
        d=detail()
        if not check(tap(d,"idReset") and d.get("last_intent")=="RESET_LEVEL_23" and same(v,view()),"RESET_23_FENCE"): return
        if not check(tap(d,"idEnchantAuto") and projection_ok(3,0,100) and int(d.get("selected").get("7011"))==10 and same(v,view()),"AUTO_SELECT"): return
        if not check(await capture("V62_Worn_Draft"),"CAPTURE_AUTO"): return
        if not check(tap(d,"idEnchant"),"WORN_BUTTON"): return
        ticket=d.call("pending_test")
        if not check(ticket.get("packet")=={"m_from_card":true,"m_card_inst_id":901,"m_fabao_inst_id":702,"m_materials":[{"m_item_id":7011,"m_quantity":10},{"m_item_id":7012,"m_quantity":0},{"m_item_id":7013,"m_quantity":0},{"m_item_id":7014,"m_quantity":0}]} and same(v,view()),"WORN_WIRE"): return
        if not check(d.call("accept_test",ticket["ticket"],1450,122,9003530,{"m_final_level":3,"m_final_exp":0}),"ACK_63"): return
        v=view()
        # Numeric JSON round-trip must not change resource meaning. Keep exact keys,
        # reject bools/fractions, and retain every independent disk/runtime check.
        var resources: Dictionary=v["state"]["resources"]
        var item_map: Dictionary=resources["items"]
        var item_qty: Variant=item_map.get("8001")
        var quantity_numeric: bool=typeof(item_qty)==TYPE_INT or typeof(item_qty)==TYPE_FLOAT
        var generation_ok: bool=exact_quantity(v["generation"],63)
        var money_ok: bool=exact_quantity(resources["m_money"],10004)
        var items_ok: bool=item_map.size()==1 and item_map.has("8001") and quantity_numeric and exact_quantity(item_qty,14)
        var page_ok: bool=projection_ok(3,0,0)
        print("A12O11A13AH_ATOMIC_WITNESS "+JSON.stringify({"generation":v["generation"],"money":resources["m_money"],"items":item_map,"item_quantity_type":typeof(item_qty),"direct_items_equal":item_map=={"8001":14},"generation_ok":generation_ok,"money_ok":money_ok,"items_ok":items_ok,"page_ok":page_ok,"projection":d.get("projection"),"selected":d.get("selected"),"owned":d.get("owned"),"missing":d.get("missing")}))
        witness()
        if not check(generation_ok and money_ok and items_ok and page_ok,"ATOMIC_63"): return
        await create_timer(1.0).timeout
        var modal: Control=d.get("_result_modal") as Control
        if not check(is_instance_valid(modal) and modal.is_visible_in_tree() and modal.call("report").get("old")==2 and modal.call("report").get("new")==3 and modal.call("report").get("missing").is_empty() and same(v,view()),"LEVEL_RESULT"): return
        print("A12O11A13A_RESULT "+JSON.stringify(modal.call("report")))
        await create_timer(1.4).timeout
        if not check(await capture("V63_Level_Result"),"CAPTURE_RESULT"): return
        if not check(tap(modal,"idGetPrize") and tap(d,"idWinClose") and star_count(702)==3 and int(page().get("_a12b_generation"))==63,"WORN_REFRESH"): return
        if not check(await capture("V63_List_Refresh"),"CAPTURE_REFRESH"): return
    else:
        if not check(open_gear(705) and projection_ok(0,10,0) and tap(detail(),"idWinClose"),"REOPEN_BAG"): return
        if not check(open_gear(702) and projection_ok(3,0,0) and detail().get("owned")=={"7011":0,"7012":0,"7013":0,"7014":0},"REOPEN_WORN"): return
        if not check(await capture("V63_Detail_Reopen"),"CAPTURE_REOPEN"): return
        if not check(tap(detail(),"idWinClose") and star_count(702)==3 and same(v,view()),"REOPEN_NO_WRITE"): return
    if not check(int(owner().call("attributes",901).get("hp"))==1554 and int(owner().call("attributes",901).get("att"))==763 and int(owner().call("attributes",901).get("def"))==404,"WORN_ATTRS"): return
    if not check(tap(page(),"idClose"),"LIST_CLOSE"): return
    await process_frame
    if not check(not is_instance_valid(page()) and main.call("detach_a5_test_ui"),"OWNER_RELEASE"): return
    print("A12O11A13A_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
