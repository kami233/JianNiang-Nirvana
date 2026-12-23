extends SceneTree
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner = preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Index = preload("res://scripts/original_brain/original_card_fabao_form_live_index_stage29.gd")
const Gate = preload("res://scripts/original_brain/original_card_fabao_form_live_index_gate_stage29.gd")
const C_PATH: String = "res://legacy_ui/original_brain/A9O_LIVE_INDEX_SOURCE_CONTRACT.json"

class Observer:
    extends RefCounted
    var calls: Array = []
    func on_card(args: Variant) -> void:
        calls.append("CARD:%s" % str(args))
    func on_fabao(args: Variant) -> void:
        calls.append("FABAO:%s" % str(args))
    func on_form(args: Variant) -> void:
        calls.append("FORM:%s" % str(args))

func _ok(good: bool, label: String) -> bool:
    if good:
        return true
    push_error("A9O_LIVE_INDEX_SMOKE_FAILED " + label)
    print("A9O_LIVE_INDEX_SMOKE_FAILED " + label)
    quit(1)
    return false

func _initialize() -> void:
    call_deferred("_test")

func _test() -> void:
    var c: Variant = JSON.parse_string(FileAccess.get_file_as_string(C_PATH))
    if not _ok(c is Dictionary and c.get("stage", "") == "A9O"
        and int(c.get("boundary", {}).get("master_blocked", -1)) == 14
        and bool(c.get("query_semantics", {}).get("bag_first", false)), "SOURCE_CONTRACT"): return
    var record: RefCounted = Record.new()
    var owner: RefCounted = Owner.new()
    var index: RefCounted = Index.new()
    var gate: RefCounted = Gate.new()
    if not _ok(owner.call("open_isolated", record), "A9N_METHOD_ACTIVATION"): return
    var cards: Array = [
        {"m_card_id": 145101001, "m_card_inst_id": 901, "m_level": 1,
         "m_slots": [{"m_slot_idx": 2, "m_fabao": {"m_fabao_id": 221111001, "m_fabao_inst_id": 702, "m_level": 1}}]},
        {"m_card_id": 145101001, "m_card_inst_id": 902, "m_level": 1, "m_slots": []}]
    var bag: Array = [{"m_fabao_id": 221111001, "m_fabao_inst_id": 701, "m_level": 2, "m_host": 0}]
    var forms: Array = [{"m_form_idx": 0, "m_slots": [
        {"m_pos": 0, "m_card_inst_id": 901}, {"m_pos": 1, "m_card_inst_id": 902}]}]
    if not _ok(bool((owner.call("stage_isolated_subset", cards, bag, forms) as Dictionary).get("ok", false))
        and bool((owner.call("run_source_onloaded_subset") as Dictionary).get("ok", false)),
        "A9N_MODEL_SUBSET_LOADED"): return
    if not _ok(index.call("attach_quarantine", record, owner), "ONLY_A9N_SAME_RECORD_OWNER_ALLOWED"): return
    if not _ok((index.call("card_by_inst_id", true) as Dictionary).is_empty()
        and (index.call("card_by_inst_id", -1) as Dictionary).is_empty()
        and (index.call("card_by_inst_id", 999) as Dictionary).is_empty()
        and int((index.call("card_by_inst_id", 901) as Dictionary).get("m_card_id", -1)) == 145101001,
        "SOURCE_CARD_ID_LOOKUP_AND_BOOLEAN_REJECTION"): return
    if not _ok(index.call("form_card_at", 0, 0) == 901
        and index.call("form_card_at", 0, 1) == 902
        and index.call("form_card_at", 0, 2) == null,
        "SOURCE_FORM_ZERO_BASED_GETTER"): return
    var alias_card: Dictionary = index.call("card_by_inst_id", 901)
    alias_card["A9O_ALIAS_TEST"] = 1
    if not _ok(int((owner.call("card_alias", 901) as Dictionary).get("A9O_ALIAS_TEST", 0)) == 1,
        "CARD_LOOKUP_RETURNS_SAME_INSTANCE"): return
    var bag_fabao: Dictionary = index.call("fabao_by_inst_id", 701)
    var embedded_fabao: Dictionary = index.call("fabao_by_inst_id", 702)
    if not _ok(int(bag_fabao.get("m_host", -99)) == 0
        and int(embedded_fabao.get("m_host", -1)) == 901
        and int(embedded_fabao.get("m_slot", -1)) == 2
        and index.call("fabao_id_by_inst_id", 702) == 221111001
        and str((index.call("owner_of_fabao", 701) as Dictionary).get("where", "")) == "BAG"
        and str((index.call("owner_of_fabao", 702) as Dictionary).get("where", "")) == "EQUIPPED",
        "FABAO_BAG_FIRST_EQUIPPED_ALIAS"): return
    var observer: Observer = Observer.new()
    var bus: RefCounted = owner.get("_bus")
    var t1: int = int(bus.call("add_listener", "Event_Card_Changed", Callable(observer, "on_card")))
    var t2: int = int(bus.call("add_listener", "Event_FabaoList_Changed", Callable(observer, "on_fabao")))
    var t3: int = int(bus.call("add_listener", "Event_Form_Changed", Callable(observer, "on_form")))
    if not _ok(t1 > 0 and t2 > 0 and t3 > 0, "REUSE_A8M_SINGLE_BUS"): return
    var first: Dictionary = index.call("equip_from_bag", 902, 3, 701)
    if not _ok(bool(first.get("ok", false)) and observer.calls == ["FABAO:701", "CARD:902"]
        and (owner.call("bag_alias", 701) as Dictionary).is_empty()
        and int((index.call("owner_of_fabao", 701) as Dictionary).get("card", -1)) == 902
        and int((index.call("fabao_by_inst_id", 701) as Dictionary).get("m_host", -1)) == 902,
        "EQUIP_BAG_TO_CARD_NO_ASSET_CLONE_EVENT_ORDER"): return
    bag_fabao["A9O_IDENTITY_MARKER"] = 68
    if not _ok(int((index.call("fabao_by_inst_id", 701) as Dictionary).get("A9O_IDENTITY_MARKER", -1)) == 68,
        "EQUIPPED_OBJECT_IS_ORIGINAL_BAG_DICTIONARY"): return
    observer.calls.clear()
    var equip_level: Dictionary = index.call("change_fabao_level", 701, 3)
    if not _ok(bool(equip_level.get("ok", false)) and observer.calls == ["CARD:902"]
        and int((index.call("fabao_by_inst_id", 701) as Dictionary).get("power", -1)) == 92,
        "EQUIPPED_LEVEL_EVENT_ROUTED_TO_CARD"): return
    observer.calls.clear()
    var back: Dictionary = index.call("unequip_to_bag", 902, 3)
    if not _ok(bool(back.get("ok", false)) and observer.calls == ["FABAO:701", "CARD:902"]
        and str((index.call("owner_of_fabao", 701) as Dictionary).get("where", "")) == "BAG"
        and int((owner.call("bag_alias", 701) as Dictionary).get("A9O_IDENTITY_MARKER", -1)) == 68
        and int((index.call("fabao_by_inst_id", 701) as Dictionary).get("m_host", 0)) == -1,
        "UNEQUIP_SAME_INSTANCE_RETURNED_TO_BAG"): return
    observer.calls.clear()
    var bag_level: Dictionary = index.call("change_fabao_level", 701, 4)
    if not _ok(bool(bag_level.get("ok", false)) and observer.calls == ["FABAO:701"]
        and int((index.call("fabao_by_inst_id", 701) as Dictionary).get("power", -1)) == 96,
        "BAG_LEVEL_EVENT_ROUTED_TO_FABAO"): return
    observer.calls.clear()
    var changed: Dictionary = index.call("set_form_inst", 0, 2, 901)
    if not _ok(bool(changed.get("ok", false)) and observer.calls == ["FORM:0"]
        and index.call("form_card_at", 0, 2) == 901
        and index.call("form_card_at", 0, 0) == null
        and index.call("form_card_at", 0, 1) == 902,
        "SETFORMINST_ZERO_BASED_REMOVE_OLD_POSITION_EVENT_ONCE"): return
    observer.calls.clear()
    var unchanged: Dictionary = index.call("set_form_inst", 0, 2, 901)
    if not _ok(bool(unchanged.get("ok", false)) and observer.calls.is_empty(),
        "SETFORMINST_UNCHANGED_SUPPRESSES_EVENT"): return
    var extra: Dictionary = {"m_fabao_id": 221111001, "m_fabao_inst_id": 703, "m_level": 1}
    var bag_owner: Array = owner.get("_bag")
    bag_owner.append(extra) # Simulate an out-of-band model write, not a real mutation path.
    if not _ok((index.call("fabao_by_inst_id", 703) as Dictionary).is_empty()
        and index.call("last_error") == "INDEX_STALE_REBUILD_REQUIRED",
        "OUT_OF_BAND_ADD_INVALIDATES_CACHED_INDEX"): return
    var rebuild: Dictionary = index.call("rebuild_after_external_change")
    if not _ok(bool(rebuild.get("ok", false)) and str((index.call("owner_of_fabao", 703) as Dictionary).get("where", "")) == "BAG",
        "EXPLICIT_REINDEX_AFTER_VALID_TOPOLOGY_CHANGE"): return
    bag_owner.append(embedded_fabao) # Illegal double ownership of equipped item 702.
    if not _ok((index.call("fabao_by_inst_id", 702) as Dictionary).is_empty()
        and str(index.call("last_error")).begins_with("INVALID_TOPOLOGY:DUPLICATE_FABAO_INSTANCE")
        and not bool((index.call("rebuild_after_external_change") as Dictionary).get("ok", true)),
        "ILLEGAL_DUPLICATE_FAIL_CLOSED_NO_REINDEX"): return
    bag_owner.pop_back()
    if not _ok(bool((index.call("rebuild_after_external_change") as Dictionary).get("ok", false)),
        "REINDEX_RECOVERS_AFTER_ILLEGAL_TOPOLOGY_RETRACTED"): return
    var report: Dictionary = {"ok": true, "master_blocked": 14}
    if not _ok(bool((gate.call("inspect", record, owner.call("status"), index.call("diagnostics"), report) as Dictionary).get("ok", false))
        and record.get("m_info") == null
        and not bool(index.call("can_bind_real_player")) and not bool(gate.call("can_release_master")),
        "REAL_PLAYER_AND_MASTER_14_GATES_REMAIN_LOCKED"): return
    bus.call("remove_listener", "Event_Card_Changed", t1)
    bus.call("remove_listener", "Event_FabaoList_Changed", t2)
    bus.call("remove_listener", "Event_Form_Changed", t3)
    index.call("close_quarantine")
    owner.call("close_isolated")
    if not _ok(record.get("m_info") == null and str((index.call("diagnostics") as Dictionary).get("phase", "")) == "CLOSED",
        "CLOSED_WITHOUT_REAL_PLAYER"): return
    print("A9O_LIVE_INDEX_SMOKE_PASS card_lookup=PASS fabao_bag_first=PASS same_instance_transfer=PASS form_slot_refresh=PASS stale_index=BLOCKED owner_gate=14")
    print("A9O_BOUNDARY INDEX_VIEW_QUARANTINE_ONLY no_real_inventory no_real_form no_real_listener no_real_player no_master no_GM no_save no_main no_HUD")
    quit(0)
