extends "res://scripts/original_brain/original_expedition_gate_stage36.gd"
func audit_draft(record: RefCounted, owner: RefCounted, port: RefCounted) -> bool:
    var s: Dictionary=port.call("draft_snapshot")
    return audit_expedition(record,owner,port) and int(s.get("master_blocked",0))==14 and not bool(s.get("real_departure",true)) and not bool(s.get("real_recall",true))
