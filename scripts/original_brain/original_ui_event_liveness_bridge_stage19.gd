extends RefCounted

# A9E isolated A8M event-bus exercise; NO original UI callback execution.
# Each timer event listener is tracked by (owner, source_line, event, unique token).
# Owner liveness uses WeakRef: a disposed/deactivated Node can never be called.
const RecordScript = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const CONTRACT_PATH: String = "res://legacy_ui/original_brain/A9E_UI_EVENT_ARGUMENT_LIFETIME_CONTRACT.json"
var _record: RefCounted = null
var _leases: Dictionary = {}
var _epoch: int = 0
var _observations: Array = []
var _self_close_owner: String = ""

func source_snapshot() -> Dictionary:
    var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(CONTRACT_PATH))
    if typeof(raw) != TYPE_DICTIONARY:
        return {"valid": false, "reason": "SOURCE_CONTRACT_UNREADABLE"}
    var data: Dictionary = raw
    var counts: Dictionary = data.get("counts", {})
    var boundary: Dictionary = data.get("production_boundary", {})
    var rows: Array = data.get("callback_rows", [])
    var owners: Dictionary = {}
    var lines: Dictionary = {}
    var good: bool = rows.size() == 16 and (data.get("timer_events", []) as Array).size() == 7
    good = good and int(counts.get("source_owners", -1)) == 9
    good = good and int(counts.get("source_registration_ledger", -1)) == 54
    good = good and int(counts.get("possible_source_orphans", -1)) == 4
    good = good and int(counts.get("lua_optional_arg_callbacks", -1)) == 3
    good = good and int(counts.get("lua_zero_arg_callbacks", -1)) == 13
    good = good and not bool(boundary.get("production_ready", true))
    good = good and not bool(boundary.get("real_ui_call_forwarding", true))
    for entry in rows:
        if typeof(entry) != TYPE_DICTIONARY:
            good = false
            continue
        var row: Dictionary = entry
        var key: String = str(row.get("owner", "")) + "#" + str(row.get("source_line", -1))
        var owner: String = str(row.get("owner", ""))
        owners[owner] = true
        if lines.has(key) or owner == "" or str(row.get("event", "")) == "":
            good = false
        lines[key] = true
        var args: Array = row.get("lua_callback_arguments", [])
        if args != [] and args != ["args"]:
            good = false
    good = good and owners.size() == 9
    return {"valid": good, "counts": counts, "production_ready": false,
        "lua_ui_callbacks_executed": false, "source_owner_count": owners.size()}

func _rows_for(owner: String) -> Array:
    var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(CONTRACT_PATH))
    var result: Array = []
    if typeof(raw) != TYPE_DICTIONARY:
        return result
    for entry in (raw as Dictionary).get("callback_rows", []):
        var row: Dictionary = entry
        if str(row.get("owner", "")) == owner:
            result.append(row)
    return result

func _safe_record(record: RefCounted) -> bool:
    if record == null or record.get_script() != RecordScript:
        return false
    if bool(record.call("is_packet_bound")) or record.get("m_info") != null:
        return false
    var dispatcher: RefCounted = record.get("_dispatcher")
    return dispatcher != null and dispatcher.has_method("listener_count")

func _alive(guard: Variant) -> bool:
    return guard is Node and is_instance_valid(guard) and (guard as Node).is_inside_tree() and not (guard as Node).is_queued_for_deletion()

