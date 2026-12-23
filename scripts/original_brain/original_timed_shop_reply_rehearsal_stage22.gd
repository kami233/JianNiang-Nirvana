extends RefCounted

# A9H source-ordered *intent* interpreter. This is deliberately not a live model.
# Only isolated dictionaries change. Neither GMaster's coroutine nor GActive's
# external activity handler nor GItem's production mutations are executed.
const RecordScript = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const GateScript = preload("res://scripts/original_brain/original_timed_shop_wire_gate_stage22.gd")

var _gate: RefCounted = GateScript.new()
var _record: RefCounted = null
var _isolated: Dictionary = {}
var _sessions: Dictionary = {}
var _next_sid: int = 0
var _intents: Array = []
var _active: bool = false

func _state_valid(data: Variant) -> bool:
    if not (data is Dictionary):
        return false
    if not data.has_all(["gold", "money", "soulpiece", "soulpiece_present", "goods"]):
        return false
    for key in ["gold", "money", "soulpiece"]:
        if typeof(data[key]) != TYPE_INT or int(data[key]) < 0:
            return false
    if typeof(data["soulpiece_present"]) != TYPE_BOOL:
        return false
    return bool(_gate.call("check_reply", "query", 9003500, {"m_goods_list": data["goods"]}).get("ok", false))

func open_rehearsal(record: RefCounted, data: Dictionary) -> Dictionary:
    if _active:
        return {"ok": false, "reason": "ALREADY_OPEN"}
    if record == null or record.get_script() != RecordScript or bool(record.call("is_packet_bound")) or record.get("m_info") != null:
        return {"ok": false, "reason": "REAL_PLAYER_OR_WRONG_RECORD_FORBIDDEN"}
    if not bool(_gate.call("contract_valid")) or not _state_valid(data):
        return {"ok": false, "reason": "SOURCE_OR_ISOLATED_STATE_INVALID"}
    _record = record
    _isolated = data.duplicate(true)
    _active = true
    return {"ok": true, "status": "OFFLINE_NO_NETWORK"}

func start_session(kind: String, wire_fields: Dictionary, local_buy: Dictionary = {}) -> Dictionary:
    if not _active or _record == null or bool(_record.call("is_packet_bound")) or _record.get("m_info") != null:
        return {"ok": false, "reason": "REAL_PLAYER_FORBIDDEN"}
    if _sessions.has(kind):
        return {"ok": false, "reason": "SOURCE_SAME_NAME_INFLIGHT"}
    var checked: Dictionary = _gate.call("check_request", kind, wire_fields)
    if not bool(checked.get("ok", false)):
        return checked
    if kind == "buy":
        if local_buy.size() != 2 or not local_buy.has_all(["m_cost", "m_price_type"]):
            return {"ok": false, "reason": "LOCAL_COST_TYPE_REQUIRED_NOT_ON_WIRE"}
        if typeof(local_buy["m_cost"]) != TYPE_INT or int(local_buy["m_cost"]) < 0 or int(local_buy["m_cost"]) > 4294967295:
            return {"ok": false, "reason": "LOCAL_COST_INVALID"}
        if typeof(local_buy["m_price_type"]) != TYPE_INT or not [0, 1, 2].has(int(local_buy["m_price_type"])):
            return {"ok": false, "reason": "LOCAL_CURRENCY_NOT_SUPPORTED_BY_HANDLER"}
    elif not local_buy.is_empty():
        return {"ok": false, "reason": "UNEXPECTED_LOCAL_BUY_FIELDS"}
    _next_sid += 1
    var packet: Dictionary = _gate.call("wire_descriptor", kind)
    _sessions[kind] = {"sid": _next_sid, "wire": wire_fields.duplicate(true), "local": local_buy.duplicate(true)}
    return {"ok": true, "session_id": _next_sid, "code": packet["send_code"], "dest": packet["destination"],
        "wire": wire_fields.duplicate(true), "network_sent": false}

