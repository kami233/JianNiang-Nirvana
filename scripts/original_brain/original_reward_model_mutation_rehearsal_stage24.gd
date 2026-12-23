extends RefCounted

# A9J: isolated models and five independent copies of the A8M event dispatcher.
# No SCBaseInfo/GMaster, real GItem/GCard/etc, save, UI, or network is touched.
const EventBus = preload("res://scripts/original_brain/original_event_dispatcher.gd")
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Router = preload("res://scripts/original_brain/original_reward_model_route_gate_stage23.gd")
const CONTRACT = "res://legacy_ui/original_brain/A9J_REWARD_MODEL_MUTATION_SOURCE_CONTRACT.json"
const A8Q = "res://legacy_ui/original_brain/A8Q_CROSS_MODEL_CONTRACT.json"

var _opened: bool = false
var _c: Dictionary = {}
var _types: Dictionary = {}
var _lib_card: Dictionary = {}
var _lib_fabao: Dictionary = {}
var _buses: Dictionary = {}
var _router: RefCounted = Router.new()
var _items: Array = []
var _chips: Array = []
var _cards: Array = []
var _fabaos: Array = []
var _recipes: Array = []
var _card_book: Dictionary = {}
var _fabao_book: Dictionary = {}
var _journal: Array = []

func _json(path: String) -> Dictionary:
    if not FileAccess.file_exists(path):
        return {}
    var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
    if v is Dictionary:
        return v
    return {}

func open_quarantine(unbound_record: RefCounted) -> bool:
    if _opened or unbound_record == null or unbound_record.get_script() != Record:
        return false
    if unbound_record.get("m_info") != null or bool(unbound_record.call("is_packet_bound")):
        return false
    _c = _json(CONTRACT)
    var cfg: Dictionary = _json(A8Q)
    if _c.get("stage", "") != "A9J" or not bool(_router.call("contract_valid")):
        return false
    var tab: Dictionary = cfg.get("tables", {})
    if not tab.has("Items"):
        return false
    _types = tab["Items"].get("item_type_by_id", {})
    _lib_card = _c.get("image_lib_index_map", {}).get("ImageLib", {})
    _lib_fabao = _c.get("image_lib_index_map", {}).get("ImageLib2", {})
    if _lib_card.size() != 117 or _lib_fabao.size() != 192:
        return false
    for model in ["GItem", "GChip", "GCard", "GFabao", "GRecipe"]:
        _buses[model] = EventBus.new()
    _opened = true
    return true

func add_quarantined_observer(model: String, event: String, callback: Callable) -> int:
    if not _opened or not _buses.has(model):
        return -1
    return int((_buses[model] as RefCounted).call("add_listener", event, callback))

func remove_quarantined_observer(model: String, event: String, token: int) -> void:
    if _buses.has(model):
        (_buses[model] as RefCounted).call("remove_listener", event, token)

func _emit(model: String, event: String, payload: Variant = null) -> void:
    _journal.append({"action": "EVENT", "bus": model, "event": event, "payload": payload,
        "items": _items.size(), "chips": _chips.size(), "cards": _cards.size(), "fabaos": _fabaos.size(), "recipes": _recipes.size()})
    (_buses[model] as RefCounted).call("dispatch_event", event, payload)

func _append_intent(name: String, details: Dictionary = {}) -> void:
    var row: Dictionary = {"action": name, "external_executed": false}
    row.merge(details, true)
    _journal.append(row)

func _allowed(t: int, id: int, expected: String) -> bool:
    if not _opened:
        return false
    var v: Dictionary = _router.call("classify", {"m_type": t, "m_item_id": id, "m_item_inst_id": 1, "m_level": 1}, 0)
    return bool(v.get("ok", false)) and str(v.get("route", {}).get("destination", "")) == expected

func rehearse_item_add(item_id: int, quantity: int, item_shoushenling_fixture_id: int = -1) -> bool:
    if not _allowed(2, item_id, "GItem.AddItem") or quantity < 0:
        return false
    var ctype: int = int(_types.get(str(item_id), -1))
    if ctype == 7 or ctype == 11 or ctype == 15:
        _emit("GItem", "Event_GainUseItem_Changed")
    if item_id == item_shoushenling_fixture_id:
        _emit("GItem", "Event_ItemShouShenLing_Changed")
    var found: bool = false
    for i in range(_items.size()):
        var prev: Dictionary = _items[i]
        if int(prev["m_item_id"]) == item_id:
            prev["m_quantity"] = int(prev["m_quantity"]) + quantity
            found = true
            break
    if not found:
        _items.append({"m_item_id": item_id, "m_quantity": quantity, "c_item_type": ctype})
    _emit("GItem", "Event_ItemList_Changed")
    return true

