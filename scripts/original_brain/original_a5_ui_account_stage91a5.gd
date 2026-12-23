extends "res://scripts/original_brain/original_signin_card_reward_handoff_stage91a4.gd"
# Explicit local fixture only. No server request or old receipt owner fallback.
const Attr=preload("res://scripts/original_brain/original_full_catalog_attributes_stage57.gd")
var _pair: Dictionary={}
var _a5_click_busy: bool=false
func _enabled() -> bool:
    return OS.get_environment("JN_O11A5_EXPLICIT_TEST")=="1" and super._enabled()
func open_ui_test(path: String,fixture: Dictionary) -> bool:
    var root_path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT")
    if root_path.is_empty() or path!=root_path.path_join("JN_A11O9D_o9e_cb_a2_account"): return false
    if not open_test_account(path,123): return false
    var v: Dictionary=account_view()
    var generation: int=int(v.get("generation",0))
    if generation==11 and not fixture.is_empty():
        if fixture.get("month",0)!=11 or fixture.get("day",0)!=3 or not fixture.get("receipt") is Dictionary or not fixture.get("snapshot") is Dictionary or not preview_reward(fixture["receipt"],11,3).get("ok",false):
            close_account();return false
        _pair=fixture.duplicate(true)
    elif generation!=12 or not fixture.is_empty():
        close_account();return false
    return true
func ui_state() -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty(): return {}
    var c: Dictionary=v["state"]["packet_context"]
    return {"step":int(c["m_sign_in_step"]),"signed_in":bool(c["m_signed_in"]),"generation":int(v["generation"]),"token":v["token"],"month":11,"capacity":int(v["state"]["capacity"]["m_num_card_slots"]),"real_player_bound":false}
func click_signin(day: int) -> Dictionary:
    var v: Dictionary=account_view()
    if _a5_click_busy or v.is_empty() or day!=3 or _pair.is_empty() or not signin_row(11,day).get("can_take",false): return {"ok":false,"reason":"A5_CLICK_FENCE"}
    _a5_click_busy=true
    var result: Dictionary=super.submit_test(str(_pair["tx_id"]),[{"kind":"A4_SIGNIN_LOGIN_PAIR_V1","wire":_pair}],int(v["generation"]),str(v["token"]))
    _a5_click_busy=false
    if result.get("ok",false) and result.get("published",false): _pair.clear()
    return result
func ui_attributes(iid: int) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty(): return {"ok":false,"reason":"A5_NO_OWNER"}
    var runtime: RefCounted=_master.get("_runtime") as RefCounted
    if runtime==null: return {"ok":false,"reason":"A5_NO_REGISTRY"}
    var index: RefCounted=runtime.get("_live_index") as RefCounted
    var form: Variant=null
    for f in v["state"]["forms"]:
        for slot in f["m_slots"]:
            if int(slot["m_card_inst_id"])==iid:
                if form!=null: return {"ok":false,"reason":"A5_FORM_AMBIGUOUS"}
                form=int(f["m_form_idx"])
    # Explicit zero guild inputs for this synthetic test, never infer live guild bonuses.
    return Attr.new().call("read_attributes",index,iid,form,0.0,0.0)

func submit_test(_tx: String,_ops: Array,_generation: int,_token: String) -> Dictionary:
    return {"ok":false,"reason":"A5_DIRECT_WRITE_BLOCKED"}
func close_account() -> bool:
    if _a5_click_busy: return false
    var ok: bool=super.close_account()
    if ok: _pair.clear()
    return ok
