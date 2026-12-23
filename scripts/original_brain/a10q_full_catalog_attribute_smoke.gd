extends SceneTree
const Buff=preload("res://scripts/original_brain/original_card_form_buff_rehearsal_stage26.gd")
const Catalog=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const Owner=preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Index=preload("res://scripts/original_brain/original_card_fabao_form_live_index_stage29.gd")
const Record=preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Attr=preload("res://scripts/original_brain/original_full_catalog_attributes_stage57.gd")
var checks: int=0
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A10Q_CHECK_FAIL "+label)
        quit(2)
        return false
    checks+=1
    print("A10Q_CHECK_PASS "+label)
    return true
func _initialize() -> void:
    call_deferred("_run")
func same_numbers(a: Dictionary,b: Dictionary) -> bool:
    for k in b:
        if not a.has(k) or absf(float(a[k])-float(b[k]))>0.000000001: return false
    return true
func wire(cid: int,iid: int,level: int) -> Dictionary:
    return {"m_card_id":cid,"m_card_inst_id":iid,"m_level":level,"m_NowHp":7,"m_slots":[]}
func gear(fid: int,iid: int,ench: int) -> Dictionary:
    return {"m_fabao_id":fid,"m_fabao_inst_id":iid,"m_level":3,"m_enchant_level":ench,"m_enchant_prop_id1":151,"m_enchant_prop_id2":200,"m_enchant_prop_id3":0}
