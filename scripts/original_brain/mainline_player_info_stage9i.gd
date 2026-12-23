extends Control
# Stage 9I-R3: 100% Source-Aligned UIPlayerInfo live overlay + UIChangeHeadIcon (mm-guide + 4 categories) + UIChangeNickname

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const PROFILE_SAVE: String = "user://jn_player_profile_v1.json"
const GUILD_SAVE: String = "user://jn_stage9f_guild_r2_v1.json"
const PAY_CHANGE_NICKNAME: int = 100

static func load_profile() -> Dictionary:
	if FileAccess.file_exists(PROFILE_SAVE):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PROFILE_SAVE))
		if d is Dictionary:
			if not d.has("head_id"): d["head_id"] = "0"
			return d
	return {"head_id": "0", "nickname": ""}

static func save_profile(d: Dictionary) -> void:
	var f: FileAccess = FileAccess.open(PROFILE_SAVE, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(d)); f.close()

# 圆形玩家头像 (母港顶栏 & 基本信息主肖像使用)
static func current_head_rel() -> String:
	var hid: String = str(load_profile().get("head_id", "0"))
	var rel: String = "Cards/head/head-%s.png" % hid
	if CCL.tex(rel) != null: return rel
	if CCL.tex("Cards/head/0.png") != null: return "Cards/head/0.png"
	return "Cards/head/head-0.png"

# 方形玩家头像 (公会成员/伤害榜/更换头像网格使用，优先方形图无留白，兜底圆形图!)
static func current_square_head_rel() -> String:
	var hid: String = str(load_profile().get("head_id", "0"))
	var sq: String = "Cards/head/%s.png" % hid
	if CCL.tex(sq) != null: return sq
	return current_head_rel()

static func current_nickname(default_name: String) -> String:
	var nn: String = str(load_profile().get("nickname", "")).strip_edges()
	return nn if not nn.is_empty() else default_name

static func read_guild_name() -> String:
	if FileAccess.file_exists(GUILD_SAVE):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(GUILD_SAVE))
		if d is Dictionary and d.get("guild") is Dictionary:
			var gn: String = str(d["guild"].get("name", "")).strip_edges()
			if not gn.is_empty(): return gn
	return "无"

var _account: RefCounted = null
var _popup: Control = null
var _bg_rect: Rect2 = Rect2(28.5, 224.0, 583.0, 589.0)
var _on_updated: Callable = Callable()
var _sub: Control = null
var _scroll: ScrollContainer = null
var _drag_on: bool = false
var _drag_y: float = 0.0
var _drag_dist: float = 0.0
var _cd_lbl: Label = null
var _all_cd_lbl: Label = null
var _cached_energy: int = 100

func attach_to_native_popup(popup: Control, account: RefCounted, bg_rect: Rect2, on_updated: Callable) -> void:
	_popup = popup; _account = account; _bg_rect = bg_rect; _on_updated = on_updated
	name = "PlayerInfoLiveLayer_9I"
	position = Vector2.ZERO; size = Vector2(640, 1138); z_index = 419
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup.add_child(self)
	_fill_live_fields()

func _process(_dt: float) -> void:
	var rem: int = 360 - (int(Time.get_unix_time_from_system()) % 360)
	if is_instance_valid(_cd_lbl):
		if _cached_energy >= 100: _cd_lbl.text = "00:00"
		else: _cd_lbl.text = "%02d:%02d" % [rem / 60, rem % 60]
	if is_instance_valid(_all_cd_lbl):
		if _cached_energy >= 100:
			_all_cd_lbl.text = "(恢复燃料总时间：00:00:00)"
		else:
			var tot: int = maxi(0, (100 - _cached_energy - 1) * 360 + rem)
			var hh: int = tot / 3600
			var mm: int = (tot % 3600) / 60
			var ss: int = tot % 60
			_all_cd_lbl.text = "(恢复燃料总时间：%02d:%02d:%02d)" % [hh, mm, ss]

