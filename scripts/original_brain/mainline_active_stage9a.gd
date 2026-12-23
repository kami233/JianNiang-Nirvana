extends Control
# Stage 9D (100% Source-Aligned ALL-8 Activities — 精彩活动):
# Directly built from ALL 20 compiled original XML layouts + GlobalIntParams/Vip/Tasks(102)/ItemPackages/TradeList!
# Exact UIActive.lua order:
# 1. 领燃料(美食祭 icon-14)  2. 资源采掘(icon-9)  3. 消费奖励(icon-12)  4. 充值奖励(icon-11)
# 5. 等级礼包(icon-15)       6. 贸易(icon_17)     7. 神庙祈福(icon-4)   8. 海上探索(icon-16)

signal close_requested

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const RewardCat = preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")
const SAVE_PATH: String = "user://jn_stage9d_active_authentic_v1.json"

# 严格对齐 UIActive.lua:25-91 的 8 大原版活动顺序与 activeType!
const ACTIVE_TABS: Array = [
	{"id": "energy",  "type": 9,  "name": "领燃料",   "icon": "UIPlay/Active/icon-14.png"},
	{"id": "money",   "type": 3,  "name": "招财",     "icon": "UIPlay/Active/icon-9.png"},
	{"id": "consume", "type": 6,  "name": "累积消费", "icon": "UIPlay/Active/icon-12.png"},
	{"id": "charge",  "type": 7,  "name": "累积充值", "icon": "UIPlay/Active/icon-11.png"},
	{"id": "level",   "type": 11, "name": "等级礼包", "icon": "UIPlay/Active/icon-15.png"},
	{"id": "trade",   "type": 12, "name": "贸易",     "icon": "UIPlay/Active/icon_17.png"},
	{"id": "shrine",  "type": 2,  "name": "寻宝",     "icon": "UIPlay/Active/icon-4.png"},
	{"id": "sea",     "type": 10, "name": "探索",     "icon": "UIPlay/Active/icon-16.png"},
]

const CONSUME_TIERS: Array = [
	{"need": 500,   "gold": 100, "money": 50000,  "items": [[1100000100, 100], [1200050000, 50000], [501000001, 10], [7011, 5]]},
	{"need": 2000,  "gold": 300, "money": 120000, "items": [[1100000300, 300], [1200120000, 120000], [7011, 15], [8001, 5]]},
	{"need": 5000,  "gold": 600, "money": 250000, "items": [[1100000600, 600], [1200250000, 250000], [331000001, 20], [331000002, 20]]},
	{"need": 10000, "gold": 1200,"money": 500000, "items": [[1100001200, 1200],[1200500000, 500000], [651101001, 5], [520000001, 3]]},
]

const CHARGE_TIERS: Array = [
	{"need": 300,  "gold": 150, "money": 75000,  "items": [[1100000150, 150], [1200075000, 75000], [7011, 5], [8007, 5]]},
	{"need": 600,  "gold": 300, "money": 150000, "items": [[1100000300, 300], [1200150000, 150000], [501000001, 15], [8001, 5]]},
	{"need": 1200, "gold": 600, "money": 300000, "items": [[1100000600, 600], [1200300000, 300000], [331000003, 20], [331000004, 20]]},
	{"need": 2500, "gold": 1000,"money": 600000, "items": [[1100001000, 1000],[1200600000, 600000], [655101001, 5], [530000001, 2]]},
]

const SHRINE_TEMPLATES: Array = [
	[[7011, 10], [501000001, 15], [331000004, 15], [1100000200, 200], [8001, 8], [1200080000, 80000]],
	[[7012, 5],  [520000001, 2],  [331000001, 20], [1100000250, 250], [8007, 10],[1200100000, 100000]],
	[[6048, 8],  [501000001, 20], [331000002, 20], [651102002, 3],    [8001, 10],[1200120000, 120000]],
]

var _account: RefCounted = null
var _cat: RefCounted = null
var _rcat: RefCounted = null
var _cfg: Dictionary = {}
var _robot_atlas: Dictionary = {}
var _robot_tex: Texture2D = null
var _st: Dictionary = {}
var _cur_tab: String = "energy"
var _tab_scroll_x: int = 0
var _xml_root: Control = null
var _h_scroll: ScrollContainer = null
var _v_scroll: ScrollContainer = null
var _sub_modal: Control = null
var _v_drag_on: bool = false
var _v_drag_y: float = 0.0
var _v_drag_dist: float = 0.0
var _sec_timer: Timer = null
var _cd_labels: Array = []
var _sea_count_lb: Label = null
var _sea_time_lb: Label = null
var _shrine_state: int = 1 # 1=刚进入展示, 2=已扣背洗牌等待点选翻牌, 3=已翻开
var _shrine_pay_mode: int = 1 # 1=免费福签, 2=道具6070, 3=钻石
var _trade_girl_idx: int = 1
var _trade_girl_sp: TextureRect = null
var _trade_show_all: bool = true

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	_cat = Catalog.new()
	_rcat = RewardCat.new(); _rcat.call("load_catalog_i")
	var cp: String = "res://legacy_ui/original_brain/ActiveFullConfig.json"
	if FileAccess.file_exists(cp):
		var p: Variant = JSON.parse_string(FileAccess.get_file_as_string(cp))
		if p is Dictionary: _cfg = p
	var rp: String = "res://legacy_ui/original_brain/SeaRobotAtlas.json"
	if FileAccess.file_exists(rp):
		var pr: Variant = JSON.parse_string(FileAccess.get_file_as_string(rp))
		if pr is Dictionary: _robot_atlas = pr
	_robot_tex = CCL.tex("Animation/Tansuo_jiqiren.png")
	_load_state()
	name = "NativePage_Active_9A"
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 260
	mouse_filter = Control.MOUSE_FILTER_PASS
	_render()
	_sec_timer = Timer.new(); _sec_timer.wait_time = 0.5; _sec_timer.autostart = true
	_sec_timer.timeout.connect(_on_half_sec_tick); add_child(_sec_timer)
	return true

func _load_state() -> void:
	var today: String = Time.get_date_string_from_system()
	var now: int = int(Time.get_unix_time_from_system())
	if FileAccess.file_exists(SAVE_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if d is Dictionary:
			_st = d
			if str(_st.get("day", "")) != today:
				_st["day"] = today
				_st["meals"] = 0
				_st["money_times"] = 0
				_st["no_burst_streak"] = 0
				_st["shrine_water"] = 1 # 每日自动获得 1 个免费福签!
				_st["sea_reset_times"] = 0
				_st["trade_bought"] = {}
			for k in ["consume_claimed", "charge_claimed", "shrine_got", "trade_bought"]:
				if not _st.has(k): _st[k] = {}
			if not _st.has("level_step"): _st["level_step"] = 0
			if not _st.has("consumed_total"): _st["consumed_total"] = 1500
			if not _st.has("shrine_seed"): _st["shrine_seed"] = 0
			if not _st.has("shrine_water"): _st["shrine_water"] = 1
			if not _st.has("sea_times"): _st["sea_times"] = 30
			if not _st.has("sea_last_ts"): _st["sea_last_ts"] = now
			if not _st.has("sea_quick"): _st["sea_quick"] = false
			if not _st.has("act_end_ts") or int(_st["act_end_ts"]) <= now: _st["act_end_ts"] = now + 41 * 3600 + 8 * 60
			_sync_sea_restore(now)
			return
	_st = {
		"day": today, "meals": 0, "money_times": 0, "no_burst_streak": 0,
		"consumed_total": 1500, "consume_claimed": {}, "charge_claimed": {}, "level_step": 0,
		"shrine_seed": 0, "shrine_water": 1, "shrine_got": {},
		"sea_times": 30, "sea_last_ts": now, "sea_reset_times": 0, "sea_quick": false,
		"trade_bought": {}, "act_end_ts": now + 41 * 3600 + 8 * 60,
	}
	_save_state()

func _save_state() -> void:
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_st)); f.close()

func _sync_sea_restore(now: int) -> int:
	var cur_t: int = int(_st.get("sea_times", 30))
	if cur_t >= 30:
		_st["sea_last_ts"] = now; return 0
	var elapsed: int = maxi(0, now - int(_st.get("sea_last_ts", now)))
	var gained: int = elapsed / 180 # 原版 UISeaExploration.lua:130 每3分钟回复1次!
	if gained > 0:
		cur_t = mini(30, cur_t + gained)
		_st["sea_times"] = cur_t
		_st["sea_last_ts"] = now - (elapsed % 180)
		_save_state()
	return 0 if cur_t >= 30 else (180 - (elapsed % 180))

func _on_half_sec_tick() -> void:
	if not is_visible_in_tree(): return
	# 贸易看板娘 0.5 秒切换动画 (UITrade.lua:34-41 miniGril01 <-> miniGril02!)
	if is_instance_valid(_trade_girl_sp):
		_trade_girl_idx = 2 if _trade_girl_idx == 1 else 1
		CCL.set_tex(_trade_girl_sp, "UIPlay/Trade/miniGril0%d.png" % _trade_girl_idx)
	var now: int = int(Time.get_unix_time_from_system())
	var rem_act: int = maxi(0, int(_st.get("act_end_ts", now)) - now)
	var act_s: String = "%02d:%02d:%02d" % [rem_act / 3600, (rem_act % 3600) / 60, rem_act % 60]
	for lb in _cd_labels:
		if is_instance_valid(lb):
			CCL.set_text(lb as Label, act_s)
			(lb as Label).add_theme_color_override("font_color", Color("FF4444") if rem_act < 43200 else Color("37FF8C"))
	if is_instance_valid(_sea_count_lb) and is_instance_valid(_sea_time_lb):
		var rem_sea: int = _sync_sea_restore(now)
		CCL.set_text(_sea_count_lb, "%d/30" % int(_st.get("sea_times", 30)))
		CCL.set_text(_sea_time_lb, "%02d:%02d" % [rem_sea / 60, rem_sea % 60])

