extends RefCounted
# Versioned isolated replay envelope. Not a player packet receiver, sender, or save owner.
const Record=preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner=preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Index=preload("res://scripts/original_brain/original_card_fabao_form_live_index_stage29.gd")
const ResponsePort=preload("res://scripts/original_brain/original_full_catalog_equipment_response_stage58.gd")
const Catalog=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const Partition=preload("res://scripts/original_brain/original_master_item_partition_stage7.gd")
const SCOPE="ISOLATED_EQUIPMENT_RESPONSE_REPLAY"
const MAX_UINT=4294967295
const FABAO_OPTIONAL=["m_exp","m_quality_level","m_enchant_exp","m_enchant_level","m_enchant_prop_id1","m_enchant_prop_id2","m_enchant_prop_id3"]
const CARD_OPTIONAL=["m_exp","m_NowHp"]

func _deny(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"gameplay_authorized":false,"master_blocked":14,"published":false}
func _uint(v: Variant,lo: int=0,hi: int=MAX_UINT) -> bool:
    return (typeof(v)==TYPE_INT or typeof(v)==TYPE_FLOAT) and is_finite(float(v)) and float(v)>=lo and float(v)<=hi and floor(float(v))==float(v)
func _shape(v: Variant,required: Array,optional: Array=[]) -> bool:
    if not v is Dictionary: return false
    for k in required:
        if not v.has(k): return false
    for k in v:
        if not required.has(k) and not optional.has(k): return false
    return true
func _tx(v: Variant) -> bool:
    if not v is String or v.is_empty() or v.length()>96: return false
    for i in range(v.length()):
        var c: int=v.unicode_at(i)
        if not ((c>=48 and c<=57) or (c>=65 and c<=90) or (c>=97 and c<=122) or c in [45,95,58,46]): return false
    return true
func _gear(v: Variant,cat: RefCounted) -> Dictionary:
    if not _shape(v,["m_fabao_id","m_fabao_inst_id","m_level"],FABAO_OPTIONAL): return {}
    if not _uint(v["m_fabao_id"],1) or not _uint(v["m_fabao_inst_id"],1) or not _uint(v["m_level"],1,255): return {}
    var g: Dictionary={}
    for k in v:
        if not _uint(v[k]): return {}
        g[k]=int(v[k])
    if not cat.call("base_fabao",g["m_fabao_id"],g["m_level"]).get("ok",false): return {}
    return g
func _valid_slot(cat: RefCounted,c: Dictionary,slot: int,g: Dictionary) -> bool:
    var desc: Dictionary=cat.call("config","CardDesc",c["m_card_id"])
    var cfg: Dictionary=cat.call("config","Fabaos",g["m_fabao_id"])
    var rule: Dictionary=desc.get("slotList",{}).get("$n:"+str(slot+1),{})
    return not rule.is_empty() and rule.get("type")==cfg.get("element_type") and float(rule.get("level_req",INF))<=float(c["m_level"])
