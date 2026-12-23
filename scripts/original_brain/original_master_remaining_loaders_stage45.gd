extends RefCounted

# Private decoded projections. No global model, actual timer, real task tip or UI.
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Bus = preload("res://scripts/original_brain/original_event_dispatcher.gd")
const CONTRACT = "res://legacy_ui/original_brain/A10E_REMAINING_ONLOADED_SOURCE_CONTRACT.json"
const ORDER = ["SCFightStar", "SCTask", "SCActive"]
var _record: RefCounted
var _bus: RefCounted
var _wire: Dictionary = {}
var _models: Dictionary = {}
var _counts: Dictionary = {}
var _parsed: Dictionary = {}
var _phase: String = "UNCONFIGURED"
var _next: int = 0
var _tip_remaining_ms: int = -1
var _tip_trace: Array = []
var last_error: String = "UNCONFIGURED"

func _fail(reason: String) -> bool:
    last_error = reason
    return false

func _bounded(v: Variant, lo: int, hi: int) -> bool:
    return typeof(v) == TYPE_INT and int(v) >= lo and int(v) <= hi

func _bytes(v: Variant, limit: int) -> bool:
    if not (v is Array) or v.size() > limit: return false
    for b in v:
        if not _bounded(b, 0, 255): return false
    return true

func _live() -> bool:
    return _record != null and _record.get("m_info") == null and not _record.call("is_packet_bound")

func _split(v: Variant, delimiter: String) -> Array:
    # Original Splitby uses a nonempty capture, not a CSV parser.
    if v == null: return []
    return Array(str(v).split(delimiter, false))

func _numbers(parts: Array) -> bool:
    # Explicit integer-only decoded fixture domain; malformed or floating source strings blocked.
    for p in parts:
        if not str(p).strip_edges().is_valid_int(): return false
    return true

func _num(v: Variant) -> int:
    return str(v).strip_edges().to_int()

func _parse_active(id: int, raw: String) -> Dictionary:
    if id == 1:
        var a: Array = _split(raw, ",")
        if a.size() != 27 or not _numbers(a): return {"ok": false}
        var items: Array = []
        for i in range(6): items.append(a.slice(i * 4, i * 4 + 4))
        return {"ok": true, "detail": {"m_items": items, "m_leftwater": _num(a[24]), "m_roll_cost": _num(a[25]), "m_refresh_cost": _num(a[26])}}
    if id == 3:
        var groups: Array = _split(raw, ";")
        if groups.is_empty() or groups.size() % 2 != 1: return {"ok": false}
        var h: Array = _split(groups[0], ",")
        if h.size() != 3 or not _numbers(h): return {"ok": false}
        var entries: Array = []
        for i in range(1, groups.size(), 2):
            var card: Array = _split(groups[i], ",")
            var chip: Array = _split(groups[i + 1], ",")
            if card.size() < 3 or (card.size() - 3) % 2 != 0 or chip.size() % 2 != 0 or not _numbers(card.slice(1)) or not _numbers(chip): return {"ok": false}
            var cards: Array = []
            var chips: Array = []
            for j in range(3, card.size(), 2): cards.append({"itemid": _num(card[j]), "state": _num(card[j + 1])})
            for j in range(0, chip.size(), 2): chips.append({"itemid": _num(chip[j]), "quantity": _num(chip[j + 1])})
            entries.append({"content": card[0], "targetid": _num(card[1]), "taken": _num(card[2]), "cardlist": cards, "chiplist": chips})
        return {"ok": true, "detail": {"m_lefttime": _num(h[0]), "m_refreshcost": _num(h[1]), "m_rollcost": _num(h[2]), "m_activedata": entries}}
    if id in [4, 5]:
        var groups: Array = _split(raw, ";")
        if groups.size() < 2 or groups.size() > 3 or not _numbers(groups.slice(0, 2)): return {"ok": false}
        var field: String = "consumed" if id == 4 else "charged"
        var rewards: Array = []
        var reward_parts: Array = _split(groups[2] if groups.size() == 3 else null, "|")
        for reward in reward_parts:
            var r: Array = _split(reward, "&")
            if r.size() < 4 or r.size() > 5 or not _numbers(r.slice(0, 4)): return {"ok": false}
            var items: Array = []
            for item in _split(r[4] if r.size() == 5 else null, "#"):
                var p: Array = _split(item, ",")
                if p.size() != 3 or not _numbers(p): return {"ok": false}
                items.append({"id": _num(p[0]), "level": _num(p[1]), "quantity": _num(p[2])})
            var row: Dictionary = {"rewarded": _num(r[0]), "gold": _num(r[2]), "money": _num(r[3]), "items": items}
            row[field] = _num(r[1])
            rewards.append(row)
        var detail: Dictionary = {"lefttime": _num(groups[1]), "rewards": rewards}
        detail[field] = _num(groups[0])
        return {"ok": true, "detail": detail}
    # Unrecognized activity is not interpreted or deleted by original ParseActiveData.
    return {"ok": true}

