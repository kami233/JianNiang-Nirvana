extends RefCounted

# A9N separate activation / OnLoaded / real-Master gates; no silent bypass.
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
func inspect(record: RefCounted, result: Dictionary, current: Dictionary, history: Array) -> Dictionary:
    if record == null or record.get_script() != Record or record.get("m_info") != null:
        return {"ok": false, "reason": "REAL_PLAYER_OR_WRONG_RECORD"}
    if not bool(result.get("ok", false)) or int(result.get("master_blocked", -1)) != 14:
        return {"ok": false, "reason": "SOURCE_ORDER_NOT_VERIFIED"}
    if str(current.get("phase", "")) != "ISOLATED_SUBSET_LOADED_REAL_MASTER_BLOCKED":
        return {"ok": false, "reason": "MODEL_NOT_ISOLATED_LOADED"}
    var ordered: Array = ["GFabao_METHOD_AVAILABLE_PRE_ONLOADED", "RAW_SUBSET_STAGED_ONCE",
        "CARD_FILL_CALLS_GFABAO_FILL_ON_EMBEDDED", "CARD_ONLOADED_EVENT",
        "FABAO_ONLOADED_FILLS_BAG_ONLY", "FABAO_ONLOADED_EVENT",
        "FORM_ONLOADED_EVENT", "SOURCE_GPLAY_RESET_ROLE_IMG_NOT_CALLED"]
    var last: int = -1
    for step in ordered:
        var idx: int = history.find(step)
        if idx <= last:
            return {"ok": false, "reason": "SOURCE_ORDER_CHANGED", "step": step}
        last = idx
    return {"ok": true, "master_blocked": 14, "real_model_initialized": false,
        "GFabao_method_preloaded": true, "source_event_order": true}
func can_release_master() -> bool:
    return false
func can_commit_player() -> bool:
    return false
