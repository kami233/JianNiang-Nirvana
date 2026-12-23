extends RefCounted

# Does not alter A8R gate. Two ports are implemented in isolation, but
# actual SCMaster startup is still blocked by missing SCBaseInfo/SCChip etc.
const A8R = preload("res://scripts/original_brain/original_model_lifecycle_gate_stage6.gd")
const ItemPort = preload("res://scripts/original_brain/original_scitem_port_stage7.gd")
const RecipePort = preload("res://scripts/original_brain/original_screcipe_port_stage7.gd")
var last_error: String = "UNCONFIGURED"

func audit_readiness() -> Dictionary:
    var ledger: RefCounted = A8R.new()
    if not bool(ledger.call("configure")):
        last_error = "A8R_GATE_MISSING"
        return {"valid": false, "activation_allowed": false, "error": last_error}
    var baseline: Dictionary = ledger.call("audit_readiness")
    var order: Array = ledger.call("get_order")
    if not bool(baseline.get("valid", false)) or order.size() != 14 or int(baseline.get("blocked_count", -1)) != 14:
        last_error = "A8R_BASELINE_DRIFT"
        return {"valid": false, "activation_allowed": false, "error": last_error}
    if str(order[1]) != "SCItem" or str(order[3]) != "SCRecipe":
        last_error = "ORIGINAL_PORT_ORDER_DRIFT"
        return {"valid": false, "activation_allowed": false, "error": last_error}
    var item_port: RefCounted = ItemPort.new()
    var recipe_port: RefCounted = RecipePort.new()
    if item_port.has_method("activate_master") or recipe_port.has_method("activate_master"):
        last_error = "UNSAFE_MASTER_ACTIVATION_EXPOSED"
        return {"valid": false, "activation_allowed": false, "error": last_error}
    last_error = "TWO_ISOLATED_PORTS_READY_GLOBAL_GATE_STILL_LOCKED"
    return {
        "valid": true,
        "isolated_ported": ["SCItem", "SCRecipe"],
        "isolated_port_count": 2,
        "original_onloaded_total": 14,
        "master_gate_blocked": 14,
        "master_activation_allowed": false,
        "activation_allowed": false,
        "no_real_player": true,
        "error": last_error
    }
