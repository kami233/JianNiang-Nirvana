extends SceneTree
const Record=preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner=preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Port=preload("res://scripts/original_brain/original_expedition_refresh_reward_stage39.gd")
const Gate=preload("res://scripts/original_brain/original_expedition_refresh_reward_gate_stage39.gd")
const TYPES="12345,0|23451,1|34512,0|45123,1"
const NEXT="11111,1|22222,0|33333,1|44444,0"
var port: RefCounted
var record: RefCounted
var owner: RefCounted
var passed: int=0
func _initialize() -> void:
    call_deferred("_run")
func _ok(v: bool,label: String) -> bool:
    if v:
        passed+=1
        print("A9Y_CHECK_PASS "+label)
        return true
    push_error("A9Y_EXPEDITION_REFRESH_REWARD_SMOKE_FAILED "+label)
    if port!=null: print(JSON.stringify(port.call("reward_snapshot")))
    quit(1)
    return false
func _card(id: int,inst: int) -> Dictionary:
    return {"m_card_id":id,"m_card_inst_id":inst,"m_level":1,"m_slots":[],"m_NowHp":400,"m_NowDamagedState":2}
func _setup(gold: int=20,items: Dictionary={6071:1,7011:2},activity: Dictionary={"consumed":7}) -> bool:
    record=Record.new()
    owner=Owner.new()
    port=Port.new()
    if not owner.call("open_isolated",record): return false
    var cards: Array=[_card(145101001,903),_card(151102003,906),_card(151102005,907)]
    if not (owner.call("stage_isolated_subset",cards,[],[]) as Dictionary).get("ok",false): return false
    if not (owner.call("run_source_onloaded_subset") as Dictionary).get("ok",false): return false
    return bool(port.call("open_reward_fixture",record,owner,1000,gold,activity,30,items,TYPES))
func _open(sea: int=1) -> bool:
    return bool(port.call("draft_open",sea,[903,906,907]))
func _sea(sea: int,inst: int,left: int=0) -> Dictionary:
    return {"m_sea_id":sea,"m_explition_left_time":left,"m_robed_times":0,"m_card_type":"12345,0","m_form_idx":0,"m_fight_cap":100,"m_add_gold":7,"m_add_money":50,"m_add_yuanzhengbi":3,"m_target_cards":[{"m_pos":0,"m_inst_id":inst,"m_id":145101001 if inst==903 else 151102003,"m_level":1,"m_bt_level":0,"m_target_fabaos":[]}]}
func _apply(rows: Array=[],code: int=9002001) -> bool:
    return bool(port.call("apply_decoded_expedition",code,{"m_info":rows}))
func _status(left: int,reward: bool,sea: int=1,code: int=9003409) -> bool:
    return bool(port.call("observe_decoded_sea_status",sea,code,left,reward))
func _s() -> Dictionary:
    return port.call("reward_snapshot")
func _ids() -> Array:
    return _s()["departure"]["draft"]["ids"]
func _rows() -> Array:
    return _s()["departure"]["draft"]["shared"]["info"]["m_info"]
func _refresh(gold: bool,confirmed: bool=true) -> Dictionary:
    return port.call("refresh_begin",gold,confirmed)
func _rr(t: int,c: int,new_type: String="") -> bool:
    return bool(port.call("refresh_reply",t,c,new_type))
func _claim() -> Dictionary:
    return port.call("reward_begin")
func _cr(t: int,c: int,raw: Dictionary={}) -> bool:
    return bool(port.call("reward_reply",t,c,raw))
func _gain(id: int,quantity: int,kind: int=2) -> Dictionary:
    return {"m_type":kind,"m_item_id":id,"m_item_inst_id":quantity,"m_level":1}
func _reward(rows: Array) -> Dictionary:
    return {"m_gold":7,"m_money":50,"m_yuanzhengbi":3,"m_rewards":{"m_gain_items":rows},"m_four_seas_next_card_type":NEXT}
func _end() -> void:
    port.call("close_fixture")
    owner.call("close_isolated")
