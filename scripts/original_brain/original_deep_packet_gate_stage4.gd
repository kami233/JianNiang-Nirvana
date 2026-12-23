extends RefCounted

# Exhaustive decoded *structural* schema from SSGetMyPlayer.OnScriptMyPlayerInfo.
# Does NOT decode network bytes, validate cross-model references, or start models.
const CONTRACT_PATH: String = "res://legacy_ui/original_brain/A8P_DEEP_PACKET_CONTRACT.json"
var _root: Dictionary = {}
var last_error: String = "UNCONFIGURED"
var _validated_primitives: int = 0
var _validated_struct_items: int = 0

func configure() -> bool:
    _root.clear()
    var file: FileAccess = FileAccess.open(CONTRACT_PATH, FileAccess.READ)
    if file == null:
        last_error = "DEEP_CONTRACT_MISSING"
        return false
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        last_error = "DEEP_CONTRACT_MALFORMED"
        return false
    var data: Dictionary = parsed
    if str(data.get("version", "")) != "R0.10A8P.original-packet-deep-element-contract.v1":
        last_error = "DEEP_CONTRACT_VERSION"
        return false
    if int(data.get("a8m_root_count", 0)) != 112 or int(data.get("a8n_root_primitive_count", 0)) != 85 or int(data.get("a8o_nested_root_count", 0)) != 27:
        last_error = "DEEP_CONTRACT_ROOT_COUNTS"
        return false
    var schema: Variant = data.get("root_schema", null)
    if typeof(schema) != TYPE_DICTIONARY or str((schema as Dictionary).get("kind", "")) != "object":
        last_error = "DEEP_CONTRACT_ROOT_SCHEMA"
        return false
    var members: Variant = (schema as Dictionary).get("members", null)
    if typeof(members) != TYPE_DICTIONARY or members.size() != 112:
        last_error = "DEEP_CONTRACT_ROOT_MEMBERS"
        return false
    var metrics: Variant = data.get("schema_counters", {})
    if typeof(metrics) != TYPE_DICTIONARY or int((metrics as Dictionary).get("structured_array_nodes", 0)) != 20:
        last_error = "DEEP_CONTRACT_STRUCT_ARRAYS"
        return false
    _root = schema
    last_error = "READY"
    return true

func _wire_ok(v: Variant, wire: String) -> bool:
    if wire == "EMGNDT_STRING":
        return typeof(v) == TYPE_STRING
    if wire == "EMGNDT_BOOL":
        return typeof(v) == TYPE_BOOL
    if typeof(v) != TYPE_INT:
        return false
    var n: int = int(v)
    match wire:
        "EMGNDT_UCHAR": return n >= 0 and n <= 255
        "EMGNDT_USHORT": return n >= 0 and n <= 65535
        "EMGNDT_UINT": return n >= 0 and n <= 4294967295
        "EMGNDT_CHAR": return n >= -128 and n <= 127
        "EMGNDT_SHORT": return n >= -32768 and n <= 32767
        "EMGNDT_INT": return n >= -2147483648 and n <= 2147483647
        _: return false

func _check(v: Variant, schema: Dictionary, path: String, depth: int) -> bool:
    if depth > 32:
        last_error = "SCHEMA_DEPTH_EXCEEDED:" + path
        return false
    var kind: String = str(schema.get("kind", ""))
    if kind == "primitive":
        if not _wire_ok(v, str(schema.get("wire", ""))):
            last_error = "WIRE_MISMATCH:" + path
            return false
        _validated_primitives += 1
        return true
    if kind == "array":
        if typeof(v) != TYPE_ARRAY:
            last_error = "ARRAY_REQUIRED:" + path
            return false
        var child: Variant = schema.get("item", null)
        if typeof(child) != TYPE_DICTIONARY:
            last_error = "ARRAY_SCHEMA_UNRESOLVED:" + path
            return false
        var array: Array = v
        for i in range(array.size()):
            if str((child as Dictionary).get("kind", "")) == "object":
                _validated_struct_items += 1
            if not _check(array[i], child, "%s[%d]" % [path, i], depth + 1):
                return false
        return true
    if kind == "object":
        if typeof(v) != TYPE_DICTIONARY:
            last_error = "OBJECT_REQUIRED:" + path
            return false
        var dictionary: Dictionary = v
        var members_value: Variant = schema.get("members", null)
        if typeof(members_value) != TYPE_DICTIONARY:
            last_error = "OBJECT_SCHEMA_MALFORMED:" + path
            return false
        var members: Dictionary = members_value
        # A decoded packet has exactly the keys assigned by the original parser.
        if dictionary.size() != members.size():
            last_error = "OBJECT_FIELD_COUNT:" + path
            return false
        for field in members.keys():
            if not dictionary.has(field):
                last_error = "FIELD_MISSING:" + path + "." + str(field)
                return false
            var desc: Variant = members[field]
            if typeof(desc) != TYPE_DICTIONARY:
                last_error = "INVALID_SCHEMA_FIELD:" + path + "." + str(field)
                return false
            if not _check(dictionary[field], desc, path + "." + str(field), depth + 1):
                return false
        return true
    last_error = "UNKNOWN_SCHEMA_KIND:" + path
    return false

func audit_packet(packet: Dictionary) -> Dictionary:
    if _root.is_empty():
        last_error = "NOT_CONFIGURED"
        return {"valid": false, "error": last_error}
    _validated_primitives = 0
    _validated_struct_items = 0
    if not _check(packet, _root, "packet", 0):
        return {"valid": false, "error": last_error}
    last_error = "OK_FULL_DECODED_STRUCTURE_ONLY"
    return {
        "valid": true,
        "root_count": 112,
        "decoded_structure_checked": true,
        "validated_primitive_values": _validated_primitives,
        "validated_structured_array_items": _validated_struct_items,
        "model_onloaded": false,
        "cross_reference_integrity": false,
    }
