extends RefCounted

# Three original GBaseInfo listener names, but ONLY an isolated preview adapter.
# A8M Record remains m_info=null. No original UI is ever used or mutated.
const RecordScript = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const ProjectorScript = preload("res://scripts/original_brain/original_jubaopen_ui_projection_stage20.gd")
const EVENTS = ["Event_JuBaoPen_Changed", "Event_Money_Changed", "Event_Gold_Changed"]

var _record: RefCounted = null
var _guard: WeakRef = null
var _reader: Callable = Callable()
var _tokens: Array[Dictionary] = []
var _epoch: int = 0
var _active: bool = false
var _last_plan: Dictionary = {}
var _render_count: int = 0
var _observations: Array = []
var _projection: RefCounted = ProjectorScript.new()

func _alive(guard: Variant) -> bool:
    return guard is Control and is_instance_valid(guard) and (guard as Control).is_inside_tree() and not (guard as Control).is_queued_for_deletion()

func _safe_record(record: RefCounted) -> bool:
    return record != null and record.get_script() == RecordScript and not bool(record.call("is_packet_bound")) and record.get("m_info") == null

func open_quarantine(record: RefCounted, guard: Control, state_reader: Callable) -> Dictionary:
    if _active:
        return {"ok": false, "reason": "LEASE_ALREADY_OPEN"}
    if not _safe_record(record) or not bool(_projection.call("contract_valid")):
        return {"ok": false, "reason": "RECORD_OR_SOURCE_NOT_ISOLATED"}
    if not _alive(guard) or not guard.name.begins_with("A9F_QUARANTINE_") or not bool(guard.get_meta("a9f_quarantine", false)):
        return {"ok": false, "reason": "REAL_PAGE_NOT_PERMITTED"}
    if not state_reader.is_valid():
        return {"ok": false, "reason": "TEST_VIEW_READER_MISSING"}
    var probe: Dictionary = _projection.call("project", state_reader.call(), {})
    if not bool(probe.get("ok", false)):
        return {"ok": false, "reason": "TEST_VIEW_INVALID", "detail": probe}
    _epoch += 1
    var current: int = _epoch
    _record = record
    _guard = weakref(guard)
    _reader = state_reader
    _active = true
    _last_plan = {}
    _tokens.clear()
    for event_name in EVENTS:
        var tok: int = int(record.call("add_listener", event_name,
            Callable(self, "_on_source_event").bind(current, event_name)))
        if tok <= 0:
            close_quarantine()
            return {"ok": false, "reason": "A8M_REGISTRATION_FAILED"}
        _tokens.append({"event": event_name, "token": tok})
    if not _render_current("OnActivate"):
        close_quarantine()
        return {"ok": false, "reason": "UI_PROJECTION_FAILED"}
    return {"ok": true, "epoch": current, "tokens": _tokens.size(), "real_ui_wired": false}

func _render_current(origin: String) -> bool:
    if not _active or _guard == null:
        return false
    var guard: Variant = _guard.get_ref()
    if not _alive(guard):
        close_quarantine()
        return false
    if not _reader.is_valid():
        return false
    var next_plan: Dictionary = _projection.call("project", _reader.call(), _last_plan)
    if not bool(next_plan.get("ok", false)):
        return false
    if not bool(_projection.call("apply_to_quarantine", guard, next_plan)):
        return false
    _last_plan = next_plan
    _render_count += 1
    _observations.append({"origin": origin, "epoch": _epoch,
        "status": "QUARANTINE_RENDER_ONLY", "count": _render_count})
    return true

func _on_source_event(_payload: Variant, epoch: int, event_name: String) -> void:
    if not _active or epoch != _epoch:
        return
    if not EVENTS.has(event_name):
        return
    # The original callbacks ignore args and re-read GBaseInfo at invocation.
    # Here the ONLY possible reader is the explicitly supplied smoke-test view.
    _render_current(event_name)

func test_preview_local_clock_without_scheduling() -> bool:
    # The source UI-local 1-second Cocos scheduler has NOT been migrated.
    return _render_current("TEST_MANUAL_UpdateLeftTime_PREVIEW")

func close_quarantine() -> int:
    # Invalidate epoch before removing any event token; safe during dispatch.
    _active = false
    _epoch += 1
    var released: int = 0
    if _record != null:
        for row in _tokens:
            _record.call("remove_listener", str(row["event"]), int(row["token"]))
            released += 1
    _tokens.clear()
    _reader = Callable()
    _guard = null
    _record = null
    _last_plan = {}
    return released

func render_count() -> int:
    return _render_count

func active_epoch() -> int:
    return _epoch

func token_count() -> int:
    return _tokens.size()

func latest_projection() -> Dictionary:
    return _last_plan.duplicate(true)

func observations() -> Array:
    return _observations.duplicate(true)

func can_handoff_real_ui() -> bool:
    return false

func can_connect_a8v_timer() -> bool:
    return false
