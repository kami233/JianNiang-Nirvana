extends RefCounted

# A8Q: Source-grounded cross-model PRE-ACTIVATION audit.
# Does not mutate packet, execute Lua, call OnLoaded, create player, save, or dispatch events.
const CONTRACT_PATH: String = "res://legacy_ui/original_brain/A8Q_CROSS_MODEL_CONTRACT.json"
const DeepGate = preload("res://scripts/original_brain/original_deep_packet_gate_stage4.gd")
var last_error: String = "UNCONFIGURED"
var _cards: Dictionary = {}
var _fabaos: Dictionary = {}
var _items: Dictionary = {}
var _item_types: Dictionary = {}
var _deep: RefCounted = null

func configure() -> bool:
    if _deep != null:
        last_error = "ALREADY_CONFIGURED"
        return false
    var file: FileAccess = FileAccess.open(CONTRACT_PATH, FileAccess.READ)
    if file == null:
        last_error = "SOURCE_CROSS_MODEL_CONTRACT_MISSING"
        return false
    var value: Variant = JSON.parse_string(file.get_as_text())
    if typeof(value) != TYPE_DICTIONARY:
        last_error = "SOURCE_CROSS_MODEL_CONTRACT_BAD_JSON"
        return false
    var contract: Dictionary = value
    if str(contract.get("version", "")) != "R0.10A8Q.original-cross-model-index.v1":
        last_error = "SOURCE_CROSS_MODEL_CONTRACT_VERSION"
        return false
    var counts: Dictionary = contract.get("table_counts", {})
    if int(counts.get("Cards", -1)) != 2461 or int(counts.get("Fabaos", -1)) != 2106 or int(counts.get("Items", -1)) != 569:
        last_error = "SOURCE_CROSS_MODEL_TABLE_COUNTS"
        return false
    var tables: Dictionary = contract.get("tables", {})
    for category in ["Cards", "Fabaos", "Items"]:
        var table: Variant = tables.get(category, null)
        if typeof(table) != TYPE_DICTIONARY or typeof(table.get("ids", null)) != TYPE_ARRAY:
            last_error = "SOURCE_CROSS_MODEL_IDS_MISSING_" + category
            return false
        if (table["ids"] as Array).size() != int(counts[category]):
            last_error = "SOURCE_CROSS_MODEL_IDS_COUNT_" + category
            return false
    _cards = _ids_to_map(tables["Cards"]["ids"])
    _fabaos = _ids_to_map(tables["Fabaos"]["ids"])
    _items = _ids_to_map(tables["Items"]["ids"])
    _item_types = tables["Items"].get("item_type_by_id", {})
    if _item_types.size() != 569 or _cards.size() != 2461 or _fabaos.size() != 2106 or _items.size() != 569:
        last_error = "SOURCE_CROSS_MODEL_DUPLICATE_OR_MISSING_IDS"
        return false
    var deep: RefCounted = DeepGate.new()
    if not bool(deep.call("configure")):
        last_error = "STAGE4_DEEP_GATE_UNAVAILABLE_" + str(deep.get("last_error"))
        return false
    _deep = deep
    last_error = "READY_FOR_READ_ONLY_AUDIT"
    return true

func _ids_to_map(ids: Array) -> Dictionary:
    var index: Dictionary = {}
    for item in ids:
        index[str(int(item))] = true
    return index

func _issue(issues: Array, code: String, path: String, number: int, evidence: String) -> void:
    # A readiness blocker means do not initialize modules. It is not a claim
    # that the original server protocol forbids this state.
    if issues.size() < 128:
        issues.append({"severity": "BLOCK_FOR_MODEL_ACTIVATION", "code": code, "path": path, "value": number, "source_evidence": evidence})

func _track_instance(index: Dictionary, inst: int, issues: Array, path: String, code: String, evidence: String) -> void:
    var k: String = str(inst)
    if index.has(k):
        _issue(issues, code, path, inst, evidence)
    else:
        index[k] = path

