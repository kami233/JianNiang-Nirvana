extends "res://scripts/original_brain/original_reward_owner_handoff_stage41.gd"
# Integrate the exact A9O view. No new ownership map and no replay of GainItem events.
const B_INDEX=preload("res://scripts/original_brain/original_card_fabao_form_live_index_stage29.gd")
var _b_index: RefCounted
var _b_failed: bool=false
var _b_receipts: Array=[]

func attach_reward_index() -> bool:
    if not _a10_safe() or _b_index!=null or _b_failed: return false
    var cfg: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A10B_REWARD_LIVE_INDEX_SOURCE_CONTRACT.json"))
    if not (cfg is Dictionary) or cfg.get("stage")!="A10B" or int(cfg.get("master_blocked",0))!=14 or cfg.get("formal_witness_sha",{}).size()!=6: return false
    var index: RefCounted=B_INDEX.new()
    if not index.call("attach_quarantine",_record,_owner): return false
    _b_index=index
    return true

func reward_index_view() -> RefCounted:
    return _b_index

func _b_fail(reason: String, moved: Array) -> Dictionary:
    # A10A has already adopted the original objects. Do not clone or retry.
    _b_failed=true
    if _b_index!=null: _b_index.call("close_quarantine")
    _b_receipts.append({"ok":false,"reason":reason,"moved":moved.duplicate(true)})
    return {"ok":false,"reason":reason,"partial_write":true,"moved":moved,"requires_fixture_close":true}

func handoff_pending_assets() -> Dictionary:
    if _b_failed or _b_index==null or not _a10_safe(): return {"ok":false,"reason":"INDEX_LIFECYCLE_BLOCKED"}
    # A9O scans actual topology; never hide pre-existing drift by auto-rebuilding it.
    if not _b_index.call("_state_ok"): return {"ok":false,"reason":_b_index.call("last_error")}
    var before: int=int(_b_index.call("revision"))
    var cards_before: Array=_owner.get("_cards")
    var old_id: int=-1 if cards_before.is_empty() else int(cards_before[0]["m_card_inst_id"])
    var moved_result: Dictionary=super.handoff_pending_assets()
    if not moved_result.get("ok",false): return moved_result
    var moved: Array=moved_result["moved"]
    # Both newly adopted and previously indexed lookups must refuse a stale topology.
    if old_id>0 and (not (_b_index.call("card_by_inst_id",old_id) as Dictionary).is_empty() or _b_index.call("last_error")!="INDEX_STALE_REBUILD_REQUIRED"): return _b_fail("OLD_LOOKUP_NOT_BLOCKED",moved)
    for row in moved:
        var method: String="card_by_inst_id" if row[0]=="cards" else "fabao_by_inst_id"
        if not (_b_index.call(method,int(row[1])) as Dictionary).is_empty() or _b_index.call("last_error")!="INDEX_STALE_REBUILD_REQUIRED": return _b_fail("STALE_LOOKUP_NOT_BLOCKED",moved)
    var rebuilt: Dictionary=_b_index.call("rebuild_after_external_change")
    if not rebuilt.get("ok",false) or int(rebuilt.get("revision",0))!=before+1: return _b_fail("A9O_REBUILD_FAILED",moved)
    for row in moved:
        var inst: int=int(row[1])
        var indexed: Dictionary=_b_index.call("card_by_inst_id" if row[0]=="cards" else "fabao_by_inst_id",inst)
        var owned: Dictionary=_owner.call("card_alias" if row[0]=="cards" else "bag_alias",inst)
        if indexed.is_empty() or not is_same(indexed,owned): return _b_fail("REBUILT_ALIAS_MISMATCH",moved)
    var receipt: Dictionary={"ok":true,"moved":moved.duplicate(true),"revision_before":before,"revision_after":before+1,"stale_blocked":true,"source_event_replay":false,"index_integration":"PASS"}
    _b_receipts.append(receipt.duplicate(true))
    return receipt

func index_handoff_snapshot() -> Dictionary:
    return {"attached":_b_index!=null,"failed":_b_failed,"receipts":_b_receipts.duplicate(true),"master_blocked":14,"source_event_replay":false,"real_owner":false}

func close_fixture() -> void:
    if _b_index!=null: _b_index.call("close_quarantine")
    _b_index=null
    _b_failed=false
    _b_receipts.clear()
    super.close_fixture()
