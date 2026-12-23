extends Control
# Stage 9R: 100% Source-Aligned FriendTabs (好友 + 查找 + FriendDesc)
# Matches UIFriendTabs.xml/.lua + UIFriendList(Cell).xml/.lua + UIFriendDesc.xml/.lua!

signal close_requested

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const SAVE_PATH: String = "user://jn_stage9r_friends_v1.json"

var _account: RefCounted = null
var _st: Dictionary = {}
var _tab: int = 1 # 1=好友, 2=查找
var _search_kw: String = ""
var _ui_root: Control = null
var _sub_modal: Control = null
var _v_scroll: ScrollContainer = null
var _drag_on: bool = false
var _drag_y: float = 0.0
var _drag_dist: float = 0.0

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	_load_state()
	name = "NativePage_Friend_9R"
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 120
	mouse_filter = Control.MOUSE_FILTER_PASS
	_render()
	return true

func _load_state() -> void:
	var today: String = Time.get_date_string_from_system()
	if FileAccess.file_exists(SAVE_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if d is Dictionary:
			_st = d
			if str(_st.get("day", "")) != today:
				_st["day"] = today; _st["sent_cnt"] = 0; _st["recv_cnt"] = 0
				for f in _st.get("friends", []):
					f["sent"] = false; f["taken"] = false; f["energy"] = 5
				_save_state()
			return
	_st = {
		"day": today, "sent_cnt": 0, "recv_cnt": 0,
		"friends": [
			{"id": 20001, "name": "威严满满蕾咪酱", "lv": 48, "icon": "151101001", "online": true,  "energy": 5, "taken": false, "sent": false},
			{"id": 20002, "name": "落樱き残雪",     "lv": 42, "icon": "155101001", "online": true,  "energy": 5, "taken": false, "sent": false},
			{"id": 20003, "name": "胡德号总司令",   "lv": 55, "icon": "151102002", "online": false, "energy": 5, "taken": false, "sent": false},
			{"id": 20004, "name": "奇妙灬水瓶座",   "lv": 36, "icon": "141101002", "online": true,  "energy": 0, "taken": false, "sent": false},
			{"id": 20005, "name": "南海驱逐小队长", "lv": 29, "icon": "145102001", "online": false, "energy": 0, "taken": false, "sent": false},
		],
		"strangers": [
			{"id": 30001, "name": "赤城航空提督",   "lv": 51, "icon": "155101001"},
			{"id": 30002, "name": "北洋铁甲水师",   "lv": 44, "icon": "151102002"},
			{"id": 30003, "name": "黑喵~",         "lv": 35, "icon": "141101001"},
			{"id": 30004, "name": "爱丽希亚",       "lv": 39, "icon": "141101004"},
			{"id": 30005, "name": "无情丿大腿",     "lv": 33, "icon": "141101003"},
			{"id": 30006, "name": "真白贝亚娜",     "lv": 46, "icon": "141101005"},
		],
	}
	_save_state()

func _save_state() -> void:
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_st)); f.close()

