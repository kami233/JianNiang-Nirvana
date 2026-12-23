extends SceneTree

const RecordScript = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const BusScript = preload("res://scripts/original_brain/original_event_dispatcher.gd")
const ProjectionScript = preload("res://scripts/original_brain/original_timed_shop_ui_projection_stage21.gd")
const AdapterScript = preload("res://scripts/original_brain/original_timed_shop_ui_event_adapter_stage21.gd")
const A9E_Fence = preload("res://scripts/original_brain/original_ui_event_liveness_handoff_fence_stage19.gd")

var _state: Dictionary = {"list": null, "seconds": 1200, "item_lookup": {"8002": {"name": "黄金宝箱", "type": 2}, "8003": {"name": "白银钥匙", "type": 2}, "8004": {"name": "白银宝箱", "type": 2}, "441000005": {"name": "三极管", "type": 0}}}

func _read_state() -> Dictionary:
    return _state

func _assert(ok: bool, error: String) -> bool:
    if not ok:
        push_error("A9G_TIMED_SHOP_UI_SMOKE_FAILED " + error)
        quit(2)
        return false
    return true

func _row(item: int, goods: int, cost: int, currency: int, bought: bool = false) -> Dictionary:
    return {"m_goods_id": goods, "m_item_id": item, "m_item_level": 12, "m_quantity": 2,
        "m_price": cost, "m_price_type": currency, "m_purchased": bought}

