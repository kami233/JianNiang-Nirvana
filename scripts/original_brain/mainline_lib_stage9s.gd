extends Control
# Stage 9S: 100% Source-Aligned Lib (图鉴: 舰娘 9 类 / 装备 6 类 + RoleAtlas 档案详情)
# Matches UILib.xml/.lua + UILibItemWinNew + UILibItemWinZBNew + CardHandbook art!

signal close_requested

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")

const SHIP_CATS: Array = [
	{"idx": 0, "prof": 0, "png": "UIPlay/CardHandbook/all.png",      "name": "全部"},
	{"idx": 1, "prof": 1, "png": "UIPlay/CardHandbook/zhanlei.png",  "name": "战列"},
	{"idx": 2, "prof": 2, "png": "UIPlay/CardHandbook/huwei.png",    "name": "护卫"},
	{"idx": 3, "prof": 3, "png": "UIPlay/CardHandbook/qianshui.png", "name": "潜水"},
	{"idx": 4, "prof": 4, "png": "UIPlay/CardHandbook/quzhu.png",    "name": "驱逐"},
	{"idx": 5, "prof": 5, "png": "UIPlay/CardHandbook/hangmu.png",   "name": "航母"},
	{"idx": 6, "prof": 6, "png": "UIPlay/CardHandbook/xunyang.png",  "name": "巡洋"},
	{"idx": 7, "prof": 7, "png": "UIPlay/CardHandbook/buji.png",     "name": "补给"},
	{"idx": 8, "prof": 8, "png": "UIPlay/CardHandbook/dijun.png",    "name": "敌军"},
]
const GEAR_CATS: Array = [
	{"idx": 0, "elem": "jp", "png": "UIPlay/CardHandbook/zhuangbei/zhuangbei-jianpao.png",   "name": "舰炮"},
	{"idx": 1, "elem": "fj", "png": "UIPlay/CardHandbook/zhuangbei/zhuangbei-feiji.png",     "name": "飞机"},
	{"idx": 2, "elem": "gr", "png": "UIPlay/CardHandbook/zhuangbei/zhuangbei-ganraodan.png", "name": "干扰弹"},
	{"idx": 3, "elem": "yl", "png": "UIPlay/CardHandbook/zhuangbei/zhuangbei-yulei.png",     "name": "鱼雷"},
	{"idx": 4, "elem": "hd", "png": "UIPlay/CardHandbook/zhuangbei/zhuangbei-hudun.png",     "name": "护盾"},
	{"idx": 5, "elem": "dd", "png": "UIPlay/CardHandbook/zhuangbei/zhuangbei-daodan.png",    "name": "导弹"},
]

var _account: RefCounted = null
var _cat: RefCounted = null
var _cfg: Dictionary = {}
var _tab: int = 1 # 1=舰娘, 2=装备
var _ship_sub: int = 0
var _gear_sub: int = 0
var _ui_root: Control = null
var _sub_modal: Control = null
var _v_scroll: ScrollContainer = null
var _drag_on: bool = false
var _drag_y: float = 0.0
var _drag_dist: float = 0.0
var _h_swipe_on: bool = false
var _h_swipe_x: float = 0.0
var _h_swipe_moved: bool = false

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	_cat = Catalog.new()
	var cp: String = "res://legacy_ui/original_brain/FuncBatch2Config.json"
	if FileAccess.file_exists(cp):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(cp))
		if parsed is Dictionary: _cfg = parsed
	name = "NativePage_Lib_9S"
	position = Vector2.ZERO; size = Vector2(640, 1138); z_index = 385
	mouse_filter = Control.MOUSE_FILTER_STOP
	_render()
	return true

func _owned_card_bases() -> Dictionary:
	var out: Dictionary = {}
	for c in _account.call("account_view").get("state", {}).get("cards", []):
		var cid: int = int(c.get("m_card_id", 0))
		out[cid] = true
		var base: int = cid - ((cid % 1000) / 100) * 100 - ((cid % 100) / 10) * 10
		out[base] = true
	return out

