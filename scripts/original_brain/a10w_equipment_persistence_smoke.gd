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
        push_error("A10W_CHECK_FAIL "+label)
        _cleanup()
        quit(2)
        return false
    checks += 1
    print("A10W_CHECK_PASS "+label)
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
    var port: RefCounted=Receipt.new()
    var assets: RefCounted=Assets.new()
    var dir: String=OS.get_user_data_dir().path_join("A10W_SMOKE_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()])
    if not check(not DirAccess.dir_exists_absolute(dir),"SCRATCH_EXCLUSIVE"): return
    scratch=dir
    var path: String=scratch.path_join("signin.json")
    var snap: Dictionary=port.call("snapshot",path)
    var gain: Dictionary={"guide_id":0,"code":9002013,"m_type":1,"m_item_id":221111001,"m_item_inst_id":101,"m_level":1}
    if not check(port.call("commit_local_equipment_fixture",path,snap,"a","GUIDE_GAIN",gain).get("reason")=="NO_VALID_DISK_STATE" and not FileAccess.file_exists(path) and port.call("commit_local_equipment_fixture",OS.get_user_data_dir().path_join("signin.json"),snap,"a","GUIDE_GAIN",gain).get("reason")=="EQUIPMENT_REAL_WRITE_BLOCKED","NO_REAL_OR_ABSENT_WRITE"): return
    var s: Dictionary=blank(2026,11)
    var done: Dictionary={}
    for day in range(1,4):
        done=claim(port,path,snap,s,day)
        if not done.get("ok",false): break
        snap=done["snapshot"]
        s=snap["state"]
    var iid: int=assets.call("local_card_id",2026,11,3)
    if not check(done.get("ok",false) and assets.call("load_receipt_snapshot",snap).get("cards")==1 and assets.call("status").get("equipment_count")==0,"SOURCE_CARD_NO_FAKE_GEAR"): return
    var hash: String=FileAccess.get_sha256(path)
    var invalid: bool=true
    for k in ["m_type","code","m_item_id","m_item_inst_id","m_level","guide_id"]:
        var bad: Dictionary=gain.duplicate(true)
        bad[k]=0 if k!="guide_id" else 1
        invalid=invalid and not port.call("commit_local_equipment_fixture",path,snap,"bad","GUIDE_GAIN",bad).get("ok",true)
    if not check(invalid and FileAccess.get_sha256(path)==hash,"DISPLAY_ROW_AND_BAD_RESPONSE_BLOCKED"): return
    var before: Dictionary=s.duplicate(true)
    done=port.call("commit_local_equipment_fixture",path,snap,"guide0","GUIDE_GAIN",gain)
    if not check(done.get("ok",false),"EXPLICIT_RESPONSE_COMMIT"): return
    var current: Dictionary=done["snapshot"]
    s=current["state"]
    var other: Dictionary=s.duplicate(true)
    other.erase("a10w_equipment_journal")
    if not check(other==before and assets.call("load_receipt_snapshot",current).get("ok",false),"ONLY_EQUIPMENT_JOURNAL_CHANGED"): return
    var eq: Dictionary=assets.call("equipment",101)
    var g: Dictionary=eq.get("fabao",{})
    if not check(eq.get("ok",false) and eq.get("location",{}).get("where")=="BAG" and g.get("m_level")==1 and g.get("power")==84 and g.get("m_enchant_level")==0 and g.get("m_exp")==0 and g.get("m_quality_level")==0 and g.get("m_enchant_exp")==0 and g.get("m_host")==-1 and g.get("m_enchant_prop_id1")==151 and g.get("m_enchant_prop_id2")==31 and g.get("m_enchant_prop_id3")==51,"SOURCE_CREATE_DEFAULTS"): return
    var found: bool=false
    var d: DirAccess=DirAccess.open(scratch)
    for n in d.get_files():
        if n.ends_with(".bak") and FileAccess.get_sha256(scratch.path_join(n))==hash: found=true
    if not check(found,"EXACT_PREIMAGE_BACKUP"): return
    hash=FileAccess.get_sha256(path)
    if not check(port.call("commit_local_equipment_fixture",path,snap,"stale","GUIDE_GAIN",gain).get("reason")=="STALE_DISK" and port.call("commit_local_equipment_fixture",path,current,"guide0","GUIDE_GAIN",gain).get("reason")=="EQUIPMENT_TX_ALREADY_RECORDED" and not port.call("commit_local_equipment_fixture",path,current,"guide0-again","GUIDE_GAIN",gain).get("ok",true) and FileAccess.get_sha256(path)==hash,"STALE_AND_SECOND_GRANT_BLOCKED"): return
    var fields: Dictionary={"card":iid,"slot":0,"fabao":101,"from_card":false,"from_id":0}
    var badslot: Dictionary=fields.duplicate(true)
    badslot["slot"]=2
    if not check(not port.call("commit_local_equipment_fixture",path,current,"locked","EQUIP",badslot).get("ok",true) and FileAccess.get_sha256(path)==hash,"A10R_LOCKED_SLOT_NO_WRITE"): return
    done=port.call("commit_local_equipment_fixture",path,current,"equip0","EQUIP",fields)
    if not check(done.get("ok",false),"A10R_EQUIP_COMMIT"): return
    current=done["snapshot"]
    assets=Assets.new()
    port=Receipt.new()
    current=port.call("snapshot",path)
    if not check(assets.call("load_receipt_snapshot",current).get("ok",false) and assets.call("equipment",101).get("location",{}).get("where")=="EQUIPPED" and assets.call("equipment",101).get("location",{}).get("card")==iid and assets.call("equipment",101).get("location",{}).get("slot")==0 and assets.call("card",iid).get("attributes",{}).get("ok",false) and not assets.call("card",iid).has("m_NowHp"),"REOPEN_EQUIPPED_ATTRIBUTE_QUERY"): return
    done=port.call("commit_local_equipment_fixture",path,current,"level","LEVEL",{"fabao":101,"level":4.0})
    if not check(done.get("ok",false) and assets.call("load_receipt_snapshot",done["snapshot"]).get("ok",false) and assets.call("equipment",101).get("fabao",{}).get("power")==96,"EQUIPPED_LEVEL_REPLAY"): return
    current=done["snapshot"]
    done=port.call("commit_local_equipment_fixture",path,current,"unequip","UNEQUIP",{"card":iid,"slot":0,"all":false})
    if not check(done.get("ok",false) and assets.call("load_receipt_snapshot",done["snapshot"]).get("equipment_count")==1 and assets.call("equipment",101).get("location",{}).get("where")=="BAG" and assets.call("equipment",101).get("fabao",{}).get("power")==96,"UNEQUIP_CONSERVATION"): return
    current=done["snapshot"]
    eq=assets.call("equipment",101)
    eq["fabao"]["power"]=0
    if not check(assets.call("equipment",101).get("fabao",{}).get("power")==96,"DETACHED_QUERY"): return
    done=port.call("commit_local_card_state",path,current,"hp",iid,"CURRENT_HP",{"hp":0})
    if not check(done.get("ok",false) and done["snapshot"]["state"].get("a10w_equipment_journal")==current["state"].get("a10w_equipment_journal"),"CARD_STATE_PRESERVES_EQUIPMENT"): return
    current=done["snapshot"]
    done=port.call("commit_local_debit",path,current,"money","money",100)
    if not check(done.get("ok",false) and done["snapshot"]["state"].get("a10w_equipment_journal")==current["state"].get("a10w_equipment_journal"),"DEBIT_PRESERVES_EQUIPMENT"): return
    current=done["snapshot"]
    s=current["state"]
    var rolled: Dictionary=port.call("preserve_on_rollover",blank(2027,11),s)
    done=claim(port,path,current,rolled,1)
    if not check(done.get("ok",false) and done["snapshot"]["state"].get("a10w_equipment_journal")==s.get("a10w_equipment_journal") and assets.call("load_receipt_snapshot",done["snapshot"]).get("equipment_count")==1 and assets.call("equipment",101).get("fabao",{}).get("power")==96,"CROSS_MONTH_CLAIM_PRESERVES_EQUIPMENT"): return
    current=done["snapshot"]
    var altered: Dictionary=current["state"].duplicate(true)
    altered.erase("a10w_equipment_journal")
    hash=FileAccess.get_sha256(path)
    done=claim(port,path,current,altered,2)
    var broken: Dictionary=current.duplicate(true)
    broken["state"]["a10w_equipment_journal"]["entries"][1]["fields"]["fabao"]=102
    if not check(done.get("reason")=="EQUIPMENT_HISTORY_CHANGED" and FileAccess.get_sha256(path)==hash and not assets.call("load_receipt_snapshot",broken).get("ok",true) and not assets.call("equipment",101).get("ok",true),"HISTORY_AND_CORRUPT_REPLAY_FENCE"): return
    assets.call("close")
    _cleanup()
    var scene: PackedScene=load("res://Main.tscn")
    var main: Node=scene.instantiate()
    root.add_child(main)
    await process_frame
    main.call("_open_signin_shell")
    await process_frame
    var page: Node=main.get("native_page_layer")
    var runtime: Node=page.get_node_or_null("R010A6_SignInRuntime")
    if not check(is_instance_valid(runtime) and runtime.has_method("local_equipment_response_status") and not runtime.has_method("commit_local_equipment_fixture"),"FORMAL_READONLY_ENTRY"): return
    var real: Dictionary=runtime.call("local_equipment_response_status")
    var prior: Dictionary=runtime.call("local_asset_status")
    print("A10W_REAL_EQUIPMENT_STATUS ok=%s transactions=%s fabaos=%s authority=UNVERIFIED_LOCAL_RESPONSE_ONLY" % [str(real.get("ok",false)),str(real.get("transactions",0)),str(real.get("fabaos",0))])
    if not (not real.get("ok",false) if not prior.get("ok",false) else (real.get("ok",false) and real.get("gameplay_authorized")==false and real.get("master_blocked")==14 and real.get("fabaos")==prior.get("equipment_count"))):
        push_error("A10W_CHECK_FAIL FORMAL_STATUS_PARITY")
        quit(2)
        return
    main.queue_free()
    await process_frame
    print("A10W_EQUIPMENT_PERSISTENCE_SMOKE_PASS checks=%d master_blocked=14" % checks)
    quit(0)
