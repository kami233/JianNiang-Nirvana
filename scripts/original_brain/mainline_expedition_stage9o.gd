extends Control
# Stage 9O-R2: 100% Pixel-Exact Expedition + ExpeditionSea + UIOtherPlayerInfo + ExpeditionShop
# Matches Tieba reference screenshot #1:
# - Native UIFullWinBackBase header (FM_Left + FormMain_chilun + 30haohan「远  征」+ btn_duihuan)
# - Perspective-scaled sea fleets by remaining time + chuan.png ship + cyan pointer line + Player's OWN ship!
# - Authentic UIOtherPlayerInfo (633x575 40px 9-slice otherInfoBG + rewards + 5 enemy cards + 编队/掠夺!)
# - BottomControl.png with 远征(left), 刷新(far-right x=544), and centered stats!

signal close_requested
signal sea_fullscreen_changed(is_sea: bool)
signal open_form_edit_requested
signal expedition_rob_fight_requested(sea_cfg: Dictionary, target: Dictionary)

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const RewardCat = preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")
const PlayerInfo9I = preload("res://scripts/original_brain/mainline_player_info_stage9i.gd")
const SAVE_PATH: String = "user://jn_stage9o_expedition_v1.json"

const ITEM_YUANZHENGLING: int = 6071
const ITEM_KULOUQI: int = 6072

var _account: RefCounted = null
var _cat: RefCounted = null
var _rcat: RefCounted = null
var _cfg: Dictionary = {}
var _st: Dictionary = {}
var _view: String = "MAP" # "MAP" | "SEA" | "SHOP"
var _cur_sea_id: int = 0
var _ui_root: Control = null
var _sub_modal: Control = null
var _targets: Array = []
var _refresh_cd_until: float = 0.0
var _sel_ship_iids: Array[int] = []
var _left_time_lbl: Label = null
var _rob_cd_lbl: Label = null
var _btn_begin: TextureButton = null
var _btn_claim: TextureButton = null
var _v_scroll: ScrollContainer = null
var _drag_on: bool = false
var _drag_y: float = 0.0
var _drag_dist: float = 0.0

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	_cat = Catalog.new()
	_rcat = RewardCat.new(); _rcat.call("load_catalog_i")
	var cp: String = "res://legacy_ui/original_brain/ExpeditionConfig.json"
	if FileAccess.file_exists(cp):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(cp))
		if parsed is Dictionary: _cfg = parsed
	_load_state()
	var saved_tgts: Variant = _st.get("sea_targets", [])
	if saved_tgts is Array and not (saved_tgts as Array).is_empty():
		_targets = saved_tgts
	else:
		_roll_sea_targets()
	name = "NativePage_Expedition_9O"
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 220
	mouse_filter = Control.MOUSE_FILTER_STOP
	_render()
	return true

func _effective_day_key() -> String:
	var dt: Dictionary = Time.get_date_dict_from_unix_time(int(Time.get_unix_time_from_system()) - 4 * 3600)
	return "%04d-%02d-%02d" % [int(dt["year"]), int(dt["month"]), int(dt["day"])]

func _load_state() -> void:
	var dk: String = _effective_day_key()
	if FileAccess.file_exists(SAVE_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if d is Dictionary:
			_st = d
			if str(_st.get("day", "")) != dk:
				_st["day"] = dk; _st["rob_used"] = 0; _save_state()
			if not _st.has("yzb"): _st["yzb"] = 1200
			if not _st.has("active"): _st["active"] = {}
			if not _st.has("req_types"): _st["req_types"] = {"0": [1, 3, 4, 5, 6], "1": [1, 2, 4, 5, 6], "2": [1, 3, 5, 6, 4], "3": [1, 2, 3, 5, 6]}
			return
	_st = {
		"day": dk, "rob_used": 0, "rob_cd_end": 0, "yzb": 1200, "active": {},
		"req_types": {"0": [1, 3, 4, 5, 6], "1": [1, 2, 4, 5, 6], "2": [1, 3, 5, 6, 4], "3": [1, 2, 3, 5, 6]},
	}
	_save_state()

func _save_state() -> void:
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_st)); f.close()

func _get_item_count(iid: int) -> int:
	var raw: Variant = _account.call("account_view").get("state", {}).get("items", [])
	if raw is Dictionary: return int((raw as Dictionary).get(str(iid), 0))
	if raw is Array:
		for it in raw:
			if it is Dictionary and int(it.get("m_item_id", it.get("id", 0))) == iid:
				return int(it.get("m_quantity", it.get("num", 0)))
	return 0

func _sea_cfg(sea_id: int) -> Dictionary:
	for s in _cfg.get("seas", []):
		if int(s["sea_id"]) == sea_id: return s
	return _cfg.get("seas", [{}])[0]

func _fmt_hms(sec: int) -> String:
	var s: int = maxi(0, sec)
	return "%02d:%02d:%02d" % [s / 3600, (s % 3600) / 60, s % 60]

func _fmt_duration(sec: int) -> String:
	var h: int = sec / 3600
	var m: int = (sec % 3600) / 60
	return ("%d小时" % h) + (("%d分钟" % m) if m > 0 else "")

func _process(_dt: float) -> void:
	if _view != "SEA": return
	var now: int = int(Time.get_unix_time_from_system())
	var act: Dictionary = _st.get("active", {}).get(str(_cur_sea_id), {})
	var end_ts: int = int(act.get("end_ts", 0))
	var rem: int = maxi(0, end_ts - now) if end_ts > 0 else 0
	if is_instance_valid(_left_time_lbl): _left_time_lbl.text = _fmt_hms(rem)
	if is_instance_valid(_btn_begin) and is_instance_valid(_btn_claim):
		if end_ts > 0 and rem <= 0:
			_btn_begin.visible = false; _btn_claim.visible = true
		elif end_ts > 0 and rem > 0:
			_btn_begin.visible = true; _btn_begin.disabled = true; _btn_claim.visible = false
		else:
			_btn_begin.visible = true; _btn_begin.disabled = false; _btn_claim.visible = false
	if is_instance_valid(_rob_cd_lbl):
		var r_rem: int = maxi(0, int(_st.get("rob_cd_end", 0)) - now)
		_rob_cd_lbl.visible = (r_rem > 0)
		if r_rem > 0: _rob_cd_lbl.text = "再次掠夺时间: %02d:%02d" % [r_rem / 60, r_rem % 60]

