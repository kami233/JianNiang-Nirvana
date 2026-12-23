extends RefCounted

# A9N: quarantine reconstruction of original SCCard -> SCFabao -> SCForm
# OnLoaded order, retaining shared embedded fabao references. No real GMaster.
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Bus = preload("res://scripts/original_brain/original_event_dispatcher.gd")
const CardBuff = preload("res://scripts/original_brain/original_card_form_buff_rehearsal_stage26.gd")
const CONTRACT = "res://legacy_ui/original_brain/A9N_OWNER_HANDOFF_SOURCE_CONTRACT.json"
var _record: RefCounted = null
var _bus: RefCounted = null
var _card_fixtures: RefCounted = CardBuff.new()
var _fabao_fixture: Dictionary = {}
var _cards: Array = []
var _bag: Array = []
var _forms_wire: Array = []
var _forms: Dictionary = {}
var _phase: String = "CLOSED"
var _journal: Array = []
# Opt-in full configuration only; distinct loaded phase prevents legacy attribute ports attaching.
const FullFill = preload("res://scripts/original_brain/original_full_catalog_fill_stage56.gd")
var _full_fill: RefCounted = null

func stage_full_catalog_subset(cards: Array, bag: Array, raw_forms: Array) -> Dictionary:
    if _phase != "ACTIVATED_QUARANTINE_ONLY" or _full_fill != null:
        return {"ok":false,"reason":"FULL_CATALOG_NOT_READY"}
    _full_fill=FullFill.new()
    var result: Dictionary=stage_isolated_subset(cards,bag,raw_forms)
    if not result.get("ok",false): _full_fill=null
    return result

func _card_config_known(id: Variant) -> bool:
    if _full_fill!=null: return _full_fill.call("known","Cards",id)
    return not (_card_fixtures.call("get_source_fixture",int(id)) as Dictionary).is_empty()

func _fabao_config_known(id: Variant) -> bool:
    if _full_fill!=null: return _full_fill.call("known","Fabaos",id)
    return int(id)==int(_fabao_fixture.get("m_fabao_id",-1))


func open_isolated(record: RefCounted) -> bool:
    if _phase != "CLOSED" or record == null or record.get_script() != Record:
        return false
    if record.get("m_info") != null or bool(record.call("is_packet_bound")):
        return false
    var cfg: Variant = JSON.parse_string(FileAccess.get_file_as_string(CONTRACT))
    if not (cfg is Dictionary) or cfg.get("stage", "") != "A9N":
        return false
    if int(cfg.get("boundary", {}).get("master_blocked", -1)) != 14:
        return false
    _fabao_fixture = cfg.get("source_fabao_fixture", {}).duplicate(true)
    _record = record
    _bus = Bus.new()
    _phase = "ACTIVATED_QUARANTINE_ONLY"
    _journal.append("GFabao_METHOD_AVAILABLE_PRE_ONLOADED")
    return true

func add_listener(event_name: String, cb: Callable) -> int:
    if _bus == null or _phase == "CLOSED" or not cb.is_valid():
        return -1
    if not ["Event_CardList_Changed", "Event_FabaoList_Changed", "Event_Form_Changed"].has(event_name):
        return -1
    return int(_bus.call("add_listener", event_name, cb))

func remove_listener(event_name: String, token: int) -> void:
    if _bus != null:
        _bus.call("remove_listener", event_name, token)

func _valid_int(v: Variant, at_least: int = 0) -> bool:
    return typeof(v) == TYPE_INT and int(v) >= at_least and (_full_fill==null or int(v)<=4294967295)

