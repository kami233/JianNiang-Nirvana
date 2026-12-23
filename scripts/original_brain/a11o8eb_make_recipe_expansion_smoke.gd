extends "res://scripts/original_brain/a11o8e_make_item_smoke.gd"
const ExpansionReplay=preload("res://scripts/original_brain/original_equipment_resource_replay_stage87b.gd")
var eb_checks: int=0
func _initialize() -> void:
    create_timer(120.0).timeout.connect(func(): push_error("A11O8EB_CHECK_FAIL WATCHDOG");quit(2))
    call_deferred("_run")
func eb_check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O8EB_CHECK_FAIL "+tag);quit(2);return false
    eb_checks+=1
    print("A11O8EB_CHECK_PASS "+tag)
    return true
func eb_gear(iid: int,cfg: int,lv: int) -> Dictionary:
    var g: Dictionary=gear(iid,cfg,lv)
    if cfg in [231111001,231111101]:
        g["m_enchant_prop_id1"]=152;g["m_enchant_prop_id2"]=32;g["m_enchant_prop_id3"]=52
    return g
func eb_created(r: Dictionary,iid: int,cfg: int,lv: int,where: String,host: int=0,slot: int=200) -> bool:
    var row: Dictionary=make_row(r,iid)
    if row.is_empty(): return false
    var fb: Dictionary=row["fabao"]
    var loc: Dictionary=row["location"]
    return int(fb.get("m_fabao_id",0))==cfg and int(fb.get("m_level",0))==lv and int(fb.get("m_enchant_level",-1))==0 and int(fb.get("m_enchant_exp",-1))==0 and int(fb.get("m_enchant_prop_id1",-1))==152 and int(fb.get("m_enchant_prop_id2",-1))==32 and int(fb.get("m_enchant_prop_id3",-1))==52 and loc.get("where")==where and (where=="BAG" or (int(loc.get("card",0))==host and int(loc.get("slot",-1))==slot))
func eb_events(r: Dictionary,expected: Array) -> bool:
    var actual: Array=_events()
    var last: Dictionary=publications.back() if not publications.is_empty() else {}
    var ok: bool=actual==expected and last.get("generation",-1)==r.get("generation",-2) and last.get("token","")==r.get("token","missing") and publications.size()==int(r.get("generation",-1))
    print("A11O8EB_EVENT_WITNESS "+JSON.stringify({"actual":actual,"expected":expected,"generation":r.get("generation",-1),"ok":ok}))
    return ok
func eb_return(id: int,n: int) -> Dictionary:
    return {"m_type":2,"m_item_id":id,"m_item_inst_id":n,"m_level":1}
func eb_plan_reason(s: Dictionary,p: Dictionary,reason: String) -> bool:
    var replay: RefCounted=ExpansionReplay.new()
    var plan: Dictionary=replay.call("_make_plan",s,p)
    print("A11O8EB_PLAN_WITNESS "+JSON.stringify({"packet":p,"plan":plan,"expected_reason":reason}))
    return not plan.get("ok",true) and plan.get("reason")==reason
