extends SceneTree
const Reader=preload("res://scripts/original_brain/original_full_relation_readonly_stage93d6t5a.gd")
const Buff=preload("res://scripts/original_brain/original_card_form_buff_rehearsal_stage26.gd")
const Attr=preload("res://scripts/original_brain/original_full_catalog_attributes_stage57.gd")
const Record=preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner=preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Index=preload("res://scripts/original_brain/original_card_fabao_form_live_index_stage29.gd")
var reader: RefCounted=Reader.new()
var buff: RefCounted=Buff.new()
func _initialize() -> void:
    call_deferred("_run")
func fail(tag: String) -> void:
    push_error("93D6T5A_CHECK_FAIL "+tag);quit(2)
func same_eval(a: Dictionary,b: Dictionary) -> bool:
    if not a.has("groups") or a["groups"].size()!=b["groups"].size(): return false
    for key in b["groups"]:
        if not a["groups"].has(key): return false
        var x: Dictionary=a["groups"][key];var y: Dictionary=b["groups"][key]
        for k in ["name","kind","first","second"]:
            if x[k]!=y[k]: return false
        for k in ["enable","sort"]:
            if int(x[k])!=int(y[k]): return false
        if not is_equal_approx(float(x["val"]),float(y["val"])): return false
    for k in b["sums"]:
        if not is_equal_approx(float(a["sums"][k]),float(b["sums"][k])): return false
    return true
func one(cid: int,grouped: Dictionary,forms: Dictionary,expected: Dictionary) -> bool:
    var a: Dictionary=reader.call("evaluate",grouped,901,forms,0)
    if not same_eval(a,expected): return false
    var v: Dictionary=buff.call("preview_full_catalog_buff",cid,901,1,[],forms,0)
    if not v.get("ok",false):
        print("93D6T5A_BUFF_DENY "+str(cid)+" "+JSON.stringify(v));return false
    for k in ["hp_max","att","def"]:
        if not is_equal_approx(float(v["source_buff"][k+"_relation"]),float(expected["sums"][k+"+"])): return false
    return not v.get("model_written",true)
func attrs_case(partners: Array,expected: Dictionary) -> bool:
    var record: RefCounted=Record.new();var owner: RefCounted=Owner.new();var index: RefCounted=Index.new()
    var cards: Array=[{"m_card_inst_id":901,"m_card_id":156502004,"m_level":30,"m_slots":[]}]
    var forms: Array=[]
    for i in range(16): forms.append({"m_form_idx":i,"m_slots":[]})
    forms[0]["m_slots"].append({"m_pos":0,"m_card_inst_id":901})
    for p in partners:
        cards.append({"m_card_inst_id":int(p[0]),"m_card_id":int(p[1]),"m_level":30,"m_slots":[]})
        var f: int=int(p[2]);forms[f]["m_slots"].append({"m_pos":forms[f]["m_slots"].size(),"m_card_inst_id":int(p[0])})
    var ok: bool=owner.call("open_isolated",record) and owner.call("stage_full_catalog_subset",cards,[],forms).get("ok",false) and owner.call("run_source_onloaded_subset").get("ok",false) and index.call("attach_full_catalog_readonly",record,owner)
    if ok:
        var result: Dictionary=Attr.new().call("read_attributes",index,901,0,0.0,0.0)
        print("93D6T5A_ATTR "+JSON.stringify(result))
        ok=result.get("ok",false)
        if ok:
            for k in ["hp","att","def"]: ok=ok and int(result[k])==int(expected["attrs"][k])
            for k in expected["buff"]: ok=ok and is_equal_approx(float(result["buff"][k]),float(expected["buff"][k]))
    index.call("close_quarantine");owner.call("close_isolated")
    return ok and not record.call("is_packet_bound")
func _run() -> void:
    if OS.get_environment("JN_O13_STAGE93D6T5A_EXPLICIT_TEST")!="1": fail("SCOPE");return
    var oracle: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T5A_ORACLE")))
    var counts: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T5A_COUNTS")))
    var attrs: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T5A_ATTR")))
    if not oracle is Dictionary or oracle.size()!=2455 or not counts is Dictionary or not attrs is Dictionary: fail("ORACLE");return
    var cases: int=0;var cards: int=0;var raw_total: int=0;var equip_total: int=0;var group_total: int=0;var equip_groups: int=0
    var ids: Array=oracle.keys();ids.sort()
    for k in ids:
        var cid: int=int(k);var data: Dictionary=reader.call("raw",cid);var exp: Dictionary=oracle[k];var cnt: Dictionary=counts["cards"][k]
        if data.is_empty(): fail("RAW_"+k);return
        var grouped: Dictionary=reader.call("groups",data["relations"])
        var eg: Dictionary={}
        for e in data["equipment"]: eg[int(e["group"])]=true
        if data["relations"].size()!=int(cnt["raw"]) or data["equipment"].size()!=int(cnt["equip"]) or eg.size()!=int(cnt["equip_groups"]) or grouped.size()!=exp["tests"].size(): fail("COUNT_"+k);return
        raw_total+=data["relations"].size();equip_total+=data["equipment"].size();group_total+=grouped.size();equip_groups+=eg.size()
        var owner_row: Dictionary={"inst_id":901,"card_id":cid}
        if not one(cid,grouped,{"0":[],"8":[]},exp["off"]): fail("OFF_"+k);return
        if not one(cid,grouped,{"0":[owner_row],"8":[]},exp["base"]): fail("BASE_"+k);return
        cases+=2
        for g in exp["tests"]:
            var test: Dictionary=exp["tests"][g]
            if not one(cid,grouped,{"0":[owner_row],"8":[{"inst_id":902,"card_id":int(test["partner"])}]},test["result"]): fail("GROUP_"+k+"_"+g);return
            cases+=1
        cards+=1
        if cards%250==0: print("93D6T5A_PROGRESS cards="+str(cards)+" cases="+str(cases))
    if cards!=2455 or cases!=10579 or raw_total!=164999 or equip_total!=30660 or group_total!=5669 or equip_groups!=2190: fail("TOTALS");return
    print("93D6T5A_CATALOG_PASS cards=2455 cases=10579 raw=164999 groups=5669 equipment=30660 equipment_groups=2190")
    var ac: Dictionary={"OFF":[],"MAIN":[[902,156502005,0]],"SUPPORT":[[902,146502004,8]],"BOTH":[[902,156502005,0],[903,146502004,8]],"DEF":[[902,155101001,0]],"OTHER":[[902,156502005,1]]}
    for name_ in ["OFF","MAIN","SUPPORT","BOTH","DEF","OTHER"]:
        if not attrs_case(ac[name_],attrs[name_]): fail("ATTR_"+name_);return
        print("93D6T5A_CHECK_PASS ATTR_"+name_)
    print("93D6T5A_PASS cards=2455 matrix=10579 attr_cases=6");quit(0)