func _run() -> void:
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A10Q_ATTRIBUTE_ORACLE.json"))
    if not check(raw is Dictionary and raw.get("rows",{}).size()==2455,"ORACLE_COUNT"): return
    var buff: RefCounted=Buff.new()
    var cat: RefCounted=Catalog.new()
    var bare_count: int=0
    var matched_count: int=0
    var final_count: int=0
    var zero_count: int=0
    for key in raw["rows"]:
        var id: int=int(str(key).trim_prefix("$n:"))
        var row: Dictionary=raw["rows"][key]
        var bare: Dictionary=buff.call("preview_full_catalog_buff",id,id,1,[],{},null)
        if not bare.get("ok",false) or not same_numbers(bare["source_buff"],row["bare"]):
            print("A10Q_BARE_MISMATCH ",id," ",bare)
            check(false,"BARE_ORACLE_ROW")
            return
        bare_count+=1
        var cfg: Dictionary=cat.call("config","CardDesc",id)
        var slots: Array=[]
        for n in range(1,int(row["slots"])+1):
            slots.append({"m_slot_idx":n-1,"m_fabao":{"element_type":cfg["slotList"]["$n:"+str(n)]["type"]}})
        var match_row: Dictionary=buff.call("preview_full_catalog_buff",id,id,1,slots,{},null)
        if not match_row.get("ok",false) or not same_numbers(match_row["source_buff"],row["matched"]):
            print("A10Q_MATCH_MISMATCH ",id," ",match_row)
            check(false,"MATCH_ORACLE_ROW")
            return
        matched_count+=1
        if slots.is_empty(): zero_count+=1
        var base: Dictionary=cat.call("base_card",id,1)
        if not base.get("ok",false):
            check(false,"BASE_CONFIG_INVALID")
            return
        var result: Dictionary={}
        for k in ["hp","att","def"]:
            var bk: String="hp_max" if k=="hp" else k
            result[k]=int(floor(float(base[k])*(1.0+float(bare["source_buff"][bk]))*(1.0+float(bare["source_buff"][bk+"_relation"]))))
        if not same_numbers(result,row["final"]):
            print("A10Q_FINAL_MISMATCH ",id," ",result," ",row["final"])
            check(false,"FINAL_ORACLE_ROW")
            return
        final_count+=1
    if not check(bare_count==2455,"ALL_BARE_BUFFS"): return
    if not check(matched_count==2455,"ALL_MATCHED_COMPOSE_BUFFS"): return
    if not check(final_count==2455,"ALL_BARE_FINAL_STATS"): return
    if not check(zero_count==70,"ZERO_SLOT_NONSTAT_BRANCH"): return
    for id in [136501605,136501606,141102324,141102325,141102326,146501028]:
        if buff.call("preview_full_catalog_buff",id,id,1,[],{},null).get("ok",true):
            check(false,"MISSING_DESC_NOT_BLOCKED")
            return
    if not check(true,"SIX_MISSING_DESC_BLOCKED"): return
    var rec: RefCounted=Record.new()
    var owner: RefCounted=Owner.new()
    var index: RefCounted=Index.new()
    var attr: RefCounted=Attr.new()
    var a: Dictionary=wire(156502004,1,15)
    var b: Dictionary=wire(156502005,2,12)
    a["m_slots"]=[{"m_slot_idx":0,"m_fabao":gear(221111001,101,1)},{"m_slot_idx":3,"m_fabao":gear(257100601,102,2)}]
    var forms: Array=[{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":1}]},{"m_form_idx":8,"m_slots":[{"m_pos":0,"m_card_inst_id":2}]}]
    if not check(owner.call("open_isolated",rec) and owner.call("stage_full_catalog_subset",[a,b],[],forms).get("ok",false) and owner.call("run_source_onloaded_subset").get("ok",false) and index.call("attach_full_catalog_readonly",rec,owner),"FULL_OWNER_INDEX_ACTUAL"): return
    var ca: Dictionary=index.call("card_by_inst_id",1)
    var before: Dictionary=ca.duplicate(true)
    var first_gear: Dictionary=ca["m_slots"][0]["m_fabao"]
    var second_gear: Dictionary=ca["m_slots"][1]["m_fabao"]
    print("A10Q1_DEFAULT_PROPS ",JSON.stringify({"first":first_gear.get("m_enchant_prop_id3"),"first_type":typeof(first_gear.get("m_enchant_prop_id3")),"second":second_gear.get("m_enchant_prop_id3"),"second_type":typeof(second_gear.get("m_enchant_prop_id3"))}))
    if not check(first_gear.get("m_enchant_prop_id3")==51 and second_gear.get("m_enchant_prop_id3")==0 and typeof(first_gear.get("m_enchant_prop_id3"))==TYPE_FLOAT and typeof(second_gear.get("m_enchant_prop_id3"))==TYPE_FLOAT,"JSON_DEFAULT_PROP_TYPES"): return
    var main: Dictionary=attr.call("read_attributes",index,1,0,11.0,17.0)
    var support: Dictionary=attr.call("read_attributes",index,2,8,11.0,17.0)
    var nil_form: Dictionary=attr.call("read_attributes",index,1,null,11.0,17.0)
    print("A10Q_TARGET ",JSON.stringify({"main":main,"support":support,"nil_form":nil_form}))
    if not check(main.get("ok",false) and same_numbers(main,raw["target"]["main"]) and same_numbers(main["buff"],raw["target"]["buff"]),"EQUIPPED_MAIN_SOURCE_ORACLE"): return
    if not check(support.get("ok",false) and same_numbers(support,raw["target"]["support"]),"SUPPORT_SOURCE_ORACLE"): return
    if not check(nil_form.get("ok",false) and same_numbers(nil_form,raw["target"]["nil_form"]),"NIL_FORM_SOURCE_ORACLE"): return
    if not check(ca==before and is_same(ca,owner.call("card_alias",1)) and ca["m_NowHp"]==7 and index.call("revision")==1,"NO_ATTRIBUTE_WRITE_OR_TOPOLOGY_CHANGE"): return
    if not check(not attr.call("read_attributes",index,1,16,0.0,0.0).get("ok",true) and not attr.call("read_attributes",index,1,0,-1.0,0.0).get("ok",true),"FORM_AND_GUILD_INPUT_FENCE"): return
    if not check(not index.call("change_fabao_level",101,4).get("ok",true),"FULL_TRANSACTION_STILL_BLOCKED"): return
    var fb: Dictionary=ca["m_slots"][0]["m_fabao"]
    var old_prop: Variant=fb["m_enchant_prop_id3"]
    fb["m_enchant_prop_id3"]=int(old_prop)
    var int_result: Dictionary=attr.call("read_attributes",index,1,0,11.0,17.0)
    fb["m_enchant_prop_id3"]=old_prop
    if not check(int_result.get("ok",false) and int_result==main,"EXACT_INT_FLOAT_EQUIVALENT"): return
    var denied: bool=true
    for invalid in [51.25,-1.0,4294967296.0,"51",true,INF,NAN]:
        fb["m_enchant_prop_id3"]=invalid
        var bad_result: Dictionary=attr.call("read_attributes",index,1,0,11.0,17.0)
        denied=denied and not bad_result.get("ok",true) and bad_result.get("reason")=="ENCHANT_PROP_INVALID"
    fb.erase("m_enchant_prop_id3")
    var missing_result: Dictionary=attr.call("read_attributes",index,1,0,11.0,17.0)
    denied=denied and not missing_result.get("ok",true) and missing_result.get("reason")=="ENCHANT_PROP_MISSING"
    fb["m_enchant_prop_id3"]=4294967295.0
    var unknown_result: Dictionary=attr.call("read_attributes",index,1,0,11.0,17.0)
    denied=denied and not unknown_result.get("ok",true) and unknown_result.get("reason")=="ENCHANT_PROP_UNKNOWN"
    fb["m_enchant_prop_id3"]=old_prop
    if not check(denied and ca==before and attr.call("read_attributes",index,1,0,11.0,17.0)==main,"INVALID_MISSING_UNKNOWN_PROP_FENCES"): return
    var old_level: Variant=fb["m_enchant_level"]
    fb.erase("m_enchant_level")
    if not check(not attr.call("read_attributes",index,1,0,11.0,17.0).get("ok",true),"UNKNOWN_ENCHANT_BLOCKED"): return
    fb["m_enchant_level"]=old_level
    var cards: Array=owner.get("_cards")
    cards.append(wire(156502004,99,1))
    if not check(not attr.call("read_attributes",index,1,0,11.0,17.0).get("ok",true),"STALE_INDEX_BLOCKED"): return
    cards.pop_back()
    if not check(index.call("rebuild_after_external_change").get("ok",false) and attr.call("read_attributes",index,1,0,11.0,17.0).get("ok",false),"REBUILD_RESTORES_QUERY"): return
    index.call("close_quarantine")
    owner.call("close_isolated")
    if not check(not attr.call("read_attributes",index,1,0,11.0,17.0).get("ok",true) and not owner.call("can_bind_master") and rec.get("m_info")==null,"CLOSED_AND_MASTER_FENCE"): return
    print("A10Q_GM_QUALIFICATION "+JSON.stringify(cat.call("gm_qualification")))
    print("A10Q_FULL_CATALOG_ATTRIBUTE_SMOKE_PASS checks=%d desc=2455 master_blocked=14" % checks)
    quit(0)
