extends SceneTree
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner = preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Port = preload("res://scripts/original_brain/original_expedition_draft_stage37.gd")
const Gate = preload("res://scripts/original_brain/original_expedition_draft_gate_stage37.gd")
const LOGIN = 9002001
const SYNC = 9003085
var port: RefCounted = Port.new()
var passed: int = 0
func _ok(value: bool,label: String) -> bool:
    if value:
        passed+=1
        print("A9W_CHECK_PASS "+label)
        return true
    push_error("A9W_EXPEDITION_DRAFT_SMOKE_FAILED "+label)
    print(JSON.stringify(port.call("draft_snapshot")))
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
    return port.call("draft_snapshot")
func _attrs(inst: int,skip: bool=false) -> Dictionary:
    return port.call("source_attributes",inst,skip)
func _member(inst: int) -> Dictionary:
    return port.call("source_membership",inst)
func _apply(code: int,rows: Array,open_sea: Variant=null) -> bool:
    return bool(port.call("apply_decoded_expedition",code,{"m_info":rows},open_sea))
func _open(sea: int) -> bool:
    return bool(port.call("draft_open",sea,[901,902,903,904,905,906,907]))
func _toggle(inst: int) -> String:
    return str(port.call("draft_toggle",inst))
func _add(ok: bool) -> bool:
    return bool(port.call("draft_add_projection",ok))
func _clear() -> bool:
    return bool(port.call("draft_clear_projection"))
# Snapshot the actual owner objects, not the page's detached clones.
func _owner_cards(owner: RefCounted) -> Dictionary:
    var result: Dictionary = {}
    for inst in [901,902,903,904,905,906,907]:
        var card: Dictionary = owner.call("card_alias",inst)
        result[inst] = card.duplicate(true)
    return result

func _owner_forms(owner: RefCounted) -> Dictionary:
    var result: Dictionary = {}
    for idx in range(1,17):
        var form: Dictionary=owner.call("runtime_form",idx)
        result[idx]=form.duplicate(true)
    return result

