extends SceneTree

# All samples in this script are transient; no real or persistent player.
const Intake = preload("res://scripts/original_brain/original_player_intake_stage3.gd")
const ContractPath = "res://legacy_ui/original_brain/A8M_SOURCE_CONTRACT.json"
const NestedPath = "res://legacy_ui/original_brain/A8O_NESTED_PACKET_CONTRACT.json"

func fail(reason: String, exit_code: int) -> void:
    push_error("A8O_SMOKE_FAILED " + reason)
    quit(exit_code)

func parsed_dictionary(path: String) -> Dictionary:
    var f: FileAccess = FileAccess.open(path, FileAccess.READ)
    if f == null:
        return {}
    var v: Variant = JSON.parse_string(f.get_as_text())
    if typeof(v) != TYPE_DICTIONARY:
        return {}
    return v

func zero_of(wire: String) -> Variant:
    if wire == "EMGNDT_STRING":
        return "SMOKE_ONLY"
    if wire == "EMGNDT_BOOL":
        return false
    return 0

func transient_packet(base: Dictionary, nested: Dictionary) -> Dictionary:
    var packet: Dictionary = {}
    var proto: Dictionary = base["protocol"]
    var primitive: Dictionary = proto["root_primitive_types"]
    for key in proto["root_fields_in_parser_order"]:
        var root: String = str(key)
        if primitive.has(root):
            packet[root] = zero_of(str(primitive[root]))
        else:
            var rule: Dictionary = nested[root]
            if str(rule["kind"]) == "array":
                packet[root] = []
            else:
                var members: Dictionary = {}
                for field in (rule["direct_members"] as Dictionary).keys():
                    var desc: Dictionary = rule["direct_members"][field]
                    members[field] = [] if str(desc["kind"]) == "array" else zero_of(str(desc["wire_type"]))
                packet[root] = members
    return packet

func _initialize() -> void:
    var base: Dictionary = parsed_dictionary(ContractPath)
    var ext: Dictionary = parsed_dictionary(NestedPath)
    if base.is_empty() or ext.is_empty():
        fail("contract missing", 110)
        return
    var nested: Dictionary = ext["original_parser_first_level_nested"]
    if nested.size() != 27:
        fail("nested root contract", 111)
        return
    var intake: RefCounted = Intake.new()
    if bool(intake.call("is_staged")) or bool(intake.call("is_game_model_activated")):
        fail("fresh instance must be empty", 112)
        return
    if not bool(intake.call("configure")):
        fail("configure " + str(intake.get("last_error")), 113)
        return
    if (intake.call("get_original_onloaded_plan") as Array).size() != 14:
        fail("14 OnLoaded plan", 114)
        return
    var complete: Dictionary = transient_packet(base, nested)
    var broken_root: Dictionary = complete.duplicate(true)
    broken_root.erase("m_icon")
    if bool(intake.call("stage_decoded_packet", broken_root)) or bool(intake.call("is_staged")):
        fail("root incomplete accepted", 115)
        return
    var broken_type: Dictionary = complete.duplicate(true)
    broken_type["m_level"] = "1"
    if bool(intake.call("stage_decoded_packet", broken_type)) or bool(intake.call("is_staged")):
        fail("A8N primitive type guard bypassed", 116)
        return
    var wrong_object: Dictionary = complete.duplicate(true)
    wrong_object["m_card_set"] = []
    if bool(intake.call("stage_decoded_packet", wrong_object)) or bool(intake.call("is_staged")):
        fail("nested object type guard bypassed", 117)
        return
    var missing_member: Dictionary = complete.duplicate(true)
    (missing_member["m_card_set"] as Dictionary).erase("m_cards")
    if bool(intake.call("stage_decoded_packet", missing_member)) or bool(intake.call("is_staged")):
        fail("nested member guard bypassed", 118)
        return
    var bad_array: Dictionary = complete.duplicate(true)
    bad_array["m_icon_list"] = ["INVALID_UINT"]
    if bool(intake.call("stage_decoded_packet", bad_array)) or bool(intake.call("is_staged")):
        fail("root array item guard bypassed", 119)
        return
    var bad_member: Dictionary = complete.duplicate(true)
    (bad_member["m_hatch_info"] as Dictionary)["m_quantity"] = -1
    if bool(intake.call("stage_decoded_packet", bad_member)) or bool(intake.call("is_staged")):
        fail("member primitive guard bypassed", 120)
        return
    if not bool(intake.call("stage_decoded_packet", complete)) or not bool(intake.call("is_staged")):
        fail("complete first-level test packet rejected " + str(intake.get("last_error")), 121)
        return
    if bool(intake.call("is_game_model_activated")):
        fail("fake OnLoaded activation", 122)
        return
    if bool(intake.call("stage_decoded_packet", complete)):
        fail("staging must not be overwritten", 123)
        return
    intake.call("discard_staged_packet")
    if bool(intake.call("is_staged")) or bool(intake.call("is_game_model_activated")):
        fail("discard must release staged reference", 124)
        return
    print("A8O_PACKET_INTAKE_SMOKE_PASS root=112 primitive=85 nested_first_level=27 onloaded_plan=14")
    print("A8O_BOUNDARY STAGED_ONLY no_real_player=1 no_OnLoaded=1 no_GM=1 no_save=1 no_main=1")
    quit(0)
