extends "res://scripts/original_brain/a11o9fe_formal_enhance_route_smoke.gd"
# Use the already accepted formal entry / projection witness and real page signals.
const FEA_CREATE="UIFabaoCreateBody/idSummary/idMaterialBlock/idFabaoCreate"
const FEA_UPGRADE="UIFabaoUpgradeBody/idMaterialBlock/idFabaoCreate"
func check(ok: bool,tag: String,detail: Variant=null) -> bool:
    if not ok:
        done=true
        push_error("A11O9FEA_CHECK_FAIL "+tag+" "+JSON.stringify(detail))
        quit(2)
        return false
    total+=1
    print("A11O9FEA_CHECK_PASS "+tag)
    return true
func _recipe_rendered(page: Control,expected: Dictionary) -> bool:
    if not is_instance_valid(page) or not is_instance_valid(cell(page,401)): return false
    var rows: Array=page.get("_all_rows")
    var n: int=expected["bag"].size()
    for card in expected["cards"]: n+=card["m_slots"].size()
    if rows.size()!=n: return false
    for row in rows:
        var fb: Dictionary=row["fabao"]
        var iid: int=int(row["instance_id"])
        var node: Control=cell(page,iid)
        if not is_instance_valid(node) or not visible_level(page,iid,int(fb["m_level"])): return false
        var power: Node=node.get_node_or_null("idPower")
        if power==null or power.get("text")!=str(int(fb["power"])) or node.get_node_or_null("idSprite/idType")==null: return false
    return true
func _final_page(page: Control,c: Dictionary,tag: String) -> bool:
    if not _recipe_rendered(page,c["expected"]) or page.get_meta("o7c_generation",0)!=2 or page.get("_enhance_fixture_money")!=int(c["expected"]["resources"]["m_money"]): return false
    var found: Dictionary={}
    for row in page.get("_all_rows"):
        if int(row["instance_id"])==401: found=row
    if found.is_empty(): return false
    if tag=="cross":
        return cell(page,301)==null and found["location"]=={"where":"EQUIPPED","card":1,"slot":2} and int(found["fabao"]["m_fabao_id"])==241111001 and visible_level(page,401,70)
    return found["location"]=={"where":"BAG"} and int(found["fabao"]["m_fabao_id"])==221111001 and visible_level(page,401,20)
