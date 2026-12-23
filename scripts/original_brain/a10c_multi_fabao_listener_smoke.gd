extends SceneTree
const Record=preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner=preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Port=preload("res://scripts/original_brain/original_multi_fabao_listener_stage43.gd")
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
    var scope: RefCounted
    var own_token: int=-1
    func first(args: Variant) -> void: note("FIRST",args)
    func second(args: Variant) -> void: note("SECOND",args)
    func self_remove(args: Variant) -> void:
        note("SELF",args)
        scope.call("stop_asset_observation",own_token)
    func reset() -> void:
        calls.clear()
        ready_on_event.clear()
func _initialize() -> void: call_deferred("_run")
func _ok(v: bool,label: String) -> bool:
    if v:
        passed+=1
        print("A10C_CHECK_PASS "+label)
        return true
    push_error("A10C_MULTI_FABAO_LISTENER_SMOKE_FAILED "+label)
    if port!=null: print("A10C_FORENSICS "+JSON.stringify({"handoff":port.call("handoff_snapshot"),"index_handoff":port.call("index_handoff_snapshot"),"index":index.call("diagnostics") if index!=null else {},"assets":port.call("asset_snapshot"),"owner":owner.call("status")}))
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
    if not _ok(_setup(),"OPEN_OWNER"): return
    if not _ok(port.call("apply_decoded_expedition",9002001,{"m_info":[]}) and port.call("attach_reward_index"),"ATTACH_SINGLE_INDEX"): return
    index=port.call("reward_index_view")
    if not _ok(not port.call("attach_reward_index") and _rev()==1,"NO_SECOND_INDEX"): return
    var observer: Observer=Observer.new()
    observer.index_view=index
    observer.scope=port
    var bus: RefCounted=owner.get("_bus")
    var external: int=bus.call("add_listener","Event_FabaoList_Changed",Callable(observer,"fabao_list"),10)
    var a: int=port.call("observe_asset_event","Event_FabaoList_Changed",Callable(observer,"first"),-2)
    var b: int=port.call("observe_asset_event","Event_FabaoList_Changed",Callable(observer,"second"),-2)
    observer.own_token=port.call("observe_asset_event","Event_FabaoList_Changed",Callable(observer,"self_remove"),-3)
    var c: int=port.call("observe_asset_event","Event_Card_Changed",Callable(observer,"card"))
    if not _ok(a>0 and b>0 and c>0 and observer.own_token>0 and port.call("listener_scope_count")==4 and bus.call("listener_count","Event_FabaoList_Changed")==4,"REGISTER_EXISTING_BUS"): return
    if not _ok(not port.call("stop_asset_observation",external) and port.call("observe_asset_event","Unknown",Callable(observer,"first"))==-1,"FOREIGN_TOKEN_AND_UNKNOWN_EVENT_BLOCKED"): return
    if not _ok(_batch([_gain(0,145101001,1001),_gain(1,221111001,2001,2),_gain(1,257100601,2002),_gain(1,237200701,2003),_gain(1,257300301,2004)],"multi") and _move().get("ok",false) and _rev()==2 and observer.calls.is_empty(),"FOUR_CONFIG_HANDOFF_NO_GAIN_REPLAY"): return
    var f1: Dictionary=_fabao(2001)
    var f2: Dictionary=_fabao(2002)
    var f3: Dictionary=_fabao(2003)
    var f4: Dictionary=_fabao(2004)
    if not _ok(f1["power"]==88 and f2["power"]==0 and f3["power"]==0 and f4["power"]==0,"SOURCE_INITIAL_POWER"): return
    f1["m_enchant_prop_id1"]=0
    f1.erase("m_enchant_prop_id2")
    f1["m_enchant_prop_id3"]=600
    f1["c_special_cards"]="fixture_stale"
    if not _ok((index.call("change_fabao_level",2001,3) as Dictionary).get("ok",false) and f1["power"]==92 and f1["power_original"]==80 and f1["power_grow"]==4 and is_same(_fabao(2001),f1),"GUN_FILLINFO_REFERENCE"): return
    if not _ok(f1["m_enchant_prop_id1"]==151 and f1["m_enchant_prop_id2"]==31 and f1["m_enchant_prop_id3"]==600 and not f1.has("c_special_cards"),"DEFAULT_ZERO_MISSING_KEEP_NONZERO_LUA_NIL"): return
    if not _ok(observer.calls==[["SELF",2001],["FIRST",2001],["SECOND",2001],["FABAO",2001]] and observer.ready_on_event==[true,true,true,true] and port.call("listener_scope_count")==3,"PRIORITY_STABLE_SELF_REMOVE_READY"): return
    observer.reset()
    if not _ok((index.call("change_fabao_level",2002,3) as Dictionary).get("ok",false) and f2["power"]==0 and f2["power_original"]==0 and f2["power_grow"]==0 and f2["m_enchant_level"]==1 and f2["m_enchant_prop_id1"]==226 and observer.calls==[["FIRST",2002],["SECOND",2002],["FABAO",2002]],"XB_CONFIG_NOT_GUN_NO_SELF_REPLAY"): return
    observer.reset()
    if not _ok((index.call("add_fabao_level",2003,2) as Dictionary).get("ok",false) and f3["m_level"]==3 and f3["power"]==0 and f3["element_type"]=="yb" and f3["m_enchant_prop_id1"]==407,"YB_ADD_LEVEL"): return
    if not _ok((index.call("change_fabao_level",2004,4) as Dictionary).get("ok",false) and f4["power"]==0 and f4["element_type"]=="tb" and f4["m_enchant_prop_id1"]==623 and f4["m_enchant_level"]==1,"TB_SET_LEVEL"): return
    observer.reset()
    var before: Dictionary=f4.duplicate(true)
    var rev: int=_rev()
    if not _ok(not (index.call("change_fabao_level",2004,0) as Dictionary).get("ok",false) and not (index.call("change_fabao_level",9999,3) as Dictionary).get("ok",false) and f4==before and _rev()==rev and observer.calls.is_empty(),"INVALID_LEVEL_MISSING_NO_EVENTS"): return
    # Unsupported config is quarantined; mutate only a synthetic test record's ID and restore it.
    var prev_id: Variant=f4["m_fabao_id"]
    f4["m_fabao_id"]=299999999
    var unknown: Dictionary=f4.duplicate(true)
    if not _ok((index.call("change_fabao_level",2004,5) as Dictionary).get("reason")=="UNVERIFIED_FABAO_CONFIG" and f4==unknown and _rev()==rev and observer.calls.is_empty(),"UNVERIFIED_CONFIG_BLOCKED"): return
    f4["m_fabao_id"]=prev_id
    if not _ok(port.call("stop_asset_observation",a) and not port.call("stop_asset_observation",a) and bus.call("listener_count","Event_FabaoList_Changed")==2,"EXPLICIT_REMOVE_IDEMPOTENT"): return
    if not _ok((index.call("equip_from_bag",1001,1,2001) as Dictionary).get("ok",false) and observer.calls==[["SECOND",2001],["FABAO",2001],["CARD",1001]],"EQUIP_EXISTING_EVENT_PATH"): return
    observer.reset()
    if not _ok((index.call("add_fabao_level",2001,1) as Dictionary).get("ok",false) and f1["power"]==96 and f1["m_host"]==1001 and observer.calls==[["CARD",1001]] and observer.ready_on_event==[true] and is_same(_fabao(2001),f1),"EQUIPPED_FILLINFO_CARD_EVENT"): return
    observer.reset()
    if not _ok((index.call("unequip_to_bag",1001,1) as Dictionary).get("ok",false) and f1["m_host"]==-1 and f1["m_slot"]==1 and is_same(owner.call("bag_alias",2001),f1) and observer.calls==[["SECOND",2001],["FABAO",2001],["CARD",1001]],"UNEQUIP_SAME_OBJECT"): return
    if not _ok(Gate.new().call("audit_index_handoff",record,owner,port) and not index.call("can_bind_real_player") and not port.call("can_release_master"),"MASTER_BLOCKED_EXISTING_GATE"): return
    observer.reset()
    port.call("close_fixture")
    if not _ok(port.call("listener_scope_count")==0 and bus.call("listener_count","Event_FabaoList_Changed")==1 and bus.call("listener_count","Event_Card_Changed")==0 and _fabao(2001).is_empty() and not port.call("stop_asset_observation",external),"CLOSE_OWN_TOKENS_KEEP_FOREIGN"): return
    # Direct dispatch only on test bus; the remaining foreign callback observes closed index.
    bus.call("dispatch_event","Event_FabaoList_Changed",2001)
    if not _ok(observer.calls==[["FABAO",2001]] and observer.ready_on_event==[false] and is_same(owner.call("bag_alias",2001),f1),"NO_SCOPED_CALLBACK_AFTER_CLOSE"): return
    bus.call("remove_listener","Event_FabaoList_Changed",external)
    owner.call("close_isolated")
    print("A10C_MULTI_FABAO_LISTENER_SMOKE_PASS checks=%d master_blocked=14"%passed)
    quit(0)
