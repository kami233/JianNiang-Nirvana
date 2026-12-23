extends RefCounted
# Full catalog instance attribute projection; only explicit guild additions, no live guild or repair.
const Buff = preload("res://scripts/original_brain/original_card_form_buff_rehearsal_stage26.gd")
const Enchant = preload("res://scripts/original_brain/original_fabao_enchant_attribute_stage32.gd")
const Index = preload("res://scripts/original_brain/original_card_fabao_form_live_index_stage29.gd")
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
var _buff: RefCounted=Buff.new()
var _catalog: RefCounted=Catalog.new()
var _enchant: Dictionary={}

func _deny(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"master_blocked":14}

func _uint(value: Variant, maximum: int=4294967295) -> bool:
    return typeof(value)==TYPE_INT and value>=0 and value<=maximum

# JSON.parse_string represents catalog numbers as floats. Only lossless unsigned
# integer IDs are accepted; nil, bool, string, fractions and nonfinite values
# are not silently converted to 0 or truncated. Wire level validation unchanged.
func _prop_id_valid(value: Variant) -> bool:
    if typeof(value)==TYPE_INT: return _uint(value)
    if typeof(value)!=TYPE_FLOAT: return false
    var n: float=float(value)
    return is_finite(n) and n>=0.0 and n<=4294967295.0 and floor(n)==n

func _forms(index: RefCounted) -> Dictionary:
    var owner: RefCounted=index.get("_owner")
    var forms: Dictionary={}
    var all_forms: Dictionary=owner.get("_forms")
    for form_key in all_forms:
        if typeof(form_key)!=TYPE_INT or int(form_key)<1 or int(form_key)>16: return {}
        for pos in all_forms[form_key]:
            if typeof(pos)==TYPE_INT and (int(pos)<1 or int(pos)>6): return {}
    for idx in range(16):
        var raw: Dictionary=owner.call("runtime_form",idx+1)
        var rows: Array=[]
        for pos in range(1,7):
            if not raw.has(pos): continue
            var card: Dictionary=owner.call("card_alias",int(raw[pos]))
            if card.is_empty(): return {}
            rows.append({"inst_id":card["m_card_inst_id"],"card_id":card["m_card_id"]})
        forms[str(idx)]=rows
    return forms

func _gear(index: RefCounted,card: Dictionary) -> Dictionary:
    var flat: Dictionary={"hp":0.0,"att":0.0,"def":0.0}
    var pct: Dictionary=flat.duplicate()
    var kinds: Dictionary={"hp_max+":"hp","att+":"att","def+":"def"}
    var fixed: Dictionary={"fixed_hp_max+":"hp","fixed_att+":"att","fixed_def+":"def"}
    for slot in card["m_slots"]:
        var fb: Dictionary=slot["m_fabao"]
        var loc: Dictionary=index.call("owner_of_fabao",fb["m_fabao_inst_id"])
        if loc.get("where")!="EQUIPPED" or loc.get("card")!=card["m_card_inst_id"] or loc.get("slot")!=slot["m_slot_idx"]: return _deny("GEAR_OWNER_MISMATCH")
        var cfg: Dictionary=_catalog.call("config","Fabaos",int(fb["m_fabao_id"]))
        if cfg.is_empty() or cfg.get("element_type")!=fb.get("element_type"): return _deny("GEAR_CONFIG_MISMATCH")
        var level: Variant=fb.get("m_enchant_level")
        if not _uint(level,6): return _deny("ENCHANT_LEVEL_MISSING_OR_UNKNOWN")
        for n in range(1,4):
            var pid: Variant=fb.get("m_enchant_prop_id"+str(n))
            if pid==null: return _deny("ENCHANT_PROP_MISSING")
            if not _prop_id_valid(pid): return _deny("ENCHANT_PROP_INVALID")
            var p: Dictionary=Enchant.source_prop_value(_enchant,int(pid),int(level),true)
            var f: Dictionary=Enchant.source_prop_value(_enchant,int(pid),int(level),false)
            if not p.get("ok",false) or not f.get("ok",false): return _deny("ENCHANT_PROP_UNKNOWN")
            if p["color"]!="gray" and kinds.has(p["kind"]): pct[kinds[p["kind"]]]+=float(p["value"])
            if f["color"]!="gray" and fixed.has(f["kind"]): flat[fixed[f["kind"]]]+=float(f["value"])
    for k in pct: pct[k]/=100.0
    return {"ok":true,"flat":flat,"pct":pct,"equipped":not card["m_slots"].is_empty()}

