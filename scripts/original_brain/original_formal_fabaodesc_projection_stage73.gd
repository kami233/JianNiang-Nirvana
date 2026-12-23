extends RefCounted
# Lua capture-only oracle; actual instance power and props come from the live local index.
const Catalog=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const ORACLE="res://legacy_ui/original_brain/A11G_FABAODESC_ORACLE.json"
static var _oracle: Dictionary={}
func _data() -> Dictionary:
    if _oracle.is_empty():
        var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(ORACLE))
        if raw is Dictionary and raw.get("rows",{}).size()==1816 and raw.get("props",{}).size()==276:
            _oracle=raw
    return _oracle
func _fail(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"gameplay_authorized":false,"master_blocked":14}
func project_config(id: int, level: int=1, enchant: int=0, overrides: Dictionary={}) -> Dictionary:
    var cfg: Dictionary=Catalog.new().call("config","Fabaos",id)
    if cfg.is_empty() or level<1 or enchant<0 or enchant>6: return _fail("CONFIG_OR_LEVEL_INVALID")
    if cfg.get("element_type") in ["xb","yb","tb"]: return _fail("ASSISTANT_DESC_SEPARATE")
    var oracle: Dictionary=_data()
    var info: Dictionary=oracle.get("rows",{}).get(str(id),{}).duplicate(true)
    if info.is_empty(): return _fail("SOURCE_DETAIL_CAPTURE_UNAVAILABLE")
    var props: Array=[]
    for k in range(1,4):
        var key: String="enchant_prop_id%d"%k
        var pid: int=int(overrides.get(key,cfg.get(key,0)))
        var row: Dictionary=oracle.get("props",{}).get(str(pid),{}).get(str(enchant),{})
        if row.is_empty(): return _fail("SOURCE_ENCHANT_PROP_UNAVAILABLE")
        props.append(row.duplicate(true))
    var power: int=int(floor(float(cfg["power"])+float(cfg["power_grow"])*level))
    return {"ok":true,"mode":"CONFIG_PREVIEW","instance_id":0,"fabao_id":id,"level":level,"power":power,"enchant":enchant,"props":props,"info":info,"config":cfg,"gameplay_authorized":false,"master_blocked":14}
func project_instance(assets: RefCounted, iid: int) -> Dictionary:
    if assets==null or iid<=0: return _fail("INSTANCE_INVALID")
    var row: Dictionary=assets.call("equipment",iid)
    if not row.get("ok",false): return _fail("INSTANCE_NOT_FOUND")
    var fb: Dictionary=row["fabao"]
    var overrides: Dictionary={}
    for k in range(1,4):
        var key: String="enchant_prop_id%d"%k
        if not fb.has("m_"+key): return _fail("INSTANCE_ENCHANT_PROP_UNKNOWN")
        overrides[key]=fb["m_"+key]
    if not fb.has("power") or not fb.has("m_enchant_level"): return _fail("INSTANCE_FILLINFO_UNKNOWN")
    var d: Dictionary=project_config(int(fb["m_fabao_id"]),int(fb["m_level"]),int(fb["m_enchant_level"]),overrides)
    if not d.get("ok",false): return d
    d["mode"]="OWNED_INSTANCE"; d["instance_id"]=iid; d["power"]=int(fb["power"]); d["location"]=row["location"].duplicate(true)
    return d