# 原版 SCBaseInfo.lua GetEnergyTimeTable(): 12-14 / 18-20 / 21-24 三段窗口!
# 返回本地墙钟 [起秒, 止秒] (含端点), 与原版 14400/21600 等一致。
func _energy_time_table() -> Array:
	return [[12 * 3600, 14 * 3600], [18 * 3600, 20 * 3600], [21 * 3600, 24 * 3600]]

# 本地时间秒 (时*3600+分*60+秒), 用于窗口判定。
func _local_sec_of_day() -> int:
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	return int(dt["hour"]) * 3600 + int(dt["minute"]) * 60 + int(dt["second"])

# 当前落在第几个美食窗口 (-1=不在任何窗口)。
func _energy_window_index() -> int:
	var sec: int = _local_sec_of_day()
	for i in range(_energy_time_table().size()):
		var w: Array = _energy_time_table()[i]
		if sec >= int(w[0]) and sec <= int(w[1]): return i
	return -1

# 单机本地化版原版 GetEnergyTaken(): 0=可领取 1=本窗口已领 2=时间未到!
# 持久化键 energy_taken_key = "YYYY-MM-DD#窗口序号", 跨窗口/跨天自动失效。
func _energy_taken_key() -> String:
	return "%s#%d" % [Time.get_date_string_from_system(), _energy_window_index()]

func _energy_taken_state(st: Dictionary) -> int:
	var idx: int = _energy_window_index()
	if idx < 0: return 2 # 原版: 不在任何窗口 -> 2 (时间未到)
	if str(st.get("energy_taken_key", "")) == _energy_taken_key(): return 1 # 本窗口已领
	return 0

func _vip_level(st: Dictionary) -> int:
	return Dialogs.vip_level_from_charged(int(st.get("packet_context", {}).get("m_total_gold_charged", 0)))

func _max_money_times(vip_lv: int) -> int:
	var vm: Dictionary = _cfg.get("vip_money_times", {})
	return int(vm.get(str(vip_lv), 10))

# 原版 UIActive.lua:LeftNumNoticeFunc_2..11 精确红点角标判定!
func _has_notice(tab_id: String, st: Dictionary) -> bool:
	var lv: int = int(st.get("packet_context", {}).get("m_level", 1))
	var charged: int = int(st.get("packet_context", {}).get("m_total_gold_charged", 0))
	match tab_id:
		"energy": return _energy_taken_state(st) == 0
		"money":  return int(_st.get("money_times", 0)) < _max_money_times(_vip_level(st))
		"consume":
			for t in CONSUME_TIERS:
				if int(_st.get("consumed_total", 0)) >= int(t["need"]) and not bool(_st["consume_claimed"].get(str(t["need"]), false)): return true
			return false
		"charge":
			for t in CHARGE_TIERS:
				if charged >= int(t["need"]) and not bool(_st["charge_claimed"].get(str(t["need"]), false)): return true
			return false
		"level":
			var steps: Array = _cfg.get("level_steps", [])
			var cur_s: int = int(_st.get("level_step", 0))
			return cur_s < steps.size() and lv >= int(steps[cur_s]["require"])
		"shrine": return int(_st.get("shrine_water", 0)) > 0
		"sea":    return int(_st.get("sea_times", 0)) > 0 and lv >= 6
		_: return false


func _convert_help_rich(raw: String) -> String:
	var s: String = raw.replace("\t", "")
	var out: String = ""
	var stack: Array[bool] = []
	var i: int = 0
	var n: int = s.length()
	while i < n:
		if s.substr(i, 4) == "</T>":
			if not stack.is_empty():
				if stack.pop_back(): out += "[/color]"
			i += 4
		elif s.substr(i, 2) == "<T":
			var end_i: int = s.find(">", i)
			if end_i < 0: out += s.substr(i); break
			var tag: String = s.substr(i, end_i - i + 1)
			var ci: int = tag.find("c=\"")
			if ci >= 0 and ci + 9 <= tag.length():
				out += "[color=#" + tag.substr(ci + 3, 6) + "]"
				stack.push_back(true)
			else:
				stack.push_back(false)
			i = end_i + 1
		else:
			out += s[i]; i += 1
	while not stack.is_empty():
		if stack.pop_back(): out += "[/color]"
	return out.strip_edges()

func _open_help_xml(raw_text: String, title_txt: String = "帮    助") -> void:
	_close_sub()
	var host := Control.new(); host.size = Vector2(640, 1055); host.z_index = 140; host.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(host); _sub_modal = host
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.55); dim.size = host.size; host.add_child(dim)
	var built: Dictionary = CCL.build_layout("UIHelp", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	host.add_child(root)
	for cb in root.find_children("idWinClose", "TextureButton", true, false): (cb as TextureButton).pressed.connect(_close_sub)
	for lb in root.find_children("idMainTitle", "Label", true, false): CCL.set_text(lb as Label, title_txt)
	var dv: Control = ids.get("idDescView") as Control
	if dv != null:
		var sc := ScrollContainer.new(); sc.position = dv.position; sc.size = dv.size
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		dv.get_parent().add_child(sc); dv.visible = false; _v_scroll = sc
		var rl := RichTextLabel.new(); rl.bbcode_enabled = true; rl.fit_content = true; rl.scroll_active = false
		rl.custom_minimum_size = Vector2(dv.size.x - 16, 0)
		var tf: Font = CCL.ttf()
		if tf != null: rl.add_theme_font_override("normal_font", tf)
		rl.add_theme_font_size_override("normal_font_size", 24)
		rl.add_theme_constant_override("line_separation", 8)
		rl.text = _convert_help_rich(raw_text)
		sc.add_child(rl)

func _close_sub() -> void:
	if is_instance_valid(_sub_modal): remove_child(_sub_modal); _sub_modal.queue_free(); _sub_modal = null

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
			if mb.pressed and _v_scroll.get_global_rect().has_point(cur): _v_drag_on = true; _v_drag_y = cur.y; _v_drag_dist = 0.0
			elif not mb.pressed:
				if _v_drag_on and _v_drag_dist >= 6.0: get_viewport().set_input_as_handled()
				_v_drag_on = false; _v_drag_dist = 0.0
	elif ev is InputEventMouseMotion and _v_drag_on:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): _v_drag_on = false; return
		var dy: float = cur.y - _v_drag_y; _v_drag_y = cur.y; _v_drag_dist += absf(dy)
		if _v_drag_dist >= 6.0:
			_v_scroll.scroll_vertical = clampi(_v_scroll.scroll_vertical - int(round(dy)), 0, hi); get_viewport().set_input_as_handled()

# 通用原版 UISimpleItemBase 物品框绘制 (含 11/12/13 亿解码 + 六边形核心蓝框 item-soul + 图纸卷轴框!)
func _draw_simple_item(parent: Node, pos: Vector2, sz: float, iid: int, qty: int) -> void:
	var box := Control.new(); box.position = pos; box.size = Vector2(sz, sz); box.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(box)
	var col: String = "blue"; var icon_rel: String = ""; var show_q: int = qty
	var s: String = str(iid)
	if iid > 1300000000:
		icon_rel = "UIPlay/big-energy.png"; col = "purple"; show_q = iid - 1300000000 if qty <= 1 else qty
	elif iid > 1200000000:
		icon_rel = "UIPlay/big-money.png"; col = "purple"; show_q = (iid - 1200000000) * maxi(1, qty) if qty < 1000 else qty
	elif iid > 1100000000:
		icon_rel = "UIPlay/big-gold.png"; col = "purple"; show_q = (iid - 1100000000) * maxi(1, qty) if qty < 10 else qty
	elif s.length() == 9 and s.begins_with("6"):
		icon_rel = "Cards/head/1%s.png" % s.substr(1); col = "orange" if s[1] == "5" else "purple"
	elif s.length() == 9 and s.begins_with("4"):
		icon_rel = ("Items/MiniItems/%s.png" % s) if CCL.tex("Items/MiniItems/%s.png" % s) != null else ("Fabaos/MiniFabaos/2%s.png" % s.substr(1))
		col = "orange" if s[1] == "5" else ("purple" if s[1] == "4" else "blue")
	elif s.length() == 9 and s.begins_with("2"):
		var fcfg: Dictionary = _cat.call("config", "Fabaos", iid) if _cat != null else {}
		var fic: String = str(fcfg.get("c_icon", s))
		icon_rel = "Fabaos/MiniFabaos/%s.png" % fic
		col = str(fcfg.get("color", "purple"))
	elif s.length() == 9 and s.begins_with("1"):
		icon_rel = "Cards/head/%s.png" % s; col = "orange" if s[1] == "5" else "purple"
	else:
		var info: Dictionary = _rcat.call("lookup_i", iid) if _rcat != null else {}
		if not info.is_empty(): col = str(info.get("color", "blue")); icon_rel = str(info.get("icon", "")).trim_prefix("Res/")
		else: icon_rel = "Items/MiniItems/%d.png" % iid; col = "blue"

	var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = box.size; box.add_child(bk)
	var gd: Texture2D = CCL.tex("UIPlay/bj-%s.png" % col)
	if gd != null: var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(2, 2); s1.size = box.size - Vector2(4, 4); box.add_child(s1)
	var it: Texture2D = CCL.tex(icon_rel)
	if it != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = it; s2.position = Vector2(5, 5); s2.size = box.size - Vector2(10, 10); box.add_child(s2)
	if s.length() == 9 and s.begins_with("6"):
		var soul: Texture2D = CCL.tex("UIPlay/item-soul.png")
		if soul != null: var ss := TextureRect.new(); ss.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ss.texture = soul; ss.size = box.size; box.add_child(ss)
	var fr: Texture2D = CCL.tex("UIIcon/iconKuang/prop-%s.png" % col)
	if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = box.size; box.add_child(s3)
	if show_q > 0:
		var qs: String = ("%d万" % (show_q / 10000)) if show_q >= 10000 else ("x%d" % show_q)
		SubPanels.make_lb(box, qs, Vector2(0, sz - 22), Vector2(sz - 4, 20), 15, "FFFFFF", false, true, "UIFont/zhujiemiantili20haowei.fnt")

