extends "res://scripts/original_brain/original_card_hp_repair_sync_stage31.gd"
# A9R adds a source-derived fixture override, leaving A9Q's fence intact.
var _enchant: Dictionary = {}
var _empty_guild_fixture: bool = false

func open_fixture(_record_arg: RefCounted, _owner_arg: RefCounted, _selected_arg: int, _vip_arg: int) -> bool:
    return false # require explicit guild fixture, not an invented default

func open_enchant_fixture(record: RefCounted, owner: RefCounted, selected: int, vip: int, guild_first_skills: Array) -> bool:
    if _active or not guild_first_skills.is_empty(): return false
    var c: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A9R_ENCHANT_ATTRIBUTE_SOURCE_CONTRACT.json"))
    if not (c is Dictionary) or c.get("stage") != "A9R" or c.get("props",{}).size() != 275 or c.get("levels",{}).size() != 6 or c.get("source_sha",{}).size() != 84: return false
    _enchant = c
    _empty_guild_fixture = true
    if not super.open_fixture(record,owner,selected,vip):
        close_fixture()
        return false
    return true

func close_fixture() -> void:
    super.close_fixture()
    _empty_guild_fixture = false
    _enchant.clear()

func prop_value(prop_id: int, level: int, percent_helper: bool) -> Dictionary:
    if not _safe() or not _empty_guild_fixture: return {"ok":false}
    return source_prop_value(_enchant,prop_id,level,percent_helper)

static func source_prop_value(contract: Dictionary,prop_id: int,level: int,percent_helper: bool) -> Dictionary:
    # Levels.GetFabaoEnchantPropType and GetFabaoEnchantPropType1.
    # Preserve the literal typo 'while' in source's zero-ID return.
    if prop_id == 0: return {"ok":true,"kind":"","value":0.0,"color":"while"}
    var prop: Dictionary = contract["props"].get(str(prop_id),{})
    if prop.is_empty() or level < 0 or (level != 0 and not contract["levels"].has(str(level))): return {"ok":false}
    var base: float = float(prop["val"])
    var value: float = base
    var color: String = str(prop["color"])
    if level == 0: color = "gray"
    else: value *= float(contract["levels"][str(level)]["factor"])
    if base < 1.0:
        value = value * 100.0 if percent_helper else (value * 10000.0) / 100.0
    return {"ok":true,"kind":str(prop["type"]),"value":value,"color":color}

func aggregate_equipped(inst: int) -> Dictionary:
    if not _safe() or not _empty_guild_fixture: return {"ok":false,"reason":"FENCE_CLOSED"}
    var card: Dictionary = _card(inst)
    if card.is_empty(): return {"ok":false,"reason":"UNKNOWN_CARD"}
    var slots: Array = card["m_slots"]
    var flat: Dictionary = {"hp":0.0,"att":0.0,"def":0.0}
    var pct: Dictionary = flat.duplicate()
    var keys: Dictionary = {"hp_max+":"hp","att+":"att","def+":"def"}
    var fixed_keys: Dictionary = {"fixed_hp_max+":"hp","fixed_att+":"att","fixed_def+":"def"}
    var seen: Dictionary = {}
    var rows: Array = []
    for slot in slots:
        if not (slot is Dictionary) or not (slot.get("m_fabao") is Dictionary): return {"ok":false,"reason":"BAD_SLOT"}
        var fb: Dictionary = slot["m_fabao"]
        var fid: Variant = fb.get("m_fabao_inst_id")
        if not _uint(fid) or int(fid) == 0 or seen.has(fid): return {"ok":false,"reason":"BAD_GEAR_ID"}
        seen[fid] = true
        # Original bag-first lookup; inconsistent fixture with duplicate owner is blocked.
        if not (_owner.call("bag_alias",int(fid)) as Dictionary).is_empty(): return {"ok":false,"reason":"AMBIGUOUS_BAG_OWNER"}
        var level: Variant = fb.get("m_enchant_level")
        if not _uint(level,6): return {"ok":false,"reason":"ENCHANT_LEVEL_MISSING_OR_UNKNOWN"}
        for n in range(1,4):
            var pid: Variant = fb.get("m_enchant_prop_id"+str(n))
            if not _uint(pid): return {"ok":false,"reason":"ENCHANT_PROP_MISSING"}
            var p: Dictionary = prop_value(int(pid),int(level),true)
            var f: Dictionary = prop_value(int(pid),int(level),false)
            if not bool(p.get("ok",false)) or not bool(f.get("ok",false)): return {"ok":false,"reason":"ENCHANT_PROP_UNKNOWN"}
            if p["color"] != "gray" and keys.has(p["kind"]):
                var k: String = keys[p["kind"]]
                pct[k] = float(pct[k])+float(p["value"])
            if f["color"] != "gray" and fixed_keys.has(f["kind"]):
                var k: String = fixed_keys[f["kind"]]
                flat[k] = float(flat[k])+float(f["value"])
            rows.append({"inst":fid,"slot":n,"prop_id":pid,"color":p["color"],"kind":p["kind"],"value":p["value"]})
        # A9N shared instance lookup verifies the same object, not a copied template.
        var resolved: Dictionary = _owner.call("lookup_fabao",int(fid))
        if not is_same(resolved,fb): return {"ok":false,"reason":"GEAR_ALIAS_MISMATCH"}
    for k in pct.keys(): pct[k] = float(pct[k])/100.0
    return {"ok":true,"equipped":not slots.is_empty(),"pct":pct,"flat":flat,"rows":rows}