func _run() -> void:
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var path: String=temp.replace("\\","/").path_join("JN_A11O7B_O8EB_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
    var j: RefCounted=WriterScript.new()
    if not eb_check(DirAccess.make_dir_absolute(path)==OK and put(path.path_join("ISOLATED_ONLY.txt"),"A11O7B_TEST_ONLY") and j.call("attach",path),"ROOT"): return
    j.connect("committed",Callable(self,"_on_publish"))
    var genesis: Dictionary=fixture()
    var cap_ok: bool=fixture_cap_witness(genesis)
    var s: Dictionary=genesis["snapshot"]
    s["m_money"]=35000
    s["m_card_set"]["m_cards"][0]["m_level"]=50
    s["m_card_set"]["m_cards"][0]["m_slots"][0]["m_fabao"]=eb_gear(101,231111001,40)
    var bag: Array=s["m_fabao_set"]["m_fabaos"]
    bag[0]=eb_gear(102,221111101,20)
    bag[1]=eb_gear(103,231111001,40)
    bag.append(eb_gear(106,231111001,40));bag.append(eb_gear(107,231111001,40))
    bag.append(eb_gear(108,221111101,19));bag.append(eb_gear(109,231111001,39))
    bag.append(eb_gear(110,221111101,20))
    s["m_other_item_set"]["m_items"].append({"m_item_id":431111001,"m_quantity":1})
    for material in [431000001,431000002,431000003]: s["m_other_item_set"]["m_items"].append({"m_item_id":material,"m_quantity":6})
    var r: Dictionary=j.call("commit",genesis,0,"")
    if not eb_check(cap_ok and r.get("ok",false) and r.get("generation")==1 and int(r["projection"]["equipment_count"])==10 and publications.size()==1 and make_stock(r,431111001)==1,"GENESIS"): return
    var gate: RefCounted=MakeGateScript.new()
    if not eb_check(gate.call("open_session",j) and not gate.call("has_pending"),"SESSION"): return
    var cp: Dictionary=make_packet(1231111001,[102])
    var up: Dictionary=make_packet(1231111101,[103,101],0,1)
    var bp: Dictionary=make_packet(1231111101,[106,107])
    var bads: Array=[make_packet(1231111001,[]),make_packet(1231111001,[108]),make_packet(1231111001,[102,110]),make_packet(1231111001,[103]),make_packet(1231111001,[102],0,1),make_packet(1231111101,[109,101],0,1),make_packet(1231111101,[103,103]),make_packet(1231111101,[101,103]),make_packet(1231111201,[103,101])]
    var denied: bool=true
    for packet in bads:
        denied=not make_begin(gate,r,packet).get("ok",true) and not gate.call("has_pending") and denied
    if not eb_check(denied and stable(j,r,1),"INVALID_RECIPE_MATERIAL_OWNER_LEVEL"): return
    var probe: Dictionary=r["projection"]["snapshot"].duplicate(true)
    probe["m_money"]=9999
    var money_denied: bool=eb_plan_reason(probe,cp,"MAKE_MONEY_INSUFFICIENT")
    probe=r["projection"]["snapshot"].duplicate(true)
    for item in probe["m_other_item_set"]["m_items"]:
        if int(item["m_item_id"])==431000002: item["m_quantity"]=4
    if not eb_check(money_denied and eb_plan_reason(probe,cp,"MAKE_ITEM_STOCK") and stable(j,r,1),"MIXED_STOCK_AND_MONEY_PRECHECK"): return
    var main: Node=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    var entry: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    var form_entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not eb_check(is_instance_valid(entry) and is_instance_valid(form_entry) and main.call("bind_o7d_isolated_journal",j,50,[1]),"FORMAL_READ_BIND"): return
    entry.pressed.emit();await process_frame
    var page: Control=page_of(main)
    if not eb_check(is_instance_valid(page) and page.get_meta("o7c_generation",0)==1 and row_of(page,201).is_empty() and not row_of(page,102).is_empty(),"LIST_V1"): return
    var t: Dictionary=make_begin(gate,r,cp)
    if not eb_check(packet_is(t,1059,cp,1) and stable(j,r,1),"MIXED_CREATE_PENDING"): return
    var ng: Dictionary=make_answer(gate,t,2)
    if not eb_check(not ng.get("ok",true) and not gate.call("has_pending") and stable(j,r,1),"NG_ATOMIC"): return
    if not eb_check(make_fail_ack(gate,j,r,cp,9002006,make_gain(221111001,201),1) and make_fail_ack(gate,j,r,cp,9002006,make_gain(231111001,201,41),1) and make_fail_ack(gate,j,r,cp,9002006,make_gain(231111001,102),1),"GAIN_CONFIG_CAP_IDENTITY"): return
    if not eb_check(make_fail_ack(gate,j,r,cp,9002021,make_long(make_gain(231111001,201),200,0,[eb_return(7012,2),eb_return(8001,1)]),1) and make_fail_ack(gate,j,r,cp,9002021,make_long(make_gain(231111001,201),200,0,[eb_return(7013,4294967295),eb_return(7013,1)]),1) and make_fail_ack(gate,j,r,cp,9002021,make_long(make_gain(231111001,201),200,0,[eb_return(7012,4294967295)]),1),"RETURN_BATCH_REJECTS_UNKNOWN_AND_OVERFLOW"): return
    t=make_begin(gate,r,cp)
    if not eb_check(packet_is(t,1059,cp,1),"MIXED_CREATE_RETRY"): return
    # Four kinds of ordinary return item: repeated ID, zero=>one, existing and new stacks.
    var returns: Array=[eb_return(7011,1),eb_return(7012,2),eb_return(7012,0),eb_return(7013,0),eb_return(7014,3)]
    r=make_answer(gate,t,9002021,make_long(make_gain(231111001,201),200,0,returns));await process_frame;await process_frame
    make_witness(r,page,"BLUE_RESEARCH")
    if not eb_check(r.get("ok",false) and r.get("generation")==2 and eb_created(r,201,231111001,1,"BAG") and make_row(r,102).is_empty() and int(r["projection"]["m_money"])==25000 and int(r["projection"]["equipment_count"])==10,"MIXED_CREATE_ATOMIC"): return
    var spent: bool=make_stock(r,431111001)==0
    for material in [431000001,431000002,431000003]: spent=spent and make_stock(r,material)==1
    if not eb_check(spent and make_stock(r,7011)==3 and make_stock(r,7012)==4 and make_stock(r,7013)==1 and make_stock(r,7014)==3 and int(r["projection"]["m_gold"])==17 and j.call("load_latest")==r,"MULTI_RETURN_DURABLE"): return
    var expected: Array=[_event_row("Event_CardList_Changed",null),_event_row("Event_FabaoList_Changed",null)]
    for i in range(4): expected.append(_event_row("Event_ItemList_Changed",null))
    expected.append(_event_row("Event_FabaoList_Changed",201));expected.append(_event_row("Event_Money_Changed",null))
    for i in range(5): expected.append(_event_row("Event_ItemList_Changed",null))
    var cell: Control=cell_of(page,201)
    if not eb_check(page_of(main)==page and page.get_meta("o7c_generation",0)==2 and cell!=null and cell.get_node("idSprite/idLevel").text=="1" and row_of(page,102).is_empty() and eb_events(r,expected),"MIXED_EVENTS_AND_LIST"): return
    if not await shot("RecipeExpansion_blue_research"): eb_check(false,"SHOT_CREATE");return
    if not eb_check(not make_answer(gate,t,9002021,make_long(make_gain(231111001,201),200,0,returns)).get("ok",true) and not make_begin(gate,r,make_packet(1231111001,[110])).get("ok",true) and stable(j,r,2),"DUPLICATE_AND_DEPLETED_STOCK"): return
    await close_page(main)
    form_entry.pressed.emit();await process_frame;page=page_of(main)
    if not eb_check(is_instance_valid(page) and page.get_meta("o7c_generation",0)==2 and iid_at(page,0)==101,"FORM_V2"): return
    if not eb_check(make_fail_ack(gate,j,r,up,9002006,make_gain(231111101,202,4),2) and make_fail_ack(gate,j,r,up,9002021,make_long(make_gain(231111101,202,4),2,1),2),"UPGRADE_DEST_FENCE"): return
    t=make_begin(gate,r,up)
    if not eb_check(packet_is(t,1059,up,2) and stable(j,r,2) and iid_at(page,0)==101,"UPGRADE_PENDING"): return
    r=make_answer(gate,t,9002021,make_long(make_gain(231111101,202,4),0,1,[eb_return(7013,2)]));await process_frame;await process_frame
    make_witness(r,page,"BLUE_EQUIPPED_UPGRADE")
    if not eb_check(r.get("ok",false) and r.get("generation")==3 and eb_created(r,202,231111101,4,"EQUIPPED",1,0) and make_row(r,101).is_empty() and make_row(r,103).is_empty() and int(r["projection"]["m_money"])==15000 and int(r["projection"]["equipment_count"])==9 and make_stock(r,7013)==3,"BLUE_EQUIPPED_UPGRADE_ATOMIC"): return
    expected=[_event_row("Event_CardList_Changed",null),_event_row("Event_Card_Changed",1),_event_row("Event_FabaoList_Changed",null),_event_row("Event_FabaoList_Changed",202),_event_row("Event_FabaoList_Changed",202),_event_row("Event_Card_Changed",1),_event_row("Event_Money_Changed",null),_event_row("Event_ItemList_Changed",null)]
    var slot: Control=page.call("_gesture_cell",0)
    if not eb_check(page_of(main)==page and page.get_meta("o7c_generation",0)==3 and iid_at(page,0)==202 and slot!=null and slot.get_node("idLevel").text=="4" and eb_events(r,expected),"BLUE_UPGRADE_EVENTS_FORM"): return
    if not await shot("RecipeExpansion_blue_upgrade"): eb_check(false,"SHOT_UPGRADE");return
    await close_page(main)
    entry.pressed.emit();await process_frame;page=page_of(main)
    if not eb_check(is_instance_valid(page) and page.get_meta("o7c_generation",0)==3 and not row_of(page,202).is_empty(),"REENTER_LIST_V3"): return
    t=make_begin(gate,r,bp)
    if not eb_check(packet_is(t,1059,bp,3) and stable(j,r,3),"BAG_UPGRADE_PENDING"): return
    r=make_answer(gate,t,9002006,make_gain(231111101,203,40));await process_frame;await process_frame
    make_witness(r,page,"BLUE_BAG_UPGRADE")
    if not eb_check(r.get("ok",false) and r.get("generation")==4 and eb_created(r,203,231111101,40,"BAG") and make_row(r,106).is_empty() and make_row(r,107).is_empty() and eb_created(r,202,231111101,4,"EQUIPPED",1,0) and int(r["projection"]["m_money"])==5000 and int(r["projection"]["equipment_count"])==8,"BLUE_BAG_UPGRADE_ATOMIC"): return
    expected=[_event_row("Event_CardList_Changed",null),_event_row("Event_FabaoList_Changed",null),_event_row("Event_FabaoList_Changed",203),_event_row("Event_Money_Changed",null)]
    if not eb_check(page_of(main)==page and page.get_meta("o7c_generation",0)==4 and cell_of(page,203)!=null and eb_events(r,expected) and make_stock(r,7011)==3 and make_stock(r,7012)==4 and make_stock(r,7013)==3 and make_stock(r,7014)==3 and int(r["projection"]["m_gold"])==17 and not make_row(r,104).is_empty() and not make_row(r,105).is_empty() and not make_row(r,108).is_empty() and not make_row(r,109).is_empty() and not make_row(r,110).is_empty(),"BAG_LIST_AND_UNRELATED_STATE"): return
    var reopen: RefCounted=WriterScript.new()
    var fresh: RefCounted=MakeGateScript.new()
    var reopened: bool=reopen.call("attach",path) and reopen.call("load_latest")==r and fresh.call("open_session",reopen)
    var duplicate: Dictionary=fresh.call("begin",str(t["tx_id"]),1059,122,cp,4,str(r["token"]))
    if not eb_check(reopened and not duplicate.get("ok",true) and duplicate.get("reason")=="REQUEST_ID_ALREADY_COMMITTED" and fresh.call("close_session") and stable(j,r,4),"DURABLE_REOPEN"): return
    await close_page(main)
    if not eb_check(not is_instance_valid(page) and main.call("detach_o7c_isolated_journal") and not j.is_connected("committed",Callable(main,"_o7d_on_commit")) and gate.call("close_session") and not gate.call("has_pending") and not r.get("gameplay_authorized",true) and r.get("master_blocked")==14,"DETACH_AND_BOUNDARY"): return
    main.queue_free();await process_frame;await process_frame
    fresh=null;reopen=null;gate=null;j=null
    for f in DirAccess.get_files_at(path): DirAccess.remove_absolute(path.path_join(f))
    if not eb_check(DirAccess.remove_absolute(path)==OK,"CLEANUP"): return
    print("A11O8EB_EXPANSION_SMOKE_PASS checks=%d master_blocked=14"%eb_checks);quit(0)