# 通用物品包转 s9d_trade 落盘入账载荷 (支持 11/12/13 亿钻石/资源/燃料 + 65xxx 核心 + 普通道具!)
func _pack_gains(pairs: Array) -> Dictionary:
	var g_gold: int = 0; var g_money: int = 0; var g_energy: int = 0
	var g_items: Dictionary = {}; var g_chips: Dictionary = {}
	for p in pairs:
		var iid: int = int(p[0]); var qty: int = maxi(1, int(p[1]))
		if iid > 1300000000: g_energy += (iid - 1300000000) * qty if qty < 10 else qty
		elif iid > 1200000000: g_money += (iid - 1200000000) * qty if qty < 1000 else qty
		elif iid > 1100000000: g_gold += (iid - 1100000000) * qty if qty < 10 else qty
		elif iid >= 600000000 and iid < 700000000: g_chips[str(iid)] = int(g_chips.get(str(iid), 0)) + qty
		elif iid > 0 and iid < 1000000000: g_items[str(iid)] = int(g_items.get(str(iid), 0)) + qty
	return {"gold_gain": g_gold, "money_gain": g_money, "energy_gain": g_energy, "gain_items": g_items, "gain_chips": g_chips}

# 播放原版 TLYinbihuode 风格的屏幕中央金星飘字暴击动画!
func _play_gold_burst_fx(title_s: String, val_s: String, burst_mult: int = 1, is_exp: bool = false, y_pos: float = 436.0) -> void:
	var fx := Control.new(); fx.position = Vector2(70, y_pos); fx.size = Vector2(500, 96); fx.pivot_offset = Vector2(250, 48); fx.z_index = 185; fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fx)
	var use_plain_bar: bool = (title_s == "获得燃料")
	if use_plain_bar:
		var bar := ColorRect.new(); bar.color = Color(0.04, 0.14, 0.22, 0.88); bar.position = Vector2(70, 22); bar.size = Vector2(360, 52); bar.mouse_filter = Control.MOUSE_FILTER_IGNORE; fx.add_child(bar)
		SubPanels.make_lb(fx, "获得燃料 " + val_s, Vector2(70, 28), Vector2(360, 40), 28, "6DFF66", true, false, "UIFont/30haohan.fnt")
	else:
		# money_bg.png 自带「资源」、exp_bg.png 自带「提督经验」-> 仅在右侧空白区填纯数字 val_s，彻底告别重影!
		var bg_t: Texture2D = CCL.tex("UIPlay/Active/exp_bg.png" if is_exp else "UIPlay/Active/money_bg.png")
		if bg_t != null:
			var bsp := TextureRect.new(); bsp.texture = bg_t
			bsp.position = Vector2((500.0 - bg_t.get_width()) * 0.5, (96.0 - bg_t.get_height()) * 0.5)
			bsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; fx.add_child(bsp)
		SubPanels.make_lb(fx, val_s, Vector2(288 if is_exp else 268, 28), Vector2(180, 40), 26, "FFFBF0", false, false, "UIFont/30haohan.fnt")
	if burst_mult >= 2:
		var c_idx: int = 4 if burst_mult >= 4 else (3 if burst_mult == 3 else 2)
		var ct: Texture2D = CCL.tex("UIPlay/Active/crit_%d.png" % c_idx)
		if ct != null:
			var csp := TextureRect.new(); csp.texture = ct; csp.position = Vector2(370, 4); csp.mouse_filter = Control.MOUSE_FILTER_IGNORE; fx.add_child(csp)
	fx.scale = Vector2(0.6, 0.6); fx.modulate.a = 0.0
	var tw: Tween = fx.create_tween()
	tw.set_parallel(true)
	tw.tween_property(fx, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK)
	tw.tween_property(fx, "modulate:a", 1.0, 0.22)
	tw.chain().tween_interval(1.0)
	tw.set_parallel(true)
	tw.tween_property(fx, "position:y", y_pos - 36.0, 0.35)
	tw.tween_property(fx, "modulate:a", 0.0, 0.35)
	tw.chain().tween_callback(func(): if is_instance_valid(fx): fx.queue_free())

# =========================================================================
# ① 顶栏 UIActive.xml + UIActiveCell.xml (全部 8 大原版活动 + 红点角标 num-tip.png!)
# =========================================================================
func _render() -> void:
	_v_scroll = null; _v_drag_on = false; _v_drag_dist = 0.0
	_cd_labels.clear(); _sea_count_lb = null; _sea_time_lb = null; _trade_girl_sp = null
	if is_instance_valid(_h_scroll): _tab_scroll_x = _h_scroll.scroll_horizontal
	if is_instance_valid(_xml_root): remove_child(_xml_root); _xml_root.queue_free()

	var root := Control.new(); root.size = Vector2(640, 1055); root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root); _xml_root = root
	var full_bk: Texture2D = CCL.tex("UIPlay/Active/bk.jpg")
	if full_bk != null:
		var fsp := TextureRect.new(); fsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; fsp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		fsp.texture = full_bk; fsp.size = root.size; fsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(fsp)

	var st: Dictionary = _account.call("account_view").get("state", {})
	var cur_g: int = int(st.get("resources", {}).get("m_gold", 0))
	var cur_m: int = int(st.get("resources", {}).get("m_money", 0))
	var cur_e: int = int(st.get("packet_context", {}).get("m_energy", 0))
	var cur_lv: int = int(st.get("packet_context", {}).get("m_level", 1))
	var charged_g: int = int(st.get("packet_context", {}).get("m_total_gold_charged", 0))
	var vip_lv: int = _vip_level(st)

	# 顶部原版 UIActive.xml bk-title.png + 8活动图标表 (120x116) + num-tip红点 + gold_bg.png!
	var top_bar := Control.new(); top_bar.position = Vector2.ZERO; top_bar.size = Vector2(640, 212); top_bar.z_index = 30; root.add_child(top_bar)
	var bkt: Texture2D = CCL.tex("UIPlay/Active/bk-title.png")
	if bkt != null: var tb := TextureRect.new(); tb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; tb.texture = bkt; tb.size = Vector2(640, 212); top_bar.add_child(tb)

	var h_sc := ScrollContainer.new(); h_sc.position = Vector2(30, 34); h_sc.size = Vector2(582, 122)
	h_sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; h_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	top_bar.add_child(h_sc); _h_scroll = h_sc
	var hbox := HBoxContainer.new(); hbox.add_theme_constant_override("separation", 0); h_sc.add_child(hbox)

	var sel_cov: Texture2D = CCL.tex("UIPlay/110x110cover.png")
	var tip_dot: Texture2D = CCL.tex("UIPlay/num-tip.png")
	for tab in ACTIVE_TABS:
		var tid: String = str(tab["id"]); var is_sel: bool = (tid == _cur_tab)
		var cell := Control.new(); cell.custom_minimum_size = Vector2(120, 116); cell.size = Vector2(120, 116); hbox.add_child(cell)
		var ic_t: Texture2D = CCL.tex(str(tab["icon"]))
		var ib := TextureButton.new(); ib.texture_normal = ic_t; ib.texture_pressed = ic_t
		ib.ignore_texture_size = true; ib.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		ib.position = Vector2(6, 4); ib.size = Vector2(108, 108)
		ib.pressed.connect(func(): _cur_tab = tid; _shrine_state = 1; _render())
		cell.add_child(ib)
		if is_sel and sel_cov != null:
			var sc_sp := TextureRect.new(); sc_sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sc_sp.texture = sel_cov
			sc_sp.position = Vector2(-6, -8); sc_sp.size = Vector2(132, 132); sc_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(sc_sp)
		if _has_notice(tid, st) and tip_dot != null:
			var nd := TextureRect.new(); nd.texture = tip_dot; nd.position = Vector2(86, 4); nd.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(nd)
	h_sc.call_deferred("set_h_scroll", _tab_scroll_x)

	Dialogs._make_btn(top_bar, "idLeftArrow", "", Vector2(2, 66), Vector2(26, 52), "UIPlay/arrow-left.png", "UIPlay/arrow-left.png", "UIPlay/arrow-left.png", "", 18, func():
		_tab_scroll_x = maxi(0, _h_scroll.scroll_horizontal - 240); _h_scroll.scroll_horizontal = _tab_scroll_x
	)
	Dialogs._make_btn(top_bar, "idRightArrow", "", Vector2(612, 66), Vector2(26, 52), "UIPlay/arrow-right.png", "UIPlay/arrow-right.png", "UIPlay/arrow-right.png", "", 18, func():
		_tab_scroll_x = mini(420, _h_scroll.scroll_horizontal + 240); _h_scroll.scroll_horizontal = _tab_scroll_x
	)

	# 原版 UIActive.xml gold_bg.png (580x25) + 20号 fffbf0 钻石/资源数!
	var gbg: Texture2D = CCL.tex("UIPlay/Active/gold_bg.png")
	if gbg != null:
		var gsp := NinePatchRect.new(); gsp.texture = gbg; gsp.position = Vector2(30, 174); gsp.size = Vector2(580, 26)
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: gsp.set_patch_margin(s, 8)
		top_bar.add_child(gsp)
	var gi_t: Texture2D = CCL.tex("UIPlay/gold.png"); var mi_t: Texture2D = CCL.tex("UIPlay/prop-money.png")
	if gi_t != null: var gi := TextureRect.new(); gi.texture = gi_t; gi.position = Vector2(50, 172); top_bar.add_child(gi)
	SubPanels.make_lb(top_bar, str(cur_g), Vector2(90, 172), Vector2(140, 28), 20, "FFFBF0")
	if mi_t != null: var mi := TextureRect.new(); mi.texture = mi_t; mi.position = Vector2(250, 172); top_bar.add_child(mi)
	SubPanels.make_lb(top_bar, str(cur_m), Vector2(290, 172), Vector2(180, 28), 20, "FFFBF0")

	var content := Control.new(); content.position = Vector2(0, 212); content.size = Vector2(640, 843); content.clip_contents = true; root.add_child(content)
	match _cur_tab:
		"energy":  _fill_energy_xml(content, cur_e)
		"money":   _fill_money_xml(content, cur_g, vip_lv)
		"consume": _fill_consume_or_charge_xml(content, true, int(_st.get("consumed_total", 0)))
		"charge":  _fill_consume_or_charge_xml(content, false, charged_g)
		"level":   _fill_level_task_xml(content, cur_lv)
		"trade":   _fill_trade_xml(content)
		"shrine":  _fill_shrine_xml(content, st, cur_g, cur_m)
		"sea":     _fill_sea_xml(content, cur_g, cur_lv, vip_lv)