func on_expedition_rob_finished(sea_cfg: Dictionary, target: Dictionary, won: bool) -> void:
	_load_state()
	var now: int = int(Time.get_unix_time_from_system())
	if won:
		var used: int = int(_st.get("rob_used", 0))
		if used >= 5: _account.call("s9d_trade", {"consume_items": {str(ITEM_KULOUQI): 1}})
		_st["rob_used"] = used + 1
		_st["rob_cd_end"] = now + 600
		var t_nm_hit: String = str(target.get("name", ""))
		for _ti in range(_targets.size()):
			if str(_targets[_ti].get("name", "")) == t_nm_hit:
				_targets[_ti]["robbed"] = mini(3, int(_targets[_ti].get("robbed", 0)) + 1)
				break
		_st["sea_targets"] = _targets
		var bonus_m: int = int(target.get("rob_money", 2400))
		var bonus_g: int = int(target.get("rob_gold", 1))
		var bonus_yzb: int = int(target.get("rob_yzb", 28))
		_st["yzb"] = int(_st.get("yzb", 0)) + bonus_yzb
		_save_state()
		var pay: Dictionary = {"money_gain": bonus_m}
		if bonus_g > 0: pay["gold_gain"] = bonus_g
		_account.call("s9d_trade", pay)
		_cur_sea_id = int(sea_cfg.get("sea_id", 0))
		_view = "SEA"; _render()
		Dialogs.show_brocast(get_tree().current_scene, "海面掠夺成功！夺得资源 +%d、钻石 +%d、功勋币 +%d！" % [bonus_m, bonus_g, bonus_yzb], "green")
	else:
		_cur_sea_id = int(sea_cfg.get("sea_id", 0))
		_view = "SEA"; _render()
		Dialogs.show_brocast(get_tree().current_scene, "掠夺未能击破对方舰队（主动掠夺失败无损失）", "yellow")

func _roll_sea_targets() -> void:
	# 按原版「剩余时间越长越远越小，越短越近越大」生成 6 个深度分层目标!
	var pool: Array = [
		{"name": "paran",      "lv": 46, "icon": "0", "cap": 3658, "baoji": true,  "form": "防御型", "rem": 1480, "robbed": 0, "ships": [155101001, 143301001, 141101001, 146501002, 145102001]},
		{"name": "太平洋商船", "lv": 78, "icon": "1", "cap": 5460, "baoji": false, "form": "攻击型", "rem": 3120, "robbed": 1, "ships": [151101001, 141101002, 141101003, 146501001, 145102001]},
		{"name": "深蓝远征队", "lv": 101,"icon": "2", "cap": 6820, "baoji": true,  "form": "攻击型", "rem": 2650, "robbed": 0, "ships": [151102002, 155101001, 141101004, 146501003, 143301001]},
		{"name": "皇家补给舰", "lv": 44, "icon": "3", "cap": 3190, "baoji": false, "form": "防御型", "rem": 2880, "robbed": 0, "ships": [141101005, 141102001, 146501004, 146501005, 145102001]},
		{"name": "北洋护航团", "lv": 38, "icon": "4", "cap": 2980, "baoji": false, "form": "防御型", "rem": 920,  "robbed": 1, "ships": [146501001, 146501002, 141101001, 143301001, 141101002]},
		{"name": "黄金航道队", "lv": 52, "icon": "5", "cap": 4950, "baoji": true,  "form": "攻击型", "rem": 420,  "robbed": 0, "ships": [151101001, 156502004, 151102002, 141101003, 145102001]},
	]
	pool.shuffle()
	# 6 档纵深 X/Y 与透视缩放: 越靠上(远)越小，越靠下(近)越大!
	var slots: Array = [
		{"x": 44.0,  "y": 195.0, "sc": 0.54}, # 最远(剩余时间最长)
		{"x": 286.0, "y": 175.0, "sc": 0.62},
		{"x": 498.0, "y": 210.0, "sc": 0.58},
		{"x": 115.0, "y": 325.0, "sc": 0.74}, # 中距
		{"x": 438.0, "y": 370.0, "sc": 0.80},
		{"x": 236.0, "y": 540.0, "sc": 0.94}, # 最近(即将完成收获!)
	]
	pool.sort_custom(func(a, b): return int(a["rem"]) > int(b["rem"]))
	_targets = []
	for i in range(mini(slots.size(), pool.size())):
		var e: Dictionary = (pool[i] as Dictionary).duplicate(true)
		e["x"] = slots[i]["x"]; e["y"] = slots[i]["y"]; e["scale"] = slots[i]["sc"]
		var mult: float = 0.35 if bool(e["baoji"]) else 0.24
		e["rob_money"] = int(round(10000.0 * mult))
		e["rob_gold"] = 1 if bool(e["baoji"]) else 0
		e["rob_yzb"] = int(round(100.0 * mult))
		_targets.append(e)
	_st["sea_targets"] = _targets; _save_state()

func _close_sub() -> void:
	if is_instance_valid(_sub_modal): remove_child(_sub_modal); _sub_modal.queue_free(); _sub_modal = null
	_v_scroll = null

func _render() -> void:
	_close_sub()
	if is_instance_valid(_ui_root): remove_child(_ui_root); _ui_root.queue_free()
	var full_h: float = 1138.0 if _view == "SEA" else 1055.0
	size = Vector2(640.0, full_h)
	z_index = 385 if _view == "SEA" else 220
	sea_fullscreen_changed.emit(_view == "SEA")
	var root := Control.new(); root.size = Vector2(640.0, full_h); root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root); _ui_root = root
	match _view:
		"MAP": _render_four_seas_map(root)
		"SEA": _render_sea_view(root)
		"SHOP": _render_shop_view(root)

