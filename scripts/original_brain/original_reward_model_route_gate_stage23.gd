extends RefCounted

# A9I source-derived reward routing. This is a read-only classifier, not GainItem.
# Uses the installed A8Q original configuration index and the A9H decoded-wire gate.
const WireScript = preload("res://scripts/original_brain/original_timed_shop_wire_gate_stage22.gd")
const SOURCE_CONTRACT = "res://legacy_ui/original_brain/A9I_REWARD_COROUTINE_SOURCE_CONTRACT.json"
const CONFIG_CONTRACT = "res://legacy_ui/original_brain/A8Q_CROSS_MODEL_CONTRACT.json"
var _wire: RefCounted = WireScript.new()
var _source: Dictionary = {}
var _config: Dictionary = {}
var _cards: Dictionary = {}
var _fabaos: Dictionary = {}
var _items: Dictionary = {}
var _item_types: Dictionary = {}

func _load_json(path: String) -> Dictionary:
    if not FileAccess.file_exists(path):
        return {}
    var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
    if parsed is Dictionary:
        return parsed
    return {}

func _init() -> void:
    _source = _load_json(SOURCE_CONTRACT)
    _config = _load_json(CONFIG_CONTRACT)
    var tables: Dictionary = _config.get("tables", {})
    if not tables.has_all(["Cards", "Fabaos", "Items"]):
        return
    for item in tables["Cards"].get("ids", []):
        _cards[int(item)] = true
    for item in tables["Fabaos"].get("ids", []):
        _fabaos[int(item)] = true
    for item in tables["Items"].get("ids", []):
        _items[int(item)] = true
    _item_types = tables["Items"].get("item_type_by_id", {})

func contract_valid() -> bool:
    if not bool(_wire.call("contract_valid")):
        return false
    if _source.get("stage", "") != "A9I":
        return false
    if _cards.size() != 2461 or _fabaos.size() != 2106 or _items.size() != 569:
        return false
    var boundary: Dictionary = _source.get("production_boundary", {})
    return int(boundary.get("master_blocked", -1)) == 14 and bool(boundary.get("no_real_inventory", false)) and bool(boundary.get("no_real_coroutine", false))

func _make_op(idx: int, rec: Dictionary, destination: String, detail: String, effects: Array, quantity: int = -1) -> Dictionary:
    var result: Dictionary = {"source_index": idx, "type": int(rec["m_type"]), "item_id": int(rec["m_item_id"]), "destination": destination,
        "requires_external": true, "source_detail": detail, "unexecuted_effects": effects.duplicate(true)}
    if quantity >= 0:
        result["quantity_interpreted"] = quantity
    return result

