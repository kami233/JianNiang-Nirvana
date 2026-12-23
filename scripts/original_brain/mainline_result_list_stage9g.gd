extends Control
# Stage 9G-R2: Authentic Sweep Result List (strictly aligned with UIResultList.xml & UIResultList.lua!)
# - Hides all unused UIWinPageBase / mp / bottom ghosts (matches UpdatePage setVisible(false)!)
# - Zero fabricated bottom 「确 定」 button (closes cleanly via native top-left idWinClose 「返 回」!)
# - Smooth vertical wheel & drag scrolling + View_PlayAction slide-in from x=640!

signal closed

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const RewardCat = preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")

var _cat: RefCounted = null
var _rcat: RefCounted = null
var _scroll: ScrollContainer = null
var _drag_on: bool = false
var _drag_y: float = 0.0
var _drag_dist: float = 0.0

func configure(title_name: String, results: Array) -> bool:
	_cat = Catalog.new()
	_rcat = RewardCat.new(); _rcat.call("load_catalog_i")
	name = "NativeModal_ResultList_9G"
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 290
	mouse_filter = Control.MOUSE_FILTER_STOP

	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.52); dim.size = size; dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var built: Dictionary = CCL.build_layout("UIResultList", Vector2(640, 1138))
	if built.is_empty(): return false
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	add_child(ui_n)

	# 严格对齐 UIResultList.lua:UpdatePage -> 隐藏所有原版隐藏的翻页/箭头/底栏/空态节点，彻底消除残影!
	# 隐藏 UIResultList.xml 中偏移到左边缘的无 id k-scale.png 残影竖框
	for np_r in ui_n.find_children("*", "NinePatchRect", true, false):
		var nt_r: Texture2D = (np_r as NinePatchRect).texture
		if nt_r != null and nt_r.resource_path.ends_with("k-scale.png"): (np_r as Control).visible = false
	for hk in ["idView", "idChildView", "idNothing", "idMpLabel", "idBottom", "idBottomBack",
		"idPageSprite", "idCountSprite", "idPrePage", "idNextPage", "idLeftArrow", "idRightArrow"]:
		var hn: Control = ids.get(hk) as Control
		if hn != null: hn.visible = false

	for cb in ui_n.find_children("idWinClose", "TextureButton", true, false):
		(cb as TextureButton).z_index = 40
		(cb as TextureButton).pressed.connect(_close_self)

	var tl: Label = ids.get("idMainTitleLB") as Label
	if tl != null:
		tl.z_index = 35
		tl.clip_text = true; tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; tl.size.x = 360.0; CCL.set_text(tl, title_name)
	var mt: Label = ids.get("idMainTitle") as Label
	if mt != null: mt.visible = false

	# 精准嵌在 UIResultList 内部蓝框 (k-scale 576x767 @ y=258..1024), 留足滚动空间且彻底无底部多余确认键!
	var sc := ScrollContainer.new()
	sc.position = Vector2(38, 258); sc.size = Vector2(564, 764); sc.clip_contents = true; sc.z_index = 30
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(sc); _scroll = sc

	if results.is_empty():
		var nt: Control = ids.get("idNothing") as Control
		if nt != null: nt.visible = true; nt.z_index = 35
	else:
		_populate(sc, results)
	return true

