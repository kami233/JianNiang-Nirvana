extends Control
# A7V5 original SOURCE-LUA parity port, lab-only player-state interface.
# Original SCCard/SCForm logic is reproduced, not executed in a Lua VM.
# This is NOT an original Cocos button. F12 is a labelled test control.
const STATE_PATH: String = "res://a7r_sandbox/player_state.json"
const SOURCE_PATH: String = "res://legacy_ui/a7v5_relation_source.json"
const EVIDENCE_PATH: String = "res://a7v5_lab/live_relation_evidence.json"
const MAIN_CARD: int = 156502004
var preview_ui: Control
var source_data: Dictionary = {}
var state: Dictionary = {}
var latest: Dictionary = {}
var last_signature: String = ""
var panel: PanelContainer
var note: Label
var elapsed: float = 0.0
var bound_count: int = 0
var relation_sources: Array[String] = []
var lab_errors: Array[String] = []

func configure(target: Control) -> void:
    preview_ui = target
    name = "A7V5_LAB_FORMATION_SOURCE_RULE_BRIDGE"
    size = Vector2(640, 1138)
    z_index = 3950
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    source_data = _read_json(SOURCE_PATH)
    if not bool(source_data.get("source_attested", false)):
        push_error("A7V5 original source evidence not attested")
        return
    _make_panel()
    set_process(true)
    set_process_input(true)
    print("A7V5_FORMATION_BRIDGE_READY F12=LAB GForm scenarios; source UICardDesc 24..32 only")

func _read_json(path_value: String) -> Dictionary:
    var f: FileAccess = FileAccess.open(path_value, FileAccess.READ)
    if f == null:
        return {}
    var parsed: Variant = JSON.parse_string(f.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        return {}
    return parsed as Dictionary

func _make_panel() -> void:
    panel = PanelContainer.new()
    panel.name = "DEV_F12_NOT_FROM_ORIGINAL_XML"
    panel.position = Vector2(15, 125)
    panel.size = Vector2(610, 620)
    panel.visible = false
    panel.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(panel)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 9)
    panel.add_child(col)
    var title := Label.new()
    title.text = "A7V5 · 原版 GForm 羁绊联调（实验台）\nF12 关闭 · 不是原版界面按钮"
    title.add_theme_font_size_override("font_size", 21)
    col.add_child(title)
    for group in [
        [["空编队", "empty"], ["仅宁海上阵", "self"]],
        [["宁海+3伙伴主编", "both"], ["宁海主编+3伙伴支援", "assist"]],
        [["真实平海+1变体", "variant"], ["宁海支援+平海主编", "support_self"]],
        [["只有伙伴上阵", "partner_only"]]
    ]:
        var row := HBoxContainer.new()
        col.add_child(row)
        for spec in group:
            var entry: Array = spec as Array
            var b := Button.new()
            b.text = str(entry[0])
            b.custom_minimum_size = Vector2(275, 44)
            row.add_child(b)
            b.pressed.connect(_scenario.bind(str(entry[1])))
    note = Label.new()
    note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    note.custom_minimum_size = Vector2(560, 160)
    note.add_theme_font_size_override("font_size", 16)
    col.add_child(note)
    var footer := Label.new()
    footer.text = "只操作隔离存档；原 GCard 同组首候选规则不修正。\n详情羁绊用原始 TLXiangqing_A_02 节点；关系第三页非现版认证入口。"
    footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    footer.custom_minimum_size = Vector2(560, 62)
    col.add_child(footer)
    _refresh_note()

func _input(event: InputEvent) -> void:
    if event is InputEventKey:
        var k: InputEventKey = event as InputEventKey
        if k.pressed and not k.echo and k.keycode == KEY_F12:
            panel.visible = not panel.visible
            _refresh_note()
            get_viewport().set_input_as_handled()

func _as_int(v: Variant) -> int:
    return int(v)

func _original_card_id(c: int) -> int:
    var change1: int = int((c % 1000) / 100)
    var left: int = c - change1 * 100
    var change2: int = int((left % 100) / 10)
    return left - change2 * 10

func _form_contains(slots: Dictionary, form_idx: int, inst: int) -> bool:
    var form: Variant = slots.get(str(form_idx), {})
    if typeof(form) != TYPE_DICTIONARY:
        return false
    for value in (form as Dictionary).values():
        if _as_int(value) == inst:
            return true
    return false

