extends "res://scripts/original_brain/original_card_fabao_form_live_index_stage29.gd"
# Same index/owner topology; only the old single-config level mutation is specialized.
const C_CONTRACT="res://legacy_ui/original_brain/A10C_MULTI_FABAO_LISTENER_SOURCE_CONTRACT.json"
var _c_config: Dictionary={}

func attach_quarantine(record: RefCounted, owner: RefCounted) -> bool:
    var cfg: Variant=JSON.parse_string(FileAccess.get_file_as_string(C_CONTRACT))
    if not (cfg is Dictionary) or cfg.get("stage")!="A10C" or int(cfg.get("master_blocked",0))!=14 or cfg.get("fabaos",{}).size()!=4 or cfg.get("fill_direct_fields",[]).size()!=18 or cfg.get("fill_default_fields",[]).size()!=3: return false
    if not super.attach_quarantine(record,owner): return false
    _c_config=cfg
    return true

func _c_lua_false(v: Variant) -> bool:
    return v==null or (typeof(v)==TYPE_BOOL and not v)

func _c_fill(fb: Dictionary, config: Dictionary, level: int) -> void:
    fb["m_level"]=level
    for pair in _c_config["fill_direct_fields"]:
        var key: String=pair[0]
        var source_key: String=pair[1]
        if config.has(source_key) and config[source_key]!=null: fb[key]=config[source_key]
        else: fb.erase(key)
    fb["power"]=int(floor(float(config["power"])+level*float(config["power_grow"])))
    for pair in _c_config["fill_default_fields"]:
        var key: String=pair[0]
        var source_key: String=pair[1]
        var old: Variant=fb.get(key)
        if _c_lua_false(old) or old==0:
            if config.has(source_key) and config[source_key]!=null: fb[key]=config[source_key]
            else: fb.erase(key)
    if _c_lua_false(fb.get("m_host")): fb["m_host"]=-1

func change_fabao_level(fabao_id: int, new_level: int) -> Dictionary:
    if not _state_ok() or _c_config.is_empty(): return {"ok":false,"reason":"INDEX_NOT_READY"}
    # Restrict this port to positive uint32 values, not a claim of a source cap.
    if new_level<1 or new_level>4294967295: return {"ok":false,"reason":"INVALID_LEVEL"}
    var fb: Dictionary=fabao_by_inst_id(fabao_id)
    if fb.is_empty(): return {"ok":false,"reason":"MISSING_FABAO"}
    var cfg: Dictionary=_c_config["fabaos"].get(str(fb.get("m_fabao_id")),{})
    if cfg.is_empty(): return {"ok":false,"reason":"UNVERIFIED_FABAO_CONFIG"}
    _c_fill(fb,cfg,new_level)
    var host: int=int(fb.get("m_host",-1))
    _journal.append("MULTI_CONFIG_SOURCE_FILLINFO")
    if host>0: return _commit_topology([["Event_Card_Changed",host]])
    return _commit_topology([["Event_FabaoList_Changed",fabao_id]])

func add_fabao_level(fabao_id: int, delta: int) -> Dictionary:
    if not _state_ok(): return {"ok":false,"reason":"INDEX_NOT_READY"}
    var fb: Dictionary=fabao_by_inst_id(fabao_id)
    if fb.is_empty(): return {"ok":false,"reason":"MISSING_FABAO"}
    if delta < -4294967295 or delta > 4294967295: return {"ok":false,"reason":"INVALID_DELTA"}
    return change_fabao_level(fabao_id,int(fb["m_level"])+delta)

func close_quarantine() -> void:
    _c_config.clear()
    super.close_quarantine()
