extends "res://scripts/original_brain/original_expedition_refresh_reward_gate_stage39.gd"
func audit_assets(record: RefCounted,owner: RefCounted,port: RefCounted) -> bool:
    var s: Dictionary=port.call("asset_snapshot")
    return audit_reward(record,owner,port) and int(s.get("master_blocked",0))==14 and not bool(s.get("real_owner_handoff",true)) and not bool(s.get("real_inventory",true)) and not bool(s.get("real_rewards",true))
