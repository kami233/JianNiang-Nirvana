extends RefCounted
# Mapped test drafts only; visually inferred code mapping, NOT a server grant contract.
const Prior = preload("res://scripts/original_brain/original_starter_draft_gate_stage90da.gd")
const SCOPE = "O10DA1_MAPPED_DRAFT_ONLY"
const PINS = {"12":{"id":90201,"config":154401002,"sha256":"09082f4d96bb7ad64084d49895c757205e687e3fba09f3e4982e247db0a63283"},"59":{"id":90202,"config":151101006,"sha256":"4ece2f8fce087e2671f096ed68edba7a9fb27f16620cc5db9e53a12d0ec8c534"},"36":{"id":90203,"config":151102005,"sha256":"d05d7051999644e18cf7cd29603d8c423d09812dd9bdec0939f1f86aee332d54"}}
var _inner: RefCounted
var _choice_code: int=0
func _deny_choice(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"real_player_bound":false,"migration_authorized":false,"master_blocked":14}
func validate_choice(code: int, raw: String, approval: Dictionary, account_id: int) -> Dictionary:
    if OS.get_environment("JN_O10DA1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O10DA_EXPLICIT_TEST")!="1": return _deny_choice("DA1_SCOPE")
    if not PINS.has(str(code)): return _deny_choice("DA1_UNKNOWN_CHOICE")
    var pin: Dictionary=PINS[str(code)]
    if account_id!=pin["id"]: return _deny_choice("DA1_ACCOUNT_MISMATCH")
    var digest: String=raw.sha256_text()
    if digest!=pin["sha256"]: return _deny_choice("DA1_PIN_MISMATCH")
    if approval.size()!=4 or approval.get("scope")!=SCOPE or typeof(approval.get("choice_code"))!=TYPE_INT or approval.get("choice_code")!=code or typeof(approval.get("account_id"))!=TYPE_INT or approval.get("account_id")!=account_id or approval.get("policy_sha256")!=digest: return _deny_choice("DA1_APPROVAL_MISMATCH")
    var prior: RefCounted=Prior.new()
    var checked: Dictionary=prior.call("validate_test_policy",raw,{"scope":"O10DA_DRAFT_TEST_ONLY","account_id":account_id,"policy_sha256":digest},account_id)
    if not checked.get("ok",false): return checked
    var packet: Dictionary=checked["packet"]
    var cards: Array=packet["m_card_set"]["m_cards"]
    if cards.size()!=1 or cards[0]["m_card_id"]!=pin["config"] or packet["m_card_id_creation"]!=0: return _deny_choice("DA1_CARD_MISMATCH")
    checked["choice_code"]=code
    checked["config_id"]=pin["config"]
    return checked
func bind_choice(path: String, code: int, raw: String, approval: Dictionary, account_id: int, creating: bool) -> Dictionary:
    if _inner!=null: return _deny_choice("DA1_ALREADY_BOUND")
    var checked: Dictionary=validate_choice(code,raw,approval,account_id)
    if not checked.get("ok",false): return checked
    var prior: RefCounted=Prior.new()
    var bound: Dictionary=prior.call("bind_test_policy",path,raw,{"scope":"O10DA_DRAFT_TEST_ONLY","account_id":account_id,"policy_sha256":checked["policy_sha256"]},account_id,creating)
    if not bound.get("ok",false): return bound
    _inner=prior
    _choice_code=code
    bound["choice_code"]=code
    bound["config_id"]=checked["config_id"]
    return bound
func policy_view() -> Dictionary:
    if _inner==null or OS.get_environment("JN_O10DA1_EXPLICIT_TEST")!="1": return {}
    var v: Dictionary=_inner.call("policy_view")
    if not v.is_empty():
        v["choice_code"]=_choice_code
        v["config_id"]=PINS[str(_choice_code)]["config"]
    return v
func submit_policy_test(tx: String, ops: Array, generation: int, token: String) -> Dictionary:
    if policy_view().is_empty(): return _deny_choice("DA1_NOT_BOUND")
    return _inner.call("submit_policy_test",tx,ops,generation,token)
func close_policy_account() -> bool:
    if _inner==null: return false
    var ok: bool=_inner.call("close_policy_account")
    _inner=null
    _choice_code=0
    return ok
