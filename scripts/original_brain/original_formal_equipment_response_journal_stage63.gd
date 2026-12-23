extends RefCounted
# Restricted migration response projection, not a guide server or gameplay authority.
const KEY = "a10w_equipment_journal"
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner = preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Index = preload("res://scripts/original_brain/original_card_fabao_form_live_index_stage29.gd")
const Port = preload("res://scripts/original_brain/original_full_catalog_equipment_response_stage58.gd")
const GUIDE_CONFIG = 221111001
const GUIDE_CODE = 9002013
func _fail(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"gameplay_authorized":false,"master_blocked":14}
func _uint(v: Variant,lo: int=0,hi: int=4294967295) -> bool:
    if typeof(v)!=TYPE_INT and typeof(v)!=TYPE_FLOAT: return false
    var n: float=float(v)
    return is_finite(n) and n>=lo and n<=hi and floor(n)==n
func _tx(v: Variant) -> bool:
    if not v is String or v.is_empty() or v.length()>96: return false
    for i in range(v.length()):
        var c: int=v.unicode_at(i)
        if not ((c>=48 and c<=57) or (c>=65 and c<=90) or (c>=97 and c<=122) or c==45 or c==95 or c==58 or c==46): return false
    return true
func _blank() -> Dictionary:
    return {"version":1,"scope":"LOCAL_UNVERIFIED_GUIDE_RESPONSE_ONLY","entries":[]}
