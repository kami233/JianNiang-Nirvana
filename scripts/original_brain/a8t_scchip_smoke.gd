extends SceneTree

const EventBus = preload("res://scripts/original_brain/original_event_dispatcher.gd")
const ChipPort = preload("res://scripts/original_brain/original_scchip_port_stage8.gd")
const Readiness = preload("res://scripts/original_brain/original_model_port_readiness_stage8.gd")
const Partition = preload("res://scripts/original_brain/original_master_item_partition_stage7.gd")

var _events: int = 0
var _chip_port: RefCounted = null
var _first_event_has_player_chip: bool = false

func _on_chip_changed(_args: Variant) -> void:
    _events += 1
    if _chip_port != null and _events == 1:
        _first_event_has_player_chip = _chip_port.call("get_chip_num", 655101001) == 2

func _fail(reason: String) -> void:
    push_error("A8T_SCCHIP_SMOKE_FAILED " + reason)
    quit(2)

func _initialize() -> void:
    var gate: RefCounted = Readiness.new()
    var status: Dictionary = gate.call("audit_readiness")
    if not bool(status.get("valid", false)) or bool(status.get("activation_allowed", true)) or int(status.get("master_gate_blocked", 0)) != 14 or int(status.get("isolated_port_count", 0)) != 3:
        _fail("A8R startup fence changed")
        return
    var master_partition: RefCounted = Partition.new()
    if not bool(master_partition.call("configure")):
        _fail("SCMaster partition not ready")
        return
    var original_player_chip: Dictionary = {"m_item_id": 655101001, "m_quantity": 2}
    var missing_combo_chip: Dictionary = {"m_item_id": 642201001, "m_quantity": 1}
    var raw_items: Array = [original_player_chip, missing_combo_chip, {"m_item_id": 648101001, "m_quantity": 9}]
    var classified: Dictionary = master_partition.call("partition_original_items", raw_items)
    if not bool(classified.get("valid", false)) or (classified["chips"] as Array).size() != 2 or (classified["items"] as Array).size() != 1:
        _fail("source partition differs from type=3 soul special case")
        return
    var bus: RefCounted = EventBus.new()
    var token: int = bus.call("add_listener", "Event_ChipList_Changed", Callable(self, "_on_chip_changed"))
    if token <= 0:
        _fail("dispatcher listener")
        return
    var chip: RefCounted = ChipPort.new()
    _chip_port = chip
    if bool(chip.call("on_loaded_once")) or chip.call("get_chips_num") != 0:
        _fail("unconfigured lifecycle bypass")
        return
    if not bool(chip.call("configure", classified["chips"], bus)) or bool(chip.call("configure", classified["chips"], bus)):
        _fail("prepare failed or double prepare accepted")
        return
    if not bool(chip.call("on_loaded_once")):
        _fail("on_loaded " + str(chip.get("last_error")))
        return
    if _events != 76 or chip.call("get_event_count") != 76 or not _first_event_has_player_chip:
        _fail("original 75 AddChip events + 1 final event")
        return
    if chip.call("get_chips_num") != 76 or int(original_player_chip.get("m_quantity")) != 2:
        _fail("75 source entries and existing packet chip not preserved")
        return
    if str(original_player_chip.get("name", "")) != "[航]辽宁号核心" or int(original_player_chip.get("min_require", -1)) != 75:
        _fail("existing chip metadata or fallback when no combination")
        return
    if missing_combo_chip.get("min_require", -1) != 1 or missing_combo_chip.get("target_item_id", -1) != 1:
        _fail("no-combination fallback must be five numeric ones")
        return
    if chip.call("get_chip_by_id", 655101001) != original_player_chip or chip.call("get_chip_num", 655101001) != 2:
        _fail("shared packet row identity")
        return
    var zero: Dictionary = chip.call("get_chip_by_id", 651102002)
    if zero.is_empty() or int(zero.get("m_quantity", -1)) != 0 or int(zero.get("target_item_id", -1)) != 151102002:
        _fail("Lua zero is truthy / combo metadata")
        return
    var missing_source_item: Dictionary = chip.call("get_chip_by_id", 654402003)
    if missing_source_item.is_empty() or int(missing_source_item.get("m_quantity", -1)) != 0 or missing_source_item.has("name") or missing_source_item.has("target_item_id"):
        _fail("unknown source item metadata was fabricated")
        return
    var type_three: Dictionary = chip.call("get_chip_by_id", 648101001)
    if type_three.is_empty() or int(type_three.get("c_item_type", -1)) != 3 or chip.call("get_chip_num", 648101001) != 0:
        _fail("type=3 SoulCombinations should still be synthesized")
        return
    if bool(chip.call("on_loaded_once")) or _events != 76:
        _fail("duplicate OnLoaded accepted")
        return
    if not bool(chip.call("del_chip", 655101001, 3)) or chip.call("get_chip_num", 655101001) != -1 or chip.call("get_chips_num") != 76 or _events != 77:
        _fail("SCChip.DelChip zero or negative record retained")
        return
    if not bool(chip.call("add_chip", {"m_item_id": 655101001, "m_quantity": 4})) or chip.call("get_chip_num", 655101001) != 3 or _events != 78:
        _fail("SCChip.AddChip merges same id")
        return
    var zero_explicit: Dictionary = chip.call("create_chip_info", 655101001, 0)
    var default_one: Dictionary = chip.call("create_chip_info", 655101001)
    var false_one: Dictionary = chip.call("create_chip_info", 655101001, false)
    if int(zero_explicit["m_quantity"]) != 0 or int(default_one["m_quantity"]) != 1 or int(false_one["m_quantity"]) != 1:
        _fail("Lua or-1 semantics")
        return
    var wrong: RefCounted = ChipPort.new()
    if bool(wrong.call("configure", [{"m_item_id": 648101001, "m_quantity": 1}], bus)):
        _fail("unpartitioned type=3 accepted as initial raw chip")
        return
    if bool(chip.call("is_master_component_activated")):
        _fail("master activation falsely claimed")
        return
    print("A8T_ISOLATED_SCCHIP_SMOKE_PASS soul=75 event_initial=76 zero_creations=75 one_missing_metadata=1 type3_soul=6 model_ports=3 master_blocked=14")
    print("A8T_BOUNDARY isolated_only=1 no_real_player=1 no_master_activation=1 no_GM=1 no_save=1 no_main=1 no_HUD=1")
    quit(0)
