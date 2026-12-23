extends "res://scripts/original_brain/original_canonical_extra_equipment_response_stage89feb.gd"
# Only the certified reachable FormMain routes. No 1057 or new UI button.
const FEC_FIELDS={1056:["m_card_inst_id","m_fabao_inst_id","m_from_card_inst_id","m_from_card","m_slot_idx"],1077:["m_card_inst_id"]}
func open_session(host: Node,path: String) -> bool:
    if OS.get_environment("JN_O9FEC_EXPLICIT_FORM")!="1": return false
    return super.open_session(host,path)
func _fields_for(code: int) -> Array:
    return FEC_FIELDS[code] if FEC_FIELDS.has(code) else super._fields_for(code)
func _replies_for(code: int) -> Array:
    return [1] if FEC_FIELDS.has(code) else super._replies_for(code)
func route_for(code: int,packet: Dictionary) -> String:
    return "_o8b_begin_from_form" if FEC_FIELDS.has(code) else super.route_for(code,packet)
func _move_wire(view: Dictionary,tx: String,code: int,packet: Dictionary) -> Dictionary:
    if not view.get("ok",false) or not view.get("state") is Dictionary or not FEC_FIELDS.has(code): return {}
    var helper: RefCounted=Store.new()
    if not helper.call("_shape",packet,_fields_for(code)): return {}
    var wire: Dictionary={"seq":1,"tx_id":tx,"request_code":code,"dest":122,"response_code":1,"packet":packet.duplicate(true)}
    # 1056/1077 carry no result body. Reuse exact pure owner derivation incl. capacity.
    var trial: Dictionary=helper.call("_derive",view["state"],[{"kind":Store.KIND,"wire":wire}])
    if not trial.get("ok",false): return {}
    return wire
func issue(page: Node,handle: int,tx: String,code: int,dest: int,packet: Dictionary,generation: int,token: String) -> Dictionary:
    if FEC_FIELDS.has(code):
        if not _active() or _busy or not _pending.is_empty(): return _denied("FEC_BUSY_OR_INACTIVE")
        var view: Dictionary=snapshot(page,handle)
        if view.get("generation")!=generation or view.get("token")!=token or _move_wire(view,tx,code,packet).is_empty(): return _denied("FEC_SOURCE_PREFLIGHT")
    return super.issue(page,handle,tx,code,dest,packet,generation,token)
func _response_wire(pending: Dictionary,response_code: int,body: Variant) -> Dictionary:
    var code: int=int(pending["code"])
    if not FEC_FIELDS.has(code): return super._response_wire(pending,response_code,body)
    if response_code!=1 or body!=null: return {}
    var view: Dictionary=_pages.call("snapshot",_account,_handle)
    if view.get("generation")!=pending["generation"] or view.get("token")!=pending["token"]: return {}
    return _move_wire(view,str(pending["tx_id"]),code,pending["packet"])
