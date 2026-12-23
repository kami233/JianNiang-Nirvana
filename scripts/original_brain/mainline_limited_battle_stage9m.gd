extends Control
# Stage 9M: 100% Source-Aligned SelectLimitedBattle + LimitedBattle (底栏战斗 → 约束之考验)
# Matches UISelectLimitedBattle.xml/.lua + UILimitedBattle(Cell).xml/.lua + RestrictScene.lua + Help["limlited"]!

signal close_requested
signal open_form_edit_requested
signal limited_fight_launch_requested(scene_cfg: Dictionary, diff_cfg: Dictionary, form_idx: int)

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const SAVE_PATH: String = "user://jn_stage9m_limited_v1.json"

var _account: RefCounted = null
var _cat: RefCounted = null
var _cfg: Dictionary = {}
var _st: Dictionary = {}
var _view: String = "SELECT" # "SELECT" (双大图) | "DIFF" (3档难度)
var _cur_scene_idx: int = 0  # 0=炮华轮舞(10001), 1=绯炎之海(10002)
var _ui_root: Control = null
var _sub_modal: Control = null
var _tooltip_node: Control = null
var _sel_form_idx: int = 0

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	_cat = Catalog.new()
	var cp: String = "res://legacy_ui/original_brain/LimitedBattleConfig.json"
	if FileAccess.file_exists(cp):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(cp))
		if parsed is Dictionary: _cfg = parsed
	_load_state()
	name = "NativePage_LimitedBattle_9M"
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 220
	mouse_filter = Control.MOUSE_FILTER_STOP
	_render()
	return true

func _effective_weekday() -> int:
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	var w: int = int(dt["weekday"])
	if w == 0: w = 7
	if int(dt["hour"]) < 4: w = 7 if w == 1 else (w - 1)
	return w

func _effective_day_key() -> String:
	var dt: Dictionary = Time.get_date_dict_from_unix_time(int(Time.get_unix_time_from_system()) - 4 * 3600)
	return "%04d-%02d-%02d" % [int(dt["year"]), int(dt["month"]), int(dt["day"])]

func _is_scene_open(days_str: String) -> bool:
	var td: int = _effective_weekday()
	for p in days_str.split(","):
		if p.strip_edges().is_valid_int() and int(p.strip_edges()) == td: return true
	return false

func _load_state() -> void:
	var dk: String = _effective_day_key()
	if FileAccess.file_exists(SAVE_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if d is Dictionary and str(d.get("day", "")) == dk:
			_st = d; return
	_st = {"day": dk, "used": {}}
	_save_state()

func _save_state() -> void:
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_st)); f.close()

# 原版 SCFight.lua:246-251 — 仅胜场计次 (失败次数不变!)
func on_limited_battle_finished(scene_id: int, diff_idx: int, won: bool) -> void:
	_load_state()
	if won:
		var k: String = "%d_%d" % [scene_id, diff_idx]
		_st["used"][k] = int(_st["used"].get(k, 0)) + 1
		_save_state()
	_cur_scene_idx = 1 if scene_id == 10002 else 0
	_view = "DIFF"
	_render()

func _close_sub() -> void:
	_help_sc = null
	if is_instance_valid(_sub_modal): remove_child(_sub_modal); _sub_modal.queue_free(); _sub_modal = null

