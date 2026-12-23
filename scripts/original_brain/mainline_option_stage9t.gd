extends Control
# Stage 9T: 100% Source-Aligned Option (母港功能 → 攻略: 8 Official Items + Voice + CDKey + Help + Notice)
# Matches UIOption.xml/.lua + UIVoice + UICDKey + UIServerNotice!

signal close_requested
signal open_invite_over_home_requested

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const SAVE_PATH: String = "user://jn_stage9t_option_v1.json"

var _account: RefCounted = null
var _cfg: Dictionary = {}
var _st: Dictionary = {}
var _ui_root: Control = null
var _sub_modal: Control = null
var _v_scroll: ScrollContainer = null
var _drag_on: bool = false
var _drag_y: float = 0.0
var _drag_dist: float = 0.0

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	var cp: String = "res://legacy_ui/original_brain/FuncBatch2Config.json"
	if FileAccess.file_exists(cp):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(cp))
		if parsed is Dictionary: _cfg = parsed
	_load_state()
	name = "NativePage_Option_9T"
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 220
	mouse_filter = Control.MOUSE_FILTER_STOP
	_render()
	return true


func configure_invite_standalone(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	_load_state()
	name = "NativePage_InviteTabs_9T"
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 120
	mouse_filter = Control.MOUSE_FILTER_PASS
	_open_invite_tabs_modal(1, true)
	return true

func _load_state() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if d is Dictionary: _st = d; return
	_st = {"bgm": true, "sfx": true, "used_cdkeys": []}
	_save_state()

func _save_state() -> void:
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_st)); f.close()

func _close_sub() -> void:
	if is_instance_valid(_sub_modal): remove_child(_sub_modal); _sub_modal.queue_free(); _sub_modal = null
	_v_scroll = null

