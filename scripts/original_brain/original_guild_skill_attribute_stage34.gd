extends "res://scripts/original_brain/original_fabao_enchant_attribute_stage32.gd"
# Source-derived decoded notify fixture. No Master, global GSociatyInfo, actual
# listener, network, currency, UI, timer, options or player persistence.
var _guild_config: Dictionary = {}
var _guild_skills: Dictionary = {}
var _guild_wire: Array = []
var _guild_trace: Array = []
var _guild_ready: bool = false

func open_enchant_fixture(_r: RefCounted, _o: RefCounted, _s: int, _v: int, _skills: Array) -> bool:
    return false # A9T requires explicit source skill-table initialization

func open_guild_fixture(record: RefCounted, owner: RefCounted, selected: int, vip: int) -> bool:
    if _active: return false
    var c: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A9T_GUILD_SKILL_SOURCE_CONTRACT.json"))
    if not (c is Dictionary) or c.get("stage") != "A9T" or c.get("source_sha",{}).size() != 96 or c.get("skills",{}).size() != 2: return false
    _guild_config = c
    _guild_skills = (c["skills"] as Dictionary).duplicate(true)
    _guild_wire.clear()
    _guild_trace.clear()
    _guild_ready = true
    # Reuse A9R's enchant/owner fence and HP callbacks. Its empty-guild adapter
    # is an internal compatibility flag only; actual guild arithmetic below.
    if not super.open_enchant_fixture(record,owner,selected,vip,[]):
        close_fixture()
        return false
    return true

func close_fixture() -> void:
    super.close_fixture()
    _guild_ready = false
    _guild_config.clear()
    _guild_skills.clear()
    _guild_wire.clear()
    _guild_trace.clear()

func _guild_safe() -> bool:
    return _safe() and _guild_ready and _guild_skills.size() == 2

func decoded_skill_notify(code: int, items: Array) -> bool:
    if not _guild_safe() or code != int(_guild_config["notify"]["code"]) or items.size() > 65535: return false
    # Fixture integrity fence: validate wire UINTs and known skill level before
    # mutation. This is NOT a claim that the Lua checks malformed packets.
    for raw in items:
        if not (raw is Dictionary) or not _uint(raw.get("m_Id")) or not _uint(raw.get("m_Level")) or not _uint(raw.get("m_Exp")): return false
        var key: String = str(int(raw["m_Id"]))
        if _guild_skills.has(key) and not (_guild_skills[key]["levels"] as Dictionary).has(str(int(raw["m_Level"]))): return false
    # Original stores the received list, merges matching IDs in received order,
    # preserves omitted skills and old level buckets, then dispatches once.
    # Unknown IDs are ignored by UpdateSkill, not invented as new skills.
    _guild_wire = items.duplicate(true)
    _guild_trace.append(["Assign:m_sociatySkill",items.size()])
    for raw in _guild_wire:
        var key: String = str(int(raw["m_Id"]))
        if not _guild_skills.has(key): continue
        var skill: Dictionary = _guild_skills[key]
        skill["level"] = int(raw["m_Level"])
        skill["levels"][str(skill["level"])]["nowexp"] = int(raw["m_Exp"])
        _guild_trace.append(["UpdateSkill",int(raw["m_Id"]),int(raw["m_Level"]),int(raw["m_Exp"])])
    _guild_trace.append(["Event_SociatySkillList_Changed"])
    # Source listener projection only; not actual registered UI callbacks.
    _guild_trace.append(["SCGuildSkill:UpTableView",_guild_skills.size()])
    return true

func skill_additions() -> Dictionary:
    if not _guild_safe(): return {"ok":false}
    var out: Dictionary = {"ok":true,"hp":0,"att":0,"def":0}
    for key in ["1","2"]:
        var skill: Dictionary = _guild_skills[key]
        var row: Dictionary = skill["levels"][str(int(skill["level"]))]
        var stat: String = "att" if key == "1" else "def"
        out[stat] = int(floor(float(row["nowexp"])/float(skill["ExpToOneAttribute"])))
    return out

func skill_progress(skill_id: int) -> Dictionary:
    if not _guild_safe() or not _guild_skills.has(str(skill_id)): return {}
    var skill: Dictionary = _guild_skills[str(skill_id)]
    var level: int = int(skill["level"])
    var row: Dictionary = skill["levels"][str(level)]
    var prior: int = 0 if level == 1 else int(skill["levels"][str(level-1)]["NextLevelNeedExp"])
    var exp: int = int(row["nowexp"])
    var target: int = int(row["NextLevelNeedExp"])
    return {"level":level,"cumulative_exp":exp,"now_exp":exp-prior,"big_exp":target-prior,"gift":int(floor(float(exp)/float(skill["ExpToOneAttribute"]))),"level_gold":int(row["NextLevelNeedGold"]),"donate_money":int(skill["MoneyToOneExp"]),"exact_full":exp==target}

func skill_effect_projection(saved_visibility: Variant) -> Dictionary:
    if not _guild_safe() or (saved_visibility != null and typeof(saved_visibility) != TYPE_BOOL): return {}
    # SetSociatySkillEnabled only plays/stops timeline; option state is read,
    # not written, on this callback. Preserve equality and early return.
    var steps: Array = []
    for id in [1,2]:
        if bool(skill_progress(id)["exact_full"]):
            steps.append(true)
            return {"steps":steps,"enabled":true,"early_return":id}
        steps.append(false)
        if saved_visibility == null: steps.append(true)
    return {"steps":steps,"enabled":steps.back(),"early_return":0}

func _attribute_row(inst: int, forms: Dictionary, idx: Variant, skip_support: bool) -> Dictionary:
    if not _guild_safe(): return {"ok":false,"reason":"GUILD_FENCE_CLOSED"}
    # Reuse the complete A9R implementation, including the recursive call to
    # _attribute_row for support ships (virtual dispatch reaches this override).
    # For integer G, floor(X+G) == floor(X)+G; no extra rounding of support.
    var row: Dictionary = super._attribute_row(inst,forms,idx,skip_support)
    if not bool(row.get("ok",false)): return row
    var g: Dictionary = skill_additions()
    row["att"] = int(row["att"]) + int(g["att"])
    row["def"] = int(row["def"]) + int(g["def"])
    row["guild_empty_fixture"] = false
    row["guild"] = g
    return row

func form_display_projection(inst: int, form_idx: int) -> Dictionary:
    if not _guild_safe() or form_idx < 0 or form_idx > 15: return {}
    # UIFormMain supplies RECENTLY_FIGHT_FORM. Admit only an explicit matching
    # membership fixture; arbitrary prospective formations remain outside scope.
    var forms: Dictionary = _forms()
    if forms.is_empty() or _form_using(inst,forms) != form_idx: return {}
    var row: Dictionary = source_attributes(inst)
    if not bool(row.get("ok",false)): return {}
    var g: Dictionary = row["guild"]
    return {"hp":row["hp"],"att":int(row["att"])-int(g["att"]),"def":int(row["def"])-int(g["def"]),"att_add":"+"+str(g["att"]) if int(g["att"])>0 else "","def_add":"+"+str(g["def"]) if int(g["def"])>0 else ""}

func guild_snapshot() -> Dictionary:
    return {"ready":_guild_safe(),"skills":_guild_skills.duplicate(true),"wire":_guild_wire.duplicate(true),"trace":_guild_trace.duplicate(true),"real_guild":false,"real_notify":false,"real_ui":false,"real_listener":false,"master_blocked":14}