func _form_card_contains(slots: Dictionary, form_idx: int, cid: int, cards: Dictionary) -> bool:
    var form: Variant = slots.get(str(form_idx), {})
    if typeof(form) != TYPE_DICTIONARY:
        return false
    for raw_inst in (form as Dictionary).values():
        var inst: int = _as_int(raw_inst)
        if cards.has(str(inst)) and _original_card_id(_as_int(cards[str(inst)])) == _original_card_id(cid):
            return true
    return false

# This is the actual GCard / GForm source arithmetic, ported for the lab.
# It receives SOURCE-GROUPED rows (A7C 90->3), not raw 90 rows.
func evaluate(src: Dictionary, player_state: Dictionary) -> Dictionary:
    var all_cards: Dictionary = {}
    for raw in (player_state.get("card_instances", []) as Array):
        if typeof(raw) == TYPE_DICTIONARY:
            var c: Dictionary = raw as Dictionary
            all_cards[str(_as_int(c.get("m_card_inst_id", -1)))] = _as_int(c.get("m_card_id", -1))
    if not all_cards.has("70010001") or _as_int(all_cards["70010001"]) != MAIN_CARD:
        return {"held":false,"enabled_count":0,"groups":[],"source":"ORIGINAL_GCARD_REQUIRES_OWNED_INSTANCE"}
    var forms: Dictionary = player_state.get("dev_formations", {}) as Dictionary
    var current_idx: int = _as_int(forms.get("recent_form_idx", 0))
    if current_idx < 0 or current_idx > 7:
        return {"error":"BAD_FORM_INDEX"}
    var partner_idx: int = current_idx + 8
    var slots: Dictionary = forms.get("slots_by_form", {}) as Dictionary
    for form_key in slots.keys():
        var form: Dictionary = slots[form_key] as Dictionary
        for value in form.values():
            if not all_cards.has(str(_as_int(value))):
                return {"error":"STALE_UNOWNED_FORM_INSTANCE", "instance":_as_int(value)}
    var first: bool = _form_contains(slots,current_idx,70010001) or _form_contains(slots,partner_idx,70010001)
    var result_rows: Array = []
    var num_active: int = 0
    var buffs: Dictionary = src.get("source_buff_sort", {}) as Dictionary
    for raw in (src.get("groups", []) as Array):
        var rec: Dictionary = (raw as Dictionary).duplicate(true)
        var second: bool = false
        var groupdata: Array = rec.get("groupdata", []) as Array
        if groupdata.is_empty():
            var cid: int = _as_int(rec.get("id", -1))
            second = _form_card_contains(slots,current_idx,cid,all_cards) or _form_card_contains(slots,partner_idx,cid,all_cards)
        else:
            for candidate in groupdata:
                var cid: int = _as_int(candidate)
                if _form_card_contains(slots,current_idx,cid,all_cards) or _form_card_contains(slots,partner_idx,cid,all_cards):
                    second = true
                    break
        var active: bool = first and second
        rec["firstisin"] = first
        rec["secondisin"] = second
        rec["enable"] = 1 if active else 0
        var buff_kind: String = str(rec.get("type", ""))
        if not buffs.has(buff_kind):
            return {"error":"SOURCE_BUFF_SORT_MISSING", "type":buff_kind}
        rec["sort_value"] = (10000 if active else 0) + 5000 - _as_int(buffs[buff_kind])
        if active:
            num_active += 1
        result_rows.append(rec)
    result_rows.sort_custom(func(a,b):return _as_int((a as Dictionary).get("sort_value",0)) > _as_int((b as Dictionary).get("sort_value",0)))
    return {"held":true,"current_idx":current_idx,"assist_idx":partner_idx,
        "enabled_count":num_active,"groups":result_rows,"source":"SOURCE_PARITY_PORT_NOT_LUA_VM",
        "original_same_group_candidates_skipped":true,"original_form_data_server_not_CONNECTED":true}

