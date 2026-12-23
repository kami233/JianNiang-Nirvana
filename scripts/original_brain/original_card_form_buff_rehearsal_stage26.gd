extends RefCounted

# A9L isolated source projection of SCCard + SCForm. No real GCard/GForm
# activation, no original m_info attachment, no card HP write.
const SOURCE: String = "res://legacy_ui/original_brain/A9L_CARD_FORM_BUFF_SOURCE_CONTRACT.json"
const STAT_NAMES: Array = ["hp_max", "def", "att", "fixed_hp_max", "fixed_def", "fixed_att"]

func _contract() -> Dictionary:
    if not FileAccess.file_exists(SOURCE):
        return {}
    var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
    if raw is Dictionary:
        return raw
    return {}

func get_source_fixture(card_id: int) -> Dictionary:
    var c: Dictionary = _contract()
    if str(c.get("stage", "")) != "A9L" or int(c.get("quarantine_boundary", {}).get("master_blocked", -1)) != 14:
        return {}
    var by_id: Dictionary = c.get("fixture_cards", {})
    var item: Variant = by_id.get(str(card_id), {})
    if item is Dictionary:
        return item.duplicate(true)
    return {}

# Verbatim numerical steps of SCForm.getCardOriginalID.
func original_card_type_id(card_id: int) -> int:
    var hundred: int = int(floor(float(card_id % 1000) / 100.0))
    card_id -= hundred * 100
    var tens: int = int(floor(float(card_id % 100) / 10.0))
    card_id -= tens * 10
    return card_id

func _rows(forms: Dictionary, idx: int) -> Array:
    var value: Variant = forms.get(str(idx), [])
    if value is Array:
        return value
    return []

func _has_instance(forms: Dictionary, idx: int, inst_id: int) -> bool:
    for e in _rows(forms, idx):
        if e is Dictionary and int(e.get("inst_id", -1)) == inst_id:
            return true
    return false

func _has_type(forms: Dictionary, idx: int, card_id: int) -> bool:
    var original: int = original_card_type_id(card_id)
    for e in _rows(forms, idx):
        if e is Dictionary and original_card_type_id(int(e.get("card_id", -1))) == original:
            return true
    return false

func _deny(reason: String) -> Dictionary:
    return {"ok": false, "reason": reason, "model_written": false, "master_blocked": 14}

func preview_source_card_hp(card_id: int, inst_id: int, level: int,
        equipped: Array, forms: Dictionary, form_idx: Variant = null) -> Dictionary:
    var cfg: Dictionary = get_source_fixture(card_id)
    if cfg.is_empty():
        return _deny("NOT_IN_SHA_VERIFIED_CARD_FIXTURE")
    return _preview_source_config(cfg,card_id,inst_id,level,equipped,forms,form_idx,false)

# A10Q: full catalog source adapter; retain original numeric Lua list order.
const FullCatalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
var _full_catalog: RefCounted = FullCatalog.new()

func _numeric_rows(data: Dictionary) -> Array:
    var rows: Array = []
    var count: int = 0
    for key in data:
        if str(key).begins_with("$n:"): count+=1
    for n in range(1,count+1):
        var row: Variant=data.get("$n:"+str(n))
        if not row is Dictionary: return []
        rows.append(row)
    return rows

func preview_full_catalog_buff(card_id: int, inst_id: int, level: int, equipped: Array, forms: Dictionary, form_idx: Variant = null) -> Dictionary:
    var card: Dictionary=_full_catalog.call("config","Cards",card_id)
    var desc: Dictionary=_full_catalog.call("config","CardDesc",card_id)
    if card.is_empty() or desc.is_empty(): return _deny("SOURCE_CARD_OR_DESC_MISSING")
    var slots: Dictionary=desc["slotList"]
    var types: Array=[]
    for row in _numeric_rows(slots): types.append(row["type"])
    var cfg: Dictionary={"name":card["name"],"base_hp":card["hp"],"hp_grow":card["hp_grow"],"talents":_numeric_rows(desc["talentList"]),"relations":_numeric_rows(desc["relationList"]),"slot_types":types,"slot_type":slots["type"],"slot_val":slots["val"]}
    return _preview_source_config(cfg,card_id,inst_id,level,equipped,forms,form_idx,true)

