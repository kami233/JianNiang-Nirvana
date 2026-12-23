extends Control
# Stage 9V: 100% Source-Aligned World Chat + Floating Hex Chat Widget (chat_nor + chat-di breathing glow) + Live Danmaku!
# Matches UIChatBtn.xml + UIChat.xml + UIChatCell.xml + UIChatAddFriend.xml + Tieba reference Row 1 #1/#2!

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const PlayerInfo9I = preload("res://scripts/original_brain/mainline_player_info_stage9i.gd")
const SAVE_PATH: String = "user://jn_stage9v_chat_v1.json"

var _account: RefCounted = null
var _st: Dictionary = {}
var _btn_wrap: Control = null
var _glow_sp: TextureRect = null
var _glow_tw: Tween = null
var _chat_win: Control = null
var _danmaku_layer: Control = null
var _add_friend_pop: Control = null
var _v_scroll: ScrollContainer = null
var _msg_vb: VBoxContainer = null
var _edit_box: LineEdit = null
var _unread: bool = false
var _is_open: bool = false
var _last_send_ms: int = 0
var _sim_timer: Timer = null
var _btn_drag: bool = false
var _btn_drag_y: float = 0.0
var _btn_drag_d: float = 0.0
var _scroll_drag: bool = false
var _scroll_y: float = 0.0
var _scroll_d: float = 0.0

const SIM_POOL: Array = [
	{"name": "赤城航空提督",   "lv": 51, "icon": "155101001", "guild": "碧海银翼舰队", "msg": "刚十连一发出胡德号，欧气满满！祝各位提督都出橙船！"},
	{"name": "威严满满蕾咪酱", "lv": 48, "icon": "151101001", "guild": "深海舰队",     "msg": "团队副本零六章最后一击掉橙色鱼雷啦，兄弟们记得去申请战利品~"},
	{"name": "胡德号总司令",   "lv": 55, "icon": "151102002", "guild": "皇家地中海联", "msg": "今晚十点演习结算冲前十，大家记得把防守阵型调好！"},
	{"name": "落樱き残雪",     "lv": 42, "icon": "156502004", "guild": "深海舰队",     "msg": "远征珍兽海域刚收完一轮功勋币，换完镇远号核心美滋滋。"},
	{"name": "北洋铁甲水师",   "lv": 44, "icon": "141101001", "guild": "北洋舰队",     "msg": "绝海之救赎今天魔改-Z1记得上德国舰娘，伤害直接拉满！"},
	{"name": "奇妙灬水瓶座",   "lv": 36, "icon": "141101002", "guild": "深海舰队",     "msg": "豪夺之野望终于凑齐 5/5 部件合成枪炮君了！"},
	{"name": "黑喵~",         "lv": 35, "icon": "141101004", "guild": "星海巡洋舰队", "msg": "幻海秘境今天给的补给舰真多，主力舰一口气升了好几级！"},
	{"name": "南海驱逐小队长", "lv": 29, "icon": "145102001", "guild": "深海舰队",     "msg": "有没有互送燃料的好友？每天准时回赠！"},
]

func configure(account: RefCounted) -> bool:
	_account = account
	_load_state()
	name = "GlobalChatOverlay_9V"
	position = Vector2.ZERO; size = Vector2(640, 1138); z_index = 450
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# 1. 全局横屏弹幕层 (z_index=460, 绝不挡点击!)
	_danmaku_layer = Control.new(); _danmaku_layer.size = Vector2(640, 400); _danmaku_layer.position = Vector2(0, 160)
	_danmaku_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE; _danmaku_layer.clip_contents = true; _danmaku_layer.z_index = 10
	add_child(_danmaku_layer)

	# 2. 右侧悬浮六角聊天挂件 (UIChatBtn.xml: Pos LeftBottom(605, 650) -> x=570, y=400, 70x88!)
	_build_floating_chat_btn()

	# 3. 离线仿真活跃提督发言定时器: 6 秒后首次冒出新消息点亮呼吸闪，之后每 40~65 秒冒泡一条!
	_sim_timer = Timer.new(); _sim_timer.one_shot = true; _sim_timer.wait_time = 6.0; _sim_timer.autostart = true
	_sim_timer.timeout.connect(_on_sim_message_tick)
	add_child(_sim_timer)
	return true

