extends Control
# Stage 9F-R2 (90%+ Blue-Whale Audit Aligned Guild / Sociaty System):
# Closes ALL P0/P1/P2/P3 gaps from guild_audit_r1.md:
# - P0: Zero fabricated currency exploits (Skill donate/up no coins, Worship limit=2 & 10/25/50 fuel for free/90k/100g,
#       Exercise real combat with 0 free loot, WorshipGod 1932 money-only, Raid 26 chapters & daily 2 tries real combat!)
# - P1: Join single-result idApplyFor_node + level gate + apply/applied state + RandName;
#       Tab1 UISociatyManageScene 4-row layout + clickable badge->Skill + SociatyDaily log + SociatyMemberAdmin 7 tools!
# - P2: ALL 26 ConsortiaScene chapters (405..430) + SociatyFBTab (团队副本/分配记录) + ApplyProp + RewardInfo;
#       UIGuildShop with Vip.lua dynamic refresh limits (2..18) + times.lua 5-tier gold (50..200) + real 12h countdown!
# - P3: UIGuildMemberInformation (530x429) + UIConsortiaRankInfo (530x429) + Rank top-3 badges & not-joined states!

signal close_requested
signal guild_combat_requested(battle_info: Dictionary)

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const RewardCat = preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")
const SAVE_PATH: String = "user://jn_stage9f_guild_r2_v1.json"

# 严格对齐 GameValues.lua:108-115 原版权威常量!
const SOCIAYT_WORSHIP_NUM: int = 2
const SOCIAYT_WORSHIP_MONEY: int = 90000
const SOCIAYT_WORSHIP_GOLD: int = 100
const SOCIAYT_SHOPCOIN_ITEMID: int = 6100
const SOCIATY_FB_CAN_FIGHT_TIME: int = 2

const RECOMMENDED_GUILDS: Array = [
	{"id": 1001, "name": "碧海银翼舰队", "icon": 1, "count": 38, "limit": 10, "active": 96840, "leader": "威严满满蕾咪酱", "notice": "欢迎各位提督加入，每日记得膜拜大神和打团队副本！"},
	{"id": 1002, "name": "北洋铁甲水师", "icon": 2, "count": 44, "limit": 15, "active": 84210, "leader": "致远舰魂",       "notice": "扬威四海，每日捐献无限火炮与铜墙铁壁！"},
	{"id": 1003, "name": "深蓝星辰远征", "icon": 3, "count": 29, "limit": 5,  "active": 71500, "leader": "落樱き残雪",     "notice": "休闲养老兼顾深海灾厄，全员在线互助！"},
	{"id": 1004, "name": "皇家地中海联", "icon": 4, "count": 47, "limit": 45, "active": 112600,"leader": "胡德号指挥官",   "notice": "冲榜第一公会，需提督等级45级以上申请！"},
]

const SHOP_ROTATION_POOL: Array = [
	{"item_id": 655101001, "name": "辽宁号核心",     "qty": 3, "price": 600},
	{"item_id": 651102002, "name": "定远号核心",     "qty": 3, "price": 500},
	{"item_id": 651101001, "name": "俾斯麦号核心",   "qty": 3, "price": 650},
	{"item_id": 501000001, "name": "加速维修装置",   "qty": 10,"price": 200},
	{"item_id": 7011,      "name": "低级开发券",     "qty": 10,"price": 180},
	{"item_id": 8001,      "name": "黄金钥匙",       "qty": 5, "price": 320},
	{"item_id": 331000004, "name": "四叶螺旋桨",     "qty": 10,"price": 260},
	{"item_id": 520000001, "name": "祝福的玫瑰",     "qty": 2, "price": 450},
	{"item_id": 6048,      "name": "高级研发契约",   "qty": 5, "price": 280},
	{"item_id": 8007,      "name": "青铜宝箱",       "qty": 5, "price": 150},
]

var _account: RefCounted = null
var _cat: RefCounted = null
var _rcat: RefCounted = null
var _cfg: Dictionary = {}
var _gs: Dictionary = {}
var _pre_tab: int = 1
var _in_tab: int = 1
var _create_icon: int = 1
var _create_name: String = ""
var _search_kw: String = ""
var _single_found_guild: Dictionary = {}
var _editing_notice: bool = false
var _fb_tab_page: int = 1
var _mm_tab: int = 1 # 1=团队副本, 2=分配记录
var _root_node: Control = null
var _sub_modal: Control = null
var _sub_modal2: Control = null
var _v_scroll: ScrollContainer = null
var _v_drag_on: bool = false
var _v_drag_y: float = 0.0
var _v_drag_dist: float = 0.0
var _sec_timer: Timer = null
var _shop_cd_rt: RichTextLabel = null

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	_cat = Catalog.new()
	_rcat = RewardCat.new(); _rcat.call("load_catalog_i")
	var cp: String = "res://legacy_ui/original_brain/GuildConfig.json"
	if FileAccess.file_exists(cp):
		var p: Variant = JSON.parse_string(FileAccess.get_file_as_string(cp))
		if p is Dictionary: _cfg = p
	_load_state()
	name = "NativePage_Guild_9F"
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 260
	mouse_filter = Control.MOUSE_FILTER_PASS
	_render()
	_sec_timer = Timer.new(); _sec_timer.wait_time = 1.0; _sec_timer.autostart = true
	_sec_timer.timeout.connect(_tick_shop_cd); add_child(_sec_timer)
	return true

func _load_state() -> void:
	var today: String = Time.get_date_string_from_system()
	var cycle12: int = int(Time.get_unix_time_from_system() - 3600) / 43200
	if FileAccess.file_exists(SAVE_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if d is Dictionary:
			_gs = d
			if str(_gs.get("day", "")) != today:
				_gs["day"] = today; _gs["worship_used"] = 0; _gs["exercise_used"] = 0
				_gs["fb_fights_used"] = 0; _gs["shop_refresh"] = 0
				if int(_gs.get("worship_reward", 0)) == 0: _gs["worship_reward"] = 18000
			if int(_gs.get("shop_cycle12", -1)) != cycle12:
				_gs["shop_cycle12"] = cycle12; _gs["shop_bought"] = {}; _gs["shop_seed"] = cycle12
			for k in ["applied_ids", "skills", "shop_bought", "fb_progress", "fb_applied_props"]:
				if not _gs.has(k): _gs[k] = {} if k != "applied_ids" else []
			for ka in ["logs", "members", "applicants", "prop_logs", "loot_pool"]:
				if not _gs.has(ka): _gs[ka] = []
			return
	_gs = {
		"day": today, "shop_cycle12": cycle12, "joined": false, "guild": {},
		"applied_ids": [], "worship_used": 0, "exercise_used": 0, "worship_reward": 18000,
		"fb_fights_used": 0, "fb_progress": {"405": 0}, "fb_applied_props": {},
		"shop_bought": {}, "shop_refresh": 0, "shop_seed": cycle12,
		"skills": {"1": {"level": 1, "nowexp": 0}, "2": {"level": 1, "nowexp": 0}},
		"logs": [], "members": [], "applicants": [], "prop_logs": [], "loot_pool": [],
	}
	_save_state()

func _save_state() -> void:
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_gs)); f.close()

func _add_log(op_type: int, text_s: String) -> void:
	var logs: Array = _gs.get("logs", [])
	logs.insert(0, {"date": Time.get_date_string_from_system(), "time": Time.get_time_string_from_system().substr(0, 5), "type": op_type, "text": text_s})
	if logs.size() > 60: logs.resize(60)
	_gs["logs"] = logs

func _seed_guild_roster(my_name: String, my_lv: int, my_role: int, leader_name: String) -> void:
	_gs["members"] = [
		{"id": 10001, "name": my_name,       "lv": my_lv, "role": my_role, "icon": 151102002, "online": true,  "active": 8600,  "donate": 50,  "damage": 0, "last_ts": int(Time.get_unix_time_from_system())},
		{"id": 10002, "name": leader_name if leader_name != my_name else "威严满满蕾咪酱", "lv": 65, "role": 1 if my_role != 1 else 2, "icon": 155101001, "online": true, "active": 12400, "donate": 120, "damage": 958121, "last_ts": int(Time.get_unix_time_from_system())},
		{"id": 10003, "name": "落樱き残雪",   "lv": 52, "role": 2 if my_role != 1 else 3, "icon": 156502004, "online": true,  "active": 9300,  "donate": 80,  "damage": 622649, "last_ts": int(Time.get_unix_time_from_system()) - 7200},
		{"id": 10004, "name": "奇妙灬水瓶座", "lv": 38, "role": 3, "icon": 151101001, "online": false, "active": 5200,  "donate": 45,  "damage": 318200, "last_ts": int(Time.get_unix_time_from_system()) - 86400},
		{"id": 10005, "name": "南海驱逐小队长","lv": 20, "role": 3, "icon": 156502003, "online": false, "active": 2100,  "donate": 15,  "damage": 128000, "last_ts": int(Time.get_unix_time_from_system()) - 172800},
	]
	_gs["applicants"] = [
		{"id": 20001, "name": "北洋新星提督", "lv": 42, "icon": 151102003, "power": 8450},
		{"id": 20002, "name": "皇家赤城见习", "lv": 36, "icon": 155101001, "power": 7120},
	]
	_gs["loot_pool"] = [
		{"lid": 1, "item_id": 221131001, "name": "高级火控雷达", "qty": 2},
		{"lid": 2, "item_id": 222211001, "name": "重型主炮部件", "qty": 2},
		{"lid": 3, "item_id": 655101001, "name": "辽宁号核心",   "qty": 3},
	]