func project(state: Dictionary, card_state: Dictionary) -> Dictionary:
    if not card_state.get("ok",false): return _fail("CARD_STATE_INVALID")
    if not state.has(KEY): return {"ok":true,"present":false,"transaction_count":0,"fabaos":0,"gameplay_authorized":false,"master_blocked":14}
    var j: Variant=state[KEY]
    if not j is Dictionary or j.size()!=3 or not _uint(j.get("version"),1,1) or j.get("scope")!="LOCAL_UNVERIFIED_GUIDE_RESPONSE_ONLY" or not j.get("entries") is Array: return _fail("EQUIPMENT_JOURNAL_SCHEMA")
    var entries: Array=j["entries"]
    if entries.is_empty() or entries.size()>1000: return _fail("EQUIPMENT_JOURNAL_LIMIT")
    var seen: Dictionary={}
    var cards: Array=[]
    var ids: Array=card_state["cards"].keys()
    ids.sort()
    for iid in ids:
        var c: Dictionary=card_state["cards"][iid]
        var row: Dictionary={"m_card_inst_id":int(iid),"m_card_id":int(c["card_id"]),"m_level":int(c["m_level"]),"m_slots":[]}
        for k in ["m_exp","m_NowHp"]:
            if c.has(k): row[k]=int(c[k])
        cards.append(row)
    var bag: Array=[]
    var catalog: RefCounted=Catalog.new()
    for i in range(entries.size()):
        var e: Variant=entries[i]
        if not e is Dictionary or not _uint(e.get("seq"),i+1,i+1) or not _tx(e.get("tx_id")) or seen.has(e.get("tx_id")) or not e.get("fields") is Dictionary or e.size()!=4: return _fail("EQUIPMENT_ENTRY_INVALID")
        seen[e["tx_id"]]=true
        var f: Dictionary=e["fields"]
        if i==0:
            # Guide display row has m_type=0; never interpret it as a gain packet.
            # Narrow qualification: one explicit decoded type-1 guide-0 response, known display ID and level.
            if e.get("op")!="GUIDE_GAIN" or f.size()!=6 or not _uint(f.get("guide_id"),0,0) or not _uint(f.get("code"),GUIDE_CODE,GUIDE_CODE) or not _uint(f.get("m_type"),1,1) or not _uint(f.get("m_item_id"),GUIDE_CONFIG,GUIDE_CONFIG) or not _uint(f.get("m_item_inst_id"),1) or not _uint(f.get("m_level"),1,1): return _fail("GUIDE_RESPONSE_NOT_CERTIFIED")
            var iid: int=int(f["m_item_inst_id"])
            if card_state["cards"].has(iid) or not catalog.call("base_fabao",GUIDE_CONFIG,1).get("ok",false): return _fail("GUIDE_INSTANCE_COLLISION_OR_CONFIG")
            # CreateFabaoInfo defaults, then SCMaster.GainItem (type 1).
            var config: Dictionary=catalog.call("config","Fabaos",GUIDE_CONFIG)
            var el: String=str(config.get("element_type",""))
            bag.append({"m_fabao_id":GUIDE_CONFIG,"m_fabao_inst_id":iid,"m_level":1,"m_exp":0,"m_quality_level":0,"m_enchant_exp":0,"m_enchant_level":1 if el in ["xb","yb","tb"] else 0,"m_host":-1})
        elif e.get("op")=="EQUIP":
            if f.size()!=5 or not _uint(f.get("card"),1) or not _uint(f.get("slot"),0,255) or not _uint(f.get("fabao"),1) or typeof(f.get("from_card"))!=TYPE_BOOL or not _uint(f.get("from_id")) or (not f["from_card"] and int(f["from_id"])!=0): return _fail("EQUIP_FIELDS_INVALID")
        elif e.get("op")=="UNEQUIP":
            if f.size()!=3 or not _uint(f.get("card"),1) or not _uint(f.get("slot"),0,255) or typeof(f.get("all"))!=TYPE_BOOL: return _fail("UNEQUIP_FIELDS_INVALID")
        elif e.get("op")=="LEVEL":
            if f.size()!=2 or not _uint(f.get("fabao"),1) or not _uint(f.get("level"),1,255): return _fail("LEVEL_FIELDS_INVALID")
        else: return _fail("EQUIPMENT_OPERATION_NOT_CERTIFIED")
    var record: RefCounted=Record.new()
    var owner: RefCounted=Owner.new()
    var index: RefCounted=Index.new()
    var port: RefCounted=Port.new()
    if not owner.call("open_isolated",record) or not owner.call("stage_full_catalog_subset",cards,bag,[]).get("ok",false) or not owner.call("run_source_onloaded_subset").get("ok",false) or not index.call("attach_full_catalog_readonly",record,owner) or not port.call("attach",index):
        port.call("close")
        index.call("close_quarantine")
        owner.call("close_isolated")
        return _fail("EQUIPMENT_GRAPH_LOAD_FAILED")
    var error: String=""
    for i in range(1,entries.size()):
        var e: Dictionary=entries[i]
        var f: Dictionary=e["fields"]
        var r: Dictionary={}
        match e["op"]:
            "EQUIP": r=port.call("equip_success",e["tx_id"],int(f["card"]),int(f["slot"]),int(f["fabao"]),f["from_card"],int(f["from_id"]))
            "UNEQUIP": r=port.call("unequip_success",e["tx_id"],int(f["card"]),int(f["slot"]),f["all"])
            "LEVEL": r=port.call("level_success",e["tx_id"],int(f["fabao"]),int(f["level"]))
        if not r.get("ok",false):
            error="EQUIPMENT_REPLAY_"+str(r.get("reason","FAILED"))
            break
    # Copy only the final graph; replay events remain on the private unobserved bus.
    var result: Dictionary={"ok":true,"present":true,"transaction_count":entries.size(),"fabaos":1,"cards":owner.get("_cards").duplicate(true),"bag":owner.get("_bag").duplicate(true),"gameplay_authorized":false,"master_blocked":14}
    port.call("close")
    index.call("close_quarantine")
    owner.call("close_isolated")
    return result if error.is_empty() else _fail(error)
func prepare(state: Dictionary, card_state: Dictionary, tx_id: Variant, op: String, fields: Dictionary) -> Dictionary:
    var prior: Dictionary=project(state,card_state)
    if not prior.get("ok",false): return prior
    if not _tx(tx_id): return _fail("EQUIPMENT_TX_INVALID")
    var j: Dictionary=state.get(KEY,_blank()).duplicate(true)
    for e in j["entries"]:
        if e["tx_id"]==tx_id: return _fail("EQUIPMENT_TX_ALREADY_RECORDED")
    j["entries"].append({"seq":j["entries"].size()+1,"tx_id":tx_id,"op":op,"fields":fields.duplicate(true)})
    var next: Dictionary=state.duplicate(true)
    next[KEY]=j
    var projected: Dictionary=project(next,card_state)
    if not projected.get("ok",false): return projected
    return {"ok":true,"state":next}