func _grant_card(cards: Array, iid: int, cid: int) -> void:
    for raw in cards:
        if typeof(raw) == TYPE_DICTIONARY and _as_int((raw as Dictionary).get("m_card_inst_id",-1)) == iid:
            if _as_int((raw as Dictionary).get("m_card_id",-1)) != cid:
                push_error("A7V5 instance ID collision with unrelated held card")
            return
    cards.append({"m_card_inst_id":iid,"m_card_id":cid,"m_level":1,"m_NowDamagedState":1,
        "source":"LAB_GRANTED_FROM_VERIFIED_ORIGINAL_CARDS", "equipment":{},"upgrade":"UNVERIFIED","marriage":"UNVERIFIED"})

func _scenario(key: String) -> void:
    var snap: Dictionary = _read_json(STATE_PATH)
    if snap.get("scope", "") != "LAB_ONLY_NOT_A_REAL_SAVE":
        push_error("A7V5 refused to modify non-lab player state")
        return
    var cards: Array = snap.get("card_instances", []) as Array
    var has_main: bool = false
    for raw in cards:
        if typeof(raw) == TYPE_DICTIONARY and _as_int((raw as Dictionary).get("m_card_inst_id",-1)) == 70010001 and _as_int((raw as Dictionary).get("m_card_id",-1)) == MAIN_CARD:
            has_main = true
    if not has_main and key != "empty":
        _refresh_note("请先用 F6 发放宁海号；无持有实例不能进入战斗测试")
        return
    if key != "empty":
        for info in [[70010002,156502005],[70010003,146502004],[70010004,155101001],[70010005,156502105]]:
            _grant_card(cards,_as_int(info[0]),_as_int(info[1]))
    snap["card_instances"] = cards
    var main_slots: Dictionary = {}
    var support_slots: Dictionary = {}
    match key:
        "self":main_slots = {"1":70010001}
        "both":main_slots = {"1":70010001,"2":70010002,"3":70010003,"4":70010004}
        "assist":
            main_slots = {"1":70010001}
            support_slots = {"1":70010002,"2":70010003,"3":70010004}
        "variant":main_slots = {"1":70010001,"2":70010005}
        "support_self":
            main_slots = {"1":70010002}
            support_slots = {"1":70010001}
        "partner_only":main_slots = {"1":70010002}
        "empty":pass
        _:
            push_error("A7V5 unknown lab formation scenario " + key)
            return
    snap["dev_formations"] = {"version":1,"recent_form_idx":0,"slots_by_form":{"0":main_slots,"8":support_slots},
        "scope":"LAB_ONLY_GFORM_SOURCE_SHAPE_NOT_ORIGINAL_SAVE"}
    var history: Array = snap.get("audit_events", []) as Array
    history.append({"actor":"A7V5_LAB_ONLY_FORMATION","action":key,"epoch":int(Time.get_unix_time_from_system())})
    if history.size()>500:
        history.pop_front()
    snap["audit_events"] = history
    var source_file: FileAccess = FileAccess.open(STATE_PATH, FileAccess.READ)
    if source_file == null:
        push_error("A7V5 unable to back up lab player state")
        return
    var backup: FileAccess = FileAccess.open(STATE_PATH+".a7v5.bak",FileAccess.WRITE)
    if backup == null:
        push_error("A7V5 cannot write backup, refusing state update")
        return
    backup.store_string(source_file.get_as_text())
    backup.flush()
    var out: FileAccess = FileAccess.open(STATE_PATH,FileAccess.WRITE)
    if out == null:
        push_error("A7V5 cannot save lab player state")
        return
    out.store_string(JSON.stringify(snap,"  "))
    out.flush()
    state = snap
    last_signature = ""
    _tick_update()
    _refresh_note("已执行 "+key+" · 实验室状态已持久化")
    print("A7V5_FORMATION_SCENARIO " + key)

func _refresh_note(message: String = "") -> void:
    if note == null:
        return
    var result: Dictionary = latest
    var desc: String = "F6 发卡 / F12 编队 / F8 实机截图。\n"
    if not message.is_empty():
        desc += message + "\n"
    if result.has("error"):
        desc += "状态不一致："+str(result.get("error", ""))
    elif bool(result.get("held",false)):
        desc += "原版关系激活："+str(result.get("enabled_count",0))+" / 3\n"
        for raw in (result.get("groups",[]) as Array):
            var g: Dictionary = raw as Dictionary
            desc += ("● " if bool(g.get("enable",0)) else "○ ") + str(g.get("c_name", "")) + " / 主卡在阵=" + str(g.get("firstisin",false)) + " / 伙伴在阵=" + str(g.get("secondisin",false)) + "\n"
    else:
        desc += "未持有宁海号；请先用 F6 发卡"
    note.text = desc