func _preflight(cards: Array, bag: Array, raw_forms: Array) -> String:
    # This checks fixture identity and safe data ownership only, not the full A8P wire contract.
    var card_ids: Dictionary = {}
    var fabao_ids: Dictionary = {}
    for card in cards:
        if not (card is Dictionary) or not _valid_int(card.get("m_card_inst_id"), 1) or not _valid_int(card.get("m_level"), 1):
            return "BAD_CARD_ROW"
        if not _card_config_known(card.get("m_card_id", -1)):
            return "CARD_NOT_IN_SOURCE_FIXTURES"
        if card_ids.has(card["m_card_inst_id"]):
            return "DUPLICATE_CARD_INSTANCE"
        card_ids[card["m_card_inst_id"]] = true
        if not (card.get("m_slots") is Array):
            return "BAD_CARD_SLOTS"
        var local_slot_ids: Dictionary = {}
        for slot in card["m_slots"]:
            if not (slot is Dictionary) or not _valid_int(slot.get("m_slot_idx")) or not (slot.get("m_fabao") is Dictionary):
                return "BAD_EQUIPPED_SLOT"
            if local_slot_ids.has(slot["m_slot_idx"]):
                return "DUPLICATE_EQUIPPED_SLOT"
            local_slot_ids[slot["m_slot_idx"]] = true
            var fb: Dictionary = slot["m_fabao"]
            if not _valid_int(fb.get("m_fabao_inst_id"), 1) or not _fabao_config_known(fb.get("m_fabao_id", -1)) or not _valid_int(fb.get("m_level"), 1):
                return "BAD_EQUIPPED_FABAO"
            if fabao_ids.has(fb["m_fabao_inst_id"]):
                return "DUPLICATE_FABAO_INSTANCE"
            fabao_ids[fb["m_fabao_inst_id"]] = true
    for fb in bag:
        if not (fb is Dictionary) or not _valid_int(fb.get("m_fabao_inst_id"), 1) or not _fabao_config_known(fb.get("m_fabao_id", -1)) or not _valid_int(fb.get("m_level"), 1):
            return "BAD_BAG_FABAO"
        if fabao_ids.has(fb["m_fabao_inst_id"]):
            return "DUPLICATE_FABAO_INSTANCE"
        fabao_ids[fb["m_fabao_inst_id"]] = true
    var form_ids: Dictionary = {}
    for form in raw_forms:
        if not (form is Dictionary) or not _valid_int(form.get("m_form_idx")) or not (form.get("m_slots") is Array):
            return "BAD_RAW_FORM"
        if form_ids.has(form["m_form_idx"]):
            return "DUPLICATE_RAW_FORM"
        form_ids[form["m_form_idx"]] = true
        var positions: Dictionary = {}
        for entry in form["m_slots"]:
            if not (entry is Dictionary) or not _valid_int(entry.get("m_pos")) or not _valid_int(entry.get("m_card_inst_id"), 1):
                return "BAD_FORM_SLOT"
            if positions.has(entry["m_pos"]):
                return "DUPLICATE_FORM_POSITION"
            if not card_ids.has(entry["m_card_inst_id"]):
                return "FORM_REFERENCES_MISSING_CARD"
            positions[entry["m_pos"]] = true
    return ""

func stage_isolated_subset(cards: Array, bag: Array, raw_forms: Array) -> Dictionary:
    if _phase != "ACTIVATED_QUARANTINE_ONLY" or _record == null or _record.get("m_info") != null:
        return {"ok": false, "reason": "NOT_READY_OR_PLAYER_BOUND"}
    var reason: String = _preflight(cards, bag, raw_forms)
    if reason != "":
        return {"ok": false, "reason": reason, "writes": 0}
    # Clone once at entry; preserve each nested Dictionary's identity thereafter.
    _cards = cards.duplicate(true)
    _bag = bag.duplicate(true)
    _forms_wire = raw_forms.duplicate(true)
    _phase = "STAGED_WIRE_SUBSET"
    _journal.append("RAW_SUBSET_STAGED_ONCE")
    return {"ok": true, "cards": _cards.size(), "bag": _bag.size(), "forms": _forms_wire.size(), "real_player": false}

func _fill_fabao(fb: Dictionary, is_equipped: bool) -> void:
    if _full_fill!=null:
        _full_fill.call("fill_fabao",fb)
        _journal.append("CARD_FILL_CALLS_GFABAO_FILL_ON_EMBEDDED" if is_equipped else "FABAO_ONLOADED_FILLS_BAG_ONLY")
        return
    var level: int = int(fb["m_level"])
    fb["name"] = str(_fabao_fixture["name"])
    fb["power"] = int(floor(float(_fabao_fixture["power"]) + level * float(_fabao_fixture["power_grow"])))
    for n in [1, 2, 3]:
        var key: String = "m_enchant_prop_id" + str(n)
        if not fb.has(key) or fb[key] == null or fb[key] == 0:
            fb[key] = int(_fabao_fixture["enchant_prop_id" + str(n)])
    # In Lua numeric 0 is truthy; host=0 must not fall back to -1.
    if not fb.has("m_host") or fb["m_host"] == null or (typeof(fb["m_host"]) == TYPE_BOOL and fb["m_host"] == false):
        fb["m_host"] = -1
    if is_equipped:
        _journal.append("CARD_FILL_CALLS_GFABAO_FILL_ON_EMBEDDED")
    else:
        _journal.append("FABAO_ONLOADED_FILLS_BAG_ONLY")

