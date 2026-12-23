extends RefCounted

# Private orchestration only. Existing ports remain unchanged; their private
# guard Record must never be bound. BaseInfo binds a separate private clone.
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Bus = preload("res://scripts/original_brain/original_event_dispatcher.gd")
const Base = preload("res://scripts/original_brain/original_scbaseinfo_onloaded_adapter_stage9.gd")
const Partition = preload("res://scripts/original_brain/original_master_item_partition_stage7.gd")
const Item = preload("res://scripts/original_brain/original_scitem_port_stage7.gd")
const Chip = preload("res://scripts/original_brain/original_scchip_port_stage8.gd")
const Recipe = preload("res://scripts/original_brain/original_screcipe_port_stage7.gd")
const Owner = preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Pure = preload("res://scripts/original_brain/original_master_pure_loaders_stage44.gd")
const Remaining = preload("res://scripts/original_brain/original_master_remaining_loaders_stage45.gd")
const Gate = preload("res://scripts/original_brain/original_master_unified_gate_stage46.gd")
const CONTRACT = "res://legacy_ui/original_brain/A10F_UNIFIED_STARTUP_SOURCE_CONTRACT.json"
const ORDER = ["SCBaseInfo", "SCItem", "SCChip", "SCRecipe", "SCFightCounter", "SCFightStar", "SCCard", "SCFabao", "SCForm", "SCTask", "SCMail", "SCActive", "SCBook", "SCBattle"]
const EVENTS = ["Event_BaseInfo_Changed", "Event_ItemList_Loaded", "Event_ChipList_Changed", "Event_RecipeList_Changed", "Event_FightCounter_Changed", "Event_FightStar_Changed", "Event_CardList_Changed", "Event_FabaoList_Changed", "Event_Form_Changed", "Event_TaskList_Changed", "Event_MailList_Changed", "Event_ActiveList_Changed", "Event_FabaoBook_Changed", "Event_CardBook_Changed", "Event_Battle_Changed"]
const NESTED = {"m_other_item_set":"m_items", "m_recipe_set":"m_recipe_ids", "m_fight_counter_set":"m_fight_counters", "m_card_set":"m_cards", "m_fabao_set":"m_fabaos", "m_form_set":"m_forms", "m_task_set":"m_tasks", "m_mail_box":"m_mails", "m_activity_set":"m_activities"}
const ROOT_KEYS = ["m_fabao_book", "m_card_book", "m_cardbook_damagestatus", "m_first_card_id", "m_first_fabao_id", "m_copy_map_stars", "m_copy_map_rewards_taken_flags", "m_country_fight_map_stars", "m_level2_copy_map_stars", "m_level2_copy_map_rewards_taken_flags"]
class TestAccount:
    extends RefCounted
    var trace: Array
    func _init(t: Array) -> void:
        trace = t
    func setLevel(value: int) -> void:
        trace.append(["TDCCAccount.setLevel", value])
    func setAccountName(value: String) -> void:
        trace.append(["TDCCAccount.setAccountName", value])

var _phase: String = "UNCONFIGURED"
var last_error: String = "UNCONFIGURED"
var _wire: Dictionary = {}
var _record: RefCounted
var _guard: RefCounted
var _bus: RefCounted
var _base: RefCounted
var _item: RefCounted
var _chip: RefCounted
var _recipe: RefCounted
var _owner: RefCounted
var _pure: RefCounted
var _remaining: RefCounted
var _tokens: Dictionary = {}
var _events: Array = []
var _models_done: Array = []
var _trace: Array = []
var _mock_trace: Array = []
var _event_states: Dictionary = {}
var _unknown: Array = []
var _fail_account: bool = false
var _gap_count: int = 0

func _fail(reason: String) -> bool:
    last_error = reason
    return false

func _preflight_fail(reason: String) -> bool:
    _phase = "PREPARE_FAILED_NO_RETRY"
    return _fail(reason)

func _account(account_name: String) -> Variant:
    _mock_trace.append(["TDCCAccount.setAccount", account_name])
    if _fail_account: return null
    return TestAccount.new(_mock_trace)

func _sdk() -> void:
    _mock_trace.append(["SDKLogin.OnEnterGame"])

func _pay() -> void:
    _mock_trace.append(["SCPay.OnEnterGame"])

