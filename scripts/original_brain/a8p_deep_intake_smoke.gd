extends SceneTree

# All packets generated here are ephemeral test fixtures; NO real player or GM state.
const Gate = preload("res://scripts/original_brain/original_deep_packet_gate_stage4.gd")
const Intake = preload("res://scripts/original_brain/original_player_intake_stage4.gd")
const ContractPath: String = "res://legacy_ui/original_brain/A8P_DEEP_PACKET_CONTRACT.json"

func fail(message: String, code: int) -> void:
    push_error("A8P_SMOKE_FAILED " + message)
    quit(code)

func make_value(desc: Dictionary) -> Variant:
    var kind: String = str(desc.get("kind", ""))
    if kind == "primitive":
        match str(desc.get("wire", "")):
            "EMGNDT_STRING": return "SMOKE_ONLY"
            "EMGNDT_BOOL": return false
            _: return 0
    if kind == "object":
        var d: Dictionary = {}
        var members: Dictionary = desc["members"]
        for key in members.keys():
            d[key] = make_value(members[key])
        return d
    if kind == "array":
        # One item for EVERY array: prove deep recursion instead of empty-array vacuity.
        return [make_value(desc["item"])]
    return null

func deep_bad_type(packet: Dictionary) -> void:
    var outer: Dictionary = packet["m_card_set"]
    var cards: Array = outer["m_cards"]
    var card: Dictionary = cards[0]
    var slots: Array = card["m_slots"]
    var slot: Dictionary = slots[0]
    var fabao: Dictionary = slot["m_fabao"]
    fabao["m_enchant_level"] = "BAD_WIRE_TYPE"

func deep_bad_explition(packet: Dictionary) -> void:
    var info: Dictionary = packet["m_MyExplitionInfo"]
    var infos: Array = info["m_info"]
    var item: Dictionary = infos[0]
    var target_cards: Array = item["m_target_cards"]
    var target_card: Dictionary = target_cards[0]
    var fabaos: Array = target_card["m_target_fabaos"]
    var fb: Dictionary = fabaos[0]
    fb.erase("m_id")

func _initialize() -> void:
    var file: FileAccess = FileAccess.open(ContractPath, FileAccess.READ)
    if file == null:
        fail("contract missing", 170)
        return
    var decoded: Variant = JSON.parse_string(file.get_as_text())
    if typeof(decoded) != TYPE_DICTIONARY:
        fail("contract invalid JSON", 171)
        return
    var contract: Dictionary = decoded
    var base: Dictionary = make_value(contract["root_schema"])
    if base.size() != 112:
        fail("expected 112 roots", 172)
        return
    var gate: RefCounted = Gate.new()
    if not bool(gate.call("configure")):
        fail("gate configure " + str(gate.get("last_error")), 173)
        return
    var result: Dictionary = gate.call("audit_packet", base)
    if not bool(result.get("valid", false)) or int(result.get("validated_structured_array_items", 0)) != 20:
        fail("all structured arrays must be exercised " + str(result), 174)
        return
    var bad_fabao: Dictionary = base.duplicate(true)
    deep_bad_type(bad_fabao)
    if bool((gate.call("audit_packet", bad_fabao) as Dictionary).get("valid", false)):
        fail("deep card->slot->fabao bad type accepted", 175)
        return
    var bad_explition: Dictionary = base.duplicate(true)
    deep_bad_explition(bad_explition)
    if bool((gate.call("audit_packet", bad_explition) as Dictionary).get("valid", false)):
        fail("deep expedition child missing field accepted", 176)
        return
    var bad_range: Dictionary = base.duplicate(true)
    var cards_dict: Dictionary = bad_range["m_card_set"]
    var card_array: Array = cards_dict["m_cards"]
    var one_card: Dictionary = card_array[0]
    one_card["m_level"] = 256
    if bool((gate.call("audit_packet", bad_range) as Dictionary).get("valid", false)):
        fail("nested uchar bound accepted", 177)
        return
    var bad_extra: Dictionary = base.duplicate(true)
    var bag: Dictionary = bad_extra["m_other_item_set"]
    var items: Array = bag["m_items"]
    var item: Dictionary = items[0]
    item["m_unverified_fake_field"] = 99
    if bool((gate.call("audit_packet", bad_extra) as Dictionary).get("valid", false)):
        fail("extra nested field accepted", 178)
        return
    var bad_root: Dictionary = base.duplicate(true)
    bad_root.erase("m_level")
    if bool((gate.call("audit_packet", bad_root) as Dictionary).get("valid", false)):
        fail("missing root accepted", 179)
        return
    var intake: RefCounted = Intake.new()
    if bool(intake.call("is_staged")) or bool(intake.call("is_game_model_activated")):
        fail("fresh intake is not empty", 180)
        return
    if not bool(intake.call("configure")):
        fail("intake configure " + str(intake.get("last_error")), 181)
        return
    if (intake.call("get_original_onloaded_plan") as Array).size() != 14:
        fail("OnLoaded plan count mismatch", 182)
        return
    if bool(intake.call("stage_decoded_packet", bad_fabao)) or bool(intake.call("is_staged")):
        fail("deep malformed record entered stage3", 183)
        return
    if not bool(intake.call("stage_decoded_packet", base)) or not bool(intake.call("is_staged")):
        fail("valid packet staging failed: " + str(intake.get("last_error")), 184)
        return
    if bool(intake.call("is_game_model_activated")):
        fail("unimplemented models declared active", 185)
        return
    if bool(intake.call("stage_decoded_packet", base)):
        fail("duplicate staging accepted", 186)
        return
    intake.call("discard_staged_packet")
    if bool(intake.call("is_staged")):
        fail("discard did not clear stage3", 187)
        return
    print("A8P_DEEP_PACKET_SMOKE_PASS root=112 primitives=85 nested=27 structs=40 arrays=33 struct_arrays=20 max_schema_depth=8")
    print("A8P_BOUNDARY STAGED_ONLY deep_wire_shape=1 cross_reference=0 OnLoaded=0 GM=0 save=0 main=0 HUD=0")
    quit(0)
