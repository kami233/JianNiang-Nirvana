extends SceneTree
const FormalMain=preload("res://scripts/main.gd")
const Store=preload("res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd")
const BUTTON="UIFabaoUpgradeBody/idMaterialBlock/idFabaoCreate"
var total: int=0
var done: bool=false
func _initialize() -> void:
    create_timer(180.0).timeout.connect(_watchdog)
    call_deferred("_run")
func _watchdog() -> void:
    if not done:
        push_error("A11O9FECA_CHECK_FAIL WATCHDOG")
        quit(3)
func check(ok: bool,tag: String,detail: Variant=null) -> bool:
    if not ok:
        done=true
        push_error("A11O9FECA_CHECK_FAIL "+tag+" "+JSON.stringify(detail))
        quit(2)
        return false
    total+=1
    print("A11O9FECA_CHECK_PASS "+tag)
    return true
func same(a: Variant,b: Variant) -> bool:
    return bool(Store.new().call("_same",a,b))
func tap(node: Node,path: String) -> bool:
    if not is_instance_valid(node): return false
    var b: BaseButton=node.get_node_or_null(path) as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit()
    return true
func page_of(main: Node) -> Control:
    return main.get("native_page_layer") as Control
func cell(page: Control,iid: int) -> Control:
    return page.find_child("AssistantInstance_"+str(iid),true,false) as Control if is_instance_valid(page) else null
func pending(main: Node) -> Dictionary:
    return main.call("o8b_pending_request")
func current(path: String) -> Dictionary:
    var reader: RefCounted=Store.new()
    if not reader.call("attach",path): return {}
    return reader.call("load_latest")
func response(main: Node,t: Dictionary,code: int,body: Variant=null) -> Dictionary:
    return main.call("o8b_accept_isolated_response",str(t.get("ticket","")),int(t.get("request_code",0)),122,code,body)
func packet_matches(actual: Variant,expected: Dictionary,tag: String) -> bool:
    if not actual is Dictionary: return false
    if tag=="sale": return same(actual,expected)
    var a: Dictionary=actual.duplicate(true)
    var b: Dictionary=expected.duplicate(true)
    if not a.get("m_fabao_inst_id") is Array or a["m_fabao_inst_id"].is_empty() or int(a["m_fabao_inst_id"].back())!=305: return false
    a["m_fabao_inst_id"].sort()
    b["m_fabao_inst_id"].sort()
    return same(a,b)
func final_page(page: Control,tag: String) -> bool:
    if not is_instance_valid(page) or page.get_meta("o7c_generation",0)!=2: return false
    if tag=="sale":
        return page.get("_page")==2 and page.get("_selected").is_empty() and page.get("_selected_money").text=="0" and cell(page,201)==null and cell(page,202)==null and cell(page,203)==null and cell(page,204)!=null and cell(page,205)==null and cell(page,102)==null
    for iid in [301,302,303,304,305]:
        if cell(page,iid)!=null: return false
    if cell(page,401)==null: return false
    var found: Dictionary={}
    for row in page.get("_all_rows"):
        if int(row["instance_id"])==401: found=row
    if found.is_empty() or int(found["fabao"]["m_fabao_id"])!=237300101: return false
    return same(found["location"],{"where":"BAG"} if tag=="bag" else {"where":"EQUIPPED","card":3,"slot":5})
