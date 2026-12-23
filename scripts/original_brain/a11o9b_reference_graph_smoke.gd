extends SceneTree
const Graph = preload("res://scripts/original_brain/original_canonical_reference_graph_stage89b.gd")
const Receipt = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Debit = preload("res://scripts/original_brain/original_formal_asset_debit_journal_stage61.gd")
const CardState = preload("res://scripts/original_brain/original_formal_card_state_journal_stage62.gd")
const Equipment = preload("res://scripts/original_brain/original_formal_equipment_response_journal_stage63.gd")
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
var count: int=0
var finished: bool=false
var step: String="INIT"
func check(ok: bool, tag: String) -> bool:
    step=tag
    if not ok:
        finished=true
        push_error("A11O9B_CHECK_FAIL "+tag)
        quit(2)
        return false
    count+=1
    print("A11O9B_CHECK_PASS "+tag)
    return true
func watchdog() -> void:
    if not finished:
        push_error("A11O9B_CHECK_FAIL WATCHDOG "+step)
        quit(3)
func _initialize() -> void:
    create_timer(90.0,true,false,true).timeout.connect(watchdog)
    call_deferred("_run")
func blank(month: int) -> Dictionary:
    return {"schema":1,"year":2026,"month":month,"step":0,"last_claim_day":0,"signed_in":false,"money":0,"gold":0,"items":{}}
func snap(s: Dictionary) -> Dictionary:
    return {"ok":true,"exists":true,"state":s}
func claim_five(receipt: RefCounted,s: Dictionary) -> Dictionary:
    var state: Dictionary=s.duplicate(true)
    for day in range(1,6):
        state["signed_in"]=false
        var source: Dictionary=receipt.call("_source_row",int(state["month"]),day)
        if source.is_empty(): return {}
        var proposed: Dictionary=state.duplicate(true)
        proposed["step"]=day
        proposed["signed_in"]=true
        proposed["last_claim_day"]=day
        var typ: int=int(source["runtime_type"])
        var qty: int=int(source["local_quantity"])
        var cid: int=int(source["item_id"])
        if typ==3: proposed["money"]+=qty
        elif typ==4: proposed["gold"]+=qty
        else: proposed["items"][str(cid)]=int(proposed["items"].get(str(cid),0))+qty
        var prepared: Dictionary=receipt.call("prepare",state,proposed,cid,typ,qty,day)
        if not prepared.get("ok",false): return {}
        state=prepared["state"]
    return state
func fingerprint(path: String) -> String:
    return FileAccess.get_sha256(path) if FileAccess.file_exists(path) else "ABSENT"
func gear(iid: int) -> Dictionary:
    return {"m_fabao_inst_id":iid,"m_fabao_id":221111001,"m_level":1,"m_host":-1}
func card(iid: int, slots: Variant) -> Dictionary:
    return {"m_card_inst_id":iid,"m_card_id":151101005,"m_level":1,"m_slots":slots}
func slot(idx: int, g: Dictionary) -> Dictionary:
    return {"m_slot_idx":idx,"m_fabao":g}
func form(idx: int, positions: Array) -> Dictionary:
    return {"m_form_idx":idx,"m_slots":positions}
func member(pos: int,iid: int) -> Dictionary:
    return {"m_pos":pos,"m_card_inst_id":iid}
func rejects(result: Dictionary, reason: String) -> bool:
    return not result.get("ok",false) and result.get("reason")==reason and result.get("migration_authorized")==false