func _preview_source_config(cfg: Dictionary,card_id: int,inst_id: int,level: int,equipped: Array,forms: Dictionary,form_idx: Variant,full: bool) -> Dictionary:
    if inst_id <= 0 or level < 1:
        return _deny("UNSUPPORTED_CARD_INSTANCE_OR_LEVEL")
    if form_idx != null and typeof(form_idx) != TYPE_INT:
        return _deny("FORM_INDEX_MUST_BE_INT_OR_NIL")
    var idx: int = int(form_idx) if form_idx != null else 0
    if idx < 0 or idx > 15:
        return _deny("FORM_INDEX_OUTSIDE_SOURCE_PAIR_TEST_DOMAIN")
    var paired: int = 0 if full and form_idx == null else (idx - 8 if idx > 7 else idx + 8)
    # Extra isolation preflight; unlike original Lua, reject ambiguous test
    # snapshots instead of claiming a source-defined behavior for corruption.
    for form_key in forms.keys():
        if not str(form_key).is_valid_int() or not (forms[form_key] is Array):
            return _deny("FORM_SNAPSHOT_BAD_KEY_OR_ROWS")
        var seen: Dictionary = {}
        for entry in forms[form_key]:
            if not (entry is Dictionary):
                return _deny("FORM_SNAPSHOT_BAD_ENTRY")
            var eid: int = int(entry.get("inst_id", -1))
            var cid: int = int(entry.get("card_id", -1))
            if eid <= 0 or cid <= 0 or seen.has(eid):
                return _deny("FORM_SNAPSHOT_AMBIGUOUS_INSTANCE")
            seen[eid] = true
    var stats: Dictionary = {}
    for stat in STAT_NAMES:
        stats[stat] = 0.0
    # GetTalentListById: 6 attribute types contribute; other combat buffs
    # remain outside the GetExternBuffListWithForm return contract.
    for t in cfg.get("talents", []):
        var kind: String = str(t.get("type", "")).trim_suffix("+")
        if stats.has(kind):
            stats[kind] = float(stats[kind]) + float(t.get("val", 0.0))
    # GetComposeInfo: equipped elements match corresponding slotList types,
    # add slotList.val * fitnum / #slotList to its configured stat kind.
    var expected: Array = cfg.get("slot_types", [])
    var count: int = expected.size()
    if count <= 0:
        # All 70 zero-slot source records use a non-stat compose kind (break).
        # Lua 0/0 yields NaN, but GetExternBuffListWithForm does not consume it.
        if not full or not equipped.is_empty() or STAT_NAMES.has(str(cfg.get("slot_type","")).trim_suffix("+")):
            return _deny("SOURCE_ZERO_SLOT_DIVISOR")
    var occupied: Dictionary = {}
    var fitted: int = 0
    for entry in equipped:
        if not (entry is Dictionary):
            return _deny("SLOT_SNAPSHOT_BAD_ENTRY")
        var slot_idx: int = int(entry.get("m_slot_idx", -1))
        if slot_idx < 0 or slot_idx >= count or occupied.has(slot_idx):
            return _deny("SLOT_SNAPSHOT_DUPLICATE_OR_OUTSIDE_CONFIG")
        occupied[slot_idx] = true
        var fabao: Variant = entry.get("m_fabao", {})
        if not (fabao is Dictionary):
            return _deny("SLOT_MISSING_FABAO")
        if str(fabao.get("element_type", "")) == str(expected[slot_idx]):
            fitted += 1
    var compose_kind: String = str(cfg.get("slot_type", "")).trim_suffix("+")
    if count > 0 and stats.has(compose_kind):
        stats[compose_kind] = float(stats[compose_kind]) + float(cfg.get("slot_val", 0.0)) * float(fitted) / float(count)
    # GetRoleIstRelationList: collapse same-group rows; first entry is
    # representative, additional IDs enter groupdata only for different c_name.
    var groups: Array = []
    for rel in cfg.get("relations", []):
        var g: Variant = rel.get("group", null)
        var match_index: int = -1
        if g != null:
            for n in range(groups.size()):
                if groups[n].get("group", null) == g:
                    match_index = n
                    break
        if match_index == -1:
            var representative: Dictionary = rel.duplicate(true)
            if g != null:
                representative["groupdata"] = [int(rel.get("card_id", -1))]
            groups.append(representative)
        else:
            var present: Dictionary = groups[match_index]
            if str(present.get("c_name", "")) != str(rel.get("c_name", "")):
                var members: Array = present.get("groupdata", [])
                members.append(int(rel.get("card_id", -1)))
                present["groupdata"] = members
                groups[match_index] = present
    var owner_found: bool = _has_instance(forms, idx, inst_id) or _has_instance(forms, paired, inst_id)
    var relation_buff: Dictionary = {"hp_max": 0.0, "def": 0.0, "att": 0.0}
    var active: Array = []
    for rel in groups:
        var partner_ids: Array = rel.get("groupdata", [int(rel.get("id", -1))])
        var partner_found: bool = false
        for partner_id in partner_ids:
            if _has_type(forms, idx, int(partner_id)) or _has_type(forms, paired, int(partner_id)):
                partner_found = true
                break
        if owner_found and partner_found:
            var kind: String = str(rel.get("type", "")).trim_suffix("+")
            if relation_buff.has(kind):
                # WithForm sums ALL enabled relationship values. The adjacent
                # GetExternBuffList (without form) instead takes maxima.
                relation_buff[kind] = float(relation_buff[kind]) + float(rel.get("val", 0.0))
                active.append({"group": rel.get("group", null), "source_type": str(rel.get("type", "")),
                    "source_value": float(rel.get("val", 0.0))})
    stats["hp_max_relation"] = relation_buff["hp_max"]
    stats["def_relation"] = relation_buff["def"]
    stats["att_relation"] = relation_buff["att"]
    # SCCard.FillInfo: hp = Cards.hp + level*Cards.hp_grow.
    # SCMaster.GainItem: math.modf(hp*(1+hp_max)*(1+hp_max_relation)).
    # This reward HP formula does NOT use the separately returned fixed_hp_max.
    var base: float = float(cfg.get("base_hp", 0.0)) + float(level) * float(cfg.get("hp_grow", 0.0))
    var raw_hp: float = base * (1.0 + float(stats["hp_max"])) * (1.0 + float(stats["hp_max_relation"]))
    return {"ok": true, "source_card_id": card_id, "source_name": str(cfg.get("name", "")),
        "source_base_hp_at_level": base, "source_buff": stats,
        "source_reward_m_NowHp_preview": int(raw_hp), "compose_fit_count": fitted,
        "compose_total_slots": count, "enabled_hp_relations": active,
        "owner_in_original_form_pair": owner_found, "selected_form": idx, "support_form": paired,
        "origin": "SHA_VERIFIED_ORIGINAL_CARD_AND_CARD_DESC_CONFIG", "model_written": false,
        "real_form_bound": false, "real_reward_completed": false, "master_blocked": 14}

func can_update_real_card_hp() -> bool:
    return false
