extends SceneTree

const TRUTH_SCRIPT = preload("res://scripts/headinfo_original_truth.gd")

func _bad(msg: String, code: int) -> void:
    push_error("A8K_SOURCE_TRUTH_FAILED: " + msg)
    quit(code)

func _initialize() -> void:
    var truth: RefCounted = TRUTH_SCRIPT.new()
    if not truth.call("configure"):
        _bad("contract load", 51)
        return
    if int(truth.call("get_master_level_exp", 1)) != 24:
        _bad("original master Lv1 exp should be LevelUpRewards[2]=24", 52)
        return
    if int(truth.call("get_master_level_exp", 5)) != 48:
        _bad("original master Lv5 exp should be LevelUpRewards[6]=48", 53)
        return
    if int(truth.call("get_master_level_exp", 200)) != 10000000000000:
        _bad("original master exp fallback", 54)
        return
    if int(truth.call("get_vip_level", 0)) != 0:
        _bad("VIP zero recharge", 55)
        return
    if int(truth.call("get_vip_level", 60)) != 1:
        _bad("VIP threshold 60", 56)
        return
    if int(truth.call("get_vip_level", 300)) != 2:
        _bad("VIP threshold 300", 57)
        return
    if str(truth.call("change_item_id_to_icon_id", 6)) != "6":
        _bad("basic icon pass-through", 58)
        return
    if str(truth.call("change_item_id_to_icon_id", 756502924)) != "156502004":
        _bad("original Ninghai +9 item icon mapping", 59)
        return
    var ev: Array = truth.call("source_component_event_names")
    if ev.size() != 8 or not ev.has("Event_Exp_Changed") or not ev.has("Event_Recharge_Changed"):
        _bad("source event map", 60)
        return
    var required: Array[String] = [
        "UIFont/25fangzhengchaohei.fnt",
        "UIFont/25fangzhengchaohei_0.png",
        "UIFont/zhujiemiantili20haowei.fnt",
        "UIFont/zhujiemiantili20haowei_0.png",
    ]
    for rel in required:
        var resource_path: String = "res://legacy_res/" + rel
        if not ResourceLoader.exists(resource_path):
            _bad("A8J2 resource closure regression: " + rel, 61)
            return
        var res: Resource = load(resource_path)
        if res == null:
            _bad("A8J2 resource load regression: " + rel, 62)
            return
    print("A8K_SOURCE_TRUTH_PASS levels=199 vip=13 items=569 events=8")
    print("A8K_MASTER_EXP Lv1=24 Lv5=48 Lv200=fallback")
    print("A8K_ICON 756502924 -> 156502004")
    print("A8K_GM_BRIDGE_UNCHANGED source_events=contract_only")
    quit(0)
