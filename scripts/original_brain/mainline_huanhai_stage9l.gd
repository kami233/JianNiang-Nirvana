extends Control
# Stage 9L: 100% Source-Aligned FBGoldExp + FBActiveList (底栏战斗 → 幻海秘境)
# Matches UIFBGoldExp.xml/.lua + SCFBGoldExp.lua + UIFBActiveList(Cell).xml/.lua + ActivityScenes[2500..2505]!

signal close_requested
signal open_form_edit_requested
signal huanhai_fight_launch_requested(scene_cfg: Dictionary, fight_type: String, form_idx: int)

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const SAVE_PATH: String = "user://jn_stage9l_huanhai_v1.json"

var _account: RefCounted = null
var _cfg: Dictionary = {}
var _st: Dictionary = {}
var _tab: int = 1 # 1=蓝海试炼 (2503..2505), 2=资源争夺 (2500..2502)
var _ui_root: Control = null
var _sub_modal: Control = null
var _sel_form_idx: int = 0

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	var cp: String = "res://legacy_ui/original_brain/HuanHaiConfig.json"
	if FileAccess.file_exists(cp):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(cp))
		if parsed is Dictionary: _cfg = parsed
	_load_state()
	# 原版 SCFBGoldExp.lua:34-43 — 按服务器日(04:00重置语义)奇偶自动选中默认 Tab!
	var td: int = _effective_weekday()
	_tab = 1 if (td % 2 == 1) else 2
	name = "NativePage_HuanHai_9L"
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 220
	mouse_filter = Control.MOUSE_FILTER_STOP
	_render()
	return true

func _effective_weekday() -> int:
	# Godot weekday: 0=Sun, 1=Mon .. 6=Sat -> 原版: 1=Mon .. 7=Sun; hour<4 算前一天!
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	var w: int = int(dt["weekday"])
	if w == 0: w = 7
	if int(dt["hour"]) < 4:
		w = 7 if w == 1 else (w - 1)
	return w

func _effective_reset_day_key() -> String:
	var unix_s: int = int(Time.get_unix_time_from_system()) - 4 * 3600
	var dt: Dictionary = Time.get_date_dict_from_unix_time(unix_s)
	return "%04d-%02d-%02d" % [int(dt["year"]), int(dt["month"]), int(dt["day"])]

func _load_state() -> void:
	var dk: String = _effective_reset_day_key()
	if FileAccess.file_exists(SAVE_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if d is Dictionary and str(d.get("day", "")) == dk:
			_st = d; return
	_st = {"day": dk, "used": {}}
	_save_state()

func _save_state() -> void:
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_st)); f.close()

func on_huanhai_battle_finished(scene_cfg: Dictionary, won: bool) -> void:
	_load_state()
	var sid_k: String = str(int(scene_cfg.get("scene_id", 2503)))
	if won:
		_st["used"][sid_k] = int(_st["used"].get(sid_k, 0)) + 1
		_save_state()
	_tab = 2 if int(scene_cfg.get("scene_id", 2503)) <= 2502 else 1
	_render()

func _is_day_open(day_str: String) -> Dictionary:
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	var hour: int = int(dt["hour"])
	var minute: int = int(dt["minute"])
	var today: int = _effective_weekday()
	var open_days: Array[int] = []
	for p in day_str.split(","):
		if p.strip_edges().is_valid_int(): open_days.append(int(p.strip_edges()))
	if open_days.size() >= 7:
		return {"open": true, "text": "全天开放", "color": "6DFF66"}
	var is_open: bool = open_days.has(today)
	if is_open:
		var rem_h: int = (4 - hour) if hour < 4 else (28 - hour)
		var rem_m: int = 60 - minute
		if rem_m == 60: rem_m = 0
		else: rem_h = maxi(0, rem_h - 1)
		return {"open": true, "text": "%d小时%d分后结束" % [rem_h, rem_m], "color": "6DFF66"}
	var add_d: int = 1
	for d_i in range(1, 8):
		var nxt: int = ((today - 1 + d_i) % 7) + 1
		if open_days.has(nxt): add_d = d_i; break
	return {"open": false, "text": "%d天后开启" % add_d, "color": "FF5252"}

func _close_sub() -> void:
	_help_sc = null
	if is_instance_valid(_sub_modal): remove_child(_sub_modal); _sub_modal.queue_free(); _sub_modal = null

