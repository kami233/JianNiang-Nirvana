extends "res://scripts/original_brain/original_a5_ui_account_stage91a5.gd"
const FormationStore=preload("res://scripts/original_brain/original_a7_formation_snapshot_store_stage91a7.gd")
const FormationAttr=preload("res://scripts/original_brain/original_a7_formation_attributes_stage91a7.gd")
func _enabled() -> bool:
    return OS.get_environment("JN_O11A7_EXPLICIT_TEST")=="1" and super._enabled()
func _bind(path: String,player_id: int,_initial: Dictionary,creating: bool) -> bool:
    if creating or not _enabled() or _store!=null or _busy or player_id!=123: return false
    var s: RefCounted=FormationStore.new()
    if not s.call("attach",path) or not s.call("acquire"): return false
    var h: Dictionary=s.call("load_latest")
    if not h.get("ok",false) or int(h.get("generation",0))!=13 or int(h["state"]["packet_context"]["m_MyId"])!=player_id:
        s.call("release");return false
    var b: RefCounted=_project(s,h["state"])
    if b==null: s.call("release");return false
    _store=s;_master=b;_head=h.duplicate(true);_fault=false
    return true
func open_ui_test(path: String,fixture: Dictionary) -> bool:
    var root_path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT")
    if not fixture.is_empty() or root_path.is_empty() or path!=root_path.path_join("JN_A11O9D_o9e_cb_a2_account"): return false
    return open_test_account(path,123)
func ui_attributes(iid: int) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty(): return {"ok":false,"reason":"A7_NO_OWNER"}
    return FormationAttr.from_master(_master,v["state"],iid)