func _load_state() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if d is Dictionary:
			_st = d
			if not _st.has("danmaku"): _st["danmaku"] = false
			if not _st.has("msgs"): _st["msgs"] = []
			return
	var now_t: String = Time.get_time_string_from_system()
	_st = {
		"danmaku": false,
		"msgs": [
			{"name": "系统公告", "time": now_t, "msg": "欢迎回到《舰娘 · 涅槃》！点击右侧六角挂件可随时打开世界聊天与弹幕。", "sys": true, "lv": 99, "icon": "0", "guild": "海军司令部"},
			{"name": "威严满满蕾咪酱", "time": now_t, "msg": "提督们好呀！深海舰队全员活跃，欢迎一起打团队副本~", "sys": false, "lv": 48, "icon": "151101001", "guild": "深海舰队"},
			{"name": "胡德号总司令",   "time": now_t, "msg": "恭喜各位提督启航！记得去攻略→兑换码输入 JNNIRVANA 领福利哦。", "sys": false, "lv": 55, "icon": "151102002", "guild": "皇家地中海联"},
		]
	}
	_save_state()

func _save_state() -> void:
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_st)); f.close()

func set_widget_visible(vis: bool) -> void:
	if is_instance_valid(_btn_wrap): _btn_wrap.visible = vis
	if not vis and _is_open: _close_chat_window()

func _build_floating_chat_btn() -> void:
	var w := Control.new(); w.name = "UIChatBtnWrap"; w.position = Vector2(568, 420); w.size = Vector2(72, 88)
	w.mouse_filter = Control.MOUSE_FILTER_STOP; w.z_index = 20
	add_child(w); _btn_wrap = w

	# 原版呼吸闪底环 UIPlay/DeskTop/chat-di.png (UIChatBtn.xml:15-18, zOrder=-1, 默认 opacity=0!)
	var di_t: Texture2D = CCL.tex("UIPlay/DeskTop/chat-di.png")
	if di_t != null:
		_glow_sp = TextureRect.new(); _glow_sp.texture = di_t
		_glow_sp.position = Vector2((w.size.x - di_t.get_width()) * 0.5, (w.size.y - di_t.get_height()) * 0.5)
		_glow_sp.modulate = Color(1.0, 1.0, 1.0, 0.0); _glow_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		w.add_child(_glow_sp)

	var cn_t: Texture2D = CCL.tex("UIPlay/DeskTop/chat_nor.png")
	var cs_t: Texture2D = CCL.tex("UIPlay/DeskTop/chat_sel.png")
	var b := TextureButton.new(); b.name = "UIChatBtn"
	b.texture_normal = cn_t; b.texture_pressed = cs_t if cs_t != null else cn_t
	b.ignore_texture_size = true; b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	b.size = w.size; w.add_child(b)
	b.button_down.connect(func(): _btn_drag = true; _btn_drag_y = get_global_mouse_position().y; _btn_drag_d = 0.0)
	b.button_up.connect(func(): _btn_drag = false)
	b.pressed.connect(func():
		if _btn_drag_d >= 10.0: return
		if _is_open: _close_chat_window()
		else: _open_chat_window()
	)

func _set_breathing_glow(on: bool) -> void:
	_unread = on
	if is_instance_valid(_glow_tw): _glow_tw.kill(); _glow_tw = null
	if not is_instance_valid(_glow_sp): return
	if on and not _is_open:
		_glow_sp.modulate.a = 0.35
		_glow_tw = _glow_sp.create_tween().set_loops()
		_glow_tw.tween_property(_glow_sp, "modulate:a", 1.0, 0.65).set_trans(Tween.TRANS_SINE)
		_glow_tw.tween_property(_glow_sp, "modulate:a", 0.20, 0.65).set_trans(Tween.TRANS_SINE)
	else:
		_glow_sp.modulate.a = 0.0