# =========================================================================
# ② 美食祭 (100% 直读 UIActiveGetEnergy.xml + 原版语言表文案 + 金星飘字!)
# =========================================================================
func _fill_energy_xml(panel: Control, cur_e: int) -> void:
	var bk4: Texture2D = CCL.tex("UIPlay/Active/bk4.jpg")
	if bk4 != null: var bsp := TextureRect.new(); bsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bsp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bsp.texture = bk4; bsp.size = panel.size; panel.add_child(bsp)
	var built: Dictionary = CCL.build_layout("UIActiveGetEnergy", Vector2(640, 1138))
	if built.is_empty(): return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ui_n.position = Vector2(0, 28); panel.add_child(ui_n)
	var eaten: int = int(_st.get("meals", 0)); var left_m: int = maxi(0, 3 - eaten)
	# 原版 SCBaseInfo GetEnergyTimeTable/GetEnergyTaken 三态: 0可领/1本窗口已领/2时间未到!
	var e_state: int = _energy_taken_state(_st)
	var desc_r: RichTextLabel = ids.get("idDesc") as RichTextLabel
	if desc_r != null:
		desc_r.position = Vector2(46, 26); desc_r.size = Vector2(460, 120)
		var st_txt: String = ["", "本餐段已享用，下一餐段再来吧！", "当前不在用餐时间（12-14 / 18-20 / 21-24 点）"][e_state]
		desc_r.text = CCL.rich_bbcode("#FFFBF0每日 #66FE6A12、18、21点#FFFBF0 可享用美食获得 #66FE6A50点#FFFBF0 燃料！\n今日剩余享用次数：#FFD15F%d / 3#FFFBF0（当前燃料 %d/255）" % [left_m, cur_e] + (("\n#FFFF6666" + st_txt) if st_txt != "" else ""))
	var btn: TextureButton = ids.get("idGetEnergy") as TextureButton
	if btn != null:
		# 原版 UIActiveGetEnergy.lua:5-14 按 state 0/1/2 切 enabled!
		btn.disabled = (e_state != 0 or left_m <= 0)
		btn.pressed.connect(func():
			if _energy_taken_state(_st) != 0: return
			if cur_e >= 255: Dialogs.show_brocast(get_tree().current_scene, "燃料已满，无法继续领取！", "red"); return
			var res: Dictionary = _account.call("s9d_trade", {"energy_gain": 50})
			if res.get("published", false):
				_st["meals"] = eaten + 1; _st["energy_taken_key"] = _energy_taken_key(); _save_state(); _render()
				_play_gold_burst_fx("获得燃料", "+50", 1)
		)

# =========================================================================
# ③ 资源采掘 (100% 直读 UIActiveGetMoney.xml + GlobalIntParams 30档10万~155万 + Vip次数 + 权重暴击!)
# =========================================================================
func _fill_money_xml(panel: Control, cur_g: int, vip_lv: int) -> void:
	var bk2: Texture2D = CCL.tex("UIPlay/Active/bk2.jpg")
	if bk2 != null: var bsp := TextureRect.new(); bsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bsp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bsp.texture = bk2; bsp.size = panel.size; panel.add_child(bsp)
	var built: Dictionary = CCL.build_layout("UIActiveGetMoney", Vector2(640, 1138))
	if built.is_empty(): return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ui_n.position = Vector2(0, 28); panel.add_child(ui_n)

	var used: int = int(_st.get("money_times", 0))
	var max_t: int = _max_money_times(vip_lv)
	var left_t: int = maxi(0, max_t - used)
	var base_arr: Array = _cfg.get("buy_money_base", [100000])
	var cost_arr: Array = _cfg.get("buy_money_cost", [100])
	var base_m: int = int(base_arr[used]) if used < base_arr.size() else int(_cfg.get("buy_money_base_n", 1550000))
	var cost_g: int = int(cost_arr[used]) if used < cost_arr.size() else int(_cfg.get("buy_money_cost_n", 100))

	var mlb: Label = ids.get("idMoney") as Label
	if mlb != null: CCL.set_text(mlb, str(base_m))
	var glb: Label = ids.get("idGoldCost") as Label
	if glb != null: CCL.set_text(glb, str(cost_g))
	var ltb: Label = ids.get("idLeftTimes") as Label
	if ltb != null: CCL.set_text(ltb, "%d/%d" % [left_t, max_t])

	var ntb: Label = ids.get("idNotify") as Label
	var ex_b: TextureButton = ids.get("idExchange") as TextureButton
	var pay_b: TextureButton = ids.get("idPay") as TextureButton
	# 严格对齐 UIActiveGetMoney.lua:20-32: 次数用尽区分满VIP/非满VIP并切 idPay!
	if left_t <= 0:
		if ntb != null: CCL.set_text(ntb, "今日兑换次数已用完" if vip_lv >= 12 else "今日次数已用完，提升VIP可增加每日采掘次数")
		if ex_b != null: ex_b.visible = false
		if pay_b != null: pay_b.visible = true
	else:
		if ntb != null: CCL.set_text(ntb, "")
		if ex_b != null: ex_b.visible = true
		if pay_b != null: pay_b.visible = false

	if ex_b != null:
		ex_b.pressed.connect(func():
			if cur_g < cost_g: Dialogs.show_gold_not_enough(get_tree().current_scene, "钻石不足，是否前往充值？"); return
			# 严格对齐原版 GlobalIntParams 暴击权重表 (190/5/3/1/1) + 连续10次无暴击保底3倍!
			var streak: int = int(_st.get("no_burst_streak", 0))
			var mult: int = 1
			if streak + 1 >= int(_cfg.get("max_no_burst", 10)):
				mult = int(_cfg.get("force_burst", 3))
			else:
				var bw: Dictionary = _cfg.get("burst_weights", {"1": 190, "2": 5, "3": 3, "5": 1, "10": 1})
				var tot_w: int = 0
				for wk in bw.keys(): tot_w += int(bw[wk])
				var rng := RandomNumberGenerator.new(); rng.randomize()
				var roll: int = rng.randi_range(1, maxi(1, tot_w)); var acc: int = 0
				for mk in ["1", "2", "3", "5", "10"]:
					acc += int(bw.get(mk, 0))
					if roll <= acc: mult = int(mk); break
			var gain_m: int = base_m * mult
			var res: Dictionary = _account.call("s9d_trade", {"gold_cost": cost_g, "money_gain": gain_m})
			if res.get("published", false):
				_st["money_times"] = used + 1
				_st["no_burst_streak"] = 0 if mult > 1 else (streak + 1)
				_st["consumed_total"] = int(_st.get("consumed_total", 0)) + cost_g
				_save_state(); _render()
				preload("res://scripts/original_brain/mainline_daily_task_stage9b.gd").record_progress("playBuyMoney", 1)
				_play_gold_burst_fx("获得资源", "+%d" % gain_m, mult)
		)
	if pay_b != null:
		pay_b.pressed.connect(func(): Dialogs.show_brocast(get_tree().current_scene, "离线单机模式请通过桌面 GM 发货台充值提升 VIP！", "green"))

# =========================================================================
# ④⑤ 消费奖励 & 充值奖励 (100% 直读 UIConsumeGift/UIChargeGift.xml + Cell.xml!)
# =========================================================================
func _fill_consume_or_charge_xml(panel: Control, is_consume: bool, cur_val: int) -> void:
	var bg_t: Texture2D = CCL.tex("UIPlay/Active/bk.jpg")
	if bg_t != null: var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = panel.size; panel.add_child(bg)

	var xml_name: String = "UIConsumeGift" if is_consume else "UIChargeGift"
	var cell_name: String = "UIConsumeGiftCell" if is_consume else "UIChargeGiftCell"
	var built: Dictionary = CCL.build_layout(xml_name, Vector2(640, 1138))
	if built.is_empty(): return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ui_n.position = Vector2(0, 28); panel.add_child(ui_n)
	for ht in ui_n.find_children("idMainTitle", "Label", true, false): (ht as Control).visible = false

	var ch_lb: Label = ids.get("idCharge") as Label
	if ch_lb != null: CCL.set_text(ch_lb, str(cur_val))
	var tip_lb: Label = ids.get("idTip") as Label
	if tip_lb != null: CCL.set_text(tip_lb, "消费达到累计数量钻石可获得消费奖励" if is_consume else "充值达到累计数量钻石即可领取充值奖励")
	var cb_lb: Label = ids.get("idCountBack") as Label
	if cb_lb != null: _cd_labels.append(cb_lb)

	var tv: Control = ids.get("idItemView") as Control
	var tiers: Array = CONSUME_TIERS if is_consume else CHARGE_TIERS
	var save_k: String = "consume_claimed" if is_consume else "charge_claimed"
	if tv != null:
		var sc := ScrollContainer.new(); sc.position = Vector2(0, 144); sc.size = Vector2(640, 594); sc.clip_contents = true
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		ui_n.add_child(sc); tv.visible = false; _v_scroll = sc
		var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 2); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

		for t in tiers:
			var cb: Dictionary = CCL.build_layout(cell_name, Vector2(640, 164))
			if cb.is_empty(): continue
			var cell: Control = cb["root"]; var cids: Dictionary = cb["ids"]
			cell.custom_minimum_size = Vector2(640, 164); cell.size = Vector2(640, 164); cell.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(cell)

			var need: int = int(t["need"])
			var taken: bool = bool(_st[save_k].get(str(need), false))
			var ready: bool = (cur_val >= need) and (not taken)

			var dlb: Label = cids.get("idDesc") as Label
			if dlb != null: CCL.set_text(dlb, ("累计消费 %d 钻石即可领取" if is_consume else "累计充值 %d 钻石即可领取") % need)
			var fin: Control = cids.get("idFinished") as Control
			var btn: TextureButton = cids.get("idGetPrize") as TextureButton
			# 严格对齐 UIConsumeGiftCell.lua SetGetPrizeState (0隐藏/1可领/2已领印章!)
			if fin != null: fin.visible = taken
			if btn != null:
				btn.visible = ready
				var t_cap: Dictionary = t
				btn.pressed.connect(func():
					if _v_drag_dist >= 6.0: return
					var pay: Dictionary = _pack_gains(t_cap["items"])
					var res: Dictionary = _account.call("s9d_trade", pay)
					if res.get("published", false):
						_st[save_k][str(t_cap["need"])] = true; _save_state(); _render()
						Dialogs.show_brocast(get_tree().current_scene, "领取活动奖励成功！", "green")
				)
			var its: Array = t["items"]
			for ii in range(1, 5):
				var sp_n: Control = cids.get("idSprite" + str(ii)) as Control
				if sp_n != null: sp_n.visible = false
				if ii - 1 < its.size():
					var pair: Array = its[ii - 1]
					_draw_simple_item(cell, Vector2(44 + (ii - 1) * 100, 50), 92.0, int(pair[0]), int(pair[1]))

