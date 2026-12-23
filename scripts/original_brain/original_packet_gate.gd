extends RefCounted

# Source-derived 112 root keys. No JSON defaulting, synthetic player, or
# automatic save created. This is a validation tool, not an original Lua API.

const CONTRACT_PATH: String = "res://legacy_ui/original_brain/A8M_SOURCE_CONTRACT.json"
var _fields: Array = []
var _ready: bool = false

func _init() -> void:
    if not FileAccess.file_exists(CONTRACT_PATH):
        return
    var f: FileAccess = FileAccess.open(CONTRACT_PATH, FileAccess.READ)
    if f == null:
        return
    var value: Variant = JSON.parse_string(f.get_as_text())
    if typeof(value) != TYPE_DICTIONARY:
        return
    var c: Dictionary = value
    var protocol: Variant = c.get("protocol", {})
    if typeof(protocol) != TYPE_DICTIONARY:
        return
    var keys: Variant = protocol.get("root_fields_in_parser_order", [])
    if typeof(keys) != TYPE_ARRAY or keys.size() != 112:
        return
    _fields = keys
    _ready = true

func is_ready() -> bool:
    return _ready

func audit_packet(packet: Dictionary) -> Dictionary:
    var missing: Array = []
    if not _ready:
        return {"ready": false, "complete": false, "missing": missing}
    for key in _fields:
        if not packet.has(key):
            missing.append(key)
    # Extras are reported but NOT rejected: original protocol can be extended.
    var extras: Array = []
    for key in packet.keys():
        if not _fields.has(key):
            extras.append(key)
    return {"ready": true, "complete": missing.is_empty(), "required": _fields.size(),
            "missing": missing, "extra": extras, "received": packet.size()}
