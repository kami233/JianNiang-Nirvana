extends RefCounted

# Source-bounded A9K: A9I ACK -> A9J isolated model writes -> still NOT a real award.
# Does NOT start a coroutine, play effects, mutate a bound record, send network,
# bind production listeners, write a save, or call any real UI/GM implementation.
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Router = preload("res://scripts/original_brain/original_reward_model_route_gate_stage23.gd")
const Checkpoint = preload("res://scripts/original_brain/original_reward_coroutine_checkpoint_stage23.gd")
const ModelPort = preload("res://scripts/original_brain/original_reward_model_mutation_rehearsal_stage24.gd")
const C_PATH = "res://legacy_ui/original_brain/A9K_REWARD_COROUTINE_CAUSAL_SOURCE_CONTRACT.json"

var _record: RefCounted = null
var _router: RefCounted = Router.new()
var _checkpoint: RefCounted = Checkpoint.new()
var _models: RefCounted = ModelPort.new()
var _c: Dictionary = {}
var _phase: String = "CLOSED"
var _routes: Array = []
var _source_rows: Array = []
var _ordered_indices: Array = []
var _cursor: int = 0
var _journal: Array = []
var _has_card_hp_gap: bool = false
var _has_fabao_gap: bool = false
var _has_external_events_gap: bool = false

func _contract() -> Dictionary:
    if not FileAccess.file_exists(C_PATH):
        return {}
    var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(C_PATH))
    if parsed is Dictionary:
        return parsed
    return {}

func open_quarantine(record: RefCounted) -> bool:
    if _phase != "CLOSED" or record == null or record.get_script() != Record:
        return false
    if record.get("m_info") != null or bool(record.call("is_packet_bound")):
        return false
    _c = _contract()
    if _c.get("stage", "") != "A9K" or int(_c.get("original_quarantine_constraints", {}).get("master_blocked", -1)) != 14:
        return false
    if not bool(_router.call("contract_valid")):
        return false
    if not bool(_checkpoint.call("open_rehearsal", record)):
        return false
    if not bool(_models.call("open_quarantine", record)):
        _checkpoint.call("close_rehearsal")
        return false
    _record = record
    _phase = "READY"
    return true

func add_observer(model: String, event: String, callback: Callable) -> int:
    if _phase == "CLOSED":
        return -1
    return int(_models.call("add_quarantined_observer", model, event, callback))

func _valid_recipe_fixture(id: int) -> bool:
    var source: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A9J_REWARD_MODEL_MUTATION_SOURCE_CONTRACT.json"))
    return id == int(source.get("recipe_fixture_from_original", {}).get("recipe_id", -1))

func accept_buy_reply(token: int, packet: Dictionary) -> Dictionary:
    if _phase != "READY" or _record == null or _record.get("m_info") != null or bool(_record.call("is_packet_bound")):
        return {"ok": false, "reason": "NOT_READY_OR_REAL_PLAYER_FORBIDDEN"}
    # Preflight the ENTIRE isolated batch before a single model write. Original
    # Lua does not guarantee rollback; this additional quarantine gate prevents
    # a knowingly incomplete branch from leaving half of a test batch written.
    var plan: Dictionary = _router.call("plan_reply", packet)
    if not bool(plan.get("ok", false)):
        return plan
    var routes: Array = plan.get("routes", [])
    for i in range(routes.size()):
        var destination: String = str(routes[i].get("destination", ""))
        if not (_c.get("isolated_model_destinations", []) as Array).has(destination):
            return {"ok": false, "reason": "MODEL_NOT_PORTED_QUARANTINE", "source_index": i, "partial_writes": 0}
        if destination == "GRecipe.AddRecipe" and not _valid_recipe_fixture(int(routes[i].get("item_id", -1))):
            return {"ok": false, "reason": "RECIPE_CONFIG_NOT_SOURCE_VERIFIED", "source_index": i, "partial_writes": 0}
    var receipt: Dictionary = _checkpoint.call("receive_confirmed_buy_reply", token, packet)
    if not bool(receipt.get("ok", false)):
        return receipt
    _routes = routes.duplicate(true)
    _source_rows = (packet["m_gain_items"] as Array).duplicate(true)
    _phase = "RECEIPT_STAGED_COROUTINE_UNSTARTED"
    _journal.append({"kind": "SERVER_BUY_REPLY_DECODED", "token": token, "writes": 0})
    _journal.append({"kind": "SOURCE_GainItemBatch_StartCoroutine_INTENT", "executed": false})
    return {"ok": true, "phase": _phase, "source_count": _routes.size(), "real_coroutine_started": false, "real_reward_confirmed": false}

func start_chosen_isolated_order(indices: Array) -> bool:
    if _phase != "RECEIPT_STAGED_COROUTINE_UNSTARTED" or indices.size() != _routes.size():
        return false
    var seen: Dictionary = {}
    for idx in indices:
        if not (typeof(idx) == TYPE_INT or typeof(idx) == TYPE_FLOAT):
            return false
        var n: int = int(idx)
        if float(n) != float(idx) or n < 0 or n >= _routes.size() or seen.has(n):
            return false
        seen[n] = true
    _ordered_indices = indices.duplicate(true)
    _cursor = 0
    _phase = "ISOLATED_STEP_REPLAY"
    _journal.append({"kind": "A9K_REHEARSAL_ORDER_CHOSEN", "indices": _ordered_indices.duplicate(true),
        "original_pairs_order": "UNSPECIFIED", "real_coroutine_started": false})
    _journal.append({"kind": "ORIGINAL_SOUND_EFFECT_INTENT", "executed": false, "reason": "BuyTimedShopGoods"})
    return true

