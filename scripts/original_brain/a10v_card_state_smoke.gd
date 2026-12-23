extends SceneTree
const Receipt = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Assets = preload("res://scripts/original_brain/original_formal_receipt_asset_owner_stage60.gd")
var checks: int = 0
var scratch: String = ""
func _cleanup() -> void:
    if scratch.is_empty(): return
    var d: DirAccess = DirAccess.open(scratch)
    if d != null:
        for n in d.get_files(): DirAccess.remove_absolute(scratch.path_join(n))
        DirAccess.remove_absolute(scratch)
    scratch = ""
func check(ok: bool, label: String) -> bool:
    if not ok:
        push_error("A10V_CHECK_FAIL "+label)
        _cleanup()
        quit(2)
        return false
    checks += 1
    print("A10V_CHECK_PASS "+label)
    return true
func _initialize() -> void:
    call_deferred("_run")
func blank(y: int,m: int) -> Dictionary:
    return {"year":y,"month":m,"step":0,"signed_in":false,"last_claim_day":0,"items":{},"gold":0,"money":0,"schema":1}
func claim(port: RefCounted,path: String,snapshot: Dictionary,state: Dictionary,day: int) -> Dictionary:
    var s: Dictionary = state.duplicate(true)
    s["signed_in"] = false
    var row: Dictionary = port.call("_source_row",int(s["month"]),int(s["step"])+1)
    if row.is_empty(): return {"ok":false}
    var cid: int = int(row["item_id"])
    var typ: int = int(row["runtime_type"])
    var qty: int = int(row["local_quantity"])
    var n: Dictionary = s.duplicate(true)
    n["step"] = int(n["step"])+1
    n["signed_in"] = true
    n["last_claim_day"] = day
    if typ == 3: n["money"] = int(n["money"])+qty
    elif typ == 4: n["gold"] = int(n["gold"])+qty
    else: n["items"][str(cid)] = int(n["items"].get(str(cid),0))+qty
    var prepared: Dictionary = port.call("prepare",s,n,cid,typ,qty,day)
    return port.call("commit",path,snapshot,prepared)
