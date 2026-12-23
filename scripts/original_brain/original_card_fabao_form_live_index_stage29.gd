extends RefCounted

# A9O: an invalidatable LOOKUP VIEW of A9N's one isolated object graph.
# Owns no card/fabao/form assets, no global listener bus, no real player state.
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner = preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const CONTRACT = "res://legacy_ui/original_brain/A9O_LIVE_INDEX_SOURCE_CONTRACT.json"
var _record: RefCounted = null
var _owner: RefCounted = null
var _phase: String = "CLOSED"
var _topology: String = ""
var _locations: Dictionary = {}
var _revision: int = 0
var _last_error: String = ""
var _journal: Array = []
var _full_readonly: bool = false

func _owner_phase() -> String:
    return "FULL_CATALOG_SUBSET_LOADED_READONLY" if _full_readonly else "ISOLATED_SUBSET_LOADED_REAL_MASTER_BLOCKED"


func _valid_inst(value: Variant) -> bool:
    return typeof(value) == TYPE_INT and int(value) > 0

func _scan_graph() -> Dictionary:
    if _owner == null:
        return {"ok": false, "reason": "OWNER_MISSING"}
    var cards: Variant = _owner.get("_cards")
    var bag: Variant = _owner.get("_bag")
    var forms: Variant = _owner.get("_forms")
    if not (cards is Array) or not (bag is Array) or not (forms is Dictionary):
        return {"ok": false, "reason": "OWNER_SHAPE_CHANGED"}
    var card_seen: Dictionary = {}
    var locations: Dictionary = {}
    var pieces: PackedStringArray = PackedStringArray()
    for c in cards:
        if not (c is Dictionary) or not _valid_inst(c.get("m_card_inst_id")):
            return {"ok": false, "reason": "INVALID_CARD"}
        var cid: int = int(c["m_card_inst_id"])
        if card_seen.has(cid):
            return {"ok": false, "reason": "DUPLICATE_CARD"}
        card_seen[cid] = true
        pieces.append("C:%d:%d" % [cid, int(c.get("m_card_id", -1))])
        var slots: Variant = c.get("m_slots")
        if not (slots is Array):
            return {"ok": false, "reason": "INVALID_SLOTS"}
        var used_slots: Dictionary = {}
        for slot in slots:
            if not (slot is Dictionary) or typeof(slot.get("m_slot_idx")) != TYPE_INT or not (slot.get("m_fabao") is Dictionary):
                return {"ok": false, "reason": "INVALID_EQUIPPED_SLOT"}
            var slot_idx: int = int(slot["m_slot_idx"])
            if slot_idx < 0 or used_slots.has(slot_idx):
                return {"ok": false, "reason": "DUPLICATE_EQUIPPED_SLOT"}
            used_slots[slot_idx] = true
            var fb: Dictionary = slot["m_fabao"]
            if not _valid_inst(fb.get("m_fabao_inst_id")):
                return {"ok": false, "reason": "INVALID_EQUIPPED_INSTANCE"}
            var fid: int = int(fb["m_fabao_inst_id"])
            if locations.has(fid):
                return {"ok": false, "reason": "DUPLICATE_FABAO_INSTANCE"}
            locations[fid] = {"where": "EQUIPPED", "card": cid, "slot": slot_idx}
            pieces.append("E:%d:%d:%d" % [fid, cid, slot_idx])
    for fb in bag:
        if not (fb is Dictionary) or not _valid_inst(fb.get("m_fabao_inst_id")):
            return {"ok": false, "reason": "INVALID_BAG_INSTANCE"}
        var fid: int = int(fb["m_fabao_inst_id"])
        if locations.has(fid):
            return {"ok": false, "reason": "DUPLICATE_FABAO_INSTANCE"}
        locations[fid] = {"where": "BAG"}
        pieces.append("B:%d" % fid)
    for form_idx in forms:
        if typeof(form_idx) != TYPE_INT or not (forms[form_idx] is Dictionary):
            return {"ok": false, "reason": "INVALID_RUNTIME_FORM"}
        var slots: Dictionary = forms[form_idx]
        for pos in slots:
            if typeof(pos) != TYPE_INT:
                if str(pos) == "ischanged":
                    continue
                return {"ok": false, "reason": "INVALID_FORM_POSITION"}
            var cid: Variant = slots[pos]
            if int(pos) < 1 or not _valid_inst(cid) or not card_seen.has(int(cid)):
                return {"ok": false, "reason": "FORM_REFERENCES_MISSING_CARD"}
            pieces.append("F:%d:%d:%d" % [int(form_idx), int(pos), int(cid)])
    pieces.sort()
    return {"ok": true, "signature": "|".join(pieces), "locations": locations,
        "cards": card_seen.size(), "fabaos": locations.size(), "forms": forms.size()}