func configure_fixture(record: RefCounted, data: Dictionary) -> bool:
    if _phase != "UNCONFIGURED" or record == null or record.get_script() != Record or record.call("is_packet_bound") or record.get("m_info") != null: return _fail("NOT_PRIVATE_UNBOUND_RECORD")
    var c: Variant = JSON.parse_string(FileAccess.get_file_as_string(CONTRACT))
    if not (c is Dictionary) or c.get("stage") != "A10E" or int(c.get("config_n", 0)) != 62 or int(c.get("dense_reward_prefix", -1)) != 30: return _fail("SOURCE_CONTRACT_BAD")
    var counts: Dictionary = c.get("scene_counts", {})
    if counts.size() != 62: return _fail("SCENE_COUNT_BAD")
    for first in [0, 200]:
        var total: int = 0
        for i in range(31):
            var n: int = int(counts.get(str(first + i), 0))
            if n <= 0: return _fail("SCENE_FIGHT_COUNT_BAD")
            total += n
        if total != 382: return _fail("SCENE_TOTAL_BAD")
    if data.size() != 7: return _fail("BAD_FIXTURE_SHAPE")
    for k in ["m_copy_map_stars", "m_level2_copy_map_stars"]:
        if not _bytes(data.get(k), 96): return _fail("BAD_STAR_BYTES")
    for k in ["m_copy_map_rewards_taken_flags", "m_level2_copy_map_rewards_taken_flags"]:
        if not _bytes(data.get(k), 4): return _fail("BAD_REWARD_BYTES")
    var country: Variant = data.get("m_country_fight_map_stars")
    if not (country is Dictionary) or not (country.get("m_country_map_stars") is Array): return _fail("BAD_COUNTRY_SHAPE")
    for row in country["m_country_map_stars"]:
        if not (row is Dictionary) or not _bounded(row.get("m_scene_id"), 0, 4294967295) or not _bytes(row.get("m_country_one_map_stars"), 65535): return _fail("BAD_COUNTRY_ROW")
    if not (data.get("m_tasks") is Array) or not (data.get("m_activities") is Array): return _fail("BAD_TASK_ACTIVITY_ARRAY")
    for row in data["m_tasks"]:
        if not (row is Dictionary) or not _bounded(row.get("m_task_id"), 0, 255) or not _bounded(row.get("m_ongoing_step"), 0, 255): return _fail("BAD_TASK_ROW")
    var parsed: Dictionary = {}
    for i in range(data["m_activities"].size()):
        var row: Variant = data["m_activities"][i]
        if not (row is Dictionary) or not _bounded(row.get("m_activity_id"), 0, 4294967295) or typeof(row.get("m_activity_data")) != TYPE_STRING: return _fail("BAD_ACTIVITY_ROW")
        var p: Dictionary = _parse_active(int(row["m_activity_id"]), row["m_activity_data"])
        if not p.get("ok", false): return _fail("BAD_ACTIVITY_FORMAT_" + str(row["m_activity_id"]))
        if p.has("detail"): parsed[i] = p["detail"]
    _counts = counts.duplicate(true)
    _parsed = parsed
    _wire = data.duplicate(true)
    _record = record
    _bus = Bus.new()
    _phase = "PREPARED_FIXTURE"
    last_error = ""
    return true

func fixture_dispatcher() -> RefCounted:
    return _bus

