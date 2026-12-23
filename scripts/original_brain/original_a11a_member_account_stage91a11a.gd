extends "res://scripts/original_brain/original_a10b_unified_equipment_account_stage91a10b.gd"
func _enabled() -> bool:
    return OS.get_environment("JN_O11A11A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A11_EXPLICIT_TEST")=="1" and super._enabled()
func _bind(path: String,player_id: int,_initial: Dictionary,creating: bool) -> bool:
    if creating or not _enabled() or _store!=null or _busy or player_id!=123: return false
    var s: RefCounted=preload("res://scripts/original_brain/original_a11a_member_store_stage91a11a.gd").new()
    if not s.call("attach",path) or not s.call("acquire"): return false
    var h: Dictionary=s.call("load_latest")
    if not h.get("ok",false) or int(h.get("generation",0))<45 or int(h["state"]["packet_context"]["m_MyId"])!=player_id:
        s.call("release");return false
    var b: RefCounted=_project(s,h["state"])
    if b==null:
        s.call("release");return false
    _store=s;_master=b;_head=h.duplicate(true);_fault=false
    return true
func candidates(form_id: int,generation: int,token: String) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty() or int(v["generation"])!=generation or v["token"]!=token: return {}
    return _store.call("candidate_rows",v["state"],form_id).duplicate(true)
func member_ops(selected: Array,generation: int,token: String) -> Array:
    var v: Dictionary=account_view()
    if v.is_empty() or int(v["generation"])!=generation or v["token"]!=token: return []
    var body: Dictionary=_store.call("member_body",v["state"],0,selected)
    if body.is_empty(): return []
    return [{"kind":"A11A_FORM_MEMBER_ACK_V1","selected":selected.duplicate(true),"wire":{"tx_id":"A10B_MEMBER_"+str(generation),"request_code":1054,"response_code":1,"dest":122,"body":body,"ack":null}}]
func submit_test(tx: String,ops: Array,generation: int,token: String) -> Dictionary:
    if not _enabled() or _store==null or not _store.call("_a11a_op",ops): return {"ok":false,"reason":"A11A_SCOPE"}
    return super.submit_test(tx,ops,generation,token)
