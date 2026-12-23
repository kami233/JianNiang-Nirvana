extends "res://scripts/signin_a6_runtime.gd"
# Reuse exact existing formal page hierarchy, assets and animations. Never call base configure/save in this scope.
var _a5_owner: RefCounted
var _a5_last: Dictionary={}
func set_test_owner(owner: RefCounted) -> void: _a5_owner=owner
func configure(target: Control) -> void:
    page=target
    audit_mode=false
    data=_json_dict(CONFIG_PATH)
    if OS.get_environment("JN_MAINLINE_R4_GM")=="1":
        var sys_now: Dictionary=Time.get_date_dict_from_system()
        displayed_month=int(sys_now.get("month",12));effective_year=int(sys_now.get("year",2026));effective_day=int(sys_now.get("day",1))
    else:
        displayed_month=11;effective_year=2026;effective_day=3
    if _a5_owner==null or data.is_empty():
        page.hide();return
    state=_a5_owner.call("ui_state")
    if state.is_empty():
        page.hide();return
    var atlas_res: Resource=load(ATLAS_PATH) if ResourceLoader.exists(ATLAS_PATH) else null
    if atlas_res is Texture2D: atlas=atlas_res as Texture2D
    else: resource_errors.append("Animation/Kuang_guang.png")
    _populate()
    set_process(true)
func _on_item_pressed(day: int) -> void:
    if _a5_owner==null or _a5_owner.call("ui_state").is_empty(): return
    var rec: Dictionary=_reward_for(day)
    if rec.is_empty(): return
    var detail: Dictionary=data.get("items",{}).get(str(int(rec.get("item_id",0))),{})
    var row: Dictionary=_a5_owner.call("signin_row",displayed_month,day)
    if not row.get("can_take",false):
        _a5_last={"ok":false,"reason":"A5_NOT_CLAIMABLE"}
        # Preserve original preview route for nonclaimable days, not a receipt mutation.
        _open_native_detail(rec,detail,_reward_quantity(rec))
        return
    _a5_last=_a5_owner.call("click_signin",day)
    state=_a5_owner.call("ui_state")
    if state.is_empty():
        page.hide();return
    _refresh_states()
    if _a5_last.get("ok",false) and _a5_last.get("published",false):
        _open_native_reward(rec,detail,_reward_quantity(rec))
func a5_report() -> Dictionary:
    return {"scope":"A5_ISOLATED_UI_TEST","state":state.duplicate(true),"last":_a5_last.duplicate(true),"legacy_receipt_loaded":not _asset_snapshot.is_empty(),"missing":resource_errors.duplicate(),"master_blocked":14}