func open_owner(record: RefCounted, owner: String, guard: Node) -> Dictionary:
    if not bool(source_snapshot().get("valid", false)):
        return {"ok": false, "reason": "SOURCE_CONTRACT_INVALID"}
    if not _safe_record(record):
        return {"ok": false, "reason": "NO_ISOLATED_A8M_RECORD"}
    if _record != null and _record != record:
        return {"ok": false, "reason": "FOREIGN_RECORD"}
    if _leases.has(owner):
        return {"ok": false, "reason": "OWNER_ALREADY_OPEN"}
    if not _alive(guard):
        return {"ok": false, "reason": "OWNER_NOT_ALIVE_IN_SCENE_TREE"}
    for lease_item in _leases.values():
        var other: Variant = ((lease_item as Dictionary)["weak_guard"] as WeakRef).get_ref()
        if other == guard:
            return {"ok": false, "reason": "GUARD_ALREADY_LEASED"}
    var rows: Array = _rows_for(owner)
    if rows.is_empty():
        return {"ok": false, "reason": "NOT_A_SOURCE_TIMER_OWNER"}
    if _record == null:
        _record = record
    _epoch += 1
    var epoch: int = _epoch
    var lease: Dictionary = {"epoch": epoch, "weak_guard": weakref(guard), "entries": []}
    # Publish the owner before AddListener so immediately delivered events can see it.
    _leases[owner] = lease
    var entries: Array = []
    for item in rows:
        var r: Dictionary = item
        var event_name: String = str(r["event"])
        var line: int = int(r["source_line"])
        var token: int = int(record.call("add_listener", event_name,
            Callable(self, "_on_event").bind(owner, epoch, event_name, line)))
        if token <= 0:
            for prior in entries:
                record.call("remove_listener", str((prior as Dictionary)["event"]), int((prior as Dictionary)["token"]))
            _leases.erase(owner)
            if _leases.is_empty():
                _record = null
            return {"ok": false, "reason": "BUS_REGISTRATION_FAILED"}
        entries.append({"token": token, "event": event_name, "source_line": line,
            "original_slot": str(r["handle_slot"])})
    lease["entries"] = entries
    _leases[owner] = lease
    return {"ok": true, "owner": owner, "epoch": epoch, "tokens": entries.size(),
        "real_ui_wired": false}

func _on_event(payload: Variant, owner: String, epoch: int, event_name: String, source_line: int) -> void:
    if not _leases.has(owner):
        return
    var lease: Dictionary = _leases[owner]
    if int(lease.get("epoch", -1)) != epoch:
        return
    var guard: Variant = (lease["weak_guard"] as WeakRef).get_ref()
    if not _alive(guard):
        _observations.append({"owner": owner, "event": event_name, "source_line": source_line,
            "status": "DROPPED_DEAD_OWNER", "payload": payload})
        close_owner(owner) # A8M supports removing the current callback during dispatch.
        return
    _observations.append({"owner": owner, "event": event_name, "source_line": source_line,
        "status": "QUARANTINED_NOT_FORWARDED", "payload": payload,
        "payload_type": typeof(payload), "is_nil_payload": payload == null})
    if _self_close_owner == owner:
        _self_close_owner = ""
        close_owner(owner) # Teardown while a listener is executing.
    # NO UI method, Lua adapter, model mutation, network or real Timer call.

func test_close_owner_from_callback_once(owner: String) -> void:
    _self_close_owner = owner

func close_owner(owner: String) -> Dictionary:
    if not _leases.has(owner) or _record == null:
        return {"ok": false, "reason": "OWNER_NOT_ACTIVE"}
    var lease: Dictionary = _leases[owner]
    # Invalidate the lease BEFORE removing listeners, so any stale callback is inert.
    _leases.erase(owner)
    var released: int = 0
    for entry in lease["entries"]:
        var item: Dictionary = entry
        _record.call("remove_listener", str(item["event"]), int(item["token"]))
        released += 1
    if _leases.is_empty():
        _record = null
    return {"ok": true, "released": released, "epoch": int(lease["epoch"]),
        "real_ui_wired": false}

func close_all() -> int:
    var released: int = 0
    for owner in _leases.keys():
        var result: Dictionary = close_owner(str(owner))
        if bool(result.get("ok", false)):
            released += int(result.get("released", 0))
    return released

func owner_count() -> int:
    return _leases.size()

func token_count() -> int:
    var total: int = 0
    for lease in _leases.values():
        total += ((lease as Dictionary)["entries"] as Array).size()
    return total

func observations() -> Array:
    return _observations.duplicate(true)

func clear_observations() -> void:
    _observations.clear()

func counts_on_a8m_bus(record: RefCounted) -> Dictionary:
    if not _safe_record(record):
        return {"valid": false}
    var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(CONTRACT_PATH))
    if typeof(raw) != TYPE_DICTIONARY:
        return {"valid": false}
    var dispatcher: RefCounted = record.get("_dispatcher")
    var count: int = 0
    for ev in (raw as Dictionary)["timer_events"]:
        count += int(dispatcher.call("listener_count", str(ev)))
    return {"valid": true, "total": count, "leased_tokens": token_count(),
        "can_connect_real_timer": false}

func production_ready() -> bool:
    return false
