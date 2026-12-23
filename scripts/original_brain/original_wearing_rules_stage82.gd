extends RefCounted
# A11O2: source-backed read-only decisions. No state owner, session, or sender.
const COLORS={"orange":2000,"purple":1500,"blue":1000,"green":500,"white":100}
const ASSISTANTS=["xb","yb","tb"]
const TYPES=["jp","fj","gr","yl","hd","dd","xb","yb","tb"]

static func initial_id(n: int) -> int:
    return n-int(floor(float(n%100000000)/10000000.0))*10000000-int(floor(float(n%1000)/100.0))*100

static func weight(e: Dictionary, filter_type: Variant, main_mode: bool) -> float:
    var result: float=float(COLORS.get(str(e["color"]),0))
    if int(e["m_host"])>0: result-=50000.0 if main_mode else 50.0
    if filter_type is String and str(e["skill"])==filter_type: result+=10000.0
    return result+int(e["m_level"])*0.01+int(e["m_fabao_id"])*0.000001

static func candidates(rows: Array, filter_type: Variant, current: int, main_mode: bool) -> Array:
    var all_types: bool=typeof(filter_type)==TYPE_INT and int(filter_type)==0
    if not all_types and not (filter_type is String and filter_type in TYPES): return []
    var result: Array=[]
    for e in rows:
        if int(e["m_fabao_inst_id"])==current: continue
        if not all_types and str(e["element_type"])!=filter_type: continue
        var copy: Dictionary=e.duplicate(true); copy["sort_value"]=weight(e,filter_type,main_mode); result.append(copy)
    # Lua tie order is unspecified. Preserve input order for exact ties in this adapter.
    for i in range(1,result.size()):
        var j: int=i
        while j>0 and float(result[j]["sort_value"])>float(result[j-1]["sort_value"]):
            var temp: Dictionary=result[j]; result[j]=result[j-1]; result[j-1]=temp; j-=1
    return result

static func route(row: Dictionary, slot: int, rows: Array, main_mode: bool, known: bool) -> String:
    if not unlocked(row,slot): return "LOCKED_OR_UNKNOWN_SLOT"
    if row["gear"].has(slot): return "WEARING_LIST"
    if not known: return "INVENTORY_UNKNOWN"
    var kind: String=str(row["slots"][slot]["type"])
    if main_mode and kind in ASSISTANTS: return "WEARING_LIST"
    for e in rows:
        if str(e["element_type"])==kind and (main_mode or int(e["m_host"])<=0): return "WEARING_LIST"
    return "RESEARCH_LIST"

static func unlocked(row: Dictionary, slot: int) -> bool:
    return not row.is_empty() and slot>=0 and slot<row["slots"].size() and int(row["level"])>=int(row["slots"][slot]["level_req"])

static func blocked(reason: String) -> Dictionary:
    return {"status":reason,"gameplay_authorized":false,"packet":{},"session_started":false}

static func packet(code: int, values: Dictionary) -> Dictionary:
    return {"status":"PREVIEW_ONLY","gameplay_authorized":false,"session_started":false,"code":code,"dest":122,"packet":values.duplicate(true)}

static func equip_packet(card: int, slot: int, eid: int, host: int) -> Dictionary:
    return packet(1056,{"m_card_inst_id":card,"m_fabao_inst_id":eid,"m_from_card_inst_id":maxi(host,0),"m_from_card":host>0,"m_slot_idx":slot})

static func equip(row: Dictionary, slot: int, e: Dictionary) -> Dictionary:
    if not unlocked(row,slot) or e.is_empty(): return blocked("LOCKED_OR_UNKNOWN_SLOT")
    var eid: int=int(e["m_fabao_inst_id"]); var family: int=initial_id(int(e["m_fabao_id"]))
    var current: Dictionary=row["gear"].get(slot,{})
    if int(current.get("instance_id",-1))==eid: return blocked("CURRENT_INSTANCE_EXCLUDED")
    var has_family: bool=false; var has_instance: bool=false
    for g in row["gear"].values():
        has_family=has_family or initial_id(int(g["config"]["id"]))==family
        has_instance=has_instance or int(g["instance_id"])==eid
    var replacement: bool=not current.is_empty() and initial_id(int(current["config"]["id"]))==family
    if has_family and not replacement and not has_instance: return blocked("无法穿戴相同装备")
    # UIFabaoList permits 'all' filter; no invented type restriction for list equip.
    return equip_packet(int(row["iid"]),slot,eid,int(e["m_host"]))

static func drag(row: Dictionary, source: int, target: int, delta: Vector2) -> Dictionary:
    if absf(delta.x)<10 and absf(delta.y)<10: return blocked("TAP_THRESHOLD")
    if not unlocked(row,source) or not unlocked(row,target) or source==target: return blocked("RESTORE_SOURCE")
    if str(row["slots"][source]["type"])!=str(row["slots"][target]["type"]): return blocked("RESTORE_SOURCE")
    var e: Dictionary=row["gear"].get(source,{})
    if e.is_empty(): return blocked("RESTORE_SOURCE")
    return equip_packet(int(row["iid"]),target,int(e["instance_id"]),int(row["iid"]))

static func unequip(row: Dictionary, slot: int) -> Dictionary:
    if not unlocked(row,slot) or not row["gear"].has(slot): return blocked("NO_EQUIPMENT")
    return packet(1057,{"m_card_inst_id":int(row["iid"]),"m_slot_idx":slot})

static func unequip_all(row: Dictionary, confirmed: bool) -> Dictionary:
    if row.is_empty() or row["gear"].is_empty(): return blocked("NO_EQUIPMENT")
    if not confirmed: return blocked("是否卸下所有装备？")
    return packet(1077,{"m_card_inst_id":int(row["iid"])})
