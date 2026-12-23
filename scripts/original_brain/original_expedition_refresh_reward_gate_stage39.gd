extends "res://scripts/original_brain/original_expedition_departure_gate_stage38.gd"
func audit_reward(record: RefCounted,owner: RefCounted,port: RefCounted) -> bool:
    var s: Dictionary=port.call("reward_snapshot")
    return audit_departure(record,owner,port) and int(s.get("master_blocked",0))==14 and not bool(s.get("real_rewards",true)) and not bool(s.get("real_currency",true)) and not bool(s.get("real_inventory",true)) and not bool(s.get("real_network",true))
