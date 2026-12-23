extends SceneTree

const Port = preload("res://scripts/original_brain/original_card_form_buff_rehearsal_stage26.gd")
const Fence = preload("res://scripts/original_brain/original_card_hp_dependency_fence_stage26.gd")
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const C_PATH: String = "res://legacy_ui/original_brain/A9L_CARD_FORM_BUFF_SOURCE_CONTRACT.json"
var _port: RefCounted = Port.new()

func _ok(condition: bool, label: String) -> bool:
    if condition:
        return true
    push_error("A9L_CARD_FORM_BUFF_SMOKE_FAILED " + label)
    print("A9L_CARD_FORM_BUFF_SMOKE_FAILED " + label)
    quit(1)
    return false

func _near(a: float, b: float) -> bool:
    return absf(a - b) < 0.000001

func _form_entry(instance_id: int, card_id: int) -> Dictionary:
    return {"inst_id": instance_id, "card_id": card_id}

func _matching_equips(card_id: int, how_many: int) -> Array:
    var c: Dictionary = _port.call("get_source_fixture", card_id)
    var types: Array = c.get("slot_types", [])
    var equipped: Array = []
    for i in range(mini(how_many, types.size())):
        equipped.append({"m_slot_idx": i, "m_fabao": {"element_type": str(types[i])}})
    return equipped

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var c: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(C_PATH))
    if not _ok(str(c.get("stage", "")) == "A9L" and int(c.get("expected_previous_formal_count", 0)) == 108 and c["fixture_cards"].size() == 6, "SOURCE_CONFIG_FIXTURE_COUNT"): return
    var base_record: RefCounted = Record.new()
    var guard: RefCounted = Fence.new()
    if not _ok(base_record.get("m_info") == null and not bool(base_record.call("is_packet_bound")), "UNBOUND_SINGLE_RECORD"): return
    var first: Dictionary = _port.call("get_source_fixture", 145101001)
    if not _ok(str(first.get("name", "")) == "提康德罗加号" and int(first.get("base_hp", 0)) == 543 and int(first.get("hp_grow", 0)) == 26 and _near(float(first["talents"][0]["val"]), 0.13), "REAL_CARD_CONFIG_NOT_GUESSED"): return
    var forms_one: Dictionary = {"0": [_form_entry(901, 145101001), _form_entry(902, 131101002)]}
    var saved: String = JSON.stringify(forms_one)
    var equipped: Array = _matching_equips(145101001, 3)
    var p: Dictionary = _port.call("preview_source_card_hp", 145101001, 901, 1, equipped, forms_one, 0)
    if not _ok(bool(p.get("ok", false)), "CARD_ONE_SOURCE_BUFF_PREVIEW"): return
    var stat: Dictionary = p["source_buff"]
    if not _ok(_near(float(stat["hp_max"]), 0.33) and _near(float(stat["hp_max_relation"]), 0.2) and int(p["source_reward_m_NowHp_preview"]) == 908 and int(p["compose_fit_count"]) == 3, "TALENT_PLUS_3_OF_6_EQUIP_PLUS_SOURCE_RELATION"): return
    if not _ok(int(p["source_base_hp_at_level"]) == 569 and int(p["compose_total_slots"]) == 6 and _near(float(stat["fixed_hp_max"]), 0.0), "FILL_INFO_LEVEL_AND_NINE_SOURCE_KEYS"): return
    if not _ok((guard.call("audit", base_record, p) as Dictionary).get("ok", false) and not bool(guard.call("can_write_real_hp")) and not bool(_port.call("can_update_real_card_hp")), "NO_REAL_CARD_HP_WRITE"): return
    if not _ok(JSON.stringify(forms_one) == saved and base_record.get("m_info") == null, "INPUTS_AND_REAL_RECORD_UNCHANGED"): return
    var no_partner: Dictionary = {"0": [_form_entry(901, 145101001)]}
    var q: Dictionary = _port.call("preview_source_card_hp", 145101001, 901, 1, [], no_partner, null)
    if not _ok(bool(q.get("ok", false)) and _near(float(q["source_buff"]["hp_max"]), 0.13) and _near(float(q["source_buff"]["hp_max_relation"]), 0.0) and int(q["source_reward_m_NowHp_preview"]) == 642, "NIL_FORM_DEFAULT_ZERO_NO_PARTNER_NO_EQUIP"): return
    # Same source relation: owner & partner can be in main and +8 support forms.
    # Grouped aliases are compared using original SCForm.getCardOriginalID.
    if not _ok(int(_port.call("original_card_type_id", 151102015)) == int(_port.call("original_card_type_id", 151102005)) and int(_port.call("original_card_type_id", 151102013)) == int(_port.call("original_card_type_id", 151102003)), "SOURCE_CARD_ORIGINAL_ID_NORMALIZATION"): return
    var forms_two: Dictionary = {"0": [_form_entry(1001, 151102002), _form_entry(1002, 151102015)], "8": [_form_entry(1003, 151102013)]}
    var second: Dictionary = _port.call("preview_source_card_hp", 151102002, 1001, 1, _matching_equips(151102002, 6), forms_two, 0)
    if not _ok(bool(second.get("ok", false)), "CARD_TWO_SOURCE_BUFF_PREVIEW"): return
    if not _ok(_near(float(second["source_buff"]["hp_max_relation"]), 0.5) and _near(float(second["source_buff"]["att"]), 0.29) and int(second["source_base_hp_at_level"]) == 4289 and int(second["source_reward_m_NowHp_preview"]) == 6433, "TWO_SOURCE_HP_RELATIONS_SUM_NOT_MAX"): return
    if not _ok(second["enabled_hp_relations"].size() == 2 and int(second["support_form"]) == 8, "SOURCE_GROUP_COLLAPSE_AND_8_OFFSET"): return
    # Missing owner in both paired forms cannot activate source relationships.
    var without_owner: Dictionary = {"0": [_form_entry(1002, 151102015)], "8": [_form_entry(1003, 151102013)]}
    var disabled: Dictionary = _port.call("preview_source_card_hp", 151102002, 1001, 1, [], without_owner, 0)
    if not _ok(bool(disabled.get("ok", false)) and _near(float(disabled["source_buff"]["hp_max_relation"]), 0.0), "RELATION_OWNER_INSTANCE_MUST_BE_IN_PAIR"): return
    var duplicates: Array = _matching_equips(145101001, 1)
    duplicates.append(duplicates[0].duplicate(true))
    var invalid: Dictionary = _port.call("preview_source_card_hp", 145101001, 901, 1, duplicates, forms_one, 0)
    if not _ok(not bool(invalid.get("ok", true)) and str(invalid.get("reason", "")) == "SLOT_SNAPSHOT_DUPLICATE_OR_OUTSIDE_CONFIG", "DUPLICATE_EQUIPMENT_REJECT_BEFORE_PARTIAL_WRITES"): return
    invalid = _port.call("preview_source_card_hp", 111, 901, 1, [], forms_one, 0)
    if not _ok(not bool(invalid.get("ok", true)) and str(invalid.get("reason", "")) == "NOT_IN_SHA_VERIFIED_CARD_FIXTURE", "UNKNOWN_SOURCE_CARD_NEVER_GUESSED"): return
    invalid = _port.call("preview_source_card_hp", 145101001, 901, 1, [], {"0": [_form_entry(901, 145101001), _form_entry(901, 145101001)]}, 0)
    if not _ok(not bool(invalid.get("ok", true)) and str(invalid.get("reason", "")) == "FORM_SNAPSHOT_AMBIGUOUS_INSTANCE", "AMBIGUOUS_FORM_BEFORE_CALC"): return
    if not _ok(not bool(guard.call("can_release_master")) and base_record.get("m_info") == null, "MASTER_REMAINS_14_BLOCKED"): return
    print("A9L_CARD_FORM_BUFF_SMOKE_PASS source_cards=6 hp_talent_equip=PASS grouped_form_relation_sum=PASS source_growth=PASS real_hp_write=BLOCKED master_blocked=14")
    print("A9L_BOUNDARY SOURCE_CONFIG_ISOLATED_FORM_ONLY no_real_GForm no_real_GFabao no_real_card_hp_write no_real_coroutine no_master no_real_player no_GM no_save no_main no_HUD")
    quit(0)
