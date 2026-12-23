extends SceneTree
const Record=preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner=preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Port=preload("res://scripts/original_brain/original_reward_owner_handoff_stage41.gd")
const Gate=preload("res://scripts/original_brain/original_reward_owner_handoff_gate_stage41.gd")
const TYPES="12345,0|23451,1|34512,0|45123,1"
var port: RefCounted
var owner: RefCounted
var record: RefCounted
var passed: int=0
func _initialize() -> void:
    call_deferred("_run")
func _ok(v: bool,label: String) -> bool:
    if v:
        passed+=1
        print("A10A_CHECK_PASS "+label)
        return true
    push_error("A10A_REWARD_OWNER_HANDOFF_SMOKE_FAILED "+label)
    if port!=null: print(JSON.stringify({"assets":port.call("asset_snapshot"),"handoff":port.call("handoff_snapshot"),"owner":owner.call("status")}))
    quit(1)
    return false
func _gain(kind: int,id: int,inst: int,lv: int=1) -> Dictionary:
    return {"m_type":kind,"m_item_id":id,"m_item_inst_id":inst,"m_level":lv}
func _batch(rows: Array,key: String) -> bool:
    return bool(port.call("project_decoded_batch",rows,"Mail",key))
func _s() -> Dictionary:
    return port.call("asset_snapshot")
func _stage() -> Dictionary:
    return port.get("_z_assets")
func _move() -> Dictionary:
    return port.call("handoff_pending_assets")
func _setup() -> bool:
    record=Record.new()
    owner=Owner.new()
    port=Port.new()
    if not owner.call("open_isolated",record): return false
    var cards: Array=[{"m_card_id":145101001,"m_card_inst_id":903,"m_level":1,"m_slots":[{"m_slot_idx":1,"m_fabao":{"m_fabao_id":221111001,"m_fabao_inst_id":703,"m_level":1,"m_enchant_level":0}}],"m_NowHp":400,"m_NowDamagedState":2}]
    var bag: Array=[{"m_fabao_id":221111001,"m_fabao_inst_id":702,"m_level":1}]
    if not (owner.call("stage_isolated_subset",cards,bag,[]) as Dictionary).get("ok",false): return false
    if not (owner.call("run_source_onloaded_subset") as Dictionary).get("ok",false): return false
    return bool(port.call("open_owner_handoff_fixture",record,owner,1000,20,{"consumed":7},30,{6071:1,7011:2},TYPES,90,10,1,1,true))
