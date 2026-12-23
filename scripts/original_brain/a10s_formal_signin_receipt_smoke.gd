extends SceneTree
const Port = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
var checks: int = 0
var scratch: String = ""
func check(ok: bool, label: String) -> bool:
    if not ok:
        push_error("A10S_CHECK_FAIL " + label)
        _cleanup()
        quit(2)
        return false
    checks += 1
    print("A10S_CHECK_PASS " + label)
    return true

func _cleanup() -> void:
    if scratch.is_empty():
        return
    var d: DirAccess = DirAccess.open(scratch)
    if d != null:
        for name in d.get_files():
            DirAccess.remove_absolute(scratch.path_join(name))
        DirAccess.remove_absolute(scratch)

func _initialize() -> void:
    call_deferred("_run")

func blank(y: int,m: int) -> Dictionary:
    return {"year":y,"month":m,"step":0,"signed_in":false,"last_claim_day":0,"items":{},"gold":0,"money":0,"schema":1}

func propose(s: Dictionary,iid: int,typ: int,q: int,day: int) -> Dictionary:
    var n: Dictionary = s.duplicate(true)
    n["step"] = int(n["step"])+1
    n["signed_in"] = true
    n["last_claim_day"] = day
    if typ == 3:
        n["money"] = int(n["money"])+q
    elif typ == 4:
        n["gold"] = int(n["gold"])+q
    else:
        n["items"][str(iid)] = int(n["items"].get(str(iid),0))+q
    return n

