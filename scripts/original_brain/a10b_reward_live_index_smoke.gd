extends SceneTree
const Record=preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner=preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Port=preload("res://scripts/original_brain/original_reward_live_index_stage42.gd")
const Gate=preload("res://scripts/original_brain/original_reward_live_index_gate_stage42.gd")
const TYPES="12345,0|23451,1|34512,0|45123,1"
var port: RefCounted
var owner: RefCounted
var record: RefCounted
var index: RefCounted
var passed: int=0
class Observer:
    extends RefCounted
    var calls: Array=[]
    var index_view: RefCounted
    var ready_on_event: Array=[]
    func note(kind: String,args: Variant) -> void:
        calls.append([kind,args])
        ready_on_event.append(bool(index_view.call("_state_ok")))
    func card_list(args: Variant) -> void: note("CARD_LIST",args)
    func fabao_list(args: Variant) -> void: note("FABAO",args)
    func card(args: Variant) -> void: note("CARD",args)
    func form(args: Variant) -> void: note("FORM",args)
    func reset() -> void:
        calls.clear()
        ready_on_event.clear()
func _initialize() -> void: call_deferred("_run")
func _ok(v: bool,label: String) -> bool:
    if v:
        passed+=1
        print("A10B_CHECK_PASS "+label)
        return true
    push_error("A10B_REWARD_LIVE_INDEX_SMOKE_FAILED "+label)
    if port!=null: print("A10B_FORENSICS "+JSON.stringify({"handoff":port.call("handoff_snapshot"),"index_handoff":port.call("index_handoff_snapshot"),"index":index.call("diagnostics") if index!=null else {},"assets":port.call("asset_snapshot"),"owner":owner.call("status")}))
    quit(1)
    return false
func _gain(kind: int,id: int,inst: int,lv: int=1) -> Dictionary:
    return {"m_type":kind,"m_item_id":id,"m_item_inst_id":inst,"m_level":lv}
