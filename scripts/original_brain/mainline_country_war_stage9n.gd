extends Control
# Stage 9N: 100% Source-Aligned CountryWar (底栏战斗 → 绝海之救赎 4-Screen Suite)
# Matches UICountryWarTZ + UIFutureCampaign + UICountryWarSelectGQ + UICountryWarSelectRole + countryScene.lua!

signal close_requested
signal country_war_fight_launch_requested(day_cfg: Dictionary, stage_cfg: Dictionary)

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const RewardCat = preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")
const SAVE_PATH: String = "user://jn_stage9n_country_war_v1.json"

const COUNTRY_TABS: Array = [
	{"idx": 0, "cid": -1, "name": "所有"},
	{"idx": 1, "cid": 1,  "name": "中国"},
	{"idx": 2, "cid": 3,  "name": "美国"},
	{"idx": 3, "cid": 2,  "name": "日本"},
	{"idx": 4, "cid": 4,  "name": "德国"},
	{"idx": 5, "cid": 5,  "name": "英国"},
	{"idx": 6, "cid": 6,  "name": "法国"},
	{"idx": 7, "cid": 7,  "name": "意大利"},
]

var _account: RefCounted = null
var _cat: RefCounted = null
var _rcat: RefCounted = null
var _cfg: Dictionary = {}
var _country_map: Dictionary = {}
var _st: Dictionary = {}
var _view: String = "BOSS" # "BOSS" | "FUTURE" | "STAGES" | "SELECT_ROLE"
var _ui_root: Control = null
var _future_idx: int = 0
var _cur_stage: Dictionary = {}
var _country_tab_idx: int = 0
var _sel_card_iids: Array[int] = []
var _form_mode: int = 6 # 6=攻 / 7=防
var _v_scroll: ScrollContainer = null
var _drag_on: bool = false
var _drag_y: float = 0.0
var _drag_dist: float = 0.0

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	_cat = Catalog.new()
	_rcat = RewardCat.new(); _rcat.call("load_catalog_i")
	var cmp: String = "res://legacy_ui/original_brain/CardCountryMap.json"
	if FileAccess.file_exists(cmp):
		var cp_p: Variant = JSON.parse_string(FileAccess.get_file_as_string(cmp))
		if cp_p is Dictionary: _country_map = cp_p
	var cp: String = "res://legacy_ui/original_brain/CountryWarConfig.json"
	if FileAccess.file_exists(cp):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(cp))
		if parsed is Dictionary: _cfg = parsed
	_load_state()
	_init_default_selected_cards()
	name = "NativePage_CountryWar_9N"
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 220
	mouse_filter = Control.MOUSE_FILTER_STOP
	_render()
	return true

func _card_country(cid: int) -> int:
	if _country_map.has(str(cid)): return int(_country_map[str(cid)])
	var base_id: int = cid - ((cid % 1000) / 100) * 100 - ((cid % 100) / 10) * 10
	return int(_country_map.get(str(base_id), 0))

func _today_weekday() -> int:
	var w: int = int(Time.get_datetime_dict_from_system()["weekday"])
	return 7 if w == 0 else w

func _today_cfg() -> Dictionary:
	return _cfg.get("days", {}).get(str(_today_weekday()), _cfg.get("days", {}).get("1", {}))

func _load_state() -> void:
	var today: String = Time.get_date_string_from_system()
	if FileAccess.file_exists(SAVE_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if d is Dictionary:
			_st = d
			if str(_st.get("day", "")) != today:
				_st["day"] = today; _st["used"] = 0; _save_state()
			if not _st.has("stars"): _st["stars"] = {}
			return
	_st = {"day": today, "used": 0, "stars": {}}
	_save_state()

func _save_state() -> void:
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_st)); f.close()

func _init_default_selected_cards() -> void:
	_sel_card_iids.clear()
	var st: Dictionary = _account.call("account_view").get("state", {})
	for f in st.get("forms", []):
		if int(f.get("m_form_idx", -1)) == 0:
			for sl in f.get("m_slots", []):
				var iid: int = int(sl.get("m_card_inst_id", 0))
				if iid > 0 and not _sel_card_iids.has(iid) and _sel_card_iids.size() < 5:
					_sel_card_iids.append(iid)

# 原版 UIResult.lua:389-398 — 仅胜利扣 1 次 + 记 3 星!
func on_country_war_battle_finished(scene_id: int, stage_idx: int, won: bool) -> void:
	_load_state()
	if won:
		_st["used"] = int(_st.get("used", 0)) + 1
		_st["stars"]["%d_%d" % [scene_id, stage_idx]] = 3
		_save_state()
	_view = "STAGES"
	_render()

