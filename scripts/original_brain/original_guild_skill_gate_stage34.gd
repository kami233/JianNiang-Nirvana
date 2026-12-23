extends "res://scripts/original_brain/original_fabao_enchant_gate_stage32.gd"
func audit_guild(record: RefCounted, owner: RefCounted, port: RefCounted) -> bool:
    var s: Dictionary = port.call("guild_snapshot")
    return audit_enchant(record,owner,port) and bool(s.get("ready",false)) and int(s.get("master_blocked",0))==14 and not bool(s.get("real_guild",true)) and not bool(s.get("real_notify",true)) and not bool(s.get("real_ui",true)) and not bool(s.get("real_listener",true))
