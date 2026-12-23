extends RefCounted

# A9M: source order CARD CREATION -> GCard insertion -> synchronous list event
# -> latest form / equipment HP preview -> SAME Dictionary's m_NowHp field.
# Strictly isolated; this is NOT a production GCard or bound player.
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Bus = preload("res://scripts/original_brain/original_event_dispatcher.gd")
const Buff = preload("res://scripts/original_brain/original_card_form_buff_rehearsal_stage26.gd")
const C_PATH: String = "res://legacy_ui/original_brain/A9M_CARD_REWARD_HANDOFF_SOURCE_CONTRACT.json"

var _bus: RefCounted = null
var _preview: RefCounted = Buff.new()
var _record: RefCounted = null
var _stage: String = "CLOSED"
var _staged: Dictionary = {}
var _cards: Array = []
var _forms: Dictionary = {}
var _equipped: Array = []
var _idx: Variant = null
var _journal: Array = []
var _last_preview: Dictionary = {}

func open_isolated(record: RefCounted) -> bool:
    if _stage != "CLOSED" or record == null or record.get_script() != Record:
        return false
    if record.get("m_info") != null or bool(record.call("is_packet_bound")):
        return false
    if not FileAccess.file_exists(C_PATH):
        return false
    var cfg: Variant = JSON.parse_string(FileAccess.get_file_as_string(C_PATH))
    if not (cfg is Dictionary) or cfg.get("stage", "") != "A9M":
        return false
    var boundary: Dictionary = cfg.get("boundaries", {})
    if int(boundary.get("master_blocked", -1)) != 14 or bool(boundary.get("real_player", true)):
        return false
    _record = record
    _bus = Bus.new()
    _stage = "OPEN"
    return true

func subscribe_card_list(callback: Callable) -> int:
    if _stage == "CLOSED" or _bus == null or not callback.is_valid():
        return -1
    return int(_bus.call("add_listener", "Event_CardList_Changed", callback))

func remove_card_list_listener(token: int) -> void:
    if _bus != null:
        _bus.call("remove_listener", "Event_CardList_Changed", token)

func supply_isolated_environment(forms: Dictionary, equipped: Array, idx: Variant = null) -> bool:
    if _stage != "OPEN" and _stage != "STAGED" and _stage != "EVENT_IN_FLIGHT":
        return false
    if idx != null and typeof(idx) != TYPE_INT:
        return false
    _forms = forms.duplicate(true)
    _equipped = equipped.duplicate(true)
    _idx = idx
    _journal.append({"step": "ISOLATED_ENVIRONMENT_SET", "event_in_flight": _stage == "EVENT_IN_FLIGHT"})
    return true

func decode_source_positional_call(row: Dictionary) -> Dictionary:
    # This is a declared five-argument call into a seven-argument function.
    # Do not silently remap server m_NowHp into CreateCardInfo.m_nowHp.
    var id: int = int(row.get("m_item_id", -1))
    var inst: int = int(row.get("m_item_inst_id", -1))
    var lv: Variant = row.get("m_level", null)
    if lv == null:
        lv = row.get("m_item_level", null)
    var exp: Variant = row.get("m_NowHp", null)
    var slots: Variant = row.get("m_NowDamagedState", null)
    # Lua: 0 is truthy, only nil or false trigger 'or' fallback.
    if typeof(exp) == TYPE_NIL or (typeof(exp) == TYPE_BOOL and exp == false):
        exp = 0
    if typeof(slots) == TYPE_NIL or (typeof(slots) == TYPE_BOOL and slots == false):
        slots = []
    return {"m_card_id": id, "m_card_inst_id": inst, "m_level": lv,
        "m_exp": exp, "m_slots": slots, "m_nowHp": 0,
        "m_nowDamagedState": 0, "m_bt_level": 0,
        "source_args_provided": 5, "source_creator_parameters": 7}

func stage_source_reward_card(row: Dictionary) -> Dictionary:
    if _stage != "OPEN" or _record == null or _record.get("m_info") != null:
        return {"ok": false, "reason": "ISOLATION_NOT_READY"}
    if int(row.get("m_type", -1)) != 0:
        return {"ok": false, "reason": "NOT_A_CARD_REWARD"}
    var derived: Dictionary = decode_source_positional_call(row)
    var id: int = int(derived["m_card_id"])
    var inst: int = int(derived["m_card_inst_id"])
    var lv: Variant = derived["m_level"]
    if inst <= 0 or not (lv is int or lv is float) or int(lv) < 1:
        return {"ok": false, "reason": "INVALID_SOURCE_CARD_INSTANCE_OR_LEVEL"}
    if (_preview.call("get_source_fixture", id) as Dictionary).is_empty():
        return {"ok": false, "reason": "SOURCE_CARD_NOT_IN_SHA_VERIFIED_FIXTURE"}
    # Source has a positional mismatch. Any numeric damaged-state (even 0)
    # becomes scalar m_slots because 0 is truthy in Lua. Fail closed.
    if not (derived["m_slots"] is Array):
        return {"ok": false, "reason": "SOURCE_POSITIONAL_M_SLOTS_NOT_ARRAY",
            "decoded": derived.duplicate(true), "model_writes": 0}
    _staged = derived
    _stage = "STAGED"
    _journal.append({"step": "SOURCE_CreateCardInfo_5_TO_7_ARG_MAPPING",
        "exp_from_packet_now_hp": row.has("m_NowHp"),
        "now_hp_lowercase": 0, "uppercase_now_hp_present": false})
    return {"ok": true, "phase": _stage, "mapping": derived.duplicate(true), "real_model_written": false}