func _render() -> void:
	_close_sub()
	if is_instance_valid(_ui_root): remove_child(_ui_root); _ui_root.queue_free()
	_tooltip_node = null

	var root := Control.new(); root.size = Vector2(640, 1055); root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root); _ui_root = root

	var bg_t: Texture2D = CCL.tex("UIPlay/DeskTop/otherDi.jpg")
	if bg_t != null:
		var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.texture = bg_t; bg.size = root.size; root.add_child(bg)

	# 居中 640x644 窗口 (严格对齐 UISelectLimitedBattle.xml & UILimitedBattle.xml!)
	var win := Control.new(); win.position = Vector2(0, 178); win.size = Vector2(640, 644); root.add_child(win)
	var mid_t: Texture2D = CCL.tex("UIPlay/beijing-mid.png")
	if mid_t != null:
		var np := NinePatchRect.new(); np.texture = mid_t; np.size = win.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 40)
		win.add_child(np)
	var zs_t: Texture2D = CCL.tex("UIDec/zs_diaojia.png")
	if zs_t != null:
		var zsp := TextureRect.new(); zsp.texture = zs_t; zsp.position = Vector2((640.0 - zs_t.get_width()) * 0.5, -12)
		zsp.z_index = 15; zsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; win.add_child(zsp)
	var bt_t: Texture2D = CCL.tex("UIPlay/beijing-title.png")
	if bt_t != null:
		var bsp := TextureRect.new(); bsp.texture = bt_t; bsp.position = Vector2((640.0 - bt_t.get_width()) * 0.5, -59); bsp.z_index = 12; win.add_child(bsp)

	var scenes: Array = _cfg.get("scenes", [])
	var title_txt: String = "约束之考验" if _view == "SELECT" else str(scenes[_cur_scene_idx].get("title", "炮华轮舞"))
	var tl: Label = SubPanels.make_lb(win, title_txt, Vector2(129, -56), Vector2(382, 54), 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; tl.z_index = 14

	Dialogs._make_btn(win, "idWinClose", "", Vector2(18, -62), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, func():
		if _view == "DIFF": _view = "SELECT"; _render()
		else: close_requested.emit()
	).z_index = 18

	if _view == "SELECT":
		_render_select_view(win, scenes)
	else:
		_render_diff_view(win, scenes[_cur_scene_idx])

# === View 1: 原版双大图入口 UISelectLimitedBattle (炮华轮舞 / 绯炎之海 + 未开启 xdz_tooltip.png!) ===
func _render_select_view(win: Control, scenes: Array) -> void:
	var imgs: Array[String] = ["UIPlay/LimitedBattle/xdz_battle01.png", "UIPlay/LimitedBattle/xdz_battle02.png"]
	var ys: Array[float] = [14.0, 325.0]
	var tips_meta: Array = [
		{"title": "炮华轮舞", "time": "每周一、三、五、日 5:00 开启", "ship": "选择战列舰、潜水艇、驱逐舰出战"},
		{"title": "绯炎之海", "time": "每周二、四、六、日 5:00 开启", "ship": "选护卫舰、航母、巡洋舰出战"},
	]

	for i in range(mini(2, scenes.size())):
		var sc: Dictionary = scenes[i]
		var is_open: bool = _is_scene_open(str(sc.get("days", "")))
		var tex_b: Texture2D = CCL.tex(imgs[i])
		var card := Control.new(); card.position = Vector2((640.0 - 567.0) * 0.5, ys[i]); card.size = Vector2(567, 305); win.add_child(card)
		if tex_b != null:
			var sp := TextureRect.new(); sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp.texture = tex_b; sp.size = card.size
			if not is_open: sp.modulate = Color(0.55, 0.58, 0.62, 1.0)
			sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; card.add_child(sp)

		var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = card.size; card.add_child(hit)
		var idx_cap: int = i; var open_cap: bool = is_open; var tm_cap: Dictionary = tips_meta[i]
		hit.pressed.connect(func():
			if open_cap:
				_cur_scene_idx = idx_cap; _view = "DIFF"; _render()
			else:
				_toggle_unopen_tooltip(win, ys[idx_cap], tm_cap)
		)

func _toggle_unopen_tooltip(win: Control, y_pos: float, meta: Dictionary) -> void:
	if is_instance_valid(_tooltip_node):
		var same: bool = (_tooltip_node.get_meta("tag_title", "") == str(meta["title"]))
		_tooltip_node.queue_free(); _tooltip_node = null
		if same: return
	var tip := Control.new(); tip.position = Vector2((640.0 - 401.0) * 0.5, y_pos + 14.0); tip.size = Vector2(401, 277); tip.z_index = 30
	tip.set_meta("tag_title", str(meta["title"]))
	win.add_child(tip); _tooltip_node = tip
	var tt_t: Texture2D = CCL.tex("UIPlay/LimitedBattle/xdz_tooltip.png")
	if tt_t != null:
		var np := NinePatchRect.new(); np.texture = tt_t; np.size = tip.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 20)
		tip.add_child(np)
	SubPanels.make_lb(tip, str(meta["title"]), Vector2(20, 18), Vector2(361, 36), 28, "FFD15F", true)
	SubPanels.make_lb(tip, str(meta["time"]), Vector2(26, 86), Vector2(354, 32), 21, "FFFBF0")
	SubPanels.make_lb(tip, str(meta["ship"]), Vector2(26, 126), Vector2(354, 32), 21, "6DFF66")
	SubPanels.make_lb(tip, "奖励：", Vector2(26, 170), Vector2(354, 30), 22, "FFD15F")
	SubPanels.make_lb(tip, "掉落各类装备零件", Vector2(26, 206), Vector2(354, 32), 22, "FFFBF0")
	var cl := Button.new(); cl.flat = true; cl.focus_mode = Control.FOCUS_NONE; cl.size = tip.size; tip.add_child(cl)
	cl.pressed.connect(func(): if is_instance_valid(_tooltip_node): _tooltip_node.queue_free(); _tooltip_node = null)