func _owned_fabao_ids() -> Dictionary:
	var out: Dictionary = {}
	var st: Dictionary = _account.call("account_view").get("state", {})
	for f in st.get("fabaos", []):
		var fid: int = int(f.get("m_fabao_id", f.get("id", 0)))
		if fid > 0: out[fid] = true
	return out

func _close_sub() -> void:
	if is_instance_valid(_sub_modal): remove_child(_sub_modal); _sub_modal.queue_free(); _sub_modal = null

func _render() -> void:
	_close_sub()
	if is_instance_valid(_ui_root): remove_child(_ui_root); _ui_root.queue_free()
	_v_scroll = null

	var root := Control.new(); root.size = Vector2(640, 1138); root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root); _ui_root = root

	var bg_t: Texture2D = CCL.tex("UIPlay/CardHandbook/backBG-handbook.png")
	if bg_t == null: bg_t = CCL.tex("UIPlay/DeskTop/otherDi.jpg")
	if bg_t != null: var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = root.size; root.add_child(bg)

	# 顶部原版 FormMain_up + FM_Left + FormMain_chilun + 舰娘/装备双页签 (UILib.xml!)
	var up_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_up.png")
	if up_t != null: var ups := TextureRect.new(); ups.texture = up_t; ups.z_index = 12; root.add_child(ups)
	var fm_l: Texture2D = CCL.tex("UIPlay/FormMain/FM_Left.png")
	if fm_l != null: var fl := TextureRect.new(); fl.texture = fm_l; fl.z_index = 22; root.add_child(fl)
	var ch_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_chilun.png")
	if ch_t != null: var cr := TextureRect.new(); cr.texture = ch_t; cr.position = Vector2(640.0 - ch_t.get_width(), 0); cr.z_index = 22; root.add_child(cr)
	Dialogs._make_btn(root, "idLibClose", "", Vector2(24.5, 4.0), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, func(): close_requested.emit()).z_index = 24

	var kn: Texture2D = CCL.tex("UIPlay/Lib/kuang_nor.png"); var ks: Texture2D = CCL.tex("UIPlay/Lib/kuang_sel.png")
	var jn_t: Texture2D = CCL.tex("UIPlay/CardHandbook/jiangnaing-handbook.png")
	var zb_t: Texture2D = CCL.tex("UIPlay/CardHandbook/zhuangbei-handbook.png")
	for pair in [[1, 132.0, jn_t], [2, 328.0, zb_t]]:
		var tid: int = pair[0]
		var tb := TextureButton.new()
		tb.texture_normal = ks if _tab == tid else kn; tb.texture_pressed = ks
		tb.ignore_texture_size = true; tb.stretch_mode = TextureButton.STRETCH_SCALE
		tb.position = Vector2(pair[1], 14); tb.size = Vector2(182, 58); tb.z_index = 16
		tb.pressed.connect(func(): if _tab != tid: _tab = tid; _render())
		root.add_child(tb)
		if pair[2] != null:
			var sp := TextureRect.new(); sp.texture = pair[2]; sp.position = (tb.size - (pair[2] as Texture2D).get_size()) * 0.5; sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; tb.add_child(sp)

	# 中部 4 列滚动书架 (y=86..896)
	var sc := ScrollContainer.new(); sc.position = Vector2(0, 162); sc.size = Vector2(640, 792); sc.clip_contents = true; sc.z_index = 8
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	root.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 0); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	var owned_cnt: int = 0; var total_cnt: int = 0
	if _tab == 1:
		var owned_c: Dictionary = _owned_card_bases()
		var req_p: int = int(SHIP_CATS[_ship_sub]["prof"])
		var items: Array = []
		for e in _cfg.get("card_lib", []):
			if req_p == 0 or int(e["profession"]) == req_p: items.append(e)
		total_cnt = items.size()
		for e in items:
			if owned_c.has(int(e["id"])): owned_cnt += 1
		var row_bg: Texture2D = CCL.tex("UIPlay/CardHandbook/back-handbook.png")
		var rows_n: int = maxi(4, int(ceil(float(items.size()) / 4.0)))
		for ri in range(rows_n):
			var rnode := Control.new(); rnode.custom_minimum_size = Vector2(640, 236); rnode.size = Vector2(640, 236); rnode.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(rnode)
			if row_bg != null: var rbg := TextureRect.new(); rbg.texture = row_bg; rbg.position = Vector2((640.0 - row_bg.get_width()) * 0.5, 0); rbg.mouse_filter = Control.MOUSE_FILTER_IGNORE; rnode.add_child(rbg)
			for ci in range(4):
				var idx_i: int = ri * 4 + ci
				if idx_i >= items.size(): break
				var it_d: Dictionary = items[idx_i]
				var cid: int = int(it_d["id"])
				if not owned_c.has(cid): continue # 严格按原版 UILibItemWinNew: 未拥有保留空槽!
				var xs: Array[float] = [18.0, 176.0, 334.0, 492.0]
				_draw_lib_ship(rnode, Vector2(xs[ci], 18.0), it_d)
	else:
		var owned_f: Dictionary = _owned_fabao_ids()
		var req_e: String = str(GEAR_CATS[_gear_sub]["elem"])
		var items2: Array = []
		for e in _cfg.get("fabao_lib", []):
			if str(e["elem"]) == req_e: items2.append(e)
		total_cnt = items2.size()
		for e in items2:
			if owned_f.has(int(e["id"])): owned_cnt += 1
		var zbg: Texture2D = CCL.tex("UIPlay/CardHandbook/zhuangbei/zhuangbei-cellBG.png")
		var rows_n2: int = maxi(5, int(ceil(float(items2.size()) / 4.0)))
		for ri in range(rows_n2):
			var rnode := Control.new(); rnode.custom_minimum_size = Vector2(640, 176); rnode.size = Vector2(640, 176); rnode.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(rnode)
			if zbg != null: var rbg := TextureRect.new(); rbg.texture = zbg; rbg.position = Vector2((640.0 - zbg.get_width()) * 0.5, 0); rbg.mouse_filter = Control.MOUSE_FILTER_IGNORE; rnode.add_child(rbg)
			for ci in range(4):
				var idx_i: int = ri * 4 + ci
				if idx_i >= items2.size(): break
				var it_d: Dictionary = items2[idx_i]
				var fid: int = int(it_d["id"])
				if not owned_f.has(fid): continue
				var xs2: Array[float] = [30.0, 188.0, 346.0, 504.0]
				_draw_lib_gear(rnode, Vector2(xs2[ci], 32.0), it_d)

	# 顶部收集进度条浮标
	SubPanels.make_lb(root, "已收集：%d / %d" % [owned_cnt, total_cnt], Vector2(210, 68), Vector2(220, 24), 19, "FFD15F", true).z_index = 25

	# 底部原版 top-handbook.png 全景发光框 + 居中大六角槽轮盘 (对齐贴吧 Row 1 #1, 无底栏/无多余文字!)
	var th_t: Texture2D = CCL.tex("UIPlay/CardHandbook/top-handbook.png")
	if th_t != null:
		var ths := TextureRect.new(); ths.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ths.texture = th_t
		ths.size = Vector2(640, 1138); ths.z_index = 14; ths.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(ths)
	# 严格按 UILib.xml:51-106 + UILib.lua:275: 居中槽 rotation=30° 转正进竖直六角槽 + 原版 Tujian_B_tubiao_A_04 柔和光效 + 7槽对称 + 支持左右滑动!
	var bot := Control.new(); bot.position = Vector2(0, 911.0); bot.size = Vector2(640, 227); bot.z_index = 20; bot.mouse_filter = Control.MOUSE_FILTER_STOP; root.add_child(bot)
	var gl_t: Texture2D = CCL.tex("UIPlay/CardHandbook/lib_glow.png")
	if gl_t != null:
		var gsp := TextureRect.new(); gsp.texture = gl_t; gsp.position = Vector2(320.0 - gl_t.get_width() * 0.5, 78.0 - gl_t.get_height() * 0.5)
		gsp.modulate = Color(0.85, 1.0, 1.0, 0.78); gsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; bot.add_child(gsp)
	var cats: Array = SHIP_CATS if _tab == 1 else GEAR_CATS
	var n_cat: int = cats.size()
	var cur_sub: int = _ship_sub if _tab == 1 else _gear_sub
	var wheel_slots: Array = [
		{"off": -3, "cx": 22.0,  "sc": 0.60, "rot": 0.0,  "a": 0.55},
		{"off": -2, "cx": 105.0, "sc": 0.60, "rot": 0.0,  "a": 0.78},
		{"off": -1, "cx": 200.0, "sc": 0.80, "rot": 0.0,  "a": 0.90},
		{"off":  0, "cx": 320.0, "sc": 1.00, "rot": 30.0, "a": 1.00},
		{"off":  1, "cx": 440.0, "sc": 0.80, "rot": 0.0,  "a": 0.90},
		{"off":  2, "cx": 535.0, "sc": 0.60, "rot": 0.0,  "a": 0.78},
		{"off":  3, "cx": 618.0, "sc": 0.60, "rot": 0.0,  "a": 0.55},
	]
	for ws in wheel_slots:
		var cidx: int = (cur_sub + int(ws["off"]) + n_cat * 4) % n_cat
		var ct: Dictionary = cats[cidx]
		var ct_t: Texture2D = CCL.tex(str(ct["png"]))
		var nat_sz: Vector2 = ct_t.get_size() if ct_t != null else Vector2(100, 100)
		var sc_f: float = float(ws["sc"])
		var cell := Control.new(); cell.size = nat_sz; cell.pivot_offset = nat_sz * 0.5
		cell.position = Vector2(float(ws["cx"]) - nat_sz.x * 0.5, 78.0 - nat_sz.y * 0.5)
		cell.scale = Vector2(sc_f, sc_f); cell.rotation_degrees = float(ws["rot"])
		cell.z_index = 5 if int(ws["off"]) == 0 else (4 - absi(int(ws["off"])))
		bot.add_child(cell)
		if ct_t != null:
			var csp := TextureRect.new(); csp.texture = ct_t; csp.modulate = Color(1, 1, 1, float(ws["a"]))
			csp.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(csp)
		var tap := Button.new(); tap.flat = true; tap.focus_mode = Control.FOCUS_NONE; tap.size = nat_sz; cell.add_child(tap)
		tap.pressed.connect(func():
			if _h_swipe_moved: return
			if _tab == 1: _ship_sub = cidx
			else: _gear_sub = cidx
			_render()
		)

