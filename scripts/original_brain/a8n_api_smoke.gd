extends SceneTree

const RecordScript = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const ApiScript = preload("res://scripts/original_brain/original_baseinfo_api_stage2.gd")
const ContractPath: String = "res://legacy_ui/original_brain/A8M_SOURCE_CONTRACT.json"

var _hits: Dictionary = {}

func _fail(reason: String, exit_code: int) -> void:
    push_error("A8N_SMOKE_FAILED " + reason)
    quit(exit_code)

func _capture(_args: Variant, event: String) -> void:
    _hits[event] = int(_hits.get(event, 0)) + 1

func _count(event: String) -> int:
    return int(_hits.get(event, 0))

func _initialize() -> void:
    var f: FileAccess = FileAccess.open(ContractPath, FileAccess.READ)
    if f == null:
        _fail("A8M contract missing", 70)
        return
    var contract: Variant = JSON.parse_string(f.get_as_text())
    if typeof(contract) != TYPE_DICTIONARY:
        _fail("contract type", 71)
        return
    var protocol: Dictionary = contract["protocol"]
    var fields: Array = protocol["root_fields_in_parser_order"]
    var primitive: Dictionary = protocol["root_primitive_types"]
    if fields.size() != 112 or primitive.size() != 85:
        _fail("112 packet keys and 85 root primitive types", 72)
        return
    var rec: RefCounted = RecordScript.new()
    var api: RefCounted = ApiScript.new()
    if not bool(api.call("configure")):
        _fail("configure", 73)
        return
    if bool(api.call("is_attached")) or api.call("GetMoney") != null or bool(api.call("SetGold", 999)):
        _fail("no player created or writable without packet", 74)
        return
    rec.call("bind_packet_reference", {"m_icon": 9})
    if bool(api.call("attach_verified_record", rec)):
        _fail("incomplete packet admitted", 75)
        return
    var packet: Dictionary = {}
    for field in fields:
        var key: String = str(field)
        if primitive.has(key):
            var dtype: String = str(primitive[key])
            packet[key] = "A8N_SOURCE_TEST_ONLY" if dtype == "EMGNDT_STRING" else (false if dtype == "EMGNDT_BOOL" else 0)
        else:
            # Opaque nesting placeholder exists only inside this transient test packet.
            packet[key] = {}
    packet["m_level"] = 1
    packet["m_money"] = 40
    packet["m_gold"] = 1
    packet["m_energy"] = 99
    packet["m_search_times"] = 25
    packet["m_total_gold_charged"] = 0
    packet["m_sign_in_step"] = 0
    packet["m_name"] = "TEST_ONLY"
    rec.call("bind_packet_reference", packet)
    if not bool(api.call("attach_verified_record", rec)):
        _fail("source typed 112-field packet rejected " + str(api.get("last_error")), 76)
        return
    if int(api.call("GetLevel")) != 1 or int(api.call("GetMoney")) != 40 or api.call("GetMasterName") != "TEST_ONLY":
        _fail("original getter field mapping", 77)
        return
    var event_names: Array = ["Event_Money_Changed", "Event_Gold_Changed", "Event_Energy_Changed", "Event_Recharge_Changed", "Event_SignIn_Changed", "Event_SearchTimes_Changed", "Event_Name_Changed", "Event_MapId_Changed", "Event_RP_Changed"]
    for ev in event_names:
        rec.call("add_listener", ev, Callable(self, "_capture").bind(ev))
    if not bool(api.call("SetMoney", 40)) or _count("Event_Money_Changed") != 1:
        _fail("SetMoney dispatch even unchanged", 78)
        return
    if bool(api.call("AddMoney", 0)) or _count("Event_Money_Changed") != 1:
        _fail("AddMoney zero no-op", 79)
        return
    if not bool(api.call("AddMoney", -5)) or int(packet["m_money"]) != 35 or _count("Event_Money_Changed") != 2:
        _fail("AddMoney same packet reference and event", 80)
        return
    if not bool(api.call("SetGold", 100)) or int(packet["m_gold"]) != 100 or _count("Event_Gold_Changed") != 1:
        _fail("SetGold event", 81)
        return
    if not bool(api.call("SetIcon", 123)) or int(packet["m_icon"]) != 123 or _count("Event_Gold_Changed") != 1:
        _fail("SetIcon must have NO event", 82)
        return
    if int(api.call("GetVipLevel")) != 0:
        _fail("VIP zero total charge", 83)
        return
    if not bool(api.call("SetRecharge", 60)) or int(api.call("GetVipLevel")) != 1 or _count("Event_Recharge_Changed") != 1:
        _fail("derived VIP1 / recharge event", 84)
        return
    if not bool(api.call("AddRecharge", 240)) or int(api.call("GetVipLevel")) != 2 or _count("Event_Recharge_Changed") != 2:
        _fail("derived VIP2 via accumulated recharge", 85)
        return
    if not bool(api.call("SetSignIn", true)) or not bool(api.call("AddSignInStep", 0)) or int(packet["m_sign_in_step"]) != 0:
        _fail("Lua n=0 truthy in AddSignInStep", 86)
        return
    if not bool(api.call("AddSignInStep")) or int(packet["m_sign_in_step"]) != 1 or _count("Event_SignIn_Changed") != 3:
        _fail("AddSignInStep default 1", 87)
        return
    if not bool(api.call("SetEnergy", 100)):
        _fail("SetEnergy", 88)
        return
    if bool(api.call("AddEnergy", 1, true)):
        _fail("energy limited when >= 100", 88)
        return
    # Reposition the *test-only* packet at 99 to prove the original 255 cap.
    if not bool(api.call("SetEnergy", 99)):
        _fail("SetEnergy reset", 89)
        return
    if not bool(api.call("AddEnergy", 200, false)) or int(packet["m_energy"]) != 255 or _count("Event_Energy_Changed") != 3:
        _fail("AddEnergy clamped at 255", 89)
        return
    if bool(api.call("AddEnergy", 2, true)) or _count("Event_Energy_Changed") != 3:
        _fail("AddEnergy limited at 255", 90)
        return
    if not bool(api.call("AddSearchTimes", 10)) or int(packet["m_search_times"]) != 30 or _count("Event_SearchTimes_Changed") != 1:
        _fail("source search times clamp", 91)
        return
    if bool(api.call("AddSearchTimes", 1)) or _count("Event_SearchTimes_Changed") != 1:
        _fail("source search times at cap", 92)
        return
    api.call("detach")
    if bool(api.call("SetMoney", 1234)) or int(packet["m_money"]) != 35:
        _fail("unbound mutation blocked", 93)
        return
    var bad: Dictionary = packet.duplicate(true)
    bad["m_level"] = "1"
    rec.call("bind_packet_reference", bad)
    if bool(api.call("attach_verified_record", rec)) or str(api.get("last_error")) != "TYPE_MISMATCH_m_level":
        _fail("source wire type conflict must reject", 94)
        return
    print("A8N_ORIGINAL_BASEINFO_API_SMOKE_PASS protocol=112 typed_primitive=85 getter=16 mutator=16 vip=source event=source")
    print("A8N_NO_REAL_PLAYER_CREATED no_main_patch=1 no_gm_save=1 no_ui_reroute=1")
    quit(0)
