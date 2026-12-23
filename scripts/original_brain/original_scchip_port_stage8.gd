extends RefCounted

# A8T: source-bound isolated port of SCChip.OnLoaded/FillInfo and exact chip record operations.
# No global GChip, no Master startup, no new player m_info or GM data.
# Lua pairs() order is not defined: these 75 insertions use contract order for repeatable tests;
# do NOT equate that order with Lua runtime pairs() order.
const CONTRACT_PATH: String = "res://legacy_ui/original_brain/A8T_ORIGINAL_SCCHIP_CONTRACT.json"
const ITEM_PATH: String = "res://legacy_ui/original_brain/A8S_ORIGINAL_ITEM_RECIPE_CONTRACT.json"
const EVENT: String = "Event_ChipList_Changed"

var _items: Array = []
var _item_defs: Dictionary = {}
var _soul_defs: Dictionary = {}
var _bus: RefCounted = null
var _prepared: bool = false
var _loaded: bool = false
var _emitted_events: int = 0
var last_error: String = "UNCONFIGURED"

func _read_json(path: String) -> Variant:
    var file: FileAccess = FileAccess.open(path, FileAccess.READ)
    if file == null:
        return null
    return JSON.parse_string(file.get_as_text())

func configure(chips: Array, bus: RefCounted) -> bool:
    if _prepared:
        last_error = "ALREADY_PREPARED"
        return false
    if bus == null or not bus.has_method("dispatch_event"):
        last_error = "DISPATCHER_MISSING"
        return false
    var raw_contract: Variant = _read_json(CONTRACT_PATH)
    var raw_items: Variant = _read_json(ITEM_PATH)
    if typeof(raw_contract) != TYPE_DICTIONARY or typeof(raw_items) != TYPE_DICTIONARY:
        last_error = "SOURCE_CONTRACT_MISSING"
        return false
    var contract: Dictionary = raw_contract
    var item_contract: Dictionary = raw_items
    if int(contract.get("soul_combination_count", -1)) != 75 or typeof(contract.get("soul_combination_definitions")) != TYPE_DICTIONARY:
        last_error = "SOUL_CONTRACT_INVALID"
        return false
    if int(item_contract.get("item_count", -1)) != 569 or typeof(item_contract.get("item_metadata")) != TYPE_DICTIONARY:
        last_error = "ITEM_CONTRACT_INVALID"
        return false
    var defs: Dictionary = item_contract["item_metadata"]
    var souls: Dictionary = contract["soul_combination_definitions"]
    if defs.size() != 569 or souls.size() != 75:
        last_error = "SOURCE_COUNT_DRIFT"
        return false
    # Safety preflight: input list must be the partition created by SCMaster,
    # not all_items or the 6 source-defined type=3 soul combination entries.
    for entry in chips:
        if typeof(entry) != TYPE_DICTIONARY:
            last_error = "CHIP_ROW_NOT_OBJECT"
            return false
        var row: Dictionary = entry
        if typeof(row.get("m_item_id")) != TYPE_INT or typeof(row.get("m_quantity")) != TYPE_INT:
            last_error = "CHIP_ROW_FIELDS_INVALID"
            return false
        var key: String = str(row["m_item_id"])
        if not defs.has(key):
            last_error = "UNPARTITIONED_UNKNOWN_CHIP_" + key
            return false
        var config: Dictionary = defs[key]
        if not (int(config.get("c_item_type", -1)) in [4, 17]):
            last_error = "NON_CHIP_ROW_MUST_STAY_IN_SCITEM_" + key
            return false
    _items = chips # Shared packet-derived array; dictionaries are not copied.
    _bus = bus
    _item_defs = defs
    _soul_defs = souls
    _prepared = true
    last_error = "PREPARED_NO_ONLOADED"
    return true