func _state_ok() -> bool:
    if _phase != "READY_INDEXED_ISOLATED_ONLY" or _record == null or _owner == null:
        _last_error = "NOT_READY"
        return false
    if _record.get("m_info") != null or bool(_record.call("is_packet_bound")):
        _last_error = "REAL_PLAYER_BOUND"
        return false
    if str((_owner.call("status") as Dictionary).get("phase", "")) != _owner_phase():
        _last_error = "A9N_OWNER_NOT_LOADED"
        return false
    var live: Dictionary = _scan_graph()
    if not bool(live.get("ok", false)):
        _last_error = "INVALID_TOPOLOGY:" + str(live.get("reason", ""))
        return false
    if str(live["signature"]) != _topology:
        _last_error = "INDEX_STALE_REBUILD_REQUIRED"
        return false
    return true

func attach_quarantine(record: RefCounted, owner: RefCounted) -> bool:
    return _attach(record,owner,false)

func attach_full_catalog_readonly(record: RefCounted, owner: RefCounted) -> bool:
    if get_script().resource_path != "res://scripts/original_brain/original_card_fabao_form_live_index_stage29.gd": return false
    return _attach(record,owner,true)

func _attach(record: RefCounted, owner: RefCounted, full: bool) -> bool:
    if _phase != "CLOSED" or record == null or owner == null:
        return false
    if record.get_script() != Record or owner.get_script() != Owner:
        return false
    if record.get("m_info") != null or owner.get("_record") != record:
        return false
    var wanted: String = "FULL_CATALOG_SUBSET_LOADED_READONLY" if full else "ISOLATED_SUBSET_LOADED_REAL_MASTER_BLOCKED"
    if str((owner.call("status") as Dictionary).get("phase", "")) != wanted:
        return false
    var cfg: Variant = JSON.parse_string(FileAccess.get_file_as_string(CONTRACT))
    if not (cfg is Dictionary) or cfg.get("stage", "") != "A9O" or int(cfg.get("boundary", {}).get("master_blocked", -1)) != 14:
        return false
    _record = record
    _owner = owner
    _phase = "READY_INDEXED_ISOLATED_ONLY"
    var built: Dictionary = _scan_graph()
    if not bool(built.get("ok", false)):
        _phase = "CLOSED"
        _record = null
        _owner = null
        return false
    _full_readonly=full
    _topology = str(built["signature"])
    _locations = built["locations"]
    _revision = 1
    _journal.append("INITIAL_INDEX_BUILT_FROM_A9N_OWNER")
    return true

func last_error() -> String:
    return _last_error

func revision() -> int:
    return _revision

func rebuild_after_external_change() -> Dictionary:
    if _full_readonly and (_owner==null or str((_owner.call("status") as Dictionary).get("phase",""))!=_owner_phase()):
        return {"ok":false,"reason":"FULL_CATALOG_OWNER_CLOSED"}
    # Explicit, post-validated reindex. Not an implicit stale-cache overwrite.
    if _phase != "READY_INDEXED_ISOLATED_ONLY" or _record == null or _record.get("m_info") != null:
        return {"ok": false, "reason": "NOT_SAFE_TO_REBUILD"}
    var built: Dictionary = _scan_graph()
    if not bool(built.get("ok", false)):
        return built
    _topology = str(built["signature"])
    _locations = built["locations"]
    _revision += 1
    _last_error = ""
    _journal.append("TOPOLOGY_REINDEXED_EXPLICITLY")
    return {"ok": true, "revision": _revision, "cards": built["cards"], "fabaos": built["fabaos"]}