# === 通用原版 UIFullWinBackBase 顶栏 (含 FM_Left + FormMain_chilun + 正式 30haohan 标题!) ===
func _mount_full_header(root: Control, title_txt: String, on_back: Callable) -> void:
	var up_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_up.png")
	if up_t != null: var ups := TextureRect.new(); ups.texture = up_t; ups.z_index = 10; root.add_child(ups)
	var tb_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_titile_bk.png")
	if tb_t != null:
		var tb := TextureRect.new(); tb.texture = tb_t; tb.position = Vector2((640.0 - tb_t.get_width()) * 0.5, 4); tb.z_index = 11; root.add_child(tb)
		var tl: Label = SubPanels.make_lb(tb, title_txt, Vector2(0, 6), tb.size, 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
		tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var fm_l: Texture2D = CCL.tex("UIPlay/FormMain/FM_Left.png")
	if fm_l != null: var fl := TextureRect.new(); fl.texture = fm_l; fl.position = Vector2(0, 0); fl.z_index = 12; root.add_child(fl)
	var ch_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_chilun.png")
	if ch_t != null: var cr := TextureRect.new(); cr.texture = ch_t; cr.position = Vector2(640.0 - ch_t.get_width(), 0); cr.z_index = 12; root.add_child(cr)
	Dialogs._make_btn(root, "idBack", "", Vector2(18, 6), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, on_back).z_index = 16

# === 屏 1: 4 海域总图 (UIExpedition.xml: 彻底消除「远征时间:」重叠!) ===
func _render_four_seas_map(root: Control) -> void:
	var bg_t: Texture2D = CCL.tex("UIPlay/DeskTop/otherDi.jpg")
	if bg_t != null:
		var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = root.size; root.add_child(bg)
	_mount_full_header(root, "远  征", func(): close_requested.emit())
	Dialogs._make_btn(root, "idHelpBtn", "", Vector2(552, 8), Vector2(65, 72), "UIPlay/DeskTop/help-mid.png", "UIPlay/DeskTop/help-mid.png", "UIPlay/DeskTop/help-mid.png", "", 20, _open_help_dialog).z_index = 16

	var cur_lv: int = int(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_level", 1))
	var slots_pos: Dictionary = {1: Vector2(20, 120), 2: Vector2(328, 120), 0: Vector2(20, 560), 3: Vector2(328, 560)}
	for s in _cfg.get("seas", []):
		var sid: int = int(s["sea_id"]); var req_lv: int = int(s["open_lv"]); var unlocked: bool = (cur_lv >= req_lv)
		var card := Control.new(); card.position = slots_pos.get(sid, Vector2(20, 120)); card.size = Vector2(292, 424); root.add_child(card)
		var di_t: Texture2D = CCL.tex(str(s["di"]))
		if di_t != null:
			var dsp := TextureRect.new(); dsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; dsp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			dsp.texture = di_t; dsp.size = card.size; if not unlocked: dsp.modulate = Color(0.55, 0.58, 0.62, 1.0)
			dsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; card.add_child(dsp)
		var btn_t: Texture2D = CCL.tex(str(s["btn"]))
		if btn_t != null:
			var bsp := TextureRect.new(); bsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bsp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			bsp.texture = btn_t; bsp.position = Vector2(6, 124); bsp.size = Vector2(280, 266)
			if not unlocked: bsp.modulate = Color(0.65, 0.68, 0.72, 1.0)
			bsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; card.add_child(bsp)

		# 严格对齐 ZSHYBTN/HBHYBTN 上的「远征时间:」右侧，绝不重叠!
		SubPanels.make_lb(card, _fmt_duration(int(s["time"])), Vector2(132, 268), Vector2(140, 26), 21, "7EFF00")
		var d_rt := RichTextLabel.new(); d_rt.bbcode_enabled = false; d_rt.scroll_active = false; d_rt.clip_contents = true
		d_rt.position = Vector2(26, 304); d_rt.size = Vector2(240, 62); d_rt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tf0: Font = CCL.ttf()
		if tf0 != null: d_rt.add_theme_font_override("normal_font", tf0)
		d_rt.add_theme_font_size_override("normal_font_size", 17); d_rt.add_theme_color_override("default_color", Color(str(s["color"])))
		d_rt.text = str(s["desc"]); card.add_child(d_rt)

		if not unlocked:
			SubPanels.make_lb(card, "%d级开启" % req_lv, Vector2(20, 382), Vector2(252, 26), 20, "FF5252", true)
		else:
			var act: Dictionary = _st.get("active", {}).get(str(sid), {})
			if int(act.get("end_ts", 0)) > 0:
				var rem_s: int = maxi(0, int(act["end_ts"]) - int(Time.get_unix_time_from_system()))
				SubPanels.make_lb(card, "可领取奖励！" if rem_s <= 0 else ("远征中 " + _fmt_hms(rem_s)), Vector2(20, 382), Vector2(252, 26), 19, "6DFF66" if rem_s <= 0 else "FFD15F", true)

		var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = card.size; card.add_child(hit)
		var sid_cap: int = sid; var req_cap: int = req_lv
		hit.pressed.connect(func():
			if cur_lv < req_cap: Dialogs.show_brocast(get_tree().current_scene, "此海域%d级开启!" % req_cap, "red"); return
			_cur_sea_id = sid_cap; _view = "SEA"; _render()
		)

# === 屏 2: 海面远征 (100% 对照贴吧图 1: 正式「远征」+ 齿轮返还/兑换 + 远近透视头像+小船+连线 + 自己远征船 + 底部右置刷新!) ===
func _render_sea_view(root: Control) -> void:
	var scfg: Dictionary = _sea_cfg(_cur_sea_id)
	var bg_t: Texture2D = CCL.tex("UIPlay/ExpeditionSea/BG.png")
	if bg_t != null:
		var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = root.size; root.add_child(bg)
	var msk_t: Texture2D = CCL.tex("UIPlay/ExpeditionSea/mask.png")
	if msk_t != null:
		var msp := TextureRect.new(); msp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; msp.texture = msk_t; msp.size = root.size; msp.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(msp)

	_mount_full_header(root, "远  征", func(): _view = "MAP"; _render())
	Dialogs._make_btn(root, "idExchange", "", Vector2(512, 0), Vector2(129, 111),
		"UIPlay/ExpeditionSea/btn_duihuan_nor.png", "UIPlay/ExpeditionSea/btn_duihuan_sel.png", "UIPlay/ExpeditionSea/btn_duihuan_nor.png", "", 20, func():
		_view = "SHOP"; _render()
	).z_index = 16

	# 海面 6 艘其他提督舰队 (无名字、Lv 嵌底部六边形槽、按剩余时间远近缩放 + 右下 chuan.png + 青色指向线!)
	for tgt in _targets:
		var t_cap: Dictionary = tgt
		_spawn_sea_fleet_marker(root, Vector2(float(tgt["x"]), float(tgt["y"])), float(tgt["scale"]),
			"Cards/head/head-%s.png" % str(tgt["icon"]), int(tgt["lv"]), bool(tgt["baoji"]), false, func():
			_open_other_player_info_modal(scfg, t_cap)
		)

	# 若玩家正在本海域远征中，海面上实时显示你自己的同步头像 + 小船 + 指向线 (按你剩余时间决定远近大小!)
	var my_act: Dictionary = _st.get("active", {}).get(str(_cur_sea_id), {})
	if int(my_act.get("end_ts", 0)) > 0:
		var now_s: int = int(Time.get_unix_time_from_system())
		var tot_s: float = maxf(1.0, float(scfg.get("time", 3600)))
		var rem_s: float = clampf(float(int(my_act["end_ts"]) - now_s), 0.0, tot_s)
		var prog: float = 1.0 - (rem_s / tot_s) # 0=刚出发(远小), 1=快完成(近大!)
		var my_y: float = lerpf(240.0, 580.0, prog)
		var my_sc: float = lerpf(0.66, 1.00, prog)
		var my_lv: int = int(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_level", 32))
		_spawn_sea_fleet_marker(root, Vector2(310.0, my_y), my_sc, PlayerInfo9I.current_head_rel(), my_lv, true, true, func():
			if rem_s <= 0.0:
				_claim_expedition_reward(scfg)
			else:
				Dialogs.show_brocast(get_tree().current_scene, "我方舰队正在【%s】远征中，剩余时间 %s" % [str(scfg["name"]), _fmt_hms(int(rem_s))], "green")
		)

	# 底部控制栏 BottomControl.png (完全对照贴吧图 1: 左「远征/领奖」| 中「掠夺次数/倒计时 + 钻石/资源」| 最右「刷新」!)
	var bc_t: Texture2D = CCL.tex("UIPlay/Expedition/BottomControl.png")
	var bc_h: float = float(bc_t.get_height()) if bc_t != null else 142.0
	var bot := Control.new(); bot.position = Vector2(0, root.size.y - bc_h); bot.size = Vector2(640, bc_h); bot.z_index = 18; bot.mouse_filter = Control.MOUSE_FILTER_STOP; root.add_child(bot)
	if bc_t != null: var bsp := TextureRect.new(); bsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bsp.texture = bc_t; bsp.size = bot.size; bot.add_child(bsp)

	_btn_begin = Dialogs._make_btn(bot, "idBeginBtn", "", Vector2(4, bc_h - 128.0), Vector2(92, 126),
		"UIPlay/Expedition/btn_yuanzheng_nor.png", "UIPlay/Expedition/btn_yuanzheng_sel.png", "UIPlay/Expedition/btn_yuanzheng_gray.png", "", 20, func():
		_open_dispatch_modal(scfg)
	)
	_btn_claim = Dialogs._make_btn(bot, "idClaimBtn", "", Vector2(4, bc_h - 128.0), Vector2(92, 126),
		"UIPlay/Expedition/btn_lingjiang_nor.png", "UIPlay/Expedition/btn_lingjiang_sel.png", "UIPlay/Expedition/btn_lingjiang_nor.png", "", 20, func():
		_claim_expedition_reward(scfg)
	)
	_btn_claim.visible = false

	# 精准坐进 BottomControl.png 左侧青色方框容器 (x=126..350, y=52..118)!
	var used_r: int = int(_st.get("rob_used", 0))
	if used_r < 5:
		SubPanels.make_lb(bot, "今日剩余掠夺次数:", Vector2(128, 62), Vector2(166, 22), 18, "FFD15F")
		SubPanels.make_lb(bot, str(5 - used_r), Vector2(294, 62), Vector2(44, 22), 18, "F0FFFC")
	else:
		SubPanels.make_lb(bot, "骷髅旗: %d" % _get_item_count(ITEM_KULOUQI), Vector2(128, 62), Vector2(180, 22), 18, "9BE651")
	SubPanels.make_lb(bot, "远征剩余时间:", Vector2(128, 92), Vector2(126, 22), 18, "FFD15F")
	_left_time_lbl = SubPanels.make_lb(bot, "00:00:00", Vector2(252, 92), Vector2(98, 22), 18, "F0FFFC")
	_rob_cd_lbl = SubPanels.make_lb(bot, "", Vector2(128, 114), Vector2(220, 20), 16, "ADFF5C")
	_rob_cd_lbl.visible = false

	# 精准坐进 BottomControl.png 右侧青色方框容器 (x=378..528, y=52..118)!
	var acc_r: Dictionary = _account.call("account_view").get("state", {}).get("resources", {})
	var g_ic: Texture2D = CCL.tex("UIPlay/gold.png"); var m_ic: Texture2D = CCL.tex("UIPlay/prop-money.png")
	if g_ic != null: var sg := TextureRect.new(); sg.texture = g_ic; sg.position = Vector2(382, 60); bot.add_child(sg)
	SubPanels.make_lb(bot, str(int(acc_r.get("m_gold", 0))), Vector2(418, 60), Vector2(114, 24), 18, "F0FFFC")
	if m_ic != null: var sm := TextureRect.new(); sm.texture = m_ic; sm.position = Vector2(382, 94); bot.add_child(sm)
	SubPanels.make_lb(bot, str(int(acc_r.get("m_money", 0))), Vector2(418, 94), Vector2(114, 24), 18, "F0FFFC")

	# 最右侧原版「刷 新」按钮 (对齐贴吧图 1 最右下!)
	Dialogs._make_btn(bot, "idRefreshSea", "", Vector2(544, bc_h - 128.0), Vector2(92, 126),
		"UIPlay/Expedition/btn_refresh_nor.png", "UIPlay/Expedition/btn_refresh_sel.png", "UIPlay/Expedition/btn_refresh_nor.png", "", 20, func():
		var now_s: float = float(Time.get_ticks_msec()) / 1000.0
		if now_s < _refresh_cd_until: Dialogs.show_brocast(get_tree().current_scene, "操作过快,请稍后再试!", "red"); return
		_refresh_cd_until = now_s + 2.0
		_roll_sea_targets(); _render()
	)

func _spawn_sea_fleet_marker(root: Control, pos: Vector2, sc: float, head_rel: String, lv: int, is_baoji: bool, is_me: bool, on_tap: Callable) -> void:
	var holder := Control.new(); holder.position = pos; holder.size = Vector2(160, 175); holder.scale = Vector2(sc, sc)
	root.add_child(holder)

	# 100% 严格代入 TLYuanzheng_A_zuobiao001.xml:190-216 原版相对坐标!
	# - 头像容器 (head_wrap) 居中 (76, 56), scale=0.72 -> 六角槽底缘 y ≈ 108!
	# - yuanzheng_xian.png (93x27) 放在 (44, 106) -> 横顶沿严格与六角槽底缘相切、右下尖端 (137, 133) 直扎船身!
	# - yuanzheng_chuan.png (31x73) 放在 (124, 92) -> 船身中心正接节点线末端!
	# 严格按 001B 时间轴: 层级 head(4) > line(2, scale 0.75) > ship(1, scale 0.75)!
	var x_t: Texture2D = CCL.tex("UIPlay/ExpeditionSea/yuanzheng_xian.png")
	if x_t != null:
		var xsp := TextureRect.new(); xsp.texture = x_t; xsp.position = Vector2(58, 112); xsp.scale = Vector2(0.75, 0.75); xsp.z_index = 2
		xsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; holder.add_child(xsp)
	var ch_t: Texture2D = CCL.tex("UIPlay/ExpeditionSea/yuanzheng_chuan.png")
	if ch_t == null: ch_t = CCL.tex("UIPlay/Expedition/chuan.png")
	if ch_t != null:
		var csp := TextureRect.new(); csp.texture = ch_t; csp.position = Vector2(126, 108); csp.scale = Vector2(0.75, 0.75); csp.z_index = 1
		csp.mouse_filter = Control.MOUSE_FILTER_IGNORE; holder.add_child(csp)

	var head_w := Control.new(); head_w.position = Vector2(24, 2); head_w.size = Vector2(143, 147); head_w.scale = Vector2(0.74, 0.74); head_w.z_index = 4
	head_w.mouse_filter = Control.MOUSE_FILTER_IGNORE; holder.add_child(head_w)
	var ht: Texture2D = CCL.tex("UIPlay/ExpeditionSea/headBg_baoji.png" if is_baoji else "UIPlay/ExpeditionSea/headBg_putong.png")
	if ht != null:
		var hsp := TextureRect.new(); hsp.texture = ht; hsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; head_w.add_child(hsp)
	var av: Texture2D = CCL.tex(head_rel)
	if av != null:
		var asp := TextureRect.new(); asp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; asp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		asp.texture = av; asp.position = Vector2(14, 18); asp.size = Vector2(115, 90); asp.mouse_filter = Control.MOUSE_FILTER_IGNORE; head_w.add_child(asp)
	var lv_m: Label = SubPanels.make_lb(head_w, "Lv%d" % lv, Vector2(26, 118), Vector2(92, 22), 18, "6DFF66" if is_me else "FFFBF0", true, false, "UIFont/zhujiemiantili20haowei.fnt")
	lv_m.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	var tw: Tween = holder.create_tween().set_loops()
	tw.tween_property(holder, "position:y", pos.y - 5.0 * sc, 1.2).set_trans(Tween.TRANS_SINE)
	tw.tween_property(holder, "position:y", pos.y + 4.0 * sc, 1.2).set_trans(Tween.TRANS_SINE)

	var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = Vector2(150, 150); holder.add_child(hit)
	hit.pressed.connect(on_tap)

# === ★ 100% 原版 UIOtherPlayerInfo 掠夺详情弹窗 (633x575, 对照贴吧图 1 正中!) ===
func _open_other_player_info_modal(scfg: Dictionary, tgt: Dictionary) -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1138); ov.z_index = 150; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var dm_t: Texture2D = CCL.tex("UIPlay/screencover.png")
	if dm_t != null: var dm := NinePatchRect.new(); dm.texture = dm_t; dm.size = ov.size; ov.add_child(dm)
	else: var dm2 := ColorRect.new(); dm2.color = Color(0, 0, 0, 0.58); dm2.size = ov.size; ov.add_child(dm2)

	var box := Control.new(); box.position = Vector2(3.5, 414.0); box.size = Vector2(633, 575); ov.add_child(box)
	var o_bg: Texture2D = CCL.tex("UIPlay/Expedition/otherInfoBG.png")
	if o_bg != null:
		var np := NinePatchRect.new(); np.texture = o_bg; np.size = box.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 40)
		box.add_child(np)

	var ic_c: String = "UIPlay/ExpeditionSea/infoClose_nor.png" if CCL.tex("UIPlay/ExpeditionSea/infoClose_nor.png") != null else "UIPlay/btn-closedlg.png"
	var ic_s: String = "UIPlay/ExpeditionSea/infoClose_sel.png" if CCL.tex("UIPlay/ExpeditionSea/infoClose_sel.png") != null else ic_c
	Dialogs._make_btn(box, "idOpiClose", "", Vector2(562, 20), Vector2(48, 48), ic_c, ic_s, ic_c, "", 18, _close_sub)

	# 左上：目标头像 + Lv + 名字
	var ht: Texture2D = CCL.tex("UIPlay/ExpeditionSea/headBg_baoji.png" if bool(tgt["baoji"]) else "UIPlay/ExpeditionSea/headBg_putong.png")
	if ht != null: var hsp := TextureRect.new(); hsp.texture = ht; hsp.position = Vector2(32, 32); box.add_child(hsp)
	var av: Texture2D = CCL.tex("Cards/head/head-%s.png" % str(tgt["icon"]))
	if av != null:
		var asp := TextureRect.new(); asp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; asp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		asp.texture = av; asp.position = Vector2(48, 46); asp.size = Vector2(118, 92); box.add_child(asp)
	var lv_opi: Label = SubPanels.make_lb(box, "LV%d" % int(tgt["lv"]), Vector2(44, 148), Vector2(118, 22), 19, "FFFBF0", true, false, "UIFont/zhujiemiantili20haowei.fnt"); lv_opi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	SubPanels.make_lb(box, str(tgt["name"]), Vector2(30, 182), Vector2(150, 28), 23, "F0FFFC", true)

	# 右上：剩余时间 / 被劫次数 0/3 / 掠夺获得(资源/钻石/功勋币)!
	SubPanels.make_lb(box, "剩余时间:", Vector2(218, 46), Vector2(116, 28), 23, "FFD15F")
	SubPanels.make_lb(box, _fmt_hms(int(tgt.get("rem", 1480))), Vector2(334, 46), Vector2(180, 28), 23, "F0FFFC")
	SubPanels.make_lb(box, "被劫次数:", Vector2(218, 84), Vector2(116, 28), 23, "FFD15F")
	SubPanels.make_lb(box, "%d/3" % int(tgt.get("robbed", 0)), Vector2(334, 84), Vector2(120, 28), 23, "F0FFFC")
	SubPanels.make_lb(box, "掠夺获得:", Vector2(218, 122), Vector2(116, 28), 23, "FFD15F")

	var m_t: Texture2D = CCL.tex("UIPlay/prop-money.png")
	var g_t: Texture2D = CCL.tex("UIPlay/prop-gold.png") if CCL.tex("UIPlay/prop-gold.png") != null else CCL.tex("UIPlay/gold.png")
	var y_t: Texture2D = CCL.tex("UIPlay/expeditionIcon.png") if CCL.tex("UIPlay/expeditionIcon.png") != null else CCL.tex("UIPlay/fame.png")
	if m_t != null: var sm := TextureRect.new(); sm.texture = m_t; sm.position = Vector2(334, 124); box.add_child(sm)
	SubPanels.make_lb(box, str(int(tgt.get("rob_money", 2400))), Vector2(374, 122), Vector2(140, 28), 23, "F0FFFC")
	if g_t != null: var sg := TextureRect.new(); sg.texture = g_t; sg.position = Vector2(334, 158); box.add_child(sg)
	SubPanels.make_lb(box, str(int(tgt.get("rob_gold", 1))), Vector2(374, 156), Vector2(140, 28), 23, "F0FFFC")
	if y_t != null: var sy := TextureRect.new(); sy.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sy.texture = y_t; sy.position = Vector2(334, 192); sy.size = Vector2(30, 30); box.add_child(sy)
	SubPanels.make_lb(box, str(int(tgt.get("rob_yzb", 28))), Vector2(374, 192), Vector2(140, 28), 23, "F0FFFC")

	# 分隔线 1 & 对方编队 5 船 + 战斗力
	var sl_t: Texture2D = CCL.tex("UIPlay/ExpeditionSea/slipLine.png")
	if sl_t != null: var sl1 := TextureRect.new(); sl1.texture = sl_t; sl1.position = Vector2(28, 226); box.add_child(sl1)
	SubPanels.make_lb(box, "对方编队:", Vector2(28, 248), Vector2(114, 28), 23, "FFD15F")
	SubPanels.make_lb(box, str(tgt.get("form", "防御型")), Vector2(142, 248), Vector2(120, 28), 23, "F0FFFC")
	SubPanels.make_lb(box, "战斗力:", Vector2(394, 248), Vector2(88, 28), 23, "FFD15F")
	SubPanels.make_lb(box, str(int(tgt.get("cap", 3658))), Vector2(482, 248), Vector2(124, 28), 23, "F0FFFC")

	var e_ships: Array = tgt.get("ships", [155101001, 143301001, 141101001, 146501002, 145102001])
	for si in range(mini(5, e_ships.size())):
		_draw_card_cell(box, Vector2(28.0 + si * 116.0, 290.0), 106.0, int(e_ships[si]), maxi(1, int(tgt["lv"]) - si * 3))

	if sl_t != null: var sl2 := TextureRect.new(); sl2.texture = sl_t; sl2.position = Vector2(28, 412); box.add_child(sl2)

	# 底部「编  队」与「掠  夺」双原版按钮 (UIOtherPlayerInfo.xml:32-45!)
	Dialogs._make_btn(box, "idOpiForm", "编  队", Vector2(100, 460), Vector2(174, 68), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, func():
		_close_sub(); open_form_edit_requested.emit()
	)
	Dialogs._make_btn(box, "idOpiRob", "掠  夺", Vector2(358, 460), Vector2(174, 68), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, func():
		var now: int = int(Time.get_unix_time_from_system())
		var r_rem: int = maxi(0, int(_st.get("rob_cd_end", 0)) - now)
		if r_rem > 0: Dialogs.show_brocast(get_tree().current_scene, "掠夺冷却中，请等待 %02d:%02d" % [r_rem / 60, r_rem % 60], "red"); return
		var used_r: int = int(_st.get("rob_used", 0))
		if used_r >= 5 and _get_item_count(ITEM_KULOUQI) <= 0:
			Dialogs.show_brocast(get_tree().current_scene, "今日免费掠夺次数已用尽且缺少骷髅旗！", "red"); return
		_close_sub()
		expedition_rob_fight_requested.emit(scfg, tgt)
	)

func _claim_expedition_reward(scfg: Dictionary) -> void:
	var k: String = str(_cur_sea_id)
	var act: Dictionary = _st.get("active", {}).get(k, {})
	if act.is_empty(): return
	var m_gain: int = int(act.get("money", int(scfg["money"])))
	var g_gain: int = int(act.get("gold", int(scfg["gold"])))
	var y_gain: int = int(act.get("yzb", int(scfg["yzb"])))
	_st["active"].erase(k); _st["yzb"] = int(_st.get("yzb", 0)) + y_gain; _save_state()
	var pay: Dictionary = {"money_gain": m_gain}
	if g_gain > 0: pay["gold_gain"] = g_gain
	_account.call("s9d_trade", pay)
	_render()
	Dialogs.show_comfirm(get_tree().current_scene, "#FFD15F【远征凯旋 · 收获结算】#FFFFFF\n获得资源：#00FF00+%d#FFFFFF  钻石：#00FF00+%d#FFFFFF  功勋币：#FFD15F+%d#FFFFFF" % [m_gain, g_gain, y_gain], Callable(), Callable(), 1, "确 定", "", "远征奖励")

# === 派船远征弹窗 ===
func _open_dispatch_modal(scfg: Dictionary) -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 140; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var dm := ColorRect.new(); dm.color = Color(0, 0, 0, 0.62); dm.size = ov.size; ov.add_child(dm)
	var mid_t: Texture2D = CCL.tex("UIPlay/beijing-mid.png")
	var panel := Control.new(); panel.position = Vector2(0, 84); panel.size = Vector2(640, 960); ov.add_child(panel)
	if mid_t != null:
		var np := NinePatchRect.new(); np.texture = mid_t; np.size = panel.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 40)
		panel.add_child(np)
	Dialogs._make_btn(panel, "idDpClose", "", Vector2(18, -54), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, _close_sub).z_index = 20
	SubPanels.make_lb(panel, "派遣远征舰队 · " + str(scfg["name"]), Vector2(96, -44), Vector2(448, 42), 26, "FFD15F", true)

	var o_bg: Texture2D = CCL.tex("UIPlay/Expedition/otherInfoBG.png")
	var top_b := Control.new(); top_b.position = Vector2(8, 16); top_b.size = Vector2(624, 420); panel.add_child(top_b)
	if o_bg != null:
		var np1 := NinePatchRect.new(); np1.texture = o_bg; np1.size = top_b.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np1.set_patch_margin(s, 40)
		top_b.add_child(np1)
	var sc := ScrollContainer.new(); sc.position = Vector2(18, 16); sc.size = Vector2(588, 388); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	top_b.add_child(sc); _v_scroll = sc
	var grid := GridContainer.new(); grid.columns = 5; grid.add_theme_constant_override("h_separation", 10); grid.add_theme_constant_override("v_separation", 10); grid.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(grid)

	var all_cards: Array = _account.call("account_view").get("state", {}).get("cards", [])
	var cards_by_iid: Dictionary = {}
	var tk_t: Texture2D = CCL.tex("UIPlay/SignIn/taken.png")
	for c in all_cards:
		var ciid: int = int(c.get("m_card_inst_id", 0)); var cid: int = int(c.get("m_card_id", 0))
		var cc: Dictionary = _cat.call("config", "Cards", cid) if _cat != null else {}
		if int(cc.get("c_profession", 1)) == 7: continue
		cards_by_iid[ciid] = c
		var is_sel: bool = _sel_ship_iids.has(ciid)
		var cell := Control.new(); cell.custom_minimum_size = Vector2(108, 108); cell.size = Vector2(108, 108); cell.mouse_filter = Control.MOUSE_FILTER_PASS; grid.add_child(cell)
		_draw_card_cell(cell, Vector2.ZERO, 108.0, cid, int(c.get("m_level", 1)))
		if is_sel and tk_t != null: var tk := TextureRect.new(); tk.texture = tk_t; tk.position = Vector2(16, 16); tk.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(tk)
		var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = cell.size; hit.mouse_filter = Control.MOUSE_FILTER_PASS; cell.add_child(hit)
		hit.pressed.connect(func():
			if _drag_dist >= 8.0: return
			if _sel_ship_iids.has(ciid): _sel_ship_iids.erase(ciid)
			elif _sel_ship_iids.size() < 5: _sel_ship_iids.append(ciid)
			else: Dialogs.show_brocast(get_tree().current_scene, "单次远征最多派遣5艘舰娘！", "red"); return
			_open_dispatch_modal(scfg)
		)

	var bot_b := Control.new(); bot_b.position = Vector2(8, 444); bot_b.size = Vector2(624, 420); panel.add_child(bot_b)
	if o_bg != null:
		var np2 := NinePatchRect.new(); np2.texture = o_bg; np2.size = bot_b.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np2.set_patch_margin(s, 40)
		bot_b.add_child(np2)

	var req_arr: Array = _st.get("req_types", {}).get(str(_cur_sea_id), [1, 3, 4, 5, 6])
	var add_m: float = 0.0; var add_g: float = 0.0; var add_y: float = 0.0
	var sp_t: Texture2D = CCL.tex("UIPlay/110x110special.png")
	for si in range(5):
		var sx: float = 28.0 + si * 116.0; var sy: float = 42.0
		var req_p: int = int(req_arr[si]) if si < req_arr.size() else 1
		if si < _sel_ship_iids.size() and cards_by_iid.has(_sel_ship_iids[si]):
			var cd: Dictionary = cards_by_iid[_sel_ship_iids[si]]
			var cid2: int = int(cd.get("m_card_id", 0))
			var cc2: Dictionary = _cat.call("config", "Cards", cid2) if _cat != null else {}
			var p2: int = int(cc2.get("c_profession", int(str(cid2).substr(2, 1)) if str(cid2).length() >= 3 else 1))
			_draw_card_cell(bot_b, Vector2(sx, sy), 102.0, cid2, int(cd.get("m_level", 1)))
			if p2 == req_p:
				if sp_t != null: var ssp := TextureRect.new(); ssp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ssp.texture = sp_t; ssp.position = Vector2(sx, sy); ssp.size = Vector2(102, 102); bot_b.add_child(ssp)
				var md: Dictionary = _cfg.get("matches", {}).get(str(p2), {})
				var av_f: float = float(md.get("add", 0.0))
				for wt in md.get("types", []):
					if wt == "money": add_m += av_f
					elif wt == "gold": add_g += av_f
					elif wt == "yzb": add_y += av_f
		else:
			var emp := TextureRect.new(); emp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; emp.texture = CCL.tex("UIPlay/110x110card.png"); emp.position = Vector2(sx, sy); emp.size = Vector2(102, 102); bot_b.add_child(emp)
			var pt_ic: Texture2D = CCL.tex("UIIcon/Profession/%d.png" % clampi(req_p, 1, 8))
			if pt_ic != null: var psp := TextureRect.new(); psp.texture = pt_ic; psp.position = Vector2(sx + 68, sy + 4); bot_b.add_child(psp)

	var bonus_txt: String = "奖励加成："
	if add_m > 0: bonus_txt += "资源+%d%%  " % int(round(add_m * 100.0))
	if add_g > 0: bonus_txt += "钻石+%d%%  " % int(round(add_g * 100.0))
	if add_y > 0: bonus_txt += "功勋币+%d%%" % int(round(add_y * 100.0))
	if add_m == 0 and add_g == 0 and add_y == 0: bonus_txt += "按槽位右上推荐舰型上阵可获额外加成！"
	SubPanels.make_lb(bot_b, bonus_txt, Vector2(28, 168), Vector2(568, 32), 20, "6DFF66" if (add_m + add_g + add_y) > 0 else "FFD15F", true)

	var yzl_n: int = _get_item_count(ITEM_YUANZHENGLING)
	var gold_n: int = int(_account.call("account_view").get("state", {}).get("resources", {}).get("m_gold", 0))
	SubPanels.make_lb(bot_b, "远征令: %d (耗1)" % yzl_n, Vector2(64, 240), Vector2(210, 26), 19, "F0FFFC", true)
	SubPanels.make_lb(bot_b, "钻石: %d (耗5)" % gold_n, Vector2(350, 240), Vector2(210, 26), 19, "F0FFFC", true)
	Dialogs._make_btn(bot_b, "idRefProp", "道具刷新", Vector2(96, 276), Vector2(146, 48), "UIPlay/btn-2-nor.png", "UIPlay/btn-2-sel.png", "UIPlay/btn-2-dis.png", "UIFont/20haohan.fnt", 20, func():
		if yzl_n < 1: Dialogs.show_brocast(get_tree().current_scene, "远征令不足！", "red"); return
		_account.call("s9d_trade", {"consume_items": {str(ITEM_YUANZHENGLING): 1}})
		_refresh_req_types(); _sel_ship_iids.clear(); _open_dispatch_modal(scfg)
	)
	Dialogs._make_btn(bot_b, "idRefGold", "钻石刷新", Vector2(382, 276), Vector2(146, 48), "UIPlay/btn-2-nor.png", "UIPlay/btn-2-sel.png", "UIPlay/btn-2-dis.png", "UIFont/20haohan.fnt", 20, func():
		if gold_n < 5: Dialogs.show_brocast(get_tree().current_scene, "钻石不足！", "red"); return
		_account.call("s9d_trade", {"gold_cost": 5})
		_refresh_req_types(); _sel_ship_iids.clear(); _open_dispatch_modal(scfg)
	)

	Dialogs._make_btn(panel, "idGoExp", "开始远征", Vector2((640.0 - 174.0) * 0.5, 878), Vector2(174, 68),
		"UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 25, func():
		if _sel_ship_iids.is_empty(): Dialogs.show_brocast(get_tree().current_scene, "未选择远征舰娘，无法远征！", "red"); return
		var now_s: int = int(Time.get_unix_time_from_system())
		_st["active"][str(_cur_sea_id)] = {
			"end_ts": now_s + int(scfg["time"]),
			"money": int(round(float(scfg["money"]) * (1.0 + add_m))),
			"gold": int(round(float(scfg["gold"]) * (1.0 + add_g))),
			"yzb": int(round(float(scfg["yzb"]) * (1.0 + add_y))),
			"ships": _sel_ship_iids.duplicate(),
		}
		_save_state(); _close_sub(); _render()
		Dialogs.show_brocast(get_tree().current_scene, "已派遣舰队前往【%s】执行 %s 远征！" % [str(scfg["name"]), _fmt_duration(int(scfg["time"]))], "green")
	)