func _run() -> void:
    var mode: String=OS.get_environment("JN_O9FEA_MODE")
    var tag: String=OS.get_environment("JN_O9FEA_CASE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_fd")
    var plan: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O9FEA_PLAN")))
    if not check(plan is Dictionary and plan.has(tag) and tag in ["create","cross"] and mode in ["COMMIT","REOPEN"],"PLAN"): return
    var c: Dictionary=plan[tag]
    var wire: Dictionary=c["wire"]
    if mode=="COMMIT":
        var writer: RefCounted=Store.new()
        if not check(writer.call("attach",path) and writer.call("acquire") and writer.call("genesis",c["initial"]).get("ok",false) and writer.call("release"),"GENESIS"): return
    var main: Node=load("res://Main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var entry: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    if not check(entry!=null and main.get_script()==FormalMain and main.get("_fe_bridge")==null and main.get("_o8b_gate")==null,"DEFAULT_UNBOUND"): return
    OS.set_environment("JN_O9FE_EXPLICIT_TEST","0")
    OS.set_environment("JN_O9FEA_EXPLICIT_MAKE","1")
    if not check(not main.call("bind_o9fe_test_account",path),"OPT_IN_REQUIRED"): return
    OS.set_environment("JN_O9FE_EXPLICIT_TEST","1")
    if not check(main.call("bind_o9fe_test_account",path) and main.get("_o7d_writer")==null and main.get("_o8b_gate")==null and main.get("_fe_bridge").call("make_enabled"),"SOLE_OWNER_BIND"): return
    # Latched explicit test permission; environment changes do not mutate a live lease.
    OS.set_environment("JN_O9FEA_EXPLICIT_MAKE","0")
    var proof: Dictionary=projection_witness(main,path)
    print("A11O9FEA_PROJECTION "+JSON.stringify(proof))
    if not check(proof.get("ok",false),"PROJECTION",proof): return
    entry.pressed.emit()
    await process_frame
    var page: Control=page_of(main)
    if not check(is_instance_valid(page) and main.call("_o8f_list_session_ready",page) and page.get_meta("o7c_generation",0)==(1 if mode=="COMMIT" else 2),"FORMAL_ENTRY"): return
    if mode=="REOPEN":
        if not check(_final_page(page,c,tag) and same(current(path).get("state"),c["expected"]) and pending(main).is_empty(),"REOPEN_FINAL"): return
    else:
        var opened: bool=false
        var child: Control
        var button_path: String
        if tag=="create":
            opened=tap(page,"UIFabaoTabs/idPage2") and tap(page.find_child("ResearchConfig_221111001",true,false),"idSprite")
            child=page.get("_research_detail") as Control
            button_path=FEA_CREATE
        else:
            opened=tap(cell(page,301),"idFuMo")
            child=page.get("_upgrade_detail") as Control
            button_path=FEA_UPGRADE
        if not check(opened and is_instance_valid(child) and child.get("_o8f_enabled"),"FORMAL_CHILD",main.get("_o7c_last_status")): return
        if not check(not main.call("_o8f_begin_from_make",page,child).get("ok",false) and pending(main).is_empty(),"UNSIGNALED_DENIED"): return
        var forged: Dictionary=wire["packet"].duplicate(true)
        forged["m_recipe_id"]=1221111101
        var denied: Dictionary=main.get("_fe_bridge").call("issue_make",page,"fea:unsupported",forged,1,str(current(path).get("token")))
        if not check(not denied.get("ok",false) and pending(main).is_empty(),"OTHER_RECIPE_DENIED",denied): return
        if not check(tap(child,button_path),"FORMAL_BUTTON"): return
        var t: Dictionary=pending(main)
        if not check(t.get("request_code")==1059 and t.get("generation")==1 and same(t.get("packet"),wire["packet"]) and same(current(path).get("state"),c["initial"]),"PENDING_EXACT",{"ticket":t,"last":main.get("_o8b_last")}): return
        if not check(tap(child,button_path) and same(t,pending(main)),"DOUBLE_CLICK_DENIED"): return
        var wrong: Dictionary=main.call("o8b_accept_isolated_response","wrong",1059,122,int(wire["response_code"]),wire["result"])
        if not check(not wrong.get("ok",false) and same(t,pending(main)) and current(path).get("generation")==1,"WRONG_TICKET_DENIED"): return
        # Wrong protocol body/slot must not mutate the asset owner or clear the valid ticket.
        var bad_body: Dictionary=wire["result"].duplicate(true)
        var bad_code: int=9002005
        if tag=="cross":
            bad_code=9002021
            bad_body["m_equipFabao_SlotIdx"]=3
        var bad: Dictionary=main.call("o8b_accept_isolated_response",str(t["ticket"]),1059,122,bad_code,bad_body)
        if not check(not bad.get("ok",false) and same(t,pending(main)) and same(current(path).get("state"),c["initial"]),"WRONG_ACK_NO_WRITE",bad): return
        if tag=="cross":
            var closed: bool=tap(child,"idWinClose")
            await process_frame
            await process_frame
            if not check(closed and not is_instance_valid(child) and page_of(main)==page and same(t,pending(main)),"CLOSED_CHILD_PENDING"): return
        var r: Dictionary=main.call("o8b_accept_isolated_response",str(t["ticket"]),1059,122,int(wire["response_code"]),wire["result"])
        await process_frame
        await process_frame
        if not check(r.get("ok",false) and r.get("published",false) and r.get("generation")==2 and same(r.get("state"),c["expected"]) and same(r.get("event_intents"),c["events"]) and page_of(main)==page and not is_instance_valid(child) and pending(main).is_empty() and page.get_meta("o7c_generation",0)==2,"ATOMIC_COMMIT_REFRESH",r): return
        if tag=="create":
            if not check(page.get("_research_page")==2 and tap(page,"UIFabaoTabs/idPage1"),"RESEARCH_TAB_PRESERVED"): return
        if not check(_final_page(page,c,tag),"FINAL_RENDERED"): return
        proof=projection_witness(main,path)
        if not check(proof.get("ok",false),"POSTCOMMIT_PROJECTION",proof): return
        var retry: Dictionary=main.call("o8b_accept_isolated_response",str(t["ticket"]),1059,122,int(wire["response_code"]),wire["result"])
        if not check(not retry.get("ok",false) and current(path).get("generation")==2 and pending(main).is_empty(),"DUPLICATE_NO_WRITE"): return
    page.emit_signal("close_requested")
    await process_frame
    await process_frame
    if not check(main.call("detach_o9fe_test_account") and main.get("_fe_bridge")==null and main.get("_o7c_session")==null and main.get("_o8b_gate")==null,"DETACH_RELEASE"): return
    main.queue_free()
    await process_frame
    await process_frame
    done=true
    print("A11O9FEA_PASS case="+tag+" mode="+mode+" checks="+str(total)+" master_blocked=14")
    quit(0)