func _render() -> void:
	if is_instance_valid(_ui_root): remove_child(_ui_root); _ui_root.queue_free()
	_v_scroll = null
	var root := Control.new(); root.size = Vector2(640, 1055); root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root); _ui_root = root

	match _view:
		"BOSS": _render_boss_home(root)
		"FUTURE": _render_future_campaign(root)
		"STAGES": _render_stage_list(root)
		"SELECT_ROLE": _render_select_role(root)

# === 屏 1: 全屏 Boss 悬浮主页 (UICountryWarTZ.xml/.lua) ===
func _render_boss_home(root: Control) -> void:
	var d_cfg: Dictionary = _today_cfg()
	var cwbg: Texture2D = CCL.tex("UIPlay/CountryWarSelectGQ/CWBG.jpg")
	if cwbg != null:
		var sp := TextureRect.new(); sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		sp.texture = cwbg; sp.size = root.size; root.add_child(sp)

	# 今日周 Boss 整身大立绘 (Cards/Alats/<id>_0.png) + 上下悬浮动画 (UICountryWarTZ.lua:76-80!)
	var bt: Texture2D = CCL.tex("Cards/Alats/%s_0.png" % str(d_cfg.get("head_id", "158203002")))
	if bt != null:
		var bsp := TextureRect.new(); bsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bsp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bsp.texture = bt; bsp.position = Vector2(20, 120); bsp.size = Vector2(600, 740); bsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(bsp)
		var tw: Tween = bsp.create_tween().set_loops()
		tw.tween_property(bsp, "position:y", 110.0, 0.85).set_trans(Tween.TRANS_SINE)
		tw.tween_property(bsp, "position:y", 126.0, 0.85).set_trans(Tween.TRANS_SINE)

	# 特效准星 countryWarTX.png + 闪烁 attack.png
	var tx_t: Texture2D = CCL.tex("UIPlay/CountryWarSelectGQ/countryWarTX.png")
	if tx_t != null:
		var tsp := TextureRect.new(); tsp.texture = tx_t; tsp.position = (root.size - tx_t.get_size()) * 0.5; tsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(tsp)
	var atk_t: Texture2D = CCL.tex("UIPlay/CountryWarSelectGQ/attack.png")
	if atk_t != null:
		var asp := TextureRect.new(); asp.texture = atk_t; asp.position = Vector2((640.0 - atk_t.get_width()) * 0.5 + 10.0, 380.0); asp.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(asp)
		var tw2: Tween = asp.create_tween().set_loops()
		tw2.tween_property(asp, "modulate:a", 0.25, 0.55)
		tw2.tween_property(asp, "modulate:a", 1.0, 0.55)

	# 点击中央 Boss 进入关卡列表 (带 04:00~21:59 & 次数校验!)
	var enter_btn := Button.new(); enter_btn.flat = true; enter_btn.focus_mode = Control.FOCUS_NONE
	enter_btn.position = Vector2(70, 180); enter_btn.size = Vector2(500, 620); root.add_child(enter_btn)
	enter_btn.pressed.connect(func():
		var h_now: int = int(Time.get_datetime_dict_from_system()["hour"])
		if h_now >= 22 or h_now < 4:
			Dialogs.show_brocast(get_tree().current_scene, "当前时间段不能挑战（开放时间 04:00~22:00）", "red"); return
		var max_t: int = int(_cfg.get("max_times", 5))
		if int(_st.get("used", 0)) >= max_t:
			Dialogs.show_brocast(get_tree().current_scene, "挑战次数已用完", "red"); return
		_view = "STAGES"; _render()
	)

	# 顶部 CWTitle.png + 「绝海之救赎」+ 「XX将在今天22:00消失」
	var ct_t: Texture2D = CCL.tex("UIPlay/CountryWarSelectGQ/CWTitle.png")
	if ct_t != null:
		var csp := TextureRect.new(); csp.texture = ct_t; csp.position = Vector2((640.0 - ct_t.get_width()) * 0.5, 0); root.add_child(csp)
	SubPanels.make_lb(root, "绝海之救赎", Vector2(140, 12), Vector2(360, 46), 32, "FFFFFF", true, false, "UIFont/30fzzq.fnt")
	SubPanels.make_lb(root, "%s将在今天22:00消失" % str(d_cfg.get("boss_name", "魔改-莫恩号")), Vector2(80, 96), Vector2(480, 32), 24, "FFFC00", true)
	Dialogs._make_btn(root, "idWinClose", "", Vector2(18, 12), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, func(): close_requested.emit())

	# 底部 CWMSDI.png + 今日挑战次数 5/5 + Boss 描述 + 右下「预测敌情」190x190 圆钮!
	var bot_t: Texture2D = CCL.tex("UIPlay/CountryWarSelectGQ/CWMSDI.png")
	var bot_h: float = float(bot_t.get_height()) if bot_t != null else 190.0
	var bot := Control.new(); bot.position = Vector2(0, 1055.0 - bot_h); bot.size = Vector2(640, bot_h); root.add_child(bot)
	if bot_t != null: var b0 := TextureRect.new(); b0.texture = bot_t; b0.size = bot.size; bot.add_child(b0)

	var max_t: int = int(_cfg.get("max_times", 5))
	var rem_t: int = maxi(0, max_t - int(_st.get("used", 0)))
	SubPanels.make_lb(bot, "今日挑战次数:", Vector2(244, 34), Vector2(158, 26), 22, "FFFFFF")
	SubPanels.make_lb(bot, "%d/%d" % [rem_t, max_t], Vector2(402, 34), Vector2(64, 26), 22, "00FF06")
	var desc_rt := RichTextLabel.new(); desc_rt.bbcode_enabled = false; desc_rt.scroll_active = false; desc_rt.clip_contents = true
	desc_rt.position = Vector2(18, 72); desc_rt.size = Vector2(404, 102); desc_rt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tf_cw: Font = CCL.ttf()
	if tf_cw != null: desc_rt.add_theme_font_override("normal_font", tf_cw)
	desc_rt.add_theme_font_size_override("normal_font_size", 18); desc_rt.add_theme_color_override("default_color", Color("FFFFFF"))
	desc_rt.add_theme_constant_override("line_separation", 4)
	desc_rt.text = str(d_cfg.get("desc", ""))
	bot.add_child(desc_rt)

	Dialogs._make_btn(bot, "idYCDQ", "", Vector2(474, 24), Vector2(148, 148),
		"UIPlay/CountryWarSelectGQ/btn_ycdq_nor.png", "UIPlay/CountryWarSelectGQ/btn_ycdq_sel.png", "UIPlay/CountryWarSelectGQ/btn_ycdq_nor.png", "", 20, func():
		_future_idx = 0; _view = "FUTURE"; _render()
	)