func _fill_live_fields() -> void:
	for ch in get_children():
		if ch != _sub: ch.queue_free()
	if _account == null: return
	var st: Dictionary = _account.call("account_view").get("state", {})
	var ctx: Dictionary = st.get("packet_context", {})
	var res_d: Dictionary = st.get("resources", {})
	var lv: int = int(ctx.get("m_level", 1))
	var exp_v: int = int(ctx.get("m_exp", 0))
	var exp_max: int = maxi(100, lv * 120)
	var money_v: int = int(res_d.get("m_money", 0))
	var gold_v: int = int(res_d.get("m_gold", 0))
	_cached_energy = int(ctx.get("m_energy", 100))
	var show_name: String = current_nickname(str(ctx.get("m_name", "O10C_TEST")))
	var gname: String = read_guild_name()

	var ox: float = _bg_rect.position.x
	var oy: float = _bg_rect.position.y
	var bh: float = _bg_rect.size.y

	# 严格对齐 UIPlayerInfo.xml 全部字段坐标!
	SubPanels.make_lb(self, show_name, Vector2(ox + 296.0, oy + (bh - 446.0) - 16.0), Vector2(246, 32), 25, "FFFBF0")
	SubPanels.make_lb(self, str(money_v), Vector2(ox + 300.0, oy + (bh - 362.0) - 15.0), Vector2(230, 30), 23, "FFFBF0")
	SubPanels.make_lb(self, str(gold_v), Vector2(ox + 300.0, oy + (bh - 317.0) - 15.0), Vector2(230, 30), 23, "FFFBF0")
	SubPanels.make_lb(self, gname, Vector2(ox + 300.0, oy + (bh - 273.0) - 15.0), Vector2(230, 30), 23, "FFD15F" if gname != "无" else "539188")
	SubPanels.make_lb(self, "Lv.%d" % lv, Vector2(ox + 92.0, oy + (bh - 309.0) - 24.0), Vector2(116, 26), 21, "FFFBF0", true, false, "UIFont/zhujiemiantili20haowei.fnt")

	# 经验条 + 经验值 (UIPlayerInfo.xml:78-85)
	var eb_t: Texture2D = CCL.tex("UIPlay/PlayerInfo/exp_bar.png")
	if eb_t != null:
		var ep := TextureProgressBar.new(); ep.texture_progress = eb_t
		ep.position = Vector2(ox + 320.0 - eb_t.get_width() * 0.5, oy + (bh - 221.0) - eb_t.get_height() * 0.5)
		ep.min_value = 0.0; ep.max_value = float(exp_max); ep.value = float(clampi(exp_v, 0, exp_max))
		ep.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(ep)
	SubPanels.make_lb(self, "%d/%d" % [exp_v, exp_max], Vector2(ox + 245.0, oy + (bh - 190.0) - 15.0), Vector2(240, 30), 24, "FFFBF0")

	# 燃料条 + 下次回复时间 idTimeText (x=175) + (恢复燃料总时间：hh:mm:ss) (x=240) (严格对齐 UIPlayerInfo.xml:131-145!)
	var en_t: Texture2D = CCL.tex("UIPlay/PlayerInfo/energy_bar.png")
	if en_t != null:
		var enp := TextureProgressBar.new(); enp.texture_progress = en_t
		enp.position = Vector2(ox + 320.0 - en_t.get_width() * 0.5, oy + (bh - 158.0) - en_t.get_height() * 0.5)
		enp.min_value = 0.0; enp.max_value = 100.0; enp.value = float(clampi(_cached_energy, 0, 100))
		enp.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(enp)
	_cd_lbl = SubPanels.make_lb(self, "00:00", Vector2(ox + 150.0, oy + (bh - 127.0) - 14.0), Vector2(82, 28), 23, "FFFFFF")
	_all_cd_lbl = SubPanels.make_lb(self, "(恢复燃料总时间：00:00:00)", Vector2(ox + 232.0, oy + (bh - 128.0) - 13.0), Vector2(320, 28), 19, "FFFBF0")

func _close_sub() -> void:
	if is_instance_valid(_sub): _sub.queue_free(); _sub = null
	_scroll = null