func _refresh_req_types() -> void:
	var pool: Array[int] = [1, 2, 3, 4, 5, 6]
	var arr: Array[int] = []
	for _i in range(5): arr.append(pool[randi() % pool.size()])
	_st["req_types"][str(_cur_sea_id)] = arr; _save_state()

# === 屏 3: 功勋商店 (43 条原版真品!) ===
func _render_shop_view(root: Control) -> void:
	var bg_t: Texture2D = CCL.tex("UIPlay/DeskTop/otherDi.jpg")
	if bg_t != null: var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = root.size; root.add_child(bg)
	_mount_full_header(root, "远征兑换", func(): _view = "SEA"; _render())

	SubPanels.make_lb(root, "当前拥有功勋币：%d" % int(_st.get("yzb", 0)), Vector2(40, 102), Vector2(560, 32), 24, "FFD15F", true)
	var dt_t: Texture2D = CCL.tex("UIPlay/FB/diTuBg.png")
	if dt_t != null:
		var dt := NinePatchRect.new(); dt.texture = dt_t; dt.position = Vector2(16, 142); dt.size = Vector2(608, 886)
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: dt.set_patch_margin(s, 22)
		root.add_child(dt)

	var sc := ScrollContainer.new(); sc.position = Vector2(10, 152); sc.size = Vector2(620, 864); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	root.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(620, 0); vb.add_theme_constant_override("separation", 4); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	var bb_t: Texture2D = CCL.tex("UIPlay/FB/battleBack.png")
	for it in _cfg.get("shop", []):
		var row := Control.new(); row.custom_minimum_size = Vector2(620, 154); row.size = Vector2(620, 154); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
		if bb_t != null: var bsp := TextureRect.new(); bsp.texture = bb_t; bsp.position = Vector2((620.0 - bb_t.get_width()) * 0.5, 0); bsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(bsp)
		SubPanels.make_lb(row, "功勋:%d" % int(it["price"]), Vector2(46, 10), Vector2(150, 26), 20, "FFD15F")
		_draw_shop_icon(row, Vector2(46, 46), 92.0, int(it["item_id"]))
		SubPanels.make_lb(row, str(it["name"]), Vector2(158, 42), Vector2(280, 30), 22, "BDFFF1")
		SubPanels.make_lb(row, str(it["desc"]), Vector2(158, 78), Vector2(280, 48), 17, "FFFFFF")
		var it_cap: Dictionary = it
		Dialogs._make_btn(row, "idBuy_%d" % int(it["idx"]), "兑 换", Vector2(448, 56), Vector2(140, 56), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 22, func():
			if _drag_dist >= 8.0: return
			var pr: int = int(it_cap["price"])
			if int(_st.get("yzb", 0)) < pr: Dialogs.show_brocast(get_tree().current_scene, "功勋币不足！需要 %d" % pr, "red"); return
			Dialogs.show_comfirm(get_tree().current_scene, "#FFFFFF消耗 #FFD15F%d 功勋币#FFFFFF 兑换 #00FF00【%s】#FFFFFF？" % [pr, str(it_cap["name"])], func():
				var s_id: String = str(int(it_cap["item_id"]))
				var ok_d: bool = false
				if s_id.length() == 9 and s_id.begins_with("6"): ok_d = bool(_account.call("s9d_trade", {"gain_chips": {s_id: 1}}).get("published", false))
				else: ok_d = bool(_account.call("s9d_trade", {"gain_items": {s_id: 1}}).get("published", false))
				if not ok_d: return
				_st["yzb"] = int(_st.get("yzb", 0)) - pr; _save_state(); _render()
				Dialogs.show_brocast(get_tree().current_scene, "兑换成功！获得【%s】×1" % str(it_cap["name"]), "green")
			, Callable(), 500, "确 定", "取 消", "功勋兑换")
		)

