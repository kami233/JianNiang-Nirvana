extends Control
# Stage 7A (Rework #4): 100% authentic UIFBTabs + UIFBList + UIFBExList + UIFBItemList + UISimpleItemBase
# - Strictly follows Bottom-Up progression (newest unlocked chapter/stage at TOP, stitches portrait upward)
# - Whole-row click enters battle (with repair/dapo/level/energy original checks); right button is "扫 荡" (3-star)
# - Zero invented text ("银+/经+" removed); authentic full-star UISimpleItemBase reward bar & claim

signal close_requested
signal open_repair_dock_requested
signal stage_launch_requested(scene_id: int, fight_idx: int, stage_data: Dictionary)

const SCENES_PATH: String = "res://legacy_ui/NormalScenes.json"
const STARS_SAVE_PATH: String = "user://jn_fb_stars_v1.json"
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const RewardCat = preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")

const REWARD_ICON_MAP: Dictionary = {
	1100000050: {"icon": "UIPlay/big-gold.png", "color": "purple"},
	221111001: {"icon": "Fabaos/MiniFabaos/251111001.png", "color": "blue"},
	8007: {"icon": "Items/MiniItems/8007.png", "color": "green"},
	501000001: {"icon": "Items/MiniItems/501000001.png", "color": "blue"},
}

var _scenes: Dictionary = {}
var _account: RefCounted = null
var _repair_mgr: Node = null
var _cat: RefCounted = null
var _rcat: RefCounted = null
var _stars_db: Dictionary = {"stars": {}, "taken": {}}
var _tab: int = 1 # 1=剧情, 2=精英, 3=会战
var _mode: String = "CHAPTERS" # CHAPTERS | STAGES
var _current_scene_id: int = 0
var _body: Control = null
var _active_scroll: ScrollContainer = null
var _drag_active: bool = false
var _drag_last: Vector2 = Vector2.ZERO
var _drag_dist: float = 0.0

static func record_stage_star(scene_id: int, fight_idx0: int, star: int) -> void:
	var db: Dictionary = {"stars": {}, "taken": {}}
	if FileAccess.file_exists(STARS_SAVE_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(STARS_SAVE_PATH))
		if parsed is Dictionary:
			db["stars"] = parsed.get("stars", {})
			db["taken"] = parsed.get("taken", {})
	var k: String = "%d:%d" % [scene_id, fight_idx0]
	db["stars"][k] = maxi(int(db["stars"].get(k, 0)), clampi(star, 0, 3))
	var f: FileAccess = FileAccess.open(STARS_SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(db))
		f.close()

func _load_stars_db() -> void:
	_stars_db = {"stars": {}, "taken": {}}
	if FileAccess.file_exists(STARS_SAVE_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(STARS_SAVE_PATH))
		if parsed is Dictionary:
			_stars_db["stars"] = parsed.get("stars", {})
			_stars_db["taken"] = parsed.get("taken", {})

func _save_stars_db() -> void:
	var f: FileAccess = FileAccess.open(STARS_SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(_stars_db))
		f.close()

func configure(account: RefCounted = null, repair_mgr: Node = null) -> bool:
	if not FileAccess.file_exists(SCENES_PATH): return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SCENES_PATH))
	if not parsed is Dictionary or parsed.is_empty(): return false
	_scenes = parsed; _account = account; _repair_mgr = repair_mgr
	_cat = Catalog.new()
	_rcat = RewardCat.new()
	_rcat.call("load_catalog_i")
	_load_stars_db()
	name = "NativePage_FBTabs_7A"
	position = Vector2(0, 158)
	size = Vector2(640, 898)
	z_index = 140
	mouse_filter = Control.MOUSE_FILTER_PASS
	_render()
	return true

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not is_instance_valid(_active_scroll): return
	var bar: ScrollBar = _active_scroll.get_v_scroll_bar()
	var upper: int = maxi(0, int(floor(bar.max_value - bar.page)))
	if upper <= 0: return
	var cursor: Vector2 = get_global_mouse_position()
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed and _active_scroll.get_global_rect().has_point(cursor):
			_active_scroll.scroll_vertical = clampi(_active_scroll.scroll_vertical - 96, 0, upper)
			get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed and _active_scroll.get_global_rect().has_point(cursor):
			_active_scroll.scroll_vertical = clampi(_active_scroll.scroll_vertical + 96, 0, upper)
			get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and _active_scroll.get_global_rect().has_point(cursor):
				_drag_active = true; _drag_last = cursor; _drag_dist = 0.0
			elif not mb.pressed:
				if _drag_active and _drag_dist >= 6.0: get_viewport().set_input_as_handled()
				_drag_active = false; _drag_dist = 0.0
	elif event is InputEventMouseMotion and _drag_active:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): _drag_active = false; return
		var dy: float = cursor.y - _drag_last.y; _drag_last = cursor; _drag_dist += absf(dy)
		if _drag_dist >= 6.0:
			_active_scroll.scroll_vertical = clampi(_active_scroll.scroll_vertical - int(round(dy)), 0, upper)
			get_viewport().set_input_as_handled()