# === View 2: 原版 3 档难度页 UILimitedBattle (简单 Lv.18 / 普通 Lv.30 / 困难 Lv.55, 各 5 次/日!) ===
func _render_diff_view(win: Control, sc_cfg: Dictionary) -> void:
	Dialogs._make_btn(win, "idHelp", "", Vector2(556, -62), Vector2(65, 72), "UIPlay/help-big.png", "UIPlay/help-big.png", "UIPlay/help-big.png", "", 20, _open_help_dialog).z_index = 18

	var vb := VBoxContainer.new(); vb.position = Vector2(28, 26); vb.size = Vector2(584, 494)
	vb.add_theme_constant_override("separation", 10); win.add_child(vb)

	var acc_st: Dictionary = _account.call("account_view").get("state", {})
	var cur_lv: int = int(acc_st.get("packet_context", {}).get("m_level", 1))
	var cur_en: int = int(acc_st.get("packet_context", {}).get("m_energy", 0))
	var sid: int = int(sc_cfg["scene_id"])
	var cb_nor: Texture2D = CCL.tex("UICellBack/cellBack_Style1_nor.png")
	var cb_sel: Texture2D = CCL.tex("UICellBack/cellBack_sel_hui.png")
	var pt_t: Texture2D = CCL.tex("UIPlay/prop-ti.png")

	for df in sc_cfg.get("difficulties", []):
		var d_idx: int = int(df["index"])
		var req_lv: int = int(df["level_req"])
		var max_t: int = int(df["times"])
		var en_c: int = int(df["energy"])
		var used_t: int = int(_st.get("used", {}).get("%d_%d" % [sid, d_idx], 0))

		var row := Control.new(); row.custom_minimum_size = Vector2(584, 128); row.size = Vector2(584, 128); vb.add_child(row)
		if cb_nor != null: var bsp := TextureRect.new(); bsp.texture = cb_nor; bsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bsp.size = row.size; bsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(bsp)
		var sel_sp: TextureRect = null
		if cb_sel != null: sel_sp = TextureRect.new(); sel_sp.texture = cb_sel; sel_sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sel_sp.size = row.size; sel_sp.visible = false; sel_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(sel_sp)

		var ic_box := Control.new(); ic_box.position = Vector2(14, 12); ic_box.size = Vector2(104, 104); ic_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(ic_box)
		var bk0 := TextureRect.new(); bk0.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk0.texture = CCL.tex("UIPlay/110x110card.png"); bk0.size = ic_box.size; ic_box.add_child(bk0)
		var xdz_t: Texture2D = CCL.tex("UIIcon/xdzIcon/%s.png" % str(df["icon"]))
		if xdz_t != null:
			var xsp := TextureRect.new(); xsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; xsp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			xsp.texture = xdz_t; xsp.position = Vector2(4, 4); xsp.size = Vector2(96, 96); ic_box.add_child(xsp)

		SubPanels.make_lb(row, str(df["name"]), Vector2(134, 12), Vector2(200, 32), 25, "F0FFFC")
		SubPanels.make_lb(row, "等级:", Vector2(134, 52), Vector2(66, 28), 23, "BDFFF1")
		SubPanels.make_lb(row, str(req_lv), Vector2(198, 52), Vector2(80, 28), 23, "FF5252" if cur_lv < req_lv else "F0FFFC")
		SubPanels.make_lb(row, "燃料:", Vector2(134, 86), Vector2(66, 28), 23, "BDFFF1")
		if pt_t != null: var psp := TextureRect.new(); psp.texture = pt_t; psp.position = Vector2(198, 86); psp.scale = Vector2(0.85, 0.85); row.add_child(psp)
		SubPanels.make_lb(row, str(en_c), Vector2(232, 86), Vector2(80, 28), 23, "F0FFFC")
		SubPanels.make_lb(row, "%d/%d" % [used_t, max_t], Vector2(468, 52), Vector2(96, 30), 25, "FF5252" if used_t >= max_t else "F0FFFC", false, true)

		var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = row.size; row.add_child(hit)
		hit.button_down.connect(func(): if sel_sp != null: sel_sp.visible = true)
		hit.button_up.connect(func(): if sel_sp != null: sel_sp.visible = false)
		var df_cap: Dictionary = df
		hit.pressed.connect(func():
			if cur_lv < req_lv: Dialogs.show_brocast(get_tree().current_scene, "等级不足，不能挑战", "red"); return
			if used_t >= max_t: Dialogs.show_brocast(get_tree().current_scene, "挑战次数已用完!", "red"); return
			if cur_en < en_c: Dialogs.show_energy_not_enough(get_tree().current_scene, _account, func(): _render()); return
			_open_select_form(sc_cfg, df_cap)
		)

	# 底部 k-scale4 两行原版规则说明 (UILimitedBattle.xml:25-44!)
	var desc_box := Control.new(); desc_box.position = Vector2(29, 536); desc_box.size = Vector2(582, 82); win.add_child(desc_box)
	var ks4: Texture2D = CCL.tex("UIPlay/k-scale4.png")
	if ks4 != null:
		var npd := NinePatchRect.new(); npd.texture = ks4; npd.size = desc_box.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: npd.set_patch_margin(s, 14)
		desc_box.add_child(npd)
	SubPanels.make_lb(desc_box, "规则说明:", Vector2(10, 24), Vector2(116, 32), 24, "FFD15F")
	var rtl := RichTextLabel.new(); rtl.bbcode_enabled = true; rtl.scroll_active = false
	rtl.position = Vector2(126, 12); rtl.size = Vector2(444, 62); rtl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tf: Font = CCL.ttf()
	if tf != null: rtl.add_theme_font_override("normal_font", tf)
	rtl.add_theme_font_size_override("normal_font_size", 19); rtl.add_theme_constant_override("line_separation", 4)
	rtl.text = CCL.rich_bbcode(str(sc_cfg.get("desc1", "")) + "\n" + str(sc_cfg.get("desc2", "")))
	desc_box.add_child(rtl)

