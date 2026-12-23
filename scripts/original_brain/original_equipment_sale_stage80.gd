extends RefCounted
# Detached projection. No owner mutation, packet send or server callback.
var contract: Dictionary={}
func load_source() -> bool:
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A11N_SALE_SOURCE.json"))
    if not raw is Dictionary: return false
    contract=raw
    var tables: Dictionary=contract.get("prices",{})
    if tables.size()!=4: return false
    for col in ["green","blue","purple","orange"]:
        if not tables.has(col) or tables[col].size()!=101: return false
        for lv in range(101):
            if not tables[col].has(str(lv)): return false
    return int(contract.get("level_gate",-1))==5 and not tables.has("white")
func eligible(row: Dictionary, assistant: bool=false) -> bool:
    var fb: Dictionary=row.get("fabao",{}); var loc: Dictionary=row.get("location",{})
    return loc.get("where","")=="BAG" and int(fb.get("m_host",-1))<=0 and str(fb.get("element_type","")) in (["xb","yb","tb"] if assistant else ["jp","fj","gr","yl","hd","dd"]) and int(row.get("instance_id",0))>0 and int(fb.get("m_fabao_inst_id",0))==int(row["instance_id"])
func price(row: Dictionary) -> int:
    var fb: Dictionary=row.get("fabao",{})
    return int(contract.get("prices",{}).get(str(fb.get("color","")),{}).get(str(int(fb.get("m_level",-1))),-1))
# Original Lua uses numeric 0 for ALL and string element codes otherwise.
# GDScript cannot compare these unlike operands. Match the certified A11F guard.
func _is_all(filter_type: Variant) -> bool:
    return typeof(filter_type)==TYPE_INT and int(filter_type)==0
func _matches_element(fb: Dictionary,filter_type: Variant) -> bool:
    return filter_type is String and str(fb.get("element_type",""))==filter_type
func weight(row: Dictionary,filter_type: Variant) -> float:
    var fb: Dictionary=row["fabao"]
    return float(contract["quality_weight"].get(str(fb.get("color","")),0))+float(fb["m_fabao_id"])*0.000001+float(fb["m_level"])*0.001-(10000.0 if _matches_element(fb,filter_type) else 0.0)
func rows(inv: Array,filter_type: Variant) -> Array:
    var out: Array=[]
    for row in inv:
        if eligible(row) and (_is_all(filter_type) or _matches_element(row["fabao"],filter_type)):
            var r: Dictionary=row.duplicate(true); r["weight"]=weight(r,filter_type); out.append(r)
    out.sort_custom(func(a: Dictionary,b: Dictionary): return a["weight"]<b["weight"] if a["weight"]!=b["weight"] else int(a["instance_id"])<int(b["instance_id"]))
    return out
func screen(visible_rows: Array,colors: Array,assistant: bool=false) -> Array:
    var out: Array=[]
    for row in visible_rows:
        var col: String=str(row["fabao"]["color"])
        var iid: int=int(row["instance_id"])
        if eligible(row,assistant) and col in ["white","green","blue"] and colors.has(col) and not out.has(iid): out.append(iid)
    return out
func quote(inv: Array,ids: Array,assistant: bool=false) -> Dictionary:
    var out: Dictionary={"ok":true,"money":0,"high_quality":false,"ids":ids.duplicate(),"reason":"EMPTY_SELECTION" if ids.is_empty() else "QUOTE_ONLY","sent":false,"gameplay_authorized":false,"master_blocked":14}
    var seen: Array=[]
    for raw in ids:
        if typeof(raw)!=TYPE_INT or int(raw)<=0 or seen.has(raw): out["ok"]=false; out["reason"]="INVALID_OR_DUPLICATE_ID"; return out
        seen.append(raw)
        var matches: Array=inv.filter(func(r: Dictionary): return int(r.get("instance_id",0))==int(raw))
        if matches.size()!=1 or not eligible(matches[0],assistant): out["ok"]=false; out["reason"]="STALE_OR_EQUIPPED_ID"; return out
        var row: Dictionary=matches[0]; var value: int=price(row)
        if value<0: out["ok"]=false; out["reason"]="SOURCE_PRICE_MISSING"; return out
        out["money"]+=value
        if row["fabao"]["color"] in ["blue","purple","orange"]: out["high_quality"]=true
    if not ids.is_empty(): out["packet_preview"]={"code":1065,"dest":122,"m_fabao_inst_ids":ids.duplicate()}
    return out
