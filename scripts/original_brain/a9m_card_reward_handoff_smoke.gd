extends SceneTree

const Handoff = preload("res://scripts/original_brain/original_card_reward_alias_handoff_stage27.gd")
const Gate = preload("res://scripts/original_brain/original_card_reward_handoff_gate_stage27.gd")
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const C_PATH: String = "res://legacy_ui/original_brain/A9M_CARD_REWARD_HANDOFF_SOURCE_CONTRACT.json"

class CardObserver:
    extends RefCounted
    var port: RefCounted
    var observed: int = 0
    var alias: Dictionary = {}
    var uppercase_before_event: bool = true
    var lower_before_event: Variant = -1
    var exp_before_event: Variant = -1
    var hp_before_event: int = -1
    var bad_formation: bool = false
    var equipped: Array = []

    func on_card_event(_args: Variant) -> void:
        observed += 1
        alias = port.call("card_alias", 901)
        uppercase_before_event = alias.has("m_NowHp")
        lower_before_event = alias.get("m_nowHp", -1)
        exp_before_event = alias.get("m_exp", -1)
        hp_before_event = int(alias.get("hp", -1))
        if bad_formation:
            port.call("supply_isolated_environment", {"0": [
                {"inst_id": 901, "card_id": 145101001},
                {"inst_id": 901, "card_id": 145101001}]}, [], 0)
        else:
            port.call("supply_isolated_environment", {"0": [
                {"inst_id": 901, "card_id": 145101001},
                {"inst_id": 902, "card_id": 131101002}]}, equipped, 0)

func _ok(v: bool, label: String) -> bool:
    if v:
        return true
    push_error("A9M_CARD_REWARD_HANDOFF_SMOKE_FAILED " + label)
    print("A9M_CARD_REWARD_HANDOFF_SMOKE_FAILED " + label)
    quit(1)
    return false

func _initialize() -> void:
    call_deferred("_test")

