extends RefCounted
# Detached, single-pending session adapter. No MGNetManager, true server or player.
const Writer=preload("res://scripts/original_brain/original_equipment_event_journal_stage87d.gd")
const Replay=preload("res://scripts/original_brain/original_equipment_resource_replay_stage87b.gd")
const Catalog=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const Preview=preload("res://scripts/original_brain/original_formal_develop_preview_stage77.gd")
const SUCCESS={1059:9002006,1065:1,1056:1,1057:1,1077:1,1058:9002005,1450:9003530,1451:9003531}
const FIELDS={1059:["m_recipe_id","m_card_inst_id","m_fabao_inst_id","m_equipFabao_SlotIdx","m_fabao_to_card_inst_id"],1065:["m_fabao_inst_ids"],1056:["m_card_inst_id","m_fabao_inst_id","m_from_card_inst_id","m_from_card","m_slot_idx"],1057:["m_card_inst_id","m_slot_idx"],1077:["m_card_inst_id"],1058:["m_from_card","m_card_inst_id","m_fabao_inst_id","m_IsAuto"],1450:["m_from_card","m_card_inst_id","m_fabao_inst_id","m_materials"],1451:["m_from_card","m_card_inst_id","m_fabao_inst_id","m_lock_prop_idx1","m_lock_prop_idx2"]}
const XP={7011:10,7012:100,7013:500,7014:10000}
var _writer: RefCounted
var _pending: Dictionary={}
var _issued: Dictionary={}
var _busy: bool=false
var _replay: RefCounted=Replay.new()
var _catalog: RefCounted=Catalog.new()
func _deny(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"published":false,"gameplay_authorized":false,"master_blocked":14}
func _shape(v: Variant,fields: Array) -> bool:
    if not v is Dictionary or v.size()!=fields.size(): return false
    for k in fields:
        if not v.has(k): return false
    return true
func _u(v: Variant,lo: int=0,hi: int=4294967295) -> bool:
    return (typeof(v)==TYPE_INT or typeof(v)==TYPE_FLOAT) and is_finite(float(v)) and float(v)==floor(float(v)) and float(v)>=lo and float(v)<=hi
func _cap(projection: Dictionary) -> bool:
    for row in projection.get("rows",[]):
        var g: Dictionary=row["fabao"]
        var cfg: Dictionary=_catalog.call("config","Fabaos",int(g["m_fabao_id"]))
        if not _u(g["m_level"],1,int(cfg.get("lvlimit",0))): return false
    return true
func open_session(writer: RefCounted) -> bool:
    if _writer!=null or _busy or writer==null or writer.get_script()!=Writer: return false
    var r: Dictionary=writer.call("load_latest")
    if not r.get("ok",false) or not r.get("published",false) or r.get("generation",0)<1 or not _cap(r["projection"]): return false
    _writer=writer
    return true
func close_session() -> bool:
    if _busy or _writer==null: return false
    _pending.clear()
    _issued.clear()
    _writer=null
    return true
func _expire() -> void:
    if not _busy and not _pending.is_empty() and Time.get_ticks_msec()>=int(_pending["deadline"]): _pending.clear()
func has_pending() -> bool:
    _expire()
    return not _pending.is_empty()
func _id_valid(tx: String) -> bool:
    if tx.length()<1 or tx.length()>80: return false
    for i in range(tx.length()):
        if not "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789:_-".contains(tx.substr(i,1)): return false
    return true
func _candidate(current: Dictionary,op: Dictionary) -> Dictionary:
    var doc: Dictionary=current["document"].duplicate(true)
    doc["responses"].append(op.duplicate(true))
    return doc
# Use a disposable replay projection as a request legality probe, never as
# a fabricated accepted response. For enhance/reset server values are unknown.
func _probe(current: Dictionary,op: Dictionary) -> bool:
    var p: Dictionary=op["packet"]
    var code: int=int(op["request_code"])
    if code==1059:
        var plan: Dictionary=_replay.call("_make_plan",current["projection"]["snapshot"],p)
        return plan.get("ok",false)
    if code in [1058,1450,1451]:
        var snap: Dictionary=current["projection"]["snapshot"]
        var g: Dictionary=_replay.call("_owned",snap,p)
        if g.is_empty(): return false
        if code==1058:
            if typeof(p["m_IsAuto"])!=TYPE_BOOL: return false
            var cfg: Dictionary=_catalog.call("config","Fabaos",int(g["m_fabao_id"]))
            if int(g["m_level"])>=int(cfg.get("lvlimit",0)): return false
            op["result"]={"m_cost_money":0,"m_level_add":[1]}
        elif code==1450:
            if not p["m_materials"] is Array or p["m_materials"].is_empty() or p["m_materials"].size()>4: return false
            var gain: int=0
            var seen: Dictionary={}
            for m in p["m_materials"]:
                if not _shape(m,["m_item_id","m_quantity"]) or not _u(m["m_item_id"],7011,7014) or not _u(m["m_quantity"]): return false
                var item: int=int(m["m_item_id"])
                if seen.has(item): return false
                seen[item]=true
                gain+=int(m["m_quantity"])*int(XP[item])
            if gain<=0 or gain>int(snap["m_money"]): return false
            if not g.has("m_enchant_level") or not g.has("m_enchant_exp"): return false
            var preview: RefCounted=Preview.new()
            if not preview.call("load_source"): return false
            var projected: Dictionary=preview.call("preview_exp",int(g["m_enchant_level"]),int(g["m_enchant_exp"]),gain)
            if projected.is_empty(): return false
            op["context"]={"m_cost":gain,"m_old_enchant_level":int(g["m_enchant_level"])}
            op["result"]={"m_final_exp":int(projected["exp"]),"m_final_level":int(projected["level"])}
        else:
            op["result"]={"m_prop_id1":g.get("m_enchant_prop_id1",-1),"m_prop_id2":g.get("m_enchant_prop_id2",-1),"m_prop_id3":g.get("m_enchant_prop_id3",-1),"m_cost":0}
    var projection: Dictionary=_replay.call("replay",_candidate(current,op))
    return projection.get("ok",false) and _cap(projection)
