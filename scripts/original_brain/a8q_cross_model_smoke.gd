extends SceneTree
const Cross = preload("res://scripts/original_brain/original_cross_model_gate_stage5.gd")
const Stage5 = preload("res://scripts/original_brain/original_player_intake_stage5.gd")
const DEEP_CONTRACT: String = "res://legacy_ui/original_brain/A8P_DEEP_PACKET_CONTRACT.json"

func _value(schema: Dictionary) -> Variant:
    match str(schema.get("kind", "")):
        "primitive":
            if str(schema.get("wire", "")) == "EMGNDT_STRING": return ""
            if str(schema.get("wire", "")) == "EMGNDT_BOOL": return false
            return 0
        "array": return []
        "object":
            var output: Dictionary = {}
            for k in (schema["members"] as Dictionary).keys():
                output[k] = _value(schema["members"][k])
            return output
        _: return null

func _fail(msg: String) -> void:
    push_error("A8Q_SMOKE_FAILED " + msg)
    quit(2)

func _initialize() -> void:
    var f: FileAccess = FileAccess.open(DEEP_CONTRACT,FileAccess.READ)
    if f == null:
        _fail("A8P deep contract missing")
        return
    var deep: Variant = JSON.parse_string(f.get_as_text())
    if typeof(deep) != TYPE_DICTIONARY:
        _fail("A8P deep contract malformed")
        return
    var schema: Dictionary = deep["root_schema"]
    var member: Dictionary = schema["members"]
    var good: Dictionary = _value(schema)
    var card: Dictionary = _value(member["m_card_set"]["members"]["m_cards"]["item"])
    card["m_card_inst_id"] = 9
    card["m_card_id"] = 111101001
    var equipped: Dictionary = _value(member["m_card_set"]["members"]["m_cards"]["item"]["members"]["m_slots"]["item"])
    equipped["m_slot_idx"] = 0
    equipped["m_fabao"]["m_fabao_inst_id"] = 33
    equipped["m_fabao"]["m_fabao_id"] = 221111001
    card["m_slots"].append(equipped)
    good["m_card_set"]["m_cards"].append(card)
    var form: Dictionary = _value(member["m_form_set"]["members"]["m_forms"]["item"])
    form["m_form_idx"] = 0
    var slot: Dictionary = _value(member["m_form_set"]["members"]["m_forms"]["item"]["members"]["m_slots"]["item"])
    slot["m_pos"] = 0
    slot["m_card_inst_id"] = 9
    form["m_slots"].append(slot)
    good["m_form_set"]["m_forms"].append(form)
    var item: Dictionary = _value(member["m_other_item_set"]["members"]["m_items"]["item"])
    item["m_item_id"] = 8001
    item["m_quantity"] = 1
    good["m_other_item_set"]["m_items"].append(item)

    var gate: RefCounted = Cross.new()
    if not bool(gate.call("configure")):
        _fail("CrossGate configuration: " + str(gate.get("last_error")))
        return
    var ok: Dictionary = gate.call("audit_packet",good)
    if not bool(ok.get("valid",false)) or int(ok.get("equipped_fabao_instances",-1)) != 1:
        _fail("good source-shaped packet rejected " + str(ok))
        return
    var stage: RefCounted = Stage5.new()
    if not bool(stage.call("configure")) or not bool(stage.call("stage_decoded_packet",good)):
        _fail("stage5 intake rejected valid packet " + str(stage.get("last_error")))
        return
    if not bool(stage.call("is_staged")) or bool(stage.call("is_game_model_activated")):
        _fail("stage5 activation/ownership boundary violated")
        return
    if (stage.call("get_original_onloaded_plan") as Array).size() != 14:
        _fail("original 14 model onloaded plan missing")
        return
    stage.call("discard_staged_packet")
    if bool(stage.call("is_staged")):
        _fail("discard did not unstage")
        return

    var ghost_form: Dictionary = good.duplicate(true)
    ghost_form["m_form_set"]["m_forms"][0]["m_slots"][0]["m_card_inst_id"] = 44
    var result: Dictionary = gate.call("audit_packet",ghost_form)
    if bool(result.get("valid",false)) or not _has_issue(result,"FORM_CARD_INSTANCE_NOT_OWNED"):
        _fail("dangling form card not rejected")
        return

    var blocked_stage: RefCounted = Stage5.new()
    if not bool(blocked_stage.call("configure")) or bool(blocked_stage.call("stage_decoded_packet",ghost_form)) or bool(blocked_stage.call("is_staged")):
        _fail("a dangling form reference passed stage5 intake")
        return

    var duplicated_fabao: Dictionary = good.duplicate(true)
    var free_fabao: Dictionary = _value(member["m_fabao_set"]["members"]["m_fabaos"]["item"])
    free_fabao["m_fabao_inst_id"] = 33
    free_fabao["m_fabao_id"] = 221111001
    duplicated_fabao["m_fabao_set"]["m_fabaos"].append(free_fabao)
    result = gate.call("audit_packet",duplicated_fabao)
    if bool(result.get("valid",false)) or not _has_issue(result,"FABAO_INSTANCE_AMBIGUOUS"):
        _fail("bag/equipped fabao instance overlap not rejected")
        return

    var missing_item: Dictionary = good.duplicate(true)
    missing_item["m_other_item_set"]["m_items"][0]["m_item_id"] = 999999999
    result = gate.call("audit_packet",missing_item)
    if bool(result.get("valid",false)) or not _has_issue(result,"ITEM_CONFIG_NOT_FOUND_SERVER_WOULD_DROP"):
        _fail("unknown original item config not caught")
        return

    var missing_card_config: Dictionary = good.duplicate(true)
    missing_card_config["m_card_set"]["m_cards"][0]["m_card_id"] = 999999998
    result = gate.call("audit_packet",missing_card_config)
    if bool(result.get("valid",false)) or not _has_issue(result,"CARD_CONFIG_NOT_FOUND"):
        _fail("missing original card config not caught")
        return

    var missing_fabao_config: Dictionary = good.duplicate(true)
    missing_fabao_config["m_card_set"]["m_cards"][0]["m_slots"][0]["m_fabao"]["m_fabao_id"] = 999999998
    result = gate.call("audit_packet",missing_fabao_config)
    if bool(result.get("valid",false)) or not _has_issue(result,"EQUIPPED_FABAO_CONFIG_NOT_FOUND"):
        _fail("missing original equipped fabao config not caught")
        return

    var invalid_slot: Dictionary = good.duplicate(true)
    invalid_slot["m_form_set"]["m_forms"][0]["m_slots"].append(slot.duplicate(true))
    result = gate.call("audit_packet",invalid_slot)
    if bool(result.get("valid",false)) or not _has_issue(result,"FORM_SLOT_OVERWRITES_PREVIOUS_ENTRY"):
        _fail("form slot overwrite not caught")
        return

    var duplicate_card: Dictionary = good.duplicate(true)
    duplicate_card["m_card_set"]["m_cards"].append(card.duplicate(true))
    result = gate.call("audit_packet",duplicate_card)
    if bool(result.get("valid",false)) or not _has_issue(result,"CARD_INSTANCE_AMBIGUOUS"):
        _fail("card instance ambiguity not caught")
        return

    var bad_type: Dictionary = good.duplicate(true)
    bad_type["m_card_set"]["m_cards"][0]["m_level"] = "wrong"
    result = gate.call("audit_packet",bad_type)
    if bool(result.get("valid",false)) or bool(result.get("deep_structural_ok",true)):
        _fail("stage4 type error not caught")
        return

    print("A8Q_CROSS_MODEL_SMOKE_PASS tables=2461/2106/569 bag_equip_distinct=1 form_ref=1 duplicate_guard=1 config_guard=1 deep_first=1")
    print("A8Q_BOUNDARY test_fixtures_only=1 no_real_player=1 no_OnLoaded=1 no_GM=1 no_save=1 no_main=1 no_HUD=1")
    quit(0)

func _has_issue(report: Dictionary, code: String) -> bool:
    for row in report.get("cross_model_issues", []):
        if str(row.get("code", "")) == code:
            return true
    return false