func _draw_lib_ship(parent: Node, pos: Vector2, it_d: Dictionary) -> void:
	var cid: int = int(it_d["id"]); var col: String = str(it_d["color"]); var prof: int = int(it_d["profession"])
	var box := Control.new(); box.position = pos; box.size = Vector2(130, 198); box.mouse_filter = Control.MOUSE_FILTER_PASS; parent.add_child(box)
	var bk_t: Texture2D = CCL.tex("UIQuality/card_backg_%s.png" % col)
	if bk_t != null: var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = bk_t; bk.size = box.size; bk.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(bk)
	var sp_t: Texture2D = CCL.tex("Cards/fight/%d_0.png" % cid)
	if sp_t == null: sp_t = CCL.tex("Cards/head/%d.png" % cid)
	if sp_t != null: var sp := TextureRect.new(); sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; sp.texture = sp_t; sp.position = Vector2(6, 7); sp.size = Vector2(118, 184); sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(sp)
	var fr_t: Texture2D = CCL.tex("UIQuality/colorB-%s.png" % col)
	if fr_t != null: var fr := TextureRect.new(); fr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; fr.texture = fr_t; fr.size = box.size; fr.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(fr)
	var pr_t: Texture2D = CCL.tex("UIIcon/Profession/%d.png" % clampi(prof, 1, 8))
	if pr_t != null: var pr := TextureRect.new(); pr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pr.texture = pr_t; pr.position = Vector2(6, 6); pr.size = Vector2(24, 24); pr.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(pr)
	var st_n: int = 5 if col == "orange" else (4 if col == "purple" else (3 if col == "blue" else (2 if col == "green" else 1)))
	var st_t: Texture2D = CCL.tex("UIPlay/CardList/star-nor.png")
	if st_t != null:
		for si in range(st_n):
			var stsp := TextureRect.new(); stsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; stsp.texture = st_t; stsp.position = Vector2(8, 36 + si * 20); stsp.size = Vector2(18, 18); stsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(stsp)
	var tap := Button.new(); tap.flat = true; tap.focus_mode = Control.FOCUS_NONE; tap.size = box.size; tap.mouse_filter = Control.MOUSE_FILTER_PASS; box.add_child(tap)
	tap.pressed.connect(func(): if _drag_dist < 8.0: _open_role_atlas(cid, true))

