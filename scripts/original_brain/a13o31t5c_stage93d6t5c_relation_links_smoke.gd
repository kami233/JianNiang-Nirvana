extends SceneTree
var main: Node
var account: RefCounted
var store: RefCounted
var count: int=0
var done: bool=false
var mode: String
func _initialize() -> void:
    create_timer(480.0,true,false,true).timeout.connect(func():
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
        push_error("93D6T5C_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T5C_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func attrs(iid: int) -> Dictionary: return account.call("ui_attributes",iid)
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func page() -> Control: return main.get("native_page_layer") as Control
func queue() -> Control: return page().get("_queue") as Control if is_instance_valid(page()) else null
func picker() -> Control: return page().get("_member_page") as Control if is_instance_valid(page()) else null
func button(n: Node,id: String) -> BaseButton:
    return n.find_child(id,true,false) as BaseButton if is_instance_valid(n) else null
func tap(n: Node,id: String) -> bool:
    var b: BaseButton=button(n,id)
    if not is_instance_valid(b) or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit();return true
func entry() -> bool:
    if is_instance_valid(page()): return false
    var b: BaseButton=main.get("quick_buttons").get("idZhenXing") as BaseButton
    if b==null: b=main.get("button_nodes").get("idZhenXing") as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit();return is_instance_valid(page())
func open_queue() -> bool:
    if not tap(page(),"idListBtn"): return false
    await create_timer(0.26).timeout;await process_frame
    return is_instance_valid(queue()) and bool(queue().get("_ready_input"))
func close_queue() -> bool:
    if not tap(page(),"idClose"): return false
    await create_timer(0.26).timeout;await process_frame
    return not is_instance_valid(queue()) and is_instance_valid(page())
func close_page() -> void:
    main.call("_close_native_page");await process_frame;await process_frame

func toggle(iid: int) -> bool:
    return tap(picker().get("_cells").get(iid),"idRowTap")
func enabled(iid: int) -> bool:
    var b: BaseButton=button(picker().get("_cells").get(iid),"idRowTap")
    return b!=null and not b.disabled
func draft(ids: Array) -> bool:
    var r: Dictionary=picker().call("report")
    print("93D6T5C_DRAFT "+JSON.stringify(r))
    return same(r["draft"],ids) and r["missing"].is_empty()
func main_page_ok() -> bool:
    var h: Dictionary=head();var ids: Array=[]
    for sl in h["state"]["forms"][0]["m_slots"]: ids.append(int(sl["m_card_inst_id"]))
    while ids.size()<5: ids.append(0)
    for sl in h["state"]["forms"][1]["m_slots"]: ids.append(int(sl["m_card_inst_id"]))
    if ids.size()==5: ids.append(0)
    var report: Dictionary=page().call("report")
    var r: Dictionary=page().call("relation_power_report93")
    var l: Label=page().find_child("idZhandouli",true,false) as Label
    print("93D6T5C_PAGE "+JSON.stringify({"ids":report.get("display_ids",[]),"power":r}))
    return same(report.get("display_ids",[]),ids) and r.get("token","")==h["token"] and int(r.get("generation",0))==int(h["generation"]) and int(r.get("power",0))>0 and l!=null and l.text==str(r["power"])
func queue_ok() -> bool:
    var h: Dictionary=head();var ids: Array=[0,0,0,0,0,0]
    for sl in h["state"]["forms"][1]["m_slots"]: ids[int(sl["m_pos"])]=int(sl["m_card_inst_id"])
    var r: Dictionary=queue().call("report")
    var a: Label=queue().find_child("idAttAdd",true,false) as Label
    var d: Label=queue().find_child("idDefAdd",true,false) as Label
    var att: float=0.0;var defense: float=0.0
    for iid in ids:
        if iid<=0: continue
        var v: Dictionary=attrs(iid)
        if not v.get("ok",false): return false
        att+=float(v["att"]);defense+=float(v["def"])
    return same(r["slot_iids"],ids) and int(r["generation"])==int(h["generation"]) and r["token"]==h["token"] and a!=null and d!=null and a.text=="+"+str(int(floor(att*0.1))) and d.text=="+"+str(int(floor(defense*0.15)))

func research() -> Control: return page().get("_t5c_research") as Control
func _run() -> void:
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND_UI"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var start: Dictionary=head()
    if not check(int(start["generation"])==286 and account.call("b4d_ui_read_scope") and not account.call("b4d_ui_scope") and not start["real_player_bound"] and int(start["master_blocked"])==14,"HEAD_SCOPE"): return
    if not check(entry() and main_page_ok(),"FORM_ENTRY"): return
    var cases: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T5C_FACTS")))
    if not check(cases is Dictionary and cases["links"].size()==2,"FACTS"): return
    for item in cases["links"]:
        var iid: int=int(item["iid"]);var target: int=int(item["target"]);var tag: String=str(iid)
        if iid==904:
            if not tap(page().find_child("FormCell_1",true,false),"idSprite"): check(false,"SELECT_"+tag);return
        var rr: Dictionary=page().call("relation_power_report93")
        var rich: RichTextLabel=page().find_child("idZhuangbei1",true,false) as RichTextLabel
        if not check(int(rr["iid"])==iid and int(rr["card_id"])==int(item["cid"]) and int(rr["power"])==int(item["power"]) and rich!=null and rich.is_visible_in_tree() and rich.get_meta("navigation_ready",false) and rich.get_meta("source_link","")==item["source"] and rich.get_parsed_text().contains(str(item["label"])),"LINK_"+tag): return
        rich.meta_clicked.emit("CREATE_"+str(target));rich.meta_clicked.emit("relation_link:99")
        if not check(not is_instance_valid(research()) and same(start,head()),"FORGED_"+tag): return
        rich.meta_clicked.emit("relation_link:0");await process_frame
        var v: Control=research()
        if not check(is_instance_valid(v) and not page().get("_panel").visible and int(v.call("report")["id"])==target and int(v.get("route_session")["target_id"])==target and v.call("report")["missing"].is_empty(),"CREATE_"+tag): return
        var b: BaseButton=button(v,"idFabaoCreate")
        if not check(b!=null and b.disabled and not b.get_meta("transaction_authorized",true) and not v.call("report")["stock_verified"] and same(start,head()),"WRITE_FENCE_"+tag): return
        if not check(tap(v,"idTargetFabaoTap"),"DETAIL_TAP_"+tag): return
        var detail: Control=v.get("child_detail") as Control
        if not check(is_instance_valid(detail) and int(detail.get("bound")["fabao_id"])==target and int(detail.get("bound")["instance_id"])==0,"DETAIL_"+tag): return
        if not check(tap(detail,"idWinClose") and not is_instance_valid(v.get("child_detail")) and is_instance_valid(research()),"DETAIL_BACK_"+tag): return
        if not check(tap(v,"idWinClose") and not is_instance_valid(research()) and page().get("_panel").visible and main_page_ok() and same(rr,page().call("relation_power_report93")) and same(start,head()),"RETURN_"+tag): return
    if not check(same(start,head()) and int(head()["generation"])==286,"NO_WRITE"): return
    print("93D6T5C_PASS checks="+str(count));finish(0)