func _draw_card_cell(parent: Node, pos: Vector2, sz: float, cid: int, lv: int) -> void:
	var box := Control.new(); box.position = pos; box.size = Vector2(sz, sz); box.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(box)
	var cc: Dictionary = _cat.call("config", "Cards", cid) if _cat != null else {}
	var col: String = str(cc.get("color", "orange" if str(cid).begins_with("15") else "purple"))
	var ic: String = str(cc.get("c_icon", str(cid)))
	var p_i: int = int(cc.get("c_profession", int(str(cid).substr(2, 1)) if str(cid).length() >= 3 else 1))
	var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = box.size; box.add_child(bk)
	var gd: Texture2D = CCL.tex("UIPlay/bj-%s.png" % col)
	if gd != null: var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(3, 3); s1.size = box.size - Vector2(6, 6); box.add_child(s1)
	var it: Texture2D = CCL.tex("Cards/head/%s.png" % ic)
	if it != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = it; s2.position = Vector2(6, 6); s2.size = box.size - Vector2(12, 12); box.add_child(s2)
	var fr: Texture2D = CCL.tex("UIIcon/iconKuang/equie-%s.png" % col)
	if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = box.size; box.add_child(s3)
	var pt: Texture2D = CCL.tex("UIIcon/Profession/%d.png" % clampi(p_i, 1, 8))
	if pt != null: var psp := TextureRect.new(); psp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; psp.texture = pt; psp.position = Vector2(sz - 24, 2); psp.size = Vector2(22, 22); box.add_child(psp)
	SubPanels.make_lb(box, str(lv), Vector2(6, sz - 24), Vector2(44, 22), 18, "FFFBF0", false, false, "UIFont/zhujiemiantili20haowei.fnt")

