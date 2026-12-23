extends "res://scripts/original_brain/a11o8gdaa_assistant_ui_smoke.gd"
const BB_CREATE="UIFabaoCreateBody/idSummary/idMaterialBlock/idFabaoCreate"
var bb_count: int=0
func _initialize() -> void:
    create_timer(180.0).timeout.connect(func(): push_error("A11O8GDBB_CHECK_FAIL WATCHDOG");quit(2))
    call_deferred("_run")
func bb(ok: bool,tag: String,detail: Variant=null) -> bool:
    if not ok:
        push_error("A11O8GDBB_CHECK_FAIL "+tag+" "+JSON.stringify(detail));quit(2);return false
    bb_count+=1;print("A11O8GDBB_CHECK_PASS "+tag);return true
func bb_open(page: Control,slot: int,recipe: int=0) -> Control:
    if not tap(page.call("_gesture_cell",slot),"idWearingTap"): return null
    var v: Control=candidate_of(page)
    if not is_instance_valid(v): return null
    if recipe>0:
        if not tap(v.get("cells").get(recipe),"idRecipeTap"): return null
    elif not tap(v,"UIFabaoList/idLayer/idFuMo"): return null
    return v.get("_route_child") as Control
func _run() -> void:
    var key: String="research"
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("--o8gdbb-case="): key=arg.trim_prefix("--o8gdbb-case=")
    if not bb(key in ["research","xb","yb","tb"],"CASE"): return
    var genesis: Dictionary=fixture()
    var built: Dictionary={}
    var row: Dictionary={}
    var slot: int=1
    var target: int=226511001
    var rid: int=1226511001
    var primary: int=0
    var spec: Dictionary={}
    if key=="research":
        spec=GCAReplay.MAKE_RECIPES[rid]
        var snap: Dictionary=genesis["snapshot"]
        snap["m_money"]=35000
        snap["m_card_set"]["m_cards"][0]["m_level"]=50
        for item in spec["items"]: gca_add_item(snap,int(item),int(spec["items"][item]))
    else:
        var ac: Dictionary=AA_CASES[key+"_blue_both"]
        for raw in GCA_CASES:
            if int(raw["rid"])==int(ac["rid"]): row=raw;break
        built=gca_build(row,"BOTH_EQUIPPED")
        genesis=built["genesis"]
        var cards: Array=genesis["snapshot"]["m_card_set"]["m_cards"]
        # Retain the certified secondary host; move the primary to Ninghai's
        # matching assistant slot so the normal formation entry selects it.
        var original: Dictionary=cards[2]
        if not bb(int(original["m_card_inst_id"])==900001,"PRIMARY_FIXTURE"): return
        cards[0]["m_level"]=50
        cards[0]["m_slots"].append(original["m_slots"][0])
        cards.remove_at(2)
        spec=row["spec"];rid=int(row["rid"]);target=int(spec["target"]);slot=int(built["slot"]);primary=int(built["primary_id"])
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var path: String=temp.replace("\\","/").path_join("JN_A11O7B_O8GDBB_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
    var j: RefCounted=WriterScript.new()
    if not bb(not DirAccess.dir_exists_absolute(path) and DirAccess.make_dir_absolute(path)==OK and put(path.path_join("ISOLATED_ONLY.txt"),"A11O7B_TEST_ONLY") and j.call("attach",path),"ROOT"): return
    j.connect("committed",Callable(self,"_on_publish"))
    var r: Dictionary=j.call("commit",genesis,0,"")
    if not bb(r.get("ok",false) and stable(j,r,1),"GENESIS",r): return
    var main: Node=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    var entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not bb(is_instance_valid(entry) and main.call("bind_o7d_isolated_journal",j,50,[1]),"READONLY_BIND"): return
    entry.pressed.emit();await process_frame
    var page: Control=page_of(main)
    var child: Control=bb_open(page,slot,target if key=="research" else 0)
    var button: String=BB_CREATE if key=="research" else AA_BUTTON
    if not bb(is_instance_valid(child) and not child.get("_o8f_enabled") and pending(main).is_empty() and stable(j,r,1),"READONLY_ENTRY"): return
    await close_page(main)
    if not bb(main.call("detach_o7c_isolated_journal") and main.call("bind_o8b_isolated_journal",j,50,[1]),"SESSION"): return
    entry.pressed.emit();await process_frame;page=page_of(main)
    child=bb_open(page,slot,target if key=="research" else 0)
    var v: Control=candidate_of(page)
    if not bb(is_instance_valid(child) and child.get("_o8f_enabled") and not main.call("_gdba_begin_internal",page,v,child).get("ok",true),"ENTRY"): return
    if not bb(tap(child,button),"CLICK"): return
    if key!="research":
        var modal: Control=child.get("_m3_confirm") as Control
        if not bb(is_instance_valid(modal) and pending(main).is_empty() and stable(j,r,1) and tap(modal,"idDialog/idExtern"),"CONFIRM_CANCEL"): return
        if not bb(tap(child,button) and pending(main).is_empty(),"CONFIRM_REOPEN"): return
        if not await shot("FormationRemaining_"+key): bb(false,"SHOT");return
        if not bb(tap(child.get("_m3_confirm"),"idDialog/idOk"),"CONFIRM_ACCEPT"): return
    else:
        if not await shot("FormationRemaining_research"): bb(false,"SHOT");return
    var t: Dictionary=pending(main)
    var packet: Dictionary=make_packet(rid,[])
    if key!="research":
        var ids: Array=t.get("packet",{}).get("m_fabao_inst_id",[]).duplicate();var expected: Array=built["ids"].duplicate();var sorted: Array=ids.duplicate();sorted.sort();expected.sort()
        if not bb(sorted==expected and not ids.is_empty() and int(ids.back())==primary,"MATERIAL_IDS",ids): return
        packet=make_packet(rid,ids,slot,1)
    if not bb(packet_is(t,1059,packet,1) and stable(j,r,1),"PENDING",t): return
    if not bb(not aa_ack(main,t,2).get("ok",true) and pending(main).is_empty() and stable(j,r,1),"NG_NO_WRITE"): return
    if not bb(tap(child,button),"RETRY"): return
    if key!="research":
        if not bb(tap(child.get("_m3_confirm"),"idDialog/idOk"),"RETRY_CONFIRM"): return
    t=pending(main)
    if not bb(packet_is(t,1059,packet,1) and tap(child,"idWinClose") and pending(main).is_empty() and stable(j,r,1),"CHILD_CLOSE_CANCEL"): return
    var gain: Dictionary=make_gain(target,9920011,1)
    var code: int=9002006 if key=="research" else 9002021
    var body: Dictionary=gain if key=="research" else make_long(gain,slot,1,[])
    if not bb(not aa_ack(main,t,code,body).get("ok",true) and stable(j,r,1),"LATE_ACK"): return
    if key=="research":
        if not bb(tap(v.get("cells").get(target),"idRecipeTap"),"REOPEN"): return
    elif not bb(tap(v,"UIFabaoList/idLayer/idFuMo"),"REOPEN"): return
    child=v.get("_route_child") as Control
    if not bb(tap(child,button),"FINAL_CLICK"): return
    if key!="research":
        if not bb(tap(child.get("_m3_confirm"),"idDialog/idOk"),"FINAL_CONFIRM"): return
    t=pending(main)
    if not bb(packet_is(t,1059,packet,1),"FINAL_PENDING",t): return
    r=aa_ack(main,t,code,body);await process_frame;await process_frame
    var final: Dictionary=r.get("projection",{}).get("snapshot",{})
    var loc: Dictionary=gca_location(final,9920011) if r.get("ok",false) else {}
    var correct: bool=r.get("ok",false) and stable(j,r,2) and page_of(main)==page and not is_instance_valid(v) and page.get_meta("o7c_generation",0)==2 and not loc.is_empty() and int(loc.get("gear",{}).get("m_fabao_id",0))==target
    if key=="research":
        correct=correct and int(loc.get("host",-1))==0 and int(loc.get("slot",-1))==200 and iid_at(page,slot)==-1 and int(final.get("m_money",-1))==30000
        if r.get("ok",false):
            for item in spec["items"]: correct=correct and gca_stock(final,int(item))==0
    else:
        correct=correct and int(loc.get("host",-1))==1 and int(loc.get("slot",-1))==slot and iid_at(page,slot)==9920011 and int(final.get("m_money",-1))==12345
        if r.get("ok",false):
            for iid in built["ids"]: correct=correct and gca_location(final,int(iid)).is_empty()
    if not bb(correct,"ACK_REFRESH",r): return
    if not bb(not aa_ack(main,t,code,body).get("ok",true) and stable(j,r,2),"DUPLICATE"): return
    if key=="research":
        if not bb(page.call("wearing_route_preview",slot)=="WEARING_LIST" and tap(page.call("_gesture_cell",slot),"idWearingTap") and candidate_click(candidate_of(page),9920011),"NEW_BAG_CANDIDATE"): return
        var equip_ticket: Dictionary=pending(main)
        var ep: Dictionary={"m_card_inst_id":1,"m_slot_idx":slot,"m_fabao_inst_id":9920011,"m_from_card_inst_id":0,"m_from_card":false}
        if not bb(packet_is(equip_ticket,1056,ep,2) and stable(j,r,2),"EQUIP_PENDING"): return
        r=answer(main,equip_ticket);await process_frame;await process_frame
        if not bb(r.get("ok",false) and stable(j,r,3) and iid_at(page,slot)==9920011,"EQUIP_ACK",r): return
    await close_page(main)
    if not bb(main.call("detach_o7c_isolated_journal") and pending(main).is_empty(),"DETACH"): return
    main.queue_free();await process_frame;await process_frame
    var reopened: RefCounted=WriterScript.new()
    if not bb(reopened.call("attach",path) and reopened.call("load_latest")==r,"DURABLE_REOPEN"): return
    reopened=null;j=null
    for f in DirAccess.get_files_at(path): DirAccess.remove_absolute(path.path_join(f))
    if not bb(DirAccess.remove_absolute(path)==OK,"CLEANUP"): return
    print("A11O8GDBB_SMOKE_PASS case="+key+" checks="+str(bb_count)+" master_blocked=14");quit(0)