func card_by_inst_id(instance_id: Variant) -> Dictionary:
    if not _valid_inst(instance_id) or not _state_ok():
        return {}
    return _owner.call("card_alias", int(instance_id))

func fabao_by_inst_id(instance_id: Variant) -> Dictionary:
    if not _valid_inst(instance_id) or not _state_ok():
        return {}
    # A9N forwards to SCFabao's original bag-first then equipped lookup.
    return _owner.call("lookup_fabao", int(instance_id))

func fabao_id_by_inst_id(instance_id: Variant) -> Variant:
    var fb: Dictionary = fabao_by_inst_id(instance_id)
    return null if fb.is_empty() else fb.get("m_fabao_id")

func owner_of_fabao(instance_id: Variant) -> Dictionary:
    if not _valid_inst(instance_id) or not _state_ok():
        return {}
    if not _locations.has(int(instance_id)):
        return {}
    return (_locations[int(instance_id)] as Dictionary).duplicate(true)

func form_card_at(form_idx_zero: int, pos_zero: int) -> Variant:
    if form_idx_zero < 0 or pos_zero < 0 or not _state_ok():
        return null
    var slots: Dictionary = _owner.call("runtime_form", form_idx_zero + 1)
    return slots.get(pos_zero + 1)

func _commit_topology(event_list: Array) -> Dictionary:
    var built: Dictionary = _scan_graph()
    if not bool(built.get("ok", false)):
        _last_error = "POST_MUTATION_INVALID:" + str(built.get("reason", ""))
        return {"ok": false, "reason": _last_error, "partial_write": true}
    _topology = str(built["signature"])
    _locations = built["locations"]
    _revision += 1
    var bus: RefCounted = _owner.get("_bus")
    for entry in event_list:
        if not bool(bus.call("dispatch_event", str(entry[0]), entry[1])):
            _last_error = "EVENT_DISPATCH_FAILED_NO_ROLLBACK"
            return {"ok": false, "reason": _last_error, "partial_write": true}
    if not _state_ok():
        return {"ok": false, "reason": _last_error, "partial_write": true}
    return {"ok": true, "revision": _revision, "events": event_list.size(), "real_write": false}

func equip_from_bag(card_id: int, slot_zero: int, fabao_id: int) -> Dictionary:
    if _full_readonly: return {"ok":false,"reason":"FULL_CATALOG_TRANSACTIONS_BLOCKED"}
    if not _state_ok():
        return {"ok": false, "reason": _last_error}
    if slot_zero < 0 or not _locations.has(fabao_id) or str((_locations[fabao_id] as Dictionary).get("where", "")) != "BAG":
        return {"ok": false, "reason": "FABAO_NOT_IN_BAG"}
    var card: Dictionary = card_by_inst_id(card_id)
    if card.is_empty():
        return {"ok": false, "reason": "CARD_MISSING"}
    for slot in card["m_slots"]:
        if int(slot["m_slot_idx"]) == slot_zero:
            return {"ok": false, "reason": "SLOT_OCCUPIED_NO_SOURCE_REPLACEMENT_IN_THIS_PORT"}
    var bag: Array = _owner.get("_bag")
    for i in range(bag.size()):
        if int(bag[i]["m_fabao_inst_id"]) == fabao_id:
            var fb: Dictionary = bag[i]
            card["m_slots"].append({"m_slot_idx": slot_zero, "m_fabao": fb})
            bag.remove_at(i)
            fb["m_host"] = card_id
            fb["m_slot"] = slot_zero
            _journal.append("EQUIP_SAME_FABAO_ALIAS_BAG_TO_CARD")
            return _commit_topology([["Event_FabaoList_Changed", fabao_id], ["Event_Card_Changed", card_id]])
    return {"ok": false, "reason": "SOURCE_BAG_CHANGED"}

