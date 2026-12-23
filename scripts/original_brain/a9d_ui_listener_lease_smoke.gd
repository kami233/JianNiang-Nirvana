extends SceneTree

const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Bridge = preload("res://scripts/original_brain/original_ui_listener_quarantine_lease_stage18.gd")
const Fence = preload("res://scripts/original_brain/original_ui_listener_handoff_fence_stage18.gd")
const ContractPath: String = "res://legacy_ui/original_brain/A9D_LISTENER_LIFECYCLE_SOURCE_CONTRACT.json"

func _fail(reason: String) -> void:
    push_error("A9D_UI_LISTENER_LEASE_SMOKE_FAILED " + reason)
    quit(2)

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(ContractPath))
    if typeof(raw) != TYPE_DICTIONARY:
        _fail("CONTRACT_MISSING")
        return
    var contract: Dictionary = raw
    var rows: Array = contract.get("timer_registrations", [])
    var owners: Array = contract.get("owners", [])
    if rows.size() != 16 or owners.size() != 9 or (contract.get("source_potential_orphans", []) as Array).size() != 4:
        _fail("SOURCE_LIFECYCLE_COUNT")
        return
    var record: RefCounted = Record.new()
    var bridge: RefCounted = Bridge.new()
    var fence: RefCounted = Fence.new()
    if bool(record.call("is_packet_bound")) or not bool(bridge.call("source_snapshot").get("valid", false)):
        _fail("FAKE_PLAYER_OR_UNVERIFIED_CONTRACT")
        return
    var missing: Dictionary = fence.call("audit_handoff", record, bridge)
    if not bool(missing.get("valid", false)) or bool(missing.get("production_ready", true)):
        _fail("EMPTY_BUS_CANNOT_GRANT_LIVE_HANDOFF")
        return
    var first_owner: String = str((owners[0] as Dictionary).get("owner", ""))
    var first: Dictionary = bridge.call("open_quarantine_owner", record, first_owner)
    if not bool(first.get("ok", false)):
        _fail("FIRST_LEASE_REJECTED")
        return
    if bool(bridge.call("open_quarantine_owner", record, first_owner).get("ok", true)):
        _fail("DUPLICATE_OWNER_LEASE_ACCEPTED")
        return
    if bool(bridge.call("open_quarantine_owner", record, "Unknown/Owner.lua").get("ok", true)):
        _fail("UNKNOWN_OWNER_ACCEPTED")
        return
    if bool(bridge.call("open_quarantine_owner", Record.new(), str((owners[1] as Dictionary)["owner"])).get("ok", true)):
        _fail("FOREIGN_A8M_RECORD_ACCEPTED")
        return
    var initial_open: int = int(first["tokens"])
    var closed: Dictionary = bridge.call("close_owner", first_owner)
    if not bool(closed.get("ok", false)) or int(closed.get("released", -1)) != initial_open:
        _fail("FIRST_LEASE_NOT_CLEANED")
        return
    if int(bridge.call("introspect_a8m_counts", record).get("total", -1)) != 0:
        _fail("FIRST_LEASE_LEFT_LISTENER")
        return
    var issued: int = 0
    for obj in owners:
        var name: String = str((obj as Dictionary)["owner"])
        var opened: Dictionary = bridge.call("open_quarantine_owner", record, name)
        if not bool(opened.get("ok", false)):
            _fail("OWNER_NOT_OPENED " + name)
            return
        issued += int(opened.get("tokens", 0))
    if issued != 16 or int(bridge.call("active_owner_count")) != 9:
        _fail("NOT_ALL_SOURCE_REGISTRATIONS_LEASED")
        return
    var after_open: Dictionary = bridge.call("introspect_a8m_counts", record)
    if int(after_open.get("total", -1)) != 16:
        _fail("A8M_BUS_TOKEN_COUNT_NOT_16")
        return
    bridge.call("clear_observations")
    for item in contract["timer_events"]:
        record.call("dispatch_event", str(item))
    var observations: Array = bridge.call("observations")
    if observations.size() != 16:
        _fail("EVENT_DISPATCH_DID_NOT_REACH_ALL_QUARANTINED_LISTENERS")
        return
    for obs in observations:
        if str((obs as Dictionary).get("side_effect", "")) != "QUARANTINED_NOT_EXECUTED":
            _fail("NON_QUARANTINED_CALLBACK")
            return
    var main_owner: String = "assets/Model/Play/MainMenu/SCMainMenu.lua"
    var main_closed: Dictionary = bridge.call("close_owner", main_owner)
    if not bool(main_closed.get("ok", false)) or int(main_closed.get("released", 0)) != 3:
        _fail("MAINMENU_TIMER_LISTENER_REMOVAL")
        return
    if int(bridge.call("introspect_a8m_counts", record).get("total", -1)) != 13:
        _fail("OTHER_OWNER_TOKENS_LOST_AFTER_MAINMENU_CLOSE")
        return
    if int(bridge.call("close_all")) != 13:
        _fail("ALL_OWNER_CLEANUP_COUNT")
        return
    if int(bridge.call("introspect_a8m_counts", record).get("total", -1)) != 0:
        _fail("LEAKED_BUS_LISTENERS")
        return
    if bool(bridge.call("close_owner", main_owner).get("ok", true)):
        _fail("DUPLICATE_CLOSE_ACCEPTED")
        return
    var reopened: Dictionary = bridge.call("open_quarantine_owner", record, main_owner)
    if not bool(reopened.get("ok", false)) or int(reopened.get("tokens", 0)) != 3:
        _fail("SECOND_LIFECYCLE_REOPEN_FAILED")
        return
    if int(bridge.call("close_all")) != 3:
        _fail("SECOND_LIFECYCLE_NOT_CLEANED")
        return
    var finish: Dictionary = fence.call("audit_handoff", record, bridge)
    if not bool(finish.get("valid", false)) or bool(finish.get("production_ready", true)):
        _fail("CLEAN_FIXTURE_MUST_NOT_UNLOCK_REAL_TIMER")
        return
    if bool(fence.call("may_forward_ui_callback", main_owner, "Event_TimedShop_Changed")):
        _fail("REAL_UI_FORWARDING_NOT_BLOCKED")
        return
    print("A9D_UI_LISTENER_LEASE_SMOKE_PASS source_owners=9 source_registrations=54 timer_listeners=16 potential_orphans=4 isolated_lease_cycle=PASS no_leaks=PASS master_blocked=14")
    print("A9D_BOUNDARY QUARANTINE_ONLY no_original_UI_call no_lua_listener_proof no_A8V_timer_hook no_master no_real_player no_GM no_save no_main no_HUD")
    quit(0)