func _run() -> void:
    var port: RefCounted = Port.new()
    var path: String = OS.get_user_data_dir().path_join("A10S_SMOKE_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()])
    if not check(not DirAccess.dir_exists_absolute(path),"SCRATCH_EXCLUSIVE"): return
    scratch = path
    path = scratch.path_join("signin.json")
    var snap: Dictionary = port.call("snapshot",path)
    var s: Dictionary = blank(2026,11)
    if not check(snap.get("ok")==true and snap.get("exists")==false and port.call("summary",s).get("receipt_count")==0,"ABSENT_NO_WRITE"): return
    var proposed: Dictionary = propose(s,1200010000,3,10000,1)
    var prepared: Dictionary = port.call("prepare",s,proposed,1200010000,3,10000,1)
    if not check(prepared.get("ok")==true and not s.has(Port.KEY) and not FileAccess.file_exists(path),"PREPARE_NO_WRITE"): return
    var wrong: Dictionary = port.call("prepare",s,propose(s,1200010000,3,10001,1),1200010000,3,10001,1)
    if not check(wrong.get("reason")=="SOURCE_REWARD_MISMATCH","SOURCE_REWARD_FENCE"): return
    var done: Dictionary = port.call("commit",path,snap,prepared)
    if not check(done.get("ok")==true and FileAccess.file_exists(path),"FIRST_COMMIT"): return
    var current: Dictionary = done["snapshot"]
    var a: Dictionary = current["state"]
    var summary: Dictionary = port.call("summary",a)
    if not check(int(a["money"])==10000 and int(a["step"])==1 and summary.get("receipt_count")==1 and summary.get("spendable")==false,"MONTHLY_AND_RECEIPT_TOGETHER"): return
    if not check(port.call("commit",path,snap,prepared).get("reason")=="STALE_DISK","STALE_REPLAY_BLOCKED"): return
    if not check(port.call("prepare",a,propose(a,1100000500,4,500,1),1100000500,4,500,1).get("ok")==false,"DAILY_REPLAY_BLOCKED"): return
    a = a.duplicate(true)
    a["signed_in"] = false
    proposed = propose(a,1100000500,4,500,2)
    prepared = port.call("prepare",a,proposed,1100000500,4,500,2)
    var prehash: String = FileAccess.get_sha256(path)
    done = port.call("commit",path,current,prepared)
    if not check(done.get("ok")==true and int(done["snapshot"]["state"]["gold"])==500,"EXISTING_SAVE_REPLACEMENT"): return
    var d: DirAccess = DirAccess.open(scratch)
    var found: bool = false
    for name in d.get_files():
        if name.ends_with(".bak") and FileAccess.get_sha256(scratch.path_join(name))==prehash:
            found = true
    if not check(found,"EXACT_PREIMAGE_BACKUP"): return
    current = done["snapshot"]
    a = current["state"].duplicate(true)
    a["signed_in"] = false
    proposed = propose(a,156502004,0,1,3)
    prepared = port.call("prepare",a,proposed,156502004,0,1,3)
    done = port.call("commit",path,current,prepared)
    if not check(done.get("ok")==true,"CARD_RECEIPT_COMMIT"): return
    current = port.call("snapshot",path)
    a = current["state"]
    var receipt: Dictionary = a[Port.KEY]["claims"]["2026-11-03"]
    if not check(int(receipt["item_id"])==156502004 and int(receipt["config_item_level"])==1 and not receipt.has("m_item_inst_id") and not receipt.has("m_level") and port.call("summary",a).get("owned_instances")==false,"NO_FAKE_SERVER_INSTANCE"): return
    var duplicate: Dictionary = a.duplicate(true)
    duplicate["step"] = 2
    duplicate["signed_in"] = false
    duplicate["last_claim_day"] = 2
    if not check(port.call("prepare",duplicate,propose(duplicate,156502004,0,1,4),156502004,0,1,4).get("reason")=="STEP_ALREADY_RECEIPTED","STEP_REPLAY_BLOCKED"): return
    var rolled: Dictionary = port.call("preserve_on_rollover",blank(2026,12),a)
    if not check(int(rolled["step"])==0 and int(rolled["money"])==0 and rolled["items"].is_empty() and port.call("summary",rolled).get("receipt_count")==3,"ROLLOVER_PRESERVES_RECEIPTS"): return
    prepared = port.call("prepare",rolled,propose(rolled,1200010000,3,10000,1),1200010000,3,10000,1)
    done = port.call("commit",path,current,prepared)
    if not check(done.get("ok")==true and port.call("summary",done["snapshot"]["state"]).get("receipt_count")==4,"CROSS_MONTH_PERSISTED"): return
    var legacy: Dictionary = blank(2026,11)
    legacy["items"]["156502004"]=2
    if not check(port.call("summary",legacy).get("receipt_count")==0,"NO_HISTORICAL_BACKFILL"): return
    var broken: Dictionary = done["snapshot"]["state"].duplicate(true)
    broken[Port.KEY]["claims"]["2026-11-03"]["quantity"]=99
    if not check(port.call("summary",broken).get("ok")==false,"MALFORMED_RECEIPT_BLOCKED"): return
    _cleanup()
    scratch = ""
    var scene: PackedScene = load("res://Main.tscn")
    var main: Node = scene.instantiate()
    root.add_child(main)
    await process_frame
    main.call("_open_signin_shell")
    await process_frame
    var page: Node = main.get("native_page_layer")
    var runtime: Node = page.get_node_or_null("R010A6_SignInRuntime")
    if not check(is_instance_valid(runtime) and runtime.has_method("asset_receipt_status"),"FORMAL_SIGNIN_ENTRY"): return
    var data: Dictionary = runtime.get("data")
    var parity: bool = true
    var count: int = 0
    for month in range(1,13):
        var rr: Array = data.get("months",{}).get(str(month),[])
        var expected_rows: int = 0
        for step in range(1,32):
            var sr: Dictionary = port.call("_source_row",month,step)
            if sr.is_empty():
                continue
            expected_rows += 1
            if step > rr.size():
                parity = false
                continue
            var rec: Dictionary = rr[step-1]
            var iid: int = int(rec.get("item_id",0))
            var detail: Dictionary = data.get("items",{}).get(str(iid),{})
            if iid != int(sr["item_id"]) or int(runtime.call("_reward_quantity",rec)) != int(sr["local_quantity"]) or int(detail.get("runtime_type",-1)) != int(sr["runtime_type"]):
                print("A10S_MANIFEST_MISMATCH month=%d step=%d item=%d" % [month,step,iid])
                parity = false
            count += 1
        if rr.size() != expected_rows:
            parity = false
    if not check(parity and count==365,"FORMAL_MANIFEST_SOURCE_PARITY"): return
    var state_before: Dictionary = runtime.get("state").duplicate(true)
    var status: Dictionary = runtime.call("asset_receipt_status")
    print("A10S_REAL_RECEIPT_STATUS ok=%s count=%s" % [str(status.get("ok",false)),str(status.get("receipt_count","UNKNOWN"))])
    if not check(runtime.get("state")==state_before,"FORMAL_STATUS_READONLY"): return
    main.queue_free()
    await process_frame
    print("A10S_FORMAL_SIGNIN_RECEIPT_SMOKE_PASS checks=%d master_blocked=14" % checks)
    quit(0)
