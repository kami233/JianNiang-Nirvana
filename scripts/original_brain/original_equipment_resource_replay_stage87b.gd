extends "res://scripts/original_brain/original_equipment_state_replay_stage87.gd"
# Isolated combined state replay. No actual receiver, sender, UI or player save.
const RESOURCE_SCOPE="ISOLATED_EQUIPMENT_RESOURCE_REPLAY_V1"
const DevelopPreviewScript=preload("res://scripts/original_brain/original_formal_develop_preview_stage77.gd")
const SalePort=preload("res://scripts/original_brain/original_equipment_sale_stage80.gd")
const MATERIAL_XP={7011:10,7012:100,7013:500,7014:10000}
const WIRE_OWNER=["m_from_card","m_card_inst_id","m_fabao_inst_id"]
func _base_doc(snap: Dictionary,ops: Array=[]) -> Dictionary:
    return {"version":1,"scope":SCOPE,"snapshot":snap,"responses":ops}
func _find_raw(snap: Dictionary,iid: int) -> Dictionary:
    for g in snap["m_fabao_set"]["m_fabaos"]:
        if int(g["m_fabao_inst_id"])==iid: return {"gear":g,"host":0}
    for c in snap["m_card_set"]["m_cards"]:
        for sl in c["m_slots"]:
            if int(sl["m_fabao"]["m_fabao_inst_id"])==iid: return {"gear":sl["m_fabao"],"host":int(c["m_card_inst_id"])}
    return {}
func _move(snap: Dictionary,op: Dictionary) -> Dictionary:
    var local_op: Dictionary=op.duplicate(true)
    local_op["seq"]=1
    var result: Dictionary=super.replay(_base_doc(snap,[local_op]))
    if not result.get("ok",false): return result
    var gears: Dictionary={}
    var cards: Dictionary={}
    for g in snap["m_fabao_set"]["m_fabaos"]: gears[int(g["m_fabao_inst_id"])]=g
    for c in snap["m_card_set"]["m_cards"]:
        cards[int(c["m_card_inst_id"])]=c
        for sl in c["m_slots"]: gears[int(sl["m_fabao"]["m_fabao_inst_id"])]=sl["m_fabao"]
        c["m_slots"]=[]
    snap["m_fabao_set"]["m_fabaos"]=[]
    for row in result["rows"]:
        var iid: int=int(row["fabao"]["m_fabao_inst_id"])
        var loc: Dictionary=row["location"]
        if loc["where"]=="BAG": snap["m_fabao_set"]["m_fabaos"].append(gears[iid])
        else: cards[int(loc["card"])]["m_slots"].append({"m_slot_idx":int(loc["slot"]),"m_fabao":gears[iid]})
    return {"ok":true}
func _owned(snap: Dictionary,p: Dictionary) -> Dictionary:
    if not _uint(p.get("m_fabao_inst_id"),1) or not _uint(p.get("m_card_inst_id")) or typeof(p.get("m_from_card"))!=TYPE_BOOL: return {}
    var found: Dictionary=_find_raw(snap,int(p["m_fabao_inst_id"]))
    if found.is_empty() or found["host"]!=int(p["m_card_inst_id"]) or p["m_from_card"]!=(found["host"]>0): return {}
    var cat: RefCounted=Catalog.new()
    var cfg: Dictionary=cat.call("config","Fabaos",int(found["gear"]["m_fabao_id"]))
    if not cfg.get("element_type") in ["jp","fj","gr","yl","hd","dd"]: return {}
    return found["gear"]
func _stock(snap: Dictionary) -> Dictionary:
    var out: Dictionary={}
    for row in snap["m_other_item_set"]["m_items"]: out[int(row["m_item_id"])]=int(row["m_quantity"])
    return out
func _debit_items(snap: Dictionary,spend: Dictionary) -> void:
    var kept: Array=[]
    for row in snap["m_other_item_set"]["m_items"]:
        var iid: int=int(row["m_item_id"])
        var left: int=int(row["m_quantity"])-int(spend.get(iid,0))
        if left>0: kept.append({"m_item_id":iid,"m_quantity":left})
    snap["m_other_item_set"]["m_items"]=kept
func _resource(snap: Dictionary,op: Dictionary,preview: RefCounted) -> Dictionary:
    var code: int=int(op["request_code"])
    var p: Variant=op.get("packet")
    var ret: Variant=op.get("result")
    var fields: Array=WIRE_OWNER.duplicate()
    match code:
        1058: fields.append("m_IsAuto")
        1450: fields.append("m_materials")
        1451: fields.append_array(["m_lock_prop_idx1","m_lock_prop_idx2"])
    if not _shape(p,fields): return _deny("RESOURCE_WIRE_SCHEMA")
    var g: Dictionary=_owned(snap,p)
    if g.is_empty(): return _deny("RESOURCE_OWNER_OR_CATEGORY")
    if code==1058:
        if op.has("context") or op["response_code"]!=9002005 or typeof(p["m_IsAuto"])!=TYPE_BOOL or not _shape(ret,["m_cost_money","m_level_add"]): return _deny("ENHANCE_RESPONSE_SCHEMA")
        if not _uint(ret["m_cost_money"]) or not ret["m_level_add"] is Array or ret["m_level_add"].is_empty() or ret["m_level_add"].size()>255: return _deny("ENHANCE_RESPONSE_VALUE")
        var level: int=int(g["m_level"])
        for delta in ret["m_level_add"]:
            if not _uint(delta,0,255): return _deny("ENHANCE_LEVEL_DELTA")
            level+=int(delta)
        if level>255 or int(ret["m_cost_money"])>int(snap["m_money"]): return _deny("ENHANCE_BALANCE_OR_RANGE")
        g["m_level"]=level
        snap["m_money"]=int(snap["m_money"])-int(ret["m_cost_money"])
        return {"ok":true}
    if not g.has("m_enchant_level") or not g.has("m_enchant_exp"): return _deny("DEVELOP_STATE_UNKNOWN")
    var old_level: int=int(g["m_enchant_level"])
    var old_exp: int=int(g["m_enchant_exp"])
    if old_level>6 or old_exp>=int(preview.call("required_exp",old_level)): return _deny("DEVELOP_STATE_RANGE")
    for i in range(1,4):
        var key: String="m_enchant_prop_id"+str(i)
        if not g.has(key) or (preview.call("property",int(g[key]),old_level) as Dictionary).is_empty(): return _deny("DEVELOP_PROPERTY_UNKNOWN")
    if code==1450:
        if op["response_code"]!=9003530 or not _shape(ret,["m_final_exp","m_final_level"]) or not _shape(op.get("context"),["m_cost","m_old_enchant_level"]): return _deny("DEVELOP_RESPONSE_SCHEMA")
        if old_level>=6 or not _uint(ret["m_final_exp"]) or not _uint(ret["m_final_level"],old_level,6) or not _uint(op["context"]["m_cost"]) or not _uint(op["context"]["m_old_enchant_level"],old_level,old_level): return _deny("DEVELOP_RESPONSE_RANGE")
        if not p["m_materials"] is Array or p["m_materials"].is_empty() or p["m_materials"].size()>4: return _deny("DEVELOP_MATERIAL_SCHEMA")
        var stock: Dictionary=_stock(snap)
        var spend: Dictionary={}
        var gain: int=0
        for mat in p["m_materials"]:
            if not _shape(mat,["m_item_id","m_quantity"]) or not _uint(mat["m_item_id"],7011,7014) or not _uint(mat["m_quantity"]): return _deny("DEVELOP_MATERIAL_VALUE")
            var iid: int=int(mat["m_item_id"])
            var qty: int=int(mat["m_quantity"])
            if spend.has(iid) or qty>int(stock.get(iid,0)): return _deny("DEVELOP_STOCK_OR_DUPLICATE")
            spend[iid]=qty
            gain+=qty*int(MATERIAL_XP[iid])
        if gain<=0 or gain!=int(op["context"]["m_cost"]) or gain>int(snap["m_money"]): return _deny("DEVELOP_COST_OR_BALANCE")
        var projected: Dictionary=preview.call("preview_exp",old_level,old_exp,gain)
        if projected.is_empty() or int(projected["level"])!=int(ret["m_final_level"]) or int(projected["exp"])!=int(ret["m_final_exp"]): return _deny("DEVELOP_RESULT_DISAGREES_WITH_SOURCE_PREVIEW")
        _debit_items(snap,spend)
        snap["m_money"]=int(snap["m_money"])-gain
        g["m_enchant_level"]=int(ret["m_final_level"])
        g["m_enchant_exp"]=int(ret["m_final_exp"])
        return {"ok":true}
    if code==1451:
        if op.has("context") or op["response_code"]!=9003531 or old_level==0 or not _shape(ret,["m_prop_id1","m_prop_id2","m_prop_id3","m_cost"]): return _deny("RESET_RESPONSE_SCHEMA")
        var locks: Array=[]
        for k in ["m_lock_prop_idx1","m_lock_prop_idx2"]:
            var raw: Variant=p[k]
            if (typeof(raw)==TYPE_INT or typeof(raw)==TYPE_FLOAT) and float(raw)==-1.0: continue
            if not _uint(raw,0,2) or locks.has(int(raw)): return _deny("RESET_LOCK_INVALID")
            locks.append(int(raw))
        if not _uint(ret["m_cost"]) or int(ret["m_cost"])>int(snap["m_gold"]): return _deny("RESET_BALANCE")
        for i in range(3):
            var pid: Variant=ret["m_prop_id"+str(i+1)]
            if not _uint(pid,0,65535) or (preview.call("property",int(pid),old_level) as Dictionary).is_empty(): return _deny("RESET_PROPERTY_UNKNOWN")
            if locks.has(i) and int(pid)!=int(g["m_enchant_prop_id"+str(i+1)]): return _deny("RESET_LOCKED_PROPERTY_CHANGED")
        for i in range(1,4): g["m_enchant_prop_id"+str(i)]=int(ret["m_prop_id"+str(i)])
        snap["m_gold"]=int(snap["m_gold"])-int(ret["m_cost"])
        return {"ok":true}
    return _deny("RESOURCE_UNSUPPORTED")
# O8D: sale is the one intentional removal operation. Rebuild the existing
# owner graph after deleting only the sealed bag instances. Source price port
# is the same hash-protected table used by the formal sale page.
func _sale_resource(snap: Dictionary,op: Dictionary,previous: Dictionary) -> Dictionary:
    if op.get("response_code")!=1 or op.has("result") or op.has("context") or not _shape(op.get("packet"),["m_fabao_inst_ids"]): return _deny("SALE_SCHEMA")
    var raw: Variant=op["packet"]["m_fabao_inst_ids"]
    if not raw is Array or raw.is_empty() or raw.size()>65535: return _deny("SALE_COUNT")
    var ids: Array=[]
    for value in raw:
        if not _uint(value,1) or ids.has(int(value)): return _deny("SALE_ID_INVALID_OR_DUPLICATE")
        ids.append(int(value))
    var rows: Array=[]
    for old in previous["rows"]:
        var row: Dictionary=old.duplicate(true)
        row["instance_id"]=int(row["fabao"]["m_fabao_inst_id"])
        if ids.has(row["instance_id"]):
            var cfg: Dictionary=Catalog.new().call("config","Fabaos",int(row["fabao"]["m_fabao_id"]))
            if not _uint(row["fabao"]["m_level"],1,int(cfg.get("lvlimit",0))): return _deny("SALE_SOURCE_LEVEL_CAP")
        rows.append(row)
    var sale: RefCounted=SalePort.new()
    if not sale.call("load_source"): return _deny("SALE_SOURCE_UNAVAILABLE")
    var q: Dictionary=sale.call("quote",rows,ids,false)
    # SCAssistant uses the same 1065 request and source price table. A batch
    # must belong entirely to one original page family; never allow mixed sale.
    if not q.get("ok",false): q=sale.call("quote",rows,ids,true)
    if not q.get("ok",false) or not _uint(q.get("money")): return _deny("SALE_QUOTE_REJECTED")
    var money: int=int(snap["m_money"])+int(q["money"])
    if not _uint(money): return _deny("SALE_BALANCE_RANGE")
    var kept: Array=[]
    var removed: Array=[]
    for gear in snap["m_fabao_set"]["m_fabaos"]:
        var iid: int=int(gear["m_fabao_inst_id"])
        if ids.has(iid): removed.append(iid)
        else: kept.append(gear)
    if removed.size()!=ids.size(): return _deny("SALE_BAG_OWNERSHIP")
    snap["m_fabao_set"]["m_fabaos"]=kept
    snap["m_money"]=money
    return {"ok":true}