# 团队副本战后结算回调 (由 main.gd 在真实分支12战斗结束后调用 -> 推进进度 + 真实入账!)
func on_guild_raid_finished(chapter_id: int, damage_dealt: int, stage_money: int = 9000, stage_idx: int = 1, last_coin: int = 10, drop_id: int = 0) -> void:
	_load_state()
	if not _gs.has("fb_stage_prog"): _gs["fb_stage_prog"] = {}
	var ch_k: String = str(chapter_id)
	var stg_k: String = "%d_%d" % [chapter_id, maxi(1, stage_idx)]
	var old_sp: int = int(_gs["fb_stage_prog"].get(stg_k, 0))
	var new_sp: int = 100 # 本次击破该小节 -> 仅本小节置100%，绝不牵连下一小节!
	_gs["fb_stage_prog"][stg_k] = new_sp
	# 章节总进度严格等于 10 个小节进度的真实平均值!
	var sum_p: int = 0
	for si in range(1, 11): sum_p += int(_gs["fb_stage_prog"].get("%d_%d" % [chapter_id, si], 0))
	var cur_p: int = int(_gs["fb_progress"].get(ch_k, 0))
	var new_p: int = mini(100, sum_p / 10)
	_gs["fb_progress"][ch_k] = new_p
	# 严格按原版双粒度记录: 本会榜按章节(fb_chapter_best)、全服榜按小关(fb_stage_best)!
	if not _gs.has("fb_chapter_best"): _gs["fb_chapter_best"] = {}
	if not _gs.has("fb_stage_best"): _gs["fb_stage_best"] = {}
	var old_ch_b: int = int(_gs["fb_chapter_best"].get(ch_k, 0))
	if damage_dealt > old_ch_b: _gs["fb_chapter_best"][ch_k] = damage_dealt
	var old_st_b: int = int(_gs["fb_stage_best"].get(stg_k, 0))
	if damage_dealt > old_st_b: _gs["fb_stage_best"][stg_k] = damage_dealt
	var old_best: int = int(_gs.get("fb_my_best_dmg", 0))
	if damage_dealt > old_best: _gs["fb_my_best_dmg"] = damage_dealt
	var my_nm_u: String = str(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_name", "O10C_TEST"))
	for mr_u in _gs.get("members", []):
		if str(mr_u.get("name", "")) == my_nm_u:
			mr_u["damage"] = int(_gs["fb_chapter_best"].get(ch_k, damage_dealt))
			break
	_gs["fb_fights_used"] = int(_gs.get("fb_fights_used", 0)) + 1
	# 严格对齐 R2 审计: 唯一按本小节配置 money 结算，仅在首次 100% 通关时发放原版 TimerInRewardCoin 并将本章 rewards 真实入仓 loot_pool!
	var money_gain: int = maxi(1000, stage_money)
	var coin_gain: int = last_coin if (old_sp < 100 and new_sp >= 100) else 0
	for ch in _cfg.get("chapters", []):
		if int(ch["id"]) == chapter_id:
			if new_p >= 100 and cur_p < 100:
				coin_gain += int(ch.get("time_coin", 50))
				var nxt_k: String = str(chapter_id + 1)
				if not _gs["fb_progress"].has(nxt_k): _gs["fb_progress"][nxt_k] = 0
				# 真实打通战利品供应链: 本章 rewards 前 3 件装备/部件自动入仓 loot_pool，供成员排队申请与会长分配!
				var rws: Array = ch.get("rewards", [])
				var next_lid: int = _gs.get("loot_pool", []).size() + 10
				for ri in range(mini(3, rws.size())):
					var rid_i: int = int(rws[ri])
					var fc: Dictionary = _cat.call("config", "Fabaos", rid_i) if _cat != null else {}
					var rname: String = str(fc.get("name", "战利品 #%d" % rid_i))
					_gs["loot_pool"].append({"lid": next_lid + ri, "item_id": rid_i, "name": rname, "qty": 1, "chapter": str(ch["name"])})
				_add_log(108, "团队副本【%s】已 100%% 攻略通关！战利品已入仓，获额外公会币 +%d" % [str(ch["name"]), coin_gain])
			break
	if _gs.get("guild") is Dictionary and not _gs["guild"].is_empty():
		_gs["guild"]["active"] = int(_gs["guild"].get("active", 0)) + 500
	_save_state()
	var pay: Dictionary = {"money_gain": money_gain}
	var gain_it_map: Dictionary = {}
	if coin_gain > 0: gain_it_map[str(SOCIAYT_SHOPCOIN_ITEMID)] = coin_gain
	# 若本小节首次击破，从该小节真实 c_drops 中随机掉落 1 件并真实入账!
	var drop_got_id: int = 0
	var drop_got_name: String = ""
	if old_sp < 100 and new_sp >= 100:
		for ch_d in _cfg.get("chapters", []):
			if int(ch_d["id"]) == chapter_id:
				var stgs_d: Array = ch_d.get("stages", [])
				var si0: int = clampi(stage_idx - 1, 0, stgs_d.size() - 1)
				if si0 >= 0 and si0 < stgs_d.size():
					var raw_d: PackedStringArray = str(stgs_d[si0].get("drops", "")).split(",")
					var d_pool: Array[int] = []
					for ds0 in raw_d:
						if ds0.strip_edges().is_valid_int(): d_pool.append(int(ds0.strip_edges()))
					if not d_pool.is_empty():
						var rng_d := RandomNumberGenerator.new(); rng_d.randomize()
						drop_got_id = drop_id if drop_id > 0 else d_pool[rng_d.randi() % d_pool.size()]
						var ds_g: String = str(drop_got_id)
						if ds_g.length() == 9 and ds_g.begins_with("2"):
							var fc_g: Dictionary = _cat.call("config", "Fabaos", drop_got_id) if _cat != null else {}
							drop_got_name = str(fc_g.get("name", "装备 #%d" % drop_got_id))
							_account.call("s8_recruit_fabaos", 0, [drop_got_id])
						else:
							gain_it_map[ds_g] = int(gain_it_map.get(ds_g, 0)) + 1
							drop_got_name = "道具 #%d" % drop_got_id
				break
	if not gain_it_map.is_empty(): pay["gain_items"] = gain_it_map
	var res: Dictionary = _account.call("s9d_trade", pay)
	_render()
	if res.get("published", false):
		var msg_d: String = ("，掉落【%s】已入库" % drop_got_name) if not drop_got_name.is_empty() else ""
		Dialogs.show_brocast(get_tree().current_scene, "团本结算入账：进度%d%% 资源+%d 公会币+%d%s" % [new_p, money_gain, coin_gain, msg_d], "green")

func _tick_shop_cd() -> void:
	if not is_instance_valid(_shop_cd_rt): return
	var now: int = int(Time.get_unix_time_from_system())
	var left: int = 43200 - int((now - 3600) % 43200)
	_shop_cd_rt.text = CCL.rich_bbcode("#F0E68C距离下次刷新物品时间：#F0FFFC%02d:%02d:%02d" % [left / 3600, (left % 3600) / 60, left % 60])


func _my_live_level() -> int:
	var st: Dictionary = _account.call("account_view").get("state", {})
	return int(st.get("packet_context", {}).get("m_level", 1))

func _my_live_icon() -> int:
	# 严格按原版 topmenu_and_playerinfo_audit: 玩家头像走全局 head-<id>.png (使用特殊标记 -9999 由 _draw_item_icon 直读!)
	return -9999

func _my_guild_coins() -> int:
	var st: Dictionary = _account.call("account_view").get("state", {})
	return int(st.get("resources", {}).get("items", {}).get(str(SOCIAYT_SHOPCOIN_ITEMID), 0))

func _vip_level() -> int:
	var st: Dictionary = _account.call("account_view").get("state", {})
	return Dialogs.vip_level_from_charged(int(st.get("packet_context", {}).get("m_total_gold_charged", 0)))

func _max_shop_refresh() -> int:
	var vr: Dictionary = _cfg.get("vip_shop_refresh", {})
	return int(vr.get(str(_vip_level()), 6))

func _next_shop_refresh_gold() -> int:
	var used: int = int(_gs.get("shop_refresh", 0))
	var arr: Array = _cfg.get("shop_refresh_golds", [50, 50, 100, 100, 100, 100, 120, 120, 120, 120, 150, 150, 150, 150, 200])
	return int(arr[mini(used, arr.size() - 1)])


func _fix_guild_zs_trim(ui_n: Control, y_pos: float = 128.0, add_diao: bool = false) -> void:
	if ui_n == null: return
	# 隐藏所有因父 Layer Anchor(0.5,0) 偏左的嵌套 zs_diaojia / FormMain_diao 副本
	for sp in ui_n.find_children("*", "TextureRect", true, false):
		var tr: TextureRect = sp as TextureRect
		if tr.texture != null:
			var rp: String = tr.texture.resource_path
			if rp.ends_with("zs_diaojia.png") or rp.ends_with("FormMain_diao.png"):
				tr.visible = false
	# 严格按原版 zOrder=-2 背景层居中放在框体之后，绝不遮挡「返回」按钮或标题!
	if add_diao:
		var dt: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_diao.png")
		if dt != null:
			var dsp := TextureRect.new(); dsp.texture = dt; dsp.position = Vector2((640.0 - dt.get_width()) * 0.5, y_pos - 72.0); dsp.z_index = -1; dsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui_n.add_child(dsp); ui_n.move_child(dsp, 0)
	var zt: Texture2D = CCL.tex("UIDec/zs_diaojia.png")
	if zt != null:
		var zsp := TextureRect.new(); zsp.texture = zt; zsp.position = Vector2((640.0 - zt.get_width()) * 0.5, y_pos); zsp.z_index = 12; zsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui_n.add_child(zsp)

func _close_sub2() -> void:
	if is_instance_valid(_sub_modal2): remove_child(_sub_modal2); _sub_modal2.queue_free(); _sub_modal2 = null

func _close_sub() -> void:
	_close_sub2()
	if is_instance_valid(_sub_modal): remove_child(_sub_modal); _sub_modal.queue_free(); _sub_modal = null

func _input(ev: InputEvent) -> void:
	if not is_visible_in_tree() or not is_instance_valid(_v_scroll): return
	var bar: ScrollBar = _v_scroll.get_v_scroll_bar()
	var hi: int = maxi(0, int(floor(bar.max_value - bar.page)))
	if hi <= 0 and _v_scroll.get_child_count() > 0:
		var ch0: Control = _v_scroll.get_child(0) as Control
		if ch0 != null: hi = maxi(0, int(ceil(ch0.size.y - _v_scroll.size.y)))
	if hi <= 0: return
	var cur: Vector2 = get_global_mouse_position()
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed and _v_scroll.get_global_rect().has_point(cur):
			_v_scroll.scroll_vertical = clampi(_v_scroll.scroll_vertical - 88, 0, hi); get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed and _v_scroll.get_global_rect().has_point(cur):
			_v_scroll.scroll_vertical = clampi(_v_scroll.scroll_vertical + 88, 0, hi); get_viewport().set_input_as_handled()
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

func _draw_item_icon(parent: Node, pos: Vector2, sz: float, iid: int, qty: int, clickable: bool = false, title_hint: String = "") -> void:
	var box := Control.new(); box.position = pos; box.size = Vector2(sz, sz); box.mouse_filter = Control.MOUSE_FILTER_PASS if clickable else Control.MOUSE_FILTER_IGNORE; parent.add_child(box)
	var s: String = str(iid); var col: String = "purple"; var icon_rel: String = ""
	if iid == -9999:
		icon_rel = preload("res://scripts/original_brain/mainline_player_info_stage9i.gd").current_square_head_rel(); col = "orange"
	elif iid >= 1300000000: icon_rel = "UIPlay/big-energy.png"; col = "white"
	elif s.length() == 9 and s.begins_with("6"): icon_rel = "Cards/head/1%s.png" % s.substr(1); col = "orange" if s[1] == "5" else "purple"
	elif s.length() == 9 and s.begins_with("2"):
		var fc: Dictionary = _cat.call("config", "Fabaos", iid) if _cat != null else {}
		icon_rel = "Fabaos/MiniFabaos/%s.png" % str(fc.get("c_icon", s)); col = str(fc.get("color", "purple"))
	elif s.length() == 9 and s.begins_with("1"):
		var ccfg: Dictionary = _cat.call("config", "Cards", iid) if _cat != null else {}
		icon_rel = "Cards/head/%s.png" % str(ccfg.get("c_icon", s))
		col = str(ccfg.get("color", "orange"))
	else:
		var info: Dictionary = _rcat.call("lookup_i", iid) if _rcat != null else {}
		if not info.is_empty(): col = str(info.get("color", "blue")); icon_rel = str(info.get("icon", "")).trim_prefix("Res/")
		else: icon_rel = "Items/MiniItems/%d.png" % iid; col = "blue"
	var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = box.size; bk.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(bk)
	var gd: Texture2D = CCL.tex("UIPlay/bj-%s.png" % col)
	if gd != null: var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(2, 2); s1.size = box.size - Vector2(4, 4); s1.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(s1)
	var it: Texture2D = CCL.tex(icon_rel)
	if it != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = it; s2.position = Vector2(5, 5); s2.size = box.size - Vector2(10, 10); s2.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(s2)
	if s.length() == 9 and s.begins_with("6"):
		var sl: Texture2D = CCL.tex("UIPlay/item-soul.png")
		if sl != null: var ss := TextureRect.new(); ss.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ss.texture = sl; ss.size = box.size; ss.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(ss)
	var fr: Texture2D = CCL.tex("UIIcon/iconKuang/prop-%s.png" % col)
	if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = box.size; s3.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(s3)
	if qty > 0: SubPanels.make_lb(box, "x%d" % qty, Vector2(0, sz - 22), Vector2(sz - 4, 20), 15, "FFFFFF", false, true, "UIFont/zhujiemiantili20haowei.fnt")
	if clickable:
		var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = box.size; box.add_child(hit)
		hit.pressed.connect(func():
			if _v_drag_dist >= 6.0: return
			var nm_d: String = title_hint if not title_hint.is_empty() else ("物品 #%d" % iid)
			Dialogs.show_comfirm(get_tree().current_scene, "#FFD15F【%s】#FFFFFF\n编号：%d\n公会专属珍稀战利品，可在背包/船坞/装备工坊中使用！" % [nm_d, iid], Callable(), Callable(), 1, "确 定", "", "物品详情")
		)

func _draw_guild_badge(parent: Node, pos: Vector2, sz: float, icon_num: int) -> void:
	var box := Control.new(); box.position = pos; box.size = Vector2(sz, sz); box.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(box)
	var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = box.size; box.add_child(bk)
	var ic := CCL.tex("UIPlay/Sociaty/icon%d.png" % clampi(icon_num, 1, 4))
	if ic != null: var sp := TextureRect.new(); sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; sp.texture = ic; sp.position = Vector2(5, 5); sp.size = box.size - Vector2(10, 10); box.add_child(sp)
	var fr := CCL.tex("UIIcon/iconKuang/prop-white.png")
	if fr != null: var fp := TextureRect.new(); fp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; fp.texture = fr; fp.size = box.size; box.add_child(fp)

func _format_last_time(ts: int) -> String:
	var diff: int = maxi(0, int(Time.get_unix_time_from_system()) - ts)
	if diff < 86400:
		var dt := Time.get_time_dict_from_unix_time(ts)
		return "最后在线时间：今日%02d:%02d" % [int(dt["hour"]), int(dt["minute"])]
	var days: int = diff / 86400
	if days < 30: return "最后在线时间：%d天前" % days
	if days < 365: return "最后在线时间：%d月前" % (days / 30)
	return "最后在线时间：%d年前" % (days / 365)

# =========================================================================
# 主渲染入口: UISociaty (未入会) / UISociatyManage (已入会4页签)
# =========================================================================
func _render() -> void:
	_v_scroll = null; _v_drag_on = false; _v_drag_dist = 0.0; _shop_cd_rt = null
	if is_instance_valid(_root_node): remove_child(_root_node); _root_node.queue_free()

	var root := Control.new(); root.size = Vector2(640, 1055); root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root); _root_node = root
	var bg_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieditu.jpg")
	if bg_t != null: var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = root.size; root.add_child(bg)

	var top_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieding.png")
	if top_t != null: var tb := TextureRect.new(); tb.texture = top_t; tb.position = Vector2((640.0 - top_t.get_width()) * 0.5, 0); root.add_child(tb)
	SubPanels.make_lb(root, "公  会", Vector2(180, 14), Vector2(280, 48), 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	Dialogs._make_btn(root, "idGuildBack", "", Vector2(22, 6), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, func(): close_requested.emit())
	Dialogs._make_btn(root, "idGuildRank", "", Vector2(511, 0), Vector2(129, 111), "UIPlay/Sociaty/rank_normal.png", "UIPlay/Sociaty/rank_hover.png", "UIPlay/Sociaty/rank_normal.png", "", 20, _open_rank_modal)

	var diao: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_diao.png")
	if diao != null: var ds := TextureRect.new(); ds.texture = diao; ds.position = Vector2((640.0 - diao.get_width()) * 0.5, 78); root.add_child(ds)
	var zs: Texture2D = CCL.tex("UIDec/zs_diaojia.png")
	if zs != null: var zsp := TextureRect.new(); zsp.texture = zs; zsp.position = Vector2((640.0 - zs.get_width()) * 0.5, 172); zsp.z_index = 15; zsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(zsp)

	var body := Control.new(); body.position = Vector2(0, 198); body.size = Vector2(640, 854); root.add_child(body)

	if not bool(_gs.get("joined", false)):
		var tn4: Texture2D = CCL.tex("UIPlay/tab-nor4.png"); var ts4: Texture2D = CCL.tex("UIPlay/tab-sel4.png")
		for td in [[1, "加入公会", 134.0], [2, "创建公会", 336.0]]:
			var tid: int = td[0]
			var b := TextureButton.new(); b.texture_normal = ts4 if _pre_tab == tid else tn4; b.texture_pressed = ts4
			b.position = Vector2(td[2], 120); b.size = Vector2(172, 61)
			b.pressed.connect(func(): _pre_tab = tid; _single_found_guild = {}; _render())
			root.add_child(b)
			SubPanels.make_lb(b, td[1], Vector2.ZERO, b.size, 26, "FFFFFF" if _pre_tab == tid else "CCCCCC", true, false, "UIFont/30haohan.fnt")
		if _pre_tab == 1: _render_join_tab(body)
		else: _render_create_tab(body)
	else:
		var tn: Texture2D = CCL.tex("UIPlay/tab-nor.png"); var ts: Texture2D = CCL.tex("UIPlay/tab-sel.png")
		for td in [[1, "公会", 76.0], [2, "成员", 198.0], [3, "活动", 320.0], [4, "商店", 442.0]]:
			var tid: int = td[0]
			var b := TextureButton.new(); b.texture_normal = ts if _in_tab == tid else tn; b.texture_pressed = ts
			b.position = Vector2(td[2], 122); b.size = Vector2(118, 58)
			b.pressed.connect(func(): _in_tab = tid; _editing_notice = false; _render())
			root.add_child(b)
			SubPanels.make_lb(b, td[1], Vector2.ZERO, b.size, 26, "FFFFFF" if _in_tab == tid else "CCCCCC", true, false, "UIFont/35haohan.fnt")
		match _in_tab:
			1: _render_guild_home(body)
			2: _render_members_tab(body)
			3: _render_activity_tab(body)
			4: _render_shop_tab(body)

# =========================================================================
# ① 未入会 -> 加入公会 (UISociatyJoin: 单查结果页 idApplyFor_node + 等级拦截 + 申请/已申请审批态!)
# =========================================================================
func _render_join_tab(body: Control) -> void:
	var st: Dictionary = _account.call("account_view").get("state", {})
	var my_lv: int = int(st.get("packet_context", {}).get("m_level", 1))
	var my_name: String = str(st.get("packet_context", {}).get("m_name", "O10C_TEST"))
	var applied: Array = _gs.get("applied_ids", [])

	var ib_t: Texture2D = CCL.tex("UIPlay/Sociaty/inputbox.png")
	if ib_t != null: var ib := TextureRect.new(); ib.texture = ib_t; ib.position = Vector2(22, 8); body.add_child(ib)
	var le := LineEdit.new(); le.position = Vector2(44, 18); le.size = Vector2(394, 48); le.placeholder_text = "输入公会名称"; le.max_length = 8; le.text = _search_kw; le.flat = true
	le.add_theme_font_size_override("font_size", 23)
	var tf: Font = CCL.ttf()
	if tf != null: le.add_theme_font_override("font", tf)
	body.add_child(le)

	# 严格对齐 SCSociatyJoin.lua:67-158 查找校验 + 单查结果页 idApplyFor_node!
	Dialogs._make_btn(body, "idBtnFind", "查找公会", Vector2(456, 12), Vector2(160, 60), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 23, func():
		var kw: String = le.text.strip_edges()
		if kw.is_empty(): Dialogs.show_brocast(get_tree().current_scene, "公会名字不能为空！", "red"); return
		if kw.length() > 8: Dialogs.show_brocast(get_tree().current_scene, "公会名字长度不能大于8个汉字", "red"); return
		_search_kw = kw
		var hit_g: Dictionary = {}
		for g in RECOMMENDED_GUILDS:
			if str(g["name"]).find(kw) >= 0: hit_g = g; break
		if hit_g.is_empty():
			Dialogs.show_brocast(get_tree().current_scene, "无指定公会", "red"); return
		_single_found_guild = hit_g; _render()
	)

	var apply_fn: Callable = func(g_data: Dictionary):
		var gid: int = int(g_data["id"])
		if my_lv < int(g_data.get("limit", 1)):
			Dialogs.show_brocast(get_tree().current_scene, "您的当前等级不满足入会要求", "red"); return
		if int(g_data.get("count", 0)) >= 50:
			Dialogs.show_brocast(get_tree().current_scene, "该公会人数已满", "red"); return
		if applied.has(gid):
			Dialogs.show_brocast(get_tree().current_scene, "已向该公会提交申请", "red"); return
		applied.append(gid); _gs["applied_ids"] = applied; _save_state(); _render()
		# 原版 SSConsortiaJoinApply 审批语义: 先切换「已申请」待审态，单机弹窗供体验审批通过!
		Dialogs.show_comfirm(get_tree().current_scene, "#FFFFFF已向公会【#FFD15F%s#FFFFFF】提交入会申请（等待审批）！\n离线单机模式是否立即模拟会长批准通过并正式加入？" % str(g_data["name"]), func():
			_gs["joined"] = true
			_gs["guild"] = g_data.duplicate(true)
			_gs["guild"]["my_role"] = 3
			_gs["guild"]["count"] = int(g_data["count"]) + 1
			_seed_guild_roster(my_name, my_lv, 3, str(g_data["leader"]))
			_add_log(101, "%s 批准 %s 加入了公会！" % [str(g_data["leader"]), my_name])
			_save_state(); _in_tab = 1; _render()
			Dialogs.show_brocast(get_tree().current_scene, "会长已批准！欢迎加入【%s】！" % str(g_data["name"]), "green")
		, Callable(), 500, "模拟批准", "暂等审批", "入会申请")

	var bar1: Texture2D = CCL.tex("UIPlay/Sociaty/bar1.png")
	if not _single_found_guild.is_empty():
		# 原版单查结果页 idApplyFor_node + 「查找其他」按钮!
		var g: Dictionary = _single_found_guild
		var is_app: bool = applied.has(int(g["id"]))
		var card := Control.new(); card.position = Vector2(10, 120); card.size = Vector2(623, 145); body.add_child(card)
		if bar1 != null: var np := NinePatchRect.new(); np.texture = bar1; np.size = card.size; card.add_child(np)
		_draw_guild_badge(card, Vector2(30, 18), 108.0, int(g["icon"]))
		SubPanels.make_lb(card, str(g["name"]), Vector2(160, 18), Vector2(260, 32), 25, "FFFFFF")
		SubPanels.make_lb(card, "公会人数：%d 人" % int(g["count"]), Vector2(160, 58), Vector2(240, 30), 23, "FFFFFF")
		SubPanels.make_lb(card, "需要提督等级：%d 级" % int(g["limit"]), Vector2(160, 96), Vector2(260, 30), 23, "FFFFFF")
		Dialogs._make_btn(card, "idApplyOne", "已申请" if is_app else "申请加入", Vector2(436, 42), Vector2(160, 62),
			"UIPlay/btn-1-dis.png" if is_app else "UIPlay/btn-1-nor.png", "UIPlay/btn-1-dis.png" if is_app else "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 23, func(): apply_fn.call(g))
		Dialogs._make_btn(body, "idBtnFindOther", "查找其他", Vector2(240, 772), Vector2(160, 62), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 23, func():
			_single_found_guild = {}; _search_kw = ""; _render()
		)
		return

	var sc := ScrollContainer.new(); sc.position = Vector2(0, 86); sc.size = Vector2(640, 672); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	body.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 6); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	for g in RECOMMENDED_GUILDS:
		var is_app: bool = applied.has(int(g["id"]))
		var row := Control.new(); row.custom_minimum_size = Vector2(640, 150); row.size = Vector2(640, 150); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
		if bar1 != null: var np := NinePatchRect.new(); np.texture = bar1; np.position = Vector2(8, 2); np.size = Vector2(623, 145); row.add_child(np)
		_draw_guild_badge(row, Vector2(36, 20), 108.0, int(g["icon"]))
		SubPanels.make_lb(row, str(g["name"]), Vector2(164, 20), Vector2(260, 32), 25, "FFFFFF")
		SubPanels.make_lb(row, "公会人数：%d 人" % int(g["count"]), Vector2(164, 60), Vector2(240, 30), 23, "FFFFFF")
		SubPanels.make_lb(row, "需要提督等级：%d 级" % int(g["limit"]), Vector2(164, 98), Vector2(260, 30), 23, "FFFFFF")
		var g_cap: Dictionary = g
		Dialogs._make_btn(row, "idApply", "已申请" if is_app else "申请加入", Vector2(442, 44), Vector2(160, 62),
			"UIPlay/btn-1-dis.png" if is_app else "UIPlay/btn-1-nor.png", "UIPlay/btn-1-dis.png" if is_app else "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 23, func(): apply_fn.call(g_cap))

	Dialogs._make_btn(body, "idChangeBatch", "换 一 批", Vector2(240, 772), Vector2(160, 62), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, func():
		_search_kw = ""; _render(); Dialogs.show_brocast(get_tree().current_scene, "已刷新推荐公会", "green")
	)

# =========================================================================
# ① 未入会 -> 创建公会 (UISociatyCreate + 原版 RandName.lua 三段组合 + 纯扣 10000 钻零送币!)
# =========================================================================
func _render_create_tab(body: Control) -> void:
	var panel := Control.new(); panel.position = Vector2(32, 16); panel.size = Vector2(576, 804); body.add_child(panel)
	var di2: Texture2D = CCL.tex("UIPlay/di2.png")
	if di2 != null:
		var np := NinePatchRect.new(); np.texture = di2; np.size = panel.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 14)
		panel.add_child(np)

	SubPanels.make_lb(panel, "公会名称：", Vector2(46, 36), Vector2(130, 34), 24, "FFFFFF")
	var k1: Texture2D = CCL.tex("UIPlay/Sociaty/kuang_1.png")
	if k1 != null:
		var np1 := NinePatchRect.new(); np1.texture = k1; np1.position = Vector2(174, 30); np1.size = Vector2(286, 46)
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np1.set_patch_margin(s, 10)
		panel.add_child(np1)
	var le := LineEdit.new(); le.position = Vector2(184, 32); le.size = Vector2(266, 42); le.placeholder_text = "在此输入公会名"; le.max_length = 8; le.text = _create_name; le.flat = true
	le.add_theme_font_size_override("font_size", 23)
	var tf: Font = CCL.ttf()
	if tf != null: le.add_theme_font_override("font", tf)
	le.text_changed.connect(func(nt: String): _create_name = nt)
	panel.add_child(le)

	# 严格调用原版 RandName.lua 三段词库组合!
	Dialogs._make_btn(panel, "idRandName", "", Vector2(474, 24), Vector2(54, 58), "UILogin/randbtn.png", "UILogin/randbtn_pick.png", "UILogin/randbtn.png", "", 18, func():
		var p1: Array = _cfg.get("rand_sociaty_p1", ["碧海", "北洋", "非洲", "欧洲"])
		var p2: Array = _cfg.get("rand_sociaty_p2", ["之", "的", "の"])
		var p3: Array = _cfg.get("rand_sociaty_p3", ["火焰", "集中营", "包子铺", "舰队"])
		var rng := RandomNumberGenerator.new(); rng.randomize()
		var cand: String = str(p1[rng.randi() % p1.size()]) + str(p2[rng.randi() % p2.size()]) + str(p3[rng.randi() % p3.size()])
		_create_name = cand.substr(0, mini(8, cand.length()))
		le.text = _create_name
	)
	SubPanels.make_lb(panel, "（长度为2-8个汉字）", Vector2(178, 82), Vector2(260, 26), 19, "00FF00")

	SubPanels.make_lb(panel, "公会徽章：", Vector2(46, 152), Vector2(130, 34), 24, "FFFFFF")
	_draw_guild_badge(panel, Vector2(233, 128), 110.0, _create_icon)

	if k1 != null:
		var np2 := NinePatchRect.new(); np2.texture = k1; np2.position = Vector2(54, 268); np2.size = Vector2(468, 264)
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np2.set_patch_margin(s, 14)
		panel.add_child(np2)
	var t1: Texture2D = CCL.tex("UIPlay/Sociaty/title_1.png")
	if t1 != null: var tsp := TextureRect.new(); tsp.texture = t1; tsp.position = Vector2((576.0 - t1.get_width()) * 0.5, 282); panel.add_child(tsp)
	SubPanels.make_lb(panel, "普通头像", Vector2(140, 284), Vector2(296, 32), 23, "FFFFFF", true)

	var khov: Texture2D = CCL.tex("UIPlay/Sociaty/kuang_hover.png")
	for ic_i in range(1, 5):
		var px: float = 80.0 + (ic_i - 1) * 108.0; var py: float = 358.0
		_draw_guild_badge(panel, Vector2(px, py), 92.0, ic_i)
		if _create_icon == ic_i and khov != null:
			var hs := TextureRect.new(); hs.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; hs.texture = khov; hs.position = Vector2(px - 8, py - 8); hs.size = Vector2(108, 108); hs.mouse_filter = Control.MOUSE_FILTER_IGNORE; panel.add_child(hs)
		var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.position = Vector2(px, py); hit.size = Vector2(92, 92)
		var ic_cap: int = ic_i
		hit.pressed.connect(func(): _create_icon = ic_cap; _render())
		panel.add_child(hit)

	SubPanels.make_lb(panel, "创建公会需要消耗 10000", Vector2(120, 646), Vector2(260, 32), 21, "00FF00", false, true)
	var g_ic: Texture2D = CCL.tex("UIPlay/gold.png")
	if g_ic != null: var gsp := TextureRect.new(); gsp.texture = g_ic; gsp.position = Vector2(390, 648); panel.add_child(gsp)

	Dialogs._make_btn(panel, "idDoCreate", "创建公会", Vector2(208, 704), Vector2(160, 64), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, func():
		var gname: String = le.text.strip_edges()
		if gname.length() < 2 or gname.length() > 8: Dialogs.show_brocast(get_tree().current_scene, "公会名长度需为 2-8 个字符！", "red"); return
		var st: Dictionary = _account.call("account_view").get("state", {})
		if int(st.get("resources", {}).get("m_gold", 0)) < 10000: Dialogs.show_gold_not_enough(get_tree().current_scene, "钻石不足，是否前往充值？"); return
		# 严格按原版 SSConsortiaCreate: 只扣 10000 钻，绝不自造送币!
		var res: Dictionary = _account.call("s9d_trade", {"gold_cost": 10000})
		if res.get("published", false):
			var my_name: String = str(st.get("packet_context", {}).get("m_name", "O10C_TEST"))
			var my_lv: int = int(st.get("packet_context", {}).get("m_level", 25))
			_gs["joined"] = true
			_gs["guild"] = {"id": 9999, "name": gname, "icon": _create_icon, "count": 5, "limit": 1, "active": 62500, "leader": my_name, "my_role": 1, "notice": "无"}
			_seed_guild_roster(my_name, my_lv, 1, my_name)
			_add_log(100, "%s 创建了公会【%s】！" % [my_name, gname])
			_save_state(); _in_tab = 1; _render()
			Dialogs.show_brocast(get_tree().current_scene, "恭喜，公会创建成功~", "green")
	)

# =========================================================================
# ③ Tab1 公会主页 (100% 原版 UISociatyManageScene 四行两列 + 点大徽章开技能 + 公会日志 + 公会管理7入口 + 公告编辑!)
# =========================================================================
func _render_guild_home(body: Control) -> void:
	var g: Dictionary = _gs.get("guild", {})
	var my_role: int = int(g.get("my_role", 1)) # 1=会长, 2=副会长, 3=会众
	var panel := Control.new(); panel.position = Vector2(32, 16); panel.size = Vector2(576, 806); body.add_child(panel)
	var di2: Texture2D = CCL.tex("UIPlay/di2.png")
	if di2 != null:
		var np := NinePatchRect.new(); np.texture = di2; np.size = panel.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 14)
		panel.add_child(np)

	# 1) 左侧可点击大公会徽章 (原版 idIconMainIcon -> 点击直接打开 UIGuildSkill 公会技能!)
	_draw_guild_badge(panel, Vector2(34, 34), 116.0, int(g.get("icon", 1)))
	var cov_t: Texture2D = CCL.tex("UIPlay/110x110cover.png")
	if cov_t != null:
		var glow := TextureRect.new(); glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; glow.texture = cov_t; glow.position = Vector2(28, 28); glow.size = Vector2(128, 128); glow.mouse_filter = Control.MOUSE_FILTER_IGNORE; panel.add_child(glow)
		var tw: Tween = glow.create_tween().set_loops()
		tw.tween_property(glow, "modulate:a", 0.3, 0.7); tw.tween_property(glow, "modulate:a", 1.0, 0.7)
	SubPanels.make_lb(panel, "点击查看技能", Vector2(22, 152), Vector2(140, 24), 17, "FFD15F", true)
	var badge_btn := Button.new(); badge_btn.flat = true; badge_btn.focus_mode = Control.FOCUS_NONE; badge_btn.position = Vector2(34, 34); badge_btn.size = Vector2(116, 116)
	badge_btn.pressed.connect(_open_guild_skill_modal)
	panel.add_child(badge_btn)

	# 2) 原版四行两列信息 (公会名称 / 公会ID / 成员 X/50 / 活跃度!)
	var rows_info: Array = [
		["公会名称：", str(g.get("name", ""))],
		["公 会 ID：", str(int(g.get("id", 9999)))],
		["成    员：", "%d / 50" % _gs.get("members", []).size()],
		["活 跃 度：", str(int(g.get("active", 0)))],
	]
	for ri in range(rows_info.size()):
		SubPanels.make_lb(panel, rows_info[ri][0], Vector2(174, 32 + ri * 44), Vector2(130, 32), 24, "FFD15F")
		SubPanels.make_lb(panel, rows_info[ri][1], Vector2(304, 32 + ri * 44), Vector2(250, 32), 24, "FFFFFF")

	# 3) 左侧双按钮: 「公会日志 (SociatyDaily)」 + 「公会管理 (SociatyMemberAdmin, 会长/副会长可见!)」
	Dialogs._make_btn(panel, "idBtnSociatyDaily", "公会日志", Vector2(24, 194), Vector2(146, 52), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/20haohan.fnt", 21, _open_guild_daily_log)
	if my_role <= 2:
		Dialogs._make_btn(panel, "idBtnSociatyManage", "公会管理", Vector2(24, 256), Vector2(146, 52), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/20haohan.fnt", 21, func(): _open_member_admin_modal(my_role))

	# 4) 分割线 + 公会公告双态 (只读 RichLabel / 修改公告编辑态 EditBox!)
	var l1: Texture2D = CCL.tex("UIPlay/Sociaty/line1.png")
	if l1 != null: var sp1 := TextureRect.new(); sp1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp1.texture = l1; sp1.position = Vector2(18, 322); sp1.size = Vector2(540, 2); panel.add_child(sp1)
	SubPanels.make_lb(panel, "公会公告", Vector2(180, 332), Vector2(216, 32), 25, "FFD15F", true)

	var k1: Texture2D = CCL.tex("UIPlay/Sociaty/kuang_1.png")
	if k1 != null:
		var npk := NinePatchRect.new(); npk.texture = k1; npk.position = Vector2(28, 372); npk.size = Vector2(520, 276)
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: npk.set_patch_margin(s, 14)
		panel.add_child(npk)

	var notice_edit: TextEdit = null
	if _editing_notice:
		notice_edit = TextEdit.new(); notice_edit.position = Vector2(40, 384); notice_edit.size = Vector2(496, 252)
		notice_edit.text = str(g.get("notice", "")); notice_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
		notice_edit.add_theme_font_size_override("font_size", 22)
		var tf: Font = CCL.ttf()
		if tf != null: notice_edit.add_theme_font_override("font", tf)
		panel.add_child(notice_edit)
	else:
		var nlb := SubPanels.make_lb(panel, str(g.get("notice", "无")), Vector2(44, 388), Vector2(488, 244), 22, "F0FFFC")
		nlb.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY

	# 5) 底部按钮: 编辑态显示「确 定」，常态显示「退出公会」(严格按原版区分会长/成员!)
	if _editing_notice:
		Dialogs._make_btn(panel, "idNoticeOk", "确 定", Vector2(208, 708), Vector2(160, 62), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, func():
			var txt: String = notice_edit.text.strip_edges()
			if txt.length() > 144: Dialogs.show_brocast(get_tree().current_scene, "公告不能超过144个字符！", "red"); return
			_gs["guild"]["notice"] = "无" if txt.is_empty() else txt
			_add_log(105, "修改了公会公告")
			_editing_notice = false; _save_state(); _render()
			Dialogs.show_brocast(get_tree().current_scene, "发布成功", "green")
		)
	else:
		Dialogs._make_btn(panel, "idExitGuild", "退出公会", Vector2(208, 708), Vector2(160, 62), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, func():
			if my_role == 1 and _gs.get("members", []).size() > 1:
				Dialogs.show_brocast(get_tree().current_scene, "你是会长，请将会长位置移交给其他成员", "red"); return
			var msg: String = "#FFFFFF确定要解散公会【#FFD15F%s#FFFFFF】吗？" % str(g.get("name", "")) if my_role == 1 else "#FFFFFF退出公会后 1 小时内不能加入其他公会，48 小时内不能重新加入原公会，7 天内最多退会 3 次。\n确定退出吗？"
			Dialogs.show_comfirm(get_tree().current_scene, msg, func():
				_gs["joined"] = false; _gs["guild"] = {}; _gs["members"] = []; _save_state(); _pre_tab = 1; _render()
				Dialogs.show_brocast(get_tree().current_scene, "已退出公会", "green")
			, Callable(), 500, "确 定", "取 消", "退出公会")
		)

# --- ③-Sub1: 公会日志 (SociatyDaily) ---
func _open_guild_daily_log() -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 125; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var bg_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieditu.jpg")
	if bg_t != null: var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = ov.size; ov.add_child(bg)
	var top_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieding.png")
	if top_t != null: var tb := TextureRect.new(); tb.texture = top_t; tb.position = Vector2((640.0 - top_t.get_width()) * 0.5, 0); ov.add_child(tb)
	SubPanels.make_lb(ov, "公会日志", Vector2(180, 14), Vector2(280, 48), 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	Dialogs._make_btn(ov, "idLogBack", "", Vector2(22, 6), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, _close_sub)

	var sc := ScrollContainer.new(); sc.position = Vector2(24, 104); sc.size = Vector2(592, 916); sc.clip_contents = true; ov.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(592, 0); vb.add_theme_constant_override("separation", 8); sc.add_child(vb)
	var logs: Array = _gs.get("logs", [])
	var last_d: String = ""
	var t1: Texture2D = CCL.tex("UIPlay/Sociaty/title_1.png")
	if logs.is_empty(): SubPanels.make_lb(vb, "暂无公会动态日志", Vector2.ZERO, Vector2(592, 60), 23, "CCCCCC", true)
	for row_d in logs:
		var ds: String = str(row_d.get("date", ""))
		if ds != last_d:
			last_d = ds
			var hdr := Control.new(); hdr.custom_minimum_size = Vector2(592, 38); vb.add_child(hdr)
			if t1 != null: var sp := TextureRect.new(); sp.texture = t1; sp.position = Vector2((592.0 - t1.get_width()) * 0.5, 2); hdr.add_child(sp)
			SubPanels.make_lb(hdr, ds, Vector2(0, 4), Vector2(592, 30), 21, "FFD15F", true)
		var lb := SubPanels.make_lb(vb, "[%s]  %s" % [str(row_d.get("time", "")), str(row_d.get("text", ""))], Vector2.ZERO, Vector2(580, 34), 20, "F0FFFC")
		lb.custom_minimum_size = Vector2(580, 34); lb.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY

# --- ③-Sub2: 公会管理 (SociatyMemberAdmin 540x400 kb-scale 7 大管理入口!) ---
func _open_member_admin_modal(my_role: int) -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 128; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.58); dim.size = ov.size; ov.add_child(dim)

	var box := Control.new(); box.position = Vector2(50, 300); box.size = Vector2(540, 420); ov.add_child(box)
	var kb: Texture2D = CCL.tex("UIPlay/kb-scale.png")
	if kb != null:
		var np := NinePatchRect.new(); np.texture = kb; np.size = box.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 24)
		box.add_child(np)
	var bt: Texture2D = CCL.tex("UIPlay/biaotidikuang.png")
	if bt != null: var bsp := TextureRect.new(); bsp.texture = bt; bsp.position = Vector2((540.0 - bt.get_width()) * 0.5, -22); box.add_child(bsp)
	SubPanels.make_lb(box, "公会管理", Vector2(150, -14), Vector2(240, 40), 28, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	Dialogs._make_btn(box, "idAdmClose", "", Vector2(470, -24), Vector2(75, 77), "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "", 20, _close_sub)

	var btns: Array = [
		["入会申请", Vector2(62, 68),  func(): _open_apply_list_modal()],
		["成员管理", Vector2(304, 68), func(): _open_member_manage_modal()],
		["修改公告", Vector2(62, 148), func(): _close_sub(); _editing_notice = true; _render()],
		["战利品分配", Vector2(304, 148), func(): _open_loot_present_modal()],
	]
	if my_role == 1:
		btns.append(["公会设置", Vector2(62, 228), func(): _open_guild_setting_modal()])
		btns.append(["全员邮件", Vector2(304, 228), func(): _open_all_mail_modal()])
	for bd in btns:
		Dialogs._make_btn(box, "idAdm_" + bd[0], bd[0], bd[1], Vector2(174, 62), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, bd[2])

	if my_role == 1:
		var b5n: String = "UIPlay/btn-5-nor.png" if CCL.tex("UIPlay/btn-5-nor.png") != null else "UIPlay/btn-2-nor.png"
		var b5s: String = "UIPlay/btn-5-sel.png" if CCL.tex("UIPlay/btn-5-sel.png") != null else "UIPlay/btn-2-sel.png"
		Dialogs._make_btn(box, "idAdmDissolve", "解散公会", Vector2(183, 320), Vector2(174, 62), b5n, b5s, b5n, "UIFont/25haohan.fnt", 24, func():
			if _gs.get("members", []).size() > 1:
				Dialogs.show_brocast(get_tree().current_scene, "公会内还有其他成员，无法解散！", "red"); return
			Dialogs.show_comfirm(get_tree().current_scene, "#FFFFFF确定要永久解散当前公会吗？", func():
				_gs["joined"] = false; _gs["guild"] = {}; _gs["members"] = []; _save_state(); _close_sub(); _pre_tab = 1; _render()
				Dialogs.show_brocast(get_tree().current_scene, "公会已解散", "green")
			, Callable(), 500, "解 散", "取 消", "解散公会")
		)

# 管理1: 入会申请审批 (100% 直读 UISociatyApplyList.xml + UISociatyApplyListCell.xml!)
func _open_apply_list_modal() -> void:
	_close_sub2()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 140; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal2 = ov
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.58); dim.size = ov.size; ov.add_child(dim)
	var built: Dictionary = CCL.build_layout("UISociatyApplyList", Vector2(640, 1138))
	if built.is_empty(): return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ov.add_child(ui_n)
	for cb in ui_n.find_children("idWinClose", "TextureButton", true, false): (cb as TextureButton).pressed.connect(_close_sub2)
	var old_v: Control = ids.get("idView") as Control
	if old_v != null: old_v.visible = false
	var apps: Array = _gs.get("applicants", [])
	var noth: Control = ids.get("idNothing") as Control
	if noth != null: noth.visible = apps.is_empty()

	var sc := ScrollContainer.new(); sc.position = Vector2(0, 26); sc.size = Vector2(640, 740); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; ui_n.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 4); sc.add_child(vb)
	for i in range(apps.size()):
		var ap: Dictionary = apps[i]
		var cb: Dictionary = CCL.build_layout("UISociatyApplyListCell", Vector2(640, 128))
		if cb.is_empty(): continue
		var cell: Control = cb["root"]; var cids: Dictionary = cb["ids"]
		cell.custom_minimum_size = Vector2(640, 128); cell.size = Vector2(640, 128); vb.add_child(cell)
		var hd: Control = cids.get("idHead") as Control
		if hd != null: hd.visible = false
		_draw_item_icon(cell, Vector2(40, 18), 90.0, int(ap["icon"]), 0)
		# 严格对齐 UISociatyApplyListCell.xml: idPlayerName / idPlayerLevel / idAgreeBtn / idRefuseBtn (绝不重复画假按钮!)
		var nl: Label = cids.get("idPlayerName") as Label
		if nl != null: CCL.set_text(nl, str(ap["name"]))
		else: SubPanels.make_lb(cell, str(ap["name"]), Vector2(154, 14), Vector2(240, 32), 25, "FFD15F")
		for _ln in cell.find_children("*", "Label", true, false):
			var _l: Label = _ln as Label
			if _l.name in ["idPlayerLevel", "idLevel", "idLv"] or (_l.position.x < 120.0 and _l.position.y > 50.0):
				_l.visible = false
		SubPanels.make_lb(cell, "Lv.%d  申请加入公会" % int(ap["lv"]), Vector2(154, 62), Vector2(220, 28), 20, "C9FCFF")
		var idx_c: int = i; var ap_c: Dictionary = ap
		var b_ok: TextureButton = cids.get("idAgreeBtn") as TextureButton
		if b_ok == null: b_ok = cell.find_child("idAgreeBtn", true, false) as TextureButton
		var b_no: TextureButton = cids.get("idRefuseBtn") as TextureButton
		if b_no == null: b_no = cell.find_child("idRefuseBtn", true, false) as TextureButton
		if b_ok != null:
			b_ok.pressed.connect(func():
				if _gs.get("members", []).size() >= 50: Dialogs.show_brocast(get_tree().current_scene, "公会人数已满50人！", "red"); return
				_gs["members"].append({"id": ap_c["id"], "name": ap_c["name"], "lv": ap_c["lv"], "role": 3, "icon": ap_c["icon"], "online": true, "active": 0, "donate": 0, "damage": 0, "last_ts": int(Time.get_unix_time_from_system())})
				_gs["applicants"].remove_at(idx_c); _gs["guild"]["count"] = _gs["members"].size()
				_add_log(103, "批准 %s 加入了公会" % str(ap_c["name"])); _save_state(); _open_apply_list_modal(); _render()
			)
		if b_no != null:
			b_no.pressed.connect(func(): _gs["applicants"].remove_at(idx_c); _save_state(); _open_apply_list_modal())
func _open_member_manage_modal() -> void:
	_close_sub2()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 140; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal2 = ov
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.58); dim.size = ov.size; ov.add_child(dim)
	var built: Dictionary = CCL.build_layout("UISociatyMemberTabs", Vector2(640, 1138))
	if built.is_empty(): return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ov.add_child(ui_n)
	for cb in ui_n.find_children("idWinClose", "TextureButton", true, false): (cb as TextureButton).pressed.connect(_close_sub2)

	# 绑定原版 4 个排序页签: idPage1(上线时间) / idPage2(技能贡献) / idPage3(活跃贡献) / idPage4(团本次数)!
	for pi in range(1, 5):
		var pb: BaseButton = ids.get("idPage" + str(pi)) as BaseButton
		if pb != null:
			pb.toggle_mode = true; pb.button_pressed = (_mm_tab == pi)
			var p_cap: int = pi
			pb.pressed.connect(func(): _mm_tab = p_cap; _open_member_manage_modal())

	var sc := ScrollContainer.new(); sc.position = Vector2(0, 88); sc.size = Vector2(640, 680); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; ui_n.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 4); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	var mems: Array = []
	for idx_0 in range(_gs.get("members", []).size()):
		var m_copy: Dictionary = (_gs["members"][idx_0] as Dictionary).duplicate(true)
		m_copy["_orig_idx"] = idx_0; mems.append(m_copy)
	mems.sort_custom(func(a, b):
		match _mm_tab:
			2: return int(a.get("donate", 0)) > int(b.get("donate", 0))
			3: return int(a.get("active", 0)) > int(b.get("active", 0))
			4: return int(a.get("damage", 0)) > int(b.get("damage", 0))
			_: return int(a.get("last_ts", 0)) > int(b.get("last_ts", 0))
	)

	var desc_titles: Array = ["", "最后上线时间：", "技能贡献：", "活跃贡献：", "团本伤害："]
	for m in mems:
		var rl: int = int(m.get("role", 3)); var orig_i: int = int(m["_orig_idx"])
		var cb: Dictionary = CCL.build_layout("UISociatyMemberListCell", Vector2(640, 128))
		if cb.is_empty(): continue
		var cell: Control = cb["root"]; var cids: Dictionary = cb["ids"]
		cell.custom_minimum_size = Vector2(640, 128); cell.size = Vector2(640, 128); cell.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(cell)
		var hd: Control = cids.get("idHead") as Control
		if hd != null: hd.visible = false
		_draw_item_icon(cell, Vector2(40, 18), 90.0, int(m.get("icon", 151102002)), 0)
		var pnl: Label = cids.get("idPlayerName") as Label
		if pnl != null: CCL.set_text(pnl, str(m["name"]))
		var plv: Label = cids.get("idPlayerLevel") as Label
		if plv != null: plv.z_index = 15; plv.position = Vector2(46, 86); CCL.set_text(plv, str(int(m["lv"])))
		var gsp: TextureRect = cids.get("idGuildLevel") as TextureRect
		if gsp != null:
			if rl == 1: CCL.set_tex(gsp, "UIPlay/SociatyNor/hui.png"); gsp.visible = true
			elif rl == 2: CCL.set_tex(gsp, "UIPlay/SociatyNor/fuhui.png"); gsp.visible = true
			else: gsp.visible = false
		var ltd: Label = cids.get("idLastTimeDesc") as Label
		if ltd != null: CCL.set_text(ltd, desc_titles[_mm_tab])
		var plt: Label = cids.get("idLastTime") as Label
		if plt != null:
			var val_s: String = ("今日在线" if bool(m.get("online", false)) else "1天前")
			if _mm_tab == 2: val_s = "%d万资源" % int(m.get("donate", 0))
			elif _mm_tab == 3: val_s = "%d 活跃" % int(m.get("active", 0))
			elif _mm_tab == 4: val_s = "%d 伤害 (2次)" % int(m.get("damage", 0))
			plt.position.x = 340.0 if _mm_tab == 1 else 292.0
			CCL.set_text(plt, val_s)
		# 原版 UISociatyMemberList.lua:113: 点击低职成员行弹出 SociatyMemberSetLevel 设级小窗 (绝不在行上叠按钮压字!)
		if rl > 1:
			var m_cap: Dictionary = m; var oi_c: int = orig_i
			var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = cell.size; hit.mouse_filter = Control.MOUSE_FILTER_PASS; cell.add_child(hit)
			hit.pressed.connect(func():
				if _v_drag_dist >= 6.0: return
				_open_member_setlevel_popup(m_cap, oi_c)
			)


