extends SceneTree

const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Port = preload("res://scripts/original_brain/original_reward_coroutine_completion_rehearsal_stage25.gd")
const Fence = preload("res://scripts/original_brain/original_reward_completion_safety_gate_stage25.gd")
const SOURCE = "res://legacy_ui/original_brain/A9K_REWARD_COROUTINE_CAUSAL_SOURCE_CONTRACT.json"
const A8Q = "res://legacy_ui/original_brain/A8Q_CROSS_MODEL_CONTRACT.json"
const A9J = "res://legacy_ui/original_brain/A9J_REWARD_MODEL_MUTATION_SOURCE_CONTRACT.json"
var _port: RefCounted = null
var _card_observed: Array = []
var _item_observed: Array = []
var _fabao_observed: Array = []
var _item_id: int = -1

func _ok(v: bool, label: String) -> bool:
    if v:
        return true
    push_error("A9K_REWARD_COROUTINE_COMPLETION_SMOKE_FAILED " + label)
    print("A9K_REWARD_COROUTINE_COMPLETION_SMOKE_FAILED " + label)
    quit(1)
    return false

func _indexed(raw: Array) -> Dictionary:
    var result: Dictionary = {}
    for v in raw:
        if typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT:
            var id: int = int(v)
            if id > 0 and float(id) == float(v):
                result[id] = true
        elif v is String and v.is_valid_int():
            var id: int = int(v)
            if id > 0:
                result[id] = true
    return result

func _item_event(_payload: Variant) -> void:
    _item_observed.append(int(_port.call("model_snapshot")["items"].size()))

func _card_event(_payload: Variant) -> void:
    var snap: Dictionary = _port.call("model_snapshot")
    var cards: Array = snap.get("cards", [])
    _card_observed.append({"inserted": cards.size(),
        "has_derived_hp_at_event": cards.size() > 0 and (cards[0] as Dictionary).has("m_NowHp")})

func _fabao_event(payload: Variant) -> void:
    var snap: Dictionary = _port.call("model_snapshot")
    var found: Array = snap.get("fabaos", [])
    _fabao_observed.append({"inst_id": int(payload), "host": int(found[0].get("m_host", -1000)) if found.size() > 0 else -1000})