func _render() -> void:
	_close_sub()
	if is_instance_valid(_ui_root): remove_child(_ui_root); _ui_root.queue_free()

	var root := Control.new(); root.size = Vector2(640, 1055); root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root); _ui_root = root
	var bg_t: Texture2D = CCL.tex("UIPlay/DeskTop/otherDi.jpg")
	if bg_t != null: var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = root.size; root.add_child(bg)

	var win := Control.new(); win.position = Vector2(0, 74); win.size = Vector2(640, 964); root.add_child(win)
	var mid_t: Texture2D = CCL.tex("UIPlay/beijing-mid.png")
	if mid_t != null:
		var np := NinePatchRect.new(); np.texture = mid_t; np.size = win.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 40)
		win.add_child(np)
	var zs_t: Texture2D = CCL.tex("UIDec/zs_diaojia.png")
	if zs_t != null: var zsp := TextureRect.new(); zsp.texture = zs_t; zsp.position = Vector2((640.0 - zs_t.get_width()) * 0.5, -12); zsp.z_index = 15; win.add_child(zsp)
	var bt_t: Texture2D = CCL.tex("UIPlay/beijing-title.png")
	if bt_t != null: var bsp := TextureRect.new(); bsp.texture = bt_t; bsp.position = Vector2((640.0 - bt_t.get_width()) * 0.5, -59); bsp.z_index = 12; win.add_child(bsp)
	var tl: Label = SubPanels.make_lb(win, "攻    略", Vector2(129, -56), Vector2(382, 54), 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; tl.z_index = 14
	Dialogs._make_btn(win, "idOptBack", "", Vector2(18, -62), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, func(): close_requested.emit()).z_index = 18

	var sc := ScrollContainer.new(); sc.position = Vector2(10, 22); sc.size = Vector2(620, 916); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	win.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(620, 0); vb.add_theme_constant_override("separation", 6); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	# 严格按 UIOption.lua:20-41 正式版 8 项 (绝不含测试版调试项!)
	var items: Array = [
		{"name": "邀请好友",     "desc": "邀请好友进入游戏可获得丰厚奖励", "act": "invite"},
		{"name": "系统设置",     "desc": "音量开关",                     "act": "voice"},
		{"name": "返回登录界面", "desc": "重新登录，切换帐号操作",         "act": "logout"},
		{"name": "兑换码",       "desc": "请输入兑换码",                   "act": "cdkey"},
		{"name": "新手帮助",     "desc": "新手攻略",                       "act": "help_newbie"},
		{"name": "玩法说明",     "desc": "游戏攻略",                       "act": "help_game"},
		{"name": "进阶攻略",     "desc": "进阶攻略",                       "act": "help_upgrade"},
		{"name": "查看本服公告", "desc": "查看本服务器系统公告",           "act": "notice"},
	]
	var cbg: Texture2D = CCL.tex("UICellBack/cellBack_Style2_nor.png")
	var csel: Texture2D = CCL.tex("UICellBack/cellBack_sel_hui.png")
	for it in items:
		var row := Control.new(); row.custom_minimum_size = Vector2(620, 124); row.size = Vector2(620, 124); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
		if cbg != null: var bsp2 := TextureRect.new(); bsp2.texture = cbg; bsp2.position = Vector2((620.0 - cbg.get_width()) * 0.5, 0); bsp2.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(bsp2)
		var ssp: TextureRect = null
		if csel != null: ssp = TextureRect.new(); ssp.texture = csel; ssp.position = Vector2((620.0 - csel.get_width()) * 0.5, 0); ssp.visible = false; ssp.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(ssp)
		SubPanels.make_lb(row, str(it["name"]), Vector2(78, 20), Vector2(460, 32), 25, "00FF00")
		SubPanels.make_lb(row, str(it["desc"]), Vector2(78, 66), Vector2(460, 32), 22, "FFFFFF")
		var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = row.size; hit.mouse_filter = Control.MOUSE_FILTER_PASS; row.add_child(hit)
		hit.button_down.connect(func(): if ssp != null: ssp.visible = true)
		hit.button_up.connect(func(): if ssp != null: ssp.visible = false)
		var act_s: String = str(it["act"]); var nm_s: String = str(it["name"])
		hit.pressed.connect(func():
			if _drag_dist >= 8.0: return
			_handle_action(act_s, nm_s)
		)

func _handle_action(act: String, title: String) -> void:
	match act:
		"invite": open_invite_over_home_requested.emit()
		"voice": _open_voice_modal()
		"logout":
			Dialogs.show_comfirm(get_tree().current_scene, "你确定返回登录界面吗？", func():
				Dialogs.show_brocast(get_tree().current_scene, "单机直进模式已保持当前提督登录态", "green")
			, Callable(), 500, "确 定", "取 消", "提 示")
		"cdkey": _open_cdkey_modal()
		"help_newbie": _open_help_text(title, str(_cfg.get("help_newbie", "")))
		"help_game": _open_help_text(title, str(_cfg.get("help_game", "")))
		"help_upgrade": _open_help_text(title, str(_cfg.get("help_upgrade", "")))
		"notice":
			_open_help_text("本服公告", "《舰娘 · 涅槃》离线单机原版复刻版\n\n1. 底栏「战斗」8 大玩法已全线打通。\n2. 母港「功能」全系（分解/再造工厂/背包/任务/奖励/好友/图鉴/攻略）已全面上线。\n3. 福利兑换码：JNNIRVANA 或 VIP666（可在攻略→兑换码中免费领取200钻+5万资源！）。")


func _open_invite_tabs_modal(inv_tab: int = 1, standalone: bool = false) -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 160; ov.mouse_filter = Control.MOUSE_FILTER_PASS; add_child(ov); _sub_modal = ov

	# 严格按 UIInviteTabs.xml: Pos LeftBottom(0, 50%-351.5), Content(640, 644) -> 露出母港顶栏与底栏!
	var win := Control.new(); win.position = Vector2(0, 260); win.size = Vector2(640, 644); win.mouse_filter = Control.MOUSE_FILTER_STOP; ov.add_child(win)
	var mid_t: Texture2D = CCL.tex("UIPlay/beijing-mid.png")
	if mid_t != null:
		var np := NinePatchRect.new(); np.texture = mid_t; np.size = win.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 40)
		win.add_child(np)
	var zs_t: Texture2D = CCL.tex("UIDec/zs_diaojia.png")
	if zs_t != null: var zsp := TextureRect.new(); zsp.texture = zs_t; zsp.position = Vector2((640.0 - zs_t.get_width()) * 0.5, -12); zsp.z_index = 15; win.add_child(zsp)
	var close_cb: Callable = (func(): close_requested.emit()) if standalone else _close_sub
	Dialogs._make_btn(win, "idInvBack", "", Vector2(20.0, -68.0), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, close_cb).z_index = 18

	var tn4: Texture2D = CCL.tex("UIPlay/tab-nor4.png"); var ts4: Texture2D = CCL.tex("UIPlay/tab-sel4.png")
	for pair in [[1, "邀请好友", 128.0], [2, "接受邀请", 338.0]]:
		var tid: int = pair[0]
		var tb := TextureButton.new(); tb.texture_normal = ts4 if inv_tab == tid else tn4; tb.texture_pressed = ts4
		tb.ignore_texture_size = true; tb.stretch_mode = TextureButton.STRETCH_SCALE
		tb.position = Vector2(pair[2], -70.0); tb.size = Vector2(190, 68); tb.z_index = 12
		tb.pressed.connect(func(): if inv_tab != tid: _open_invite_tabs_modal(tid, standalone))
		win.add_child(tb)
		var lb: Label = SubPanels.make_lb(tb, pair[1], Vector2(0, 4), tb.size, 26, "FFFFFF" if inv_tab == tid else "CCCCCC", true, false, "UIFont/30haohan.fnt")
		lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	var inv_cnt: int = int(_st.get("invited_cnt", 0))
	var claimed_arr: Array = _st.get("inv_claimed", [])

	if inv_tab == 1:
		# 严格按 UIInviteList.xml:15-38 -> FormMain_scale.png (582x50), #F8E3B8 浅米金 + #F0FFFC 白值!
		var bar := Control.new(); bar.position = Vector2(29, 20); bar.size = Vector2(582, 50); win.add_child(bar)
		var fms: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_scale.png")
		if fms == null: fms = CCL.tex("UIPlay/di2.png")
		if fms != null:
			var npd := NinePatchRect.new(); npd.texture = fms; npd.size = bar.size
			for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: npd.set_patch_margin(s, 14)
			bar.add_child(npd)
		SubPanels.make_lb(bar, "我的邀请码:", Vector2(12, 10), Vector2(130, 30), 23, "F8E3B8")
		SubPanels.make_lb(bar, "2FF69CE2", Vector2(142, 9), Vector2(180, 32), 25, "F0FFFC")
		SubPanels.make_lb(bar, "已邀请好友:", Vector2(394, 10), Vector2(130, 30), 23, "F8E3B8")
		SubPanels.make_lb(bar, str(inv_cnt), Vector2(522, 9), Vector2(54, 32), 25, "F0FFFC")

		var sc := ScrollContainer.new(); sc.position = Vector2(10, 76); sc.size = Vector2(620, 546); sc.clip_contents = true
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		win.add_child(sc); _v_scroll = sc
		var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(620, 0); vb.add_theme_constant_override("separation", 4); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

		var cbg: Texture2D = CCL.tex("UICellBack/cellBack_Style2_nor.png")
		for req_n in range(1, 6):
			var row := Control.new(); row.custom_minimum_size = Vector2(620, 128); row.size = Vector2(620, 128); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
			if cbg != null: var bsp := TextureRect.new(); bsp.texture = cbg; bsp.position = Vector2((620.0 - cbg.get_width()) * 0.5, 0); bsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(bsp)

			# 真实「来远号」头像 (156501003) + 原版银紫 UISimpleItemBase 框!
			var ic_h := Control.new(); ic_h.position = Vector2(38, 16); ic_h.size = Vector2(94, 94); row.add_child(ic_h)
			var b0 := TextureRect.new(); b0.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; b0.texture = CCL.tex("UIPlay/110x110card.png"); b0.size = ic_h.size; ic_h.add_child(b0)
			var b1 := TextureRect.new(); b1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; b1.texture = CCL.tex("UIPlay/bj-orange.png"); b1.position = Vector2(3, 3); b1.size = Vector2(88, 88); ic_h.add_child(b1)
			var b2 := TextureRect.new(); b2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; b2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; b2.texture = CCL.tex("Cards/head/156501003.png"); b2.position = Vector2(5, 5); b2.size = Vector2(84, 84); ic_h.add_child(b2)
			var b3 := TextureRect.new(); b3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; b3.texture = CCL.tex("UIIcon/iconKuang/prop-orange.png"); b3.size = ic_h.size; ic_h.add_child(b3)

			# 严格按 UIInviteListItemCell.xml:37-49 精确配色与位置 (#FFFFFF 白名描边 / #F8E3B8 浅米金描述 / 纯 0/1 进度)!
			var nm_l: Label = SubPanels.make_lb(row, "来远号", Vector2(150, 12), Vector2(260, 30), 25, "FFFFFF")
			nm_l.add_theme_constant_override("outline_size", 2); nm_l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
			SubPanels.make_lb(row, "邀请%d名好友等级达到30级" % req_n, Vector2(150, 52), Vector2(300, 26), 20, "F8E3B8")
			var done_n: int = mini(inv_cnt, req_n)
			SubPanels.make_lb(row, "进度：%d/%d" % [done_n, req_n], Vector2(150, 84), Vector2(160, 26), 20, "6DFF66" if done_n >= req_n else "FF4444")

			# 严格按 UIInviteListItemCell.lua:39-50 原版三大状态贴图 (taken.png / canfinish.png / doing.png)!
			var is_cl: bool = claimed_arr.has(req_n)
			if is_cl:
				var tk_t: Texture2D = CCL.tex("UIPlay/Active/taken.png")
				if tk_t != null: var tsp := TextureRect.new(); tsp.texture = tk_t; tsp.position = Vector2(526.0 - tk_t.get_width() * 0.5, 76.0 - tk_t.get_height() * 0.5); row.add_child(tsp)
				else: SubPanels.make_lb(row, "已领取", Vector2(468, 56), Vector2(116, 30), 22, "6DFF66", true)
			elif inv_cnt >= req_n:
				var r_cap: int = req_n
				var cf_rel: String = "UIPlay/Task/canfinish.png" if CCL.tex("UIPlay/Task/canfinish.png") != null else "UIPlay/btn-2-nor.png"
				var cf_t: Texture2D = CCL.tex(cf_rel)
				var cf_sz: Vector2 = cf_t.get_size() if cf_t != null else Vector2(114, 42)
				Dialogs._make_btn(row, "idInvGet_%d" % req_n, "" if cf_rel.ends_with("canfinish.png") else "领 取",
					Vector2(526.0 - cf_sz.x * 0.5, 76.0 - cf_sz.y * 0.5), cf_sz, cf_rel, cf_rel, cf_rel, "UIFont/25haohan.fnt", 21, func():
					var arr: Array = _st.get("inv_claimed", [])
					arr.append(r_cap); _st["inv_claimed"] = arr; _save_state()
					_account.call("s8_recruit_cards", 0, 0, [156501003])
					_open_invite_tabs_modal(1, standalone)
					Dialogs.show_brocast(get_tree().current_scene, "领取邀请奖励成功！获得【来远号】×1！", "green")
				)
			else:
				var do_t: Texture2D = CCL.tex("UIPlay/Task/doing.png")
				if do_t != null: var dsp := TextureRect.new(); dsp.texture = do_t; dsp.position = Vector2(526.0 - do_t.get_width() * 0.5, 76.0 - do_t.get_height() * 0.5); row.add_child(dsp)
				else: SubPanels.make_lb(row, "进行中...", Vector2(466, 66), Vector2(124, 30), 22, "FFFFFF", true)
	else:
		# 严格按 UIInviteAccept.xml: 原版广告图 guanggaotu.png + FormMain_scale + 输入框 + 「接受邀请」按钮!
		var gg1: Texture2D = CCL.tex("UIPlay/Task/guanggaotu.png")
		if gg1 != null: var s1 := TextureRect.new(); s1.texture = gg1; s1.position = Vector2((640.0 - gg1.get_width()) * 0.5, 44); win.add_child(s1)
		var ed_box := Control.new(); ed_box.position = Vector2(30, 486); ed_box.size = Vector2(580, 88); win.add_child(ed_box)
		var fms2: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_scale.png")
		if fms2 != null:
			var np2 := NinePatchRect.new(); np2.texture = fms2; np2.size = ed_box.size
			for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np2.set_patch_margin(s, 14)
			ed_box.add_child(np2)
		var ed := LineEdit.new(); ed.position = Vector2(18, 18); ed.size = Vector2(360, 52); ed.placeholder_text = "输入好友邀请码 (如 2FF69CE2)"
		var sb := StyleBoxFlat.new(); sb.bg_color = Color(0.05, 0.14, 0.22, 0.95); sb.border_color = Color(0.28, 0.75, 0.9, 1.0); sb.set_border_width_all(2); sb.set_corner_radius_all(6)
		ed.add_theme_stylebox_override("normal", sb); ed.add_theme_font_size_override("font_size", 22); ed.add_theme_color_override("font_color", Color("FFFFFF")); ed_box.add_child(ed)
		Dialogs._make_btn(ed_box, "idAccInv", "接受邀请", Vector2(394, 12), Vector2(172, 64), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, func():
			var code: String = ed.text.strip_edges().to_upper()
			if code.length() < 4: Dialogs.show_brocast(get_tree().current_scene, "请输入有效邀请码！", "red"); return
			if bool(_st.get("accepted_invite", false)): Dialogs.show_brocast(get_tree().current_scene, "你已经接受过邀请了！", "red"); return
			_st["accepted_invite"] = true
			_st["invited_cnt"] = int(_st.get("invited_cnt", 0)) + 1
			_save_state()
			_account.call("s9d_trade", {"gold_gain": 100, "money_gain": 30000})
			_open_invite_tabs_modal(1, standalone)
			Dialogs.show_brocast(get_tree().current_scene, "接受邀请成功！获得钻石 +100、资源 +30000，已激活来远号领取资格！", "green")
		)

