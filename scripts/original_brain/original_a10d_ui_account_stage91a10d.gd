extends "res://scripts/original_brain/original_a10b_unified_equipment_account_stage91a10b.gd"
# Explicit local UI harness only. Reuse A10B store; never touch the real transport.
func _enabled() -> bool:
    return OS.get_environment("JN_O11A10D_EXPLICIT_TEST")=="1" and super._enabled()
func open_ui_test(path: String,fixture: Dictionary) -> bool:
    var root_path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT")
    if not fixture.is_empty() or root_path.is_empty() or path!=root_path.path_join("JN_A11O9D_o9e_cb_a2_account"): return false
    if not open_test_account(path,123): return false
    if int(account_view().get("generation",0))<39:
        close_account();return false
    return true
func submit_test(_tx: String,_ops: Array,_generation: int,_token: String) -> Dictionary:
    return {"ok":false,"reason":"A10D_DIRECT_BLOCKED"}
func _ui_ops(code: int,body: Dictionary,generation: int) -> Array:
    if code not in [1056,1077]: return []
    return [{"kind":"A10B_UNIFIED_EQUIP_ACK_V1","route":"list" if code==1056 else "all","wire":{"tx_id":"A10B_UI_"+str(generation)+"_"+str(code),"request_code":code,"response_code":1,"dest":122,"body":body.duplicate(true),"ack":null}}]
func preview_ui(code: int,body: Dictionary,generation: int,token: String) -> Dictionary:
    if not _enabled() or generation<39: return {"ok":false}
    return preview_test(_ui_ops(code,body,generation),generation,token)
func confirm_ui(code: int,body: Dictionary,generation: int,token: String) -> Dictionary:
    var ops: Array=_ui_ops(code,body,generation)
    if ops.is_empty() or not preview_ui(code,body,generation,token).get("ok",false): return {"ok":false,"reason":"A10D_UI_PRECHECK"}
    return super.submit_test(str(ops[0]["wire"]["tx_id"]),ops,generation,token)

# Same A10B store; distinguish list and drag so drag cannot bypass type checks.
func _drag_ops(body: Dictionary,generation: int) -> Array:
    return [{"kind":"A10B_UNIFIED_EQUIP_ACK_V1","route":"drag","wire":{"tx_id":"A10B_DRAG_UI_"+str(generation),"request_code":1056,"response_code":1,"dest":122,"body":body.duplicate(true),"ack":null}}]
func preview_drag(body: Dictionary,generation: int,token: String) -> Dictionary:
    if not _enabled() or generation<39: return {"ok":false}
    return preview_test(_drag_ops(body,generation),generation,token)
func confirm_drag(body: Dictionary,generation: int,token: String) -> Dictionary:
    if not preview_drag(body,generation,token).get("ok",false): return {"ok":false,"reason":"A10D_DRAG_PRECHECK"}
    var ops: Array=_drag_ops(body,generation)
    return super.submit_test(str(ops[0]["wire"]["tx_id"]),ops,generation,token)
