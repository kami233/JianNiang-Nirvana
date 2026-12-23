extends SceneTree
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner = preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Port = preload("res://scripts/original_brain/original_expedition_attribute_stage36.gd")
const Gate = preload("res://scripts/original_brain/original_expedition_gate_stage36.gd")
const LOGIN = 9002001
const SYNC = 9003085
var port: RefCounted = Port.new()
var passed: int = 0
func _ok(value: bool,label: String) -> bool:
    if value:
        passed+=1
        print("A9V_CHECK_PASS "+label)
        return true
    push_error("A9V_EXPEDITION_ATTRIBUTE_STATE_SMOKE_FAILED "+label)
    print(JSON.stringify(port.call("expedition_snapshot")))
    quit(1)
    return false
func _initialize() -> void:
    call_deferred("_run")
func _gear(inst: int) -> Dictionary:
    return {"m_fabao_id":221111001,"m_fabao_inst_id":inst,"m_level":1,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200}
func _card(id: int,inst: int,hp: int,gear_inst: int=0) -> Dictionary:
    var slots: Array=[]
    if gear_inst>0: slots.append({"m_slot_idx":1,"m_fabao":_gear(gear_inst)})
    return {"m_card_id":id,"m_card_inst_id":inst,"m_level":1,"m_slots":slots,"m_NowHp":hp,"m_NowDamagedState":2}
func _wire_card(id: int,inst: int,pos: int=0,gear: bool=false) -> Dictionary:
    var f: Array=[]
    if gear: f.append({"m_pos":1,"m_id":221111001,"m_level":1,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200})
    return {"m_pos":pos,"m_inst_id":inst,"m_id":id,"m_level":1,"m_bt_level":0,"m_target_fabaos":f}
func _sea(id: int,form_idx: int,left: int,cards: Array) -> Dictionary:
    return {"m_explition_left_time":left,"m_robed_times":0,"m_card_type":"fixture","m_form_idx":form_idx,"m_fight_cap":1234,"m_target_cards":cards,"m_add_gold":2,"m_add_money":30,"m_add_yuanzhengbi":4,"m_sea_id":id}
func _snap() -> Dictionary:
    return port.call("expedition_snapshot")
func _attrs(inst: int,skip: bool=false) -> Dictionary:
    return port.call("source_attributes",inst,skip)
func _member(inst: int) -> Dictionary:
    return port.call("source_membership",inst)
func _apply(code: int,rows: Array,open_sea: Variant=null) -> bool:
    return bool(port.call("apply_decoded_expedition",code,{"m_info":rows},open_sea))