func _draw_lib_gear(parent: Node, pos: Vector2, it_d: Dictionary) -> void:
	var fid: int = int(it_d["id"]); var col: String = str(it_d["color"])
	var fc: Dictionary = _cat.call("config", "Fabaos", fid) if _cat != null else {}
	var ic: String = str(fc.get("c_icon", str(fid)))
	var box := Control.new(); box.position = pos; box.size = Vector2(108, 108); box.mouse_filter = Control.MOUSE_FILTER_PASS; parent.add_child(box)
	var gd := CCL.tex("UIPlay/bj-%s.png" % col)
	if gd != null: var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.size = box.size; s1.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(s1)
	var it := CCL.tex("Fabaos/MiniFabaos/%s.png" % ic)
	if it != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = it; s2.position = Vector2(6, 6); s2.size = Vector2(96, 96); s2.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(s2)
	var fr := CCL.tex("UIIcon/iconKuang/prop-%s.png" % col)
	if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = box.size; s3.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(s3)
	var tap := Button.new(); tap.flat = true; tap.focus_mode = Control.FOCUS_NONE; tap.size = box.size; tap.mouse_filter = Control.MOUSE_FILTER_PASS; box.add_child(tap)
	tap.pressed.connect(func(): if _drag_dist < 8.0: _open_role_atlas(fid, false))