# === 100% 复刻原版 UIChangeHeadIcon.xml (顶部看板娘 mm-guide.png + 592x538 kb-scale + 4 分类 title_1.png + 方形头像!) ===
func open_change_head() -> void:
	_close_sub()
	if not is_instance_valid(_popup): return
	var ov := Control.new(); ov.size = Vector2(640, 1138); ov.z_index = 460; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	_popup.add_child(ov); _sub = ov
	var sc_t: Texture2D = CCL.tex("UIPlay/screencover.png")
	if sc_t != null: var dm := NinePatchRect.new(); dm.texture = sc_t; dm.size = ov.size; ov.add_child(dm)
	else: var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.65); dim.size = ov.size; ov.add_child(dim)

	var box := Control.new(); box.position = Vector2(24, 300); box.size = Vector2(592, 538); ov.add_child(box)

	# 原版看板娘趴在弹窗顶上! (UIChangeHeadIcon.xml:19 Res/UIPlay/Guide/mm-guide.png)
	var mm_t: Texture2D = CCL.tex("UIPlay/Guide/mm-guide.png")
	if mm_t != null:
		var mm := TextureRect.new(); mm.texture = mm_t
		mm.position = Vector2(25, -mm_t.get_height() + 56)
		mm.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(mm)

	var kb: Texture2D = CCL.tex("UIPlay/kb-scale.png")
	if kb != null:
		var np := NinePatchRect.new(); np.texture = kb; np.size = box.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 48)
		box.add_child(np)

	# 右上角 X (Pos Top(253, -5), 75x77)
	Dialogs._make_btn(box, "idBack", "", Vector2(516, -26), Vector2(75, 77), "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "", 20, _close_sub)

	var sc := ScrollContainer.new(); sc.position = Vector2(46, 22); sc.size = Vector2(500, 494); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	box.add_child(sc); _scroll = sc

	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(500, 0); vb.add_theme_constant_override("separation", 12)
	vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	var groups: Array = []
	var cat_p: String = "res://legacy_ui/original_brain/HeadIconCatalog.json"
	if FileAccess.file_exists(cat_p):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(cat_p))
		if parsed is Dictionary and parsed.get("groups") is Array: groups = parsed["groups"]

	var cur_h: String = str(load_profile().get("head_id", "0"))
	var t1_tex: Texture2D = CCL.tex("UIPlay/Sociaty/title_1.png")

	for grp in groups:
		var items: Array = grp.get("items", [])
		if items.is_empty(): continue
		# 分类金色标题条 Res/UIPlay/Sociaty/title_1.png (严格对齐原版参考图!)
		var hdr := Control.new(); hdr.custom_minimum_size = Vector2(496, 38); hdr.size = Vector2(496, 38); hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(hdr)
		if t1_tex != null:
			var hsp := TextureRect.new(); hsp.texture = t1_tex; hsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; hsp.size = Vector2(460, 34); hsp.position = Vector2(18, 2); hdr.add_child(hsp)
		SubPanels.make_lb(hdr, str(grp.get("name", "")), Vector2(18, 2), Vector2(460, 34), 22, "FFD15F", true)

		var grid := GridContainer.new(); grid.columns = 4
		grid.add_theme_constant_override("h_separation", 16); grid.add_theme_constant_override("v_separation", 14)
		grid.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(grid)

		for it_d in items:
			var hid: String = str(it_d.get("id", "0"))
			var col_s: String = str(it_d.get("color", "blue"))
			var sq_t: Texture2D = CCL.tex("Cards/head/%s.png" % hid)
			if sq_t == null: sq_t = CCL.tex("Cards/head/head-%s.png" % hid)
			if sq_t == null: continue

			var cell := Control.new(); cell.custom_minimum_size = Vector2(110, 110); cell.size = Vector2(110, 110)
			cell.mouse_filter = Control.MOUSE_FILTER_PASS; grid.add_child(cell)
			var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = cell.size; bk.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(bk)
			var sp := TextureRect.new(); sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			sp.texture = sq_t; sp.position = Vector2(5, 5); sp.size = Vector2(100, 100); sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(sp)
			var fr_t: Texture2D = CCL.tex("UIIcon/iconKuang/prop-%s.png" % col_s)
			if fr_t != null:
				var fr := TextureRect.new(); fr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; fr.texture = fr_t; fr.size = cell.size; fr.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(fr)
			if hid == cur_h:
				var cv: Texture2D = CCL.tex("UIPlay/110x110cover.png")
				if cv != null:
					var csp := TextureRect.new(); csp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; csp.texture = cv; csp.size = cell.size; csp.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(csp)
				SubPanels.make_lb(cell, "使用中", Vector2(4, 80), Vector2(102, 24), 17, "6DFF66", true)

			var btn := Button.new(); btn.flat = true; btn.focus_mode = Control.FOCUS_NONE; btn.size = cell.size
			btn.mouse_filter = Control.MOUSE_FILTER_PASS; cell.add_child(btn)
			btn.pressed.connect(func():
				if _drag_dist >= 8.0: return
				var pr: Dictionary = load_profile(); pr["head_id"] = hid; save_profile(pr)
				_close_sub()
				if _on_updated.is_valid(): _on_updated.call()
				Dialogs.show_brocast(get_tree().current_scene, "更换头像成功！", "green")
			)