func _run() -> void:
    var record: RefCounted=Record.new()
    var owner: RefCounted=Owner.new()
    var gate: RefCounted=Gate.new()
    if not _ok(bool(owner.call("open_isolated",record)),"OWNER_OPEN"): return
    var cards: Array=[_card(145101001,901,400,701),_card(151102002,902,3000),_card(145101001,903,400,702),_card(151102013,904,2000),_card(151102002,905,3000),_card(151102003,906,2000),_card(151102005,907,2000)]
    var forms: Array=[{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":901}]},{"m_form_idx":8,"m_slots":[{"m_pos":0,"m_card_inst_id":902}]}]
    if not _ok(bool((owner.call("stage_isolated_subset",cards,[],forms) as Dictionary).get("ok",false)) and bool((owner.call("run_source_onloaded_subset") as Dictionary).get("ok",false)),"OWNER_SUBSET"): return
    if not _ok(not _open(0) and not _apply(LOGIN,[]) and not _add(true),"CLOSED_BLOCKED"): return
    if not _ok(bool(port.call("open_draft_fixture",record,owner,150000,1500,{"consumed":7})) and not _open(0),"UNKNOWN_NOT_EMPTY"): return
    if not _ok(not bool(port.call("open_expedition_fixture",record,owner,0,0,{})),"PARENT_ENTRY_BLOCKED"): return
    if not _ok(_apply(LOGIN,[]) and not _open(4) and _open(0),"LOCAL_EMPTY_SEA_OPEN"): return
    if not _ok(_snap()["shared"]["info"]=={"m_info":[{"m_sea_id":0,"m_target_cards":[]}]} and _snap()["origins"][0]=="LOCAL_EMPTY_ROW","EMPTY_ROW_SOURCE_SHAPE"): return
    if not _ok(not _open(0) and _snap()["ids"].is_empty(),"REPEATED_OPEN_FENCE"): return
    var owner_before: Dictionary=_owner_cards(owner)
    var form_before: Dictionary=_owner_forms(owner)
    var ledger_before: Dictionary=(port.call("guild_transaction_snapshot") as Dictionary)["ledger"]
    if not _ok(_toggle(901)=="RECALL_CONFIRM_INTENT" and _snap()["ids"].is_empty() and _owner_forms(owner)==form_before,"FORM_ZERO_RECALL_INTENT_ONLY"): return
    if not _ok(_toggle(903)=="SELECTED" and _snap()["ids"]==[903] and _snap()["selected"].size()==1 and _member(903)["using"]==false,"SELECTION_LOCAL_NOT_OCCUPIED"): return
    if not _ok(_snap()["cards"][903]["m_expedition_sel"] and not _snap()["cards"][903]["m_enabled"] and _snap()["cards"][903]["m_ecpedition_state"]==100,"SELECTED_CLONE_FLAGS"): return
    if not _ok(_toggle(904)=="SELECTED" and _toggle(906)=="DISABLED" and _snap()["cards"][906]["m_ecpedition_state"]==100 and not _snap()["cards"][906]["m_expedition_sel"],"SAME_NAME_VARIANT_DISABLED"): return
    if not _ok(_toggle(904)=="REMOVED" and _snap()["cards"][906]["m_enabled"] and _toggle(906)=="SELECTED","DESELECT_REENABLE_VARIANT"): return
    if not _ok(_toggle(905)=="SELECTED" and _toggle(907)=="SELECTED" and _snap()["ids"]==[903,906,905,907] and _snap()["aligned"],"ORDERED_DISTINCT_SELECTION"): return
    if not _ok(not _add(false) and _member(903)["using"]==false,"FAILED_FIXTURE_NO_ADD"): return
    if not _ok(_add(true) and _snap()["shared"]["info"]["m_info"][0]["m_target_cards"]==[{"m_inst_id":903},{"m_inst_id":906},{"m_inst_id":905},{"m_inst_id":907}],"ADD_ID_ONLY_ORDER"): return
    if not _ok(_member(903)["using"]==100 and _member(903)["form_selection_blocked"] and not _snap()["real_departure"] and _snap()["origins"][0]=="LOCAL_ID_ONLY_SUCCESS_PROJECTION","SHARED_OCCUPANCY_NOT_SERVER_CONFIRMATION"): return
    # A9N lookup is intentionally a shared-object lookup. Source SCCard
    # GetFabaoListFromCards writes m_host/m_slot on the original gear.
    # Prove the local draft did not mutate ANY owner before the lookup.
    if not _ok(_owner_cards(owner)==owner_before,"DRAFT_OWNER_UNCHANGED_BEFORE_ATTR"): return
    var before_draft: Dictionary=_snap()
    var expected_owner: Dictionary=owner_before.duplicate(true)
    var card_901: Dictionary=owner.call("card_alias",901)
    var card_903: Dictionary=owner.call("card_alias",903)
    var gear_901: Dictionary=card_901["m_slots"][0]["m_fabao"]
    var gear_903: Dictionary=card_903["m_slots"][0]["m_fabao"]
    # Fixture order 901 -> 903, both are visited by A9N.equipped_alias(702).
    # Only those two known slots may gain the exact source-derived metadata.
    for inst in [901,903]:
        expected_owner[inst]["m_slots"][0]["m_fabao"]["m_host"]=inst
        expected_owner[inst]["m_slots"][0]["m_fabao"]["m_slot"]=1
    var attrs: Dictionary=_attrs(903)
    var after_owner: Dictionary=_owner_cards(owner)
    print("A9W1_ATTR_FORENSICS "+JSON.stringify({"attrs":attrs,"before_901":owner_before[901],"before_903":owner_before[903],"after_901":after_owner[901],"after_903":after_owner[903],"all_owner_expected":after_owner==expected_owner,"draft_unchanged":_snap()==before_draft}))
    if not _ok(bool(attrs.get("ok",false)) and attrs.get("hp")==829 and attrs.get("att")==336 and attrs.get("def")==143 and attrs.get("support")=={"hp":0.0,"att":0.0,"def":0.0},"ATTR_REUSE_NUMERIC_TRUTH"): return
    if not _ok(after_owner==expected_owner and is_same(card_901,owner.call("card_alias",901)) and is_same(card_903,owner.call("card_alias",903)) and is_same(gear_901,card_901["m_slots"][0]["m_fabao"]) and is_same(gear_903,card_903["m_slots"][0]["m_fabao"]),"SOURCE_EQUIPPED_ALIAS_METADATA_ONLY"): return
    if not _ok(after_owner[903]["m_NowHp"]==400 and after_owner[903]["m_NowDamagedState"]==2 and _snap()==before_draft and _owner_forms(owner)==form_before and (port.call("guild_transaction_snapshot") as Dictionary)["ledger"]==ledger_before,"ATTR_REUSE_NO_HP_WRITE"): return
    if not _ok(_attrs(903)==attrs and _owner_cards(owner)==expected_owner and _snap()==before_draft,"REPEATED_ATTR_LOOKUP_IDEMPOTENT"): return
    port.call("draft_close")
    if not _ok(_snap()["ids"].is_empty() and _member(903)["using"]==100,"CLOSE_LOCAL_ONLY"): return
    if not _ok(_open(0) and _snap()["ids"]==[903,906,905,907] and _snap()["selected"].is_empty() and not _snap()["aligned"],"REOPEN_RESTORES_IDS_ONLY"): return
    if not _ok(_toggle(903)=="BLOCKED" and not _add(true),"UNALIGNED_MUTATION_FENCE"): return
    if not _ok(_clear() and _snap()["ids"].is_empty() and _snap()["selected"].is_empty() and _member(903)["using"]==false and _snap()["shared"]["info"]["m_info"].size()==1,"CLEAR_RETAINS_SEA_ROW"): return
    if not _ok(_toggle(903)=="SELECTED" and _clear() and not _snap()["cards"][903]["m_expedition_sel"] and _snap()["cards"][903]["m_enabled"],"CLEAR_LIVE_CLONE_FLAGS"): return
    if not _ok(_toggle(903)=="SELECTED","BEFORE_SYNC_LOCAL_SELECTION"): return
    var server: Dictionary=_sea(1,12,9,[_wire_card(145101001,903,0,true)])
    if not _ok(_apply(SYNC,[server],1) and _snap()["stale"] and _snap()["ids"]==[903] and _snap()["shared"]["info"]["m_info"]==[server],"SYNC_REPLACES_SHARED_NOT_LOCAL"): return
    if not _ok(not _clear() and not _add(true) and _toggle(903)=="BLOCKED","STALE_MUTATION_FENCE"): return
    port.call("draft_close")
    if not _ok(_open(1) and _snap()["ids"]==[903] and _snap()["selected"].is_empty() and _snap()["origins"][1]=="SERVER_SNAPSHOT","REOPEN_SERVER_ROW"): return
    if not _ok(_clear() and _snap()["shared"]["info"]["m_info"][0]["m_explition_left_time"]==9 and _snap()["shared"]["info"]["m_info"][0]["m_target_cards"].is_empty(),"CLEAR_PRESERVES_OTHER_SERVER_FIELDS"): return
    if not _ok(_owner_cards(owner)==expected_owner and _owner_forms(owner)==form_before and (port.call("guild_transaction_snapshot") as Dictionary)["ledger"]==ledger_before,"NO_EXTRA_OWNER_FORM_CURRENCY_MUTATION"): return
    if not _ok(bool(gate.call("audit_draft",record,owner,port)),"MASTER_14_LOCK"): return
    port.call("close_fixture")
    if not _ok(not _snap()["ready"] and _snap()["ids"].is_empty() and not _apply(LOGIN,[]),"CLOSE_ALL"): return
    owner.call("close_isolated")
    if record.get("m_info")!=null or bool(record.call("is_packet_bound")) or bool(owner.call("can_bind_master")):
        push_error("A9W_EXPEDITION_DRAFT_SMOKE_FAILED RECORD_UNBOUND"); quit(1); return
    print("A9W_EXPEDITION_DRAFT_SMOKE_PASS checks=%d master_blocked=14"%passed)
    quit(0)
