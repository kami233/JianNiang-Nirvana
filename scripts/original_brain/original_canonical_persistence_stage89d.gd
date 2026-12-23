extends RefCounted
# Test-only persistence protocol. The server's OnLoaded packet is NOT a local
# genesis. No real save path, migration authorization, event publication or Master binding.
const Shared = preload("res://scripts/original_brain/original_canonical_shared_resource_stage89c.gd")
const Graph = preload("res://scripts/original_brain/original_canonical_reference_graph_stage89b.gd")
const SCOPE = "O9D_EXPLICIT_TEST_ONLY"
const ROOT_MARKER = "A11O9D_TEST_ONLY_V1"
const LIMIT = 64
const MAX_BYTES = 2097152
var _root: String = ""
var _lease: String = ""
var _busy: bool = false
# Private performance certification only. No persistent checkpoint or new writer.
var _b2bp_rows: Array[Dictionary]=[]
var _b2bp_context: String=""
# Only the exact audited A13B Store may use the cache. Future subclasses
# must audit their new dependencies before opting in.
const B2BP_STORE_PATH="res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd"
const B2BP_ENV_KEYS=[
    "JN_O10A_EXPLICIT_TEST",
    "JN_O10B_EXPLICIT_TEST",
    "JN_O10CB_EXPLICIT_TEST",
    "JN_O11A10A_EXPLICIT_TEST",
    "JN_O11A10B_EXPLICIT_TEST",
    "JN_O11A10_EXPLICIT_TEST",
    "JN_O11A11A_EXPLICIT_TEST",
    "JN_O11A11_EXPLICIT_TEST",
    "JN_O11A12_EXPLICIT_TEST",
    "JN_O11A13A_EXPLICIT_TEST",
    "JN_O11A13B_EXPLICIT_TEST",
    "JN_O11A13_EXPLICIT_TEST",
    "JN_O11A14A_EXPLICIT_TEST",
    "JN_O11A14B2A_EXPLICIT_TEST",
    "JN_O11A14B2BP_FAST_TEST",
    "JN_O11A14B2B_EXPLICIT_TEST",
    "JN_O11A14B_EXPLICIT_TEST",
    "JN_O11A2_EXPLICIT_TEST",
    "JN_O11A3A_EXPLICIT_TEST",
    "JN_O11A3B_EXPLICIT_TEST",
    "JN_O11A3C_EXPLICIT_TEST",
    "JN_O11A3_EXPLICIT_TEST",
    "JN_O11A4_EXPLICIT_TEST",
    "JN_O11A7_EXPLICIT_TEST",
    "JN_O11A8_EXPLICIT_TEST",
    "JN_O11A9A_EXPLICIT_TEST",
    "JN_O11A9_EXPLICIT_TEST",
    "JN_O9D_CUTPOINT",
    "JN_O9D_SANDBOX_ROOT",
]
const B2BP_CONFIG_SHA={
    "res://legacy_ui/original_brain/A10S_SIGNIN_SOURCE_ROWS.json":"fabfe6b874ebd2f600632d002eef71ca56157ea5e0e890f70963b3265d74c43c",
    "res://legacy_ui/original_brain/A11G_FABAODESC_ORACLE.json":"cf4bd9bbf2609af2cb996a8b54b171b0cd9f872fd8504bd93224b405c8597e19",
    "res://legacy_ui/original_brain/A11K_DEVELOP_UI_CONTRACT.json":"6bf6dfc9f4c00ef84eb714913d25dd900a118086c4b2d41b76a131faff73f20a",
    "res://legacy_ui/original_brain/A11N_SALE_SOURCE.json":"aa88acf4d254f8d5ec74d043e65136a6f80e4cf2a60c020a2c3cb5b0fc55cff1",
    "res://legacy_ui/original_brain/A8S_ORIGINAL_ITEM_RECIPE_CONTRACT.json":"9b4f43a11efb19869ddab8c22bc5eab5eaa77cf6de5046eb1e4ba40856ea2416",
    "res://legacy_ui/original_brain/A9L_CARD_FORM_BUFF_SOURCE_CONTRACT.json":"97197c00d931f1a1b906c62debe11d4949816d60faf88cd919e4e8c3fbccc5a0",
    "res://legacy_ui/original_brain/A9N_OWNER_HANDOFF_SOURCE_CONTRACT.json":"259e371e3e965a20d9dfd27ca7313ac46829dff6aff235c8808042ca8cae8cdb",
    "res://legacy_ui/original_brain/A9O_LIVE_INDEX_SOURCE_CONTRACT.json":"8855e082cc8cc46a96aaefe8be91aa2c57e3771b564119db80febff8de638f66",
    "res://legacy_ui/original_brain/A9Q_HP_REPAIR_SYNC_SOURCE_CONTRACT.json":"c4f8ba3be841b9ee00fa9b26af1a21d203970e6ca7b5d67ac3d6e8dc60ec084d",
    "res://legacy_ui/original_brain/A9R_ENCHANT_ATTRIBUTE_SOURCE_CONTRACT.json":"e93e90dc579e8910865882b017347dbb9357032a47f7ee3d8227c60cd91050ca",
    "res://legacy_ui/original_brain/A9S_ENCHANT_TRANSACTION_SOURCE_CONTRACT.json":"42a98405fb4e903539dec10677a1743555e8097be3da3c9f2b3ca8f19b6adff4",
    "res://legacy_ui/original_brain/a10o_catalog/CardDesc.json":"e2cfb48659e8a285e9c6b1f221ef26f538ea88f7df7ec33d55a56eaef7c5c5f9",
    "res://legacy_ui/original_brain/a10o_catalog/Cards.json":"bc5837b29c3eed47d9270ba9907934f6626e1fdf7116dc7105df4de0f64c4573",
    "res://legacy_ui/original_brain/a10o_catalog/Fabaos.json":"a64900133ad09b252c5528b28bccdbabbf7449a5eec154ab7e453a93ae8ddb32",
}
func _b2bp_enabled() -> bool:
    var base: String=_absolute(OS.get_environment("JN_O9D_SANDBOX_ROOT"))
    var active_script: Script=get_script() as Script
    return active_script!=null and active_script.resource_path in [B2BP_STORE_PATH,"res://scripts/original_brain/original_a13a_develop_ui_store_stage91a13a.gd"] and OS.get_environment("JN_O11A14B2BP_FAST_TEST")=="1" and OS.get_environment("JN_O11A14B_EXPLICIT_TEST")=="1" and base.ends_with("/A14B_LEDGER/A3_LEDGER") and _root==base.path_join("JN_A11O9D_o9e_cb_a2_account") and _owns()