func _ctx() -> Dictionary:
	return _account.call("account_view").get("state", {}).get("packet_context", {}) if _account != null else {}

func _fb_progress() -> Vector2i:
	var c: Dictionary = _ctx()
	return Vector2i(int(c.get("m_ongoing_copy_map_id", 0)), int(c.get("m_ongoing_fight_idx", 0)))

func _stage_star(cid: int, fi0: int) -> int:
	var prog: Vector2i = _fb_progress()
	var saved: int = int(_stars_db["stars"].get("%d:%d" % [cid, fi0], 0))
	if saved > 0: return saved
	if cid < prog.x or (cid == prog.x and fi0 < prog.y): return 3
	return 0

func _chapter_star(cid: int) -> int:
	var stages: Array[Dictionary] = _chapter_stages(cid)
	if stages.is_empty(): return 0
	var mn: int = 3
	for s in stages:
		mn = mini(mn, _stage_star(cid, int(s["_fight_idx"]) - 1))
	return mn

func _chapter_taken(cid: int) -> bool:
	return bool(_stars_db["taken"].get(str(cid), false))

func _chapter_name(cid: int) -> String:
	var ch: Dictionary = _scenes.get(str(cid), {})
	var nm: String = str(ch.get("c_name", "")).strip_edges()
	return nm if not nm.is_empty() else "第%02d章" % (cid + 1)

func _chapter_short_title(cid: int) -> String:
	var full: String = _chapter_name(cid)
	var sp: int = full.find(" ")
	return full.substr(sp + 1).strip_edges() if sp >= 0 else full

func _chapter_stages(cid: int) -> Array[Dictionary]:
	var ch: Dictionary = _scenes.get(str(cid), {})
	var keys: Array[int] = []
	for raw_k in ch.keys():
		var s: String = str(raw_k)
		if s.is_valid_int() and ch[raw_k] is Dictionary and ch[raw_k].has("c_name"):
			keys.append(int(s))
	keys.sort()
	var out: Array[Dictionary] = []
	for idx in keys:
		var row: Dictionary = ch[str(idx)].duplicate(true)
		row["_fight_idx"] = idx
		out.append(row)
	return out

func _banner_tex(cid: int, slice_idx: int) -> Texture2D:
	var zj: int = (cid - 200 if cid >= 200 else cid) + 1
	var p: String = "UIPlay/FB/BG_Image/zhangjie%d/guanka_%d.png" % [zj, slice_idx]
	var t: Texture2D = Dialogs._tex(p)
	if t != null: return t
	for k in range(11, -1, -1):
		var t2: Texture2D = Dialogs._tex("UIPlay/FB/BG_Image/zhangjie%d/guanka_%d.png" % [zj, k])
		if t2 != null: return t2
	return null

# UISimpleItemBase 原版 110x110 图标组件 (支持 0.7 满星奖励缩放 & 0.3 掉落预览缩放)
func _draw_simple_item(parent: Node, pos: Vector2, scale_f: float, iid: int, qty_val: int, show_qty: bool) -> void:
	var sz: float = 110.0 * scale_f
	var box := Control.new()
	box.position = pos; box.size = Vector2(sz, sz); box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(box)

	var icon_rel: String = ""
	var col: String = "white"
	var disp_qty: int = qty_val

	if iid >= 1300000000:
		icon_rel = "UIPlay/big-fame.png"; col = "purple"; disp_qty = iid - 1300000000
	elif iid >= 1200000000:
		icon_rel = "UIPlay/big-money.png"; col = "purple"; disp_qty = iid - 1200000000
	elif iid >= 1100000000:
		icon_rel = "UIPlay/big-gold.png"; col = "purple"; disp_qty = iid - 1100000000
	elif iid >= 1000000000:
		icon_rel = "UIPlay/big-energy.png"; col = "purple"; disp_qty = iid - 1000000000
	elif REWARD_ICON_MAP.has(iid):
		icon_rel = str(REWARD_ICON_MAP[iid]["icon"]); col = str(REWARD_ICON_MAP[iid]["color"])
	elif _rcat != null and not (_rcat.call("lookup_i", iid) as Dictionary).is_empty():
		var rinfo: Dictionary = _rcat.call("lookup_i", iid)
		icon_rel = str(rinfo.get("icon", "")).trim_prefix("Res/")
		col = str(rinfo.get("color", "blue"))
	else:
		var c_cfg: Dictionary = _cat.call("config", "Cards", iid)
		if not c_cfg.is_empty():
			icon_rel = "Cards/head/%s.png" % str(c_cfg.get("c_icon", str(iid)))
			col = str(c_cfg.get("color", "white"))
		else:
			var f_cfg: Dictionary = _cat.call("config", "Fabaos", iid)
			if not f_cfg.is_empty():
				icon_rel = "Fabaos/MiniFabaos/%s.png" % str(f_cfg.get("c_icon", str(iid)))
				col = str(f_cfg.get("color", "white"))
			else:
				icon_rel = "Items/MiniItems/%d.png" % iid; col = "blue"

	var bk: Texture2D = Dialogs._tex("UIPlay/110x110card.png")
	if bk != null:
		var s0 := TextureRect.new(); s0.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s0.texture = bk; s0.size = box.size; s0.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(s0)
	var gd: Texture2D = Dialogs._tex("UIPlay/bj-%s.png" % col)
	if gd != null:
		var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(2, 2) * scale_f; s1.size = box.size - Vector2(4, 4) * scale_f; s1.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(s1)
	var hd: Texture2D = Dialogs._tex(icon_rel)
	if hd == null: hd = Dialogs._tex("UIPlay/big-gold.png")
	if hd != null:
		var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = hd; s2.position = Vector2(5, 5) * scale_f; s2.size = box.size - Vector2(10, 10) * scale_f; s2.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(s2)
	var fr: Texture2D = Dialogs._tex("UIIcon/iconKuang/prop-%s.png" % col)
	if fr != null:
		var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = box.size; s3.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(s3)
	if show_qty and disp_qty > 1:
		SubPanels.make_lb(box, "x%d" % disp_qty, Vector2(0, sz - 24), Vector2(sz - 4, 22), 16, "FFFFFF", false, true, "UIFont/zhujiemiantili20haowei.fnt")