func rehearse_chip_add(item_id: int, quantity: int) -> bool:
    if not _allowed(2, item_id, "GChip.AddChip") or quantity < 0:
        return false
    var found: bool = false
    for i in range(_chips.size()):
        var prev: Dictionary = _chips[i]
        if int(prev["m_item_id"]) == item_id:
            prev["m_quantity"] = int(prev["m_quantity"]) + quantity
            found = true
            break
    if not found:
        _chips.append({"m_item_id": item_id, "m_quantity": quantity})
    _emit("GChip", "Event_ChipList_Changed")
    return true

func rehearse_card_add(card_id: int, inst_id: int, capacity: int, book_present: bool = true) -> bool:
    if not _allowed(0, card_id, "GCard.AddCard") or capacity < 0:
        return false
    if _cards.size() >= capacity:
        _append_intent("CAPACITY_WARNING_CARD", {"does_not_abort_insert": true})
    _cards.append({"m_card_id": card_id, "m_card_inst_id": inst_id})
    if book_present and _lib_card.has(str(card_id)):
        var idx: int = int(_lib_card[str(card_id)])
        _card_book[idx] = 1
        _append_intent("GBook.SetCardState", {"index": idx, "state": 1})
    _emit("GCard", "Event_CardList_Changed")
    return true

func rehearse_fabao_add(fabao_info: Dictionary, capacity: int, book_present: bool = true) -> bool:
    var id: int = int(fabao_info.get("m_fabao_id", -1))
    if not _allowed(1, id, "GFabao.AddFabao") or not fabao_info.has("m_fabao_inst_id") or capacity < 0:
        return false
    if _fabaos.size() >= capacity:
        _append_intent("CAPACITY_WARNING_FABAO", {"does_not_abort_insert": true})
    fabao_info["m_host"] = -1
    _fabaos.append(fabao_info)
    if book_present and _lib_fabao.has(str(id)):
        var idx: int = int(_lib_fabao[str(id)])
        _fabao_book[idx] = 1
        _append_intent("GBook.SetFabaoState", {"index": idx, "state": 1})
    _emit("GFabao", "Event_FabaoList_Changed", int(fabao_info["m_fabao_inst_id"]))
    return true

func rehearse_verified_recipe_add(recipe_id: int) -> bool:
    if not _opened or recipe_id != int(_c.get("recipe_fixture_from_original", {}).get("recipe_id", -1)):
        return false
    # Original config's target fabao presence is source-proven for THIS shard.
    _append_intent("Brocast.ShowMessage", {"recipe_id": recipe_id, "before_duplicate_test": true})
    for v in _recipes:
        if int(v) == recipe_id:
            return true
    _recipes.append(recipe_id)
    _emit("GRecipe", "Event_RecipeList_Changed")
    return true

func quantity(model: String, id: int) -> int:
    var target: Array = []
    match model:
        "GItem": target = _items
        "GChip": target = _chips
        _: return -1
    for record in target:
        if int(record.get("m_item_id", -1)) == id:
            return int(record.get("m_quantity", -1))
    return 0

func snapshot() -> Dictionary:
    return {"items": _items.duplicate(true), "chips": _chips.duplicate(true), "cards": _cards.duplicate(true),
        "fabaos": _fabaos.duplicate(true), "recipes": _recipes.duplicate(true),
        "card_book": _card_book.duplicate(true), "fabao_book": _fabao_book.duplicate(true)}

func journal() -> Array:
    return _journal.duplicate(true)

func close_quarantine() -> void:
    _opened = false
    _buses.clear()
    _items.clear()
    _chips.clear()
    _cards.clear()
    _fabaos.clear()
    _recipes.clear()
    _card_book.clear()
    _fabao_book.clear()
    _journal.clear()

func can_write_real_player() -> bool:
    return false

func can_approve_real_reward() -> bool:
    return false