func _fill_info(row: Dictionary) -> void:
    var key: String = str(row["m_item_id"])
    # SCChip.FillInfo: when local Items info is absent, the function does nothing.
    # In particular, soul key 654402003 must NOT get made-up item metadata.
    if not _item_defs.has(key):
        return
    var item: Dictionary = _item_defs[key]
    row["name"] = item["name"]
    row["desc"] = item["c_desc"]
    row["icon"] = item["c_icon"]
    row["color"] = item["color"]
    row["c_item_type"] = item["c_item_type"]
    if _soul_defs.has(key):
        var combo: Dictionary = _soul_defs[key]
        row["target_item_id"] = combo["target_item_id"]
        row["substitute_item_id"] = combo["substitute_item_id"]
        row["min_require"] = combo["min_require"]
        row["money"] = combo["money"]
        row["quantity"] = combo["quantity"]
    else:
        # Exactly the five fallback values in source SCChip.FillInfo;
        # the original logs missing combinations info here.
        row["target_item_id"] = 1
        row["substitute_item_id"] = 1
        row["min_require"] = 1
        row["money"] = 1
        row["quantity"] = 1

func _dispatch_changed() -> bool:
    _emitted_events += 1
    return bool(_bus.call("dispatch_event", EVENT))

func _add_chip_internal(item_info: Dictionary) -> bool:
    var found: bool = false
    for entry in _items:
        var row: Dictionary = entry
        if int(row["m_item_id"]) == int(item_info["m_item_id"]):
            row["m_quantity"] = int(row["m_quantity"]) + int(item_info["m_quantity"])
            found = true
            break
    if not found:
        _items.append(item_info)
    return _dispatch_changed()

func create_chip_info(item_id: int, count: Variant = null) -> Dictionary:
    if not _prepared:
        last_error = "NOT_PREPARED"
        return {}
    # Lua m_quantity or 1: only nil and false are falsey, not integer 0.
    var quantity: int = 1
    if count != null and not (typeof(count) == TYPE_BOOL and not bool(count)):
        quantity = int(count)
    var row: Dictionary = {"m_item_id": item_id, "m_quantity": quantity}
    _fill_info(row)
    return row

func on_loaded_once() -> bool:
    if not _prepared:
        last_error = "NOT_PREPARED"
        return false
    if _loaded:
        last_error = "REPEATED_ONLOADED_BLOCKED_BY_HOST"
        return false
    # Original: first enrich packet-derived chips in place.
    for entry in _items:
        _fill_info(entry)
    _loaded = true
    # Original: for each numeric SoulCombinations entry, CreateChipInfo(...,0),
    # AddChip broadcasts Event_ChipList_Changed even when item already exists.
    for key in _soul_defs.keys():
        var combo: Dictionary = _soul_defs[key]
        var zero_chip: Dictionary = create_chip_info(int(combo["soul_item_id"]), 0)
        if not _add_chip_internal(zero_chip):
            last_error = "ORIGINAL_ADDED_CHIP_DISPATCH_FAILED"
            return false
    if not _dispatch_changed():
        last_error = "ORIGINAL_FINAL_DISPATCH_FAILED"
        return false
    last_error = "SOURCE_ONLOADED_COMPLETE_IN_ISOLATION"
    return true

func add_chip(item_info: Dictionary) -> bool:
    if not _loaded or typeof(item_info.get("m_item_id")) != TYPE_INT or typeof(item_info.get("m_quantity")) != TYPE_INT:
        last_error = "CHIP_NOT_READY_OR_INVALID"
        return false
    return _add_chip_internal(item_info)

func del_chip(item_id: int, quantity: int) -> bool:
    if not _loaded:
        last_error = "CHIP_NOT_LOADED"
        return false
    for entry in _items:
        var row: Dictionary = entry
        if int(row["m_item_id"]) == item_id:
            row["m_quantity"] = int(row["m_quantity"]) - quantity
            # Lua SCChip.DelChip's removal block is commented out: never remove!
            break
    # Original also dispatches when no chip matched.
    return _dispatch_changed()

func get_chip_infos() -> Array:
    return _items if _loaded else []

func get_chips_num() -> int:
    return _items.size() if _loaded else 0

func get_chip(pos: int) -> Variant:
    if not _loaded or pos < 1 or pos > _items.size():
        return null
    return _items[pos - 1]

func get_chip_by_id(item_id: int) -> Variant:
    if not _loaded or item_id < 0:
        return null
    for entry in _items:
        if int(entry["m_item_id"]) == item_id:
            return entry
    return null

func get_chip_num(item_id: int) -> int:
    var row: Variant = get_chip_by_id(item_id)
    return 0 if row == null else int(row["m_quantity"])

func is_loaded() -> bool:
    return _loaded

func get_event_count() -> int:
    return _emitted_events

func is_master_component_activated() -> bool:
    return false
