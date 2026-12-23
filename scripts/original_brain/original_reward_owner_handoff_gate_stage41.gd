extends "res://scripts/original_brain/original_generic_reward_asset_gate_stage40.gd"
func audit_handoff(record: RefCounted,owner: RefCounted,port: RefCounted) -> bool:
    var s: Dictionary=port.call("handoff_snapshot")
    return audit_assets(record,owner,port) and s.get("master_blocked")==14 and s.get("index_integration")=="PENDING_A9O_SOURCE_CAPTURE" and not s.get("source_event_replay",true) and not s.get("real_owner_handoff",true) and not port.call("can_release_master")
