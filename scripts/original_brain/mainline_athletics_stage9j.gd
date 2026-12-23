extends Control
# Stage 9J: 100% Source-Aligned AthleticsTabs / JingJi (极限演武 五件套)
# Matches UIAthleticsTabs.xml + UIAthleticsList(Cell).xml + UIBaiHuLing.xml + UIOtherForm + UIFameList + JingJiRewards.lua!

signal close_requested
signal open_form_edit_requested
signal arena_fight_launch_requested(opp: Dictionary)

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const RewardCat = preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")
const PlayerInfo9I = preload("res://scripts/original_brain/mainline_player_info_stage9i.gd")

const SAVE_PATH: String = "user://jn_stage9j_athletics_v1.json"
const ITEM_BAIHULING: int = 6048
const VIP_BUY_LIMITS: Array[int] = [2, 3, 5, 6, 8, 9, 10, 11, 12, 13, 14, 15, 16]

var _account: RefCounted = null
var _cat: RefCounted = null
var _rcat: RefCounted = null
var _rewards_cfg: Array = []
var _st: Dictionary = {}
var _tab: int = 1 # 1=演习, 2=兑换
var _ui_root: Control = null
var _sub_modal: Control = null
var _v_scroll: ScrollContainer = null
var _drag_on: bool = false
var _drag_y: float = 0.0
var _drag_dist: float = 0.0

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	_cat = Catalog.new()
	_rcat = RewardCat.new(); _rcat.call("load_catalog_i")
	var jp: String = "res://legacy_ui/original_brain/JingJiRewards.json"
	if FileAccess.file_exists(jp):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(jp))
		if parsed is Dictionary and parsed.get("items") is Array: _rewards_cfg = parsed["items"]
	_load_state()
	_check_nightly_rank_reward()
	name = "NativePage_Athletics_9J"
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 220
	mouse_filter = Control.MOUSE_FILTER_STOP
	_render()
	return true

func _load_state() -> void:
	var today: String = Time.get_date_string_from_system()
	if FileAccess.file_exists(SAVE_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if d is Dictionary:
			_st = d
			if str(_st.get("day", "")) != today:
				_st["day"] = today
				_st["times_left"] = 10
				_st["buy_used"] = 0
				_st["bought"] = {}
				_save_state()
			if not _st.has("fame"): _st["fame"] = 3500
			if not _st.has("ranking"): _st["ranking"] = 155
			if not _st.has("bought"): _st["bought"] = {}
			return
	_st = {
		"day": today, "times_left": 10, "buy_used": 0, "buy_cost": 20,
		"ranking": 155, "fame": 3500, "bought": {}, "reward_day": "",
	}
	_save_state()

func _save_state() -> void:
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_st)); f.close()

func _check_nightly_rank_reward() -> void:
	var today: String = Time.get_date_string_from_system()
	if str(_st.get("reward_day", "")) == today: return
	var rk: int = int(_st.get("ranking", 155))
	var f_add: int = 3000 if rk <= 10 else (1800 if rk <= 50 else (1000 if rk <= 200 else 500))
	_st["fame"] = int(_st.get("fame", 0)) + f_add
	_st["reward_day"] = today
	_save_state()