# =========================================================================
# ⑥ 等级礼包 (100% 直读 UILevelTask.xml + dengjilibao.png + 原版 Tasks.lua[102] + ItemPackages.lua!)
# =========================================================================
func _fill_level_task_xml(panel: Control, cur_lv: int) -> void:
	var bk2l: Texture2D = CCL.tex("UIPlay/Active/bk2.jpg")
	if bk2l != null: var bsp := TextureRect.new(); bsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bsp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bsp.texture = bk2l; bsp.size = panel.size; panel.add_child(bsp)
	var built: Dictionary = CCL.build_layout("UILevelTask", Vector2(640, 1138))
	if built.is_empty(): return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ui_n.position = Vector2(0, 28); panel.add_child(ui_n)

	var tv: Control = ids.get("idItemView") as Control
	var steps: Array = _cfg.get("level_steps", [])
	var ongoing: int = int(_st.get("level_step", 0))
	if tv != null:
		var sc := ScrollContainer.new(); sc.position = Vector2(0, 68); sc.size = Vector2(640, 672); sc.clip_contents = true
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		ui_n.add_child(sc); tv.visible = false; _v_scroll = sc
		var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 2); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

		for idx in range(steps.size()):
			var stp: Dictionary = steps[idx]
			var req_lv: int = int(stp["require"])
			# 严格对齐 UILevelTask.lua:16-28 四态机: 0=未达标, 1=当前可领, 2=已领, 3=达标需先领前置!
			var st_code: int = 0
			if cur_lv >= req_lv:
				if ongoing > idx: st_code = 2
				elif ongoing == idx: st_code = 1
				else: st_code = 3

			var cb: Dictionary = CCL.build_layout("UILevelTaskItemCell", Vector2(640, 164))
			if cb.is_empty(): continue
			var cell: Control = cb["root"]; var cids: Dictionary = cb["ids"]
			cell.custom_minimum_size = Vector2(640, 164); cell.size = Vector2(640, 164); cell.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(cell)

			var dlb: Label = cids.get("idDesc") as Label
			if dlb != null: CCL.set_text(dlb, "等级达到 %d 级" % req_lv)
			var fin: Control = cids.get("idFinished") as Control
			var btn: TextureButton = cids.get("idGetPrize") as TextureButton
			if fin != null: fin.visible = (st_code == 2)
			if btn != null:
				btn.visible = (st_code != 2)
				btn.disabled = (st_code != 1)
				var s_cap: Dictionary = stp; var i_cap: int = idx
				btn.pressed.connect(func():
					if _v_drag_dist >= 6.0 or st_code != 1: return
					var pairs: Array = []
					for it_d in s_cap.get("items", []): pairs.append([int(it_d["id"]), int(it_d["quantity"])])
					var pay: Dictionary = _pack_gains(pairs)
					var res: Dictionary = _account.call("s9d_trade", pay)
					if res.get("published", false):
						_st["level_step"] = i_cap + 1; _save_state(); _render()
						Dialogs.show_brocast(get_tree().current_scene, "领取 Lv.%d 等级礼包成功！" % req_lv, "green")
				)
			var its: Array = stp.get("items", [])
			for ii in range(1, 6):
				var sp_n: Control = cids.get("idSprite" + str(ii)) as Control
				if sp_n != null: sp_n.visible = false
				if ii <= 4 and ii - 1 < its.size():
					var it_d: Dictionary = its[ii - 1]
					_draw_simple_item(cell, Vector2(44 + (ii - 1) * 100, 56), 90.0, int(it_d["id"]), int(it_d["quantity"]))

# =========================================================================
# ⑦ 贸易 (补齐蓝鲸硬伤缺页! UITrade.xml + miniGril01/02动画 + TradeList.lua + UITradeExchange!)
# =========================================================================
func _fill_trade_xml(panel: Control) -> void:
	var bg_t: Texture2D = CCL.tex("UIPlay/Active/tradeBG.jpg")
	if bg_t != null: var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = panel.size; panel.add_child(bg)

	# 原版 UITrade.xml: tradeShopBG.png (640x870) 居中偏上贴齐，使3排灯光与白牌完美落入 843px 视口!
	var shop_t: Texture2D = CCL.tex("UIPlay/Active/tradeShopBG.png")
	var shop_box := Control.new(); shop_box.size = Vector2(640, 870); shop_box.position = Vector2(0, -18.0); panel.add_child(shop_box)
	if shop_t != null: var ssp := TextureRect.new(); ssp.texture = shop_t; ssp.size = shop_box.size; shop_box.add_child(ssp)

	var gt: Texture2D = CCL.tex("UIPlay/Trade/miniGril01.png")
	if gt != null:
		var gsp := TextureRect.new(); gsp.texture = gt; gsp.position = Vector2(-6, 48); shop_box.add_child(gsp)
		_trade_girl_sp = gsp

	var all_list: Array = _cfg.get("trade_list", [])
	var open_list: Array = []
	for tr_item in all_list:
		if _trade_show_all or _trade_is_open(tr_item):
			open_list.append(tr_item)

	# 严格按 UITrade.xml + UITradeCell.xml + UIBigTradeBase.xml 精确像素坐标:
	# 3列灯心 X = 155 / 315 / 475 (cell中心), 3排灯下挂件中心 Y = 294 / 451 / 605, 下方 +74px 正中白色名签长条!
	var col_xs: Array = [154.0, 315.0, 476.0]
	var row_ys: Array = [316.0, 473.0, 631.0]
	if open_list.is_empty():
		SubPanels.make_lb(shop_box, "今日暂无应季商人光临港口（可点右下切换查看全期商人）", Vector2(40, 420), Vector2(560, 44), 21, "FFD15F", true)
	else:
		for i in range(mini(9, open_list.size())):
			var tr: Dictionary = open_list[i]
			var cx: float = float(col_xs[i % 3]); var cy: float = float(row_ys[i / 3])
			var ic_s: String = str(tr.get("icon_id", "6072"))
			var icon_t: Texture2D = CCL.tex("Items/MiniItems/%s.png" % ic_s) if ic_s.is_valid_int() else CCL.tex("UIPlay/%s.png" % ic_s)
			if icon_t == null: icon_t = CCL.tex("UIPlay/big-gold.png")
			var btn := TextureButton.new(); btn.texture_normal = icon_t; btn.texture_pressed = icon_t
			btn.ignore_texture_size = true; btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
			btn.position = Vector2(cx - 44.0, cy - 48.0); btn.size = Vector2(88, 88)
			var base_y: float = btn.position.y
			var tw: Tween = btn.create_tween().set_loops()
			tw.tween_property(btn, "position:y", base_y - 8.0, 0.6); tw.tween_property(btn, "position:y", base_y, 0.6)
			var tr_cap: Dictionary = tr
			btn.pressed.connect(func(): _open_trade_exchange_modal(tr_cap, open_list))
			shop_box.add_child(btn)
			# 黑字精准落在白色长条木牌正中央 (cy + 56, 高度 28px)!
			SubPanels.make_lb(shop_box, str(tr.get("name", "")), Vector2(cx - 65.0, cy + 60.0), Vector2(130, 30), 21, "4B2306", true)



func _trade_num_in(v: int, arr: Array) -> bool:
	for x in arr:
		if int(x) == v: return true
	return false

# 原版 UITrade.lua fillOpenData() 判定 (SCTrade.lua:138-155 week 约定: 周一=1..周日=7, 与 Godot weekday 一致)!
func _trade_is_open(tr: Dictionary) -> bool:
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	var month: int = int(dt["month"]); var day: int = int(dt["day"]); var week: int = int(dt["weekday"])
	if not _trade_num_in(month, tr.get("months", [])): return false
	var wks: Array = tr.get("weeks", []); var dys: Array = tr.get("days", [])
	if wks.is_empty() and dys.is_empty(): return true # 原版: 两者皆 nil -> 常年开放
	return _trade_num_in(week, wks) or _trade_num_in(day, dys)

