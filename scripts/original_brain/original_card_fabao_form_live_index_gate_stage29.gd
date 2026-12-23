extends RefCounted

const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
func inspect(record: RefCounted, owner_status: Dictionary, index_status: Dictionary, report: Dictionary) -> Dictionary:
    if record == null or record.get_script() != Record or record.get("m_info") != null:
        return {"ok": false, "reason": "REAL_PLAYER_OR_WRONG_RECORD"}
    if str(owner_status.get("phase", "")) != "ISOLATED_SUBSET_LOADED_REAL_MASTER_BLOCKED":
        return {"ok": false, "reason": "A9N_OWNER_NOT_ISOLATED_LOADED"}
    if str(index_status.get("phase", "")) != "READY_INDEXED_ISOLATED_ONLY" or int(index_status.get("master_blocked", -1)) != 14:
        return {"ok": false, "reason": "INDEX_NOT_ISOLATED"}
    if not bool(report.get("ok", false)) or int(report.get("master_blocked", -1)) != 14:
        return {"ok": false, "reason": "REHEARSAL_NOT_PROVEN"}
    return {"ok": true, "master_blocked": 14, "real_player": false, "real_form": false,
        "live_fabao_lookup": true, "real_master_initialized": false}

func can_release_master() -> bool:
    return false
