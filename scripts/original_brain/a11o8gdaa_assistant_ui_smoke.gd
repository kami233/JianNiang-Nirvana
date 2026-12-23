extends "res://scripts/original_brain/a11o8gca_assistant_multi_material_smoke.gd"
const AA_CASES={"xb_blue_bag":{"rid":1237100101,"mode":"BAG"},"xb_blue_both":{"rid":1237100101,"mode":"BOTH_EQUIPPED"},"xb_purple_item":{"rid":1247100001,"mode":"BAG"},"xb_orange_equipped":{"rid":1257100001,"mode":"PRIMARY_EQUIPPED"},"yb_blue_bag":{"rid":1237200101,"mode":"BAG"},"yb_blue_both":{"rid":1237200101,"mode":"BOTH_EQUIPPED"},"yb_purple_item":{"rid":1247200001,"mode":"BAG"},"yb_orange_equipped":{"rid":1257200001,"mode":"PRIMARY_EQUIPPED"},"tb_blue_bag":{"rid":1237300101,"mode":"BAG"},"tb_blue_both":{"rid":1237300101,"mode":"BOTH_EQUIPPED"},"tb_purple_item":{"rid":1247300001,"mode":"BAG"},"tb_orange_equipped":{"rid":1257300001,"mode":"PRIMARY_EQUIPPED"}}
const AA_BUTTON="UIFabaoUpgradeBody/idMaterialBlock/idFabaoCreate"
const AAPort=preload("res://scripts/original_brain/original_assistant_upgrade_projection_stage79c.gd")
func _initialize() -> void:
    create_timer(180.0).timeout.connect(func(): push_error("A11O8GDAA_CHECK_FAIL WATCHDOG");quit(2))
    call_deferred("_run")
func aa_check(ok: bool,tag: String,detail: Variant=null) -> bool:
    if not ok:
        print("A11O8GDAA_WITNESS "+JSON.stringify({"tag":tag,"detail":detail}))
        push_error("A11O8GDAA_CHECK_FAIL "+tag);quit(2);return false
    print("A11O8GDAA_CHECK_PASS "+tag);return true
func aa_cell(page: Control,iid: int) -> Control:
    return page.find_child("AssistantInstance_"+str(iid),true,false) as Control
func aa_ack(main: Node,t: Dictionary,code: int,body: Variant=null) -> Dictionary:
    return main.call("o8b_accept_isolated_response",str(t.get("ticket","")),1059,122,code,body)
func aa_open(page: Control,iid: int) -> Control:
    if not tap(aa_cell(page,iid),"idFuMo"): return null
    return page.get("_detail") as Control