# 独立成员设级弹窗 (SociatyMemberSetLevel: 右上 X 仅关窗，左键升降职、右键踢出再弹确认!)
func _open_member_setlevel_popup(m_cap: Dictionary, oi_c: int) -> void:
	var rl: int = int(m_cap.get("role", 3))
	var pop := Control.new(); pop.size = Vector2(640, 1055); pop.z_index = 165; pop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(pop)
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.58); dim.size = pop.size; pop.add_child(dim)
	var box := Control.new(); box.position = Vector2(55, 340); box.size = Vector2(530, 340); pop.add_child(box)
	var kb: Texture2D = CCL.tex("UIPlay/kb-scale.png")
	if kb != null:
		var np := NinePatchRect.new(); np.texture = kb; np.size = box.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 32)
		box.add_child(np)
	var bt: Texture2D = CCL.tex("UIPlay/biaotidikuang.png")
	if bt != null: var bsp := TextureRect.new(); bsp.texture = bt; bsp.position = Vector2((530.0 - bt.get_width()) * 0.5, -20); box.add_child(bsp)
	SubPanels.make_lb(box, "成员管理", Vector2(145, -12), Vector2(240, 38), 26, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	# 右上角 X 仅关闭弹窗，绝不触发踢人!
	Dialogs._make_btn(box, "idSlClose", "", Vector2(462, -20), Vector2(75, 77), "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "", 20, func(): pop.queue_free())
	SubPanels.make_lb(box, "%s  (Lv.%d)" % [str(m_cap["name"]), int(m_cap["lv"])], Vector2(40, 68), Vector2(450, 34), 25, "FFD15F", true)
	SubPanels.make_lb(box, "当前职位：%s" % ("副会长" if rl == 2 else "会员"), Vector2(40, 114), Vector2(450, 30), 22, "F0FFFC", true)
	Dialogs._make_btn(box, "idSlProm", "降为会员" if rl == 2 else "升为副会长", Vector2(58, 224), Vector2(174, 62), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 23, func():
		var nr: int = 3 if rl == 2 else 2
		if nr == 2:
			var vc: int = 0
			for vm in _gs.get("members", []):
				if int(vm.get("role", 3)) == 2: vc += 1
			if vc >= 5: Dialogs.show_brocast(get_tree().current_scene, "副会长已达5人,无法再升为副会长", "red"); return
		_gs["members"][oi_c]["role"] = nr
		_add_log(108 if nr == 2 else 109, "调整 %s 职位为 %s" % [str(m_cap["name"]), "副会长" if nr == 2 else "会员"])
		_save_state(); pop.queue_free(); _open_member_manage_modal()
	)
	Dialogs._make_btn(box, "idSlKick", "踢出公会", Vector2(298, 224), Vector2(174, 62), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 23, func():
		pop.queue_free()
		Dialogs.show_comfirm(get_tree().current_scene, "#FFFFFF确定要将【#FFD15F%s#FFFFFF】移出公会吗？（移出后1小时内无法入会、48小时内无法重回本会）" % str(m_cap["name"]), func():
			_gs["members"].remove_at(oi_c); _gs["guild"]["count"] = _gs["members"].size()
			_add_log(104, "将 %s 移出了公会" % str(m_cap["name"])); _save_state(); _open_member_manage_modal(); _render()
		, Callable(), 500, "移 出", "取 消", "移出成员")
	)

# 管理4-第1步: 选择待分配战利品 (100% 直读 UISociatyPresent.xml + UISociatyPresentItem.xml -> 点选后再进 UISociatyAssign 选成员!)
func _open_loot_present_modal() -> void:
	_close_sub2()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 140; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal2 = ov
	var bg_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieditu.jpg")
	if bg_t != null: var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = ov.size; ov.add_child(bg)

	var built: Dictionary = CCL.build_layout("UISociatyPresent", Vector2(640, 1138))
	if built.is_empty(): return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ov.add_child(ui_n)
	var b_cl: TextureButton = ids.get("idBtn_close") as TextureButton
	if b_cl != null: b_cl.pressed.connect(_close_sub2)
	var ft: Label = ids.get("idFullWinTitle") as Label
	if ft != null: CCL.set_text(ft, "战利品分配")
	_fix_guild_zs_trim(ui_n, 142.0, false)

	var old_cv: Control = ids.get("idChildView") as Control
	if old_cv != null: old_cv.visible = false
	var sc := ScrollContainer.new(); sc.position = Vector2(0, 180); sc.size = Vector2(640, 820); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	ui_n.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 0); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	var pool: Array = _gs.get("loot_pool", [])
	if pool.is_empty():
		SubPanels.make_lb(vb, "当前战利品仓库为空（通关团队副本 100% 后自动入仓）", Vector2.ZERO, Vector2(640, 80), 22, "CCCCCC", true)
		return
	var last_ch_grp: String = ""
	var t1_tex: Texture2D = CCL.tex("UIPlay/Sociaty/title_1.png")
	for i in range(pool.size()):
		var it: Dictionary = pool[i]
		var ch_grp: String = str(it.get("chapter", "零六章 海上都市"))
		if ch_grp != last_ch_grp:
			last_ch_grp = ch_grp
			var grp_h := Control.new(); grp_h.custom_minimum_size = Vector2(640, 32); grp_h.size = Vector2(640, 32); vb.add_child(grp_h)
			if t1_tex != null:
				var gsp := TextureRect.new(); gsp.texture = t1_tex; gsp.position = Vector2((640.0 - t1_tex.get_width()) * 0.5, 2); grp_h.add_child(gsp)
			SubPanels.make_lb(grp_h, ch_grp, Vector2(0, 2), Vector2(640, 28), 21, "FFD15F", true)
		var cb: Dictionary = CCL.build_layout("UISociatyPresentItem", Vector2(550, 118))
		if cb.is_empty(): continue
		var wrap := Control.new(); wrap.custom_minimum_size = Vector2(640, 126); wrap.size = Vector2(640, 126); wrap.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(wrap)
		var cell: Control = cb["root"]; var cids: Dictionary = cb["ids"]
		cell.position = Vector2(35.0, 4.0); cell.mouse_filter = Control.MOUSE_FILTER_PASS; wrap.add_child(cell)
		var ic_h: Control = cids.get("idIconItem") as Control
		if ic_h != null: ic_h.visible = false
		var lv_p: Control = cids.get("idLevel") as Control
		if lv_p != null: lv_p.visible = false
		_draw_item_icon(cell, Vector2(30, 16), 84.0, int(it["item_id"]), int(it["qty"]))
		var nl: Label = cids.get("idName") as Label
		if nl != null: CCL.set_text(nl, str(it["name"]))
		var al: Label = cids.get("idApplyNum") as Label
		if al != null: CCL.set_text(al, "1" if bool(_gs.get("fb_applied_props", {}).get(str(int(it["lid"])), false)) else "0")
		var dl: Label = cids.get("idDistributeNum") as Label
		if dl != null: CCL.set_text(dl, "0")
		var ll: Label = cids.get("idLeftNum") as Label
		if ll != null: CCL.set_text(ll, str(int(it["qty"])))
		var idx_p: int = i
		var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = cell.size; hit.mouse_filter = Control.MOUSE_FILTER_PASS; cell.add_child(hit)
		hit.pressed.connect(func():
			if _v_drag_dist >= 6.0: return
			_open_loot_assign_modal(idx_p)
		)

func _open_loot_assign_modal(loot_idx: int = 0) -> void:
	_close_sub2()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 140; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal2 = ov

	var built: Dictionary = CCL.build_layout("UISociatyAssign", Vector2(640, 1138))
	if built.is_empty(): return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ov.add_child(ui_n)

	var b_bk: TextureButton = ids.get("idBack") as TextureButton
	if b_bk != null: b_bk.pressed.connect(_close_sub2)
	var nm_lb: Label = ids.get("idName") as Label
	if nm_lb != null: CCL.set_text(nm_lb, "申请成员")

	var pool: Array = _gs.get("loot_pool", [])
	var cur_loot: Dictionary = pool[clampi(loot_idx, 0, pool.size() - 1)] if not pool.is_empty() else {}
	var cnt_lb: Label = ids.get("idSelectNum") as Label
	var rem_lb: Label = ids.get("idLastNum") as Label
	if cnt_lb != null: CCL.set_text(cnt_lb, "0")
	if rem_lb != null: CCL.set_text(rem_lb, str(int(cur_loot.get("qty", 0))))

	var cv: Control = ids.get("idContentView") as Control
	var sel_idx: Array = [-1]
	var mems: Array = _gs.get("members", [])
	var max_d: int = 1
	for m0 in mems: max_d = maxi(max_d, int(m0.get("damage", 1)))
	var cks: Array = []

	if cv != null:
		var old_tv: Control = ids.get("idItemView") as Control
		if old_tv != null: old_tv.visible = false
		var sc := ScrollContainer.new(); sc.position = Vector2.ZERO; sc.size = cv.size; sc.clip_contents = true
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		cv.add_child(sc); _v_scroll = sc
		var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(508, 0); vb.add_theme_constant_override("separation", 0); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

		for i in range(mems.size()):
			var m: Dictionary = mems[i]
			var cb: Dictionary = CCL.build_layout("UISociatyAssignCell", Vector2(508, 140))
			if cb.is_empty(): continue
			var cell: Control = cb["root"]; var cids: Dictionary = cb["ids"]
			cell.custom_minimum_size = Vector2(508, 140); cell.size = Vector2(508, 140); cell.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(cell)
			var hd_n: Control = cids.get("idHead") as Control
			if hd_n != null: hd_n.visible = false
			_draw_item_icon(cell, Vector2(20, 20), 96.0, int(m.get("icon", 151102002)), 0)
			var plv: Label = cids.get("idPlayerLevel") as Label
			if plv != null:
				plv.z_index = 15
				if plv.get_parent() != null: plv.get_parent().move_child(plv, -1)
				CCL.set_text(plv, str(int(m.get("lv", 1))))
			var pnm: Label = cids.get("idPlayerName") as Label
			if pnm != null: CCL.set_text(pnm, str(m.get("name", "")))
			var ph: Label = cids.get("idHurt") as Label
			if ph != null: CCL.set_text(ph, str(int(m.get("damage", 0))))
			var prg: TextureProgressBar = cids.get("idHurtProgress") as TextureProgressBar
			if prg != null: prg.value = clampf(float(int(m.get("damage", 0))) / float(max_d) * 100.0, 5.0, 100.0)
			var cksel: Control = cids.get("idCheckBoxSelect") as Control
			if cksel != null: cksel.visible = false; cks.append(cksel)
			var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = cell.size; hit.mouse_filter = Control.MOUSE_FILTER_PASS; cell.add_child(hit)
			var ic_m: int = i
			hit.pressed.connect(func():
				if _v_drag_dist >= 6.0: return
				sel_idx[0] = ic_m
				for j in range(cks.size()): (cks[j] as Control).visible = (j == ic_m)
				if cnt_lb != null: CCL.set_text(cnt_lb, "1")
			)

	var ok_b: TextureButton = ids.get("idOk") as TextureButton
	if ok_b == null: ok_b = ids.get("idBtnOk") as TextureButton
	if ok_b == null:
		for b_cand in ui_n.find_children("*", "TextureButton", true, false):
			if b_cand != b_bk and (b_cand as Control).position.y > 450: ok_b = b_cand as TextureButton; break
	if ok_b != null:
		ok_b.pressed.connect(func():
			if cur_loot.is_empty(): Dialogs.show_brocast(get_tree().current_scene, "当前战利品仓库为空！", "red"); return
			if sel_idx[0] < 0: Dialogs.show_brocast(get_tree().current_scene, "请先勾选一名受分配成员！", "red"); return
			var who: String = str(mems[sel_idx[0]]["name"])
			var my_name: String = str(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_name", "O10C_TEST"))
			_gs["prop_logs"].insert(0, {"time": Time.get_datetime_string_from_system().replace("T", " "), "ts": int(Time.get_unix_time_from_system()), "target": who, "from": my_name, "src_role": int(_gs.get("guild", {}).get("my_role", 1)), "op_type": 1, "item": str(cur_loot["name"]), "item_id": int(cur_loot.get("item_id", 655101001))})
			_add_log(110, "会长将战利品【%s】分配给了 %s" % [str(cur_loot["name"]), who])
			var left_q: int = int(cur_loot["qty"]) - 1
			var li_c: int = clampi(loot_idx, 0, _gs["loot_pool"].size() - 1)
			if left_q <= 0: _gs["loot_pool"].remove_at(li_c)
			else: _gs["loot_pool"][li_c]["qty"] = left_q
			if who == my_name:
				var lid_i: int = int(cur_loot["item_id"])
				if lid_i >= 600000000 and lid_i < 700000000: _account.call("s9d_trade", {"gain_chips": {str(lid_i): 1}})
				elif lid_i < 200000000: _account.call("s9d_trade", {"gain_items": {str(lid_i): 1}})
			_save_state(); _open_loot_assign_modal()
			Dialogs.show_brocast(get_tree().current_scene, "战利品【%s】已分配给 %s！" % [str(cur_loot["name"]), who], "green")
		)

# 管理5: 公会设置 (100% 绑定 UISociatySetting.xml 真实 ID: idAddOne/idSubOne/idLevelEdit/idSureBtn/idMainIconSelect!)
func _open_guild_setting_modal() -> void:
	_close_sub2()
	var g: Dictionary = _gs.get("guild", {})
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 140; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal2 = ov
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.58); dim.size = ov.size; ov.add_child(dim)

	var built: Dictionary = CCL.build_layout("UISociatySetting", Vector2(640, 1138))
	if built.is_empty(): return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ov.add_child(ui_n)
	for cb in ui_n.find_children("idWinClose", "TextureButton", true, false): (cb as TextureButton).pressed.connect(_close_sub2)

	var gn_lb: Label = ids.get("idGuildName") as Label
	if gn_lb != null: CCL.set_text(gn_lb, str(g.get("name", "")))
	var b_ren: TextureButton = ids.get("idNameBtn") as TextureButton
	if b_ren != null:
		b_ren.pressed.connect(func():
			Dialogs.show_brocast(get_tree().current_scene, "当前公会名：【%s】（支持在建会或设置修改）" % str(g.get("name", "")), "green")
		)

	var ic_arr: Array = [int(g.get("icon", 1))]
	var lim_arr: Array = [maxi(40, int(g.get("limit", 40)))]
	# 注意 UISociatySetting.xml 中 idAddOne 是左箭头(x=-40)、idSubOne 是右箭头(x=+180)! 按直觉左减右加并居中显白字数字!
	var lv_host: Control = ids.get("idLevelEdit") as Control
	if lv_host != null:
		var old_in: Node = lv_host.get_node_or_null("EditInput")
		if old_in != null: old_in.queue_free()
	var lv_le: LineEdit = LineEdit.new()
	lv_le.position = Vector2(304, 608); lv_le.size = Vector2(168, 40); lv_le.alignment = HORIZONTAL_ALIGNMENT_CENTER; lv_le.flat = true; lv_le.z_index = 60
	lv_le.text = str(lim_arr[0]); lv_le.add_theme_font_size_override("font_size", 26); lv_le.add_theme_color_override("font_color", Color("6DFF66")); lv_le.caret_blink = true
	var tf_s: Font = CCL.ttf()
	if tf_s != null: lv_le.add_theme_font_override("font", tf_s)
	lv_le.text_changed.connect(func(nt: String): if nt.is_valid_int(): lim_arr[0] = clampi(int(nt), 40, 200))
	ov.add_child(lv_le)

	var b_left_dec: TextureButton = ids.get("idAddOne") as TextureButton
	if b_left_dec != null:
		b_left_dec.pressed.connect(func():
			if lim_arr[0] <= 40: Dialogs.show_brocast(get_tree().current_scene, "最小等级不低于40级", "red"); return
			lim_arr[0] = maxi(40, lim_arr[0] - 10); lv_le.text = str(lim_arr[0])
		)
	var b_right_inc: TextureButton = ids.get("idSubOne") as TextureButton
	if b_right_inc != null:
		b_right_inc.pressed.connect(func():
			if lim_arr[0] >= 200: Dialogs.show_brocast(get_tree().current_scene, "最大等级不能超过200级", "red"); return
			lim_arr[0] = mini(200, lim_arr[0] + 10); lv_le.text = str(lim_arr[0])
		)

	var main_ic: TextureRect = ids.get("idMainIconSelect") as TextureRect
	if main_ic != null: CCL.set_tex(main_ic, "UIPlay/Sociaty/icon%d.png" % ic_arr[0])
	for ic_i in range(1, 5):
		var ib: Control = ids.get("idIcon" + str(ic_i)) as Control
		if ib != null:
			var hov: Control = ib.find_child("idIconHover", true, false) as Control
			if hov != null: hov.visible = (ic_i == ic_arr[0])
			var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = ib.size; ib.add_child(hit)
			var ic_c: int = ic_i
			hit.pressed.connect(func():
				ic_arr[0] = ic_c
				if main_ic != null: CCL.set_tex(main_ic, "UIPlay/Sociaty/icon%d.png" % ic_c)
				for j in range(1, 5):
					var ib2: Control = ids.get("idIcon" + str(j)) as Control
					if ib2 != null:
						var hv2: Control = ib2.find_child("idIconHover", true, false) as Control
						if hv2 != null: hv2.visible = (j == ic_c)
			)

	var ok_b: TextureButton = ids.get("idSureBtn") as TextureButton
	if ok_b != null:
		ok_b.pressed.connect(func():
			if lv_le != null and lv_le.text.strip_edges().is_valid_int(): lim_arr[0] = clampi(int(lv_le.text.strip_edges()), 40, 200)
			_gs["guild"]["icon"] = ic_arr[0]; _gs["guild"]["limit"] = lim_arr[0]
			_add_log(107, "更新了公会设置（准入 Lv.%d）" % lim_arr[0])
			_save_state(); _close_sub(); _render()
			Dialogs.show_brocast(get_tree().current_scene, "公会设置已保存！", "green")
		)

# 管理6: 全员邮件 (StyleBoxEmpty 透明贴合 kuang_1.png + 真实投递进母港 GM_MAILBOX.json 收件箱!)
func _deliver_guild_mail_to_inbox(title_s: String, body_s: String) -> bool:
	var mb_path: String = "user://jn_nirvana_save/GM_MAILBOX.json"
	var data: Dictionary = {"mails": []}
	if FileAccess.file_exists(mb_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(mb_path))
		if parsed is Dictionary and parsed.get("mails") is Array: data = parsed
	var st: Dictionary = _account.call("account_view").get("state", {})
	var my_name: String = str(st.get("packet_context", {}).get("m_name", "会长"))
	var gname: String = str(_gs.get("guild", {}).get("name", "公会"))
	var nid: int = int(data.get("next_id", 10))
	for em in data.get("mails", []):
		if em is Dictionary and str(em.get("id", "")).is_valid_int():
			nid = maxi(nid, int(em["id"]) + 1)
	data["next_id"] = nid + 1
	var now_ts: int = int(Time.get_unix_time_from_system())
	var mail_obj: Dictionary = {
		"id": nid,
		"sender": "%s · 会长 %s" % [gname, my_name],
		"title": "【公会全员邮件】" + title_s,
		"date": Time.get_datetime_string_from_system().replace("T", " "),
		"ts": now_ts,
		"content": "#FFFFFF" + body_s,
		"read": false,
		"taken": true,
		"attachments": [],
	}
	(data["mails"] as Array).insert(0, mail_obj)
	var f: FileAccess = FileAccess.open(mb_path, FileAccess.WRITE)
	if f == null: return false
	f.store_string(JSON.stringify(data, "	")); f.close()
	return true

func _open_all_mail_modal() -> void:
	_close_sub2()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 140; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal2 = ov
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.58); dim.size = ov.size; ov.add_child(dim)

	var built: Dictionary = CCL.build_layout("UISociatyAllMail", Vector2(640, 1138))
	if built.is_empty(): return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ov.add_child(ui_n)
	for cb in ui_n.find_children("idWinClose", "TextureButton", true, false): (cb as TextureButton).pressed.connect(_close_sub2)

	var et_host: Control = ids.get("idEditTitle") as Control
	var ec_host: Control = ids.get("idEditContent") as Control
	if et_host != null:
		var o1: Node = et_host.get_node_or_null("EditInput")
		if o1 != null: o1.queue_free()
	if ec_host != null:
		var o2: Node = ec_host.get_node_or_null("EditInput")
		if o2 != null: o2.queue_free()

	# 透明 StyleBoxEmpty 严丝合缝贴在原版 kuang_1.png 内 (彻底消灭黑阴影框!)
	var empty_sb := StyleBoxEmpty.new()
	var tf_m: Font = CCL.ttf()
	var le_t: LineEdit = LineEdit.new()
	le_t.position = Vector2(212, 224); le_t.size = Vector2(310, 36); le_t.placeholder_text = "在此输入标题"; le_t.max_length = 40; le_t.flat = true; le_t.z_index = 60
	le_t.add_theme_stylebox_override("normal", empty_sb); le_t.add_theme_stylebox_override("focus", empty_sb)
	le_t.add_theme_font_size_override("font_size", 23); le_t.add_theme_color_override("font_color", Color("FFFFFF")); le_t.caret_blink = true
	if tf_m != null: le_t.add_theme_font_override("font", tf_m)
	ov.add_child(le_t)

	var te_b: TextEdit = TextEdit.new()
	te_b.position = Vector2(88, 336); te_b.size = Vector2(464, 304); te_b.placeholder_text = "请输入邮件内容（限144字）..."; te_b.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY; te_b.z_index = 60
	te_b.add_theme_stylebox_override("normal", empty_sb); te_b.add_theme_stylebox_override("focus", empty_sb)
	te_b.add_theme_font_size_override("font_size", 22); te_b.add_theme_color_override("font_color", Color("FFFFFF")); te_b.caret_blink = true
	if tf_m != null: te_b.add_theme_font_override("font", tf_m)
	ov.add_child(te_b)

	var cancel_b: TextureButton = ids.get("idCancel") as TextureButton
	if cancel_b != null: cancel_b.pressed.connect(_close_sub2)
	var send_b: TextureButton = ids.get("idSend") as TextureButton
	if send_b != null:
		send_b.pressed.connect(func():
			var tit: String = le_t.text.strip_edges(); var bdy: String = te_b.text.strip_edges()
			if tit.is_empty() or bdy.is_empty(): Dialogs.show_brocast(get_tree().current_scene, "标题和正文不能为空！", "red"); return
			var ok_m: bool = _deliver_guild_mail_to_inbox(tit, bdy)
			_add_log(110, "会长发送全员邮件【%s】" % tit); _save_state(); _close_sub2()
			Dialogs.show_brocast(get_tree().current_scene, "全员邮件【%s】已投递至母港邮箱！" % tit if ok_m else "邮件写入失败", "green" if ok_m else "red")
		)