func _quarantine(which: String) -> Control:
    var panel: Control = Control.new()
    panel.name = "A9G_QUARANTINE_" + which
    panel.set_meta("a9g_quarantine", true)
    var view: VBoxContainer = VBoxContainer.new()
    view.name = "idItemView"
    panel.add_child(view)
    for label_name in ["idCountBack", "idTip", "idFreeTimes"]:
        var label: Label = Label.new()
        label.name = label_name
        panel.add_child(label)
    var refresh: Button = Button.new()
    refresh.name = "idRefresh"
    refresh.disabled = true # No production action is wired.
    panel.add_child(refresh)
    get_root().add_child(panel)
    return panel

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var record: RefCounted = RecordScript.new()
    var item_bus: RefCounted = BusScript.new()
    var adapter: RefCounted = AdapterScript.new()
    var projector: RefCounted = ProjectionScript.new()
    if not _assert(bool(projector.call("contract_valid")), "SOURCE_CONTRACT_INVALID"):
        return
    if not _assert(record.get("m_info") == null and not bool(record.call("is_packet_bound")), "FAKE_PLAYER_FORBIDDEN"):
        return
    var guard: Control = _quarantine("FIRST")
    var open_result: Dictionary = adapter.call("open_quarantine", record, item_bus, guard, Callable(self, "_read_state"))
    if not _assert(bool(open_result.get("ok", false)) and int(open_result.get("leases", -1)) == 2, "TWO_ORIGINAL_BUSES"):
        return
    var prior_epoch: int = int(open_result["epoch"])
    if not _assert(int(adapter.call("render_count")) == 0 and str((adapter.call("last_result") as Dictionary).get("status", "")) == "QUERY_REQUIRED_BLOCKED", "NIL_LIST_MUST_QUERY_BUT_NOT_NETWORK"):
        return
    _state["list"] = [_row(8002, 1, 60, 0), _row(441000005, 2, 10000, 2, true)]
    record.call("dispatch_event", "Event_TimedShop_Changed")
    var plan: Dictionary = adapter.call("latest_projection")
    if not _assert(str(plan.get("reload_mode", "")) == "reloadData" and int(plan.get("item_count", -1)) == 2, "FIRST_LIST_RELOAD_DATA"):
        return
    if not _assert((guard.get_node("idTip") as Label).text == "消耗60钻石刷新，VIP6可自由召唤神秘商店！" and (guard.get_node("idCountBack") as Label).text == "神秘商店剩余时间：00:20:00", "ORIGINAL_SOURCE_LABELS"):
        return
    var row0: Node = guard.get_node("idItemView/A9G_ROW_0")
    var row1: Node = guard.get_node("idItemView/A9G_ROW_1")
    if not _assert(row0 != null and row1 != null and str((row1.get_node("idCost") as Label).text) == "1万" and (row1.get_node("idLevel") as Label).text == "Lv:12", "CELL_SOURCE_PRICE_AND_LEVEL"):
        return
    if not _assert((row1.get_node("idFinished") as Control).visible and not (row1.get_node("idLianGong") as Button).visible and (row0.get_node("idLianGong") as Button).visible, "PURCHASED_STATE_CELL"):
        return
    _state["seconds"] = 600
    var tick: Dictionary = adapter.call("test_manual_local_clock_without_scheduling")
    if not _assert(bool(tick.get("ok", false)) and str((adapter.call("latest_projection") as Dictionary)["countdown_color"]) == "system", "600_BOUNDARY_SYSTEM"):
        return
    _state["seconds"] = 599
    item_bus.call("dispatch_event", "Event_ItemList_Changed")
    if not _assert(str((adapter.call("latest_projection") as Dictionary)["countdown_color"]) == "red", "599_BOUNDARY_RED_AND_GITEM_BUS"):
        return
    _state["list"] = [_row(8002, 1, 25, 1, true)]
    record.call("dispatch_event", "Event_TimedShop_Changed")
    plan = adapter.call("latest_projection")
    if not _assert(str(plan.get("reload_mode", "")) == "reloadUnPosition" and int(plan.get("item_count", -1)) == 1, "SAME_FIRST_ITEM_RELOAD_UNPOSITION"):
        return
    _state["list"] = [_row(8004, 3, 300, 0)]
    item_bus.call("dispatch_event", "Event_ItemList_Changed")
    plan = adapter.call("latest_projection")
    if not _assert(str(plan.get("reload_mode", "")) == "reloadData" and int(plan.get("first_item_id", -1)) == 8004, "CHANGED_FIRST_ITEM_RELOAD_DATA"):
        return
    var before: int = int(adapter.call("render_count"))
    _state["list"] = []
    record.call("dispatch_event", "Event_TimedShop_Changed")
    var hazard: Dictionary = adapter.call("last_result")
    if not _assert(not bool(hazard.get("ok", true)) and str(hazard.get("reason", "")) == "SOURCE_NIL_FIRST_ITEM_DEREFERENCE" and int(adapter.call("render_count")) == before, "OLD_NONEMPTY_TO_EMPTY_BLOCKED_ATOMICALLY"):
        return
    _state["list"] = [_row(8003, 4, 88, 0)]
    _state["seconds"] = 0
    item_bus.call("dispatch_event", "Event_ItemList_Changed")
    if not _assert(int(adapter.call("token_count")) == 0 and not guard.is_inside_tree(), "EXPIRY_REMOVES_QUARANTINE_OWNER_AND_LEASES"):
        return
    if not _assert(str(guard.get_meta("a9g_expired_broadcast", "")) == "神秘商店已超时", "EXPIRY_BROADCAST_INTENT"):
        return
    var base_bus: RefCounted = record.get("_dispatcher")
    if not _assert(int(base_bus.call("listener_count", "Event_TimedShop_Changed")) == 0 and int(item_bus.call("listener_count", "Event_ItemList_Changed")) == 0, "BOTH_SOURCE_BUS_TOKENS_RELEASED"):
        return
    guard.free()
    before = int(adapter.call("render_count"))
    adapter.call("_on_source_event", null, prior_epoch, "base")
    if not _assert(int(adapter.call("render_count")) == before, "STALE_CALLBACK_BLOCKED"):
        return
    _state["seconds"] = 1200
    var guard2: Control = _quarantine("SECOND")
    open_result = adapter.call("open_quarantine", record, item_bus, guard2, Callable(self, "_read_state"))
    if not _assert(bool(open_result.get("ok", false)) and int(open_result["epoch"]) != prior_epoch, "NEW_EPOCH_REOPENED"):
        return
    before = int(adapter.call("render_count"))
    adapter.call("_on_source_event", null, prior_epoch, "item")
    if not _assert(int(adapter.call("render_count")) == before, "OLD_CALLBACK_NOT_ON_NEW_OWNER"):
        return
    get_root().remove_child(guard2)
    record.call("dispatch_event", "Event_TimedShop_Changed")
    if not _assert(int(adapter.call("token_count")) == 0 and int(adapter.call("render_count")) == before, "TREE_EXIT_CLEANS_LEASES"):
        return
    guard2.free()
    if not _assert(record.get("m_info") == null and not bool(record.call("is_packet_bound")), "PLAYER_NOT_CHANGED"):
        return
    if not _assert(not bool(adapter.call("can_connect_real_timed_shop")) and not bool(adapter.call("can_connect_a8v_timer")) and not bool(adapter.call("can_send_shop_network_requests")), "PRODUCTION_FENCES"):
        return
    if not _assert(not bool(A9E_Fence.new().call("may_connect_live_timer", record)), "A9E_TIMER_FENCE"): return
    print("A9G_TIMED_SHOP_UI_SMOKE_PASS page_ids=5 cell_ids=12 source_buses=2 nil_query=BLOCKED same_first=PASS expire_remove=PASS orphan_tokens=0 master_blocked=14")
    print("A9G_BOUNDARY QUARANTINE_UI_ONLY no_real_timedshop no_real_GItem no_network no_payment no_local_timer no_A8V_timer_hook no_master no_real_player no_GM no_save no_main no_HUD")
    quit(0)
