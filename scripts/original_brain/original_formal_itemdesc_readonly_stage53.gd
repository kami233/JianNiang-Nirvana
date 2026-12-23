extends RefCounted
# Scope: actual SignIn page's current local ledger, NOT a server/global inventory.
const ItemPort = preload("res://scripts/original_brain/original_scitem_port_stage7.gd")
const Partition = preload("res://scripts/original_brain/original_master_item_partition_stage7.gd")
const EventBus = preload("res://scripts/original_brain/original_event_dispatcher.gd")
const CONFIG = "res://legacy_ui/original_brain/A8S_ORIGINAL_ITEM_RECIPE_CONTRACT.json"

func _integer(v: Variant) -> bool:
    if typeof(v) != TYPE_INT and typeof(v) != TYPE_FLOAT:
        return false
    return float(v) >= 0.0 and float(v) <= 2147483647.0 and floor(float(v)) == float(v)

func resolve_item(item_id: int, state: Variant) -> Dictionary:
    var decoded: Variant = JSON.parse_string(FileAccess.get_file_as_string(CONFIG))
    if typeof(decoded) != TYPE_DICTIONARY:
        return {"metadata_ok":false,"reason":"CONFIG_UNAVAILABLE"}
    var defs: Dictionary = decoded.get("item_metadata", {})
    var key: String = str(item_id)
    if defs.size() != 569 or not defs.has(key):
        return {"metadata_ok":false,"reason":"UNKNOWN_ITEM_CONFIG"}
    var config: Dictionary = defs[key]
    if int(config.get("c_item_type", -1)) in [4, 17]:
        return {"metadata_ok":false,"reason":"CHIP_NOT_SCITEM"}
    var result: Dictionary = {"metadata_ok":true,"name":config["name"],"desc":config["c_desc"],"c_get":config["c_get"],"metadata_source":"A8S_CONFIG","ledger_status":"UNAVAILABLE","local_claim_quantity":null,"global_owned_quantity":null,"master_activated":false}
    if typeof(state) != TYPE_DICTIONARY or typeof(state.get("items")) != TYPE_DICTIONARY:
        return result
    var ledger: Dictionary = state["items"]
    var rows: Array = []
    for raw in ledger:
        if typeof(raw) != TYPE_STRING or not str(raw).is_valid_int() or not _integer(str(raw).to_int()) or str(str(raw).to_int()) != raw or not _integer(ledger[raw]):
            result["ledger_status"] = "INVALID_LOCAL_LEDGER"
            return result
        rows.append({"m_item_id":int(raw),"m_quantity":int(ledger[raw])})
    var partition: RefCounted = Partition.new()
    if not bool(partition.call("configure")):
        result["ledger_status"] = "PARTITION_BLOCKED"
        return result
    var split: Dictionary = partition.call("partition_original_items", rows)
    if not bool(split.get("valid", false)):
        result["ledger_status"] = "PARTITION_BLOCKED"
        return result
    var bus: RefCounted = EventBus.new()
    var port: RefCounted = ItemPort.new()
    if not bool(port.call("configure", split["items"], bus)) or not bool(port.call("on_loaded_once")):
        result["ledger_status"] = "MODEL_BLOCKED"
        return result
    result["ledger_status"] = "CURRENT_SIGNIN_LEDGER_ONLY"
    result["local_claim_quantity"] = port.call("get_item_num", item_id)
    var row: Variant = port.call("get_item_by_id", item_id)
    if typeof(row) == TYPE_DICTIONARY:
        result["name"] = row["name"]
        result["desc"] = row["desc"]
        result["metadata_source"] = "A8S_SCITEM"
    return result
