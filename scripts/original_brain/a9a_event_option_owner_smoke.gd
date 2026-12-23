extends SceneTree

const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const FullTimer = preload("res://scripts/original_brain/original_scbaseinfo_full_timer_stage14.gd")
const Events = preload("res://scripts/original_brain/original_timer_event_boundary_stage15.gd")
const Layers = preload("res://scripts/original_brain/original_option_layer_rehearsal_stage15.gd")
const Lifecycle = preload("res://scripts/original_brain/original_scbaseinfo_lifecycle_stage10.gd")

var heard: Array[String] = []
var packet: Dictionary = {}

func _fail(s: String) -> void:
    push_error("A9A_EVENT_OPTION_SMOKE_FAILED " + s)
    quit(2)

func _early(_args: Variant = null) -> void:
    heard.append("priority_-10")

func _mutator(_args: Variant = null) -> void:
    heard.append("priority_+10_mutates_later_field")
    packet["m_level3_roll_card_cd"] = 99

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var options: RefCounted = Layers.new()
    if bool(options.call("load_layers", {}, {}, {"ANTI_ADDICTION": false}, {}, {}, "WRONG")):
        _fail("OPTION_WRONG_TOKEN_ACCEPTED")
        return
    if not bool(options.call("load_layers", {}, {}, {"ANTI_ADDICTION": false}, {}, {"ANTI_ADDICTION": true}, "A9A_EXPLICIT_ISOLATED_OPTION_LAYERS_ONLY")):
        _fail("OPTION_USER_OVERRIDE_REFUSED")
        return
    if options.call("get_effective", "ANTI_ADDICTION") != true or options.call("source_of", "ANTI_ADDICTION") != "UserOption":
        _fail("OPTION_LAYER_ORDER_WRONG")
        return
    if bool(options.call("load_layers", {}, {}, {"ANTI_ADDICTION": false}, {}, {}, "A9A_EXPLICIT_ISOLATED_OPTION_LAYERS_ONLY")):
        _fail("OPTION_SECOND_LOAD_ACCEPTED")
        return
    var defaults: RefCounted = Layers.new()
    if not bool(defaults.call("load_layers", {}, {}, {"ANTI_ADDICTION": false}, {"ANTI_ADDICTION": true}, {"ANTI_ADDICTION": false}, "A9A_EXPLICIT_ISOLATED_OPTION_LAYERS_ONLY")) or defaults.call("get_effective", "ANTI_ADDICTION") != false:
        _fail("USER_OPTION_MUST_WIN_OVER_SDK")
        return
    var sdk_override: RefCounted = Layers.new()
    if not bool(sdk_override.call("load_layers", {}, {}, {"ANTI_ADDICTION": false}, {"ANTI_ADDICTION": true}, {}, "A9A_EXPLICIT_ISOLATED_OPTION_LAYERS_ONLY")) or sdk_override.call("source_of", "ANTI_ADDICTION") != "SdkOption":
        _fail("SDK_OPTION_MUST_WIN_OVER_VERSION")
        return
    var bad: RefCounted = Layers.new()
    if bool(bad.call("load_layers", {}, {}, {"ANTI_ADDICTION": false}, {}, {"ANTI_ADDICTION": "INVALID"}, "A9A_EXPLICIT_ISOLATED_OPTION_LAYERS_ONLY")):
        _fail("INVALID_EFFECTIVE_OPTION_ACCEPTED")
        return

    var record: RefCounted = Record.new()
    packet = {"m_level2_roll_card_cd": 1, "m_level3_roll_card_cd": 2, "m_onlineTime": 0, "m_antAddiction": 0}
    record.call("bind_packet_reference", packet)
    var port: RefCounted = FullTimer.new()
    if not bool(port.call("configure_rehearsal", record, null, {"ANTI_ADDICTION": false}, "A8Z_EXPLICIT_ISOLATED_FULL_TICK_FIXTURE_ONLY")):
        _fail("A8Z_SETUP_FAILED")
        return
    var fence: RefCounted = Events.new()
    var plan: Dictionary = port.call("inspect_next_tick")
    var quiet: Dictionary = fence.call("audit_event_boundary", record, plan)
    if not bool(quiet.get("valid", false)) or not bool(quiet.get("no_callbacks_in_isolated_snapshot", false)) or bool(quiet.get("production_allowed", true)):
        _fail("QUIET_GRAPH_NOT_ATTESTED_ISOLATED_ONLY")
        return
    var early: int = int(record.call("add_listener", "Event_CardRoll_Changed", Callable(self, "_early"), -10))
    var late: int = int(record.call("add_listener", "Event_CardRoll_Changed", Callable(self, "_mutator"), 10))
    var risk: Dictionary = fence.call("audit_event_boundary", record, plan)
    if not bool(risk.get("valid", false)) or int(risk.get("counts", {}).get("Event_CardRoll_Changed", 0)) != 2 or risk.get("untrusted_callback_events", []).size() != 1 or bool(risk.get("production_allowed", true)):
        _fail("LISTENER_SIDE_EFFECT_RISK_NOT_DETECTED")
        return
    if not bool(port.call("tick_rehearsal")):
        _fail("ISOLATED_CALLBACK_REHEARSAL_FAILED")
        return
    # The first event mutates level3 to 99. A8Z's planned write follows it,
    # overwrites that mutation with the already-computed value 1. This proves
    # callback effects are NOT an atomic, safe-to-attach real-player tick.
    if heard != ["priority_-10", "priority_+10_mutates_later_field"] or int(packet["m_level3_roll_card_cd"]) != 1:
        _fail("SOURCE_PRIORITY_OR_PREPLANNED_WRITE_HAZARD_NOT_REPRODUCED " + str(heard))
        return
    record.call("remove_listener", "Event_CardRoll_Changed", early)
    record.call("remove_listener", "Event_CardRoll_Changed", late)
    var cleared: Dictionary = fence.call("audit_event_boundary", record, {"safe": true, "events": ["Event_CardRoll_Changed"]})
    if not bool(cleared.get("no_callbacks_in_isolated_snapshot", false)) or bool(cleared.get("production_allowed", true)):
        _fail("LISTENER_REMOVAL_OR_REAL_GATE_WRONG")
        return
    var owner: Node = Lifecycle.new()
    root.add_child(owner)
    var owned: Dictionary = fence.call("audit_timer_owner", owner)
    if not bool(owned.get("valid", false)) or bool(owned.get("production_allowed", true)) or bool(owned.get("real_tick_attached", true)):
        _fail("A8V_TIMER_OWNER_UNSAFE_HANDOFF")
        return
    owner.queue_free()
    print("A9A_EVENT_OPTION_SMOKE_PASS option_layers=5 user_override=PASS listener_priorities=PASS callback_write_hazard=REPRODUCED A8V_owner=BLOCKED master_blocked=14")
    print("A9A_BOUNDARY source_event_side_effects_not_rollback_safe=1 production_gate_closed=1 no_live_timer=1 no_real_player=1 no_GM=1 no_save=1 no_main=1 no_HUD=1")
    quit(0)
