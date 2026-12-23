extends "res://scripts/original_brain/original_upgrade_projection_stage79.gd"
# Separate branch: original shared upgrade page, assistant-specific Lua overrides.
const ASSISTANT_SOURCE="res://legacy_ui/original_brain/A11M2_ASSISTANT_UPGRADE_SOURCE.json"
var contract: Dictionary={}
func assistant_source() -> bool:
    if not contract.is_empty(): return true
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(ASSISTANT_SOURCE))
    if not raw is Dictionary or raw.get("configs",{}).size()!=186 or raw.get("edges",{}).size()!=174: return false
    contract=raw
    return true
func _normalized(inv: Array) -> Array:
    var result: Array=[]
    for r in inv:
        if not r is Dictionary: continue
        var copy: Dictionary=r.duplicate(true)
        var f: Dictionary=copy.get("fabao",{})
        var iid: int=int(copy.get("instance_id",f.get("m_fabao_inst_id",0)))
        if iid<=0 or int(f.get("m_fabao_inst_id",iid))!=iid: continue
        f["m_fabao_inst_id"]=iid; copy["fabao"]=f
        result.append(copy)
    return result
func project(row: Dictionary,inv: Array,counts: Dictionary,player_level: int,money: int) -> Dictionary:
    if player_level<12: return {"ok":false,"reason":"PLAYER_LEVEL_UNQUALIFIED" if player_level<0 else "12级开启"}
    if not assistant_source() or not load_source(): return {"ok":false,"reason":"SOURCE_CONTRACT_INVALID"}
    var normalized: Array=_normalized([row])
    if normalized.is_empty(): return {"ok":false,"reason":"INVALID_INSTANCE"}
    var f: Dictionary=normalized[0]["fabao"]
    var iid: int=int(f["m_fabao_inst_id"]); var id: int=int(f.get("m_fabao_id",0)); var lv: int=int(f.get("m_level",0))
    var now: Dictionary=contract["configs"].get(str(id),{}); var e: Dictionary=contract["edges"].get(str(id),{})
    if lv!=1 or now.is_empty() or e.is_empty(): return {"ok":false,"reason":"NO_SOURCE_ASSISTANT_UPGRADE"}
    var target: Dictionary=contract["configs"].get(str(int(e["target_id"])),{})
    if target.is_empty(): return {"ok":false,"reason":"TARGET_MISSING"}
    var m: Dictionary=e["materials"][0].duplicate(true)
    var typ: int=int(m["type"]); var itemid: int=int(m["item_id"]); var qty: int=int(m["num"])
    var candidates: Array=[]; var satisfy: bool=false; var equipped: bool=false; var warning: bool=false; var can_create: bool=false
    var material_cfg: Dictionary={}
    if typ==1:
        material_cfg=contract["configs"].get(str(itemid),{})
        if material_cfg.is_empty(): return {"ok":false,"reason":"MATERIAL_CONFIG_MISSING"}
        candidates=_candidates(_normalized(inv),itemid,iid,1)
        satisfy=candidates.size()>=qty
        # Lua walks the first required candidates in descending level order.
        if satisfy:
            for i in range(qty):
                warning=warning or int(candidates[i]["level"])<int(m["item_level"])
                equipped=equipped or int(candidates[i]["host"])>0
        can_create=_create_state(itemid,_normalized(inv),counts)==3
    elif typ==2:
        var stock: int=int(counts.get(str(itemid),0))
        if stock<0: return {"ok":false,"reason":"STOCK_UNQUALIFIED"}
        m["owned"]=stock; m["require_level"]=0; satisfy=stock>=qty
    else: return {"ok":false,"reason":"MATERIAL_TYPE_UNQUALIFIED"}
    var cost: int=int(e["money"]); var gate: String="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED"
    if money<0: gate="MONEY_UNQUALIFIED"
    elif money<cost: gate="MONEY_INSUFFICIENT"
    elif not satisfy: gate="MATERIAL_INSUFFICIENT"
    elif warning: gate="MATERIAL_LEVEL_INSUFFICIENT"
    elif equipped: gate="EQUIPPED_MATERIAL_CONFIRMATION_PENDING"
    return {"ok":true,"assistant":true,"instance_id":iid,"now":now,"target":target,"edge":e,"level":lv,"now_cap":1,"target_cap":1,"old_power":float(now["stat_value"]),"target_power":float(target["stat_value"]),"power_delta":float(target["stat_value"])-float(now["stat_value"]),"money":money,"cost":cost,"material":m,"materials":[m],"material_config":material_cfg,"multi_material":typ==2,"candidates":candidates,"satisfy":satisfy,"warning":warning,"can_create_material":can_create,"gate":gate,"gameplay_authorized":false,"master_blocked":14}
