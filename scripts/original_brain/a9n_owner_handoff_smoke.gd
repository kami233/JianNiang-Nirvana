extends SceneTree

const Port = preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Gate = preload("res://scripts/original_brain/original_card_fabao_form_owner_gate_stage28.gd")
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const C_PATH: String = "res://legacy_ui/original_brain/A9N_OWNER_HANDOFF_SOURCE_CONTRACT.json"

class Observer:
    extends RefCounted
    var port: RefCounted
    var seen: Array = []
    var snapshot: Array = []
    func on_card(_args: Variant) -> void:
        seen.append("card")
        var card: Dictionary = port.call("card_alias", 901)
        var embedded: Dictionary = card.get("m_slots", [])[0].get("m_fabao", {})
        var bag: Dictionary = port.call("bag_alias", 701)
        snapshot.append({"at": "card", "card_hp": int(card.get("hp", -1)),
            "embedded_filled": embedded.has("power"), "bag_filled": bag.has("power"),
            "form_loaded": int((port.call("status") as Dictionary).get("runtime_forms", -1))})
    func on_fabao(_args: Variant) -> void:
        seen.append("fabao")
        var bag: Dictionary = port.call("bag_alias", 701)
        snapshot.append({"at": "fabao", "bag_filled": bag.has("power"),
            "form_loaded": int((port.call("status") as Dictionary).get("runtime_forms", -1))})
    func on_form(_args: Variant) -> void:
        seen.append("form")
        snapshot.append({"at": "form", "form_slot": (port.call("runtime_form", 1) as Dictionary).get(1, -1)})

func _ok(v: bool, label: String) -> bool:
    if v:
        return true
    push_error("A9N_OWNER_HANDOFF_SMOKE_FAILED " + label)
    print("A9N_OWNER_HANDOFF_SMOKE_FAILED " + label)
    quit(1)
    return false

func _initialize() -> void:
    call_deferred("_test")