func _open_voice_modal() -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 160; ov.mouse_filter = Control.MOUSE_FILTER_STOP; add_child(ov); _sub_modal = ov
	var dm := ColorRect.new(); dm.color = Color(0, 0, 0, 0.62); dm.size = ov.size; ov.add_child(dm)
	var box := Control.new(); box.position = Vector2(55, 290); box.size = Vector2(530, 390); ov.add_child(box)
	var kb := NinePatchRect.new(); kb.texture = CCL.tex("UIPlay/kb-scale.png"); kb.size = box.size
	for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: kb.set_patch_margin(s, 48)
	box.add_child(kb)
	SubPanels.make_lb(box, "系统设置 · 音量开关", Vector2(40, 22), Vector2(450, 36), 26, "FFD15F", true)
	Dialogs._make_btn(box, "idVCl", "", Vector2(460, -22), Vector2(75, 77), "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "", 20, _close_sub)

	var bgm_on: bool = bool(_st.get("bgm", true)); var sfx_on: bool = bool(_st.get("sfx", true))
	SubPanels.make_lb(box, "背景音乐", Vector2(74, 112), Vector2(180, 36), 25, "FFFFFF")
	Dialogs._make_btn(box, "idBgmTgl", "开 启" if bgm_on else "已静音", Vector2(290, 100), Vector2(160, 56), "UIPlay/btn-1-nor.png" if bgm_on else "UIPlay/btn-2-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 23, func():
		_st["bgm"] = not bgm_on; _save_state()
		AudioServer.set_bus_mute(0, (not bool(_st["bgm"])) and (not bool(_st["sfx"])))
		_open_voice_modal()
	)
	SubPanels.make_lb(box, "游戏音效", Vector2(74, 200), Vector2(180, 36), 25, "FFFFFF")
	Dialogs._make_btn(box, "idSfxTgl", "开 启" if sfx_on else "已静音", Vector2(290, 188), Vector2(160, 56), "UIPlay/btn-1-nor.png" if sfx_on else "UIPlay/btn-2-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 23, func():
		_st["sfx"] = not sfx_on; _save_state()
		AudioServer.set_bus_mute(0, (not bool(_st["bgm"])) and (not bool(_st["sfx"])))
		_open_voice_modal()
	)
	Dialogs._make_btn(box, "idVOk", "确 定", Vector2(178, 294), Vector2(174, 64), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, _close_sub)

func _open_cdkey_modal() -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 160; ov.mouse_filter = Control.MOUSE_FILTER_STOP; add_child(ov); _sub_modal = ov
	var dm := ColorRect.new(); dm.color = Color(0, 0, 0, 0.65); dm.size = ov.size; ov.add_child(dm)
	var box := Control.new(); box.position = Vector2(20, 320); box.size = Vector2(600, 354); ov.add_child(box)
	var kb := NinePatchRect.new(); kb.texture = CCL.tex("UIPlay/k-scale3.png") if CCL.tex("UIPlay/k-scale3.png") != null else CCL.tex("UIPlay/kb-scale.png"); kb.size = box.size
	for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: kb.set_patch_margin(s, 40)
	box.add_child(kb)
	SubPanels.make_lb(box, "兑 换 码", Vector2(120, 20), Vector2(360, 40), 28, "FFD15F", true, false, "UIFont/30haohan.fnt")
	var ed := LineEdit.new(); ed.position = Vector2(100, 128); ed.size = Vector2(400, 56); ed.placeholder_text = "请输入兑换码 (如 JNNIRVANA / VIP666)"
	var sb := StyleBoxFlat.new(); sb.bg_color = Color(0.05, 0.14, 0.22, 0.95); sb.border_color = Color(0.28, 0.75, 0.9, 1.0); sb.set_border_width_all(2); sb.set_corner_radius_all(6)
	ed.add_theme_stylebox_override("normal", sb); ed.add_theme_font_size_override("font_size", 22); ed.add_theme_color_override("font_color", Color("FFFFFF")); box.add_child(ed)
	Dialogs._make_btn(box, "idCdOk", "确 定", Vector2(100, 244), Vector2(174, 68), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, func():
		var code: String = ed.text.strip_edges().to_upper()
		if code in ["JNNIRVANA", "VIP666", "KANCOLLE"]:
			var used: Array = _st.get("used_cdkeys", [])
			if used.has(code): Dialogs.show_brocast(get_tree().current_scene, "该兑换码已领取过！", "red"); return
			used.append(code); _st["used_cdkeys"] = used; _save_state()
			_account.call("s9d_trade", {"gold_gain": 200, "money_gain": 50000})
			_close_sub()
			Dialogs.show_brocast(get_tree().current_scene, "兑换成功！获得钻石 +200、资源 +50000！", "green")
		else:
			Dialogs.show_brocast(get_tree().current_scene, "无效兑换码（试试 JNNIRVANA 或 VIP666）", "red")
	)
	Dialogs._make_btn(box, "idCdNo", "取 消", Vector2(326, 244), Vector2(174, 68), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, _close_sub)

func _open_help_text(title_s: String, raw: String) -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 160; ov.mouse_filter = Control.MOUSE_FILTER_STOP; add_child(ov); _sub_modal = ov
	var dm := ColorRect.new(); dm.color = Color(0, 0, 0, 0.55); dm.size = ov.size; ov.add_child(dm)
	var built: Dictionary = CCL.build_layout("UIHelp", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]; ov.add_child(root)
	for cb in root.find_children("idWinClose", "TextureButton", true, false): (cb as TextureButton).pressed.connect(_close_sub)
	for lb in root.find_children("idMainTitle", "Label", true, false): CCL.set_text(lb as Label, title_s)
	var dv: Control = ids.get("idDescView") as Control
	if dv != null:
		var sc := ScrollContainer.new(); sc.position = dv.position; sc.size = dv.size
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		dv.get_parent().add_child(sc); dv.visible = false; _v_scroll = sc
		var rl := RichTextLabel.new(); rl.bbcode_enabled = true; rl.fit_content = true; rl.scroll_active = false
		rl.custom_minimum_size = Vector2(dv.size.x - 16, 0)
		var tf: Font = CCL.ttf()
		if tf != null: rl.add_theme_font_override("normal_font", tf)
		rl.add_theme_font_size_override("normal_font_size", 23); rl.add_theme_constant_override("line_separation", 10)
		rl.text = _convert_help_rich(raw)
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
			if ci >= 0 and ci + 9 <= tag.length(): out += "[color=#" + tag.substr(ci + 3, 6) + "]"; stack.push_back(true)
			else: stack.push_back(false)
			i = end_i + 1
		else: out += s[i]; i += 1
	while not stack.is_empty():
		if stack.pop_back(): out += "[/color]"
	return out.strip_edges()

func _input(ev: InputEvent) -> void:
	if not is_visible_in_tree() or not is_instance_valid(_v_scroll): return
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
