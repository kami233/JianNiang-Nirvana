extends Control
# Stage 7C authentic subpanels: UISelectRepair, UIQuickRepair, UIFBRepair

signal closed

const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const COLOR_ORDER: Dictionary = {"white": 1, "green": 2, "blue": 3, "purple": 4, "orange": 5}

var _account: RefCounted = null
var _mgr: Node = null
var _mode: String = "" # SELECT | QUICK
var _pref_slot: int = -1
var _quick_slot: int = -1
var _draft: Array[int] = []
var _cards: Array[Dictionary] = []
var _scroll: ScrollContainer = null
var _drag_on: bool = false
var _drag_y: float = 0.0
var _drag_dist: float = 0.0

static func fmt_hms(sec: int) -> String:
	var s: int = maxi(0, sec)
	return "%02d:%02d:%02d" % [s / 3600, (s % 3600) / 60, s % 60]

static func color_hex(col: String) -> String:
	match col:
		"orange": return "FE8A01"
		"purple": return "D97DFF"
		"blue": return "59B8FF"
		"green": return "6DFF66"
		_: return "FFFFFF"

static func make_lb(p: Node, txt: String, pos: Vector2, sz: Vector2, pt: int, hex: String, ctr: bool = false, rgt: bool = false, bm: String = "") -> Label:
	var lb := Label.new()
	lb.text = txt; lb.position = pos; lb.size = sz; lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ctr: lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	elif rgt: lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var f: Font = Dialogs._bm_or_ttf(bm, txt) if not bm.is_empty() else Dialogs._ttf()
	if f != null: lb.add_theme_font_override("font", f)
	lb.add_theme_font_size_override("font_size", pt)
	lb.add_theme_color_override("font_color", Color(hex))
	lb.add_theme_constant_override("outline_size", 2)
	lb.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.92))
	p.add_child(lb)
	return lb

static func draw_card(p: Node, pos: Vector2, sz: float, cfg: Dictionary, show_bg: bool = true) -> void:
	var col: String = str(cfg.get("color", "white"))
	if show_bg:
		var bk: Texture2D = Dialogs._tex("UIPlay/110x110card.png")
		if bk != null:
			var s0 := TextureRect.new(); s0.texture = bk; s0.position = pos; s0.size = Vector2(sz, sz); s0.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s0.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(s0)
	var gd: Texture2D = Dialogs._tex("UIPlay/bj-%s.png" % col)
	if gd != null:
		var s1 := TextureRect.new(); s1.texture = gd; s1.position = pos + Vector2(3, 3); s1.size = Vector2(sz - 6, sz - 6); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(s1)
	var hd: Texture2D = Dialogs._tex("Cards/head/%s.png" % str(cfg.get("c_icon", "")))
	if hd != null:
		var s2 := TextureRect.new(); s2.texture = hd; s2.position = pos + Vector2(4, 4); s2.size = Vector2(sz - 8, sz - 8); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(s2)
	var fr: Texture2D = Dialogs._tex("UIIcon/iconKuang/equie-%s.png" % col)
	if fr != null:
		var s3 := TextureRect.new(); s3.texture = fr; s3.position = pos; s3.size = Vector2(sz, sz); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(s3)

func _clear() -> void:
	_scroll = null; _drag_on = false; _drag_dist = 0.0
	for ch in get_children(): remove_child(ch); ch.queue_free()

func _exit_tree() -> void:
	if is_instance_valid(_mgr) and _mgr.is_connected("maintain_changed", _on_mgr_tick):
		_mgr.disconnect("maintain_changed", _on_mgr_tick)

func _on_mgr_tick() -> void:
	if _mode == "QUICK" and is_visible_in_tree():
		if int(_mgr.main_slots[_quick_slot]["m_card_inst_id"]) == 0:
			closed.emit()
		else:
			_render_quick()

func _input(ev: InputEvent) -> void:
	if _mode != "SELECT" or not is_instance_valid(_scroll) or not is_visible_in_tree(): return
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
			elif not mb.pressed:
				if _drag_on and _drag_dist >= 6.0: get_viewport().set_input_as_handled()
				_drag_on = false; _drag_dist = 0.0
	elif ev is InputEventMouseMotion and _drag_on:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): _drag_on = false; return
		var dy: float = cur.y - _drag_y; _drag_y = cur.y; _drag_dist += absf(dy)
		if _drag_dist >= 6.0:
			_scroll.scroll_vertical = clampi(_scroll.scroll_vertical - int(round(dy)), 0, hi); get_viewport().set_input_as_handled()