func _stats(card: Dictionary, forms: Dictionary, idx: Variant) -> Dictionary:
    # A9N only fills part of the source gear fields. Supply the source element
    # on a read-only projection, without mutating that earlier owner fixture.
    var projected: Dictionary = card.duplicate(true)
    for slot in projected.get("m_slots",[]):
        var fb: Dictionary = slot["m_fabao"]
        var cfg: Dictionary = _enchant.get("fabao",{})
        if int(fb.get("m_fabao_id",-1)) != int(cfg.get("id",0)): return {}
        var element: String = str(cfg["element_type"])
        if fb.has("element_type") and str(fb["element_type"]) != element: return {}
        fb["element_type"] = element
    return super._stats(projected,forms,idx)

func _attribute_row(inst: int, forms: Dictionary, idx: Variant, skip_support: bool) -> Dictionary:
    var card: Dictionary = _card(inst)
    if card.is_empty(): return {"ok":false,"reason":"UNKNOWN_CARD"}
    var cfg: Dictionary = _enchant["cards"].get(str(card["m_card_id"]),{})
    if cfg.is_empty(): return {"ok":false,"reason":"CARD_CONFIG_OUTSIDE_FIXTURE"}
    var buff: Dictionary = _stats(card,forms,idx)
    if buff.is_empty(): return {"ok":false,"reason":"BUFF_UNAVAILABLE"}
    var gear: Dictionary = aggregate_equipped(inst)
    if not bool(gear.get("ok",false)): return gear
    var support: Dictionary = {"hp":0.0,"att":0.0,"def":0.0}
    if idx != null and int(idx) < 8 and not skip_support:
        var support_idx: int = int(idx)+8
        var raw_slots: Dictionary = _owner.call("runtime_form",support_idx+1)
        # Lua # on sparse tables is not well-defined; don't approximate it.
        for pos in range(1,raw_slots.size()+1):
            if not raw_slots.has(pos): return {"ok":false,"reason":"SPARSE_SUPPORT_UNCLOSED"}
            var sub: Dictionary = _attribute_row(int(raw_slots[pos]),forms,support_idx,true)
            if not bool(sub.get("ok",false)): return sub
            support["att"] = float(support["att"])+float(sub["att"])
            support["def"] = float(support["def"])+float(sub["def"])
        support["att"] = float(support["att"])*0.1
        support["def"] = float(support["def"])*0.15
    var out: Dictionary = {"ok":true,"gear_branch":gear["equipped"],"enchant":gear,"support":support,"guild_empty_fixture":true}
    for k in ["hp","att","def"]:
        var base: float = float(cfg[k])+float(card["m_level"])*float(cfg[k+"_grow"])
        var bk: String = "hp_max" if k == "hp" else k
        var talent: float = float(buff[bk])
        var relation: float = float(buff[bk+"_relation"])
        var total: float
        if bool(gear["equipped"]):
            total = (base+float(gear["flat"][k]))*((1.0+talent+float(gear["pct"][k]))+relation)
        else:
            total = base*(1.0+talent)*(1.0+relation)
        # Source SCSociatyInfo returns zero only for explicitly empty skill table.
        out[k] = int(floor(total+float(support[k])))
    return out

func source_attributes(inst: int, skip_support: bool = false) -> Dictionary:
    if not _safe() or not _empty_guild_fixture: return {"ok":false,"reason":"FENCE_CLOSED"}
    var forms: Dictionary = _forms()
    if forms.is_empty(): return {"ok":false,"reason":"FORM_SNAPSHOT_INVALID"}
    var matches: int = 0
    for rows in forms.values():
        for row in rows:
            if int(row["inst_id"]) == inst: matches+=1
    if matches > 1: return {"ok":false,"reason":"AMBIGUOUS_FORM_MEMBERSHIP"}
    return _attribute_row(inst,forms,_form_using(inst,forms),skip_support)

func repair_max_hp(inst: int) -> Dictionary:
    var row: Dictionary = source_attributes(inst)
    if not bool(row.get("ok",false)): return row
    return {"ok":int(row["hp"])>0,"hp":row["hp"],"gear_branch":row["gear_branch"]}