# === 原版深蓝金属格「队 列」(xiandingzhan1/2 舰种白名单提示 + 开战!) ===
func _open_select_form(sc_cfg: Dictionary, df_cfg: Dictionary) -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 140; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var qbg_t: Texture2D = CCL.tex("UIPlay/DeskTop/otherDi.jpg")
	if qbg_t != null:
		var qbg := TextureRect.new(); qbg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; qbg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		qbg.texture = qbg_t; qbg.size = ov.size; ov.add_child(qbg)

	var ui_ft := Control.new(); ui_ft.position = Vector2(0, 34); ui_ft.size = Vector2(640, 1021); ov.add_child(ui_ft)
	var up_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_up.png")
	if up_t != null: var ups := TextureRect.new(); ups.texture = up_t; ups.position = Vector2(0, 30 - up_t.get_height()); ui_ft.add_child(ups)
	var tbk_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_titile_bk.png")
	if tbk_t != null:
		var tbk := TextureRect.new(); tbk.texture = tbk_t; tbk.position = Vector2(320.0 - tbk_t.get_width() * 0.5, 35.0 - tbk_t.get_height() * 0.5); ui_ft.add_child(tbk)
		var ttl: Label = SubPanels.make_lb(tbk, "队 列", Vector2(0, 6), tbk.size, 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
		ttl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var fm_l: Texture2D = CCL.tex("UIPlay/FormMain/FM_Left.png")
	if fm_l != null: var fl := TextureRect.new(); fl.texture = fm_l; fl.z_index = 111; ui_ft.add_child(fl)
	var ch_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_chilun.png")
	if ch_t != null: var ch := TextureRect.new(); ch.texture = ch_t; ch.position = Vector2(640.0 - ch_t.get_width(), 0); ch.z_index = 111; ui_ft.add_child(ch)
	Dialogs._make_btn(ui_ft, "idClose", "", Vector2(27.5, 1.0), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, _close_sub).z_index = 113

	# 顶部醒目舰种白名单提示条 (对齐 RestrictScene c_desc!)
	SubPanels.make_lb(ui_ft, "限定舰型：" + ("战列舰 / 潜水艇 / 驱逐舰" if int(sc_cfg["scene_id"]) == 10001 else "护卫舰 / 航空母舰 / 巡洋舰"), Vector2(60, 108), Vector2(520, 30), 21, "FFD15F", true).z_index = 120

	var desc := Control.new(); desc.position = Vector2(0, 165.5); desc.size = Vector2(640, 647); desc.z_index = 112; ui_ft.add_child(desc)
	var q: Control = preload("res://scripts/original_brain/original_a11b_selectform_stage91a11b.gd").new()
	if q.call("bind_account", _account, -1):
		q.position = Vector2(0, 50); q.set("_battle", true); desc.add_child(q)
		if _sel_form_idx == 1: q.call("change_form", 1)
		else: q.call("_rebuild_queue")
		q.connect("member_requested", func(_slot: int): _close_sub(); open_form_edit_requested.emit())
		var go_node: Control = q.find_child("idSelectForm", true, false) as Control
		var go_pos: Vector2 = (desc.position + q.position + go_node.position) if go_node != null else Vector2(247.0, 756.0)
		if go_node != null: go_node.visible = false
		var top_go := Dialogs._make_btn(ui_ft, "idTopLimGo", "", go_pos, Vector2(146, 146),
			"UIPlay/SelectForm/btn_kaizhan_nor.png", "UIPlay/SelectForm/btn_kaizhan_sel.png", "UIPlay/SelectForm/btn_kaizhan_nor.png", "", 22, func():
			var f_use: int = int(q.get("_form")) % 2
			_sel_form_idx = f_use
			_close_sub()
			limited_fight_launch_requested.emit(sc_cfg, df_cfg, f_use)
		)
		top_go.z_index = 300

func _open_help_dialog() -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 160; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.55); dim.size = ov.size; ov.add_child(dim)
	var built: Dictionary = CCL.build_layout("UIHelp", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]; ov.add_child(root)
	for cb in root.find_children("idWinClose", "TextureButton", true, false): (cb as TextureButton).pressed.connect(_close_sub)
	for lb in root.find_children("idMainTitle", "Label", true, false): CCL.set_text(lb as Label, "帮    助")
	var dv: Control = ids.get("idDescView") as Control
	if dv != null:
		var sc := ScrollContainer.new(); sc.position = dv.position; sc.size = dv.size
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		dv.get_parent().add_child(sc); dv.visible = false; _help_sc = sc
		var rl := RichTextLabel.new(); rl.bbcode_enabled = true; rl.fit_content = true; rl.scroll_active = false
		rl.custom_minimum_size = Vector2(dv.size.x - 16, 0)
		var tf: Font = CCL.ttf()
		if tf != null: rl.add_theme_font_override("normal_font", tf)
		rl.add_theme_font_size_override("normal_font_size", 24); rl.add_theme_constant_override("line_separation", 10)
		rl.text = _convert_help_rich(str(_cfg.get("help_limited", "")))
		sc.add_child(rl)

