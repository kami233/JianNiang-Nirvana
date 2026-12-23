extends RefCounted

# A9D: isolated, data-free listener lease rehearsal on the SAME A8M packet record bus.
# This is NOT an adapter for real Lua UI callbacks. All callbacks are quarantined.
# The source Lua uses reusable m_handlerEvent* fields. Here a separate token is kept
# for every (owner, source line, event) registration to prove exact cleanup.
const CONTRACT_PATH: String = "res://legacy_ui/original_brain/A9D_LISTENER_LIFECYCLE_SOURCE_CONTRACT.json"

var _record: RefCounted = null
var _leases: Dictionary = {}
var _epoch: int = 0
var _quarantine_log: Array = []

func source_snapshot() -> Dictionary:
    var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(CONTRACT_PATH))
    if typeof(data) != TYPE_DICTIONARY:
        return {"valid": false, "reason": "SOURCE_CONTRACT_UNREADABLE"}
    var contract: Dictionary = data
    var counts: Dictionary = contract.get("counts", {})
    var boundary: Dictionary = contract.get("production_boundary", {})
    var valid: bool = int(counts.get("owners", -1)) == 9
    valid = valid and int(counts.get("all_registrations", -1)) == 54
    valid = valid and int(counts.get("timer_registrations", -1)) == 16
    valid = valid and int(counts.get("potential_source_orphans", -1)) == 4
    valid = valid and (contract.get("timer_registrations", []) as Array).size() == 16
    valid = valid and (contract.get("owners", []) as Array).size() == 9
    valid = valid and (contract.get("source_potential_orphans", []) as Array).size() == 4
    valid = valid and not bool(boundary.get("production_ready", true))
    valid = valid and not bool(boundary.get("real_ui_callback_forwarding", true))
    return {"valid": valid, "counts": counts, "original_lua_ui_attested": false,
        "production_ready": false}

func _timer_entries_for(owner: String) -> Array:
    var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(CONTRACT_PATH))
    var out: Array = []
    if typeof(raw) != TYPE_DICTIONARY:
        return out
    for item in (raw as Dictionary).get("timer_registrations", []):
        var r: Dictionary = item
        if str(r.get("owner", "")) == owner:
            out.append(r)
    return out

func _record_is_safe_for_rehearsal(record: RefCounted) -> bool:
    if record == null or not record.has_method("is_packet_bound"):
        return false
    if bool(record.call("is_packet_bound")):
        return false
    if not record.has_method("add_listener") or not record.has_method("remove_listener"):
        return false
    var dispatcher: Variant = record.get("_dispatcher")
    return dispatcher is RefCounted and (dispatcher as RefCounted).has_method("listener_count")

func open_quarantine_owner(record: RefCounted, owner: String) -> Dictionary:
    if not bool(source_snapshot().get("valid", false)):
        return {"ok": false, "reason": "SOURCE_CONTRACT_INVALID"}
    if not _record_is_safe_for_rehearsal(record):
        return {"ok": false, "reason": "RECORD_NOT_AN_EMPTY_PLAYER_DATA_REHEARSAL"}
    if _record != null and _record != record:
        return {"ok": false, "reason": "FOREIGN_A8M_RECORD"}
    if _leases.has(owner):
        return {"ok": false, "reason": "OWNER_ALREADY_ACTIVE"}
    var rows: Array = _timer_entries_for(owner)
    if rows.is_empty():
        return {"ok": false, "reason": "UNKNOWN_OR_NON_TIMER_OWNER"}
    if _record == null:
        _record = record
    _epoch += 1
    var epoch: int = _epoch
    var entries: Array = []
    for item in rows:
        var r: Dictionary = item
        var event_name: String = str(r.get("event", ""))
        var source_line: int = int(r.get("line", -1))
        if source_line <= 0 or event_name == "":
            for prior in entries:
                record.call("remove_listener", str((prior as Dictionary)["event"]), int((prior as Dictionary)["token"]))
            return {"ok": false, "reason": "INVALID_SOURCE_REGISTRATION"}
        var token: int = int(record.call("add_listener", event_name,
            Callable(self, "_on_quarantine_event").bind(owner, epoch, event_name, source_line)))
        if token <= 0:
            for prior in entries:
                record.call("remove_listener", str((prior as Dictionary)["event"]), int((prior as Dictionary)["token"]))
            return {"ok": false, "reason": "TOKEN_REGISTRATION_FAILED"}
        entries.append({"event": event_name, "token": token, "source_line": source_line,
            "source_slot": str(r.get("handle", ""))})
    _leases[owner] = {"epoch": epoch, "entries": entries}
    return {"ok": true, "owner": owner, "tokens": entries.size(), "epoch": epoch,
        "real_ui_wired": false, "master_ready": false}

func _on_quarantine_event(_payload: Variant, owner: String, epoch: int,
        event_name: String, source_line: int) -> void:
    if not _leases.has(owner):
        return
    var lease: Dictionary = _leases[owner]
    if int(lease.get("epoch", -1)) != epoch:
        return
    _quarantine_log.append({"owner": owner, "event": event_name,
        "source_line": source_line, "side_effect": "QUARANTINED_NOT_EXECUTED"})
    # Never call UI, Cocos, network, save, or the real A8V timer here.

func close_owner(owner: String) -> Dictionary:
    if not _leases.has(owner):
        return {"ok": false, "reason": "OWNER_NOT_ACTIVE"}
    var lease: Dictionary = _leases[owner]
    var entries: Array = lease["entries"]
    if _record == null:
        return {"ok": false, "reason": "A8M_RECORD_LOST"}
    # Exact event+token pairs; never use the original overwritten Lua slot.
    for item in entries:
        var r: Dictionary = item
        _record.call("remove_listener", str(r["event"]), int(r["token"]))
    _leases.erase(owner)
    if _leases.is_empty():
        _record = null
    return {"ok": true, "released": entries.size(), "real_ui_wired": false}

func close_all() -> int:
    var count: int = 0
    for owner in _leases.keys():
        var result: Dictionary = close_owner(str(owner))
        if bool(result.get("ok", false)):
            count += int(result.get("released", 0))
    return count

func active_owner_count() -> int:
    return _leases.size()

func active_lease_tokens() -> int:
    var count: int = 0
    for item in _leases.values():
        count += (item as Dictionary).get("entries", []).size()
    return count

func observations() -> Array:
    return _quarantine_log.duplicate(true)

func clear_observations() -> void:
    _quarantine_log.clear()

func introspect_a8m_counts(record: RefCounted) -> Dictionary:
    if not _record_is_safe_for_rehearsal(record):
        return {"valid": false, "reason": "NO_SAFE_A8M_RECORD"}
    var dispatcher: RefCounted = record.get("_dispatcher")
    var result: Dictionary = {}
    var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(CONTRACT_PATH))
    if typeof(raw) != TYPE_DICTIONARY:
        return {"valid": false, "reason": "CONTRACT_UNREADABLE"}
    var total: int = 0
    for event_name in (raw as Dictionary).get("timer_events", []):
        var event_key: String = str(event_name)
        var n: int = int(dispatcher.call("listener_count", event_key))
        result[event_key] = n
        total += n
    return {"valid": true, "counts": result, "total": total,
        "our_leases": active_lease_tokens(), "safe_for_live_timer": false}

func production_ready() -> bool:
    return false