func _reset_body() -> void:
	_active_scroll = null; _drag_active = false; _drag_dist = 0.0
	if is_instance_valid(_body): remove_child(_body); _body.queue_free()
	_body = Control.new(); _body.size = size; _body.mouse_filter = Control.MOUSE_FILTER_PASS; add_child(_body)

func _render() -> void:
	_load_stars_db()
	_reset_body()

	var panel := Control.new()
	panel.position = Vector2(0, 82); panel.size = Vector2(640, 816); panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_body.add_child(panel)

	var mid_t: Texture2D = Dialogs._tex("UIPlay/beijing-mid.png")
	if mid_t != null:
		var m := NinePatchRect.new(); m.texture = mid_t; m.size = panel.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: m.set_patch_margin(s, 41)
		m.mouse_filter = Control.MOUSE_FILTER_IGNORE; panel.add_child(m)
	var diao: Texture2D = Dialogs._tex("UIDec/zs_diaojia.png")
	if diao != null:
		var ds := TextureRect.new(); ds.texture = diao; ds.position = Vector2((640.0 - diao.get_width()) * 0.5, -10); ds.mouse_filter = Control.MOUSE_FILTER_IGNORE; panel.add_child(ds)

	Dialogs._make_btn(_body, "idClose", "", Vector2(20, 10), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 22, func():
		if _mode == "STAGES": _mode = "CHAPTERS"; _render()
		else: close_requested.emit()
	)

	var lv: int = int(_ctx().get("m_level", 1))
	if _mode == "CHAPTERS":
		var tab_n: Texture2D = Dialogs._tex("UIPlay/tab-nor.png"); var tab_s: Texture2D = Dialogs._tex("UIPlay/tab-sel.png")
		var names: Array[String] = ["剧 情", "精 英", "会 战"]
		for i in range(3):
			var tid: int = i + 1
			var tb := TextureButton.new()
			tb.texture_normal = tab_s if _tab == tid else tab_n; tb.texture_pressed = tab_s
			tb.ignore_texture_size = true; tb.stretch_mode = TextureButton.STRETCH_SCALE
			tb.position = Vector2(124 + i * 160, 14); tb.size = Vector2(148, 68)
			tb.pressed.connect(func():
				if tid == 2 and lv < 17: Dialogs.show_brocast(get_tree().current_scene, "17级开启", "red"); return
				if tid == 3 and lv < 40: Dialogs.show_brocast(get_tree().current_scene, "40级开启", "red"); return
				_tab = tid; _render()
			)
			_body.add_child(tb)
			SubPanels.make_lb(tb, names[i], Vector2.ZERO, tb.size, 32, "FFFFFF" if _tab == tid else "CCCCCC", true, false, "UIFont/35haohan.fnt")
		_fill_chapters(panel)
	else:
		var tbg: Texture2D = Dialogs._tex("UIPlay/beijing-title.png")
		if tbg != null:
			var ts := TextureRect.new(); ts.texture = tbg; ts.position = Vector2((640.0 - tbg.get_width()) * 0.5, 18); ts.mouse_filter = Control.MOUSE_FILTER_IGNORE; _body.add_child(ts)
		SubPanels.make_lb(_body, _chapter_short_title(_current_scene_id), Vector2(140, 22), Vector2(360, 50), 28, "FFFFFF", true)
		var max_sc: int = _fb_progress().x
		if _current_scene_id > 0:
			Dialogs._make_btn(_body, "idTitleLeft", "", Vector2(108, 30), Vector2(36, 36), "UIPlay/FB/arrow-left.png", "UIPlay/FB/arrow-left.png", "UIPlay/FB/arrow-left.png", "", 20, func(): _current_scene_id -= 1; _render())
		if _current_scene_id < max_sc:
			Dialogs._make_btn(_body, "idTitleRight", "", Vector2(496, 30), Vector2(36, 36), "UIPlay/FB/arrow-right.png", "UIPlay/FB/arrow-right.png", "UIPlay/FB/arrow-right.png", "", 20, func(): _current_scene_id += 1; _render())
		_fill_stages(panel)