func _snapshot(v: Variant) -> Dictionary:
    if not _shape(v,["m_card_set","m_fabao_set","m_other_item_set","m_money","m_gold"]): return _deny("SNAPSHOT_SCHEMA_OR_UNKNOWN_INVENTORY")
    if not _shape(v["m_card_set"],["m_cards"]) or not _shape(v["m_fabao_set"],["m_fabaos"]) or not _shape(v["m_other_item_set"],["m_items"]): return _deny("SNAPSHOT_SET_SCHEMA")
    if not v["m_card_set"]["m_cards"] is Array or not v["m_fabao_set"]["m_fabaos"] is Array or not v["m_other_item_set"]["m_items"] is Array: return _deny("SNAPSHOT_SET_ARRAYS")
    if not _uint(v["m_money"]) or not _uint(v["m_gold"]): return _deny("CURRENCY_UNKNOWN_OR_INVALID")
    var cat: RefCounted=Catalog.new()
    var cards: Array=[]
    var bag: Array=[]
    var items: Array=[]
    var card_ids: Dictionary={}
    var gear_ids: Dictionary={}
    var item_ids: Dictionary={}
    for raw in v["m_card_set"]["m_cards"]:
        if not _shape(raw,["m_card_inst_id","m_card_id","m_level","m_slots"],CARD_OPTIONAL) or not raw["m_slots"] is Array: return _deny("CARD_ROW_INVALID")
        var c: Dictionary={"m_slots":[]}
        for k in raw:
            if k=="m_slots": continue
            if not _uint(raw[k],1 if k in ["m_card_inst_id","m_card_id","m_level"] else 0): return _deny("CARD_PRIMITIVE_INVALID")
            c[k]=int(raw[k])
        if card_ids.has(c["m_card_inst_id"]) or not cat.call("base_card",c["m_card_id"],c["m_level"]).get("ok",false): return _deny("CARD_DUPLICATE_OR_CONFIG")
        card_ids[c["m_card_inst_id"]]=true
        var slots: Dictionary={}
        for s in raw["m_slots"]:
            if not _shape(s,["m_slot_idx","m_fabao"]) or not _uint(s["m_slot_idx"],0,255): return _deny("SLOT_ROW_INVALID")
            var pos: int=int(s["m_slot_idx"])
            var g: Dictionary=_gear(s["m_fabao"],cat)
            if g.is_empty(): return _deny("EQUIPMENT_ROW_INVALID")
            if slots.has(pos) or gear_ids.has(g["m_fabao_inst_id"]) or not _valid_slot(cat,c,pos,g): return _deny("EQUIPMENT_SLOT_DUPLICATE_OR_RULE")
            slots[pos]=true
            gear_ids[g["m_fabao_inst_id"]]=true
            c["m_slots"].append({"m_slot_idx":pos,"m_fabao":g})
        cards.append(c)
    for raw in v["m_fabao_set"]["m_fabaos"]:
        var g: Dictionary=_gear(raw,cat)
        if g.is_empty() or gear_ids.has(g.get("m_fabao_inst_id")): return _deny("BAG_DUPLICATE_OR_INVALID")
        gear_ids[g["m_fabao_inst_id"]]=true
        bag.append(g)
    for raw in v["m_other_item_set"]["m_items"]:
        if not _shape(raw,["m_item_id","m_quantity"]) or not _uint(raw["m_item_id"],1) or not _uint(raw["m_quantity"],1): return _deny("ITEM_ROW_INVALID")
        var iid: int=int(raw["m_item_id"])
        if item_ids.has(iid): return _deny("ITEM_DUPLICATE")
        item_ids[iid]=true
        items.append({"m_item_id":iid,"m_quantity":int(raw["m_quantity"])})
    var partition: RefCounted=Partition.new()
    if not partition.call("configure"): return _deny("ITEM_CONFIG_UNAVAILABLE")
    var parts: Dictionary=partition.call("partition_original_items",items)
    # Original drops unknown config IDs. A complete replay fixture must instead fail closed.
    if not parts.get("valid",false) or not parts.get("unknown_config_ids",[]).is_empty(): return _deny("ITEM_CONFIG_UNKNOWN")
    return {"ok":true,"cards":cards,"bag":bag,"item_rows":parts["items"],"chip_rows":parts["chips"],"gear_ids":gear_ids,"m_money":int(v["m_money"]),"m_gold":int(v["m_gold"])}
func _response(v: Variant,seq: int,seen: Dictionary) -> Dictionary:
    if not _shape(v,["seq","tx_id","request_code","dest","response_code","packet"]) or not _uint(v["seq"],seq,seq) or not _tx(v["tx_id"]) or seen.has(v["tx_id"]): return _deny("RESPONSE_SEQUENCE_OR_REPLAY")
    if not _uint(v["dest"],122,122) or not _uint(v["response_code"],1,1) or not _uint(v["request_code"]): return _deny("RESPONSE_NOT_CERTIFIED_SUCCESS")
    var code: int=int(v["request_code"])
    var fields: Array=[]
    match code:
        1056: fields=["m_card_inst_id","m_fabao_inst_id","m_from_card_inst_id","m_from_card","m_slot_idx"]
        1057: fields=["m_card_inst_id","m_slot_idx"]
        1077: fields=["m_card_inst_id"]
        _: return _deny("REQUEST_NOT_IN_REPLAY_SCOPE")
    var raw: Variant=v["packet"]
    if not _shape(raw,fields): return _deny("PACKET_FIELD_SET")
    var p: Dictionary={}
    for k in raw:
        if k=="m_from_card":
            if typeof(raw[k])!=TYPE_BOOL: return _deny("PACKET_BOOL")
            p[k]=raw[k]
        else:
            if not _uint(raw[k],0 if k in ["m_slot_idx","m_from_card_inst_id"] else 1,255 if k=="m_slot_idx" else MAX_UINT): return _deny("PACKET_UINT")
            p[k]=int(raw[k])
    if code==1056 and bool(p["m_from_card"])!=(int(p["m_from_card_inst_id"])>0): return _deny("PACKET_SOURCE_OWNER_FLAG")
    seen[v["tx_id"]]=true
    return {"ok":true,"code":code,"tx":v["tx_id"],"packet":p}
