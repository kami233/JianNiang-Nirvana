extends RefCounted
# Exact Lua dictionary dump. Nested numeric keys use $n:<integer> (not dense arrays).
# Read-only configuration and base projections, NOT a live SCCard/SCFabao owner.
const CATALOG = "res://legacy_ui/original_brain/a10o_catalog/"
const COUNTS = {"Cards":2461,"CardDesc":2455,"Fabaos":2106}
static var _cache: Dictionary = {}

func _fail(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"master_blocked":14}

func _table(kind: String) -> Dictionary:
    if not COUNTS.has(kind):
        return {}
    if not _cache.has(kind):
        var path: String = CATALOG + kind + ".json"
        if not FileAccess.file_exists(path):
            return {}
        var obj: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
        if not obj is Dictionary or obj.size()!=COUNTS[kind]:
            return {}
        _cache[kind] = obj
    return _cache[kind]

func catalog_count(kind: String) -> int:
    return _table(kind).size()

func config(kind: String, id: int) -> Dictionary:
    var raw: Variant = _table(kind).get(str(id))
    if not raw is Dictionary:
        return {}
    return raw.duplicate(true)

func _integer(v: Variant) -> bool:
    if typeof(v)==TYPE_INT:
        return v>=0 and v<=4294967295
    if typeof(v)==TYPE_FLOAT:
        return is_finite(v) and v>=0 and v<=4294967295 and floor(v)==v
    return false

func base_card(id: int, level: int) -> Dictionary:
    var c: Dictionary = config("Cards",id)
    if c.is_empty() or level<1 or level>int(c.get("level_max",0)):
        return _fail("UNKNOWN_CARD_OR_LEVEL_OUTSIDE_CONFIG")
    return {"ok":true,"card_id":id,"level":level,"name":c["name"],"hp":int(c["hp"])+level*int(c["hp_grow"]),"att":int(c["att"])+level*int(c["att_grow"]),"def":int(c["def"])+level*int(c["def_grow"]),"desc_available":_table("CardDesc").has(str(id)),"mode":"SOURCE_BASE_STATS_ONLY","guild_status":"NOT_APPLIED","master_blocked":14}

func base_fabao(id: int, level: int) -> Dictionary:
    var c: Dictionary = config("Fabaos",id)
    if c.is_empty() or level<1:
        return _fail("UNKNOWN_FABAO_OR_INVALID_LEVEL")
    return {"ok":true,"fabao_id":id,"level":level,"name":c["name"],"power":int(floor(float(c["power"])+level*float(c["power_grow"]))),"mode":"SOURCE_BASE_POWER_ONLY","master_blocked":14}

# Formal SignIn remains the certified Ninghai virtual preview; generic base stats
# are not advertised as final preview stats for other cards with talents/guild.
func resolve_preview(card_id: int, level: int) -> Dictionary:
    if card_id!=156502004:
        return _fail("OUTSIDE_CERTIFIED_VIRTUAL_CONFIG")
    var v: Dictionary = base_card(card_id,level)
    if not v.get("ok",false) or not v.get("desc_available",false):
        return _fail("CERTIFIED_PREVIEW_CONFIG_MISSING")
    v["mode"] = "SOURCE_VIRTUAL_PREVIEW"
    v["owned_instance"] = false
    v["guild_status"] = "BASELINE_ZERO_NOT_LIVE"
    v["catalog_source"] = "A10O_FULL_SOURCE_CATALOG"
    return v

# GM schema witnessed in formal a7v5/a7x scripts. Identity only; do not invent
# HP, equipment, forms, buffs, or mutate the save. Duplicate instance IDs block.
func _index_snapshot(state: Dictionary) -> Dictionary:
    var raw: Variant = state.get("card_instances")
    if not raw is Array:
        return _fail("GM_CARD_INSTANCES_SCHEMA_UNKNOWN")
    var by_id: Dictionary = {}
    for row in raw:
        if not row is Dictionary:
            return _fail("GM_CARD_ROW_INVALID")
        for key in ["m_card_inst_id","m_card_id","m_level"]:
            if not _integer(row.get(key)) or int(row[key])<=0:
                return _fail("GM_CARD_ID_OR_LEVEL_INVALID")
        var iid: int = int(row["m_card_inst_id"])
        if by_id.has(iid):
            return _fail("GM_DUPLICATE_INSTANCE_ID")
        by_id[iid] = row
    return {"ok":true,"index":by_id}

func query_snapshot(state: Dictionary, instance_id: int) -> Dictionary:
    var r: Dictionary = _index_snapshot(state)
    if not r.get("ok",false):
        return r
    var index: Dictionary = r["index"]
    if not index.has(instance_id):
        return _fail("GM_INSTANCE_NOT_FOUND")
    var row: Dictionary = index[instance_id]
    var v: Dictionary = base_card(int(row["m_card_id"]),int(row["m_level"]))
    if not v.get("ok",false):
        return v
    v["instance_id"] = instance_id
    v["owned_instance"] = true
    v["mode"] = "GM_LOCAL_INSTANCE_BASE_ONLY"
    v["authority"] = "LOCAL_GM_SNAPSHOT_NOT_MASTER"
    v["current_hp_status"] = "NOT_PROJECTED"
    v["equipment_status"] = "NOT_PROJECTED"
    return v

func _gm_path() -> String:
    var project_root: String = ProjectSettings.globalize_path("res://").trim_suffix("/")
    return project_root.get_base_dir().path_join("_SAVE").path_join("jn_gm_player_state_v1.json")

func _read_gm() -> Dictionary:
    var path: String = _gm_path()
    if not FileAccess.file_exists(path):
        return _fail("GM_SAVE_ABSENT")
    var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
    if not raw is Dictionary:
        return _fail("GM_SAVE_INVALID")
    return {"ok":true,"state":raw}

func read_gm_instance(instance_id: int) -> Dictionary:
    var gm: Dictionary = _read_gm()
    if not gm.get("ok",false):
        return gm
    return query_snapshot(gm["state"],instance_id)

# Report only status and counts, never export player rows or save content.
func gm_qualification() -> Dictionary:
    var gm: Dictionary = _read_gm()
    if not gm.get("ok",false):
        return gm
    var r: Dictionary = _index_snapshot(gm["state"])
    if not r.get("ok",false):
        return r
    var index: Dictionary = r["index"]
    var supported: int = 0
    var unsupported: int = 0
    for iid in index:
        var row: Dictionary = index[iid]
        if base_card(int(row["m_card_id"]),int(row["m_level"])).get("ok",false):
            supported += 1
        else:
            unsupported += 1
    return {"ok":true,"rows":index.size(),"base_supported":supported,"base_blocked":unsupported,"authority":"LOCAL_GM_SNAPSHOT_NOT_MASTER"}