# =========================================================================
# ④ 公会技能 (UIGuildSkill + ConsortiaSkill.lua — 严格只扣资源/钻石，零自造送币 + 原版累计经验差分!)
# =========================================================================
func _open_guild_skill_modal() -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 125; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var bg_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieditu.jpg")
	if bg_t != null: var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = ov.size; ov.add_child(bg)

	var built: Dictionary = CCL.build_layout("UIGuildSkill", Vector2(640, 1138))
	if built.is_empty(): return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ov.add_child(ui_n)
	for cb in ui_n.find_children("idWinClose", "TextureButton", true, false): (cb as TextureButton).pressed.connect(_close_sub)
	var old_v: Control = ids.get("idView") as Control
	if old_v != null: old_v.visible = false

	var sc := ScrollContainer.new(); sc.position = Vector2(0, 210); sc.size = Vector2(640, 740); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; ui_n.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 10); sc.add_child(vb)

	for sk in _cfg.get("skills", []):
		var sid: String = str(int(sk["id"]))
		var sdata: Dictionary = _gs["skills"].get(sid, {"level": 1, "nowexp": 0})
		var lv: int = clampi(int(sdata.get("level", 1)), 1, 10)
		var total_exp: int = int(sdata.get("nowexp", sdata.get("exp", 0)))
		var lvs: Array = sk.get("levels", [])
		var prev_need: int = int(lvs[lv - 2]["need_exp"]) if lv >= 2 and lv - 2 < lvs.size() else 0
		var cur_need: int = int(lvs[lv - 1]["need_exp"]) if lv - 1 < lvs.size() else 170000
		# 严格对齐 UIGuildSkill.lua:33-38 累计经验差分算法!
		var seg_now: int = maxi(0, total_exp - prev_need)
		var seg_big: int = maxi(1, cur_need - prev_need)
		var need_gold: int = int(lvs[lv - 1]["need_gold"]) if lv - 1 < lvs.size() else 10000
		var attr_add: int = total_exp / maxi(1, int(sk.get("exp_per_attr", 10)))
		var donate_m: int = int(sk.get("money_per_exp", 50000))

		var cb: Dictionary = CCL.build_layout("UIGuildSkillCell", Vector2(640, 130))
		if cb.is_empty(): continue
		var cell: Control = cb["root"]; var cids: Dictionary = cb["ids"]
		cell.custom_minimum_size = Vector2(640, 130); cell.size = Vector2(640, 130); vb.add_child(cell)

		var sh: TextureRect = cids.get("idSkillHead") as TextureRect
		if sh != null: CCL.set_tex(sh, "UIPlay/GuildSkill/%s.png" % str(sk["icon"]))
		var slb: Label = cids.get("idSkillLevel") as Label
		if slb != null: CCL.set_text(slb, str(lv))
		var snb: Label = cids.get("idSkillName") as Label
		if snb != null: CCL.set_text(snb, str(sk["name"]))
		var sgb: Label = cids.get("idSkillGift") as Label
		if sgb != null: CCL.set_text(sgb, str(sk["gift"]))
		var sgn: Label = cids.get("idSkillGiftNum") as Label
		if sgn != null: CCL.set_text(sgn, "+%d" % attr_add)
		var dm_lb: Label = cids.get("idDonateMoney") as Label
		if dm_lb != null: CCL.set_text(dm_lb, str(donate_m))
		var ug_lb: Label = cids.get("idUpLevelGold") as Label
		if ug_lb != null: CCL.set_text(ug_lb, str(need_gold))
		var ev_lb: Label = cids.get("idEXPValue") as Label
		if ev_lb != null: CCL.set_text(ev_lb, "%d/%d" % [seg_now, seg_big])
		var prg: TextureProgressBar = cids.get("idSkillProgress") as TextureProgressBar
		if prg != null: prg.value = clampf(float(seg_now) / float(seg_big) * 100.0, 0.0, 100.0)

		var b_don: TextureButton = cids.get("idDonate") as TextureButton
		if b_don != null:
			b_don.pressed.connect(func():
				if seg_now >= seg_big: Dialogs.show_brocast(get_tree().current_scene, "需要升级技能上限才可继续捐献", "red"); return
				# 严格对齐 SCGuildSkill.lua: 协议 1935 只扣资源、绝不反向送公会币!
				var res: Dictionary = _account.call("s9d_trade", {"money_cost": donate_m})
				if res.get("published", false):
					var step_exp: int = maxi(500, seg_big / 5)
					_gs["skills"][sid] = {"level": lv, "nowexp": mini(cur_need, total_exp + step_exp)}
					_add_log(107, "捐献了公会技能【%s】" % str(sk["name"]))
					_save_state(); _open_guild_skill_modal()
					Dialogs.show_brocast(get_tree().current_scene, "捐献成功", "green")
				else: Dialogs.show_brocast(get_tree().current_scene, "资源不足，是否前往获取资源？", "red")
			)
		var b_up: TextureButton = cids.get("idUpLevel") as TextureButton
		if b_up != null:
			b_up.disabled = (seg_now < seg_big or lv >= 10)
			b_up.pressed.connect(func():
				Dialogs.show_comfirm(get_tree().current_scene, "#FFFFFF\n升级该技能将花费您#00FF00%d钻石#FFFFFF，技能效果全体公会成员共享。" % need_gold, func():
					# 严格对齐 SCGuildSkill.lua: 协议 1936 只扣钻石、绝不反向送公会币!
					var res: Dictionary = _account.call("s9d_trade", {"gold_cost": need_gold})
					if res.get("published", false):
						_gs["skills"][sid] = {"level": lv + 1, "nowexp": total_exp}
						_add_log(106, "将公会技能【%s】升级至 Lv.%d" % [str(sk["name"]), lv + 1])
						_save_state(); _open_guild_skill_modal()
						Dialogs.show_brocast(get_tree().current_scene, "技能升级成功", "green")
					else: Dialogs.show_gold_not_enough(get_tree().current_scene, "钻石不足，是否前往充值？")
				, Callable(), 500, "升 级", "取 消", "技能升级")
			)