func _observe(args: Variant, event_name: String) -> void:
    _events.append(event_name)
    _trace.append(["EVENT", event_name])
    # Only inspect existing state; never invoke real listeners or change assets.
    match event_name:
        "Event_BaseInfo_Changed":
            _event_states[event_name] = {"icon": _record.get("m_info").get("m_icon"), "item_loaded": _item.call("is_loaded")}
        "Event_ItemList_Loaded":
            _event_states[event_name] = {"quantity": _item.call("get_item_num", 8001), "chip_loaded": _chip.call("is_loaded")}
        "Event_CardList_Changed":
            var cards: Array = _owner.get("_cards")
            var bag: Array = _owner.get("_bag")
            _event_states[event_name] = {"first_card": cards[0].duplicate(true) if not cards.is_empty() else {}, "first_bag": bag[0].duplicate(true) if not bag.is_empty() else {}, "runtime_forms": _owner.call("status").get("runtime_forms")}
        "Event_FabaoList_Changed":
            var bag: Array = _owner.get("_bag")
            _event_states[event_name] = {"first_bag": bag[0].duplicate(true) if not bag.is_empty() else {}, "runtime_forms": _owner.call("status").get("runtime_forms")}
        "Event_Form_Changed":
            _event_states[event_name] = _owner.call("runtime_form", 1).duplicate(true)
        "Event_TaskList_Changed":
            _event_states[event_name] = {"tip_remaining_ms": _remaining.call("status").get("tip_remaining_ms")}
    # All these original startup events carry nil in the selected fixture.
    if args != null: _event_states["unexpected_args"] = true

func _stage_master_owner_subset() -> Dictionary:
    return _owner.call("stage_isolated_subset", _wire["m_card_set"]["m_cards"], _wire["m_fabao_set"]["m_fabaos"], _wire["m_form_set"]["m_forms"])

func prepare_fixture(packet: Dictionary, account_failure: bool = false) -> bool:
    if _phase != "UNCONFIGURED": return _fail("PREPARE_ONCE_ONLY")
    var c: Variant = JSON.parse_string(FileAccess.get_file_as_string(CONTRACT))
    var g: Dictionary = Gate.new().call("audit_readiness")
    if not (c is Dictionary) or c.get("stage") != "A10F" or c.get("master_order") != ORDER or c.get("gaps", []).size() != 15 or not g.get("valid", false) or g.get("master_blocked") != 14:
        return _preflight_fail("SOURCE_OR_MASTER_GATE_INVALID")
    if typeof(packet.get("m_level")) != TYPE_INT or typeof(packet.get("m_name")) != TYPE_STRING or typeof(packet.get("m_icon")) != TYPE_INT:
        return _preflight_fail("BAD_BASE_FIELDS")
    for k in NESTED:
        var row: Variant = packet.get(k)
        if not (row is Dictionary) or not (row.get(NESTED[k]) is Array): return _preflight_fail("MISSING_NESTED_" + k)
    for k in ROOT_KEYS:
        if not packet.has(k): return _preflight_fail("MISSING_ROOT_" + k)
    _wire = packet.duplicate(true)
    _record = Record.new()
    _guard = Record.new()
    _bus = Bus.new()
    _base = Base.new()
    _item = Item.new()
    _chip = Chip.new()
    _recipe = Recipe.new()
    _owner = Owner.new()
    _pure = Pure.new()
    _remaining = Remaining.new()
    _fail_account = account_failure
    var partition: RefCounted = Partition.new()
    if not partition.call("configure"): return _preflight_fail("PARTITION_CONFIG")
    var part: Dictionary = partition.call("partition_original_items", _wire["m_other_item_set"]["m_items"])
    if not part.get("valid", false): return _preflight_fail("PARTITION_INVALID")
    _unknown = part["unknown_config_ids"]
    if not _item.call("configure", part["items"], _bus) or not _chip.call("configure", part["chips"], _bus) or not _recipe.call("configure", _wire["m_recipe_set"]["m_recipe_ids"], _bus): return _preflight_fail("ITEM_CHIP_RECIPE_PREPARE")
    if not _owner.call("open_isolated", _guard): return _preflight_fail("OWNER_OPEN")
    var owner_stage: Dictionary = _stage_master_owner_subset()
    if not owner_stage.get("ok", false): return _preflight_fail("OWNER_STAGE_" + str(owner_stage.get("reason")))
    var p: Dictionary = {"m_counters": _wire["m_fight_counter_set"]["m_fight_counters"], "m_mails": _wire["m_mail_box"]["m_mails"]}
    for k in ROOT_KEYS.slice(0, 5): p[k] = _wire[k]
    var r: Dictionary = {"m_tasks": _wire["m_task_set"]["m_tasks"], "m_activities": _wire["m_activity_set"]["m_activities"]}
    for k in ROOT_KEYS.slice(5): r[k] = _wire[k]
    if not _pure.call("configure_fixture", _guard, p): return _preflight_fail("PURE_" + str(_pure.get("last_error")))
    if not _remaining.call("configure_fixture", _guard, r): return _preflight_fail("REMAINING_" + str(_remaining.get("last_error")))
    # Source models originally have separate dispatchers. This shared test bus
    # is a migration observation adapter, NOT an original global dispatcher.
    _record.set("_dispatcher", _bus)
    _owner.set("_bus", _bus)
    _pure.set("_bus", _bus)
    _remaining.set("_bus", _bus)
    _record.call("bind_packet_reference", _wire)
    if not _base.call("configure_rehearsal", _record, "A10F_PRIVATE_ACCOUNT", true, true, {"sdk_on_enter":Callable(self,"_sdk"), "pay_on_enter":Callable(self,"_pay"), "tdcc_set_account":Callable(self,"_account")}): return _preflight_fail("BASE_PREPARE")
    for event_name in EVENTS:
        var token: int = int(_bus.call("add_listener", event_name, Callable(self,"_observe").bind(event_name)))
        if token <= 0: return _preflight_fail("OBSERVATION_TOKEN")
        _tokens[event_name] = token
    _phase = "PREPARED_PRIVATE"
    last_error = ""
    return true