func _close(port: RefCounted,index: RefCounted,owner: RefCounted) -> void:
    port.call("close")
    index.call("close_quarantine")
    owner.call("close_isolated")
func replay_json(raw: String) -> Dictionary:
    var j: Variant=JSON.parse_string(raw)
    return replay(j)
func replay(document: Variant) -> Dictionary:
    if not _shape(document,["version","scope","snapshot","responses"]) or not _uint(document["version"],1,1) or document["scope"]!=SCOPE or not document["responses"] is Array: return _deny("ENVELOPE_SCHEMA_OR_SCOPE")
    if document["responses"].size()>1000: return _deny("RESPONSE_LIMIT")
    var s: Dictionary=_snapshot(document["snapshot"])
    if not s.get("ok",false): return s
    var seen: Dictionary={}
    var ops: Array=[]
    for raw in document["responses"]:
        var op: Dictionary=_response(raw,ops.size()+1,seen)
        if not op.get("ok",false): return op
        ops.append(op)
    var rec: RefCounted=Record.new()
    var owner: RefCounted=Owner.new()
    var index: RefCounted=Index.new()
    var port: RefCounted=ResponsePort.new()
    if not owner.call("open_isolated",rec) or not owner.call("stage_full_catalog_subset",s["cards"],s["bag"],[]).get("ok",false) or not owner.call("run_source_onloaded_subset").get("ok",false) or not index.call("attach_full_catalog_readonly",rec,owner) or not port.call("attach",index):
        _close(port,index,owner)
        return _deny("ISOLATED_GRAPH_INIT")
    for op in ops:
        var p: Dictionary=op["packet"]
        var r: Dictionary={}
        match op["code"]:
            1056: r=port.call("equip_success",op["tx"],p["m_card_inst_id"],p["m_slot_idx"],p["m_fabao_inst_id"],p["m_from_card"],p["m_from_card_inst_id"])
            1057: r=port.call("unequip_success",op["tx"],p["m_card_inst_id"],p["m_slot_idx"],false)
            1077: r=port.call("unequip_success",op["tx"],p["m_card_inst_id"],0,true)
        if not r.get("ok",false):
            _close(port,index,owner)
            return _deny("RESPONSE_REPLAY_"+str(r.get("reason","FAILED")))
    var rows: Array=[]
    var ids: Array=[]
    for g in owner.get("_bag"): ids.append(int(g["m_fabao_inst_id"]))
    for c in owner.get("_cards"):
        for slot in c["m_slots"]: ids.append(int(slot["m_fabao"]["m_fabao_inst_id"]))
    var actual: Dictionary={}
    for iid in ids:
        var loc: Dictionary=index.call("owner_of_fabao",iid)
        var fb: Dictionary=index.call("fabao_by_inst_id",iid)
        if actual.has(iid) or not s["gear_ids"].has(iid) or loc.is_empty() or fb.is_empty():
            _close(port,index,owner)
            return _deny("FINAL_GRAPH_IDENTITY")
        actual[iid]=true
        var copy: Dictionary=fb.duplicate(true)
        copy["m_host"]=int(loc["card"]) if loc["where"]=="EQUIPPED" else -1
        if loc["where"]=="EQUIPPED": copy["m_slot"]=int(loc["slot"])
        rows.append({"fabao":copy,"location":loc.duplicate(true)})
    if actual.size()!=s["gear_ids"].size() or not index.call("_state_ok"):
        _close(port,index,owner)
        return _deny("FINAL_GRAPH_CONSERVATION")
    var out: Dictionary={"ok":true,"scope":SCOPE,"published":true,"response_count":ops.size(),"equipment_count":rows.size(),"bag_count":owner.get("_bag").size(),"rows":rows,"cards":owner.get("_cards").duplicate(true),"item_rows":s["item_rows"].duplicate(true),"chip_rows":s["chip_rows"].duplicate(true),"m_money":s["m_money"],"m_gold":s["m_gold"],"gameplay_authorized":false,"master_blocked":14}
    _close(port,index,owner)
    return out
