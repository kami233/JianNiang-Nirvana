extends "res://scripts/original_brain/original_guild_transaction_gate_stage35.gd"
func audit_expedition(record: RefCounted, owner: RefCounted, port: RefCounted) -> bool:
    var s: Dictionary=port.call("expedition_snapshot")
    return audit_guild_transaction(record,owner,port) and bool(s.get("ready",false)) and bool(s.get("known",false)) and int(s.get("master_blocked",0))==14 and not bool(s.get("real_expedition",true)) and not bool(s.get("real_timer",true)) and not bool(s.get("real_reward",true))
