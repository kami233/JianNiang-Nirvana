extends SceneTree
const Record=preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner=preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Index=preload("res://scripts/original_brain/original_card_fabao_form_live_index_stage29.gd")
const OldMulti=preload("res://scripts/original_brain/original_multi_fabao_index_stage43.gd")
const Catalog=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
var checks: int=0
class Observer:
    extends RefCounted
    var owner: RefCounted
    var seen: Array=[]
    func card(_args: Variant) -> void:
        var c: Dictionary=owner.call("card_alias",156502004)
        var b: Dictionary=owner.call("bag_alias",257100601)
        seen.append(["CARD",c.get("hp"),c["m_slots"][0]["m_fabao"].get("power"),b.has("power"),owner.call("runtime_form",1).is_empty()])
    func fabao(_args: Variant) -> void:
        var b: Dictionary=owner.call("bag_alias",257100601)
        seen.append(["FABAO",b.get("power"),owner.call("runtime_form",1).is_empty()])
    func form(_args: Variant) -> void:
        seen.append(["FORM",owner.call("runtime_form",1).get(1)])
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A10P_CHECK_FAIL "+label)
        quit(2)
        return false
    checks+=1
    print("A10P_CHECK_PASS "+label)
    return true
func _initialize() -> void:
    call_deferred("_run")
func equal_fields(row: Dictionary, expected: Dictionary, skip: String="") -> bool:
    if row.size()-(1 if row.has(skip) else 0)!=expected.size(): return false
    for key in expected:
        if not row.has(key): return false
        var a: Variant=row[key]
        var b: Variant=expected[key]
        if typeof(b)==TYPE_FLOAT or typeof(b)==TYPE_INT:
            if not (typeof(a)==TYPE_FLOAT or typeof(a)==TYPE_INT): return false
            if floor(float(b))==float(b):
                if float(a)!=float(b): return false
            elif absf(float(a)-float(b))>0.000000001: return false
        elif a!=b: return false
    return true
func card_wire(cid: int, iid: int) -> Dictionary:
    return {"m_card_id":cid,"m_card_inst_id":iid,"m_level":1,"m_slots":[],"m_NowHp":7,"mp_original":-99,"c_desc":-99,"country_type":-99}
func gear_wire(fid: int, iid: int) -> Dictionary:
    return {"m_fabao_id":fid,"m_fabao_inst_id":iid,"m_level":1,"m_host":0,"m_enchant_prop_id1":0,"m_enchant_prop_id3":600,"c_special_cards":-99}
