extends RefCounted

# Four source-derived OnLoaded subsets; NOT OnActivate/OnDeactivate or Master.
# Only a private, unbound A8M record and a private A8M dispatcher are allowed.
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Bus = preload("res://scripts/original_brain/original_event_dispatcher.gd")
const ORDER = ["SCFightCounter", "SCMail", "SCBook", "SCBattle"]
var _record: RefCounted
var _bus: RefCounted
var _wire: Dictionary = {}
var _models: Dictionary = {}
var _next: int = 0
var _phase: String = "UNCONFIGURED"
var last_error: String = "UNCONFIGURED"

func _bounded(v: Variant, lo: int, hi: int) -> bool:
    return typeof(v) == TYPE_INT and int(v) >= lo and int(v) <= hi

func _bytes(a: Variant) -> bool:
    if not (a is Array): return false
    for v in a:
        if not _bounded(v, 0, 255): return false
    return true

func _fail(reason: String) -> bool:
    last_error = reason
    return false

func configure_fixture(record: RefCounted, data: Dictionary) -> bool:
    if _phase != "UNCONFIGURED" or record == null or record.get_script() != Record or record.call("is_packet_bound") or record.get("m_info") != null:
        return _fail("NOT_PRIVATE_UNBOUND_RECORD")
    # Explicit narrow projection, not full SSGetMyPlayer decoder or real player.
    if data.size() != 7 or not (data.get("m_counters") is Array) or not (data.get("m_mails") is Array):
        return _fail("BAD_FIXTURE_SHAPE")
    for row in data["m_counters"]:
        if not (row is Dictionary): return _fail("BAD_COUNTER_ROW")
        if not _bounded(row.get("m_scene_id"), -32768, 32767) or not _bounded(row.get("m_fight_idx"), 0, 255) or not _bounded(row.get("m_fight_times"), 0, 255) or not _bounded(row.get("m_reset_times"), 0, 255):
            return _fail("BAD_COUNTER_FIELD")
    for row in data["m_mails"]:
        if not (row is Dictionary): return _fail("BAD_MAIL_ROW")
        if not _bounded(row.get("m_sender_id"), 0, 4294967295) or typeof(row.get("m_content")) != TYPE_STRING:
            return _fail("BAD_MAIL_FIELD")
    for k in ["m_fabao_book", "m_card_book", "m_cardbook_damagestatus"]:
        if not _bytes(data.get(k)): return _fail("BAD_BOOK_BYTES")
    for k in ["m_first_card_id", "m_first_fabao_id"]:
        if not _bounded(data.get(k), 0, 4294967295): return _fail("BAD_BOOK_FIRST_ID")
    _wire = data.duplicate(true)
    _wire["m_fabao_book"] = _lua_table(data["m_fabao_book"])
    _wire["m_card_book"] = _lua_table(data["m_card_book"])
    _record = record
    _bus = Bus.new()
    _phase = "PREPARED_FIXTURE"
    last_error = ""
    return true

func fixture_dispatcher() -> RefCounted:
    return _bus

func _live() -> bool:
    return _record != null and _record.get("m_info") == null and not _record.call("is_packet_bound")

func _emit(event_name: String) -> bool:
    # Original dispatcher receives one args value; undefined globals sceneid/fightid
    # in SCFightCounter.OnLoaded are nil in this explicitly clean fixture.
    return bool(_bus.call("dispatch_event", event_name))

func _lua_table(a: Array) -> Dictionary:
    var d: Dictionary = {}
    for i in range(a.size()): d[i + 1] = a[i]
    return d

func _expand(d: Dictionary, first_index: int) -> Dictionary:
    # SCBook mutates its existing table, so original raw 1-based keys outside
    # the expanded region survive. Read from a separate snapshot, never from
    # the table being overwritten. m_first_fabao_id is NOT used by OnLoaded.
    var a: Dictionary = d.duplicate(true)
    for i in range(a.size()):
        for j in range(8): d[first_index + 8 * i + j] = (int(a[i + 1]) >> j) & 1
    return d

func load_next(model: String) -> bool:
    if _phase != "PREPARED_FIXTURE" or not _live() or _next >= ORDER.size() or model != ORDER[_next]:
        return _fail("ORDER_REPLAY_OR_REAL_RECORD_BLOCKED")
    _phase = "RUNNING_FIXTURE"
    var ok: bool = true
    match model:
        "SCFightCounter":
            var times: Dictionary = {}
            var resets: Dictionary = {}
            for row in _wire["m_counters"]:
                var scene: int = int(row["m_scene_id"])
                var idx: int = int(row["m_fight_idx"])
                if scene in [10001, 10002, 20001]: idx += 1
                if not times.has(scene): times[scene] = {}
                if not resets.has(scene): resets[scene] = {}
                times[scene][idx] = row["m_fight_times"]
                resets[scene][idx] = row["m_reset_times"]
            _models[model] = {"m_counters": times, "m_resetcounters": resets}
            ok = _emit("Event_FightCounter_Changed")
        "SCMail":
            var mails: Array = _wire["m_mails"]
            for row in mails:
                if int(row["m_sender_id"]) in [4294967294, 4294967295]: continue
                var content: String = row["m_content"]
                var comma: int = content.find(",")
                if comma < 0:
                    # Lua string.find returns nil captures: assigning nil erases.
                    row.erase("m_sender_name")
                    row.erase("m_content")
                else:
                    row["m_sender_name"] = content.substr(0, comma)
                    row["m_content"] = content.substr(comma + 1)
            _models[model] = {"m_mails": mails}
            ok = _emit("Event_MailList_Changed")
        "SCBook":
            _models[model] = {"m_fabao_book": _expand(_wire["m_fabao_book"], 1), "m_card_book": _expand(_wire["m_card_book"], int(_wire["m_first_card_id"])), "m_first_card_id": _wire["m_first_card_id"], "m_first_fabao_id": _wire["m_first_fabao_id"], "m_cardbook_damagestatus": _wire["m_cardbook_damagestatus"]}
            ok = _emit("Event_FabaoBook_Changed")
            if ok: ok = _emit("Event_CardBook_Changed")
        "SCBattle":
            _models[model] = {}
            ok = _emit("Event_Battle_Changed")
    if not ok or not _live():
        _phase = "PARTIAL_FAILURE_NO_RETRY"
        return _fail("DISPATCH_OR_RECORD_CHANGED")
    _next += 1
    _phase = "COMPLETE_FIXTURE" if _next == ORDER.size() else "PREPARED_FIXTURE"
    last_error = ""
    return true

func snapshot(model: String) -> Dictionary:
    var data: Dictionary = _models.get(model, {})
    return data.duplicate(true)

func status() -> Dictionary:
    return {"phase": _phase, "completed": _next, "activation_allowed": false, "master_blocked": 14, "last_error": last_error}

func close_fixture() -> void:
    if _phase == "RUNNING_FIXTURE": return
    # No globals or real lifecycle are mounted. External retained private bus
    # references are outside this object's ownership; no source event replay.
    _record = null
    _bus = null
    _models.clear()
    _wire.clear()
    _phase = "CLOSED"

func is_master_component_activated() -> bool:
    return false
