extends RefCounted

# Only the original UIActiveGetGold visual setter subset.
# Inputs are explicit transient, read-only test snapshots, NEVER GBaseInfo.m_info.
const CONTRACT_PATH: String = "res://legacy_ui/original_brain/A9F_JUBAOPEN_UI_CALLBACK_SOURCE_CONTRACT.json"
const LABEL_IDS = ["idGoldGain", "idGoldCost", "idLeftTimes", "idCountBack"]
const VIS_IDS = ["idLeftTimesLB", "idGoldCostLB", "idNotify", "idExchange", "idEnd"]

func source_contract() -> Dictionary:
    var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(CONTRACT_PATH))
    if typeof(v) != TYPE_DICTIONARY:
        return {}
    return v as Dictionary

func contract_valid() -> bool:
    var c: Dictionary = source_contract()
    if str(c.get("stage", "")) != "A9F_STAGE20":
        return false
    if str(c.get("source_ui_bind", "")) != "UIActiveGetGold":
        return false
    var rows: Array = c.get("source_config_rows", [])
    var ids: Dictionary = c.get("xml_required_ids", {})
    if rows.size() != 5 or ids.size() != 9:
        return false
    var expected: Array = [[88, 138], [288, 388], [2388, 3008], [9888, 11958], [17888, 21668]]
    for i in range(5):
        var row: Dictionary = rows[i]
        if int(row.get("step_index", -1)) != i + 1:
            return false
        if int(row.get("cost", -1)) != int(expected[i][0]) or int(row.get("gain", -1)) != int(expected[i][1]):
            return false
    for k in LABEL_IDS:
        if not ids.has(k) or str((ids[k] as Dictionary).get("xml_element", "")) != "LabelTTF":
            return false
    for k in VIS_IDS:
        if not ids.has(k):
            return false
    return str((ids["idExchange"] as Dictionary).get("xml_element", "")) == "Button"

func project(snapshot: Variant, previous: Dictionary = {}) -> Dictionary:
    if not contract_valid():
        return {"ok": false, "reason": "SOURCE_CONTRACT_MISMATCH"}
    if typeof(snapshot) != TYPE_DICTIONARY:
        return {"ok": false, "reason": "TEST_READ_VIEW_NOT_DICTIONARY"}
    var data: Dictionary = snapshot
    if not data.has("m_ju_bao_pen_step") or typeof(data["m_ju_bao_pen_step"]) != TYPE_INT:
        return {"ok": false, "reason": "MISSING_OR_INVALID_SOURCE_STEP"}
    var step: int = int(data["m_ju_bao_pen_step"])
    if step < 0 or step > 255:
        return {"ok": false, "reason": "UCHAR_SOURCE_STEP_RANGE"}
    var seconds: int = 0
    if data.has("m_ju_bao_pen_seconds_left") and data["m_ju_bao_pen_seconds_left"] != null:
        if typeof(data["m_ju_bao_pen_seconds_left"]) != TYPE_INT:
            return {"ok": false, "reason": "INVALID_SOURCE_SECONDS"}
        seconds = int(data["m_ju_bao_pen_seconds_left"])
        if seconds < 0:
            return {"ok": false, "reason": "UINT_SOURCE_SECONDS_RANGE"}
    var rows: Array = source_contract()["source_config_rows"]
    var cost: int = 0
    var gain: int = 0
    if step + 1 <= rows.size():
        var row: Dictionary = rows[step]
        cost = int(row["cost"])
        gain = int(row["gain"])
    var sold_out: bool = step == rows.size()
    var countdown: String = "距离活动结束：%02d:%02d:%02d" % [int(seconds / 3600), int((seconds % 3600) / 60), seconds % 60]
    var labels: Dictionary = {
        "idGoldGain": str(gain), "idGoldCost": str(cost),
        "idLeftTimes": str(rows.size() - step) + "次", "idCountBack": countdown,
    }
    var visible: Dictionary = {
        "idLeftTimesLB": not sold_out,
        "idGoldCostLB": not sold_out,
        "idNotify": sold_out,
        "idExchange": not sold_out,
        "idEnd": false,
    }
    # The original positive-time branch deliberately does NOT restore enabled,
    # touchEnabled or red color after a previously expired presentation.
    var exchange_enabled: bool = bool(previous.get("exchange_enabled", true))
    var exchange_touch_enabled: bool = bool(previous.get("exchange_touch_enabled", true))
    var countdown_color: String = str(previous.get("countdown_color", "source_default"))
    if seconds <= 0:
        labels["idCountBack"] = ""
        countdown_color = "red"
        visible["idEnd"] = true
        visible["idExchange"] = true
        exchange_enabled = false
        exchange_touch_enabled = false
    return {"ok": true, "labels": labels, "visible": visible,
        "exchange_enabled": exchange_enabled, "exchange_touch_enabled": exchange_touch_enabled,
        "countdown_color": countdown_color, "step": step, "seconds": seconds,
        "real_ui_forwarded": false, "real_player_used": false}

func apply_to_quarantine(control: Control, plan: Dictionary) -> bool:
    if control == null or not is_instance_valid(control) or not control.is_inside_tree():
        return false
    if not control.name.begins_with("A9F_QUARANTINE_") or not bool(control.get_meta("a9f_quarantine", false)):
        return false
    if not bool(plan.get("ok", false)):
        return false
    # The children are a minimal isolated Godot test surface, NOT the actual
    # nested Cocos XML hierarchy and NOT a production scene.
    var targets: Dictionary = {}
    for n in LABEL_IDS:
        var label_node: Node = control.get_node_or_null(NodePath(n))
        if not (label_node is Label):
            return false
        targets[n] = label_node
    for n in VIS_IDS:
        var visual_node: Node = control.get_node_or_null(NodePath(n))
        if not (visual_node is Control):
            return false
        targets[n] = visual_node
    if not (targets["idExchange"] is Button):
        return false
    for n in LABEL_IDS:
        (targets[n] as Label).text = str((plan["labels"] as Dictionary)[n])
    for n in VIS_IDS:
        (targets[n] as Control).visible = bool((plan["visible"] as Dictionary)[n])
    var button: Button = targets["idExchange"] as Button
    button.disabled = not bool(plan["exchange_enabled"])
    button.set_meta("a9f_cocos_touch_enabled", bool(plan["exchange_touch_enabled"]))
    if str(plan["countdown_color"]) == "red":
        (targets["idCountBack"] as Label).add_theme_color_override("font_color", Color.RED)
    return true

func production_ready() -> bool:
    return false