func receive_reply(kind: String, sid: int, code: int, packet: Dictionary) -> Dictionary:
    if not _active or not _sessions.has(kind) or int((_sessions[kind] as Dictionary)["sid"]) != sid:
        return {"ok": false, "reason": "NO_MATCHING_LIVE_SESSION"}
    var valid: Dictionary = _gate.call("check_reply", kind, code, packet)
    if not bool(valid.get("ok", false)):
        return {"ok": false, "reason": "WIRE_REFUSED_" + str(valid.get("reason", "INVALID"))}
    if str(valid["status"]) == "SOURCE_NG":
        _sessions.erase(kind)
        _intents.append({"op": "Tools.LogInfo", "kind": kind, "reason": "SOURCE_NG"})
        _intents.append({"op": "RemoveSession", "kind": kind})
        return {"ok": true, "status": "SOURCE_NG_NO_STATE_WRITE", "intent_only": true}
    var next_state: Dictionary = _isolated.duplicate(true)
    var op: Array = []
    var s: Dictionary = _sessions[kind]
    if kind == "query":
        next_state["goods"] = (packet["m_goods_list"] as Array).duplicate(true)
        op.append({"op": "GBaseInfo.SetTimedShopList"})
        op.append({"event": "GBaseInfo.Event_TimedShop_Changed"})
    elif kind == "refresh":
        # Real method AddGold has a nonrollbackable GActive consumption hook.
        next_state["gold"] = int(next_state["gold"]) - 60
        op.append({"op": "GBaseInfo.AddGold", "delta": -60})
        op.append({"event": "GBaseInfo.Event_Gold_Changed"})
        op.append({"external_blocked": "GActive.AddActive4Consume", "amount": 60})
        next_state["goods"] = (packet["m_goods_list"] as Array).duplicate(true)
        op.append({"op": "GBaseInfo.SetTimedShopList"})
        op.append({"event": "GBaseInfo.Event_TimedShop_Changed"})
    elif kind == "buy":
        op.append({"external_blocked": "GMaster.GainItemBatch_StartCoroutine", "gain_items": (packet["m_gain_items"] as Array).size()})
        var cost: int = int((s["local"] as Dictionary)["m_cost"])
        var currency: int = int((s["local"] as Dictionary)["m_price_type"])
        if currency == 0 and cost != 0:
            next_state["gold"] = int(next_state["gold"]) - cost
            op.append({"op": "GBaseInfo.AddGold", "delta": -cost})
            op.append({"event": "GBaseInfo.Event_Gold_Changed"})
            op.append({"external_blocked": "GActive.AddActive4Consume", "amount": cost})
        elif currency == 1 and cost != 0:
            next_state["money"] = int(next_state["money"]) - cost
            op.append({"op": "GBaseInfo.AddMoney", "delta": -cost})
            op.append({"event": "GBaseInfo.Event_Money_Changed"})
        elif currency == 2:
            op.append({"external_blocked": "GItem.DelItem", "cost": cost, "currency": "ITEM_SOULPIECE"})
            if bool(next_state["soulpiece_present"]):
                var rest: int = int(next_state["soulpiece"]) - cost
                next_state["soulpiece"] = maxi(0, rest)
                if rest <= 0:
                    next_state["soulpiece_present"] = false
            op.append({"event": "GItem.Event_ItemList_Changed"})
        var goods_id: int = int((s["wire"] as Dictionary)["m_goods_id"])
        var changed: int = 0
        var goods: Array = next_state["goods"]
        for i in range(goods.size()):
            if int(goods[i]["m_goods_id"]) == goods_id:
                goods[i]["m_purchased"] = true
                changed += 1
        op.append({"op": "SetPurchasedMatchingGoodsId", "matched": changed, "all_matches": true})
        op.append({"op": "GBaseInfo.SetTimedShopList"})
        op.append({"event": "GBaseInfo.Event_TimedShop_Changed"})
        op.append({"external_blocked": "Brocast.ShowMessage", "text": "购买成功", "color": "green"})
    else:
        return {"ok": false, "reason": "UNKNOWN_SESSION"}
    op.append({"op": "RemoveSession", "kind": kind})
    # All structural validation occurs before any isolated dictionary commit.
    _isolated = next_state
    _intents.append_array(op)
    _sessions.erase(kind)
    return {"ok": true, "status": "SOURCE_ORDER_INTENTS_ONLY", "intent_only": true, "operations": op.size()}

func abort_session(kind: String, sid: int) -> bool:
    if not _sessions.has(kind) or int((_sessions[kind] as Dictionary)["sid"]) != sid:
        return false
    _sessions.erase(kind)
    return true

func snapshot() -> Dictionary:
    return _isolated.duplicate(true)

func intents() -> Array:
    return _intents.duplicate(true)

func pending_sessions() -> int:
    return _sessions.size()

func close_rehearsal() -> void:
    _sessions.clear()
    _record = null
    _active = false

func can_send_network_requests() -> bool:
    return false

func can_execute_real_purchase() -> bool:
    return false

func can_bind_master_or_player() -> bool:
    return false

func can_mount_real_ui_or_timer() -> bool:
    return false