func _convert_help_rich(raw: String) -> String:
	var s: String = raw.replace("\t", "")
	var out: String = ""; var stack: Array[bool] = []; var i: int = 0; var n: int = s.length()
	while i < n:
		if s.substr(i, 4) == "</T>":
			if not stack.is_empty() and stack.pop_back(): out += "[/color]"
			i += 4
		elif s.substr(i, 2) == "<T":
			var end_i: int = s.find(">", i)
			if end_i < 0: out += s.substr(i); break
			var tag: String = s.substr(i, end_i - i + 1)
			var ci: int = tag.find("c=\"")
			if ci >= 0 and ci + 9 <= tag.length():
				out += "[color=#" + tag.substr(ci + 3, 6) + "]"; stack.push_back(true)
			else: stack.push_back(false)
			i = end_i + 1
		else:
			out += s[i]; i += 1
	while not stack.is_empty():
		if stack.pop_back(): out += "[/color]"
	return out.strip_edges()

var _help_sc: ScrollContainer = null
var _hdrag_on: bool = false
var _hdrag_y: float = 0.0
var _hdrag_d: float = 0.0

func _input(ev: InputEvent) -> void:
	if not is_visible_in_tree() or not is_instance_valid(_help_sc): return
	var bar: ScrollBar = _help_sc.get_v_scroll_bar()
	var hi: int = maxi(0, int(floor(bar.max_value - bar.page)))
	if hi <= 0: return
	var cur: Vector2 = get_global_mouse_position()
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed and _help_sc.get_global_rect().has_point(cur):
			_help_sc.scroll_vertical = clampi(_help_sc.scroll_vertical - 96, 0, hi); get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed and _help_sc.get_global_rect().has_point(cur):
			_help_sc.scroll_vertical = clampi(_help_sc.scroll_vertical + 96, 0, hi); get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and _help_sc.get_global_rect().has_point(cur): _hdrag_on = true; _hdrag_y = cur.y; _hdrag_d = 0.0
			elif not mb.pressed: _hdrag_on = false
	elif ev is InputEventMouseMotion and _hdrag_on:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): _hdrag_on = false; return
		var dy: float = cur.y - _hdrag_y; _hdrag_y = cur.y; _hdrag_d += absf(dy)
		if _hdrag_d >= 6.0: _help_sc.scroll_vertical = clampi(_help_sc.scroll_vertical - int(round(dy)), 0, hi); get_viewport().set_input_as_handled()
