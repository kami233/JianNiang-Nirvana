extends "res://scripts/original_brain/original_card_hp_repair_sync_gate_stage31.gd"
# A9Q gate still verifies no real bindings and 14 locked master models.
func audit_enchant(record: RefCounted, owner: RefCounted, port: RefCounted) -> bool:
    return audit(record,owner,port) and not bool(port.call("can_release_master"))
