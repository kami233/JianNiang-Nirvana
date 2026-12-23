extends RefCounted

# A9G quarantine projection only. No real GBaseInfo/GItem, payment or network calls.
const CONTRACT_PATH: String = "res://legacy_ui/original_brain/A9G_TIMED_SHOP_UI_SOURCE_CONTRACT.json"
const PRICE_ICONS = ["Res/UIPlay/gold.png", "Res/UIPlay/money.png", "Res/UIPlay/soulpiece.png"]

func source_contract() -> Dictionary:
    var value: Variant = JSON.parse_string(FileAccess.get_file_as_string(CONTRACT_PATH))
    if typeof(value) != TYPE_DICTIONARY:
        return {}
    return value as Dictionary

func contract_valid() -> bool:
    var c: Dictionary = source_contract()
    if str(c.get("stage", "")) != "A9G_STAGE21" or str(c.get("ui_bind", "")) != "UITimedShop":
        return false
    var ids: Dictionary = c.get("page_ids", {})
    var cell_ids: Dictionary = c.get("cell_ids", {})
    if ids.size() != 5 or cell_ids.size() != 12:
        return false
    for n in ["idItemView", "idCountBack", "idTip", "idFreeTimes", "idRefresh"]:
        if not ids.has(n):
            return false
    for n in ["idName", "idCost", "idDesc", "idFinished", "idLianGong", "idSprite"]:
        if not cell_ids.has(n):
            return false
    var constants: Dictionary = c.get("source_config", {})
    return int(constants.get("refresh_cost", -1)) == 60 and int(constants.get("call_vip", -1)) == 6

func _format_time(seconds: int) -> String:
    return "%02d:%02d:%02d" % [int(seconds / 3600), int((seconds % 3600) / 60), int(seconds % 60)]

func _unsigned(value: Variant, bits: int) -> bool:
    if typeof(value) != TYPE_INT:
        return false
    var n: int = int(value)
    return n >= 0 and n <= (255 if bits == 8 else 4294967295)

func project(snapshot: Variant, previous: Dictionary = {}) -> Dictionary:
    if not contract_valid():
        return {"ok": false, "reason": "CONTRACT_DRIFT"}
    if typeof(snapshot) != TYPE_DICTIONARY:
        return {"ok": false, "reason": "SNAPSHOT_NOT_DICTIONARY"}
    var data: Dictionary = snapshot
    if not data.has("list"):
        return {"ok": false, "reason": "EXPLICIT_SOURCE_LIST_REQUIRED"}
    # nil list in original UpdateTimedShopUI issues SSQueryTimedShop, then returns.
    # Here the request is represented, but NEVER issued.
    if data["list"] == null:
        return {"ok": true, "query_required": true, "query_issued": false, "apply": false, "close_requested": false}
    if typeof(data["list"]) != TYPE_ARRAY:
        return {"ok": false, "reason": "SHOP_LIST_NOT_ARRAY"}
    if not _unsigned(data.get("seconds", null), 32):
        return {"ok": false, "reason": "INVALID_SECONDS"}
    var shop: Array = data["list"]
    if shop.size() > 65535:
        return {"ok": false, "reason": "USHORT_LIST_LENGTH"}
    if shop.is_empty() and bool(previous.get("old_has_first", false)):
        # Literal Lua indexes self.m_exchangeList[1].m_item_id in this case.
        # No invented fallback behavior is permitted in the projection.
        return {"ok": false, "reason": "SOURCE_NIL_FIRST_ITEM_DEREFERENCE", "no_mutation": true}
    var meta_value: Variant = data.get("item_lookup", {})
    if typeof(meta_value) != TYPE_DICTIONARY:
        return {"ok": false, "reason": "ITEM_LOOKUP_MISSING"}
    var meta: Dictionary = meta_value
    var cells: Array = []
    for i in range(shop.size()):
        if typeof(shop[i]) != TYPE_DICTIONARY:
            return {"ok": false, "reason": "INVALID_SHOP_ROW", "index": i}
        var row: Dictionary = shop[i]
        for k in ["m_goods_id", "m_item_id", "m_item_level", "m_quantity", "m_price", "m_price_type", "m_purchased"]:
            if not row.has(k):
                return {"ok": false, "reason": "MISSING_WIRE_FIELD", "field": k, "index": i}
        for k in ["m_goods_id", "m_item_id", "m_price"]:
            if not _unsigned(row[k], 32):
                return {"ok": false, "reason": "WIRE_UINT_INVALID", "field": k, "index": i}
        for k in ["m_item_level", "m_quantity", "m_price_type"]:
            if not _unsigned(row[k], 8):
                return {"ok": false, "reason": "WIRE_UCHAR_INVALID", "field": k, "index": i}
        if typeof(row["m_purchased"]) != TYPE_BOOL:
            return {"ok": false, "reason": "WIRE_BOOL_INVALID", "index": i}
        var price_type: int = int(row["m_price_type"])
        if price_type < 0 or price_type >= PRICE_ICONS.size():
            return {"ok": false, "reason": "UNKNOWN_SOURCE_PRICE_TYPE", "index": i}
        var item_id: int = int(row["m_item_id"])
        var key: String = str(item_id)
        if not meta.has(key) or typeof(meta[key]) != TYPE_DICTIONARY:
            return {"ok": false, "reason": "MISSING_SOURCE_ITEM_LOOKUP", "index": i}
        var item_meta: Dictionary = meta[key]
        if typeof(item_meta.get("name", null)) != TYPE_STRING or typeof(item_meta.get("type", null)) != TYPE_INT:
            return {"ok": false, "reason": "INVALID_SOURCE_ITEM_LOOKUP", "index": i}
        var item_type: int = int(item_meta["type"])
        var level_text: String = ""
        if (item_type == 0 or item_type == 1) and int(row["m_item_level"]) > 0:
            level_text = "Lv:" + str(int(row["m_item_level"]))
        var price: int = int(row["m_price"])
        var price_text: String = ""
        if price > 0:
            price_text = str(int(price / 10000)) + "万" if price % 10000 == 0 else str(price)
        var desc: Variant = row.get("desc", "")
        if desc == null:
            desc = ""
        if typeof(desc) != TYPE_STRING:
            return {"ok": false, "reason": "INVALID_OPTIONAL_DESC", "index": i}
        cells.append({"goods_id": int(row["m_goods_id"]), "item_id": item_id,
            "name": str(item_meta["name"]), "desc": str(desc), "quantity": int(row["m_quantity"]),
            "level_text": level_text, "price_text": price_text, "price_icon": PRICE_ICONS[price_type],
            "purchased": bool(row["m_purchased"]), "finished_visible": bool(row["m_purchased"]),
            "purchase_visible": not bool(row["m_purchased"]), "buy_enabled": true})
    var first_id: int = -1
    if not shop.is_empty():
        first_id = int((shop[0] as Dictionary)["m_item_id"])
    var keep_position: bool = bool(previous.get("old_has_first", false)) and first_id == int(previous.get("first_item_id", -1))
    var secs: int = int(data["seconds"])
    return {"ok": true, "query_required": false, "apply": true,
        "cells": cells, "item_count": shop.size(), "old_has_first": not shop.is_empty(),
        "first_item_id": first_id, "reload_mode": "reloadUnPosition" if keep_position else "reloadData",
        "idTip": "消耗60钻石刷新，VIP6可自由召唤神秘商店！",
        "idCountBack": "神秘商店剩余时间：" + _format_time(secs),
        "countdown_color": "red" if secs < 600 else "system",
        "seconds": secs, "close_requested": secs <= 0,
        "broadcast_text": "神秘商店已超时" if secs <= 0 else "",
        "broadcast_color": "red" if secs <= 0 else "",
        "network_sent": false, "real_ui_wired": false}

