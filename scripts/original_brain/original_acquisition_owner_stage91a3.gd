extends "res://scripts/original_brain/original_guide_signin_owner_stage91a2.gd"
const A3Handoff=preload("res://scripts/original_brain/original_acquisition_handoff_stage91a3.gd")
func _enabled() -> bool:
    return OS.get_environment("JN_O11A3_EXPLICIT_TEST")=="1" and super._enabled()
func bind_test(account: RefCounted) -> bool:
    if not _enabled() or _groups.is_empty() or _account!=null or account==null or account.get_script()!=A3Handoff: return false
    var v: Dictionary=account.call("account_view")
    if v.is_empty() or v.get("real_player_bound",true) or v.get("master_blocked",0)!=14 or v["state"]["packet_context"]["m_MyId"]!=123: return false
    _account=account
    return true
func preview_acquisition(row: Dictionary) -> Dictionary:
    var v: Dictionary=_view()
    if v.is_empty() or _dispatching: return _deny("A3_PREVIEW_SCOPE")
    return _account.get("_store").call("acquisition_plan",v["state"],row)
func issue(code: int,arg: Variant) -> Dictionary:
    if code!=1383: return _deny("A3_GUIDE_GAIN_SCOPE")
    return super.issue(code,arg)
