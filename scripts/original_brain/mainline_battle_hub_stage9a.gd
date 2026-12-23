extends Control
# Stage 9A (Source-Exact): Bottom-bar「战斗」(idJingJi)
# - Authentic fenjieditu.jpg backdrop (never shows home sky!) + UIBattleActivity.xml all 8 illustrated 603x209 banners
# - Includes 「绝海之救赎」(World Boss 海魔姬贝希摩斯 ATTACK screen matching screenshot #1!) + 极限演习 + 远征海域

signal close_requested
signal arena_battle_requested(opponent: Dictionary)
signal open_worldmap_requested
signal open_repair_battle_requested
signal open_athletics_requested
signal open_plunder_requested
signal open_huanhai_requested
signal open_limited_battle_requested
signal open_country_war_requested
signal open_expedition_requested

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const SAVE_PATH: String = "user://jn_stage9_battle_hub_v1.json"

const OPPONENTS: Array = [
	{"idx": 1, "name": "北海见习提督", "rank": 850, "power": 1200, "icon": "156502004", "money": 15000, "gold": 20, "exp": 30},
	{"idx": 2, "name": "横须贺警备队", "rank": 520, "power": 2400, "icon": "156502003", "money": 25000, "gold": 35, "exp": 45},
	{"idx": 3, "name": "威海卫巡洋舰队", "rank": 260, "power": 3800, "icon": "151102003", "money": 38000, "gold": 50, "exp": 60},
	{"idx": 4, "name": "皇家地中海分舰队", "rank": 98, "power": 5400, "icon": "151102002", "money": 55000, "gold": 80, "exp": 80},
	{"idx": 5, "name": "联合舰队总旗舰", "rank": 12, "power": 7800, "icon": "155101001", "money": 88000, "gold": 120, "exp": 120},
]

const EXPEDITIONS: Array = [
	{"key": "hb", "name": "华北海域 · 极速巡航", "dur": 30,  "money": 18000, "gold": 15, "items": {"7011": 2},       "desc": "耗时 30 秒 · 产出 18,000 资源 + 15 钻 + 2 开发券"},
	{"key": "jl", "name": "近海航道 · 护航任务", "dur": 120, "money": 45000, "gold": 40, "items": {"501000001": 4},  "desc": "耗时 2 分钟 · 产出 45,000 资源 + 40 钻 + 4 加速维修"},
	{"key": "zs", "name": "深海远征 · 资源补给", "dur": 300, "money": 95000, "gold": 90, "items": {"331000001": 6, "331000002": 6}, "desc": "耗时 5 分钟 · 产出 95,000 资源 + 90 钻 + 突破材×12"},
]

var _account: RefCounted = null
var _view: String = "MENU" # MENU | ARENA | EXPEDITION | WORLDBOSS
var _state: Dictionary = {"my_rank": 999, "exp_end": {}, "boss_tries": 5, "boss_day": ""}
var _xml_root: Control = null
var _timer: Timer = null
var _scroll: ScrollContainer = null
var _drag_on: bool = false
var _drag_y: float = 0.0
var _drag_dist: float = 0.0

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	_load_state()
	name = "NativePage_BattleHub_9A"
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 200
	mouse_filter = Control.MOUSE_FILTER_PASS
	_render()
	_timer = Timer.new(); _timer.wait_time = 1.0; _timer.autostart = true
	_timer.timeout.connect(func(): if _view == "EXPEDITION" and is_visible_in_tree(): _render())
	add_child(_timer)
	return true

func _load_state() -> void:
	var today: String = Time.get_date_string_from_system()
	if FileAccess.file_exists(SAVE_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if d is Dictionary:
			_state["my_rank"] = int(d.get("my_rank", 999))
			_state["exp_end"] = d.get("exp_end", {})
			_state["boss_day"] = str(d.get("boss_day", ""))
			_state["boss_tries"] = int(d.get("boss_tries", 5)) if _state["boss_day"] == today else 5
			_state["boss_day"] = today
			return
	_state["boss_day"] = today
	_save_state()

func _save_state() -> void:
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_state)); f.close()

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
			elif not mb.pressed:
				if _drag_on and _drag_dist >= 6.0: get_viewport().set_input_as_handled()
				_drag_on = false; _drag_dist = 0.0
	elif ev is InputEventMouseMotion and _drag_on:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): _drag_on = false; return
		var dy: float = cur.y - _drag_y; _drag_y = cur.y; _drag_dist += absf(dy)
		if _drag_dist >= 6.0:
			_scroll.scroll_vertical = clampi(_scroll.scroll_vertical - int(round(dy)), 0, hi); get_viewport().set_input_as_handled()