func _run() -> void:
    var port: RefCounted = Receipt.new()
    var assets: RefCounted = Assets.new()
    var dir: String = OS.get_user_data_dir().path_join("A10V_SMOKE_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()])
    if not check(not DirAccess.dir_exists_absolute(dir),"SCRATCH_EXCLUSIVE"): return
    scratch = dir
    var path: String = scratch.path_join("signin.json")
    var snap: Dictionary = port.call("snapshot",path)
    var s: Dictionary = blank(2026,11)
    var iid: int = assets.call("local_card_id",2026,11,3)
    if not check(not port.call("commit_local_card_state",path,snap,"test:absent",iid,"CURRENT_HP",{"hp":1}).get("ok",true) and not FileAccess.file_exists(path),"ABSENT_NO_WRITE"): return
    var done: Dictionary = {}
    for day in range(1,4):
        done = claim(port,path,snap,s,day)
        if not done.get("ok",false): break
        snap = done["snapshot"]
        s = snap["state"]
    if not check(done.get("ok",false) and assets.call("load_receipt_snapshot",snap).get("cards")==1 and assets.call("card_ids")==[iid],"SOURCE_CARD_GENESIS"): return
    var c: Dictionary = assets.call("card",iid)
    if not check(c.get("level")==1 and c.get("base_hp")==597 and not c.has("m_exp") and not c.has("m_NowHp"),"NO_FAKE_HP_EXP"): return
    var h: String = FileAccess.get_sha256(path)
    var invalid: bool = true
    for bad in [-1,0,61,1.5,"5",true,null,INF,NAN]:
        invalid = invalid and not port.call("commit_local_card_state",path,snap,"bad",iid,"LEVEL_EXP",{"level":bad,"exp":0}).get("ok",true)
    for bad in [-1,1.5,"1",true,null,INF,NAN]:
        invalid = invalid and not port.call("commit_local_card_state",path,snap,"bad",iid,"CURRENT_HP",{"hp":bad}).get("ok",true)
    invalid = invalid and not port.call("commit_local_card_state",path,snap,"bad",156502004,"CURRENT_HP",{"hp":0}).get("ok",true)
    invalid = invalid and not port.call("commit_local_card_state",path,snap,"bad",iid,"EQUIP",{"fabao":1}).get("ok",true)
    if not check(invalid and FileAccess.get_sha256(path)==h,"INVALID_AND_EQUIPMENT_FENCED"): return
    var before: Dictionary = s.duplicate(true)
    done = port.call("commit_local_card_state",path,snap,"test:level",iid,"LEVEL_EXP",{"level":5.0,"exp":123.0})
    if not check(done.get("ok",false),"LEVEL_EXP_COMMIT"): return
    var current: Dictionary = done["snapshot"]
    s = current["state"]
    var unchanged: Dictionary = s.duplicate(true)
    unchanged.erase("a10v_card_state_journal")
    if not check(unchanged==before and assets.call("load_receipt_snapshot",current).get("ok",false),"ONLY_CARD_JOURNAL_CHANGED"): return
    c = assets.call("card",iid)
    if not check(c.get("level")==5 and c.get("m_exp")==123 and c.get("base_hp")==705 and c.get("base_att")==353 and c.get("base_def")==182 and not c.has("m_NowHp") and c.get("attributes",{}).get("hp")==705,"SOURCE_LEVEL_FILL_NO_HEAL"): return
    var found: bool = false
    var d: DirAccess = DirAccess.open(scratch)
    for n in d.get_files():
        if n.ends_with(".bak") and FileAccess.get_sha256(scratch.path_join(n))==h: found=true
    if not check(found,"EXACT_PREIMAGE_BACKUP"): return
    h = FileAccess.get_sha256(path)
    if not check(port.call("commit_local_card_state",path,snap,"test:stale",iid,"CURRENT_HP",{"hp":321}).get("reason")=="STALE_DISK" and port.call("commit_local_card_state",path,current,"test:level",iid,"LEVEL_EXP",{"level":5,"exp":123}).get("reason")=="CARD_TX_ALREADY_RECORDED" and FileAccess.get_sha256(path)==h,"STALE_REPLAY_BLOCKED"): return
    done = port.call("commit_local_card_state",path,current,"test:hp",iid,"CURRENT_HP",{"hp":321})
    if not check(done.get("ok",false),"CURRENT_HP_COMMIT"): return
    current = done["snapshot"]
    assets = Assets.new()
    port = Receipt.new()
    current = port.call("snapshot",path)
    if not check(assets.call("load_receipt_snapshot",current).get("ok",false) and assets.call("card",iid).get("m_NowHp")==321 and assets.call("card",iid).get("m_exp")==123,"REOPEN_HP_AND_EXP"): return
    done = port.call("commit_local_card_state",path,current,"test:level2",iid,"LEVEL_EXP",{"level":6,"exp":0})
    if not check(done.get("ok",false) and assets.call("load_receipt_snapshot",done["snapshot"]).get("ok",false) and assets.call("card",iid).get("m_NowHp")==321 and assets.call("card",iid).get("base_hp")==732,"SECOND_LEVEL_PRESERVES_HP"): return
    current = done["snapshot"]
    done = port.call("commit_local_card_state",path,current,"test:hpzero",iid,"CURRENT_HP",{"hp":0.0})
    if not check(done.get("ok",false) and assets.call("load_receipt_snapshot",done["snapshot"]).get("ok",false) and assets.call("card",iid).get("m_NowHp")==0,"ZERO_HP_NOT_UNKNOWN"): return
    current = done["snapshot"]
    done = port.call("commit_local_debit",path,current,"test:gold","gold",125)
    if not check(done.get("ok",false) and done["snapshot"]["state"].get("a10v_card_state_journal")==current["state"].get("a10v_card_state_journal"),"DEBIT_PRESERVES_CARD_JOURNAL"): return
    current = done["snapshot"]
    s = current["state"]
    var rolled: Dictionary = port.call("preserve_on_rollover",blank(2027,11),s)
    if not check(rolled.get("a10v_card_state_journal")==s.get("a10v_card_state_journal") and rolled.get("a10u_asset_debits")==s.get("a10u_asset_debits"),"ROLLOVER_PRESERVES_BOTH"): return
    for day in range(1,4):
        done = claim(port,path,current,rolled,day)
        if not done.get("ok",false): break
        current = done["snapshot"]
        rolled = current["state"]
    var second: int = assets.call("local_card_id",2027,11,3)
    if not check(done.get("ok",false) and assets.call("load_receipt_snapshot",current).get("cards")==2 and assets.call("card",iid).get("level")==6 and assets.call("card",iid).get("m_NowHp")==0 and assets.call("card",second).get("level")==1 and not assets.call("card",second).has("m_NowHp"),"NEW_RECEIPT_DISTINCT_NO_RESET"): return
    var altered: Dictionary = current["state"].duplicate(true)
    altered.erase("a10v_card_state_journal")
    h = FileAccess.get_sha256(path)
    done = claim(port,path,current,altered,4)
    if not check(done.get("reason")=="CARD_STATE_HISTORY_CHANGED" and FileAccess.get_sha256(path)==h,"CLAIM_CANNOT_DROP_CARD_STATE"): return
    var broken: Dictionary = current.duplicate(true)
    broken["state"]["a10v_card_state_journal"]["entries"][0]["receipt_key"] = "2027-11-03"
    var malformed: bool = not assets.call("load_receipt_snapshot",broken).get("ok",true) and not assets.call("card",iid).get("ok",true)
    broken = current.duplicate(true)
    broken["state"]["a10v_card_state_journal"]["entries"][1]["tx_id"] = "test:level"
    malformed = malformed and not port.call("card_state_projection",broken["state"]).get("ok",true)
    broken = current.duplicate(true)
    broken["state"]["a10v_card_state_journal"]["entries"][0]["seq"] = 2
    malformed = malformed and not port.call("card_state_projection",broken["state"]).get("ok",true)
    if not check(malformed,"CORRUPT_PROVENANCE_CLEARS_OWNER"): return
    assets.call("close")
    _cleanup()
    var scene: PackedScene = load("res://Main.tscn")
    var main: Node = scene.instantiate()
    root.add_child(main)
    await process_frame
    main.call("_open_signin_shell")
    await process_frame
    var page: Node = main.get("native_page_layer")
    var runtime: Node = page.get_node_or_null("R010A6_SignInRuntime")
    if not check(is_instance_valid(runtime) and runtime.has_method("local_card_state_status") and not runtime.has_method("commit_local_card_state"),"FORMAL_READONLY_ENTRY"): return
    var real: Dictionary = runtime.call("local_card_state_status")
    var prior: Dictionary = runtime.call("local_asset_status")
    print("A10V_REAL_CARD_STATE_STATUS ok=%s transactions=%s equipment_authorized=false" % [str(real.get("ok",false)),str(real.get("transaction_count",0))])
    # Final parity is part of the formal entry check; fail explicitly without adding marker count.
    var parity: bool = not real.get("ok",false) if not prior.get("ok",false) else (real.get("ok",false) and real.get("cards")==prior.get("cards") and real.get("transaction_count")==prior.get("card_state_transactions") and real.get("gameplay_authorized")==false and real.get("equipment_authorized")==false and real.get("master_blocked")==14)
    if not parity:
        push_error("A10V_CHECK_FAIL FORMAL_STATUS_PARITY")
        quit(2)
        return
    main.queue_free()
    await process_frame
    print("A10V_CARD_STATE_SMOKE_PASS checks=%d master_blocked=14" % checks)
    quit(0)