func _run() -> void:
    var record: RefCounted=Record.new()
    var owner: RefCounted=Owner.new()
    var gate: RefCounted=Gate.new()
    if not _ok(bool(owner.call("open_isolated",record)),"OWNER_OPEN"): return
    var cards: Array=[_card(145101001,901,400,701),_card(151102002,902,3000),_card(145101001,903,400,702),_card(151102013,904,2000),_card(151102002,905,3000)]
    var forms: Array=[{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":901}]},{"m_form_idx":8,"m_slots":[{"m_pos":0,"m_card_inst_id":902}]}]
    if not _ok(bool((owner.call("stage_isolated_subset",cards,[],forms) as Dictionary).get("ok",false)) and bool((owner.call("run_source_onloaded_subset") as Dictionary).get("ok",false)),"OWNER_SUBSET"): return
    if not _ok(not _apply(LOGIN,[]) and not bool(port.call("open_guild_transaction",record,owner,0,0,{})),"CLOSED_OLD_ENTRY"): return
    if not _ok(bool(port.call("open_expedition_fixture",record,owner,150000,1500,{"consumed":7})),"OPEN_FIXTURE"): return
    if not _ok(not bool(_attrs(901).get("ok",false)) and not bool(_member(901).get("ok",false)) and port.call("expedition_using",901)==null,"UNKNOWN_NOT_EMPTY"): return
    if not _ok(not bool(port.call("open_expedition_fixture",record,owner,0,0,{})) and not _apply(LOGIN,[],7),"REOPEN_AND_LOGIN_TIMER_FENCE"): return
    if not _ok(_apply(LOGIN,[]) and _snap()["known"] and _member(903)["using"]==false and typeof(_member(903)["using"])==TYPE_BOOL,"EMPTY_EXPLICIT_FALSE"): return
    if not _ok(_member(901)["using"]==0 and typeof(_member(901)["using"])==TYPE_INT and _member(902)["using"]==8,"NORMAL_ZERO_SUPPORT_EIGHT"): return
    if not _ok(_attrs(901)["hp"]==829 and _attrs(901)["att"]==553 and _attrs(901)["def"]==306,"A9T_ZERO_GUILD_BASELINE"): return
    if not _ok(bool(port.call("decoded_skill_notify",9009016,[{"m_Id":1,"m_Level":1,"m_Exp":1000},{"m_Id":2,"m_Level":1,"m_Exp":750}])) and _attrs(901)["att"]==663 and _attrs(901)["def"]==364,"NONEMPTY_GUILD_BASELINE"): return
    var s1: Dictionary=_sea(77,12,9,[_wire_card(145101001,903,0,true),_wire_card(151102002,905,1),_wire_card(151102013,904,2)])
    var s2: Dictionary=_sea(4,0,0,[_wire_card(145101001,901)])
    var s3: Dictionary=_sea(99,7,6,[_wire_card(151102002,902)])
    if not _ok(_apply(LOGIN,[s1,s2,s3]) and _snap()["trace"].back()==["Assign:m_MyExplitionInfo",LOGIN,3],"LOGIN_ASSIGN_NO_TIMER"): return
    if not _ok(_member(903)["using"]==100 and _member(905)["using"]==100 and _member(904)["using"]==100,"EXP_INDEX_NOT_SEA_OR_FORM_ID"): return
    if not _ok(_member(901)["using"]==0 and _member(901)["expedition"]==101 and _member(901)["form_selection_blocked"] and _member(902)["using"]==8 and _member(902)["expedition"]==102,"NORMAL_FIRST_BUT_INDEPENDENT_EXPEDITION_GUARD"): return
    if not _ok(_attrs(901)["hp"]==829 and _attrs(901)["att"]==663 and _attrs(901)["def"]==364,"NORMAL_ATTR_PRIORITY"): return
    var exp: Dictionary=_attrs(903)
    if not _ok(bool(exp.get("ok",false)) and exp["hp"]==829 and exp["att"]==436 and exp["def"]==193 and exp["support"]=={"hp":0.0,"att":0.0,"def":0.0},"EXPEDITION_NO_SUPPORT_KEEP_ENCHANT_GUILD"): return
    if not _ok(_attrs(905)["hp"]==4289 and _attrs(905)["hp"]!=5361 and _attrs(903,true)==exp,"EXPEDITION_PARTNER_NOT_NORMAL_RELATION"): return
    if not _ok((port.call("form_display_projection",903,0) as Dictionary).is_empty() and (port.call("form_display_projection",903,100) as Dictionary).is_empty(),"NO_FAKE_NORMAL_FORM_PROJECTION"): return
    var c: Dictionary=owner.call("card_alias",903)
    var old_hp: int=int(c["m_NowHp"])
    var old_state: int=int(c["m_NowDamagedState"])
    var old_ledger: Dictionary=(port.call("guild_transaction_snapshot") as Dictionary)["ledger"]
    var before: Dictionary=_snap()
    var invalid: Dictionary=s1.duplicate(true)
    invalid["m_target_cards"][0]["m_target_fabaos"][0]["m_enchant_prop_id1"]=65536
    if not _ok(not _apply(SYNC,[s2,invalid],77) and _snap()==before,"INVALID_NESTED_UINT_ATOMIC"): return
    if not _ok(not _apply(SYNC,[s1,s1],77) and not _apply(2,[]) and _snap()==before,"DUPLICATE_AND_WRONG_CODE_ATOMIC"): return
    if not _ok(_apply(SYNC,[s2,s1],77) and _member(903)["using"]==101 and _member(902)["expedition"]==false,"SYNC_REPLACES_REORDER_AND_REMOVAL"): return
    var trace: Array=_snap()["trace"]
    if not _ok(trace.slice(trace.size()-3)==[["Assign:m_MyExplitionInfo",SYNC,2],["UpdateExpedition",77],["StartTimerIntent",77,9]],"ASSIGN_BEFORE_MATCHED_TIMER_INTENT"): return
    if not _ok(_apply(SYNC,[s1],55) and _snap()["trace"].back()==["UpdateExpedition",55],"NO_TIMER_FOR_UNMATCHED_SEA"): return
    if not _ok(_apply(SYNC,[s1]) and _snap()["trace"].back()==["Assign:m_MyExplitionInfo",SYNC,1],"NO_OPEN_UI_NO_TIMER_INTENT"): return
    if not _ok(c["m_NowHp"]==old_hp and c["m_NowDamagedState"]==old_state and (port.call("guild_transaction_snapshot") as Dictionary)["ledger"]==old_ledger,"NO_HP_STATE_OR_CURRENCY_WRITE_BY_SNAPSHOT"): return
    if not _ok(bool(port.call("apply_decoded_maintenance_reply",9004160,[{"m_slot":0,"m_card_inst_id":903,"m_remain_second":8,"m_Hp_Init_":400}],[])) and c["m_NowHp"]==517 and (port.call("snapshot") as Dictionary)["maintain"][0]["m_cardMaxXueLiang"]==829,"A9Q_REPAIR_CALLBACK_WITH_EXPEDITION_INDEX"): return
    port.call("manual_tick",false,false,{})
    if not _ok(c["m_NowHp"]==556,"A9Q_TICK_REUSE_NOT_REAL_TIMER"): return
    if not _ok(_apply(SYNC,[]) and _member(903)["using"]==false and _attrs(903)["hp"]==829 and c["m_NowHp"]==556,"CLEAR_SNAPSHOT_NO_HEAL_OR_FORM_INSERT"): return
    if not _ok(bool(gate.call("audit_expedition",record,owner,port)),"MASTER_14_LOCK"): return
    port.call("close_fixture")
    if not _ok(not _snap()["known"] and not _snap()["ready"] and not _apply(LOGIN,[]) and not bool(_attrs(903).get("ok",false)),"CLOSE_NO_STALE_STATE"): return
    if not _ok(bool(port.call("open_expedition_fixture",record,owner,0,0,{})) and not _snap()["known"] and not bool(_member(901).get("ok",false)),"REOPEN_REQUIRES_FRESH_SNAPSHOT"): return
    port.call("close_fixture")
    owner.call("close_isolated")
    if record.get("m_info")!=null or bool(record.call("is_packet_bound")) or bool(owner.call("can_bind_master")):
        push_error("A9V_EXPEDITION_ATTRIBUTE_STATE_SMOKE_FAILED RECORD_UNBOUND"); quit(1); return
    print("A9V_EXPEDITION_ATTRIBUTE_STATE_SMOKE_PASS checks=%d master_blocked=14"%passed)
    print("A9V_BOUNDARY DECODED_EXPEDITION_STATE_FIXTURE_ONLY no_real_expedition no_real_timer no_real_network no_real_listener no_real_UI no_real_rewards no_master no_real_player no_GM no_save no_main no_HUD")
    quit(0)
