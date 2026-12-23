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
        push_error("A12O11A12B_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A12B_CHECK_PASS "+tag);return true
func _initialize() -> void:
    create_timer(180.0,true,false,true).timeout.connect(func():
        if not finished: finish(3))
    call_deferred("_run")
func same(a: Variant,b: Variant) -> bool: return A12AStore.new().call("_same",a,b)
func owner() -> RefCounted: return main.get("_a5_ui_account") as RefCounted
func view() -> Dictionary: return owner().call("account_view")
func page() -> Control: return main.get("native_page_layer") as Control
func list_page() -> Control: return page()
func detail() -> Control: return list_page().get("_enhance_detail") as Control
func tap(n: Node,id: String) -> bool:
    if not is_instance_valid(n): return false
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    if b==null or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit();return true
func text_at(n: Node,path: String) -> String:
    var l: Label=n.get_node_or_null("UIFabaoEnhanceBody/idContent/"+path) as Label
    return l.text if l!=null else ""
func detail_ok(lv: int,power: int,cost: int) -> bool:
    var d: Control=detail()
    return is_instance_valid(d) and d.get("missing").is_empty() and text_at(d,"idHeadImage/idLevel")==str(lv) and text_at(d,"idPower/idOldValue")==str(power) and text_at(d,"idMoney/idNeedMoney")==str(cost)
