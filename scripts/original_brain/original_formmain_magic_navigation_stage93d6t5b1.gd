extends "res://scripts/original_brain/original_hatch_stage93d6m.gd"
# T5B1 navigation-only adapter. Never issue or accept a transaction from this view.
func quote93(_code: int,_packet: Dictionary) -> Dictionary:
    return {}
func submit93(_code: int,_packet: Dictionary,_confirmed: bool=false) -> void:
    return
func accept_hatch93(_ticket: String,_code: int,_dest: int,_response_code: int,_result: Variant) -> Dictionary:
    return {"ok":false,"reason":"T5B1_READ_ONLY"}