func _daily_limit() -> int:
	var vip: int = int(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_vip_level", 4))
	return 10 + vip * 5

func _close_sub() -> void:
	if is_instance_valid(_sub_modal): remove_child(_sub_modal); _sub_modal.queue_free(); _sub_modal = null

func _render() -> void:
	_close_sub()
	if is_instance_valid(_ui_root): remove_child(_ui_root); _ui_root.queue_free()
	_v_scroll = null

	var root := Control.new(); root.size = Vector2(640, 1055); root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root); _ui_root = root

	var win := Control.new(); win.position = Vector2(0, 234); win.size = Vector2(640, 820); win.mouse_filter = Control.MOUSE_FILTER_STOP; root.add_child(win)
	var mid_t: Texture2D = CCL.tex("UIPlay/beijing-mid.png")
	if mid_t != null:
		var np := NinePatchRect.new(); np.texture = mid_t; np.size = win.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 40)
		win.add_child(np)
	var zs_t: Texture2D = CCL.tex("UIDec/zs_diaojia.png")
	if zs_t != null: var zsp := TextureRect.new(); zsp.texture = zs_t; zsp.position = Vector2((640.0 - zs_t.get_width()) * 0.5, -12); zsp.z_index = 15; win.add_child(zsp)

	Dialogs._make_btn(win, "idFrBack", "", Vector2(18, -62), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, func(): close_requested.emit()).z_index = 18

	# 原版双页签: 「好 友」 & 「查 找」 (UIFriendTabs.xml, 无废弃第3页!)
	var tn4: Texture2D = CCL.tex("UIPlay/tab-nor4.png"); var ts4: Texture2D = CCL.tex("UIPlay/tab-sel4.png")
	for pair in [[1, "好  友", 126.0], [2, "查  找", 326.0]]:
		var tid: int = pair[0]
		var tb := TextureButton.new()
		tb.texture_normal = ts4 if _tab == tid else tn4; tb.texture_pressed = ts4
		tb.ignore_texture_size = true; tb.stretch_mode = TextureButton.STRETCH_SCALE
		tb.position = Vector2(pair[2], -72.0); tb.size = Vector2(190, 68); tb.z_index = 12
		tb.pressed.connect(func(): if _tab != tid: _tab = tid; _render())
		win.add_child(tb)
		var lb: Label = SubPanels.make_lb(tb, pair[1], Vector2(0, 4), tb.size, 30, "FFFFFF" if _tab == tid else "CCCCCC", true, false, "UIFont/35haohan.fnt")
		lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	var list_h: float = 738.0 if _tab == 1 else 642.0
	var sc := ScrollContainer.new(); sc.position = Vector2(10, 26); sc.size = Vector2(620, list_h); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	win.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(620, 0); vb.add_theme_constant_override("separation", 6); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	if _tab == 1:
		_fill_my_friends(vb, win)
	else:
		_fill_find_friends(vb, win)

func _fill_my_friends(vb: VBoxContainer, win: Control) -> void:
	var list: Array = (_st.get("friends", []) as Array).duplicate(true)
	# 严格按 SCFriendTabs.lua:120 权重排序: 可领燃料+500 > 在线+100 > 等级!
	list.sort_custom(func(a, b):
		var wa: int = (500 if (int(a.get("energy", 0)) > 0 and not bool(a.get("taken", false))) else 0) + (100 if bool(a.get("online", false)) else 0) + int(a.get("lv", 1))
		var wb: int = (500 if (int(b.get("energy", 0)) > 0 and not bool(b.get("taken", false))) else 0) + (100 if bool(b.get("online", false)) else 0) + int(b.get("lv", 1))
		return wa > wb
	)
	if list.is_empty():
		SubPanels.make_lb(vb, "当前没有好友，可切到「查找」添加好友！", Vector2.ZERO, Vector2(620, 120), 23, "FF6666", true)
	var cbg: Texture2D = CCL.tex("UICellBack/cellBack_Style2_nor.png")
	for fr in list:
		var row := Control.new(); row.custom_minimum_size = Vector2(620, 126); row.size = Vector2(620, 126); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
		if cbg != null: var bsp := TextureRect.new(); bsp.texture = cbg; bsp.position = Vector2((620.0 - cbg.get_width()) * 0.5, 0); bsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(bsp)
		_draw_head_icon(row, Vector2(34, 15), 96.0, str(fr["icon"]), int(fr["lv"]))
		var onl: bool = bool(fr.get("online", false))
		var nlb: Label = SubPanels.make_lb(row, str(fr["name"]), Vector2(148, 8), Vector2(270, 34), 25, "7EFF68" if onl else "C2C8CE")
		nlb.add_theme_constant_override("outline_size", 4); nlb.add_theme_color_override("font_outline_color", Color(0.05, 0.35, 0.08, 0.9) if onl else Color(0, 0, 0, 0.85))

		# 点击左侧弹出原版 UIFriendDesc 好友详情!
		var f_cap: Dictionary = fr
		var tap := Button.new(); tap.flat = true; tap.focus_mode = Control.FOCUS_NONE; tap.size = Vector2(410, 126); tap.mouse_filter = Control.MOUSE_FILTER_PASS; row.add_child(tap)
		tap.pressed.connect(func(): if _drag_dist < 8.0: _open_friend_desc(f_cap))

		# 右侧原版「领燃料」(get-nor/sel/dis) & 「赠燃料」(give-nor/sel/dis) 65x65 圆钮!
		var can_get: bool = int(fr.get("energy", 0)) > 0 and not bool(fr.get("taken", false))
		if int(fr.get("energy", 0)) > 0:
			var bg_btn := Dialogs._make_btn(row, "idGetE_%d" % int(fr["id"]), "", Vector2(422, 30), Vector2(65, 65),
				"UIPlay/FriendList/get-nor.png", "UIPlay/FriendList/get-sel.png", "UIPlay/FriendList/get-dis.png", "", 18, func():
				if _drag_dist >= 8.0: return
				_recv_energy(int(f_cap["id"]))
			)
			bg_btn.disabled = not can_get
		var bs_btn := Dialogs._make_btn(row, "idGiveE_%d" % int(fr["id"]), "", Vector2(506, 30), Vector2(65, 65),
			"UIPlay/FriendList/give-nor.png", "UIPlay/FriendList/give-sel.png", "UIPlay/FriendList/give-dis.png", "", 18, func():
			if _drag_dist >= 8.0: return
			_send_energy(int(f_cap["id"]))
		)
		bs_btn.disabled = bool(fr.get("sent", false))

	var lim: int = _daily_limit()
	SubPanels.make_lb(win, "好友数：%d/100    今日送/领：%d/%d  ·  %d/%d" % [list.size(), int(_st.get("sent_cnt", 0)), lim, int(_st.get("recv_cnt", 0)), lim], Vector2(20, 776), Vector2(600, 28), 19, "FFD15F", true)