func unequip_to_bag(card_id: int, slot_zero: int) -> Dictionary:
    if _full_readonly: return {"ok":false,"reason":"FULL_CATALOG_TRANSACTIONS_BLOCKED"}
    if not _state_ok():
        return {"ok": false, "reason": _last_error}
    var card: Dictionary = card_by_inst_id(card_id)
    if card.is_empty():
        return {"ok": false, "reason": "CARD_MISSING"}
    var slots: Array = card["m_slots"]
    for i in range(slots.size()):
        if int(slots[i]["m_slot_idx"]) == slot_zero:
            var fb: Dictionary = slots[i]["m_fabao"]
            var fabao_id: int = int(fb["m_fabao_inst_id"])
            slots.remove_at(i)
            fb["m_host"] = -1
            # Original AddFabao does not clear stale m_slot; preserve that source quirk.
            var bag: Array = _owner.get("_bag")
            bag.append(fb)
            _journal.append("UNEQUIP_SAME_FABAO_ALIAS_CARD_TO_BAG")
            return _commit_topology([["Event_FabaoList_Changed", fabao_id], ["Event_Card_Changed", card_id]])
    return {"ok": false, "reason": "SLOT_EMPTY"}

func set_form_inst(form_idx_zero: int, slot_zero: int, card_id: int) -> Dictionary:
    if _full_readonly: return {"ok":false,"reason":"FULL_CATALOG_TRANSACTIONS_BLOCKED"}
    if not _state_ok():
        return {"ok": false, "reason": _last_error}
    if form_idx_zero < 0 or slot_zero < 0 or card_by_inst_id(card_id).is_empty():
        return {"ok": false, "reason": "INVALID_CARD_OR_SLOT"}
    var forms: Dictionary = _owner.get("_forms")
    var form_key: int = form_idx_zero + 1
    if not forms.has(form_key):
        return {"ok": false, "reason": "FORM_NOT_LOADED"}
    var slots: Dictionary = forms[form_key]
    var dest: int = slot_zero + 1
    var changed: bool = slots.get(dest) != card_id
    # Original SetFormInst removes previous occurrence regardless of whether target changes.
    for pos in slots.keys():
        if typeof(pos) == TYPE_INT and int(pos) != dest and slots[pos] == card_id:
            slots.erase(pos)
    if changed:
        slots[dest] = card_id
        slots["ischanged"] = true
        _journal.append("SOURCE_SETFORMINST_CHANGED")
        return _commit_topology([["Event_Form_Changed", form_idx_zero]])
    # An already-existing duplicate was removed; source emits no event in this case.
    return _commit_topology([])

func change_fabao_level(fabao_id: int, new_level: int) -> Dictionary:
    if _full_readonly: return {"ok":false,"reason":"FULL_CATALOG_TRANSACTIONS_BLOCKED"}
    if not _state_ok():
        return {"ok": false, "reason": _last_error}
    if new_level < 1:
        return {"ok": false, "reason": "INVALID_LEVEL"}
    var fb: Dictionary = fabao_by_inst_id(fabao_id)
    if fb.is_empty():
        return {"ok": false, "reason": "MISSING_FABAO"}
    fb["m_level"] = new_level
    var config: Dictionary = _owner.get("_fabao_fixture")
    fb["power"] = int(floor(float(config["power"]) + new_level * float(config["power_grow"])))
    var where: String = str((_locations[fabao_id] as Dictionary).get("where", ""))
    if where == "EQUIPPED":
        var host: int = int((_locations[fabao_id] as Dictionary).get("card", -1))
        _journal.append("EQUIPPED_LEVEL_EVENT_ROUTES_TO_CARD")
        return _commit_topology([["Event_Card_Changed", host]])
    _journal.append("BAG_LEVEL_EVENT_ROUTES_TO_FABAO")
    return _commit_topology([["Event_FabaoList_Changed", fabao_id]])

func diagnostics() -> Dictionary:
    return {"phase": _phase, "revision": _revision, "last_error": _last_error,
        "real_player": false, "master_blocked": 14, "location_count": _locations.size()}

func journal() -> Array:
    return _journal.duplicate(true)

func can_bind_real_player() -> bool:
    return false

func close_quarantine() -> void:
    _record = null
    _owner = null
    _locations.clear()
    _full_readonly=false
    _topology = ""
    _phase = "CLOSED"
    _last_error = ""
