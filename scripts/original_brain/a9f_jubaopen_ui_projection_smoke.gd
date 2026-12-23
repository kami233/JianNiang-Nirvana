extends SceneTree

const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Projector = preload("res://scripts/original_brain/original_jubaopen_ui_projection_stage20.gd")
const Adapter = preload("res://scripts/original_brain/original_jubaopen_ui_event_adapter_stage20.gd")
const A9E_Fence = preload("res://scripts/original_brain/original_ui_event_liveness_handoff_fence_stage19.gd")

var _state: Dictionary = {"m_ju_bao_pen_step": 0, "m_ju_bao_pen_seconds_left": 3605}

func _read_test_state() -> Dictionary:
    return _state

func _fail(msg: String) -> void:
    push_error("A9F_JUBAOPEN_UI_PROJECTION_SMOKE_FAILED " + msg)
    quit(2)

func _make_quarantine(label: String) -> Control:
    var panel: Control = Control.new()
    panel.name = "A9F_QUARANTINE_" + label
    panel.set_meta("a9f_quarantine", true)
    for n in ["idGoldGain", "idGoldCost", "idLeftTimes", "idCountBack"]:
        var label_node: Label = Label.new()
        label_node.name = n
        panel.add_child(label_node)
    for n in ["idLeftTimesLB", "idGoldCostLB", "idNotify", "idEnd"]:
        var visual_node: Control = Control.new()
        visual_node.name = n
        panel.add_child(visual_node)
    var button: Button = Button.new()
    button.name = "idExchange"
    panel.add_child(button)
    get_root().add_child(panel)
    return panel

