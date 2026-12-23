extends Control
# Stage 9E (100% Source-Exact UIDailyTask.xml + UIDailyTaskCell.xml + UIDailyTask.lua):
# - Directly renders UIDailyTask.json (UIWinBackBase 640x792 below UIHeadInfo, above bottom 6-bar — matches original screenshot #1!)
# - Upper Task Table: shibiaoti_blue.png header + 640x77 rows with di2.png (581x62), go/go_sel.png & check.png, auto-sorts finished to bottom!
# - Lower Dual Reward Box: k-scale5.png (590x322) + shibiaoti_blue + dayRewd.png / weakRewd.png + 4 daily (25/50/70/90) & 3 weekly (300/480/650)
#   UIMaterialItemBase boxes with bouncing cangetprize.png flash & taken.png stamp!

signal close_requested
signal navigate_requested(route_name: String)

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const RewardCat = preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")
const SAVE_PATH: String = "user://jn_stage9b_daily_task_v1.json"

const BOX_REWARDS: Dictionary = {
	"daily_0":  {"gold": 30,  "money": 15000,  "items": {"501000001": 3},        "desc": "每日25分宝箱：30钻 + 1.5万资源 + 3加速维修"},
	"daily_1":  {"gold": 50,  "money": 30000,  "items": {"7011": 3},             "desc": "每日50分宝箱：50钻 + 3万资源 + 3开发券"},
	"daily_2":  {"gold": 80,  "money": 50000,  "items": {"331000001": 5, "331000002": 5}, "desc": "每日70分宝箱：80钻 + 5万资源 + 突破材×10"},
	"daily_3":  {"gold": 120, "money": 80000,  "items": {"8001": 3, "8007": 3},  "desc": "每日90分宝箱：120钻 + 8万资源 + 3金钥匙 + 3青铜箱"},
	"weekly_0": {"gold": 200, "money": 120000, "items": {"7011": 8, "501000001": 10}, "desc": "每周300分宝箱：200钻 + 12万资源 + 8开发券 + 10维修"},
	"weekly_1": {"gold": 350, "money": 200000, "items": {"8001": 5, "331000003": 10}, "desc": "每周480分宝箱：350钻 + 20万资源 + 5金钥匙 + 10高阶材"},
	"weekly_2": {"gold": 600, "money": 350000, "items": {"8001": 10, "331000004": 15}, "desc": "每周650分宝箱：600钻 + 35万资源 + 10金钥匙 + 15螺旋桨"},
}

var _account: RefCounted = null
var _rcat: RefCounted = null
var _cfg: Dictionary = {}
var _state: Dictionary = {}
var _xml_root: Control = null
var _scroll: ScrollContainer = null
var _drag_on: bool = false
var _drag_y: float = 0.0
var _drag_dist: float = 0.0

static func record_progress(task_key: String, delta: int = 1) -> void:
	var today: String = Time.get_date_string_from_system()
	var st: Dictionary = _load_static_state(today)
	var prog: Dictionary = st.get("prog", {})
	prog[task_key] = int(prog.get(task_key, 0)) + delta
	st["prog"] = prog
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(st)); f.close()

