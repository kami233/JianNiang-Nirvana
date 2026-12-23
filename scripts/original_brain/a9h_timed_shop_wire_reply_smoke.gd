extends SceneTree

const RecordScript = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const GateScript = preload("res://scripts/original_brain/original_timed_shop_wire_gate_stage22.gd")
const RehearsalScript = preload("res://scripts/original_brain/original_timed_shop_reply_rehearsal_stage22.gd")

func _ok(value: bool, label: String) -> bool:
    if not value:
        push_error("A9H_TIMED_SHOP_WIRE_REPLY_SMOKE_FAILED " + label)
        quit(2)
        return false
    return true

func _goods(id: int, bought: bool = false, price: int = 90, currency: int = 0) -> Dictionary:
    return {"m_goods_id": id, "m_item_id": 8002, "m_item_level": 2,
        "m_quantity": 1, "m_price": price, "m_price_type": currency, "m_purchased": bought}

func _reward(id: int = 8003) -> Dictionary:
    return {"m_type": 2, "m_item_id": id, "m_item_inst_id": 10101, "m_level": 1}

func _events(entries: Array) -> Array:
    var found: Array = []
    for entry in entries:
        if entry.has("event"):
            found.append(entry["event"])
    return found

func _ops(entries: Array) -> Array:
    var found: Array = []
    for entry in entries:
        if entry.has("op"):
            found.append(entry["op"])
        elif entry.has("external_blocked"):
            found.append(entry["external_blocked"])
    return found

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var gate: RefCounted = GateScript.new()
    if not _ok(bool(gate.call("contract_valid")), "CONTRACT_NOT_READY"): return
    for kind in ["query", "refresh", "buy"]:
        var desc: Dictionary = gate.call("wire_descriptor", kind)
        if not _ok(int(desc.get("destination", -1)) == 122 and int(desc.get("failure_code", -1)) == 2, "DESTINATION_AND_ERROR_CODE"): return
    if not _ok(int(gate.call("wire_descriptor", "query")["send_code"]) == 1420 and int(gate.call("wire_descriptor", "refresh")["send_code"]) == 1422 and int(gate.call("wire_descriptor", "buy")["send_code"]) == 1421, "SOURCE_SEND_CODES"): return
    if not _ok(bool(gate.call("check_request", "query", {}).get("ok", false)) and bool(gate.call("check_request", "refresh", {}).get("ok", false)), "EMPTY_QUERY_REFRESH_WIRE"): return
    if not _ok(bool(gate.call("check_request", "buy", {"m_goods_id": 11}).get("ok", false)), "BUY_UINT_GOODS_ONLY"): return
    if not _ok(not bool(gate.call("check_request", "buy", {"m_goods_id": 11, "m_cost": 90}).get("ok", false)), "LOCAL_COST_MUST_NOT_APPEAR_ON_WIRE"): return
    if not _ok(not bool(gate.call("check_request", "buy", {"m_goods_id": -1}).get("ok", false)) and not bool(gate.call("check_request", "buy", {"m_goods_id": 4294967296}).get("ok", false)), "UINT_RANGE_REJECT"): return
    if not _ok(bool(gate.call("check_reply", "query", 9003500, {"m_goods_list": [_goods(11)]}).get("ok", false)) and bool(gate.call("check_reply", "buy", 9002013, {"m_gain_items": [_reward()]}).get("ok", false)), "SOURCE_SUCCESS_REPLY_SCHEMAS"): return
    var invalid_item: Dictionary = _goods(11)
    invalid_item["m_quantity"] = 256
    if not _ok(not bool(gate.call("check_reply", "query", 9003500, {"m_goods_list": [invalid_item]}).get("ok", false)), "UCHAR_RANGE_REJECT"): return
    invalid_item = _goods(11)
    invalid_item["additional"] = 1
    if not _ok(not bool(gate.call("check_reply", "query", 9003500, {"m_goods_list": [invalid_item]}).get("ok", false)), "EXTRA_REPLY_FIELD_REJECT"): return
    if not _ok(not bool(gate.call("check_reply", "buy", 9003500, {"m_goods_list": []}).get("ok", false)), "WRONG_OPERATION_REPLY_REJECT"): return
    if not _ok(bool(gate.call("check_reply", "buy", 2, {}).get("ok", false)) and not bool(gate.call("check_reply", "buy", 2, {"unexpected": 1}).get("ok", false)), "NG_EMPTY_PACKET_ONLY"): return

    var record: RefCounted = RecordScript.new()
    var engine: RefCounted = RehearsalScript.new()
    var data: Dictionary = {"gold": 200, "money": 300, "soulpiece": 40,
        "soulpiece_present": true, "goods": []}
    if not _ok(bool(engine.call("open_rehearsal", record, data).get("ok", false)), "QUARANTINE_OPEN"): return
    if not _ok(record.get("m_info") == null and not bool(record.call("is_packet_bound")), "NO_FAKE_PLAYER_BINDING"): return
    var q: Dictionary = engine.call("start_session", "query", {})
    var qid: int = int(q.get("session_id", -1))
    if not _ok(bool(q.get("ok", false)) and int(q["code"]) == 1420 and not bool(q["network_sent"]), "QUERY_NOT_SENT"): return
    if not _ok(not bool(engine.call("start_session", "query", {}).get("ok", false)), "SAME_NAME_SESSION_BLOCKED"): return
    var invalid_before: Dictionary = engine.call("snapshot")
    if not _ok(not bool(engine.call("receive_reply", "query", qid, 9002013, {"m_gain_items": []}).get("ok", false)) and engine.call("snapshot") == invalid_before and int(engine.call("pending_sessions")) == 1, "INVALID_REPLY_CANNOT_MUTATE_OR_CONSUME"): return
    var qresult: Dictionary = engine.call("receive_reply", "query", qid, 9003500, {"m_goods_list": [_goods(11), _goods(11)]})
    if not _ok(bool(qresult.get("ok", false)) and (engine.call("snapshot") as Dictionary)["goods"].size() == 2, "QUERY_SETS_LIST"): return
    if not _ok(_events(engine.call("intents")) == ["GBaseInfo.Event_TimedShop_Changed"], "QUERY_EVENT_ORDER"): return
    if not _ok(not bool(engine.call("receive_reply", "query", qid, 9003500, {"m_goods_list": []}).get("ok", false)), "DUPLICATE_REPLY_BLOCKED"): return

    var r: Dictionary = engine.call("start_session", "refresh", {})
    var rid: int = int(r.get("session_id", -1))
    if not _ok(bool(r.get("ok", false)) and int(r["code"]) == 1422, "REFRESH_NO_REQUEST_FIELDS"): return
    var r_before: int = engine.call("intents").size()
    if not _ok(bool(engine.call("receive_reply", "refresh", rid, 9003500, {"m_goods_list": [_goods(11), _goods(11)]}).get("ok", false)), "REFRESH_REPLY"): return
    var r_log: Array = engine.call("intents")
    var r_new: Array = r_log.slice(r_before)
    if not _ok(_events(r_new) == ["GBaseInfo.Event_Gold_Changed", "GBaseInfo.Event_TimedShop_Changed"] and int((engine.call("snapshot") as Dictionary)["gold"]) == 140, "REFRESH_GOLD_BEFORE_LIST"): return
    if not _ok(_ops(r_new) == ["GBaseInfo.AddGold", "GActive.AddActive4Consume", "GBaseInfo.SetTimedShopList", "RemoveSession"], "REFRESH_EXTERNAL_SIDE_EFFECT_LEDGER"): return

    var b: Dictionary = engine.call("start_session", "buy", {"m_goods_id": 11}, {"m_cost": 90, "m_price_type": 0})
    var bid: int = int(b.get("session_id", -1))
    if not _ok(bool(b.get("ok", false)) and (b["wire"] as Dictionary).size() == 1 and not (b["wire"] as Dictionary).has("m_cost"), "BUY_LOCAL_PRICE_NOT_ON_WIRE"): return
    var b_before: int = engine.call("intents").size()
    if not _ok(bool(engine.call("receive_reply", "buy", bid, 9002013, {"m_gain_items": [_reward()]}).get("ok", false)), "BUY_GAIN_REPLY"): return
    var b_log: Array = (engine.call("intents") as Array).slice(b_before)
    if not _ok(_ops(b_log) == ["GMaster.GainItemBatch_StartCoroutine", "GBaseInfo.AddGold", "GActive.AddActive4Consume", "SetPurchasedMatchingGoodsId", "GBaseInfo.SetTimedShopList", "Brocast.ShowMessage", "RemoveSession"], "BUY_SOURCE_CAUSAL_ORDER"): return
    if not _ok(_events(b_log) == ["GBaseInfo.Event_Gold_Changed", "GBaseInfo.Event_TimedShop_Changed"], "BUY_EVENT_ORDER"): return
    var post_buy: Dictionary = engine.call("snapshot")
    if not _ok(int(post_buy["gold"]) == 50 and bool(post_buy["goods"][0]["m_purchased"]) and bool(post_buy["goods"][1]["m_purchased"]), "DUPLICATE_GOODS_ID_MARKS_ALL"): return
    if not _ok(int(b_log[0].get("gain_items", -1)) == 1 and b_log[0].has("external_blocked"), "ASYNC_GAIN_NOT_FAKED"): return

    var ng: Dictionary = engine.call("start_session", "buy", {"m_goods_id": 12}, {"m_cost": 200, "m_price_type": 1})
    var before_ng: Dictionary = engine.call("snapshot")
    if not _ok(bool(engine.call("receive_reply", "buy", int(ng["session_id"]), 2, {}).get("ok", false)) and engine.call("snapshot") == before_ng and int(engine.call("pending_sessions")) == 0, "BUY_NG_NO_WRITE_SESSION_REMOVED"): return
    var money: Dictionary = engine.call("start_session", "buy", {"m_goods_id": 12}, {"m_cost": 100, "m_price_type": 1})
    if not _ok(bool(engine.call("receive_reply", "buy", int(money["session_id"]), 9002013, {"m_gain_items": []}).get("ok", false)) and int((engine.call("snapshot") as Dictionary)["money"]) == 200, "MONEY_BUY_DEBIT"): return
    var item: Dictionary = engine.call("start_session", "buy", {"m_goods_id": 12}, {"m_cost": 20, "m_price_type": 2})
    var item_before: int = engine.call("intents").size()
    if not _ok(bool(engine.call("receive_reply", "buy", int(item["session_id"]), 9002013, {"m_gain_items": []}).get("ok", false)), "SOULPIECE_BUY"): return
    var item_log: Array = (engine.call("intents") as Array).slice(item_before)
    if not _ok(_events(item_log) == ["GItem.Event_ItemList_Changed", "GBaseInfo.Event_TimedShop_Changed"] and int((engine.call("snapshot") as Dictionary)["soulpiece"]) == 20, "TWO_BUSES_ITEM_BEFORE_SHOP"): return
    if not _ok(_ops(item_log).has("GItem.DelItem"), "ITEM_EXTERNAL_DEPENDENCY_RETAINED"): return
    var bad: Dictionary = engine.call("start_session", "query", {})
    var badid: int = int(bad["session_id"])
    if not _ok(bool(engine.call("abort_session", "query", badid)) and not bool(engine.call("receive_reply", "query", badid, 9003500, {"m_goods_list": []}).get("ok", false)), "STALE_AFTER_ABORT_BLOCKED"): return
    engine.call("close_rehearsal")
    if not _ok(int(engine.call("pending_sessions")) == 0 and record.get("m_info") == null, "NO_PLAYER_OR_PENDING_SESSIONS"): return
    if not _ok(not bool(gate.call("can_encode_or_send_network")) and not bool(engine.call("can_send_network_requests")) and not bool(engine.call("can_execute_real_purchase")) and not bool(engine.call("can_bind_master_or_player")) and not bool(engine.call("can_mount_real_ui_or_timer")), "PRODUCTION_BOUNDARIES"): return
    print("A9H_TIMED_SHOP_WIRE_REPLY_SMOKE_PASS send_codes=1420,1422,1421 reply_codes=9003500,9002013 ng=2 wire_buy=UINT_goods_id_only isolated_sessions=PASS source_order_intents=PASS master_blocked=14")
    print("A9H_BOUNDARY WIRE_AND_REPLY_QUARANTINE_ONLY no_real_network no_purchase no_reward_coroutine no_real_model no_A8V_hook no_master no_player no_GM no_save no_main no_HUD")
    quit(0)
