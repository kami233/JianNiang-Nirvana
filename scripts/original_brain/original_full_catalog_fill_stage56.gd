extends RefCounted
# A10P full-catalog FillInfo. No derived combat, repair or transaction math.
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const CARD_FIELDS = [["name", "name"], ["level_max", "level_max"], ["cure", "cure"], ["att_original", "att"], ["hp_original", "hp"], ["def_original", "def"], ["mp_original", "mp"], ["att_type", "att_type"], ["card_type", "card_type"], ["att_grow", "att_grow"], ["def_grow", "def_grow"], ["hp_grow", "hp_grow"], ["color", "color"], ["race", "race"], ["num", "num"], ["exp", "exp"], ["price", "price"], ["c_get", "c_get"], ["c_desc", "c_desc"], ["c_super", "c_super"], ["c_profession", "c_profession"], ["c_quality", "c_quality"], ["c_branch", "c_branch"], ["c_icon", "c_icon"], ["c_star", "c_star"], ["prestige", "prestige"], ["srcid", "srcid"], ["country_type", "country_type"], ["base_cap", "base_cap"]]
const FABAO_FIELDS = [["name", "name"], ["element_type", "element_type"], ["power_grow", "power_grow"], ["power_original", "power"], ["range", "range"], ["num", "num"], ["skill", "skill"], ["cure", "cure"], ["color", "color"], ["c_icon", "c_icon"], ["c_desc", "c_desc"], ["c_skill_desc", "c_skill_desc"], ["c_get", "c_get"], ["c_suitfor", "c_suitfor"], ["base_cap", "base_cap"], ["rate", "rate"], ["c_special_cards", "c_special_cards"], ["c_power_ratio", "c_power_ratio"]]
var _catalog: RefCounted = Catalog.new()

func known(kind: String, value: Variant) -> bool:
    return typeof(value)==TYPE_INT and value>0 and not _catalog.call("config",kind,value).is_empty()

func _copy_fields(row: Dictionary, cfg: Dictionary, pairs: Array) -> void:
    for pair in pairs:
        if cfg.has(pair[1]):
            row[pair[0]]=cfg[pair[1]]
        else:
            row.erase(pair[0])

func _lua_false(v: Variant) -> bool:
    return v==null or (typeof(v)==TYPE_BOOL and not v)

func fill_card(row: Dictionary) -> void:
    var cfg: Dictionary = _catalog.call("config","Cards",int(row["m_card_id"]))
    _copy_fields(row,cfg,CARD_FIELDS)
    for k in ["hp","att","def"]:
        row[k]=int(cfg[k])+int(row["m_level"])*int(cfg[k+"_grow"])

func fill_fabao(row: Dictionary) -> void:
    var cfg: Dictionary = _catalog.call("config","Fabaos",int(row["m_fabao_id"]))
    _copy_fields(row,cfg,FABAO_FIELDS)
    row["power"]=int(floor(float(cfg["power"])+int(row["m_level"])*float(cfg["power_grow"])))
    for n in [1,2,3]:
        var key: String = "m_enchant_prop_id"+str(n)
        var old: Variant = row.get(key)
        if _lua_false(old) or old==0:
            var source_key: String = "enchant_prop_id"+str(n)
            if cfg.has(source_key): row[key]=cfg[source_key]
            else: row.erase(key)
    if _lua_false(row.get("m_host")): row["m_host"]=-1