func _load_stars() -> void:
    var stars: Dictionary = {}
    var takens: Dictionary = {}
    for row in _wire["m_country_fight_map_stars"]["m_country_map_stars"]:
        var sid: int = int(row["m_scene_id"])
        var bytes: Array = row["m_country_one_map_stars"]
        for j in range(bytes.size()):
            if not stars.has(sid): stars[sid] = {}
            stars[sid][j] = bytes[j]
    for first in [0, 200]:
        var packed: Array = _wire["m_copy_map_stars" if first == 0 else "m_level2_copy_map_stars"]
        var flags: Array = _wire["m_copy_map_rewards_taken_flags" if first == 0 else "m_level2_copy_map_rewards_taken_flags"]
        var pos: int = 0
        for scene in range(first, first + 31):
            # Original overwrites whole normal/level2 scene table even if country key collided.
            var values: Dictionary = {}
            for j in range(int(_counts[str(scene)])):
                var ix: int = pos >> 2
                if ix < packed.size(): values[j] = (int(packed[ix]) >> (2 * (pos % 4))) & 3
                pos += 1
            stars[scene] = values
            var bit: int = scene - first
            if (bit >> 3) < flags.size(): takens[scene] = (int(flags[bit >> 3]) >> (bit % 8)) & 1
    _models["SCFightStar"] = {"m_stars": stars, "m_takens": takens}

func load_next(model: String) -> bool:
    if _phase != "PREPARED_FIXTURE" or not _live() or _next >= ORDER.size() or ORDER[_next] != model: return _fail("ORDER_REPLAY_OR_REAL_RECORD_BLOCKED")
    _phase = "RUNNING_FIXTURE"
    var event_name: String = ""
    match model:
        "SCFightStar":
            _load_stars()
            event_name = "Event_FightStar_Changed"
        "SCTask":
            _models[model] = {"m_tasks": _wire["m_tasks"], "taskAddTable": [], "isFirst": false}
            event_name = "Event_TaskList_Changed"
        "SCActive":
            var rows: Array = _wire["m_activities"]
            for i in _parsed: rows[i]["m_activity_detail"] = _parsed[i]
            _models[model] = {"m_activities": rows}
            event_name = "Event_ActiveList_Changed"
    if not _bus.call("dispatch_event", event_name) or not _live():
        _phase = "PARTIAL_FAILURE_NO_RETRY"
        return _fail("DISPATCH_OR_RECORD_CHANGED")
    if model == "SCTask":
        # OnLoaded dispatch first; StartCoroutine starts FirstShowTip, then yields 1.5s.
        _tip_trace.append(["StartCoroutine", "FirstShowTip", "FirstShowTip"])
        _tip_trace.append(["WaitForSeconds", 1.5])
        _tip_remaining_ms = 1500
    _next += 1
    _phase = "COMPLETE_FIXTURE" if _next == ORDER.size() else "PREPARED_FIXTURE"
    last_error = ""
    return true

func stage_task_tip_fixture(row: Dictionary) -> bool:
    # Explicit fixture of entries produced by the unported task/UI query chain.
    # No claim to implement CheckInPool/GetCurTasks or live task eligibility.
    if not _live() or not _models.has("SCTask") or not (_phase in ["RUNNING_FIXTURE", "PREPARED_FIXTURE", "COMPLETE_FIXTURE"]) or _models["SCTask"]["isFirst"] or not _bounded(row.get("m_state"), 0, 255): return _fail("TASK_TIP_STAGE_BLOCKED")
    _models["SCTask"]["taskAddTable"].append(row.duplicate(true))
    return true

func advance_task_tip_ms(ms: int) -> bool:
    if not _live() or not (_phase in ["PREPARED_FIXTURE", "COMPLETE_FIXTURE"]) or _tip_remaining_ms < 0 or ms < 0: return _fail("TASK_TIP_ADVANCE_BLOCKED")
    _tip_remaining_ms = maxi(0, _tip_remaining_ms - ms)
    if _tip_remaining_ms > 0: return true
    var task: Dictionary = _models["SCTask"]
    var total: int = 0
    for row in task["taskAddTable"]:
        if int(row["m_state"]) == 1:
            total += 1
            if total > 3: break
            _tip_trace.append(["ShowTaskTip", row.duplicate(true)])
    task["taskAddTable"] = []
    task["isFirst"] = true
    _tip_remaining_ms = -1
    return true

func snapshot(model: String) -> Dictionary:
    return (_models.get(model, {}) as Dictionary).duplicate(true)

func status() -> Dictionary:
    return {"phase": _phase, "completed": _next, "tip_remaining_ms": _tip_remaining_ms, "tip_trace": _tip_trace.duplicate(true), "activation_allowed": false, "master_blocked": 14, "last_error": last_error}

func close_fixture() -> void:
    if _phase == "RUNNING_FIXTURE": return
    _record = null
    _bus = null
    _wire.clear()
    _models.clear()
    _parsed.clear()
    _counts.clear()
    _tip_trace.clear()
    _tip_remaining_ms = -1
    _phase = "CLOSED"

func is_master_component_activated() -> bool:
    return false