func _on_sim_message_tick() -> void:
	var pick: Dictionary = SIM_POOL[randi() % SIM_POOL.size()]
	var entry: Dictionary = {
		"name": str(pick["name"]), "time": Time.get_time_string_from_system(),
		"msg": str(pick["msg"]), "sys": false,
		"lv": int(pick["lv"]), "icon": str(pick["icon"]), "guild": str(pick["guild"]),
	}
	_push_message(entry, true)
	if is_instance_valid(_sim_timer):
		_sim_timer.wait_time = randf_range(38.0, 68.0)
		_sim_timer.start()

func _push_message(entry: Dictionary, from_other: bool) -> void:
	var msgs: Array = _st.get("msgs", [])
	msgs.append(entry)
	while msgs.size() > 60: msgs.remove_at(0)
	_st["msgs"] = msgs
	_save_state()
	if bool(_st.get("danmaku", false)):
		_spawn_danmaku("%s: %s" % [str(entry["name"]), str(entry["msg"])], bool(entry.get("me", false)))
	if _is_open and is_instance_valid(_msg_vb):
		_append_msg_row(entry)
		call_deferred("_scroll_to_bottom")
	elif from_other:
		_set_breathing_glow(true)

func _spawn_danmaku(text_s: String, is_me: bool) -> void:
	if not is_instance_valid(_danmaku_layer): return
	var lb := Label.new(); lb.text = text_s; lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tf: Font = CCL.ttf()
	if tf != null: lb.add_theme_font_override("font", tf)
	lb.add_theme_font_size_override("font_size", 24)
	lb.add_theme_color_override("font_color", Color("6DFF66") if is_me else Color("FFFBF0"))
	lb.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	lb.add_theme_constant_override("outline_size", 3)
	lb.position = Vector2(650.0, randf_range(10.0, 210.0))
	_danmaku_layer.add_child(lb)
	var tw: Tween = lb.create_tween()
	tw.tween_property(lb, "position:x", -620.0, 7.2)
	tw.tween_callback(func(): if is_instance_valid(lb): lb.queue_free())