func _run() -> void:
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A10P_FULL_FILL_ORACLE.json"))
    if not check(raw is Dictionary and raw.get("cards",{}).size()==2461 and raw.get("fabaos",{}).size()==2106,"LUA_ORACLE_COUNTS"): return
    var cards: Array=[]
    var bag: Array=[]
    var forms: Array=[{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":156502004}]}]
    var embedded: Dictionary=gear_wire(221111001,221111001)
    for key in raw["cards"]:
        var id: int=int(str(key).trim_prefix("$n:"))
        var row: Dictionary=card_wire(id,id)
        if id==156502004: row["m_slots"].append({"m_slot_idx":0,"m_fabao":embedded})
        cards.append(row)
    for key in raw["fabaos"]:
        var id: int=int(str(key).trim_prefix("$n:"))
        if id!=221111001: bag.append(gear_wire(id,id))
    var record: RefCounted=Record.new()
    var owner: RefCounted=Owner.new()
    var index: RefCounted=Index.new()
    if not check(owner.call("open_isolated",record),"ORIGINAL_OWNER_OPEN"): return
    if not check(not owner.call("stage_full_catalog_subset",[card_wire(1,1)],[],[]).get("ok",true),"UNKNOWN_CONFIG_FENCE"): return
    if not check(not owner.call("stage_full_catalog_subset",[card_wire(156502004,1),card_wire(156502004,1)],[],[]).get("ok",true),"DUPLICATE_CARD_FENCE"): return
    var dup_card: Dictionary=card_wire(156502004,1)
    dup_card["m_slots"].append({"m_slot_idx":0,"m_fabao":gear_wire(221111001,1)})
    if not check(not owner.call("stage_full_catalog_subset",[dup_card],[gear_wire(257100601,1)],[]).get("ok",true),"DUPLICATE_EQUIP_BAG_FENCE"): return
    if not check(not owner.call("stage_full_catalog_subset",[dup_card],[],[{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":99}]}]).get("ok",true),"MISSING_FORM_CARD_FENCE"): return
    var ob: Observer=Observer.new()
    ob.owner=owner
    if not check(owner.call("add_listener","Event_CardList_Changed",Callable(ob,"card"))>0 and owner.call("add_listener","Event_FabaoList_Changed",Callable(ob,"fabao"))>0 and owner.call("add_listener","Event_Form_Changed",Callable(ob,"form"))>0,"EXISTING_BUS_LISTENERS"): return
    if not check(owner.call("stage_full_catalog_subset",cards,bag,forms).get("ok",false),"FULL_CATALOG_GRAPH_STAGED"): return
    if not check(owner.call("run_source_onloaded_subset").get("ok",false) and owner.call("status").get("phase")=="FULL_CATALOG_SUBSET_LOADED_READONLY","FULL_MODE_LOADED"): return
    if not check(ob.seen==[["CARD",597,84,false,true],["FABAO",0,true],["FORM",156502004]],"SOURCE_LOAD_EVENT_ORDER"): return
    var ca: Array=owner.get("_cards")
    var ba: Array=owner.get("_bag")
    var card_ok: int=0
    for row in ca:
        var key: String="$n:"+str(row["m_card_id"])
        if equal_fields(row,raw["cards"][key],"m_slots"): card_ok+=1
        else: print("A10P_CARD_ORACLE_MISMATCH ",key)
    if not check(card_ok==2461,"ALL_2461_CARD_FULL_FILL_FIELDS"): return
    var gear_ok: int=0
    for row in ba:
        var key: String="$n:"+str(row["m_fabao_id"])
        if equal_fields(row,raw["fabaos"][key]): gear_ok+=1
        else: print("A10P_FABAO_ORACLE_MISMATCH ",key)
    var card: Dictionary=owner.call("card_alias",156502004)
    var equip: Dictionary=card["m_slots"][0]["m_fabao"]
    if equal_fields(equip,raw["fabaos"]["$n:221111001"]): gear_ok+=1
    if not check(gear_ok==2106,"ALL_2106_FABAO_FULL_FILL_FIELDS"): return
    if not check(not embedded.has("power") and not cards[0].has("hp") and not bag[0].has("power") and not is_same(embedded,equip),"INPUT_COPY_AND_NO_EXTERNAL_MUTATION"): return
    if not check(card.get("m_NowHp")==7 and not card.has("mp_original") and equip.get("m_host")==0 and equip.get("m_enchant_prop_id3")==600,"SOURCE_NIL_CURRENT_HP_AND_DEFAULTS"): return
    if not check(not index.call("attach_quarantine",record,owner) and not OldMulti.new().call("attach_full_catalog_readonly",record,owner),"LEGACY_PORTS_BLOCKED"): return
    if not check(index.call("attach_full_catalog_readonly",record,owner) and index.call("revision")==1,"EXISTING_INDEX_FULL_ATTACH"): return
    if not check(is_same(index.call("card_by_inst_id",156502004),card) and is_same(index.call("fabao_by_inst_id",221111001),equip) and is_same(index.call("fabao_by_inst_id",257100601),owner.call("bag_alias",257100601)),"INDEX_SHARED_REFERENCES"): return
    if not check(equip.get("m_host")==156502004 and equip.get("m_slot")==0 and index.call("owner_of_fabao",221111001).get("where")=="EQUIPPED" and index.call("owner_of_fabao",257100601).get("where")=="BAG" and index.call("form_card_at",0,0)==156502004,"ORIGINAL_LOOKUP_AND_FORM"): return
    if not check(not index.call("equip_from_bag",156502004,1,257100601).get("ok",true) and not index.call("unequip_to_bag",156502004,0).get("ok",true) and not index.call("set_form_inst",0,1,156502004).get("ok",true) and not index.call("change_fabao_level",257100601,3).get("ok",true) and index.call("revision")==1,"MUTATION_PORTS_FENCED"): return
    # Explicit simulated external topology change, not a production grant.
    var extra: Dictionary=card_wire(156502004,99)
    ca.append(extra)
    if not check(index.call("card_by_inst_id",99).is_empty() and index.call("last_error")=="INDEX_STALE_REBUILD_REQUIRED","STALE_INDEX_FENCE"): return
    ca.pop_back()
    if not check(index.call("rebuild_after_external_change").get("ok",false) and index.call("revision")==2,"EXPLICIT_REBUILD"): return
    owner.call("close_isolated")
    if not check(index.call("card_by_inst_id",156502004).is_empty() and not index.call("rebuild_after_external_change").get("ok",true),"CLOSED_OWNER_FENCE"): return
    index.call("close_quarantine")
    ob.owner=null
    # A distinct pair of equal-config IDs must remain independent.
    var second_owner: RefCounted=Owner.new()
    var c1: Dictionary=card_wire(156502004,1)
    var c2: Dictionary=card_wire(156502004,2)
    c1["m_level"]=2
    c2["m_level"]=5
    if not check(second_owner.call("open_isolated",record) and second_owner.call("stage_full_catalog_subset",[c1,c2],[],[]).get("ok",false) and second_owner.call("run_source_onloaded_subset").get("ok",false) and index.call("attach_full_catalog_readonly",record,second_owner),"SAME_CONFIG_DISTINCT_INSTANCES_LOAD"): return
    var a: Dictionary=index.call("card_by_inst_id",1)
    var b: Dictionary=index.call("card_by_inst_id",2)
    if not check(not is_same(a,b) and a.get("m_card_inst_id")==1 and b.get("m_card_inst_id")==2 and a.get("hp")==624 and b.get("hp")==705,"INSTANCE_IDENTITY_NOT_CONFIG_ID"): return
    index.call("close_quarantine")
    second_owner.call("close_isolated")
    var cat: RefCounted=Catalog.new()
    print("A10P_GM_QUALIFICATION "+JSON.stringify(cat.call("gm_qualification")))
    if not check(not owner.call("can_bind_master") and not index.call("can_bind_real_player") and record.get("m_info")==null and not record.call("is_packet_bound"),"MASTER_LOCK_AND_RECORD_UNBOUND"): return
    print("A10P_FULL_CATALOG_OWNER_SMOKE_PASS checks=%d cards=%d fabaos=%d master_blocked=14" % [checks,card_ok,gear_ok])
    quit(0)