func _fill_find_friends(vb: VBoxContainer, win: Control) -> void:
	var my_ids: Dictionary = {}
	for f in _st.get("friends", []): my_ids[int(f["id"])] = true
	var cands: Array = []
	for s in _st.get("strangers", []):
		if not _search_kw.is_empty() and not (_search_kw.to_lower() in str(s["name"]).to_lower()): continue
		cands.append(s)
	if cands.is_empty():
		SubPanels.make_lb(vb, "没有找到符合条件的在线玩家", Vector2.ZERO, Vector2(620, 120), 23, "FF6666", true)
	var cbg: Texture2D = CCL.tex("UICellBack/cellBack_Style2_nor.png")
	for stg in cands:
		var row := Control.new(); row.custom_minimum_size = Vector2(620, 126); row.size = Vector2(620, 126); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
		if cbg != null: var bsp := TextureRect.new(); bsp.texture = cbg; bsp.position = Vector2((620.0 - cbg.get_width()) * 0.5, 0); bsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(bsp)
		_draw_head_icon(row, Vector2(34, 15), 96.0, str(stg["icon"]), int(stg["lv"]))
		var nlb2: Label = SubPanels.make_lb(row, str(stg["name"]), Vector2(148, 8), Vector2(280, 34), 25, "7EFF68")
		nlb2.add_theme_constant_override("outline_size", 4); nlb2.add_theme_color_override("font_outline_color", Color(0.05, 0.35, 0.08, 0.9))
		var already: bool = my_ids.has(int(stg["id"]))
		var s_cap: Dictionary = stg
		var ba := Dialogs._make_btn(row, "idAddF_%d" % int(stg["id"]), "已添加" if already else "加好友", Vector2(464, 42), Vector2(118, 42),
			"UIPlay/btn-2-nor.png", "UIPlay/btn-2-sel.png", "UIPlay/btn-2-dis.png", "UIFont/25haohan.fnt", 21, func():
			if _drag_dist >= 8.0: return
			if (_st.get("friends", []) as Array).size() >= 100: Dialogs.show_brocast(get_tree().current_scene, "你的好友已达上限，不能再次添加", "red"); return
			var nf: Dictionary = (s_cap as Dictionary).duplicate(true)
			nf["online"] = true; nf["energy"] = 5; nf["taken"] = false; nf["sent"] = false
			(_st["friends"] as Array).append(nf)
			_save_state(); _render()
			Dialogs.show_brocast(get_tree().current_scene, "已添加【%s】为好友！" % str(s_cap["name"]), "green")
		)
		ba.disabled = already

	# 底部搜索栏 (UIFriendList.xml idBottom: 输入框 + 查找按钮!)
	var bot := Control.new(); bot.position = Vector2(20, 694); bot.size = Vector2(600, 108); win.add_child(bot)
	var ed := LineEdit.new(); ed.position = Vector2(22, 26); ed.size = Vector2(400, 48); ed.placeholder_text = "输入玩家名查找（留空显示全部）"; ed.text = _search_kw
	var sb := StyleBoxFlat.new(); sb.bg_color = Color(0.05, 0.14, 0.22, 0.95); sb.border_color = Color(0.28, 0.75, 0.9, 1.0); sb.set_border_width_all(2); sb.set_corner_radius_all(6)
	ed.add_theme_stylebox_override("normal", sb); ed.add_theme_font_size_override("font_size", 21); ed.add_theme_color_override("font_color", Color("FFFFFF")); bot.add_child(ed)
	Dialogs._make_btn(bot, "idSearchBtn", "查 找", Vector2(442, 24), Vector2(132, 52), "UIPlay/btn-2-nor.png", "UIPlay/btn-2-sel.png", "UIPlay/btn-2-dis.png", "UIFont/25haohan.fnt", 22, func():
		_search_kw = ed.text.strip_edges(); _render()
	)