func _open_role_atlas(obj_id: int, is_ship: bool) -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 160; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var dm := ColorRect.new(); dm.color = Color(0, 0, 0, 0.72); dm.size = ov.size; ov.add_child(dm)
	var box := Control.new(); box.position = Vector2(36, 130); box.size = Vector2(568, 780); ov.add_child(box)
	var kb := NinePatchRect.new(); kb.texture = CCL.tex("UIPlay/kb-scale.png"); kb.size = box.size
	for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: kb.set_patch_margin(s, 48)
	box.add_child(kb)
	Dialogs._make_btn(box, "idRaCl", "", Vector2(498, -22), Vector2(75, 77), "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "", 20, _close_sub)
	var cfg_d: Dictionary = _cat.call("config", "Cards" if is_ship else "Fabaos", obj_id) if _cat != null else {}
	SubPanels.make_lb(box, str(cfg_d.get("name", "档案 #%d" % obj_id)), Vector2(40, 18), Vector2(488, 38), 28, "FFD15F", true)
	var art_t: Texture2D = CCL.tex("Cards/Alats/%d_0.png" % obj_id) if is_ship else CCL.tex("Fabaos/MiniFabaos/%s.png" % str(cfg_d.get("c_icon", str(obj_id))))
	if art_t != null:
		var asp := TextureRect.new(); asp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; asp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		asp.texture = art_t; asp.position = Vector2(84, 68) if is_ship else Vector2(214, 110); asp.size = Vector2(400, 460) if is_ship else Vector2(140, 140); box.add_child(asp)
	var desc_rt := RichTextLabel.new(); desc_rt.position = Vector2(36, 540 if is_ship else 290); desc_rt.size = Vector2(496, 160); desc_rt.scroll_active = false
	var tf: Font = CCL.ttf()
	if tf != null: desc_rt.add_theme_font_override("normal_font", tf)
	desc_rt.add_theme_font_size_override("normal_font_size", 21); desc_rt.add_theme_color_override("default_color", Color("F0FFFC"))
	desc_rt.text = str(cfg_d.get("c_desc", "已收录进舰队图鉴档案。"))
	box.add_child(desc_rt)
	Dialogs._make_btn(box, "idRaOk", "确 定", Vector2(197, 696), Vector2(174, 64), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, _close_sub)

func _input(ev: InputEvent) -> void:
	if not is_visible_in_tree() or is_instance_valid(_sub_modal): return
	var cur0: Vector2 = get_global_mouse_position()
	# 底部轮盘区 (y>=910) 左右拖拽滑动切换图鉴分类 (严格对齐 UILib.lua idHandBookLayer_OnTouch!)
	if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb0: InputEventMouseButton = ev as InputEventMouseButton
		if mb0.pressed and cur0.y >= 910.0:
			_h_swipe_on = true; _h_swipe_x = cur0.x; _h_swipe_moved = false
		elif not mb0.pressed and _h_swipe_on:
			_h_swipe_on = false
			if _h_swipe_moved: get_viewport().set_input_as_handled()
	elif ev is InputEventMouseMotion and _h_swipe_on:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): _h_swipe_on = false; return
		var dx: float = cur0.x - _h_swipe_x
		if absf(dx) >= 58.0:
			_h_swipe_x = cur0.x; _h_swipe_moved = true
			var cats_s: Array = SHIP_CATS if _tab == 1 else GEAR_CATS
			var step_d: int = -1 if dx > 0.0 else 1
			if _tab == 1: _ship_sub = (_ship_sub + step_d + cats_s.size()) % cats_s.size()
			else: _gear_sub = (_gear_sub + step_d + cats_s.size()) % cats_s.size()
			_render(); get_viewport().set_input_as_handled(); return
	if not is_instance_valid(_v_scroll): return
	var bar: ScrollBar = _v_scroll.get_v_scroll_bar()
	var hi: int = maxi(0, int(floor(bar.max_value - bar.page)))
	if hi <= 0: return
	var cur: Vector2 = get_global_mouse_position()
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed and _v_scroll.get_global_rect().has_point(cur):
			_v_scroll.scroll_vertical = clampi(_v_scroll.scroll_vertical - 110, 0, hi); get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed and _v_scroll.get_global_rect().has_point(cur):
			_v_scroll.scroll_vertical = clampi(_v_scroll.scroll_vertical + 110, 0, hi); get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and _v_scroll.get_global_rect().has_point(cur): _drag_on = true; _drag_y = cur.y; _drag_dist = 0.0
			elif not mb.pressed: _drag_on = false
	elif ev is InputEventMouseMotion and _drag_on:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): _drag_on = false; return
		var dy: float = cur.y - _drag_y; _drag_y = cur.y; _drag_dist += absf(dy)
		if _drag_dist >= 6.0: _v_scroll.scroll_vertical = clampi(_v_scroll.scroll_vertical - int(round(dy)), 0, hi); get_viewport().set_input_as_handled()