func _run() -> void:
    var key: String="xb_blue_bag"
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("--o8gdaa-case="): key=arg.trim_prefix("--o8gdaa-case=")
    if not aa_check(AA_CASES.has(key),"CASE"): return
    var c: Dictionary=AA_CASES[key]; var row: Dictionary={}
    for raw in GCA_CASES:
        if int(raw["rid"])==int(c["rid"]): row=raw;break
    var built: Dictionary=gca_build(row,str(c["mode"]))
    if not aa_check(not built.is_empty(),"FIXTURE"): return
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var path: String=temp.replace("\\","/").path_join("JN_A11O7B_O8GDAA_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
    var j: RefCounted=WriterScript.new()
    if not aa_check(not DirAccess.dir_exists_absolute(path) and DirAccess.make_dir_absolute(path)==OK and put(path.path_join("ISOLATED_ONLY.txt"),"A11O7B_TEST_ONLY") and j.call("attach",path),"ROOT"): return
    j.connect("committed",Callable(self,"_on_publish"))
    var r: Dictionary=j.call("commit",built["genesis"],0,"")
    if not aa_check(r.get("ok",false) and stable(j,r,1),"GENESIS",r): return
    var main: Node=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    var entry: BaseButton=main.get("quick_buttons").get("idZhuShou") as BaseButton
    if not aa_check(is_instance_valid(entry) and main.call("bind_o7d_isolated_journal",j,50,[1]),"READONLY_SESSION"): return
    entry.pressed.emit();await process_frame
    var readonly_page: Control=page_of(main)
    var readonly_child: Control=aa_open(readonly_page,int(built["primary_id"])) if is_instance_valid(readonly_page) else null
    if not aa_check(is_instance_valid(readonly_child) and not readonly_child.get("_o8f_enabled") and tap(readonly_child,AA_BUTTON) and pending(main).is_empty() and stable(j,r,1),"READONLY_NO_REQUEST"): return
    if is_instance_valid(readonly_child.get("_m3_confirm")):
        if not tap(readonly_child.get("_m3_confirm"),"idDialog/idExtern"): aa_check(false,"READONLY_CANCEL");return
    if not tap(readonly_child,"idWinClose"): aa_check(false,"READONLY_CLOSE");return
    if not tap(readonly_page,"UIAssistant/idWinClose"): aa_check(false,"READONLY_PAGE_CLOSE");return
    await process_frame;await process_frame
    if not aa_check(main.call("detach_o7c_isolated_journal") and main.call("bind_o8b_isolated_journal",j,50,[1]),"SESSION"): return
    entry.pressed.emit();await process_frame
    var page: Control=page_of(main)
    if not aa_check(is_instance_valid(page) and page.name=="NativePage_Assistant_A11I" and page.get_meta("o7c_generation",0)==1,"PAGE"): return
    var port: RefCounted=AAPort.new()
    for a in GCA_CASES:
        var spec: Dictionary=a["spec"]
        var sample: Dictionary={"instance_id":999,"fabao":{"m_fabao_inst_id":999,"m_fabao_id":spec["primary_cfg"],"m_level":1,"element_type":spec["element"]},"location":{"where":"BAG"}}
        var p: Dictionary=port.call("project",sample,[sample],{},50,12345)
        var ok: bool=page.call("_o8gdaa_allowed",sample,p)
        sample["fabao"]["m_level"]=0
        if not aa_check(ok and not page.call("_o8gdaa_allowed",sample,p),"POLICY_%d"%int(a["rid"]),p): return
    var primary: int=int(built["primary_id"])
    var child: Control=aa_open(page,primary)
    if not aa_check(is_instance_valid(child) and child.get("_o8f_enabled") and not main.call("_o8gdaa_begin_from_assistant",page,child).get("ok",true),"ENTRY"): return
    var confirmation: bool=str(c["mode"])=="BOTH_EQUIPPED"
    if not aa_check(tap(child,AA_BUTTON),"CLICK"): return
    if confirmation:
        var modal: Control=child.get("_m3_confirm") as Control
        if not aa_check(is_instance_valid(modal) and pending(main).is_empty() and stable(j,r,1) and tap(modal,"idDialog/idExtern"),"CONFIRM_CANCEL"): return
        if not aa_check(pending(main).is_empty() and stable(j,r,1) and tap(child,AA_BUTTON),"CONFIRM_REOPEN"): return
        modal=child.get("_m3_confirm") as Control
        if not await shot("AssistantIntent_"+key): aa_check(false,"SHOT");return
        if not aa_check(is_instance_valid(modal) and tap(modal,"idDialog/idOk"),"CONFIRM_ACCEPT"): return
    else:
        if not await shot("AssistantIntent_"+key): aa_check(false,"SHOT");return
    var t: Dictionary=pending(main)
    var packet: Dictionary=t.get("packet",{})
    var actual: Array=packet.get("m_fabao_inst_id",[]).duplicate();actual.sort()
    var expect: Array=built["ids"].duplicate();expect.sort()
    var wire: Dictionary=built["packet"].duplicate(true);wire["m_fabao_inst_id"]=packet.get("m_fabao_inst_id",[])
    if not aa_check(actual==expect and not actual.is_empty() and packet["m_fabao_inst_id"].back()==primary and packet_is(t,1059,wire,1) and stable(j,r,1),"PENDING",t): return
    if not aa_check(not main.call("_o8gdaa_begin_from_assistant",page,child).get("ok",true) and pending(main)==t and stable(j,r,1),"UNSIGNALED_PENDING"): return
    if not aa_check(not aa_ack(main,t,2).get("ok",true) and pending(main).is_empty() and stable(j,r,1),"NG_NO_WRITE"): return
    if not aa_check(tap(child,AA_BUTTON),"RETRY"): return
    if confirmation:
        if not aa_check(tap(child.get("_m3_confirm"),"idDialog/idOk"),"RETRY_CONFIRM"): return
    t=pending(main)
    if not aa_check(packet_is(t,1059,wire,1) and stable(j,r,1),"RETRY_PENDING",t): return
    var gain: Dictionary=make_gain(int(row["spec"]["target"]),9920011,1)
    var host: int=int(wire["m_fabao_to_card_inst_id"]);var slot: int=int(wire["m_equipFabao_SlotIdx"])
    var code: int=9002021 if host>0 else 9002006
    var body: Dictionary=make_long(gain,slot,host,[]) if host>0 else gain
    r=aa_ack(main,t,code,body);await process_frame;await process_frame
    var final: Dictionary=r.get("projection",{}).get("snapshot",{})
    var loc: Dictionary=gca_location(final,9920011) if r.get("ok",false) else {}
    var ok: bool=r.get("ok",false) and r.get("generation")==2 and stable(j,r,2) and page_of(main)==page and page.get_meta("o7c_generation",0)==2 and pending(main).is_empty() and not loc.is_empty() and int(loc.get("host",-1))==host and int(loc.get("slot",-1))==slot and int(loc.get("gear",{}).get("m_fabao_id",0))==int(row["spec"]["target"]) and int(final.get("m_money",-1))==12345 and publications.size()==2 and not _events().is_empty() and page.get("_detail")==null and aa_cell(page,9920011)!=null
    if r.get("ok",false):
        for iid in built["ids"]: ok=ok and gca_location(final,int(iid)).is_empty() and aa_cell(page,int(iid))==null
        for item in row["spec"]["items"]: ok=ok and gca_stock(final,int(item))==3
    if not aa_check(ok,"ACK_REFRESH",r): return
    if not aa_check(not aa_ack(main,t,code,body).get("ok",true) and stable(j,r,2),"DUPLICATE"): return
    if not aa_check(tap(page,"UIAssistant/idWinClose"),"CLOSE"): return
    await process_frame
    if not aa_check(main.call("detach_o7c_isolated_journal") and pending(main).is_empty(),"DETACH"): return
    main.queue_free();await process_frame;await process_frame;j=null
    for f in DirAccess.get_files_at(path): DirAccess.remove_absolute(path.path_join(f))
    if not aa_check(DirAccess.remove_absolute(path)==OK,"CLEANUP"): return
    print("A11O8GDAA_UI_SMOKE_PASS case="+key+" policy=174 upgrade=1 master_blocked=14");quit(0)
