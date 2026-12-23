extends RefCounted
# Private identity namespace only. No authority to mint trusted battle IDs or publish.
const EStore=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
const EPreview=preload("res://scripts/original_brain/original_battle_ordered_candidate_stage93d7d.gd")
func deny_e(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"published":false,"commit_allowed":false,"trusted_identity":false}
func key_e(player: int, identity: String) -> String:
    if player!=123 or not identity.begins_with("123:TEST_") or identity.length()>96: return ""
    for i in range(identity.length()):
        var ch: String=identity.substr(i,1)
        if not "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_:-".contains(ch): return ""
    # Stable across generations and report/content changes: one battle, one key.
    return "T8E_TEST_BATTLE_"+identity.sha256_text()
func inspect_e(head: Dictionary,plan: Dictionary,config: Dictionary,receipt: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O13_T8E_EXPLICIT_TEST")!="1": return deny_e("EXPLICIT_SCOPE")
    var store: RefCounted=EStore.new();var preview: RefCounted=EPreview.new()
    if not head.get("ok",false) or head.get("published",true) or head.get("real_player_bound",true) or head.get("master_blocked",0)!=14 or not head.get("state") is Dictionary or not head.get("transactions") is Dictionary: return deny_e("HEAD_SCOPE")
    var state: Dictionary=head["state"]
    if not store.call("valid_state",state) or state.get("scope")!="O9D_EXPLICIT_TEST_ONLY": return deny_e("HEAD_STATE")
    var key: String=key_e(int(state["packet_context"]["m_MyId"]),str(plan.get("identity","")))
    if key.is_empty(): return deny_e("IDENTITY_SHAPE")
    # A preflight cannot infer that an existing transaction has the right content.
    # No registered settlement op exists yet, so reserve this namespace fail-closed.
    if head["transactions"].has(key): return deny_e("IDENTITY_ALREADY_PRESENT_UNREGISTERED")
    if not preview.call("verify_receipt_d",state,plan,config,int(head["generation"]),str(head["token"]),receipt): return deny_e("RECEIPT_HEAD_MISMATCH")
    var result: Dictionary=preview.call("candidate_d",state,plan,config,int(head["generation"]),str(head["token"]))
    if not result.get("ok",false): return deny_e("CANDIDATE_HELD")
    return {"ok":true,"reason":"PRIVATE_IDENTITY_PREFLIGHT_ONLY","transaction_key":key,"generation":head["generation"],"token":head["token"],"receipt_sha256":receipt["receipt_sha256"],"candidate_changed":result["candidate_changed"],"published":false,"commit_allowed":false,"trusted_identity":false}