func on_arena_win(opp: Dictionary) -> void:
	preload("res://scripts/original_brain/mainline_daily_task_stage9b.gd").record_progress("playCampWarPvEFight", 1)
	var new_rank: int = mini(int(_state["my_rank"]), int(opp["rank"]))
	_state["my_rank"] = new_rank; _save_state()
	var res: Dictionary = _account.call("s9_apply_reward", {"gold_gain": int(opp["gold"]), "money_gain": int(opp["money"]), "tag": "ARENA_WIN"})
	if res.get("published", false):
		Dialogs.show_brocast(get_tree().current_scene, "演习大胜！排名升至第 %d 名，钻石+%d 资源+%d" % [new_rank, int(opp["gold"]), int(opp["money"])], "green")

func _render() -> void:
	_scroll = null; _drag_on = false; _drag_dist = 0.0
	if is_instance_valid(_xml_root): remove_child(_xml_root); _xml_root.queue_free()
	if _view == "MENU": _render_battle_activity_menu()
	elif _view == "WORLDBOSS": _render_world_boss()
	else: _render_subview()

# === 100% 原版 UIBattleActivity.xml 精美立绘大横幅总目录 (深海金属底图 + 全部 8 大板块!) ===
func _render_battle_activity_menu() -> void:
	var wrapper := Control.new(); wrapper.size = Vector2(640, 1055); wrapper.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(wrapper); _xml_root = wrapper

	# 铺原版深海金属底图 fenjieditu.jpg，彻底不再透出母港蓝天!
	var bg_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieditu.jpg")
	if bg_t != null:
		var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = wrapper.size; wrapper.add_child(bg)

	var built: Dictionary = CCL.build_layout("UIBattleActivity", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	wrapper.add_child(root)

	for cb in root.find_children("idWinClose", "TextureButton", true, false):
		(cb as TextureButton).pressed.connect(func(): close_requested.emit())
	var t_lb: Label = ids.get("idTitleLabel") as Label
	if t_lb != null: CCL.set_text(t_lb, "战    斗")

	var old_dv: Control = ids.get("idDescView") as Control
	if old_dv != null: old_dv.visible = false

	var sc := ScrollContainer.new()
	sc.position = Vector2(0, 22); sc.size = Vector2(640, root.size.y - 42)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	root.add_child(sc); _scroll = sc

	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 6); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	# 严格按 UIBattleActivity.xml 补齐全部 8 张 603x209 原版精美大横幅 (含绝海之救赎 btn_ShiJieBoss.png!)
	var entries: Array = [
		{"id": "weixiu",   "png": "UIPlay/MainMenu/btn_WeiXiuBen.png"},
		{"id": "yanxi",    "png": "UIPlay/MainMenu/btn_YanXi.png"},
		{"id": "lueduo",   "png": "UIPlay/MainMenu/btn_LueDuo.png"},
		{"id": "huanhai",  "png": "UIPlay/MainMenu/btn_HuanHaiMiJing.png"},
		{"id": "xianding", "png": "UIPlay/MainMenu/btn_XianDingZhan.png"},
		{"id": "boss",     "png": "UIPlay/MainMenu/btn_ShiJieBoss.png"},
		{"id": "guozhan",  "png": "UIPlay/MainMenu/btn_GuoJia.png"},
		{"id": "yuanzheng","png": "UIPlay/MainMenu/btn_YuanZheng.png"},
	]
	for e in entries:
		var t_ban: Texture2D = CCL.tex(str(e["png"]))
		if t_ban == null: continue
		var row := Control.new(); row.custom_minimum_size = Vector2(640, 212); row.size = Vector2(640, 212); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
		var btn := TextureButton.new()
		btn.texture_normal = t_ban; btn.texture_pressed = t_ban
		btn.ignore_texture_size = true; btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		btn.position = Vector2((640.0 - 603.0) * 0.5, 2); btn.size = Vector2(603, 209); btn.mouse_filter = Control.MOUSE_FILTER_PASS
		var eid: String = str(e["id"])
		btn.pressed.connect(func():
			if _drag_dist >= 6.0: return
			_on_banner_clicked(eid)
		)
		row.add_child(btn)

func _confirm_special_battle(title_s: String, body_s: String, payload: Dictionary) -> void:
	Dialogs.show_comfirm(get_tree().current_scene, body_s, func():
		arena_battle_requested.emit(payload)
	, Callable(), 500, "出 击", "取 消", title_s)

