extends SceneTree
const Store=preload("res://scripts/original_brain/original_canonical_persistence_stage89d.gd")
const Record=preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
var count: int=0
var finished: bool=false
var step: String="INIT"
func check(ok: bool, tag: String) -> bool:
    step=tag
    if not ok:
        finished=true
        push_error("A11O9D_CHECK_FAIL "+tag)
        quit(2)
        return false
    count+=1
    print("A11O9D_CHECK_PASS "+tag)
    return true
func watchdog() -> void:
    if not finished:
        push_error("A11O9D_CHECK_FAIL WATCHDOG "+step)
        quit(3)
func _initialize() -> void:
    create_timer(120.0,true,false,true).timeout.connect(watchdog)
    call_deferred("_run")
func root_path(key: String) -> String:
    return OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_"+key)
func gear(iid: int) -> Dictionary:
    return {"m_fabao_inst_id":iid,"m_fabao_id":221111001,"m_level":1}
func fixture() -> Dictionary:
    return {"schema":1,"scope":Store.SCOPE,"resources":{"m_money":18000,"m_gold":1000,"items":{"7006":4},"chips":{"651101005":15}},"cards":[{"m_card_inst_id":1,"m_card_id":156502004,"m_level":1,"m_NowHp":321,"m_exp":null,"m_slots":[{"m_slot_idx":0,"m_fabao":gear(101)}]}],"bag":[gear(102)],"forms":[{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":1}]}],"capacity":{"m_num_card_slots":2,"m_num_fabao_slots":2},"book":null}
func ops() -> Array:
    return [{"domain":"m_money","delta":-1250},{"domain":"m_gold","delta":-25},{"domain":"items","id":7006,"delta":-4},{"domain":"chips","id":651101005,"delta":-15}]
func balance(v: Dictionary) -> int:
    return int(v["state"]["resources"]["m_money"]) if v.get("ok",false) and v.get("state") is Dictionary else -1
func rejects(v: Dictionary,reason: String) -> bool:
    return not v.get("ok",false) and v.get("reason")==reason
func put(path: String,raw: String) -> bool:
    var f: FileAccess=FileAccess.open(path,FileAccess.WRITE)
    if f==null: return false
    f.store_string(raw)
    f.flush()
    var err: int=f.get_error()
    f.close()
    return err==OK and FileAccess.get_file_as_string(path)==raw
func disk_hash(path: String) -> String:
    return FileAccess.get_sha256(path) if FileAccess.file_exists(path) else "ABSENT"
func finish(marker: String) -> void:
    finished=true
    print(marker)
    quit(0)
func _run() -> void:
    var mode: String=OS.get_environment("JN_O9D_MODE")
    if mode=="CRASH":
        crash_worker()
        return
    if mode=="CONTENDER":
        contender()
        return
    if mode=="RECOVER":
        recovery()
        return
    if mode!="SMOKE":
        check(false,"MODE_REQUIRED")
        return
    normal()
func normal() -> void:
    var record: RefCounted=Record.new()
    var s: RefCounted=Store.new()
    var project: String=ProjectSettings.globalize_path("res://")
    var denied: bool=not s.call("attach","res://") and not s.call("attach","user://") and not s.call("attach",project) and not s.call("attach",project.path_join("../_SAVE")) and not s.call("attach",root_path("missing"))
    if not check(denied and rejects(s.call("load_latest"),"TEST_ROOT_REQUIRED"),"REAL_PATHS_AND_MISSING_ROOT_DENIED"): return
    var state: Dictionary=fixture()
    var legacy: Dictionary={"schema":0,"scope":Store.SCOPE,"money":18000,"gold":1000,"items":{"7006":4},"chips":{"651101005":15},"cards":state["cards"].duplicate(true),"bag":state["bag"].duplicate(true),"forms":state["forms"].duplicate(true),"capacity":state["capacity"].duplicate(true),"book":null}
    var migrated: Dictionary=s.call("migrate_fixture",legacy)
    if not check(migrated.get("ok",false) and migrated["state"]==state and migrated["migration_authorized"]==false,"VERSION_ZERO_EXPLICIT_FIXTURE_ADAPTER"): return
    if not check(migrated["state"]["cards"][0]["m_NowHp"]==321 and migrated["state"]["cards"][0]["m_exp"]==null and migrated["state"]["book"]==null,"MIGRATION_PRESERVES_UNKNOWN_AND_HP"): return
    migrated["state"]["cards"][0]["m_NowHp"]=1
    if not check(legacy["cards"][0]["m_NowHp"]==321,"MIGRATION_DETACHED"): return
    legacy["scope"]="REAL_PLAYER"
    if not check(rejects(s.call("migrate_fixture",legacy),"MIGRATION_SOURCE_NOT_TEST_V0") and rejects(s.call("migrate_fixture",{}),"MIGRATION_SOURCE_NOT_TEST_V0"),"REAL_OR_PARTIAL_MIGRATION_DENIED"): return
    if not check(bool(s.call("attach",root_path("main"))),"FRESH_TEST_ROOT"): return
    var blank: Dictionary=s.call("load_latest")
    if not check(blank.get("ok",false) and blank["generation"]==0 and blank["state"]==null and blank["published"]==false,"ABSENT_NO_AUTO_GENESIS"): return
    if not check(rejects(s.call("genesis",state),"WRITER_LEASE_REQUIRED"),"GENESIS_REQUIRES_LEASE"): return
    if not check(bool(s.call("acquire")),"SINGLE_WRITER_LEASE"): return
    var other: RefCounted=Store.new()
    if not check(bool(other.call("attach",root_path("main"))) and not other.call("acquire") and rejects(other.call("genesis",state),"WRITER_LEASE_REQUIRED"),"SECOND_WRITER_DENIED"): return
    if not check(rejects(s.call("commit","T0",ops(),0,""),"GENESIS_REQUIRED"),"COMMIT_BEFORE_GENESIS_DENIED"): return
    var bad: Dictionary=state.duplicate(true)
    bad["bag"].append(gear(101))
    if not check(rejects(s.call("genesis",bad),"GENESIS_INVALID") and int((s.call("load_latest") as Dictionary)["generation"])==0,"INVALID_REFERENCE_NO_GENESIS"): return
    bad=state.duplicate(true)
    bad["schema"]=2
    if not check(rejects(s.call("genesis",bad),"GENESIS_INVALID"),"UNKNOWN_SCHEMA_DENIED"): return
    bad=state.duplicate(true)
    bad["resources"]["m_money"]=null
    if not check(rejects(s.call("genesis",bad),"GENESIS_INVALID"),"UNKNOWN_ACCOUNT_NO_GENESIS"): return
    var g: Dictionary=s.call("genesis",state)
    if not check(g.get("ok",false) and g["generation"]==1 and g["published"]==true and balance(g)==18000 and g["token"].length()==64,"EXPLICIT_GENESIS_PUBLISHED"): return
    var genesis_hash: String=disk_hash(root_path("main").path_join("commit_000001.json"))
    if not check(rejects(s.call("genesis",state),"GENESIS_ALREADY_EXISTS"),"GENESIS_REPLAY_DENIED"): return
    if not check(rejects(s.call("commit","T1",ops(),0,""),"STALE_GENERATION_OR_TOKEN") and rejects(s.call("commit","T1",ops(),1,"wrong"),"STALE_GENERATION_OR_TOKEN"),"CAS_GENERATION_AND_TOKEN"): return
    var invalid_ops: Array=[{"domain":"m_money","delta":-100},{"domain":"items","id":7006,"delta":-5}]
    var refused: Dictionary=s.call("commit","FAIL",invalid_ops,1,g["token"])
    if not check(not refused.get("ok",false) and balance(s.call("load_latest"))==18000 and not FileAccess.file_exists(root_path("main").path_join("commit_000002.json")),"BATCH_FAILURE_NO_DISK_OR_PARTIAL_DEBIT"): return
    var a: Dictionary=s.call("commit","T1",ops(),1,g["token"])
    if not check(a.get("ok",false) and a["published"] and a["generation"]==2 and balance(a)==16750 and a["state"]["resources"]["m_gold"]==975,"ATOMIC_RESOURCE_PUBLICATION"): return
    if not check(not a["state"]["resources"]["items"].has("7006") and a["state"]["resources"]["chips"].size()==1 and a["state"]["resources"]["chips"].get("651101005",-1)==0,"SOURCE_STACK_RULES_PERSISTED"): return
    if not check(a["event_intents"]==["Event_Money_Changed","Event_Gold_Changed","Event_ItemList_Changed","Event_ChipList_Changed"] and a["state"]["cards"][0]["m_NowHp"]==321 and a["state"]["cards"][0]["m_exp"]==null and a["state"]["book"]==null,"EVENT_INTENTS_AND_OTHER_DOMAINS_PRESERVED"): return
    var commit_hash: String=disk_hash(root_path("main").path_join("commit_000002.json"))
    var dup: Dictionary=s.call("commit","T1",ops(),1,g["token"])
    if not check(dup.get("ok",false) and dup.get("duplicate",false) and not dup["published"] and dup["event_intents"].is_empty() and dup["original_generation"]==2 and dup["original_token"]==a["token"] and balance(dup)==16750,"DUPLICATE_ACK_NO_REPEAT_PUBLICATION"): return
    if not check(rejects(s.call("commit","T1",[{"domain":"m_money","delta":-1}],2,a["token"]),"TX_ID_CONFLICT") and rejects(s.call("commit","",ops(),2,a["token"]),"TX_ID_INVALID"),"TX_ID_CONFLICT_AND_BAD_ID_DENIED"): return
    if not check(genesis_hash==disk_hash(root_path("main").path_join("commit_000001.json")) and commit_hash==disk_hash(root_path("main").path_join("commit_000002.json")),"IMMUTABLE_COMMITTED_BYTES"): return
    a["state"]["resources"]["m_money"]=0
    if not check(balance(s.call("load_latest"))==16750,"RETURNED_STATE_DETACHED"): return
    if not check(bool(s.call("release")) and bool(other.call("acquire")) and not s.call("release"),"LEASE_HANDOFF_NO_STEAL"): return
    var reopened: Dictionary=other.call("load_latest")
    if not check(reopened.get("ok",false) and reopened["generation"]==2 and balance(reopened)==16750 and reopened["token"]==dup["token"],"REOPEN_EXACT_REPLAY"): return
    if not check(put(root_path("main").path_join("pending_simulated.tmp"),"interrupted partial bytes"),"ORPHAN_FIXTURE_WRITTEN"): return
    var orphan: Dictionary=other.call("load_latest")
    if not check(orphan.get("ok",false) and orphan["orphans"]==1 and balance(orphan)==16750 and orphan["generation"]==2,"UNPUBLISHED_ORPHAN_IGNORED"): return
    var next: Dictionary=other.call("commit","T2",[{"domain":"m_money","delta":100}],2,reopened["token"])
    if not check(next.get("ok",false) and next["generation"]==3 and next["orphans"]==1 and balance(next)==16850 and bool(other.call("release")),"AFTER_ORPHAN_NEW_COMMIT"): return
    var old_dup: Dictionary=other.call("load_latest")
    if not check(old_dup.get("ok",false) and old_dup["transactions"].size()==2 and old_dup["transactions"]["T1"]["generation"]==2,"HISTORICAL_TX_INDEX_REPLAY"): return
    if not check(bool(other.call("acquire")),"REACQUIRE_FOR_HISTORICAL_RETRY"): return
    var retry: Dictionary=other.call("commit","T1",ops(),1,g["token"])
    if not check(retry.get("ok",false) and retry.get("duplicate",false) and retry["original_generation"]==2 and retry["generation"]==3 and balance(retry)==16850 and retry["event_intents"].is_empty() and bool(other.call("release")),"HISTORICAL_RETRY_NO_DEBIT"): return
    # Independent roots for fault fixtures; never corrupt the good chain.
    var h: RefCounted=Store.new()
    var hp: String=root_path("hash").path_join("commit_000001.json")
    if not check(bool(h.call("attach",root_path("hash"))) and put(hp,FileAccess.get_file_as_string(root_path("main").path_join("commit_000001.json"))),"HASH_FIXTURE_COPY"): return
    var env: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(hp))
    env["sha256"]="0".repeat(64)
    if not check(put(hp,JSON.stringify(env)) and rejects(h.call("load_latest"),"DIGEST_MISMATCH"),"CORRUPT_COMMIT_FAILS_CLOSED"): return
    var gap: RefCounted=Store.new()
    if not check(bool(gap.call("attach",root_path("gap"))) and put(root_path("gap").path_join("commit_000002.json"),FileAccess.get_file_as_string(root_path("main").path_join("commit_000002.json"))) and rejects(gap.call("load_latest"),"GENERATION_GAP"),"GENERATION_GAP_FAILS_CLOSED"): return
    var sem: RefCounted=Store.new()
    var sp: String=root_path("semantic").path_join("commit_000002.json")
    if not check(bool(sem.call("attach",root_path("semantic"))) and put(root_path("semantic").path_join("commit_000001.json"),FileAccess.get_file_as_string(root_path("main").path_join("commit_000001.json"))) and put(sp,FileAccess.get_file_as_string(root_path("main").path_join("commit_000002.json"))),"SEMANTIC_FIXTURE_COPY"): return
    env=JSON.parse_string(FileAccess.get_file_as_string(sp))
    var b: Dictionary=JSON.parse_string(env["payload"])
    b["state"]["resources"]["m_money"]=99999
    env["payload"]=JSON.stringify(b,"",true,true)
    env["sha256"]=env["payload"].sha256_text()
    if not check(put(sp,JSON.stringify(env)) and rejects(sem.call("load_latest"),"SEMANTIC_REPLAY_MISMATCH"),"REHASHED_WRONG_BALANCE_REJECTED"): return
    var version: RefCounted=Store.new()
    var vp: String=root_path("version").path_join("commit_000001.json")
    env=JSON.parse_string(FileAccess.get_file_as_string(root_path("main").path_join("commit_000001.json")))
    b=JSON.parse_string(env["payload"])
    b["schema"]=2
    env["payload"]=JSON.stringify(b,"",true,true)
    env["sha256"]=env["payload"].sha256_text()
    if not check(bool(version.call("attach",root_path("version"))) and put(vp,JSON.stringify(env)) and rejects(version.call("load_latest"),"CHAIN_OR_SCHEMA_INVALID"),"FUTURE_DISK_SCHEMA_FAILS_CLOSED"): return
    var chain: RefCounted=Store.new()
    var cp: String=root_path("chain").path_join("commit_000002.json")
    env=JSON.parse_string(FileAccess.get_file_as_string(root_path("main").path_join("commit_000002.json")))
    b=JSON.parse_string(env["payload"])
    b["previous"]="f".repeat(64)
    env["payload"]=JSON.stringify(b,"",true,true)
    env["sha256"]=env["payload"].sha256_text()
    if not check(bool(chain.call("attach",root_path("chain"))) and put(root_path("chain").path_join("commit_000001.json"),FileAccess.get_file_as_string(root_path("main").path_join("commit_000001.json"))) and put(cp,JSON.stringify(env)) and rejects(chain.call("load_latest"),"CHAIN_OR_SCHEMA_INVALID"),"REHASHED_WRONG_PREDECESSOR_REJECTED"): return
    if not check(record.get("m_info")==null and not bool(record.call("is_packet_bound")) and next["master_blocked"]==14 and not next["real_player_bound"] and not next["migration_authorized"],"MASTER_AND_REAL_PLAYER_FENCE"): return
    finish("A11O9D_PERSISTENCE_SMOKE_PASS checks=%d master_blocked=14"%count)
func crash_worker() -> void:
    var s: RefCounted=Store.new()
    var key: String=OS.get_environment("JN_O9D_CRASH_KEY")
    if not check(bool(s.call("attach",root_path(key))) and bool(s.call("acquire")),"CRASH_WORKER_LEASE"): return
    var g: Dictionary=s.call("genesis",fixture())
    if not check(g.get("ok",false) and g["generation"]==1,"CRASH_WORKER_GENESIS"): return
    # This must not return: the parent terminates at the verified cutpoint.
    s.call("commit","CRASH_TX",ops(),1,g["token"])
    check(false,"CUTPOINT_NOT_REACHED")
func contender() -> void:
    var s: RefCounted=Store.new()
    var key: String=OS.get_environment("JN_O9D_CRASH_KEY")
    if not check(bool(s.call("attach",root_path(key))) and not s.call("acquire") and rejects(s.call("commit","OTHER",ops(),1,""),"WRITER_LEASE_REQUIRED"),"OTHER_PROCESS_WRITER_DENIED"): return
    var v: Dictionary=s.call("load_latest")
    var want: int=1 if key=="pre" else 2
    if not check(v.get("ok",false) and v["generation"]==want and balance(v)==(18000 if want==1 else 16750),"OTHER_PROCESS_READ_COMMITTED_ONLY"): return
    finish("A11O9D_CONTENDER_PASS checks=2")
func recovery() -> void:
    var s: RefCounted=Store.new()
    var key: String=OS.get_environment("JN_O9D_CRASH_KEY")
    if not check(bool(s.call("attach",root_path(key))) and bool(s.call("acquire")),"RECOVERY_LEASE_AFTER_VERIFIED_EXIT"): return
    var v: Dictionary=s.call("load_latest")
    var pre: bool=key=="pre"
    if not check(v.get("ok",false) and v["generation"]==(1 if pre else 2) and balance(v)==(18000 if pre else 16750) and v["orphans"]==(1 if pre else 0),"CRASH_RECOVERY_PUBLICATION_BOUNDARY"): return
    var genesis_raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(root_path(key).path_join("commit_000001.json")))
    var first_token: String=genesis_raw["sha256"]
    var result: Dictionary=s.call("commit","CRASH_TX",ops(),1,first_token)
    if not check(result.get("ok",false) and result["generation"]==2 and balance(result)==16750 and result["published"]==pre and result.get("duplicate",false)==(not pre) and result["event_intents"].size()==(4 if pre else 0),"RETRY_EXACTLY_ONCE"): return
    var duplicate: Dictionary=s.call("commit","CRASH_TX",ops(),1,first_token)
    if not check(duplicate.get("ok",false) and duplicate.get("duplicate",false) and not duplicate["published"] and duplicate["event_intents"].is_empty() and balance(duplicate)==16750,"RECOVERED_DUPLICATE_NO_DEBIT"): return
    if not check(bool(s.call("release")) and not DirAccess.dir_exists_absolute(root_path(key).path_join("writer.lock")),"RECOVERY_RELEASE"): return
    finish("A11O9D_RECOVERY_PASS case=%s checks=5 master_blocked=14"%key)