func _b2bp_key() -> String:
    # Godot exposes get_environment(key), not a bulk environment API.
    # Bind every literal gate discovered in the audited dependency closure.
    var env: Dictionary={}
    for key in B2BP_ENV_KEYS:
        env[key]=[OS.has_environment(key),OS.get_environment(key)]
    # Configuration reads affect derivation. Refuse fast reuse on drift.
    for path in B2BP_CONFIG_SHA:
        if FileAccess.get_sha256(path).to_lower()!=B2BP_CONFIG_SHA[path]: return ""
    return _canon({"root":_root,"lease":_lease,"limit":_journal_limit(),"env":env})
func _b2bp_clear() -> void:
    _b2bp_rows.clear()
    _b2bp_context=""


func _journal_limit() -> int:
    return LIMIT

func deny(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"published":false,"migration_authorized":false,"real_player_bound":false,"master_blocked":14}
func _parse(raw: String) -> Variant:
    var j: JSON = JSON.new()
    if j.parse(raw)!=OK: return null
    return j.data
func _canon(v: Variant) -> String:
    return JSON.stringify(v,"",true,true)
func _same(a: Variant,b: Variant) -> bool:
    return _canon(_parse(_canon(a)))==_canon(_parse(_canon(b)))
func _shape(v: Variant, keys: Array) -> bool:
    if not v is Dictionary or v.size()!=keys.size(): return false
    for k in keys:
        if not v.has(k): return false
    return true
