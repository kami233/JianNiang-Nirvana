extends "res://scripts/original_brain/original_equipment_journal_stage87a.gd"
const ResourceReplayScript=preload("res://scripts/original_brain/original_equipment_resource_replay_stage87b.gd")
func _root_prefix() -> String:
    return "JN_A11O7B_"
func _root_fence() -> String:
    return "A11O7B_TEST_ONLY"
func _journal_scope() -> String:
    return "ISOLATED_EQUIPMENT_RESOURCE_JOURNAL_V1"
func _project(doc: Dictionary) -> Dictionary:
    return ResourceReplayScript.new().call("replay",doc)
