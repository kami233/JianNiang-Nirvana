extends RefCounted
func audit(record: RefCounted, owner: RefCounted, projection: RefCounted) -> bool:
    if record == null or owner == null or projection == null:
        return false
    var status: Dictionary = projection.call("snapshot")
    return record.get("m_info") == null and not bool(record.call("is_packet_bound")) and not bool(owner.call("can_bind_master")) and not bool(projection.call("can_release_master")) and int(status.get("master_blocked", -1)) == 14 and not bool(status.get("actual_ui", true)) and not bool(status.get("real_hp_write", true)) and str(status.get("error", "missing")) == ""
func can_release_master() -> bool:
    return false
