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
        push_error("A10T_CHECK_FAIL "+label)
        _cleanup()
        quit(2)
        return false
    checks += 1
    print("A10T_CHECK_PASS "+label)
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
    var dir: String = OS.get_user_data_dir().path_join("A10T_SMOKE_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()])
    if not check(not DirAccess.dir_exists_absolute(dir),"SCRATCH_EXCLUSIVE"): return
    scratch = dir
    var path: String = scratch.path_join("signin.json")
    var snap: Dictionary = port.call("snapshot",path)
    var s: Dictionary = blank(2026,11)
    if not check(assets.call("load_receipt_snapshot",snap).get("ok",false) and assets.call("status").get("cards")==0 and not FileAccess.file_exists(path),"ABSENT_EMPTY_NO_WRITE"): return
    var legacy: Dictionary = s.duplicate(true)
    legacy["items"]["156502004"] = 7
    legacy["gold"] = 500
    var legacy_snapshot: Dictionary = {"ok":true,"exists":true,"state":legacy}
    if not check(assets.call("load_receipt_snapshot",legacy_snapshot).get("cards")==0 and assets.call("status").get("earned_gold")==0,"LEGACY_NO_BACKFILL"): return
    var done: Dictionary = {}
    for day in range(1,6):
        done = claim(port,path,snap,s,day)
        if not done.get("ok",false): break
        snap = done["snapshot"]
        s = snap["state"]
    if not check(done.get("ok",false) and int(s.get("step",0))==5,"A10S_REAL_SCRATCH_COMMITS"): return
    var prehash: String = FileAccess.get_sha256(path)
    var before: Dictionary = s.duplicate(true)
    var result: Dictionary = assets.call("load_receipt_snapshot",snap)
    if not check(result.get("ok",false) and result.get("receipt_count")==5 and result.get("cards")==1,"RECEIPT_OWNER_LOAD"): return
    var iid: int = assets.call("local_card_id",2026,11,3)
    var c: Dictionary = assets.call("card",iid)
    if not check(c.get("ok",false) and c.get("card_id")==156502004 and c.get("level")==1 and c.get("base_hp")==597 and c.get("base_att")==301 and c.get("base_def")==150,"SOURCE_CARD_INSTANCE"): return
    var attrs: Dictionary = c.get("attributes",{})
    if not check(attrs.get("ok",false) and attrs.get("hp")==597 and attrs.get("att")==301 and attrs.get("def")==150 and c.get("current_hp_status")=="UNKNOWN" and not c.has("m_NowHp"),"ATTRIBUTES_WITHOUT_FAKE_HP"): return
    var item: Dictionary = assets.call("item_quantity",7006)
    if not check(item.get("kind")=="SCITEM" and item.get("earned_quantity")==2,"SCITEM_ROUTING"): return
    var chip: Dictionary = assets.call("item_quantity",656502004)
    if not check(chip.get("kind")=="CHIP_PARTITION_ONLY" and chip.get("earned_quantity")==15 and result.get("item_kinds")==1 and result.get("chip_kinds")==1,"CHIP_SEPARATION"): return
    if not check(result.get("earned_gold")==500 and result.get("earned_money")==10000 and result.get("spendable")==false and not result.get("server_authority",true),"CURRENCY_EARNED_NOT_SPENDABLE"): return
    c["base_hp"] = -1
    result["cards"] = 99
    if not check(assets.call("card",iid).get("base_hp")==597 and assets.call("status").get("cards")==1 and s==before and FileAccess.get_sha256(path)==prehash,"QUERY_COPY_AND_NO_WRITE"): return
    assets.call("close")
    assets = Assets.new()
    if not check(assets.call("load_receipt_snapshot",port.call("snapshot",path)).get("cards")==1 and assets.call("card",iid).get("receipt_key")=="2026-11-03","REOPEN_STABLE_ID"): return
    s = port.call("preserve_on_rollover",blank(2027,11),s)
    for day in range(1,4):
        done = claim(port,path,snap,s,day)
        if not done.get("ok",false): break
        snap = done["snapshot"]
        s = snap["state"]
    result = assets.call("load_receipt_snapshot",snap)
    var second: int = assets.call("local_card_id",2027,11,3)
    if not check(done.get("ok",false) and result.get("cards")==2 and iid!=second and assets.call("card_ids")==[iid,second] and assets.call("card",iid).get("card_id")==156502004 and assets.call("card",second).get("card_id")==156502004,"SAME_CONFIG_DISTINCT_YEAR_INSTANCES"): return
    if not check(result.get("receipt_count")==8 and result.get("earned_money")==20000 and result.get("earned_gold")==1000 and assets.call("item_quantity",7006).get("earned_quantity")==2,"CROSS_YEAR_TOTALS_NO_DOUBLE_COUNT"): return
    var broken: Dictionary = snap.duplicate(true)
    broken["state"][Receipt.KEY]["claims"]["2026-11-03"]["quantity"] = 2
    if not check(not assets.call("load_receipt_snapshot",broken).get("ok",true) and not assets.call("card",iid).get("ok",true),"INVALID_RECEIPT_CLEARS_OWNER"): return
    if not check(assets.call("load_receipt_snapshot",snap).get("cards")==2 and not assets.call("card",156502004).get("ok",true) and not assets.call("card",0).get("ok",true),"CONFIG_ID_NOT_INSTANCE_ID"): return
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
    if not check(is_instance_valid(runtime) and runtime.has_method("local_asset_status") and runtime.has_method("local_earned_card") and runtime.has_method("local_earned_card_ids"),"FORMAL_SIGNIN_OWNER_ENTRY"): return
    var real: Dictionary = runtime.call("local_asset_status")
    var receipt_status: Dictionary = runtime.call("asset_receipt_status")
    print("A10T_REAL_ASSET_STATUS ok=%s cards=%s receipts=%s item_kinds=%s chip_kinds=%s" % [str(real.get("ok",false)),str(real.get("cards",0)),str(real.get("receipt_count",0)),str(real.get("item_kinds",0)),str(real.get("chip_kinds",0))])
    var parity: bool = not real.get("ok",false) if not receipt_status.get("ok",false) else (real.get("ok",false) and real.get("receipt_count")==receipt_status.get("receipt_count") and real.get("spendable")==false and real.get("master_blocked")==14)
    if not check(parity,"FORMAL_STATUS_AND_MASTER_FENCE"): return
    main.queue_free()
    await process_frame
    print("A10T_FORMAL_ASSET_OWNER_SMOKE_PASS checks=%d master_blocked=14" % checks)
    quit(0)
