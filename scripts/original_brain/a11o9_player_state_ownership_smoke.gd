extends SceneTree
# Stage89: ONLY census existing persistence domains using their certified readers.
# Never bind an actual packet, never call a commit, never activate Master or a page.
const Receipt = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const EarnedOwner = preload("res://scripts/original_brain/original_formal_receipt_asset_owner_stage60.gd")
const BaseProjection = preload("res://scripts/original_brain/original_formal_baseinfo_projection_stage67.gd")
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Bridge = preload("res://scripts/original_brain/original_equipment_ui_bridge_stage87c.gd")
const Writer = preload("res://scripts/original_brain/original_equipment_event_journal_stage87d.gd")
var checks: int = 0
var finished: bool = false
var step: String = "INIT"
func _check(ok: bool, tag: String) -> bool:
    step=tag
    if not ok:
        finished=true
        push_error("A11O9_CHECK_FAIL "+tag)
        quit(2)
        return false
    checks+=1
    print("A11O9_CHECK_PASS "+tag)
    return true
func _watchdog() -> void:
    if not finished:
        push_error("A11O9_CHECK_FAIL WATCHDOG "+step)
        quit(3)
func _initialize() -> void:
    create_timer(45.0,true,false,true).timeout.connect(_watchdog)
    call_deferred("_run")
func _legacy_shape(path: String) -> Dictionary:
    if not FileAccess.file_exists(path): return {"status":"ABSENT","authoritative":false}
    var f: FileAccess=FileAccess.open(path,FileAccess.READ)
    if f==null: return {"status":"UNREADABLE_BLOCKED","authoritative":false}
    var parser:=JSON.new()
    var error: Error=parser.parse(f.get_as_text())
    f.close()
    if error!=OK or not parser.data is Dictionary: return {"status":"INVALID_BLOCKED","authoritative":false}
    var data: Dictionary=parser.data
    return {"status":"PRESENT_UNMIGRATED","authoritative":false,"money_present":data.has("money"),"energy_present":data.has("energy"),"owned_cards_dictionary":data.get("owned_cards") is Dictionary}
func _fingerprint(path: String) -> String:
    return FileAccess.get_sha256(path) if FileAccess.file_exists(path) else "ABSENT"