# --- 1. UISelectRepair ---
func open_select(account: RefCounted, mgr: Node, preferred_slot: int) -> void:
	_account = account; _mgr = mgr; _mode = "SELECT"; _pref_slot = preferred_slot
	size = Vector2(640, 1055); z_index = 40; mouse_filter = Control.MOUSE_FILTER_STOP
	_draft.clear()
	for w in _mgr.wait_slots:
		if bool(w["m_slot_opened"]) and int(w["m_card_inst_id"]) > 0: _draft.append(int(w["m_card_inst_id"]))
	_cards.clear()
	var u_list: Array[Dictionary] = []; var i_list: Array[Dictionary] = []
	for raw in _account.call("account_view").get("state", {}).get("cards", []):
		var iid: int = int(raw["m_card_inst_id"])
		var mx: int = _mgr.get_card_max_hp(iid); var nw: int = int(raw.get("m_NowHp", mx))
		if nw >= mx or _mgr.is_in_main(iid): continue
		var cfg: Dictionary = _mgr.get_card_cfg(int(raw["m_card_id"]))
		var e: Dictionary = {"iid":iid,"cfg":cfg,"max":mx,"now":nw,"po":maxi(1,int(raw.get("m_NowDamagedState",1))),"col":int(COLOR_ORDER.get(str(cfg.get("color","white")),0)),"star":int(cfg.get("c_star",0)),"lv":int(raw.get("m_level",1)),"use":_mgr.get_card_form_usage(iid)}
		if int(e["use"]) >= 0: u_list.append(e)
		else: i_list.append(e)
	var cmp := func(a: Dictionary, b: Dictionary) -> bool:
		if a["po"] != b["po"]: return a["po"] > b["po"]
		if a["col"] != b["col"]: return a["col"] > b["col"]
		if a["star"] != b["star"]: return a["star"] > b["star"]
		return a["lv"] > b["lv"] if a["lv"] != b["lv"] else a["iid"] < b["iid"]
	u_list.sort_custom(cmp); i_list.sort_custom(cmp)
	for x in u_list: _cards.append(x)
	for x in i_list: _cards.append(x)
	_render_select()