static func _load_static_state(today: String) -> Dictionary:
	var week_tag: String = today.substr(0, 7) + "_W" + str(clampi((int(today.substr(8, 2)) - 1) / 7 + 1, 1, 5))
	if FileAccess.file_exists(SAVE_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if d is Dictionary:
			if str(d.get("day", "")) != today:
				# 跨天前将昨日未累加的积分并入本周累计
				d["week_base_score"] = int(d.get("week_base_score", 0)) + int(d.get("last_day_score", 0))
				d["day"] = today; d["prog"] = {}; d["daily_step"] = 0; d["last_day_score"] = 0
			if str(d.get("week", "")) != week_tag:
				d["week"] = week_tag; d["week_base_score"] = 0; d["weekly_step"] = 0
			if not d.has("prog"): d["prog"] = {}
			if not d.has("daily_step"): d["daily_step"] = 0
			if not d.has("weekly_step"): d["weekly_step"] = 0
			if not d.has("week_base_score"): d["week_base_score"] = 0
			return d
	return {"day": today, "week": week_tag, "prog": {}, "daily_step": 0, "weekly_step": 0, "week_base_score": 0, "last_day_score": 0}

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	_rcat = RewardCat.new(); _rcat.call("load_catalog_i")
	var cp: String = "res://legacy_ui/original_brain/DailyTaskConfig.json"
	if FileAccess.file_exists(cp):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(cp))
		if parsed is Dictionary: _cfg = parsed
	_state = _load_static_state(Time.get_date_string_from_system())
	_save_state()
	name = "NativePage_DailyTask_9B"
	# 精确对齐原版 UIDailyTask.xml: 悬浮于 UIHeadInfo 下方与底栏 6 键上方 (不盖母港顶部玩家头像!)
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 200
	mouse_filter = Control.MOUSE_FILTER_PASS
	_render()
	return true

func _save_state() -> void:
	_state["last_day_score"] = _calc_today_score()
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_state)); f.close()

func _calc_today_score() -> int:
	var sc: int = 0
	var prog: Dictionary = _state.get("prog", {})
	for t in _cfg.get("tasks", []):
		var tid: String = str(t.get("id", ""))
		var need: int = maxi(1, int(t.get("times", 1)))
		if int(prog.get(tid, 0)) >= need: sc += int(t.get("activity", 0))
	return sc

# 严格对齐 UIDailyTask.lua:273-432 全部 15 项任务精准跳转路由!
func _route_for_task(tid: String) -> String:
	match tid:
		"playAndWinNormalCopyMapFight", "playAndWinExpertCopyMapFight": return "出击"
		"playAndWinMaShangYouQianFight", "playAndWinMaShangYouTaoFight", "playCampWarDonate", "playJingJiFight", "playCampWarPvEFight", "playCampWarPvPFight": return "战斗"
		"playBuyMoney": return "精彩活动"
		"playBuyCard": return "船坞"
		"playAndWinWenWangFangXianFight": return "舰娘"
		"playAndWinWenZhongAiCaiFight", "playFabaoStrengthen": return "装备"
		"playBuyEnergy": return "补充燃料"
		"playTreasureHunt": return "修复"
		_: return "出击"

func _input(ev: InputEvent) -> void:
	if not is_visible_in_tree() or not is_instance_valid(_scroll): return
	var bar: ScrollBar = _scroll.get_v_scroll_bar()
	var hi: int = maxi(0, int(floor(bar.max_value - bar.page)))
	if hi <= 0: return
	var cur: Vector2 = get_global_mouse_position()
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed and _scroll.get_global_rect().has_point(cur):
			_scroll.scroll_vertical = clampi(_scroll.scroll_vertical - 80, 0, hi); get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed and _scroll.get_global_rect().has_point(cur):
			_scroll.scroll_vertical = clampi(_scroll.scroll_vertical + 80, 0, hi); get_viewport().set_input_as_handled()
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