func _open_trade_exchange_modal(trader: Dictionary, list_ref: Array = []) -> void:
	_close_sub()
	var traders: Array = list_ref if not list_ref.is_empty() else _cfg.get("trade_list", [trader])
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 120; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov

	var built: Dictionary = CCL.build_layout("UITradeExchange", Vector2(640, 1138))
	if built.is_empty(): return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ov.add_child(ui_n)
	for cb in ui_n.find_children("idWinClose", "TextureButton", true, false): (cb as TextureButton).pressed.connect(_close_sub)
	for hn in ["idView", "idServerListBack", "idSelect", "idLeftArrow", "idRightArrow"]:
		var node_h: Control = ids.get(hn) as Control
		if node_h != null: node_h.visible = false

	# 1) 顶部原版 selectBG.png + 横向商人切换条 (完全还原贴吧图1: 资源黑市 | 黑市商人 ...)
	var sbg: Texture2D = CCL.tex("UIPlay/Trade/selectBG.png")
	if sbg != null: var ssp := TextureRect.new(); ssp.texture = sbg; ssp.position = Vector2(17, 108); ui_n.add_child(ssp)
	var nd_t: Texture2D = CCL.tex("UIPlay/Trade/namedi.png"); var sc_t: Texture2D = CCL.tex("UIPlay/Trade/selCover.png")
	var h_tr := ScrollContainer.new(); h_tr.position = Vector2(44, 118); h_tr.size = Vector2(552, 122)
	h_tr.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; h_tr.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	ui_n.add_child(h_tr)
	var hbx := HBoxContainer.new(); hbx.add_theme_constant_override("separation", 6); h_tr.add_child(hbx)
	for tr_tab in traders:
		var is_cur: bool = (int(tr_tab["id"]) == int(trader["id"]))
		var tcell := Control.new(); tcell.custom_minimum_size = Vector2(118, 112); tcell.size = Vector2(118, 112); hbx.add_child(tcell)
		if is_cur and sc_t != null:
			var sel_sp := TextureRect.new(); sel_sp.texture = sc_t; sel_sp.position = Vector2(4, 2); sel_sp.z_index = 2; sel_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; tcell.add_child(sel_sp)
		var tis: String = str(tr_tab.get("icon_id", "6072"))
		var tt_ic: Texture2D = CCL.tex("Items/MiniItems/%s.png" % tis) if tis.is_valid_int() else CCL.tex("UIPlay/%s.png" % tis)
		if tt_ic == null: tt_ic = CCL.tex("UIPlay/big-gold.png")
		var tb_btn := TextureButton.new(); tb_btn.texture_normal = tt_ic; tb_btn.texture_pressed = tt_ic; tb_btn.ignore_texture_size = true; tb_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		tb_btn.position = Vector2(20, 8); tb_btn.size = Vector2(78, 78)
		var tc_cap: Dictionary = tr_tab
		tb_btn.pressed.connect(func(): _open_trade_exchange_modal(tc_cap, traders))
		tcell.add_child(tb_btn)
		if nd_t != null: var ns := TextureRect.new(); ns.texture = nd_t; ns.position = Vector2(3, 80); tcell.add_child(ns)
		SubPanels.make_lb(tcell, str(tr_tab.get("name", "")), Vector2(0, 81), Vector2(118, 28), 18, "FFFFFF", true)

	# 2) 下方滚动区 (第0行 descBG 商人介绍 + 其余行 cellBG 配方列表，左上角按原版图1统一显示商人名!)
	var sc := ScrollContainer.new(); sc.position = Vector2(0, 254); sc.size = Vector2(640, 742); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	ui_n.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 4); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	# Index 0: descBG 商人简介卡
	var desc_row := Control.new(); desc_row.custom_minimum_size = Vector2(640, 174); desc_row.size = Vector2(640, 174); desc_row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(desc_row)
	var dbg: Texture2D = CCL.tex("UIPlay/Trade/descBG.png")
	if dbg != null: var dsp := TextureRect.new(); dsp.texture = dbg; dsp.position = Vector2((640.0 - dbg.get_width()) * 0.5, 0); desc_row.add_child(dsp)
	var tic_s: String = str(trader.get("icon_id", "6072"))
	var tic: Texture2D = CCL.tex("Items/MiniItems/%s.png" % tic_s) if tic_s.is_valid_int() else CCL.tex("UIPlay/%s.png" % tic_s)
	if tic != null: var tsp := TextureRect.new(); tsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; tsp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; tsp.texture = tic; tsp.position = Vector2(54, 24); tsp.size = Vector2(88, 88); desc_row.add_child(tsp)
	SubPanels.make_lb(desc_row, str(trader.get("name", "")), Vector2(34, 128), Vector2(132, 26), 19, "4B2306", true)
	SubPanels.make_lb(desc_row, "本次活动剩余时间: 41:08:00", Vector2(186, 28), Vector2(360, 28), 20, "FFB400")
	var dlb := SubPanels.make_lb(desc_row, str(trader.get("desc", "")), Vector2(186, 64), Vector2(352, 90), 19, "4B2306")
	dlb.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY

	var cbg_t: Texture2D = CCL.tex("UIPlay/Trade/cellBG.png")
	var bought_map: Dictionary = _st.get("trade_bought", {})
	var trader_title: String = str(trader.get("name", "黑市商人"))
	for rec in trader.get("itemCell", []):
		var rk: String = "%d_%d" % [int(trader["id"]), int(rec["idx"])]
		var used_r: int = int(bought_map.get(rk, 0)); var max_r: int = int(rec.get("times", 10))
		var left_r: int = maxi(0, max_r - used_r)
		var row := Control.new(); row.custom_minimum_size = Vector2(640, 164); row.size = Vector2(640, 164); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
		if cbg_t != null: var cs := TextureRect.new(); cs.texture = cbg_t; cs.position = Vector2((640.0 - cbg_t.get_width()) * 0.5, 0); row.add_child(cs)
		# 原版图1: 左上角统一显示当前商人名 (如「黑市商人」「资源黑市」), 彻底告别丑陋的 物品(6071)!
		SubPanels.make_lb(row, trader_title, Vector2(48, 16), Vector2(210, 28), 21, "F2ECE8")
		SubPanels.make_lb(row, "今日剩余次数: %d/%d" % [left_r, max_r], Vector2(264, 16), Vector2(220, 28), 19, "FFB400")

		var conds: Array = rec.get("conditions", []); var targs: Array = rec.get("targets", [])
		for ci in range(mini(3, conds.size())):
			_draw_simple_item(row, Vector2(44 + ci * 86, 56), 78.0, int(conds[ci]["id"]), int(conds[ci]["qty"]))
		for ti in range(mini(3, targs.size())):
			_draw_simple_item(row, Vector2(344 + ti * 86, 56), 78.0, int(targs[ti]["id"]), int(targs[ti]["qty"]))

		var r_cap: Dictionary = rec; var rk_cap: String = rk
		var btn := Dialogs._make_btn(row, "idExBtn", "兑 换", Vector2(492, 13), Vector2(105, 38), "UIPlay/btn-3-nor.png", "UIPlay/btn-3-sel.png", "UIPlay/btn-3-dis.png", "UIFont/25haohan.fnt", 22, func():
			if _v_drag_dist >= 6.0 or left_r <= 0: return
			var payload: Dictionary = {"gold_cost": 0, "money_cost": 0, "cost_items": {}}
			for c0 in r_cap.get("conditions", []):
				var cid: int = int(c0["id"]); var cq: int = int(c0["qty"])
				if cid >= 1100000000 and cid < 1200000000: payload["gold_cost"] = int(payload["gold_cost"]) + (cid - 1100000000) * cq
				elif cid >= 1200000000 and cid < 1300000000: payload["money_cost"] = int(payload["money_cost"]) + (cid - 1200000000) * cq
				else: payload["cost_items"][str(cid)] = int(payload["cost_items"].get(str(cid), 0)) + cq
			var tpairs: Array = []
			for t0 in r_cap.get("targets", []): tpairs.append([int(t0["id"]), int(t0["qty"])])
			var gains: Dictionary = _pack_gains(tpairs)
			for gk in gains.keys(): payload[gk] = gains[gk]
			var res: Dictionary = _account.call("s9d_trade", payload)
			if res.get("published", false):
				_st["trade_bought"][rk_cap] = used_r + 1
				_st["consumed_total"] = int(_st.get("consumed_total", 0)) + int(payload["gold_cost"])
				_save_state()
				Dialogs.show_brocast(get_tree().current_scene, "贸易兑换成功！", "green")
				_open_trade_exchange_modal(trader, traders)
			else:
				var rsn: String = str(res.get("reason", ""))
				Dialogs.show_brocast(get_tree().current_scene, "钻石不足！" if rsn == "S9D_GOLD_SHORT" else ("所需材料不足！" if rsn == "S9D_ITEM_SHORT" else "兑换失败:" + rsn), "red")
		)
		btn.disabled = (left_r <= 0)

