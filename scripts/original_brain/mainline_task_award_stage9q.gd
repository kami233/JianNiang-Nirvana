extends Control
# Stage 9Q: 100% Source-Aligned Task Award Center (母港功能 → 奖励 / Model/Play/Task)
# Parses Model/Config/Tasks.lua real step chains, sorts claimable (+3000) to top, atomic rewards!

signal close_requested

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const RewardCat = preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")
const SAVE_PATH: String = "user://jn_stage9q_task_award_v1.json"

var _account: RefCounted = null
var _rcat: RefCounted = null
var _tasks_cfg: Array = []
var _st: Dictionary = {}
var _ui_root: Control = null
var _v_scroll: ScrollContainer = null
var _drag_on: bool = false
var _drag_y: float = 0.0
var _drag_dist: float = 0.0

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	_rcat = RewardCat.new(); _rcat.call("load_catalog_i")
	var cp: String = "res://legacy_ui/original_brain/TaskAwardConfig.json"
	if FileAccess.file_exists(cp):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(cp))
		if parsed is Dictionary and parsed.get("tasks") is Array: _tasks_cfg = parsed["tasks"]
	_load_state()
	name = "NativePage_TaskAward_9Q"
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
				_st["login_days"] = int(_st.get("login_days", 1)) + 1
				_st["vip_daily_claimed"] = false
				_save_state()
			if not _st.has("steps"): _st["steps"] = {}
			return
	_st = {"day": today, "login_days": 1, "vip_daily_claimed": false, "steps": {}}
	_save_state()

func _save_state() -> void:
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_st)); f.close()

func _cur_progress_for(ttype: String) -> int:
	var st: Dictionary = _account.call("account_view").get("state", {})
	var ctx: Dictionary = st.get("packet_context", {})
	match ttype:
		"level": return int(ctx.get("m_level", 1))
		"login", "continue_login": return int(_st.get("login_days", 1))
		"finish_scene", "finish_level2_scene": return int(ctx.get("m_fb_scene", 5))
		"finish_fight": return int(ctx.get("m_fb_scene", 5)) * 5 + int(ctx.get("m_fb_fight", 4))
		"recharge": return int(ctx.get("m_vip_level", 4)) * 500
		_: return int(ctx.get("m_level", 1))

func _type_weight(ttype: String) -> int:
	match ttype:
		"login": return 700
		"continue_login": return 600
		"recharge": return 500
		"level": return 400
		"finish_scene": return 300
		"finish_fight": return 200
		"priesthood_level": return 100
		_: return 50

