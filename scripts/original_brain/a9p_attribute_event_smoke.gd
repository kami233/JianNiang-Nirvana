extends SceneTree
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner = preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Port = preload("res://scripts/original_brain/original_card_attribute_event_stage30.gd")
const Gate = preload("res://scripts/original_brain/original_card_attribute_event_gate_stage30.gd")
var port: RefCounted = Port.new()
func _ok(v: bool, label: String) -> bool:
    if v:
        return true
    push_error("A9P_ATTRIBUTE_EVENT_SMOKE_FAILED " + label)
    print("A9P_ATTRIBUTE_EVENT_SMOKE_FAILED " + label + " " + JSON.stringify(port.call("snapshot")))
    quit(1)
    return false
func _initialize() -> void:
    call_deferred("_run")
func _snap() -> Dictionary:
    return port.call("snapshot")
func _row(inst: int) -> Dictionary:
    return _snap()["view"].get(inst, {})
func _count(key: String) -> int:
    return int(_snap()["counts"][key])
func _emit(ev: String, arg: int) -> bool:
    return bool(port.call("replay_source_event", ev, arg))
func _run() -> void:
    var c: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A9P_ATTRIBUTE_EVENT_SOURCE_CONTRACT.json"))
    if not _ok(c is Dictionary and c.get("stage", "") == "A9P" and c.get("source_sha", {}).size() == 66 and int(c.get("boundary", {}).get("master_blocked", -1)) == 14, "CONTRACT"): return
    var record: RefCounted = Record.new()
    var owner: RefCounted = Owner.new()
    var gate: RefCounted = Gate.new()
    if not _ok(bool(owner.call("open_isolated", record)), "A9N_OWNER_OPEN"): return
    var cards: Array = [
        {"m_card_id":145101001,"m_card_inst_id":901,"m_level":1,"m_slots":[],"m_NowHp":400},
        {"m_card_id":151102002,"m_card_inst_id":902,"m_level":1,"m_slots":[],"m_NowHp":3000},
        {"m_card_id":151102013,"m_card_inst_id":903,"m_level":1,"m_slots":[],"m_NowHp":2000}]
    var bag: Array = [{"m_fabao_id":221111001,"m_fabao_inst_id":701,"m_level":1}, {"m_fabao_id":221111001,"m_fabao_inst_id":702,"m_level":1}]
    var forms: Array = [{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":901},{"m_pos":1,"m_card_inst_id":902}]}, {"m_form_idx":8,"m_slots":[]}, {"m_form_idx":1,"m_slots":[]}]
    if not _ok(bool((owner.call("stage_isolated_subset",cards,bag,forms) as Dictionary).get("ok",false)) and bool((owner.call("run_source_onloaded_subset") as Dictionary).get("ok",false)),"A9N_SUBSET"): return
    var card: Dictionary = owner.call("card_alias",901)
    var gear: Dictionary = owner.call("bag_alias",701)
    var other_gear: Dictionary = owner.call("bag_alias",702)
    # A9N's FillInfo is partial. Restore only the SHA-verified source element
    # for this fixture, no invented metadata or real gear writes.
    gear["element_type"] = str(c["fabao_fixture"]["element_type"])
    other_gear["element_type"] = str(c["fabao_fixture"]["element_type"])
    if not _ok(bool(port.call("open_projection",record,owner,0,901,901)),"OPEN_PROJECTION"): return
    if not _ok(int(_row(901)["max_hp"]) == 642 and int(_row(901)["now_hp"]) == 400 and int(_row(902)["max_hp"]) == 4289 and _count("form") == 1,"SOURCE_BASELINE"): return
    # Deliberate fixture replay of A9O's already tested bag-to-card ownership change.
    # Use same object, not a second asset table. A9O is regression-tested by installer.
    var owner_bag: Array = owner.get("_bag")
    var slots: Array = card["m_slots"]
    slots.append({"m_slot_idx":1,"m_fabao":gear})
    owner_bag.remove_at(0)
    if not _ok(is_same(gear,owner.call("lookup_fabao",701)) and (owner.call("bag_alias",701) as Dictionary).is_empty(),"ALIAS_AFTER_EQUIP"): return
    if not _ok(_emit("Event_FabaoList_Changed",701) and _count("form") == 1 and int(_row(901)["compose_fit"]) == 0,"BAG_EVENT_NOT_FORM_REFRESH"): return
    if not _ok(_emit("Event_Card_Changed",901) and _count("form") == 2 and int(_row(901)["compose_fit"]) == 1 and int(_row(901)["max_hp"]) == 680 and int(_row(901)["now_hp"]) == 400,"EQUIP_RECOMPUTE_CURRENT_HP_UNCHANGED"): return
    if not _ok(_count("protect") == 1 and _count("form_main") == 1 and _count("enhance") == 2,"SOURCE_CALLBACK_TARGETS"): return
    # Original AddFabaoLevel updates m_level then FillInfo then host-dependent event.
    gear["m_level"] = int(gear["m_level"]) + 1
    gear["power"] = int(floor(float(c["fabao_fixture"]["power"]) + int(gear["m_level"]) * float(c["fabao_fixture"]["power_grow"])))
    if not _ok(int(gear["m_host"]) == 901 and _emit("Event_Card_Changed",901) and int(_row(901)["gear_power_observed"]["701"]) == 88 and int(_row(901)["max_hp"]) == 680,"EQUIPPED_LEVEL_POWER_NOT_COMPOSE_LEVEL"): return
    other_gear["m_level"] = 2
    other_gear["power"] = 88
    if not _ok(_emit("Event_FabaoList_Changed",702) and _count("form") == 3,"BAG_LEVEL_NO_FORM_RECALC"): return
    # idx=8 event is ignored by UISelectForm displaying idx=0, even though
    # source paired-form relation changed; do not invent a global refresh.
    var support: Dictionary = owner.call("runtime_form",9)
    support[1] = 903
    support["ischanged"] = true
    if not _ok(_emit("Event_Form_Changed",8) and _count("ignored_form") == 1 and int(_row(902)["max_hp"]) == 4289,"OTHER_FORM_EVENT_IGNORED"): return
    # Original IsCardUsing returns 8, truthy; event triggers selected form update.
    if not _ok(_emit("Event_Card_Changed",903) and _count("form") == 4 and is_equal_approx(float(_row(902)["buff"]["hp_max_relation"]),0.25) and int(_row(902)["max_hp"]) == 5361 and int(_row(902)["now_hp"]) == 3000,"PAIRED_FORM_RELATION_RECALC"): return
    support.erase(1)
    var main_form: Dictionary = owner.call("runtime_form",1)
    main_form[3] = 903
    main_form["ischanged"] = true
    if not _ok(_emit("Event_Form_Changed",0) and _count("form") == 5 and _row(903).size() > 0 and int(_row(902)["max_hp"]) == 5361,"FORM_ZERO_TRUTHY_AND_MATCHED_REFRESH"): return
    # Remove equipment and send bag event before card event, same alias.
    slots.remove_at(0)
    gear["m_host"] = -1
    owner_bag.append(gear)
    if not _ok(_emit("Event_FabaoList_Changed",701) and _count("form") == 5 and _emit("Event_Card_Changed",901) and int(_row(901)["max_hp"]) == 642 and int(card["m_NowHp"]) == 400 and is_same(gear,owner.call("bag_alias",701)),"UNEQUIP_RECOMPUTE"): return
    if not _ok(bool(gate.call("audit",record,owner,port)) and not bool(gate.call("can_release_master")),"MASTER_14_BOUNDARY"): return
    var before: Dictionary = _snap()["counts"]
    port.call("close_projection")
    if not _ok(not _emit("Event_Card_Changed",901) and _snap()["counts"] == before,"CLOSED_CALLBACK_LEASE"): return
    owner.call("close_isolated")
    if not _ok(record.get("m_info") == null and not bool(record.call("is_packet_bound")),"REAL_RECORD_UNBOUND"): return
    print("A9P_ATTRIBUTE_EVENT_SMOKE_PASS compose=PASS relation=PASS level_event=PASS current_hp_unchanged=PASS ui_projection=PASS master_blocked=14")
    print("A9P_BOUNDARY SOURCE_CALLBACK_PROJECTION_ONLY no_real_inventory no_real_form no_real_listener no_real_hp_write no_real_UI no_master no_real_player no_GM no_save no_main no_HUD")
    quit(0)