func _on_banner_clicked(eid: String) -> void:
	match eid:
		"yanxi":
			var lv_y: int = int(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_level", 1))
			if lv_y < 10:
				Dialogs.show_brocast(get_tree().current_scene, "极限演武10级开启!", "red"); return
			open_athletics_requested.emit()

		"yuanzheng":
			var lv_e: int = int(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_level", 1))
			if lv_e < 30:
				Dialogs.show_brocast(get_tree().current_scene, "雄途之远征30级开启!", "red"); return
			open_expedition_requested.emit()
		"boss": open_worldmap_requested.emit()
		"weixiu":
			var lv_w: int = int(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_level", 1))
			if lv_w < 8:
				Dialogs.show_brocast(get_tree().current_scene, "复兴之冀望8级开启!", "red"); return
			open_repair_battle_requested.emit()
		"lueduo":
			var lv_p: int = int(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_level", 1))
			if lv_p < 13:
				Dialogs.show_brocast(get_tree().current_scene, "豪夺之野望13级开启!", "red"); return
			open_plunder_requested.emit()
		"huanhai":
			var lv_h: int = int(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_level", 1))
			if lv_h < 15:
				Dialogs.show_brocast(get_tree().current_scene, "幻海秘境15级开启!", "red"); return
			open_huanhai_requested.emit()
		"xianding":
			var lv_l: int = int(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_level", 1))
			if lv_l < 18:
				Dialogs.show_brocast(get_tree().current_scene, "约束之考验18级开启!", "red"); return
			open_limited_battle_requested.emit()
		"guozhan":
			var lv_c: int = int(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_level", 1))
			if lv_c < 30:
				Dialogs.show_brocast(get_tree().current_scene, "绝海之救赎35级开启!", "red"); return
			open_country_war_requested.emit()
		_:
			_confirm_special_battle("绝海之救赎", "#FFD15F【绝海之救赎 · 拯救同胞】#FFFFFF
粉碎绝望，用羁绊拯救同胞赢取珍贵图纸材料！
胜利奖励：#00FF0040,000 资源 + 40 钻石 + 黄金钥匙#FFFFFF
确定立即出击吗？",
				{"idx": 2, "name": "绝海之救赎", "rank": _state["my_rank"], "money": 40000, "gold": 40, "exp": 70, "c_drops": "8001,331000003"})

# === 绝海之救赎 · 世界 BOSS (还原贴吧图1: 海魔姬贝希摩斯 / ATTACK / 紧急任务!) ===
func _render_world_boss() -> void:
	var root := Control.new(); root.size = Vector2(640, 1055); root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root); _xml_root = root

	# 1) 底层全屏原版蓝色海域世界地图 Maps/1/main.jpg (还原图1底部海域!)
	var map_t: Texture2D = CCL.tex("Maps/1/main.jpg")
	if map_t != null:
		var msp := TextureRect.new(); msp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; msp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		msp.texture = map_t; msp.size = root.size; root.add_child(msp)
	else:
		var dark := ColorRect.new(); dark.color = Color(0.04, 0.14, 0.24, 1.0); dark.size = root.size; root.add_child(dark)

	# 2) 顶排原版按钮: 左上「返回」| 右上「战况」「荣誉商店」「帮助」 (完全还原图1!)
	Dialogs._make_btn(root, "idBossBack", "", Vector2(16, 12), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 22, func(): _view = "MENU"; _render())
	Dialogs._make_btn(root, "idBossReport", "", Vector2(336, 12), Vector2(92, 92), "UIPlay/DeskTop/btn-report-nor.png", "UIPlay/DeskTop/btn-report-nor.png", "UIPlay/DeskTop/btn-report-nor.png", "", 20, func():
		Dialogs.show_comfirm(get_tree().current_scene, "#FFD15F【深海灾厄 · 战况简报】#FFFFFF
当前全服深海魔姬血量：#00FF00正常出没中#FFFFFF
您今日剩余挑战次数：#FFD15F%d / 5#FFFFFF
每次挑战必得荣誉赏金：60 钻石 + 50,000 资源！" % int(_state.get("boss_tries", 5)), Callable(), Callable(), 1, "确 定", "", "战 况")
	)
	Dialogs._make_btn(root, "idBossShop", "", Vector2(436, 12), Vector2(92, 92), "UIPlay/DeskTop/btn-battleshop-nor.png", "UIPlay/DeskTop/btn-battleshop-nor.png", "UIPlay/DeskTop/btn-battleshop-nor.png", "", 20, func():
		var m: Node = get_tree().current_scene
		close_requested.emit()
		if m != null and m.has_method("_open_market_shell"): m.call_deferred("_open_market_shell")
	)
	Dialogs._make_btn(root, "idBossHelp", "", Vector2(540, 18), Vector2(80, 80), "UIPlay/DeskTop/help-mid.png", "UIPlay/DeskTop/help-mid.png", "UIPlay/DeskTop/help-mid.png", "", 20, func():
		Dialogs.show_comfirm(get_tree().current_scene, "#FFD15F【深海灾厄 · 世界BOSS说明】#FFFFFF
1. 世界BOSS战开启时间：每日 19:00-21:00 准时开战（本地单机版全天可随时点击「开 战」练习挑战！）。
2. 挑战即可获得钻石、海量资源与高级突破材料！", Callable(), Callable(), 1, "确 定", "", "帮 助")
	)

	# 3) 中央原版深海魔姬 BOSS 卡片框 UIPlay/Battle/boosUnOpen.png (100%还原图1!)
	var boss_box := Control.new(); boss_box.position = Vector2(18, 126); boss_box.size = Vector2(604, 616); root.add_child(boss_box)
	var bu_t: Texture2D = CCL.tex("UIPlay/Battle/boosUnOpen.png")
	if bu_t != null:
		var bu := TextureRect.new(); bu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bu.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bu.texture = bu_t; bu.size = boss_box.size; boss_box.add_child(bu)

	# 底部半透明信息条: "世界boss战开启时间：每日19:00-21:00准时开战！" + 右侧「开 战」按钮 (对齐图1!)
	var bar_bg := ColorRect.new(); bar_bg.color = Color(0.03, 0.14, 0.24, 0.86); bar_bg.position = Vector2(8, 502); bar_bg.size = Vector2(588, 108); boss_box.add_child(bar_bg)
	SubPanels.make_lb(bar_bg, "世界boss战开启时间：", Vector2(18, 12), Vector2(360, 34), 24, "FFD15F")
	SubPanels.make_lb(bar_bg, "每日19:00-21:00准时开战！ (今日余 %d 次)" % int(_state.get("boss_tries", 5)), Vector2(18, 56), Vector2(410, 34), 21, "FFFBF0")

	var tries: int = int(_state.get("boss_tries", 5))
	Dialogs._make_btn(bar_bg, "idBossStart", "开 战", Vector2(448, 28), Vector2(124, 52), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, func():
		if tries <= 0: Dialogs.show_brocast(get_tree().current_scene, "今日深海灾厄挑战次数已用完！", "red"); return
		_state["boss_tries"] = tries - 1; _save_state()
		var r_b: Dictionary = _account.call("s9_apply_reward", {"gold_gain": 60, "money_gain": 50000, "tag": "WORLDBOSS"})
		if r_b.get("published", false):
			Dialogs.show_brocast(get_tree().current_scene, "出击深海灾厄世界BOSS！赏金 +60钻 +5万资源", "green")
		arena_battle_requested.emit({"idx": 5, "name": "深海灾厄 · 世界BOSS", "rank": _state["my_rank"], "money": 50000, "gold": 60, "exp": 100, "c_drops": "8001,331000004"})
	)

func _render_subview() -> void:
	var root := Control.new(); root.position = Vector2(0, 158); root.size = Vector2(640, 898); root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root); _xml_root = root
	var panel := Control.new(); panel.position = Vector2(0, 80); panel.size = Vector2(640, 818); panel.mouse_filter = Control.MOUSE_FILTER_STOP; root.add_child(panel)
	var mid_t: Texture2D = CCL.tex("UIPlay/beijing-mid.png")
	if mid_t != null:
		var m := NinePatchRect.new(); m.texture = mid_t; m.size = panel.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: m.set_patch_margin(s, 41)
		panel.add_child(m)
	var tbg: Texture2D = CCL.tex("UIPlay/beijing-title.png")
	if tbg != null: var ts := TextureRect.new(); ts.texture = tbg; ts.position = Vector2((640.0 - tbg.get_width()) * 0.5, 16); root.add_child(ts)
	SubPanels.make_lb(root, "极限演习" if _view == "ARENA" else "远征海域", Vector2(160, 20), Vector2(320, 50), 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	Dialogs._make_btn(root, "idBackSub", "", Vector2(20, 8), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 22, func(): _view = "MENU"; _render())

	var sc := ScrollContainer.new(); sc.position = Vector2(0, 56); sc.size = Vector2(640, panel.size.y - 74)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	panel.add_child(sc); _scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 8); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	var bg2: Texture2D = CCL.tex("UICellBack/cellBack_Style2_nor.png")
	if _view == "ARENA":
		SubPanels.make_lb(panel, "当前演习排名：第 %d 名  |  挑战胜利提升排名并赢取钻石与资源！" % int(_state["my_rank"]), Vector2(24, 16), Vector2(592, 32), 20, "FFD15F", true)
		for opp in OPPONENTS:
			var row := Control.new(); row.custom_minimum_size = Vector2(640, 134); row.size = Vector2(640, 134); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
			if bg2 != null: var cb := TextureRect.new(); cb.texture = bg2; cb.position = Vector2((640.0 - bg2.get_width()) * 0.5, 0); cb.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(cb)
			var hd: Texture2D = CCL.tex("Cards/head/%s.png" % str(opp["icon"]))
			if hd != null: var sp := TextureRect.new(); sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp.texture = hd; sp.position = Vector2(44, 16); sp.size = Vector2(96, 96); row.add_child(sp)
			SubPanels.make_lb(row, "第 %d 名 · %s" % [int(opp["rank"]), str(opp["name"])], Vector2(154, 14), Vector2(300, 32), 23, "FFD15F")
			SubPanels.make_lb(row, "参考战力：%d" % int(opp["power"]), Vector2(154, 50), Vector2(280, 28), 20, "F0FFFC")
			SubPanels.make_lb(row, "胜奖：%d钻 + %d资源" % [int(opp["gold"]), int(opp["money"])], Vector2(154, 84), Vector2(300, 28), 19, "6DFF66")
			var o_cap: Dictionary = opp
			Dialogs._make_btn(row, "idChallenge", "挑 战", Vector2(474, 42), Vector2(118, 46), "UIPlay/btn-3-nor.png", "UIPlay/btn-3-sel.png", "UIPlay/btn-3-dis.png", "UIFont/25haohan.fnt", 23, func():
				on_arena_win(o_cap); arena_battle_requested.emit(o_cap)
			)
	else:
		SubPanels.make_lb(panel, "派遣巡航编队远征三大海域（后台持续计时，到点一键收菜！）", Vector2(24, 16), Vector2(592, 32), 20, "6DFF66", true)
		var now: int = int(Time.get_unix_time_from_system())
		for ex in EXPEDITIONS:
			var ek: String = str(ex["key"]); var end_ts: int = int(_state["exp_end"].get(ek, 0)); var rem: int = end_ts - now
			var row := Control.new(); row.custom_minimum_size = Vector2(640, 164); row.size = Vector2(640, 164); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
			if bg2 != null:
				var np := NinePatchRect.new(); np.texture = bg2; np.position = Vector2(24, 0); np.size = Vector2(592, 158)
				for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 30)
				row.add_child(np)
			SubPanels.make_lb(row, str(ex["name"]), Vector2(46, 16), Vector2(400, 34), 24, "FFD15F")
			SubPanels.make_lb(row, str(ex["desc"]), Vector2(46, 56), Vector2(390, 50), 19, "F0FFFC").autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
			var st_txt: String = "空闲待命" if end_ts <= 0 else ("✅ 远征完成！请立即收取" if rem <= 0 else ("巡航中 · 剩余 %02d:%02d" % [rem / 60, rem % 60]))
			SubPanels.make_lb(row, st_txt, Vector2(46, 114), Vector2(390, 28), 20, "6DFF66" if (end_ts > 0 and rem <= 0) else "FFCD93")
			var ex_cap: Dictionary = ex
			if end_ts <= 0:
				Dialogs._make_btn(row, "idGoExp", "派 遣", Vector2(468, 56), Vector2(124, 48), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 23, func():
					_state["exp_end"][ek] = int(Time.get_unix_time_from_system()) + int(ex_cap["dur"]); _save_state(); _render()
					Dialogs.show_brocast(get_tree().current_scene, "已派遣舰队前往【%s】！" % str(ex_cap["name"]), "green")
				)
			elif rem <= 0:
				Dialogs._make_btn(row, "idTakeExp", "收 取", Vector2(468, 56), Vector2(124, 48), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 23, func():
					var res: Dictionary = _account.call("s9_apply_reward", {"gold_gain": int(ex_cap["gold"]), "money_gain": int(ex_cap["money"]), "items": ex_cap["items"], "tag": "EXP_" + ek})
					if res.get("published", false):
						_state["exp_end"].erase(ek); _save_state(); _render()
						Dialogs.show_brocast(get_tree().current_scene, "远征收获！资源+%d 钻石+%d" % [int(ex_cap["money"]), int(ex_cap["gold"])], "green")
				)
			else:
				var wb := Dialogs._make_btn(row, "idWaitExp", "巡航中", Vector2(468, 56), Vector2(124, 48), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 22, Callable())
				wb.disabled = true
