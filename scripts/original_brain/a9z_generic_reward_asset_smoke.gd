extends SceneTree
const Record=preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner=preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Port=preload("res://scripts/original_brain/original_generic_reward_asset_stage40.gd")
const Gate=preload("res://scripts/original_brain/original_generic_reward_asset_gate_stage40.gd")
const TYPES="12345,0|23451,1|34512,0|45123,1"
const NEXT="11111,1|22222,0|33333,1|44444,0"
var port: RefCounted
var owner: RefCounted
var record: RefCounted
var passed: int=0
func _initialize() -> void:
    call_deferred("_run")
func _ok(v: bool,label: String) -> bool:
    if v:
        passed+=1
        print("A9Z_CHECK_PASS "+label)
        return true
    push_error("A9Z_GENERIC_REWARD_ASSET_SMOKE_FAILED "+label)
    if port!=null: print(JSON.stringify(port.call("asset_snapshot")))
    quit(1)
    return false
func _gain(kind: int,id: int,inst: int,lv: int=1) -> Dictionary:
    return {"m_type":kind,"m_item_id":id,"m_item_inst_id":inst,"m_level":lv}
func _batch(rows: Array,key: String,reason: String="Mail") -> bool:
    return bool(port.call("project_decoded_batch",rows,reason,key))
func _s() -> Dictionary:
    return port.call("asset_snapshot")
func _a() -> Dictionary:
    return _s()["assets"]
func _r() -> Dictionary:
    return _s()["reward"]
func _setup(energy: int=90) -> bool:
    record=Record.new()
    owner=Owner.new()
    port=Port.new()
    if not owner.call("open_isolated",record): return false
    var cards: Array=[{"m_card_id":145101001,"m_card_inst_id":903,"m_level":1,"m_slots":[],"m_NowHp":400,"m_NowDamagedState":2}]
    var bag: Array=[{"m_fabao_id":221111001,"m_fabao_inst_id":702,"m_level":1}]
    if not (owner.call("stage_isolated_subset",cards,bag,[]) as Dictionary).get("ok",false): return false
    if not (owner.call("run_source_onloaded_subset") as Dictionary).get("ok",false): return false
    return bool(port.call("open_asset_fixture",record,owner,1000,20,{"consumed":7},30,{6071:1,7011:2},TYPES,energy,10,1,1,true))