# === 展开 100% 原版「世界聊天」窗口 (UIChat.xml, y=233..1055 露母港顶栏与底栏!) ===
func _open_chat_window() -> void:
	_close_chat_window()
	_is_open = true
	_set_breathing_glow(false) # 点开后呼吸闪立即消失!

	var root := Control.new(); root.name = "UIChatWindow_9V"; root.size = Vector2(640, 1055); root.z_index = 15
	root.mouse_filter = Control.MOUSE_FILTER_PASS; add_child(root); _chat_win = root

	# 窗口主体: 严格按 UIChat.xml (Pos LeftBottom 0,83, Content 640x822 -> y=233..1055, 完美露母港顶栏与底栏!)
	var win := Control.new(); win.position = Vector2(0, 233); win.size = Vector2(640, 822); win.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(win)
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
	var tl: Label = SubPanels.make_lb(win, "世界聊天", Vector2(129, -56), Vector2(382, 54), 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; tl.z_index = 14
	Dialogs._make_btn(win, "idChatBack", "", Vector2(18, -62), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, _close_chat_window).z_index = 18

	# 内部消息区 k-scale4.png (Content 590x692 @ 25,24)
	var top_p := Control.new(); top_p.position = Vector2(24, 24); top_p.size = Vector2(592, 694); win.add_child(top_p)
	var ks4: Texture2D = CCL.tex("UIPlay/k-scale4.png")
	if ks4 == null: ks4 = CCL.tex("UIPlay/k-scale.png")
	if ks4 != null:
		var np4 := NinePatchRect.new(); np4.texture = ks4; np4.size = top_p.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np4.set_patch_margin(s, 18)
		top_p.add_child(np4)

	var sc := ScrollContainer.new(); sc.position = Vector2(14, 14); sc.size = Vector2(564, 666); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	top_p.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(556, 0); vb.add_theme_constant_override("separation", 10)
	vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb); _msg_vb = vb

	for m in _st.get("msgs", []): _append_msg_row(m)
	call_deferred("_scroll_to_bottom")

	# 底部输入控制条 idBottom (625x82, k-scale.png: 左「弹幕 ON/OFF」| 中输入框(限30字) | 右「发 送」!)
	var bot := Control.new(); bot.position = Vector2(8, 726); bot.size = Vector2(624, 82); win.add_child(bot)
	var ks_t: Texture2D = CCL.tex("UIPlay/k-scale.png")
	if ks_t != null:
		var npb := NinePatchRect.new(); npb.texture = ks_t; npb.size = bot.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: npb.set_patch_margin(s, 18)
		bot.add_child(npb)

	# 弹幕开关原版双态按钮 (openFightDM_sel.png / closeFightDM_sel.png!)
	var dm_on: bool = bool(_st.get("danmaku", false))
	var dm_rel: String = "UIPlay/DeskTop/openFightDM_sel.png" if dm_on else "UIPlay/DeskTop/closeFightDM_sel.png"
	var dm_t: Texture2D = CCL.tex(dm_rel)
	var dm_sz: Vector2 = dm_t.get_size() if dm_t != null else Vector2(96, 46)
	var b_dm := Dialogs._make_btn(bot, "idDmToggle", "" if dm_t != null else ("弹幕ON" if dm_on else "弹幕OFF"),
		Vector2(14, (82.0 - dm_sz.y) * 0.5), dm_sz, dm_rel, dm_rel, dm_rel, "", 18, Callable())
	b_dm.pressed.connect(func():
		var nxt: bool = not bool(_st.get("danmaku", false))
		_st["danmaku"] = nxt; _save_state()
		var nr: String = "UIPlay/DeskTop/openFightDM_sel.png" if nxt else "UIPlay/DeskTop/closeFightDM_sel.png"
		var nt: Texture2D = CCL.tex(nr)
		if nt != null: b_dm.texture_normal = nt; b_dm.texture_pressed = nt; b_dm.texture_hover = nt
		Dialogs.show_brocast(get_tree().current_scene, "世界弹幕已开启！" if nxt else "世界弹幕已关闭", "green" if nxt else "yellow")
	)

	# 输入框 (限30字!)
	var ed := LineEdit.new(); ed.position = Vector2(142, 18); ed.size = Vector2(344, 46); ed.max_length = 30
	ed.placeholder_text = "输入聊天内容(限30字)"
	var sb := StyleBoxFlat.new(); sb.bg_color = Color(0.05, 0.14, 0.22, 0.95); sb.border_color = Color(0.28, 0.72, 0.88, 1.0)
	sb.set_border_width_all(2); sb.set_corner_radius_all(6)
	ed.add_theme_stylebox_override("normal", sb); ed.add_theme_font_size_override("font_size", 22); ed.add_theme_color_override("font_color", Color("FFFFFF"))
	ed.text_submitted.connect(func(_t): _on_send_pressed())
	bot.add_child(ed); _edit_box = ed

	# 右侧黄色「发 送」按钮 (btn-1-nor/sel.png, 25haohan.fnt)
	Dialogs._make_btn(bot, "idChatSend", "发 送", Vector2(496, 15), Vector2(116, 52),
		"UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 23, _on_send_pressed)

func _append_msg_row(m: Dictionary) -> void:
	if not is_instance_valid(_msg_vb): return
	var is_sys: bool = bool(m.get("sys", false))
	var is_me: bool = bool(m.get("me", false))
	var nm_col: String = "#FF8A2B" if is_sys else ("#6DFF66" if is_me else "#FFFF00")
	var rt := RichTextLabel.new(); rt.bbcode_enabled = true; rt.fit_content = true; rt.scroll_active = false
	rt.custom_minimum_size = Vector2(548, 0); rt.mouse_filter = Control.MOUSE_FILTER_PASS
	var tf: Font = CCL.ttf()
	if tf != null: rt.add_theme_font_override("normal_font", tf)
	rt.add_theme_font_size_override("normal_font_size", 22)
	rt.add_theme_constant_override("line_separation", 4)
	rt.text = "[color=%s]%s[/color]  [color=#00FFFF]%s[/color]\n[color=#FDFDFD]%s[/color]" % [nm_col, str(m.get("name", "")), str(m.get("time", "")), str(m.get("msg", ""))]
	_msg_vb.add_child(rt)
	if not is_sys and not is_me:
		var m_cap: Dictionary = m
		rt.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and not (ev as InputEventMouseButton).pressed and _scroll_d < 8.0:
				_open_chat_add_friend(m_cap)
		)