func _send_energy(fid: int) -> void:
	if int(_st.get("sent_cnt", 0)) >= _daily_limit():
		Dialogs.show_brocast(get_tree().current_scene, "今日可赠送次数已用完", "red"); return
	for f in _st.get("friends", []):
		if int(f["id"]) == fid: f["sent"] = true; break
	_st["sent_cnt"] = int(_st.get("sent_cnt", 0)) + 1
	_save_state(); _render()
	Dialogs.show_brocast(get_tree().current_scene, "赠送燃料成功！", "green")

func _recv_energy(fid: int) -> void:
	var cur_e: int = int(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_energy", 0))
	if cur_e >= 100:
		Dialogs.show_brocast(get_tree().current_scene, "燃料已满，不可领取", "red"); return
	if int(_st.get("recv_cnt", 0)) >= _daily_limit():
		Dialogs.show_brocast(get_tree().current_scene, "今日可领取次数已用完", "red"); return
	for f in _st.get("friends", []):
		if int(f["id"]) == fid: f["taken"] = true; break
	_st["recv_cnt"] = int(_st.get("recv_cnt", 0)) + 1
	_save_state()
	_account.call("s9d_trade", {"energy_gain": 5})
	_render()
	Dialogs.show_brocast(get_tree().current_scene, "领取好友燃料成功！燃料 +5", "green")

func _open_friend_desc(fr: Dictionary) -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 150; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var dm := ColorRect.new(); dm.color = Color(0, 0, 0, 0.65); dm.size = ov.size; ov.add_child(dm)
	var box := Control.new(); box.position = Vector2(65, 190); box.size = Vector2(510, 640); ov.add_child(box)
	var kb := NinePatchRect.new(); kb.texture = CCL.tex("UIPlay/kb-scale.png"); kb.size = box.size
	for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: kb.set_patch_margin(s, 48)
	box.add_child(kb)
	_draw_head_icon(box, Vector2(195, 36), 120.0, str(fr["icon"]), int(fr["lv"]))
	SubPanels.make_lb(box, str(fr["name"]), Vector2(40, 168), Vector2(430, 34), 26, "FE8A01", true)
	SubPanels.make_lb(box, "等级：%d" % int(fr["lv"]), Vector2(40, 208), Vector2(430, 30), 23, "FFCD93", true)

	var fid: int = int(fr["id"])
	var b1 := Dialogs._make_btn(box, "idFdGet", "领取燃料", Vector2(148, 266), Vector2(214, 62), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, func():
		_close_sub(); _recv_energy(fid)
	)
	b1.disabled = not (int(fr.get("energy", 0)) > 0 and not bool(fr.get("taken", false)))
	var b2 := Dialogs._make_btn(box, "idFdGive", "已赠送" if bool(fr.get("sent", false)) else "赠送燃料", Vector2(148, 344), Vector2(214, 62), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, func():
		_close_sub(); _send_energy(fid)
	)
	b2.disabled = bool(fr.get("sent", false))
	Dialogs._make_btn(box, "idFdDel", "删除好友", Vector2(148, 422), Vector2(214, 62), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, func():
		Dialogs.show_comfirm(get_tree().current_scene, "是否删除好友【%s】？" % str(fr["name"]), func():
			var fl: Array = _st.get("friends", [])
			for i in range(fl.size() - 1, -1, -1):
				if int(fl[i]["id"]) == fid: fl.remove_at(i); break
			_save_state(); _close_sub(); _render()
			Dialogs.show_brocast(get_tree().current_scene, "删除好友成功", "green")
		, Callable(), 500, "确 定", "取 消", "删除好友")
	)
	Dialogs._make_btn(box, "idFdCl", "关  闭", Vector2(158, 536), Vector2(194, 64), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, _close_sub)

func _draw_head_icon(parent: Node, pos: Vector2, sz: float, ic: String, lv: int) -> void:
	var box := Control.new(); box.position = pos; box.size = Vector2(sz, sz); box.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(box)
	var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = box.size; box.add_child(bk)
	var it: Texture2D = CCL.tex("Cards/head/%s.png" % ic)
	if it == null: it = CCL.tex("Cards/head/head-%s.png" % ic)
	if it != null: var sp := TextureRect.new(); sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; sp.texture = it; sp.position = Vector2(4, 4); sp.size = box.size - Vector2(8, 8); box.add_child(sp)
	var fr: Texture2D = CCL.tex("UIIcon/iconKuang/prop-white.png")
	if fr != null: var fsp := TextureRect.new(); fsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; fsp.texture = fr; fsp.size = box.size; box.add_child(fsp)
	SubPanels.make_lb(box, str(lv), Vector2(6, sz - 24), Vector2(40, 22), 17, "FFFBF0", false, false, "UIFont/zhujiemiantili20haowei.fnt")

func _input(ev: InputEvent) -> void:
	if not is_visible_in_tree() or not is_instance_valid(_v_scroll) or is_instance_valid(_sub_modal): return
	var bar: ScrollBar = _v_scroll.get_v_scroll_bar()
	var hi: int = maxi(0, int(floor(bar.max_value - bar.page)))
	if hi <= 0: return
	var cur: Vector2 = get_global_mouse_position()
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed and _v_scroll.get_global_rect().has_point(cur):
			_v_scroll.scroll_vertical = clampi(_v_scroll.scroll_vertical - 96, 0, hi); get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed and _v_scroll.get_global_rect().has_point(cur):
			_v_scroll.scroll_vertical = clampi(_v_scroll.scroll_vertical + 96, 0, hi); get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and _v_scroll.get_global_rect().has_point(cur): _drag_on = true; _drag_y = cur.y; _drag_dist = 0.0
			elif not mb.pressed: _drag_on = false
	elif ev is InputEventMouseMotion and _drag_on:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): _drag_on = false; return
		var dy: float = cur.y - _drag_y; _drag_y = cur.y; _drag_dist += absf(dy)
		if _drag_dist >= 6.0: _v_scroll.scroll_vertical = clampi(_v_scroll.scroll_vertical - int(round(dy)), 0, hi); get_viewport().set_input_as_handled()