func _fill_shrine_xml(panel: Control, st: Dictionary, cur_g: int, cur_m: int) -> void:
	var built: Dictionary = CCL.build_layout("UIActiveTree", Vector2(640, 1138))
	if built.is_empty(): return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ui_n.position = Vector2.ZERO; panel.add_child(ui_n)

	var pool_idx: int = int(_st.get("shrine_seed", 0)) % SHRINE_TEMPLATES.size()
	var pool: Array = SHRINE_TEMPLATES[pool_idx]
	var got_map: Dictionary = _st.get("shrine_got", {})
	var open_num: int = 0
	for k in got_map.keys():
		if bool(got_map[k]): open_num += 1
	var water: int = int(_st.get("shrine_water", 0))
	var roll_cost: int = 100
	var ref_cost: int = 10000

	var cnt_lb: Label = ids.get("idCount") as Label
	if cnt_lb != null: CCL.set_text(cnt_lb, str(water))
	var rfc_lb: Label = ids.get("idRefreshCost") as Label
	if rfc_lb != null: CCL.set_text(rfc_lb, str(ref_cost))
	var desc_lb: Label = ids.get("idDesc") as Label
	if desc_lb != null:
		if open_num >= 6: CCL.set_text(desc_lb, "你已获得所有物品，请重置！")
		elif _shrine_state == 1: CCL.set_text(desc_lb, "重置到想要的再开始吧！（每天登录送1个福签）")
		else: CCL.set_text(desc_lb, "请点击一块翻扣的木牌揭晓宝物！" if water > 0 else ("本次翻牌需要消耗 %d 钻石" % roll_cost))

	# 原版 6 块木牌 (idItem1..6: icon_muban / icon_fanmuBan 扣背洗牌 / taken.png!)
	var taken_t: Texture2D = CCL.tex("UIPlay/Active/taken.png")
	var muban_t: Texture2D = CCL.tex("UIIcon/icon_muban.png")
	var fan_t: Texture2D = CCL.tex("UIIcon/icon_fanmuBan.png")
	var slot_nodes: Array = []
	for i in range(6):
		var old_it: Control = ids.get("idItem" + str(i + 1)) as Control
		if old_it != null: old_it.visible = false
		var mb_sz: Vector2 = muban_t.get_size() if muban_t != null else Vector2(130, 142)
		var col_cx: float = 160.0 + (i % 3) * 160.0
		var row_cy: float = 310.0 + (i / 3) * 154.0
		var card := Control.new(); card.position = Vector2(col_cx - mb_sz.x * 0.5, row_cy - mb_sz.y * 0.5); card.size = mb_sz; card.pivot_offset = mb_sz * 0.5
		ui_n.add_child(card); slot_nodes.append(card)
		var is_taken: bool = bool(got_map.get(str(i), false))
		var is_covered: bool = (_shrine_state == 2 and not is_taken)

		if muban_t != null: var mb := TextureRect.new(); mb.texture = muban_t; mb.position = Vector2.ZERO; card.add_child(mb)
		if is_covered:
			if fan_t != null: var fn := TextureRect.new(); fn.texture = fan_t; fn.position = (mb_sz - fan_t.get_size()) * 0.5; card.add_child(fn)
		else:
			var pair: Array = pool[i]
			var item_pos: Vector2 = (mb_sz - Vector2(104.0, 104.0)) * 0.5 + Vector2(0.0, 4.0)
			_draw_simple_item(card, item_pos, 104.0, int(pair[0]), int(pair[1]))
			if is_taken and taken_t != null:
				var tk := TextureRect.new(); tk.texture = taken_t; tk.position = (mb_sz - taken_t.get_size()) * 0.5; card.add_child(tk)

		var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = card.size; card.add_child(hit)
		var i_cap: int = i
		hit.pressed.connect(func():
			if not is_covered: return
			var use_water: bool = (_shrine_pay_mode == 1 and water > 0)
			var use_item6070: bool = (_shrine_pay_mode == 2 and int(st.get("resources", {}).get("items", {}).get("6070", 0)) > 0)
			var pay: Dictionary = _pack_gains([pool[i_cap]])
			if not use_water:
				if use_item6070: pay["cost_items"] = {"6070": 1}
				else:
					if cur_g < roll_cost: Dialogs.show_gold_not_enough(get_tree().current_scene, "钻石不足！"); return
					pay["gold_cost"] = roll_cost
			var res: Dictionary = _account.call("s9d_trade", pay)
			if res.get("published", false):
				if use_water: _st["shrine_water"] = maxi(0, water - 1)
				if int(pay.get("gold_cost", 0)) > 0: _st["consumed_total"] = int(_st.get("consumed_total", 0)) + roll_cost
				_st["shrine_got"][str(i_cap)] = true; _save_state()
				# 原版翻牌动画: scale.x 1 -> 0 -> 1
				var tw: Tween = card.create_tween()
				tw.tween_property(card, "scale:x", 0.05, 0.16)
				tw.tween_callback(func(): _shrine_state = 3; _render())
				Dialogs.show_brocast(get_tree().current_scene, "神庙祈福翻牌成功！奖品已入账", "green")
		)

	# 顶部帮助按钮 (弹出原版 Help.lua["hongjunfenbao"]!)
	var hb: TextureButton = ids.get("idHelp") as TextureButton
	if hb != null: hb.pressed.connect(func(): _open_help_xml(str(_cfg.get("help_shrine", "")), "帮    助"))

	# 底部三按钮: 重置(耗10000资源) / 抽取(触发洗牌PlaySort!) / 全部领取(仅open_num==0可用, 300钻确认框!)
	var b_ref: TextureButton = ids.get("idRefresh") as TextureButton
	if b_ref != null:
		b_ref.pressed.connect(func():
			if cur_m < ref_cost: Dialogs.show_brocast(get_tree().current_scene, "资源不足，需要 %d 资源！" % ref_cost, "red"); return
			var do_ref: Callable = func():
				var res: Dictionary = _account.call("s9d_trade", {"money_cost": ref_cost})
				if res.get("published", false):
					_st["shrine_seed"] = pool_idx + 1; _st["shrine_got"] = {}; _shrine_state = 1; _save_state(); _render()
					Dialogs.show_brocast(get_tree().current_scene, "宝物架已重置！", "green")
			if open_num > 0 and open_num < 6:
				Dialogs.show_comfirm(get_tree().current_scene, "#FFFFFF重置后将刷新所有物品并开始下一轮祈福，是否继续？", do_ref, Callable(), 500, "确 定", "取 消", "重 置")
			else: do_ref.call()
		)

	var b_all: TextureButton = ids.get("idGetAll") as TextureButton
	var g_lb: Control = ids.get("idGoldLB") as Control
	if b_all != null: b_all.disabled = (open_num != 0)
	if g_lb != null: g_lb.visible = (open_num == 0)
	if b_all != null:
		b_all.pressed.connect(func():
			if cur_g < 300: Dialogs.show_gold_not_enough(get_tree().current_scene, "钻石不足，需要 300 钻石！"); return
			Dialogs.show_comfirm(get_tree().current_scene, "#FFFFFF你确定要花费 #00FF00300钻石#FFFFFF 领取所有物品吗？", func():
				var pay: Dictionary = _pack_gains(pool)
				pay["gold_cost"] = 300
				var res: Dictionary = _account.call("s9d_trade", pay)
				if res.get("published", false):
					for k_i in range(6): _st["shrine_got"][str(k_i)] = true
					_st["consumed_total"] = int(_st.get("consumed_total", 0)) + 300
					_shrine_state = 3; _save_state(); _render()
					Dialogs.show_brocast(get_tree().current_scene, "神庙全部 6 件宝物已收入囊中！", "green")
			, Callable(), 500, "确 定", "取 消", "全部领取")
		)

	var b_start: TextureButton = ids.get("idStart") as TextureButton
	if b_start != null:
		b_start.visible = (_shrine_state != 2 and open_num < 6)
		b_start.pressed.connect(func():
			var begin_shuffle: Callable = func(mode: int):
				_shrine_pay_mode = mode
				# 原版 PlaySort 洗牌动画: 向中心聚拢再散开后切入扣背选牌态!
				for c_n in slot_nodes:
					var orig_p: Vector2 = (c_n as Control).position
					var tw: Tween = (c_n as Control).create_tween()
					tw.tween_property(c_n, "position", Vector2(264, 320), 0.22)
					tw.tween_property(c_n, "position", orig_p, 0.22)
				get_tree().create_timer(0.48).timeout.connect(func(): _shrine_state = 2; _render())
			if water > 0:
				begin_shuffle.call(1)
			else:
				_open_fq_not_enough_modal(st, roll_cost, begin_shuffle)
		)