# 原版 UIMaterialItemBase (scale 0.8 = 88x88) + 跳动 cangetprize.png 闪标 + taken.png + 底部 di2(51x32) 积分标!
func _draw_prize_box(parent: Control, center_x: float, top_y: float, item_id: int, step_val: int, score_now: int, step_idx: int, ongoing_idx: int, is_daily: bool) -> void:
	var taken: bool = (step_idx < ongoing_idx)
	var flash: bool = (step_idx == ongoing_idx and score_now >= step_val)
	var rk: String = ("daily_" if is_daily else "weekly_") + str(step_idx)

	var sz: float = 88.0 # 原版 110x0.8 = 88x88
	var btn := Button.new(); btn.flat = true; btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2(center_x - sz * 0.5, top_y); btn.size = Vector2(sz, sz); parent.add_child(btn)

	var info: Dictionary = _rcat.call("lookup_i", item_id) if _rcat != null else {}
	var col: String = str(info.get("color", "purple")) if not info.is_empty() else "purple"
	var icon_rel: String = str(info.get("icon", "")).trim_prefix("Res/") if not info.is_empty() else ("Items/MiniItems/%d.png" % item_id)
	if CCL.tex(icon_rel) == null: icon_rel = "UIPlay/big-gold.png"

	var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = btn.size; bk.mouse_filter = Control.MOUSE_FILTER_IGNORE; btn.add_child(bk)
	var gd: Texture2D = CCL.tex("UIPlay/bj-%s.png" % col)
	if gd != null: var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(2, 2); s1.size = btn.size - Vector2(4, 4); s1.mouse_filter = Control.MOUSE_FILTER_IGNORE; btn.add_child(s1)
	var it: Texture2D = CCL.tex(icon_rel)
	if it != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = it; s2.position = Vector2(5, 5); s2.size = btn.size - Vector2(10, 10); s2.mouse_filter = Control.MOUSE_FILTER_IGNORE; btn.add_child(s2)
	var fr: Texture2D = CCL.tex("UIIcon/iconKuang/prop-%s.png" % col)
	if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = btn.size; s3.mouse_filter = Control.MOUSE_FILTER_IGNORE; btn.add_child(s3)

	if taken:
		var tk: Texture2D = CCL.tex("UIPlay/Active/taken.png")
		if tk != null:
			var ts := TextureRect.new(); ts.texture = tk; ts.position = (btn.size - tk.get_size()) * 0.5; ts.mouse_filter = Control.MOUSE_FILTER_IGNORE; btn.add_child(ts)
	elif flash:
		# 原版 UIMaterialItemBase.lua:24-31 上下跳动 10px 的 cangetprize.png 气泡!
		var fl_t: Texture2D = CCL.tex("UIPlay/Active/cangetprize.png")
		if fl_t != null:
			var fl := TextureRect.new(); fl.texture = fl_t; fl.position = Vector2((sz - fl_t.get_width()) * 0.5, -24); fl.mouse_filter = Control.MOUSE_FILTER_IGNORE; btn.add_child(fl)
			var tw: Tween = fl.create_tween().set_loops()
			tw.tween_property(fl, "position:y", -34.0, 0.5); tw.tween_property(fl, "position:y", -24.0, 0.5)

	# 宝箱正下方原版 di2.png (51x32) 积分牌 + zhujiemiantili20haowei.fnt 数字 (贴吧图1!)
	var di2: Texture2D = CCL.tex("UIPlay/di2.png")
	if di2 != null:
		var np := NinePatchRect.new(); np.texture = di2; np.position = Vector2(center_x - 25.5, top_y + sz - 22.0); np.size = Vector2(51, 32)
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 10)
		parent.add_child(np)
	SubPanels.make_lb(parent, str(step_val), Vector2(center_x - 26.0, top_y + sz - 20.0), Vector2(52, 28), 20, "5EFF5E" if flash else "FFFBF0", true, false, "UIFont/zhujiemiantili20haowei.fnt")

	btn.pressed.connect(func():
		var rw: Dictionary = BOX_REWARDS.get(rk, {})
		if taken: Dialogs.show_brocast(get_tree().current_scene, "该档积分宝箱已领取！", "green"); return
		if not flash:
			_open_item_desc_modal(item_id, step_val, score_now, str(rw.get("desc", "")), is_daily, score_now >= step_val and step_idx > ongoing_idx)
			return
		var res: Dictionary = _account.call("s9_apply_reward", {"gold_gain": int(rw.get("gold", 0)), "money_gain": int(rw.get("money", 0)), "items": rw.get("items", {}), "tag": "DTBOX_" + rk})
		if res.get("published", false):
			if is_daily: _state["daily_step"] = ongoing_idx + 1
			else: _state["weekly_step"] = ongoing_idx + 1
			_save_state(); _render()
			Dialogs.show_brocast(get_tree().current_scene, "领取成功！" + str(rw.get("desc", "")), "green")
	)