func run_source_onloaded_subset() -> Dictionary:
    if _phase != "STAGED_WIRE_SUBSET" or _record == null or _record.get("m_info") != null:
        return {"ok": false, "reason": "NOT_STAGED_OR_REAL_PLAYER"}
    _phase = "CARD_LOADING"
    for card in _cards:
        if _full_fill!=null:
            _full_fill.call("fill_card",card)
        else:
            var fixture: Dictionary = _card_fixtures.call("get_source_fixture", int(card["m_card_id"]))
            card["hp"] = float(fixture["base_hp"]) + int(card["m_level"]) * float(fixture["hp_grow"])
            card["name"] = str(fixture["name"])
        for slot in card["m_slots"]:
            _fill_fabao(slot["m_fabao"], true)
    _journal.append("CARD_ONLOADED_EVENT")
    _bus.call("dispatch_event", "Event_CardList_Changed")
    _phase = "FABAO_LOADING"
    for fb in _bag:
        _fill_fabao(fb, false)
    _journal.append("FABAO_ONLOADED_EVENT")
    _bus.call("dispatch_event", "Event_FabaoList_Changed")
    _phase = "FORM_LOADING"
    var transformed: Dictionary = {}
    for wire_form in _forms_wire:
        var index: int = int(wire_form["m_form_idx"]) + 1
        var slots: Dictionary = {}
        for entry in wire_form["m_slots"]:
            slots[int(entry["m_pos"]) + 1] = int(entry["m_card_inst_id"])
        transformed[index] = slots
    _forms = transformed
    _journal.append("FORM_ONLOADED_EVENT")
    _bus.call("dispatch_event", "Event_Form_Changed")
    _phase = "FULL_CATALOG_SUBSET_LOADED_READONLY" if _full_fill!=null else "ISOLATED_SUBSET_LOADED_REAL_MASTER_BLOCKED"
    _journal.append("SOURCE_GPLAY_RESET_ROLE_IMG_NOT_CALLED")
    return {"ok": true, "phase": _phase, "master_blocked": 14, "real_loaded": false}

func card_alias(instance_id: int) -> Dictionary:
    for card in _cards:
        if int(card.get("m_card_inst_id", -1)) == instance_id:
            return card
    return {}

func bag_alias(instance_id: int) -> Dictionary:
    for fb in _bag:
        if int(fb.get("m_fabao_inst_id", -1)) == instance_id:
            return fb
    return {}

func equipped_alias(instance_id: int) -> Dictionary:
    # Mirrors SCCard.GetFabaoListFromCards: write m_host/m_slot onto embedded object.
    for card in _cards:
        for slot in card["m_slots"]:
            var fb: Dictionary = slot["m_fabao"]
            fb["m_host"] = int(card["m_card_inst_id"])
            fb["m_slot"] = int(slot["m_slot_idx"])
            if int(fb["m_fabao_inst_id"]) == instance_id:
                return fb
    return {}

func lookup_fabao(instance_id: int) -> Dictionary:
    # Exact original query priority: bag first, equipped second.
    var found: Dictionary = bag_alias(instance_id)
    if not found.is_empty():
        return found
    return equipped_alias(instance_id)

func runtime_form(form_one_based: int) -> Dictionary:
    if not _forms.has(form_one_based):
        return {}
    return _forms[form_one_based]

func status() -> Dictionary:
    return {"phase": _phase, "cards": _cards.size(), "bag": _bag.size(),
        "raw_forms": _forms_wire.size(), "runtime_forms": _forms.size(),
        "real_player": false, "real_UI": false, "master_blocked": 14}

func journal() -> Array:
    return _journal.duplicate(true)

func can_bind_master() -> bool:
    return false

func close_isolated() -> void:
    _cards.clear()
    _bag.clear()
    _forms_wire.clear()
    _forms.clear()
    _fabao_fixture.clear()
    _full_fill=null
    _journal.clear()
    _bus = null
    _record = null
    _phase = "CLOSED"
