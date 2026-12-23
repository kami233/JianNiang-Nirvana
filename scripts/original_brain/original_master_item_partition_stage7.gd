extends RefCounted

# Isolated port of SCMaster.OnGetMyPlayer item/chip partition only.
# Original uses pairs(allitems), config lookup, c_item_type 4/17 -> chips,
# else -> items, unknown ID logged and dropped. No GItem/GChip activation.
# Packet arrays are expected to be decoded dense arrays; this adapter preserves
# given array order. Lua pairs iteration order is not a guaranteed sorting rule.
const CONTRACT_PATH: String = "res://legacy_ui/original_brain/A8S_ORIGINAL_ITEM_RECIPE_CONTRACT.json"
var _definitions: Dictionary = {}
var last_error: String = "UNCONFIGURED"

func configure() -> bool:
    if not _definitions.is_empty():
        last_error = "ALREADY_CONFIGURED"
        return false
    var file: FileAccess = FileAccess.open(CONTRACT_PATH, FileAccess.READ)
    if file == null:
        last_error = "ITEM_CONTRACT_MISSING"
        return false
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        last_error = "ITEM_CONTRACT_PARSE_FAILED"
        return false
    var data: Dictionary = parsed
    if typeof(data.get("item_metadata")) != TYPE_DICTIONARY:
        last_error = "ITEM_METADATA_MISSING"
        return false
    var defs: Dictionary = data["item_metadata"]
    if defs.size() != 569:
        last_error = "ITEM_METADATA_COUNT_DRIFT"
        return false
    _definitions = defs
    last_error = "CONFIGURED_NOT_APPLIED"
    return true

func partition_original_items(all_items: Array) -> Dictionary:
    if _definitions.is_empty():
        last_error = "NOT_CONFIGURED"
        return {"valid": false, "error": last_error}
    # Preflight all known records to avoid partially prepared output on error.
    for entry in all_items:
        if typeof(entry) != TYPE_DICTIONARY:
            last_error = "ITEM_ROW_NOT_DICTIONARY"
            return {"valid": false, "error": last_error}
        var row: Dictionary = entry
        if typeof(row.get("m_item_id")) != TYPE_INT or typeof(row.get("m_quantity")) != TYPE_INT:
            last_error = "ITEM_ROW_INVALID_PRIMITIVES"
            return {"valid": false, "error": last_error}
    var items: Array = []
    var chips: Array = []
    var unknown_ids: Array = []
    for entry in all_items:
        var row: Dictionary = entry
        var key: String = str(row["m_item_id"])
        if not _definitions.has(key):
            # Source SCMaster Tools.LogInfo then discards unknown entry.
            unknown_ids.append(int(row["m_item_id"]))
            continue
        var meta: Dictionary = _definitions[key]
        var item_type: int = int(meta["c_item_type"])
        if item_type == 4 or item_type == 17:
            chips.append(row)
        else:
            items.append(row)
    last_error = "PARTITIONED_NO_MODEL_LIFECYCLE"
    return {
        "valid": true,
        "items": items,
        "chips": chips,
        "unknown_config_ids": unknown_ids,
        "source_partitions_only": true,
        "models_onloaded": false
    }
