extends RefCounted

# A9H: Strict decoded-wire schema gate. No sockets, no scene tree, no real player.
const CONTRACT_PATH = "res://legacy_ui/original_brain/A9H_TIMED_SHOP_PROTOCOL_SOURCE_CONTRACT.json"
var _contract: Dictionary = {}

func _init() -> void:
    if not FileAccess.file_exists(CONTRACT_PATH):
        return
    var text: String = FileAccess.get_file_as_string(CONTRACT_PATH)
    var parsed: Variant = JSON.parse_string(text)
    if parsed is Dictionary:
        _contract = parsed

func contract_valid() -> bool:
    if _contract.get("stage", "") != "A9H":
        return false
    var protocol: Dictionary = _contract.get("protocol", {})
    if not protocol.has_all(["query", "refresh", "buy"]):
        return false
    return int(protocol["query"].get("send_code", -1)) == 1420 \
        and int(protocol["refresh"].get("send_code", -1)) == 1422 \
        and int(protocol["buy"].get("send_code", -1)) == 1421 \
        and int(protocol["query"].get("success_code", -1)) == 9003500 \
        and int(protocol["refresh"].get("success_code", -1)) == 9003500 \
        and int(protocol["buy"].get("success_code", -1)) == 9002013 \
        and int((_contract.get("production_boundary", {}) as Dictionary).get("master_blocked", -1)) == 14

func _fits(value: Variant, wire_type: String) -> bool:
    if wire_type == "EMGNDT_BOOL":
        return typeof(value) == TYPE_BOOL
    if typeof(value) != TYPE_INT:
        return false
    var number: int = value
    match wire_type:
        "EMGNDT_UCHAR": return number >= 0 and number <= 255
        "EMGNDT_USHORT": return number >= 0 and number <= 65535
        "EMGNDT_UINT": return number >= 0 and number <= 4294967295
        "EMGNDT_SHORT": return number >= -32768 and number <= 32767
        "EMGNDT_INT": return number >= -2147483648 and number <= 2147483647
    return false

func _fields(value: Variant, spec: Array) -> Dictionary:
    if not (value is Dictionary):
        return {"ok": false, "reason": "NOT_DICTIONARY"}
    var mapping: Dictionary = value
    if mapping.size() != spec.size():
        return {"ok": false, "reason": "FIELD_COUNT_MISMATCH"}
    for field in spec:
        var name: String = str(field.get("name", ""))
        if not mapping.has(name):
            return {"ok": false, "reason": "MISSING_" + name}
        if not _fits(mapping[name], str(field.get("type", ""))):
            return {"ok": false, "reason": "WIRE_TYPE_" + name}
    return {"ok": true}

func check_request(kind: String, fields: Variant) -> Dictionary:
    if not contract_valid():
        return {"ok": false, "reason": "SOURCE_CONTRACT_NOT_READY"}
    var protocol: Dictionary = _contract["protocol"]
    if not protocol.has(kind):
        return {"ok": false, "reason": "UNKNOWN_SESSION"}
    return _fields(fields, protocol[kind]["request_fields"])

func check_reply(kind: String, code: int, packet: Variant) -> Dictionary:
    if not contract_valid():
        return {"ok": false, "reason": "SOURCE_CONTRACT_NOT_READY"}
    var protocol: Dictionary = _contract["protocol"]
    if not protocol.has(kind):
        return {"ok": false, "reason": "UNKNOWN_SESSION"}
    var spec: Dictionary = protocol[kind]
    if code == int(spec["failure_code"]):
        if packet is Dictionary and packet.is_empty():
            return {"ok": true, "status": "SOURCE_NG"}
        return {"ok": false, "reason": "NG_PACKET_EXPECTED_EMPTY"}
    if code != int(spec["success_code"]):
        return {"ok": false, "reason": "UNEXPECTED_RET_CODE"}
    if not (packet is Dictionary):
        return {"ok": false, "reason": "NOT_DICTIONARY"}
    var key: String = str(spec["response_array"])
    if packet.size() != 1 or not packet.has(key) or not packet[key] is Array:
        return {"ok": false, "reason": "REPLY_ARRAY_SHAPE"}
    var items: Array = packet[key]
    if items.size() > 65535:
        return {"ok": false, "reason": "USHORT_COUNT_OVERFLOW"}
    for i in range(items.size()):
        var result: Dictionary = _fields(items[i], spec["response_fields"])
        if not bool(result.get("ok", false)):
            return {"ok": false, "reason": key + "[" + str(i) + "]." + str(result.get("reason", "INVALID"))}
    return {"ok": true, "status": "SOURCE_SUCCESS", "records": items.size()}

func wire_descriptor(kind: String) -> Dictionary:
    if not contract_valid() or not (_contract["protocol"] as Dictionary).has(kind):
        return {}
    return (_contract["protocol"][kind] as Dictionary).duplicate(true)

func can_encode_or_send_network() -> bool:
    return false
