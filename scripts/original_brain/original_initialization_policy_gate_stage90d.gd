extends RefCounted
# Explicit test policy approval is content binding, NOT cryptographic authentication.
# No real provider or formal account path is accepted in this stage.
const StorePort = preload("res://scripts/original_brain/original_persistent_player_store_stage90cb.gd")
const AccountPort = preload("res://scripts/original_brain/original_persistent_master_handoff_stage90cb.gd")
const PacketPort = preload("res://scripts/original_brain/original_player_packet_contract_stage90b.gd")
const SCOPE = "O10D_SYNTHETIC_POLICY_ONLY"
const PROVENANCE = "CB1_CERTIFIED_FIXTURE_NOT_ORIGINAL_GENESIS"
var _account: RefCounted
var _policy_hash: String=""
var _account_id: int=0
func _deny(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"real_player_bound":false,"migration_authorized":false,"master_blocked":14}
func validate_test_policy(raw: String, approval: Dictionary, expected_id: int) -> Dictionary:
    if OS.get_environment("JN_O10D_EXPLICIT_TEST")!="1": return _deny("D_SCOPE_REQUIRED")
    if raw.to_utf8_buffer().size()>2097152 or expected_id<=0 or expected_id>4294967295: return _deny("D_LIMIT_OR_ID")
    var s: RefCounted=StorePort.new()
    var hash_value: String=raw.sha256_text()
    if not s.call("_shape",approval,["scope","account_id","policy_sha256"]) or approval["scope"]!=SCOPE or typeof(approval["account_id"])!=TYPE_INT or approval["account_id"]!=expected_id or approval["policy_sha256"]!=hash_value: return _deny("D_APPROVAL_MISMATCH")
    var doc: Variant=s.call("_parse",raw)
    if not s.call("_shape",doc,["scope","provider","namespace","account_id","packet","provenance"]): return _deny("D_POLICY_SHAPE")
    if doc["scope"]!=SCOPE or doc["provider"]!="LOCAL_TEST_POLICY" or doc["namespace"]!="O10D_TEST" or not s.call("_integer",doc["account_id"],1,4294967295) or int(doc["account_id"])!=expected_id: return _deny("D_POLICY_ORIGIN")
    if not doc["provenance"] is Dictionary or doc["provenance"].size()!=PacketPort.PACKET_SCHEMA.size(): return _deny("D_PROVENANCE_INCOMPLETE")
    for key in PacketPort.PACKET_SCHEMA:
        if doc["provenance"].get(key)!=PROVENANCE: return _deny("D_PROVENANCE_UNRESOLVED:"+key)
    var packet: Variant=s.call("_decode_typed",PacketPort.PACKET_SCHEMA,doc["packet"])
    if not packet is Dictionary: return _deny("D_PACKET_SHAPE")
    var check: Dictionary=PacketPort.new().call("validate_candidate",packet,expected_id)
    if not check.get("ok",false): return _deny("D_PACKET:"+str(check.get("reason")))
    var genesis_state: Dictionary=s.call("state_from_packet",packet,expected_id)
    if genesis_state.is_empty(): return _deny("D_GENESIS_STATE")
    return {"ok":true,"packet":packet,"state":genesis_state,"policy_sha256":hash_value,"real_player_bound":false,"migration_authorized":false,"master_blocked":14}.duplicate(true)
func bind_test_policy(path: String, raw: String, approval: Dictionary, expected_id: int, creating: bool) -> Dictionary:
    if _account!=null: return _deny("D_ALREADY_BOUND")
    var checked: Dictionary=validate_test_policy(raw,approval,expected_id)
    if not checked.get("ok",false): return checked
    var probe: RefCounted=StorePort.new()
    var normalized: String=probe.call("_absolute",path)
    if normalized.get_file()!="JN_A11O9D_o9e_cb_d_"+str(expected_id): return _deny("D_ACCOUNT_ROOT_MISMATCH")
    var a: RefCounted=AccountPort.new()
    var bound: bool=a.call("create_test_account",path,expected_id,checked["packet"]) if creating else a.call("open_test_account",path,expected_id)
    if not bound: return _deny("D_ACCOUNT_BIND_DENIED")
    # The CB writer lease is held while checking the immutable first commit.
    var s: RefCounted=a.get("_store")
    var root_path: String=s.get("_root")
    var env: Variant=s.call("_parse",s.call("_read",root_path.path_join("commit_000001.json")))
    var genesis: Variant=null
    if s.call("_shape",env,["payload","sha256"]) and env["payload"] is String and env["payload"].sha256_text()==env["sha256"]:
        genesis=s.call("_parse",env["payload"])
    if not genesis is Dictionary or genesis.get("tx_id")!="GENESIS" or not s.call("_same",genesis.get("state"),checked["state"]):
        a.call("close_account")
        return _deny("D_GENESIS_POLICY_MISMATCH")
    _account=a
    _policy_hash=checked["policy_sha256"]
    _account_id=expected_id
    return {"ok":true,"account_id":_account_id,"policy_sha256":_policy_hash,"real_player_bound":false,"migration_authorized":false,"master_blocked":14}
func policy_view() -> Dictionary:
    if _account==null or OS.get_environment("JN_O10D_EXPLICIT_TEST")!="1": return {}
    var v: Dictionary=_account.call("account_view")
    if v.is_empty(): return {}
    v["policy_sha256"]=_policy_hash
    v["account_id"]=_account_id
    return v
func submit_policy_test(tx: String, ops: Array, generation: int, token: String) -> Dictionary:
    if policy_view().is_empty(): return _deny("D_NOT_BOUND")
    return _account.call("submit_test",tx,ops,generation,token)
func close_policy_account() -> bool:
    if _account==null: return false
    var ok: bool=_account.call("close_account")
    _account=null
    _policy_hash=""
    _account_id=0
    return ok