func _run() -> void:
    if not _ok(_setup() and _apply() and _open(),"OPEN_IDLE_FIXTURE"): return
    if not _ok(_refresh(true).get("status")=="BLOCKED" and _claim().is_empty() and not _status(0,false,0) and not _status(0,false,1,2),"UNKNOWN_OR_WRONG_STATUS_BLOCKED"): return
    if not _ok(_status(8,false) and _refresh(true).get("status")=="BLOCKED" and _claim().is_empty(),"ACTIVE_VOYAGE_BLOCKED"): return
    if not _ok(_status(0,false) and port.call("draft_toggle",903)=="SELECTED" and _refresh(true,false).get("status")=="CONFIRM_REQUIRED" and _ids()==[903],"REFRESH_CONFIRMATION"): return
    var req: Dictionary=_refresh(true)
    if not _ok(req.get("code")==1315 and req["dest"]==122 and req["packet"]=={"m_sea_id":1,"m_use_gold":true} and _ids().is_empty() and _s()["ledger"]["gold"]==20,"CLEAR_BEFORE_REQUEST_NO_CHARGE"): return
    if not _ok(_s()["trace"].slice(-2)==[["CleanSeaInfoBeforeRefresh"],["StartSessionIntent","refresh",req["packet"]]],"CLEAR_THEN_SEND_ORDER"): return
    if not _ok(_refresh(false).get("status")=="BLOCKED" and port.call("draft_toggle",906)=="BLOCKED" and (port.call("departure_begin",0) as Dictionary).is_empty() and not _rr(int(req["token"])+1,9003407,"55555,0"),"PENDING_CORRELATION"): return
    if not _ok(_rr(int(req["token"]),2) and _ids().is_empty() and _s()["ledger"]["gold"]==20 and _s()["next_types"]==TYPES,"FAILURE_NO_COST_NO_SELECTION_RESTORE"): return
    req=_refresh(true)
    if not _ok(not _rr(int(req["token"]),9003407,"bad") and _s()["ledger"]["gold"]==20 and _rr(int(req["token"]),9003407,"55555,0"),"MALFORMED_BLOCKED_GOLD_SUCCESS"): return
    if not _ok(_s()["ledger"]=={"money":1000,"gold":15,"activity":{"consumed":12}} and _s()["next_types"]=="12345,0|55555,0|34512,0|45123,1" and not _rr(int(req["token"]),9003407,"55555,0"),"GOLD_COST_ACTIVITY_AND_ONE_SEA"): return
    req=_refresh(false)
    if not _ok(req["packet"]["m_use_gold"]==false and _rr(int(req["token"]),9003407,"22222,1") and _s()["items"]=={7011:2} and _s()["ledger"]["gold"]==15,"ITEM_COST_DELETE_ZERO"): return
    if not _ok(_refresh(false).get("status")=="INSUFFICIENT" and _claim().is_empty(),"ITEM_EMPTY_AND_NO_REWARD"): return
    req=_refresh(true)
    if not _ok(_apply([],9003085) and not _rr(int(req["token"]),9003407,"44444,1") and _s()["ledger"]["gold"]==15,"STALE_REFRESH_RESPONSE"): return
    _end()
    if not _ok(_setup(4,{}, {}) and _apply() and _open() and _status(0,false) and _refresh(true).get("status")=="INSUFFICIENT","GOLD_INSUFFICIENT"): return
    _end()
    var row: Dictionary=_sea(1,903)
    var other: Dictionary=_sea(2,906,9)
    if not _ok(_setup() and _apply([row,other]) and _open() and _ids()==[903] and _status(0,true),"COMPLETED_SERVER_SNAPSHOT_IDS_ONLY"): return
    var before: Dictionary=(owner.call("card_alias",903) as Dictionary).duplicate(true)
    if not _ok((port.call("source_membership",903) as Dictionary)["using"]==100 and _refresh(true).get("status")=="BLOCKED","REWARD_READY_OCCUPANCY"): return
    req=_claim()
    if not _ok(req.get("code")==1320 and req["dest"]==122 and req["packet"]=={"m_sea_id":1} and _claim().is_empty() and not _cr(int(req["token"])+1,9003411,_reward([])),"REWARD_REQUEST_AND_DUPLICATE_FENCE"): return
    if not _ok(_cr(int(req["token"]),2) and _ids()==[903] and _s()["ledger"]["gold"]==20 and _s()["batches"].is_empty(),"REWARD_FAILURE_NO_CLEAR_NO_GRANT"): return
    req=_claim()
    var raw: Dictionary=_reward([_gain(6071,0),_gain(7011,3),_gain(7011,2)])
    var broken: Dictionary=raw.duplicate(true)
    broken["m_four_seas_next_card_type"]="bad"
    if not _ok(not _cr(int(req["token"]),9003411,broken) and _ids()==[903] and _s()["ledger"]["gold"]==20,"MALFORMED_REWARD_ATOMIC_FENCE"): return
    if not _ok(_cr(int(req["token"]),9003411,raw) and _ids().is_empty() and _rows()[0]["m_target_cards"].is_empty() and _rows()[1]==other,"CLEAR_ONLY_TARGET_SEA"): return
    if not _ok(_s()["ledger"]=={"money":1050,"gold":27,"activity":{"consumed":7}} and _s()["yzb"]==33 and _s()["next_types"]==NEXT,"DIRECT_CURRENCIES_NO_CONSUME_ACTIVITY"): return
    if not _ok(_s()["items"]=={6071:1,7011:2} and _s()["batches"][0]["rows"]==raw["m_rewards"]["m_gain_items"] and _s()["status"]["reward"]==false,"COROUTINE_INTENT_NOT_SYNC_ITEM_GRANT"): return
    var names: Array=[]
    for event in _s()["trace"]: names.append(event[0])
    var ci: int=names.find("CleanSeaInfo")
    if not _ok(ci>=0 and names.slice(ci)==["CleanSeaInfo","AddGold","Event_Gold_ChangedIntent","AddMoney","Event_Money_ChangedIntent","AddYzb","GainItemBatchCoroutineIntent","ShowRPByPackageIntent","AssignFourSeas","setFormTabIntent","setFormPosIntent","GetRewardsSuccessIntent","RemoveSessionIntent"],"SOURCE_REWARD_ORDER"): return
    if not _ok(not _cr(int(req["token"]),9003411,raw) and _claim().is_empty() and port.call("project_next_ordinary_batch") and _s()["items"]=={6071:2,7011:7} and not port.call("project_next_ordinary_batch"),"MANUAL_ORDINARY_BATCH_EXACTLY_ONCE"): return
    if not _ok((port.call("source_membership",903) as Dictionary)["using"]==false and (port.call("source_membership",906) as Dictionary)["using"]==101 and owner.call("card_alias",903)==before and Gate.new().call("audit_reward",record,owner,port),"OWNER_UNCHANGED_OTHER_OCCUPANCY_MASTER_FENCE"): return
    _end()
    if not _ok(_setup() and _apply([row]) and _open() and _status(0,true),"UNSUPPORTED_BATCH_FIXTURE"): return
    req=_claim()
    raw=_reward([_gain(7011,3),_gain(145101001,999,0)])
    if not _ok(_cr(int(req["token"]),9003411,raw) and not port.call("project_next_ordinary_batch") and _s()["items"]=={6071:1,7011:2} and _s()["batches"][0]["rows"]==raw["m_rewards"]["m_gain_items"],"UNSUPPORTED_BATCH_RETAINED_NO_PARTIAL_GRANT"): return
    _end()
    if not _ok(_setup() and _apply([row]) and _open() and _status(0,true),"STALE_REWARD_FIXTURE"): return
    req=_claim()
    if not _ok(not req.is_empty() and _apply([],9003085) and not _cr(int(req["token"]),9003411,_reward([])) and _s()["ledger"]["gold"]==20,"STALE_REWARD_NO_GRANT"): return
    _end()
    print("A9Y_EXPEDITION_REFRESH_REWARD_SMOKE_PASS checks=%d master_blocked=14"%passed)
    quit(0)
