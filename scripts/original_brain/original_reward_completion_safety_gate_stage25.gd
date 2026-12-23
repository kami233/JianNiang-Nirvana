extends RefCounted

# A source-derived advisory gate, deliberately impossible to use as a real commit.
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Rehearsal = preload("res://scripts/original_brain/original_reward_coroutine_completion_rehearsal_stage25.gd")

func audit(record: RefCounted, rehearsal: RefCounted) -> Dictionary:
    if record == null or record.get_script() != Record or record.get("m_info") != null or bool(record.call("is_packet_bound")):
        return {"ok": false, "reason": "RECORD_NOT_UNBOUND"}
    if rehearsal == null or rehearsal.get_script() != Rehearsal:
        return {"ok": false, "reason": "REHEARSAL_FOREIGN"}
    var state: Dictionary = rehearsal.call("status")
    return {"ok": true, "state": state, "real_completion_allowed": false,
        "dependency_gaps": ["SCMaster.ForGainItem real coroutine scheduler",
            "SCCard.GetExternBuffListWithForm full talents / gear / relations",
            "SCFabao.CreateFabaoInfo / real enchant / GBook",
            "GBaseInfo currency and resources", "all original event listeners / UI / save persistence"],
        "external_event_callback_rollback": "UNPROVEN"}

func can_write_real_player() -> bool:
    return false

func can_mark_award_delivered() -> bool:
    return false