func step_isolated_model() -> Dictionary:
    if _phase != "ISOLATED_STEP_REPLAY" or _cursor >= _ordered_indices.size():
        return {"ok": false, "reason": "NO_ISOLATED_STEP"}
    if _record == null or _record.get("m_info") != null or bool(_record.call("is_packet_bound")):
        return {"ok": false, "reason": "RECORD_ALREADY_BOUND"}
    var idx: int = int(_ordered_indices[_cursor])
    var route: Dictionary = _routes[idx]
    var row: Dictionary = _source_rows[idx]
    var dest: String = str(route["destination"])
    var item_id: int = int(row["m_item_id"])
    var quantity: int = int(route.get("quantity_interpreted", -1))
    var ok: bool = false
    match dest:
        "GItem.AddItem":
            ok = bool(_models.call("rehearse_item_add", item_id, quantity))
        "GChip.AddChip":
            ok = bool(_models.call("rehearse_chip_add", item_id, quantity))
        "GCard.AddCard":
            ok = bool(_models.call("rehearse_card_add", item_id, int(row["m_item_inst_id"]), 0))
            if ok:
                _has_card_hp_gap = true
                _journal.append({"kind": "CARD_AFTER_INSERT_DERIVED_HP_PENDING", "source_index": idx,
                    "source_case_fields": ["m_nowHp", "m_NowHp"], "real_buff_evaluated": false,
                    "before_real_GCard_GetExternBuffListWithForm": true})
        "GFabao.AddFabao":
            ok = bool(_models.call("rehearse_fabao_add", {"m_fabao_id": item_id,
                "m_fabao_inst_id": int(row["m_item_inst_id"]), "m_host": 111}, 0))
            if ok:
                _has_fabao_gap = true
                _journal.append({"kind": "FABAO_INFO_ORIGINAL_FILL_AND_ENCHANT_PENDING", "source_index": idx,
                    "real_CreateFabaoInfo": false, "external_book_model": false})
        "GRecipe.AddRecipe":
            ok = bool(_models.call("rehearse_verified_recipe_add", item_id))
    if not ok:
        return {"ok": false, "reason": "ISOLATED_MODEL_STEP_FAILED", "source_index": idx, "phase": _phase}
    _has_external_events_gap = true
    _journal.append({"kind": "A9J_ISOLATED_MODEL_STEP_OBSERVED", "source_index": idx,
        "destination": dest, "real_model_written": false, "callback_rollback_unproven": true})
    _cursor += 1
    if _cursor == _ordered_indices.size():
        _phase = "ISOLATED_MODEL_STEPS_COMPLETE_REAL_COMPLETION_BLOCKED"
        _journal.append({"kind": "ORIGINAL_ForGainItem_LOOP_EXIT_REHEARSED", "reason": "BuyTimedShopGoods",
            "real_coroutine_finished": false, "real_award_persisted": false})
    return {"ok": true, "source_index": idx, "destination": dest, "phase": _phase, "real_award": false}

func inspect_card_hp_dependency() -> Dictionary:
    return {"ok": false, "reason": "SOURCE_EXTERNAL_FORM_BUFF_DEPENDENCIES_MISSING",
        "before_card_event": "GCard.AddCard", "after_card_event": "GCard.GetExternBuffListWithForm",
        "required_source": _c.get("card_derived_external", []),
        "formula": _c.get("card_hp_formula", ""), "cannot_update_real_card": true}

func preview_hp_formula_only(base_hp: float, hp_max: float, relation: float) -> Dictionary:
    if base_hp < 0 or not is_finite(base_hp) or not is_finite(hp_max) or not is_finite(relation):
        return {"ok": false}
    # math.modf(x) as used in source returns integer part toward zero.
    return {"ok": true, "source_formula_only": true, "value": int(base_hp * (1.0 + hp_max) * (1.0 + relation)),
        "model_written": false, "real_buff_known": false}

func model_snapshot() -> Dictionary:
    return _models.call("snapshot")

func model_journal() -> Array:
    return _models.call("journal")

func status() -> Dictionary:
    return {"phase": _phase, "isolated_steps_done": _cursor, "isolated_steps_total": _routes.size(),
        "original_pairs_order": "UNSPECIFIED", "source_receipt_ack": _routes.size() > 0,
        "real_coroutine_started": false, "real_reward_confirmed": false, "persisted": false,
        "card_hp_pending": _has_card_hp_gap, "fabao_fill_pending": _has_fabao_gap,
        "callbacks_unproven": _has_external_events_gap, "master_blocked": 14}

func journal() -> Array:
    return _journal.duplicate(true)

func can_complete_real_award() -> bool:
    return false

func can_start_real_coroutine() -> bool:
    return false

func close_quarantine() -> void:
    _models.call("close_quarantine")
    _checkpoint.call("close_rehearsal")
    _record = null
    _phase = "CLOSED"
    _routes.clear()
    _source_rows.clear()
    _ordered_indices.clear()
    _cursor = 0