func _render() -> void:
	_scroll = null; _drag_on = false; _drag_dist = 0.0
	if is_instance_valid(_xml_root): remove_child(_xml_root); _xml_root.queue_free()

	# 100% 直读原版 UIDailyTask.xml (640x792 UIWinBackBase，上方保留母港顶栏、下方保留底栏6键，与贴吧图1一模一样!)
	var built: Dictionary = CCL.build_layout("UIDailyTask", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	add_child(root); _xml_root = root

	for cb in root.find_children("idWinClose", "TextureButton", true, false):
		(cb as TextureButton).pressed.connect(func(): close_requested.emit())
	var tl: Label = ids.get("idTitleLab") as Label
	if tl != null: CCL.set_text(tl, "每日任务")

	# 隐藏 XML 内未适配锚点的动态区域，用严格对应 UIDailyTask.xml 像素坐标的容器挂在 root (640x792) 内部!
	for hid in ["idTaskNode", "idPrizeNode", "idWeekPrizeNode"]:
		var hn: Control = ids.get(hid) as Control
		if hn != null: hn.visible = false

	var today_score: int = _calc_today_score()
	var week_score: int = int(_state.get("week_base_score", 0)) + today_score
	var prog_map: Dictionary = _state.get("prog", {})

	# === 1) 上半区任务表 (UIDailyTask.xml: idTaskNode y=14..448, h=434) ===
	var blue_bar: Texture2D = CCL.tex("UIPlay/shibiaoti_blue.png")
	if blue_bar != null:
		var hb := TextureRect.new(); hb.texture = blue_bar; hb.position = Vector2((640.0 - blue_bar.get_width()) * 0.5, 22); root.add_child(hb)
		var bar_ox: float = (640.0 - blue_bar.get_width()) * 0.5
		SubPanels.make_lb(hb, "每日任务", Vector2(72.0, 5), Vector2(160, 34), 25, "FFFBF0")
		SubPanels.make_lb(hb, "进度", Vector2(292.0, 5), Vector2(90, 34), 25, "FFFBF0", true)
		SubPanels.make_lb(hb, "积分", Vector2(418.0, 5), Vector2(82, 34), 25, "FFFBF0", true)

	var sc := ScrollContainer.new()
	sc.position = Vector2(28, 66); sc.size = Vector2(584, 378); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	root.add_child(sc); _scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(584, 0); vb.add_theme_constant_override("separation", 4); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	# 严格按 UIDailyTask.lua:9-19 排序: 未完成排前，已完成沉底!
	var sorted_tasks: Array = []
	for t0 in _cfg.get("tasks", []): sorted_tasks.append(t0)
	sorted_tasks.sort_custom(func(a, b):
		var ad: int = 1 if int(prog_map.get(str(a["id"]), 0)) >= int(a["times"]) else 0
		var bd: int = 1 if int(prog_map.get(str(b["id"]), 0)) >= int(b["times"]) else 0
		if ad != bd: return ad < bd
		return int(a["c_id"]) < int(b["c_id"])
	)

	var di2_t: Texture2D = CCL.tex("UIPlay/di2.png")
	var chk_t: Texture2D = CCL.tex("UIPlay/DailyTask/check.png")
	var go_nor: String = "UIPlay/DailyTask/go.png"
	var go_sel: String = "UIPlay/DailyTask/go_sel.png" if CCL.tex("UIPlay/DailyTask/go_sel.png") != null else go_nor

	for i in range(sorted_tasks.size()):
		var t: Dictionary = sorted_tasks[i]
		var tid: String = str(t.get("id", ""))
		var need: int = maxi(1, int(t.get("times", 1)))
		var cur: int = mini(need, int(prog_map.get(tid, 0)))
		var done: bool = (cur >= need)

		# 原版 UIDailyTaskCell.xml: di2.png (581x62) 深青圆角条!
		var row := Control.new(); row.custom_minimum_size = Vector2(584, 66); row.size = Vector2(584, 66); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
		if di2_t != null:
			var np := NinePatchRect.new(); np.texture = di2_t; np.position = Vector2(1, 2); np.size = Vector2(581, 62); np.mouse_filter = Control.MOUSE_FILTER_IGNORE
			for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 12)
			row.add_child(np)

		SubPanels.make_lb(row, str(t.get("c_desc", tid)), Vector2(16, 17), Vector2(268, 32), 23, "FFFBF0")
		SubPanels.make_lb(row, "%d/%d" % [cur, need], Vector2(290, 17), Vector2(84, 32), 23, "5EFF5E" if done else "FFFFFF", true)
		SubPanels.make_lb(row, str(int(t.get("activity", 5))), Vector2(412, 17), Vector2(72, 32), 24, "FFFBF0", true)

		if done:
			if chk_t != null:
				var ck := TextureRect.new(); ck.texture = chk_t; ck.scale = Vector2(0.8, 0.8); ck.position = Vector2(496, 12); row.add_child(ck)
		else:
			var rt_cap: String = _route_for_task(tid)
			Dialogs._make_btn(row, "idGo_" + str(i), "", Vector2(468, 6), Vector2(105, 55), go_nor, go_sel, go_nor, "", 20, func():
				if _drag_dist >= 6.0: return
				navigate_requested.emit(rt_cap)
			)

	# === 2) 下半区双奖励盒 (UIDailyTask.xml: k-scale5.png 590x322 + dayRewd + weakRewd + 7 宝箱!) ===
	var prize_panel := Control.new(); prize_panel.position = Vector2(25, 450); prize_panel.size = Vector2(590, 328); root.add_child(prize_panel)
	var ks5: Texture2D = CCL.tex("UIPlay/k-scale5.png")
	if ks5 != null:
		var np5 := NinePatchRect.new(); np5.texture = ks5; np5.size = prize_panel.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np5.set_patch_margin(s, 18)
		prize_panel.add_child(np5)

	var daily_rws: Array = []; var weekly_rws: Array = []
	for rw in _cfg.get("rewards", []):
		if str(rw.get("type", "")) == "daily": daily_rws.append(rw)
		else: weekly_rws.append(rw)
	var day_steps: Array = _cfg.get("day_steps", [25, 50, 70, 90])
	var week_steps: Array = _cfg.get("week_steps", [300, 480, 650])

	# 上排: 每日任务奖励 (shibiaoti_blue + dayRewd.png + 今日积分 + 4 宝箱 -30/-10/+10/+30%)
	if blue_bar != null: var b1 := TextureRect.new(); b1.texture = blue_bar; b1.position = Vector2((590.0 - blue_bar.get_width()) * 0.5, 4); prize_panel.add_child(b1)
	var dr_t: Texture2D = CCL.tex("UIPlay/DailyTask/dayRewd.png")
	if dr_t != null: var dr := TextureRect.new(); dr.texture = dr_t; dr.position = Vector2(64, 6); prize_panel.add_child(dr)
	SubPanels.make_lb(prize_panel, "今日积分", Vector2(364, 9), Vector2(116, 32), 23, "FFFBF0", false, true)
	SubPanels.make_lb(prize_panel, str(today_score), Vector2(490, 9), Vector2(80, 32), 24, "5EFF5E")

	var day_xs: Array = [104.0, 232.0, 360.0, 488.0]
	for i in range(4):
		var iid: int = int(daily_rws[i]["item_id"]) if i < daily_rws.size() else (100054 + i)
		_draw_prize_box(prize_panel, float(day_xs[i]), 60.0, iid, int(day_steps[i]), today_score, i, int(_state.get("daily_step", 0)), true)

	# 下排: 一周任务奖励 (shibiaoti_blue + weakRewd.png + 本周积分 + 3 宝箱 -20/0/+20%)
	if blue_bar != null: var b2 := TextureRect.new(); b2.texture = blue_bar; b2.position = Vector2((590.0 - blue_bar.get_width()) * 0.5, 168); prize_panel.add_child(b2)
	var wr_t: Texture2D = CCL.tex("UIPlay/DailyTask/weakRewd.png")
	if wr_t != null: var wr := TextureRect.new(); wr.texture = wr_t; wr.position = Vector2(64, 170); prize_panel.add_child(wr)
	SubPanels.make_lb(prize_panel, "本周积分", Vector2(364, 173), Vector2(116, 32), 23, "FFFBF0", false, true)
	SubPanels.make_lb(prize_panel, str(week_score), Vector2(490, 173), Vector2(80, 32), 24, "5EFF5E")

	var wk_xs: Array = [168.0, 296.0, 424.0]
	for i in range(3):
		var iid2: int = int(weekly_rws[i]["item_id"]) if i < weekly_rws.size() else (100058 + i)
		_draw_prize_box(prize_panel, float(wk_xs[i]), 224.0, iid2, int(week_steps[i]), week_score, i, int(_state.get("weekly_step", 0)), false)