func _render_select() -> void:
	_clear()
	var bg_t: Texture2D = Dialogs._tex("UIPlay/fenjie/fenjieditu.jpg")
	if bg_t != null:
		var bg := TextureRect.new(); bg.texture = bg_t; bg.size = size; bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; add_child(bg)
	var pnl := Control.new(); pnl.position = Vector2(0, 140); pnl.size = Vector2(640, 910); add_child(pnl)
	var mt: Texture2D = Dialogs._tex("UIPlay/beijing-mid.png")
	if mt != null:
		var m := NinePatchRect.new(); m.texture = mt; m.size = pnl.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: m.set_patch_margin(s, 41)
		pnl.add_child(m)
	var tt: Texture2D = Dialogs._tex("UIPlay/beijing-title.png")
	if tt != null:
		var ts := TextureRect.new(); ts.texture = tt; ts.position = Vector2((640.0 - tt.get_width()) * 0.5, -56); pnl.add_child(ts)
	make_lb(pnl, "选择舰娘", Vector2(180, -48), Vector2(280, 48), 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	var dt: Texture2D = Dialogs._tex("UIDec/zs_diaojia.png")
	if dt != null:
		var ds := TextureRect.new(); ds.texture = dt; ds.position = Vector2((640.0 - dt.get_width()) * 0.5, -6); pnl.add_child(ds)
	Dialogs._make_btn(pnl, "idWinClose", "", Vector2(24, -56), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 22, func(): closed.emit())

	var cap: int = _mgr.get_max_selectable_count()
	var sc := ScrollContainer.new(); sc.position = Vector2(0, 20); sc.size = Vector2(640, 676); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER; pnl.add_child(sc); _scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 4); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)
	if _cards.is_empty():
		make_lb(vb, "当前没有受损且空闲的舰娘", Vector2(0, 220), Vector2(640, 60), 24, "FFD15F", true)
	else:
		var c1: Texture2D = Dialogs._tex("UICellBack/cellBack_Style1_nor.png")
		var hp_i: Texture2D = Dialogs._tex("UIPlay/card_hp.png"); var tm_i: Texture2D = Dialogs._tex("UIIcon/icon_time.png")
		var b_u: Texture2D = Dialogs._tex("UIProgress/exp_card_con.png"); var b_p: Texture2D = Dialogs._tex("UIProgress/exp_card_bg.png")
		var ck_k: Texture2D = Dialogs._tex("UIPlay/CardList/check-k.png"); var ck_v: Texture2D = Dialogs._tex("UIPlay/CardList/check.png")
		var st_t: Texture2D = Dialogs._tex("UIPlay/CardList/star-nor.png")
		for it in _cards:
			var iid: int = int(it["iid"]); var cfg: Dictionary = it["cfg"]
			var di: int = _draft.find(iid); var sel: bool = di >= 0; var lk: bool = (not sel) and (_draft.size() >= cap)
			var cell := Control.new(); cell.custom_minimum_size = Vector2(640, 128); cell.size = Vector2(640, 128); cell.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(cell)
			if c1 != null:
				var cb := TextureRect.new(); cb.texture = c1; cb.position = Vector2((640.0 - c1.get_width()) * 0.5, 0); cb.modulate = Color(0.6,0.6,0.6) if lk else Color.WHITE; cb.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(cb)
			draw_card(cell, Vector2(38, 12), 102.0, cfg, true)
			make_lb(cell, str(int(it["lv"])), Vector2(44, 92), Vector2(46, 22), 18, "FFFFFF", false, false, "UIFont/zhujiemiantili20haowei.fnt")
			var _r_cid: int = int(cfg.get("id", int(it.get("card_id", 0))))
			var _r_prof: int = clampi(int(cfg.get("c_profession", int(str(_r_cid).substr(2, 1)) if str(_r_cid).length() >= 3 else 1)), 1, 8)
			var _r_pt: Texture2D = Dialogs._tex("UIIcon/Profession/%d.png" % _r_prof)
			if _r_pt != null:
				var _r_psp := TextureRect.new(); _r_psp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _r_psp.texture = _r_pt
				_r_psp.position = Vector2(114, 16); _r_psp.size = Vector2(24, 24); _r_psp.z_index = 6; cell.add_child(_r_psp)
			var _r_md: int = (_r_cid / 10) % 10
			if _r_md >= 1:
				var _r_mt: Texture2D = Dialogs._tex("UIPlay/Marry/ring_small.png" if _r_md >= 2 else "UIPlay/Marry/flower_small.png")
				if _r_mt != null:
					var _r_msp := TextureRect.new(); _r_msp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _r_msp.texture = _r_mt
					_r_msp.position = Vector2(40, 16); _r_msp.size = Vector2(24, 24); _r_msp.z_index = 6; cell.add_child(_r_msp)
			make_lb(cell, str(cfg.get("name","")), Vector2(154, 14), Vector2(220, 30), 24, color_hex(str(cfg.get("color","white"))))
			if st_t != null:
				for si in range(mini(5, int(it["star"]))):
					var s := TextureRect.new(); s.texture = st_t; s.position = Vector2(390 + si * 22, 18); s.size = Vector2(20, 20); s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; cell.add_child(s)
			# 严格按 UISelectRepairCell.xml 对齐血条图标 / 血条 / 条内血量 / 时间图标 / 倒计时!
			# 严格按 UISelectRepairCell.xml: exp_card_bg (185x4) 在 y=77，血量数字在细条正上方 y=52 (彻底不穿线!)
			if hp_i != null:
				var hi := TextureRect.new(); hi.texture = hp_i; hi.scale = Vector2(0.85, 0.85)
				hi.position = Vector2(166.0 - hp_i.get_width() * 0.425, 72.0 - hp_i.get_height() * 0.425); cell.add_child(hi)
			if b_u != null and b_p != null:
				var pb := TextureProgressBar.new(); pb.texture_under = b_u; pb.texture_progress = b_p
				pb.position = Vector2(190.0, 76.0); pb.min_value = 0; pb.max_value = maxi(1, int(it["max"])); pb.value = int(it["now"]); cell.add_child(pb)
			make_lb(cell, "%d/%d" % [int(it["now"]), int(it["max"])], Vector2(192.0, 50.0), Vector2(190, 24), 20, "F0FFFC")
			if tm_i != null:
				var ti := TextureRect.new(); ti.texture = tm_i; ti.scale = Vector2(0.85, 0.85)
				ti.position = Vector2(166.0 - tm_i.get_width() * 0.425, 102.0 - tm_i.get_height() * 0.425); cell.add_child(ti)
			var tml: Label = make_lb(cell, fmt_hms(_mgr.get_need_repair_seconds(iid)), Vector2(190.0, 88.0), Vector2(200, 28), 24, "F0FFFC")
			tml.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			if ck_k != null:
				var ck := TextureRect.new(); ck.texture = ck_k; ck.position = Vector2(532, 58); ck.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(ck)
				if sel and ck_v != null:
					var cv := TextureRect.new(); cv.texture = ck_v; cv.position = Vector2(4, 4); ck.add_child(cv)
			if sel:
				make_lb(cell, str(di + 1), Vector2(455, 58), Vector2(68, 46), 34, "6DFF66", false, true, "UIFont/qiang45.fnt")
			var tap := Button.new(); tap.flat = true; tap.size = cell.size; tap.focus_mode = Control.FOCUS_NONE; tap.mouse_filter = Control.MOUSE_FILTER_PASS
			tap.pressed.connect(func():
				if _drag_dist >= 6.0: return
				var idx: int = _draft.find(iid)
				if idx >= 0: _draft.remove_at(idx)
				elif _draft.size() < cap: _draft.append(iid)
				_render_select()
			)
			cell.add_child(tap)

	var tr := Control.new(); tr.position = Vector2(28, 706); tr.size = Vector2(584, 190); pnl.add_child(tr)
	var kt: Texture2D = Dialogs._tex("UIPlay/k-scale.png")
	if kt != null:
		var ks := NinePatchRect.new(); ks.texture = kt; ks.size = tr.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: ks.set_patch_margin(s, 20)
		tr.add_child(ks)
	var dtp: Texture2D = Dialogs._tex("UIPlay/CardDesc/di-top_1.png")
	if dtp != null:
		var dp := NinePatchRect.new(); dp.texture = dtp; dp.position = Vector2(10, 10); dp.size = Vector2(564, 118)
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: dp.set_patch_margin(s, 14)
		tr.add_child(dp)
	for pi in range(mini(5, _draft.size())):
		draw_card(tr, Vector2(20 + pi * 110, 18), 100.0, _mgr.get_card_cfg(int(_mgr.get_card_raw(_draft[pi]).get("m_card_id", 0))), true)
	Dialogs._make_btn(tr, "idSelectAll", "全 选", Vector2(126, 138), Vector2(114, 38), "UIPlay/btn-2-nor.png", "UIPlay/btn-2-sel.png", "UIPlay/btn-2-dis.png", "UIFont/25haohan.fnt", 22, func():
		_draft.clear()
		for k in range(mini(cap, _cards.size())): _draft.append(int(_cards[k]["iid"]))
		_render_select()
	)
	Dialogs._make_btn(tr, "idQueren", "确 认", Vector2(344, 138), Vector2(114, 38), "UIPlay/btn-2-nor.png", "UIPlay/btn-2-sel.png", "UIPlay/btn-2-dis.png", "UIFont/25haohan.fnt", 22, func():
		_mgr.assign_selected_ships(_draft, _pref_slot); closed.emit()
	)

