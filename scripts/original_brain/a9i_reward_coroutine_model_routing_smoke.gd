extends SceneTree

const RecordScript = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const RouteScript = preload("res://scripts/original_brain/original_reward_model_route_gate_stage23.gd")
const CheckpointScript = preload("res://scripts/original_brain/original_reward_coroutine_checkpoint_stage23.gd")
const HReplyScript = preload("res://scripts/original_brain/original_timed_shop_reply_rehearsal_stage22.gd")

func _ok(v: bool, label: String) -> bool:
    if v:
        return true
    push_error("A9I_REWARD_COROUTINE_SMOKE_FAILED " + label)
    print("A9I_REWARD_COROUTINE_SMOKE_FAILED " + label)
    quit(1)
    return false

func _reward(t: int, id: int, n: int = 1, level: int = 1) -> Dictionary:
    return {"m_type": t, "m_item_id": id, "m_item_inst_id": n, "m_level": level}

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var gate: RefCounted = RouteScript.new()
    if not _ok(bool(gate.call("contract_valid")), "SOURCE_AND_A8Q_CONFIG_READY"): return
    var cfg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A8Q_CROSS_MODEL_CONTRACT.json"))
    var tabs: Dictionary = cfg["tables"]
    var card_id: int = int(tabs["Cards"]["ids"][0])
    var fabao_id: int = int(tabs["Fabaos"]["ids"][0])
    var item_id: int = -1
    var chip_id: int = -1
    for raw_id in tabs["Items"]["ids"]:
        var id: int = int(raw_id)
        var code: int = int(tabs["Items"]["item_type_by_id"].get(str(id), -1))
        if code == 4 and chip_id == -1: chip_id = id
        elif code != 4 and code != 17 and item_id == -1: item_id = id
    if not _ok(item_id >= 0 and chip_id >= 0 and not tabs["Items"]["item_type_by_id"].values().has(17), "A8Q_ITEM_CLASS_VARIANTS_AND_NO_TYPE17"): return
    var packet: Dictionary = {"m_gain_items": [
        _reward(0, card_id, 901), _reward(1, fabao_id, 902),
        _reward(2, item_id, 0), _reward(2, chip_id, 0),
        _reward(2, 1100000002, 0), _reward(2, 1200000003, 4),
        _reward(2, 1300000001, 3), _reward(2, 1000000004, 2),
        _reward(3, 1, 0)]}
    var plan: Dictionary = gate.call("plan_reply", packet)
    if not _ok(bool(plan.get("ok", false)) and int(plan["source_reply_count"]) == 9, "ALL_FOUR_SOURCE_TYPES_ROUTE"): return
    var routes: Array = plan["routes"]
    var destinations: Array = []
    for route in routes: destinations.append(route["destination"])
    if not _ok(destinations == ["GCard.AddCard", "GFabao.AddFabao", "GItem.AddItem", "GChip.AddChip", "GBaseInfo.AddGold", "GBaseInfo.AddMoney", "GBaseInfo.AddReputation", "GBaseInfo.AddEnergy", "GRecipe.AddRecipe"], "SOURCE_MODEL_DISPATCH"): return
    if not _ok(int(routes[2]["quantity_interpreted"]) == 1 and int(routes[3]["quantity_interpreted"]) == 0 and int(routes[4]["quantity_interpreted"]) == 0, "LUA_ZERO_SEMANTICS_PER_MODEL"): return
    if not _ok(int(routes[5]["quantity_interpreted"]) == 12 and str(plan["source_iteration_order"]) == "UNSPECIFIED_LUA_PAIRS", "CURRENCY_MULTIPLIER_AND_PAIRS_ORDER"): return
    if not _ok(not bool(plan["inventory_granted"]) and not bool(plan["coroutine_execution"]), "NO_FAKE_AWARD"): return
    for invalid in [_reward(4, 1), _reward(0, 1), _reward(1, 1), _reward(2, 999999), {"m_type": 2, "m_item_id": 4, "m_item_inst_id": 0, "m_level": 256}]:
        var refused: Dictionary = gate.call("plan_reply", {"m_gain_items": [packet["m_gain_items"][0], invalid]})
        if not _ok(not bool(refused.get("ok", false)) and int(refused.get("partial_grants", 0)) == 0, "BAD_REWARD_REJECT_BEFORE_AWARD"): return
    var record: RefCounted = RecordScript.new()
    var checker: RefCounted = CheckpointScript.new()
    if not _ok(bool(checker.call("open_rehearsal", record)), "RECORD_UNBOUND_ONLY"): return
    var receipt: Dictionary = checker.call("receive_confirmed_buy_reply", 1, packet)
    if not _ok(bool(receipt.get("ok", false)) and not bool(receipt.get("rewards_applied", true)) and not bool(receipt.get("coroutine_started_here", true)), "ACK_NOT_EQUAL_TO_AWARD"): return
    if not _ok(not bool(checker.call("receive_confirmed_buy_reply", 1, packet).get("ok", false)) and not bool(checker.call("rewards_fully_applied")), "DUPLICATE_AND_COMPLETION_DENIED"): return
    if not _ok(not bool(checker.call("can_complete_real_award")) and not bool(gate.call("can_mutate_real_models")) and not bool(gate.call("can_start_real_coroutine")), "PRODUCTION_FENCES"): return
    checker.call("close_rehearsal")
    if not _ok(record.get("m_info") == null and str(checker.call("stage")) == "CLOSED", "NO_REAL_PLAYER_BOUND"): return
    print("A9I_REWARD_COROUTINE_SMOKE_PASS reward_types=4 model_routes=9 zero_semantics=PASS async_award_barrier=PASS invalid_reward_no_partial=PASS master_blocked=14")
    print("A9I_BOUNDARY QUARANTINE_ONLY no_real_coroutine no_reward_grant no_real_inventory no_network no_purchase no_master no_real_player no_GM no_save no_main no_HUD")
    quit(0)
