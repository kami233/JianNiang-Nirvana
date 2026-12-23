extends RefCounted

# A8R is an executable readiness ledger; it never calls OnLoaded.
const CONTRACT_PATH: String = "res://legacy_ui/original_brain/A8R_ORIGINAL_MODEL_LIFECYCLE_CONTRACT.json"
var _contract: Dictionary = {}
var last_error: String = "UNCONFIGURED"

func configure() -> bool:
    if not _contract.is_empty():
        last_error = "ALREADY_CONFIGURED"
        return false
    var file: FileAccess = FileAccess.open(CONTRACT_PATH, FileAccess.READ)
    if file == null:
        last_error = "LIFECYCLE_CONTRACT_NOT_FOUND"
        return false
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        last_error = "LIFECYCLE_CONTRACT_NOT_DICTIONARY"
        return false
    var data: Dictionary = parsed
    var names: Variant = data.get("master_active_onloaded_order", [])
    var rows: Variant = data.get("lifecycle", [])
    if typeof(names) != TYPE_ARRAY or typeof(rows) != TYPE_ARRAY or names.size() != 14 or rows.size() != 14:
        last_error = "LIFECYCLE_CONTRACT_BAD_COUNT"
        return false
    var seen: Dictionary = {}
    for i in range(14):
        if typeof(rows[i]) != TYPE_DICTIONARY:
            last_error = "LIFECYCLE_ROW_NOT_OBJECT"
            return false
        var row: Dictionary = rows[i]
        var name: String = str(row.get("name", ""))
        if name == "" or name != str(names[i]) or seen.has(name):
            last_error = "ORDER_OR_COMPONENT_MISMATCH"
            return false
        if int(row.get("order", -1)) != i + 1:
            last_error = "ORDER_INDEX_MISMATCH"
            return false
        if bool(row.get("activation_allowed", true)) or bool(row.get("port_implemented", true)):
            last_error = "UNVERIFIED_PORT_CLAIMS_READY"
            return false
        if str(row.get("source_sha256", "")).length() != 64:
            last_error = "SOURCE_DIGEST_ABSENT"
            return false
        seen[name] = true
    if not bool(data.get("all_activation_blocked", false)):
        last_error = "ACTIVATION_GUARD_MISSING"
        return false
    _contract = data
    last_error = "CONFIGURED_UNMOUNTED"
    return true

func audit_readiness() -> Dictionary:
    if _contract.is_empty():
        last_error = "NOT_CONFIGURED"
        return {"valid": false, "error": last_error, "activation_allowed": false}
    var blockers: Array = []
    for row in _contract["lifecycle"]:
        blockers.append({
            "order": int(row["order"]),
            "component": str(row["name"]),
            "reason": str(row["blocker"]),
            "source_sha256": str(row["source_sha256"]),
            "events": row.get("dispatch_events_in_source_order", []).duplicate(true),
            "hazards": row.get("source_verified_hazards", []).duplicate(true)
        })
    last_error = "ONLOADED_IMPLEMENTATIONS_MISSING"
    return {
        "valid": true,
        "source_plan_verified": true,
        "component_count": blockers.size(),
        "blocked_count": blockers.size(),
        "blockers": blockers,
        "activation_allowed": false,
        "error": last_error,
        "mode": "READINESS_AUDIT_ONLY"
    }

func get_order() -> Array:
    if _contract.is_empty():
        return []
    return (_contract["master_active_onloaded_order"] as Array).duplicate()

func is_game_model_activated() -> bool:
    return false