# --- 章节列表 (UIFBList / UIFBExList): 严格只显示已解锁章节 0.._scene，最新章节在最上方 ---
func _fill_chapters(panel: Control) -> void:
	var prog: Vector2i = _fb_progress()
	if _tab == 2:
		if prog.x <= 0:
			SubPanels.make_lb(panel, "需通关第一章普通副本后开启精英副本", Vector2(40, 280), Vector2(560, 60), 23, "F0E68C", true)
			return
	elif _tab == 3:
		SubPanels.make_lb(panel, "40级且加入公会后开启舰队会战", Vector2(40, 280), Vector2(560, 60), 23, "F0E68C", true)
		return

	var sc := ScrollContainer.new(); sc.position = Vector2(0, 20); sc.size = Vector2(640, panel.size.y - 38); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	panel.add_child(sc); _active_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 4); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	var frame_t: Texture2D = Dialogs._tex("UIPlay/FB/exfb_di.png" if _tab == 2 else "UIPlay/FB/fuben_dikuang.png")
	var info_t: Texture2D = Dialogs._tex("UIPlay/FB/exfb_desc.png" if _tab == 2 else "UIPlay/FB/fuben_xinxikuang.png")
	var sel_t: Texture2D = Dialogs._tex("UICellBack/cellBack_sel_huang.png")
	var star_bg: Texture2D = Dialogs._tex("UIIcon/icon_starBg.png"); var star_on: Texture2D = Dialogs._tex("UIIcon/icon_starCon.png")
	var new_t: Texture2D = Dialogs._tex("UIPlay/FB/new.png"); var new_f: Texture2D = Dialogs._tex("UIPlay/FB/newflash.png")

	var max_unlocked: int = prog.x if _tab == 1 else prog.x - 1
	# Cocos LuaTableView 自底向上：最新章节在最上方 (max_unlocked -> 0)
	for cid in range(max_unlocked, -1, -1):
		var sc_id: int = cid + (200 if _tab == 2 else 0)
		var stages: Array[Dictionary] = _chapter_stages(sc_id)
		if stages.is_empty(): continue
		var cell := Control.new(); cell.custom_minimum_size = Vector2(640, 129); cell.size = Vector2(640, 129); cell.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(cell)

		var bx: float = (640.0 - (frame_t.get_width() if frame_t != null else 579.0)) * 0.5
		var by: float = (129.0 - (frame_t.get_height() if frame_t != null else 121.0)) * 0.5
		if frame_t != null:
			var fr := TextureRect.new(); fr.texture = frame_t; fr.position = Vector2(bx, by); fr.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(fr)
		# 原版 UIFBList.lua:85 SetIconImg(index, #info - 2) 脸部切片 1:1 贴底框左下(1,2)
		var art: Texture2D = _banner_tex(sc_id, maxi(0, stages.size() - 2))
		if art != null:
			var sp := TextureRect.new(); sp.texture = art; sp.expand_mode = TextureRect.EXPAND_KEEP_SIZE; sp.stretch_mode = TextureRect.STRETCH_KEEP
			sp.position = Vector2(bx + 1.0, by + (121.0 - float(art.get_height()) - 2.0)); sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(sp)
		if info_t != null:
			var ib := TextureRect.new(); ib.texture = info_t; ib.position = Vector2(330, 129 - 10 - 70); ib.size = Vector2(260, 70); ib.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ib.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(ib)
		SubPanels.make_lb(cell, _chapter_name(sc_id), Vector2(330, 10), Vector2(265, 34), 25, "FFFFFF")

		var ch_star: int = _chapter_star(sc_id)
		for si in range(3):
			var st_tex: Texture2D = star_on if (si < ch_star and star_on != null) else star_bg
			if st_tex != null:
				var sb := TextureRect.new(); sb.texture = st_tex; sb.position = Vector2(330 + 26 + si * 40, 52); sb.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(sb)
		var req_lv: int = int(stages[0].get("level_req", 1))
		SubPanels.make_lb(cell, "等级需求：", Vector2(355, 86), Vector2(120, 26), 21, "F0E68C")
		SubPanels.make_lb(cell, str(req_lv), Vector2(470, 86), Vector2(80, 26), 21, "FFFFFF")
		if ch_star == 3 and not _chapter_taken(sc_id):
			var pf := SubPanels.make_lb(cell, "可领取", Vector2(512, 84), Vector2(80, 28), 21, "00FF00", true)
			var twp: Tween = pf.create_tween().set_loops(); twp.tween_property(pf, "modulate:a", 0.25, 0.8); twp.tween_property(pf, "modulate:a", 1.0, 0.8)
		if sc_id == prog.x and new_t != null:
			var nw := TextureRect.new(); nw.texture = new_t; nw.position = Vector2(218, -16); nw.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(nw)
			if new_f != null:
				var nf := TextureRect.new(); nf.texture = new_f; nf.position = Vector2.ZERO; nw.add_child(nf)
				var twn: Tween = nf.create_tween().set_loops(); twn.tween_property(nf, "modulate:a", 0.2, 0.5); twn.tween_property(nf, "modulate:a", 1.0, 0.5)

		var hit := TextureButton.new(); hit.position = Vector2(bx, by); hit.size = Vector2(579, 121); hit.ignore_texture_size = true; hit.stretch_mode = TextureButton.STRETCH_SCALE; hit.mouse_filter = Control.MOUSE_FILTER_PASS
		if sel_t != null: hit.texture_pressed = sel_t
		hit.pressed.connect(func():
			if _drag_dist >= 6.0: return
			if req_lv > int(_ctx().get("m_level", 1)):
				Dialogs.show_brocast(get_tree().current_scene, "等级不足，不能挑战", "red"); return
			_current_scene_id = sc_id; _mode = "STAGES"; _render()
		)
		cell.add_child(hit)