func _integer(v: Variant,lo: int=0,hi: int=2147483647) -> bool:
    return Shared.new().call("integer",v,lo,hi)
func _read(path: String) -> String:
    var f: FileAccess=FileAccess.open(path,FileAccess.READ)
    if f==null: return ""
    if f.get_length()>MAX_BYTES:
        f.close()
        return ""
    var s: String=f.get_as_text()
    f.close()
    return s
func _write_new(path: String,raw: String) -> bool:
    if FileAccess.file_exists(path) or DirAccess.dir_exists_absolute(path) or raw.to_utf8_buffer().size()>MAX_BYTES: return false
    var f: FileAccess=FileAccess.open(path,FileAccess.WRITE)
    if f==null: return false
    f.store_string(raw)
    f.flush()
    var err: int=f.get_error()
    f.close()
    return err==OK and _read(path)==raw
func _absolute(path: String) -> String:
    return path.replace("\\","/").simplify_path().trim_suffix("/")
func _inside(path: String,base: String) -> bool:
    return path.to_lower()==base.to_lower() or path.to_lower().begins_with(base.to_lower()+"/")
func attach(path: String) -> bool:
    if not _root.is_empty() or not _lease.is_empty() or _busy: return false
    if path.begins_with("res://") or path.begins_with("user://"): return false
    var base: String=_absolute(OS.get_environment("JN_O9D_SANDBOX_ROOT"))
    var p: String=_absolute(path)
    if not base.is_absolute_path() or not p.is_absolute_path() or p.get_base_dir()!=base or not p.get_file().begins_with("JN_A11O9D_"): return false
    var project: String=_absolute(ProjectSettings.globalize_path("res://"))
    var user_root: String=_absolute(ProjectSettings.globalize_path("user://"))
    for forbidden in [project,project.get_base_dir().path_join("_SAVE"),user_root]:
        if _inside(base,str(forbidden)) or _inside(p,str(forbidden)): return false
    if not DirAccess.dir_exists_absolute(p): return false
    var parent: DirAccess=DirAccess.open(base)
    if parent==null or parent.is_link(p.get_file()): return false
    if _read(p.path_join("ISOLATED_ONLY.txt"))!=ROOT_MARKER: return false
    _root=p
    return true
func _ready() -> bool:
    return not _root.is_empty() and _read(_root.path_join("ISOLATED_ONLY.txt"))==ROOT_MARKER
func _lock_path() -> String:
    return _root.path_join("writer.lock")
func _owner_path() -> String:
    return _lock_path().path_join("owner.txt")
func _owns() -> bool:
    return _ready() and not _lease.is_empty() and _read(_owner_path())==_lease
func acquire() -> bool:
    if not _ready() or not _lease.is_empty() or _busy or DirAccess.dir_exists_absolute(_lock_path()): return false
    # mkdir is the inter-process exclusion point; never steal a stale lease.
    if DirAccess.make_dir_absolute(_lock_path())!=OK: return false
    var nonce: String=Crypto.new().generate_random_bytes(16).hex_encode()
    var owner: String="%d|%s"%[OS.get_process_id(),nonce]
    if not _write_new(_owner_path(),owner): return false # fail closed; inspect residue
    _lease=owner
    return _owns()
func release() -> bool:
    _b2bp_clear()
    if _busy or not _owns(): return false
    if DirAccess.remove_absolute(_owner_path())!=OK: return false
    _lease=""
    return DirAccess.remove_absolute(_lock_path())==OK