func _draw_shop_icon(parent: Node, pos: Vector2, sz: float, iid: int) -> void:
	var box := Control.new(); box.position = pos; box.size = Vector2(sz, sz); box.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(box)
	var s: String = str(iid); var col: String = "purple"; var rel: String = ""
	if s.length() == 9 and s.begins_with("6"):
		var cc: Dictionary = _cat.call("config", "Cards", int("1" + s.substr(1))) if _cat != null else {}
		rel = "Cards/head/%s.png" % str(cc.get("c_icon", "1" + s.substr(1))); col = "orange" if s[1] == "5" else "purple"
	elif s.length() == 9 and s.begins_with("4"):
		var fc: Dictionary = _cat.call("config", "Fabaos", int("2" + s.substr(1))) if _cat != null else {}
		rel = "Fabaos/MiniFabaos/%s.png" % str(fc.get("c_icon", "2" + s.substr(1))); col = str(fc.get("color", "purple" if s[1] == "4" else "blue"))
	else:
		var info: Dictionary = _rcat.call("lookup_i", iid) if _rcat != null else {}
		if not info.is_empty(): col = str(info.get("color", "blue")); rel = str(info.get("icon", "")).trim_prefix("Res/")
		else: rel = "Items/MiniItems/%d.png" % iid; col = "blue"
	var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = box.size; box.add_child(bk)
	var gd: Texture2D = CCL.tex("UIPlay/bj-%s.png" % col)
	if gd != null: var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(2, 2); s1.size = box.size - Vector2(4, 4); box.add_child(s1)
	var it: Texture2D = CCL.tex(rel)
	if it != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = it; s2.position = Vector2(5, 5); s2.size = box.size - Vector2(10, 10); box.add_child(s2)
	if s.length() == 9 and s.begins_with("6"):
		var sl: Texture2D = CCL.tex("UIPlay/item-soul.png")
		if sl != null: var ss := TextureRect.new(); ss.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ss.texture = sl; ss.size = box.size; box.add_child(ss)
	elif s.length() == 9 and s.begins_with("4"):
		var scr: Texture2D = CCL.tex("UIPlay/item-scroll.png")
		if scr != null: var srs := TextureRect.new(); srs.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; srs.texture = scr; srs.size = box.size; box.add_child(srs)
	var fr: Texture2D = CCL.tex("UIIcon/iconKuang/prop-%s.png" % col)
	if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = box.size; box.add_child(s3)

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
		dv.get_parent().add_child(sc); dv.visible = false; _v_scroll = sc
		var rl := RichTextLabel.new(); rl.bbcode_enabled = true; rl.fit_content = true; rl.scroll_active = false
		rl.custom_minimum_size = Vector2(dv.size.x - 16, 0)
		var tf: Font = CCL.ttf()
		if tf != null: rl.add_theme_font_override("normal_font", tf)
		rl.add_theme_font_size_override("normal_font_size", 24); rl.add_theme_constant_override("line_separation", 10)
		rl.text = _convert_help_rich(str(_cfg.get("help", "")))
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