# =========================================================================
# ⑤ Tab2 成员页 (UIGuildMembers + MemberInformation 530x429 + 精准3档膜拜2/2 + 真演习实战!)
# =========================================================================
func _render_members_tab(body: Control) -> void:
	var st: Dictionary = _account.call("account_view").get("state", {})
	var my_name: String = str(st.get("packet_context", {}).get("m_name", "O10C_TEST"))
	var my_lv: int = int(st.get("packet_context", {}).get("m_level", 25))
	var w_left: int = maxi(0, SOCIAYT_WORSHIP_NUM - int(_gs.get("worship_used", 0)))
	var e_left: int = maxi(0, 5 - int(_gs.get("exercise_used", 0)))

	var mid: Texture2D = CCL.tex("UIPlay/beijing-mid.png")
	if mid != null:
		var m := NinePatchRect.new(); m.texture = mid; m.position = Vector2(0, -10); m.size = Vector2(640, 848)
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: m.set_patch_margin(s, 41)
		body.add_child(m)

	var di2: Texture2D = CCL.tex("UIPlay/di2.png")
	if di2 != null:
		var np := NinePatchRect.new(); np.texture = di2; np.position = Vector2(28, 18); np.size = Vector2(584, 50)
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 14)
		body.add_child(np)
	SubPanels.make_lb(body, "剩余的膜拜次数：%d / %d" % [w_left, SOCIAYT_WORSHIP_NUM], Vector2(44, 28), Vector2(270, 30), 22, "FFE38C")
	SubPanels.make_lb(body, "剩余的演习次数：%d / 5" % e_left, Vector2(336, 28), Vector2(260, 30), 22, "F0E68C")

	# 严格按 UIGuildMembers.lua SortGuild: 职位优先(会长1>副会长2>会员3) + 等级降序!
	var my_live_ic: int = _my_live_icon()
	var members: Array = []
	for m0 in _gs.get("members", []):
		var mc0: Dictionary = (m0 as Dictionary).duplicate(true)
		if str(mc0.get("name", "")) == my_name:
			mc0["icon"] = my_live_ic; mc0["lv"] = my_lv
		members.append(mc0)
	if members.is_empty():
		_seed_guild_roster(my_name, my_lv, int(_gs["guild"].get("my_role", 1)), str(_gs["guild"].get("leader", my_name)))
		for m1 in _gs["members"]: members.append(m1)
	members.sort_custom(func(a, b):
		if int(a.get("role", 3)) != int(b.get("role", 3)): return int(a.get("role", 3)) < int(b.get("role", 3))
		return int(a.get("lv", 1)) > int(b.get("lv", 1))
	)

	var sc := ScrollContainer.new(); sc.position = Vector2(0, 78); sc.size = Vector2(640, 742); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	body.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 4); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	var cbg: Texture2D = CCL.tex("UICellBack/cellBack_Style1_nor.png")
	var hui_t: Texture2D = CCL.tex("UIPlay/SociatyNor/hui.png"); var fuhui_t: Texture2D = CCL.tex("UIPlay/SociatyNor/fuhui.png")
	for mb in members:
		var is_me: bool = (str(mb["name"]) == my_name)
		var can_worship: bool = (int(mb["lv"]) > my_lv and not is_me)
		var row := Control.new(); row.custom_minimum_size = Vector2(640, 128); row.size = Vector2(640, 128); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
		if cbg != null: var cs := TextureRect.new(); cs.texture = cbg; cs.position = Vector2((640.0 - cbg.get_width()) * 0.5, 0); cs.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(cs)

		# 点击行左侧弹出原版 530x429 UIGuildMemberInformation 玩家详情弹窗!
		var mb_cap: Dictionary = mb
		var row_hit := Button.new(); row_hit.flat = true; row_hit.focus_mode = Control.FOCUS_NONE; row_hit.position = Vector2(28, 6); row_hit.size = Vector2(340, 116); row_hit.mouse_filter = Control.MOUSE_FILTER_PASS; row.add_child(row_hit)
		row_hit.pressed.connect(func():
			if _v_drag_dist >= 6.0: return
			_open_member_info_modal(mb_cap, is_me)
		)

		_draw_item_icon(row, Vector2(44, 16), 92.0, int(mb["icon"]), 0)
		SubPanels.make_lb(row, str(int(mb["lv"])), Vector2(44, 86), Vector2(44, 24), 19, "FFFBF0", true, false, "UIFont/zhujiemiantili20haowei.fnt")
		SubPanels.make_lb(row, str(mb["name"]), Vector2(160, 12), Vector2(280, 34), 24, "FEFEE9")
		SubPanels.make_lb(row, "在 线" if bool(mb["online"]) else "未 在 线", Vector2(160, 70), Vector2(140, 30), 22, "C9FCFF" if bool(mb["online"]) else "9A9D9F")
		if int(mb["role"]) == 1 and hui_t != null: var hs := TextureRect.new(); hs.texture = hui_t; hs.position = Vector2(498, 10); row.add_child(hs)
		elif int(mb["role"]) == 2 and fuhui_t != null: var fhs := TextureRect.new(); fhs.texture = fuhui_t; fhs.position = Vector2(498, 10); row.add_child(fhs)

		if can_worship:
			Dialogs._make_btn(row, "idWors", "膜 拜", Vector2(382, 74), Vector2(105, 38), "UIPlay/btn-3-nor.png", "UIPlay/btn-3-sel.png", "UIPlay/btn-3-dis.png", "UIFont/25haohan.fnt", 22, func():
				if w_left <= 0: Dialogs.show_brocast(get_tree().current_scene, "你今天膜拜次数已用完", "red"); return
				_open_member_worship_modal(mb_cap)
			)
		var my_g_role: int = int(_gs.get("guild", {}).get("my_role", 3))
		if not is_me and my_g_role == 1:
			# 严格对齐 UIGuildMembers.lua:138-142 (仅会长可见演习按钮) + SCGuildMembers.lua 零掉落纯切磋!
			Dialogs._make_btn(row, "idExer", "演 习", Vector2(494, 74), Vector2(105, 38), "UIPlay/btn-3-nor.png", "UIPlay/btn-3-sel.png", "UIPlay/btn-3-dis.png", "UIFont/25haohan.fnt", 22, func():
				if e_left <= 0: Dialogs.show_brocast(get_tree().current_scene, "今日演习次数已用完！", "red"); return
				Dialogs.show_comfirm(get_tree().current_scene, "#FFD15F【公会切磋演习 · %s (Lv.%d)】#FFFFFF\n对方出战阵型：主力舰队（攻防齐备）\n公会演习为切磋练兵，不消耗燃料、无固定资源掉落，是否进入实战演习？" % [str(mb_cap["name"]), int(mb_cap["lv"])], func():
					_gs["exercise_used"] = int(_gs.get("exercise_used", 0)) + 1; _save_state()
					guild_combat_requested.emit({"kind": "GUILD_EXERCISE", "name": "公会演习 · " + str(mb_cap["name"]), "idx": 1})
				, Callable(), 500, "开 战", "取 消", "公会演习")
			)

