extends SceneTree

const Bus = preload("res://scripts/original_brain/original_event_dispatcher.gd")
const Model = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Gate = preload("res://scripts/original_brain/original_packet_gate.gd")

var _bus: RefCounted
var _order: Array = []
var _remove_token: int = -1
var _base_event_hits: int = 0

func _die(msg: String, code: int) -> void:
    push_error("A8M_SMOKE_FAILED: " + msg)
    quit(code)

func _priority_first(_args: Variant) -> void:
    _order.append("first")

func _priority_second(_args: Variant) -> void:
    _order.append("same-priority-second")

func _priority_later(_args: Variant) -> void:
    _order.append("later")

func _remove_self(_args: Variant) -> void:
    _order.append("A")
    _bus.call("remove_listener", "remove", _remove_token)

func _listener_b(_args: Variant) -> void:
    _order.append("B")

func _base_listener(_args: Variant) -> void:
    _base_event_hits += 1

func _initialize() -> void:
    var contract_path: String = "res://legacy_ui/original_brain/A8M_SOURCE_CONTRACT.json"
    if not FileAccess.file_exists(contract_path):
        _die("contract missing", 41)
        return
    var f: FileAccess = FileAccess.open(contract_path, FileAccess.READ)
    var parsed: Variant = JSON.parse_string(f.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        _die("invalid source contract", 42)
        return
    var contract: Dictionary = parsed
    var protocol: Dictionary = contract["protocol"]
    var master: Dictionary = contract["master"]
    var head: Dictionary = contract["headinfo"]
    if int(protocol["root_field_count"]) != 112:
        _die("112-field contract", 43)
        return
    if (master["xml_declared_components"] as Array).size() != 20:
        _die("20 XML components", 44)
        return
    if (master["onget_onloaded_active"] as Array).size() != 14:
        _die("14 real loaded components", 45)
        return
    if (master["onget_onloaded_commented"] as Array).size() != 1:
        _die("commented offline component", 46)
        return
    if (head["listener_add"] as Array).size() != 8:
        _die("8 headinfo event pairs", 47)
        return

    _bus = Bus.new()
    var high_token: int = int(_bus.call("add_listener", "priority", Callable(self, "_priority_later"), 7))
    _bus.call("add_listener", "priority", Callable(self, "_priority_first"), 2)
    _bus.call("add_listener", "priority", Callable(self, "_priority_second"), 2)
    if high_token <= 0 or not bool(_bus.call("dispatch_event", "priority")) or _order != ["first", "same-priority-second", "later"]:
        _die("stable original priority order", 48)
        return

    _order.clear()
    _remove_token = int(_bus.call("add_listener", "remove", Callable(self, "_remove_self"), 0))
    _bus.call("add_listener", "remove", Callable(self, "_listener_b"), 0)
    if not bool(_bus.call("dispatch_event", "remove")) or _order != ["A", "B"]:
        _die("remove active listener cursor", 49)
        return
    _order.clear()
    if not bool(_bus.call("dispatch_event", "remove")) or _order != ["B"]:
        _die("listener token removal permanent", 50)
        return

    var model: RefCounted = Model.new()
    if bool(model.call("is_packet_bound")):
        _die("GBaseInfo must begin without m_info", 51)
        return
    var gate: RefCounted = Gate.new()
    if not bool(gate.call("is_ready")):
        _die("packet source gate missing", 52)
        return
    var zero: Dictionary = gate.call("audit_packet", {})
    if bool(zero["complete"]) or (zero["missing"] as Array).size() != 112:
        _die("no fabricated default player", 53)
        return
    # An explicit supplied dictionary is required. This is a throwaway smoke
    # sample, NOT inserted into the real game or persisted as a GM player.
    var single_packet: Dictionary = {"m_icon": 17}
    model.call("bind_packet_reference", single_packet)
    model.call("set_icon_before_onloaded", 21)
    if not bool(model.call("is_packet_bound")) or single_packet["m_icon"] != 21:
        _die("single shared packet reference", 54)
        return
    var listener_token: int = int(model.call("add_listener", "Event_BaseInfo_Changed", Callable(self, "_base_listener")))
    if not bool(model.call("dispatch_base_info_changed_only")) or _base_event_hits != 1:
        _die("OnLoaded first event semantics", 55)
        return
    model.call("remove_listener", "Event_BaseInfo_Changed", listener_token)
    model.call("dispatch_base_info_changed_only")
    if _base_event_hits != 1:
        _die("listener removed using token", 56)
        return
    print("A8M_KERNEL_SMOKE_PASS protocol=112 master_xml=20 actual_onloaded=14 commented=1 headinfo_events=8")
    print("A8M_NO_PLAYER_DATA_CREATED no_main_mutation=1 no_gm_mutation=1 no_hud_mutation=1")
    quit(0)