func _tx_valid(v: Variant) -> bool:
    if not v is String or v.length()<1 or v.length()>96 or v=="GENESIS": return false
    for i in range(v.length()):
        var c: int=v.unicode_at(i)
        if not ((c>=48 and c<=57) or (c>=65 and c<=90) or (c>=97 and c<=122) or c in [45,58,95]): return false
    return true

# V0 is a NEW test-only adapter shape; not the historical user:// or _SAVE schema.
# Preserve unknown HP/EXP and book exactly; do not grant real authority.
func migrate_fixture(old: Variant) -> Dictionary:
    if not _shape(old,["schema","scope","money","gold","items","chips","cards","bag","forms","capacity","book"]) or not _integer(old.get("schema"),0,0) or old.get("scope")!=SCOPE: return deny("MIGRATION_SOURCE_NOT_TEST_V0")
    var state: Dictionary={"schema":1,"scope":SCOPE,"resources":{"m_money":old["money"],"m_gold":old["gold"],"items":old["items"],"chips":old["chips"]},"cards":old["cards"],"bag":old["bag"],"forms":old["forms"],"capacity":old["capacity"],"book":old["book"]}
    if not valid_state(state): return deny("MIGRATION_V1_INVALID")
    return {"ok":true,"state":state.duplicate(true),"migration_authorized":false,"real_player_bound":false,"master_blocked":14}
func valid_state(state: Variant) -> bool:
    if not _shape(state,["schema","scope","resources","cards","bag","forms","capacity","book"]) or not _integer(state.get("schema"),1,1) or state.get("scope")!=SCOPE or state["book"]!=null: return false
    if not _shape(state["resources"],["m_money","m_gold","items","chips"]) or not _shape(state["capacity"],["m_num_card_slots","m_num_fabao_slots"]): return false
    if not state["cards"] is Array or not state["bag"] is Array or not state["forms"] is Array: return false
    # Preserve unknown HP/EXP, but require explicit fixture slots and exact normal reference graph.
    for c in state["cards"]:
        if not c is Dictionary or not c.get("m_slots") is Array or not c.has("m_NowHp") or not c.has("m_exp"): return false
        for k in ["m_NowHp","m_exp"]:
            if c[k]!=null and not _integer(c[k]): return false
    var p: RefCounted=Shared.new()
    var r: Dictionary=p.call("prepare_resource_delta",state["resources"],[{"domain":"m_money","delta":0}])
    if not r.get("ok",false): return false
    var g: Dictionary=Graph.new().call("build_subset",state["cards"],state["bag"],state["forms"])
    if not g.get("ok",false): return false
    var cap: Dictionary=p.call("capacity_view",state["cards"],state["bag"],state["forms"],state["capacity"])
    return bool(cap.get("ok",false))
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if ops.is_empty() or ops.size()>128: return deny("OPS_LIMIT")
    var r: Dictionary=Shared.new().call("prepare_resource_delta",state["resources"],ops)
    if not r.get("ok",false): return deny("RESOURCE_"+str(r.get("reason","INVALID")))
    var next: Dictionary=state.duplicate(true)
    next["resources"]=r["state"]
    if not valid_state(next): return deny("POST_STATE_INVALID")
    return {"ok":true,"state":next,"event_intents":r["event_intents"],"published":false}
func _file(n: int) -> String:
    return "commit_%06d.json"%n