func _row(index: RefCounted,inst: int,forms: Dictionary,idx: Variant,guild_att: float,guild_def: float,skip_support: bool) -> Dictionary:
    var card: Dictionary=index.call("card_by_inst_id",inst)
    if card.is_empty(): return _deny("INDEX_OR_INSTANCE_UNAVAILABLE")
    var base: Dictionary=_catalog.call("base_card",int(card["m_card_id"]),int(card["m_level"]))
    if not base.get("ok",false): return base
    for k in ["hp","att","def"]:
        if card.get(k)!=base[k]: return _deny("BASE_FILL_MISMATCH")
    var buff: Dictionary=_buff.call("preview_full_catalog_buff",int(card["m_card_id"]),inst,int(card["m_level"]),card["m_slots"],forms,idx)
    if not buff.get("ok",false): return buff
    var gear: Dictionary=_gear(index,card)
    if not gear.get("ok",false): return gear
    var support: Dictionary={"hp":0.0,"att":0.0,"def":0.0}
    if idx!=null and int(idx)<8 and not skip_support:
        var owner: RefCounted=index.get("_owner")
        if not (owner.get("_forms") as Dictionary).has(int(idx)+9): return _deny("SUPPORT_FORM_NOT_SUPPLIED")
        var slots: Dictionary=owner.call("runtime_form",int(idx)+9)
        var count: int=0
        for pos in slots:
            if typeof(pos)==TYPE_INT: count+=1
        for pos in range(1,count+1):
            if not slots.has(pos): return _deny("SPARSE_SUPPORT_UNCLOSED")
            var sub: Dictionary=_row(index,int(slots[pos]),forms,int(idx)+8,guild_att,guild_def,true)
            if not sub.get("ok",false): return sub
            support["att"]+=float(sub["att"])
            support["def"]+=float(sub["def"])
        support["att"]*=0.1
        support["def"]*=0.15
    var stats: Dictionary=buff["source_buff"]
    var result: Dictionary={"ok":true,"buff":stats,"gear":gear,"support":support,"guild_status":"EXPLICIT_INPUT_NOT_LIVE","master_blocked":14}
    for k in ["hp","att","def"]:
        var bk: String="hp_max" if k=="hp" else k
        var total: float
        if gear["equipped"]:
            total=(float(card[k])+float(gear["flat"][k]))*((1.0+float(stats[bk])+float(gear["pct"][k]))+float(stats[bk+"_relation"]))
        else:
            total=float(card[k])*(1.0+float(stats[bk]))*(1.0+float(stats[bk+"_relation"]))
        var guild: float=guild_att if k=="att" else (guild_def if k=="def" else 0.0)
        result[k]=int(floor(total+float(support[k])+guild))
    return result

func read_attributes(index: RefCounted,inst: int,form_idx: Variant,guild_att: float,guild_def: float) -> Dictionary:
    if index==null or index.get_script()!=Index or not index.get("_full_readonly") or not index.call("_state_ok"): return _deny("FULL_INDEX_REQUIRED")
    if form_idx!=null and (typeof(form_idx)!=TYPE_INT or int(form_idx)<0 or int(form_idx)>15): return _deny("FORM_INDEX_UNSUPPORTED")
    if not is_finite(guild_att) or not is_finite(guild_def) or guild_att<0.0 or guild_def<0.0: return _deny("GUILD_INPUT_INVALID")
    if _enchant.is_empty():
        var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A9R_ENCHANT_ATTRIBUTE_SOURCE_CONTRACT.json"))
        if not raw is Dictionary or raw.get("props",{}).size()!=275 or raw.get("levels",{}).size()!=6: return _deny("ENCHANT_CONTRACT_INVALID")
        _enchant=raw
    var forms: Dictionary=_forms(index)
    if forms.is_empty(): return _deny("FORM_SNAPSHOT_INVALID")
    return _row(index,inst,forms,form_idx,guild_att,guild_def,false)
