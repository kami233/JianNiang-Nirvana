extends RefCounted
# Source table projection only. Never owns inventory, consumes money, or creates gear.
const PATH = "res://legacy_ui/original_brain/A11J_RESEARCH_SOURCE.json"
var data: Dictionary = {}
func load_source() -> bool:
    var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
    if not raw is Dictionary: return false
    data = raw
    return data.get("rows",{}).size()==852 and int(data.get("default_count",0))==48 and int(data.get("gate_level",0))==7
func recipe(id: int) -> Dictionary:
    var row: Dictionary=data.get("rows",{}).get(str(id),{})
    return row.duplicate(true)
func state(id: int, quantities: Dictionary, qualified: bool) -> int:
    var row: Dictionary=recipe(id)
    if row.is_empty() or row.get("materials",[]).is_empty(): return 0
    if not qualified: return -2 # explicit unknown, never pretend missing blueprint
    for m in row["materials"]:
        var key: String=str(int(m["item_id"]))
        # GetItemsByIdAndLevel: item quantity ignores level; card/equipment counts
        # are supplied as prequalified counts for that exact minimum level.
        if int(m["type"])<=1: key+=":"+str(int(m["item_level"]))
        if int(quantities.get(key,0))<int(m["num"]):
            return 4 if int(m["type"])>1 and int(m["position"])==1 else 2
    return 3
func weight(cfg: Dictionary, st: int, filter_type: Variant, guide_visible: bool=false) -> int:
    var w: int=int({"orange":5,"purple":50,"blue":100,"green":200,"white":300}.get(cfg.get("color"),0))
    if st==3: w+=1000
    elif st==4: w-=1000
    if filter_type is String and cfg.get("element_type")==filter_type: w+=10000
    if int(cfg.get("id",0))==221112001 and guide_visible: w+=1000000
    return w
func rows(filter_type: Variant, quantities: Dictionary, qualified: bool) -> Array:
    var result: Array=[]
    for key in data.get("rows",{}):
        var recipe_row: Dictionary=data["rows"][key]
        if int(recipe_row["show"])!=1: continue
        var cfg: Dictionary=recipe_row["config"]
        var elem: String=str(cfg["element_type"])
        if elem in ["xb","yb","tb"]: continue
        if filter_type is String and elem!=filter_type: continue
        var id: int=int(key)
        var st: int=state(id,quantities,qualified)
        var fb: Dictionary=cfg.duplicate(true)
        fb["m_fabao_id"]=id
        fb["m_level"]=1
        fb["m_enchant_level"]=0
        fb["power"]=int(floor(float(cfg["power"])+float(cfg["power_grow"])))
        result.append({"instance_id":id,"fabao":fb,"config":cfg.duplicate(true),"host_name":"","host_color":"","location":{"where":"SOURCE_CONFIG_ONLY"},"research_state":st,"weight":weight(cfg,st,filter_type)})
    # Original Lua equal-weight order is unspecified. Deterministic preview tie only.
    result.sort_custom(func(a: Dictionary,b: Dictionary): return a["weight"]>b["weight"] if a["weight"]!=b["weight"] else int(a["instance_id"])<int(b["instance_id"]))
    return result
func preview(id: int, quantities: Dictionary, qualified: bool) -> Dictionary:
    var row: Dictionary=recipe(id)
    if row.is_empty(): return {}
    row["state"]=state(id,quantities,qualified)
    row["scope"]="SOURCE_RECIPE_REQUIREMENTS_ONLY"
    row["transaction_authorized"]=false
    # UIFabaoCreate displayed quantities use minimum level 1, not recipe_level.
    for m in row["materials"]:
        var key: String=str(int(m["item_id"]))
        if int(m["type"])<=1: key+=":1"
        m["display_owned"]=int(quantities.get(key,0)) if qualified else null
    return row