# 100% 原版 CCL.build_layout("UIItemDesc") + UIItemDescListCell (严格按蓝鲸 itemdesc_audit.md 像素级对齐!)
func _open_item_desc_modal(item_id: int, step_val: int, score_now: int, desc_s: String, is_daily: bool, need_prev: bool) -> void:
	var ov := Control.new(); ov.size = Vector2(640, 1138); ov.z_index = 260; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov)
	var built: Dictionary = CCL.build_layout("UIItemDesc", Vector2(640, 1138))
	if built.is_empty(): ov.queue_free(); return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	ov.add_child(root)

	# 点击半透明遮罩关闭 (原版 UIFBDesc_OnTouch!)
	var bg_mask: Control = ids.get("idNewPassBack") as Control
	if bg_mask != null:
		var m_hit := Button.new(); m_hit.flat = true; m_hit.focus_mode = Control.FOCUS_NONE; m_hit.size = Vector2(640, 1138); m_hit.z_index = 0
		m_hit.pressed.connect(func(): ov.queue_free())
		root.add_child(m_hit); root.move_child(m_hit, 1)

	# 蓝鲸审计清单: idFBDescLayer 重定位至屏幕正中 (20, 319) 600x500!
	var box: Control = ids.get("idFBDescLayer") as Control
	if box != null:
		box.position = Vector2(20.0, 319.0); box.size = Vector2(600.0, 500.0); box.z_index = 5
	for hk in ["idCountDes", "idCount", "idHeadImage", "idHeadImage_fabao", "idTGUIDE_FABAOUPGRADE_8"]:
		var hn: Control = ids.get(hk) as Control
		if hn != null: hn.visible = false

	# 关闭按钮 idBack 提到 ov 顶层同位置 (z_index=50)，确保 100% 灵敏一键关闭绝不被任何遮罩吞点击!
	var b_bk: TextureButton = ids.get("idBack") as TextureButton
	if b_bk != null:
		b_bk.visible = false
	var close_top := Dialogs._make_btn(ov, "idDescCloseTop", "", Vector2(542.5, 290.5), Vector2(75, 77),
		"UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "", 20, func(): ov.queue_free())
	close_top.z_index = 50

	# 原版物品图标放在面板左上图标区 (65, 52) 106x106 (位于 idName/idDesc 左侧, dikuang4 上方!)
	if box != null:
		var info: Dictionary = _rcat.call("lookup_i", item_id) if _rcat != null else {}
		var col: String = str(info.get("color", "purple")) if not info.is_empty() else "purple"
		var ic_rel: String = str(info.get("icon", "")).trim_prefix("Res/") if not info.is_empty() else ("Items/MiniItems/%d.png" % item_id)
		var ic_box := Control.new(); ic_box.position = Vector2(64, 48); ic_box.size = Vector2(106, 106); ic_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(ic_box)
		var b1 := TextureRect.new(); b1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; b1.texture = CCL.tex("UIPlay/110x110card.png"); b1.size = ic_box.size; ic_box.add_child(b1)
		var b2 := TextureRect.new(); b2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; b2.texture = CCL.tex("UIPlay/bj-%s.png" % col); b2.position = Vector2(3, 3); b2.size = Vector2(100, 100); ic_box.add_child(b2)
		var b3 := TextureRect.new(); b3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; b3.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; b3.texture = CCL.tex(ic_rel); b3.position = Vector2(6, 6); b3.size = Vector2(94, 94); ic_box.add_child(b3)
		var b4 := TextureRect.new(); b4.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; b4.texture = CCL.tex("UIIcon/iconKuang/prop-%s.png" % col); b4.size = ic_box.size; ic_box.add_child(b4)

	# 蓝鲸审计清单: 严格按原版 idName (190,460->y=40) 与 idDesc Dim 300x110@(185,65) + clip_contents 永不溢出!
	var nm_lb: Label = ids.get("idName") as Label
	if nm_lb != null:
		nm_lb.position = Vector2(188.0, 44.0); nm_lb.size = Vector2(330.0, 32.0)
		CCL.set_text(nm_lb, "%s%d分积分宝箱" % ["每日" if is_daily else "每周", step_val])
	var ds_lb: Label = ids.get("idDesc") as Label
	if ds_lb != null:
		ds_lb.position = Vector2(188.0, 82.0); ds_lb.size = Vector2(300.0, 84.0)
		ds_lb.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY; ds_lb.clip_contents = true
		ds_lb.add_theme_font_size_override("font_size", 19)
		CCL.set_text(ds_lb, " " + desc_s)

	# 下方 idDiKuangGet (dikuang4 470x320) 内用原版 UIItemDescListCell (470x80 + line2 分割线 + idGo) 渲染获取途径!
	var dk_n: Control = ids.get("idDiKuangGet") as Control
	if dk_n != null: dk_n.position = Vector2(65.0, 174.0); dk_n.size = Vector2(470.0, 286.0)
	var old_v: Control = ids.get("idView") as Control
	if old_v != null: old_v.visible = false
	if box != null:
		var sc := ScrollContainer.new(); sc.position = Vector2(65.0, 174.0); sc.size = Vector2(470.0, 286.0); sc.clip_contents = true
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; box.add_child(sc)
		var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(470, 0); vb.add_theme_constant_override("separation", 0); sc.add_child(vb)
		var rows_w: Array = [
			["%s任务积分达到 %d 分" % ["每日" if is_daily else "每周", step_val], true],
			["当前进度：%d / %d 分" % [score_now, step_val], false],
		]
		if need_prev: rows_w.append(["请先按顺序领取前一档宝箱", false])
		for rw in rows_w:
			var cb: Dictionary = CCL.build_layout("UIItemDescListCell", Vector2(470, 80))
			if cb.is_empty(): continue
			var cell: Control = cb["root"]; var cids: Dictionary = cb["ids"]
			cell.custom_minimum_size = Vector2(470, 80); cell.size = Vector2(470, 80); vb.add_child(cell)
			var hl: Label = cids.get("idHeadDesc") as Label
			if hl != null: hl.position = Vector2(24, 24); hl.size = Vector2(310, 34); hl.add_theme_font_size_override("font_size", 21); CCL.set_text(hl, str(rw[0]))
			var sr: Control = cids.get("idSpriteRed") as Control
			if sr != null: sr.visible = false
			var gb: TextureButton = cids.get("idGo") as TextureButton
			if gb != null:
				gb.visible = bool(rw[1])
				if gb.find_children("*", "Label", true, false).is_empty():
					SubPanels.make_lb(gb, "前 往", Vector2.ZERO, gb.size, 22, "FFFFFF", true)
				else:
					for glb in gb.find_children("*", "Label", true, false):
						(glb as Label).add_theme_font_override("font", CCL.ttf())
						CCL.set_text(glb as Label, "前 往")
				gb.pressed.connect(func(): ov.queue_free())
