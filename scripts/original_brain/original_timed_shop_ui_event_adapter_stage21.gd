extends RefCounted

# Two separate source buses: GBaseInfo and GItem. Both only isolated test objects.
const RecordScript = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const BusScript = preload("res://scripts/original_brain/original_event_dispatcher.gd")
const ProjectScript = preload("res://scripts/original_brain/original_timed_shop_ui_projection_stage21.gd")

var _record: RefCounted = null
var _item_bus: RefCounted = null
var _guard: WeakRef = null
var _reader: Callable = Callable()
var _base_token: int = 0
var _item_token: int = 0
var _epoch: int = 0
var _active: bool = false
var _plan: Dictionary = {}
var _render_count: int = 0
var _last_result: Dictionary = {}
var _observations: Array = []
var _projection: RefCounted = ProjectScript.new()

func _alive(guard: Variant) -> bool:
    return guard is Control and is_instance_valid(guard) and (guard as Control).is_inside_tree() and not (guard as Control).is_queued_for_deletion()

func _record_isolation(record: RefCounted, item_bus: RefCounted) -> bool:
    return record != null and record.get_script() == RecordScript and not bool(record.call("is_packet_bound")) and record.get("m_info") == null and item_bus != null and item_bus.get_script() == BusScript

func open_quarantine(record: RefCounted, item_bus: RefCounted, guard: Control, reader: Callable) -> Dictionary:
    if _active:
        return {"ok": false, "reason": "ALREADY_OPEN"}
    if not _record_isolation(record, item_bus) or not bool(_projection.call("contract_valid")):
        return {"ok": false, "reason": "BUS_OR_RECORD_NOT_ISOLATED"}
    if not _alive(guard) or not guard.name.begins_with("A9G_QUARANTINE_") or not bool(guard.get_meta("a9g_quarantine", false)):
        return {"ok": false, "reason": "REAL_PAGE_FORBIDDEN"}
    if not reader.is_valid():
        return {"ok": false, "reason": "TEST_READER_MISSING"}
    var probe: Dictionary = _projection.call("project", reader.call(), {})
    if not bool(probe.get("ok", false)):
        return {"ok": false, "reason": "SOURCE_VIEW_INVALID", "detail": probe}
    _epoch += 1
    var epoch: int = _epoch
    _record = record
    _item_bus = item_bus
    _guard = weakref(guard)
    _reader = reader
    _plan = {}
    _active = true
    _base_token = int(record.call("add_listener", "Event_TimedShop_Changed", Callable(self, "_on_source_event").bind(epoch, "base")))
    _item_token = int(item_bus.call("add_listener", "Event_ItemList_Changed", Callable(self, "_on_source_event").bind(epoch, "item")))
    if _base_token <= 0 or _item_token <= 0:
        close_quarantine()
        return {"ok": false, "reason": "SOURCE_BUS_REGISTER_FAIL"}
    var first: Dictionary = _refresh_current("OnActivate")
    if not bool(first.get("ok", false)):
        close_quarantine()
        return {"ok": false, "reason": "SOURCE_PROJECT_FAILED", "detail": first}
    return {"ok": true, "epoch": epoch, "leases": 2, "first": first}

func _refresh_current(origin: String) -> Dictionary:
    if not _active or _guard == null:
        return {"ok": false, "reason": "CLOSED"}
    var guard: Variant = _guard.get_ref()
    if not _alive(guard):
        close_quarantine()
        return {"ok": false, "reason": "OWNER_DEAD"}
    var next: Dictionary = _projection.call("project", _reader.call(), _plan)
    if not bool(next.get("ok", false)):
        _last_result = next
        return next
    if bool(next.get("query_required", false)):
        _last_result = {"ok": true, "status": "QUERY_REQUIRED_BLOCKED", "query_sent": false}
        _observations.append({"origin": origin, "status": "NO_NETWORK_QUERY"})
        return _last_result
    if not bool(_projection.call("apply_to_quarantine", guard, next)):
        _last_result = {"ok": false, "reason": "GUARD_LAYOUT_UNAVAILABLE"}
        return _last_result
    _plan = next
    _render_count += 1
    _last_result = {"ok": true, "status": "QUARANTINE_RENDER_ONLY", "reload_mode": next.get("reload_mode", "")}
    _observations.append({"origin": origin, "status": "RENDER", "epoch": _epoch})
    if bool(next.get("close_requested", false)):
        # Source Brocast then RemoveSelf. Log the intent and remove ONLY our test node.
        guard.set_meta("a9g_expired_broadcast", str(next["broadcast_text"]))
        guard.set_meta("a9g_expired_broadcast_color", str(next["broadcast_color"]))
        _last_result = {"ok": true, "status": "QUARANTINE_EXPIRED_REMOVED", "broadcast": str(next["broadcast_text"])}
        close_quarantine()
        if is_instance_valid(guard) and (guard as Control).get_parent() != null:
            (guard as Control).get_parent().remove_child(guard)
    return _last_result

func _on_source_event(_payload: Variant, epoch: int, source_bus: String) -> void:
    if not _active or epoch != _epoch or not ["base", "item"].has(source_bus):
        return
    _refresh_current("Event_TimedShop_Changed" if source_bus == "base" else "Event_ItemList_Changed")

func test_manual_local_clock_without_scheduling() -> Dictionary:
    return _refresh_current("TEST_MANUAL_UI_CLOCK_ONLY")

func close_quarantine() -> int:
    _active = false
    _epoch += 1
    var removed: int = 0
    if _record != null and _base_token > 0:
        _record.call("remove_listener", "Event_TimedShop_Changed", _base_token)
        removed += 1
    if _item_bus != null and _item_token > 0:
        _item_bus.call("remove_listener", "Event_ItemList_Changed", _item_token)
        removed += 1
    _record = null
    _item_bus = null
    _guard = null
    _reader = Callable()
    _base_token = 0
    _item_token = 0
    _plan = {}
    return removed

func render_count() -> int:
    return _render_count

func active_epoch() -> int:
    return _epoch

func token_count() -> int:
    return (1 if _base_token > 0 else 0) + (1 if _item_token > 0 else 0)

func latest_projection() -> Dictionary:
    return _plan.duplicate(true)

func last_result() -> Dictionary:
    return _last_result.duplicate(true)

func can_connect_real_timed_shop() -> bool:
    return false

func can_connect_a8v_timer() -> bool:
    return false

func can_send_shop_network_requests() -> bool:
    return false