func _run() -> void:
    var mode: String=OS.get_environment("JN_O9FECA_MODE")
    var tag: String=OS.get_environment("JN_O9FECA_CASE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_fd")
    var plan: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O9FECA_PLAN")))
    if not check(plan is Dictionary and plan.has(tag) and tag in ["bag","both","sale"] and mode in ["COMMIT","REOPEN"],"PLAN"): return
    var c: Dictionary=plan[tag]
    var wire: Dictionary=c["wire"]
    if mode=="COMMIT":
        var writer: RefCounted=Store.new()
        if not check(writer.call("attach",path) and writer.call("acquire") and writer.call("genesis",c["initial"]).get("ok",false) and writer.call("release"),"GENESIS"): return
    var main: Node=load("res://Main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var entry: BaseButton=main.get("quick_buttons").get("idZhuShou") as BaseButton
    if not check(entry!=null and main.get_script()==FormalMain and main.get("_fe_bridge")==null and main.get("_o8b_gate")==null,"DEFAULT_UNBOUND"): return
    OS.set_environment("JN_O9FE_EXPLICIT_TEST","0")
    if not check(not main.call("bind_o9fe_test_account",path),"OPT_IN_REQUIRED"): return
    OS.set_environment("JN_O9FE_EXPLICIT_TEST","1")
    if mode=="COMMIT":
        OS.set_environment("JN_O9FECA_EXPLICIT_ASSISTANT","0")
        if not check(main.call("bind_o9fe_test_account",path) and not main.get("_fe_bridge").call("assistant_enabled"),"OLD_SCOPE_DEFAULT"): return
        entry.pressed.emit()
        await process_frame
        if not check(not is_instance_valid(page_of(main)) and main.call("detach_o9fe_test_account"),"OLD_ASSISTANT_ENTRY_BLOCKED"): return
    OS.set_environment("JN_O9FECA_EXPLICIT_ASSISTANT","1")
    if not check(main.call("bind_o9fe_test_account",path) and main.get("_fe_bridge").call("assistant_enabled") and main.get("_o7d_writer")==null and main.get("_o8b_gate")==null,"SOLE_OWNER_BIND"): return
    OS.set_environment("JN_O9FECA_EXPLICIT_ASSISTANT","0")
    entry.pressed.emit()
    await process_frame
    var page: Control=page_of(main)
    if not check(is_instance_valid(page) and page.name=="NativePage_Assistant_A11I" and main.call("_o8gdaa_session_ready",page) and page.get_meta("o7c_generation",0)==(1 if mode=="COMMIT" else 2),"FORMAL_ENTRY"): return
    if mode=="REOPEN":
        if tag=="sale":
            if not tap(page,"UIAssistant/idPage2"): check(false,"SALE_REOPEN_TAB");return
        if not check(final_page(page,tag) and same(current(path).get("state"),c["expected"]) and pending(main).is_empty(),"REOPEN_EXACT"): return
    else:
        var child: Control=null
        if tag=="sale":
            if not check(tap(page,"UIAssistant/idPage2") and cell(page,201)!=null and cell(page,202)!=null and cell(page,203)!=null and cell(page,204)!=null and cell(page,205)==null and cell(page,102)==null,"SALE_ENTRY"): return
            if not check(tap(page,"UIAssistant/idBottom/idOk") and not main.call("_o8gdb_begin_assistant_sale",page).get("ok",false) and pending(main).is_empty(),"EMPTY_UNSIGNALED_DENIED"): return
            var bridge: RefCounted=main.get("_fe_bridge")
            var denied: bool=true
            for ids in [[205],[201,102],[201,201],[999999]]:
                var r: Dictionary=bridge.call("issue_assistant_sale",page,"o8gdb:bad",{"m_fabao_inst_ids":ids},1,str(current(path).get("token")))
                denied=denied and not r.get("ok",false) and pending(main).is_empty()
            if not check(denied and same(current(path).get("state"),c["initial"]),"SALE_INVALID_DOMAIN_DENIED"): return
            if not check(tap(cell(page,201),"idCellTouch") and tap(cell(page,202),"idCellTouch") and tap(cell(page,203),"idCellTouch") and page.get("_selected_money").text=="760","SOURCE_QUOTE"): return
            if not check(tap(page,"UIAssistant/idBottom/idOk"),"SALE_BUTTON"): return
        else:
            var opened: bool=tap(cell(page,305),"idFuMo")
            child=page.get("_detail") as Control
            if not check(opened and is_instance_valid(child) and child.get("_o8f_enabled"),"RECIPE_CHILD"): return
            if not check(not main.call("_o8gdaa_begin_from_assistant",page,child).get("ok",false) and pending(main).is_empty(),"UNSIGNALED_DENIED"): return
            if not check(tap(child,BUTTON),"RECIPE_BUTTON"): return
            if tag=="both":
                var modal: Control=child.get("_m3_confirm") as Control
                if not check(is_instance_valid(modal) and pending(main).is_empty() and tap(modal,"idDialog/idExtern"),"CONFIRM_CANCEL"): return
                if not check(pending(main).is_empty() and tap(child,BUTTON),"CONFIRM_REOPEN"): return
                modal=child.get("_m3_confirm") as Control
                if not check(is_instance_valid(modal) and tap(modal,"idDialog/idOk"),"CONFIRM_ACCEPT"): return
        var t: Dictionary=pending(main)
        print("A11O9FECA_PENDING_WITNESS "+JSON.stringify(t))
        if not check(t.get("request_code")==wire["request_code"] and t.get("generation")==1 and t.get("dest")==122 and packet_matches(t.get("packet"),wire["packet"],tag) and same(current(path).get("state"),c["initial"]),"PENDING_EXACT",{"ticket":t,"last":main.get("_o8b_last")}): return
        var duplicate: Dictionary=main.call("_o8gdb_begin_assistant_sale",page) if tag=="sale" else main.call("_o8gdaa_begin_from_assistant",page,child)
        if not check(not duplicate.get("ok",false) and same(t,pending(main)),"UNSIGNALED_PENDING_DENIED"): return
        var bad: Dictionary=response(main,t,1,{"money":999999}) if tag=="sale" else response(main,t,9002005,wire["result"])
        if not check(not bad.get("ok",false) and same(t,pending(main)) and same(current(path).get("state"),c["initial"]),"BAD_ACK_NO_WRITE",bad): return
        if tag=="both":
            var closed: bool=tap(child,"idWinClose")
            await process_frame;await process_frame
            if not check(closed and not is_instance_valid(child) and page_of(main)==page and same(t,pending(main)),"CLOSED_CHILD_PENDING"): return
        if tag=="sale":
            var closed: bool=tap(page,"UIAssistant/idWinClose")
            await process_frame;await process_frame
            if not check(closed and not is_instance_valid(page_of(main)) and same(t,pending(main)),"CLOSED_PAGE_PENDING"): return
        var result: Dictionary=response(main,t,int(wire["response_code"]),wire.get("result"))
        await process_frame;await process_frame
        if not check(result.get("ok",false) and result.get("published",false) and result.get("generation")==2 and same(result.get("state"),c["expected"]) and same(result.get("event_intents"),c["events"]) and pending(main).is_empty(),"ATOMIC_COMMIT",result): return
        if tag=="sale":
            entry.pressed.emit();await process_frame
            page=page_of(main)
            if not check(tap(page,"UIAssistant/idPage2"),"SALE_REENTRY"): return
        if not check(final_page(page,tag),"FINAL_RENDERED"): return
        if not check(not response(main,t,int(wire["response_code"]),wire.get("result")).get("ok",false) and current(path).get("generation")==2,"DUPLICATE_NO_WRITE"): return
    page.emit_signal("close_requested")
    await process_frame;await process_frame
    if not check(main.call("detach_o9fe_test_account") and main.get("_fe_bridge")==null and main.get("_o7c_session")==null and main.get("_o8b_gate")==null,"DETACH_RELEASE"): return
    main.queue_free();await process_frame;await process_frame
    done=true
    print("A11O9FECA_PASS case="+tag+" mode="+mode+" checks="+str(total)+" master_blocked=14")
    quit(0)
