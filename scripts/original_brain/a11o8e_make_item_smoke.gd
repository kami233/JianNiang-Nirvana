extends "res://scripts/original_brain/a11o8b_formation_ui_request_smoke.gd"
const MakeGateScript=preload("res://scripts/original_brain/original_equipment_request_gate_stage88.gd")
var make_checks: int=0
var make_nonce: int=0
func _initialize() -> void:
    create_timer(120.0).timeout.connect(func(): push_error("A11O8E_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func make_check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O8E_CHECK_FAIL "+tag); quit(2); return false
    make_checks+=1
    print("A11O8E_CHECK_PASS "+tag)
    return true
func make_packet(recipe: int,ids: Array,slot: int=200,host: int=0) -> Dictionary:
    return {"m_recipe_id":recipe,"m_card_inst_id":[],"m_fabao_inst_id":ids.duplicate(),"m_equipFabao_SlotIdx":slot,"m_fabao_to_card_inst_id":host}
func make_begin(g: RefCounted,r: Dictionary,p: Dictionary) -> Dictionary:
    make_nonce+=1
    var t: Dictionary=g.call("begin","o8e:%d"%make_nonce,1059,122,p,int(r["generation"]),str(r["token"]))
    print("A11O8E_REQUEST "+JSON.stringify(t))
    return t
func make_gain(cfg: int,iid: int,lv: int=1) -> Dictionary:
    return {"m_type":1,"m_item_id":cfg,"m_item_inst_id":iid,"m_level":lv}
func make_long(gain: Dictionary,slot: int,host: int,returns: Array=[]) -> Dictionary:
    return {"m_gain_item":gain.duplicate(true),"m_return_item":{"m_gain_items":returns.duplicate(true)},"m_equipFabao_SlotIdx":slot,"m_fabao_to_card_inst_id":host}
func make_answer(g: RefCounted,t: Dictionary,code: int,body: Variant=null) -> Dictionary:
    var r: Dictionary=g.call("accept",str(t.get("ticket","")),1059,122,code,body)
    print("A11O8E_ACK "+JSON.stringify({"code":code,"ok":r.get("ok",false),"reason":r.get("reason",""),"generation":r.get("generation",-1),"published":r.get("published",false)}))
    return r
func make_row(r: Dictionary,iid: int) -> Dictionary:
    for row in r.get("projection",{}).get("rows",[]):
        if int(row["fabao"]["m_fabao_inst_id"])==iid: return row
    return {}
func make_stock(r: Dictionary,iid: int) -> int:
    for row in r.get("projection",{}).get("snapshot",{}).get("m_other_item_set",{}).get("m_items",[]):
        if int(row["m_item_id"])==iid: return int(row["m_quantity"])
    return 0
func make_created(r: Dictionary,iid: int,cfg: int,lv: int,where: String,host: int=0,slot: int=200) -> bool:
    var row: Dictionary=make_row(r,iid)
    if row.is_empty(): return false
    var fb: Dictionary=row["fabao"]
    var loc: Dictionary=row["location"]
    return int(fb.get("m_fabao_id",0))==cfg and int(fb.get("m_level",0))==lv and int(fb.get("m_enchant_level",-1))==0 and int(fb.get("m_enchant_exp",-1))==0 and int(fb.get("m_enchant_prop_id1",-1))==151 and int(fb.get("m_enchant_prop_id2",-1))==31 and int(fb.get("m_enchant_prop_id3",-1))==51 and loc.get("where")==where and (where=="BAG" or (int(loc.get("card",0))==host and int(loc.get("slot",-1))==slot))
func make_witness(r: Dictionary,page: Control,label: String) -> void:
    print("A11O8E_STATE "+JSON.stringify({"step":label,"generation":r.get("generation",-1),"money":r.get("projection",{}).get("m_money",-1),"equipment_count":r.get("projection",{}).get("equipment_count",-1),"rows":r.get("projection",{}).get("rows",[]),"item_rows":r.get("projection",{}).get("item_rows",[]),"events":_events(),"page_generation":page.get_meta("o7c_generation",-1) if is_instance_valid(page) else -1}))
func make_event_sequence(r: Dictionary,tag: String,expected: Array) -> bool:
    var actual: Array=_events()
    var published: Dictionary=publications.back() if not publications.is_empty() else {}
    var ok: bool=actual==expected and published.get("generation",-1)==r.get("generation",-2) and published.get("token","")==r.get("token","missing") and publications.size()==int(r.get("generation",-1))
    print("A11O8EA_EVENT_WITNESS "+JSON.stringify({"tag":tag,"actual":actual,"expected":expected,"generation":r.get("generation",-1),"published_generation":published.get("generation",-1),"publication_count":publications.size(),"token_matches":published.get("token","")==r.get("token","missing"),"ok":ok}))
    if ok: print("A11O8EA_EVENT_PASS "+tag)
    return ok
func make_fail_ack(g: RefCounted,j: RefCounted,r: Dictionary,p: Dictionary,code: int,body: Variant,n: int) -> bool:
    var t: Dictionary=make_begin(g,r,p)
    if not t.get("ok",false): return false
    var bad: Dictionary=make_answer(g,t,code,body)
    return not bad.get("ok",true) and not g.call("has_pending") and stable(j,r,n)
func _run() -> void:
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var path: String=temp.replace("\\","/").path_join("JN_A11O7B_O8E_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
    var j: RefCounted=WriterScript.new()
    if not make_check(DirAccess.make_dir_absolute(path)==OK and put(path.path_join("ISOLATED_ONLY.txt"),"A11O7B_TEST_ONLY") and j.call("attach",path),"ROOT"): return
    j.connect("committed",Callable(self,"_on_publish"))
    var genesis: Dictionary=fixture()
    var cap_ok: bool=fixture_cap_witness(genesis)
    var s: Dictionary=genesis["snapshot"]
    s["m_money"]=25000
    s["m_card_set"]["m_cards"][0]["m_slots"][0]["m_fabao"]["m_level"]=20
    var bag: Array=s["m_fabao_set"]["m_fabaos"]
    bag[1]["m_level"]=20
    bag.append(gear(106,221111001,20)); bag.append(gear(107,221111001,20))
    s["m_other_item_set"]["m_items"].append({"m_item_id":421111001,"m_quantity":1})
    for material in [421000001,421000002,421000003,421000004]: s["m_other_item_set"]["m_items"].append({"m_item_id":material,"m_quantity":6})
    var r: Dictionary=j.call("commit",genesis,0,"")
    if not make_check(cap_ok and r.get("ok",false) and r.get("generation")==1 and int(r["projection"]["equipment_count"])==7 and publications.size()==1 and make_stock(r,421111001)==1,"GENESIS"): return
    var gate: RefCounted=MakeGateScript.new()
    if not make_check(gate.call("open_session",j) and not gate.call("open_session",j) and not gate.call("has_pending"),"EXPLICIT_SESSION"): return
    var cp: Dictionary=make_packet(1221111001,[])
    var up: Dictionary=make_packet(1221111101,[103,101],0,1)
    var bp: Dictionary=make_packet(1221111101,[106,107])
    var wrong: Dictionary=cp.duplicate(true); wrong["m_card_inst_id"]=[1]
    var invalid: Array=[wrong,make_packet(1221111002,[]),make_packet(1221111001,[102]),make_packet(1221111001,[],0,1),make_packet(1221111101,[103,103],0,1),make_packet(1221111101,[102,101],0,1),make_packet(1221111101,[103,101],2,1),make_packet(1221111101,[101,103]),make_packet(1221111101,[999,101],0,1),make_packet(1221111101,[103,101],200,1),make_packet(1221111101,["103",101],0,1)]
    var denied: bool=true
    for p in invalid:
        var bad: Dictionary=make_begin(gate,r,p)
        denied=denied and not bad.get("ok",true) and not gate.call("has_pending")
    if not make_check(denied and stable(j,r,1),"PREFLIGHT_INVALID_PACKETS"): return
    var main: Node=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    var entry: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    var form_entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not make_check(is_instance_valid(entry) and is_instance_valid(form_entry) and main.call("bind_o7d_isolated_journal",j,30,[1]),"FORMAL_READ_BIND"): return
    entry.pressed.emit();await process_frame
    var page: Control=page_of(main)
    if not make_check(is_instance_valid(page) and page.get_meta("o7c_generation",0)==1 and row_of(page,201).is_empty(),"LIST_V1"): return
    var t: Dictionary=make_begin(gate,r,cp)
    if not make_check(packet_is(t,1059,cp,1) and stable(j,r,1) and row_of(page,201).is_empty(),"CREATE_PENDING_NO_WRITE"): return
    if not make_check(not make_begin(gate,r,up).get("ok",true) and not gate.call("accept","wrong",1059,122,9002006,make_gain(221111001,201)).get("ok",true) and gate.call("has_pending") and stable(j,r,1),"PENDING_MISMATCH"): return
    var bad: Dictionary=make_answer(gate,t,2)
    if not make_check(not bad.get("ok",true) and bad.get("reason")=="SOURCE_OPERATION_FAILED" and not gate.call("has_pending") and stable(j,r,1),"NG_NO_WRITE"): return
    if not make_check(make_fail_ack(gate,j,r,cp,9002006,make_gain(221111101,201),1) and make_fail_ack(gate,j,r,cp,9002006,make_gain(221111001,102),1) and make_fail_ack(gate,j,r,cp,9002006,make_gain(221111001,201,21),1),"INVALID_GAIN_NO_WRITE"): return
    if not make_check(make_fail_ack(gate,j,r,cp,9002021,make_long(make_gain(221111001,201),0,1),1) and make_fail_ack(gate,j,r,cp,9002021,make_long(make_gain(221111001,201),200,0,[{"m_type":2,"m_item_id":1200001000,"m_item_inst_id":1,"m_level":1}]),1),"FORGED_DEST_OR_RETURN"): return
    t=make_begin(gate,r,cp)
    if not make_check(packet_is(t,1059,cp,1),"CREATE_RETRY"): return
    r=make_answer(gate,t,9002006,make_gain(221111001,201));await process_frame;await process_frame
    make_witness(r,page,"CREATE")
    if not make_check(r.get("ok",false) and r.get("generation")==2 and publications.size()==2 and make_created(r,201,221111001,1,"BAG") and int(r["projection"]["equipment_count"])==8 and int(r["projection"]["m_money"])==20000 and int(r["projection"]["m_gold"])==17,"CREATE_COMMIT"): return
    var spent_ok: bool=make_stock(r,421111001)==0
    for material in [421000001,421000002,421000003,421000004]: spent_ok=spent_ok and make_stock(r,material)==1
    if not make_check(spent_ok and make_stock(r,7011)==2 and make_stock(r,7012)==1 and int(r["projection"]["snapshot"]["m_card_set"]["m_cards"][0]["m_NowHp"])==7 and j.call("load_latest")==r,"CREATE_DURABLE_MATERIALS"): return
    var cell: Control=cell_of(page,201)
    var make_events_create: bool=make_event_sequence(r,"CREATE",[_event_row("Event_CardList_Changed",null), _event_row("Event_FabaoList_Changed",null), _event_row("Event_ItemList_Changed",null), _event_row("Event_ItemList_Changed",null), _event_row("Event_ItemList_Changed",null), _event_row("Event_ItemList_Changed",null), _event_row("Event_ItemList_Changed",null), _event_row("Event_FabaoList_Changed",201), _event_row("Event_Money_Changed",null)])
    if not make_check(page_of(main)==page and page.get_meta("o7c_generation",0)==2 and not row_of(page,201).is_empty() and cell!=null and cell.get_node("idSprite/idLevel").text=="1" and _events().count(_event_row("Event_ItemList_Changed",null))==5 and _events().has(_event_row("Event_FabaoList_Changed",201)) and make_events_create,"CREATE_EVENT_AND_LIST"): return
    if not await shot("MakeItem_created_list"): make_check(false,"SHOT_CREATE");return
    if not make_check(not make_answer(gate,t,9002006,make_gain(221111001,201)).get("ok",true) and not make_begin(gate,r,cp).get("ok",true) and stable(j,r,2),"CREATE_DUPLICATE_AND_STOCK"): return
    await close_page(main)
    form_entry.pressed.emit();await process_frame;page=page_of(main)
    if not make_check(is_instance_valid(page) and page.get_meta("o7c_generation",0)==2 and iid_at(page,0)==101,"FORM_V2"): return
    if not make_check(make_fail_ack(gate,j,r,up,9002006,make_gain(221111101,202),2),"SHORT_RESPONSE_EQUIPPED_BLOCK"): return
    if not make_check(make_fail_ack(gate,j,r,up,9002021,make_long(make_gain(221111101,202),2,1),2) and make_fail_ack(gate,j,r,up,9002021,make_long(make_gain(221111101,101),0,1),2) and make_fail_ack(gate,j,r,up,9002021,make_long(make_gain(221111101,202),0,1,[{"m_type":2,"m_item_id":7011,"m_item_inst_id":4294967295,"m_level":1}]),2),"UPGRADE_INVALID_ACK_ATOMIC"): return
    t=make_begin(gate,r,up)
    if not make_check(packet_is(t,1059,up,2) and iid_at(page,0)==101 and stable(j,r,2),"UPGRADE_PENDING"): return
    var ret: Array=[{"m_type":2,"m_item_id":7011,"m_item_inst_id":2,"m_level":1},{"m_type":2,"m_item_id":7011,"m_item_inst_id":0,"m_level":1}]
    r=make_answer(gate,t,9002021,make_long(make_gain(221111101,202,4),0,1,ret));await process_frame;await process_frame
    make_witness(r,page,"EQUIPPED_UPGRADE")
    if not make_check(r.get("ok",false) and r.get("generation")==3 and publications.size()==3 and make_created(r,202,221111101,4,"EQUIPPED",1,0) and make_row(r,101).is_empty() and make_row(r,103).is_empty() and int(r["projection"]["equipment_count"])==7 and int(r["projection"]["m_money"])==15000,"UPGRADE_REPLACE_ATOMIC"): return
    if not make_check(make_stock(r,7011)==5 and make_stock(r,7012)==1 and int(r["projection"]["m_gold"])==17 and int(r["projection"]["snapshot"]["m_card_set"]["m_cards"][0]["m_NowHp"])==7 and not make_row(r,104).is_empty() and j.call("load_latest")==r,"RETURN_QUANTITY_AND_UNRELATED_STATE"): return
    var slot: Control=page.call("_gesture_cell",0)
    var make_events_equipped_upgrade: bool=make_event_sequence(r,"EQUIPPED_UPGRADE",[_event_row("Event_CardList_Changed",null), _event_row("Event_Card_Changed",1), _event_row("Event_FabaoList_Changed",null), _event_row("Event_FabaoList_Changed",202), _event_row("Event_FabaoList_Changed",202), _event_row("Event_Card_Changed",1), _event_row("Event_Money_Changed",null), _event_row("Event_ItemList_Changed",null), _event_row("Event_ItemList_Changed",null)])
    if not make_check(page_of(main)==page and page.get_meta("o7c_generation",0)==3 and iid_at(page,0)==202 and slot!=null and slot.get_node("idLevel").text=="4" and _events().has(_event_row("Event_Card_Changed",1)) and _events().has(_event_row("Event_FabaoList_Changed",202)) and _events().count(_event_row("Event_ItemList_Changed",null))==2 and make_events_equipped_upgrade,"UPGRADE_EVENT_AND_FORM"): return
    if not await shot("MakeItem_equipped_upgrade"): make_check(false,"SHOT_UPGRADE");return
    await close_page(main)
    entry.pressed.emit();await process_frame;page=page_of(main)
    if not make_check(is_instance_valid(page) and page.get_meta("o7c_generation",0)==3 and not row_of(page,202).is_empty(),"REENTER_LIST_V3"): return
    t=make_begin(gate,r,bp)
    if not make_check(packet_is(t,1059,bp,3) and stable(j,r,3),"BAG_UPGRADE_PENDING"): return
    r=make_answer(gate,t,9002006,make_gain(221111101,203,1));await process_frame;await process_frame
    make_witness(r,page,"BAG_UPGRADE")
    if not make_check(r.get("ok",false) and r.get("generation")==4 and publications.size()==4 and make_created(r,203,221111101,1,"BAG") and make_row(r,106).is_empty() and make_row(r,107).is_empty() and int(r["projection"]["m_money"])==10000 and int(r["projection"]["equipment_count"])==6 and make_stock(r,7011)==5 and make_created(r,202,221111101,4,"EQUIPPED",1,0),"BAG_UPGRADE_COMMIT"): return
    var make_events_bag_upgrade: bool=make_event_sequence(r,"BAG_UPGRADE",[_event_row("Event_CardList_Changed",null), _event_row("Event_FabaoList_Changed",null), _event_row("Event_FabaoList_Changed",203), _event_row("Event_Money_Changed",null)])
    if not make_check(page_of(main)==page and page.get_meta("o7c_generation",0)==4 and cell_of(page,203)!=null and row_of(page,106).is_empty() and row_of(page,107).is_empty() and make_events_bag_upgrade,"BAG_UPGRADE_LIST"): return
    var reopen: RefCounted=WriterScript.new()
    var reopened: bool=reopen.call("attach",path) and reopen.call("load_latest")==r
    var fresh: RefCounted=MakeGateScript.new()
    reopened=reopened and fresh.call("open_session",reopen)
    var duplicate: Dictionary=fresh.call("begin",str(t["tx_id"]),1059,122,cp,4,str(r["token"]))
    if not make_check(reopened and not duplicate.get("ok",true) and duplicate.get("reason")=="REQUEST_ID_ALREADY_COMMITTED" and fresh.call("close_session") and stable(j,r,4),"DURABLE_REOPEN"): return
    await close_page(main)
    if not make_check(not is_instance_valid(page) and main.call("detach_o7c_isolated_journal") and not j.is_connected("committed",Callable(main,"_o7d_on_commit")) and gate.call("close_session") and not gate.call("has_pending") and not r.get("gameplay_authorized",true) and r.get("master_blocked")==14,"DETACH_AND_BOUNDARY"): return
    main.queue_free();await process_frame;await process_frame
    fresh=null;reopen=null;gate=null;j=null
    for f in DirAccess.get_files_at(path): DirAccess.remove_absolute(path.path_join(f))
    if not make_check(DirAccess.remove_absolute(path)==OK,"CLEANUP"): return
    print("A11O8E_MAKE_SMOKE_PASS checks=%d master_blocked=14"%make_checks);quit(0)
