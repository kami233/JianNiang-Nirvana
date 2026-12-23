extends SceneTree

const Port = preload("res://scripts/original_brain/original_reward_model_mutation_rehearsal_stage24.gd")
const Fence = preload("res://scripts/original_brain/original_reward_model_write_fence_stage24.gd")
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const CONTRACT = "res://legacy_ui/original_brain/A9J_REWARD_MODEL_MUTATION_SOURCE_CONTRACT.json"
var _observed: Array = []
var _port: RefCounted = null

func _ok(ok: bool, label: String) -> bool:
    if ok:
        return true
    push_error("A9J_REWARD_MODEL_MUTATION_SMOKE_FAILED " + label)
    print("A9J_REWARD_MODEL_MUTATION_SMOKE_FAILED " + label)
    quit(1)
    return false

# A8Q JSON numeric IDs may materialize as floats on Godot, while the
# original Lua image-library dictionary keys arrive as strings. Normalize
# exact integer IDs before membership checks, as the A9I route gate already does.
# This is fixture-only and never rewrites either source configuration.
func _indexed_source_ids(raw: Array) -> Dictionary:
    var index: Dictionary = {}
    for v in raw:
        if typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT:
            var n: int = int(v)
            if n > 0 and float(n) == float(v):
                index[n] = true
        elif v is String and v.is_valid_int():
            var n: int = int(v)
            if n > 0:
                index[n] = true
    return index

func _watch(payload: Variant, model: String, event: String, id: int) -> void:
    _observed.append({"model": model, "event": event, "payload": payload,
        "seen_quantity": int(_port.call("quantity", model, id))})