func _move() -> Dictionary: return port.call("handoff_pending_assets")
func _batch(rows: Array,key: String) -> bool: return bool(port.call("project_decoded_batch",rows,"Mail",key))
func _stage() -> Dictionary: return port.get("_z_assets")
func _card(id: int) -> Dictionary: return index.call("card_by_inst_id",id)
func _fabao(id: int) -> Dictionary: return index.call("fabao_by_inst_id",id)
func _rev() -> int: return int(index.call("revision"))
func _setup() -> bool:
    record=Record.new()
    owner=Owner.new()
    port=Port.new()
    if not owner.call("open_isolated",record): return false
    var cards: Array=[{"m_card_id":145101001,"m_card_inst_id":903,"m_level":1,"m_slots":[{"m_slot_idx":1,"m_fabao":{"m_fabao_id":221111001,"m_fabao_inst_id":703,"m_level":1,"m_enchant_level":0}}],"m_NowHp":400,"m_NowDamagedState":2}]
    var bag: Array=[{"m_fabao_id":221111001,"m_fabao_inst_id":702,"m_level":1}]
    var forms: Array=[{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":903}]}]
    if not (owner.call("stage_isolated_subset",cards,bag,forms) as Dictionary).get("ok",false): return false
    if not (owner.call("run_source_onloaded_subset") as Dictionary).get("ok",false): return false
    return bool(port.call("open_owner_handoff_fixture",record,owner,1000,20,{"consumed":7},30,{6071:1,7011:2},TYPES,90,10,1,1,true))
func _run() -> void:
    if not _ok(_setup(),"OPEN_A10A_OWNER"): return
    if not _ok(port.call("apply_decoded_expedition",9002001,{"m_info":[]}) and _batch([_gain(0,145101001,1001),_gain(1,221111001,2001,2),_gain(0,151102002,1002),_gain(1,257100601,2002),_gain(2,7011,3)],"first"),"STAGE_MIXED_BATCH"): return
    var frozen: Dictionary=port.call("asset_snapshot")
    if not _ok(_move().get("reason")=="INDEX_LIFECYCLE_BLOCKED" and port.call("asset_snapshot")==frozen,"NO_INDEX_NO_HANDOFF"): return
    if not _ok(port.call("attach_reward_index") and not port.call("attach_reward_index"),"SINGLE_EXACT_INDEX_ATTACH"): return
    index=port.call("reward_index_view")
    var old_card: Dictionary=owner.call("card_alias",903)
    var old_fb: Dictionary=owner.call("bag_alias",702)
    var c1: Dictionary=_stage()["cards"][1001]
    var c2: Dictionary=_stage()["cards"][1002]
    var f1: Dictionary=_stage()["fabaos"][2001]
    var f2: Dictionary=_stage()["fabaos"][2002]
    if not _ok(_rev()==1 and is_same(_card(903),old_card) and is_same(_fabao(702),old_fb) and index.call("form_card_at",0,0)==903 and _card(1001).is_empty() and _fabao(2001).is_empty(),"INITIAL_INDEX_AND_STAGED_INVISIBLE"): return
    var observer: Observer=Observer.new()
    observer.index_view=index
    var bus: RefCounted=owner.get("_bus")
    var t1: int=bus.call("add_listener","Event_CardList_Changed",Callable(observer,"card_list"))
    var t2: int=bus.call("add_listener","Event_FabaoList_Changed",Callable(observer,"fabao_list"))
    var t3: int=bus.call("add_listener","Event_Card_Changed",Callable(observer,"card"))
    var t4: int=bus.call("add_listener","Event_Form_Changed",Callable(observer,"form"))
    if not _ok(t1>0 and t2>0 and t3>0 and t4>0,"EXISTING_OWNER_BUS_OBSERVERS"): return
    var bag: Array=owner.get("_bag")
    var extra: Dictionary=old_fb.duplicate(true)
    extra["m_fabao_inst_id"]=7777
    bag.append(extra)
    if not _ok(_card(903).is_empty() and index.call("last_error")=="INDEX_STALE_REBUILD_REQUIRED" and _move().get("reason")=="INDEX_STALE_REBUILD_REQUIRED" and port.call("asset_snapshot")==frozen and _rev()==1,"PREEXISTING_STALE_BLOCKS_NO_AUTO_REBUILD"): return
    bag.pop_back()
    var embedded: Dictionary=old_card["m_slots"][0]["m_fabao"]
    bag.append(embedded)
    if not _ok(not _move().get("ok",false) and str(index.call("last_error")).begins_with("INVALID_TOPOLOGY:DUPLICATE_FABAO_INSTANCE") and not (index.call("rebuild_after_external_change") as Dictionary).get("ok",false) and _rev()==1,"DUPLICATE_GRAPH_FAILS_CLOSED"): return
    bag.pop_back()
    if not _ok(_card(903)==old_card and observer.calls.is_empty(),"VALID_TOPOLOGY_RESTORED_NO_EVENTS"): return
    var result: Dictionary=_move()
    print("A10B_HANDOFF_FORENSICS "+JSON.stringify(result))
    if not _ok(result.get("ok",false) and result.get("stale_blocked",false) and result.get("revision_before")==1 and result.get("revision_after")==2 and _rev()==2,"HANDOFF_STALE_THEN_SINGLE_EXPLICIT_REBUILD"): return
    if not _ok(is_same(_card(1001),c1) and is_same(_card(1002),c2) and is_same(_fabao(2001),f1) and is_same(_fabao(2002),f2) and is_same(_card(903),old_card) and is_same(_fabao(702),old_fb),"SIX_SHARED_ALIASES_NO_CLONE"): return
    if not _ok(_stage()["cards"].is_empty() and _stage()["fabaos"].is_empty() and index.call("owner_of_fabao",2001)=={"where":"BAG"} and index.call("owner_of_fabao",2002)=={"where":"BAG"} and index.call("fabao_id_by_inst_id",2002)==257100601 and (index.call("diagnostics") as Dictionary)["location_count"]==4,"DRAIN_STAGING_INDEX_LOCATIONS"): return
    if not _ok(observer.calls.is_empty() and (port.call("asset_snapshot") as Dictionary)["reward"]["items"][7011]==5 and c1["m_NowHp"]==642 and c2["m_NowHp"]==4289,"NO_LATE_GAIN_EVENT_REPLAY_OR_REGRANT"): return
    var hp: Dictionary=port.call("repair_max_hp",1001)
    if not _ok(hp.get("ok",false) and hp.get("hp")==642 and _rev()==2 and index.call("form_card_at",0,0)==903,"NEW_CARD_HP_AND_EXISTING_FORM"): return
    if not _ok((index.call("equip_from_bag",1001,1,2001) as Dictionary).get("ok",false) and _rev()==3 and observer.calls==[["FABAO",2001],["CARD",1001]] and observer.ready_on_event==[true,true] and is_same(_fabao(2001),f1) and index.call("owner_of_fabao",2001)=={"where":"EQUIPPED","card":1001,"slot":1},"EQUIP_NEW_ASSET_EVENT_ORDER_AND_READY_INDEX"): return
    observer.reset()
    if not _ok((index.call("change_fabao_level",2001,3) as Dictionary).get("ok",false) and _rev()==4 and f1["power"]==92 and observer.calls==[["CARD",1001]] and observer.ready_on_event==[true],"EQUIPPED_LEVEL_ROUTES_CARD"): return
    observer.reset()
    if not _ok((index.call("unequip_to_bag",1001,1) as Dictionary).get("ok",false) and _rev()==5 and is_same(owner.call("bag_alias",2001),f1) and f1["m_host"]==-1 and f1["m_slot"]==1 and observer.calls==[["FABAO",2001],["CARD",1001]] and observer.ready_on_event==[true,true],"UNEQUIP_NEW_ASSET_SAME_ALIAS"): return
    observer.reset()
    if not _ok((index.call("change_fabao_level",2001,4) as Dictionary).get("ok",false) and _rev()==6 and f1["power"]==96 and observer.calls==[["FABAO",2001]] and observer.ready_on_event==[true],"BAG_LEVEL_ROUTES_FABAO"): return
    observer.reset()
    if not _ok((index.call("set_form_inst",0,1,1001) as Dictionary).get("ok",false) and _rev()==7 and index.call("form_card_at",0,0)==903 and index.call("form_card_at",0,1)==1001 and observer.calls==[["FORM",0]] and observer.ready_on_event==[true],"NEW_CARD_FORM_ASSIGNMENT"): return
    observer.reset()
    if not _ok((index.call("set_form_inst",0,1,1001) as Dictionary).get("ok",false) and _rev()==8 and observer.calls.is_empty(),"UNCHANGED_FORM_NO_EVENT_SOURCE_REVISION"): return
    if not _ok(_batch([_gain(0,145101001,1003),_gain(1,221111001,2003)],"second") and _move().get("ok",false) and _rev()==9 and is_same(_card(1001),c1) and is_same(_fabao(2001),f1) and not _card(1003).is_empty() and not _fabao(2003).is_empty() and observer.calls.is_empty(),"SECOND_HANDOFF_SAME_INDEX_NEW_REVISION"): return
    if not _ok(not _batch([_gain(0,145101001,1003)],"second") and not _move().get("ok",false) and _rev()==9 and observer.calls.is_empty(),"REPLAY_NO_REVISION_OR_EVENTS"): return
    if not _ok(Gate.new().call("audit_index_handoff",record,owner,port) and not port.call("can_release_master") and not index.call("can_bind_real_player"),"MASTER_AND_EXISTING_A9O_GATE"): return
    bus.call("remove_listener","Event_CardList_Changed",t1)
    bus.call("remove_listener","Event_FabaoList_Changed",t2)
    bus.call("remove_listener","Event_Card_Changed",t3)
    bus.call("remove_listener","Event_Form_Changed",t4)
    port.call("close_fixture")
    if not _ok(_card(1001).is_empty() and (index.call("diagnostics") as Dictionary)["phase"]=="CLOSED" and is_same(owner.call("card_alias",1001),c1) and is_same(owner.call("bag_alias",2001),f1) and bus.call("listener_count","Event_Card_Changed")==0,"CLOSE_VIEW_KEEP_OWNER_REMOVE_OBSERVERS"): return
    owner.call("close_isolated")
    print("A10B_REWARD_LIVE_INDEX_SMOKE_PASS checks=%d master_blocked=14"%passed)
    quit(0)