# --- 关卡列表 (UIFBItemList): 满星奖励条 + 逐关解锁自底向上拼图 + 整行点进战 + 3星扫荡 ---
func _fill_stages(panel: Control) -> void:
	var ch: Dictionary = _scenes.get(str(_current_scene_id), {})
	var full_t: Texture2D = Dialogs._tex("UIPlay/FB/fullstar-di.png")
	var top_y: float = 20.0
	if full_t != null:
		var fx: float = (640.0 - full_t.get_width()) * 0.5
		var fs := TextureRect.new(); fs.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; fs.texture = full_t; fs.position = Vector2(fx, 18.0); fs.size = Vector2(570.0, 146.0); fs.mouse_filter = Control.MOUSE_FILTER_IGNORE; panel.add_child(fs)
		var rws: Variant = ch.get("rewards", {})
		var rw_list: Array = []
		if rws is Dictionary:
			var rks: Array = rws.keys(); rks.sort_custom(func(a, b): return int(a) < int(b))
			for rk in rks: rw_list.append(rws[rk])
		elif rws is Array: rw_list = rws
		for ri in range(mini(4, rw_list.size())):
			var e: Dictionary = rw_list[ri] if rw_list[ri] is Dictionary else {}
			var iid: int = int(e.get("id", e.get("item_id", 0))); var qty: int = int(e.get("quantity", 1))
			# UIFBItemList.xml: 7%/22%/37%/52% of 570, scale 0.7 (77x77)
			var rx: float = fx + 570.0 * (0.07 + ri * 0.15) - 24.0
			_draw_simple_item(panel, Vector2(rx, 18.0 + 48.0), 0.7, iid, qty, true)

		var ch_star: int = _chapter_star(_current_scene_id)
		var taken: bool = _chapter_taken(_current_scene_id)
		if taken:
			var tk_t: Texture2D = Dialogs._tex("UIPlay/FB/taken.png")
			if tk_t != null:
				var tk := TextureRect.new(); tk.texture = tk_t; tk.position = Vector2(fx + 570.0 - 150.0, 18.0 + 54.0); panel.add_child(tk)
		else:
			var gb := Dialogs._make_btn(panel, "idGetPrize", "领 取", Vector2(fx + 570.0 - 166.0, 18.0 + 56.0), Vector2(154, 60),
				"UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, func(): _claim_chapter_rewards(rw_list))
			gb.disabled = (ch_star < 3)
		top_y = 172.0

	var sc := ScrollContainer.new(); sc.position = Vector2(0, top_y); sc.size = Vector2(640, panel.size.y - top_y - 16); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	panel.add_child(sc); _active_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 2); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	var frame_t: Texture2D = Dialogs._tex("UIPlay/FB/fuben_dikuang.png")
	var info_t: Texture2D = Dialogs._tex("UIPlay/FB/fuben_xinxikuang.png")
	var sel_t: Texture2D = Dialogs._tex("UICellBack/cellBack_sel_huang.png")
	var star_bg: Texture2D = Dialogs._tex("UIIcon/icon_starBg.png"); var star_on: Texture2D = Dialogs._tex("UIIcon/icon_starCon.png")
	var ti_t: Texture2D = Dialogs._tex("UIPlay/prop-ti.png")
	var new_t: Texture2D = Dialogs._tex("UIPlay/FB/new.png"); var new_f: Texture2D = Dialogs._tex("UIPlay/FB/newflash.png")

	var prog: Vector2i = _fb_progress()
	var all_stages: Array[Dictionary] = _chapter_stages(_current_scene_id)
	# 严格对齐 UIFBItemList.lua:27-35: 当前章仅显示 0..min(#info-1, _fight)，通关旧章显示全部
	var visible_count: int = all_stages.size() if _current_scene_id < prog.x else mini(all_stages.size(), prog.y + 1)

	# 自底向上倒序渲染：最新解锁关(guanka_K)在最顶，往下依次递减到 1-1(guanka_0)，拼出无缝完整立绘！
	for fi0 in range(visible_count - 1, -1, -1):
		var st: Dictionary = all_stages[fi0]
		var fidx: int = int(st["_fight_idx"])
		var cell := Control.new(); cell.custom_minimum_size = Vector2(640, 129); cell.size = Vector2(640, 129); cell.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(cell)

		var bx: float = (640.0 - (frame_t.get_width() if frame_t != null else 579.0)) * 0.5
		var by: float = (129.0 - (frame_t.get_height() if frame_t != null else 121.0)) * 0.5
		if frame_t != null:
			var fr := TextureRect.new(); fr.texture = frame_t; fr.position = Vector2(bx, by); fr.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(fr)
		var art: Texture2D = _banner_tex(_current_scene_id, fi0)
		if art != null:
			var sp := TextureRect.new(); sp.texture = art; sp.expand_mode = TextureRect.EXPAND_KEEP_SIZE; sp.stretch_mode = TextureRect.STRETCH_KEEP
			sp.position = Vector2(bx + 1.0, by + (121.0 - float(art.get_height()) - 2.0)); sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(sp)

		# 暗色信息框 idConterLabel (170x70, LeftBottom(300, 15))
		if info_t != null:
			var ib := TextureRect.new(); ib.texture = info_t; ib.position = Vector2(300, 129 - 15 - 70); ib.size = Vector2(170, 70); ib.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ib.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(ib)

		# 原版关卡名 (无自造前缀/杂字)
		var name_col: String = str(st.get("c_name_color", "D9D9D9"))
		if name_col.length() != 6 or not name_col.is_valid_hex_number(false): name_col = "D9D9D9"
		SubPanels.make_lb(cell, str(st.get("c_name", "")), Vector2(300, 10), Vector2(190, 32), 25, name_col)

		# 右上 3 颗星 (UIFBItemListCell.xml:59-83)
		var s_star: int = _stage_star(_current_scene_id, fi0)
		for si in range(3):
			var stt: Texture2D = star_on if (si < s_star and star_on != null) else star_bg
			if stt != null:
				var sb := TextureRect.new(); sb.texture = stt; sb.position = Vector2(486 + si * 34, 12); sb.size = Vector2(30, 30); sb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sb.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(sb)

		# 燃料图标 + 数值 (UIFBItemListCell.xml:90-98)
		var en_cost: int = int(st.get("energy", 6))
		if ti_t != null:
			var ti := TextureRect.new(); ti.texture = ti_t; ti.position = Vector2(312, 49); ti.size = Vector2(22, 22); ti.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ti.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(ti)
		SubPanels.make_lb(cell, str(en_cost), Vector2(342, 47), Vector2(70, 26), 22, "FFFFFF")

		# 4 个 0.3 缩放 UISimpleItemBase 掉落预览 (UIFBItemListCell.xml:104-121)
		var drops_s: String = str(st.get("c_drops", "")).strip_edges()
		if not drops_s.is_empty():
			var d_i: int = 0
			for part in drops_s.split(","):
				var dp: String = part.strip_edges()
				if dp.is_valid_int() and int(dp) > 0 and d_i < 4:
					_draw_simple_item(cell, Vector2(308 + d_i * 39, 76), 0.3, int(dp), 1, false)
					d_i += 1

		if _current_scene_id == prog.x and fi0 == prog.y and new_t != null:
			var nw := TextureRect.new(); nw.texture = new_t; nw.position = Vector2(218, -16); nw.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(nw)
			if new_f != null:
				var nf := TextureRect.new(); nf.texture = new_f; nw.add_child(nf)
				var twn: Tween = nf.create_tween().set_loops(); twn.tween_property(nf, "modulate:a", 0.2, 0.5); twn.tween_property(nf, "modulate:a", 1.0, 0.5)

		# 整行点击进入战斗 (原版 UIFBItemList.lua:Item_Touch)
		var st_copy: Dictionary = st.duplicate(true)
		var sc_cap: int = _current_scene_id
		var hit := TextureButton.new(); hit.position = Vector2(bx, by); hit.size = Vector2(579, 121); hit.ignore_texture_size = true; hit.stretch_mode = TextureButton.STRETCH_SCALE; hit.mouse_filter = Control.MOUSE_FILTER_PASS
		if sel_t != null: hit.texture_pressed = sel_t
		hit.pressed.connect(func():
			if _drag_dist >= 6.0: return
			_try_enter_stage(sc_cap, fidx, st_copy)
		)
		cell.add_child(hit)

		# 右侧「扫 荡」按钮 (UIFBItemListCell.xml:206-212: 仅3星开启!)
		var sweep_btn := Dialogs._make_btn(cell, "idFight", "扫 荡", Vector2(482, 66), Vector2(114, 38),
			"UIPlay/btn-2-nor.png", "UIPlay/btn-2-nor.png", "UIPlay/btn-2-dis.png", "UIFont/25haohan.fnt", 21, func():
			if _drag_dist >= 6.0: return
			_try_sweep_stage(sc_cap, fidx, st_copy)
		)
		sweep_btn.mouse_filter = Control.MOUSE_FILTER_PASS
		sweep_btn.disabled = (s_star < 3)

	# 底部章节引言 c_desc (对齐 UIFBItemList.lua:231 index==1)
	var desc_txt: String = str(ch.get("c_desc", "")).strip_edges()
	if not desc_txt.is_empty():
		var dbox := Control.new(); dbox.custom_minimum_size = Vector2(640, 120); dbox.size = Vector2(640, 120); vb.add_child(dbox)
		var dlb := SubPanels.make_lb(dbox, "        " + desc_txt, Vector2(44, 10), Vector2(552, 110), 21, "FECD93", false)
		dlb.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY

func _try_enter_stage(sc_id: int, fidx: int, st: Dictionary) -> void:
	var host: Node = get_tree().current_scene
	var state: Dictionary = _account.call("account_view").get("state", {})
	var ctx: Dictionary = state.get("packet_context", {})
	var cards_map: Dictionary = {}
	for c in state.get("cards", []): cards_map[int(c["m_card_inst_id"])] = c

	# 1) 检查上阵编队是否有在修 / 大破 (UIFBItemList.lua:305-326)
	var form0: Array = state.get("forms", [{}])[0].get("m_slots", [])
	if form0.is_empty():
		Dialogs.show_brocast(host, "当前阵型中没有舰娘", "red"); return

	var has_dapo: bool = false
	var damaged_ids: Array = []
	for sl in form0:
		var iid: int = int(sl["m_card_inst_id"])
		if _repair_mgr != null and _repair_mgr.call("is_repairing_or_waiting", iid):
			Dialogs.show_brocast(host, "舰娘正在修复，无法操作！", "red"); return
		var raw: Dictionary = cards_map.get(iid, {})
		if not raw.is_empty():
			var mx: int = _repair_mgr.call("get_card_max_hp", iid) if _repair_mgr != null else int(raw.get("m_NowMaxHp", 1))
			if int(raw.get("m_NowHp", mx)) < mx: damaged_ids.append(iid)
			if int(raw.get("m_NowDamagedState", 0)) >= 3: has_dapo = true

	if has_dapo:
		var vip: int = Dialogs.vip_level_from_charged(int(ctx.get("m_total_gold_charged", 0)))
		if _repair_mgr != null and vip >= 3 and bool(_repair_mgr.get("tong_dao_enabled")) and not damaged_ids.is_empty():
			SubPanels.show_fb_repair_popup(host, _account, _repair_mgr, damaged_ids,
				func(): _try_enter_stage(sc_id, fidx, st),
				func(): close_requested.emit(); open_repair_dock_requested.emit())
			return
		Dialogs.show_brocast(host, "舰娘大破，需要修复！", "red"); return

	# 2) 等级与燃料检查 (SCPlay.ReadyForPVC)
	var lv_req: int = int(st.get("level_req", 1))
	if lv_req > int(ctx.get("m_level", 1)):
		Dialogs.show_comfirm(host, "等级不足,暂时不能挑战。", Callable(), Callable(), 1, "确 定", "", "提 示"); return
	var need_e: int = int(st.get("energy", 6))
	if int(ctx.get("m_energy", 0)) < need_e:
		Dialogs.show_energy_not_enough(host, _account, func(): _render()); return

	print("STAGE7B_SORTIE_CLICKED scene=%d fight=%d name=%s energy=%d" % [sc_id, fidx, str(st.get("c_name", "")), need_e])
	stage_launch_requested.emit(sc_id, fidx, st)