func _watch_generic(payload: Variant, model: String, event: String) -> void:
    _observed.append({"model": model, "event": event, "payload": payload})

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var c: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CONTRACT))
    var q: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A8Q_CROSS_MODEL_CONTRACT.json"))
    if not _ok(c.get("stage", "") == "A9J" and int(c["source_image_counts"]["ImageLib"]) == 117 and int(c["source_image_counts"]["ImageLib2"]) == 192, "CONTRACT_AND_ORIGINAL_IMAGE_INDEX"): return
    var item_types: Dictionary = q["tables"]["Items"]["item_type_by_id"]
    var chip_id: int = -1
    var item_id: int = -1
    for k in item_types.keys():
        var t: int = int(item_types[k])
        if t == 4 and chip_id < 0: chip_id = int(k)
        if (t == 7 or t == 11 or t == 15) and item_id < 0: item_id = int(k)
    if not _ok(item_id > 0 and chip_id > 0, "ORIGINAL_ITEM_AND_CHIP_TYPE_FIXTURES"): return
    var original_cards: Dictionary = _indexed_source_ids(q["tables"]["Cards"]["ids"])
    var original_fabaos: Dictionary = _indexed_source_ids(q["tables"]["Fabaos"]["ids"])
    if not _ok(original_cards.size() == 2461 and original_fabaos.size() == 2106, "SOURCE_ID_INDEX_CARD_2461_FABAO_2106"): return
    var card_id: int = -1
    var fabao_id: int = -1
    for key in c["image_lib_index_map"]["ImageLib"].keys():
        if original_cards.has(int(key)):
            card_id = int(key)
            break
    for key in c["image_lib_index_map"]["ImageLib2"].keys():
        if original_fabaos.has(int(key)):
            fabao_id = int(key)
            break
    var recipe_id: int = int(c["recipe_fixture_from_original"]["recipe_id"])
    var target_fabao_id: int = int(c["recipe_fixture_from_original"]["target_fabao_id"])
    print("[A9J1 SOURCE FIXTURES] cards=", original_cards.size(),
        " fabaos=", original_fabaos.size(), " card_id=", card_id,
        " fabao_id=", fabao_id, " recipe_id=", recipe_id,
        " recipe_target=", target_fabao_id)
    if not _ok(card_id > 0, "CARD_IMAGE_LIB_INTERSECTION"): return
    if not _ok(fabao_id > 0, "FABAO_IMAGE_LIB_INTERSECTION"): return
    if not _ok(recipe_id > 0 and original_fabaos.has(target_fabao_id), "RECIPE_TARGET_IN_SOURCE_FABAO_INDEX"): return
    var record: RefCounted = Record.new()
    _port = Port.new()
    var guard: RefCounted = Fence.new()
    if not _ok(bool(_port.call("open_quarantine", record)), "OPEN_ONLY_UNBOUND_RECORD"): return
    if not _ok(not bool(_port.call("open_quarantine", record)), "DOUBLE_OPEN_REFUSED"): return
    for ev in ["Event_GainUseItem_Changed", "Event_ItemShouShenLing_Changed", "Event_ItemList_Changed"]:
        _port.call("add_quarantined_observer", "GItem", ev, Callable(self, "_watch").bind("GItem", ev, item_id))
    _port.call("add_quarantined_observer", "GChip", "Event_ChipList_Changed", Callable(self, "_watch").bind("GChip", "Event_ChipList_Changed", chip_id))
    _port.call("add_quarantined_observer", "GCard", "Event_CardList_Changed", Callable(self, "_watch_generic").bind("GCard", "Event_CardList_Changed"))
    _port.call("add_quarantined_observer", "GFabao", "Event_FabaoList_Changed", Callable(self, "_watch_generic").bind("GFabao", "Event_FabaoList_Changed"))
    _port.call("add_quarantined_observer", "GRecipe", "Event_RecipeList_Changed", Callable(self, "_watch_generic").bind("GRecipe", "Event_RecipeList_Changed"))
    if not _ok(bool(_port.call("rehearse_item_add", item_id, 5, item_id)), "FIRST_ITEM_INSERT"): return
    if not _ok(bool(_port.call("rehearse_item_add", item_id, 2, item_id)), "SECOND_ITEM_MERGE"): return
    var item_events: Array = _observed.duplicate(true)
    var item_seq: Array = []
    var item_seen: Array = []
    for e in item_events:
        item_seq.append(e["event"])
        item_seen.append(int(e["seen_quantity"]))
    if not _ok(item_seq == ["Event_GainUseItem_Changed", "Event_ItemShouShenLing_Changed", "Event_ItemList_Changed", "Event_GainUseItem_Changed", "Event_ItemShouShenLing_Changed", "Event_ItemList_Changed"], "ORIGINAL_ITEM_PRE_AND_POST_EVENT_ORDER"): return
    if not _ok(item_seen == [0, 0, 5, 5, 5, 7] and int(_port.call("quantity", "GItem", item_id)) == 7, "LISTENER_SEES_OLD_VALUE_BEFORE_MERGE"): return
    if not _ok(bool(_port.call("rehearse_chip_add", chip_id, 0)) and bool(_port.call("rehearse_chip_add", chip_id, 3)), "CHIP_ZERO_AND_MERGE"): return
    var chip_snapshot: Dictionary = _port.call("snapshot")
    if not _ok(int(_port.call("quantity", "GChip", chip_id)) == 3 and (chip_snapshot["chips"] as Array).size() == 1, "CHIP_ZERO_NOT_REMOVED"): return
    if not _ok(bool(_port.call("rehearse_card_add", card_id, 801, 0)), "CARD_FULL_WARN_BUT_INSERT"): return
    var f: Dictionary = {"m_fabao_id": fabao_id, "m_fabao_inst_id": 902, "m_host": 801}
    if not _ok(bool(_port.call("rehearse_fabao_add", f, 0)), "FABAO_FULL_WARN_BUT_INSERT"): return
    var snap: Dictionary = _port.call("snapshot")
    if not _ok(snap["cards"].size() == 1 and snap["fabaos"].size() == 1 and int(f["m_host"]) == -1 and int(snap["fabaos"][0]["m_host"]) == -1, "HOST_RESET_AND_NO_CAPACITY_ABORT"): return
    var card_idx: int = int(c["image_lib_index_map"]["ImageLib"][str(card_id)])
    var fabao_idx: int = int(c["image_lib_index_map"]["ImageLib2"][str(fabao_id)])
    if not _ok(int(snap["card_book"].get(card_idx, 0)) == 1 and int(snap["fabao_book"].get(fabao_idx, 0)) == 1, "SOURCE_IMAGE_LIB_INDEX_UPDATES"): return
    if not _ok(bool(_port.call("rehearse_verified_recipe_add", recipe_id)) and bool(_port.call("rehearse_verified_recipe_add", recipe_id)), "RECIPE_NEW_AND_DUPLICATE"): return
    snap = _port.call("snapshot")
    if not _ok(snap["recipes"].size() == 1, "RECIPE_NOT_DUPLICATED"): return
    var entries: Array = _port.call("journal")
    var cap_warnings: int = 0
    var broadcasts: int = 0
    var book_before_card_event: bool = false
    var fabao_payload_good: bool = false
    for i in range(entries.size()):
        var e: Dictionary = entries[i]
        if str(e.get("action", "")).begins_with("CAPACITY_WARNING_"): cap_warnings += 1
        if e.get("action", "") == "Brocast.ShowMessage": broadcasts += 1
        if e.get("action", "") == "GBook.SetCardState" and i + 1 < entries.size() and entries[i + 1].get("event", "") == "Event_CardList_Changed": book_before_card_event = true
        if e.get("event", "") == "Event_FabaoList_Changed" and int(e.get("payload", -1)) == 902: fabao_payload_good = true
    var recipe_notifications: int = 0
    for e in _observed:
        if e.get("event", "") == "Event_RecipeList_Changed": recipe_notifications += 1
    if not _ok(cap_warnings == 2 and broadcasts == 2 and recipe_notifications == 1, "OVER_CAPACITY_WARN_AND_DUPLICATE_BROADCAST"): return
    if not _ok(book_before_card_event and fabao_payload_good, "BOOK_AND_FABAO_EVENT_ARGUMENT_CAUSAL_ORDER"): return
    var before: Dictionary = _port.call("snapshot")
    if not _ok(not bool(_port.call("rehearse_item_add", 9999999, 4)) and not bool(_port.call("rehearse_verified_recipe_add", -1)) and not bool(_port.call("rehearse_chip_add", item_id, 1)), "INVALID_MODEL_ROUTES_BLOCKED"): return
    if not _ok(before == _port.call("snapshot"), "INVALID_ROUTE_NO_PARTIAL_WRITE"): return
    if not _ok(bool(guard.call("inspect", record, _port).get("ok", false)) and not bool(guard.call("can_finalize_reward")) and not bool(_port.call("can_write_real_player")), "NO_REAL_REWARD_COMPLETION"): return
    _port.call("close_quarantine")
    if not _ok(record.get("m_info") == null and not bool(_port.call("rehearse_card_add", card_id, 3, 2)), "CLOSED_AND_MASTER_UNTOUCHED"): return
    print("A9J_REWARD_MODEL_MUTATION_SMOKE_PASS source_models=5 image_lib=117,192 item_pre_event=PASS chip_merge=PASS card_fabao_book=PASS recipe_duplicate=PASS master_blocked=14")
    print("A9J_BOUNDARY QUARANTINE_ONLY no_real_reward no_real_inventory no_real_listeners no_master no_real_player no_GM no_save no_main no_HUD")
    quit(0)
