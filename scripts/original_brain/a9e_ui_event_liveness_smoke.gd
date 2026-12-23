extends SceneTree

const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Bridge = preload("res://scripts/original_brain/original_ui_event_liveness_bridge_stage19.gd")
const Fence = preload("res://scripts/original_brain/original_ui_event_liveness_handoff_fence_stage19.gd")
const A9D_Bridge = preload("res://scripts/original_brain/original_ui_listener_quarantine_lease_stage18.gd")
const A9D_Fence = preload("res://scripts/original_brain/original_ui_listener_handoff_fence_stage18.gd")
const ContractPath: String = "res://legacy_ui/original_brain/A9E_UI_EVENT_ARGUMENT_LIFETIME_CONTRACT.json"

func _fail(reason: String) -> void:
    push_error("A9E_UI_EVENT_LIVENESS_SMOKE_FAILED " + reason)
    quit(2)

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(ContractPath))
    if typeof(raw) != TYPE_DICTIONARY:
        _fail("CONTRACT_UNREADABLE")
        return
    var c: Dictionary = raw
    var rows: Array = c.get("callback_rows", [])
    var dispatches: Array = c.get("dispatch_sites", [])
    if rows.size() != 16 or (c.get("timer_events", []) as Array).size() != 7 or dispatches.size() != 21:
        _fail("SOURCE_COUNTS_INVALID")
        return
    var nil_arity: int = 0
    for entry in rows:
        if ((entry as Dictionary).get("lua_callback_arguments", []) as Array).is_empty():
            nil_arity += 1
    if nil_arity != 13:
        _fail("LUA_ARITY_MATRIX_CHANGED")
        return
    for entry in dispatches:
        if bool((entry as Dictionary).get("explicit_arguments", true)):
            _fail("SOURCE_EVENT_ARGUMENT_CHANGED")
            return
    var record: RefCounted = Record.new()
    var foreign: RefCounted = Record.new()
    var bridge: RefCounted = Bridge.new()
    var fence: RefCounted = Fence.new()
    if bool(record.call("is_packet_bound")) or not bool(bridge.call("source_snapshot").get("valid", false)):
        _fail("RECORD_OR_SOURCE_NOT_ISOLATED")
        return
    var owners: Dictionary = {}
    for entry in rows:
        var owner_name: String = str((entry as Dictionary)["owner"])
        owners[owner_name] = true
    if owners.size() != 9:
        _fail("SOURCE_OWNER_COUNT")
        return
    var guards: Dictionary = {}
    var epochs: Dictionary = {}
    var opened_tokens: int = 0
    for name in owners.keys():
        var node: Node = Node.new()
        node.name = "A9E_Isolated_UI_Guard_" + str(guards.size())
        get_root().add_child(node)
        guards[name] = node
        var opened: Dictionary = bridge.call("open_owner", record, str(name), node)
        if not bool(opened.get("ok", false)):
            _fail("SOURCE_OWNER_OPEN_FAILED " + str(name) + " " + str(opened))
            return
        opened_tokens += int(opened["tokens"])
        epochs[name] = int(opened["epoch"])
    if opened_tokens != 16 or int(bridge.call("owner_count")) != 9:
        _fail("FULL_OWNER_LEASE_COUNT")
        return
    if int(bridge.call("counts_on_a8m_bus", record).get("total", -1)) != 16:
        _fail("A8M_BUS_LISTENER_COUNT")
        return
    var first_owner: String = str(owners.keys()[0])
    if bool(bridge.call("open_owner", record, first_owner, guards[first_owner]).get("ok", true)):
        _fail("DUPLICATE_OWNER_ACCEPTED")
        return
    if bool(bridge.call("open_owner", foreign, "unknown.lua", guards[first_owner]).get("ok", true)):
        _fail("FOREIGN_RECORD_ACCEPTED")
        return
    for ev in c["timer_events"]:
        record.call("dispatch_event", str(ev))
    var logs: Array = bridge.call("observations")
    if logs.size() != 16:
        _fail("ORIGINAL_7_EVENT_DELIVERIES_16")
        return
    for entry in logs:
        var obs: Dictionary = entry
        if str(obs.get("status", "")) != "QUARANTINED_NOT_FORWARDED" or not bool(obs.get("is_nil_payload", false)):
            _fail("LUA_NIL_PAYLOAD_NOT_PRESERVED")
            return
    # Synthetic payload is deliberately NOT a claim that original timer senders supply one.
    bridge.call("clear_observations")
    var synthetic_payload: Dictionary = {"marker": "before"}
    record.call("dispatch_event", "Event_CardRoll_Changed", synthetic_payload)
    synthetic_payload["marker"] = "after"
    logs = bridge.call("observations")
    if logs.size() != 1 or typeof((logs[0] as Dictionary).get("payload", null)) != TYPE_DICTIONARY:
        _fail("SYNTHETIC_PAYLOAD_TYPE_LOST")
        return
    if str(((logs[0] as Dictionary)["payload"] as Dictionary).get("marker", "")) != "after":
        _fail("PAYLOAD_REFERENCE_WAS_COPIED")
        return
    # Remove one of the four PVP listeners while its callback is being dispatched.
    var battle_owner: String = "assets/Model/Play/BattleEnemyList/SCBattleEnemyList.lua"
    bridge.call("clear_observations")
    bridge.call("test_close_owner_from_callback_once", battle_owner)
    record.call("dispatch_event", "Event_PVPPoints_Changed")
    logs = bridge.call("observations")
    if logs.size() != 4 or int(bridge.call("token_count")) != 15:
        _fail("SELF_REMOVE_DURING_DISPATCH_LOST_OTHER_LISTENERS")
        return
    if bool(bridge.call("close_owner", battle_owner).get("ok", true)):
        _fail("CLOSED_OWNER_NOT_INVALIDATED")
        return
    # Reopening yields a new epoch; stale invocations from the old UI must be ignored.
    var main_owner: String = "assets/Model/Play/MainMenu/SCMainMenu.lua"
    var original_epoch: int = int(epochs[main_owner])
    var closed: Dictionary = bridge.call("close_owner", main_owner)
    if not bool(closed.get("ok", false)) or int(closed.get("released", 0)) != 3:
        _fail("MAINMENU_CLOSE_NOT_EXACT")
        return
    var second_guard: Node = Node.new()
    second_guard.name = "A9E_Reopened_MainMenu_Guard"
    get_root().add_child(second_guard)
    var reopened: Dictionary = bridge.call("open_owner", record, main_owner, second_guard)
    if not bool(reopened.get("ok", false)) or int(reopened.get("epoch", 0)) == original_epoch:
        _fail("OWNER_REOPEN_EPOCH")
        return
    bridge.call("clear_observations")
    bridge.call("_on_event", null, main_owner, original_epoch, "Event_TimedShop_Changed", 29)
    if not (bridge.call("observations") as Array).is_empty():
        _fail("STALE_EPOCH_DELIVERED")
        return
    record.call("dispatch_event", "Event_TimedShop_Changed")
    if (bridge.call("observations") as Array).size() != 2:
        _fail("REOPENED_TIMER_EVENT_NOT_DELIVERED")
        return
    # Leaving the scene tree without explicit close must suppress a late callback,
    # and the exact A8M listener token must be released by this quarantine bridge.
    var gold_owner: String = "assets/Model/Play/ActiveGetGold/SCActiveGetGold.lua"
    var gold_guard: Node = guards[gold_owner]
    get_root().remove_child(gold_guard)
    bridge.call("clear_observations")
    record.call("dispatch_event", "Event_JuBaoPen_Changed")
    logs = bridge.call("observations")
    var dropped: int = 0
    for entry in logs:
        if str((entry as Dictionary).get("status", "")) == "DROPPED_DEAD_OWNER":
            dropped += 1
    if dropped != 1 or int(bridge.call("token_count")) != 14:
        _fail("DEAD_SCENE_OWNER_NOT_AUTO_RELEASED")
        return
    if bool(bridge.call("open_owner", record, gold_owner, gold_guard).get("ok", true)):
        _fail("DETACHED_NODE_ALLOWED_TO_REGISTER")
        return
    gold_guard.free()
    var audit: Dictionary = fence.call("audit_handoff", record, bridge)
    if not bool(audit.get("valid", false)) or bool(audit.get("production_ready", true)):
        _fail("A9E_FENCE_DID_NOT_BLOCK_LIVE_HANDOFF")
        return
    if bool(fence.call("may_forward_real_ui", main_owner, "Event_TimedShop_Changed")) or bool(fence.call("may_connect_live_timer", record)):
        _fail("PRODUCTION_GATE_BYPASSED")
        return
    var a9d: Dictionary = A9D_Fence.new().audit_handoff(record, A9D_Bridge.new())
    if not bool(a9d.get("valid", false)) or bool(a9d.get("production_ready", true)):
        _fail("A9D_PREVIOUS_LIFECYCLE_FENCE_CHANGED")
        return
    if int(bridge.call("close_all")) != 14 or int(bridge.call("owner_count")) != 0:
        _fail("ALL_OWNERS_CLOSE_NOT_EXACT")
        return
    if int(bridge.call("counts_on_a8m_bus", record).get("total", -1)) != 0:
        _fail("A8M_EVENT_BUS_LEAK")
        return
    print("A9E_UI_EVENT_LIVENESS_SMOKE_PASS source_owners=9 registrations=54 timer_callbacks=16 lua_nil_dispatch=21 callback_self_close=PASS stale_epoch=BLOCKED dead_owner=RELEASED master_blocked=14")
    print("A9E_BOUNDARY NODE_GUARD_REHEARSAL_ONLY no_real_ui_callbacks no_lua_owners no_A8V_timer_hook no_master no_real_player no_GM no_save no_main no_HUD")
    quit(0)
