extends "res://scripts/original_brain/original_persistent_master_handoff_stage90cb.gd"
const LoginStore=preload("res://scripts/original_brain/original_reward_login_reconcile_store_stage91a3c.gd")
func _enabled() -> bool:
    return OS.get_environment("JN_O11A3C_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3B_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A2_EXPLICIT_TEST")=="1" and super._enabled()
func _bind(path: String,player_id: int,_initial: Dictionary,creating: bool) -> bool:
    if creating or not _enabled() or _store!=null or _busy or player_id!=123: return false
    var s: RefCounted=LoginStore.new()
    if not s.call("attach",path) or not s.call("acquire"): return false
    var h: Dictionary=s.call("load_latest")
    if not h.get("ok",false) or int(h.get("generation",0))<9 or int(h["state"]["packet_context"]["m_MyId"])!=player_id:
        s.call("release");return false
    var b: RefCounted=_project(s,h["state"])
    if b==null:
        s.call("release");return false
    _store=s;_master=b;_head=h.duplicate(true);_fault=false
    return true
func submit_test(tx: String,ops: Array,generation: int,token: String) -> Dictionary:
    if not _enabled() or _store==null or not _store.call("pair_op",ops): return {"ok":false,"reason":"A3C_PAIR_SCOPE"}
    return super.submit_test(tx,ops,generation,token)
func preview_reward(w: Dictionary) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty(): return {"ok":false,"reason":"A3C_NOT_ACTIVE"}
    return _store.call("preview_receipt",v["state"],w)