# === 100% 复刻原版 UIChangeNickname.xml (确定/取消同为 174x68 btn-1-nor + 原版骰子 randbtn.png!) ===
func open_change_nickname() -> void:
	_close_sub()
	if not is_instance_valid(_popup) or _account == null: return
	var ov := Control.new(); ov.size = Vector2(640, 1138); ov.z_index = 460; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	_popup.add_child(ov); _sub = ov
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.65); dim.size = ov.size; ov.add_child(dim)

	var box := Control.new(); box.position = Vector2(55, 310); box.size = Vector2(530, 370); ov.add_child(box)
	var kb: Texture2D = CCL.tex("UIPlay/kb-scale.png")
	if kb != null:
		var np := NinePatchRect.new(); np.texture = kb; np.size = box.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 48)
		box.add_child(np)
	var bt: Texture2D = CCL.tex("UIPlay/biaotidikuang.png")
	if bt != null: var bsp := TextureRect.new(); bsp.texture = bt; bsp.position = Vector2((530.0 - bt.get_width()) * 0.5, -20); box.add_child(bsp)
	SubPanels.make_lb(box, "更换昵称", Vector2(140, -12), Vector2(250, 38), 28, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	Dialogs._make_btn(box, "idCnClose", "", Vector2(460, -22), Vector2(75, 77), "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "", 20, _close_sub)

	SubPanels.make_lb(box, "提督大人! 花费100 钻石，取一个更霸气的名字吧!~", Vector2(26, 62), Vector2(478, 32), 20, "FFD15F", true)
	var ed := LineEdit.new(); ed.position = Vector2(78, 128); ed.size = Vector2(290, 58); ed.max_length = 10
	ed.placeholder_text = "角色名"
	var st_c: Dictionary = _account.call("account_view").get("state", {})
	var cur_nm: String = current_nickname(str(st_c.get("packet_context", {}).get("m_name", "O10C_TEST")))
	ed.text = cur_nm
	var sb := StyleBoxFlat.new(); sb.bg_color = Color(0.06, 0.14, 0.22, 0.95); sb.border_color = Color(0.28, 0.72, 0.88, 1.0)
	sb.set_border_width_all(2); sb.set_corner_radius_all(6); ed.add_theme_stylebox_override("normal", sb)
	ed.add_theme_font_size_override("font_size", 24); ed.add_theme_color_override("font_color", Color("FFFFFF"))
	box.add_child(ed)

	var rand_names: Array = ["深海铁血提督", "碧海银翼司令", "北洋镇远舰长", "皇家胡德总督", "太平洋星海提督", "晨曦破浪舰魂"]
	var rb_tex: String = "UILogin/randbtn.png" if CCL.tex("UILogin/randbtn.png") != null else "UIPlay/btn-3-nor.png"
	Dialogs._make_btn(box, "idChangeNameBtn", "" if rb_tex.ends_with("randbtn.png") else "随机", Vector2(382, 122), Vector2(72, 72), rb_tex, rb_tex, rb_tex, "", 20, func():
		ed.text = str(rand_names[randi() % rand_names.size()])
	)

	# 严格对齐 UIChangeNickname.xml:94-107 -> 确定与取消同为 174x68 btn-1-nor!
	Dialogs._make_btn(box, "idCancel", "取 消", Vector2(68, 256), Vector2(174, 68), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, _close_sub)
	Dialogs._make_btn(box, "idOk", "确 定", Vector2(288, 256), Vector2(174, 68), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, func():
		var nn: String = ed.text.strip_edges()
		if nn.is_empty(): Dialogs.show_brocast(get_tree().current_scene, "昵称不能为空!", "red"); return
		if nn == cur_nm: Dialogs.show_brocast(get_tree().current_scene, "新昵称与当前相同", "red"); return
		var g_now: int = int(_account.call("account_view").get("state", {}).get("resources", {}).get("m_gold", 0))
		if g_now < PAY_CHANGE_NICKNAME:
			Dialogs.show_brocast(get_tree().current_scene, "钻石不足（需要100钻石）", "red"); return
		var tr_res: Dictionary = _account.call("s9d_trade", {"gold_cost": PAY_CHANGE_NICKNAME})
		if not tr_res.get("published", false):
			Dialogs.show_brocast(get_tree().current_scene, "扣除钻石失败!", "red"); return
		var pr: Dictionary = load_profile(); pr["nickname"] = nn; save_profile(pr)
		_close_sub(); _fill_live_fields()
		if _on_updated.is_valid(): _on_updated.call()
		Dialogs.show_brocast(get_tree().current_scene, "更换昵称成功（消耗100钻石）!", "green")
	)

func _input(ev: InputEvent) -> void:
	if not is_visible_in_tree() or not is_instance_valid(_scroll): return
	var bar: ScrollBar = _scroll.get_v_scroll_bar()
	var hi: int = maxi(0, int(floor(bar.max_value - bar.page)))
	if hi <= 0: return
	var cur: Vector2 = get_global_mouse_position()
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed and _scroll.get_global_rect().has_point(cur):
			_scroll.scroll_vertical = clampi(_scroll.scroll_vertical - 96, 0, hi); get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed and _scroll.get_global_rect().has_point(cur):
			_scroll.scroll_vertical = clampi(_scroll.scroll_vertical + 96, 0, hi); get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and _scroll.get_global_rect().has_point(cur): _drag_on = true; _drag_y = cur.y; _drag_dist = 0.0
			elif not mb.pressed: _drag_on = false
	elif ev is InputEventMouseMotion and _drag_on:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): _drag_on = false; return
		var dy: float = cur.y - _drag_y; _drag_y = cur.y; _drag_dist += absf(dy)
		if _drag_dist >= 6.0: _scroll.scroll_vertical = clampi(_scroll.scroll_vertical - int(round(dy)), 0, hi); get_viewport().set_input_as_handled()