func begin(tx: String,code: int,dest: int,packet: Dictionary,generation: int,token: String,ttl_ms: int=30000) -> Dictionary:
    if _writer==null or _busy: return _deny("SESSION_NOT_READY")
    _expire()
    if not _pending.is_empty(): return _deny("REQUEST_IN_FLIGHT")
    if not SUCCESS.has(code) or dest!=122 or not _shape(packet,FIELDS[code]) or not _id_valid(tx) or ttl_ms<1 or ttl_ms>60000: return _deny("REQUEST_SCHEMA")
    if _issued.has(tx): return _deny("REQUEST_ID_ALREADY_USED_IN_SESSION")
    if _issued.size()>=256: return _deny("SESSION_REQUEST_LIMIT")
    var current: Dictionary=_writer.call("load_latest")
    if not current.get("ok",false) or not current.get("published",false) or current.get("generation")!=generation or current.get("token")!=token: return _deny("REQUEST_STALE_STATE")
    if generation>=64 or not _cap(current["projection"]): return _deny("REQUEST_SOURCE_CAP_OR_LIMIT")
    for old in current["document"]["responses"]:
        if old["tx_id"]==tx: return _deny("REQUEST_ID_ALREADY_COMMITTED")
    var op: Dictionary={"seq":current["document"]["responses"].size()+1,"tx_id":tx,"request_code":code,"dest":dest,"response_code":SUCCESS[code],"packet":packet.duplicate(true)}
    if not _probe(current,op): return _deny("REQUEST_PREFLIGHT_REJECTED")
    # Discard the probe's dummy result. Retain local develop quote only.
    op.erase("result")
    var ticket: String=Crypto.new().generate_random_bytes(24).hex_encode()
    if ticket.length()!=48: return _deny("TICKET_GENERATION_FAILED")
    _issued[tx]=true
    _pending={"ticket":ticket,"op":op,"generation":generation,"token":token,"deadline":Time.get_ticks_msec()+ttl_ms}
    return {"ok":true,"ticket":ticket,"tx_id":tx,"request_code":code,"dest":dest,"packet":packet.duplicate(true),"generation":generation,"published":false,"gameplay_authorized":false,"master_blocked":14}
func cancel(ticket: String) -> bool:
    _expire()
    if _busy or _pending.is_empty() or _pending["ticket"]!=ticket: return false
    _pending.clear()
    return true
func accept(ticket: String,code: int,dest: int,response_code: int,result_data: Variant=null) -> Dictionary:
    if _writer==null or _busy: return _deny("SESSION_NOT_READY")
    _expire()
    if _pending.is_empty(): return _deny("NO_PENDING_REQUEST")
    if _pending["ticket"]!=ticket or _pending["op"]["request_code"]!=code or dest!=122: return _deny("RESPONSE_SESSION_MISMATCH")
    # Consume the matched request exactly once, even when result validation fails.
    var pending: Dictionary=_pending.duplicate(true)
    _pending.clear()
    if response_code==2: return _deny("SOURCE_OPERATION_FAILED" if result_data==null else "FAILURE_RESPONSE_HAS_BODY")
    if response_code!=SUCCESS[code] and not (code==1059 and response_code==9002021): return _deny("RESPONSE_CODE_MISMATCH")
    var op: Dictionary=pending["op"]
    if code==1059: op["response_code"]=response_code
    if code in [1058,1450,1451,1059]:
        if not result_data is Dictionary: return _deny("RESPONSE_BODY_REQUIRED")
        op["result"]=result_data.duplicate(true)
    elif result_data!=null: return _deny("SALE_RESPONSE_HAS_BODY" if code==1065 else "MOVE_RESPONSE_HAS_BODY")
    var current: Dictionary=_writer.call("load_latest")
    if not current.get("ok",false) or current.get("generation")!=pending["generation"] or current.get("token")!=pending["token"]: return _deny("RESPONSE_STALE_STATE")
    var doc: Dictionary=_candidate(current,op)
    var projected: Dictionary=_replay.call("replay",doc)
    if not projected.get("ok",false) or not _cap(projected): return _deny("RESPONSE_REPLAY_OR_SOURCE_CAP_REJECTED")
    _busy=true
    var receipt: Dictionary=_writer.call("commit",doc,int(pending["generation"]),str(pending["token"]))
    _busy=false
    if not receipt.get("ok",false): return receipt
    if not receipt.get("published",false) or receipt.get("generation")!=int(pending["generation"])+1: return _deny("COMMIT_WITNESS_MISMATCH")
    return receipt