func _run() -> void:
    var graph: RefCounted=Graph.new()
    var receipt: RefCounted=Receipt.new()
    var record: RefCounted=Record.new()
    if not check(not graph.call("build",{"ok":true,"exists":false,"state":{}}).get("ok",false),"MISSING_SNAPSHOT_BLOCKED"): return
    var empty: Dictionary=graph.call("build",snap(blank(1)))
    if not check(empty.get("ok",false) and empty["graph"]["cards"].is_empty() and empty["graph"]["bag"]==null and empty["graph"]["forms"]==null and empty["guide_quarantine"]==null,"EMPTY_CANDIDATE_NOT_FULL_GRAPH"): return
    var jan: Dictionary=claim_five(receipt,blank(1))
    var feb: Dictionary=claim_five(receipt,receipt.call("preserve_on_rollover",blank(2),jan))
    if not check(not jan.is_empty() and not feb.is_empty() and receipt.call("_journal",feb)["claims"].size()==10,"SOURCE_RECEIPTS"): return
    var cs: Dictionary=receipt.call("card_state_projection",feb)
    var prep: Dictionary=Equipment.new().call("prepare",feb,cs,"O9B_GUIDE","GUIDE_GAIN",{"guide_id":0,"code":9002013,"m_type":1,"m_item_id":221111001,"m_item_inst_id":9901,"m_level":1})
    if not check(prep.get("ok",false),"SOURCE_GUIDE_REPLAY"): return
    feb=prep["state"]
    var pristine: Dictionary=feb.duplicate(true)
    var actual: Dictionary=graph.call("build",snap(feb))
    if not check(actual.get("ok",false) and actual["graph"]["cards"].size()==2 and actual["guide_quarantine"]["gear"]["9901"]["location"]=={"where":"BAG"},"GUIDE_GRAPH_QUARANTINED"): return
    if not check(actual["guide_admitted"]==false and actual["graph"]["gear"].is_empty() and actual["graph"]["bag"]==null and actual["graph"]["unknown_slots"]==2,"GUIDE_NOT_ADMITTED"): return
    actual["guide_quarantine"]["gear"]["9901"]["observed_row"]["m_level"]=99
    if not check(feb==pristine and graph.call("build",snap(feb))["guide_quarantine"]["gear"]["9901"]["level"]==1,"PARTIAL_CANDIDATE_IMMUTABLE"): return
    # November Ninghai receipt is the A10W-certified regular slot-0 fixture.
    var nov: Dictionary=claim_five(receipt,blank(11))
    var nov_cs: Dictionary=receipt.call("card_state_projection",nov)
    var nov_ids: Array=nov_cs.get("cards",{}).keys()
    if not check(not nov.is_empty() and nov_cs.get("ok",false) and nov_ids.size()==1,"SOURCE_NINGHAI_RECEIPT"): return
    var ni: int=int(nov_ids[0])
    prep=Equipment.new().call("prepare",nov,nov_cs,"O9B_NOV_GAIN","GUIDE_GAIN",{"guide_id":0,"code":9002013,"m_type":1,"m_item_id":221111001,"m_item_inst_id":101,"m_level":1})
    if not check(prep.get("ok",false),"SOURCE_NINGHAI_GUIDE_GAIN"): return
    nov=prep["state"]
    prep=Equipment.new().call("prepare",nov,nov_cs,"O9B_NOV_EQUIP","EQUIP",{"card":ni,"slot":0,"fabao":101,"from_card":false,"from_id":0})
    if not check(prep.get("ok",false),"GUIDE_EQUIP_PREPARED"): return
    nov=prep["state"]
    var equipped: Dictionary=graph.call("build",snap(nov))
    if not check(equipped.get("ok",false) and equipped["guide_quarantine"]["bag"].is_empty() and equipped["guide_quarantine"]["cards"][str(ni)]["slots"]=={"0":101} and equipped["guide_quarantine"]["gear"]["101"]["location"]=={"where":"EQUIPPED","card":ni,"slot":0} and equipped["graph"]["cards"][str(ni)]["slots"]==null,"GUIDE_EQUIPPED_REFERENCE_NOT_ADMITTED"): return
    prep=Equipment.new().call("prepare",nov,nov_cs,"O9B_NOV_LEVEL","LEVEL",{"fabao":101,"level":4})
    if not check(prep.get("ok",false),"GUIDE_LEVEL_PREPARED"): return
    nov=prep["state"]
    equipped=graph.call("build",snap(nov))
    if not check(equipped.get("ok",false) and equipped["guide_quarantine"]["gear"]["101"]["level"]==4 and equipped["guide_quarantine"]["cards"][str(ni)]["slots"]=={"0":101},"GUIDE_LEVEL_PRESERVES_IDENTITY"): return
    prep=Equipment.new().call("prepare",nov,nov_cs,"O9B_NOV_UNEQUIP","UNEQUIP",{"card":ni,"slot":0,"all":false})
    if not check(prep.get("ok",false),"GUIDE_UNEQUIP_PREPARED"): return
    nov=prep["state"]
    var returned: Dictionary=graph.call("build",snap(nov))
    if not check(returned.get("ok",false) and returned["guide_quarantine"]["bag"]==[101] and returned["guide_quarantine"]["gear"].size()==1 and returned["guide_quarantine"]["gear"]["101"]["level"]==4 and returned["guide_quarantine"]["cards"][str(ni)]["slots"].is_empty() and returned["guide_admitted"]==false,"GUIDE_UNEQUIP_CONSERVES_IDENTITY"): return
    var cards: Array=[card(1,[slot(0,gear(101)),slot(5,gear(102))]),card(2,[])]
    var bag: Array=[gear(103)]
    var forms: Array=[form(0,[member(0,1),member(5,2)]),form(1,[member(2,1)])]
    var snapshot: Array=[cards.duplicate(true),bag.duplicate(true),forms.duplicate(true)]
    var good: Dictionary=graph.call("build_subset",cards,bag,forms)
    if not check(good.get("ok",false) and good["cards"].size()==2 and good["gear"].size()==3 and good["forms"].size()==2,"FIXTURE_GRAPH"): return
    if not check(good["cards"]["1"]["config_id"]==good["cards"]["2"]["config_id"] and good["cards"]["1"]["instance_id"]!=good["cards"]["2"]["instance_id"],"SAME_CONFIG_DISTINCT_CARD_IDS"): return
    if not check(good["gear"]["101"]["config_id"]==good["gear"]["103"]["config_id"] and good["gear"]["101"]["instance_id"]!=good["gear"]["103"]["instance_id"],"SAME_CONFIG_DISTINCT_GEAR_IDS"): return
    if not check(good["bag"]==[103] and good["gear"]["103"]["location"]=={"where":"BAG"},"BAG_OWNER"): return
    if not check(good["cards"]["1"]["slots"]=={"0":101,"5":102} and good["gear"]["102"]["location"]=={"where":"EQUIPPED","card":1,"slot":5},"EQUIPPED_OWNER_FROM_CONTAINER"): return
    if not check(good["gear"]["102"]["cache_mismatch"] and good["gear"]["102"]["observed_row"]["m_host"]==-1 and not good["gear"]["103"]["cache_mismatch"],"STALE_HOST_CACHE_NOT_AUTHORITY"): return
    if not check(good["forms"]["0"]=={"0":1,"5":2},"FORM_ZERO_BASED_REFERENCE"): return
    if not check(good["forms"]["1"]=={"2":1},"SAME_CARD_DIFFERENT_FORMS"): return
    if not check(graph.call("build_subset",cards,bag,null)["forms"]==null and graph.call("build_subset",cards,bag,[])["forms"]=={},"UNKNOWN_FORM_NOT_EMPTY"): return
    if not check(graph.call("build_subset",cards,null,forms)["bag"]==null and graph.call("build_subset",cards,[],forms)["bag"]==[],"UNKNOWN_BAG_NOT_EMPTY"): return
    var unknown: Dictionary=graph.call("build_subset",[card(1,null),card(2,[])],null,null)
    if not check(unknown.get("ok",false) and unknown["cards"]["1"]["slots"]==null and unknown["cards"]["2"]["slots"]=={} and unknown["unknown_slots"]==1,"UNKNOWN_SLOT_NOT_EMPTY"): return
    good["gear"]["102"]["observed_row"]["m_level"]=99
    good["cards"]["1"]["slots"].clear()
    if not check([cards,bag,forms]==snapshot,"DETACHED_GRAPH"): return
    if not check(graph.call("build_subset",cards,bag,forms)==graph.call("build_subset",cards,bag,forms),"DETERMINISTIC_GRAPH"): return
    if not check(rejects(graph.call("build_subset",[cards[0],card(1,[])],bag,forms),"DUPLICATE_CARD_INSTANCE"),"DUPLICATE_CARD_BLOCKED"): return
    if not check(rejects(graph.call("build_subset",cards,[gear(103),gear(103)],forms),"DUPLICATE_GEAR_INSTANCE"),"DUPLICATE_GEAR_BAG_BLOCKED"): return
    if not check(rejects(graph.call("build_subset",cards,[gear(101)],forms),"DUPLICATE_GEAR_INSTANCE"),"BAG_EQUIPPED_DUPLICATE_BLOCKED"): return
    if not check(rejects(graph.call("build_subset",[cards[0],card(2,[slot(1,gear(102))])],bag,forms),"DUPLICATE_GEAR_INSTANCE"),"CROSS_CARD_GEAR_DUPLICATE_BLOCKED"): return
    if not check(rejects(graph.call("build_subset",[card(1,[slot(0,gear(101)),slot(0,gear(102))]),cards[1]],bag,forms),"DUPLICATE_EQUIPMENT_SLOT"),"DUPLICATE_SLOT_BLOCKED"): return
    if not check(rejects(graph.call("build_subset",[card(1,[slot(6,gear(101))])],bag,null),"REGULAR_SLOT_OUT_OF_SCOPE"),"BAD_SLOT_BLOCKED"): return
    var bad_card: Dictionary=card(1,[])
    bad_card["m_card_id"]=4294967295
    var bad_gear: Dictionary=gear(103)
    bad_gear["m_fabao_id"]=4294967295
    if not check(rejects(graph.call("build_subset",[bad_card],bag,null),"CARD_ROW_OR_CONFIG_INVALID") and rejects(graph.call("build_subset",cards,[bad_gear],forms),"GEAR_ROW_OR_CONFIG_INVALID"),"UNKNOWN_CONFIG_BLOCKED"): return
    if not check(rejects(graph.call("build_subset",cards,bag,[form(0,[member(0,999)])]),"FORM_CARD_REFERENCE_MISSING"),"ORPHAN_FORM_CARD_BLOCKED"): return
    if not check(rejects(graph.call("build_subset",cards,bag,[form(0,[member(0,1),member(0,2)])]),"DUPLICATE_FORM_POSITION"),"DUPLICATE_FORM_POSITION_BLOCKED"): return
    if not check(rejects(graph.call("build_subset",cards,bag,[form(0,[member(0,1),member(1,1)])]),"DUPLICATE_CARD_IN_FORM"),"DUPLICATE_CARD_IN_FORM_BLOCKED"): return
    if not check(rejects(graph.call("build_subset",cards,bag,[form(0,[]),form(0,[])]),"DUPLICATE_FORM_INDEX"),"DUPLICATE_FORM_BLOCKED"): return
    bad_card=card(1,[])
    bad_card["m_card_inst_id"]=1.5
    if not check(rejects(graph.call("build_subset",[bad_card],bag,null),"CARD_ROW_OR_CONFIG_INVALID"),"FRACTIONAL_ID_BLOCKED"): return
    if not check(rejects(graph.call("build_subset",cards,[gear(1)],forms),"LOCAL_CROSS_DOMAIN_ID_COLLISION"),"CROSS_DOMAIN_LOCAL_COLLISION_BLOCKED"): return
    step="LIVE_READONLY"
    var project: String=ProjectSettings.globalize_path("res://").replace("\\","/").trim_suffix("/")
    var path: String=project.get_base_dir().path_join("_SAVE/signin_local_state.json")
    var paths: Array[String]=[path,project.get_base_dir().path_join("_SAVE/jn_gm_player_state_v1.json"),"user://save_v1.json"]
    var before: Array[String]=[]
    for p in paths: before.append(fingerprint(p))
    var live: Dictionary=receipt.call("snapshot",path)
    var result: Dictionary=graph.call("build",live)
    var public_report: Dictionary=graph.call("public_summary",result)
    var after: Array[String]=[]
    for p in paths: after.append(fingerprint(p))
    if not check(before==after and not before.has("") and (not live.get("ok",false) or receipt.call("_same_disk",path,live)) and public_report["migration_authorized"]==false and public_report["real_player_bound"]==false and record.get("m_info")==null and not record.call("is_packet_bound") and public_report["master_blocked"]==14,"LIVE_READONLY_AND_MASTER_FENCE"): return
    print("A11O9B_GRAPH_JSON "+JSON.stringify(public_report))
    finished=true
    print("A11O9B_REFERENCE_GRAPH_SMOKE_PASS checks=%d master_blocked=14" % count)
    quit(0)
