extends RefCounted

# Original-source-only data lookups for HeadInfo.
# This object deliberately has no UI, save writer, game state, signal bus,
# timer or fabricated player instance. Only exported original rules.
const CONTRACT_PATH: String = "res://legacy_ui/R0_10A8K_ORIGINAL_HEADINFO_DATA_CONTRACT.json"
var source_contract: Dictionary = {}

func configure() -> bool:
    if not FileAccess.file_exists(CONTRACT_PATH):
        push_error("A8K original HeadInfo data contract missing")
        return false
    var f: FileAccess = FileAccess.open(CONTRACT_PATH, FileAccess.READ)
    if f == null:
        return false
    var parsed: Variant = JSON.parse_string(f.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        return false
    source_contract = parsed
    return source_contract.get("version", "") == "R0.10A8K.original-source-contract.v1"

func get_master_level_exp(current_level: int) -> int:
    var rewards: Dictionary = source_contract.get("level_up_rewards", {})
    var entry: Variant = rewards.get(str(current_level + 1), {})
    if typeof(entry) != TYPE_DICTIONARY:
        return 10000000000000
    return int(entry.get("exp_require", 10000000000000))

func get_vip_level(total_gold_charged: int) -> int:
    # SCBaseInfo.GetVipLevel: for i=0..#Vip return i-1 when charge < Vip[i].gold_charged.
    var thresholds: Dictionary = source_contract.get("vip_thresholds", {})
    var max_level: int = thresholds.size() - 1
    for i in range(max_level + 1):
        var entry: Dictionary = thresholds.get(str(i), {})
        if total_gold_charged < int(entry.get("gold_charged", 0)):
            return i - 1
    return max_level

func change_item_id_to_icon_id(item_id: int) -> String:
    # SCIconList.ChangeItemIdToIconId: default IDs 0..6 are passed through.
    if item_id <= 6:
        return str(item_id)
    var items: Dictionary = source_contract.get("item_icon_map", {})
    return str(items.get(str(item_id), ""))

func head_texture_path(item_id: int) -> String:
    var icon_id: String = change_item_id_to_icon_id(item_id)
    if icon_id.is_empty():
        return ""
    return "res://legacy_res/Cards/head/head-" + icon_id + ".png"

func source_component_event_names() -> Array:
    var events: Dictionary = source_contract.get("event_contract", {})
    return events.get("headinfo_component_subscriptions", []).duplicate()
