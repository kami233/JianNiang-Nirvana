extends "res://scripts/original_brain/original_persistent_master_handoff_stage90cb.gd"
const A2Store=preload("res://scripts/original_brain/original_guide_signin_store_stage91a2.gd")
# Reuse O10CB's private Master assembly and publish/recheck, not a second writer.
func _enabled() -> bool:
    return OS.get_environment("JN_O11A2_EXPLICIT_TEST")=="1" and super._enabled()
func _bind(path: String,player_id: int,initial: Dictionary,creating: bool) -> bool:
    if creating or not _enabled() or _store!=null or _busy or player_id!=123: return false
    var s: RefCounted=A2Store.new()
    if not s.call("attach",path) or not s.call("acquire"): return false
    var h: Dictionary=s.call("load_latest")
    if not h.get("ok",false) or int(h.get("generation",0))<3 or int(h["state"]["packet_context"]["m_MyId"])!=player_id:
        s.call("release")
        return false
    var b: RefCounted=_project(s,h["state"])
    if b==null:
        s.call("release")
        return false
    _store=s
    _master=b
    _head=h.duplicate(true)
    _fault=false
    return true
func submit_test(tx: String,ops: Array,generation: int,token: String) -> Dictionary:
    if not _enabled() or _store==null or not _store.call("_a2",ops): return {"ok":false,"reason":"A2_SCOPE"}
    return super.submit_test(tx,ops,generation,token)