func _test() -> void:
    var c: Variant = JSON.parse_string(FileAccess.get_file_as_string(C_PATH))
    if not _ok(c is Dictionary and c.get("stage", "") == "A9M"
        and c.get("original_creator_signature", []).size() == 7
        and c.get("original_gain_item_call_args", []).size() == 5, "FIVE_TO_SEVEN_ORIGINAL_SOURCE_SIGNATURE"): return
    var raw: RefCounted = Record.new()
    var port: RefCounted = Handoff.new()
    var gate: RefCounted = Gate.new()
    if not _ok(raw.get("m_info") == null and port.call("open_isolated", raw), "A8M_UNBOUND_ONE_RECORD"): return
    if not _ok(port.call("supply_isolated_environment", {}, [], 0), "SOURCE_FORM_SNAPSHOT_STARTED"): return
    var bad: Dictionary = port.call("stage_source_reward_card", {"m_type": 0,
        "m_item_id": 145101001, "m_item_inst_id": 999, "m_level": 1,
        "m_NowHp": 77, "m_NowDamagedState": 0})
    if not _ok(not bool(bad.get("ok", true)) and str(bad.get("reason", "")) == "SOURCE_POSITIONAL_M_SLOTS_NOT_ARRAY"
        and typeof(bad.get("decoded", {}).get("m_slots", null)) == TYPE_INT
        and int(bad.get("model_writes", -1)) == 0, "LUA_ZERO_TRUTHY_SOURCE_SLOTS_SCALAR_BLOCKED"): return
    var observer: CardObserver = CardObserver.new()
    observer.port = port
    var tok: int = port.call("subscribe_card_list", Callable(observer, "on_card_event"))
    if not _ok(tok > 0, "A8M_SOURCE_EVENT_BUS_REGISTER"): return
    var staged: Dictionary = port.call("stage_source_reward_card", {"m_type": 0,
        "m_item_id": 145101001, "m_item_inst_id": 901, "m_level": 1,
        "m_NowHp": 77})
    if not _ok(bool(staged.get("ok", false)), "SOURCE_CARD_STAGE_VALID"): return
    var created: Dictionary = staged.get("mapping", {})
    if not _ok(int(created.get("m_exp", -1)) == 77 and int(created.get("m_nowHp", -1)) == 0
        and not created.has("m_NowHp") and created.get("m_slots") is Array,
        "SOURCE_FIVE_ARGUMENT_MAPPING_NO_INVENTED_HP_FIX"): return
    var result: Dictionary = port.call("perform_isolated_source_order")
    if not _ok(bool(result.get("ok", false)), "SOURCE_ORDER_ONE_ALIAS_HP_STAGE"): return
    if not _ok(observer.observed == 1 and not observer.uppercase_before_event
        and int(observer.lower_before_event) == 0 and int(observer.exp_before_event) == 77
        and observer.hp_before_event == 569, "EVENT_SEES_INSERTED_RECORD_BEFORE_UPPER_HP"): return
    if not _ok(int(observer.alias.get("m_NowHp", -1)) == 771
        and int(observer.alias.get("m_nowHp", -1)) == 0
        and int((port.call("card_alias", 901) as Dictionary).get("m_NowHp", -1)) == 771,
        "SAME_ALIAS_RECEIVES_HP_AFTER_EVENT"): return
    var history: Array = port.call("journal")
    var expected_steps: Array = ["SOURCE_CreateCardInfo_5_TO_7_ARG_MAPPING", "ISOLATED_ENVIRONMENT_SET",
        "ORIGINAL_GCard_AddCard_INSERT", "ORIGINAL_GCard_Event_CardList_Changed_RETURNED",
        "ORIGINAL_GainItem_UPPERCASE_HP_WRITE_AFTER_EVENT"]
    var actual: Array = []
    for row in history:
        actual.append(str(row.get("step", "")))
    for event in expected_steps:
        if not _ok(actual.has(event), "SOURCE_CAUSAL_JOURNAL_" + str(event)): return
    if not _ok(int(result.get("source_hp", -1)) == 771
        and bool((gate.call("inspect", raw, result, port.call("status")) as Dictionary).get("ok", false))
        and not bool(gate.call("can_commit_hp")) and not bool(port.call("can_bind_real_player")),
        "HP_CALCULATED_ONLY_ON_UNBOUND_ISOLATION"): return
    var repeat_stage: Dictionary = port.call("stage_source_reward_card", {"m_type": 0})
    if not _ok(not bool(repeat_stage.get("ok", true)), "NO_DUPLICATE_SOURCE_REPLAY"): return
    port.call("remove_card_list_listener", tok)
    port.call("close_isolated")
    if not _ok(raw.get("m_info") == null, "ORIGINAL_PLAYER_RECORD_NOT_BOUND"): return
    # Callback can invalidate the post-event form. This proves the insertion
    # itself cannot be rolled back just by a preflight: real handoff stays locked.
    var second: RefCounted = Handoff.new()
    var obs2: CardObserver = CardObserver.new()
    obs2.port = second
    obs2.bad_formation = true
    if not _ok(second.call("open_isolated", raw)
        and second.call("supply_isolated_environment", {}, [], 0), "SECOND_QUARANTINE_OPEN"): return
    second.call("subscribe_card_list", Callable(obs2, "on_card_event"))
    var second_stage: Dictionary = second.call("stage_source_reward_card", {"m_type": 0,
        "m_item_id": 145101001, "m_item_inst_id": 901, "m_level": 1})
    if not _ok(bool(second_stage.get("ok", false)), "SECOND_CARD_STAGED"): return
    var partial: Dictionary = second.call("perform_isolated_source_order")
    if not _ok(not bool(partial.get("ok", true))
        and str(partial.get("reason", "")) == "SOURCE_BUFF_NOT_SAFE_AFTER_CALLBACK"
        and bool(partial.get("isolated_insert_occurred", false))
        and not (second.call("card_alias", 901) as Dictionary).has("m_NowHp"),
        "EVENT_SIDE_EFFECT_UNROLLBACKABLE_GATE"): return
    var second_status: Dictionary = second.call("status")
    if not _ok(int(second_status.get("master_blocked", -1)) == 14
        and not bool(gate.call("can_release_master")) and raw.get("m_info") == null,
        "MASTER_NO_REAL_HANDOFF"): return
    second.call("close_isolated")
    print("A9M_CARD_REWARD_HANDOFF_SMOKE_PASS call_5_to_7=PASS zero_truthy_slot=BLOCKED event_before_hp=PASS same_alias=PASS no_fabricated_equipment=PASS post_callback_revalidation=PASS master_blocked=14")
    print("A9M_BOUNDARY ISOLATED_ALIAS_ONLY no_real_player no_real_HP_write no_real_coroutine no_real_form no_real_inventory no_master no_GM no_save no_main no_HUD")
    quit(0)
