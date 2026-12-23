extends RefCounted

# Qualification is an audit, not permission to invoke Master.
const Prior = preload("res://scripts/original_brain/original_model_lifecycle_gate_stage6.gd")
const CONTRACT = "res://legacy_ui/original_brain/A10D_MASTER_STARTUP_SOURCE_CONTRACT.json"
func audit_readiness() -> Dictionary:
    var gate: RefCounted = Prior.new()
    if not gate.call("configure"): return {"valid": false, "activation_allowed": false}
    var old: Dictionary = gate.call("audit_readiness")
    var c: Variant = JSON.parse_string(FileAccess.get_file_as_string(CONTRACT))
    if not (c is Dictionary) or c.get("stage") != "A10D" or c.get("master_order") != gate.call("get_order") or int(old.get("blocked_count", -1)) != 14:
        return {"valid": false, "activation_allowed": false}
    var rows: Array = c.get("qualification", [])
    if rows.size() != 14: return {"valid": false, "activation_allowed": false}
    var prior: int = 0
    var pending_new: int = 0
    var missing: Array = []
    for i in range(rows.size()):
        var row: Dictionary = rows[i]
        if row.get("model") != c["master_order"][i] or int(row.get("order", 0)) != i + 1 or row.get("activation_allowed", true):
            return {"valid": false, "activation_allowed": false}
        if row.get("prior_status") != "MISSING_ONLOADED_PORT": prior += 1
        elif row.get("planned_status") == "NEW_ISOLATED_LOADER_PENDING_GODOT": pending_new += 1
        else: missing.append(row["model"])
    if prior != 7 or pending_new != 4 or missing != ["SCFightStar", "SCTask", "SCActive"]:
        return {"valid": false, "activation_allowed": false}
    return {"valid": true, "prior_coverage": prior, "pending_new": pending_new, "missing": missing, "master_blocked": 14, "activation_allowed": false, "master_order": c["master_order"]}