func _render() -> void:
	if is_instance_valid(_ui_root): remove_child(_ui_root); _ui_root.queue_free()
	_v_scroll = null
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
	var tl: Label = SubPanels.make_lb(win, "奖    励", Vector2(129, -56), Vector2(382, 54), 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; tl.z_index = 14
	Dialogs._make_btn(win, "idTaBack", "", Vector2(18, -62), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, func(): close_requested.emit()).z_index = 18

	var sc := ScrollContainer.new(); sc.position = Vector2(10, 22); sc.size = Vector2(620, 916); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	win.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(620, 0); vb.add_theme_constant_override("separation", 6); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	# 组装所有活跃任务步 (含 VIP 每日福利 + Tasks.lua 全部成就链!)，按 UITask.lua 权重排序!
	var rows: Array = []
	var vip_lv: int = int(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_vip_level", 4))
	if vip_lv > 0 and not bool(_st.get("vip_daily_claimed", false)):
		rows.append({
			"tid": 101, "type": "vip_daily", "step_idx": 0, "name": "VIP %d 每日钻石福利" % vip_lv,
			"desc": "每日免费领取 VIP 专属补贴", "cur": 1, "req": 1, "award_type": "gold", "award_val": vip_lv * 30, "award_num": 1,
			"claimable": true, "weight": 6000,
		})

	for tk in _tasks_cfg:
		var tid: int = int(tk["id"]); var ttype: String = str(tk["type"])
		var steps: Array = tk.get("steps", [])
		var done_n: int = int(_st.get("steps", {}).get(str(tid), 0))
		if done_n >= steps.size(): continue
		var st_d: Dictionary = steps[done_n]
		var cur_v: int = _cur_progress_for(ttype)
		var req_v: int = maxi(1, int(st_d.get("require", 1)))
		var ok_c: bool = (cur_v >= req_v)
		rows.append({
			"tid": tid, "type": ttype, "step_idx": done_n,
			"name": str(st_d.get("name", "任务")), "desc": str(st_d.get("desc", "")),
			"cur": mini(cur_v, req_v), "req": req_v,
			"award_type": str(st_d.get("award_type", "gold")),
			"award_val": int(st_d.get("award_val", 50)),
			"award_num": int(st_d.get("award_num", 1)),
			"claimable": ok_c,
			"weight": (3000 if ok_c else 0) + _type_weight(ttype),
		})
	rows.sort_custom(func(a, b): return int(a["weight"]) > int(b["weight"]))

	if rows.is_empty():
		SubPanels.make_lb(vb, "所有成就奖励均已全部领取！", Vector2.ZERO, Vector2(620, 120), 24, "6DFF66", true)
		return

	var cbg: Texture2D = CCL.tex("UICellBack/cellBack_Style2_nor.png")
	for r in rows:
		var row := Control.new(); row.custom_minimum_size = Vector2(620, 126); row.size = Vector2(620, 126); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
		if cbg != null: var bsp2 := TextureRect.new(); bsp2.texture = cbg; bsp2.position = Vector2((620.0 - cbg.get_width()) * 0.5, 0); bsp2.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(bsp2)
		_draw_award_icon(row, Vector2(32, 18), 88.0, str(r["award_type"]), int(r["award_val"]), int(r["award_num"]))
		SubPanels.make_lb(row, str(r["name"]), Vector2(138, 16), Vector2(316, 30), 22, "FFD15F")
		SubPanels.make_lb(row, str(r["desc"]), Vector2(138, 52), Vector2(310, 28), 18, "F0FFFC")
		var prog_col: String = "6DFF66" if bool(r["claimable"]) else "C9FCFF"
		SubPanels.make_lb(row, "进度：%d / %d" % [int(r["cur"]), int(r["req"])], Vector2(138, 86), Vector2(260, 26), 19, prog_col)

		var r_cap: Dictionary = r
		var b_get := Dialogs._make_btn(row, "idGet_%d" % int(r["tid"]), "领 取", Vector2(462, 34), Vector2(126, 56),
			"UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 23, func():
			if _drag_dist >= 8.0: return
			_claim_task_row(r_cap)
		)
		b_get.disabled = not bool(r["claimable"])

func _claim_task_row(r: Dictionary) -> void:
	var at: String = str(r["award_type"]); var av: int = int(r["award_val"]); var an: int = maxi(1, int(r["award_num"]))
	var pay: Dictionary = {}
	var tip: String = ""
	if at == "gold": pay["gold_gain"] = av; tip = "钻石 +%d" % av
	elif at == "money": pay["money_gain"] = av; tip = "资源 +%d" % av
	elif at == "energy": pay["energy_gain"] = av; tip = "燃料 +%d" % av
	else:
		pay["gain_items"] = {str(av): an}; tip = "道具 #%d ×%d" % [av, an]
	var res: Dictionary = _account.call("s9d_trade", pay)
	if not res.get("published", false):
		Dialogs.show_brocast(get_tree().current_scene, "领取失败！", "red"); return
	if int(r["tid"]) == 101:
		_st["vip_daily_claimed"] = true
	else:
		var k: String = str(int(r["tid"]))
		_st["steps"][k] = int(_st["steps"].get(k, 0)) + 1
	_save_state(); _render()
	Dialogs.show_brocast(get_tree().current_scene, "领取成功！获得 %s！" % tip, "green")

func _draw_award_icon(parent: Node, pos: Vector2, sz: float, at: String, av: int, an: int) -> void:
	var box := Control.new(); box.position = pos; box.size = Vector2(sz, sz); box.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(box)
	var rel: String = "UIPlay/gold.png"; var col: String = "orange"; var q_txt: String = "x%d" % av
	if at == "gold":
		rel = "UIPlay/big-gold.png" if CCL.tex("UIPlay/big-gold.png") != null else "UIPlay/gold.png"
		col = "orange"; q_txt = "x%d" % av
	elif at == "money":
		rel = "UIPlay/big-money.png" if CCL.tex("UIPlay/big-money.png") != null else "UIPlay/prop-money.png"
		col = "blue"; q_txt = "x%d" % av
	elif at == "energy":
		rel = "UIPlay/big-energy.png"; col = "green"; q_txt = "x%d" % av
	else:
		var info: Dictionary = _rcat.call("lookup_i", av) if _rcat != null else {}
		if not info.is_empty(): col = str(info.get("color", "purple")); rel = str(info.get("icon", "")).trim_prefix("Res/")
		else: rel = "Items/MiniItems/%d.png" % av; col = "purple"
		if CCL.tex(rel) == null: rel = "Items/MiniItems/8001.png"; col = "orange"
		q_txt = "x%d" % an
	var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = box.size; box.add_child(bk)
	var gd: Texture2D = CCL.tex("UIPlay/bj-%s.png" % col)
	if gd != null: var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(2, 2); s1.size = box.size - Vector2(4, 4); box.add_child(s1)
	var it: Texture2D = CCL.tex(rel)
	if it != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = it; s2.position = Vector2(8, 8); s2.size = box.size - Vector2(16, 16); box.add_child(s2)
	var fr: Texture2D = CCL.tex("UIIcon/iconKuang/prop-%s.png" % col)
	if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = box.size; box.add_child(s3)
	SubPanels.make_lb(box, q_txt, Vector2(0, sz - 22), Vector2(sz - 4, 20), 15, "FFFFFF", false, true, "UIFont/zhujiemiantili20haowei.fnt")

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