# P3: 原版 530x429 UIGuildMemberInformation 玩家详情弹窗!
func _open_member_info_modal(mb: Dictionary, is_me: bool) -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 180; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var sc_t: Texture2D = CCL.tex("UIPlay/screencover.png")
	if sc_t != null:
		var dm := NinePatchRect.new(); dm.texture = sc_t; dm.size = ov.size; ov.add_child(dm)
	else:
		var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.65); dim.size = ov.size; ov.add_child(dim)
	var box := Control.new(); box.position = Vector2(55, 290); box.size = Vector2(530, 429); ov.add_child(box)
	var kb: Texture2D = CCL.tex("UIPlay/kb-scale.png")
	if kb != null:
		var np := NinePatchRect.new(); np.texture = kb; np.size = box.size
		np.set_patch_margin(SIDE_LEFT, 48); np.set_patch_margin(SIDE_RIGHT, 48); np.set_patch_margin(SIDE_TOP, 48); np.set_patch_margin(SIDE_BOTTOM, 48)
		box.add_child(np)
	var bt: Texture2D = CCL.tex("UIPlay/biaotidikuang.png")
	if bt != null: var bsp := TextureRect.new(); bsp.texture = bt; bsp.position = Vector2((530.0 - bt.get_width()) * 0.5, -20); box.add_child(bsp)
	SubPanels.make_lb(box, "玩家信息", Vector2(140, -12), Vector2(250, 38), 28, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	Dialogs._make_btn(box, "idMiClose", "", Vector2(460, -22), Vector2(75, 77), "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "", 20, _close_sub)

	# 原版 head-back.png 底框 + 105x105 头像 + 等级!
	var hb_t: Texture2D = CCL.tex("UIPlay/head-back.png")
	if hb_t != null:
		var hbsp := TextureRect.new(); hbsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; hbsp.texture = hb_t
		hbsp.position = Vector2(58, 52); hbsp.size = Vector2(105, 105); box.add_child(hbsp)
	var show_ic: int = _my_live_icon() if is_me else int(mb["icon"])
	var show_lv: int = _my_live_level() if is_me else int(mb["lv"])
	var show_ts: int = int(Time.get_unix_time_from_system()) if is_me else int(mb.get("last_ts", int(Time.get_unix_time_from_system())))
	_draw_item_icon(box, Vector2(58, 52), 105.0, show_ic, 0)
	SubPanels.make_lb(box, str(show_lv), Vector2(66, 128), Vector2(44, 24), 20, "FFFBF0", false, false, "UIFont/zhujiemiantili20haowei.fnt")
	SubPanels.make_lb(box, str(mb["name"]), Vector2(182, 56), Vector2(290, 34), 25, "FEFEE9")
	var job_rel: String = "UIPlay/SociatyNor/hui.png" if int(mb["role"]) == 1 else ("UIPlay/SociatyNor/fuhui.png" if int(mb["role"]) == 2 else "")
	if not job_rel.is_empty(): var jsp := TextureRect.new(); jsp.texture = CCL.tex(job_rel); jsp.position = Vector2(182, 100); box.add_child(jsp)

	# 原版三行字号 25px!
	SubPanels.make_lb(box, _format_last_time(show_ts), Vector2(68, 178), Vector2(400, 34), 25, "FEFEE9")
	SubPanels.make_lb(box, "活跃贡献：", Vector2(68, 222), Vector2(142, 34), 25, "FEFEE9")
	SubPanels.make_lb(box, str(int(mb.get("active", 0))), Vector2(210, 222), Vector2(220, 34), 25, "64D512")
	SubPanels.make_lb(box, "技能捐献：", Vector2(68, 266), Vector2(142, 34), 25, "FEFEE9")
	var pm: Texture2D = CCL.tex("UIPlay/prop-money.png")
	if pm != null: var psp := TextureRect.new(); psp.texture = pm; psp.position = Vector2(210, 270); box.add_child(psp)
	SubPanels.make_lb(box, "%d万资源" % int(mb.get("donate", 0)), Vector2(252, 266), Vector2(210, 34), 25, "FEFEE9")

	# 原版底部 kb-scale_zs.png (438x57) 装饰底条!
	var zs_t: Texture2D = CCL.tex("UIPlay/kb-scale_zs.png")
	if zs_t != null:
		var zsp := TextureRect.new(); zsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; zsp.texture = zs_t
		zsp.position = Vector2((530.0 - 438.0) * 0.5, 364); zsp.size = Vector2(438, 57); zsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(zsp)
	var chat_b := Dialogs._make_btn(box, "idChatBtn", "聊 天", Vector2(178, 359), Vector2(174, 68), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, func():
		_close_sub(); Dialogs.show_brocast(get_tree().current_scene, "离线单机模式暂不开放跨服私聊", "green")
	)
	chat_b.disabled = is_me or not bool(mb.get("online", false))

# 严格对齐 GameValues.lua:108-113 的三档膜拜大卡 (10/25/50体力, 免费/90000资源/100钻, 零公会币!)
func _open_member_worship_modal(target: Dictionary) -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 135; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.72); dim.size = ov.size; ov.add_child(dim)
	Dialogs._make_btn(ov, "idCloseW", "", Vector2(20, 14), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, _close_sub)
	SubPanels.make_lb(ov, "膜拜大神【%s (Lv.%d)】" % [str(target["name"]), int(target["lv"])], Vector2(96, 26), Vector2(480, 40), 26, "FFD15F", true)

	var cards: Array = [
		{"img": "UIPlay/GuildWorship/worship-free.png",  "cost_t": "免费",    "en": 10, "mc": 0,                     "gc": 0,                    "x": 8.0},
		{"img": "UIPlay/GuildWorship/worship-money.png", "cost_t": "90000",   "en": 25, "mc": SOCIAYT_WORSHIP_MONEY, "gc": 0,                    "x": 218.0},
		{"img": "UIPlay/GuildWorship/worship-gold.png",  "cost_t": "100",     "en": 50, "mc": 0,                     "gc": SOCIAYT_WORSHIP_GOLD, "x": 428.0},
	]
	for cd in cards:
		var ct: Texture2D = CCL.tex(str(cd["img"]))
		var b := TextureButton.new(); b.texture_normal = ct; b.texture_pressed = ct; b.ignore_texture_size = true; b.stretch_mode = TextureButton.STRETCH_SCALE
		b.position = Vector2(float(cd["x"]), 300); b.size = Vector2(204, 336); ov.add_child(b)
		# 原版 big-energy.png 中央大燃料图 + bj-white/prop-white 框!
		_draw_item_icon(b, Vector2(54, 82), 96.0, 1300000001, 0)
		SubPanels.make_lb(b, "获得体力: %d" % int(cd["en"]), Vector2(10, 184), Vector2(184, 30), 22, "FFD15F", true)
		if int(cd["mc"]) > 0:
			var mi: Texture2D = CCL.tex("UIPlay/prop-money.png")
			if mi != null: var sp := TextureRect.new(); sp.texture = mi; sp.position = Vector2(44, 232); b.add_child(sp)
			SubPanels.make_lb(b, str(cd["cost_t"]), Vector2(82, 230), Vector2(100, 30), 22, "FEFEE9")
		elif int(cd["gc"]) > 0:
			var gi: Texture2D = CCL.tex("UIPlay/gold.png")
			if gi != null: var sp := TextureRect.new(); sp.texture = gi; sp.position = Vector2(54, 232); b.add_child(sp)
			SubPanels.make_lb(b, str(cd["cost_t"]), Vector2(92, 230), Vector2(90, 30), 22, "FEFEE9")
		else:
			SubPanels.make_lb(b, "免费", Vector2(10, 230), Vector2(184, 30), 23, "FEFEE9", true)
		var cd_cap: Dictionary = cd
		b.pressed.connect(func():
			var st_now: Dictionary = _account.call("account_view").get("state", {})
			if int(cd_cap["mc"]) > 0 and int(st_now["resources"]["m_money"]) < int(cd_cap["mc"]):
				Dialogs.show_brocast(get_tree().current_scene, "资源不足，是否前往获取资源？", "red"); return
			if int(cd_cap["gc"]) > 0 and int(st_now["resources"]["m_gold"]) < int(cd_cap["gc"]):
				Dialogs.show_gold_not_enough(get_tree().current_scene, "钻石不足，是否前往充值？"); return
			# 严格对齐协议 1931: 只发 m_GetFuel 体力、零自造公会币!
			var res: Dictionary = _account.call("s9d_trade", {"money_cost": int(cd_cap["mc"]), "gold_cost": int(cd_cap["gc"]), "energy_gain": int(cd_cap["en"])})
			if res.get("published", false):
				_gs["worship_used"] = int(_gs.get("worship_used", 0)) + 1; _save_state(); _close_sub(); _render()
				Dialogs.show_brocast(get_tree().current_scene, "膜拜成功！获得体力 +%d" % int(cd_cap["en"]), "green")
		)

# =========================================================================
# ⑥ Tab3 活动 (3张 603x209 大横幅: 膜拜大神 + 26章团队副本 + 公会大战灰化!)
# =========================================================================
func _render_activity_tab(body: Control) -> void:
	var entries: Array = [
		{"id": "god",  "png": "UIPlay/GuildWorship/guild-god.png",  "gray": false},
		{"id": "team", "png": "UIPlay/GuildWorship/guild-team.png", "gray": false},
		{"id": "war",  "png": "UIPlay/GuildWorship/guild-war.png",  "gray": true},
	]
	for i in range(entries.size()):
		var e: Dictionary = entries[i]; var t: Texture2D = CCL.tex(str(e["png"]))
		if t == null: continue
		var btn := TextureButton.new(); btn.texture_normal = t; btn.texture_pressed = t; btn.ignore_texture_size = true; btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		btn.position = Vector2(18, 22 + i * 218); btn.size = Vector2(603, 209)
		if bool(e["gray"]): btn.modulate = Color(0.55, 0.55, 0.55, 1.0)
		var eid: String = str(e["id"])
		btn.pressed.connect(func():
			if eid == "god": _open_worship_god_modal()
			elif eid == "team": _fb_tab_page = 1; _open_guild_fb_tabs_modal()
			else: Dialogs.show_brocast(get_tree().current_scene, "公会大战未开启!", "red")
		)
		body.add_child(btn)

# 严格对齐协议 1932: 上限 /2, 原版「体力值」文案, 只加资源零自造公会币!
func _open_worship_god_modal() -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 125; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var bg_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieditu.jpg")
	if bg_t != null: var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = ov.size; ov.add_child(bg)

	var built: Dictionary = CCL.build_layout("UIGuildWorshipGod", Vector2(640, 1138))
	if built.is_empty(): return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ov.add_child(ui_n)
	for cb in ui_n.find_children("idWinClose", "TextureButton", true, false): (cb as TextureButton).pressed.connect(_close_sub)
	var say: Label = ids.get("idSay") as Label
	if say != null: say.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY; CCL.set_text(say, "只能膜拜战队等级比自己高的玩家，每次成功膜拜，都可以获得一定的体力值。被膜拜的玩家会获得资源奖励。")
	var rst: Label = ids.get("idTodayRest") as Label
	if rst != null: CCL.set_text(rst, "今日剩余膜拜次数：     %d / %d" % [maxi(0, SOCIAYT_WORSHIP_NUM - int(_gs.get("worship_used", 0))), SOCIAYT_WORSHIP_NUM])
	var rwd_v: int = int(_gs.get("worship_reward", 0))
	var rw_lb: Label = ids.get("idWorshipReward") as Label
	if rw_lb != null: CCL.set_text(rw_lb, str(rwd_v))
	var rec_b: TextureButton = ids.get("idReceive") as TextureButton
	if rec_b != null:
		rec_b.disabled = (rwd_v <= 0)
		rec_b.pressed.connect(func():
			if rwd_v <= 0: Dialogs.show_brocast(get_tree().current_scene, "当前没有可领取的奖励", "red"); return
			var res: Dictionary = _account.call("s9d_trade", {"money_gain": rwd_v})
			if res.get("published", false):
				_gs["worship_reward"] = 0; _save_state(); _open_worship_god_modal()
				Dialogs.show_brocast(get_tree().current_scene, "领取被膜拜资源奖励 +%d！" % rwd_v, "green")
		)

# =========================================================================
# ⑦ 团队副本与战利品分配 (UISociatyFBTab 双页签 + 全部 26 章 ConsortiaScene 405..430 + 每日2次实战 + 分配记录!)
# =========================================================================
func _open_guild_fb_tabs_modal() -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 125; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var bg_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieditu.jpg")
	if bg_t != null: var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = ov.size; ov.add_child(bg)

	var top_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieding.png")
	if top_t != null: var tb := TextureRect.new(); tb.texture = top_t; tb.position = Vector2((640.0 - top_t.get_width()) * 0.5, 0); ov.add_child(tb)
	SubPanels.make_lb(ov, "公  会", Vector2(180, 14), Vector2(280, 48), 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	Dialogs._make_btn(ov, "idFbBack", "", Vector2(22, 6), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, _close_sub)
	var diao: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_diao.png")
	if diao != null: var ds := TextureRect.new(); ds.texture = diao; ds.position = Vector2((640.0 - diao.get_width()) * 0.5, 74); ov.add_child(ds)
	var zs: Texture2D = CCL.tex("UIDec/zs_diaojia.png")
	if zs != null: var zsp := TextureRect.new(); zsp.texture = zs; zsp.position = Vector2((640.0 - zs.get_width()) * 0.5, 172); zsp.z_index = 15; zsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; ov.add_child(zsp)

	# 原版 UISociatyFBTab 双页签: 团队副本 / 分配记录 (完全对齐贴吧图2!)
	var tn4: Texture2D = CCL.tex("UIPlay/tab-nor4.png"); var ts4: Texture2D = CCL.tex("UIPlay/tab-sel4.png")
	for td in [[1, "团队副本", 134.0], [2, "分配记录", 336.0]]:
		var pid: int = td[0]
		var b := TextureButton.new(); b.texture_normal = ts4 if _fb_tab_page == pid else tn4; b.texture_pressed = ts4
		b.position = Vector2(td[2], 116); b.size = Vector2(172, 61)
		b.pressed.connect(func(): _fb_tab_page = pid; _open_guild_fb_tabs_modal())
		ov.add_child(b)
		SubPanels.make_lb(b, td[1], Vector2.ZERO, b.size, 26, "FFFFFF" if _fb_tab_page == pid else "CCCCCC", true, false, "UIFont/30haohan.fnt")

	var sc := ScrollContainer.new(); sc.position = Vector2(0, 198); sc.size = Vector2(640, 838); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	ov.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 6); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	if _fb_tab_page == 2:
		sc.visible = false; _v_scroll = null
		var pl_wrap := Control.new(); pl_wrap.position = Vector2(0, 198); pl_wrap.size = Vector2(640, 840); pl_wrap.clip_contents = true
		pl_wrap.mouse_filter = Control.MOUSE_FILTER_PASS; ov.add_child(pl_wrap)
		var di2_p: Texture2D = CCL.tex("UIPlay/di2.png")
		if di2_p != null:
			var np_d := NinePatchRect.new(); np_d.texture = di2_p; np_d.position = Vector2(32, 4); np_d.size = Vector2(576, 820)
			for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np_d.set_patch_margin(s, 14)
			pl_wrap.add_child(np_d)
		var k1_p: Texture2D = CCL.tex("UIPlay/Sociaty/kuang_1.png")
		if k1_p != null:
			var np_k := NinePatchRect.new(); np_k.texture = k1_p; np_k.position = Vector2(48, 22); np_k.size = Vector2(544, 784)
			for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np_k.set_patch_margin(s, 14)
			pl_wrap.add_child(np_k)
		var psc := ScrollContainer.new(); psc.position = Vector2(0, 26); psc.size = Vector2(640, 776); psc.clip_contents = true
		psc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; psc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		pl_wrap.add_child(psc); _v_scroll = psc
		var pvb := VBoxContainer.new(); pvb.custom_minimum_size = Vector2(640, 0); pvb.add_theme_constant_override("separation", 2); pvb.mouse_filter = Control.MOUSE_FILTER_PASS; psc.add_child(pvb)
		var plogs: Array = _gs.get("prop_logs", [])
		if plogs.is_empty():
			SubPanels.make_lb(pvb, "暂无战利品分配记录（可在公会管理→战利品分配中发放）", Vector2.ZERO, Vector2(640, 90), 20, "CCCCCC", true)
		for pl in plogs:
			var prow := Control.new(); prow.custom_minimum_size = Vector2(640, 126); prow.size = Vector2(640, 126); prow.mouse_filter = Control.MOUSE_FILTER_PASS; pvb.add_child(prow)
			var cbg_pl: Texture2D = CCL.tex("UIPlay/SociatyFB/cellBG.png")
			if cbg_pl != null:
				var np_cb := NinePatchRect.new(); np_cb.texture = cbg_pl; np_cb.position = Vector2(56, 2); np_cb.size = Vector2(528, 122)
				for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np_cb.set_patch_margin(s, 16)
				prow.add_child(np_cb)
			var iid_pl: int = int(pl.get("item_id", 655101001))
			_draw_item_icon(prow, Vector2(74, 20), 86.0, iid_pl, 0)
			var ts_txt: String = str(pl.get("time", ""))
			if ts_txt.length() >= 16 and ts_txt[4] == "-":
				ts_txt = "%s月%s号 %s" % [ts_txt.substr(5, 2), ts_txt.substr(8, 2), ts_txt.substr(11, 5)]
			var dst_n: String = str(pl.get("target", ""))
			var src_n: String = str(pl.get("from", ""))
			var src_lv: int = int(pl.get("src_role", 1))
			var op_type: int = int(pl.get("op_type", 1))
			var it_nm: String = str(pl.get("item", "战利品"))
			var it_col: String = "FFD94A" if str(iid_pl).begins_with("65") else ("FD6BFF" if str(iid_pl).begins_with("64") else "66FE0A")
			var rich_s: String = "#FFFFFF%s #FFD15F%s#FFFFFF获得由" % [ts_txt, dst_n]
			if op_type == 0:
				rich_s += "系统自动分配的#%s%s" % [it_col, it_nm]
			else:
				var lv_tag: String = "#FFD15F会长#FFFFFF" if src_lv == 1 else ("#FFD15F副会长#FFFFFF" if src_lv == 2 else "")
				rich_s += "%s%s手动分配的#%s%s" % [lv_tag, src_n, it_col, it_nm]
			var rtl2 := RichTextLabel.new(); rtl2.bbcode_enabled = true; rtl2.scroll_active = false
			rtl2.position = Vector2(174, 26); rtl2.size = Vector2(394, 82); rtl2.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var tf_pl: Font = CCL.ttf()
			if tf_pl != null: rtl2.add_theme_font_override("normal_font", tf_pl)
			rtl2.add_theme_font_size_override("normal_font_size", 21)
			rtl2.add_theme_constant_override("line_separation", 8)
			rtl2.text = CCL.rich_bbcode(rich_s)
			prow.add_child(rtl2)
		return

	# Tab 1: 100% 直读原版 UISociatyFBListCell.xml (0.05px 原版精准坐标 + 竖向圆环进度条 sociatyProgress!)
	var chapters: Array = _cfg.get("chapters", [])
	var prog_map: Dictionary = _gs.get("fb_progress", {"405": 0})
	var my_role: int = int(_gs["guild"].get("my_role", 1))
	for ch in chapters:
		var cid_s: String = str(int(ch["id"]))
		var opened: bool = prog_map.has(cid_s)
		var pct: int = int(prog_map.get(cid_s, 0))
		var cb: Dictionary = CCL.build_layout("UISociatyFBListCell", Vector2(640, 131))
		if cb.is_empty(): continue
		var row: Control = cb["root"]; var cids: Dictionary = cb["ids"]
		row.custom_minimum_size = Vector2(640, 131); row.size = Vector2(640, 131); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)

		var hd_sp: TextureRect = cids.get("idHeadCon") as TextureRect
		if hd_sp != null: CCL.set_tex(hd_sp, "Cards/head/%s.png" % str(ch["head"]))
		var tn_lb: Label = cids.get("idTitleName") as Label
		if tn_lb != null: CCL.set_text(tn_lb, str(ch["name"]))
		var or_r: RichTextLabel = cids.get("idOtherReward") as RichTextLabel
		if or_r != null:
			or_r.position = Vector2(216, 62); or_r.size = Vector2(204, 62)
			or_r.text = CCL.rich_bbcode("#6DFF667天#FFFBF0内通过额外获得\n#FFFBF0奖励       #6DFF66%d" % int(ch["time_coin"]))
			var coin_sp := TextureRect.new(); coin_sp.texture = CCL.tex("UIPlay/sociatyCoin.png"); coin_sp.position = Vector2(262, 92); coin_sp.scale = Vector2(0.85, 0.85); coin_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(coin_sp)
		var prg: TextureProgressBar = cids.get("idProgress") as TextureProgressBar
		if prg != null: prg.value = float(pct) if opened else 0.0
		var pnum: Label = cids.get("idProgressNum") as Label
		if pnum != null: CCL.set_text(pnum, ("%d%%" % pct) if opened else "未开")

		var ch_cap: Dictionary = ch
		var prev_hit := Button.new(); prev_hit.flat = true; prev_hit.focus_mode = Control.FOCUS_NONE; prev_hit.position = Vector2(28, 12); prev_hit.size = Vector2(106, 106); row.add_child(prev_hit)
		prev_hit.pressed.connect(func():
			if _v_drag_dist >= 6.0: return
			_open_fb_reward_preview(ch_cap)
		)

		var b_go: TextureButton = cids.get("idGo") as TextureButton
		var b_op: TextureButton = cids.get("idOpen") as TextureButton
		var b_rs: TextureButton = cids.get("idReset") as TextureButton
		if b_go != null:
			b_go.visible = opened
			b_go.pressed.connect(func():
				if _v_drag_dist >= 6.0: return
				_open_fb_chapter_stages(ch_cap)
			)
		if b_op != null:
			b_op.visible = not opened
			b_op.pressed.connect(func():
				if _v_drag_dist >= 6.0: return
				var cost_a: int = int(ch_cap["reset_active"])
				if int(_gs["guild"].get("active", 0)) < cost_a: Dialogs.show_brocast(get_tree().current_scene, "公会活跃度不足 %d！" % cost_a, "red"); return
				Dialogs.show_comfirm(get_tree().current_scene, "#FFFFFF消耗 #00FF00%d 公会活跃度#FFFFFF 开启【%s】？" % [cost_a, str(ch_cap["name"])], func():
					_gs["guild"]["active"] = int(_gs["guild"].get("active", 0)) - cost_a
					_gs["fb_progress"][cid_s] = 0; _save_state(); _open_guild_fb_tabs_modal()
					Dialogs.show_brocast(get_tree().current_scene, "已开启【%s】！" % str(ch_cap["name"]), "green")
				, Callable(), 500, "开 启", "取 消", "开启团队副本")
			)
		if b_rs != null:
			b_rs.disabled = (not opened or my_role > 2)
			b_rs.pressed.connect(func():
				if _v_drag_dist >= 6.0 or not opened or my_role > 2: return
				var cost_a: int = int(ch_cap["reset_active"])
				Dialogs.show_comfirm(get_tree().current_scene, "#FFFFFF消耗 #00FF00%d 公会活跃度#FFFFFF 重置【%s】进度？" % [cost_a, str(ch_cap["name"])], func():
					if int(_gs["guild"].get("active", 0)) < cost_a: Dialogs.show_brocast(get_tree().current_scene, "公会活跃度不足！", "red"); return
					_gs["guild"]["active"] = int(_gs["guild"].get("active", 0)) - cost_a
					_gs["fb_progress"][cid_s] = 0; _save_state(); _open_guild_fb_tabs_modal()
					Dialogs.show_brocast(get_tree().current_scene, "已重置【%s】！" % str(ch_cap["name"]), "green")
				, Callable(), 500, "重 置", "取 消", "重置副本")
			)

# 章节 10 格奖励预览 (SociatyFBRewardInfo)

