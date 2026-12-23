extends RefCounted
const Prior = preload("res://scripts/original_brain/original_master_unified_gate_stage46.gd")
const CONTRACT = "res://legacy_ui/original_brain/A10G_MASTER_INTERVAL_SOURCE_CONTRACT.json"
func valid_fixture() -> bool:
    var c: Variant = JSON.parse_string(FileAccess.get_file_as_string(CONTRACT))
    var p: Dictionary = Prior.new().call("audit_readiness")
    return c is Dictionary and c.get("stage") == "A10G" and c.get("gaps", []).size() == 15 and c.get("master_blocked") == 14 and c.get("activation_allowed") == false and p.get("valid", false) and p.get("master_blocked") == 14
func can_activate_master() -> bool:
    return false
