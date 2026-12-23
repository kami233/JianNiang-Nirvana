extends RefCounted

# Advisory completion barrier. An isolated successful rehearsal is NOT a receipt.
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Rehearsal = preload("res://scripts/original_brain/original_reward_model_mutation_rehearsal_stage24.gd")

func inspect(unbound_record: RefCounted, source_rehearsal: RefCounted) -> Dictionary:
    if unbound_record == null or unbound_record.get_script() != Record:
        return {"ok": false, "reason": "RECORD_FOREIGN"}
    if unbound_record.get("m_info") != null or bool(unbound_record.call("is_packet_bound")):
        return {"ok": false, "reason": "REAL_PACKET_FORBIDDEN"}
    if source_rehearsal == null or source_rehearsal.get_script() != Rehearsal:
        return {"ok": false, "reason": "FOREIGN_MODEL_PORT"}
    return {"ok": true, "stage": "ISOLATED_MUTATION_ONLY", "reward_persisted": false,
        "external_callbacks_rollback": "UNPROVEN", "real_master_enabled": false,
        "model_snapshot": source_rehearsal.call("snapshot")}

func can_finalize_reward() -> bool:
    return false

func can_dispatch_real_model_events() -> bool:
    return false
