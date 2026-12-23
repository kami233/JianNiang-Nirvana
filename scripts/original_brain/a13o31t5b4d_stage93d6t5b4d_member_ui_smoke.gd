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
        push_error("93D6T5B4D_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T5B4D_CHECK_PASS "+tag);return true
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
    print("93D6T5B4D_DRAFT "+JSON.stringify(r))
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
    print("93D6T5B4D_PAGE "+JSON.stringify({"ids":report.get("display_ids",[]),"power":r}))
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
func _run() -> void:
    mode=OS.get_environment("JN_O13_T5B4D_MODE")
    var steps: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T5B4D_STEPS")))
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND_UI"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var start: Dictionary=head()
    if not check(mode in ["COMMIT","REOPEN"] and int(start["generation"])==(280 if mode=="COMMIT" else 286) and account.call("b4d_ui_read_scope") and account.call("b4d_ui_scope")== (mode=="COMMIT") and not start["real_player_bound"] and int(start["master_blocked"])==14,"HEAD_SCOPE"): return
    if not check(entry() and main_page_ok(),"FORM_ENTRY"): return
    if mode=="COMMIT":
        if not check(steps is Array and steps.size()==6 and tap(page(),"idBtnForm") and is_instance_valid(picker()),"CANCEL_ENTRY"): return
        if not check(not enabled(903) and enabled(904) and not enabled(935) and toggle(904) and enabled(903) and draft([902]),"DYNAMIC_FAMILY"): return
        if not check(toggle(902) and draft([]) and button(picker(),"idGo").disabled and same(start,head()),"EMPTY_DRAFT_FENCE"): return
        if not check(tap(picker(),"idWinClose") and not is_instance_valid(picker()) and same(start,head()) and main_page_ok(),"CANCEL_NO_WRITE"): return
        for step in steps:
            var before: Dictionary=head();var gen: int=int(step["generation"]);var fid: int=int(step["form"])
            if fid==8:
                if not is_instance_valid(queue()):
                    var opened_queue: bool=await open_queue()
                    if not opened_queue: check(false,"QUEUE_OPEN_"+str(gen));return
                    if not tap(queue(),"idBtnFriend"): check(false,"SUPPORT_TAB_"+str(gen));return
                if not queue_ok(): check(false,"QUEUE_BASE_"+str(gen));return
            elif is_instance_valid(queue()):
                if not tap(queue(),"idBtnMain"): check(false,"QUEUE_CLOSE_"+str(gen));return
                var closed_queue: bool=await close_queue()
                if not closed_queue: check(false,"QUEUE_CLOSE_"+str(gen));return
            var opened: bool=tap(queue(),"idBtnChange") if fid==8 else tap(page(),"idBtnForm")
            if not check(opened and is_instance_valid(picker()) and bool(picker().get("_b4d")) and int(picker().get("_member_form"))==fid and button(picker(),"idGo").disabled,"ENTRY_"+str(gen)): return
            for iid in step["toggles"]:
                if not toggle(int(iid)): check(false,"TOGGLE_"+str(gen)+"_"+str(iid));return
            if not check(draft(step["selected"]) and not button(picker(),"idGo").disabled and same(before,head()),"DRAFT_"+str(gen)): return
            if not check(tap(picker(),"idGo") and not is_instance_valid(picker()) and int(head()["generation"])==gen,"COMMIT_"+str(gen)): return
            var expected: Dictionary=before["state"].duplicate(true)
            expected["forms"][0 if fid==0 else 1]=step["body"]["m_form"]
            if not check(same(expected,head()["state"]),"ASSETS_"+str(gen)): return
            if not check(queue_ok() if fid==8 else main_page_ok(),"REFRESH_"+str(gen)): return
        if not check(same(start["state"],head()["state"]),"RESTORE"): return
    else:
        var main_locked: bool=button(page(),"idBtnForm").disabled
        var opened_queue: bool=await open_queue()
        if not check(main_locked and opened_queue,"MAIN_WRITE_FENCE"): return
        if not check(button(queue(),"idBtnChange").disabled and tap(queue(),"idBtnFriend") and queue_ok() and button(queue(),"idBtnChange").disabled,"QUEUE_WRITE_FENCE"): return
        var main_tab: bool=tap(queue(),"idBtnMain")
        var closed_queue: bool=await close_queue()
        if not check(main_tab and closed_queue and same(start,head()),"READ_NO_WRITE"): return
    if not check(main_page_ok() and int(page().call("relation_power_report93")["power"])==12008,"FINAL_POWER"): return
    if not check(tap(page().find_child("FormCell_1",true,false),"idSprite") and int(page().call("relation_power_report93")["power"])==352 and main_page_ok(),"SECOND_POWER"): return
    print("93D6T5B4D_PASS mode="+mode+" checks="+str(count));finish(0)