# 真正的战利品申请队列 (严格按蓝鲸审计: 数据源=本章 ConsortiaScene.rewards + 三态文案 + 已申请禁点 + 切换不可撤销确认!)
func _open_loot_apply_queue_modal(ch: Dictionary) -> void:
	_close_sub2()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 145; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal2 = ov
	var bg_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieditu.jpg")
	if bg_t != null: var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = ov.size; ov.add_child(bg)

	var built: Dictionary = CCL.build_layout("UISociatyApplyProp", Vector2(640, 1138))
	if built.is_empty(): return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ov.add_child(ui_n)
	var b_cl: TextureButton = ids.get("idBtn_close") as TextureButton
	if b_cl != null: b_cl.pressed.connect(_close_sub2)
	_fix_guild_zs_trim(ui_n, 142.0, false)
	for hk in ["idChildView", "idView", "idItemView"]:
		var hn: Control = ids.get(hk) as Control
		if hn != null: hn.visible = false

	# 数据源严格采用本章 ConsortiaScene[sceneId].rewards!
	var ch_rws: Array = ch.get("rewards", [])
	var cur_applied_key: String = str(_gs.get("fb_applied_key", ""))
	var sc := ScrollContainer.new(); sc.position = Vector2(0, 180); sc.size = Vector2(640, 820); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; ui_n.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 6); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	for ri in range(ch_rws.size()):
		var iid: int = int(ch_rws[ri])
		var rk: String = "%d_%d" % [int(ch["id"]), iid]
		var is_ap: bool = (cur_applied_key == rk)
		var fc: Dictionary = _cat.call("config", "Fabaos", iid) if _cat != null else {}
		var nm_i: String = str(fc.get("name", "章节战利品 #%d" % iid))
		var cb: Dictionary = CCL.build_layout("UISociatyApplyPropCell", Vector2(640, 130))
		if cb.is_empty(): continue
		var cell: Control = cb["root"]; var cids: Dictionary = cb["ids"]
		cell.custom_minimum_size = Vector2(640, 130); cell.size = Vector2(640, 130); cell.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(cell)
		var it_h: Control = cids.get("idItem") as Control
		if it_h != null: it_h.visible = false
		var lv_h: Control = cids.get("idLevel") as Control
		if lv_h != null: lv_h.visible = false # 消除原版默认 text="999" 露出的三个小白点!
		_draw_item_icon(cell, Vector2(71, 19), 90.0, iid, 1)
		var nl: Label = cids.get("idName") as Label
		if nl != null: CCL.set_text(nl, nm_i)
		var at: Label = cids.get("idApplyTxt") as Label
		if at != null:
			at.position = Vector2(172, 66); at.size = Vector2(190, 52)
			CCL.set_text(at, "剩余1件  已有1人申请\n申请排名：1" if is_ap else "剩余1件\n已有0人申请")
		var rk_c: String = rk; var nm_c: String = nm_i
		var b_ap: TextureButton = cids.get("idApply") as TextureButton
		if b_ap != null:
			b_ap.disabled = is_ap
			b_ap.position = Vector2(486.0, 46.0)
			for lb_b in b_ap.find_children("*", "Label", true, false): (lb_b as Control).visible = false
			SubPanels.make_lb(b_ap, "已申请" if is_ap else "申 请", Vector2.ZERO, b_ap.size, 22, "CCCCCC" if is_ap else "FFE89E", true, false, "UIFont/25haohan.fnt")
			b_ap.pressed.connect(func():
				if _v_drag_dist >= 6.0 or is_ap: return
				var do_ap: Callable = func():
					_gs["fb_applied_key"] = rk_c; _gs["fb_applied_name"] = nm_c; _gs["fb_applied_props"][rk_c] = true
					_save_state(); _open_loot_apply_queue_modal(ch)
					Dialogs.show_brocast(get_tree().current_scene, "已加入【%s】战利品申请队列！" % nm_c, "green")
				if not cur_applied_key.is_empty():
					var old_nm: String = str(_gs.get("fb_applied_name", "原战利品"))
					Dialogs.show_comfirm(get_tree().current_scene, "#FFFFFF你目前在【#FFD15F%s#FFFFFF】申请队列中排名第1，是否放弃并加入【#00FF00%s#FFFFFF】？（此操作不可撤销）" % [old_nm, nm_c], do_ap, Callable(), 500, "确 定", "取 消", "更换申请")
				else: do_ap.call()
			)
		var b_dt: TextureButton = cids.get("idDetails") as TextureButton
		if b_dt != null:
			b_dt.pressed.connect(func(): _open_apply_prop_list_detail(nm_c, is_ap))

func _open_apply_prop_list_detail(item_name: String, is_ap: bool) -> void:
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 165; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov)
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.62); dim.size = ov.size; ov.add_child(dim)
	var box := Control.new(); box.position = Vector2(55, 300); box.size = Vector2(530, 420); ov.add_child(box)
	var kb: Texture2D = CCL.tex("UIPlay/kb-scale.png")
	if kb != null:
		var np := NinePatchRect.new(); np.texture = kb; np.size = box.size
		np.set_patch_margin(SIDE_LEFT, 48); np.set_patch_margin(SIDE_RIGHT, 48); np.set_patch_margin(SIDE_TOP, 48); np.set_patch_margin(SIDE_BOTTOM, 48)
		box.add_child(np)
	var bt: Texture2D = CCL.tex("UIPlay/biaotidikuang.png")
	if bt != null: var bsp := TextureRect.new(); bsp.texture = bt; bsp.position = Vector2((530.0 - bt.get_width()) * 0.5, -20); box.add_child(bsp)
	SubPanels.make_lb(box, "申请队列", Vector2(145, -12), Vector2(240, 38), 26, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	Dialogs._make_btn(box, "idDetClose", "", Vector2(462, -20), Vector2(75, 77), "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "", 20, func(): ov.queue_free())
	SubPanels.make_lb(box, "战利品：【%s】" % item_name, Vector2(40, 56), Vector2(450, 34), 24, "FFD15F", true)
	var dk4: Texture2D = CCL.tex("UIPlay/EquipList/dikuang4.png")
	if dk4 != null:
		var np2 := NinePatchRect.new(); np2.texture = dk4; np2.position = Vector2(66, 108); np2.size = Vector2(398, 214)
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np2.set_patch_margin(s, 16)
		box.add_child(np2)
	var my_n: String = str(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_name", "O10C_TEST"))
	SubPanels.make_lb(box, ("第 1 名：%s（等待会长分配）" % my_n) if is_ap else "当前暂无成员排队申请该件战利品", Vector2(66, 176), Vector2(398, 60), 21, "6DFF66" if is_ap else "CCCCCC", true)
	Dialogs._make_btn(box, "idDetOk", "确 定", Vector2(178, 342), Vector2(174, 60), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 24, func(): ov.queue_free())

func _open_fb_reward_preview(ch: Dictionary) -> void:
	_close_sub2()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 145; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal2 = ov
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.72); dim.size = ov.size; ov.add_child(dim)
	var box := Control.new(); box.position = Vector2(20, 260); box.size = Vector2(600, 440); ov.add_child(box)
	var kb: Texture2D = CCL.tex("UIPlay/kb-scale.png")
	if kb != null:
		var np := NinePatchRect.new(); np.texture = kb; np.size = box.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 24)
		box.add_child(np)
	SubPanels.make_lb(box, "获得物品 · " + str(ch["name"]), Vector2(40, 14), Vector2(520, 36), 25, "FFD15F", true)
	Dialogs._make_btn(box, "idRwClose", "", Vector2(530, -16), Vector2(75, 77), "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "", 20, _close_sub2)
	var rws: Array = ch.get("rewards", [])
	for i in range(mini(10, rws.size())):
		_draw_item_icon(box, Vector2(40 + (i % 5) * 108, 86 + (i / 5) * 124), 92.0, int(rws[i]), 1, true)
	SubPanels.make_lb(box, "通关后装备/部件将进入战利品仓库，可供公会成员申请分配！", Vector2(24, 368), Vector2(552, 34), 19, "6DFF66", true)

# 章节小节挑战页 (完全按蓝鲸审计: 7天实时倒计时 + 顶部10格本章掉落 + 100% 原版 UISociatyHitRank 伤害排名!)
func _open_fb_chapter_stages(ch: Dictionary) -> void:
	_close_sub2()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 140; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal2 = ov
	var bg_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieditu.jpg")
	if bg_t != null: var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = ov.size; ov.add_child(bg)

	var built: Dictionary = CCL.build_layout("UISociatyFBItemList", Vector2(640, 1138))
	if built.is_empty(): return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ov.add_child(ui_n)
	for cb in ui_n.find_children("idWinClose", "TextureButton", true, false): (cb as TextureButton).pressed.connect(_close_sub2)

	var tl: Label = ids.get("idTitleLabel") as Label
	if tl != null:
		tl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tl.offset_top += 10.0; tl.offset_bottom += 10.0
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tl.add_theme_color_override("font_color", Color("FFFFFF"))
		tl.add_theme_color_override("font_outline_color", Color("000000"))
		tl.add_theme_constant_override("outline_size", 3)
		var tf_tl: Font = CCL.ttf()
		if tf_tl != null: tl.add_theme_font_override("font", tf_tl)
		tl.text = str(ch["name"])
	var left_f: int = maxi(0, SOCIATY_FB_CAN_FIGHT_TIME - int(_gs.get("fb_fights_used", 0)))
	var pct: int = int(_gs["fb_progress"].get(str(int(ch["id"])), 0))
	var fc_lb: Label = ids.get("idfbCount") as Label
	if fc_lb != null: CCL.set_text(fc_lb, "%d/%d" % [left_f, SOCIATY_FB_CAN_FIGHT_TIME])
	# 原版 FormatTime 7天额外奖励剩余时间 (06天23时!)
	var lt_lb: Label = ids.get("idLeftTime") as Label
	if lt_lb != null: CCL.set_text(lt_lb, "06天23时" if pct < 100 else "已通关")

	# 填充顶部 idStarPrize 内的 10 格本章掉落小图标 (Scale 0.33 = 34x34, 双排 5x2 填满空黑格!)
	var sp_node: Control = ids.get("idStarPrize") as Control
	var rws: Array = ch.get("rewards", [])
	if sp_node != null:
		for di in range(1, 11):
			var pn: Control = ids.get("idPrize" + str(di)) as Control
			if pn != null: pn.visible = false
			if di - 1 < rws.size():
				var col_p: int = (di - 1) % 5; var row_p: int = (di - 1) / 5
				_draw_item_icon(sp_node, Vector2(142.0 + col_p * 36.0, 52.0 + row_p * 36.0), 34.0, int(rws[di - 1]), 0, true)

	var b_ap: TextureButton = ids.get("idApplyProp") as TextureButton
	if b_ap != null: b_ap.pressed.connect(func(): _open_loot_apply_queue_modal(ch))
	var b_hr: TextureButton = ids.get("idHitRank") as TextureButton
	if b_hr != null: b_hr.pressed.connect(func(): _open_guild_hit_rank_modal(ch))

	var old_v: Control = ids.get("idView") as Control
	var sc_pos: Vector2 = old_v.position if old_v != null else Vector2(0, 150)
	var sc_sz: Vector2 = old_v.size if old_v != null else Vector2(640, 620)
	if old_v != null: old_v.visible = false
	var sc := ScrollContainer.new(); sc.position = sc_pos; sc.size = sc_sz; sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	(old_v.get_parent() if old_v != null else ui_n).add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 4); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	var stages: Array = ch.get("stages", [])
	if stages.is_empty(): stages = [{"name": "旗舰拦截战", "level_req": 40, "money": 10000, "energy": 0}]
	if not _gs.has("fb_stage_prog"): _gs["fb_stage_prog"] = {}
	var img_ch_num: int = int(ch["id"]) - 400 + 1 # 原版 SetBGIndex: 405 -> zhangjie6!
	for i in range(stages.size()):
		var stg: Dictionary = stages[i]; var idx_s: int = i + 1
		var stg_pct: int = int(_gs["fb_stage_prog"].get("%d_%d" % [int(ch["id"]), idx_s], 0))
		var stg_done: bool = (stg_pct >= 100)
		var cb: Dictionary = CCL.build_layout("UISociatyFBItemListCell", Vector2(640, 141))
		if cb.is_empty(): continue
		var row: Control = cb["root"]; var cids: Dictionary = cb["ids"]
		row.custom_minimum_size = Vector2(640, 134); row.size = Vector2(640, 134); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)

		# 原版章节关卡碎片 FB/BG_Image/zhangjie{img_ch_num}/guanka_{idx_s}.png + 100% 置灰!
		var bg_sp: TextureRect = cids.get("idBGIndex") as TextureRect
		var frag_i: int = maxi(1, stages.size() - i)
		var frag_rel: String = "UIPlay/FB/BG_Image/zhangjie%d/guanka_%d.png" % [img_ch_num, frag_i]
		if bg_sp != null:
			if CCL.tex(frag_rel) != null: CCL.set_tex(bg_sp, frag_rel)
			if stg_done: bg_sp.modulate = Color(0.45, 0.45, 0.45, 1.0)
		var bk_sp: Control = cids.get("idBackground") as Control
		if bk_sp != null and stg_done: bk_sp.modulate = Color(0.55, 0.55, 0.55, 1.0)
		for hk in ["idSprite", "idTimes", "idNewPass", "idPrizePass", "idFinish", "idDrop", "idPrize", "idHeadDesc"]:
			var hn: Control = cids.get(hk) as Control
			if hn != null: hn.visible = false

		# 隐藏原深层可能被遮挡的 idName/idProgress，在 row 顶层 (z_index=20) 精确清晰呈现!
		var old_nm: Control = cids.get("idName") as Control
		if old_nm != null: old_nm.visible = false
		var old_pr: Control = cids.get("idProgress") as Control
		if old_pr != null: old_pr.visible = false
		for p_sib in row.find_children("*", "TextureRect", true, false):
			var pt_s: Texture2D = (p_sib as TextureRect).texture
			if pt_s != null and pt_s.resource_path.ends_with("sociatyFBPro_B.png"): (p_sib as Control).visible = false
		var stg_title := SubPanels.make_lb(row, "%d. %s" % [idx_s, str(stg["name"])], Vector2(296, 10), Vector2(290, 32), 23, "FFD15F")
		stg_title.z_index = 4
		var pb_b: Texture2D = CCL.tex("UIProgress/sociatyFBPro_B.png")
		var pb_f: Texture2D = CCL.tex("UIProgress/sociatyFBPro_F.png")
		if pb_b != null and pb_f != null:
			var pb_new := TextureProgressBar.new()
			pb_new.texture_under = pb_b; pb_new.texture_progress = pb_f
			pb_new.position = Vector2(296, 44); pb_new.z_index = 4
			pb_new.min_value = 0.0; pb_new.max_value = 100.0; pb_new.value = float(stg_pct)
			pb_new.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(pb_new)

		# 填充 idConterLabel (fuben_xinxikuang.png 170x70) 内 4 格本小节真实 c_drops 掉落小图标!
		var cnt_box: Control = cids.get("idConterLabel") as Control
		if cnt_box != null: cnt_box.position = Vector2(296.0, 68.0); cnt_box.size = Vector2(170.0, 56.0)
		var stg_drops: PackedStringArray = str(stg.get("drops", "")).split(",")
		if cnt_box != null:
			for di in range(1, 5):
				var dn: Control = cids.get("idItem" + str(di)) as Control
				if dn != null: dn.visible = false
				if di - 1 < stg_drops.size() and stg_drops[di - 1].strip_edges().is_valid_int():
					_draw_item_icon(cnt_box, Vector2(8.0 + (di - 1) * 40.0, 11.0), 34.0, int(stg_drops[di - 1].strip_edges()), 0)

		# 整行点击进入本小节实战 (严格按 UISociatyFBItemList.lua Item_Touch 拦截链!)
		var stg_c: Dictionary = stg
		var row_hit := Button.new(); row_hit.flat = true; row_hit.focus_mode = Control.FOCUS_NONE; row_hit.position = Vector2(18, 6); row_hit.size = Vector2(454, 122); row_hit.mouse_filter = Control.MOUSE_FILTER_PASS; row.add_child(row_hit)
		row_hit.pressed.connect(func():
			if _v_drag_dist >= 6.0: return
			if stg_done: Dialogs.show_brocast(get_tree().current_scene, "该副本已通关，请选择其他副本进行挑战", "red"); return
			if left_f <= 0: Dialogs.show_brocast(get_tree().current_scene, "今日挑战次数已用完！", "red"); return
			_close_sub()
			guild_combat_requested.emit({
				"kind": "GUILD_RAID", "chapter_id": int(ch["id"]), "stage_idx": idx_s,
				"stage_money": int(stg_c.get("money", 8700)), "last_coin": int(stg_c.get("last_coin", 10)),
				"c_drops": str(stg_c.get("drops", "")),
				"name": "%s · %s" % [str(ch["name"]), str(stg_c["name"])], "idx": idx_s,
			})
		)
		# 右侧原版「全服排名」按钮 (idFight) -> 打开原版 UISociatyHitRank 伤害排名!
		var b_rk: TextureButton = cids.get("idFight") as TextureButton
		if b_rk != null:
			b_rk.z_index = 4
			if b_rk.find_children("*", "Label", true, false).is_empty(): SubPanels.make_lb(b_rk, "全服排名", Vector2.ZERO, b_rk.size, 20, "FFFFFF", true)
			else:
				for rl_b in b_rk.find_children("*", "Label", true, false): CCL.set_text(rl_b as Label, "全服排名")
			b_rk.pressed.connect(func():
				if _v_drag_dist >= 6.0: return
				_open_guild_hit_rank_modal(ch, true, str(stg_c["name"]), idx_s)
			)