func gear(v: Dictionary) -> Dictionary: return A12AStore.new().call("_a10b_location",v["state"],702).get("gear",{})
func witness() -> void:
    var v: Dictionary=view();var attrs: Dictionary={};var gear_views: Dictionary={}
    for i in [901,902,903,904,905]: attrs[str(i)]=owner().call("attributes",i)
    for i in [701,702,703,704,705,706]: gear_views[str(i)]=owner().call("runtime_gear",i)
    print("A12O11A12B_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"master_raw":v["master"]["raw"],"attrs":attrs,"gear":gear_views,"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func capture(stem: String) -> bool:
    var dest: String=OS.get_environment("JN_O11A12B_CAPTURE")
    if dest.is_empty(): return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(dest.path_join(stem+".png"))==OK
func open_gear(iid: int) -> bool:
    return tap(page().find_child("FabaoInstance_"+str(iid),true,false),"idLianGong") and is_instance_valid(detail())
func cell_level(iid: int) -> String:
    var row: Node=page().find_child("FabaoInstance_"+str(iid),true,false)
    if row==null: return ""
    var l: Label=row.find_child("idLevel",true,false) as Label
    return l.text if l!=null else ""
func effect_ok(delta: int,power: int,title: String) -> bool:
    var r: Dictionary=detail().call("effect_report")
    print("A12O11A12B_EFFECT "+JSON.stringify(r))
    return r.get("active",false) and r.get("visible",false) and r.get("lights",false) and r.get("additive",false) and float(r.get("alpha",0.0))>0.0 and float(r.get("scale",0.0))>=1.0 and r.get("delta")==delta and r.get("power")==power and r.get("title")==title and int(r.get("glyph_count",0))==str(power).length()
func idle_effect() -> bool:
    var r: Dictionary=detail().call("effect_report")
    return not r.is_empty() and not r.get("active",true) and not r.get("visible",true) and not r.get("lights",true)
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A12B_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame
    await process_frame
    if not check(main.call("bind_a5_test_ui",path,{}),"OWNER"): return
    var v: Dictionary=view();var gen: int=55 if mode=="COMMIT" else 57
    if not check(int(v["generation"])==gen and v["master_blocked"]==14 and not v["real_player_bound"],"HEAD"): return
    witness()
    var entry: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    if entry==null: entry=main.get("button_nodes").get("idZhuangBei") as BaseButton
    if not check(entry!=null and not entry.disabled,"NATIVE_ENTRY"): return
    entry.pressed.emit();await process_frame
    if not check(is_instance_valid(page()) and page().get("_a12b_generation")==gen,"NATIVE_LIST"): return
    var ids: Array=[]
    for row in page().get("_rows"): ids.append(int(row["instance_id"]))
    if not check(ids==[702,701,705,706] and page().get("_all_rows").size()==6,"SOURCE_LIST_FILTER_SORT"): return
    if not check(page().get("_missing").is_empty() and same(v,view()),"LIST_READONLY"): return
    for i in [2,3,4]:
        if not check(page().find_child("idPage"+str(i),true,false).disabled,"TAB_FENCE_"+str(i)): return
    if not check(cell_level(701)==("7" if mode=="COMMIT" else "8") and cell_level(702)==("14" if mode=="COMMIT" else "17"),"LIST_LEVELS"): return
    if not check(await capture("V"+str(gen)+"_List"),"CAPTURE_LIST"): return
    if not check(open_gear(701) and idle_effect(),"BAG_DETAIL"): return
    if not check(detail_ok(7,108,74) if mode=="COMMIT" else detail_ok(8,112,102),"BAG_LABELS"): return
    if not check(same(v,view()),"DETAIL_NO_WRITE"): return
    if mode=="COMMIT":
        var d: Control=detail()
        if not check(tap(d,"idEnhance"),"BAG_BUTTON"): return
        var t: Dictionary=d.call("pending_test")
        if not check(t.get("packet")=={"m_from_card":false,"m_card_inst_id":0,"m_fabao_inst_id":701,"m_IsAuto":false} and same(v,view()),"BAG_WIRE"): return
        if not check(d.call("accept_test",t["ticket"],1058,122,9002005,{"m_cost_money":74,"m_level_add":[1]}),"ACK_56"): return
        var a: Dictionary=view()
        if not check(int(a["generation"])==56 and int(a["state"]["resources"]["m_money"])==11400 and detail_ok(7,108,74) and idle_effect(),"ATOMIC_56"): return
        witness()
        await create_timer(0.7).timeout
        if not check(effect_ok(1,4,"text-success.png") and same(a,view()),"NORMAL_EFFECT"): return
        if not check(await capture("V56_Normal_Effect"),"CAPTURE_NORMAL"): return
        await create_timer(0.65).timeout
        if not check(idle_effect() and not d.get("playing") and detail_ok(8,112,102) and same(a,view()),"NORMAL_END"): return
        if not check(tap(d,"idWinClose") and cell_level(701)=="8","BAG_LIST_REFRESH"): return
        if not check(open_gear(702) and detail_ok(14,484,507) and idle_effect(),"WORN_DETAIL"): return
        d=detail()
        if not check(tap(d,"idAutoEnhance"),"AUTO_BUTTON"): return
        t=d.call("pending_test")
        if not check(t.get("packet")=={"m_from_card":true,"m_card_inst_id":901,"m_fabao_inst_id":702,"m_IsAuto":true} and same(a,view()),"WORN_WIRE"): return
        if not check(d.call("accept_test",t["ticket"],1058,122,9002005,{"m_cost_money":1136,"m_level_add":[1,2]}),"ACK_57"): return
        a=view()
        if not check(int(a["generation"])==57 and int(a["state"]["resources"]["m_money"])==10264 and detail_ok(14,484,507),"ATOMIC_57"): return
        witness()
        await create_timer(0.7).timeout
        if not check(effect_ok(1,6,"text-success.png") and same(a,view()),"AUTO_FIRST_EFFECT"): return
        await create_timer(0.65).timeout
        if not check(idle_effect() and d.get("playing") and detail_ok(15,490,629) and same(a,view()),"AUTO_INTERMEDIATE"): return
        await create_timer(0.5).timeout
        if not check(effect_ok(2,12,"text-baoji.png") and same(a,view()),"CRITICAL_EFFECT"): return
        if not check(await capture("V57_Critical_Effect"),"CAPTURE_CRITICAL"): return
        await create_timer(0.65).timeout
        var er: Dictionary=d.call("effect_report")
        if not check(idle_effect() and not d.get("playing") and er.get("history")==[{"delta":1,"power":6,"texture":"text-success.png"},{"delta":2,"power":12,"texture":"text-baoji.png"}] and detail_ok(17,502,934) and same(a,view()),"AUTO_END"): return
        if not check(tap(d,"idWinClose") and cell_level(702)=="17","WORN_LIST_REFRESH"): return
        if not check(await capture("V57_List_Refresh"),"CAPTURE_REFRESH"): return
    else:
        if not check(tap(detail(),"idWinClose") and open_gear(702) and detail_ok(17,502,934) and idle_effect(),"REOPEN_WORN"): return
        if not check(await capture("V57_Detail_Reopen"),"CAPTURE_REOPEN"): return
        if not check(tap(detail(),"idWinClose"),"REOPEN_CLOSE"): return
    if not check(owner().call("attributes",901).get("att")==758 and owner().call("attributes",901).get("hp")==1538 and owner().call("attributes",901).get("def")==404,"ATTRS_RETAINED"): return
    if not check(tap(page(),"idClose"),"LIST_CLOSE"): return
    await process_frame
    if not check(not is_instance_valid(page()) and main.call("detach_a5_test_ui"),"OWNER_RELEASE"): return
    print("A12O11A12B_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
