extends RefCounted

# In a live model event listeners may mutate the object or run UI code.
# A9M does NOT prove rollback of those external effects or source Form/FB init.
func inspect(record: RefCounted, result: Dictionary, stage_status: Dictionary) -> Dictionary:
    var unbound: bool = (record != null and record.get("m_info") == null
        and not bool(record.call("is_packet_bound")))
    var quarantined: bool = (unbound and bool(result.get("ok", false))
        and int(stage_status.get("master_blocked", -1)) == 14
        and not bool(stage_status.get("real_card_write", true))
        and not bool(stage_status.get("real_reward_complete", true)))
    return {"ok": quarantined, "source_event_before_hp": true,
        "source_lower_upper_case_distinct": true, "real_model_commit_allowed": false,
        "real_player_bind_allowed": false, "master_blocked": 14,
        "missing_dependencies": ["GCard source OnLoaded and live m_cards",
            "GForm source OnLoaded raw-to-runtime ownership",
            "GFabao source OnLoaded and equipped model state",
            "real event listeners and callback rollback", "reward coroutine completion"]}

func can_commit_hp() -> bool:
    return false

func can_release_master() -> bool:
    return false