# O8EB: four source-verified recipes only. Non-primary equipped inputs,
# card materials, arbitrary gain types and recipe unlock state remain fenced.
const MAKE_RECIPES={
    1221111001:{"target":221111001,"money":5000,"items":{421111001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1221111101:{"target":221111101,"money":5000,"items":{},"material_cfg":221111001,"material_level":20,"material_count":2,"upgrade":true},
    1221112001:{"target":221112001,"money":5000,"items":{421112001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1221112101:{"target":221112101,"money":5000,"items":{},"material_cfg":221112001,"material_level":20,"material_count":2,"upgrade":true},
    1221121001:{"target":221121001,"money":5000,"items":{421121001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1221121101:{"target":221121101,"money":5000,"items":{},"material_cfg":221121001,"material_level":20,"material_count":2,"upgrade":true},
    1221122001:{"target":221122001,"money":5000,"items":{421122001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1221122101:{"target":221122101,"money":5000,"items":{},"material_cfg":221122001,"material_level":20,"material_count":2,"upgrade":true},
    1221131001:{"target":221131001,"money":5000,"items":{421131001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1221131101:{"target":221131101,"money":5000,"items":{},"material_cfg":221131001,"material_level":20,"material_count":2,"upgrade":true},
    1221132001:{"target":221132001,"money":5000,"items":{421132001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1221132101:{"target":221132101,"money":5000,"items":{},"material_cfg":221132001,"material_level":20,"material_count":2,"upgrade":true},
    1221141001:{"target":221141001,"money":5000,"items":{421141001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1221141101:{"target":221141101,"money":5000,"items":{},"material_cfg":221141001,"material_level":20,"material_count":2,"upgrade":true},
    1221142001:{"target":221142001,"money":5000,"items":{421142001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1221142101:{"target":221142101,"money":5000,"items":{},"material_cfg":221142001,"material_level":20,"material_count":2,"upgrade":true},
    1221161001:{"target":221161001,"money":5000,"items":{421161001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1221161101:{"target":221161101,"money":5000,"items":{},"material_cfg":221161001,"material_level":20,"material_count":2,"upgrade":true},
    1221162001:{"target":221162001,"money":5000,"items":{421162001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1221162101:{"target":221162101,"money":5000,"items":{},"material_cfg":221162001,"material_level":20,"material_count":2,"upgrade":true},
    1222211001:{"target":222211001,"money":5000,"items":{422211001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1222211101:{"target":222211101,"money":5000,"items":{},"material_cfg":222211001,"material_level":20,"material_count":2,"upgrade":true},
    1222212001:{"target":222212001,"money":5000,"items":{422212001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1222212101:{"target":222212101,"money":5000,"items":{},"material_cfg":222212001,"material_level":20,"material_count":2,"upgrade":true},
    1222241001:{"target":222241001,"money":5000,"items":{422241001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1222241101:{"target":222241101,"money":5000,"items":{},"material_cfg":222241001,"material_level":20,"material_count":2,"upgrade":true},
    1222242001:{"target":222242001,"money":5000,"items":{422242001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1222242101:{"target":222242101,"money":5000,"items":{},"material_cfg":222242001,"material_level":20,"material_count":2,"upgrade":true},
    1222251001:{"target":222251001,"money":5000,"items":{422251001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1222251101:{"target":222251101,"money":5000,"items":{},"material_cfg":222251001,"material_level":20,"material_count":2,"upgrade":true},
    1222252001:{"target":222252001,"money":5000,"items":{422252001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1222252101:{"target":222252101,"money":5000,"items":{},"material_cfg":222252001,"material_level":20,"material_count":2,"upgrade":true},
    1223311001:{"target":223311001,"money":5000,"items":{423311001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1223311101:{"target":223311101,"money":5000,"items":{},"material_cfg":223311001,"material_level":20,"material_count":2,"upgrade":true},
    1223312001:{"target":223312001,"money":5000,"items":{423312001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1223312101:{"target":223312101,"money":5000,"items":{},"material_cfg":223312001,"material_level":20,"material_count":2,"upgrade":true},
    1223331001:{"target":223331001,"money":5000,"items":{423331001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1223331101:{"target":223331101,"money":5000,"items":{},"material_cfg":223331001,"material_level":20,"material_count":2,"upgrade":true},
    1223332001:{"target":223332001,"money":5000,"items":{423332001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1223332101:{"target":223332101,"money":5000,"items":{},"material_cfg":223332001,"material_level":20,"material_count":2,"upgrade":true},
    1223341001:{"target":223341001,"money":5000,"items":{423341001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1223341101:{"target":223341101,"money":5000,"items":{},"material_cfg":223341001,"material_level":20,"material_count":2,"upgrade":true},
    1223342001:{"target":223342001,"money":5000,"items":{423342001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1223342101:{"target":223342101,"money":5000,"items":{},"material_cfg":223342001,"material_level":20,"material_count":2,"upgrade":true},
    1223351001:{"target":223351001,"money":5000,"items":{423351001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1223351101:{"target":223351101,"money":5000,"items":{},"material_cfg":223351001,"material_level":20,"material_count":2,"upgrade":true},
    1223352001:{"target":223352001,"money":5000,"items":{423352001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1223352101:{"target":223352101,"money":5000,"items":{},"material_cfg":223352001,"material_level":20,"material_count":2,"upgrade":true},
    1223361001:{"target":223361001,"money":5000,"items":{423361001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1223361101:{"target":223361101,"money":5000,"items":{},"material_cfg":223361001,"material_level":20,"material_count":2,"upgrade":true},
    1223362001:{"target":223362001,"money":5000,"items":{423362001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1223362101:{"target":223362101,"money":5000,"items":{},"material_cfg":223362001,"material_level":20,"material_count":2,"upgrade":true},
    1224411001:{"target":224411001,"money":5000,"items":{424411001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1224411101:{"target":224411101,"money":5000,"items":{},"material_cfg":224411001,"material_level":20,"material_count":2,"upgrade":true},
    1224412001:{"target":224412001,"money":5000,"items":{424412001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1224412101:{"target":224412101,"money":5000,"items":{},"material_cfg":224412001,"material_level":20,"material_count":2,"upgrade":true},
    1224441001:{"target":224441001,"money":5000,"items":{424441001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1224441101:{"target":224441101,"money":5000,"items":{},"material_cfg":224441001,"material_level":20,"material_count":2,"upgrade":true},
    1224442001:{"target":224442001,"money":5000,"items":{424442001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1224442101:{"target":224442101,"money":5000,"items":{},"material_cfg":224442001,"material_level":20,"material_count":2,"upgrade":true},
    1224461001:{"target":224461001,"money":5000,"items":{424461001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1224461101:{"target":224461101,"money":5000,"items":{},"material_cfg":224461001,"material_level":20,"material_count":2,"upgrade":true},
    1224462001:{"target":224462001,"money":5000,"items":{424462001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1224462101:{"target":224462101,"money":5000,"items":{},"material_cfg":224462001,"material_level":20,"material_count":2,"upgrade":true},
    1225141001:{"target":225141001,"money":5000,"items":{425141001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1225141101:{"target":225141101,"money":5000,"items":{},"material_cfg":225141001,"material_level":20,"material_count":2,"upgrade":true},
    1225142001:{"target":225142001,"money":5000,"items":{425142001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1225142101:{"target":225142101,"money":5000,"items":{},"material_cfg":225142001,"material_level":20,"material_count":2,"upgrade":true},
    1225151001:{"target":225151001,"money":5000,"items":{425151001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1225151101:{"target":225151101,"money":5000,"items":{},"material_cfg":225151001,"material_level":20,"material_count":2,"upgrade":true},
    1225152001:{"target":225152001,"money":5000,"items":{425152001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1225152101:{"target":225152101,"money":5000,"items":{},"material_cfg":225152001,"material_level":20,"material_count":2,"upgrade":true},
    1225161001:{"target":225161001,"money":5000,"items":{425161001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1225161002:{"target":225161002,"money":5000,"items":{425161002:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1225161101:{"target":225161101,"money":5000,"items":{},"material_cfg":225161001,"material_level":20,"material_count":2,"upgrade":true},
    1225161102:{"target":225161102,"money":5000,"items":{},"material_cfg":225161002,"material_level":20,"material_count":2,"upgrade":true},
    1225162001:{"target":225162001,"money":5000,"items":{425162001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1225162002:{"target":225162002,"money":5000,"items":{425162002:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1225162101:{"target":225162101,"money":5000,"items":{},"material_cfg":225162001,"material_level":20,"material_count":2,"upgrade":true},
    1225162102:{"target":225162102,"money":5000,"items":{},"material_cfg":225162002,"material_level":20,"material_count":2,"upgrade":true},
    1226511001:{"target":226511001,"money":5000,"items":{426511001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1226511101:{"target":226511101,"money":5000,"items":{},"material_cfg":226511001,"material_level":20,"material_count":2,"upgrade":true},
    1226512001:{"target":226512001,"money":5000,"items":{426512001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1226512101:{"target":226512101,"money":5000,"items":{},"material_cfg":226512001,"material_level":20,"material_count":2,"upgrade":true},
    1226541001:{"target":226541001,"money":5000,"items":{426541001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1226541101:{"target":226541101,"money":5000,"items":{},"material_cfg":226541001,"material_level":20,"material_count":2,"upgrade":true},
    1226542001:{"target":226542001,"money":5000,"items":{426542001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1226542101:{"target":226542101,"money":5000,"items":{},"material_cfg":226542001,"material_level":20,"material_count":2,"upgrade":true},
    1226551001:{"target":226551001,"money":5000,"items":{426551001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1226551101:{"target":226551101,"money":5000,"items":{},"material_cfg":226551001,"material_level":20,"material_count":2,"upgrade":true},
    1226552001:{"target":226552001,"money":5000,"items":{426552001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1226552101:{"target":226552101,"money":5000,"items":{},"material_cfg":226552001,"material_level":20,"material_count":2,"upgrade":true},
    1226561002:{"target":226561002,"money":5000,"items":{426561002:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1226561102:{"target":226561102,"money":5000,"items":{},"material_cfg":226561002,"material_level":20,"material_count":2,"upgrade":true},
    1226562002:{"target":226562002,"money":5000,"items":{426562002:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false},
    1226562102:{"target":226562102,"money":5000,"items":{},"material_cfg":226562002,"material_level":20,"material_count":2,"upgrade":true},
    1231111001:{"target":231111001,"money":10000,"items":{431111001:1,431000001:5,431000002:5,431000003:5},"material_cfg":221111101,"material_level":20,"material_count":1,"upgrade":false},
    1231111101:{"target":231111101,"money":10000,"items":{},"material_cfg":231111001,"material_level":40,"material_count":2,"upgrade":true},
    1231111201:{"target":231111201,"money":10000,"items":{},"material_cfg":231111101,"material_level":40,"material_count":2,"upgrade":true},
    1231112001:{"target":231112001,"money":10000,"items":{431112001:1,431000001:5,431000002:5,431000003:5},"material_cfg":221112101,"material_level":20,"material_count":1,"upgrade":false},
    1231112101:{"target":231112101,"money":10000,"items":{},"material_cfg":231112001,"material_level":40,"material_count":2,"upgrade":true},
    1231112201:{"target":231112201,"money":10000,"items":{},"material_cfg":231112101,"material_level":40,"material_count":2,"upgrade":true},
    1231121001:{"target":231121001,"money":10000,"items":{431121001:1,431000001:5,431000002:5,431000003:5},"material_cfg":221121101,"material_level":20,"material_count":1,"upgrade":false},
    1231121101:{"target":231121101,"money":10000,"items":{},"material_cfg":231121001,"material_level":40,"material_count":2,"upgrade":true},
    1231121201:{"target":231121201,"money":10000,"items":{},"material_cfg":231121101,"material_level":40,"material_count":2,"upgrade":true},
    1231122001:{"target":231122001,"money":10000,"items":{431122001:1,431000001:5,431000002:5,431000003:5},"material_cfg":221122101,"material_level":20,"material_count":1,"upgrade":false},
    1231122101:{"target":231122101,"money":10000,"items":{},"material_cfg":231122001,"material_level":40,"material_count":2,"upgrade":true},
    1231122201:{"target":231122201,"money":10000,"items":{},"material_cfg":231122101,"material_level":40,"material_count":2,"upgrade":true},
    1231131001:{"target":231131001,"money":10000,"items":{431131001:1,431000001:5,431000002:5,431000003:5},"material_cfg":221131101,"material_level":20,"material_count":1,"upgrade":false},
    1231131101:{"target":231131101,"money":10000,"items":{},"material_cfg":231131001,"material_level":40,"material_count":2,"upgrade":true},
    1231131201:{"target":231131201,"money":10000,"items":{},"material_cfg":231131101,"material_level":40,"material_count":2,"upgrade":true},
    1231132001:{"target":231132001,"money":10000,"items":{431132001:1,431000001:5,431000002:5,431000003:5},"material_cfg":221132101,"material_level":20,"material_count":1,"upgrade":false},
    1231132101:{"target":231132101,"money":10000,"items":{},"material_cfg":231132001,"material_level":40,"material_count":2,"upgrade":true},
    1231132201:{"target":231132201,"money":10000,"items":{},"material_cfg":231132101,"material_level":40,"material_count":2,"upgrade":true},
    1231141001:{"target":231141001,"money":10000,"items":{431141001:1,431000001:5,431000002:5,431000003:5},"material_cfg":221141101,"material_level":20,"material_count":1,"upgrade":false},
    1231141101:{"target":231141101,"money":10000,"items":{},"material_cfg":231141001,"material_level":40,"material_count":2,"upgrade":true},
    1231141201:{"target":231141201,"money":10000,"items":{},"material_cfg":231141101,"material_level":40,"material_count":2,"upgrade":true},
    1231142001:{"target":231142001,"money":10000,"items":{431142001:1,431000001:5,431000002:5,431000003:5},"material_cfg":221142101,"material_level":20,"material_count":1,"upgrade":false},
    1231142101:{"target":231142101,"money":10000,"items":{},"material_cfg":231142001,"material_level":40,"material_count":2,"upgrade":true},
    1231142201:{"target":231142201,"money":10000,"items":{},"material_cfg":231142101,"material_level":40,"material_count":2,"upgrade":true},
    1231161001:{"target":231161001,"money":10000,"items":{431161001:1,431000001:5,431000002:5,431000003:5},"material_cfg":221161101,"material_level":20,"material_count":1,"upgrade":false},
    1231161101:{"target":231161101,"money":10000,"items":{},"material_cfg":231161001,"material_level":40,"material_count":2,"upgrade":true},
    1231161201:{"target":231161201,"money":10000,"items":{},"material_cfg":231161101,"material_level":40,"material_count":2,"upgrade":true},
    1231162001:{"target":231162001,"money":10000,"items":{431162001:1,431000001:5,431000002:5,431000003:5},"material_cfg":221162101,"material_level":20,"material_count":1,"upgrade":false},
    1231162101:{"target":231162101,"money":10000,"items":{},"material_cfg":231162001,"material_level":40,"material_count":2,"upgrade":true},
    1231162201:{"target":231162201,"money":10000,"items":{},"material_cfg":231162101,"material_level":40,"material_count":2,"upgrade":true},
    1232211001:{"target":232211001,"money":10000,"items":{432211001:1,431000001:5,431000002:5,431000003:5},"material_cfg":222211101,"material_level":20,"material_count":1,"upgrade":false},
    1232211101:{"target":232211101,"money":10000,"items":{},"material_cfg":232211001,"material_level":40,"material_count":2,"upgrade":true},
    1232211201:{"target":232211201,"money":10000,"items":{},"material_cfg":232211101,"material_level":40,"material_count":2,"upgrade":true},
    1232212001:{"target":232212001,"money":10000,"items":{432212001:1,431000001:5,431000002:5,431000003:5},"material_cfg":222212101,"material_level":20,"material_count":1,"upgrade":false},
    1232212101:{"target":232212101,"money":10000,"items":{},"material_cfg":232212001,"material_level":40,"material_count":2,"upgrade":true},
    1232212201:{"target":232212201,"money":10000,"items":{},"material_cfg":232212101,"material_level":40,"material_count":2,"upgrade":true},
    1232241001:{"target":232241001,"money":10000,"items":{432241001:1,431000001:5,431000002:5,431000003:5},"material_cfg":222241101,"material_level":20,"material_count":1,"upgrade":false},
    1232241101:{"target":232241101,"money":10000,"items":{},"material_cfg":232241001,"material_level":40,"material_count":2,"upgrade":true},
    1232241201:{"target":232241201,"money":10000,"items":{},"material_cfg":232241101,"material_level":40,"material_count":2,"upgrade":true},
    1232242001:{"target":232242001,"money":10000,"items":{432242001:1,431000001:5,431000002:5,431000003:5},"material_cfg":222242101,"material_level":20,"material_count":1,"upgrade":false},
    1232242101:{"target":232242101,"money":10000,"items":{},"material_cfg":232242001,"material_level":40,"material_count":2,"upgrade":true},
    1232242201:{"target":232242201,"money":10000,"items":{},"material_cfg":232242101,"material_level":40,"material_count":2,"upgrade":true},
    1232251001:{"target":232251001,"money":10000,"items":{432251001:1,431000001:5,431000002:5,431000003:5},"material_cfg":222251101,"material_level":20,"material_count":1,"upgrade":false},
    1232251101:{"target":232251101,"money":10000,"items":{},"material_cfg":232251001,"material_level":40,"material_count":2,"upgrade":true},
    1232251201:{"target":232251201,"money":10000,"items":{},"material_cfg":232251101,"material_level":40,"material_count":2,"upgrade":true},
    1232252001:{"target":232252001,"money":10000,"items":{432252001:1,431000001:5,431000002:5,431000003:5},"material_cfg":222252101,"material_level":20,"material_count":1,"upgrade":false},
    1232252101:{"target":232252101,"money":10000,"items":{},"material_cfg":232252001,"material_level":40,"material_count":2,"upgrade":true},
    1232252201:{"target":232252201,"money":10000,"items":{},"material_cfg":232252101,"material_level":40,"material_count":2,"upgrade":true},
    1233311001:{"target":233311001,"money":10000,"items":{433311001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223311101,"material_level":20,"material_count":1,"upgrade":false},
    1233311101:{"target":233311101,"money":10000,"items":{},"material_cfg":233311001,"material_level":40,"material_count":2,"upgrade":true},
    1233311201:{"target":233311201,"money":10000,"items":{},"material_cfg":233311101,"material_level":40,"material_count":2,"upgrade":true},
    1233312001:{"target":233312001,"money":10000,"items":{433312001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223312101,"material_level":20,"material_count":1,"upgrade":false},
    1233312101:{"target":233312101,"money":10000,"items":{},"material_cfg":233312001,"material_level":40,"material_count":2,"upgrade":true},
    1233312201:{"target":233312201,"money":10000,"items":{},"material_cfg":233312101,"material_level":40,"material_count":2,"upgrade":true},
    1233331001:{"target":233331001,"money":10000,"items":{433331001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223331101,"material_level":20,"material_count":1,"upgrade":false},
    1233331101:{"target":233331101,"money":10000,"items":{},"material_cfg":233331001,"material_level":40,"material_count":2,"upgrade":true},
    1233331201:{"target":233331201,"money":10000,"items":{},"material_cfg":233331101,"material_level":40,"material_count":2,"upgrade":true},
    1233332001:{"target":233332001,"money":10000,"items":{433332001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223332101,"material_level":20,"material_count":1,"upgrade":false},
    1233332101:{"target":233332101,"money":10000,"items":{},"material_cfg":233332001,"material_level":40,"material_count":2,"upgrade":true},
    1233332201:{"target":233332201,"money":10000,"items":{},"material_cfg":233332101,"material_level":40,"material_count":2,"upgrade":true},
    1233341001:{"target":233341001,"money":10000,"items":{433341001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223341101,"material_level":20,"material_count":1,"upgrade":false},
    1233341101:{"target":233341101,"money":10000,"items":{},"material_cfg":233341001,"material_level":40,"material_count":2,"upgrade":true},
    1233341201:{"target":233341201,"money":10000,"items":{},"material_cfg":233341101,"material_level":40,"material_count":2,"upgrade":true},
    1233342001:{"target":233342001,"money":10000,"items":{433342001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223342101,"material_level":20,"material_count":1,"upgrade":false},
    1233342101:{"target":233342101,"money":10000,"items":{},"material_cfg":233342001,"material_level":40,"material_count":2,"upgrade":true},
    1233342201:{"target":233342201,"money":10000,"items":{},"material_cfg":233342101,"material_level":40,"material_count":2,"upgrade":true},
    1233351001:{"target":233351001,"money":10000,"items":{433351001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223351101,"material_level":20,"material_count":1,"upgrade":false},
    1233351101:{"target":233351101,"money":10000,"items":{},"material_cfg":233351001,"material_level":40,"material_count":2,"upgrade":true},
    1233351201:{"target":233351201,"money":10000,"items":{},"material_cfg":233351101,"material_level":40,"material_count":2,"upgrade":true},
    1233352001:{"target":233352001,"money":10000,"items":{433352001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223352101,"material_level":20,"material_count":1,"upgrade":false},
    1233352101:{"target":233352101,"money":10000,"items":{},"material_cfg":233352001,"material_level":40,"material_count":2,"upgrade":true},
    1233352201:{"target":233352201,"money":10000,"items":{},"material_cfg":233352101,"material_level":40,"material_count":2,"upgrade":true},
    1233361001:{"target":233361001,"money":10000,"items":{433361001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223361101,"material_level":20,"material_count":1,"upgrade":false},
    1233361101:{"target":233361101,"money":10000,"items":{},"material_cfg":233361001,"material_level":40,"material_count":2,"upgrade":true},
    1233361201:{"target":233361201,"money":10000,"items":{},"material_cfg":233361101,"material_level":40,"material_count":2,"upgrade":true},
    1233362001:{"target":233362001,"money":10000,"items":{433362001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223362101,"material_level":20,"material_count":1,"upgrade":false},
    1233362101:{"target":233362101,"money":10000,"items":{},"material_cfg":233362001,"material_level":40,"material_count":2,"upgrade":true},
    1233362201:{"target":233362201,"money":10000,"items":{},"material_cfg":233362101,"material_level":40,"material_count":2,"upgrade":true},
    1234411001:{"target":234411001,"money":10000,"items":{434411001:1,431000001:5,431000002:5,431000003:5},"material_cfg":224411101,"material_level":20,"material_count":1,"upgrade":false},
    1234411101:{"target":234411101,"money":10000,"items":{},"material_cfg":234411001,"material_level":40,"material_count":2,"upgrade":true},
    1234411201:{"target":234411201,"money":10000,"items":{},"material_cfg":234411101,"material_level":40,"material_count":2,"upgrade":true},
    1234412001:{"target":234412001,"money":10000,"items":{434412001:1,431000001:5,431000002:5,431000003:5},"material_cfg":224412101,"material_level":20,"material_count":1,"upgrade":false},
    1234412101:{"target":234412101,"money":10000,"items":{},"material_cfg":234412001,"material_level":40,"material_count":2,"upgrade":true},
    1234412201:{"target":234412201,"money":10000,"items":{},"material_cfg":234412101,"material_level":40,"material_count":2,"upgrade":true},
    1234441001:{"target":234441001,"money":10000,"items":{434441001:1,431000001:5,431000002:5,431000003:5},"material_cfg":224441101,"material_level":20,"material_count":1,"upgrade":false},
    1234441101:{"target":234441101,"money":10000,"items":{},"material_cfg":234441001,"material_level":40,"material_count":2,"upgrade":true},
    1234441201:{"target":234441201,"money":10000,"items":{},"material_cfg":234441101,"material_level":40,"material_count":2,"upgrade":true},
    1234442001:{"target":234442001,"money":10000,"items":{434442001:1,431000001:5,431000002:5,431000003:5},"material_cfg":224442101,"material_level":20,"material_count":1,"upgrade":false},
    1234442101:{"target":234442101,"money":10000,"items":{},"material_cfg":234442001,"material_level":40,"material_count":2,"upgrade":true},
    1234442201:{"target":234442201,"money":10000,"items":{},"material_cfg":234442101,"material_level":40,"material_count":2,"upgrade":true},
    1234461001:{"target":234461001,"money":10000,"items":{434461001:1,431000001:5,431000002:5,431000003:5},"material_cfg":224461101,"material_level":20,"material_count":1,"upgrade":false},
    1234461101:{"target":234461101,"money":10000,"items":{},"material_cfg":234461001,"material_level":40,"material_count":2,"upgrade":true},
    1234461201:{"target":234461201,"money":10000,"items":{},"material_cfg":234461101,"material_level":40,"material_count":2,"upgrade":true},
    1234462001:{"target":234462001,"money":10000,"items":{434462001:1,431000001:5,431000002:5,431000003:5},"material_cfg":224462101,"material_level":20,"material_count":1,"upgrade":false},
    1234462101:{"target":234462101,"money":10000,"items":{},"material_cfg":234462001,"material_level":40,"material_count":2,"upgrade":true},
    1234462201:{"target":234462201,"money":10000,"items":{},"material_cfg":234462101,"material_level":40,"material_count":2,"upgrade":true},
    1235141001:{"target":235141001,"money":10000,"items":{435141001:1,431000001:5,431000002:5,431000003:5},"material_cfg":225141101,"material_level":20,"material_count":1,"upgrade":false},
    1235141101:{"target":235141101,"money":10000,"items":{},"material_cfg":235141001,"material_level":40,"material_count":2,"upgrade":true},
    1235141201:{"target":235141201,"money":10000,"items":{},"material_cfg":235141101,"material_level":40,"material_count":2,"upgrade":true},
    1235142001:{"target":235142001,"money":10000,"items":{435142001:1,431000001:5,431000002:5,431000003:5},"material_cfg":225142101,"material_level":20,"material_count":1,"upgrade":false},
    1235142101:{"target":235142101,"money":10000,"items":{},"material_cfg":235142001,"material_level":40,"material_count":2,"upgrade":true},
    1235142201:{"target":235142201,"money":10000,"items":{},"material_cfg":235142101,"material_level":40,"material_count":2,"upgrade":true},
    1235151001:{"target":235151001,"money":10000,"items":{435151001:1,431000001:5,431000002:5,431000003:5},"material_cfg":225151101,"material_level":20,"material_count":1,"upgrade":false},
    1235151101:{"target":235151101,"money":10000,"items":{},"material_cfg":235151001,"material_level":40,"material_count":2,"upgrade":true},
    1235151201:{"target":235151201,"money":10000,"items":{},"material_cfg":235151101,"material_level":40,"material_count":2,"upgrade":true},
    1235152001:{"target":235152001,"money":10000,"items":{435152001:1,431000001:5,431000002:5,431000003:5},"material_cfg":225152101,"material_level":20,"material_count":1,"upgrade":false},
    1235152101:{"target":235152101,"money":10000,"items":{},"material_cfg":235152001,"material_level":40,"material_count":2,"upgrade":true},
    1235152201:{"target":235152201,"money":10000,"items":{},"material_cfg":235152101,"material_level":40,"material_count":2,"upgrade":true},
    1235161001:{"target":235161001,"money":10000,"items":{435161001:1,431000001:5,431000002:5,431000003:5},"material_cfg":225161101,"material_level":20,"material_count":1,"upgrade":false},
    1235161002:{"target":235161002,"money":10000,"items":{435161002:1,431000001:5,431000002:5,431000003:5},"material_cfg":225161102,"material_level":20,"material_count":1,"upgrade":false},
    1235161101:{"target":235161101,"money":10000,"items":{},"material_cfg":235161001,"material_level":40,"material_count":2,"upgrade":true},
    1235161102:{"target":235161102,"money":10000,"items":{},"material_cfg":235161002,"material_level":40,"material_count":2,"upgrade":true},
    1235161201:{"target":235161201,"money":10000,"items":{},"material_cfg":235161101,"material_level":40,"material_count":2,"upgrade":true},
    1235161202:{"target":235161202,"money":10000,"items":{},"material_cfg":235161102,"material_level":40,"material_count":2,"upgrade":true},
    1235162001:{"target":235162001,"money":10000,"items":{435162001:1,431000001:5,431000002:5,431000003:5},"material_cfg":225162101,"material_level":20,"material_count":1,"upgrade":false},
    1235162002:{"target":235162002,"money":10000,"items":{435162002:1,431000001:5,431000002:5,431000003:5},"material_cfg":225162102,"material_level":20,"material_count":1,"upgrade":false},
    1235162101:{"target":235162101,"money":10000,"items":{},"material_cfg":235162001,"material_level":40,"material_count":2,"upgrade":true},
    1235162102:{"target":235162102,"money":10000,"items":{},"material_cfg":235162002,"material_level":40,"material_count":2,"upgrade":true},
    1235162201:{"target":235162201,"money":10000,"items":{},"material_cfg":235162101,"material_level":40,"material_count":2,"upgrade":true},
    1235162202:{"target":235162202,"money":10000,"items":{},"material_cfg":235162102,"material_level":40,"material_count":2,"upgrade":true},
    1236511001:{"target":236511001,"money":10000,"items":{436511001:1,431000001:5,431000002:5,431000003:5},"material_cfg":226511101,"material_level":20,"material_count":1,"upgrade":false},
    1236511101:{"target":236511101,"money":10000,"items":{},"material_cfg":236511001,"material_level":40,"material_count":2,"upgrade":true},
    1236511201:{"target":236511201,"money":10000,"items":{},"material_cfg":236511101,"material_level":40,"material_count":2,"upgrade":true},
    1236512001:{"target":236512001,"money":10000,"items":{436512001:1,431000001:5,431000002:5,431000003:5},"material_cfg":226512101,"material_level":20,"material_count":1,"upgrade":false},
    1236512101:{"target":236512101,"money":10000,"items":{},"material_cfg":236512001,"material_level":40,"material_count":2,"upgrade":true},
    1236512201:{"target":236512201,"money":10000,"items":{},"material_cfg":236512101,"material_level":40,"material_count":2,"upgrade":true},
    1236541001:{"target":236541001,"money":10000,"items":{436541001:1,431000001:5,431000002:5,431000003:5},"material_cfg":226541101,"material_level":20,"material_count":1,"upgrade":false},
    1236541101:{"target":236541101,"money":10000,"items":{},"material_cfg":236541001,"material_level":40,"material_count":2,"upgrade":true},
    1236541201:{"target":236541201,"money":10000,"items":{},"material_cfg":236541101,"material_level":40,"material_count":2,"upgrade":true},
    1236542001:{"target":236542001,"money":10000,"items":{436542001:1,431000001:5,431000002:5,431000003:5},"material_cfg":226542101,"material_level":20,"material_count":1,"upgrade":false},
    1236542101:{"target":236542101,"money":10000,"items":{},"material_cfg":236542001,"material_level":40,"material_count":2,"upgrade":true},
    1236542201:{"target":236542201,"money":10000,"items":{},"material_cfg":236542101,"material_level":40,"material_count":2,"upgrade":true},
    1236551001:{"target":236551001,"money":10000,"items":{436551001:1,431000001:5,431000002:5,431000003:5},"material_cfg":226551101,"material_level":20,"material_count":1,"upgrade":false},
    1236551101:{"target":236551101,"money":10000,"items":{},"material_cfg":236551001,"material_level":40,"material_count":2,"upgrade":true},
    1236551201:{"target":236551201,"money":10000,"items":{},"material_cfg":236551101,"material_level":40,"material_count":2,"upgrade":true},
    1236552001:{"target":236552001,"money":10000,"items":{436552001:1,431000001:5,431000002:5,431000003:5},"material_cfg":226552101,"material_level":20,"material_count":1,"upgrade":false},
    1236552101:{"target":236552101,"money":10000,"items":{},"material_cfg":236552001,"material_level":40,"material_count":2,"upgrade":true},
    1236552201:{"target":236552201,"money":10000,"items":{},"material_cfg":236552101,"material_level":40,"material_count":2,"upgrade":true},
    1236561002:{"target":236561002,"money":10000,"items":{436561002:1,431000001:5,431000002:5,431000003:5},"material_cfg":226561102,"material_level":20,"material_count":1,"upgrade":false},
    1236561102:{"target":236561102,"money":10000,"items":{},"material_cfg":236561002,"material_level":40,"material_count":2,"upgrade":true},
    1236561202:{"target":236561202,"money":10000,"items":{},"material_cfg":236561102,"material_level":40,"material_count":2,"upgrade":true},
    1236562002:{"target":236562002,"money":10000,"items":{436562002:1,431000001:5,431000002:5,431000003:5},"material_cfg":226562102,"material_level":20,"material_count":1,"upgrade":false},
    1236562102:{"target":236562102,"money":10000,"items":{},"material_cfg":236562002,"material_level":40,"material_count":2,"upgrade":true},
    1236562202:{"target":236562202,"money":10000,"items":{},"material_cfg":236562102,"material_level":40,"material_count":2,"upgrade":true},
    1241111001:{"target":241111001,"money":20000,"items":{441111001:1,441000001:10,441000002:10,441000003:10},"material_cfg":231111201,"material_level":40,"material_count":1,"upgrade":false},
    1241111101:{"target":241111101,"money":20000,"items":{},"material_cfg":241111001,"material_level":70,"material_count":2,"upgrade":true},
    1241111201:{"target":241111201,"money":20000,"items":{},"material_cfg":241111101,"material_level":70,"material_count":2,"upgrade":true},
    1241111301:{"target":241111301,"money":20000,"items":{},"material_cfg":241111201,"material_level":70,"material_count":2,"upgrade":true},
    1241112001:{"target":241112001,"money":20000,"items":{441112001:1,441000001:10,441000002:10,441000003:10},"material_cfg":231112201,"material_level":40,"material_count":1,"upgrade":false},
    1241112101:{"target":241112101,"money":20000,"items":{},"material_cfg":241112001,"material_level":70,"material_count":2,"upgrade":true},
    1241112201:{"target":241112201,"money":20000,"items":{},"material_cfg":241112101,"material_level":70,"material_count":2,"upgrade":true},
    1241112301:{"target":241112301,"money":20000,"items":{},"material_cfg":241112201,"material_level":70,"material_count":2,"upgrade":true},
    1241121001:{"target":241121001,"money":20000,"items":{441121001:1,441000001:10,441000002:10,441000003:10},"material_cfg":231121201,"material_level":40,"material_count":1,"upgrade":false},
    1241121101:{"target":241121101,"money":20000,"items":{},"material_cfg":241121001,"material_level":70,"material_count":2,"upgrade":true},
    1241121201:{"target":241121201,"money":20000,"items":{},"material_cfg":241121101,"material_level":70,"material_count":2,"upgrade":true},
    1241121301:{"target":241121301,"money":20000,"items":{},"material_cfg":241121201,"material_level":70,"material_count":2,"upgrade":true},
    1241122001:{"target":241122001,"money":20000,"items":{441122001:1,441000001:10,441000002:10,441000003:10},"material_cfg":231122201,"material_level":40,"material_count":1,"upgrade":false},
    1241122101:{"target":241122101,"money":20000,"items":{},"material_cfg":241122001,"material_level":70,"material_count":2,"upgrade":true},
    1241122201:{"target":241122201,"money":20000,"items":{},"material_cfg":241122101,"material_level":70,"material_count":2,"upgrade":true},
    1241122301:{"target":241122301,"money":20000,"items":{},"material_cfg":241122201,"material_level":70,"material_count":2,"upgrade":true},
    1241131001:{"target":241131001,"money":20000,"items":{441131001:1,441000001:10,441000002:10,441000003:10},"material_cfg":231131201,"material_level":40,"material_count":1,"upgrade":false},
    1241131101:{"target":241131101,"money":20000,"items":{},"material_cfg":241131001,"material_level":70,"material_count":2,"upgrade":true},
    1241131201:{"target":241131201,"money":20000,"items":{},"material_cfg":241131101,"material_level":70,"material_count":2,"upgrade":true},
    1241131301:{"target":241131301,"money":20000,"items":{},"material_cfg":241131201,"material_level":70,"material_count":2,"upgrade":true},
    1241132001:{"target":241132001,"money":20000,"items":{441132001:1,441000001:10,441000002:10,441000003:10},"material_cfg":231132201,"material_level":40,"material_count":1,"upgrade":false},
    1241132101:{"target":241132101,"money":20000,"items":{},"material_cfg":241132001,"material_level":70,"material_count":2,"upgrade":true},
    1241132201:{"target":241132201,"money":20000,"items":{},"material_cfg":241132101,"material_level":70,"material_count":2,"upgrade":true},
    1241132301:{"target":241132301,"money":20000,"items":{},"material_cfg":241132201,"material_level":70,"material_count":2,"upgrade":true},
    1241141001:{"target":241141001,"money":20000,"items":{441141001:1,441000001:10,441000002:10,441000003:10},"material_cfg":231141201,"material_level":40,"material_count":1,"upgrade":false},
    1241141101:{"target":241141101,"money":20000,"items":{},"material_cfg":241141001,"material_level":70,"material_count":2,"upgrade":true},
    1241141201:{"target":241141201,"money":20000,"items":{},"material_cfg":241141101,"material_level":70,"material_count":2,"upgrade":true},
    1241141301:{"target":241141301,"money":20000,"items":{},"material_cfg":241141201,"material_level":70,"material_count":2,"upgrade":true},
    1241142001:{"target":241142001,"money":20000,"items":{441142001:1,441000001:10,441000002:10,441000003:10},"material_cfg":231142201,"material_level":40,"material_count":1,"upgrade":false},
    1241142101:{"target":241142101,"money":20000,"items":{},"material_cfg":241142001,"material_level":70,"material_count":2,"upgrade":true},
    1241142201:{"target":241142201,"money":20000,"items":{},"material_cfg":241142101,"material_level":70,"material_count":2,"upgrade":true},
    1241142301:{"target":241142301,"money":20000,"items":{},"material_cfg":241142201,"material_level":70,"material_count":2,"upgrade":true},
    1241161001:{"target":241161001,"money":20000,"items":{441161001:1,441000001:10,441000002:10,441000003:10},"material_cfg":231161201,"material_level":40,"material_count":1,"upgrade":false},
    1241161101:{"target":241161101,"money":20000,"items":{},"material_cfg":241161001,"material_level":70,"material_count":2,"upgrade":true},
    1241161201:{"target":241161201,"money":20000,"items":{},"material_cfg":241161101,"material_level":70,"material_count":2,"upgrade":true},
    1241161301:{"target":241161301,"money":20000,"items":{},"material_cfg":241161201,"material_level":70,"material_count":2,"upgrade":true},
    1241162001:{"target":241162001,"money":20000,"items":{441162001:1,441000001:10,441000002:10,441000003:10},"material_cfg":231162201,"material_level":40,"material_count":1,"upgrade":false},
    1241162101:{"target":241162101,"money":20000,"items":{},"material_cfg":241162001,"material_level":70,"material_count":2,"upgrade":true},
    1241162201:{"target":241162201,"money":20000,"items":{},"material_cfg":241162101,"material_level":70,"material_count":2,"upgrade":true},
    1241162301:{"target":241162301,"money":20000,"items":{},"material_cfg":241162201,"material_level":70,"material_count":2,"upgrade":true},
    1242211001:{"target":242211001,"money":20000,"items":{442211001:1,441000001:10,441000002:10,441000003:10},"material_cfg":232211201,"material_level":40,"material_count":1,"upgrade":false},
    1242211101:{"target":242211101,"money":20000,"items":{},"material_cfg":242211001,"material_level":70,"material_count":2,"upgrade":true},
    1242211201:{"target":242211201,"money":20000,"items":{},"material_cfg":242211101,"material_level":70,"material_count":2,"upgrade":true},
    1242211301:{"target":242211301,"money":20000,"items":{},"material_cfg":242211201,"material_level":70,"material_count":2,"upgrade":true},
    1242212001:{"target":242212001,"money":20000,"items":{442212001:1,441000001:10,441000002:10,441000003:10},"material_cfg":232212201,"material_level":40,"material_count":1,"upgrade":false},
    1242212101:{"target":242212101,"money":20000,"items":{},"material_cfg":242212001,"material_level":70,"material_count":2,"upgrade":true},
    1242212201:{"target":242212201,"money":20000,"items":{},"material_cfg":242212101,"material_level":70,"material_count":2,"upgrade":true},
    1242212301:{"target":242212301,"money":20000,"items":{},"material_cfg":242212201,"material_level":70,"material_count":2,"upgrade":true},
    1242241001:{"target":242241001,"money":20000,"items":{442241001:1,441000001:10,441000002:10,441000003:10},"material_cfg":232241201,"material_level":40,"material_count":1,"upgrade":false},
    1242241101:{"target":242241101,"money":20000,"items":{},"material_cfg":242241001,"material_level":70,"material_count":2,"upgrade":true},
    1242241201:{"target":242241201,"money":20000,"items":{},"material_cfg":242241101,"material_level":70,"material_count":2,"upgrade":true},
    1242241301:{"target":242241301,"money":20000,"items":{},"material_cfg":242241201,"material_level":70,"material_count":2,"upgrade":true},
    1242242001:{"target":242242001,"money":20000,"items":{442242001:1,441000001:10,441000002:10,441000003:10},"material_cfg":232242201,"material_level":40,"material_count":1,"upgrade":false},
    1242242101:{"target":242242101,"money":20000,"items":{},"material_cfg":242242001,"material_level":70,"material_count":2,"upgrade":true},
    1242242201:{"target":242242201,"money":20000,"items":{},"material_cfg":242242101,"material_level":70,"material_count":2,"upgrade":true},
    1242242301:{"target":242242301,"money":20000,"items":{},"material_cfg":242242201,"material_level":70,"material_count":2,"upgrade":true},
    1242251001:{"target":242251001,"money":20000,"items":{442251001:1,441000001:10,441000002:10,441000003:10},"material_cfg":232251201,"material_level":40,"material_count":1,"upgrade":false},
    1242251101:{"target":242251101,"money":20000,"items":{},"material_cfg":242251001,"material_level":70,"material_count":2,"upgrade":true},
    1242251201:{"target":242251201,"money":20000,"items":{},"material_cfg":242251101,"material_level":70,"material_count":2,"upgrade":true},
    1242251301:{"target":242251301,"money":20000,"items":{},"material_cfg":242251201,"material_level":70,"material_count":2,"upgrade":true},
    1242252001:{"target":242252001,"money":20000,"items":{442252001:1,441000001:10,441000002:10,441000003:10},"material_cfg":232252201,"material_level":40,"material_count":1,"upgrade":false},
    1242252101:{"target":242252101,"money":20000,"items":{},"material_cfg":242252001,"material_level":70,"material_count":2,"upgrade":true},
    1242252201:{"target":242252201,"money":20000,"items":{},"material_cfg":242252101,"material_level":70,"material_count":2,"upgrade":true},
    1242252301:{"target":242252301,"money":20000,"items":{},"material_cfg":242252201,"material_level":70,"material_count":2,"upgrade":true},
    1243311001:{"target":243311001,"money":20000,"items":{443311001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233311201,"material_level":40,"material_count":1,"upgrade":false},
    1243311101:{"target":243311101,"money":20000,"items":{},"material_cfg":243311001,"material_level":70,"material_count":2,"upgrade":true},
    1243311201:{"target":243311201,"money":20000,"items":{},"material_cfg":243311101,"material_level":70,"material_count":2,"upgrade":true},
    1243311301:{"target":243311301,"money":20000,"items":{},"material_cfg":243311201,"material_level":70,"material_count":2,"upgrade":true},
    1243312001:{"target":243312001,"money":20000,"items":{443312001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233312201,"material_level":40,"material_count":1,"upgrade":false},
    1243312101:{"target":243312101,"money":20000,"items":{},"material_cfg":243312001,"material_level":70,"material_count":2,"upgrade":true},
    1243312201:{"target":243312201,"money":20000,"items":{},"material_cfg":243312101,"material_level":70,"material_count":2,"upgrade":true},
    1243312301:{"target":243312301,"money":20000,"items":{},"material_cfg":243312201,"material_level":70,"material_count":2,"upgrade":true},
    1243331001:{"target":243331001,"money":20000,"items":{443331001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233331201,"material_level":40,"material_count":1,"upgrade":false},
    1243331101:{"target":243331101,"money":20000,"items":{},"material_cfg":243331001,"material_level":70,"material_count":2,"upgrade":true},
    1243331201:{"target":243331201,"money":20000,"items":{},"material_cfg":243331101,"material_level":70,"material_count":2,"upgrade":true},
    1243331301:{"target":243331301,"money":20000,"items":{},"material_cfg":243331201,"material_level":70,"material_count":2,"upgrade":true},
    1243332001:{"target":243332001,"money":20000,"items":{443332001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233332201,"material_level":40,"material_count":1,"upgrade":false},
    1243332101:{"target":243332101,"money":20000,"items":{},"material_cfg":243332001,"material_level":70,"material_count":2,"upgrade":true},
    1243332201:{"target":243332201,"money":20000,"items":{},"material_cfg":243332101,"material_level":70,"material_count":2,"upgrade":true},
    1243332301:{"target":243332301,"money":20000,"items":{},"material_cfg":243332201,"material_level":70,"material_count":2,"upgrade":true},
    1243341001:{"target":243341001,"money":20000,"items":{443341001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233341201,"material_level":40,"material_count":1,"upgrade":false},
    1243341101:{"target":243341101,"money":20000,"items":{},"material_cfg":243341001,"material_level":70,"material_count":2,"upgrade":true},
    1243341201:{"target":243341201,"money":20000,"items":{},"material_cfg":243341101,"material_level":70,"material_count":2,"upgrade":true},
    1243341301:{"target":243341301,"money":20000,"items":{},"material_cfg":243341201,"material_level":70,"material_count":2,"upgrade":true},
    1243342001:{"target":243342001,"money":20000,"items":{443342001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233342201,"material_level":40,"material_count":1,"upgrade":false},
    1243342101:{"target":243342101,"money":20000,"items":{},"material_cfg":243342001,"material_level":70,"material_count":2,"upgrade":true},
    1243342201:{"target":243342201,"money":20000,"items":{},"material_cfg":243342101,"material_level":70,"material_count":2,"upgrade":true},
    1243342301:{"target":243342301,"money":20000,"items":{},"material_cfg":243342201,"material_level":70,"material_count":2,"upgrade":true},
    1243351001:{"target":243351001,"money":20000,"items":{443351001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233351201,"material_level":40,"material_count":1,"upgrade":false},
    1243351101:{"target":243351101,"money":20000,"items":{},"material_cfg":243351001,"material_level":70,"material_count":2,"upgrade":true},
    1243351201:{"target":243351201,"money":20000,"items":{},"material_cfg":243351101,"material_level":70,"material_count":2,"upgrade":true},
    1243351301:{"target":243351301,"money":20000,"items":{},"material_cfg":243351201,"material_level":70,"material_count":2,"upgrade":true},
    1243352001:{"target":243352001,"money":20000,"items":{443352001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233352201,"material_level":40,"material_count":1,"upgrade":false},
    1243352101:{"target":243352101,"money":20000,"items":{},"material_cfg":243352001,"material_level":70,"material_count":2,"upgrade":true},
    1243352201:{"target":243352201,"money":20000,"items":{},"material_cfg":243352101,"material_level":70,"material_count":2,"upgrade":true},
    1243352301:{"target":243352301,"money":20000,"items":{},"material_cfg":243352201,"material_level":70,"material_count":2,"upgrade":true},
    1243361001:{"target":243361001,"money":20000,"items":{443361001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233361201,"material_level":40,"material_count":1,"upgrade":false},
    1243361101:{"target":243361101,"money":20000,"items":{},"material_cfg":243361001,"material_level":70,"material_count":2,"upgrade":true},
    1243361201:{"target":243361201,"money":20000,"items":{},"material_cfg":243361101,"material_level":70,"material_count":2,"upgrade":true},
    1243361301:{"target":243361301,"money":20000,"items":{},"material_cfg":243361201,"material_level":70,"material_count":2,"upgrade":true},
    1243362001:{"target":243362001,"money":20000,"items":{443362001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233362201,"material_level":40,"material_count":1,"upgrade":false},
    1243362101:{"target":243362101,"money":20000,"items":{},"material_cfg":243362001,"material_level":70,"material_count":2,"upgrade":true},
    1243362201:{"target":243362201,"money":20000,"items":{},"material_cfg":243362101,"material_level":70,"material_count":2,"upgrade":true},
    1243362301:{"target":243362301,"money":20000,"items":{},"material_cfg":243362201,"material_level":70,"material_count":2,"upgrade":true},
    1244411001:{"target":244411001,"money":20000,"items":{444411001:1,441000001:10,441000002:10,441000003:10},"material_cfg":234411201,"material_level":40,"material_count":1,"upgrade":false},
    1244411101:{"target":244411101,"money":20000,"items":{},"material_cfg":244411001,"material_level":70,"material_count":2,"upgrade":true},
    1244411201:{"target":244411201,"money":20000,"items":{},"material_cfg":244411101,"material_level":70,"material_count":2,"upgrade":true},
    1244411301:{"target":244411301,"money":20000,"items":{},"material_cfg":244411201,"material_level":70,"material_count":2,"upgrade":true},
    1244412001:{"target":244412001,"money":20000,"items":{444412001:1,441000001:10,441000002:10,441000003:10},"material_cfg":234412201,"material_level":40,"material_count":1,"upgrade":false},
    1244412101:{"target":244412101,"money":20000,"items":{},"material_cfg":244412001,"material_level":70,"material_count":2,"upgrade":true},
    1244412201:{"target":244412201,"money":20000,"items":{},"material_cfg":244412101,"material_level":70,"material_count":2,"upgrade":true},
    1244412301:{"target":244412301,"money":20000,"items":{},"material_cfg":244412201,"material_level":70,"material_count":2,"upgrade":true},
    1244441001:{"target":244441001,"money":20000,"items":{444441001:1,441000001:10,441000002:10,441000003:10},"material_cfg":234441201,"material_level":40,"material_count":1,"upgrade":false},
    1244441101:{"target":244441101,"money":20000,"items":{},"material_cfg":244441001,"material_level":70,"material_count":2,"upgrade":true},
    1244441201:{"target":244441201,"money":20000,"items":{},"material_cfg":244441101,"material_level":70,"material_count":2,"upgrade":true},
    1244441301:{"target":244441301,"money":20000,"items":{},"material_cfg":244441201,"material_level":70,"material_count":2,"upgrade":true},
    1244442001:{"target":244442001,"money":20000,"items":{444442001:1,441000001:10,441000002:10,441000003:10},"material_cfg":234442201,"material_level":40,"material_count":1,"upgrade":false},
    1244442101:{"target":244442101,"money":20000,"items":{},"material_cfg":244442001,"material_level":70,"material_count":2,"upgrade":true},
    1244442201:{"target":244442201,"money":20000,"items":{},"material_cfg":244442101,"material_level":70,"material_count":2,"upgrade":true},
    1244442301:{"target":244442301,"money":20000,"items":{},"material_cfg":244442201,"material_level":70,"material_count":2,"upgrade":true},
    1244461001:{"target":244461001,"money":20000,"items":{444461001:1,441000001:10,441000002:10,441000003:10},"material_cfg":234461201,"material_level":40,"material_count":1,"upgrade":false},
    1244461101:{"target":244461101,"money":20000,"items":{},"material_cfg":244461001,"material_level":70,"material_count":2,"upgrade":true},
    1244461201:{"target":244461201,"money":20000,"items":{},"material_cfg":244461101,"material_level":70,"material_count":2,"upgrade":true},
    1244461301:{"target":244461301,"money":20000,"items":{},"material_cfg":244461201,"material_level":70,"material_count":2,"upgrade":true},
    1244462001:{"target":244462001,"money":20000,"items":{444462001:1,441000001:10,441000002:10,441000003:10},"material_cfg":234462201,"material_level":40,"material_count":1,"upgrade":false},
    1244462101:{"target":244462101,"money":20000,"items":{},"material_cfg":244462001,"material_level":70,"material_count":2,"upgrade":true},
    1244462201:{"target":244462201,"money":20000,"items":{},"material_cfg":244462101,"material_level":70,"material_count":2,"upgrade":true},
    1244462301:{"target":244462301,"money":20000,"items":{},"material_cfg":244462201,"material_level":70,"material_count":2,"upgrade":true},
    1245141001:{"target":245141001,"money":20000,"items":{445141001:1,441000001:10,441000002:10,441000003:10},"material_cfg":235141201,"material_level":40,"material_count":1,"upgrade":false},
    1245141101:{"target":245141101,"money":20000,"items":{},"material_cfg":245141001,"material_level":70,"material_count":2,"upgrade":true},
    1245141201:{"target":245141201,"money":20000,"items":{},"material_cfg":245141101,"material_level":70,"material_count":2,"upgrade":true},
    1245141301:{"target":245141301,"money":20000,"items":{},"material_cfg":245141201,"material_level":70,"material_count":2,"upgrade":true},
    1245142001:{"target":245142001,"money":20000,"items":{445142001:1,441000001:10,441000002:10,441000003:10},"material_cfg":235142201,"material_level":40,"material_count":1,"upgrade":false},
    1245142101:{"target":245142101,"money":20000,"items":{},"material_cfg":245142001,"material_level":70,"material_count":2,"upgrade":true},
    1245142201:{"target":245142201,"money":20000,"items":{},"material_cfg":245142101,"material_level":70,"material_count":2,"upgrade":true},
    1245142301:{"target":245142301,"money":20000,"items":{},"material_cfg":245142201,"material_level":70,"material_count":2,"upgrade":true},
    1245151001:{"target":245151001,"money":20000,"items":{445151001:1,441000001:10,441000002:10,441000003:10},"material_cfg":235151201,"material_level":40,"material_count":1,"upgrade":false},
    1245151101:{"target":245151101,"money":20000,"items":{},"material_cfg":245151001,"material_level":70,"material_count":2,"upgrade":true},
    1245151201:{"target":245151201,"money":20000,"items":{},"material_cfg":245151101,"material_level":70,"material_count":2,"upgrade":true},
    1245151301:{"target":245151301,"money":20000,"items":{},"material_cfg":245151201,"material_level":70,"material_count":2,"upgrade":true},
    1245152001:{"target":245152001,"money":20000,"items":{445152001:1,441000001:10,441000002:10,441000003:10},"material_cfg":235152201,"material_level":40,"material_count":1,"upgrade":false},
    1245152101:{"target":245152101,"money":20000,"items":{},"material_cfg":245152001,"material_level":70,"material_count":2,"upgrade":true},
    1245152201:{"target":245152201,"money":20000,"items":{},"material_cfg":245152101,"material_level":70,"material_count":2,"upgrade":true},
    1245152301:{"target":245152301,"money":20000,"items":{},"material_cfg":245152201,"material_level":70,"material_count":2,"upgrade":true},
    1245161001:{"target":245161001,"money":20000,"items":{445161001:1,441000001:10,441000002:10,441000003:10},"material_cfg":235161201,"material_level":40,"material_count":1,"upgrade":false},
    1245161002:{"target":245161002,"money":20000,"items":{445161002:1,441000001:10,441000002:10,441000003:10},"material_cfg":235161202,"material_level":40,"material_count":1,"upgrade":false},
    1245161101:{"target":245161101,"money":20000,"items":{},"material_cfg":245161001,"material_level":70,"material_count":2,"upgrade":true},
    1245161102:{"target":245161102,"money":20000,"items":{},"material_cfg":245161002,"material_level":70,"material_count":2,"upgrade":true},
    1245161201:{"target":245161201,"money":20000,"items":{},"material_cfg":245161101,"material_level":70,"material_count":2,"upgrade":true},
    1245161202:{"target":245161202,"money":20000,"items":{},"material_cfg":245161102,"material_level":70,"material_count":2,"upgrade":true},
    1245161301:{"target":245161301,"money":20000,"items":{},"material_cfg":245161201,"material_level":70,"material_count":2,"upgrade":true},
    1245161302:{"target":245161302,"money":20000,"items":{},"material_cfg":245161202,"material_level":70,"material_count":2,"upgrade":true},
    1245162001:{"target":245162001,"money":20000,"items":{445162001:1,441000001:10,441000002:10,441000003:10},"material_cfg":235162201,"material_level":40,"material_count":1,"upgrade":false},
    1245162002:{"target":245162002,"money":20000,"items":{445162002:1,441000001:10,441000002:10,441000003:10},"material_cfg":235162202,"material_level":40,"material_count":1,"upgrade":false},
    1245162101:{"target":245162101,"money":20000,"items":{},"material_cfg":245162001,"material_level":70,"material_count":2,"upgrade":true},
    1245162102:{"target":245162102,"money":20000,"items":{},"material_cfg":245162002,"material_level":70,"material_count":2,"upgrade":true},
    1245162201:{"target":245162201,"money":20000,"items":{},"material_cfg":245162101,"material_level":70,"material_count":2,"upgrade":true},
    1245162202:{"target":245162202,"money":20000,"items":{},"material_cfg":245162102,"material_level":70,"material_count":2,"upgrade":true},
    1245162301:{"target":245162301,"money":20000,"items":{},"material_cfg":245162201,"material_level":70,"material_count":2,"upgrade":true},
    1245162302:{"target":245162302,"money":20000,"items":{},"material_cfg":245162202,"material_level":70,"material_count":2,"upgrade":true},
    1246511001:{"target":246511001,"money":20000,"items":{446511001:1,441000001:10,441000002:10,441000003:10},"material_cfg":236511201,"material_level":40,"material_count":1,"upgrade":false},
    1246511101:{"target":246511101,"money":20000,"items":{},"material_cfg":246511001,"material_level":70,"material_count":2,"upgrade":true},
    1246511201:{"target":246511201,"money":20000,"items":{},"material_cfg":246511101,"material_level":70,"material_count":2,"upgrade":true},
    1246511301:{"target":246511301,"money":20000,"items":{},"material_cfg":246511201,"material_level":70,"material_count":2,"upgrade":true},
    1246512001:{"target":246512001,"money":20000,"items":{446512001:1,441000001:10,441000002:10,441000003:10},"material_cfg":236512201,"material_level":40,"material_count":1,"upgrade":false},
    1246512101:{"target":246512101,"money":20000,"items":{},"material_cfg":246512001,"material_level":70,"material_count":2,"upgrade":true},
    1246512201:{"target":246512201,"money":20000,"items":{},"material_cfg":246512101,"material_level":70,"material_count":2,"upgrade":true},
    1246512301:{"target":246512301,"money":20000,"items":{},"material_cfg":246512201,"material_level":70,"material_count":2,"upgrade":true},
    1246541001:{"target":246541001,"money":20000,"items":{446541001:1,441000001:10,441000002:10,441000003:10},"material_cfg":236541201,"material_level":40,"material_count":1,"upgrade":false},
    1246541101:{"target":246541101,"money":20000,"items":{},"material_cfg":246541001,"material_level":70,"material_count":2,"upgrade":true},
    1246541201:{"target":246541201,"money":20000,"items":{},"material_cfg":246541101,"material_level":70,"material_count":2,"upgrade":true},
    1246541301:{"target":246541301,"money":20000,"items":{},"material_cfg":246541201,"material_level":70,"material_count":2,"upgrade":true},
    1246542001:{"target":246542001,"money":20000,"items":{446542001:1,441000001:10,441000002:10,441000003:10},"material_cfg":236542201,"material_level":40,"material_count":1,"upgrade":false},
    1246542101:{"target":246542101,"money":20000,"items":{},"material_cfg":246542001,"material_level":70,"material_count":2,"upgrade":true},
    1246542201:{"target":246542201,"money":20000,"items":{},"material_cfg":246542101,"material_level":70,"material_count":2,"upgrade":true},
    1246542301:{"target":246542301,"money":20000,"items":{},"material_cfg":246542201,"material_level":70,"material_count":2,"upgrade":true},
    1246551001:{"target":246551001,"money":20000,"items":{446551001:1,441000001:10,441000002:10,441000003:10},"material_cfg":236551201,"material_level":40,"material_count":1,"upgrade":false},
    1246551101:{"target":246551101,"money":20000,"items":{},"material_cfg":246551001,"material_level":70,"material_count":2,"upgrade":true},
    1246551201:{"target":246551201,"money":20000,"items":{},"material_cfg":246551101,"material_level":70,"material_count":2,"upgrade":true},
    1246551301:{"target":246551301,"money":20000,"items":{},"material_cfg":246551201,"material_level":70,"material_count":2,"upgrade":true},
    1246552001:{"target":246552001,"money":20000,"items":{446552001:1,441000001:10,441000002:10,441000003:10},"material_cfg":236552201,"material_level":40,"material_count":1,"upgrade":false},
    1246552101:{"target":246552101,"money":20000,"items":{},"material_cfg":246552001,"material_level":70,"material_count":2,"upgrade":true},
    1246552201:{"target":246552201,"money":20000,"items":{},"material_cfg":246552101,"material_level":70,"material_count":2,"upgrade":true},
    1246552301:{"target":246552301,"money":20000,"items":{},"material_cfg":246552201,"material_level":70,"material_count":2,"upgrade":true},
    1246561002:{"target":246561002,"money":20000,"items":{446561002:1,441000001:10,441000002:10,441000003:10},"material_cfg":236561202,"material_level":40,"material_count":1,"upgrade":false},
    1246561102:{"target":246561102,"money":20000,"items":{},"material_cfg":246561002,"material_level":70,"material_count":2,"upgrade":true},
    1246561202:{"target":246561202,"money":20000,"items":{},"material_cfg":246561102,"material_level":70,"material_count":2,"upgrade":true},
    1246561302:{"target":246561302,"money":20000,"items":{},"material_cfg":246561202,"material_level":70,"material_count":2,"upgrade":true},
    1246562002:{"target":246562002,"money":20000,"items":{446562002:1,441000001:10,441000002:10,441000003:10},"material_cfg":236562202,"material_level":40,"material_count":1,"upgrade":false},
    1246562102:{"target":246562102,"money":20000,"items":{},"material_cfg":246562002,"material_level":70,"material_count":2,"upgrade":true},
    1246562202:{"target":246562202,"money":20000,"items":{},"material_cfg":246562102,"material_level":70,"material_count":2,"upgrade":true},
    1246562302:{"target":246562302,"money":20000,"items":{},"material_cfg":246562202,"material_level":70,"material_count":2,"upgrade":true},
    1251111001:{"target":251111001,"money":40000,"items":{451111001:1,451000001:20,451000002:20,451000003:20},"material_cfg":241111301,"material_level":70,"material_count":1,"upgrade":false},
    1251111101:{"target":251111101,"money":40000,"items":{},"material_cfg":251111001,"material_level":99,"material_count":2,"upgrade":true},
    1251111201:{"target":251111201,"money":40000,"items":{},"material_cfg":251111101,"material_level":99,"material_count":2,"upgrade":true},
    1251111301:{"target":251111301,"money":40000,"items":{},"material_cfg":251111201,"material_level":99,"material_count":2,"upgrade":true},
    1251111401:{"target":251111401,"money":40000,"items":{},"material_cfg":251111301,"material_level":99,"material_count":2,"upgrade":true},
    1251112001:{"target":251112001,"money":40000,"items":{451112001:1,451000001:20,451000002:20,451000003:20},"material_cfg":241112301,"material_level":70,"material_count":1,"upgrade":false},
    1251112101:{"target":251112101,"money":40000,"items":{},"material_cfg":251112001,"material_level":99,"material_count":2,"upgrade":true},
    1251112201:{"target":251112201,"money":40000,"items":{},"material_cfg":251112101,"material_level":99,"material_count":2,"upgrade":true},
    1251112301:{"target":251112301,"money":40000,"items":{},"material_cfg":251112201,"material_level":99,"material_count":2,"upgrade":true},
    1251112401:{"target":251112401,"money":40000,"items":{},"material_cfg":251112301,"material_level":99,"material_count":2,"upgrade":true},
    1251121001:{"target":251121001,"money":40000,"items":{451121001:1,451000001:20,451000002:20,451000003:20},"material_cfg":241121301,"material_level":70,"material_count":1,"upgrade":false},
    1251121101:{"target":251121101,"money":40000,"items":{},"material_cfg":251121001,"material_level":99,"material_count":2,"upgrade":true},
    1251121201:{"target":251121201,"money":40000,"items":{},"material_cfg":251121101,"material_level":99,"material_count":2,"upgrade":true},
    1251121301:{"target":251121301,"money":40000,"items":{},"material_cfg":251121201,"material_level":99,"material_count":2,"upgrade":true},
    1251121401:{"target":251121401,"money":40000,"items":{},"material_cfg":251121301,"material_level":99,"material_count":2,"upgrade":true},
    1251122001:{"target":251122001,"money":40000,"items":{451122001:1,451000001:20,451000002:20,451000003:20},"material_cfg":241122301,"material_level":70,"material_count":1,"upgrade":false},
    1251122101:{"target":251122101,"money":40000,"items":{},"material_cfg":251122001,"material_level":99,"material_count":2,"upgrade":true},
    1251122201:{"target":251122201,"money":40000,"items":{},"material_cfg":251122101,"material_level":99,"material_count":2,"upgrade":true},
    1251122301:{"target":251122301,"money":40000,"items":{},"material_cfg":251122201,"material_level":99,"material_count":2,"upgrade":true},
    1251122401:{"target":251122401,"money":40000,"items":{},"material_cfg":251122301,"material_level":99,"material_count":2,"upgrade":true},
    1251131001:{"target":251131001,"money":40000,"items":{451131001:1,451000001:20,451000002:20,451000003:20},"material_cfg":241131301,"material_level":70,"material_count":1,"upgrade":false},
    1251131101:{"target":251131101,"money":40000,"items":{},"material_cfg":251131001,"material_level":99,"material_count":2,"upgrade":true},
    1251131201:{"target":251131201,"money":40000,"items":{},"material_cfg":251131101,"material_level":99,"material_count":2,"upgrade":true},
    1251131301:{"target":251131301,"money":40000,"items":{},"material_cfg":251131201,"material_level":99,"material_count":2,"upgrade":true},
    1251131401:{"target":251131401,"money":40000,"items":{},"material_cfg":251131301,"material_level":99,"material_count":2,"upgrade":true},
    1251132001:{"target":251132001,"money":40000,"items":{451132001:1,451000001:20,451000002:20,451000003:20},"material_cfg":241132301,"material_level":70,"material_count":1,"upgrade":false},
    1251132101:{"target":251132101,"money":40000,"items":{},"material_cfg":251132001,"material_level":99,"material_count":2,"upgrade":true},
    1251132201:{"target":251132201,"money":40000,"items":{},"material_cfg":251132101,"material_level":99,"material_count":2,"upgrade":true},
    1251132301:{"target":251132301,"money":40000,"items":{},"material_cfg":251132201,"material_level":99,"material_count":2,"upgrade":true},
    1251132401:{"target":251132401,"money":40000,"items":{},"material_cfg":251132301,"material_level":99,"material_count":2,"upgrade":true},
    1251141001:{"target":251141001,"money":40000,"items":{451141001:1,451000001:20,451000002:20,451000003:20},"material_cfg":241141301,"material_level":70,"material_count":1,"upgrade":false},
    1251141101:{"target":251141101,"money":40000,"items":{},"material_cfg":251141001,"material_level":99,"material_count":2,"upgrade":true},
    1251141201:{"target":251141201,"money":40000,"items":{},"material_cfg":251141101,"material_level":99,"material_count":2,"upgrade":true},
    1251141301:{"target":251141301,"money":40000,"items":{},"material_cfg":251141201,"material_level":99,"material_count":2,"upgrade":true},
    1251141401:{"target":251141401,"money":40000,"items":{},"material_cfg":251141301,"material_level":99,"material_count":2,"upgrade":true},
    1251142001:{"target":251142001,"money":40000,"items":{451142001:1,451000001:20,451000002:20,451000003:20},"material_cfg":241142301,"material_level":70,"material_count":1,"upgrade":false},
    1251142101:{"target":251142101,"money":40000,"items":{},"material_cfg":251142001,"material_level":99,"material_count":2,"upgrade":true},
    1251142201:{"target":251142201,"money":40000,"items":{},"material_cfg":251142101,"material_level":99,"material_count":2,"upgrade":true},
    1251142301:{"target":251142301,"money":40000,"items":{},"material_cfg":251142201,"material_level":99,"material_count":2,"upgrade":true},
    1251142401:{"target":251142401,"money":40000,"items":{},"material_cfg":251142301,"material_level":99,"material_count":2,"upgrade":true},
    1251161001:{"target":251161001,"money":40000,"items":{451161001:1,451000001:20,451000002:20,451000003:20},"material_cfg":241161301,"material_level":70,"material_count":1,"upgrade":false},
    1251161101:{"target":251161101,"money":40000,"items":{},"material_cfg":251161001,"material_level":99,"material_count":2,"upgrade":true},
    1251161201:{"target":251161201,"money":40000,"items":{},"material_cfg":251161101,"material_level":99,"material_count":2,"upgrade":true},
    1251161301:{"target":251161301,"money":40000,"items":{},"material_cfg":251161201,"material_level":99,"material_count":2,"upgrade":true},
    1251161401:{"target":251161401,"money":40000,"items":{},"material_cfg":251161301,"material_level":99,"material_count":2,"upgrade":true},
    1251162001:{"target":251162001,"money":40000,"items":{451162001:1,451000001:20,451000002:20,451000003:20},"material_cfg":241162301,"material_level":70,"material_count":1,"upgrade":false},
    1251162101:{"target":251162101,"money":40000,"items":{},"material_cfg":251162001,"material_level":99,"material_count":2,"upgrade":true},
    1251162201:{"target":251162201,"money":40000,"items":{},"material_cfg":251162101,"material_level":99,"material_count":2,"upgrade":true},
    1251162301:{"target":251162301,"money":40000,"items":{},"material_cfg":251162201,"material_level":99,"material_count":2,"upgrade":true},
    1251162401:{"target":251162401,"money":40000,"items":{},"material_cfg":251162301,"material_level":99,"material_count":2,"upgrade":true},
    1252211001:{"target":252211001,"money":40000,"items":{452211001:1,451000001:20,451000002:20,451000003:20},"material_cfg":242211301,"material_level":70,"material_count":1,"upgrade":false},
    1252211101:{"target":252211101,"money":40000,"items":{},"material_cfg":252211001,"material_level":99,"material_count":2,"upgrade":true},
    1252211201:{"target":252211201,"money":40000,"items":{},"material_cfg":252211101,"material_level":99,"material_count":2,"upgrade":true},
    1252211301:{"target":252211301,"money":40000,"items":{},"material_cfg":252211201,"material_level":99,"material_count":2,"upgrade":true},
    1252211401:{"target":252211401,"money":40000,"items":{},"material_cfg":252211301,"material_level":99,"material_count":2,"upgrade":true},
    1252212001:{"target":252212001,"money":40000,"items":{452212001:1,451000001:20,451000002:20,451000003:20},"material_cfg":242212301,"material_level":70,"material_count":1,"upgrade":false},
    1252212101:{"target":252212101,"money":40000,"items":{},"material_cfg":252212001,"material_level":99,"material_count":2,"upgrade":true},
    1252212201:{"target":252212201,"money":40000,"items":{},"material_cfg":252212101,"material_level":99,"material_count":2,"upgrade":true},
    1252212301:{"target":252212301,"money":40000,"items":{},"material_cfg":252212201,"material_level":99,"material_count":2,"upgrade":true},
    1252212401:{"target":252212401,"money":40000,"items":{},"material_cfg":252212301,"material_level":99,"material_count":2,"upgrade":true},
    1252241001:{"target":252241001,"money":40000,"items":{452241001:1,451000001:20,451000002:20,451000003:20},"material_cfg":242241301,"material_level":70,"material_count":1,"upgrade":false},
    1252241101:{"target":252241101,"money":40000,"items":{},"material_cfg":252241001,"material_level":99,"material_count":2,"upgrade":true},
    1252241201:{"target":252241201,"money":40000,"items":{},"material_cfg":252241101,"material_level":99,"material_count":2,"upgrade":true},
    1252241301:{"target":252241301,"money":40000,"items":{},"material_cfg":252241201,"material_level":99,"material_count":2,"upgrade":true},
    1252241401:{"target":252241401,"money":40000,"items":{},"material_cfg":252241301,"material_level":99,"material_count":2,"upgrade":true},
    1252242001:{"target":252242001,"money":40000,"items":{452242001:1,451000001:20,451000002:20,451000003:20},"material_cfg":242242301,"material_level":70,"material_count":1,"upgrade":false},
    1252242101:{"target":252242101,"money":40000,"items":{},"material_cfg":252242001,"material_level":99,"material_count":2,"upgrade":true},
    1252242201:{"target":252242201,"money":40000,"items":{},"material_cfg":252242101,"material_level":99,"material_count":2,"upgrade":true},
    1252242301:{"target":252242301,"money":40000,"items":{},"material_cfg":252242201,"material_level":99,"material_count":2,"upgrade":true},
    1252242401:{"target":252242401,"money":40000,"items":{},"material_cfg":252242301,"material_level":99,"material_count":2,"upgrade":true},
    1252251001:{"target":252251001,"money":40000,"items":{452251001:1,451000001:20,451000002:20,451000003:20},"material_cfg":242251301,"material_level":70,"material_count":1,"upgrade":false},
    1252251101:{"target":252251101,"money":40000,"items":{},"material_cfg":252251001,"material_level":99,"material_count":2,"upgrade":true},
    1252251201:{"target":252251201,"money":40000,"items":{},"material_cfg":252251101,"material_level":99,"material_count":2,"upgrade":true},
    1252251301:{"target":252251301,"money":40000,"items":{},"material_cfg":252251201,"material_level":99,"material_count":2,"upgrade":true},
    1252251401:{"target":252251401,"money":40000,"items":{},"material_cfg":252251301,"material_level":99,"material_count":2,"upgrade":true},
    1252252001:{"target":252252001,"money":40000,"items":{452252001:1,451000001:20,451000002:20,451000003:20},"material_cfg":242252301,"material_level":70,"material_count":1,"upgrade":false},
    1252252101:{"target":252252101,"money":40000,"items":{},"material_cfg":252252001,"material_level":99,"material_count":2,"upgrade":true},
    1252252201:{"target":252252201,"money":40000,"items":{},"material_cfg":252252101,"material_level":99,"material_count":2,"upgrade":true},
    1252252301:{"target":252252301,"money":40000,"items":{},"material_cfg":252252201,"material_level":99,"material_count":2,"upgrade":true},
    1252252401:{"target":252252401,"money":40000,"items":{},"material_cfg":252252301,"material_level":99,"material_count":2,"upgrade":true},
    1253311001:{"target":253311001,"money":40000,"items":{453311001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243311301,"material_level":70,"material_count":1,"upgrade":false},
    1253311101:{"target":253311101,"money":40000,"items":{},"material_cfg":253311001,"material_level":99,"material_count":2,"upgrade":true},
    1253311201:{"target":253311201,"money":40000,"items":{},"material_cfg":253311101,"material_level":99,"material_count":2,"upgrade":true},
    1253311301:{"target":253311301,"money":40000,"items":{},"material_cfg":253311201,"material_level":99,"material_count":2,"upgrade":true},
    1253311401:{"target":253311401,"money":40000,"items":{},"material_cfg":253311301,"material_level":99,"material_count":2,"upgrade":true},
    1253312001:{"target":253312001,"money":40000,"items":{453312001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243312301,"material_level":70,"material_count":1,"upgrade":false},
    1253312101:{"target":253312101,"money":40000,"items":{},"material_cfg":253312001,"material_level":99,"material_count":2,"upgrade":true},
    1253312201:{"target":253312201,"money":40000,"items":{},"material_cfg":253312101,"material_level":99,"material_count":2,"upgrade":true},
    1253312301:{"target":253312301,"money":40000,"items":{},"material_cfg":253312201,"material_level":99,"material_count":2,"upgrade":true},
    1253312401:{"target":253312401,"money":40000,"items":{},"material_cfg":253312301,"material_level":99,"material_count":2,"upgrade":true},
    1253331001:{"target":253331001,"money":40000,"items":{453331001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243331301,"material_level":70,"material_count":1,"upgrade":false},
    1253331101:{"target":253331101,"money":40000,"items":{},"material_cfg":253331001,"material_level":99,"material_count":2,"upgrade":true},
    1253331201:{"target":253331201,"money":40000,"items":{},"material_cfg":253331101,"material_level":99,"material_count":2,"upgrade":true},
    1253331301:{"target":253331301,"money":40000,"items":{},"material_cfg":253331201,"material_level":99,"material_count":2,"upgrade":true},
    1253331401:{"target":253331401,"money":40000,"items":{},"material_cfg":253331301,"material_level":99,"material_count":2,"upgrade":true},
    1253332001:{"target":253332001,"money":40000,"items":{453332001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243332301,"material_level":70,"material_count":1,"upgrade":false},
    1253332101:{"target":253332101,"money":40000,"items":{},"material_cfg":253332001,"material_level":99,"material_count":2,"upgrade":true},
    1253332201:{"target":253332201,"money":40000,"items":{},"material_cfg":253332101,"material_level":99,"material_count":2,"upgrade":true},
    1253332301:{"target":253332301,"money":40000,"items":{},"material_cfg":253332201,"material_level":99,"material_count":2,"upgrade":true},
    1253332401:{"target":253332401,"money":40000,"items":{},"material_cfg":253332301,"material_level":99,"material_count":2,"upgrade":true},
    1253341001:{"target":253341001,"money":40000,"items":{453341001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243341301,"material_level":70,"material_count":1,"upgrade":false},
    1253341101:{"target":253341101,"money":40000,"items":{},"material_cfg":253341001,"material_level":99,"material_count":2,"upgrade":true},
    1253341201:{"target":253341201,"money":40000,"items":{},"material_cfg":253341101,"material_level":99,"material_count":2,"upgrade":true},
    1253341301:{"target":253341301,"money":40000,"items":{},"material_cfg":253341201,"material_level":99,"material_count":2,"upgrade":true},
    1253341401:{"target":253341401,"money":40000,"items":{},"material_cfg":253341301,"material_level":99,"material_count":2,"upgrade":true},
    1253342001:{"target":253342001,"money":40000,"items":{453342001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243342301,"material_level":70,"material_count":1,"upgrade":false},
    1253342101:{"target":253342101,"money":40000,"items":{},"material_cfg":253342001,"material_level":99,"material_count":2,"upgrade":true},
    1253342201:{"target":253342201,"money":40000,"items":{},"material_cfg":253342101,"material_level":99,"material_count":2,"upgrade":true},
    1253342301:{"target":253342301,"money":40000,"items":{},"material_cfg":253342201,"material_level":99,"material_count":2,"upgrade":true},
    1253342401:{"target":253342401,"money":40000,"items":{},"material_cfg":253342301,"material_level":99,"material_count":2,"upgrade":true},
    1253351001:{"target":253351001,"money":40000,"items":{453351001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243351301,"material_level":70,"material_count":1,"upgrade":false},
    1253351101:{"target":253351101,"money":40000,"items":{},"material_cfg":253351001,"material_level":99,"material_count":2,"upgrade":true},
    1253351201:{"target":253351201,"money":40000,"items":{},"material_cfg":253351101,"material_level":99,"material_count":2,"upgrade":true},
    1253351301:{"target":253351301,"money":40000,"items":{},"material_cfg":253351201,"material_level":99,"material_count":2,"upgrade":true},
    1253351401:{"target":253351401,"money":40000,"items":{},"material_cfg":253351301,"material_level":99,"material_count":2,"upgrade":true},
    1253352001:{"target":253352001,"money":40000,"items":{453352001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243352301,"material_level":70,"material_count":1,"upgrade":false},
    1253352101:{"target":253352101,"money":40000,"items":{},"material_cfg":253352001,"material_level":99,"material_count":2,"upgrade":true},
    1253352201:{"target":253352201,"money":40000,"items":{},"material_cfg":253352101,"material_level":99,"material_count":2,"upgrade":true},
    1253352301:{"target":253352301,"money":40000,"items":{},"material_cfg":253352201,"material_level":99,"material_count":2,"upgrade":true},
    1253352401:{"target":253352401,"money":40000,"items":{},"material_cfg":253352301,"material_level":99,"material_count":2,"upgrade":true},
    1253361001:{"target":253361001,"money":40000,"items":{453361001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243361301,"material_level":70,"material_count":1,"upgrade":false},
    1253361101:{"target":253361101,"money":40000,"items":{},"material_cfg":253361001,"material_level":99,"material_count":2,"upgrade":true},
    1253361201:{"target":253361201,"money":40000,"items":{},"material_cfg":253361101,"material_level":99,"material_count":2,"upgrade":true},
    1253361301:{"target":253361301,"money":40000,"items":{},"material_cfg":253361201,"material_level":99,"material_count":2,"upgrade":true},
    1253361401:{"target":253361401,"money":40000,"items":{},"material_cfg":253361301,"material_level":99,"material_count":2,"upgrade":true},
    1253362001:{"target":253362001,"money":40000,"items":{453362001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243362301,"material_level":70,"material_count":1,"upgrade":false},
    1253362101:{"target":253362101,"money":40000,"items":{},"material_cfg":253362001,"material_level":99,"material_count":2,"upgrade":true},
    1253362201:{"target":253362201,"money":40000,"items":{},"material_cfg":253362101,"material_level":99,"material_count":2,"upgrade":true},
    1253362301:{"target":253362301,"money":40000,"items":{},"material_cfg":253362201,"material_level":99,"material_count":2,"upgrade":true},
    1253362401:{"target":253362401,"money":40000,"items":{},"material_cfg":253362301,"material_level":99,"material_count":2,"upgrade":true},
    1254411001:{"target":254411001,"money":40000,"items":{454411001:1,451000001:20,451000002:20,451000003:20},"material_cfg":244411301,"material_level":70,"material_count":1,"upgrade":false},
    1254411101:{"target":254411101,"money":40000,"items":{},"material_cfg":254411001,"material_level":99,"material_count":2,"upgrade":true},
    1254411201:{"target":254411201,"money":40000,"items":{},"material_cfg":254411101,"material_level":99,"material_count":2,"upgrade":true},
    1254411301:{"target":254411301,"money":40000,"items":{},"material_cfg":254411201,"material_level":99,"material_count":2,"upgrade":true},
    1254411401:{"target":254411401,"money":40000,"items":{},"material_cfg":254411301,"material_level":99,"material_count":2,"upgrade":true},
    1254412001:{"target":254412001,"money":40000,"items":{454412001:1,451000001:20,451000002:20,451000003:20},"material_cfg":244412301,"material_level":70,"material_count":1,"upgrade":false},
    1254412101:{"target":254412101,"money":40000,"items":{},"material_cfg":254412001,"material_level":99,"material_count":2,"upgrade":true},
    1254412201:{"target":254412201,"money":40000,"items":{},"material_cfg":254412101,"material_level":99,"material_count":2,"upgrade":true},
    1254412301:{"target":254412301,"money":40000,"items":{},"material_cfg":254412201,"material_level":99,"material_count":2,"upgrade":true},
    1254412401:{"target":254412401,"money":40000,"items":{},"material_cfg":254412301,"material_level":99,"material_count":2,"upgrade":true},
    1254441001:{"target":254441001,"money":40000,"items":{454441001:1,451000001:20,451000002:20,451000003:20},"material_cfg":244441301,"material_level":70,"material_count":1,"upgrade":false},
    1254441101:{"target":254441101,"money":40000,"items":{},"material_cfg":254441001,"material_level":99,"material_count":2,"upgrade":true},
    1254441201:{"target":254441201,"money":40000,"items":{},"material_cfg":254441101,"material_level":99,"material_count":2,"upgrade":true},
    1254441301:{"target":254441301,"money":40000,"items":{},"material_cfg":254441201,"material_level":99,"material_count":2,"upgrade":true},
    1254441401:{"target":254441401,"money":40000,"items":{},"material_cfg":254441301,"material_level":99,"material_count":2,"upgrade":true},
    1254442001:{"target":254442001,"money":40000,"items":{454442001:1,451000001:20,451000002:20,451000003:20},"material_cfg":244442301,"material_level":70,"material_count":1,"upgrade":false},
    1254442101:{"target":254442101,"money":40000,"items":{},"material_cfg":254442001,"material_level":99,"material_count":2,"upgrade":true},
    1254442201:{"target":254442201,"money":40000,"items":{},"material_cfg":254442101,"material_level":99,"material_count":2,"upgrade":true},
    1254442301:{"target":254442301,"money":40000,"items":{},"material_cfg":254442201,"material_level":99,"material_count":2,"upgrade":true},
    1254442401:{"target":254442401,"money":40000,"items":{},"material_cfg":254442301,"material_level":99,"material_count":2,"upgrade":true},
    1254461001:{"target":254461001,"money":40000,"items":{454461001:1,451000001:20,451000002:20,451000003:20},"material_cfg":244461301,"material_level":70,"material_count":1,"upgrade":false},
    1254461101:{"target":254461101,"money":40000,"items":{},"material_cfg":254461001,"material_level":99,"material_count":2,"upgrade":true},
    1254461201:{"target":254461201,"money":40000,"items":{},"material_cfg":254461101,"material_level":99,"material_count":2,"upgrade":true},
    1254461301:{"target":254461301,"money":40000,"items":{},"material_cfg":254461201,"material_level":99,"material_count":2,"upgrade":true},
    1254461401:{"target":254461401,"money":40000,"items":{},"material_cfg":254461301,"material_level":99,"material_count":2,"upgrade":true},
    1254462001:{"target":254462001,"money":40000,"items":{454462001:1,451000001:20,451000002:20,451000003:20},"material_cfg":244462301,"material_level":70,"material_count":1,"upgrade":false},
    1254462101:{"target":254462101,"money":40000,"items":{},"material_cfg":254462001,"material_level":99,"material_count":2,"upgrade":true},
    1254462201:{"target":254462201,"money":40000,"items":{},"material_cfg":254462101,"material_level":99,"material_count":2,"upgrade":true},
    1254462301:{"target":254462301,"money":40000,"items":{},"material_cfg":254462201,"material_level":99,"material_count":2,"upgrade":true},
    1254462401:{"target":254462401,"money":40000,"items":{},"material_cfg":254462301,"material_level":99,"material_count":2,"upgrade":true},
    1255141001:{"target":255141001,"money":40000,"items":{455141001:1,451000001:20,451000002:20,451000003:20},"material_cfg":245141301,"material_level":70,"material_count":1,"upgrade":false},
    1255141101:{"target":255141101,"money":40000,"items":{},"material_cfg":255141001,"material_level":99,"material_count":2,"upgrade":true},
    1255141201:{"target":255141201,"money":40000,"items":{},"material_cfg":255141101,"material_level":99,"material_count":2,"upgrade":true},
    1255141301:{"target":255141301,"money":40000,"items":{},"material_cfg":255141201,"material_level":99,"material_count":2,"upgrade":true},
    1255141401:{"target":255141401,"money":40000,"items":{},"material_cfg":255141301,"material_level":99,"material_count":2,"upgrade":true},
    1255142001:{"target":255142001,"money":40000,"items":{455142001:1,451000001:20,451000002:20,451000003:20},"material_cfg":245142301,"material_level":70,"material_count":1,"upgrade":false},
    1255142101:{"target":255142101,"money":40000,"items":{},"material_cfg":255142001,"material_level":99,"material_count":2,"upgrade":true},
    1255142201:{"target":255142201,"money":40000,"items":{},"material_cfg":255142101,"material_level":99,"material_count":2,"upgrade":true},
    1255142301:{"target":255142301,"money":40000,"items":{},"material_cfg":255142201,"material_level":99,"material_count":2,"upgrade":true},
    1255142401:{"target":255142401,"money":40000,"items":{},"material_cfg":255142301,"material_level":99,"material_count":2,"upgrade":true},
    1255151001:{"target":255151001,"money":40000,"items":{455151001:1,451000001:20,451000002:20,451000003:20},"material_cfg":245151301,"material_level":70,"material_count":1,"upgrade":false},
    1255151101:{"target":255151101,"money":40000,"items":{},"material_cfg":255151001,"material_level":99,"material_count":2,"upgrade":true},
    1255151201:{"target":255151201,"money":40000,"items":{},"material_cfg":255151101,"material_level":99,"material_count":2,"upgrade":true},
    1255151301:{"target":255151301,"money":40000,"items":{},"material_cfg":255151201,"material_level":99,"material_count":2,"upgrade":true},
    1255151401:{"target":255151401,"money":40000,"items":{},"material_cfg":255151301,"material_level":99,"material_count":2,"upgrade":true},
    1255152001:{"target":255152001,"money":40000,"items":{455152001:1,451000001:20,451000002:20,451000003:20},"material_cfg":245152301,"material_level":70,"material_count":1,"upgrade":false},
    1255152101:{"target":255152101,"money":40000,"items":{},"material_cfg":255152001,"material_level":99,"material_count":2,"upgrade":true},
    1255152201:{"target":255152201,"money":40000,"items":{},"material_cfg":255152101,"material_level":99,"material_count":2,"upgrade":true},
    1255152301:{"target":255152301,"money":40000,"items":{},"material_cfg":255152201,"material_level":99,"material_count":2,"upgrade":true},
    1255152401:{"target":255152401,"money":40000,"items":{},"material_cfg":255152301,"material_level":99,"material_count":2,"upgrade":true},
    1255161001:{"target":255161001,"money":40000,"items":{455161001:1,451000001:20,451000002:20,451000003:20},"material_cfg":245161301,"material_level":70,"material_count":1,"upgrade":false},
    1255161002:{"target":255161002,"money":40000,"items":{455161002:1,451000001:20,451000002:20,451000003:20},"material_cfg":245161302,"material_level":70,"material_count":1,"upgrade":false},
    1255161101:{"target":255161101,"money":40000,"items":{},"material_cfg":255161001,"material_level":99,"material_count":2,"upgrade":true},
    1255161102:{"target":255161102,"money":40000,"items":{},"material_cfg":255161002,"material_level":99,"material_count":2,"upgrade":true},
    1255161201:{"target":255161201,"money":40000,"items":{},"material_cfg":255161101,"material_level":99,"material_count":2,"upgrade":true},
    1255161202:{"target":255161202,"money":40000,"items":{},"material_cfg":255161102,"material_level":99,"material_count":2,"upgrade":true},
    1255161301:{"target":255161301,"money":40000,"items":{},"material_cfg":255161201,"material_level":99,"material_count":2,"upgrade":true},
    1255161302:{"target":255161302,"money":40000,"items":{},"material_cfg":255161202,"material_level":99,"material_count":2,"upgrade":true},
    1255161401:{"target":255161401,"money":40000,"items":{},"material_cfg":255161301,"material_level":99,"material_count":2,"upgrade":true},
    1255161402:{"target":255161402,"money":40000,"items":{},"material_cfg":255161302,"material_level":99,"material_count":2,"upgrade":true},
    1255162001:{"target":255162001,"money":40000,"items":{455162001:1,451000001:20,451000002:20,451000003:20},"material_cfg":245162301,"material_level":70,"material_count":1,"upgrade":false},
    1255162002:{"target":255162002,"money":40000,"items":{455162002:1,451000001:20,451000002:20,451000003:20},"material_cfg":245162302,"material_level":70,"material_count":1,"upgrade":false},
    1255162101:{"target":255162101,"money":40000,"items":{},"material_cfg":255162001,"material_level":99,"material_count":2,"upgrade":true},
    1255162102:{"target":255162102,"money":40000,"items":{},"material_cfg":255162002,"material_level":99,"material_count":2,"upgrade":true},
    1255162201:{"target":255162201,"money":40000,"items":{},"material_cfg":255162101,"material_level":99,"material_count":2,"upgrade":true},
    1255162202:{"target":255162202,"money":40000,"items":{},"material_cfg":255162102,"material_level":99,"material_count":2,"upgrade":true},
    1255162301:{"target":255162301,"money":40000,"items":{},"material_cfg":255162201,"material_level":99,"material_count":2,"upgrade":true},
    1255162302:{"target":255162302,"money":40000,"items":{},"material_cfg":255162202,"material_level":99,"material_count":2,"upgrade":true},
    1255162401:{"target":255162401,"money":40000,"items":{},"material_cfg":255162301,"material_level":99,"material_count":2,"upgrade":true},
    1255162402:{"target":255162402,"money":40000,"items":{},"material_cfg":255162302,"material_level":99,"material_count":2,"upgrade":true},
    1256511001:{"target":256511001,"money":40000,"items":{456511001:1,451000001:20,451000002:20,451000003:20},"material_cfg":246511301,"material_level":70,"material_count":1,"upgrade":false},
    1256511101:{"target":256511101,"money":40000,"items":{},"material_cfg":256511001,"material_level":99,"material_count":2,"upgrade":true},
    1256511201:{"target":256511201,"money":40000,"items":{},"material_cfg":256511101,"material_level":99,"material_count":2,"upgrade":true},
    1256511301:{"target":256511301,"money":40000,"items":{},"material_cfg":256511201,"material_level":99,"material_count":2,"upgrade":true},
    1256511401:{"target":256511401,"money":40000,"items":{},"material_cfg":256511301,"material_level":99,"material_count":2,"upgrade":true},
    1256512001:{"target":256512001,"money":40000,"items":{456512001:1,451000001:20,451000002:20,451000003:20},"material_cfg":246512301,"material_level":70,"material_count":1,"upgrade":false},
    1256512101:{"target":256512101,"money":40000,"items":{},"material_cfg":256512001,"material_level":99,"material_count":2,"upgrade":true},
    1256512201:{"target":256512201,"money":40000,"items":{},"material_cfg":256512101,"material_level":99,"material_count":2,"upgrade":true},
    1256512301:{"target":256512301,"money":40000,"items":{},"material_cfg":256512201,"material_level":99,"material_count":2,"upgrade":true},
    1256512401:{"target":256512401,"money":40000,"items":{},"material_cfg":256512301,"material_level":99,"material_count":2,"upgrade":true},
    1256541001:{"target":256541001,"money":40000,"items":{456541001:1,451000001:20,451000002:20,451000003:20},"material_cfg":246541301,"material_level":70,"material_count":1,"upgrade":false},
    1256541101:{"target":256541101,"money":40000,"items":{},"material_cfg":256541001,"material_level":99,"material_count":2,"upgrade":true},
    1256541201:{"target":256541201,"money":40000,"items":{},"material_cfg":256541101,"material_level":99,"material_count":2,"upgrade":true},
    1256541301:{"target":256541301,"money":40000,"items":{},"material_cfg":256541201,"material_level":99,"material_count":2,"upgrade":true},
    1256541401:{"target":256541401,"money":40000,"items":{},"material_cfg":256541301,"material_level":99,"material_count":2,"upgrade":true},
    1256542001:{"target":256542001,"money":40000,"items":{456542001:1,451000001:20,451000002:20,451000003:20},"material_cfg":246542301,"material_level":70,"material_count":1,"upgrade":false},
    1256542101:{"target":256542101,"money":40000,"items":{},"material_cfg":256542001,"material_level":99,"material_count":2,"upgrade":true},
    1256542201:{"target":256542201,"money":40000,"items":{},"material_cfg":256542101,"material_level":99,"material_count":2,"upgrade":true},
    1256542301:{"target":256542301,"money":40000,"items":{},"material_cfg":256542201,"material_level":99,"material_count":2,"upgrade":true},
    1256542401:{"target":256542401,"money":40000,"items":{},"material_cfg":256542301,"material_level":99,"material_count":2,"upgrade":true},
    1256551001:{"target":256551001,"money":40000,"items":{456551001:1,451000001:20,451000002:20,451000003:20},"material_cfg":246551301,"material_level":70,"material_count":1,"upgrade":false},
    1256551101:{"target":256551101,"money":40000,"items":{},"material_cfg":256551001,"material_level":99,"material_count":2,"upgrade":true},
    1256551201:{"target":256551201,"money":40000,"items":{},"material_cfg":256551101,"material_level":99,"material_count":2,"upgrade":true},
    1256551301:{"target":256551301,"money":40000,"items":{},"material_cfg":256551201,"material_level":99,"material_count":2,"upgrade":true},
    1256551401:{"target":256551401,"money":40000,"items":{},"material_cfg":256551301,"material_level":99,"material_count":2,"upgrade":true},
    1256552001:{"target":256552001,"money":40000,"items":{456552001:1,451000001:20,451000002:20,451000003:20},"material_cfg":246552301,"material_level":70,"material_count":1,"upgrade":false},
    1256552101:{"target":256552101,"money":40000,"items":{},"material_cfg":256552001,"material_level":99,"material_count":2,"upgrade":true},
    1256552201:{"target":256552201,"money":40000,"items":{},"material_cfg":256552101,"material_level":99,"material_count":2,"upgrade":true},
    1256552301:{"target":256552301,"money":40000,"items":{},"material_cfg":256552201,"material_level":99,"material_count":2,"upgrade":true},
    1256552401:{"target":256552401,"money":40000,"items":{},"material_cfg":256552301,"material_level":99,"material_count":2,"upgrade":true},
    1256561002:{"target":256561002,"money":40000,"items":{456561002:1,451000001:20,451000002:20,451000003:20},"material_cfg":246561302,"material_level":70,"material_count":1,"upgrade":false},
    1256561102:{"target":256561102,"money":40000,"items":{},"material_cfg":256561002,"material_level":99,"material_count":2,"upgrade":true},
    1256561202:{"target":256561202,"money":40000,"items":{},"material_cfg":256561102,"material_level":99,"material_count":2,"upgrade":true},
    1256561302:{"target":256561302,"money":40000,"items":{},"material_cfg":256561202,"material_level":99,"material_count":2,"upgrade":true},
    1256561402:{"target":256561402,"money":40000,"items":{},"material_cfg":256561302,"material_level":99,"material_count":2,"upgrade":true},
    1256562002:{"target":256562002,"money":40000,"items":{456562002:1,451000001:20,451000002:20,451000003:20},"material_cfg":246562302,"material_level":70,"material_count":1,"upgrade":false},
    1256562102:{"target":256562102,"money":40000,"items":{},"material_cfg":256562002,"material_level":99,"material_count":2,"upgrade":true},
    1256562202:{"target":256562202,"money":40000,"items":{},"material_cfg":256562102,"material_level":99,"material_count":2,"upgrade":true},
    1256562302:{"target":256562302,"money":40000,"items":{},"material_cfg":256562202,"material_level":99,"material_count":2,"upgrade":true},
    1256562402:{"target":256562402,"money":40000,"items":{},"material_cfg":256562302,"material_level":99,"material_count":2,"upgrade":true}
}
const ASSISTANT_MAKE_RECIPES={
    1237100101:{"target":237100101,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100001,"level":1,"count":5}],"primary_cfg":237100001,"primary_level":1,"material_count":5,"upgrade":true},
    1237100102:{"target":237100102,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100002,"level":1,"count":5}],"primary_cfg":237100002,"primary_level":1,"material_count":5,"upgrade":true},
    1237100201:{"target":237100201,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100101,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":237100101,"primary_level":1,"material_count":5,"upgrade":true},
    1237100202:{"target":237100202,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100102,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":237100102,"primary_level":1,"material_count":5,"upgrade":true},
    1237100301:{"target":237100301,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100201,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":237100201,"primary_level":1,"material_count":5,"upgrade":true},
    1237100302:{"target":237100302,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100202,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":237100202,"primary_level":1,"material_count":5,"upgrade":true},
    1237100401:{"target":237100401,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100301,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":237100301,"primary_level":1,"material_count":5,"upgrade":true},
    1237100402:{"target":237100402,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100302,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":237100302,"primary_level":1,"material_count":5,"upgrade":true},
    1237100501:{"target":237100501,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100401,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":237100401,"primary_level":1,"material_count":5,"upgrade":true},
    1237100502:{"target":237100502,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100402,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":237100402,"primary_level":1,"material_count":5,"upgrade":true},
    1237100601:{"target":237100601,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100501,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":237100501,"primary_level":1,"material_count":5,"upgrade":true},
    1237100602:{"target":237100602,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100502,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":237100502,"primary_level":1,"material_count":5,"upgrade":true},
    1237100701:{"target":237100701,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100601,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":237100601,"primary_level":1,"material_count":5,"upgrade":true},
    1237100702:{"target":237100702,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100602,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":237100602,"primary_level":1,"material_count":5,"upgrade":true},
    1237100801:{"target":237100801,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100701,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":237100701,"primary_level":1,"material_count":5,"upgrade":true},
    1237100802:{"target":237100802,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100702,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":237100702,"primary_level":1,"material_count":5,"upgrade":true},
    1237100901:{"target":237100901,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100801,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":237100801,"primary_level":1,"material_count":5,"upgrade":true},
    1237100902:{"target":237100902,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100802,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":237100802,"primary_level":1,"material_count":5,"upgrade":true},
    1237200101:{"target":237200101,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200001,"level":1,"count":5}],"primary_cfg":237200001,"primary_level":1,"material_count":5,"upgrade":true},
    1237200102:{"target":237200102,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200002,"level":1,"count":5}],"primary_cfg":237200002,"primary_level":1,"material_count":5,"upgrade":true},
    1237200201:{"target":237200201,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200101,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":237200101,"primary_level":1,"material_count":5,"upgrade":true},
    1237200202:{"target":237200202,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200102,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":237200102,"primary_level":1,"material_count":5,"upgrade":true},
    1237200301:{"target":237200301,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200201,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":237200201,"primary_level":1,"material_count":5,"upgrade":true},
    1237200302:{"target":237200302,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200202,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":237200202,"primary_level":1,"material_count":5,"upgrade":true},
    1237200401:{"target":237200401,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200301,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":237200301,"primary_level":1,"material_count":5,"upgrade":true},
    1237200402:{"target":237200402,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200302,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":237200302,"primary_level":1,"material_count":5,"upgrade":true},
    1237200501:{"target":237200501,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200401,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":237200401,"primary_level":1,"material_count":5,"upgrade":true},
    1237200502:{"target":237200502,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200402,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":237200402,"primary_level":1,"material_count":5,"upgrade":true},
    1237200601:{"target":237200601,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200501,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":237200501,"primary_level":1,"material_count":5,"upgrade":true},
    1237200602:{"target":237200602,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200502,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":237200502,"primary_level":1,"material_count":5,"upgrade":true},
    1237200701:{"target":237200701,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200601,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":237200601,"primary_level":1,"material_count":5,"upgrade":true},
    1237200702:{"target":237200702,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200602,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":237200602,"primary_level":1,"material_count":5,"upgrade":true},
    1237200801:{"target":237200801,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200701,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":237200701,"primary_level":1,"material_count":5,"upgrade":true},
    1237200802:{"target":237200802,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200702,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":237200702,"primary_level":1,"material_count":5,"upgrade":true},
    1237200901:{"target":237200901,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200801,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":237200801,"primary_level":1,"material_count":5,"upgrade":true},
    1237200902:{"target":237200902,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200802,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":237200802,"primary_level":1,"material_count":5,"upgrade":true},
    1237300101:{"target":237300101,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300001,"level":1,"count":5}],"primary_cfg":237300001,"primary_level":1,"material_count":5,"upgrade":true},
    1237300102:{"target":237300102,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300002,"level":1,"count":5}],"primary_cfg":237300002,"primary_level":1,"material_count":5,"upgrade":true},
    1237300201:{"target":237300201,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300101,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":237300101,"primary_level":1,"material_count":5,"upgrade":true},
    1237300202:{"target":237300202,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300102,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":237300102,"primary_level":1,"material_count":5,"upgrade":true},
    1237300301:{"target":237300301,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300201,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":237300201,"primary_level":1,"material_count":5,"upgrade":true},
    1237300302:{"target":237300302,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300202,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":237300202,"primary_level":1,"material_count":5,"upgrade":true},
    1237300401:{"target":237300401,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300301,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":237300301,"primary_level":1,"material_count":5,"upgrade":true},
    1237300402:{"target":237300402,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300302,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":237300302,"primary_level":1,"material_count":5,"upgrade":true},
    1237300501:{"target":237300501,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300401,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":237300401,"primary_level":1,"material_count":5,"upgrade":true},
    1237300502:{"target":237300502,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300402,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":237300402,"primary_level":1,"material_count":5,"upgrade":true},
    1237300601:{"target":237300601,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300501,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":237300501,"primary_level":1,"material_count":5,"upgrade":true},
    1237300602:{"target":237300602,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300502,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":237300502,"primary_level":1,"material_count":5,"upgrade":true},
    1237300701:{"target":237300701,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300601,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":237300601,"primary_level":1,"material_count":5,"upgrade":true},
    1237300702:{"target":237300702,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300602,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":237300602,"primary_level":1,"material_count":5,"upgrade":true},
    1237300801:{"target":237300801,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300701,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":237300701,"primary_level":1,"material_count":5,"upgrade":true},
    1237300802:{"target":237300802,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300702,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":237300702,"primary_level":1,"material_count":5,"upgrade":true},
    1237300901:{"target":237300901,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300801,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":237300801,"primary_level":1,"material_count":5,"upgrade":true},
    1237300902:{"target":237300902,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300802,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":237300802,"primary_level":1,"material_count":5,"upgrade":true},
    1247100001:{"target":247100001,"element":"xb","money":0,"items":{441000005:2},"materials":[{"cfg":237100901,"level":1,"count":1}],"primary_cfg":237100901,"primary_level":1,"material_count":1,"upgrade":true},
    1247100002:{"target":247100002,"element":"xb","money":0,"items":{441000005:2},"materials":[{"cfg":237100902,"level":1,"count":1}],"primary_cfg":237100902,"primary_level":1,"material_count":1,"upgrade":true},
    1247100101:{"target":247100101,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100001,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":247100001,"primary_level":1,"material_count":5,"upgrade":true},
    1247100102:{"target":247100102,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100002,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":247100002,"primary_level":1,"material_count":5,"upgrade":true},
    1247100201:{"target":247100201,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100101,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":247100101,"primary_level":1,"material_count":5,"upgrade":true},
    1247100202:{"target":247100202,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100102,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":247100102,"primary_level":1,"material_count":5,"upgrade":true},
    1247100301:{"target":247100301,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100201,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":247100201,"primary_level":1,"material_count":5,"upgrade":true},
    1247100302:{"target":247100302,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100202,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":247100202,"primary_level":1,"material_count":5,"upgrade":true},
    1247100401:{"target":247100401,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100301,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":247100301,"primary_level":1,"material_count":5,"upgrade":true},
    1247100402:{"target":247100402,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100302,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":247100302,"primary_level":1,"material_count":5,"upgrade":true},
    1247100501:{"target":247100501,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100401,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":247100401,"primary_level":1,"material_count":5,"upgrade":true},
    1247100502:{"target":247100502,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100402,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":247100402,"primary_level":1,"material_count":5,"upgrade":true},
    1247100601:{"target":247100601,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100501,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":247100501,"primary_level":1,"material_count":5,"upgrade":true},
    1247100602:{"target":247100602,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100502,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":247100502,"primary_level":1,"material_count":5,"upgrade":true},
    1247100701:{"target":247100701,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100601,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":247100601,"primary_level":1,"material_count":5,"upgrade":true},
    1247100702:{"target":247100702,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100602,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":247100602,"primary_level":1,"material_count":5,"upgrade":true},
    1247100801:{"target":247100801,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100701,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":247100701,"primary_level":1,"material_count":5,"upgrade":true},
    1247100802:{"target":247100802,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100702,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":247100702,"primary_level":1,"material_count":5,"upgrade":true},
    1247100901:{"target":247100901,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100801,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":247100801,"primary_level":1,"material_count":5,"upgrade":true},
    1247100902:{"target":247100902,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100802,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":247100802,"primary_level":1,"material_count":5,"upgrade":true},
    1247200001:{"target":247200001,"element":"yb","money":0,"items":{441000005:2},"materials":[{"cfg":237200901,"level":1,"count":1}],"primary_cfg":237200901,"primary_level":1,"material_count":1,"upgrade":true},
    1247200002:{"target":247200002,"element":"yb","money":0,"items":{441000005:2},"materials":[{"cfg":237200902,"level":1,"count":1}],"primary_cfg":237200902,"primary_level":1,"material_count":1,"upgrade":true},
    1247200101:{"target":247200101,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200001,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":247200001,"primary_level":1,"material_count":5,"upgrade":true},
    1247200102:{"target":247200102,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200002,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":247200002,"primary_level":1,"material_count":5,"upgrade":true},
    1247200201:{"target":247200201,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200101,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":247200101,"primary_level":1,"material_count":5,"upgrade":true},
    1247200202:{"target":247200202,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200102,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":247200102,"primary_level":1,"material_count":5,"upgrade":true},
    1247200301:{"target":247200301,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200201,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":247200201,"primary_level":1,"material_count":5,"upgrade":true},
    1247200302:{"target":247200302,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200202,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":247200202,"primary_level":1,"material_count":5,"upgrade":true},
    1247200401:{"target":247200401,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200301,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":247200301,"primary_level":1,"material_count":5,"upgrade":true},
    1247200402:{"target":247200402,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200302,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":247200302,"primary_level":1,"material_count":5,"upgrade":true},
    1247200501:{"target":247200501,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200401,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":247200401,"primary_level":1,"material_count":5,"upgrade":true},
    1247200502:{"target":247200502,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200402,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":247200402,"primary_level":1,"material_count":5,"upgrade":true},
    1247200601:{"target":247200601,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200501,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":247200501,"primary_level":1,"material_count":5,"upgrade":true},
    1247200602:{"target":247200602,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200502,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":247200502,"primary_level":1,"material_count":5,"upgrade":true},
    1247200701:{"target":247200701,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200601,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":247200601,"primary_level":1,"material_count":5,"upgrade":true},
    1247200702:{"target":247200702,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200602,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":247200602,"primary_level":1,"material_count":5,"upgrade":true},
    1247200801:{"target":247200801,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200701,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":247200701,"primary_level":1,"material_count":5,"upgrade":true},
    1247200802:{"target":247200802,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200702,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":247200702,"primary_level":1,"material_count":5,"upgrade":true},
    1247200901:{"target":247200901,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200801,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":247200801,"primary_level":1,"material_count":5,"upgrade":true},
    1247200902:{"target":247200902,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200802,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":247200802,"primary_level":1,"material_count":5,"upgrade":true},
    1247300001:{"target":247300001,"element":"tb","money":0,"items":{441000005:2},"materials":[{"cfg":237300901,"level":1,"count":1}],"primary_cfg":237300901,"primary_level":1,"material_count":1,"upgrade":true},
    1247300002:{"target":247300002,"element":"tb","money":0,"items":{441000005:2},"materials":[{"cfg":237300902,"level":1,"count":1}],"primary_cfg":237300902,"primary_level":1,"material_count":1,"upgrade":true},
    1247300101:{"target":247300101,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300001,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":247300001,"primary_level":1,"material_count":5,"upgrade":true},
    1247300102:{"target":247300102,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300002,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":247300002,"primary_level":1,"material_count":5,"upgrade":true},
    1247300201:{"target":247300201,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300101,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":247300101,"primary_level":1,"material_count":5,"upgrade":true},
    1247300202:{"target":247300202,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300102,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":247300102,"primary_level":1,"material_count":5,"upgrade":true},
    1247300301:{"target":247300301,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300201,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":247300201,"primary_level":1,"material_count":5,"upgrade":true},
    1247300302:{"target":247300302,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300202,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":247300202,"primary_level":1,"material_count":5,"upgrade":true},
    1247300401:{"target":247300401,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300301,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":247300301,"primary_level":1,"material_count":5,"upgrade":true},
    1247300402:{"target":247300402,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300302,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":247300302,"primary_level":1,"material_count":5,"upgrade":true},
    1247300501:{"target":247300501,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300401,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":247300401,"primary_level":1,"material_count":5,"upgrade":true},
    1247300502:{"target":247300502,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300402,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":247300402,"primary_level":1,"material_count":5,"upgrade":true},
    1247300601:{"target":247300601,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300501,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":247300501,"primary_level":1,"material_count":5,"upgrade":true},
    1247300602:{"target":247300602,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300502,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":247300502,"primary_level":1,"material_count":5,"upgrade":true},
    1247300701:{"target":247300701,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300601,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":247300601,"primary_level":1,"material_count":5,"upgrade":true},
    1247300702:{"target":247300702,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300602,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":247300602,"primary_level":1,"material_count":5,"upgrade":true},
    1247300801:{"target":247300801,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300701,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":247300701,"primary_level":1,"material_count":5,"upgrade":true},
    1247300802:{"target":247300802,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300702,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":247300702,"primary_level":1,"material_count":5,"upgrade":true},
    1247300901:{"target":247300901,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300801,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":247300801,"primary_level":1,"material_count":5,"upgrade":true},
    1247300902:{"target":247300902,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300802,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":247300802,"primary_level":1,"material_count":5,"upgrade":true},
    1257100001:{"target":257100001,"element":"xb","money":0,"items":{441000005:2},"materials":[{"cfg":247100901,"level":1,"count":1}],"primary_cfg":247100901,"primary_level":1,"material_count":1,"upgrade":true},
    1257100002:{"target":257100002,"element":"xb","money":0,"items":{441000005:2},"materials":[{"cfg":247100902,"level":1,"count":1}],"primary_cfg":247100902,"primary_level":1,"material_count":1,"upgrade":true},
    1257100101:{"target":257100101,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100001,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":257100001,"primary_level":1,"material_count":5,"upgrade":true},
    1257100102:{"target":257100102,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100002,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":257100002,"primary_level":1,"material_count":5,"upgrade":true},
    1257100201:{"target":257100201,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100101,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":257100101,"primary_level":1,"material_count":5,"upgrade":true},
    1257100202:{"target":257100202,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100102,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":257100102,"primary_level":1,"material_count":5,"upgrade":true},
    1257100301:{"target":257100301,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100201,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":257100201,"primary_level":1,"material_count":5,"upgrade":true},
    1257100302:{"target":257100302,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100202,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":257100202,"primary_level":1,"material_count":5,"upgrade":true},
    1257100401:{"target":257100401,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100301,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":257100301,"primary_level":1,"material_count":5,"upgrade":true},
    1257100402:{"target":257100402,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100302,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":257100302,"primary_level":1,"material_count":5,"upgrade":true},
    1257100501:{"target":257100501,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100401,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":257100401,"primary_level":1,"material_count":5,"upgrade":true},
    1257100502:{"target":257100502,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100402,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":257100402,"primary_level":1,"material_count":5,"upgrade":true},
    1257100601:{"target":257100601,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100501,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":257100501,"primary_level":1,"material_count":5,"upgrade":true},
    1257100602:{"target":257100602,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100502,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":257100502,"primary_level":1,"material_count":5,"upgrade":true},
    1257100701:{"target":257100701,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100601,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":257100601,"primary_level":1,"material_count":5,"upgrade":true},
    1257100702:{"target":257100702,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100602,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":257100602,"primary_level":1,"material_count":5,"upgrade":true},
    1257100801:{"target":257100801,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100701,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":257100701,"primary_level":1,"material_count":5,"upgrade":true},
    1257100802:{"target":257100802,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100702,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":257100702,"primary_level":1,"material_count":5,"upgrade":true},
    1257100901:{"target":257100901,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100801,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":257100801,"primary_level":1,"material_count":5,"upgrade":true},
    1257100902:{"target":257100902,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100802,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":257100802,"primary_level":1,"material_count":5,"upgrade":true},
    1257200001:{"target":257200001,"element":"yb","money":0,"items":{441000005:2},"materials":[{"cfg":247200901,"level":1,"count":1}],"primary_cfg":247200901,"primary_level":1,"material_count":1,"upgrade":true},
    1257200002:{"target":257200002,"element":"yb","money":0,"items":{441000005:2},"materials":[{"cfg":247200902,"level":1,"count":1}],"primary_cfg":247200902,"primary_level":1,"material_count":1,"upgrade":true},
    1257200101:{"target":257200101,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200001,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":257200001,"primary_level":1,"material_count":5,"upgrade":true},
    1257200102:{"target":257200102,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200002,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":257200002,"primary_level":1,"material_count":5,"upgrade":true},
    1257200201:{"target":257200201,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200101,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":257200101,"primary_level":1,"material_count":5,"upgrade":true},
    1257200202:{"target":257200202,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200102,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":257200102,"primary_level":1,"material_count":5,"upgrade":true},
    1257200301:{"target":257200301,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200201,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":257200201,"primary_level":1,"material_count":5,"upgrade":true},
    1257200302:{"target":257200302,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200202,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":257200202,"primary_level":1,"material_count":5,"upgrade":true},
    1257200401:{"target":257200401,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200301,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":257200301,"primary_level":1,"material_count":5,"upgrade":true},
    1257200402:{"target":257200402,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200302,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":257200302,"primary_level":1,"material_count":5,"upgrade":true},
    1257200501:{"target":257200501,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200401,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":257200401,"primary_level":1,"material_count":5,"upgrade":true},
    1257200502:{"target":257200502,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200402,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":257200402,"primary_level":1,"material_count":5,"upgrade":true},
    1257200601:{"target":257200601,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200501,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":257200501,"primary_level":1,"material_count":5,"upgrade":true},
    1257200602:{"target":257200602,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200502,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":257200502,"primary_level":1,"material_count":5,"upgrade":true},
    1257200701:{"target":257200701,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200601,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":257200601,"primary_level":1,"material_count":5,"upgrade":true},
    1257200702:{"target":257200702,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200602,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":257200602,"primary_level":1,"material_count":5,"upgrade":true},
    1257200801:{"target":257200801,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200701,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":257200701,"primary_level":1,"material_count":5,"upgrade":true},
    1257200802:{"target":257200802,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200702,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":257200702,"primary_level":1,"material_count":5,"upgrade":true},
    1257200901:{"target":257200901,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200801,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":257200801,"primary_level":1,"material_count":5,"upgrade":true},
    1257200902:{"target":257200902,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200802,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":257200802,"primary_level":1,"material_count":5,"upgrade":true},
    1257300001:{"target":257300001,"element":"tb","money":0,"items":{441000005:2},"materials":[{"cfg":247300901,"level":1,"count":1}],"primary_cfg":247300901,"primary_level":1,"material_count":1,"upgrade":true},
    1257300002:{"target":257300002,"element":"tb","money":0,"items":{441000005:2},"materials":[{"cfg":247300902,"level":1,"count":1}],"primary_cfg":247300902,"primary_level":1,"material_count":1,"upgrade":true},
    1257300101:{"target":257300101,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300001,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":257300001,"primary_level":1,"material_count":5,"upgrade":true},
    1257300102:{"target":257300102,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300002,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":257300002,"primary_level":1,"material_count":5,"upgrade":true},
    1257300201:{"target":257300201,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300101,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":257300101,"primary_level":1,"material_count":5,"upgrade":true},
    1257300202:{"target":257300202,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300102,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":257300102,"primary_level":1,"material_count":5,"upgrade":true},
    1257300301:{"target":257300301,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300201,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":257300201,"primary_level":1,"material_count":5,"upgrade":true},
    1257300302:{"target":257300302,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300202,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":257300202,"primary_level":1,"material_count":5,"upgrade":true},
    1257300401:{"target":257300401,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300301,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":257300301,"primary_level":1,"material_count":5,"upgrade":true},
    1257300402:{"target":257300402,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300302,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":257300302,"primary_level":1,"material_count":5,"upgrade":true},
    1257300501:{"target":257300501,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300401,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":257300401,"primary_level":1,"material_count":5,"upgrade":true},
    1257300502:{"target":257300502,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300402,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":257300402,"primary_level":1,"material_count":5,"upgrade":true},
    1257300601:{"target":257300601,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300501,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":257300501,"primary_level":1,"material_count":5,"upgrade":true},
    1257300602:{"target":257300602,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300502,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":257300502,"primary_level":1,"material_count":5,"upgrade":true},
    1257300701:{"target":257300701,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300601,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":257300601,"primary_level":1,"material_count":5,"upgrade":true},
    1257300702:{"target":257300702,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300602,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":257300602,"primary_level":1,"material_count":5,"upgrade":true},
    1257300801:{"target":257300801,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300701,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":257300701,"primary_level":1,"material_count":5,"upgrade":true},
    1257300802:{"target":257300802,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300702,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":257300702,"primary_level":1,"material_count":5,"upgrade":true},
    1257300901:{"target":257300901,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300801,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":257300801,"primary_level":1,"material_count":5,"upgrade":true},
    1257300902:{"target":257300902,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300802,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":257300802,"primary_level":1,"material_count":5,"upgrade":true},
}
const MAKE_FIELDS=["m_recipe_id","m_card_inst_id","m_fabao_inst_id","m_equipFabao_SlotIdx","m_fabao_to_card_inst_id"]
const MAKE_GAIN_FIELDS=["m_type","m_item_id","m_item_inst_id","m_level"]
const MAKE_RETURN_IDS=[7011,7012,7013,7014]

const ASSISTANT_SLOT_BY_ELEMENT={"xb":3,"yb":4,"tb":5}
const ASSISTANT_ROUND_BY_ELEMENT={"xb":7,"yb":8,"tb":9}

func _assistant_card_by_inst(snap: Dictionary,card_inst_id: int) -> Dictionary:
    for card in snap["m_card_set"]["m_cards"]:
        if int(card["m_card_inst_id"])==card_inst_id:
            return card
    return {}

func _assistant_location(snap: Dictionary,inst_id: int) -> Dictionary:
    var found: Array=[]
    for gear in snap["m_fabao_set"]["m_fabaos"]:
        if int(gear["m_fabao_inst_id"])==inst_id:
            found.append({"host":0,"slot":200})
    for card in snap["m_card_set"]["m_cards"]:
        for slot_row in card["m_slots"]:
            if int(slot_row["m_fabao"]["m_fabao_inst_id"])==inst_id:
                found.append({"host":int(card["m_card_inst_id"]),"slot":int(slot_row["m_slot_idx"])})
    if found.size()!=1:
        return {}
    return found[0]

func _assistant_slot_valid(cat: RefCounted,card: Dictionary,slot: int,element: String) -> bool:
    if not ASSISTANT_SLOT_BY_ELEMENT.has(element) or slot!=int(ASSISTANT_SLOT_BY_ELEMENT[element]):
        return false
    if card.is_empty() or not _uint(card.get("m_card_inst_id"),1) or not _uint(card.get("m_card_id"),1):
        return false
    var card_cfg: Dictionary=cat.call("config","Cards",int(card["m_card_id"]))
    var desc: Dictionary=cat.call("config","CardDesc",int(card["m_card_id"]))
    if card_cfg.is_empty() or desc.is_empty():
        return false
    var card_level: int=int(card.get("m_level",0))
    if card_level<13 or card_level>int(card_cfg.get("level_max",0)):
        return false
    var slot_list: Variant=desc.get("slotList",{})
    if not slot_list is Dictionary:
        return false
    var rule: Dictionary=slot_list.get("$n:"+str(slot+1),{})
    if rule.is_empty() or str(rule.get("type",""))!=element:
        return false
    if int(rule.get("round",0))!=int(ASSISTANT_ROUND_BY_ELEMENT[element]):
        return false
    if int(rule.get("level_req",999))>card_level:
        return false
    return true

func _assistant_make_plan(snap: Dictionary,p: Variant,recipe: int) -> Dictionary:
    if not _shape(p,MAKE_FIELDS):
        return _deny("MAKE_PACKET_SCHEMA")
    if not _uint(p["m_recipe_id"],1) or not _uint(p["m_equipFabao_SlotIdx"],0,200) or not _uint(p["m_fabao_to_card_inst_id"]):
        return _deny("MAKE_PACKET_RANGE")
    if not p["m_card_inst_id"] is Array or not p["m_card_inst_id"].is_empty() or not p["m_fabao_inst_id"] is Array:
        return _deny("MAKE_CARD_MATERIAL_UNSUPPORTED")
    if not ASSISTANT_MAKE_RECIPES.has(recipe):
        return _deny("MAKE_RECIPE_NOT_CERTIFIED")
    var spec: Dictionary=ASSISTANT_MAKE_RECIPES[recipe]
    var element: String=str(spec["element"])
    var expected_slot: int=int(ASSISTANT_SLOT_BY_ELEMENT.get(element,-1))
    var slot: int=int(p["m_equipFabao_SlotIdx"])
    var host: int=int(p["m_fabao_to_card_inst_id"])
    if (slot==200 and host!=0) or (slot!=200 and (slot!=expected_slot or host==0)):
        return _deny("MAKE_DESTINATION")
    var cost: int=int(spec["money"])
    if int(snap["m_money"])<cost:
        return _deny("MAKE_MONEY_INSUFFICIENT")
    var spend: Dictionary=spec["items"].duplicate(true)
    var stock: Dictionary=_stock(snap)
    for item in spend:
        if int(stock.get(int(item),0))<int(spend[item]):
            return _deny("MAKE_ITEM_STOCK")
    var ids: Array=p["m_fabao_inst_id"]
    if ids.is_empty() or ids.size()!=int(spec["material_count"]):
        return _deny("MAKE_MATERIAL_COUNT")
    var primary_id_raw: Variant=ids.back()
    if not _uint(primary_id_raw,1):
        return _deny("MAKE_PRIMARY_MISSING")
    var primary_id: int=int(primary_id_raw)
    var primary_loc: Dictionary=_assistant_location(snap,primary_id)
    if primary_loc.is_empty():
        return _deny("MAKE_MATERIAL_MISSING")
    if int(primary_loc["host"])!=host:
        return _deny("MAKE_PRIMARY_OWNER")
    if host==0:
        if slot!=200 or int(primary_loc["slot"])!=200:
            return _deny("MAKE_PRIMARY_SLOT")
    else:
        if int(primary_loc["slot"])!=slot:
            return _deny("MAKE_PRIMARY_SLOT")
    var cat: RefCounted=Catalog.new()
    var primary_cfg: int=int(spec["primary_cfg"])
    var primary_gear: Dictionary=_find_raw(snap,primary_id).get("gear",{})
    if primary_gear.is_empty() or int(primary_gear.get("m_fabao_id",0))!=primary_cfg:
        return _deny("MAKE_PRIMARY_CONFIG")
    if int(primary_gear.get("m_level",0))<int(spec["primary_level"]):
        return _deny("MAKE_PRIMARY_LEVEL")
    var primary_cfg_data: Dictionary=cat.call("config","Fabaos",primary_cfg)
    if primary_cfg_data.is_empty() or str(primary_cfg_data.get("element_type",""))!=element:
        return _deny("MAKE_PRIMARY_CONFIG")
    if host>0:
        var primary_card: Dictionary=_assistant_card_by_inst(snap,host)
        if primary_card.is_empty() or not _assistant_slot_valid(cat,primary_card,slot,element):
            return _deny("MAKE_PRIMARY_SLOT_SOURCE")
    var materials: Array=spec["materials"]
    var required_after_primary: Array=[]
    var used: Array=[]
    for material in materials:
        var cfg: int=int(material["cfg"])
        var count: int=int(material["count"])
        if cfg==primary_cfg:
            count-=1
        if count<0:
            return _deny("MAKE_PRIMARY_REQUIREMENT")
        required_after_primary.append(count)
        used.append(0)
    var seen: Dictionary={}
    # The journal JSON round trip yields FLOAT variants even for whole numbers.
    # Keep the wire array untouched; the execution plan carries only validated INT IDs.
    var normalized_ids: Array=[]
    for i in range(ids.size()-1):
        var raw: Variant=ids[i]
        if not _uint(raw,1) or seen.has(int(raw)):
            return _deny("MAKE_MATERIAL_ID")
        var iid: int=int(raw)
        seen[iid]=true
        normalized_ids.append(iid)
        var loc: Dictionary=_assistant_location(snap,iid)
        if loc.is_empty():
            return _deny("MAKE_MATERIAL_MISSING")
        var found: Dictionary=_find_raw(snap,iid)
        var gear: Dictionary=found.get("gear",{})
        if gear.is_empty():
            return _deny("MAKE_MATERIAL_MISSING")
        var cfg_id: int=int(gear.get("m_fabao_id",0))
        var gear_cfg: Dictionary=cat.call("config","Fabaos",cfg_id)
        if gear_cfg.is_empty() or str(gear_cfg.get("element_type",""))!=element:
            return _deny("MAKE_MATERIAL_CONFIG_OR_LEVEL")
        var matched: int=-1
        for j in range(materials.size()):
            var material: Dictionary=materials[j]
            if int(material["cfg"])==cfg_id and int(used[j])<int(required_after_primary[j]) and int(gear.get("m_level",0))>=int(material["level"]):
                matched=j
                break
        if matched<0:
            return _deny("MAKE_MATERIAL_CONFIG_OR_LEVEL")
        used[matched]=int(used[matched])+1
        if int(loc["host"])>0:
            var secondary_card: Dictionary=_assistant_card_by_inst(snap,int(loc["host"]))
            if secondary_card.is_empty() or not _assistant_slot_valid(cat,secondary_card,int(loc["slot"]),element):
                return _deny("MAKE_SECONDARY_SLOT_SOURCE")
    for j in range(required_after_primary.size()):
        if int(used[j])!=int(required_after_primary[j]):
            return _deny("MAKE_MATERIAL_SET")
    if seen.has(primary_id):
        return _deny("MAKE_MATERIAL_ID")
    normalized_ids.append(primary_id)
    return {"ok":true,"target":int(spec["target"]),"money":cost,"spend":spend,"ids":normalized_ids,"host":host,"slot":slot,"assistant":true,"element":element}
func _make_plan(snap: Dictionary,p: Variant) -> Dictionary:
    if p is Dictionary and p.has("m_recipe_id") and _uint(p["m_recipe_id"],1):
        var candidate_recipe: int=int(p["m_recipe_id"])
        if ASSISTANT_MAKE_RECIPES.has(candidate_recipe):
            return _assistant_make_plan(snap,p,candidate_recipe)
    if not _shape(p,MAKE_FIELDS): return _deny("MAKE_PACKET_SCHEMA")
    if not _uint(p["m_recipe_id"],1) or not _uint(p["m_equipFabao_SlotIdx"],0,200) or not _uint(p["m_fabao_to_card_inst_id"]): return _deny("MAKE_PACKET_RANGE")
    if not p["m_card_inst_id"] is Array or not p["m_card_inst_id"].is_empty() or not p["m_fabao_inst_id"] is Array: return _deny("MAKE_CARD_MATERIAL_UNSUPPORTED")
    var recipe: int=int(p["m_recipe_id"])
    var slot: int=int(p["m_equipFabao_SlotIdx"])
    var host: int=int(p["m_fabao_to_card_inst_id"])
    if (slot==200 and host!=0) or (slot!=200 and (slot>5 or host==0)): return _deny("MAKE_DESTINATION")
    if not MAKE_RECIPES.has(recipe): return _deny("MAKE_RECIPE_NOT_CERTIFIED")
    var spec: Dictionary=MAKE_RECIPES[recipe]
    var cost: int=int(spec["money"])
    if int(snap["m_money"])<cost: return _deny("MAKE_MONEY_INSUFFICIENT")
    var spend: Dictionary=spec["items"].duplicate()
    var stock: Dictionary=_stock(snap)
    for item in spend:
        if int(stock.get(item,0))<int(spend[item]): return _deny("MAKE_ITEM_STOCK")
    # GDBC: hidden cross-quality recipe is stored in the source create map,
    # but UIFabaoUpgrade passes the primary's actual equipped destination.
    var primary_route: bool=bool(spec["upgrade"])
    if not primary_route and slot!=200:
        if int(spec["material_count"])!=1 or spec["items"].is_empty(): return _deny("MAKE_CREATE_SHAPE")
        var catalog: RefCounted=Catalog.new()
        var source_cfg: Dictionary=catalog.call("config","Fabaos",int(spec["material_cfg"]))
        var target_cfg: Dictionary=catalog.call("config","Fabaos",int(spec["target"]))
        if source_cfg.is_empty() or target_cfg.is_empty() or int(source_cfg.get("upgrade_id",0))!=int(spec["target"]) or source_cfg.get("element_type")!=target_cfg.get("element_type") or source_cfg.get("color")==target_cfg.get("color"): return _deny("MAKE_CREATE_SHAPE")
        primary_route=true
    if p["m_fabao_inst_id"].size()!=int(spec["material_count"]): return _deny("MAKE_MATERIAL_COUNT")
    var ids: Array=[]
    for raw in p["m_fabao_inst_id"]:
        if not _uint(raw,1) or ids.has(int(raw)): return _deny("MAKE_MATERIAL_ID")
        var iid: int=int(raw)
        var found: Dictionary=_find_raw(snap,iid)
        if found.is_empty(): return _deny("MAKE_MATERIAL_MISSING")
        var g: Dictionary=found["gear"]
        if int(g["m_fabao_id"])!=int(spec["material_cfg"]) or int(g["m_level"])<int(spec["material_level"]): return _deny("MAKE_MATERIAL_CONFIG_OR_LEVEL")
        # Only the last upgrade primary can be equipped in this certified subset.
        if not primary_route or ids.size()<int(spec["material_count"])-1:
            if int(found["host"])!=0: return _deny("MAKE_OTHER_EQUIPPED_MATERIAL_UNCERTIFIED")
        ids.append(iid)
    if primary_route:
        var primary: Dictionary=_find_raw(snap,int(ids.back()))
        if int(primary["host"])!=host: return _deny("MAKE_PRIMARY_OWNER")
        if host>0:
            var matched: bool=false
            for c in snap["m_card_set"]["m_cards"]:
                if int(c["m_card_inst_id"])!=host: continue
                for sl in c["m_slots"]:
                    if int(sl["m_slot_idx"])==slot and int(sl["m_fabao"]["m_fabao_inst_id"])==int(ids.back()): matched=true
            if not matched: return _deny("MAKE_PRIMARY_SLOT")
    return {"ok":true,"target":int(spec["target"]),"money":cost,"spend":spend,"ids":ids,"host":host,"slot":slot}

func _make_gain_shape(v: Variant) -> bool:
    return _shape(v,MAKE_GAIN_FIELDS) and _uint(v["m_type"],0,255) and _uint(v["m_item_id"],1) and _uint(v["m_item_inst_id"]) and _uint(v["m_level"],0,255)

func _make_resource(snap: Dictionary,op: Dictionary) -> Dictionary:
    if op.has("context"): return _deny("MAKE_CONTEXT_NOT_WIRE")
    var plan: Dictionary=_make_plan(snap,op.get("packet"))
    if not plan.get("ok",false): return plan
    var ret: Variant=op.get("result")
    var gain: Variant=null
    var returns: Array=[]
    var code: int=int(op["response_code"])
    if code==9002006:
        if int(plan["slot"])!=200: return _deny("MAKE_SHORT_RESPONSE_HAS_NO_DESTINATION")
        gain=ret
    elif code==9002021:
        if not _shape(ret,["m_gain_item","m_return_item","m_equipFabao_SlotIdx","m_fabao_to_card_inst_id"]) or not _shape(ret["m_return_item"],["m_gain_items"]): return _deny("MAKE_LONG_RESPONSE_SHAPE")
        if not _uint(ret["m_equipFabao_SlotIdx"],int(plan["slot"]),int(plan["slot"])) or not _uint(ret["m_fabao_to_card_inst_id"],int(plan["host"]),int(plan["host"])): return _deny("MAKE_RESPONSE_DESTINATION_MISMATCH")
        if not ret["m_return_item"]["m_gain_items"] is Array or ret["m_return_item"]["m_gain_items"].size()>65535: return _deny("MAKE_RETURN_ARRAY")
        gain=ret["m_gain_item"]
        returns=ret["m_return_item"]["m_gain_items"]
    else: return _deny("MAKE_RESPONSE_CODE")
    if not _make_gain_shape(gain): return _deny("MAKE_GAIN_SCHEMA")
    if int(gain["m_type"])!=1 or int(gain["m_item_id"])!=int(plan["target"]) or not _uint(gain["m_item_inst_id"],1) or not _find_raw(snap,int(gain["m_item_inst_id"])).is_empty(): return _deny("MAKE_GAIN_IDENTITY")
    var cat: RefCounted=Catalog.new()
    var cfg: Dictionary=cat.call("config","Fabaos",int(gain["m_item_id"]))
    var allowed_gain_elements: Array=["jp","yl","fj","dd","hd","gr"]
    if bool(plan.get("assistant",false)):
        allowed_gain_elements.append_array(["xb","yb","tb"])
    if not allowed_gain_elements.has(cfg.get("element_type")) or (bool(plan.get("assistant",false)) and str(cfg.get("element_type",""))!=str(plan.get("element",""))) or not _uint(gain["m_level"],1,int(cfg.get("lvlimit",0))): return _deny("MAKE_GAIN_SOURCE_CAP")
    var new_gear: Dictionary={"m_fabao_id":int(gain["m_item_id"]),"m_fabao_inst_id":int(gain["m_item_inst_id"]),"m_level":int(gain["m_level"]),"m_exp":0,"m_quality_level":0,"m_enchant_level":0,"m_enchant_exp":0}
    for i in range(1,4):
        var prop: String="enchant_prop_id"+str(i)
        if not _uint(cfg.get(prop)): return _deny("MAKE_GAIN_PROPERTY_CONFIG")
        new_gear["m_"+prop]=int(cfg[prop])
    # Ordinary developer tickets only. The source uses the item instance
    # field as quantity, including 0=>1. Validate all cumulative balances
    # before any mutation, and aggregate duplicates by config ID.
    if bool(plan.get("assistant",false)) and not returns.is_empty():
        return _deny("MAKE_ASSISTANT_RETURN_UNCERTIFIED")
    var credits: Dictionary={}
    var stock: Dictionary=_stock(snap)
    for row in returns:
        if not _make_gain_shape(row) or int(row["m_type"])!=2 or not MAKE_RETURN_IDS.has(int(row["m_item_id"])): return _deny("MAKE_RETURN_TYPE_UNCERTIFIED")
        var item_id: int=int(row["m_item_id"])
        var total: int=int(credits.get(item_id,0))+maxi(1,int(row["m_item_inst_id"]))
        if not _uint(total) or not _uint(int(stock.get(item_id,0))+total): return _deny("MAKE_RETURN_BALANCE_OVERFLOW")
        credits[item_id]=total
    var dest: Dictionary={}
    if int(plan["host"])>0:
        for c in snap["m_card_set"]["m_cards"]:
            if int(c["m_card_inst_id"])==int(plan["host"]): dest=c
        if dest.is_empty(): return _deny("MAKE_NEW_SLOT_RULE")
        if bool(plan.get("assistant",false)):
            if not _assistant_slot_valid(cat,dest,int(plan["slot"]),str(plan["element"])):
                return _deny("MAKE_NEW_SLOT_RULE")
        elif not _valid_slot(cat,dest,int(plan["slot"]),new_gear):
            return _deny("MAKE_NEW_SLOT_RULE")
    # All checks precede mutation of this disposable replay snapshot.
    var kept: Array=[]
    for g in snap["m_fabao_set"]["m_fabaos"]:
        if not plan["ids"].has(int(g["m_fabao_inst_id"])): kept.append(g)
    snap["m_fabao_set"]["m_fabaos"]=kept
    for c in snap["m_card_set"]["m_cards"]:
        var slots: Array=[]
        for sl in c["m_slots"]:
            if not plan["ids"].has(int(sl["m_fabao"]["m_fabao_inst_id"])): slots.append(sl)
        c["m_slots"]=slots
    _debit_items(snap,plan["spend"])
    if dest.is_empty(): snap["m_fabao_set"]["m_fabaos"].append(new_gear)
    else: dest["m_slots"].append({"m_slot_idx":int(plan["slot"]),"m_fabao":new_gear})
    snap["m_money"]=int(snap["m_money"])-int(plan["money"])
    for row in snap["m_other_item_set"]["m_items"]:
        var item_id: int=int(row["m_item_id"])
        if credits.has(item_id):
            row["m_quantity"]=int(row["m_quantity"])+int(credits[item_id])
            credits.erase(item_id)
    for item_id in credits:
        snap["m_other_item_set"]["m_items"].append({"m_item_id":item_id,"m_quantity":int(credits[item_id])})
    return {"ok":true}

func replay(document: Variant) -> Dictionary:
    if not _shape(document,["version","scope","snapshot","responses"]) or not _uint(document["version"],1,1) or document["scope"]!=RESOURCE_SCOPE or not document["snapshot"] is Dictionary or not document["responses"] is Array: return _deny("RESOURCE_ENVELOPE")
    if document["responses"].size()>64: return _deny("RESOURCE_REPLAY_LIMIT")
    var normalized: Dictionary=_snapshot(document["snapshot"])
    if not normalized.get("ok",false): return normalized
    # Reconstruct raw integer-only wire rows; JSON floats never leak into output.
    var snap: Dictionary={"m_card_set":{"m_cards":normalized["cards"]},"m_fabao_set":{"m_fabaos":normalized["bag"]},"m_other_item_set":{"m_items":normalized["item_rows"]+normalized["chip_rows"]},"m_money":normalized["m_money"],"m_gold":normalized["m_gold"]}
    var result: Dictionary=super.replay(_base_doc(snap))
    if not result.get("ok",false): return result
    var preview: RefCounted=DevelopPreviewScript.new()
    if not preview.call("load_source"): return _deny("RESOURCE_SOURCE_CONTRACT")
    var seen: Dictionary={}
    var seq: int=0
    for op in document["responses"]:
        seq+=1
        if not _shape(op,["seq","tx_id","request_code","dest","response_code","packet"],["result","context"]) or not _uint(op["seq"],seq,seq) or not _tx(op["tx_id"]) or seen.has(op["tx_id"]) or not _uint(op["request_code"]) or not _uint(op["dest"],122,122) or not _uint(op["response_code"]): return _deny("RESOURCE_SEQUENCE_OR_REPLAY")
        var code: int=int(op["request_code"])
        if code in [1056,1057,1077]:
            if op.has("result") or op.has("context"): return _deny("MOVE_EXTRA_FIELDS")
            result=_move(snap,op)
        elif code in [1058,1450,1451]: result=_resource(snap,op,preview)
        elif code==1065: result=_sale_resource(snap,op,result)
        elif code==1059: result=_make_resource(snap,op)
        else: return _deny("RESOURCE_UNSUPPORTED_REQUEST")
        if not result.get("ok",false): return result
        seen[op["tx_id"]]=true
        result=super.replay(_base_doc(snap))
        if not result.get("ok",false): return _deny("RESOURCE_POST_STATE_"+str(result.get("reason","INVALID")))
    result["scope"]=RESOURCE_SCOPE
    result["response_count"]=seq
    result["snapshot"]=snap.duplicate(true)
    return result
