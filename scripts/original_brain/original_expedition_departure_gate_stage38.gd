extends "res://scripts/original_brain/original_expedition_draft_gate_stage37.gd"
func audit_departure(record: RefCounted,owner: RefCounted,port: RefCounted) -> bool:
    var s: Dictionary=port.call("departure_snapshot")
    return audit_draft(record,owner,port) and int(s.get("master_blocked",0))==14 and not bool(s.get("real_network",true)) and not bool(s.get("real_departure",true)) and not bool(s.get("real_recall",true))