func _populate(sc: ScrollContainer, results: Array) -> void:
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(sc.size.x, 0)
	vb.add_theme_constant_override("separation", 10); vb.mouse_filter = Control.MOUSE_FILTER_PASS
	sc.add_child(vb)

	for idx in range(results.size()):
		var res: Dictionary = results[idx]
		var drops: Array = res.get("drops", [])
		var row_h: float = 250.0 if drops.size() > 5 else 172.0
		var row := Control.new(); row.custom_minimum_size = Vector2(sc.size.x, row_h); row.size = Vector2(sc.size.x, row_h)
		row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)

		var inner := Control.new(); inner.size = Vector2(sc.size.x, row_h); inner.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(inner)

		var bg_t: Texture2D = CCL.tex("UIPlay/di2.png")
		if bg_t != null:
			var np := NinePatchRect.new(); np.texture = bg_t; np.size = Vector2(sc.size.x, row_h - 4)
			for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 18)
			np.mouse_filter = Control.MOUSE_FILTER_IGNORE; inner.add_child(np)

		SubPanels.make_lb(inner, "第 %d 场战斗" % (idx + 1), Vector2(22, 12), Vector2(210, 32), 24, "FFD15F")
		var m_ic: Texture2D = CCL.tex("UIPlay/prop-money.png")
		if m_ic != null:
			var msp := TextureRect.new(); msp.texture = m_ic; msp.position = Vector2(238, 14); msp.mouse_filter = Control.MOUSE_FILTER_IGNORE; inner.add_child(msp)
		SubPanels.make_lb(inner, "+%d" % int(res.get("money", 0)), Vector2(276, 12), Vector2(124, 32), 22, "FFFFFF")
		var e_ic: Texture2D = CCL.tex("UIPlay/prop-exp.png")
		if e_ic != null:
			var esp := TextureRect.new(); esp.texture = e_ic; esp.position = Vector2(404, 14); esp.mouse_filter = Control.MOUSE_FILTER_IGNORE; inner.add_child(esp)
		SubPanels.make_lb(inner, "Exp +%d" % int(res.get("exp", 0)), Vector2(442, 12), Vector2(118, 32), 22, "6DFF66")

		if drops.is_empty():
			SubPanels.make_lb(inner, "本场无额外道具掉落", Vector2(24, 82), Vector2(400, 30), 20, "AAAAAA")
		else:
			for di in range(mini(10, drops.size())):
				var dp: Dictionary = drops[di]
				var dx: float = 24.0 + float(di % 5) * 104.0
				var dy: float = 58.0 + float(di / 5) * 90.0
				_draw_drop_icon(inner, Vector2(dx, dy), 80.0, int(dp.get("id", 0)), int(dp.get("qty", 1)), str(dp.get("kind", "item")))

		# 原版 View_PlayAction: 每场从右侧 x=640 逐条平滑滑入!
		inner.position.x = 580.0; inner.modulate.a = 0.0
		var tw: Tween = inner.create_tween().set_parallel(true)
		tw.tween_interval(idx * 0.08)
		tw.chain().tween_property(inner, "position:x", 0.0, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(inner, "modulate:a", 1.0, 0.20)

func _draw_drop_icon(parent: Node, pos: Vector2, sz: float, iid: int, qty: int, kind_s: String) -> void:
	var box := Control.new(); box.position = pos; box.size = Vector2(sz, sz); box.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(box)
	var s: String = str(iid); var col: String = "blue"; var icon_rel: String = ""
	if kind_s == "fabao" or (s.length() == 9 and s.begins_with("2")):
		var fc: Dictionary = _cat.call("config", "Fabaos", iid) if _cat != null else {}
		icon_rel = "Fabaos/MiniFabaos/%s.png" % str(fc.get("c_icon", s)); col = str(fc.get("color", "blue"))
	elif kind_s == "chip" or (s.length() == 9 and s.begins_with("6")):
		icon_rel = "Cards/head/1%s.png" % s.substr(1); col = "orange" if s[1] == "5" else "purple"
	elif s.length() == 9 and s.begins_with("4"):
		var target_fid: int = int("2" + s.substr(1))
		var fc4: Dictionary = _cat.call("config", "Fabaos", target_fid) if _cat != null else {}
		var fic4: String = str(fc4.get("c_icon", "2" + s.substr(1)))
		icon_rel = "Items/MiniItems/%s.png" % s if CCL.tex("Items/MiniItems/%s.png" % s) != null else ("Fabaos/MiniFabaos/%s.png" % fic4)
		col = str(fc4.get("color", "purple" if s[1] == "4" else ("orange" if s[1] == "5" else "blue")))
	else:
		var info: Dictionary = _rcat.call("lookup_i", iid) if _rcat != null else {}
		if not info.is_empty(): col = str(info.get("color", "blue")); icon_rel = str(info.get("icon", "")).trim_prefix("Res/")
		else: icon_rel = "Items/MiniItems/%d.png" % iid; col = "blue"

	var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = box.size; box.add_child(bk)
	var gd: Texture2D = CCL.tex("UIPlay/bj-%s.png" % col)
	if gd != null: var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(2, 2); s1.size = box.size - Vector2(4, 4); box.add_child(s1)
	var it: Texture2D = CCL.tex(icon_rel)
	if it != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = it; s2.position = Vector2(4, 4); s2.size = box.size - Vector2(8, 8); box.add_child(s2)
	if s.length() == 9 and s.begins_with("6"):
		var sl: Texture2D = CCL.tex("UIPlay/item-soul.png")
		if sl != null: var ss := TextureRect.new(); ss.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ss.texture = sl; ss.size = box.size; box.add_child(ss)
	elif s.length() == 9 and s.begins_with("4") and CCL.tex("Items/MiniItems/%s.png" % s) == null:
		var scr: Texture2D = CCL.tex("UIPlay/item-scroll.png")
		if scr != null: var srs := TextureRect.new(); srs.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; srs.texture = scr; srs.size = box.size; box.add_child(srs)
	var fr: Texture2D = CCL.tex("UIIcon/iconKuang/prop-%s.png" % col)
	if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = box.size; box.add_child(s3)
	SubPanels.make_lb(box, "x%d" % maxi(1, qty), Vector2(0, sz - 22), Vector2(sz - 4, 20), 15, "FFFFFF", false, true, "UIFont/zhujiemiantili20haowei.fnt")

func _input(ev: InputEvent) -> void:
	if not is_visible_in_tree() or not is_instance_valid(_scroll): return
	var hi: int = 0
	var bar: ScrollBar = _scroll.get_v_scroll_bar()
	hi = maxi(0, int(floor(bar.max_value - bar.page)))
	if hi <= 0 and _scroll.get_child_count() > 0:
		var ch0: Control = _scroll.get_child(0) as Control
		if ch0 != null: hi = maxi(0, int(ceil(ch0.size.y - _scroll.size.y)))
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
			elif not mb.pressed:
				if _drag_on and _drag_dist >= 6.0: get_viewport().set_input_as_handled()
				_drag_on = false; _drag_dist = 0.0
	elif ev is InputEventMouseMotion and _drag_on:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): _drag_on = false; return
		var dy: float = cur.y - _drag_y; _drag_y = cur.y; _drag_dist += absf(dy)
		if _drag_dist >= 6.0: _scroll.scroll_vertical = clampi(_scroll.scroll_vertical - int(round(dy)), 0, hi); get_viewport().set_input_as_handled()

func _close_self() -> void:
	closed.emit()
	queue_free()
