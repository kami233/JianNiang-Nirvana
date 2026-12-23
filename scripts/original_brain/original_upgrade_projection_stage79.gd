extends RefCounted
# Detached source preview. No inventory ownership, packet send or transaction.
const SOURCE="res://legacy_ui/original_brain/A11J_RESEARCH_SOURCE.json"
const EDGES="res://legacy_ui/original_brain/A11M_UPGRADE_SOURCE.json"
const CAPS: Dictionary={"green":20,"blue":40,"purple":70,"orange":99}
static var rows: Dictionary={}
static var edges: Dictionary={}
func load_source() -> bool:
    if rows.size()==852 and edges.size()==624: return true
    var a: Variant=JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
    var b: Variant=JSON.parse_string(FileAccess.get_file_as_string(EDGES))
    if not a is Dictionary or not b is Dictionary: return false
    rows=a.get("rows",{}); edges=b.get("edges",{})
    return rows.size()==852 and edges.size()==624
func gz(id: int) -> int:
    return int(floor(float(id%1000)/100.0))
func route(id: int) -> Dictionary:
    if not load_source(): return {}
    return edges.get(str(id),{}).duplicate(true)
func config(id: int) -> Dictionary:
    if not load_source(): return {}
    return rows.get(str(id),{}).get("config",{}).duplicate(true)
func _candidates(inv: Array,id: int,exclude: int,minimum: int) -> Array:
    var result: Array=[]
    var seen: Dictionary={}
    for raw in inv:
        if not raw is Dictionary: continue
        var fb: Dictionary=raw.get("fabao",{})
        var iid: int=int(fb.get("m_fabao_inst_id",0))
        var level: int=int(fb.get("m_level",0))
        if iid<=0 or iid==exclude or seen.has(iid) or int(fb.get("m_fabao_id",0))!=id or level<minimum: continue
        var loc: Dictionary=raw.get("location",{})
        if loc.get("where","") not in ["BAG","EQUIPPED"]: continue
        seen[iid]=true
        result.append({"instance_id":iid,"level":level,"host":int(loc.get("card",0)) if loc.get("where")=="EQUIPPED" else 0})
    # Lua sorts descending level; ties unspecified, preserve fixture order for reproducibility.
    result.sort_custom(func(a: Dictionary,b: Dictionary): return int(a["level"])>int(b["level"]))
    return result
func _create_state(id: int,inv: Array,counts: Dictionary) -> int:
    var r: Dictionary=rows.get(str(id),{})
    if r.is_empty(): return 0
    var mats: Array=r["materials"]
    for i in range(mats.size()):
        var m: Dictionary=mats[i]; var typ: int=int(m["type"])
        var iid: int=int(m["item_id"]); var qty: int=int(m["num"])
        if typ==1:
            if _candidates(inv,iid,-1,int(m["item_level"])).size()<qty: return 2
        elif typ==2:
            if int(counts.get(str(iid),0))<qty: return 4 if i==0 else 2
        else: return 0
    return 3