func _scroll_to_bottom() -> void:
	if is_instance_valid(_v_scroll):
		await get_tree().process_frame
		if is_instance_valid(_v_scroll):
			var bar: ScrollBar = _v_scroll.get_v_scroll_bar()
			_v_scroll.scroll_vertical = int(bar.max_value)

func _on_send_pressed() -> void:
	if not is_instance_valid(_edit_box): return
	var txt: String = _edit_box.text.strip_edges()
	if txt.is_empty():
		Dialogs.show_brocast(get_tree().current_scene, "请输入聊天内容！", "red"); return
	var now_ms: int = Time.get_ticks_msec()
	if now_ms - _last_send_ms < 2000:
		Dialogs.show_brocast(get_tree().current_scene, "发言过快，请稍后再试！", "red"); return
	_last_send_ms = now_ms
	var def_nm: String = "O10C_TEST"
	var my_lv: int = 33
	if _account != null:
		var ctx: Dictionary = _account.call("account_view").get("state", {}).get("packet_context", {})
		def_nm = str(ctx.get("m_name", "O10C_TEST")); my_lv = int(ctx.get("m_level", 33))
	var my_nm: String = PlayerInfo9I.current_nickname(def_nm)
	_edit_box.text = ""
	_push_message({"name": my_nm, "time": Time.get_time_string_from_system(), "msg": txt, "sys": false, "me": true, "lv": my_lv, "icon": "ME", "guild": PlayerInfo9I.read_guild_name()}, false)

