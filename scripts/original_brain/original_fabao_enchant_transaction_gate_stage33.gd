extends "res://scripts/original_brain/original_fabao_enchant_gate_stage32.gd"
func audit_transaction(record: RefCounted, owner: RefCounted, port: RefCounted) -> bool:
    var s: Dictionary=port.call("transaction_snapshot")
    return audit_enchant(record,owner,port) and not bool(s.get("real_transaction",true)) and int(s.get("master_blocked",0))==14