func project(row: Dictionary,inv: Array,counts: Dictionary,player_level: int,money: int) -> Dictionary:
    if player_level<12: return {"ok":false,"reason":"PLAYER_LEVEL_UNQUALIFIED" if player_level<0 else "12级开启"}
    if not load_source(): return {"ok":false,"reason":"SOURCE_CONTRACT_INVALID"}
    var fb: Dictionary=row.get("fabao",{}); var iid: int=int(fb.get("m_fabao_inst_id",0)); var id: int=int(fb.get("m_fabao_id",0))
    var lv: int=int(fb.get("m_level",0)); var now: Dictionary=config(id); var e: Dictionary=route(id)
    if iid<=0 or lv<1 or now.is_empty() or e.is_empty(): return {"ok":false,"reason":"NO_SOURCE_UPGRADE"}
    if not e.get("single_equipment_view",false): return _project_multi(iid,lv,now,e,counts,money)
    var target: Dictionary=config(int(e["target_id"]))
    if target.is_empty() or not CAPS.has(now["color"]) or not CAPS.has(target["color"]): return {"ok":false,"reason":"SOURCE_CONFIG_UNQUALIFIED"}
    var m: Dictionary=e["materials"][0]
    var candidates: Array=_candidates(inv,int(m["item_id"]),iid,1)
    var qty: int=int(m["num"]); var need_lv: int=int(m["item_level"])
    var satisfy: bool=candidates.size()>=qty
    var warning: bool=satisfy and int(candidates[0]["level"])<need_lv
    var equipped: bool=satisfy and int(candidates[0]["host"])>0
    var cost: int=int(e["money"])
    var gate: String="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED"
    if money<0: gate="MONEY_UNQUALIFIED"
    elif money<cost: gate="MONEY_INSUFFICIENT"
    elif not satisfy: gate="MATERIAL_INSUFFICIENT"
    elif warning: gate="MATERIAL_LEVEL_INSUFFICIENT"
    elif equipped: gate="EQUIPPED_MATERIAL_CONFIRMATION_PENDING"
    var old_power: int=int(floor(float(now["power"])+float(now["power_grow"])))
    var new_power: int=int(floor(float(target["power"])+float(target["power_grow"])))
    return {"ok":true,"instance_id":iid,"now":now,"target":target,"edge":e,"level":lv,"now_cap":CAPS[now["color"]],"target_cap":CAPS[target["color"]],"old_power":old_power,"target_power":new_power,"power_delta":new_power-old_power,"money":money,"cost":cost,"material":m,"candidates":candidates,"satisfy":satisfy,"warning":warning,"can_create_material":_create_state(int(m["item_id"]),inv,counts)==3,"gate":gate,"gameplay_authorized":false,"master_blocked":14}

func _project_multi(iid: int,lv: int,now: Dictionary,e: Dictionary,counts: Dictionary,money: int) -> Dictionary:
    var target: Dictionary=config(int(e["target_id"]))
    if target.is_empty() or not CAPS.has(now["color"]) or not CAPS.has(target["color"]): return {"ok":false,"reason":"SOURCE_CONFIG_UNQUALIFIED"}
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A8S_ORIGINAL_ITEM_RECIPE_CONTRACT.json"))
    if not raw is Dictionary or e["materials"].size()!=4: return {"ok":false,"reason":"MULTI_SOURCE_CONTRACT_INVALID"}
    var metadata: Dictionary=raw.get("item_metadata",{})
    var materials: Array=[]
    var satisfy: bool=true
    for m in e["materials"]:
        var id: String=str(int(m["item_id"]))
        var c: Dictionary=metadata.get(id,{})
        if int(m["type"])!=2 or c.is_empty() or int(c.get("c_item_type",-1)) not in [2,16] or c.get("name")!=m.get("name"): return {"ok":false,"reason":"MULTI_SOURCE_ITEM_INVALID","item_id":id}
        # counts is explicitly detached fixture stock, not a real player inventory.
        var owned: int=int(counts.get(id,0))
        if owned<0: return {"ok":false,"reason":"MULTI_STOCK_UNQUALIFIED","item_id":id}
        var mat: Dictionary=m.duplicate(true)
        mat["owned"]=owned; mat["item_config"]=c.duplicate(true); mat["require_level"]=0
        materials.append(mat)
        satisfy=satisfy and owned>=int(m["num"])
    var cost: int=int(e["money"])
    var gate: String="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED"
    if money<0: gate="MONEY_UNQUALIFIED"
    elif money<cost: gate="MONEY_INSUFFICIENT"
    elif not satisfy: gate="MATERIAL_INSUFFICIENT"
    var old_power: int=int(floor(float(now["power"])+float(now["power_grow"])))
    var new_power: int=int(floor(float(target["power"])+float(target["power_grow"])))
    return {"ok":true,"instance_id":iid,"now":now,"target":target,"edge":e,"level":lv,"now_cap":CAPS[now["color"]],"target_cap":CAPS[target["color"]],"old_power":old_power,"target_power":new_power,"power_delta":new_power-old_power,"money":money,"cost":cost,"materials":materials,"multi_material":true,"satisfy":satisfy,"warning":false,"gate":gate,"gameplay_authorized":false,"master_blocked":14}