func classify(rec: Dictionary, idx: int) -> Dictionary:
    var cat: int = int(rec["m_type"])
    var item_id: int = int(rec["m_item_id"])
    var inst: int = int(rec["m_item_inst_id"])
    match cat:
        0:
            if not _cards.has(item_id):
                return {"ok": false, "reason": "CARD_CONFIG_UNKNOWN", "source_index": idx}
            return {"ok": true, "route": _make_op(idx, rec, "GCard.AddCard", "CreateCardInfo then AddCard; HP buff and Book depend on unfinished models", ["GCard.CreateCardInfo", "GCard.AddCard", "GCard.GetExternBuffListWithForm", "GBook.SetCardState", "Event_CardList_Changed"])}
        1:
            if not _fabaos.has(item_id):
                return {"ok": false, "reason": "FABAO_CONFIG_UNKNOWN", "source_index": idx}
            return {"ok": true, "route": _make_op(idx, rec, "GFabao.AddFabao", "CreateFabaoInfo; xb/yb/tb enchant_level=1; optional Book", ["GFabao.CreateFabaoInfo", "GFabao.AddFabao", "GBook.SetFabaoState", "Event_FabaoList_Changed"])}
        2:
            # Source uses tab.m_quantity or tab.m_item_inst_id or 1; for this
            # four-field reply there is no m_quantity. Lua 0 is truthy!
            if item_id >= 1300000000:
                return {"ok": true, "route": _make_op(idx, rec, "GBaseInfo.AddReputation", "(item_id - 1300000000) * inst_id (zero stays zero)", ["GBaseInfo.AddReputation"], (item_id - 1300000000) * inst)}
            if item_id >= 1200000000:
                return {"ok": true, "route": _make_op(idx, rec, "GBaseInfo.AddMoney", "(item_id - 1200000000) * inst_id (zero stays zero)", ["GBaseInfo.AddMoney", "Event_Money_Changed"], (item_id - 1200000000) * inst)}
            if item_id >= 1100000000:
                return {"ok": true, "route": _make_op(idx, rec, "GBaseInfo.AddGold", "(item_id - 1100000000) * inst_id (zero stays zero)", ["GBaseInfo.AddGold", "Event_Gold_Changed", "GActive.AddActive4Consume"], (item_id - 1100000000) * inst)}
            if item_id >= 1000000000:
                return {"ok": true, "route": _make_op(idx, rec, "GBaseInfo.AddEnergy", "(item_id - 1000000000) * inst_id (zero stays zero)", ["GBaseInfo.AddEnergy"], (item_id - 1000000000) * inst)}
            if not _items.has(item_id):
                return {"ok": false, "reason": "ITEM_CONFIG_UNKNOWN", "source_index": idx}
            var item_type: int = int(_item_types.get(str(item_id), -1))
            if item_type == 4:
                return {"ok": true, "route": _make_op(idx, rec, "GChip.AddChip", "SCChip.CreateChipInfo; Lua zero remains zero", ["GChip.CreateChipInfo", "GChip.AddChip", "Event_ChipList_Changed"], inst)}
            if item_type == 17:
                return {"ok": true, "route": _make_op(idx, rec, "GChip.AddChip", "SCItem.CreateItemInfo then GChip.AddChip; zero becomes one", ["GItem.CreateItemInfo", "GChip.AddChip", "Event_ChipList_Changed"], 1 if inst == 0 else inst)}
            return {"ok": true, "route": _make_op(idx, rec, "GItem.AddItem", "SCItem.CreateItemInfo; zero becomes one; auxiliary events possible", ["GItem.CreateItemInfo", "Event_GainUseItem_Changed (conditional)", "Event_ItemShouShenLing_Changed (conditional)", "GItem.AddItem", "Event_ItemList_Changed"], 1 if inst == 0 else inst)}
        3:
            # Recipes are routed by source, but membership and Broadcast are
            # not yet proven safe. This is a planned effect only.
            return {"ok": true, "route": _make_op(idx, rec, "GRecipe.AddRecipe", "Brocast occurs before duplicate check; recipe membership not proven", ["Brocast.ShowMessage", "GRecipe.AddRecipe", "Event_RecipeList_Changed (if new)"])}
    return {"ok": false, "reason": "GAIN_ITEM_TYPE_UNHANDLED", "source_index": idx}

func plan_reply(packet: Dictionary, reason: String = "BuyTimedShopGoods") -> Dictionary:
    if not contract_valid() or reason != "BuyTimedShopGoods":
        return {"ok": false, "reason": "SOURCE_CONTRACT_OR_REASON_INVALID"}
    var wire_check: Dictionary = _wire.call("check_reply", "buy", 9002013, packet)
    if not bool(wire_check.get("ok", false)):
        return {"ok": false, "reason": "REWARD_WIRE_INVALID_" + str(wire_check.get("reason", ""))}
    var result: Array = []
    for i in range((packet["m_gain_items"] as Array).size()):
        var route: Dictionary = classify(packet["m_gain_items"][i], i)
        if not bool(route.get("ok", false)):
            return {"ok": false, "reason": route["reason"], "source_index": i, "partial_grants": 0}
        result.append(route["route"])
    return {"ok": true, "routes": result, "coroutine_execution": false, "inventory_granted": false,
        "source_iteration_order": "UNSPECIFIED_LUA_PAIRS", "source_reply_count": result.size(), "requires_external": true}

func can_mutate_real_models() -> bool:
    return false

func can_start_real_coroutine() -> bool:
    return false