func load_latest() -> Dictionary:
    var fast: bool=_b2bp_enabled()
    var started: int=Time.get_ticks_usec()
    var context: String=_b2bp_key() if fast else ""
    if context.is_empty(): fast=false
    var prior_rows: Array[Dictionary]=[]
    if fast and context==_b2bp_context: prior_rows.assign(_b2bp_rows)
    # Any early return discards the cache. Reuse only a complete successful scan.
    _b2bp_clear()
    var next_rows: Array[Dictionary]=[]
    var prefix: bool=fast
    var hits: int=0
    var derives: int=0
    if not _ready(): return deny("TEST_ROOT_REQUIRED")
    var dir: DirAccess=DirAccess.open(_root)
    if dir==null: return deny("ROOT_OPEN")
    for d in DirAccess.get_directories_at(_root):
        if d!="writer.lock" or dir.is_link(d): return deny("UNEXPECTED_DIRECTORY")
    var names: Array[String]=[]
    var orphans: int=0
    for n in DirAccess.get_files_at(_root):
        if dir.is_link(n): return deny("LINK_DENIED")
        if n=="ISOLATED_ONLY.txt": continue
        if n.begins_with("pending_") and n.ends_with(".tmp"):
            orphans+=1
            continue
        if not n.begins_with("commit_") or not n.ends_with(".json"): return deny("UNEXPECTED_FILE")
        names.append(n)
    names.sort()
    if names.size()>_journal_limit() or orphans>_journal_limit(): return deny("JOURNAL_LIMIT")
    var state: Dictionary={}
    var tx: Dictionary={}
    var previous: String=""
    for i in range(names.size()):
        var generation: int=i+1
        if names[i]!=_file(generation): return deny("GENERATION_GAP")
        var raw: String=_read(_root.path_join(names[i]))
        var token: String=""
        var body: Variant=null
        var hit: bool=prefix and i<prior_rows.size() and prior_rows[i]["raw"]==raw and prior_rows[i]["previous"]==previous
        if hit:
            token=prior_rows[i]["token"]
            body=prior_rows[i]["body"].duplicate(true)
            hits+=1
        else:
            prefix=false
            var envelope: Variant=_parse(raw)
            if not _shape(envelope,["payload","sha256"]) or not envelope["payload"] is String or not envelope["sha256"] is String: return deny("ENVELOPE_INVALID")
            token=envelope["payload"].sha256_text()
            if token!=envelope["sha256"]: return deny("DIGEST_MISMATCH")
            body=_parse(envelope["payload"])
        var b: Variant=body
        if not _shape(b,["scope","schema","generation","previous","tx_id","ops","state","event_intents"]) or b["scope"]!=SCOPE or not _integer(b["schema"],1,1) or not _integer(b["generation"],generation,generation) or b["previous"]!=previous or not b["ops"] is Array or not b["event_intents"] is Array: return deny("CHAIN_OR_SCHEMA_INVALID")
        if generation==1:
            if b["tx_id"]!="GENESIS" or not b["ops"].is_empty() or not b["event_intents"].is_empty() or (not hit and not valid_state(b["state"])): return deny("GENESIS_INVALID")
        else:
            if not _tx_valid(b["tx_id"]) or tx.has(b["tx_id"]): return deny("TX_ID_INVALID_OR_REPEATED")
            if not hit:
                derives+=1
                var d: Dictionary=_derive(state,b["ops"])
                if not d.get("ok",false) or not _same(d["state"],b["state"]) or not _same(d["event_intents"],b["event_intents"]): return deny("SEMANTIC_REPLAY_MISMATCH")
            tx[b["tx_id"]]={"ops":b["ops"],"generation":generation,"token":token}
        if fast: next_rows.append({"raw":raw,"previous":previous,"token":token,"body":b.duplicate(true)})
        state=b["state"]
        previous=token
    if fast:
        if not _b2bp_enabled() or _b2bp_key()!=context: return deny("FAST_CONTEXT_CHANGED")
        _b2bp_rows=next_rows
        _b2bp_context=context
    if fast:
        print("A14B2BP_REPLAY "+JSON.stringify({"generation":names.size(),"hits":hits,"derives":derives,"orphans":orphans,"ms":float(Time.get_ticks_usec()-started)/1000.0}))
    return {"ok":true,"generation":names.size(),"token":previous,"state":null if names.is_empty() else state.duplicate(true),"transactions":tx.duplicate(true),"orphans":orphans,"published":false,"migration_authorized":false,"real_player_bound":false,"master_blocked":14}