# --- 2. UIQuickRepair ---
func open_quick(account: RefCounted, mgr: Node, slot_idx: int) -> void:
	_account = account; _mgr = mgr; _mode = "QUICK"; _quick_slot = slot_idx
	size = Vector2(640, 1138); z_index = 60; mouse_filter = Control.MOUSE_FILTER_STOP
	if not _mgr.is_connected("maintain_changed", _on_mgr_tick):
		_mgr.connect("maintain_changed", _on_mgr_tick)
	_render_quick()

func _render_quick() -> void:
	_clear()
	var sl: Dictionary = _mgr.main_slots[_quick_slot]
	var iid: int = int(sl["m_card_inst_id"])
	if iid <= 0: closed.emit(); return
	var raw: Dictionary = _mgr.get_card_raw(iid); var cfg: Dictionary = _mgr.get_card_cfg(int(raw.get("m_card_id", 0)))
	var st: Dictionary = _account.call("account_view").get("state", {})
	var has_g: int = int(st.get("resources", {}).get("m_gold", 0))
	var has_i: int = int(st.get("resources", {}).get("items", {}).get("501000001", 0))
	var rem: int = maxi(1, int(sl["m_remain_second"])); var need_m: int = int(ceil(float(rem) / 60.0))

	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.82); dim.size = size; add_child(dim)
	var rc := Vector2(320, 440)
	var rw_t: Texture2D = Dialogs._tex("UIPlay/Repair/renwushuxing_cell_bk.png")
	if rw_t != null:
		var rw := TextureRect.new(); rw.texture = rw_t; rw.position = rc - rw_t.get_size() * 0.5; add_child(rw)
	draw_card(self, rc + Vector2(-50, -96), 100.0, cfg, true)
	make_lb(self, str(int(raw.get("m_level", 1))), rc + Vector2(-46, -20), Vector2(46, 22), 18, "FFFFFF", false, false, "UIFont/zhujiemiantili20haowei.fnt")
	make_lb(self, str(cfg.get("name", "")), rc + Vector2(-110, 12), Vector2(220, 30), 24, color_hex(str(cfg.get("color", "orange"))), true)
	var st_t: Texture2D = Dialogs._tex("UIPlay/CardList/star-nor.png")
	if st_t != null:
		var sn: int = mini(5, int(cfg.get("c_star", 0)))
		for si in range(sn):
			var s := TextureRect.new(); s.texture = st_t; s.position = rc + Vector2(-sn * 14 + si * 28, 44); s.size = Vector2(24, 24); s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; add_child(s)
	var tm_t: Texture2D = Dialogs._tex("UIIcon/icon_time.png")
	if tm_t != null:
		var ti := TextureRect.new(); ti.texture = tm_t; ti.position = rc + Vector2(-84, 78); add_child(ti)
	make_lb(self, fmt_hms(rem), rc + Vector2(-44, 76), Vector2(150, 32), 25, "F0FFFC")

	var dj_c := Vector2(162, 690); var dj_t: Texture2D = Dialogs._tex("UIPlay/Repair/daojuxiufu_cell_bk.png")
	if dj_t != null:
		var d := TextureRect.new(); d.texture = dj_t; d.position = dj_c - dj_t.get_size() * 0.5; add_child(d)
	var i_ok: bool = has_i >= need_m
	make_lb(self, "消耗道具: %d" % need_m, dj_c + Vector2(-110, -28), Vector2(220, 28), 20, "6DFF66" if i_ok else "FF3333", true)
	make_lb(self, "(剩余：%d)" % has_i, dj_c + Vector2(-110, 0), Vector2(220, 26), 20, "FFD15F" if i_ok else "FF3333", true)
	var ib := Dialogs._make_btn(self, "idItemRepairBtn", "道具修复", dj_c + Vector2(-87, 36), Vector2(174, 68), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, func():
		var res: Dictionary = _mgr.quick_repair_slot(_quick_slot, 0)
		if res.get("published", false): closed.emit(); Dialogs.show_brocast(get_tree().current_scene, "道具高速修复成功", "green")
	)
	ib.disabled = not i_ok

	var zs_c := Vector2(478, 690); var zs_t: Texture2D = Dialogs._tex("UIPlay/Repair/zuanshixiufu_cell_bk.png")
	if zs_t != null:
		var z := TextureRect.new(); z.texture = zs_t; z.position = zs_c - zs_t.get_size() * 0.5; add_child(z)
	var g_ok: bool = has_g >= need_m
	make_lb(self, "消耗钻石: %d" % need_m, zs_c + Vector2(-110, -28), Vector2(220, 28), 20, "6DFF66" if g_ok else "FF3333", true)
	make_lb(self, "(剩余：%d)" % has_g, zs_c + Vector2(-110, 0), Vector2(220, 26), 20, "FFD15F" if g_ok else "FF3333", true)
	if g_ok:
		Dialogs._make_btn(self, "idZsRepairBtn", "修 复", zs_c + Vector2(-87, 36), Vector2(174, 68), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, func():
			var res: Dictionary = _mgr.quick_repair_slot(_quick_slot, 1)
			if res.get("published", false): closed.emit(); Dialogs.show_brocast(get_tree().current_scene, "高速修复成功", "green")
		)
	else:
		Dialogs._make_btn(self, "idGoChongBtn", "前往充值", zs_c + Vector2(-87, 36), Vector2(174, 68), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, func():
			Dialogs.show_brocast(get_tree().current_scene, "离线单机模式暂不开放充值接口", "red")
		)
	Dialogs._make_btn(self, "idBack", "", Vector2(110, 310), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 22, func(): closed.emit())