func apply_to_quarantine(guard: Control, plan: Dictionary) -> bool:
    if guard == null or not is_instance_valid(guard) or not guard.is_inside_tree():
        return false
    if not guard.name.begins_with("A9G_QUARANTINE_") or not bool(guard.get_meta("a9g_quarantine", false)):
        return false
    if not bool(plan.get("ok", false)) or not bool(plan.get("apply", false)):
        return false
    var table: Node = guard.get_node_or_null("idItemView")
    var count: Node = guard.get_node_or_null("idCountBack")
    var tip: Node = guard.get_node_or_null("idTip")
    if not (table is VBoxContainer) or not (count is Label) or not (tip is Label):
        return false
    (count as Label).text = str(plan["idCountBack"])
    (tip as Label).text = str(plan["idTip"])
    (count as Label).add_theme_color_override("font_color", Color.RED if str(plan["countdown_color"]) == "red" else Color("ffcd93"))
    for child in table.get_children():
        table.remove_child(child)
        child.free()
    var cells: Array = plan["cells"]
    for i in range(cells.size()):
        var cell: Dictionary = cells[i]
        var row: Control = Control.new()
        row.name = "A9G_ROW_" + str(i)
        table.add_child(row)
        for field in ["idName", "idDesc", "idCost", "idLevel", "idPriceType"]:
            var node: Label = Label.new()
            node.name = field
            row.add_child(node)
        (row.get_node("idName") as Label).text = str(cell["name"])
        (row.get_node("idDesc") as Label).text = str(cell["desc"])
        (row.get_node("idCost") as Label).text = str(cell["price_text"])
        (row.get_node("idLevel") as Label).text = str(cell["level_text"])
        (row.get_node("idPriceType") as Label).text = str(cell["price_icon"])
        var button: Button = Button.new()
        button.name = "idLianGong"
        button.disabled = not bool(cell["buy_enabled"])
        button.visible = bool(cell["purchase_visible"])
        row.add_child(button)
        var done: Control = Control.new()
        done.name = "idFinished"
        done.visible = bool(cell["finished_visible"])
        row.add_child(done)
        row.set_meta("source_quantity", int(cell["quantity"]))
        row.set_meta("source_item_id", int(cell["item_id"]))
        row.set_meta("source_goods_id", int(cell["goods_id"]))
    (table as VBoxContainer).set_meta("a9g_reload_mode", str(plan["reload_mode"]))
    return true

func can_connect_real_shop() -> bool:
    return false