func _try_sweep_stage(sc_id: int, fidx: int, st: Dictionary) -> void:
	var host: Node = get_tree().current_scene
	if _stage_star(sc_id, fidx - 1) < 3:
		Dialogs.show_brocast(host, "没有达到3星，不能扫荡", "red"); return
	var need_e: int = int(st.get("energy", 6))
	var cur_e: int = int(_ctx().get("m_energy", 0))
	if cur_e < need_e:
		Dialogs.show_energy_not_enough(host, _account, func(): _render()); return
	var times: int = clampi(cur_e / maxi(1, need_e), 1, 5)
	var txt: String = "#FFFFFF本次扫荡需战斗#00FF00%d场#FFFFFF，花费    #00FF00%d 燃料#FFFFFF，是否扫荡？" % [times, times * need_e]
	Dialogs.show_comfirm(host, txt, func():
		var raw_drops: PackedStringArray = str(st.get("c_drops", "")).split(",")
		var drop_pool: Array[int] = []
		for ds in raw_drops:
			var dss: String = ds.strip_edges()
			if dss.is_valid_int() and int(dss) > 0: drop_pool.append(int(dss))
		var rng_sw := RandomNumberGenerator.new(); rng_sw.randomize()
		var per_battle: Array = []
		var agg_items: Dictionary = {}; var agg_chips: Dictionary = {}; var agg_fabaos: Array = []
		var per_m: int = int(st.get("money", 345)); var per_e: int = int(st.get("exp", 24))
		for _bi in range(times):
			var b_drops: Array = []
			if not drop_pool.is_empty():
				var n_pick: int = clampi(rng_sw.randi_range(1, mini(3, drop_pool.size())), 1, 3)
				for _pi in range(n_pick):
					var did: int = drop_pool[rng_sw.randi() % drop_pool.size()]
					var d_s: String = str(did)
					if d_s.length() == 9 and d_s.begins_with("6"):
						agg_chips[d_s] = int(agg_chips.get(d_s, 0)) + 1
						b_drops.append({"id": did, "qty": 1, "kind": "chip"})
					elif d_s.length() == 9 and d_s.begins_with("2"):
						agg_fabaos.append(did)
						b_drops.append({"id": did, "qty": 1, "kind": "fabao"})
					else:
						agg_items[d_s] = int(agg_items.get(d_s, 0)) + 1
						b_drops.append({"id": did, "qty": 1, "kind": "item"})
			per_battle.append({"money": per_m, "exp": per_e, "drops": b_drops})
		var sw_payload: Dictionary = {
			"sweep_count": times, "scene_id": sc_id, "fight_idx0": fidx - 1, "stage_count": _chapter_stages(sc_id).size(), "win": true,
			"energy_cost": times * need_e, "money_gain": per_m * times, "exp_gain": per_e * times, "hp_updates": {},
		}
		if not agg_items.is_empty(): sw_payload["drop_items"] = agg_items
		if not agg_chips.is_empty(): sw_payload["drop_chips"] = agg_chips
		if not agg_fabaos.is_empty(): sw_payload["drop_fabaos"] = agg_fabaos
		var res: Dictionary = _account.call("s7_settle_battle", sw_payload)
		if res.get("published", false):
			var rl_pop: Control = preload("res://scripts/original_brain/mainline_result_list_stage9g.gd").new()
			if rl_pop.call("configure", str(st.get("c_name", "副本关卡")), per_battle):
				host.add_child(rl_pop)
			else:
				rl_pop.free()
				Dialogs.show_brocast(host, "扫荡 %d 次完成！银两+%d 经验+%d" % [times, per_m * times, per_e * times], "green")
			_render()
		else:
			Dialogs.show_brocast(host, "扫荡失败: " + str(res.get("reason", "")), "red")
	, Callable(), 500, "确 定", "取 消", "提 示")

func _claim_chapter_rewards(rw_list: Array) -> void:
	var add_g: int = 0; var add_m: int = 0; var add_i: Dictionary = {}
	for ri in range(mini(4, rw_list.size())):
		var e: Dictionary = rw_list[ri] if rw_list[ri] is Dictionary else {}
		var iid: int = int(e.get("id", e.get("item_id", 0))); var qty: int = int(e.get("quantity", 1))
		if iid >= 1200000000 and iid < 1300000000: add_m += iid - 1200000000
		elif iid >= 1100000000 and iid < 1200000000: add_g += iid - 1100000000
		elif iid in [8007, 501000001, 7011, 8001]: add_i[str(iid)] = int(add_i.get(str(iid), 0)) + qty
	var res: Dictionary = _account.call("s7_claim_fullstar", _current_scene_id, add_g, add_m, add_i)
	if res.get("published", false):
		_stars_db["taken"][str(_current_scene_id)] = true
		_save_stars_db()
		Dialogs.show_brocast(get_tree().current_scene, "领取奖励成功", "green")
		_render()
	else:
		Dialogs.show_brocast(get_tree().current_scene, "领取失败: %s" % str(res.get("reason", "")), "red")