# === 屏 2: 敌情预测 (UIFutureCampaign.xml/.lua: 未来 6 天轮转卡牌!) ===
func _render_future_campaign(root: Control) -> void:
	var bg_t: Texture2D = CCL.tex("UIPlay/UIFutureCampaign/FutureCampaignBG.jpg")
	if bg_t != null:
		var sp := TextureRect.new(); sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		sp.texture = bg_t; sp.size = root.size; root.add_child(sp)
	var ci_t: Texture2D = CCL.tex("UIPlay/UIFutureCampaign/FutureCampaignCircle.png")
	if ci_t != null:
		var csp := TextureRect.new(); csp.texture = ci_t; csp.position = Vector2((640.0 - ci_t.get_width()) * 0.5, 620); root.add_child(csp)
	var tt_t: Texture2D = CCL.tex("UIPlay/UIFutureCampaign/TitleBG.png")
	if tt_t != null:
		var tsp := TextureRect.new(); tsp.texture = tt_t; tsp.position = Vector2((640.0 - tt_t.get_width()) * 0.5, 6); root.add_child(tsp)
	SubPanels.make_lb(root, "敌情预测", Vector2(160, 14), Vector2(320, 44), 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	Dialogs._make_btn(root, "idFcBack", "", Vector2(18, 12), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, func():
		_view = "BOSS"; _render()
	)

	# 构造除今日外的未来 6 天序列
	var td: int = _today_weekday()
	var future_days: Array = []
	for step in range(1, 7):
		var wd: int = ((td - 1 + step) % 7) + 1
		var dc: Dictionary = _cfg.get("days", {}).get(str(wd), {})
		if not dc.is_empty(): future_days.append(dc)
	if future_days.is_empty(): return
	var cur_dc: Dictionary = future_days[_future_idx % future_days.size()]

	# 中央主卡牌 Monday..Sunday.png (419x619)
	var c_t: Texture2D = CCL.tex(str(cur_dc.get("card_img", "")))
	var card := Control.new(); card.position = Vector2(110.5, 224); card.size = Vector2(419, 619); root.add_child(card)
	if c_t != null:
		var sp_c := TextureRect.new(); sp_c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp_c.texture = c_t; sp_c.size = card.size; card.add_child(sp_c)

	SubPanels.make_lb(card, "建议:", Vector2(14, 412), Vector2(70, 28), 22, "C9FCFF")
	var slb: Label = SubPanels.make_lb(card, str(cur_dc.get("suggest", "")), Vector2(82, 412), Vector2(322, 52), 20, "F0FFFC")
	slb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	SubPanels.make_lb(card, "时间:", Vector2(14, 470), Vector2(70, 28), 22, "C9FCFF")
	SubPanels.make_lb(card, str(cur_dc.get("time_text", "")), Vector2(82, 470), Vector2(320, 28), 21, "F0FFFC")
	SubPanels.make_lb(card, "可能获得的物品:", Vector2(14, 504), Vector2(220, 28), 21, "C9FCFF")

	var drops5: Array = cur_dc.get("tjdrops", [])
	for di in range(mini(5, drops5.size())):
		_draw_small_item(card, Vector2(16.0 + di * 79.0, 536.0), 70.0, int(drops5[di]))

	# 左右切换箭头按钮
	var la: String = "UIPlay/arrow-left.png"
	var ra: String = "UIPlay/arrow-right.png" if CCL.tex("UIPlay/arrow-right.png") != null else "UIPlay/arrow-left.png"
	Dialogs._make_btn(root, "idPrevDay", "", Vector2(12, 490), Vector2(60, 80), la, la, la, "", 20, func():
		_future_idx = (_future_idx - 1 + future_days.size()) % future_days.size(); _render()
	)
	var rb := Dialogs._make_btn(root, "idNextDay", "", Vector2(568, 490), Vector2(60, 80), ra, ra, ra, "", 20, func():
		_future_idx = (_future_idx + 1) % future_days.size(); _render()
	)
	if ra == la: rb.flip_h = true
	SubPanels.make_lb(root, "未来第 %d / 6 天（点击左右箭头切换）" % [(_future_idx % future_days.size()) + 1], Vector2(120, 868), Vector2(400, 30), 21, "FFD15F", true)

# === 屏 3: 关卡难度列表 + 3 星扫荡 (UICountryWarSelectGQ.xml/.lua) ===
func _render_stage_list(root: Control) -> void:
	var d_cfg: Dictionary = _today_cfg()
	var bg_t: Texture2D = CCL.tex("UIPlay/DeskTop/otherDi.jpg")
	if bg_t != null:
		var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = root.size; root.add_child(bg)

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
	var tl: Label = SubPanels.make_lb(win, str(d_cfg.get("boss_name", "绝海之救赎")), Vector2(129, -56), Vector2(382, 54), 28, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; tl.z_index = 14
	Dialogs._make_btn(win, "idSqBack", "", Vector2(18, -62), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, func():
		_view = "BOSS"; _render()
	).z_index = 18

	# 顶部 CWSGQ.png: 展示 5 件推荐掉落 (idJL1..5) + 5 艘推荐国家舰娘 (idJN1..5)!
	var top_p := Control.new(); top_p.position = Vector2(22, 18); top_p.size = Vector2(596, 274); win.add_child(top_p)
	var gq_t: Texture2D = CCL.tex("UIPlay/CountryWarSelectGQ/CWSGQ.png")
	if gq_t != null: var gsp := TextureRect.new(); gsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; gsp.texture = gq_t; gsp.size = top_p.size; top_p.add_child(gsp)
	var tjd: Array = d_cfg.get("tjdrops", [])
	for i in range(mini(5, tjd.size())):
		_draw_small_item(top_p, Vector2(28.0 + i * 112.0, 44.0), 86.0, int(tjd[i]))
	var tjj: Array = d_cfg.get("tjjn", [])
	for i in range(mini(5, tjj.size())):
		_draw_small_card(top_p, Vector2(28.0 + i * 112.0, 174.0), 86.0, int(tjj[i]))

	# 下方 5 档难度滚动列表 (初/中/高/超/神, 3星解锁扫荡!)
	var sc := ScrollContainer.new(); sc.position = Vector2(24, 300); sc.size = Vector2(592, 644); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	win.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(592, 0); vb.add_theme_constant_override("separation", 8); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	var acc_st: Dictionary = _account.call("account_view").get("state", {})
	var cur_lv: int = int(acc_st.get("packet_context", {}).get("m_level", 1))
	var cur_en: int = int(acc_st.get("packet_context", {}).get("m_energy", 0))
	var cb_nor: Texture2D = CCL.tex("UICellBack/cellBack_Style1_nor.png")
	var st_bg: Texture2D = CCL.tex("UIIcon/icon_starBg.png")
	var st_on: Texture2D = CCL.tex("UIIcon/icon_starCon.png")
	var pt_t: Texture2D = CCL.tex("UIPlay/prop-ti.png")
	var sid: int = int(d_cfg.get("scene_id", 3001))

	for stg in d_cfg.get("stages", []):
		var sidx: int = int(stg["index"])
		var req_lv: int = int(stg["level_req"])
		var en_c: int = int(stg["energy"])
		var star_v: int = int(_st.get("stars", {}).get("%d_%d" % [sid, sidx], 0))
		var effective_req: int = 30 if (sidx == 1 and cur_lv < 35) else req_lv

		var row := Control.new(); row.custom_minimum_size = Vector2(592, 126); row.size = Vector2(592, 126); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
		if cb_nor != null: var b0 := TextureRect.new(); b0.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; b0.texture = cb_nor; b0.size = row.size; b0.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(b0)

		var jh_ic := Control.new(); jh_ic.position = Vector2(14, 14); jh_ic.size = Vector2(98, 98); jh_ic.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(jh_ic)
		var jhb := TextureRect.new(); jhb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; jhb.texture = CCL.tex("UIPlay/110x110card.png"); jhb.size = jh_ic.size; jh_ic.add_child(jhb)
		var jht: Texture2D = CCL.tex("UIIcon/jhIcon/jh_%d.png" % (3000 + sidx))
		if jht != null: var jhs := TextureRect.new(); jhs.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; jhs.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; jhs.texture = jht; jhs.position = Vector2(4, 4); jhs.size = Vector2(90, 90); jh_ic.add_child(jhs)
		var title_s: String = str(stg["name"])
		SubPanels.make_lb(row, title_s, Vector2(128, 12), Vector2(260, 30), 24, "F0FFFC")
		SubPanels.make_lb(row, "等级:", Vector2(128, 50), Vector2(62, 26), 22, "BDFFF1")
		SubPanels.make_lb(row, str(req_lv), Vector2(190, 50), Vector2(70, 26), 22, "FF5252" if cur_lv < effective_req else "F0FFFC")
		SubPanels.make_lb(row, "燃料:", Vector2(128, 84), Vector2(62, 26), 22, "BDFFF1")
		if pt_t != null: var psp := TextureRect.new(); psp.texture = pt_t; psp.position = Vector2(190, 84); psp.scale = Vector2(0.85, 0.85); row.add_child(psp)
		SubPanels.make_lb(row, str(en_c), Vector2(224, 84), Vector2(60, 26), 22, "F0FFFC")

		# 3 颗星
		for si in range(3):
			var sx: float = 432.0 + si * 38.0
			if st_bg != null: var sb := TextureRect.new(); sb.texture = st_bg; sb.position = Vector2(sx, 14); row.add_child(sb)
			if si < star_v and st_on != null: var so := TextureRect.new(); so.texture = st_on; so.position = Vector2(sx, 14); row.add_child(so)

		# 点击行进入 8 国选船编队页
		var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = Vector2(440, 126); hit.mouse_filter = Control.MOUSE_FILTER_PASS; row.add_child(hit)
		var stg_cap: Dictionary = stg
		hit.pressed.connect(func():
			if _drag_dist >= 8.0: return
			if cur_lv < effective_req: Dialogs.show_brocast(get_tree().current_scene, "等级不足，不能挑战", "red"); return
			if int(_st.get("used", 0)) >= int(_cfg.get("max_times", 5)): Dialogs.show_brocast(get_tree().current_scene, "挑战次数已用完", "red"); return
			if cur_en < en_c: Dialogs.show_energy_not_enough(get_tree().current_scene, _account, func(): _render()); return
			_cur_stage = stg_cap; _view = "SELECT_ROLE"; _render()
		)

		# 扫荡按钮 (3星解锁 -> 原版 UIResultList 多场结算!)
		var sw_b := Dialogs._make_btn(row, "idSw_%d" % sidx, "扫 荡", Vector2(448, 66), Vector2(118, 42), "UIPlay/btn-2-nor.png", "UIPlay/btn-2-sel.png", "UIPlay/btn-2-dis.png", "UIFont/25haohan.fnt", 21, func():
			if star_v < 3: Dialogs.show_brocast(get_tree().current_scene, "没有达到3星，不能扫荡", "red"); return
			_try_sweep_country_stage(d_cfg, stg_cap)
		)
		sw_b.disabled = (star_v < 3)

func _try_sweep_country_stage(d_cfg: Dictionary, stg: Dictionary) -> void:
	var max_t: int = int(_cfg.get("max_times", 5))
	var rem_t: int = maxi(0, max_t - int(_st.get("used", 0)))
	if rem_t <= 0: Dialogs.show_brocast(get_tree().current_scene, "挑战次数已用完", "red"); return
	var en_c: int = int(stg.get("energy", 5))
	var cur_en: int = int(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_energy", 0))
	var times: int = mini(rem_t, cur_en / maxi(1, en_c))
	if times <= 0: Dialogs.show_energy_not_enough(get_tree().current_scene, _account, func(): _render()); return
	var txt: String = "#FFFFFF本次扫荡需战斗#00FF00%d场#FFFFFF，花费#00FF00%d 燃料#FFFFFF，是否扫荡？" % [times, times * en_c]
	Dialogs.show_comfirm(get_tree().current_scene, txt, func():
		var did: int = int(str(stg.get("drops", "")).split(",")[0]) if str(stg.get("drops", "")).split(",")[0].is_valid_int() else 0
		var per_b: Array = []; var agg_i: Dictionary = {}
		for _k in range(times):
			var bd: Array = []
			if did > 0:
				agg_i[str(did)] = int(agg_i.get(str(did), 0)) + 1
				bd.append({"id": did, "qty": 1, "kind": "item"})
			per_b.append({"money": int(stg["money"]), "exp": int(stg["exp"]), "drops": bd})
		var pay: Dictionary = {"energy_cost": times * en_c, "money_gain": int(stg["money"]) * times}
		if not agg_i.is_empty(): pay["gain_items"] = agg_i
		_account.call("s9d_trade", pay)
		_st["used"] = int(_st.get("used", 0)) + times; _save_state(); _render()
		var rl: Control = preload("res://scripts/original_brain/mainline_result_list_stage9g.gd").new()
		if rl.call("configure", "%s · %s" % [str(d_cfg["boss_name"]), str(stg["name"])], per_b):
			get_tree().current_scene.add_child(rl)
		else: rl.free()
	, Callable(), 500, "确 定", "取 消", "扫 荡")

# === 屏 4: 8 国自由挑船编队页 (UICountryWarSelectRole.xml/.lua) ===
func _render_select_role(root: Control) -> void:
	var d_cfg: Dictionary = _today_cfg()
	var allow_c: Array[int] = []
	for _acv in d_cfg.get("allow_countries", [5]): allow_c.append(int(_acv))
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
	var tl: Label = SubPanels.make_lb(win, "选择舰娘", Vector2(129, -56), Vector2(382, 54), 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; tl.z_index = 14
	Dialogs._make_btn(win, "idSrBack", "", Vector2(18, -62), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, func():
		_view = "STAGES"; _render()
	).z_index = 18

	# 顶部 8 国筛选栏 + 原版左右小箭头 (UICountryWarSelectRole.xml:157-167!)
	var al_t: Texture2D = CCL.tex("UIPlay/arrow-left.png")
	if al_t != null:
		var al := TextureRect.new(); al.texture = al_t; al.position = Vector2(4, 24); al.scale = Vector2(0.75, 0.75); win.add_child(al)
		var ar := TextureRect.new(); ar.texture = al_t; ar.flip_h = true; ar.position = Vector2(616, 24); ar.scale = Vector2(0.75, 0.75); win.add_child(ar)
	var tab_hb := HBoxContainer.new(); tab_hb.position = Vector2(24, 16); tab_hb.size = Vector2(592, 42); tab_hb.add_theme_constant_override("separation", 2); win.add_child(tab_hb)
	for ct in COUNTRY_TABS:
		var tidx: int = int(ct["idx"])
		var tb := Dialogs._make_btn(tab_hb, "idCt_%d" % tidx, str(ct["name"]), Vector2.ZERO, Vector2(71, 40),
			"UIPlay/EquipList/btn_fabaoleibie_sel.png" if _country_tab_idx == tidx else "UIPlay/EquipList/btn_fabaoleibie_nor.png",
			"UIPlay/EquipList/btn_fabaoleibie_sel.png", "UIPlay/EquipList/btn_fabaoleibie_nor.png", "", 19, func():
			_country_tab_idx = tidx; _render()
		)
		tb.custom_minimum_size = Vector2(71, 40)

	# 中部可选舰娘池 (otherInfoBG.png, 5列网格)
	var o_bg: Texture2D = CCL.tex("UIPlay/Expedition/otherInfoBG.png")
	var top_box := Control.new(); top_box.position = Vector2(8, 64); top_box.size = Vector2(624, 520); win.add_child(top_box)
	if o_bg != null:
		var np1 := NinePatchRect.new(); np1.texture = o_bg; np1.size = top_box.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np1.set_patch_margin(s, 40)
		top_box.add_child(np1)

	var sc := ScrollContainer.new(); sc.position = Vector2(18, 16); sc.size = Vector2(588, 488); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	top_box.add_child(sc); _v_scroll = sc
	var grid := GridContainer.new(); grid.columns = 5; grid.add_theme_constant_override("h_separation", 10); grid.add_theme_constant_override("v_separation", 10); grid.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(grid)

	var all_cards_raw: Array = _account.call("account_view").get("state", {}).get("cards", [])
	var cards_by_iid: Dictionary = {}
	var all_cards: Array = []
	for c in all_cards_raw:
		cards_by_iid[int(c.get("m_card_inst_id", 0))] = c
		all_cards.append(c)
	# 原版排序: 今日推荐国舰娘排在最前面，再按等级降序!
	all_cards.sort_custom(func(a, b):
		var ca: int = _card_country(int(a.get("m_card_id", 0)))
		var cb: int = _card_country(int(b.get("m_card_id", 0)))
		var ta: int = 1 if allow_c.has(ca) else 0
		var tb: int = 1 if allow_c.has(cb) else 0
		if ta != tb: return ta > tb
		return int(a.get("m_level", 1)) > int(b.get("m_level", 1))
	)

	var filter_cid: int = int(COUNTRY_TABS[_country_tab_idx]["cid"])
	var tj_t: Texture2D = CCL.tex("UIPlay/tuijian.png")
	var tk_t: Texture2D = CCL.tex("UIPlay/SignIn/taken.png")
	for c in all_cards:
		var ciid: int = int(c.get("m_card_inst_id", 0))
		var cid: int = int(c.get("m_card_id", 0))
		var c_country: int = _card_country(cid)
		if filter_cid > 0 and c_country != filter_cid: continue
		var is_sel: bool = _sel_card_iids.has(ciid)
		var is_tj: bool = allow_c.has(c_country)

		var cell := Control.new(); cell.custom_minimum_size = Vector2(108, 108); cell.size = Vector2(108, 108); cell.mouse_filter = Control.MOUSE_FILTER_PASS; grid.add_child(cell)
		_draw_small_card(cell, Vector2.ZERO, 108.0, cid, int(c.get("m_level", 1)))
		if is_tj and tj_t != null:
			var tsp := TextureRect.new(); tsp.texture = tj_t; tsp.position = (cell.size - tj_t.get_size()) * 0.5; tsp.z_index = 4; tsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(tsp)
		if is_sel and tk_t != null:
			var tksp := TextureRect.new(); tksp.texture = tk_t; tksp.position = Vector2(16, 16); tksp.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(tksp)
		var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = cell.size; hit.mouse_filter = Control.MOUSE_FILTER_PASS; cell.add_child(hit)
		hit.pressed.connect(func():
			if _drag_dist >= 8.0: return
			if _sel_card_iids.has(ciid): _sel_card_iids.erase(ciid)
			elif _sel_card_iids.size() < 5: _sel_card_iids.append(ciid)
			else: Dialogs.show_brocast(get_tree().current_scene, "最多上阵5艘舰娘！", "red"); return
			_render()
		)

	# 下半：当前编队 5 槽 + 战力 + 切换编队 + 开战!
	var bot_box := Control.new(); bot_box.position = Vector2(8, 592); bot_box.size = Vector2(624, 286); win.add_child(bot_box)
	if o_bg != null:
		var np2 := NinePatchRect.new(); np2.texture = o_bg; np2.size = bot_box.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np2.set_patch_margin(s, 40)
		bot_box.add_child(np2)

	var total_cap: int = 0
	var has_tj_ship: bool = false
	for si in range(5):
		var sx: float = 34.0 + si * 114.0
		var sy: float = 84.0 if ((_form_mode == 6 and si % 2 == 0) or (_form_mode == 7 and si % 2 == 1)) else 132.0
		if si < _sel_card_iids.size() and cards_by_iid.has(_sel_card_iids[si]):
			var cd: Dictionary = cards_by_iid[_sel_card_iids[si]]
			var cid2: int = int(cd.get("m_card_id", 0))
			var lv2: int = int(cd.get("m_level", 1))
			total_cap += 1600 + lv2 * 180
			if allow_c.has(_card_country(cid2)): has_tj_ship = true
			_draw_small_card(bot_box, Vector2(sx, sy), 98.0, cid2, lv2)
		else:
			var emp := TextureRect.new(); emp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; emp.texture = CCL.tex("UIPlay/110x110card.png"); emp.position = Vector2(sx, sy); emp.size = Vector2(98, 98); bot_box.add_child(emp)

	var fbg := CCL.tex("UIPlay/FormMain/FightCap_BG.png"); var fzd := CCL.tex("UIPlay/FormMain/FormMain_zhandouli.png")
	if fbg != null: var f1 := TextureRect.new(); f1.texture = fbg; f1.position = Vector2(22, 34); bot_box.add_child(f1)
	if fzd != null: var f2 := TextureRect.new(); f2.texture = fzd; f2.position = Vector2(36, 14); bot_box.add_child(f2)
	SubPanels.make_lb(bot_box, str(total_cap), Vector2(168, 32), Vector2(180, 34), 29, "FFEBA3")
	Dialogs._make_btn(bot_box, "idQieHuan", "切换编队", Vector2(486, 30), Vector2(114, 40), "UIPlay/btn-3-nor.png", "UIPlay/btn-3-sel.png", "UIPlay/btn-3-dis.png", "UIFont/20haohan.fnt", 20, func():
		_form_mode = 7 if _form_mode == 6 else 6; _render()
	)

	Dialogs._make_btn(win, "idStartCW", "开 战", Vector2((640.0 - 174.0) * 0.5, 888), Vector2(174, 68),
		"UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, func():
		if _sel_card_iids.is_empty(): Dialogs.show_brocast(get_tree().current_scene, "队伍中没有舰娘", "red"); return
		var go_fn: Callable = func(): country_war_fight_launch_requested.emit(d_cfg, _cur_stage)
		if has_tj_ship:
			go_fn.call()
		else:
			Dialogs.show_comfirm(get_tree().current_scene, "#ffffff此编队舰娘无法对敌人造成伤害，确定以此编队出击吗？", go_fn, Callable(), 500, "开 战", "取 消", "编队提示")
	)

func _draw_small_item(parent: Node, pos: Vector2, sz: float, iid: int) -> void:
	var box := Control.new(); box.position = pos; box.size = Vector2(sz, sz); box.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(box)
	var s: String = str(iid); var col: String = "purple"; var rel: String = ""
	var di_map: Dictionary = _cfg.get("drop_icons", {})
	if di_map.has(s):
		rel = str(di_map[s].get("rel", "")); col = str(di_map[s].get("color", "orange"))
	elif s.length() == 9 and s.begins_with("4"):
		var fc: Dictionary = _cat.call("config", "Fabaos", int("2" + s.substr(1))) if _cat != null else {}
		rel = "Items/MiniItems/%s.png" % s if CCL.tex("Items/MiniItems/%s.png" % s) != null else ("Fabaos/MiniFabaos/%s.png" % str(fc.get("c_icon", "2" + s.substr(1))))
		col = str(fc.get("color", "orange" if s[1] == "5" else "purple"))
	else:
		var info: Dictionary = _rcat.call("lookup_i", iid) if _rcat != null else {}
		if not info.is_empty(): col = str(info.get("color", "blue")); rel = str(info.get("icon", "")).trim_prefix("Res/")
		else: rel = "Items/MiniItems/%d.png" % iid; col = "blue"
	var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = box.size; box.add_child(bk)
	var gd: Texture2D = CCL.tex("UIPlay/bj-%s.png" % col)
	if gd != null: var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(2, 2); s1.size = box.size - Vector2(4, 4); box.add_child(s1)
	var it: Texture2D = CCL.tex(rel)
	if it != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = it; s2.position = Vector2(5, 5); s2.size = box.size - Vector2(10, 10); box.add_child(s2)
	var fr: Texture2D = CCL.tex("UIIcon/iconKuang/prop-%s.png" % col)
	if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = box.size; box.add_child(s3)

func _draw_small_card(parent: Node, pos: Vector2, sz: float, cid: int, lv: int = 0) -> void:
	# 100% 复刻原版 UICardBase: equie-<col>.png 双边金属精美外框 + 右上舰种标 + 左上真婚戒 + 左下纯数字等级!
	var box := Control.new(); box.position = pos; box.size = Vector2(sz, sz); box.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(box)
	var cc: Dictionary = _cat.call("config", "Cards", cid) if _cat != null else {}
	var col: String = str(cc.get("color", "orange" if str(cid).begins_with("15") else "purple"))
	var ic: String = str(cc.get("c_icon", str(cid)))
	var ship_tp: int = int(cc.get("c_profession", int(str(cid).substr(2, 1)) if str(cid).length() >= 3 else 1))
	var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = box.size; box.add_child(bk)
	var gd: Texture2D = CCL.tex("UIPlay/bj-%s.png" % col)
	if gd != null: var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(3, 3); s1.size = box.size - Vector2(6, 6); box.add_child(s1)
	var it: Texture2D = CCL.tex("Cards/head/%s.png" % ic)
	if it != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = it; s2.position = Vector2(6, 6); s2.size = box.size - Vector2(12, 12); box.add_child(s2)
	var fr: Texture2D = CCL.tex("UIIcon/iconKuang/equie-%s.png" % col)
	if fr == null: fr = CCL.tex("UIIcon/iconKuang/prop-%s.png" % col)
	if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = box.size; box.add_child(s3)
	# 右上角舰种标 (UIIcon/Profession/{1..8}.png)
	var p_t: Texture2D = CCL.tex("UIIcon/Profession/%d.png" % clampi(ship_tp, 1, 8))
	if p_t != null:
		var psp := TextureRect.new(); psp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; psp.texture = p_t
		psp.position = Vector2(sz - 24.0, 2.0); psp.size = Vector2(22, 22); box.add_child(psp)
	# 左上角真实订婚/结婚标 (cid 十位: 1=订婚花, >=2=结婚戒指!)
	var m_dig: int = (cid / 10) % 10
	if m_dig >= 1:
		var mt: Texture2D = CCL.tex("UIPlay/Marry/ring_small.png" if m_dig >= 2 else "UIPlay/Marry/flower_small.png")
		if mt != null:
			var msp := TextureRect.new(); msp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; msp.texture = mt
			msp.position = Vector2(2.0, 2.0); msp.size = Vector2(22, 22); box.add_child(msp)
	# 左下角纯数字等级 (无 "Lv." 前缀, 完全对齐贴吧图 2!)
	if lv > 0:
		SubPanels.make_lb(box, str(lv), Vector2(6, sz - 24), Vector2(44, 22), 18, "FFFBF0", false, false, "UIFont/zhujiemiantili20haowei.fnt")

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