func _render() -> void:
	_close_sub()
	if is_instance_valid(_ui_root): remove_child(_ui_root); _ui_root.queue_free()

	var root := Control.new(); root.size = Vector2(640, 1055); root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root); _ui_root = root

	# 深蓝原版底图 otherDi.jpg
	var bg_t: Texture2D = CCL.tex("UIPlay/DeskTop/otherDi.jpg")
	if bg_t != null:
		var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.texture = bg_t; bg.size = root.size; root.add_child(bg)

	# 居中 640x644 窗口 (严格对齐 UIFBGoldExp.xml:4 Pos LeftBottom 0, 50%-351.5!)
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

	# 顶部返回键 + 双页签「蓝海试炼 / 资源争夺」(tab-nor4 / tab-sel4 + 30haohan.fnt!) + 右上帮助键
	Dialogs._make_btn(win, "idClose", "", Vector2(18, -62), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, func(): close_requested.emit()).z_index = 18
	Dialogs._make_btn(win, "idHelp", "", Vector2(556, -62), Vector2(65, 72), "UIPlay/help-big.png", "UIPlay/help-big.png", "UIPlay/help-big.png", "", 20, _open_help_dialog).z_index = 18

	var tn4: Texture2D = CCL.tex("UIPlay/tab-nor4.png"); var ts4: Texture2D = CCL.tex("UIPlay/tab-sel4.png")
	var tabs_arr: Array = _cfg.get("tabs", [])
	for ti in range(mini(2, tabs_arr.size())):
		var tb_cfg: Dictionary = tabs_arr[ti]
		var tid: int = int(tb_cfg["id"])
		var b_tab := TextureButton.new()
		b_tab.texture_normal = ts4 if _tab == tid else tn4; b_tab.texture_pressed = ts4
		b_tab.ignore_texture_size = true; b_tab.stretch_mode = TextureButton.STRETCH_SCALE
		b_tab.position = Vector2(124.0 + ti * 200.0, -64.0); b_tab.size = Vector2(190, 68); b_tab.z_index = 12
		b_tab.pressed.connect(func(): if _tab != tid: _tab = tid; _render())
		win.add_child(b_tab)
		var lb_t: Label = SubPanels.make_lb(b_tab, str(tb_cfg["name"]), Vector2(0, 4), b_tab.size, 28, "FFFFFF" if _tab == tid else "CCCCCC", true, false, "UIFont/30haohan.fnt")
		lb_t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	var cur_tab_cfg: Dictionary = tabs_arr[0] if _tab == 1 else tabs_arr[1]

	# 3 档难度列表 (UIFBActiveListCell.xml: 640x128, xdz_easy / xdz_normal / xdz_hard!)
	var vb := VBoxContainer.new(); vb.position = Vector2(26, 26); vb.size = Vector2(588, 494)
	vb.add_theme_constant_override("separation", 10); win.add_child(vb)

	var acc_st: Dictionary = _account.call("account_view").get("state", {})
	var cur_lv: int = int(acc_st.get("packet_context", {}).get("m_level", 1))
	var cur_en: int = int(acc_st.get("packet_context", {}).get("m_energy", 0))
	var head_map: Dictionary = {1: "UIPlay/LimitedBattle/xdz_easy.png", 2: "UIPlay/LimitedBattle/xdz_normal.png", 3: "UIPlay/LimitedBattle/xdz_hard.png"}
	var cb_nor: Texture2D = CCL.tex("UICellBack/cellBack_Style1_nor.png")
	var cb_sel: Texture2D = CCL.tex("UICellBack/cellBack_sel_hui.png")
	var pt_t: Texture2D = CCL.tex("UIPlay/prop-ti.png")

	for sc in cur_tab_cfg.get("scenes", []):
		var sid: int = int(sc["scene_id"])
		var req_lv: int = int(sc["level_req"])
		var en_c: int = int(sc["energy"])
		var max_t: int = int(sc["times"])
		var used_t: int = int(_st.get("used", {}).get(str(sid), 0))
		var open_info: Dictionary = _is_day_open(str(sc["day"]))
		var is_open: bool = bool(open_info["open"])

		var row := Control.new(); row.custom_minimum_size = Vector2(588, 128); row.size = Vector2(588, 128); vb.add_child(row)
		if cb_nor != null:
			var bsp := TextureRect.new(); bsp.texture = cb_nor; bsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bsp.size = row.size; bsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(bsp)
		var sel_sp: TextureRect = null
		if cb_sel != null:
			sel_sp = TextureRect.new(); sel_sp.texture = cb_sel; sel_sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sel_sp.size = row.size; sel_sp.visible = false; sel_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(sel_sp)

		# 左侧原版难度图 xdz_easy/normal/hard.png!
		var ic_box := Control.new(); ic_box.position = Vector2(16, 12); ic_box.size = Vector2(104, 104); ic_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(ic_box)
		var bk0 := TextureRect.new(); bk0.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk0.texture = CCL.tex("UIPlay/110x110card.png"); bk0.size = ic_box.size; ic_box.add_child(bk0)
		var hd_t: Texture2D = CCL.tex(str(head_map.get(int(sc["head_idx"]), "UIPlay/LimitedBattle/xdz_easy.png")))
		if hd_t != null:
			var hsp := TextureRect.new(); hsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; hsp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			hsp.texture = hd_t; hsp.position = Vector2(5, 5); hsp.size = Vector2(94, 94); ic_box.add_child(hsp)

		# 标题 (普通/高级/神级) + 等级 + 燃料 + 右上次数 + 右下开放倒计时!
		SubPanels.make_lb(row, str(sc["name"]), Vector2(138, 12), Vector2(200, 32), 25, "F0FFFC")
		SubPanels.make_lb(row, "等级:", Vector2(138, 52), Vector2(66, 28), 23, "BDFFF1")
		SubPanels.make_lb(row, str(req_lv), Vector2(202, 52), Vector2(80, 28), 23, "FF5252" if cur_lv < req_lv else "F0FFFC")
		SubPanels.make_lb(row, "燃料:", Vector2(138, 86), Vector2(66, 28), 23, "BDFFF1")
		if pt_t != null: var psp := TextureRect.new(); psp.texture = pt_t; psp.position = Vector2(202, 86); psp.scale = Vector2(0.85, 0.85); row.add_child(psp)
		SubPanels.make_lb(row, str(en_c), Vector2(236, 86), Vector2(80, 28), 23, "F0FFFC")

		SubPanels.make_lb(row, "%d/%d" % [used_t, max_t], Vector2(460, 12), Vector2(106, 30), 24, "FF5252" if used_t >= max_t else "F0FFFC", false, true)
		SubPanels.make_lb(row, str(open_info["text"]), Vector2(346, 76), Vector2(220, 28), 20, str(open_info["color"]), false, true)

		var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = row.size; row.add_child(hit)
		hit.button_down.connect(func(): if sel_sp != null: sel_sp.visible = true)
		hit.button_up.connect(func(): if sel_sp != null: sel_sp.visible = false)
		var sc_cap: Dictionary = sc
		var ft_cap: String = str(cur_tab_cfg["fight_type"])
		hit.pressed.connect(func():
			if not is_open:
				Dialogs.show_brocast(get_tree().current_scene, "活动尚未开放", "red"); return
			if used_t >= max_t:
				Dialogs.show_brocast(get_tree().current_scene, "今日挑战次数已满", "red"); return
			if cur_lv < req_lv:
				Dialogs.show_brocast(get_tree().current_scene, "等级不足，不能挑战", "red"); return
			if cur_en < en_c:
				Dialogs.show_energy_not_enough(get_tree().current_scene, _account, func(): _render()); return
			_open_select_form(sc_cap, ft_cap)
		)

	# 底部原版说明条 (UIFBActiveList.xml: k-scale.png 582x82!)
	var desc_box := Control.new(); desc_box.position = Vector2(29, 536); desc_box.size = Vector2(582, 82); win.add_child(desc_box)
	var ks4: Texture2D = CCL.tex("UIPlay/k-scale4.png")
	if ks4 == null: ks4 = CCL.tex("UIPlay/k-scale.png")
	if ks4 != null:
		var npd := NinePatchRect.new(); npd.texture = ks4; npd.size = desc_box.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: npd.set_patch_margin(s, 14)
		desc_box.add_child(npd)
	SubPanels.make_lb(desc_box, "说明:", Vector2(12, 24), Vector2(72, 34), 24, "FFE2A5")
	var rtl := RichTextLabel.new(); rtl.bbcode_enabled = true; rtl.scroll_active = false
	rtl.position = Vector2(82, 28); rtl.size = Vector2(488, 44); rtl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tf: Font = CCL.ttf()
	if tf != null: rtl.add_theme_font_override("normal_font", tf)
	rtl.add_theme_font_size_override("normal_font_size", 20)
	rtl.text = CCL.rich_bbcode(str(cur_tab_cfg.get("desc", "")))
	desc_box.add_child(rtl)

# === 原版深蓝金属格「队 列」(UIFormTabs.OpenSelectForm("expfb"|"goldfb")) ===
func _open_select_form(sc_cfg: Dictionary, fight_type: String) -> void:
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
		var top_go := Dialogs._make_btn(ui_ft, "idTopHuanHaiGo", "", go_pos, Vector2(146, 146),
			"UIPlay/SelectForm/btn_kaizhan_nor.png", "UIPlay/SelectForm/btn_kaizhan_sel.png", "UIPlay/SelectForm/btn_kaizhan_nor.png", "", 22, func():
			var f_use: int = int(q.get("_form")) % 2
			_sel_form_idx = f_use
			_close_sub()
			huanhai_fight_launch_requested.emit(sc_cfg, fight_type, f_use)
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
	var tabs_arr: Array = _cfg.get("tabs", [])
	var cur_tab: Dictionary = tabs_arr[0] if _tab == 1 else tabs_arr[1]
	for lb in root.find_children("idMainTitle", "Label", true, false): CCL.set_text(lb as Label, str(cur_tab.get("name", "幻海秘境")))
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
		rl.text = _convert_help_rich(str(cur_tab.get("help", "")))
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