func _run() -> void:
    if not _ok(_setup(),"OPEN_EXACT_A9N_OWNER"): return
    var old_card: Dictionary=owner.call("card_alias",903)
    var old_bag: Dictionary=owner.call("bag_alias",702)
    var old_card_before: Dictionary=old_card.duplicate(true)
    var old_bag_before: Dictionary=old_bag.duplicate(true)
    var forms_before: Dictionary=(owner.get("_forms") as Dictionary).duplicate(true)
    var rows: Array=[_gain(1,221111001,2001,2),_gain(0,145101001,1001),_gain(1,257100601,2002),_gain(0,151102002,1002),_gain(2,7011,3)]
    if not _ok(_batch(rows,"first") and _stage()["cards"].size()==2 and _stage()["fabaos"].size()==2,"STAGE_MIXED_BATCH"): return
    var frozen: Dictionary=_s()
    if not _ok(not _move().get("ok",false) and _s()==frozen,"UNKNOWN_EXPEDITION_SNAPSHOT_BLOCKS_HANDOFF"): return
    if not _ok(port.call("apply_decoded_expedition",9002001,{"m_info":[]}),"AUTHORITATIVE_EMPTY_EXPEDITION"): return
    if not _ok(port.call("draft_open",0,[903]) and not _move().get("ok",false) and _s()["assets"]==frozen["assets"],"OPEN_DRAFT_BLOCKS_HANDOFF"): return
    port.call("draft_close")
    var card1: Dictionary=_stage()["cards"][1001]
    var card2: Dictionary=_stage()["cards"][1002]
    var fb1: Dictionary=_stage()["fabaos"][2001]
    var fb2: Dictionary=_stage()["fabaos"][2002]
    if not _ok((owner.call("card_alias",1001) as Dictionary).is_empty() and (owner.call("bag_alias",2001) as Dictionary).is_empty(),"NOT_VISIBLE_BEFORE_HANDOFF"): return
    # Inject only a test-owned collision into the isolated owner; remove after preflight.
    var bag: Array=owner.get("_bag")
    bag.append(fb2.duplicate(true))
    frozen=_s()
    if not _ok(_move().get("reason")=="STAGED_FABAO_COLLISION" and _s()==frozen and owner.call("status")["cards"]==1 and bag.size()==2,"LATE_COLLISION_NO_PARTIAL_APPEND"): return
    bag.pop_back()
    var existing_gear: Dictionary=old_card["m_slots"][0]["m_fabao"]
    var prior_id: int=existing_gear["m_fabao_inst_id"]
    existing_gear["m_fabao_inst_id"]=2001
    if not _ok(_move().get("reason")=="STAGED_FABAO_COLLISION" and _s()==frozen and bag.size()==1,"EQUIPPED_COLLISION_PREFLIGHT"): return
    existing_gear["m_fabao_inst_id"]=prior_id
    var result: Dictionary=_move()
    if not _ok(result.get("ok",false) and result["moved"]==[["fabaos",2001],["cards",1001],["fabaos",2002],["cards",1002]],"ORDERED_SINGLE_OWNER_HANDOFF"): return
    if not _ok(owner.call("status")["cards"]==3 and owner.call("status")["bag"]==3 and _stage()["cards"].is_empty() and _stage()["fabaos"].is_empty(),"STAGING_DRAINED_OWNER_COUNTS"): return
    if not _ok(is_same(card1,owner.call("card_alias",1001)) and is_same(card2,owner.call("card_alias",1002)),"CARD_DICTIONARY_IDENTITY"): return
    if not _ok(is_same(fb1,owner.call("bag_alias",2001)) and is_same(fb2,owner.call("lookup_fabao",2002)) and fb1["m_host"]==-1 and fb2["m_enchant_level"]==1,"FABAO_DICTIONARY_IDENTITY"): return
    if not _ok(is_same(old_card,owner.call("card_alias",903)) and old_card==old_card_before and is_same(old_bag,owner.call("bag_alias",702)) and old_bag==old_bag_before and owner.get("_forms")==forms_before,"OLD_OWNER_ROWS_FORMS_UNCHANGED"): return
    if not _ok(card1["m_NowHp"]==642 and card2["m_NowHp"]==4289 and not card1.has("mp_original") and fb1["power"]==88,"FINALIZED_SOURCE_FIELDS_PRESERVED"): return
    var hp1: Dictionary=port.call("repair_max_hp",1001)
    var hp2: Dictionary=port.call("repair_max_hp",1002)
    print("A10A_ATTR_FORENSICS "+JSON.stringify({"card1":hp1,"card2":hp2}))
    if not _ok(hp1.get("ok",false) and hp1.get("hp")==642 and hp2.get("ok",false) and hp2.get("hp")==4289,"A9R_A9V_HP_QUERY_NEW_OWNER_ROWS"): return
    if not _ok(port.call("source_membership",1001).get("using")==false and port.call("source_membership",1002).get("using")==false and owner.get("_forms")==forms_before,"NO_IMPLICIT_FORM_ASSIGNMENT"): return
    if not _ok(_s()["reward"]["items"][7011]==5 and _s()["reward"]["ledger"]=={"money":1000,"gold":20,"activity":{"consumed":7}} and _s()["assets"]["energy"]==90,"LEDGER_AND_ITEMS_NOT_REGRANTED"): return
    frozen=_s()
    if not _ok(_move().get("reason")=="NOTHING_TO_HANDOFF" and not _batch(rows,"first") and not _batch([_gain(0,145101001,1001)],"duplicate_card") and not _batch([_gain(1,221111001,2002)],"duplicate_fabao") and _s()==frozen,"REPLAY_AND_OWNER_DUPLICATE_BLOCKED"): return
    if not _ok(_batch([_gain(0,145101001,1003),_gain(1,221111001,2003)],"second") and is_same(card1,owner.call("card_alias",1001)) and is_same(fb1,owner.call("bag_alias",2001)),"LATER_STAGING_DOES_NOT_CLONE_OWNED_ROWS"): return
    if not _ok(_move().get("ok",false) and owner.call("status")["cards"]==4 and owner.call("status")["bag"]==4 and port.call("handoff_snapshot")["receipts"].size()==2,"SECOND_HANDOFF_NEW_IDS"): return
    if not _ok(Gate.new().call("audit_handoff",record,owner,port) and not port.call("can_release_master"),"MASTER_AND_INDEX_BOUNDARY"): return
    port.call("close_fixture")
    if not _ok(is_same(card1,owner.call("card_alias",1001)) and is_same(fb1,owner.call("bag_alias",2001)) and not _move().get("ok",false),"PORT_CLOSE_DOES_NOT_DELETE_OWNER_ASSETS"): return
    owner.call("close_isolated")
    if not _ok(owner.call("status")["cards"]==0 and owner.call("status")["bag"]==0,"OWNER_CLOSE_RELEASES_FIXTURE"): return
    print("A10A_REWARD_OWNER_HANDOFF_SMOKE_PASS checks=%d master_blocked=14"%passed)
    quit(0)