func _my_vip_buy_max() -> int:
	var v: int = int(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_vip_level", 4))
	return VIP_BUY_LIMITS[clampi(v, 0, VIP_BUY_LIMITS.size() - 1)]

func _my_live_power() -> int:
	var st: Dictionary = _account.call("account_view").get("state", {})
	var cards_by_iid: Dictionary = {}
	for c in st.get("cards", []): cards_by_iid[int(c.get("m_card_inst_id", 0))] = c
	var total: int = 0
	for f in st.get("forms", []):
		if int(f.get("m_form_idx", -1)) == 0:
			for sl in f.get("m_slots", []):
				var cd: Dictionary = cards_by_iid.get(int(sl.get("m_card_inst_id", 0)), {})
				if not cd.is_empty():
					total += 1600 + int(cd.get("m_level", 1)) * 180 + int(cd.get("m_bt_level", 0)) * 350
	return maxi(1888, total)

func _my_live_slots() -> Array:
	var st: Dictionary = _account.call("account_view").get("state", {})
	var cards_by_iid: Dictionary = {}
	for c in st.get("cards", []): cards_by_iid[int(c.get("m_card_inst_id", 0))] = c
	var out: Array = []
	for f in st.get("forms", []):
		if int(f.get("m_form_idx", -1)) == 0:
			for sl in f.get("m_slots", []):
				var cd: Dictionary = cards_by_iid.get(int(sl.get("m_card_inst_id", 0)), {})
				if not cd.is_empty():
					out.append({
						"cid": int(cd.get("m_card_id", 151102002)),
						"lv": int(cd.get("m_level", 1)),
						"pos": int(sl.get("m_pos", out.size())),
					})
	return out

func on_arena_battle_finished(opp: Dictionary, won: bool) -> void:
	_load_state()
	var old_rk: int = int(_st.get("ranking", 155))
	var opp_rk: int = int(opp.get("ranking", old_rk))
	var fame_gain: int = 240 if won else 80
	_st["fame"] = int(_st.get("fame", 0)) + fame_gain
	var rank_msg: String = ""
	if won and opp_rk < old_rk:
		_st["ranking"] = opp_rk
		rank_msg = "，排名跃升至第 %d 名！" % opp_rk
	_save_state()
	_render()
	Dialogs.show_brocast(get_tree().current_scene, "演习结算：获得声望 +%d%s" % [fame_gain, rank_msg], "green")

func _build_opponents() -> Array:
	var my_rk: int = int(_st.get("ranking", 155))
	var my_cap: int = _my_live_power()
	var st_v: Dictionary = _account.call("account_view").get("state", {})
	var ctx: Dictionary = st_v.get("packet_context", {})
	var my_lv: int = int(ctx.get("m_level", 30))
	var my_nm: String = PlayerInfo9I.current_nickname(str(ctx.get("m_name", "O10C_TEST")))

	var pool: Array = [
		{"name": "时崎狂三",     "lv": 56, "icon": "151101001", "cap": 23855, "ships": [151101001, 151102002, 155101001, 156502004, 154401001]},
		{"name": "皇家胡德总督", "lv": 52, "icon": "151102002", "cap": 18640, "ships": [151102002, 156501009, 155101001, 156502001, 154401001]},
		{"name": "赤城航空提督", "lv": 48, "icon": "155101001", "cap": 15220, "ships": [155101001, 151101006, 156501003, 156501004, 154401001]},
		{"name": "黑喵~",       "lv": 35, "icon": "141101001", "cap": 8324,  "ships": [141101001, 141101002, 141101003, 151102002, 145102001]},
		{"name": "真白贝亚娜",   "lv": 33, "icon": "141101002", "cap": 6942,  "ships": [141101002, 141101004, 141101005, 143301001, 145102001]},
		{"name": "无情丿大腿",   "lv": 31, "icon": "141101003", "cap": 6410,  "ships": [141101003, 141101001, 141102001, 146501001, 146501002]},
		{"name": "小柠檬儿、",   "lv": 29, "icon": "141101004", "cap": 5245,  "ships": [141101004, 141101005, 146501003, 146501004, 146501005]},
		{"name": "北洋铁甲水师", "lv": 27, "icon": "141101005", "cap": 4180,  "ships": [141101005, 141102001, 143301001, 146501001, 146501002]},
		{"name": "横须贺警备队", "lv": 25, "icon": "141102001", "cap": 3120,  "ships": [141102001, 146501002, 146501003, 146501004]},
		{"name": "见习驱逐分队", "lv": 22, "icon": "145102001", "cap": 2180,  "ships": [145102001, 146501004, 146501005]},
	]
	# 生成榜首 1~3 名 + 玩家附近名次，并自动把玩家自己插队进准确排名位!
	var ranks_target: Array[int] = [1, 2, 3, maxi(4, my_rk - 12), maxi(5, my_rk - 6), maxi(6, my_rk - 3), maxi(7, my_rk - 1), my_rk + 1, my_rk + 2, my_rk + 5]
	var used_rk: Dictionary = {my_rk: true}
	var out: Array = []
	for i in range(pool.size()):
		var rk_i: int = ranks_target[i]
		while used_rk.has(rk_i): rk_i += 1
		used_rk[rk_i] = true
		var e: Dictionary = (pool[i] as Dictionary).duplicate(true)
		e["ranking"] = rk_i
		e["is_me"] = false
		out.append(e)
	out.append({
		"name": my_nm, "lv": my_lv, "icon": "ME", "cap": my_cap,
		"ranking": my_rk, "is_me": true, "ships": [],
	})
	out.sort_custom(func(a, b): return int(a["ranking"]) < int(b["ranking"]))
	return out

func _close_sub() -> void:
	if is_instance_valid(_sub_modal): remove_child(_sub_modal); _sub_modal.queue_free(); _sub_modal = null

func _render() -> void:
	_close_sub()
	if is_instance_valid(_ui_root): remove_child(_ui_root); _ui_root.queue_free()
	_v_scroll = null

	var root := Control.new(); root.size = Vector2(640, 1055); root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root); _ui_root = root

	# 1. 原版全屏底图 Res/UIPlay/DeskTop/otherDi.jpg
	var di_t: Texture2D = CCL.tex("UIPlay/DeskTop/otherDi.jpg")
	if di_t != null:
		var di := TextureRect.new(); di.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; di.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		di.texture = di_t; di.size = root.size; root.add_child(di)

	# 2. 原版顶栏 UIFullWinBackBase 风格 (左返回 + 中「演 习 / 兑 换」+ 右切换圆钮 btn_duihuan / btn_yanxi!)
	var up_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_up.png")
	if up_t != null: var ups := TextureRect.new(); ups.texture = up_t; ups.position = Vector2(0, 0); root.add_child(ups)
	var tb_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_titile_bk.png")
	if tb_t != null:
		var tb := TextureRect.new(); tb.texture = tb_t; tb.position = Vector2((640.0 - tb_t.get_width()) * 0.5, 4); root.add_child(tb)
		var tl: Label = SubPanels.make_lb(tb, "演  习" if _tab == 1 else "兑  换", Vector2(0, 6), tb.size, 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
		tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var fm_l: Texture2D = CCL.tex("UIPlay/FormMain/FM_Left.png")
	if fm_l != null: var fl := TextureRect.new(); fl.texture = fm_l; fl.position = Vector2.ZERO; fl.z_index = 12; root.add_child(fl)
	var ch_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_chilun.png")
	if ch_t != null: var ch := TextureRect.new(); ch.texture = ch_t; ch.position = Vector2(640.0 - ch_t.get_width(), 0); ch.z_index = 12; root.add_child(ch)

	var b_back := Dialogs._make_btn(root, "idBack", "", Vector2(18, 6), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, func(): close_requested.emit())
	b_back.z_index = 16

	# 右上角原版「兑 换 / 演 习」大圆钮 (UIAthleticsTabs.xml:152-163!)
	var sw_nor: String = "UIPlay/FB/btn_duihuan_nor.png" if _tab == 1 else "UIPlay/FB/btn_yanxi_nor.png"
	var sw_sel: String = "UIPlay/FB/btn_duihuan_sel.png" if _tab == 1 else "UIPlay/FB/btn_yanxi_sel.png"
	var b_sw := Dialogs._make_btn(root, "idSwitchTab", "", Vector2(512, 0), Vector2(129, 111), sw_nor, sw_sel, sw_nor, "", 20, func():
		_tab = 2 if _tab == 1 else 1
		_render()
	)
	b_sw.z_index = 16

	# 3. 上半信息卡 (严格对齐 UIAthleticsTabs.xml + 贴吧原版图 2!)
	var info_card := Control.new(); info_card.position = Vector2(0, 86); info_card.size = Vector2(640, 214); root.add_child(info_card)
	var fs_t: Texture2D = CCL.tex("UIPlay/FB/fullstar-di2.png")
	if fs_t != null:
		var fs := TextureRect.new(); fs.texture = fs_t; fs.position = Vector2(0, 8); info_card.add_child(fs)

	var rk_now: int = int(_st.get("ranking", 155))
	var t_left: int = int(_st.get("times_left", 10))
	var buy_left: int = maxi(0, _my_vip_buy_max() - int(_st.get("buy_used", 0)))
	var fame_now: int = int(_st.get("fame", 0))
	var lv_now: int = int(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_level", 30))

	SubPanels.make_lb(info_card, "当前排名:%d" % rk_now, Vector2(24, 24), Vector2(215, 28), 23, "FFFFFF")
	SubPanels.make_lb(info_card, "战斗力:%d" % _my_live_power(), Vector2(24, 58), Vector2(215, 28), 23, "FFFFFF")
	var fm_ic: Texture2D = CCL.tex("UIPlay/fame.png")
	if fm_ic != null: var fsp := TextureRect.new(); fsp.texture = fm_ic; fsp.position = Vector2(24, 94); info_card.add_child(fsp)
	SubPanels.make_lb(info_card, str(fame_now), Vector2(64, 96), Vector2(170, 28), 23, "F0FFFC")
	SubPanels.make_lb(info_card, "剩余购买次数: %d" % buy_left, Vector2(24, 158), Vector2(220, 26), 20, "FFD15F")

	# 中央原版头像挂件 headBg.png (155x152) + 圆形头像精准同心对准 + 无空格 Lv.%d (彻底消灭杂符号!)
	var hb_t: Texture2D = CCL.tex("UIPlay/FB/headBg.png")
	if hb_t != null:
		var hbs := TextureRect.new(); hbs.texture = hb_t; hbs.position = Vector2(314.0 - 77.5, 4.0); info_card.add_child(hbs)
	var mh_t: Texture2D = CCL.tex(PlayerInfo9I.current_head_rel())
	if mh_t != null:
		var mhs := TextureRect.new(); mhs.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; mhs.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		mhs.texture = mh_t; mhs.position = Vector2(314.0 - 69.0, 21.0); mhs.size = Vector2(138, 108); info_card.add_child(mhs)
	SubPanels.make_lb(info_card, "Lv.%d" % lv_now, Vector2(254, 126), Vector2(120, 24), 20, "FFFBF0", true, false, "UIFont/zhujiemiantili20haowei.fnt")

	# 右侧剩余次数 + 金色「奖励」按钮稳居 fullstar-di2 右区 + (每晚十点发放排名奖励)
	SubPanels.make_lb(info_card, "剩余次数:%d" % t_left, Vector2(452, 24), Vector2(168, 28), 23, "FFFFFF", false, true)
	Dialogs._make_btn(info_card, "idPreView", "奖 励", Vector2(468, 72), Vector2(148, 56), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, _open_reward_preview)
	SubPanels.make_lb(info_card, "(每晚十点发放排名奖励)", Vector2(372, 158), Vector2(246, 26), 19, "ADFF5C", false, true)

	var lb_t: Texture2D = CCL.tex("UIPlay/FB/lineBg.png")
	if lb_t != null:
		var lbs := TextureRect.new(); lbs.texture = lb_t; lbs.position = Vector2(0, 180); info_card.add_child(lbs)

	# 4. 下半主体列表框 Res/UIPlay/FB/diTuBg.png (y=292..1038)
	var list_wrap := Control.new(); list_wrap.position = Vector2(0, 290); list_wrap.size = Vector2(640, 756); root.add_child(list_wrap)
	var dt_t: Texture2D = CCL.tex("UIPlay/FB/diTuBg.png")
	if dt_t != null:
		var dt := NinePatchRect.new(); dt.texture = dt_t; dt.position = Vector2(16, 4); dt.size = Vector2(608, 744)
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: dt.set_patch_margin(s, 22)
		list_wrap.add_child(dt)

	var sc := ScrollContainer.new(); sc.position = Vector2(10, 14); sc.size = Vector2(620, 724); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	list_wrap.add_child(sc); _v_scroll = sc

	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(620, 0); vb.add_theme_constant_override("separation", 4)
	vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	if _tab == 1:
		_fill_opponents(vb)
	else:
		_fill_fame_shop(vb)

func _fill_opponents(vb: VBoxContainer) -> void:
	var opps: Array = _build_opponents()
	var bb_t: Texture2D = CCL.tex("UIPlay/FB/battleBack.png")
	var bs_t: Texture2D = CCL.tex("UICellBack/cellBack_sel_hui4.png")
	var fbg_t: Texture2D = CCL.tex("UIPlay/FormMain/FightCap_BG.png")
	var fzd_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_zhandouli.png")
	var ns_tex: Texture2D = CCL.tex("UIFont/num-sort.png")
	var ns_rects: Array = [Rect2(2, 2, 98, 77), Rect2(2, 81, 98, 77), Rect2(2, 160, 98, 77)]

	for opp in opps:
		var row := Control.new(); row.custom_minimum_size = Vector2(620, 152); row.size = Vector2(620, 152); row.mouse_filter = Control.MOUSE_FILTER_PASS
		vb.add_child(row)
		if bb_t != null:
			var bsp := TextureRect.new(); bsp.texture = bb_t; bsp.position = Vector2((620.0 - bb_t.get_width()) * 0.5, 0); bsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(bsp)
		var sel_sp: TextureRect = null
		if bs_t != null:
			sel_sp = TextureRect.new(); sel_sp.texture = bs_t; sel_sp.position = Vector2((620.0 - bs_t.get_width()) * 0.5, 0); sel_sp.visible = false; sel_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(sel_sp)

		var is_me: bool = bool(opp.get("is_me", false))
		var rk: int = int(opp["ranking"])

		# 严格对齐 UIAthleticsListCell.xml (battleBack 619x159): 等级居中暗槽 / 头像居左凹框 / 战斗力数值下沉入 FightCap_BG!
		SubPanels.make_lb(row, "等级:%d" % int(opp["lv"]), Vector2(46, 10), Vector2(130, 26), 22, "FFFFFF")
		var av_rel: String = PlayerInfo9I.current_square_head_rel() if is_me else ("Cards/head/%s.png" % str(opp["icon"]))
		_draw_square_icon(row, Vector2(48, 46), 96.0, av_rel, "orange" if is_me else "blue")

		if fbg_t != null:
			var f1 := TextureRect.new(); f1.texture = fbg_t; f1.position = Vector2(158, 52); f1.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(f1)
		if fzd_t != null:
			var f2 := TextureRect.new(); f2.texture = fzd_t; f2.position = Vector2(172, 26); f2.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(f2)
		SubPanels.make_lb(row, str(int(opp["cap"])), Vector2(302, 46), Vector2(180, 38), 33, "FFEBA3")
		SubPanels.make_lb(row, str(opp["name"]) + (" (自己)" if is_me else ""), Vector2(174, 100), Vector2(280, 32), 24, "6DFF66" if is_me else "F0FFFC")

		# 右侧排名: 1~3 用 num-sort.png 原版大字，4~10 用 num-brown.fnt，>10 显示「排名XXX」!
		if rk <= 3 and ns_tex != null:
			var at := AtlasTexture.new(); at.atlas = ns_tex; at.region = ns_rects[rk - 1]
			var sp_r := TextureRect.new(); sp_r.texture = at; sp_r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			sp_r.position = Vector2(496, 48); sp_r.size = Vector2(80, 62); sp_r.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(sp_r)
		elif rk <= 10:
			SubPanels.make_lb(row, str(rk), Vector2(486, 56), Vector2(96, 44), 34, "FFEABD", true, false, "UIFont/num-brown.fnt")
		else:
			SubPanels.make_lb(row, "排名%d" % rk, Vector2(456, 62), Vector2(130, 32), 24, "FFEABD", false, true)

		var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = row.size; hit.mouse_filter = Control.MOUSE_FILTER_PASS; row.add_child(hit)
		hit.button_down.connect(func(): if sel_sp != null: sel_sp.visible = true)
		hit.button_up.connect(func(): if sel_sp != null: sel_sp.visible = false)
		var o_cap: Dictionary = opp
		hit.pressed.connect(func():
			if _drag_dist >= 8.0: return
			if bool(o_cap.get("is_me", false)):
				Dialogs.show_brocast(get_tree().current_scene, "不能挑战自己！", "red"); return
			if int(_st.get("times_left", 0)) <= 0:
				_open_baihuling_modal(o_cap); return
			_open_vs_otherform_modal(o_cap)
		)

# === 原版「兑 换」声望商店 (JingJiRewards.lua 全部 20 条真品!) ===
func _fill_fame_shop(vb: VBoxContainer) -> void:
	var cbg_t: Texture2D = CCL.tex("UIPlay/FB/battleBack.png")
	if cbg_t == null: cbg_t = CCL.tex("UICellBack/cellBack_Style2_nor.png")
	var fm_ic: Texture2D = CCL.tex("UIPlay/fame.png")
	for it in _rewards_cfg:
		var idx_k: String = str(int(it["idx"]))
		var max_b: int = int(it["buy_times"])
		var bought_n: int = int(_st.get("bought", {}).get(idx_k, 0))
		var left_b: int = maxi(0, max_b - bought_n)
		if left_b <= 0: continue

		# 严格对齐 UIFameListCell.xml (battleBack 620x160): 声望图标+价格位于左上暗槽内，绝不越界!
		var row := Control.new(); row.custom_minimum_size = Vector2(620, 158); row.size = Vector2(620, 158); row.mouse_filter = Control.MOUSE_FILTER_PASS
		vb.add_child(row)
		if cbg_t != null:
			var bsp := TextureRect.new(); bsp.texture = cbg_t; bsp.position = Vector2((620.0 - cbg_t.get_width()) * 0.5, 0)
			bsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(bsp)

		if fm_ic != null:
			var spf := TextureRect.new(); spf.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; spf.texture = fm_ic
			spf.position = Vector2(46, 8); spf.size = Vector2(28, 28); spf.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(spf)
		SubPanels.make_lb(row, str(int(it["cost"])), Vector2(80, 8), Vector2(110, 28), 22, "F0FFFC")

		var iid: int = int(it["item_id"])
		_draw_reward_icon(row, Vector2(46, 46), 94.0, iid)
		SubPanels.make_lb(row, str(it["name"]), Vector2(162, 42), Vector2(276, 30), 23, "BDFFF1")
		SubPanels.make_lb(row, str(it["desc"]), Vector2(162, 76), Vector2(276, 36), 18, "FFFFFF")
		SubPanels.make_lb(row, "今日可兑: %d/%d" % [left_b, max_b], Vector2(158, 114), Vector2(220, 26), 19, "6DFF66")

		var it_cap: Dictionary = it
		Dialogs._make_btn(row, "idEx_" + idx_k, "兑 换", Vector2(444, 58), Vector2(146, 58), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 22, func():
			if _drag_dist >= 8.0: return
			var cost_v: int = int(it_cap["cost"])
			if int(_st.get("fame", 0)) < cost_v:
				Dialogs.show_brocast(get_tree().current_scene, "声望不足！需要 %d 声望" % cost_v, "red"); return
			Dialogs.show_comfirm(get_tree().current_scene, "#FFFFFF确认消耗 #FFD15F%d 声望#FFFFFF 兑换 #00FF00【%s】#FFFFFF 吗？" % [cost_v, str(it_cap["name"])], func():
				if int(_st.get("fame", 0)) < cost_v: return
				var s_id: String = str(int(it_cap["item_id"]))
				var ok_d: bool = false
				if s_id.length() == 9 and s_id.begins_with("2"):
					ok_d = bool(_account.call("s8_recruit_fabaos", 0, [int(it_cap["item_id"])]).get("published", false))
				elif s_id.length() == 9 and s_id.begins_with("1"):
					ok_d = bool(_account.call("s8_recruit_cards", 0, 0, [int(it_cap["item_id"])]).get("published", false))
				elif s_id.length() == 9 and s_id.begins_with("6"):
					ok_d = bool(_account.call("s9d_trade", {"gain_chips": {s_id: 1}}).get("published", false))
				else:
					ok_d = bool(_account.call("s9d_trade", {"gain_items": {s_id: 1}}).get("published", false))
				if not ok_d:
					Dialogs.show_brocast(get_tree().current_scene, "兑换入库失败，请检查背包上限", "red"); return
				_st["fame"] = int(_st.get("fame", 0)) - cost_v
				_st["bought"][idx_k] = int(_st["bought"].get(idx_k, 0)) + 1
				_save_state(); _render()
				Dialogs.show_brocast(get_tree().current_scene, "兑换成功！获得【%s】×1" % str(it_cap["name"]), "green")
			, Callable(), 500, "确 定", "取 消", "声望兑换")
		)

# === ★ 原版「VS 双方阵型对决页」(对照贴吧图 1: 上敌5船 / 中编队-VS-开战 / 下我方5船+支援!) ===
func _open_vs_otherform_modal(opp: Dictionary) -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 140; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov

	var bg1: Texture2D = CCL.tex("UIPlay/DeskTop/otherDi.jpg")
	if bg1 != null:
		var sp1 := TextureRect.new(); sp1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp1.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		sp1.texture = bg1; sp1.size = ov.size; ov.add_child(sp1)
	# duibiBg.png (640x960) 铺满全屏 640x1055 (已自带原版「VS」闪电、上下「战斗力」金标与 10 个线框!)
	var bg2: Texture2D = CCL.tex("UIPlay/FB/duibiBg.png")
	if bg2 != null:
		var sp2 := TextureRect.new(); sp2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp2.texture = bg2; sp2.size = ov.size; ov.add_child(sp2)

	var fm_l2: Texture2D = CCL.tex("UIPlay/FormMain/FM_Left.png")
	if fm_l2 != null: var fl2 := TextureRect.new(); fl2.texture = fm_l2; fl2.position = Vector2(0, 0); ov.add_child(fl2)
	Dialogs._make_btn(ov, "idVsBack", "", Vector2(18, 8), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, _close_sub)

	# 左侧原版「支 援」挂件 (UIOtherForm.xml:247 btn_zhiyuan_nor 84x119!)
	var zy_t: Texture2D = CCL.tex("UIPlay/FB/btn_zhiyuan_nor.png")
	if zy_t != null:
		var zys := TextureRect.new(); zys.texture = zy_t; zys.position = Vector2(0, 210); ov.add_child(zys)

	# 敌方昵称 (Top 0,-26) + 纯数字敌方战力紧靠原图「战斗力」左侧 (绝不重字!)
	SubPanels.make_lb(ov, str(opp["name"]), Vector2(160, 12), Vector2(320, 32), 25, "FFF8E4", true)
	SubPanels.make_lb(ov, str(int(opp["cap"])), Vector2(342, 48), Vector2(168, 36), 30, "FFF4C3", false, true)

	# 严格按 UIOtherForm.xml 百分比精确卡进 duibiBg.png 上半 5 个敌舰槽位!
	var e_ships: Array = opp.get("ships", [141101001, 141101002, 141101003])
	var e_pos: Array = [Vector2(92, 102), Vector2(264, 102), Vector2(432, 102), Vector2(181, 282), Vector2(347, 282)]
	for ei in range(mini(5, e_ships.size())):
		_draw_vs_ship_slot(ov, e_pos[ei], int(e_ships[ei]), int(opp["lv"]))

	# 中间：左「编 队」— 中(原图 VS 闪电，零重字!) — 右「开 战」(UIOtherForm.xml:205,212!)
	Dialogs._make_btn(ov, "idVsEdit", "", Vector2(33, 454), Vector2(146, 146), "UIPlay/FB/btn_biandui_nor.png", "UIPlay/FB/btn_biandui_sel.png", "UIPlay/FB/btn_biandui_nor.png", "", 22, func():
		_close_sub(); open_form_edit_requested.emit()
	)
	Dialogs._make_btn(ov, "idVsFight", "", Vector2(468, 454), Vector2(146, 146), "UIPlay/SelectForm/btn_kaizhan_nor.png", "UIPlay/SelectForm/btn_kaizhan_sel.png", "UIPlay/SelectForm/btn_kaizhan_nor.png", "", 22, func():
		_st["times_left"] = maxi(0, int(_st.get("times_left", 1)) - 1)
		_save_state()
		_close_sub()
		arena_fight_launch_requested.emit(opp)
	)

	# 下半：严格按 UIOtherForm.xml 百分比卡进 duibiBg.png 下半 5 个我方槽位!
	var my_slots: Array = _my_live_slots()
	var m_pos: Array = [Vector2(181, 608), Vector2(347, 608), Vector2(92, 790), Vector2(264, 790), Vector2(432, 790)]
	for mi in range(5):
		if mi < my_slots.size():
			_draw_vs_ship_slot(ov, m_pos[mi], int(my_slots[mi]["cid"]), int(my_slots[mi]["lv"]))
		else:
			var emp_bg := ColorRect.new(); emp_bg.color = Color(0.16, 0.19, 0.22, 1.0); emp_bg.position = m_pos[mi] + Vector2(3, 3); emp_bg.size = Vector2(106, 164); ov.add_child(emp_bg)
			var emp_t: Texture2D = CCL.tex("UIPlay/card_backg.png")
			if emp_t != null:
				var emp := TextureRect.new(); emp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; emp.texture = emp_t
				emp.position = m_pos[mi]; emp.size = Vector2(112, 170); ov.add_child(emp)
			var cn_t: Texture2D = CCL.tex("UIQuality/color_null.png")
			if cn_t != null: var cns := TextureRect.new(); cns.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; cns.texture = cn_t; cns.position = m_pos[mi]; cns.size = Vector2(112, 170); ov.add_child(cns)

	# 纯数字我方战力紧靠原图左下「战斗力」右侧 (绝不重字!) + 我方昵称居中底部!
	var my_nm: String = PlayerInfo9I.current_nickname(str(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_name", "O10C_TEST")))
	SubPanels.make_lb(ov, str(_my_live_power()), Vector2(140, 976), Vector2(200, 36), 30, "FFF4C3")
	SubPanels.make_lb(ov, my_nm, Vector2(160, 1018), Vector2(320, 30), 25, "FFF8E4", true)

func _draw_vs_ship_slot(parent: Node, pos: Vector2, cid: int, lv: int) -> void:
	# 100% 严格按 UICardLargeBase.lua + UISelectFormCard.xml (114x172):
	# - 真半身竖立绘: Cards/fight/<c_icon>_0.png (180x260, 原版精确裁切!)
	# - 专属品质底/外框: UIQuality/card_backg_<col>.png + UIQuality/colorB-<col>.png
	# - 左上舰种标: UIIcon/Profession/<1..8>.png
	# - 左侧竖排星级: UIPlay/CardList/star-nor.png
	var box := Control.new(); box.position = pos; box.size = Vector2(112, 170); parent.add_child(box)
	var ccfg: Dictionary = _cat.call("config", "Cards", cid) if _cat != null else {}
	var col: String = str(ccfg.get("color", "orange" if str(cid).begins_with("15") else "purple"))
	var ic: String = str(ccfg.get("c_icon", str(cid)))
	var star_cnt: int = int(ccfg.get("star", 5 if col == "orange" else (4 if col == "purple" else 3)))
	var ship_tp: int = int(ccfg.get("c_profession", int(str(cid).substr(2, 1)) if str(cid).length() >= 3 else 1))

	var bk_t: Texture2D = CCL.tex("UIQuality/card_backg_%s.png" % col)
	if bk_t == null: bk_t = CCL.tex("UIPlay/card_backg.png")
	if bk_t != null: var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = bk_t; bk.size = box.size; box.add_child(bk)

	# 100% 原版半身竖立绘 Cards/fight/<c_icon>_0.png (180x260!)
	var it: Texture2D = CCL.tex("Cards/fight/%s_0.png" % ic)
	if it == null: it = CCL.tex("Cards/head/%s.png" % ic)
	if it != null:
		var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		s2.texture = it; s2.position = Vector2(5, 6); s2.size = Vector2(102, 158); box.add_child(s2)

	# 100% 原版专属品质外框 Res/UIQuality/colorB-<col>.png!
	var fr: Texture2D = CCL.tex("UIQuality/colorB-%s.png" % col)
	if fr == null: fr = CCL.tex("UIIcon/iconKuang/prop-%s.png" % col)
	if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = box.size; box.add_child(s3)

	# 左侧竖排星级 Res/UIPlay/CardList/star-nor.png
	var st_t: Texture2D = CCL.tex("UIPlay/CardList/star-nor.png")
	if st_t != null:
		for si in range(clampi(star_cnt, 1, 5)):
			var stsp := TextureRect.new(); stsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; stsp.texture = st_t
			stsp.position = Vector2(7, 42 + si * 19); stsp.size = Vector2(18, 18); stsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(stsp)

	# 100% 原版左上舰种标 Res/UIIcon/Profession/<1..8>.png!
	var p_tex: Texture2D = CCL.tex("UIIcon/Profession/%d.png" % clampi(ship_tp, 1, 8))
	if p_tex != null:
		var psp := TextureRect.new(); psp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; psp.texture = p_tex
		psp.position = Vector2(5, 5); psp.size = Vector2(22, 22); box.add_child(psp)

	# 底部卡框内部居中 Lv.XX (严格按 UISelectFormCard.xml Bottom -3,18 落于卡内!)
	var lv_lb: Label = SubPanels.make_lb(box, "Lv.%d" % lv, Vector2(8, 142), Vector2(96, 20), 17, "FFFBF0", true, false, "UIFont/zhujiemiantili20haowei.fnt")
	lv_lb.pivot_offset = Vector2(48, 10); lv_lb.scale = Vector2(0.84, 0.84)
	# 等级右侧订婚/结婚图标 (UISelectFormCard.xml:118-127 ring_small / flower_small!)
	var marry_digit: int = (cid / 10) % 10
	var mar_rel: String = "UIPlay/Marry/ring_small.png" if marry_digit >= 2 else ("UIPlay/Marry/flower_small.png" if marry_digit == 1 else "")
	if not mar_rel.is_empty():
		var mt: Texture2D = CCL.tex(mar_rel)
		if mt != null:
			var msp := TextureRect.new(); msp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; msp.texture = mt
			msp.position = Vector2(85, 142); msp.size = Vector2(24, 24); msp.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(msp)

# === 原版奖励说明弹窗 Res/UIPlay/FB/pvpRewradBg.png! ===
func _open_reward_preview() -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 160; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.62); dim.size = ov.size; ov.add_child(dim)
	var pbg: Texture2D = CCL.tex("UIPlay/FB/pvpRewradBg.png")
	if pbg != null:
		var sp := TextureRect.new(); sp.texture = pbg; sp.position = Vector2((640.0 - pbg.get_width()) * 0.5, (1055.0 - pbg.get_height()) * 0.5 - 30); ov.add_child(sp)
	else:
		var box := Control.new(); box.position = Vector2(55, 220); box.size = Vector2(530, 520); ov.add_child(box)
		var kb := NinePatchRect.new(); kb.texture = CCL.tex("UIPlay/kb-scale.png"); kb.size = box.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: kb.set_patch_margin(s, 48)
		box.add_child(kb)
		SubPanels.make_lb(box, "每晚 22:00 根据当前演习排名发放声望奖励！", Vector2(28, 80), Vector2(474, 60), 22, "FFD15F", true)
	Dialogs._make_btn(ov, "idCloseRw", "确 定", Vector2((640.0 - 174.0) * 0.5, 860), Vector2(174, 68), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 26, _close_sub)

# === 原版次数不足购次弹窗 UIBaiHuLing (钻石20 或 演习券6048) ===
func _open_baihuling_modal(opp: Dictionary) -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 160; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.65); dim.size = ov.size; ov.add_child(dim)
	var box := Control.new(); box.position = Vector2(53, 300); box.size = Vector2(534, 400); ov.add_child(box)
	var kb := NinePatchRect.new(); kb.texture = CCL.tex("UIPlay/kb-scale.png"); kb.size = box.size
	for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: kb.set_patch_margin(s, 48)
	box.add_child(kb)
	var bt: Texture2D = CCL.tex("UIPlay/biaotidikuang.png")
	if bt != null: var bsp := TextureRect.new(); bsp.texture = bt; bsp.position = Vector2((534.0 - bt.get_width()) * 0.5, -20); box.add_child(bsp)
	SubPanels.make_lb(box, "提 示", Vector2(140, -12), Vector2(254, 38), 28, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	Dialogs._make_btn(box, "idBhClose", "", Vector2(464, -22), Vector2(75, 77), "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "", 20, _close_sub)

	var cost_g: int = int(_st.get("buy_cost", 20))
	var st_v: Dictionary = _account.call("account_view").get("state", {})
	var gold_own: int = int(st_v.get("resources", {}).get("m_gold", 0))
	var bhl_own: int = int(st_v.get("items", {}).get(str(ITEM_BAIHULING), 0))
	var left_buy: int = maxi(0, _my_vip_buy_max() - int(_st.get("buy_used", 0)))

	SubPanels.make_lb(box, "今日演习次数不足，继续挑战需要消耗：", Vector2(36, 76), Vector2(462, 36), 23, "FFD15F", true)
	SubPanels.make_lb(box, "钻石 %d (拥有:%d)    或    演习券 1 (拥有:%d)" % [cost_g, gold_own, bhl_own], Vector2(30, 148), Vector2(474, 36), 21, "9BE651", true)
	SubPanels.make_lb(box, "今日剩余购买次数：%d" % left_buy, Vector2(36, 206), Vector2(462, 28), 20, "FFFBF0", true)

	Dialogs._make_btn(box, "idUseGold", "钻 石", Vector2(72, 298), Vector2(160, 64), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 24, func():
		if left_buy <= 0: Dialogs.show_brocast(get_tree().current_scene, "今日购买次数已用尽", "red"); return
		if gold_own < cost_g: Dialogs.show_brocast(get_tree().current_scene, "钻石不足!", "red"); return
		var tr: Dictionary = _account.call("s9d_trade", {"gold_cost": cost_g})
		if not tr.get("published", false): return
		_st["buy_used"] = int(_st.get("buy_used", 0)) + 1
		_st["times_left"] = int(_st.get("times_left", 0)) + 1
		_save_state(); _close_sub(); _open_vs_otherform_modal(opp)
	)
	Dialogs._make_btn(box, "idUseNew", "演习券", Vector2(302, 298), Vector2(160, 64), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 24, func():
		if bhl_own <= 0: Dialogs.show_brocast(get_tree().current_scene, "演习券不足！", "red"); return
		var tr2: Dictionary = _account.call("s9d_trade", {"consume_items": {str(ITEM_BAIHULING): 1}})
		if not tr2.get("published", false): return
		_st["times_left"] = int(_st.get("times_left", 0)) + 1
		_save_state(); _close_sub(); _open_vs_otherform_modal(opp)
	)

func _draw_square_icon(parent: Node, pos: Vector2, sz: float, rel: String, col: String) -> void:
	var box := Control.new(); box.position = pos; box.size = Vector2(sz, sz); box.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(box)
	var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = box.size; box.add_child(bk)
	var it: Texture2D = CCL.tex(rel)
	if it != null:
		var sp := TextureRect.new(); sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sp.texture = it; sp.position = Vector2(4, 4); sp.size = box.size - Vector2(8, 8); box.add_child(sp)
	var fr: Texture2D = CCL.tex("UIIcon/iconKuang/prop-%s.png" % col)
	if fr != null: var fsp := TextureRect.new(); fsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; fsp.texture = fr; fsp.size = box.size; box.add_child(fsp)

func _draw_reward_icon(parent: Node, pos: Vector2, sz: float, iid: int) -> void:
	var s: String = str(iid); var col: String = "purple"; var rel: String = ""
	if s.length() == 9 and s.begins_with("6"):
		var cc: Dictionary = _cat.call("config", "Cards", int("1" + s.substr(1))) if _cat != null else {}
		rel = "Cards/head/%s.png" % str(cc.get("c_icon", "1" + s.substr(1))); col = "orange" if s[1] == "5" else "purple"
	elif s.length() == 9 and s.begins_with("2"):
		var fc: Dictionary = _cat.call("config", "Fabaos", iid) if _cat != null else {}
		rel = "Fabaos/MiniFabaos/%s.png" % str(fc.get("c_icon", s)); col = str(fc.get("color", "blue"))
	elif s.length() == 9 and s.begins_with("1"):
		var cc2: Dictionary = _cat.call("config", "Cards", iid) if _cat != null else {}
		rel = "Cards/head/%s.png" % str(cc2.get("c_icon", s)); col = str(cc2.get("color", "purple"))
	else:
		var info: Dictionary = _rcat.call("lookup_i", iid) if _rcat != null else {}
		if not info.is_empty(): col = str(info.get("color", "blue")); rel = str(info.get("icon", "")).trim_prefix("Res/")
		else: rel = "Items/MiniItems/%d.png" % iid; col = "blue"
	_draw_square_icon(parent, pos, sz, rel, col)
	if s.length() == 9 and s.begins_with("6"):
		var sl: Texture2D = CCL.tex("UIPlay/item-soul.png")
		if sl != null:
			var ss := TextureRect.new(); ss.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ss.texture = sl
			ss.position = pos; ss.size = Vector2(sz, sz); ss.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(ss)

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
