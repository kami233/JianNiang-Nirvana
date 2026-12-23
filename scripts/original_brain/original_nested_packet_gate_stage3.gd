extends RefCounted

# Source-derived FIRST-LEVEL validation only. NOT a full wire decoder.
# Nested item dictionaries inside arrays still await field-level proof.
const CONTRACT_PATH: String = "res://legacy_ui/original_brain/A8O_NESTED_PACKET_CONTRACT.json"
var _spec: Dictionary = {}
var last_error: String = "UNCONFIGURED"

func configure() -> bool:
    _spec.clear()
    var f: FileAccess = FileAccess.open(CONTRACT_PATH, FileAccess.READ)
    if f == null:
        last_error = "NESTED_CONTRACT_MISSING"
        return false
    var parsed: Variant = JSON.parse_string(f.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        last_error = "NESTED_CONTRACT_MALFORMED"
        return false
    var contract: Dictionary = parsed
    var nested: Variant = contract.get("original_parser_first_level_nested", null)
    if typeof(nested) != TYPE_DICTIONARY or nested.size() != 27:
        last_error = "NESTED_CONTRACT_NOT_27"
        return false
    if str(contract.get("deep_array_element_validation", "")) != "NOT_IMPLEMENTED":
        last_error = "UNSUPPORTED_DEEP_SCHEMA_CLAIM"
        return false
    _spec = nested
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

func _array_ok(a: Array, wire: String) -> bool:
    if wire.is_empty():
        # Arrays of structs: only the container shape is authenticated here.
        return true
    for entry in a:
        if not _wire_ok(entry, wire):
            return false
    return true

func audit_packet(packet: Dictionary) -> Dictionary:
    if _spec.size() != 27:
        last_error = "NOT_CONFIGURED"
        return {"valid": false, "error": last_error}
    for root in _spec.keys():
        var name: String = str(root)
        if not packet.has(name):
            last_error = "MISSING_" + name
            return {"valid": false, "error": last_error}
        var desc: Dictionary = _spec[name]
        var v: Variant = packet[name]
        if str(desc["kind"]) == "array":
            if typeof(v) != TYPE_ARRAY or not _array_ok(v, str(desc.get("item_wire_type", ""))):
                last_error = "ARRAY_TYPE_" + name
                return {"valid": false, "error": last_error}
        elif str(desc["kind"]) == "object":
            if typeof(v) != TYPE_DICTIONARY:
                last_error = "OBJECT_TYPE_" + name
                return {"valid": false, "error": last_error}
            var d: Dictionary = v
            var members: Dictionary = desc["direct_members"]
            for member in members.keys():
                var field: String = str(member)
                if not d.has(field):
                    last_error = "MEMBER_MISSING_" + name + "." + field
                    return {"valid": false, "error": last_error}
                var md: Dictionary = members[member]
                var child: Variant = d[field]
                if str(md["kind"]) == "array":
                    if typeof(child) != TYPE_ARRAY:
                        last_error = "MEMBER_ARRAY_" + name + "." + field
                        return {"valid": false, "error": last_error}
                    var ty: Variant = md.get("item_wire_type", null)
                    if ty != null and not _array_ok(child, str(ty)):
                        last_error = "MEMBER_ARRAY_ITEM_" + name + "." + field
                        return {"valid": false, "error": last_error}
                elif str(md["kind"]) == "primitive":
                    if not _wire_ok(child, str(md["wire_type"])):
                        last_error = "MEMBER_WIRE_" + name + "." + field
                        return {"valid": false, "error": last_error}
                else:
                    last_error = "UNKNOWN_MEMBER_KIND_" + name + "." + field
                    return {"valid": false, "error": last_error}
        else:
            last_error = "UNKNOWN_ROOT_KIND_" + name
            return {"valid": false, "error": last_error}
    last_error = "OK_FIRST_LEVEL_ONLY"
    return {"valid": true, "root_nested_checked": 27,
        "depth": "FIRST_LEVEL_ONLY", "deep_array_items_verified": false}