func audit_packet(packet: Dictionary) -> Dictionary:
    if _deep == null:
        last_error = "NOT_CONFIGURED"
        return {"valid": false, "error": last_error}
    var structural: Dictionary = _deep.call("audit_packet", packet)
    if not bool(structural.get("valid", false)):
        last_error = "STAGE4_STRUCTURE_REJECTED_" + str(structural.get("error", "UNKNOWN"))
        return {"valid": false, "error": last_error, "deep_structural_ok": false}

    var issues: Array = []
    var cards_by_instance: Dictionary = {}
    var all_fabao_instances: Dictionary = {}
    var card_array: Array = packet["m_card_set"]["m_cards"]
    var free_fabao_array: Array = packet["m_fabao_set"]["m_fabaos"]
    var form_array: Array = packet["m_form_set"]["m_forms"]
    var item_array: Array = packet["m_other_item_set"]["m_items"]
    var equipped_count: int = 0
    var form_ref_count: int = 0
    var chip_count: int = 0
    var plain_item_count: int = 0

    for i in range(card_array.size()):
        var card: Dictionary = card_array[i]
        var path: String = "m_card_set.m_cards[%d]" % i
        var inst: int = int(card["m_card_inst_id"])
        _track_instance(cards_by_instance, inst, issues, path + ".m_card_inst_id", "CARD_INSTANCE_AMBIGUOUS", "SCCard.GetCardByInstId")
        if not _cards.has(str(card["m_card_id"])):
            _issue(issues, "CARD_CONFIG_NOT_FOUND", path + ".m_card_id", int(card["m_card_id"]), "SCCard.FillInfo: Model.Config.Cards")
        var equipped: Array = card["m_slots"]
        for j in range(equipped.size()):
            var slot: Dictionary = equipped[j]
            var fabao: Dictionary = slot["m_fabao"]
            var fabao_path: String = path + ".m_slots[%d].m_fabao" % j
            var fabao_inst: int = int(fabao["m_fabao_inst_id"])
            _track_instance(all_fabao_instances, fabao_inst, issues, fabao_path + ".m_fabao_inst_id", "FABAO_INSTANCE_AMBIGUOUS", "SCFabao.GetFabaoByInstId")
            if not _fabaos.has(str(fabao["m_fabao_id"])):
                _issue(issues, "EQUIPPED_FABAO_CONFIG_NOT_FOUND", fabao_path + ".m_fabao_id", int(fabao["m_fabao_id"]), "SCFabao.FillInfo: Model.Config.Fabaos")
            equipped_count += 1

    for i in range(free_fabao_array.size()):
        var fabao: Dictionary = free_fabao_array[i]
        var path: String = "m_fabao_set.m_fabaos[%d]" % i
        _track_instance(all_fabao_instances, int(fabao["m_fabao_inst_id"]), issues, path + ".m_fabao_inst_id", "FABAO_INSTANCE_AMBIGUOUS", "SCFabao.GetFabaoByInstId: inventory then equipped")
        if not _fabaos.has(str(fabao["m_fabao_id"])):
            _issue(issues, "FREE_FABAO_CONFIG_NOT_FOUND", path + ".m_fabao_id", int(fabao["m_fabao_id"]), "SCFabao.FillInfo: Model.Config.Fabaos")

    var occupied_slots: Dictionary = {}
    for i in range(form_array.size()):
        var form: Dictionary = form_array[i]
        var idx: int = int(form["m_form_idx"])
        var slots: Array = form["m_slots"]
        for j in range(slots.size()):
            var slot: Dictionary = slots[j]
            var pos: int = int(slot["m_pos"])
            var card_inst: int = int(slot["m_card_inst_id"])
            var path: String = "m_form_set.m_forms[%d].m_slots[%d]" % [i, j]
            var slot_key: String = "%d:%d" % [idx, pos]
            if occupied_slots.has(slot_key):
                _issue(issues, "FORM_SLOT_OVERWRITES_PREVIOUS_ENTRY", path + ".m_pos", pos, "SCForm.OnLoaded: newtab[form_idx + 1][pos + 1]")
            else:
                occupied_slots[slot_key] = path
            # Zero is handled conservatively: no reference assumption without
            # a decoded real player packet and an original server sentinel rule.
            if card_inst > 0 and not cards_by_instance.has(str(card_inst)):
                _issue(issues, "FORM_CARD_INSTANCE_NOT_OWNED", path + ".m_card_inst_id", card_inst, "SCForm.GetPrestigeInForm -> GCard.GetCardByInstId")
            form_ref_count += 1

    for i in range(item_array.size()):
        var item: Dictionary = item_array[i]
        var item_id: int = int(item["m_item_id"])
        var path: String = "m_other_item_set.m_items[%d].m_item_id" % i
        if not _items.has(str(item_id)):
            _issue(issues, "ITEM_CONFIG_NOT_FOUND_SERVER_WOULD_DROP", path, item_id, "SCMaster.OnGetMyPlayer: unknown item logs then omitted")
        else:
            var item_type: int = int(_item_types[str(item_id)])
            if item_type == 4 or item_type == 17:
                chip_count += 1
            else:
                plain_item_count += 1

    last_error = "REFERENCE_READINESS_BLOCKED" if not issues.is_empty() else "REFERENCE_AUDIT_PASS_NOT_MODEL_ACTIVE"
    return {
        "valid": issues.is_empty(),
        "deep_structural_ok": true,
        "cross_model_issues": issues,
        "issue_count_capped_at": 128,
        "referential_preflight_pass": issues.is_empty(),
        "safe_to_activate_models": false,
        "model_onloaded": false,
        "card_instances": cards_by_instance.size(),
        "free_fabao_instances": free_fabao_array.size(),
        "equipped_fabao_instances": equipped_count,
        "form_slot_references": form_ref_count,
        "items_routed_to_SCChip": chip_count,
        "items_routed_to_SCItem": plain_item_count,
        "config_index_counts": {"Cards":2461,"Fabaos":2106,"Items":569},
        "error": last_error,
    }