func _gap(index: int) -> void:
    # Retain source interval positions without executing absent dependencies.
    _trace.append(["SOURCE_INTERVAL_NOT_EXECUTED", index])
    _gap_count += 1

func _done(model: String) -> void:
    _models_done.append(model)
    _trace.append(["ONLOADED_RETURNED", model])

func _run_fail(reason: String) -> bool:
    _phase = "PARTIAL_FAILURE_NO_RETRY"
    return _fail(reason)

func run_once() -> bool:
    if _phase != "PREPARED_PRIVATE" or _guard.call("is_packet_bound") or not is_same(_record.get("m_info"), _wire): return _fail("NOT_PREPARED_OR_ALREADY_CONSUMED")
    _phase = "RUNNING_PRIVATE"
    _gap(0)
    if not _record.call("set_icon_before_onloaded", _wire["m_icon"]): return _run_fail("SET_ICON")
    _trace.append(["PRIVATE_SET_ICON", _wire["m_icon"]])
    if not _base.call("rehearse_onloaded_once"): return _run_fail("SCBaseInfo:" + str(_base.get("last_error")))
    _done("SCBaseInfo")
    _gap(1)
    if not _item.call("on_loaded_once"): return _run_fail("SCItem")
    _done("SCItem")
    _gap(2)
    if not _chip.call("on_loaded_once"): return _run_fail("SCChip")
    _done("SCChip")
    _gap(3)
    if not _recipe.call("on_loaded_once"): return _run_fail("SCRecipe")
    _done("SCRecipe")
    _gap(4)
    if not _pure.call("load_next", "SCFightCounter"): return _run_fail("SCFightCounter")
    _done("SCFightCounter")
    _gap(5)
    if not _remaining.call("load_next", "SCFightStar"): return _run_fail("SCFightStar")
    _done("SCFightStar")
    _gap(6)
    # A9N exposes one contiguous three-model call, not three independent calls.
    # Its actual event order is verified below; no fake intermediate returns.
    var result: Dictionary = _owner.call("run_source_onloaded_subset")
    if not result.get("ok", false): return _run_fail("SCCard_SCFabao_SCForm")
    _models_done.append_array(["SCCard", "SCFabao", "SCForm"])
    _trace.append(["OWNER_SUBSET_RETURNED", ["SCCard", "SCFabao", "SCForm"]])
    _gap(7)
    _gap(8)
    _gap(9)
    if not _remaining.call("load_next", "SCTask"): return _run_fail("SCTask")
    _done("SCTask")
    _gap(10)
    if not _pure.call("load_next", "SCMail"): return _run_fail("SCMail")
    _done("SCMail")
    _gap(11)
    if not _remaining.call("load_next", "SCActive"): return _run_fail("SCActive")
    _done("SCActive")
    _gap(12)
    if not _pure.call("load_next", "SCBook"): return _run_fail("SCBook")
    _done("SCBook")
    _gap(13)
    if not _pure.call("load_next", "SCBattle"): return _run_fail("SCBattle")
    _done("SCBattle")
    _gap(14)
    var expected: Array = [EVENTS[0], EVENTS[1]]
    for i in range(76): expected.append(EVENTS[2])
    expected.append_array(EVENTS.slice(3))
    if _models_done != ORDER or _events != expected or _event_states.has("unexpected_args") or _guard.call("is_packet_bound"): return _run_fail("OBSERVED_SEQUENCE_OR_GUARD_DRIFT")
    _phase = "COMPLETE_PRIVATE_ONLY"
    last_error = ""
    return true

func report() -> Dictionary:
    return {"phase":_phase,"last_error":last_error,"completed":_models_done.duplicate(),"events":_events.duplicate(),"trace":_trace.duplicate(true),"event_states":_event_states.duplicate(true),"mock_trace":_mock_trace.duplicate(true),"unknown_items":_unknown.duplicate(),"source_intervals_not_executed":_gap_count,"master_blocked":14,"activation_allowed":false}

func close_fixture() -> bool:
    if _phase == "RUNNING_PRIVATE": return false
    if _bus != null:
        for event_name in _tokens: _bus.call("remove_listener", event_name, _tokens[event_name])
    _tokens.clear()
    if _owner != null: _owner.call("close_isolated")
    if _pure != null: _pure.call("close_fixture")
    if _remaining != null: _remaining.call("close_fixture")
    if _record != null: _record.set("m_info", null)
    _base = null
    _item = null
    _chip = null
    _recipe = null
    _owner = null
    _pure = null
    _remaining = null
    _record = null
    _guard = null
    _bus = null
    _wire = {}
    _phase = "CLOSED"
    return true

func can_activate_master() -> bool:
    return false