func card_alias(inst_id: int) -> Dictionary:
    if _stage == "CLOSED":
        return {}
    for row in _cards:
        if int(row.get("m_card_inst_id", -1)) == inst_id:
            # Intentional same dictionary, not .duplicate(): source GetCardByInstId
            # returns the record already stored in m_cards.
            return row
    return {}

func perform_isolated_source_order() -> Dictionary:
    if _stage != "STAGED" or _record == null or _record.get("m_info") != null:
        return {"ok": false, "reason": "WRONG_STAGE_OR_BOUND_RECORD"}
    var id: int = int(_staged["m_card_id"])
    var inst: int = int(_staged["m_card_inst_id"])
    if not card_alias(inst).is_empty():
        return {"ok": false, "reason": "DUPLICATE_INSTANCE_NOT_SAFE"}
    var fixture: Dictionary = _preview.call("get_source_fixture", id)
    if fixture.is_empty():
        return {"ok": false, "reason": "LOST_SOURCE_FIXTURE"}
    # SCCard.FillInfo happens inside CreateCardInfo before AddCard event.
    var shared: Dictionary = _staged
    shared["hp"] = float(fixture.get("base_hp", 0)) + float(shared["m_level"]) * float(fixture.get("hp_grow", 0))
    shared["name"] = str(fixture.get("name", ""))
    _cards.append(shared)
    _stage = "EVENT_IN_FLIGHT"
    _journal.append({"step": "ORIGINAL_GCard_AddCard_INSERT", "m_NowHp_exists": shared.has("m_NowHp"),
        "source_created_m_nowHp": shared["m_nowHp"]})
    _bus.call("dispatch_event", "Event_CardList_Changed")
    # Lua source reads form/equipment AFTER synchronous listener return.
    _journal.append({"step": "ORIGINAL_GCard_Event_CardList_Changed_RETURNED"})
    if int(shared.get("m_card_inst_id", -1)) != inst or int(shared.get("m_card_id", -1)) != id:
        _stage = "POST_EVENT_UNSAFE"
        return {"ok": false, "reason": "CALLBACK_MUTATED_IDENTITY_POST_EVENT",
            "isolated_insert_occurred": true, "callbacks_rollback_unproven": true}
    var view: Dictionary = _preview.call("preview_source_card_hp", id, inst,
        int(shared["m_level"]), _equipped, _forms, _idx)
    _last_preview = view.duplicate(true)
    if not bool(view.get("ok", false)):
        _stage = "POST_EVENT_UNSAFE"
        return {"ok": false, "reason": "SOURCE_BUFF_NOT_SAFE_AFTER_CALLBACK",
            "inner": str(view.get("reason", "")), "isolated_insert_occurred": true,
            "callbacks_rollback_unproven": true}
    # SCMaster.GainItem writes uppercase AFTER the list event, to the same
    # table returned by SCCard.CreateCardInfo. Lowercase m_nowHp remains 0.
    shared["m_NowHp"] = int(view["source_reward_m_NowHp_preview"])
    _stage = "ISOLATED_HP_WRITTEN_REAL_COMMIT_BLOCKED"
    _journal.append({"step": "ORIGINAL_GainItem_UPPERCASE_HP_WRITE_AFTER_EVENT",
        "value": shared["m_NowHp"], "real_player_written": false})
    return {"ok": true, "phase": _stage, "source_hp": shared["m_NowHp"],
        "single_instance_alias": true, "real_hp_written": false,
        "real_coroutine_complete": false, "master_blocked": 14}

func status() -> Dictionary:
    return {"phase": _stage, "isolated_cards": _cards.size(),
        "real_player_bound": false, "real_card_write": false,
        "real_reward_complete": false, "callback_rollback": "UNPROVEN", "master_blocked": 14}

func journal() -> Array:
    return _journal.duplicate(true)

func close_isolated() -> void:
    _record = null
    _bus = null
    _cards.clear()
    _staged.clear()
    _forms.clear()
    _equipped.clear()
    _journal.clear()
    _last_preview.clear()
    _stage = "CLOSED"

func can_bind_real_player() -> bool:
    return false
