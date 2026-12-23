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
        push_error("A10U_CHECK_FAIL "+label)
        _cleanup()
        quit(2)
        return false
    checks += 1
    print("A10U_CHECK_PASS "+label)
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
    var dir: String = OS.get_user_data_dir().path_join("A10U_SMOKE_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()])
    if not check(not DirAccess.dir_exists_absolute(dir),"SCRATCH_EXCLUSIVE"): return
    scratch = dir
    var path: String = scratch.path_join("signin.json")
    var snap: Dictionary = port.call("snapshot",path)
    var s: Dictionary = blank(2026,11)
    var legacy: Dictionary = s.duplicate(true)
    legacy["money"] = 99999
    legacy["gold"] = 9999
    var balance: Dictionary = port.call("currency_status",legacy)
    if not check(balance.get("ok",false) and balance["remaining"]["money"]==0 and balance["remaining"]["gold"]==0 and not FileAccess.file_exists(path),"NO_LEGACY_CREDIT"): return
    if not check(not port.call("commit_local_debit",path,snap,"no_credit","money",1).get("ok",true) and not FileAccess.file_exists(path),"ABSENT_DEBIT_BLOCKED"): return
    var done: Dictionary = {}
    for day in range(1,6):
        done = claim(port,path,snap,s,day)
        if not done.get("ok",false): break
        snap = done["snapshot"]
        s = snap["state"]
    balance = port.call("currency_status",s)
    if not check(done.get("ok",false) and balance.get("remaining",{}).get("money")==10000 and balance.get("remaining",{}).get("gold")==500 and balance.get("transaction_count")==0,"SOURCE_CREDITS"): return
    var prehash: String = FileAccess.get_sha256(path)
    var before: Dictionary = s.duplicate(true)
    var invalid: bool = true
    for bad in [0,-1,1.5,"1",true,null,INF,NAN]:
        invalid = invalid and not port.call("commit_local_debit",path,snap,"bad","gold",bad).get("ok",true)
    invalid = invalid and not port.call("commit_local_debit",path,snap,"bad","gold",501).get("ok",true)
    invalid = invalid and not port.call("commit_local_debit",path,snap,"bad","item",1).get("ok",true)
    if not check(invalid and FileAccess.get_sha256(path)==prehash,"INVALID_AND_OVERDRAW_NO_WRITE"): return
    done = port.call("commit_local_debit",path,snap,"local:one","gold",125.0)
    if not check(done.get("ok",false),"FIRST_DEBIT_COMMIT"): return
    var current: Dictionary = done["snapshot"]
    s = current["state"]
    balance = port.call("currency_status",s)
    var unchanged: Dictionary = s.duplicate(true)
    unchanged.erase("a10u_asset_debits")
    if not check(balance["remaining"]["gold"]==375 and balance["spent"]["gold"]==125 and balance["earned"]["gold"]==500 and unchanged==before,"ONLY_JOURNAL_CHANGED"): return
    var found: bool = false
    var d: DirAccess = DirAccess.open(scratch)
    for n in d.get_files():
        if n.ends_with(".bak") and FileAccess.get_sha256(scratch.path_join(n))==prehash: found=true
    if not check(found,"EXACT_PREIMAGE_BACKUP"): return
    var h: String = FileAccess.get_sha256(path)
    if not check(port.call("commit_local_debit",path,snap,"local:two","money",100).get("reason")=="STALE_DISK" and FileAccess.get_sha256(path)==h,"STALE_DEBIT_BLOCKED"): return
    if not check(port.call("commit_local_debit",path,current,"local:one","gold",125).get("reason")=="DUPLICATE_TX_ID" and port.call("commit_local_debit",path,current,"local:one","money",125).get("reason")=="TX_ID_CONFLICT" and FileAccess.get_sha256(path)==h,"REPLAY_AND_CONFLICT_BLOCKED"): return
    port = Receipt.new()
    current = port.call("snapshot",path)
    if not check(port.call("currency_status",current["state"])["remaining"]["gold"]==375 and port.call("commit_local_debit",path,current,"local:one","gold",125).get("reason")=="DUPLICATE_TX_ID","REOPEN_PERSISTED_REPLAY"): return
    done = port.call("commit_local_debit",path,current,"local:two","money",3000)
    if not check(done.get("ok",false) and port.call("currency_status",done["snapshot"]["state"])["remaining"]["money"]==7000,"SECOND_CURRENCY"): return
    current = done["snapshot"]
    s = current["state"]
    var rolled: Dictionary = port.call("preserve_on_rollover",blank(2026,12),s)
    if not check(rolled.get("a10u_asset_debits")==s.get("a10u_asset_debits") and rolled["money"]==0 and port.call("currency_status",rolled)["remaining"]["money"]==7000,"ROLLOVER_PRESERVES_DEBITS"): return
    done = claim(port,path,current,rolled,1)
    if not check(done.get("ok",false),"NEW_MONTH_CLAIM_COMMIT"): return
    current = done["snapshot"]
    s = current["state"]
    balance = port.call("currency_status",s)
    if not check(balance["remaining"]["money"]==17000 and balance["remaining"]["gold"]==375 and balance["transaction_count"]==2,"NEW_INCOME_NOT_RESET_DEBITS"): return
    # Reject prepared claims that omit existing debit history.
    var altered: Dictionary = s.duplicate(true)
    altered.erase("a10u_asset_debits")
    altered["signed_in"] = false
    var old_hash: String = FileAccess.get_sha256(path)
    done = claim(port,path,current,altered,2)
    if not check(done.get("reason")=="DEBIT_HISTORY_CHANGED" and FileAccess.get_sha256(path)==old_hash,"CLAIM_CANNOT_DROP_DEBITS"): return
    var broken: Dictionary = s.duplicate(true)
    broken["a10u_asset_debits"]["entries"][0]["amount"] = 501
    var broken_snapshot: Dictionary = current.duplicate(true)
    broken_snapshot["state"] = broken
    if not check(not port.call("currency_status",broken).get("ok",true) and not assets.call("load_receipt_snapshot",broken_snapshot).get("ok",true),"CORRUPT_DEBITS_BLOCK_ASSETS"): return
    broken = s.duplicate(true)
    broken["a10u_asset_debits"]["entries"][0]["credit_keys"] = ["2026-12-01"]
    if not check(not port.call("currency_status",broken).get("ok",true) and assets.call("load_receipt_snapshot",current).get("cards")==1 and assets.call("status").get("spendable")==false,"CREDIT_IDENTITY_AND_ASSETS"): return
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
    if not check(is_instance_valid(runtime) and runtime.has_method("local_currency_account_status"),"FORMAL_ACCOUNT_ENTRY"): return
    var real: Dictionary = runtime.call("local_currency_account_status")
    var prior: Dictionary = runtime.call("local_asset_status")
    print("A10U_REAL_ACCOUNT_STATUS ok=%s transactions=%s gameplay_authorized=false" % [str(real.get("ok",false)),str(real.get("transaction_count",0))])
    var parity: bool = not real.get("ok",false) if not prior.get("ok",false) else (real.get("ok",false) and real.get("earned",{}).get("gold")==prior.get("earned_gold") and real.get("earned",{}).get("money")==prior.get("earned_money") and real.get("spendable")==false and real.get("gameplay_authorized")==false and real.get("master_blocked")==14)
    if not check(parity,"FORMAL_ACCOUNT_READONLY_MASTER_FENCE"): return
    main.queue_free()
    await process_frame
    print("A10U_ASSET_TRANSACTION_SMOKE_PASS checks=%d master_blocked=14" % checks)
    quit(0)
