extends "res://scripts/original_brain/original_persistent_master_handoff_stage90cb.gd"
const LoginStore=preload("res://scripts/original_brain/original_signin_card_reward_store_stage91a4.gd")
func _enabled() -> bool:
    return OS.get_environment("JN_O11A4_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3C_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3B_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A2_EXPLICIT_TEST")=="1" and super._enabled()
func _bind(path: String,player_id: int,_initial: Dictionary,creating: bool) -> bool:
    if creating or not _enabled() or _store!=null or _busy or player_id!=123: return false
    var s: RefCounted=LoginStore.new()
    if not s.call("attach",path) or not s.call("acquire"): return false
    var h: Dictionary=s.call("load_latest")
    if not h.get("ok",false) or int(h.get("generation",0))<10 or int(h["state"]["packet_context"]["m_MyId"])!=player_id:
        s.call("release");return false
    var b: RefCounted=_project(s,h["state"])
    if b==null:
        s.call("release");return false
    _store=s;_master=b;_head=h.duplicate(true);_fault=false
    return true
func submit_test(tx: String,ops: Array,generation: int,token: String) -> Dictionary:
    if not _enabled() or _store==null or not _store.call("a4_op",ops): return {"ok":false,"reason":"A4_SCOPE"}
    return super.submit_test(tx,ops,generation,token)
func preview_reward(w: Dictionary,month: int,day: int) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty(): return {"ok":false,"reason":"A3C_NOT_ACTIVE"}
    return _store.call("preview_signin",v["state"],w,month,day)

func signin_row(month: int,day: int) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty(): return {"ok":false,"reason":"A4_NOT_ACTIVE"}
    return _store.call("signin_row",v["state"],month,day)
func roster_read() -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty(): return {"ok":false,"reason":"A4_NOT_ACTIVE"}
    var state: Dictionary=v["state"]
    var master: Dictionary=v["master"]
    if not master.get("cards") is Array or master["cards"].size()!=state["cards"].size(): return {"ok":false,"reason":"A4_ROSTER_COUNT"}
    var by_id: Dictionary={}
    for c in state["cards"]:
        var iid: int=int(c["m_card_inst_id"])
        if by_id.has(iid): return {"ok":false,"reason":"A4_ROSTER_DUPLICATE"}
        by_id[iid]=c
    var seen: Dictionary={}
    var rows: Array=[]
    for c in master["cards"]:
        var iid: int=int(c["m_card_inst_id"])
        if seen.has(iid) or not by_id.has(iid): return {"ok":false,"reason":"A4_ROSTER_ALIAS"}
        for key in ["m_card_id","m_level","m_NowHp","m_exp","m_protected"]:
            if not c.has(key) or c[key]!=by_id[iid][key]: return {"ok":false,"reason":"A4_ROSTER_FIELD"}
        seen[iid]=true
        rows.append(by_id[iid].duplicate(true))
    return {"ok":true,"generation":v["generation"],"token":v["token"],"rows":rows,"authority":"A4_PRIVATE_MASTER_READ_ONLY","real_ui_owner_switched":false,"master_blocked":14}