# --- 3. UIFBRepair (副本大破拦截弹窗) ---
static func show_fb_repair_popup(host: Node, account: RefCounted, mgr: Node, damaged_ids: Array, on_done: Callable, on_open_dock: Callable) -> Control:
	if host == null or account == null or mgr == null or damaged_ids.is_empty(): return null
	var total_m: int = 0
	for rid in damaged_ids: total_m += maxi(1, int(ceil(float(mgr.get_need_repair_seconds(int(rid))) / 60.0)))
	var st: Dictionary = account.call("account_view").get("state", {})
	var has_g: int = int(st.get("resources", {}).get("m_gold", 0))
	var has_i: int = int(st.get("resources", {}).get("items", {}).get("501000001", 0))

	var root := Control.new(); root.name = "Stage7UIFBRepair"; root.size = Vector2(640, 1138); root.z_index = 910; root.mouse_filter = Control.MOUSE_FILTER_STOP; host.add_child(root)
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.82); dim.size = root.size; root.add_child(dim)
	var dp_t: Texture2D = Dialogs._tex("UIPlay/FBRepair/jianniangdapo.png")
	if dp_t != null:
		var dp := TextureRect.new(); dp.texture = dp_t; dp.position = Vector2((640.0 - dp_t.get_width()) * 0.5, 420.0 - dp_t.get_height() * 0.5); root.add_child(dp)
	make_lb(root, "修复编队中所有", Vector2(120, 482), Vector2(400, 28), 21, "FFD15F", true)
	make_lb(root, "受损舰娘", Vector2(120, 512), Vector2(400, 28), 21, "FFD15F", true)

	var dj_c := Vector2(162, 690); var dj_t: Texture2D = Dialogs._tex("UIPlay/Repair/daojuxiufu_cell_bk.png")
	if dj_t != null:
		var d := TextureRect.new(); d.texture = dj_t; d.position = dj_c - dj_t.get_size() * 0.5; root.add_child(d)
	var i_ok: bool = has_i >= total_m
	make_lb(root, "消耗道具: %d" % total_m, dj_c + Vector2(-115, -28), Vector2(230, 28), 19, "6DFF66" if i_ok else "FF3333", true)
	make_lb(root, "(当前拥有：%d)" % has_i, dj_c + Vector2(-115, 0), Vector2(230, 28), 19, "FFD15F" if i_ok else "FF3333", true)
	if i_ok:
		Dialogs._make_btn(root, "idItemRepairBtn", "一键修复", dj_c + Vector2(-87, 36), Vector2(174, 68), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, func():
			var r: Dictionary = mgr.quick_repair_batch(damaged_ids, 0); root.queue_free()
			if r.get("published", false): Dialogs.show_brocast(host, "舰娘已修复成功！", "green"); if on_done.is_valid(): on_done.call()
		)
	else:
		Dialogs._make_btn(root, "idGoRepair", "前往修复", dj_c + Vector2(-87, 36), Vector2(174, 68), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, func():
			root.queue_free(); if on_open_dock.is_valid(): on_open_dock.call()
		)

	var zs_c := Vector2(478, 690); var zs_t: Texture2D = Dialogs._tex("UIPlay/Repair/zuanshixiufu_cell_bk.png")
	if zs_t != null:
		var z := TextureRect.new(); z.texture = zs_t; z.position = zs_c - zs_t.get_size() * 0.5; root.add_child(z)
	var g_ok: bool = has_g >= total_m
	make_lb(root, "消耗钻石: %d" % total_m, zs_c + Vector2(-115, -28), Vector2(230, 28), 19, "6DFF66" if g_ok else "FF3333", true)
	make_lb(root, "(当前拥有：%d)" % has_g, zs_c + Vector2(-115, 0), Vector2(230, 28), 19, "FFD15F" if g_ok else "FF3333", true)
	if g_ok:
		Dialogs._make_btn(root, "idZsRepairBtn", "一键修复", zs_c + Vector2(-87, 36), Vector2(174, 68), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, func():
			var r: Dictionary = mgr.quick_repair_batch(damaged_ids, 1); root.queue_free()
			if r.get("published", false): Dialogs.show_brocast(host, "舰娘已修复成功！", "green"); if on_done.is_valid(): on_done.call()
		)
	else:
		Dialogs._make_btn(root, "idGoChongBtn", "前往充值", zs_c + Vector2(-87, 36), Vector2(174, 68), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, func():
			root.queue_free(); Dialogs.show_brocast(host, "离线单机模式暂不开放充值接口", "red")
		)
	Dialogs._make_btn(root, "idBack", "", Vector2(110, 310), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 22, func(): root.queue_free())
	return root
