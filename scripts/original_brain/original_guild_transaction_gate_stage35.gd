extends "res://scripts/original_brain/original_guild_skill_gate_stage34.gd"
func audit_guild_transaction(record: RefCounted, owner: RefCounted, port: RefCounted) -> bool:
    var s: Dictionary=port.call("guild_transaction_snapshot")
    return audit_guild(record,owner,port) and bool(s.get("ready",false)) and not bool(s.get("real_transaction",true)) and int(s.get("master_blocked",0))==14