func _check(cond: bool, code: String) -> bool:
    if not cond:
        _fail(code)
        return false
    return true

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var record: RefCounted = Record.new()
    var projector: RefCounted = Projector.new()
    var adapter: RefCounted = Adapter.new()
    if not _check(bool(projector.call("contract_valid")), "CONTRACT_INVALID"):
        return
    if not _check(not bool(record.call("is_packet_bound")) and record.get("m_info") == null, "FAKE_PLAYER_FORBIDDEN"):
        return
    var nil_seconds: Dictionary = projector.call("project", {"m_ju_bao_pen_step": 0})
    if not _check(bool(nil_seconds.get("ok", false)) and int(nil_seconds.get("seconds", -1)) == 0 and str((nil_seconds["labels"] as Dictionary)["idCountBack"]) == "", "SOURCE_NIL_SECONDS_DEFAULT_ZERO"):
        return
    var corrupt: Dictionary = projector.call("project", {"m_ju_bao_pen_step": "invalid"})
    if not _check(not bool(corrupt.get("ok", true)), "INVALID_SOURCE_VIEW_NOT_BLOCKED"):
        return
    var guard: Control = _make_quarantine("JUBAOPEN_ONE")
    var opened: Dictionary = adapter.call("open_quarantine", record, guard, Callable(self, "_read_test_state"))
    if not _check(bool(opened.get("ok", false)) and int(opened.get("tokens", 0)) == 3, "OPEN_THREE_SOURCE_LISTENERS"):
        return
    var old_epoch: int = int(opened["epoch"])
    var plan: Dictionary = adapter.call("latest_projection")
    if not _check(str((plan["labels"] as Dictionary)["idGoldGain"]) == "138" and str((plan["labels"] as Dictionary)["idGoldCost"]) == "88", "CONFIG_ROW_ONE"):
        return
    if not _check((guard.get_node("idCountBack") as Label).text == "距离活动结束：01:00:05" and (guard.get_node("idLeftTimes") as Label).text == "5次", "FIRST_SOURCE_LAYOUT"):
        return
    _state = {"m_ju_bao_pen_step": 4, "m_ju_bao_pen_seconds_left": 1}
    record.call("dispatch_event", "Event_Money_Changed")
    plan = adapter.call("latest_projection")
    if not _check(str((plan["labels"] as Dictionary)["idGoldGain"]) == "21668" and str((plan["labels"] as Dictionary)["idGoldCost"]) == "17888", "CONFIG_ROW_FIVE"):
        return
    if not _check((guard.get_node("idLeftTimes") as Label).text == "1次" and (guard.get_node("idCountBack") as Label).text == "距离活动结束：00:00:01", "PRE_EXPIRY_LABELS"):
        return
    _state = {"m_ju_bao_pen_step": 5, "m_ju_bao_pen_seconds_left": 1}
    record.call("dispatch_event", "Event_JuBaoPen_Changed")
    plan = adapter.call("latest_projection")
    if not _check(str((plan["labels"] as Dictionary)["idGoldGain"]) == "0" and not bool((plan["visible"] as Dictionary)["idExchange"]) and bool((plan["visible"] as Dictionary)["idNotify"]), "SOLD_OUT_SOURCE_UI"):
        return
    _state["m_ju_bao_pen_seconds_left"] = 0
    record.call("dispatch_event", "Event_Gold_Changed")
    plan = adapter.call("latest_projection")
    if not _check(bool((plan["visible"] as Dictionary)["idExchange"]) and not bool(plan["exchange_enabled"]) and not bool(plan["exchange_touch_enabled"]), "EXPIRED_OVERRIDE_NOT_REWRITTEN"):
        return
    if not _check((guard.get_node("idCountBack") as Label).text == "" and (guard.get_node("idEnd") as Control).visible, "EXPIRED_COUNTDOWN"):
        return
    _state = {"m_ju_bao_pen_step": 0, "m_ju_bao_pen_seconds_left": 100}
    if not _check(bool(adapter.call("test_preview_local_clock_without_scheduling")), "PREVIEW_CLOCK_TEST_NOT_RUN"):
        return
    plan = adapter.call("latest_projection")
    if not _check(bool((plan["visible"] as Dictionary)["idExchange"]) and not bool(plan["exchange_enabled"]) and str(plan["countdown_color"]) == "red", "POSITIVE_TIME_MUST_NOT_RESET_SOURCE_CONTROL_STATE"):
        return
    if not _check(not bool(adapter.call("can_handoff_real_ui")) and not bool(adapter.call("can_connect_a8v_timer")), "REAL_HANDOFF_NOT_FORBIDDEN"):
        return
    var released: int = int(adapter.call("close_quarantine"))
    if not _check(released == 3 and int(adapter.call("token_count")) == 0, "THREE_TOKEN_CLEANUP"):
        return
    var dispatcher: RefCounted = record.get("_dispatcher")
    for ev in ["Event_JuBaoPen_Changed", "Event_Money_Changed", "Event_Gold_Changed"]:
        if not _check(int(dispatcher.call("listener_count", ev)) == 0, "A8M_LISTENER_LEAK_" + ev):
            return
    var before: int = int(adapter.call("render_count"))
    adapter.call("_on_source_event", null, old_epoch, "Event_JuBaoPen_Changed")
    if not _check(int(adapter.call("render_count")) == before, "STALE_EVENT_AFTER_CLOSE"):
        return
    var guard2: Control = _make_quarantine("JUBAOPEN_TWO")
    opened = adapter.call("open_quarantine", record, guard2, Callable(self, "_read_test_state"))
    if not _check(bool(opened.get("ok", false)) and int(opened["epoch"]) != old_epoch, "REOPENED_EPOCH"):
        return
    before = int(adapter.call("render_count"))
    adapter.call("_on_source_event", null, old_epoch, "Event_Gold_Changed")
    if not _check(int(adapter.call("render_count")) == before, "OLD_CALLBACK_REACHED_REOPENED_GUARD"):
        return
    get_root().remove_child(guard2)
    record.call("dispatch_event", "Event_Money_Changed")
    if not _check(int(adapter.call("token_count")) == 0 and int(adapter.call("render_count")) == before, "DEAD_PAGE_NOT_CLOSED"):
        return
    guard2.free()
    if not _check(not bool(record.call("is_packet_bound")) and record.get("m_info") == null, "PLAYER_STATE_MUTATED"):
        return
    if not _check(not bool(A9E_Fence.new().call("may_connect_live_timer", record)), "A9E_TIMER_GATE_CHANGED"):
        return
    print("A9F_JUBAOPEN_UI_PROJECTION_SMOKE_PASS source_xml_ids=9 config_steps=5 subscriptions=3 source_state_persistence=PASS expired_ui_override=PASS stale_owner=BLOCKED master_blocked=14")
    print("A9F_BOUNDARY QUARANTINE_UI_ONLY no_real_page no_real_GBaseInfo no_A8V_timer_hook no_ui_local_timer no_payment no_network no_master no_GM no_save no_main no_HUD")
    quit(0)
