extends RefCounted

const SourceGate = preload("res://scripts/original_brain/original_ui_listener_handoff_fence_stage18.gd")
const ContractPath: String = "res://legacy_ui/original_brain/A9E_UI_EVENT_ARGUMENT_LIFETIME_CONTRACT.json"

func audit_handoff(record: RefCounted, bridge: RefCounted) -> Dictionary:
    var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(ContractPath))
    if typeof(raw) != TYPE_DICTIONARY:
        return {"valid": false, "production_ready": false, "reason": "A9E_SOURCE_CONTRACT_MISSING"}
    var c: Dictionary = raw
    var snapshot: Dictionary = bridge.call("source_snapshot") if bridge != null and bridge.has_method("source_snapshot") else {}
    var counts: Dictionary = bridge.call("counts_on_a8m_bus", record) if bridge != null and bridge.has_method("counts_on_a8m_bus") else {}
    var boundary: Dictionary = c.get("production_boundary", {})
    var valid: bool = bool(snapshot.get("valid", false)) and bool(counts.get("valid", false))
    valid = valid and int((c.get("callback_rows", []) as Array).size()) == 16
    valid = valid and int((c.get("dispatch_sites", []) as Array).size()) >= 7
    valid = valid and int(boundary.get("master_blocked", -1)) == 14
    valid = valid and not bool(boundary.get("real_ui_call_forwarding", true))
    return {"valid": valid, "production_ready": false,
        "source_owner_count": int(snapshot.get("source_owner_count", 0)),
        "quarantine_token_count": int(counts.get("leased_tokens", -1)),
        "original_lua_callback_execution": false, "original_ui_lifetime_attested": false,
        "live_A8V_timer_handoff": false, "arbitrary_callback_rollback": false,
        "real_OptionManager_initialized": false, "master_blocked": 14,
        "reason": "ISOLATED_NODE_GUARDS_NOT_PRODUCTION_CALLBACKS"}

func may_forward_real_ui(_owner: String, _event: String) -> bool:
    return false

func may_connect_live_timer(_record: RefCounted) -> bool:
    return false