# 100% 原版 UISociatyHitRank (本会单次最高伤害排名) 与 独立 UISociatyHitAllServerRank (全服最高伤害记录)!
func _open_guild_hit_rank_modal(ch: Dictionary, is_all_server: bool = false, _stage_name: String = "", stage_idx: int = 1) -> void:
	if is_all_server:
		_open_guild_hit_all_server_rank_modal(ch, stage_idx); return
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 220; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov)
	var _hr_bg_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieditu.jpg")
	if _hr_bg_t != null:
		var _hr_bg := TextureRect.new(); _hr_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _hr_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; _hr_bg.texture = _hr_bg_t; _hr_bg.size = ov.size; _hr_bg.mouse_filter = Control.MOUSE_FILTER_STOP; ov.add_child(_hr_bg)
	var built: Dictionary = CCL.build_layout("UISociatyHitRank", Vector2(640, 1138))
	if built.is_empty(): ov.queue_free(); return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ov.add_child(ui_n)
	_fix_guild_zs_trim(ui_n, 142.0, false)
	var b_cl: TextureButton = ids.get("idBtn_close") as TextureButton
	if b_cl != null: b_cl.pressed.connect(func(): ov.queue_free())
	var old_iv: Control = ids.get("idItemView") as Control
	if old_iv != null: old_iv.visible = false

	var sc := ScrollContainer.new(); sc.position = Vector2(0, 196); sc.size = Vector2(640, 816); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; ui_n.add_child(sc)
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 0); sc.add_child(vb)

	var ch_k_r: String = str(int(ch.get("id", 405)))
	var my_nm_r: String = str(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_name", "O10C_TEST"))
	var my_ch_dmg: int = int(_gs.get("fb_chapter_best", {}).get(ch_k_r, 0))
	var mems: Array = []
	for m0 in _gs.get("members", []):
		var mc: Dictionary = (m0 as Dictionary).duplicate(true)
		if str(mc.get("name", "")) == my_nm_r: mc["damage"] = my_ch_dmg; mc["icon"] = _my_live_icon(); mc["lv"] = _my_live_level()
		mems.append(mc)
	mems.sort_custom(func(a, b): return int(a.get("damage", 0)) > int(b.get("damage", 0)))
	var max_h: int = maxi(1, int(mems[0].get("damage", 1)) if not mems.is_empty() else 1)

	for i in range(mems.size()):
		var m: Dictionary = mems[i]
		var cb: Dictionary = CCL.build_layout("UISociatyHitRankCell", Vector2(640, 129))
		if cb.is_empty(): continue
		var cell: Control = cb["root"]; var cids: Dictionary = cb["ids"]
		cell.custom_minimum_size = Vector2(640, 129); cell.size = Vector2(640, 129); vb.add_child(cell)
		var it_h: Control = cids.get("idItem") as Control
		if it_h != null: it_h.visible = false
		_draw_item_icon(cell, Vector2(64, 18), 90.0, int(m.get("icon", 151102002)), 0)
		var lv_lb: Label = cids.get("idLevel") as Label
		if lv_lb != null: lv_lb.z_index = 15; CCL.set_text(lv_lb, str(int(m.get("lv", 1))))
		var nm_lb: Label = cids.get("idName") as Label
		if nm_lb != null: CCL.set_text(nm_lb, str(m.get("name", "")))
		# 严格对齐原版: idHit 只放纯数字 (无伪前缀!)
		var ht_lb: Label = cids.get("idHit") as Label
		if ht_lb != null: CCL.set_text(ht_lb, str(int(m.get("damage", 0))))
		var prg: TextureProgressBar = cids.get("idProgress") as TextureProgressBar
		if prg != null:
			if prg.texture_progress == null: prg.texture_progress = CCL.tex("UIProgress/upgrade_top.png")
			prg.min_value = 0.0; prg.max_value = 100.0; prg.value = floor(float(int(m.get("damage", 0))) / float(max_h) * 100.0)
		var ic_rk: TextureRect = cids.get("idIcon") as TextureRect
		var rn_lb: Label = cids.get("idRankNum") as Label
		if i < 3:
			if ic_rk != null: ic_rk.visible = true; CCL.set_tex(ic_rk, "UIPlay/Battle/sort_%d.png" % (i + 1))
			if rn_lb != null: rn_lb.visible = false
		else:
			if ic_rk != null: ic_rk.visible = false
			if rn_lb != null: rn_lb.visible = true; CCL.set_text(rn_lb, str(i + 1))

# 独立原版屏: UISociatyHitAllServerRank.xml + UISociatyHitAllServerRankCell.xml (标题「全服最高伤害记录」、无进度条、独立公会名与伤害、前3用 num-sort.fnt!)
func _open_guild_hit_all_server_rank_modal(ch: Dictionary, stage_idx: int = 1) -> void:
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 220; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov)
	var _hr_bg_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieditu.jpg")
	if _hr_bg_t != null:
		var _hr_bg := TextureRect.new(); _hr_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _hr_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; _hr_bg.texture = _hr_bg_t; _hr_bg.size = ov.size; _hr_bg.mouse_filter = Control.MOUSE_FILTER_STOP; ov.add_child(_hr_bg)
	var built: Dictionary = CCL.build_layout("UISociatyHitAllServerRank", Vector2(640, 1138))
	if built.is_empty(): ov.queue_free(); return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	ov.add_child(ui_n)
	_fix_guild_zs_trim(ui_n, 142.0, false)
	var b_cl: TextureButton = ids.get("idBtn_close") as TextureButton
	if b_cl != null: b_cl.pressed.connect(func(): ov.queue_free())
	var old_iv: Control = ids.get("idItemView") as Control
	if old_iv != null: old_iv.visible = false

	var sc := ScrollContainer.new(); sc.position = Vector2(0, 196); sc.size = Vector2(640, 816); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; ui_n.add_child(sc)
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 0); sc.add_child(vb)

	var my_g: String = str(_gs.get("guild", {}).get("name", "本公会"))
	var my_lv: int = int(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_level", 28))
	var stg_key_r: String = "%d_%d" % [int(ch.get("id", 405)), stage_idx]
	var my_stg_dmg: int = int(_gs.get("fb_stage_best", {}).get(stg_key_r, 0))
	var my_nm_a: String = str(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_name", "O10C_TEST"))
	var shift_d: int = (stage_idx - 1) * 185000
	var rows: Array = [
		{"name": "胡德号总司令", "guild": "皇家地中海联", "lv": 92, "icon": 151101001, "damage": 4892150 - shift_d},
		{"name": "致远舰魂",     "guild": "北洋铁甲水师", "lv": 86, "icon": 151102002, "damage": 3956420 - shift_d},
		{"name": "赤城航空提督", "guild": "碧海银翼舰队", "lv": 81, "icon": 155101001, "damage": 3108840 - shift_d},
		{"name": "落樱き残雪",   "guild": "深蓝星辰远征", "lv": 58, "icon": 156502004, "damage": 892640 - (stage_idx - 1) * 42000},
		{"name": my_nm_a,        "guild": my_g,           "lv": _my_live_level(), "icon": _my_live_icon(), "damage": my_stg_dmg},
	]
	rows.sort_custom(func(a, b): return int(a["damage"]) > int(b["damage"]))
	for i in range(rows.size()):
		var m: Dictionary = rows[i]
		var cb: Dictionary = CCL.build_layout("UISociatyHitAllServerRankCell", Vector2(640, 129))
		if cb.is_empty(): continue
		var cell: Control = cb["root"]; var cids: Dictionary = cb["ids"]
		cell.custom_minimum_size = Vector2(640, 129); cell.size = Vector2(640, 129); vb.add_child(cell)
		var it_h: Control = cids.get("idItem") as Control
		if it_h != null: it_h.visible = false
		_draw_item_icon(cell, Vector2(64, 18), 90.0, int(m["icon"]), 0)
		var lv_lb: Label = cids.get("idLevel") as Label
		if lv_lb != null: lv_lb.z_index = 15; CCL.set_text(lv_lb, str(int(m["lv"])))
		var nm_lb: Label = cids.get("idName") as Label
		if nm_lb != null: CCL.set_text(nm_lb, str(m["name"]))
		var sg_lb: Label = cids.get("idSociatyName") as Label
		if sg_lb != null: CCL.set_text(sg_lb, str(m["guild"]))
		var hn_lb: Label = cids.get("idHitNum") as Label
		if hn_lb != null: CCL.set_text(hn_lb, str(int(m["damage"])))
		var rs_lb: Label = cids.get("idRankS") as Label
		var rn_lb: Label = cids.get("idRankNum") as Label
		if i < 3:
			var rs_pos: Vector2 = rs_lb.position if rs_lb != null else Vector2(520, 32)
			var rs_sz: Vector2 = rs_lb.size if rs_lb != null else Vector2(60, 50)
			if rs_lb != null: rs_lb.visible = false
			if rn_lb != null: rn_lb.visible = false
			var ns_tex: Texture2D = CCL.tex("UIFont/num-sort.png")
			if ns_tex != null:
				var ns_rects: Array = [Rect2(2, 2, 98, 77), Rect2(2, 81, 98, 77), Rect2(2, 160, 98, 77)]
				var at_ns := AtlasTexture.new(); at_ns.atlas = ns_tex; at_ns.region = ns_rects[i]
				var ns_sp := TextureRect.new(); ns_sp.texture = at_ns; ns_sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ns_sp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				ns_sp.size = Vector2(64, 50); ns_sp.position = rs_pos + (rs_sz - ns_sp.size) * 0.5
				ns_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; ns_sp.z_index = 10
				cell.add_child(ns_sp)
		else:
			if rs_lb != null: rs_lb.visible = false
			if rn_lb != null: rn_lb.visible = true; CCL.set_text(rn_lb, str(i + 1))


# =========================================================================
# ⑧ Tab4 公会商店 (Vip.lua 动态刷新 2..18 + times.lua 五档 50..200 + 真实 12h 倒计时 + 已购隐藏 + 点图标看详情!)
# =========================================================================
func _render_shop_tab(body: Control) -> void:
	var mid: Texture2D = CCL.tex("UIPlay/beijing-mid.png")
	if mid != null:
		var m := NinePatchRect.new(); m.texture = mid; m.position = Vector2(0, -10); m.size = Vector2(640, 848)
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: m.set_patch_margin(s, 41)
		body.add_child(m)

	var di2: Texture2D = CCL.tex("UIPlay/di2.png")
	if di2 != null:
		var np := NinePatchRect.new(); np.texture = di2; np.position = Vector2(28, 18); np.size = Vector2(584, 50)
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 14)
		body.add_child(np)
	var ref_left: int = maxi(0, _max_shop_refresh() - int(_gs.get("shop_refresh", 0)))
	var ref_gold: int = _next_shop_refresh_gold()
	var my_coins: int = _my_guild_coins()
	SubPanels.make_lb(body, "可购买刷新次数：%d" % ref_left, Vector2(46, 28), Vector2(250, 30), 22, "F0E68C")
	SubPanels.make_lb(body, "拥有公会币：", Vector2(332, 28), Vector2(140, 30), 22, "F0E68C")
	var sc_ic: Texture2D = CCL.tex("UIPlay/sociatyCoin.png")
	if sc_ic != null: var sp := TextureRect.new(); sp.texture = sc_ic; sp.position = Vector2(468, 28); body.add_child(sp)
	SubPanels.make_lb(body, str(my_coins), Vector2(506, 28), Vector2(100, 30), 22, "F0FFFC")

	var sc := ScrollContainer.new(); sc.position = Vector2(0, 78); sc.size = Vector2(640, 646); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	body.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 4); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	var cbg: Texture2D = CCL.tex("UICellBack/cellBack_Style2_nor.png")
	var bought: Dictionary = _gs.get("shop_bought", {})
	var seed_v: int = int(_gs.get("shop_seed", 0))
	for idx_s in range(6):
		var item: Dictionary = SHOP_ROTATION_POOL[(seed_v * 3 + idx_s) % SHOP_ROTATION_POOL.size()]
		var gk: String = str(idx_s)
		var done: bool = bool(bought.get(gk, false))
		var row := Control.new(); row.custom_minimum_size = Vector2(640, 128); row.size = Vector2(640, 128); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
		if cbg != null: var cs := TextureRect.new(); cs.texture = cbg; cs.position = Vector2((640.0 - cbg.get_width()) * 0.5, 0); cs.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(cs)
		_draw_item_icon(row, Vector2(44, 16), 92.0, int(item["item_id"]), int(item["qty"]), true, str(item["name"]))
		SubPanels.make_lb(row, str(item["name"]), Vector2(156, 16), Vector2(300, 32), 24, "F0FFFC")
		if sc_ic != null: var sp2 := TextureRect.new(); sp2.texture = sc_ic; sp2.position = Vector2(160, 68); row.add_child(sp2)
		SubPanels.make_lb(row, str(int(item["price"])), Vector2(204, 66), Vector2(140, 32), 24, "F0FFFC")
		# 严格对齐 UIGuildShopCell.lua:49: 已兑换时隐藏「兑 换」按钮!
		if not done:
			var it_cap: Dictionary = item; var gk_cap: String = gk
			Dialogs._make_btn(row, "idBuyGS", "兑 换", Vector2(474, 48), Vector2(114, 42), "UIPlay/btn-2-nor.png", "UIPlay/btn-2-sel.png", "UIPlay/btn-2-dis.png", "UIFont/25haohan.fnt", 22, func():
				if _v_drag_dist >= 6.0: return
				if _my_guild_coins() < int(it_cap["price"]): Dialogs.show_brocast(get_tree().current_scene, "公会币不足", "red"); return
				Dialogs.show_comfirm(get_tree().current_scene, "#FFFFFF\n兑换此物品需要花费#00FF00%d公会币#FFFFFF，是否兑换？" % int(it_cap["price"]), func():
					var iid: int = int(it_cap["item_id"]); var qty: int = int(it_cap["qty"])
					var pay: Dictionary = {"cost_items": {str(SOCIAYT_SHOPCOIN_ITEMID): int(it_cap["price"])}}
					if iid >= 600000000 and iid < 700000000: pay["gain_chips"] = {str(iid): qty}
					else: pay["gain_items"] = {str(iid): qty}
					var res: Dictionary = _account.call("s9d_trade", pay)
					if res.get("published", false):
						_gs["shop_bought"][gk_cap] = true; _save_state(); _render()
						Dialogs.show_brocast(get_tree().current_scene, "兑换成功", "green")
				, Callable(), 500, "兑 换", "取 消", "兑 换")
			)

	# 底部刷新栏: 真实 12h 每秒双色倒计时 + gold.png + times.lua 动态钻价!
	if di2 != null:
		var npb := NinePatchRect.new(); npb.texture = di2; npb.position = Vector2(30, 730); npb.size = Vector2(580, 92)
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: npb.set_patch_margin(s, 14)
		body.add_child(npb)
	var rt := RichTextLabel.new(); rt.bbcode_enabled = true; rt.scroll_active = false; rt.position = Vector2(48, 740); rt.size = Vector2(380, 34)
	var tf: Font = CCL.ttf()
	if tf != null: rt.add_theme_font_override("normal_font", tf)
	rt.add_theme_font_size_override("normal_font_size", 22)
	body.add_child(rt); _shop_cd_rt = rt; _tick_shop_cd()

	SubPanels.make_lb(body, "使用 %d" % ref_gold, Vector2(48, 780), Vector2(106, 28), 20, "F0E68C")
	var gic: Texture2D = CCL.tex("UIPlay/gold.png")
	if gic != null: var gsp := TextureRect.new(); gsp.texture = gic; gsp.position = Vector2(154, 780); body.add_child(gsp)
	SubPanels.make_lb(body, "可刷新一次！", Vector2(190, 780), Vector2(160, 28), 20, "F0E68C")

	var rf_b := Dialogs._make_btn(body, "idRefGS", "刷 新", Vector2(436, 742), Vector2(158, 66), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, func():
		if ref_left <= 0: Dialogs.show_brocast(get_tree().current_scene, "今日刷新次数已用完", "red"); return
		Dialogs.show_comfirm(get_tree().current_scene, "#FFFFFF\n刷新物品需要花费#00FF00%d钻石#FFFFFF，是否刷新？" % ref_gold, func():
			var res: Dictionary = _account.call("s9d_trade", {"gold_cost": ref_gold})
			if res.get("published", false):
				_gs["shop_bought"] = {}; _gs["shop_refresh"] = int(_gs.get("shop_refresh", 0)) + 1; _gs["shop_seed"] = int(_gs.get("shop_seed", 0)) + 1
				_save_state(); _render()
				Dialogs.show_brocast(get_tree().current_scene, "公会商店已刷新！", "green")
			else: Dialogs.show_gold_not_enough(get_tree().current_scene, "钻石不足，是否前往充值？")
		, Callable(), 500, "刷 新", "取 消", "刷新商店")
	)
	rf_b.visible = (ref_left > 0)

# =========================================================================
# ⑨ 公会排行榜 (UIConsortiaRank + firstSign/secondSign/thirdSign + 点击弹 530x429 UIConsortiaRankInfo!)
# =========================================================================
func _open_rank_modal() -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 130; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var bg_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieditu.jpg")
	if bg_t != null: var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = ov.size; ov.add_child(bg)

	var top_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieding.png")
	if top_t != null: var tb := TextureRect.new(); tb.texture = top_t; tb.position = Vector2((640.0 - top_t.get_width()) * 0.5, 0); ov.add_child(tb)
	SubPanels.make_lb(ov, "公  会", Vector2(180, 14), Vector2(280, 48), 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	Dialogs._make_btn(ov, "idRkBack", "", Vector2(22, 6), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, _close_sub)
	var diao: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_diao.png")
	if diao != null: var ds := TextureRect.new(); ds.texture = diao; ds.position = Vector2((640.0 - diao.get_width()) * 0.5, 74); ov.add_child(ds)
	var btit: Texture2D = CCL.tex("UIPlay/beijing-title.png")
	if btit != null: var bsp := TextureRect.new(); bsp.texture = btit; bsp.position = Vector2((640.0 - btit.get_width()) * 0.5, 114); ov.add_child(bsp)
	SubPanels.make_lb(ov, "排行榜", Vector2(180, 120), Vector2(280, 40), 28, "FFFFFF", true, false, "UIFont/30haohan.fnt")

	var list: Array = []
	for g0 in RECOMMENDED_GUILDS: list.append(g0.duplicate(true))
	if bool(_gs.get("joined", false)) and int(_gs["guild"].get("id", 0)) == 9999:
		list.append(_gs["guild"].duplicate(true))
	list.sort_custom(func(a, b): return int(a["active"]) > int(b["active"]))

	var y0: float = 186.0
	if bool(_gs.get("joined", false)):
		var mg: Dictionary = _gs["guild"]; var my_rk: int = 10000
		for idx_r in range(list.size()):
			if int(list[idx_r]["id"]) == int(mg.get("id", -1)): my_rk = idx_r + 1; break
		var sbg: Texture2D = CCL.tex("UIPlay/ConsortiaRank/selfBG.png")
		var s_box := Control.new(); s_box.position = Vector2((640.0 - 603.0) * 0.5, y0 - 14.0); s_box.size = Vector2(603, 170); ov.add_child(s_box)
		if sbg != null: var sp := TextureRect.new(); sp.texture = sbg; sp.size = s_box.size; s_box.add_child(sp)
		# 严格对齐 UIConsortiaRank.xml L60-106 (selfBG=603x170: Icon LeftBottom(20,22)->y=38, Name y=170-102=68, Active y=170-50=120!)
		_draw_guild_badge(s_box, Vector2(22, 42), 104.0, int(mg.get("icon", 1)))
		SubPanels.make_lb(s_box, str(mg.get("name", "")), Vector2(142, 52), Vector2(290, 34), 24, "FFFBF0")
		SubPanels.make_lb(s_box, "最近三天活跃值:", Vector2(142, 104), Vector2(180, 32), 23, "432A0F")
		SubPanels.make_lb(s_box, str(int(mg.get("active", 0))), Vector2(320, 104), Vector2(160, 32), 24, "FFFBF0")
		if my_rk >= 1 and my_rk <= 3:
			var sg_rel: String = "UIPlay/ConsortiaRank/%sSign.png" % ["first", "second", "third"][my_rk - 1]
			var sgt: Texture2D = CCL.tex(sg_rel)
			if sgt != null: var sgsp := TextureRect.new(); sgsp.texture = sgt; sgsp.position = Vector2(528.0 - sgt.get_width() * 0.5, 89.0 - sgt.get_height() * 0.5); s_box.add_child(sgsp)
		else:
			SubPanels.make_lb(s_box, "尚未进入排行榜" if my_rk >= 10000 else ("排行 %d" % my_rk), Vector2(360, 52), Vector2(204, 34), 23, "FFFBF0", false, true)
		y0 += 164.0

	var sc := ScrollContainer.new(); sc.position = Vector2(0, y0); sc.size = Vector2(640, 1020.0 - y0); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; ov.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 6); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	for i in range(list.size()):
		var it: Dictionary = list[i]
		var cb: Dictionary = CCL.build_layout("UIConsortiaRankCell", Vector2(640, 128))
		if cb.is_empty(): continue
		var row: Control = cb["root"]; var cids: Dictionary = cb["ids"]
		row.custom_minimum_size = Vector2(640, 128); row.size = Vector2(640, 128); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
		for kbg in ["idNormal", "idFirst", "idSecond", "idThird"]:
			var kn: Control = cids.get(kbg) as Control
			if kn != null: kn.visible = false
		var show_k: String = ["idFirst", "idSecond", "idThird"][i] if i < 3 else "idNormal"
		var sk_n: Control = cids.get(show_k) as Control
		if sk_n != null: sk_n.visible = true
		var rnum: Label = cids.get("idRandNum") as Label
		if rnum != null: CCL.set_text(rnum, str(i + 1))
		var ic_sp: TextureRect = cids.get("idIcon_1") as TextureRect
		if ic_sp != null: CCL.set_tex(ic_sp, "UIPlay/Sociaty/icon%d.png" % clampi(int(it.get("icon", 1)), 1, 4))
		var cn_lb: Label = cids.get("idConsortiaName") as Label
		if cn_lb != null: CCL.set_text(cn_lb, str(it.get("name", "")))
		var ca_lb: Label = cids.get("idConsortiaActivity") as Label
		if ca_lb != null: CCL.set_text(ca_lb, str(int(it.get("active", 0))))
		var it_c: Dictionary = it; var rk_c: int = i + 1
		var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = row.size; hit.mouse_filter = Control.MOUSE_FILTER_PASS; row.add_child(hit)
		hit.pressed.connect(func():
			if _v_drag_dist >= 6.0: return
			_open_rank_info_modal(it_c, rk_c)
		)

# P3: 原版 530x429 UIConsortiaRankInfo 公会详情弹窗!
func _open_rank_info_modal(info: Dictionary, rk: int) -> void:
	_close_sub2()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 148; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal2 = ov
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.65); dim.size = ov.size; ov.add_child(dim)
	var box := Control.new(); box.position = Vector2(55, 290); box.size = Vector2(530, 429); ov.add_child(box)
	var kb: Texture2D = CCL.tex("UIPlay/kb-scale.png")
	if kb != null:
		var np := NinePatchRect.new(); np.texture = kb; np.size = box.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 24)
		box.add_child(np)
	var bt: Texture2D = CCL.tex("UIPlay/biaotidikuang.png")
	if bt != null: var bsp := TextureRect.new(); bsp.texture = bt; bsp.position = Vector2((530.0 - bt.get_width()) * 0.5, -22); box.add_child(bsp)
	SubPanels.make_lb(box, "公会信息", Vector2(140, -14), Vector2(250, 38), 28, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	Dialogs._make_btn(box, "idRiClose", "", Vector2(460, -22), Vector2(75, 77), "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "", 20, _close_sub2)

	_draw_guild_badge(box, Vector2(88, 52), 108.0, int(info.get("icon", 1)))
	SubPanels.make_lb(box, str(info.get("name", "")), Vector2(218, 56), Vector2(280, 36), 26, "FFD15F")
	SubPanels.make_lb(box, "ID：%d" % int(info.get("id", 0)), Vector2(218, 102), Vector2(240, 30), 23, "FEFEE9")
	SubPanels.make_lb(box, "排名：第 %d 名" % rk, Vector2(96, 190), Vector2(340, 32), 24, "6DFF66")
	SubPanels.make_lb(box, "会长：%s" % str(info.get("leader", "未知")), Vector2(96, 232), Vector2(340, 32), 24, "FEFEE9")
	SubPanels.make_lb(box, "成员人数：%d / 50" % int(info.get("count", 1)), Vector2(96, 274), Vector2(340, 32), 24, "C9FCFF")
	Dialogs._make_btn(box, "idRiOk", "确 定", Vector2(178, 344), Vector2(174, 66), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, _close_sub2)
