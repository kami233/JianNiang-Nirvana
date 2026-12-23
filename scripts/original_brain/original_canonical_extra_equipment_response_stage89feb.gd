extends "res://scripts/original_brain/original_canonical_serial_response_stage89fd.gd"
# Explicit synthetic account extension only. The legacy pure legality probe is reused;
# no legacy writer is attached, and dummy probe results are never persisted.
const ExtraGate=preload("res://scripts/original_brain/original_equipment_request_gate_stage88.gd")
const ExtraReplay=preload("res://scripts/original_brain/original_equipment_resource_replay_stage87b.gd")
const EXTRA_FIELDS={1450:["m_from_card","m_card_inst_id","m_fabao_inst_id","m_materials"],1451:["m_from_card","m_card_inst_id","m_fabao_inst_id","m_lock_prop_idx1","m_lock_prop_idx2"],1065:["m_fabao_inst_ids"]}
const EXTRA_REPLIES={1450:[9003530],1451:[9003531],1065:[1]}
func open_session(host: Node,path: String) -> bool:
    if OS.get_environment("JN_O9FEB_EXPLICIT_EXTRA")!="1": return false
    return super.open_session(host,path)
func _fields_for(code: int) -> Array:
    return EXTRA_FIELDS[code] if EXTRA_FIELDS.has(code) else super._fields_for(code)
func _replies_for(code: int) -> Array:
    return EXTRA_REPLIES[code] if EXTRA_REPLIES.has(code) else super._replies_for(code)
func route_for(code: int,packet: Dictionary) -> String:
    if code in [1450,1451]: return "_o8c_begin_from_list"
    if code==1065: return "_o8d_begin_from_sale"
    return super.route_for(code,packet)
func _probe_extra(view: Dictionary,tx: String,code: int,packet: Dictionary) -> Dictionary:
    var helper: RefCounted=Store.new()
    if not view.get("ok",false) or not view.get("state") is Dictionary or not EXTRA_FIELDS.has(code): return {}
    if not helper.call("_shape",packet,_fields_for(code)): return {}
    var state: Dictionary=view["state"]
    var snapshot: Dictionary=helper.call("_wire_snapshot",state)
    var doc: Dictionary={"version":1,"scope":ExtraReplay.RESOURCE_SCOPE,"snapshot":snapshot,"responses":[]}
    var projection: Dictionary=ExtraReplay.new().call("replay",doc)
    if not projection.get("ok",false): return {}
    # Reuse original ordinary sale quote (assistant=false), not ID ranges.
    if code==1065:
        if not packet["m_fabao_inst_ids"] is Array: return {}
        var ids: Array=[]
        for iid in packet["m_fabao_inst_ids"]:
            if not helper.call("_integer",iid,1,2147483647) or ids.has(int(iid)): return {}
            ids.append(int(iid))
        if ids.is_empty(): return {}
        var rows: Array=[]
        for row in projection["rows"]:
            var item: Dictionary=row.duplicate(true)
            item["instance_id"]=int(item["fabao"]["m_fabao_inst_id"])
            rows.append(item)
        var sale: RefCounted=preload("res://scripts/original_brain/original_equipment_sale_stage80.gd").new()
        if not sale.call("load_source") or not sale.call("quote",rows,ids,false).get("ok",false): return {}
    var op: Dictionary={"seq":1,"tx_id":tx,"request_code":code,"dest":122,"response_code":int(_replies_for(code)[0]),"packet":packet.duplicate(true)}
    if not ExtraGate.new().call("_probe",{"document":doc,"projection":projection},op): return {}
    op.erase("result")
    return op
func issue(page: Node,handle: int,tx: String,code: int,dest: int,packet: Dictionary,generation: int,token: String) -> Dictionary:
    if EXTRA_FIELDS.has(code):
        if not _active() or _busy or not _pending.is_empty(): return _denied("FEB_BUSY_OR_INACTIVE")
        var view: Dictionary=snapshot(page,handle)
        if view.get("generation")!=generation or view.get("token")!=token or _probe_extra(view,tx,code,packet).is_empty(): return _denied("FEB_SOURCE_PREFLIGHT")
    return super.issue(page,handle,tx,code,dest,packet,generation,token)
func _response_wire(pending: Dictionary,response_code: int,body: Variant) -> Dictionary:
    var code: int=int(pending["code"])
    if not EXTRA_FIELDS.has(code): return super._response_wire(pending,response_code,body)
    if code==1065:
        if body!=null: return {}
    elif not body is Dictionary: return {}
    var view: Dictionary=_pages.call("snapshot",_account,_handle)
    if view.get("generation")!=pending["generation"] or view.get("token")!=pending["token"]: return {}
    var op: Dictionary=_probe_extra(view,str(pending["tx_id"]),code,pending["packet"])
    if op.is_empty(): return {}
    op["response_code"]=response_code
    if code!=1065: op["result"]=body.duplicate(true)
    return op