func _run() -> void:
    if not _ok(_setup(),"OPEN_FENCED_ASSET_FIXTURE"): return
    var before: Dictionary=(owner.call("card_alias",903) as Dictionary).duplicate(true)
    var bag_before: Dictionary=(owner.call("bag_alias",702) as Dictionary).duplicate(true)
    if not _ok(_batch([{"m_hit":0}],"miss") and _a()["cards"].is_empty() and _s()["trace"][-1]==["MissedDropSkipped"],"MISSED_DROP_SKIPS_ALL_FIELDS"): return
    var cash: Array=[_gain(2,1000000200,1),_gain(2,1000000010,1),_gain(2,1100000007,2),_gain(2,1200000050,2),_gain(2,1300000003,3)]
    if not _ok(_batch(cash,"cash") and _a()["energy"]==255 and _a()["reputation"]==19 and _r()["ledger"]=={"money":1100,"gold":34,"activity":{"consumed":7}},"ENCODED_CURRENCY_THRESHOLDS_CAP_ACTIVITY"): return
    var q: Dictionary=_gain(2,1100000010,99);q["m_quantity"]=0
    if not _ok(_batch([q],"zero") and _r()["ledger"]["gold"]==34,"LUA_ZERO_QUANTITY_NOT_FALLBACK"): return
    q["m_quantity"]=3
    if not _ok(_batch([q],"override") and _r()["ledger"]["gold"]==64,"EXPLICIT_QUANTITY_PRECEDENCE"): return
    if not _ok(_batch([{"m_type":2,"m_item_id":1200000002}],"default") and _r()["ledger"]["money"]==1102,"MISSING_QUANTITY_DEFAULT_ONE"): return
    if not _ok(_batch([_gain(2,6071,0),_gain(2,7011,3)],"items") and _r()["items"]=={6071:2,7011:5},"ORDINARY_ZERO_ONE_AND_MERGE"): return
    if not _ok(_batch([_gain(2,7004,2),_gain(2,6061,1)],"events") and _s()["trace"].slice(-4)==[["Event_GainUseItem_ChangedIntent",7004,0],["Event_ItemList_ChangedIntent",7004,2],["Event_ItemShouShenLing_ChangedIntent",6061,0],["Event_ItemList_ChangedIntent",6061,1]],"SPECIAL_ITEM_EVENT_BEFORE_INSERT"): return
    if not _ok(_batch([_gain(2,655101001,0)],"chip0") and _a()["chips"][655101001]["m_quantity"]==0 and _a()["chips"][655101001]["target_item_id"]==155101001,"CHIP_ZERO_PRESERVED_COMBINATION"): return
    if not _ok(_batch([_gain(2,655101001,4)],"chip4","ZhaoXianBang") and _a()["chips"][655101001]["m_quantity"]==4 and _s()["trace"][-1]==["ChipGainMessageIntent",655101001,4],"CHIP_MERGE_AND_MESSAGE"): return
    if not _ok(_batch([_gain(0,145101001,1001)],"card") and _a()["cards"][1001]["m_NowHp"]==642 and _a()["cards"][1001]["m_nowHp"]==0 and _a()["cards"][1001]["hp"]==569,"CARD_REWARD_HP_REUSES_A9L"): return
    var staged_card1: Dictionary=_a()["cards"][1001]
    if not _ok(not staged_card1.has("mp") and not staged_card1.has("mp_original") and staged_card1["hp_original"]==543 and staged_card1["att_original"]==274 and staged_card1["def_original"]==135 and staged_card1["att"]==286 and staged_card1["def"]==143,"CARD1_OPTIONAL_MP_ABSENT_SOURCE_STATS"): return
    if not _ok(_s()["trace"].slice(-3)==[["CapacityWarningIntent","card"],["Event_CardList_ChangedIntent",1001,false],["InitializeRewardHp",1001,642]],"CAPACITY_WARNING_AND_EVENT_BEFORE_HP"): return
    var card: Dictionary=_gain(0,151102002,1002);card["m_NowHp"]=123;card.erase("m_level");card["m_item_level"]=1
    if not _ok(_batch([card],"card2") and _a()["cards"][1002]["m_exp"]==123 and _a()["cards"][1002]["m_NowHp"]==4289 and _s()["trace"].has(["SetBookStateIntent","card",2,1]),"SOURCE_CONSTRUCTOR_POSITIONAL_ARGUMENTS_BOOK"): return
    var staged_card2: Dictionary=_a()["cards"][1002]
    if not _ok(not staged_card2.has("mp") and not staged_card2.has("mp_original") and staged_card2["hp_original"]==4092 and staged_card2["att_original"]==2069 and staged_card2["def_original"]==1026 and staged_card2["att"]==2167 and staged_card2["def"]==1090,"CARD2_OPTIONAL_MP_ABSENT_SOURCE_STATS"): return
    print("A9Z1_MP_FORENSICS "+JSON.stringify({"card1":staged_card1,"card2":staged_card2}))
    if not _ok(_batch([_gain(1,221111001,2001,2)],"fabao") and _a()["fabaos"][2001]["power"]==88 and _a()["fabaos"][2001]["m_enchant_level"]==0 and _a()["fabaos"][2001]["m_host"]==-1 and _s()["trace"].has(["SetBookStateIntent","fabao",145,1]),"FABAO_DEFAULT_ENCHANT_POWER_BOOK"): return
    if not _ok(_batch([_gain(1,257100601,2002),_gain(1,237200701,2003),_gain(1,257300301,2004)],"special") and _a()["fabaos"][2002]["m_enchant_level"]==1 and _a()["fabaos"][2003]["m_enchant_level"]==1 and _a()["fabaos"][2004]["m_enchant_level"]==1,"THREE_SPECIAL_ELEMENT_ENCHANT_ONE"): return
    if not _ok(_batch([_gain(3,1221111001,5),_gain(3,1221111001,99)],"recipe") and _a()["recipes"]==[1221111001] and _s()["trace"].slice(-3)==[["RecipeGainMessageIntent",1221111001,221111001],["Event_RecipeList_ChangedIntent",1221111001],["RecipeGainMessageIntent",1221111001,221111001]],"RECIPE_DEDUP_BUT_MESSAGE_TWICE"): return
    var frozen: Dictionary=_s()
    if not _ok(not _batch([_gain(2,6071,5),_gain(0,145101001,903)],"duplicate") and _s()==frozen and not _batch([_gain(1,221111001,702)],"bagduplicate"),"EXISTING_OWNER_INSTANCE_AND_ATOMIC_BATCH_FENCE"): return
    if not _ok(not _batch([_gain(0,145101001,1001)],"stagedduplicate") and not _batch([_gain(1,221111001,2005),_gain(1,221111001,2005)],"internalduplicate") and not _batch([_gain(2,7011,7)],"items") and _s()==frozen,"DUPLICATE_STAGED_AND_BATCH_REPLAY_FENCE"): return
    var invalid: Dictionary=_gain(0,145101001,1003);invalid["m_NowDamagedState"]=2
    if not _ok(not _batch([invalid],"invalidslots") and not _batch([_gain(2,999999,1)],"unknown") and not _batch([_gain(0,151102002,1003)],"catch","Level3RollCard") and _s()==frozen,"UNVERIFIED_CONFIG_AND_CATCH_UI_BLOCKED"): return
    var sea: Dictionary={"m_sea_id":1,"m_explition_left_time":0,"m_robed_times":0,"m_card_type":"12345,0","m_form_idx":0,"m_fight_cap":100,"m_add_gold":7,"m_add_money":50,"m_add_yuanzhengbi":3,"m_target_cards":[{"m_pos":0,"m_inst_id":903,"m_id":145101001,"m_level":1,"m_bt_level":0,"m_target_fabaos":[]}]}
    if not _ok(port.call("apply_decoded_expedition",9002001,{"m_info":[sea]}) and port.call("draft_open",1,[903]) and port.call("observe_decoded_sea_status",1,9003409,0,true),"A9Y_REWARD_LIFECYCLE_REUSE"): return
    var req: Dictionary=port.call("reward_begin")
    var raw: Dictionary={"m_gold":7,"m_money":50,"m_yuanzhengbi":3,"m_rewards":{"m_gain_items":[_gain(1,221111001,2005),_gain(2,7011,2),_gain(3,1221111001,1)]},"m_four_seas_next_card_type":NEXT}
    if not _ok(not req.is_empty() and port.call("reward_reply",int(req["token"]),9003411,raw) and _r()["batches"].size()==1 and not _a()["fabaos"].has(2005) and _r()["items"][7011]==5,"A9Y_CALLBACK_QUEUES_WITHOUT_IMMEDIATE_GRANT"): return
    if not _ok(not port.call("project_next_ordinary_batch") and not _batch([],"bypass") and port.call("project_next_generic_batch") and _a()["fabaos"].has(2005) and _r()["items"][7011]==7 and _r()["batches"].is_empty() and not port.call("project_next_generic_batch"),"SINGLE_QUEUE_CONSUMER_MIXED_BATCH"): return
    if not _ok(_r()["ledger"]=={"money":1152,"gold":71,"activity":{"consumed":7}} and _r()["yzb"]==33 and owner.call("card_alias",903)==before and owner.call("bag_alias",702)==bag_before and (owner.call("card_alias",1001) as Dictionary).is_empty() and (owner.call("bag_alias",2005) as Dictionary).is_empty(),"OWNER_NOT_INSERTED_AND_ASSETS_LEDGER_TRUTH"): return
    if not _ok(Gate.new().call("audit_assets",record,owner,port) and not port.call("can_release_master"),"MASTER_FENCE"): return
    port.call("close_fixture")
    owner.call("close_isolated")
    if not _ok(_setup(100) and _batch([_gain(2,1000000010,1)],"energy_limit", "") and _a()["energy"]==100 and _s()["trace"]==[["PlaySoundIntent","SOUND_CHOUKA"]],"LUA_EMPTY_REASON_TRUTHY_ENERGY_LIMIT"): return
    if not _ok(port.call("apply_decoded_expedition",9002001,{"m_info":[sea]}) and port.call("draft_open",1,[903]) and port.call("observe_decoded_sea_status",1,9003409,0,true),"UNSUPPORTED_QUEUE_FIXTURE"): return
    req=port.call("reward_begin")
    raw["m_rewards"]["m_gain_items"]=[_gain(2,7011,5),_gain(2,999999,1)]
    if not _ok(not req.is_empty() and port.call("reward_reply",int(req["token"]),9003411,raw),"UNSUPPORTED_QUEUE_RECEIPT_RETAINED"): return
    frozen=_s()
    if not _ok(not port.call("project_next_generic_batch") and _s()==frozen and _r()["batches"].size()==1 and _r()["items"][7011]==2,"UNSUPPORTED_QUEUE_NO_PARTIAL_GRANT"): return
    port.call("close_fixture")
    owner.call("close_isolated")
    print("A9Z_GENERIC_REWARD_ASSET_SMOKE_PASS checks=%d master_blocked=14"%passed)
    quit(0)