func _open_fq_not_enough_modal(st: Dictionary, roll_cost: int, on_pick: Callable) -> void:
	_close_sub()
	var built: Dictionary = CCL.build_layout("UIFQNotEnough", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	root.z_index = 130; add_child(root); _sub_modal = root
	var fq_num: int = int(st.get("resources", {}).get("items", {}).get("6070", 0))
	var r_lb: RichTextLabel = ids.get("idRichContent") as RichTextLabel
	if r_lb != null: r_lb.text = CCL.rich_bbcode("#FFFFFF你确定花费 #00FF00%d钻石#FFFFFF 或 #00FF001个福签#FFFFFF 进行抽取吗？" % roll_cost)
	var cg_lb: Label = ids.get("idCostGold") as Label
	if cg_lb != null: CCL.set_text(cg_lb, str(roll_cost))
	var in_lb: Label = ids.get("idItemNum") as Label
	if in_lb != null: CCL.set_text(in_lb, str(fq_num))
	var b_ok: TextureButton = ids.get("idOk") as TextureButton
	if b_ok != null: b_ok.pressed.connect(func(): _close_sub(); on_pick.call(3))
	var b_use: TextureButton = ids.get("idUse") as TextureButton
	if b_use != null: b_use.disabled = (fq_num < 1); b_use.pressed.connect(func(): _close_sub(); on_pick.call(2))
	var b_bk: TextureButton = ids.get("idBack") as TextureButton
	if b_bk != null: b_bk.pressed.connect(_close_sub)

# =========================================================================
# ⑨ 海上探索 (100% 直读 UISeaExploration.xml + 8部件游泳圈小机器人 + 30次/3分钟恢复 + VIP3一键全探索 + 结果弹窗!)
# =========================================================================
func _fill_sea_xml(panel: Control, cur_g: int, cur_lv: int, vip_lv: int) -> void:
	var bk5: Texture2D = CCL.tex("UIPlay/Active/bk5.jpg")
	if bk5 != null: var bsp := TextureRect.new(); bsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bsp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bsp.texture = bk5; bsp.size = panel.size; panel.add_child(bsp)
	var built: Dictionary = CCL.build_layout("UISeaExploration", Vector2(640, 1138))
	if built.is_empty(): return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ui_n.position = Vector2(0, 28); panel.add_child(ui_n)
	# 隐藏 UISeaExploration.xml 中 opacity="0" 的占位飘字模板 (彻底消灭常驻屏幕正中的「资源 +26」!)
	for hid_s in ["expNode", "moneyNode"]:
		var hn_s: Control = ids.get(hid_s) as Control
		if hn_s != null: hn_s.visible = false
	# 补上原版飘云 Cloud1..4 缓慢横向飘过
	var cld_host: Control = ids.get("idCloudAnimation") as Control
	if cld_host != null:
		var cl_t: Texture2D = CCL.tex("UIPlay/Active/Cloud%d.png" % ((int(Time.get_ticks_msec() / 1000) % 4) + 1))
		if cl_t != null:
			var csp := TextureRect.new(); csp.texture = cl_t; csp.position = Vector2(-260, -240); csp.modulate.a = 0.72; csp.mouse_filter = Control.MOUSE_FILTER_IGNORE; cld_host.add_child(csp)
			var tw_c: Tween = csp.create_tween().set_loops()
			tw_c.tween_property(csp, "position:x", 220.0, 9.0); tw_c.tween_property(csp, "position:x", -260.0, 0.01)

	# 装配 5 座随机原版海岛 haidao_item1..5 + 漂浮云朵 Cloud1..4
	var rng := RandomNumberGenerator.new(); rng.randomize()
	var island_pts: Array = [Vector2(76, 150), Vector2(390, 168), Vector2(106, 330), Vector2(414, 344)]
	var bg_anim: Control = ids.get("idBGAnimation") as Control
	var is_parent: Node = bg_anim if bg_anim != null else ui_n
	for i in range(4):
		var it: Texture2D = CCL.tex("UIPlay/Active/haidao_item%d.png" % rng.randi_range(1, 5))
		if it != null:
			var sp := TextureRect.new(); sp.texture = it; sp.position = island_pts[i] - Vector2(320, 420); sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; is_parent.add_child(sp)

	# 装配原版 8 部件游泳圈小机器人 (TLTansuo_jiqiren_daiji.xml 骨骼组装 + 漂浮摆动!)
	var rob_host: Control = ids.get("idRobotAnimation") as Control
	if rob_host != null and _robot_tex != null and not _robot_atlas.is_empty():
		var rob := Control.new(); rob.name = "SeaRobotBody"; rob.position = Vector2.ZERO; rob.mouse_filter = Control.MOUSE_FILTER_IGNORE; rob_host.add_child(rob)
		var parts_order: Array = [
			["Tansuo_jiqiren_youtui", Vector2(14, 55)], ["Tansuo_jiqiren_zuotui", Vector2(-10, 57)],
			["Tansuo_jiqiren_shenti2", Vector2(1, 42)], ["Tansuo_jiqiren_youshou", Vector2(22, 23)],
			["Tansuo_jiqiren_shenti1", Vector2(0, 27)], ["Tansuo_jiqiren_youyongquan", Vector2(0, 40)],
			["Tansuo_jiqiren_zuoshou", Vector2(-23, 28)], ["Tansuo_jiqiren_tou", Vector2(0, -24)],
		]
		for pd in parts_order:
			var fd: Dictionary = _robot_atlas.get(pd[0], {})
			if fd.is_empty(): continue
			var r: Array = fd["rect"]; var rot: bool = bool(fd.get("rotated", false))
			var at := AtlasTexture.new(); at.atlas = _robot_tex
			at.region = Rect2(float(r[0]), float(r[1]), float(r[3]) if rot else float(r[2]), float(r[2]) if rot else float(r[3]))
			var ps := TextureRect.new(); ps.texture = at; ps.position = (pd[1] as Vector2) - at.get_size() * 0.5; ps.mouse_filter = Control.MOUSE_FILTER_IGNORE; rob.add_child(ps)
		var tw_r: Tween = rob.create_tween().set_loops()
		tw_r.tween_property(rob, "position:y", 6.0, 0.65); tw_r.tween_property(rob, "position:y", -4.0, 0.65)

	_sea_count_lb = ids.get("idSercount") as Label
	_sea_time_lb = ids.get("idTimeText") as Label
	var rem_s: int = _sync_sea_restore(int(Time.get_unix_time_from_system()))
	if _sea_count_lb != null: CCL.set_text(_sea_count_lb, "%d/30" % int(_st.get("sea_times", 30)))
	if _sea_time_lb != null: CCL.set_text(_sea_time_lb, "%02d:%02d" % [rem_s / 60, rem_s % 60])

	# VIP3 一键全探索复选框 (对齐 UISeaExploration.lua:392-410!)
	var ck_btn: TextureButton = ids.get("idCheckBox") as TextureButton
	var ck_sel: Control = ids.get("idCheckBoxSelect") as Control
	var quick_on: bool = bool(_st.get("sea_quick", false)) and (vip_lv >= 3)
	if ck_sel != null: ck_sel.visible = quick_on
	if ck_btn != null:
		ck_btn.pressed.connect(func():
			if vip_lv < 3: Dialogs.show_brocast(get_tree().current_scene, "达到VIP3才能使用一键全探索！", "red"); return
			_st["sea_quick"] = not bool(_st.get("sea_quick", false)); _save_state()
			if ck_sel != null: ck_sel.visible = bool(_st["sea_quick"])
		)

	var exp_b: TextureButton = ids.get("idExporBtn") as TextureButton
	if exp_b != null:
		exp_b.pressed.connect(func():
			if cur_lv < 6: Dialogs.show_brocast(get_tree().current_scene, "达到6级开启探索功能", "red"); return
			var times_now: int = int(_st.get("sea_times", 0))
			if times_now <= 0:
				var bought_r: int = int(_st.get("sea_reset_times", 0))
				if bought_r >= 3:
					Dialogs.show_brocast(get_tree().current_scene, "今日购买回复次数已用完！", "red"); return
				Dialogs.show_comfirm(get_tree().current_scene, "#FFD15F提督大人，您的探索次数不足，可花费 30 钻石购买 30 次探索次数。\n#FFFFFF今天还可购买 %d 次 (每次消耗30钻石)" % (3 - bought_r), func():
					if cur_g < 30: Dialogs.show_gold_not_enough(get_tree().current_scene, "钻石不足！"); return
					var r_buy: Dictionary = _account.call("s9d_trade", {"gold_cost": 30})
					if r_buy.get("published", false):
						_st["sea_times"] = 30; _st["sea_reset_times"] = bought_r + 1
						_st["consumed_total"] = int(_st.get("consumed_total", 0)) + 30
						_save_state(); _render()
						Dialogs.show_brocast(get_tree().current_scene, "购买成功！探索次数已恢复至 30/30", "green")
				, Callable(), 500, "购 买", "取 消", "购买探索次数")
				return

			var run_n: int = times_now if (bool(_st.get("sea_quick", false)) and vip_lv >= 3) else 1
			var rng2 := RandomNumberGenerator.new(); rng2.randomize()
			var tot_m: int = 0; var tot_xp: int = 0; var drops: Array = []
			var pool_i: Array = [7011, 501000001, 8007, 331000001, 331000002, 6048]
			var max_crit: int = 1
			for _k in range(run_n):
				var mult: int = 4 if rng2.randf() < 0.06 else (2 if rng2.randf() < 0.20 else 1)
				max_crit = maxi(max_crit, mult)
				tot_m += rng2.randi_range(2200, 5200) * mult
				tot_xp += rng2.randi_range(12, 28) * mult
				if rng2.randf() < 0.35: drops.append([pool_i[rng2.randi() % pool_i.size()], 1])
			var pay: Dictionary = _pack_gains(drops)
			pay["money_gain"] = int(pay.get("money_gain", 0)) + tot_m
			pay["exp_gain"] = tot_xp
			var res: Dictionary = _account.call("s9d_trade", pay)
			if res.get("published", false):
				_st["sea_times"] = maxi(0, times_now - run_n)
				if times_now >= 30: _st["sea_last_ts"] = int(Time.get_unix_time_from_system())
				_save_state(); _render()
				if run_n > 1:
					_open_sea_result_modal(drops, tot_m, tot_xp)
				else:
					# 播放原版小机器人前进划水 + 速度线 + 双原版装饰框 (money_bg & exp_bg + crit_2/3/4!)
					_play_sea_robot_go_fx()
					_play_gold_burst_fx("资源", "+%d" % tot_m, max_crit, false, 396.0)
					get_tree().create_timer(0.18).timeout.connect(func():
						if is_instance_valid(self): _play_gold_burst_fx("经验", "+%d" % tot_xp, max_crit, true, 468.0)
					)
		)


func _play_sea_robot_go_fx() -> void:
	# 模拟原版 TLTansuo_jiqiren_qianjin + TLTansuo_suduxian 0.55秒冲刺划水动画!
	var fx_layer := Control.new(); fx_layer.position = Vector2(0, 212); fx_layer.size = Vector2(640, 843); fx_layer.z_index = 175; fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fx_layer)
	var sd_t: Texture2D = CCL.tex("Animation/Tansuo_suduxian_A.png")
	if sd_t != null:
		var sp := TextureRect.new(); sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp.texture = sd_t; sp.size = fx_layer.size; sp.modulate.a = 0.62; fx_layer.add_child(sp)
	var rob_n: Control = _xml_root.find_child("SeaRobotBody", true, false) as Control if is_instance_valid(_xml_root) else null
	if rob_n != null:
		var tw_g: Tween = rob_n.create_tween()
		tw_g.tween_property(rob_n, "rotation_degrees", -14.0, 0.10)
		tw_g.tween_property(rob_n, "rotation_degrees", 12.0, 0.12)
		tw_g.tween_property(rob_n, "rotation_degrees", -10.0, 0.12)
		tw_g.tween_property(rob_n, "rotation_degrees", 0.0, 0.12)
	get_tree().create_timer(0.50).timeout.connect(func(): if is_instance_valid(fx_layer): fx_layer.queue_free())

func _open_sea_result_modal(drops: Array, tot_m: int, tot_xp: int) -> void:
	_close_sub()
	var built: Dictionary = CCL.build_layout("UISeaExplorationResult", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	root.z_index = 135; add_child(root); _sub_modal = root
	var xl: Label = ids.get("idJingYanLab") as Label
	if xl != null: CCL.set_text(xl, "+%d" % tot_xp)
	var ml: Label = ids.get("idZiYuanLab") as Label
	if ml != null:
		CCL.set_text(ml, "+%d" % tot_m)
		# 资源图标左移 54px 彻底避开右上关闭叉!
		if ml.get_parent() != null and ml.get_parent().get_parent() is Control:
			(ml.get_parent().get_parent() as Control).position.x -= 54.0
	var scr: Control = ids.get("idScrView") as Control
	if scr != null:
		var ml_n: Control = ids.get("idMenusLayer") as Control
		if ml_n != null: ml_n.visible = false
		# 精准落入 642x354 k-scale3 蓝框正中滚动区 (x=70, y=92, 502x168)!
		var sc := ScrollContainer.new(); sc.position = Vector2(70, 92); sc.size = Vector2(502, 168); sc.clip_contents = true
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; scr.get_parent().add_child(sc); scr.visible = false
		var grid := GridContainer.new(); grid.columns = 5; grid.add_theme_constant_override("h_separation", 8); grid.add_theme_constant_override("v_separation", 8); sc.add_child(grid)
		for dp in drops:
			var holder := Control.new(); holder.custom_minimum_size = Vector2(90, 90); grid.add_child(holder)
			_draw_simple_item(holder, Vector2.ZERO, 90.0, int(dp[0]), int(dp[1]))
	for bk in ["idGetAll", "idClose"]:
		var b: TextureButton = ids.get(bk) as TextureButton
		if b != null: b.pressed.connect(_close_sub)