func _run() -> void:
    var project: String=ProjectSettings.globalize_path("res://").replace("\\","/").trim_suffix("/")
    var save_root: String=project.get_base_dir().path_join("_SAVE")
    var user_root: String=ProjectSettings.globalize_path("user://").replace("\\","/").trim_suffix("/")
    var paths: Array[String]=[save_root.path_join("signin_local_state.json"),save_root.path_join("jn_gm_player_state_v1.json"),user_root.path_join("save_v1.json")]
    var before: Array[String]=[]
    for p in paths: before.append(_fingerprint(p))
    var record: RefCounted=Record.new()
    if not _check(record.get("m_info")==null and not bool(record.call("is_packet_bound")),"FRESH_PACKET_UNBOUND"): return
    var bridge: RefCounted=Bridge.new()
    var writer: RefCounted=Writer.new()
    for forbidden in [project,save_root,user_root]:
        # The child name deliberately matches the test-directory prefix. Neither
        # the exact real root nor any descendant may acquire a journal lease.
        if bool(bridge.call("attach",forbidden,1,[])) or bool(bridge.call("attach",str(forbidden).path_join("JN_A11O7B_STAGE89_FENCE"),1,[])):
            _check(false,"BRIDGE_REAL_ROOTS_DENIED");return
    if not _check(not bool(bridge.call("read_state").get("ok",false)),"BRIDGE_REAL_ROOTS_DENIED"): return
    for forbidden in [project,save_root,user_root]:
        if bool(writer.call("attach",forbidden)) or bool(writer.call("attach",str(forbidden).path_join("JN_A11O7B_STAGE89_FENCE"))):
            _check(false,"WRITER_REAL_ROOTS_DENIED");return
    if not _check(not bool(writer.call("load_latest").get("ok",false)),"WRITER_REAL_ROOTS_DENIED"): return
    step="READ_SIGNIN"
    var receipt: RefCounted=Receipt.new()
    var path: String=save_root.path_join("signin_local_state.json")
    var snap: Dictionary=receipt.call("snapshot",path)
    var signin: Dictionary={"status":"ABSENT","authoritative":false,"migration_authorized":false,"projection_checked":false}
    var owner: RefCounted=EarnedOwner.new()
    var projection_ok: bool=true
    if not snap.get("ok",false):
        signin["status"]="INVALID_OR_CHANGED_BLOCKED"
    elif snap.get("exists",false):
        var state: Dictionary=snap["state"]
        var owner_report: Dictionary=owner.call("load_receipt_snapshot",snap)
        signin["status"]="VALID_LOCAL_RECEIPT_ONLY" if owner_report.get("ok",false) else "PROJECTION_BLOCKED"
        signin["ledger_presence"]={"claims":state.has("a10s_asset_receipts"),"debits":state.has("a10u_asset_debits"),"card_state":state.has("a10v_card_state_journal"),"guide_equipment":state.has("a10w_equipment_journal")}
        if owner_report.get("ok",false):
            signin["projection_checked"]=true
            projection_ok=owner_report.get("scope")=="LOCAL_SIGNIN_EARNED_ASSETS_ONLY" and owner_report.get("spendable")==false and owner_report.get("server_authority")==false and owner_report.get("equipment_authorized")==false and int(owner_report.get("master_blocked",-1))==14
            var ids: Array=owner.call("card_ids")
            var seen: Dictionary={}
            for iid in ids:
                var row: Dictionary=owner.call("card",int(iid))
                if seen.has(iid) or not row.get("ok",false) or row.get("spendable")!=false or row.get("authority")!="LOCAL_RECEIPT_DERIVED": projection_ok=false
                seen[iid]=true
            projection_ok=projection_ok and ids.size()==int(owner_report.get("cards",-1))
            for k in ["receipt_count","cards","item_kinds","chip_kinds","card_state_transactions","equipment_transactions","equipment_count"]:
                signin[k]=int(owner_report.get(k,0))
            var account: Dictionary=BaseProjection.new().call("local_account_status",snap)
            projection_ok=projection_ok and account.get("ok",false) and account.get("scope")=="LOCAL_RECEIPT_ONLY" and account.get("live_player")==false and (account.get("account",{}) as Dictionary).get("spendable")==false
    owner.call("close")
    if not _check(projection_ok,"RECEIPT_SCOPE_AND_UNIQUE_CARD_IDS_OR_BLOCKED"): return
    if not _check(not owner.call("status").get("ok",false) and (owner.call("card_ids") as Array).is_empty(),"RECEIPT_OWNER_CLOSED"): return
    if snap.get("ok",false):
        if not bool(receipt.call("_same_disk",path,snap)):
            _check(false,"RECEIPT_READ_FRESHNESS");return
    # If the original validator rejects the file, do NOT manufacture a clean state.
    if not _check(signin["status"] in ["ABSENT","INVALID_OR_CHANGED_BLOCKED","VALID_LOCAL_RECEIPT_ONLY","PROJECTION_BLOCKED"],"RECEIPT_CLASSIFIED_NO_DEFAULTS"): return
    step="READ_GM"
    var gm: Dictionary=BaseProjection.new().call("read_gm",save_root.path_join("jn_gm_player_state_v1.json"))
    if not _check(gm.get("scope")=="GM_DEV_ONLY" and gm.get("live_player")==false and int(gm.get("master_blocked",-1))==14,"GM_NOT_PLAYER_AUTHORITY"): return
    var gm_status: String="PRESENT_GM_ONLY" if gm.get("ok",false) else ("ABSENT" if gm.get("reason")=="GM_SAVE_ABSENT" else "INVALID_BLOCKED")
    var legacy: Dictionary=_legacy_shape(user_root.path_join("save_v1.json"))
    if not _check(legacy.get("authoritative")==false,"LEGACY_PREVIEW_NOT_AUTHORITY"): return
    var after: Array[String]=[]
    for p in paths: after.append(_fingerprint(p))
    if not _check(before==after and not before.has(""),"ACTUAL_RUNTIME_SAVE_HASHES_UNCHANGED"): return
    if not _check(record.get("m_info")==null and not bool(record.call("is_packet_bound")),"PACKET_STILL_UNBOUND"): return
    var report: Dictionary={"signin":signin,"gm":{"status":gm_status,"authoritative":false},"legacy":legacy,"isolated_journal":{"real_roots_denied":true,"attached":false},"migration_authorized":false,"real_player_bound":false,"master_blocked":14,"save_write_called":false,"runtime_save_hash_unchanged":true,"scope":"READ_ONLY_OWNERSHIP_CENSUS"}
    print("A11O9_CENSUS_JSON "+JSON.stringify(report))
    finished=true
    print("A11O9_PLAYER_STATE_OWNERSHIP_SMOKE_PASS checks=10 master_blocked=14")
    quit(0)
