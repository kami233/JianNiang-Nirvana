extends RefCounted

# A8S isolated source-faithful SCItem.OnLoaded port.
# Does not register GItem, mutate global player state or launch Master.
# Data records remain shared references to the original packet objects.
const CONTRACT_PATH: String = "res://legacy_ui/original_brain/A8S_ORIGINAL_ITEM_RECIPE_CONTRACT.json"
var _item_defs: Dictionary = {}
var _items: Array = []
var _bus: RefCounted = null
var _prepared: bool = false
var _loaded: bool = false
var last_error: String = "UNCONFIGURED"

func configure(items: Array, bus: RefCounted) -> bool:
    if _prepared:
        last_error = "ALREADY_PREPARED"
        return false
    if bus == null or not bus.has_method("dispatch_event"):
        last_error = "DISPATCHER_MISSING"
        return false
    var source: FileAccess = FileAccess.open(CONTRACT_PATH, FileAccess.READ)
    if source == null:
        last_error = "ORIGINAL_ITEM_CONTRACT_MISSING"
        return false
    var parsed: Variant = JSON.parse_string(source.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        last_error = "ITEM_CONTRACT_FORMAT_INVALID"
        return false
    var contract: Dictionary = parsed
    if int(contract.get("item_count", 0)) != 569 or typeof(contract.get("item_metadata")) != TYPE_DICTIONARY:
        last_error = "ITEM_DEFINITIONS_INVALID"
        return false
    var defs: Dictionary = contract["item_metadata"]
    if defs.size() != 569:
        last_error = "ITEM_DEFINITION_COUNT_INVALID"
        return false
    for entry in items:
        if typeof(entry) != TYPE_DICTIONARY:
            last_error = "ITEM_RECORD_NOT_DICTIONARY"
            return false
        var row: Dictionary = entry
        if typeof(row.get("m_item_id")) != TYPE_INT or typeof(row.get("m_quantity")) != TYPE_INT:
            last_error = "ITEM_INSTANCE_PRIMITIVE_MISMATCH"
            return false
        var key: String = str(row["m_item_id"])
        if not defs.has(key):
            last_error = "ITEM_ID_CONFIG_UNKNOWN_" + key
            return false
        var config_row: Dictionary = defs[key]
        if int(config_row.get("c_item_type", -1)) in [4, 17]:
            last_error = "CHIP_RECORD_NOT_ALLOWED_IN_SCITEM"
            return false
    _item_defs = defs
    _items = items # Reference, no duplicate(true).
    _bus = bus
    _prepared = true
    last_error = "PREPARED_NOT_LOADED"
    return true

func on_loaded_once() -> bool:
    if not _prepared:
        last_error = "NOT_PREPARED"
        return false
    if _loaded:
        last_error = "REPEATED_ONLOADED_BLOCKED_BY_HOST"
        return false
    # Lua SCItem.OnLoaded -> ipairs(self.m_items) -> FillInfo(self,k).
    for i in range(_items.size()):
        var row: Dictionary = _items[i]
        var local_info: Dictionary = _item_defs[str(row["m_item_id"])]
        row["name"] = local_info["name"]
        row["desc"] = local_info["c_desc"]
        row["icon"] = local_info["c_icon"]
        row["c_item_type"] = local_info["c_item_type"]
        row["color"] = local_info["color"]
    # Lua SCItem.OnLoaded always dispatches even for an empty list.
    # Set loaded before the event; original listeners can query the model during callback.
    _loaded = true
    if not bool(_bus.call("dispatch_event", "Event_ItemList_Loaded")):
        _loaded = false
        last_error = "EVENT_DISPATCH_FAILED"
        return false
    last_error = "SOURCE_ONLOADED_COMPLETE_IN_ISOLATION"
    return true

func is_loaded() -> bool:
    return _loaded

func get_items_num() -> int:
    return _items.size() if _loaded else 0

func get_item_infos() -> Array:
    return _items if _loaded else []

func get_item(pos: int) -> Variant:
    # Original Lua positions are 1-based.
    if not _loaded or pos < 1 or pos > _items.size():
        return null
    return _items[pos - 1]

func get_items_by_type(item_type: int) -> Array:
    var result: Array = []
    if not _loaded:
        return result
    for item in _items:
        if int(item.get("c_item_type", -1)) == item_type:
            result.append(item)
    return result

func get_item_by_id(item_id: int) -> Variant:
    if not _loaded or item_id < 0:
        return null
    for item in _items:
        if int(item["m_item_id"]) == item_id:
            return item
    return null

func get_item_num(item_id: int) -> int:
    var found: Variant = get_item_by_id(item_id)
    if found == null:
        return 0
    return int(found["m_quantity"])

func is_master_component_activated() -> bool:
    return false
