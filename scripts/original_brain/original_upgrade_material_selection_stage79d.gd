extends RefCounted
# Source client selection and request projection; no inventory ownership or send.
static func resolve(p: Dictionary, selected: Array) -> Dictionary:
    var result: Dictionary={"ok":false,"gate":"SELECTION_UNQUALIFIED","selected":[],"material_ids":[],"fabao_ids":[],"items":[],"sent":false,"gameplay_authorized":false,"master_blocked":14}
    var own: int=int(p.get("instance_id",0))
    if not p.get("ok",false) or own<=0: return result
    var material_ids: Array=[]; var items: Array=[]; var warning: bool=false; var equipped: bool=false
    var enough: bool=bool(p.get("satisfy",false))
    if p.get("multi_material",false):
        if not selected.is_empty(): return result
        for m in p.get("materials",[]):
            if int(m.get("type",0))!=2 or int(m.get("num",0))<=0: return result
            items.append({"item_id":int(m["item_id"]),"num":int(m["num"])})
    else:
        var m: Dictionary=p.get("material",{})
        var qty: int=int(m.get("num",0)); var need: int=int(m.get("item_level",0))
        if qty<=0 or need<=0 or int(m.get("type",0))!=1: return result
        var candidates: Array=p.get("candidates",[]); var by_id: Dictionary={}
        for c in candidates:
            var id: int=int(c.get("instance_id",0))
            if id<=0 or id==own or by_id.has(id): return result
            by_id[id]=c
        if selected.is_empty():
            for i in range(mini(qty,candidates.size())): material_ids.append(int(candidates[i]["instance_id"]))
        else:
            if p.get("assistant",false) or selected.size()!=qty: return result
            for raw in selected:
                if typeof(raw)!=TYPE_INT: return result
                var id: int=int(raw)
                if not by_id.has(id) or material_ids.has(id): return result
                material_ids.append(id)
        enough=material_ids.size()==qty
        if enough:
            for id in material_ids:
                warning=warning or int(by_id[id]["level"])<need
                equipped=equipped or int(by_id[id]["host"])>0
    var gate: String="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED"
    if int(p.get("money",-1))<0: gate="MONEY_UNQUALIFIED"
    elif int(p["money"])<int(p["cost"]): gate="MONEY_INSUFFICIENT"
    elif not enough: gate="MATERIAL_INSUFFICIENT"
    elif warning: gate="MATERIAL_LEVEL_INSUFFICIENT"
    elif equipped: gate="EQUIPPED_MATERIAL_CONFIRMATION_PENDING"
    var ids: Array=material_ids.duplicate(); ids.append(own)
    result.merge({"ok":true,"gate":gate,"selected":selected.duplicate(),"material_ids":material_ids,"fabao_ids":ids,"items":items,"recipe_id":int(p["edge"]["recipe_id"]),"warning":warning,"equipped_material":equipped,"satisfy":enough,"equip_destination":"UNQUALIFIED_NOT_SERIALIZED"},true)
    return result