func _open_chat_add_friend(m: Dictionary) -> void:
	if is_instance_valid(_add_friend_pop): _add_friend_pop.queue_free()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 40; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _add_friend_pop = ov
	var dm := ColorRect.new(); dm.color = Color(0, 0, 0, 0.58); dm.size = ov.size; ov.add_child(dm)
	var box := Control.new(); box.position = Vector2(20, 320); box.size = Vector2(600, 360); ov.add_child(box)
	var kb := NinePatchRect.new(); kb.texture = CCL.tex("UIPlay/k-scale3.png") if CCL.tex("UIPlay/k-scale3.png") != null else CCL.tex("UIPlay/kb-scale.png"); kb.size = box.size
	for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: kb.set_patch_margin(s, 40)
	box.add_child(kb)
	Dialogs._make_btn(box, "idCafCl", "", Vector2(534, -18), Vector2(75, 77), "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "", 20, func():
		if is_instance_valid(_add_friend_pop): _add_friend_pop.queue_free(); _add_friend_pop = null
	)
	var hb := TextureRect.new(); hb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; hb.texture = CCL.tex("UIPlay/head-back.png"); hb.position = Vector2(96, 86); hb.size = Vector2(106, 106); box.add_child(hb)
	var it: Texture2D = CCL.tex("Cards/head/%s.png" % str(m.get("icon", "151101001")))
	if it != null: var sp := TextureRect.new(); sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; sp.texture = it; sp.position = Vector2(100, 90); sp.size = Vector2(98, 98); box.add_child(sp)
	SubPanels.make_lb(box, str(int(m.get("lv", 40))), Vector2(104, 166), Vector2(44, 24), 19, "FFFBF0", false, false, "UIFont/zhujiemiantili20haowei.fnt")
	SubPanels.make_lb(box, str(m.get("name", "")), Vector2(226, 98), Vector2(310, 34), 25, "FEFEE9")
	SubPanels.make_lb(box, "公会：" + str(m.get("guild", "无")), Vector2(226, 144), Vector2(310, 32), 23, "FFD15F")
	Dialogs._make_btn(box, "idCafAdd", "加好友", Vector2(96, 260), Vector2(174, 68), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 25, func():
		if is_instance_valid(_add_friend_pop): _add_friend_pop.queue_free(); _add_friend_pop = null
		Dialogs.show_brocast(get_tree().current_scene, "已向【%s】发送好友申请！" % str(m.get("name", "")), "green")
	)
	Dialogs._make_btn(box, "idCafChat", "聊 天", Vector2(330, 260), Vector2(174, 68), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 25, func():
		if is_instance_valid(_add_friend_pop): _add_friend_pop.queue_free(); _add_friend_pop = null
		if is_instance_valid(_edit_box): _edit_box.text = "@%s " % str(m.get("name", "")); _edit_box.grab_focus()
	)

func _close_chat_window() -> void:
	_is_open = false
	if is_instance_valid(_add_friend_pop): _add_friend_pop.queue_free(); _add_friend_pop = null
	if is_instance_valid(_chat_win): remove_child(_chat_win); _chat_win.queue_free(); _chat_win = null
	_v_scroll = null; _msg_vb = null; _edit_box = null

func _input(ev: InputEvent) -> void:
	var cur: Vector2 = get_global_mouse_position()
	# 1) 悬浮六角挂件支持沿右边缘上下拖动
	if ev is InputEventMouseMotion and _btn_drag and is_instance_valid(_btn_wrap):
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): _btn_drag = false
		else:
			var dy0: float = cur.y - _btn_drag_y; _btn_drag_y = cur.y; _btn_drag_d += absf(dy0)
			if _btn_drag_d >= 8.0: _btn_wrap.position.y = clampf(_btn_wrap.position.y + dy0, 160.0, 860.0)
	# 2) 世界聊天消息区滚轮 + 左键拖拽滚动
	if not _is_open or not is_instance_valid(_v_scroll) or is_instance_valid(_add_friend_pop): return
	var bar: ScrollBar = _v_scroll.get_v_scroll_bar()
	var hi: int = maxi(0, int(floor(bar.max_value - bar.page)))
	if hi <= 0: return
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed and _v_scroll.get_global_rect().has_point(cur):
			_v_scroll.scroll_vertical = clampi(_v_scroll.scroll_vertical - 96, 0, hi); get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed and _v_scroll.get_global_rect().has_point(cur):
			_v_scroll.scroll_vertical = clampi(_v_scroll.scroll_vertical + 96, 0, hi); get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and _v_scroll.get_global_rect().has_point(cur): _scroll_drag = true; _scroll_y = cur.y; _scroll_d = 0.0
			elif not mb.pressed: _scroll_drag = false
	elif ev is InputEventMouseMotion and _scroll_drag:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): _scroll_drag = false; return
		var dy: float = cur.y - _scroll_y; _scroll_y = cur.y; _scroll_d += absf(dy)
		if _scroll_d >= 6.0: _v_scroll.scroll_vertical = clampi(_v_scroll.scroll_vertical - int(round(dy)), 0, hi); get_viewport().set_input_as_handled()