func _cutpoint(phase: String,generation: int) -> void:
    # Only an explicit launcher-owned process test may pause. Parent kills it.
    if OS.get_environment("JN_O9D_CUTPOINT")!=phase: return
    var ready: String=_root.get_base_dir().path_join("READY_"+_root.get_file()+".json")
    var raw: String=_canon({"pid":OS.get_process_id(),"lease":_lease,"phase":phase,"generation":generation})
    if not _write_new(ready,raw): return
    print("A11O9D_CUTPOINT_READY "+phase)
    while true: OS.delay_msec(50)
func _publish(current: Dictionary,tx_id: String,ops: Array,state: Dictionary,events: Array) -> Dictionary:
    if not _owns() or _busy: return deny("WRITER_LEASE_REQUIRED")
    if int(current["generation"])>=_journal_limit(): return deny("JOURNAL_LIMIT")
    _busy=true
    var n: int=int(current["generation"])+1
    var b: Dictionary={"scope":SCOPE,"schema":1,"generation":n,"previous":current["token"],"tx_id":tx_id,"ops":ops,"state":state,"event_intents":events}
    var body: String=_canon(_parse(_canon(b)))
    var raw: String=_canon({"payload":body,"sha256":body.sha256_text()})
    var temp: String=_root.path_join("pending_%d_%s.tmp"%[OS.get_process_id(),Crypto.new().generate_random_bytes(12).hex_encode()])
    var dest: String=_root.path_join(_file(n))
    if not _write_new(temp,raw):
        _busy=false
        return deny("TEMP_WRITE_VERIFY")
    if n>1: _cutpoint("PRE_RENAME",n)
    var latest: Dictionary=load_latest()
    if not _owns() or not latest.get("ok",false) or latest["generation"]!=current["generation"] or latest["token"]!=current["token"] or FileAccess.file_exists(dest):
        _busy=false
        return deny("CHANGED_BEFORE_PUBLISH")
    if DirAccess.rename_absolute(temp,dest)!=OK:
        _busy=false
        return deny("RENAME_FAILED")
    if n>1: _cutpoint("POST_RENAME",n)
    var out: Dictionary=load_latest()
    _busy=false
    if not out.get("ok",false) or out["generation"]!=n or out["token"]!=body.sha256_text(): return deny("PUBLISHED_RECHECK_FAILED_REOPEN_REQUIRED")
    out["published"]=true
    out["event_intents"]=events.duplicate(true)
    return out
func genesis(state: Dictionary) -> Dictionary:
    if not _owns() or _busy: return deny("WRITER_LEASE_REQUIRED")
    var current: Dictionary=load_latest()
    if not current.get("ok",false): return current
    if current["generation"]!=0: return deny("GENESIS_ALREADY_EXISTS")
    if not valid_state(state): return deny("GENESIS_INVALID")
    return _publish(current,"GENESIS",[],state.duplicate(true),[])
func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if not _owns() or _busy: return deny("WRITER_LEASE_REQUIRED")
    if not _tx_valid(tx_id): return deny("TX_ID_INVALID")
    var current: Dictionary=load_latest()
    if not current.get("ok",false): return current
    if current["generation"]==0: return deny("GENESIS_REQUIRED")
    if current["transactions"].has(tx_id):
        var prior: Dictionary=current["transactions"][tx_id]
        if not _same(prior["ops"],ops): return deny("TX_ID_CONFLICT")
        current["duplicate"]=true
        current["original_generation"]=prior["generation"]
        current["original_token"]=prior["token"]
        current["event_intents"]=[]
        return current # no write / no repeated event intent, even after lost ack
    if current["generation"]!=expected_generation or current["token"]!=expected_token: return deny("STALE_GENERATION_OR_TOKEN")
    var d: Dictionary=_derive(current["state"],ops)
    if not d.get("ok",false): return d
    return _publish(current,tx_id,ops,d["state"],d["event_intents"])
