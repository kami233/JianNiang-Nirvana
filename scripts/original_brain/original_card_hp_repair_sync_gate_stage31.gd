extends RefCounted
func audit(record: RefCounted, owner: RefCounted, port: RefCounted) -> bool:
    if record == null or owner == null or port == null: return false
    var s: Dictionary = port.call("snapshot")
    return record.get("m_info") == null and not bool(record.call("is_packet_bound")) and not bool(owner.call("can_bind_master")) and not bool(port.call("can_release_master")) and int(s.get("master_blocked",-1)) == 14 and not bool(s.get("real_hp_write",true)) and not bool(s.get("real_timer",true)) and not bool(s.get("real_network",true)) and not bool(s.get("real_ui",true)) and str(s.get("error","missing")) == ""
func can_release_master() -> bool:
    return false