func _reward(t: int, id: int, n: int, level: int = 1) -> Dictionary:
    return {"m_type": t, "m_item_id": id, "m_item_inst_id": n, "m_level": level}

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var c: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
    var a: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(A8Q))
    var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(A9J))
    if not _ok(str(c.get("stage", "")) == "A9K" and int(c.get("expected_prev_formal_file_count", -1)) == 104 and bool(c["original_quarantine_constraints"]["source_pairs_iteration_order_not_guaranteed"]), "SOURCE_AND_PROTECTED_BASELINE"): return
    var card_ids: Dictionary = _indexed(a["tables"]["Cards"]["ids"])
    var fabao_ids: Dictionary = _indexed(a["tables"]["Fabaos"]["ids"])
    if not _ok(card_ids.size() == 2461 and fabao_ids.size() == 2106, "A9J1_INTEGER_ID_INDEX_NORMALIZATION"): return
    var card_id: int = -1
    var fabao_id: int = -1
    for key in j["image_lib_index_map"]["ImageLib"].keys():
        if card_ids.has(int(key)):
            card_id = int(key)
            break
    for key in j["image_lib_index_map"]["ImageLib2"].keys():
        if fabao_ids.has(int(key)):
            fabao_id = int(key)
            break
    var chip_id: int = -1
    for key in a["tables"]["Items"]["item_type_by_id"].keys():
        var kind: int = int(a["tables"]["Items"]["item_type_by_id"][key])
        if kind == 4 and chip_id == -1:
            chip_id = int(key)
        if kind != 4 and kind != 17 and _item_id == -1:
            _item_id = int(key)
    var recipe_id: int = int(j["recipe_fixture_from_original"]["recipe_id"])
    if not _ok(card_id > 0 and fabao_id > 0 and chip_id > 0 and _item_id > 0 and recipe_id == 1221111001, "SOURCE_PROVEN_REWARD_FIXTURES"): return

    var record: RefCounted = Record.new()
    _port = Port.new()
    var fence: RefCounted = Fence.new()
    if not _ok(bool(_port.call("open_quarantine", record)), "OPEN_UNBOUND_A8M_ONLY"): return
    _port.call("add_observer", "GItem", "Event_ItemList_Changed", Callable(self, "_item_event"))
    _port.call("add_observer", "GCard", "Event_CardList_Changed", Callable(self, "_card_event"))
    _port.call("add_observer", "GFabao", "Event_FabaoList_Changed", Callable(self, "_fabao_event"))

    var before: Dictionary = _port.call("model_snapshot")
    var bad_resource: Dictionary = {"m_gain_items": [_reward(2, _item_id, 2), _reward(2, 1100000002, 4)]}
    var rejected: Dictionary = _port.call("accept_buy_reply", 1, bad_resource)
    if not _ok(not bool(rejected.get("ok", false)) and str(rejected.get("reason", "")) == "MODEL_NOT_PORTED_QUARANTINE" and before == _port.call("model_snapshot"), "FULL_BATCH_PREFLIGHT_NO_HALF_WRITES"): return
    var bad_recipe: Dictionary = {"m_gain_items": [_reward(2, _item_id, 2), _reward(3, 1, 1)]}
    rejected = _port.call("accept_buy_reply", 1, bad_recipe)
    if not _ok(not bool(rejected.get("ok", false)) and str(rejected.get("reason", "")) == "RECIPE_CONFIG_NOT_SOURCE_VERIFIED" and before == _port.call("model_snapshot"), "SOURCE_RECIPE_ONLY"): return

    var valid_packet: Dictionary = {"m_gain_items": [
        _reward(2, _item_id, 0), _reward(2, chip_id, 0),
        _reward(0, card_id, 901), _reward(1, fabao_id, 902),
        _reward(3, recipe_id, 0)]}
    var receipt: Dictionary = _port.call("accept_buy_reply", 1, valid_packet)
    if not _ok(bool(receipt.get("ok", false)) and not bool(receipt.get("real_coroutine_started", true)) and before == _port.call("model_snapshot"), "ACK_NOT_MODEL_WRITE_NOT_COROUTINE"): return
    if not _ok(not bool(_port.call("accept_buy_reply", 1, valid_packet).get("ok", false)), "REPEATED_REPLY_NOT_REAPPLIED"): return
    if not _ok(not bool(_port.call("start_chosen_isolated_order", [0, 0, 2, 3, 4])) and not bool(_port.call("start_chosen_isolated_order", [0, 1, 2, 3])), "NO_BAD_PAIRS_SCHEDULE"): return
    if not _ok(bool(_port.call("start_chosen_isolated_order", [0, 1, 2, 3, 4])), "EXPLICIT_TEST_ORDER_NOT_ORIGINAL_PAIRS_ASSERTION"): return
    var progress: Array = []
    for i in range(5):
        var step: Dictionary = _port.call("step_isolated_model")
        if not _ok(bool(step.get("ok", false)) and int(step.get("source_index", -1)) == i and not bool(step.get("real_award", true)), "ISOLATED_REWARD_STEP_" + str(i)): return
        progress.append(step)
    var snap: Dictionary = _port.call("model_snapshot")
    if not _ok(snap["items"].size() == 1 and int(snap["items"][0]["m_quantity"]) == 1 and snap["chips"].size() == 1 and int(snap["chips"][0]["m_quantity"]) == 0, "LUA_ZERO_MODEL_SPECIFIC_QUANTITY"): return
    if not _ok(snap["cards"].size() == 1 and snap["fabaos"].size() == 1 and snap["recipes"].size() == 1, "FIVE_ISOLATED_SOURCE_MODELS_WRITTEN"): return
    if not _ok(_card_observed.size() == 1 and int(_card_observed[0]["inserted"]) == 1 and not bool(_card_observed[0]["has_derived_hp_at_event"]) and not (snap["cards"][0] as Dictionary).has("m_NowHp"), "CARD_INSERT_EVENT_BEFORE_SOURCE_DERIVED_HP"): return
    if not _ok(_fabao_observed.size() == 1 and int(_fabao_observed[0]["inst_id"]) == 902 and int(_fabao_observed[0]["host"]) == -1 and _item_observed == [1], "ORIGINAL_ISOLATED_EVENT_OBSERVATIONS"): return
    var deps: Dictionary = _port.call("inspect_card_hp_dependency")
    if not _ok(not bool(deps.get("ok", true)) and str(deps.get("reason", "")) == "SOURCE_EXTERNAL_FORM_BUFF_DEPENDENCIES_MISSING", "REAL_HP_BUFF_NEVER_FAKED"): return
    var preview: Dictionary = _port.call("preview_hp_formula_only", 100.0, 0.25, 0.2)
    if not _ok(bool(preview.get("ok", false)) and int(preview.get("value", -1)) == 150 and not bool(preview.get("model_written", true)), "HP_FORMULA_PREVIEW_WITHOUT_MODEL_WRITE"): return
    var status: Dictionary = _port.call("status")
    var inspection: Dictionary = fence.call("audit", record, _port)
    if not _ok(status["phase"] == "ISOLATED_MODEL_STEPS_COMPLETE_REAL_COMPLETION_BLOCKED" and int(status["isolated_steps_done"]) == 5 and str(status["original_pairs_order"]) == "UNSPECIFIED", "SOURCE_PAIRS_AND_ISOLATED_COMPLETION_SEPARATE"): return
    if not _ok(bool(inspection.get("ok", false)) and not bool(inspection.get("real_completion_allowed", true)) and inspection["dependency_gaps"].size() >= 5 and not bool(fence.call("can_mark_award_delivered")) and not bool(_port.call("can_complete_real_award")), "NO_REAL_ASYNC_COMPLETION_CLAIM"): return
    if not _ok(not bool(_port.call("step_isolated_model").get("ok", false)) and record.get("m_info") == null and not bool(record.call("is_packet_bound")), "NO_OVERSTEP_OR_PLAYER_ACTIVATION"): return
    _port.call("close_quarantine")
    if not _ok(str(_port.call("status")["phase"]) == "CLOSED" and not bool(_port.call("step_isolated_model").get("ok", false)), "CLOSED_REHEARSAL_IS_INERT"): return
    print("A9K_REWARD_COROUTINE_COMPLETION_SMOKE_PASS source_coroutine=FORENSIC stages=5 card_event_before_hp=PASS currency_preflight=BLOCKED real_completion=BLOCKED master_blocked=14")
    print("A9K_BOUNDARY ISOLATED_CAUSAL_ONLY no_real_coroutine no_real_reward no_real_inventory no_real_hp_form_buff no_real_listeners no_master no_real_player no_GM no_save no_main no_HUD")
    quit(0)