func _test() -> void:
    var contract: Variant = JSON.parse_string(FileAccess.get_file_as_string(C_PATH))
    if not _ok(contract is Dictionary and contract.get("stage", "") == "A9N"
        and contract.get("master_onloaded_subset", []) == ["SCCard", "SCFabao", "SCForm"]
        and int(contract.get("source_fabao_fixture", {}).get("m_fabao_id", -1)) == 221111001,
        "ORIGINAL_SOURCE_SEQUENCE_AND_FIXTURE"): return
    var record: RefCounted = Record.new()
    var port: RefCounted = Port.new()
    var gate: RefCounted = Gate.new()
    if not _ok(record.get("m_info") == null and port.call("open_isolated", record),
        "A8M_RECORD_UNBOUND_GFABAO_ACTIVATION_SIMULATED"): return
    var cards: Array = [{"m_card_id": 145101001, "m_card_inst_id": 901,
        "m_level": 1, "m_slots": [{"m_slot_idx": 2, "m_fabao": {
            "m_fabao_id": 221111001, "m_fabao_inst_id": 702, "m_level": 1}}]}]
    var bag: Array = [{"m_fabao_id": 221111001,
        "m_fabao_inst_id": 701, "m_level": 2, "m_host": 0}]
    var forms: Array = [{"m_form_idx": 0,
        "m_slots": [{"m_pos": 0, "m_card_inst_id": 901}]}]
    var invalid_bag: Array = [{"m_fabao_id": 221111001, "m_fabao_inst_id": 702, "m_level": 2}]
    var reject: Dictionary = port.call("stage_isolated_subset", cards, invalid_bag, forms)
    if not _ok(not bool(reject.get("ok", true)) and reject.get("reason", "") == "DUPLICATE_FABAO_INSTANCE"
        and int(reject.get("writes", -1)) == 0, "A8Q_SHARED_OWNERSHIP_PREFLIGHT_NO_PARTIAL_WRITES"): return
    var bad_forms: Array = [{"m_form_idx": 0, "m_slots": [{"m_pos": 0, "m_card_inst_id": 999}]}]
    var bad: Dictionary = port.call("stage_isolated_subset", cards, bag, bad_forms)
    if not _ok(not bool(bad.get("ok", true)) and bad.get("reason", "") == "FORM_REFERENCES_MISSING_CARD",
        "A8Q_FORM_REFERENCE_PREFLIGHT"): return
    var stage: Dictionary = port.call("stage_isolated_subset", cards, bag, forms)
    if not _ok(bool(stage.get("ok", false)) and int(stage.get("cards", 0)) == 1
        and int(stage.get("bag", 0)) == 1, "SOURCE_PACKET_SUBSET_STAGED_ONCE"): return
    var obs: Observer = Observer.new()
    obs.port = port
    var a: int = int(port.call("add_listener", "Event_CardList_Changed", Callable(obs, "on_card")))
    var b: int = int(port.call("add_listener", "Event_FabaoList_Changed", Callable(obs, "on_fabao")))
    var c: int = int(port.call("add_listener", "Event_Form_Changed", Callable(obs, "on_form")))
    if not _ok(a > 0 and b > 0 and c > 0, "A8M_EVENT_BUS_THREE_SOURCE_EVENTS"): return
    var result: Dictionary = port.call("run_source_onloaded_subset")
    if not _ok(bool(result.get("ok", false)) and obs.seen == ["card", "fabao", "form"],
        "SOURCE_ORDER_CARD_BEFORE_FABAO_BEFORE_FORM"): return
    if not _ok(obs.snapshot.size() == 3 and int(obs.snapshot[0]["card_hp"]) == 569
        and bool(obs.snapshot[0]["embedded_filled"])
        and not bool(obs.snapshot[0]["bag_filled"]) and int(obs.snapshot[0]["form_loaded"]) == 0,
        "CARD_EVENT_SEES_EQUIPPED_FILLED_BEFORE_FABAO_ONLOADED"): return
    if not _ok(bool(obs.snapshot[1]["bag_filled"]) and int(obs.snapshot[1]["form_loaded"]) == 0,
        "FABAO_EVENT_SEES_BAG_FILLED_FORM_RAW"): return
    if not _ok(int(obs.snapshot[2]["form_slot"]) == 901
        and int((port.call("runtime_form", 1) as Dictionary).get(1, -1)) == 901,
        "FORM_EVENT_SEES_ONE_BASED_RUNTIME_FORM"): return
    var bag_alias: Dictionary = port.call("lookup_fabao", 701)
    var equipped_alias: Dictionary = port.call("lookup_fabao", 702)
    if not _ok(int(bag_alias.get("power", -1)) == 88
        and int(equipped_alias.get("power", -1)) == 84
        and int(bag_alias.get("m_host", -9)) == 0
        and int(equipped_alias.get("m_host", -9)) == 901
        and int(equipped_alias.get("m_slot", -9)) == 2,
        "ORIGINAL_FABAO_FILL_SOURCE_POWER_AND_LUA_ZERO_HOST"): return
    # Source GetFabaoListFromCards modifies embedded equipment, not a clone.
    equipped_alias["m_slot"] = 5
    var source_card: Dictionary = port.call("card_alias", 901)
    var source_gear: Dictionary = source_card["m_slots"][0]["m_fabao"]
    if not _ok(int(source_gear.get("m_slot", -1)) == 5,
        "EQUIPPED_FABAO_SAME_REFERENCE_NO_DUPLICATE_ASSET"): return
    var second: Dictionary = port.call("run_source_onloaded_subset")
    if not _ok(not bool(second.get("ok", true)) and obs.seen.size() == 3,
        "FORM_RAW_TO_RUNTIME_ONE_TIME_ONLY"): return
    if not _ok(bool((gate.call("inspect", record, result, port.call("status"), port.call("journal")) as Dictionary).get("ok", false))
        and not bool(gate.call("can_release_master")) and not bool(port.call("can_bind_master"))
        and record.get("m_info") == null, "REAL_MASTER_AND_PLAYER_STILL_BLOCKED"): return
    port.call("remove_listener", "Event_CardList_Changed", a)
    port.call("remove_listener", "Event_FabaoList_Changed", b)
    port.call("remove_listener", "Event_Form_Changed", c)
    port.call("close_isolated")
    if not _ok(record.get("m_info") == null and (port.call("status") as Dictionary).get("phase") == "CLOSED",
        "QUARANTINE_CLOSED_NO_PLAYER_BINDING"): return
    print("A9N_OWNER_HANDOFF_SMOKE_PASS onloaded_order=PASS embedded_fabao_preload=PASS bag_form_state=PASS same_alias=PASS duplicate_onloaded=BLOCKED master_blocked=14")
    print("A9N_BOUNDARY ISOLATED_OWNER_SUBSET_ONLY no_real_GFabao no_real_form no_GPlay no_master no_real_player no_GM no_save no_main no_HUD")
    quit(0)
