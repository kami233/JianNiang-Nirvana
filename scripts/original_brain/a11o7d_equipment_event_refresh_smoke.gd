extends "res://scripts/original_brain/a11o7c_equipment_ui_bridge_smoke.gd"
# Reuse the exact O7CB fixture and helper functions, without changing its 34 gates.
const WriterScript=preload("res://scripts/original_brain/original_equipment_event_journal_stage87d.gd")
var dchecks: int=0
var publications: Array=[]
func _initialize() -> void:
    create_timer(90).timeout.connect(func(): push_error("A11O7D_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func dcheck(ok: bool,tag: String) -> bool:
    if not ok: push_error("A11O7D_CHECK_FAIL "+tag); quit(2); return false
    dchecks+=1; print("A11O7D_CHECK_PASS "+tag); return true
func _on_publish(gen: int,token: String,events: Array) -> void:
    publications.append({"generation":gen,"token":token,"events":events.duplicate(true)})
func _events() -> Array:
    return publications.back()["events"] if not publications.is_empty() else []
func _event_row(event_name: String,arg: Variant) -> Dictionary:
    return {"event":event_name,"arg":arg}
func _unload(seq: int=5) -> Dictionary:
    return {"seq":seq,"tx_id":"resource:%d"%seq,"request_code":1057,"dest":122,"response_code":1,"packet":{"m_card_inst_id":1,"m_slot_idx":2}}
func _run() -> void:
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var path: String=temp.replace("\\","/").path_join("JN_A11O7B_O7D_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
    var j: RefCounted=WriterScript.new()
    if not dcheck(DirAccess.make_dir_absolute(path)==OK and put(path.path_join("ISOLATED_ONLY.txt"),"A11O7B_TEST_ONLY") and j.call("attach",path) and not j.call("attach",path),"ISOLATED_SINGLE_ROOT"): return
    j.connect("committed",Callable(self,"_on_publish"))
    var genesis: Dictionary=fixture()
    if not dcheck(fixture_cap_witness(genesis),"O7CB_SOURCE_CAP_RETAINED"): return
    var receipt: Dictionary=j.call("commit",genesis,0,"")
    if not dcheck(receipt.get("ok",false) and receipt.get("generation")==1 and publications.size()==1 and _events().is_empty(),"GENESIS_PUBLISHED_ONCE"): return
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var entry: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    var form_entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not dcheck(entry!=null and form_entry!=null and main.call("bind_o7d_isolated_journal",j,30,[1]) and not main.call("bind_o7d_isolated_journal",j,30,[1]) and j.is_connected("committed",Callable(main,"_o7d_on_commit")),"EXPLICIT_SINGLE_SUBSCRIPTION"): return
    entry.pressed.emit(); await process_frame
    var page: Control=page_of(main); var cell: Control=cell_of(page,102)
    if not dcheck(page!=null and page.get_meta("o7c_generation",0)==1 and cell!=null and cell.get_node("idSprite/idLevel").text=="3","FORMAL_LIST_V1"): return
    var stale: Dictionary=j.call("commit",appended(receipt["document"],enhance()),0,"")
    if not dcheck(not stale.get("ok",true) and publications.size()==1 and page_of(main)==page and page.get_meta("o7c_generation",0)==1,"FAILED_COMMIT_NO_NOTIFICATION"): return
    receipt=commit_next(j,receipt,enhance()); await process_frame
    if not dcheck(receipt.get("ok",false) and receipt["generation"]==2 and publications.size()==2 and _events()==[_event_row("Event_FabaoList_Changed",102)],"BAG_ENHANCE_EVENT"): return
    cell=cell_of(page,102)
    if not dcheck(page_of(main)==page and cell!=null and cell.get_node("idSprite/idLevel").text=="6" and page.get_meta("o7c_generation",0)==2 and page.get("_enhance_fixture_money")==12225 and main.get("_o7d_refreshes")==1,"SAME_LIST_AUTO_REFRESH_V2"): return
    # Duplicate publication: exact same generation may not rebuild nodes.
    j.emit_signal("committed",2,str(receipt["token"]),_events()); await process_frame
    if not dcheck(page_of(main)==page and cell_of(page,102)==cell and main.get("_o7d_refreshes")==1,"DUPLICATE_EVENT_NO_REBUILD"): return
    if not dcheck(tap(cell,"idLianGong") and is_instance_valid(page.get("_enhance_detail")),"OPEN_REFRESHED_ENHANCE"): return
    var view: Control=page.get("_enhance_detail") as Control
    if not dcheck(view.get("projection")["level"]==6 and view.get("projection")["money"]==12225 and tap(view,"idWinClose"),"ENHANCE_NEW_BALANCE"): return
    if not dcheck(tap(page,"UIFabaoTabs/idPage3") and tap(cell_of(page,102),"idSprite"),"OPEN_DEVELOP_CHILD_V2"): return
    var old_child: Control=page.get("_develop_detail") as Control
    if not dcheck(is_instance_valid(old_child),"OLD_CHILD_PRESENT"): return
    receipt=commit_next(j,receipt,develop()); await process_frame; await process_frame
    if not dcheck(receipt.get("ok",false) and _events()==[_event_row("Event_ItemList_Changed",null),_event_row("Event_FabaoList_Changed",102)],"DEVELOP_SOURCE_EVENTS"): return
    if not dcheck(page_of(main)==page and not is_instance_valid(old_child) and page.get("_develop_detail")==null and page.get("_research_page")==3 and page.get_meta("o7c_generation",0)==3 and page.get("_develop_owned")["7011"]==0 and page.get("_develop_money")==12205,"STALE_CHILD_CANCEL_AND_TAB_RETAINED"): return
    if not dcheck(tap(cell_of(page,102),"idSprite"),"OPEN_DEVELOP_V3"): return
    view=page.get("_develop_detail") as Control
    if not dcheck(view!=null and view.get("projection")["level"]==2 and view.get("projection")["exp"]==10 and tap(view,"idWinClose"),"DEVELOP_CHILD_NEW_STATE"): return
    receipt=commit_next(j,receipt,reset()); await process_frame
    if not dcheck(receipt.get("ok",false) and _events()==[_event_row("Event_FabaoList_Changed",102)] and page_of(main)==page and page.get_meta("o7c_generation",0)==4 and page.get("_develop_gold")==2 and row_of(page,102)["fabao"]["m_enchant_prop_id2"]==201,"RESET_SOURCE_EVENT_AND_RESOURCE_V4"): return
    if not await shot("EventRefresh_develop_list"): quit(2); return
    await close_page(main); form_entry.pressed.emit(); await process_frame
    page=page_of(main)
    if not dcheck(page!=null and page.get_meta("o7c_generation",0)==4 and not page.call("_wearing_card")["gear"].has(2),"FORMAL_FORM_V4"): return
    receipt=commit_next(j,receipt,equip()); await process_frame
    var slot: Control=page.find_child("idItem3",true,false) as Control
    if not dcheck(receipt.get("ok",false) and _events()==[_event_row("Event_FabaoList_Changed",102),_event_row("Event_Card_Changed",1)],"EQUIP_SOURCE_EVENTS"): return
    if not dcheck(page_of(main)==page and page.get_meta("o7c_generation",0)==5 and page.call("_wearing_card")["iid"]==1 and page.call("_wearing_card")["gear"][2]["instance_id"]==102 and slot!=null and slot.get_node("idLevel").text=="6" and slot.has_node("idKaiFaLevelDi/idKaiFaLevel2") and page.get("_wearing_rows").size()==5,"SAME_FORM_AUTO_REFRESH_V5"): return
    if not await shot("EventRefresh_formation"): quit(2); return
    if not dcheck(tap(slot,"idWearingTap"),"OPEN_WEARING_V5"): return
    var candidate: Control=page.get_node_or_null("NativePage_WearingCandidates_A11O2A") as Control
    if not dcheck(is_instance_valid(candidate) and candidate.get_meta("o7c_generation",0)==5,"PINNED_CANDIDATE_V5"): return
    receipt=commit_next(j,receipt,_unload()); await process_frame; await process_frame
    if not dcheck(receipt.get("ok",false) and _events()==[_event_row("Event_FabaoList_Changed",102),_event_row("Event_Card_Changed",1)] and page_of(main)==page and page.get_meta("o7c_generation",0)==6 and not is_instance_valid(candidate) and not page.call("_wearing_card")["gear"].has(2),"UNLOAD_AUTO_REFRESH_CANCELS_CANDIDATE"): return
    await close_page(main); entry.pressed.emit(); await process_frame
    page=page_of(main)
    if not dcheck(page!=null and page.get_meta("o7c_generation",0)==6 and row_of(page,102)["location"]=={"where":"BAG"} and cell_of(page,102).get_node("idSprite/idLevel").text=="6","REENTRY_CROSS_PAGE_VERSION_V6"): return
    if not await shot("EventRefresh_owned"): quit(2); return
    # A fabricated future generation must never authorize a UI projection.
    j.emit_signal("committed",7,"not-a-valid-token",[]); await process_frame
    if not dcheck(page_of(main)==null and main.get("_o7d_last").get("reason")=="PUBLISHED_STATE_WITNESS_MISMATCH" and j.call("load_latest")["token"]==receipt["token"],"FORGED_PUBLICATION_FAIL_CLOSED"): return
    if not dcheck(main.call("detach_o7c_isolated_journal") and main.get("_o7c_session")==null and not j.is_connected("committed",Callable(main,"_o7d_on_commit")),"DETACH_RELEASES_SUBSCRIPTION"): return
    main.queue_free(); await process_frame; await process_frame
    for f in DirAccess.get_files_at(path): DirAccess.remove_absolute(path.path_join(f))
    if not dcheck(DirAccess.remove_absolute(path)==OK,"ISOLATED_CLEANUP"): return
    print("A11O7D_EVENT_REFRESH_SMOKE_PASS checks=%d master_blocked=14"%dchecks); quit(0)