func _update_detail_labels(rows: Array) -> int:
    if preview_ui == null or not is_instance_valid(preview_ui):
        return 0
    if int(preview_ui.get("current_page")) != 1:
        return 0
    var effects: Array = preview_ui.get("_fx_nodes") as Array
    if effects.size() < 2:
        return 0
    var fx: Control = effects[1] as Control
    if not is_instance_valid(fx):
        return 0
    var n: int = 0
    var text_cols: Dictionary = {"hp_max+":"生命", "att+":"攻击","def+":"防御"}
    var source_names: Dictionary = source_data.get("source_card_names",{}) as Dictionary
    for i in range(mini(rows.size(),3)):
        var r: Dictionary = rows[i] as Dictionary
        var cid: String = str(_as_int(r.get("card_id",0)))
        var description: String = "与[" + str(source_names.get(cid, cid)) + "]同队"
        var bonus: String = str(text_cols.get(str(r.get("type", "")),str(r.get("type","")))) + "+" + str(int(floor(float(r.get("val",0))*100.0))) + "%"
        var texts: Array = [str(r.get("c_name","")),bonus,description]
        for j in range(3):
            var source_id: String = "idTujian_zi_A_" + str(24+i*3+j)
            var owner: Control = fx.call("_original_node",source_id) as Control
            if not is_instance_valid(owner):
                lab_errors.append("MISSING_SOURCE_TIMELINE_NODE:"+source_id)
                continue
            var label: Label = owner.find_child("A7J_LuaBound_"+source_id,false,false) as Label
            if label == null:
                lab_errors.append("MISSING_ORIGINAL_LABEL_BINDER:"+source_id)
                continue
            label.text = str(texts[j])
            var active: bool = _as_int(r.get("enable",0)) == 1
            label.add_theme_color_override("font_color",Color("ffd15f") if active else Color("a8a8a8"))
            label.set_meta("a7v5_relation_gform_enabled",active)
            label.set_meta("a7v5_original_source_id",source_id)
            label.set_meta("a7v5_unresolved_lang_keys",false)
            n += 1
    return n

func _process(delta: float) -> void:
    elapsed += delta
    if elapsed<0.25:
        return
    elapsed = 0.0
    _tick_update()

func _tick_update() -> void:
    var snap: Dictionary = _read_json(STATE_PATH)
    if snap.is_empty():
        return
    state = snap
    var value: Dictionary = evaluate(source_data,state)
    var actual_page: int = int(preview_ui.get("current_page")) if preview_ui != null and is_instance_valid(preview_ui) else -1
    var fx_key: String = ""
    if actual_page==1:
        var effects: Array = preview_ui.get("_fx_nodes") as Array
        if effects.size()>1:
            fx_key = str((effects[1] as Control).get_instance_id())
    var signature: String = JSON.stringify(value)+"|page="+str(actual_page)+"|fx="+fx_key
    if signature==last_signature:
        return
    last_signature=signature
    latest=value
    if value.has("error"):
        push_error("A7V5 FORMATION STATE INVALID: "+str(value.get("error")))
        return
    bound_count = _update_detail_labels(value.get("groups",[]) as Array)
    _refresh_note()
    _write_evidence()

func _write_evidence() -> void:
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://a7v5_lab"))
    var f: FileAccess = FileAccess.open(EVIDENCE_PATH,FileAccess.WRITE)
    if f == null:
        push_error("A7V5 relation evidence not writable")
        return
    f.store_string(JSON.stringify({"version":"R0.10A7V5","source_card_id":MAIN_CARD,
        "source_original_node_ids":"idTujian_zi_A_24..32","bound_count":bound_count,
        "latest":latest,"errors":lab_errors,"old_relation_page_original_certified":false,
        "original_photo_open_enabled":false,"source_lua_executed":false,
        "lab_player_state_path":STATE_PATH},"  "))
    f.flush()
