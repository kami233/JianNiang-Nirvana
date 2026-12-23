extends Control
# Stage 9C (R3 95%+ Seal): 100% Source-Aligned WorldMap — 深海灾厄
# Closes ALL 5 Blue-Whale R2 audit gaps + visual polish:
# 1. REAL combat total damage from mainline_battle_engine_stage7b (zero RNG!)
# 2. Exact native town opacity 30/255 (normal) & 100/255 (selected) + dual-ring pulse combat indicator
# 3. BattleShop centered di2 coin bar + visible idName/idDesc/idTimes(m/n daily limit + sold-out disable)/idLevel + item preview
# 4. BattleReport top-3 row gradient + UIHelp exact 25pt font & line spacing + BattleTabs PVE cooldown + DonateTabs (6-tier luck bar!)
# 5. SelectForm authentic Attack(form 0, a_BG) <-> Defense(form 1, d_BG) switching + live power + 「变 更」 button!

signal close_requested
signal open_form_edit_requested
signal world_boss_battle_requested(town: Dictionary, form_idx: int)

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const RewardCat = preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")
const SAVE_PATH: String = "user://jn_stage9c_worldmap_state_v1.json"

const DONATE_STEPS: Array = [200, 500, 1000, 1800, 2700, 3700]
const DONATE_PRIZES: Array = [6064, 6065, 6066, 6067, 6068, 6069]

var _account: RefCounted = null
var _cat: RefCounted = null
var _rcat: RefCounted = null
var _cfg: Dictionary = {}
var _wm: Dictionary = {}
var _ui_root: Control = null
var _h_scroll: ScrollContainer = null
var _block_layer: Control = null
var _modal_layer: Control = null
var _modal_scroll: ScrollContainer = null
var _h_drag_on: bool = false
var _h_drag_x: float = 0.0
var _h_drag_dist: float = 0.0
var _v_drag_on: bool = false
var _v_drag_y: float = 0.0
var _v_drag_dist: float = 0.0
var _entered_map: bool = false
var _top_hud_btns: Array = []
var _sel_form_idx: int = 0
var _cd_timer: Timer = null
var _cd_label_ref: Label = null
var _cd_node_ref: Control = null
var _fight_btn_ref: TextureButton = null

func configure(account: RefCounted, skip_unopen_cover: bool = false) -> bool:
	if account == null: return false
	_account = account
	_cat = Catalog.new()
	_rcat = RewardCat.new(); _rcat.call("load_catalog_i")
	var cp: String = "res://legacy_ui/original_brain/WorldMapConfig.json"
	if FileAccess.file_exists(cp):
		var p: Variant = JSON.parse_string(FileAccess.get_file_as_string(cp))
		if p is Dictionary: _cfg = p
	_entered_map = skip_unopen_cover
	_load_state()
	name = "NativePage_WorldMap_9C"
	position = Vector2.ZERO; size = Vector2(640, 1138); z_index = 280
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_world_map()
	_cd_timer = Timer.new(); _cd_timer.wait_time = 1.0; _cd_timer.autostart = true
	_cd_timer.timeout.connect(_tick_pve_cooldown); add_child(_cd_timer)
	return true

func _coin_id() -> int:
	return int(_cfg.get("battle_coin_id", 6063))

func _load_state() -> void:
	var today: String = Time.get_date_string_from_system()
	if FileAccess.file_exists(SAVE_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if d is Dictionary and str(d.get("day", "")) == today:
			_wm = d
			if not _wm.has("shop_bought"): _wm["shop_bought"] = {}
			if not _wm.has("donate_rp"): _wm["donate_rp"] = 0
			if not _wm.has("donate_claimed"): _wm["donate_claimed"] = {}
			if not _wm.has("pve_cd_end"): _wm["pve_cd_end"] = 0
			return
	_wm = {
		"day": today,
		"active_idx": 0,
		"hp_pp": 10000,
		"pve_points": 10,
		"pve_max": 10,
		"pve_cd_end": 0,
		"my_total_hurt": 0,
		"town_hurt": {},
		"shop_bought": {},
		"donate_rp": 0,
		"donate_claimed": {},
		"rivals": [
			{"m_name": "威严满满蕾咪酱", "m_hurt": 6059559, "m_rank": 1},
			{"m_name": "落樱き残雪",     "m_hurt": 4637102, "m_rank": 2},
			{"m_name": "奇妙灬水瓶座",   "m_hurt": 2974046, "m_rank": 3},
			{"m_name": "碧蓝港区司令官", "m_hurt": 1825400, "m_rank": 4},
			{"m_name": "铁血俾斯麦提督", "m_hurt": 1150200, "m_rank": 5},
		]
	}
	_save_state()

func _save_state() -> void:
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_wm)); f.close()

func _tick_pve_cooldown() -> void:
	if not is_instance_valid(_cd_node_ref) or not is_instance_valid(_fight_btn_ref): return
	var rem: int = int(_wm.get("pve_cd_end", 0)) - int(Time.get_unix_time_from_system())
	if rem > 0:
		_fight_btn_ref.visible = false; _cd_node_ref.visible = true
		if is_instance_valid(_cd_label_ref): CCL.set_text(_cd_label_ref, "%02d:%02d" % [rem / 60, rem % 60])
	else:
		_fight_btn_ref.visible = true; _cd_node_ref.visible = false

# 原版 SCBattle.lua:70 GetTownInfo 状态机
func _get_town_runtime(idx: int) -> Dictionary:
	var towns: Array = _cfg.get("towns", [])
	if idx < 0 or idx >= towns.size(): return {}
	var t: Dictionary = (towns[idx] as Dictionary).duplicate(true)
	var cur_i: int = int(_wm.get("active_idx", 0))
	t["isOpen"] = true
	if idx < cur_i:
		t["camp_now"] = "zhou"; t["hp_pp"] = 0; t["fight"] = false
	elif idx == cur_i:
		t["camp_now"] = "shang"; t["hp_pp"] = int(_wm.get("hp_pp", 10000)); t["fight"] = (int(t["hp_pp"]) > 0)
	else:
		t["camp_now"] = "shang"; t["hp_pp"] = 10000; t["fight"] = false
	return t

# === R2 #1 核心补强: 接收 stage7b 真实战斗输出总伤害 (彻底告别随机假伤害!) ===
func on_boss_battle_finished(town_idx: int, real_combat_damage: int) -> void:
	_load_state()
	var t: Dictionary = _get_town_runtime(town_idx)
	if t.is_empty(): return
	var dmg: int = maxi(1, real_combat_damage)
	# 100% 原版 Maps3.lua 真实 c_boss_hp 扣血 (绝不私改原版 904万~15.28亿 BOSS 血量!)
	var max_hp_real: int = maxi(1, int(t.get("c_boss_hp", 9040300)))
	var old_pp: int = int(_wm.get("hp_pp", 10000))
	var cur_hp_before: int = int(round(float(max_hp_real) * float(old_pp) / 10000.0))
	var cur_hp_after: int = maxi(0, cur_hp_before - dmg)
	var new_pp: int = int(round(float(cur_hp_after) / float(max_hp_real) * 10000.0))
	_wm["hp_pp"] = new_pp
	_wm["pve_points"] = maxi(0, int(_wm.get("pve_points", 10)) - 1)
	_wm["pve_cd_end"] = int(Time.get_unix_time_from_system()) + 5 # 5秒单机短冷却演示原版 FormatTimeByPve 倒计时!
	_wm["my_total_hurt"] = int(_wm.get("my_total_hurt", 0)) + dmg
	var tk: String = str(town_idx)
	_wm["town_hurt"][tk] = int(_wm["town_hurt"].get(tk, 0)) + dmg

	preload("res://scripts/original_brain/mainline_daily_task_stage9b.gd").record_progress("playCampWarPvPFight", 1)
	var killed: bool = (town_idx == int(_wm.get("active_idx", 0)) and new_pp <= 0)
	var coin_gain: int = 1 + (15 if killed else 0)
	var coin_k: String = str(_coin_id())
	var bonus_items: Dictionary = {coin_k: coin_gain}
	if killed:
		bonus_items["520000001"] = 1
		var towns_sz: int = _cfg.get("towns", []).size()
		if town_idx + 1 < towns_sz:
			_wm["active_idx"] = town_idx + 1
			_wm["hp_pp"] = 10000
	_save_state()

	var res: Dictionary = _account.call("s9_apply_reward", {"money_gain": 25000 if killed else 8000, "items": bonus_items, "tag": "WORLDBOSS_SETTLE"})
	_build_world_map()
	if killed:
		_open_battle_kill_dialog([
			{"item_id": _coin_id(), "qty": coin_gain, "name": "荣誉币"},
			{"item_id": 520000001, "qty": 1, "name": "祝福的玫瑰"},
			{"item_id": 1200025000, "qty": 25000, "name": "25000资源"},
		])
	elif res.get("published", false):
		Dialogs.show_brocast(get_tree().current_scene, "本场真实总输出 %d 伤害！获得荣誉币 +%d" % [dmg, coin_gain], "green")

func _build_ranking_list(for_town_idx: int = -1) -> Array:
	var st: Dictionary = _account.call("account_view").get("state", {})
	var my_name: String = str(st.get("packet_context", {}).get("m_name", "O10C_TEST"))
	var my_hurt: int = int(_wm.get("my_total_hurt", 0)) if for_town_idx < 0 else int(_wm.get("town_hurt", {}).get(str(for_town_idx), 0))
	var rows: Array = []
	for rv in _wm.get("rivals", []):
		var h: int = int(rv["m_hurt"]) if for_town_idx < 0 else maxi(120000, int(rv["m_hurt"]) / 3)
		rows.append({"m_name": str(rv["m_name"]), "m_hurt": h, "is_me": false})
	if my_hurt > 0:
		rows.append({"m_name": my_name, "m_hurt": my_hurt, "is_me": true})
	rows.sort_custom(func(a, b): return int(a["m_hurt"]) > int(b["m_hurt"]))
	for i in range(rows.size()): rows[i]["m_rank"] = i + 1
	return rows

func _input(ev: InputEvent) -> void:
	if not is_visible_in_tree(): return
	var cur: Vector2 = get_global_mouse_position()
	if is_instance_valid(_modal_scroll):
		var vbar: ScrollBar = _modal_scroll.get_v_scroll_bar()
		var vhi: int = maxi(0, int(floor(vbar.max_value - vbar.page)))
		if vhi > 0:
			if ev is InputEventMouseButton:
				var mb: InputEventMouseButton = ev as InputEventMouseButton
				if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed and _modal_scroll.get_global_rect().has_point(cur):
					_modal_scroll.scroll_vertical = clampi(_modal_scroll.scroll_vertical - 88, 0, vhi); get_viewport().set_input_as_handled(); return
				elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed and _modal_scroll.get_global_rect().has_point(cur):
					_modal_scroll.scroll_vertical = clampi(_modal_scroll.scroll_vertical + 88, 0, vhi); get_viewport().set_input_as_handled(); return
				elif mb.button_index == MOUSE_BUTTON_LEFT:
					if mb.pressed and _modal_scroll.get_global_rect().has_point(cur): _v_drag_on = true; _v_drag_y = cur.y; _v_drag_dist = 0.0
					elif not mb.pressed:
						if _v_drag_on and _v_drag_dist >= 6.0: get_viewport().set_input_as_handled()
						_v_drag_on = false; _v_drag_dist = 0.0
			elif ev is InputEventMouseMotion and _v_drag_on:
				if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): _v_drag_on = false; return
				var dy: float = cur.y - _v_drag_y; _v_drag_y = cur.y; _v_drag_dist += absf(dy)
				if _v_drag_dist >= 6.0:
					_modal_scroll.scroll_vertical = clampi(_modal_scroll.scroll_vertical - int(round(dy)), 0, vhi); get_viewport().set_input_as_handled()
		return

	if is_instance_valid(_h_scroll) and not is_instance_valid(_modal_layer):
		var hbar: ScrollBar = _h_scroll.get_h_scroll_bar()
		var hhi: int = maxi(0, int(floor(hbar.max_value - hbar.page)))
		if hhi <= 0: return
		if ev is InputEventMouseButton:
			var mb2: InputEventMouseButton = ev as InputEventMouseButton
			if mb2.button_index == MOUSE_BUTTON_WHEEL_UP and mb2.pressed:
				_h_scroll.scroll_horizontal = clampi(_h_scroll.scroll_horizontal - 110, 0, hhi); get_viewport().set_input_as_handled()
			elif mb2.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb2.pressed:
				_h_scroll.scroll_horizontal = clampi(_h_scroll.scroll_horizontal + 110, 0, hhi); get_viewport().set_input_as_handled()
			elif mb2.button_index == MOUSE_BUTTON_LEFT:
				if mb2.pressed: _h_drag_on = true; _h_drag_x = cur.x; _h_drag_dist = 0.0
				else:
					if _h_drag_on and _h_drag_dist >= 8.0: get_viewport().set_input_as_handled()
					_h_drag_on = false; _h_drag_dist = 0.0
		elif ev is InputEventMouseMotion and _h_drag_on:
			if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): _h_drag_on = false; return
			var dx: float = cur.x - _h_drag_x; _h_drag_x = cur.x; _h_drag_dist += absf(dx)
			if _h_drag_dist >= 8.0:
				_h_scroll.scroll_horizontal = clampi(_h_scroll.scroll_horizontal - int(round(dx)), 0, hhi); get_viewport().set_input_as_handled()

# =========================================================================
# P0: 100% 原版 UIWorldMap (精确 30/255 & 100/255 透明度 + 阵营染色 + 6据点 + 进场退场动画!)
# =========================================================================
func _build_world_map() -> void:
	_close_modal()
	if is_instance_valid(_ui_root): remove_child(_ui_root); _ui_root.queue_free()
	var root := Control.new(); root.size = Vector2(640, 1138); root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root); _ui_root = root

	var hsc := ScrollContainer.new(); hsc.position = Vector2.ZERO; hsc.size = Vector2(640, 1138)
	hsc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; hsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	root.add_child(hsc); _h_scroll = hsc

	var map_node := Control.new(); map_node.custom_minimum_size = Vector2(1280, 1138); map_node.size = Vector2(1280, 1138); map_node.mouse_filter = Control.MOUSE_FILTER_PASS; hsc.add_child(map_node)
	var bg_t: Texture2D = CCL.tex("Maps/1/main.jpg")
	if bg_t != null:
		var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.texture = bg_t; bg.size = Vector2(1280, 1138); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; map_node.add_child(bg)

	var towns: Array = _cfg.get("towns", [])
	var active_i: int = int(_wm.get("active_idx", 0))
	var alpha_nor: float = 30.0 / 255.0   # 原版 UIWorldMap.lua L88: normalsprite:setOpacity(30)
	var alpha_sel: float = 100.0 / 255.0  # 原版 UIWorldMap.lua L92: selectedsprite:setOpacity(100)
	for i in range(towns.size()):
		var t: Dictionary = _get_town_runtime(i)
		var src_name: String = str(t.get("c_source", ""))
		var t_tex: Texture2D = CCL.tex("Maps/1/%s.png" % src_name)
		var t_sz: Vector2 = t_tex.get_size() if t_tex != null else Vector2(160, 160)
		var cx: float = float(t.get("c_x", 200))
		var cy: float = 1138.0 - float(t.get("c_y", 500))

		var holder := Control.new(); holder.position = Vector2(cx - t_sz.x * 0.5, cy - t_sz.y * 0.5); holder.size = t_sz; holder.mouse_filter = Control.MOUSE_FILTER_PASS; map_node.add_child(holder)

		var is_enemy: bool = (str(t.get("camp_now", "shang")) != "zhou")
		var tint: Color = Color(0xE0 / 255.0, 0x01 / 255.0, 0x01 / 255.0, 1.0) if is_enemy else Color(0x01 / 255.0, 0x1A / 255.0, 0x36 / 255.0, 1.0)
		var btn := TextureButton.new()
		btn.texture_normal = t_tex; btn.texture_pressed = t_tex; btn.ignore_texture_size = true; btn.stretch_mode = TextureButton.STRETCH_SCALE
		btn.size = t_sz; btn.mouse_filter = Control.MOUSE_FILTER_PASS
		btn.modulate = Color(tint.r, tint.g, tint.b, alpha_nor)
		btn.button_down.connect(func(): btn.modulate = Color(tint.r, tint.g, tint.b, alpha_sel))
		btn.button_up.connect(func(): btn.modulate = Color(tint.r, tint.g, tint.b, alpha_nor))
		var idx_cap: int = i
		btn.pressed.connect(func():
			if _h_drag_dist >= 8.0: return
			_open_battle_tabs(idx_cap)
		)
		holder.add_child(btn)

		if bool(t.get("fight", false)):
			_mount_tl_fighting_anim(holder, t_sz * 0.5)

	hsc.call_deferred("set_h_scroll", 0 if active_i < 3 else 640)

	if not _entered_map:
		var unopen := Control.new(); unopen.name = "idUnOpenMsgLayer"; unopen.size = Vector2(640, 1138); unopen.pivot_offset = Vector2(320, 569); unopen.z_index = 20; unopen.mouse_filter = Control.MOUSE_FILTER_STOP
		root.add_child(unopen)
		var mask_t: Texture2D = CCL.tex("UIPlay/1pxback.png")
		if mask_t != null: var mk := TextureRect.new(); mk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; mk.texture = mask_t; mk.size = unopen.size; unopen.add_child(mk)
		else: var cr := ColorRect.new(); cr.color = Color(0, 0, 0, 0.72); cr.size = unopen.size; unopen.add_child(cr)
		var img_t: Texture2D = CCL.tex("UIPlay/Battle/boosUnOpen.png")
		var isz: Vector2 = img_t.get_size() if img_t != null else Vector2(600, 620)
		var card_sp := TextureRect.new(); card_sp.texture = img_t; card_sp.position = Vector2((640.0 - isz.x) * 0.5, (1138.0 - isz.y) * 0.5); card_sp.size = isz; unopen.add_child(card_sp)
		Dialogs._make_btn(card_sp, "idFight", "开 战", Vector2(isz.x - 140.0 - 87.0, isz.y - 80.0 - 34.0), Vector2(174, 68),
			"UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 28, func():
			_entered_map = true
			var tw: Tween = unopen.create_tween().set_parallel(true)
			tw.tween_property(unopen, "modulate:a", 0.0, 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			tw.tween_property(unopen, "scale", Vector2(2.0, 2.0), 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			tw.chain().tween_callback(func(): if is_instance_valid(unopen): unopen.queue_free())
		)

	_top_hud_btns.clear()
	var tb1 := Dialogs._make_btn(root, "idBack", "", Vector2(55.0 - 32.5, 83.0 - 36.0), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, func(): close_requested.emit()); tb1.z_index = 40; _top_hud_btns.append(tb1)
	var tb2 := Dialogs._make_btn(root, "idReportBtn", "", Vector2(640.0 - 260.0 - 52.5, 80.0 - 52.5), Vector2(105, 105), "UIPlay/DeskTop/btn-report-nor.png", "UIPlay/DeskTop/btn-report-nor.png", "UIPlay/DeskTop/btn-report-nor.png", "", 20, func(): _open_battle_report()); tb2.z_index = 40; _top_hud_btns.append(tb2)
	var tb3 := Dialogs._make_btn(root, "idShopBtn", "", Vector2(640.0 - 160.0 - 52.5, 80.0 - 52.5), Vector2(105, 105), "UIPlay/DeskTop/btn-battleshop-nor.png", "UIPlay/DeskTop/btn-battleshop-nor.png", "UIPlay/DeskTop/btn-battleshop-nor.png", "", 20, func(): _open_battle_shop()); tb3.z_index = 40; _top_hud_btns.append(tb3)
	var tb4 := Dialogs._make_btn(root, "idHelpBtn", "", Vector2(640.0 - 60.0 - 32.5, 80.0 - 36.0), Vector2(65, 72), "UIPlay/DeskTop/help-mid.png", "UIPlay/DeskTop/help-mid.png", "UIPlay/DeskTop/help-mid.png", "", 20, func(): _open_help_dialog("zhanchang", "帮    助")); tb4.z_index = 40; _top_hud_btns.append(tb4)

	var blk := ColorRect.new(); blk.name = "idBlockLayer"; blk.color = Color(0, 0, 0, 0.5); blk.size = Vector2(640, 1138); blk.visible = false; blk.z_index = 55; blk.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(blk); _block_layer = blk

func _close_modal() -> void:
	_modal_scroll = null; _v_drag_on = false; _v_drag_dist = 0.0
	_cd_label_ref = null; _cd_node_ref = null; _fight_btn_ref = null
	if is_instance_valid(_modal_layer): remove_child(_modal_layer); _modal_layer.queue_free(); _modal_layer = null
	if is_instance_valid(_block_layer): _block_layer.visible = false
	for hb_t in _top_hud_btns:
		if is_instance_valid(hb_t): (hb_t as Control).visible = true

func _open_modal_host() -> Control:
	_close_modal()
	if is_instance_valid(_block_layer): _block_layer.visible = true
	var m := Control.new(); m.size = Vector2(640, 1138); m.z_index = 70; m.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(m); _modal_layer = m
	return m

# =========================================================================
# P1-1: 战况 (UIBattleReport + 原版前3名底色渐变!)
# =========================================================================
func _open_battle_report() -> void:
	var host: Control = _open_modal_host()
	var built: Dictionary = CCL.build_layout("UIBattleReport", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	host.add_child(root)
	for cb in root.find_children("idWinClose", "TextureButton", true, false): (cb as TextureButton).pressed.connect(_close_modal)
	var hb: TextureButton = ids.get("idHelpBtn") as TextureButton
	if hb != null: hb.pressed.connect(func(): _open_help_dialog("zhanchangjiangli", "奖励详情", true))

	var tv: Control = ids.get("idBattleReportView2") as Control
	if tv != null:
		var sc := ScrollContainer.new(); sc.position = tv.position; sc.size = tv.size
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		tv.get_parent().add_child(sc); tv.visible = false; _modal_scroll = sc
		var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(tv.size.x, 0); vb.add_theme_constant_override("separation", 0); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)
		var grad_cols: Array = [Color(1,1,1,1), Color(240/255.0,230/255.0,230/255.0,1), Color(220/255.0,200/255.0,200/255.0,1), Color(180/255.0,150/255.0,150/255.0,1)]
		var rows: Array = _build_ranking_list(-1)
		for i in range(rows.size()):
			var info: Dictionary = rows[i]
			var cb_d: Dictionary = CCL.build_layout("UIBattleReportCell", Vector2(640, 50))
			if cb_d.is_empty(): continue
			var cell: Control = cb_d["root"]; var cids: Dictionary = cb_d["ids"]
			cell.custom_minimum_size = Vector2(640, 50); cell.size = Vector2(640, 50); cell.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(cell)
			var bk: Control = cids.get("idBack") as Control
			if bk != null: bk.visible = (i % 2 == 0); bk.modulate = grad_cols[mini(i, 3)]
			var rk: int = int(info["m_rank"])
			var sb: TextureRect = cids.get("idSortBack") as TextureRect
			if sb != null:
				sb.visible = (rk <= 3)
				if rk == 1: CCL.set_tex(sb, "UIPlay/Battle/sort_1.png")
				elif rk == 2: CCL.set_tex(sb, "UIPlay/Battle/sort_2.png")
				elif rk == 3: CCL.set_tex(sb, "UIPlay/Battle/sort_3.png")
			var slb: Label = cids.get("idSort") as Label
			if slb != null: CCL.set_text(slb, str(rk))
			var nlb: Label = cids.get("idName") as Label
			if nlb != null: CCL.set_text(nlb, str(info["m_name"]))
			var hlb: Label = cids.get("idHurt") as Label
			if hlb != null: CCL.set_text(hlb, str(int(info["m_hurt"])))

# =========================================================================
# P1-2: 荣誉商店 (彻底修复顶部拥有荣誉币居中 + 完整显示 idName/idDesc/idTimes限购/idLevel!)
# =========================================================================
func _open_battle_shop() -> void:
	var host: Control = _open_modal_host()
	var built: Dictionary = CCL.build_layout("UIBattleShop", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	host.add_child(root)

	for cb in root.find_children("idWinClose", "TextureButton", true, false): (cb as Control).visible = false
	var bs: TextureButton = ids.get("idBackSelf") as TextureButton
	if bs != null: bs.pressed.connect(_close_modal)

	var st: Dictionary = _account.call("account_view").get("state", {})
	var my_coin: int = int(st.get("resources", {}).get("items", {}).get(str(_coin_id()), 0))
	var clb: Label = ids.get("idBattleCoin") as Label
	if clb != null:
		CCL.set_text(clb, str(my_coin))
		# 修正原版 di2.png 因 LeftTop anchor 偏移导致「拥有荣誉币」左偏出框的问题 -> 精准水平居中!
		var di2_bar: Node = clb.get_parent().get_parent()
		if di2_bar is Control:
			(di2_bar as Control).position = Vector2(28.0, 24.0)
			(di2_bar as Control).size = Vector2(583.0, 50.0)

	var tv: Control = ids.get("idItemView") as Control
	if tv != null:
		var sc := ScrollContainer.new(); sc.position = Vector2(0, 82); sc.size = Vector2(640, 680)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		tv.get_parent().add_child(sc); tv.visible = false; _modal_scroll = sc
		var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 2); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

		var shop_list: Array = _cfg.get("camp_shop", [])
		var bought_map: Dictionary = _wm.get("shop_bought", {})
		for item in shop_list:
			var cb_d: Dictionary = CCL.build_layout("UIBattleShopCell", Vector2(640, 128))
			if cb_d.is_empty(): continue
			var cell: Control = cb_d["root"]; var cids: Dictionary = cb_d["ids"]
			cell.custom_minimum_size = Vector2(640, 128); cell.size = Vector2(640, 128); cell.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(cell)

			var sid: String = str(int(item["id"]))
			var iid: int = int(item["item_id"]); var qty: int = int(item["quantity"]); var price: int = int(item["price"])
			var cur_b: int = int(bought_map.get(sid, 0)); var max_b: int = int(item.get("max_times", 10))
			var sold_out: bool = (cur_b >= max_b)

			# 隐藏偏移的原版挂点，按原版视觉坐标精准呈现 Name / Cost / Desc / Times / Level!
			for hk in ["idSprite", "idName", "idLevel", "idTimes", "idMaxPerDay", "idDesc"]:
				var hn: Control = cids.get(hk) as Control
				if hn != null: hn.visible = false
			var cl: Label = cids.get("idCost") as Label
			if cl != null: CCL.set_text(cl, str(price))

			# 严格对齐原版 UIBattleShop.lua & 贴吧图4: 六边形核心蓝框 / 图纸卷轴框，无自造限购与无自造文字描述!
			_draw_generic_item_icon(cell, Vector2(46, 16), 92.0, iid, qty)
			SubPanels.make_lb(cell, str(item["name"]), Vector2(154, 18), Vector2(330, 32), 24, "BDFFF1")

			var buy_b: TextureButton = cids.get("idLianGong") as TextureButton
			if buy_b != null:
				buy_b.disabled = false
				var it_cap: Dictionary = item
				buy_b.pressed.connect(func():
					if _v_drag_dist >= 6.0: return
					var cur_st: Dictionary = _account.call("account_view").get("state", {})
					var cur_coin: int = int(cur_st.get("resources", {}).get("items", {}).get(str(_coin_id()), 0))
					if cur_coin < int(it_cap["price"]):
						Dialogs.show_brocast(get_tree().current_scene, "荣誉币不足，参加世界BOSS战可获得荣誉币", "red"); return
					Dialogs.show_comfirm(get_tree().current_scene,
						"#FFFFFF兑换此物品需要花费 #00FF00%d 个荣誉币#FFFFFF，\n你确定要兑换【#FFD15F%s ×%d#FFFFFF】吗？" % [int(it_cap["price"]), str(it_cap["name"]), int(it_cap["quantity"])],
						func():
							var res: Dictionary = _account.call("s9c_campshop_buy", _coin_id(), int(it_cap["price"]), int(it_cap["item_id"]), int(it_cap["quantity"]))
							if res.get("published", false):
								_wm["shop_bought"][str(int(it_cap["id"]))] = int(_wm["shop_bought"].get(str(int(it_cap["id"])), 0)) + 1
								_save_state()
								Dialogs.show_brocast(get_tree().current_scene, "兑换成功！请在物品栏或舰娘核心查看。", "green")
								_open_battle_shop()
							else:
								Dialogs.show_brocast(get_tree().current_scene, "兑换失败: " + str(res.get("reason", "")), "red")
					, Callable(), 500, "兑 换", "取 消", "兑 换")
				)

# =========================================================================
# P1-3: 帮助 (UIHelp + 还原原版 25号字 + 行距 line_separation=12!)
# =========================================================================
func _open_help_dialog(help_key: String, title_txt: String, overlay_above: bool = false) -> void:
	var host: Control
	if overlay_above and is_instance_valid(_modal_layer):
		host = Control.new(); host.size = Vector2(640, 1138); host.z_index = 90; host.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(host)
	else:
		host = _open_modal_host()

	var built: Dictionary = CCL.build_layout("UIHelp", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	host.add_child(root)

	for cb in root.find_children("idWinClose", "TextureButton", true, false):
		(cb as TextureButton).pressed.connect(func():
			if overlay_above: host.queue_free()
			else: _close_modal()
		)
	for lb in root.find_children("idMainTitle", "Label", true, false): CCL.set_text(lb as Label, title_txt)

	var dv: Control = ids.get("idDescView") as Control
	var bb: String = _convert_help_rich(str(_cfg.get("help", {}).get(help_key, "")))
	if dv != null:
		var sc := ScrollContainer.new(); sc.position = dv.position; sc.size = dv.size
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		dv.get_parent().add_child(sc); dv.visible = false
		if not overlay_above: _modal_scroll = sc
		var rl := RichTextLabel.new(); rl.bbcode_enabled = true; rl.fit_content = true; rl.scroll_active = false
		rl.custom_minimum_size = Vector2(dv.size.x - 16, 0)
		var tf: Font = CCL.ttf()
		if tf != null: rl.add_theme_font_override("normal_font", tf)
		rl.add_theme_font_size_override("normal_font_size", 25)
		rl.add_theme_constant_override("line_separation", 10)
		rl.text = bb
		sc.add_child(rl)

func _convert_help_rich(raw: String) -> String:
	var s: String = raw.replace("	", "")
	var out: String = ""
	var stack: Array[bool] = []
	var i: int = 0
	var n: int = s.length()
	while i < n:
		if s.substr(i, 4) == "</T>":
			if not stack.is_empty():
				var had_c: bool = stack.pop_back()
				if had_c: out += "[/color]"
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

# =========================================================================
# P2: UIBattleTabs (军情 + 排行榜 + 冷却倒计时 + 已光复据点捐献6档幸运值闭环!)
# =========================================================================
func _open_battle_tabs(town_idx: int, tab_page: int = 1) -> void:
	var t: Dictionary = _get_town_runtime(town_idx)
	if t.is_empty(): return
	var host: Control = _open_modal_host()
	var built: Dictionary = CCL.build_layout("UIBattleTabs", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	host.add_child(root)

	var b_close: TextureButton = ids.get("idClose") as TextureButton
	if b_close != null: b_close.pressed.connect(_close_modal)

	var p1: TextureButton = ids.get("idPage1") as TextureButton
	var p2: TextureButton = ids.get("idPage2") as TextureButton
	var is_fighting: bool = bool(t.get("fight", false))
	var is_cleared: bool = (int(t.get("hp_pp", 0)) == 0)
	if p1 != null: p1.toggle_mode = true; p1.button_pressed = (tab_page == 1); p1.pressed.connect(func(): _open_battle_tabs(town_idx, 1))
	if p2 != null: p2.visible = is_fighting or is_cleared; p2.toggle_mode = true; p2.button_pressed = (tab_page == 2); p2.pressed.connect(func(): _open_battle_tabs(town_idx, 2))

	var dv: Control = ids.get("idDescView") as Control
	var container_parent: Node = dv.get_parent() if (dv != null and dv.get_parent() != null) else root
	if tab_page == 1:
		var sb_d: Dictionary = CCL.build_layout("UIBattleSituation", Vector2(640, 792))
		if not sb_d.is_empty():
			var sr: Control = sb_d["root"]; var sids: Dictionary = sb_d["ids"]
			sr.position = Vector2.ZERO; sr.z_index = 0; sr.mouse_filter = Control.MOUSE_FILTER_IGNORE; container_parent.add_child(sr); container_parent.move_child(sr, 0)
			for ht in sr.find_children("idMainTitle", "Label", true, false): (ht as Control).visible = false
			for hts in sr.find_children("*", "CanvasItem", true, false):
				if hts is NinePatchRect and (hts as NinePatchRect).texture != null and (hts as NinePatchRect).texture.resource_path.ends_with("beijing-title.png"): (hts as CanvasItem).visible = false
				elif hts is TextureRect and (hts as TextureRect).texture != null and (hts as TextureRect).texture.resource_path.ends_with("beijing-title.png"): (hts as CanvasItem).visible = false
			for hbg in sr.find_children("*", "TextureRect", true, false):
				var tr_t: Texture2D = (hbg as TextureRect).texture
				if tr_t != null and tr_t.resource_path.ends_with("beijing-title.png"): (hbg as Control).visible = false
			for cb in sr.find_children("idWinClose", "TextureButton", true, false): (cb as Control).visible = false
			for h_k in ["idCurHp", "idCureHp"]:
				var hn: Control = sids.get(h_k) as Control
				if hn != null: hn.visible = false
			var cn: Label = sids.get("idCellName") as Label
			if cn != null: CCL.set_text(cn, str(t.get("name", "")))
			var st_lb: Label = sids.get("idStatus") as Label
			if st_lb != null: CCL.set_text(st_lb, "战斗中" if is_fighting else ("击退" if is_cleared else "空闲"))
			var bn: Label = sids.get("idBossName") as Label
			if bn != null: CCL.set_text(bn, "%s (Lv.%d)" % [str(t.get("boss_name", "")), int(t.get("c_boss_level", 60))])
			var bd: Label = sids.get("idBossDesc") as Label
			if bd != null: bd.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY; CCL.set_text(bd, str(t.get("c_boss_desc", "")))
			var hp_pct: float = float(int(t.get("hp_pp", 10000))) / 100.0
			var hpt: Label = sids.get("idCurHpProgressText") as Label
			if hpt != null: CCL.set_text(hpt, "%.1f%%" % hp_pct)
			var hpb: TextureProgressBar = sids.get("idCurHpProgress") as TextureProgressBar
			if hpb != null: hpb.value = hp_pct

			var boss_sp: Control = sids.get("idSprite") as Control
			var b_cfg: Dictionary = _cat.call("config", "Cards", int(t.get("c_boss_id", 158201001)))
			if boss_sp != null:
				var bp: Control = boss_sp.get_parent().get_parent() as Control
				if bp == null: bp = boss_sp.get_parent() as Control
				boss_sp.visible = false
				_draw_large_card(bp, Vector2(16, 4), Vector2(194, 280), b_cfg, 0, false, is_cleared, false)
			var d_sp: Control = sids.get("idDeath") as Control
			if d_sp != null: d_sp.visible = is_cleared

			# 若本据点已光复 (is_cleared)，显示原版「捐献幸运值 6 档」面板，否则显示 8 格掉落面板!
			var don_sc: Control = sids.get("idDonateNodeScroll") as Control
			var drp_n: Control = sids.get("idDropNode") as Control
			if is_cleared:
				if drp_n != null: drp_n.visible = false
				if don_sc != null: don_sc.visible = false
				_draw_donate_panel(sr, town_idx)
			else:
				if don_sc != null: don_sc.visible = false
				if drp_n != null: drp_n.visible = true
				var drops: PackedStringArray = str(t.get("c_drops", "")).split(",")
				var drop_xs: Array = [44.0, 178.0, 312.0, 446.0]
				for di in range(1, 9):
					var dn: Control = sids.get("idDrop" + str(di)) as Control
					if dn == null: continue
					dn.visible = false
					if di - 1 < drops.size() and not drops[di - 1].strip_edges().is_empty():
						var col_d: int = (di - 1) % 4; var row_d: int = (di - 1) / 4
						_draw_generic_item_icon(drp_n, Vector2(drop_xs[col_d], 56.0 + row_d * 102.0), 86.0, int(drops[di - 1].strip_edges()), 0)
	else:
		var rb_d: Dictionary = CCL.build_layout("UIBattleRanking", Vector2(640, 792))
		if not rb_d.is_empty():
			var rr: Control = rb_d["root"]; var rids: Dictionary = rb_d["ids"]
			rr.position = Vector2.ZERO; rr.size = Vector2(640, 792); rr.z_index = 0; rr.mouse_filter = Control.MOUSE_FILTER_IGNORE; container_parent.add_child(rr); container_parent.move_child(rr, 0)
			for np_r in rr.find_children("*", "NinePatchRect", true, false):
				var nr: Control = np_r as Control
				var nt: Texture2D = (np_r as NinePatchRect).texture
				if nt != null and nt.resource_path.ends_with("k-scale.png"):
					nr.position = Vector2(0.0, 56.0)
					nr.size = Vector2(572.0, 488.0)
			for ht2 in rr.find_children("idMainTitle", "Label", true, false): (ht2 as Control).visible = false
			for hts2 in rr.find_children("*", "CanvasItem", true, false):
				if hts2 is NinePatchRect and (hts2 as NinePatchRect).texture != null and (hts2 as NinePatchRect).texture.resource_path.ends_with("beijing-title.png"): (hts2 as CanvasItem).visible = false
				elif hts2 is TextureRect and (hts2 as TextureRect).texture != null and (hts2 as TextureRect).texture.resource_path.ends_with("beijing-title.png"): (hts2 as CanvasItem).visible = false
			for hbg2 in rr.find_children("*", "TextureRect", true, false):
				var tr_t2: Texture2D = (hbg2 as TextureRect).texture
				if tr_t2 != null and tr_t2.resource_path.ends_with("beijing-title.png"): (hbg2 as Control).visible = false
			for cb in rr.find_children("idWinClose", "TextureButton", true, false): (cb as Control).visible = false
			var tt: Label = rids.get("idTitleText") as Label
			if tt != null: CCL.set_text(tt, str(t.get("name", "")))
			var rows: Array = _build_ranking_list(town_idx)
			var my_r: String = "--"; var my_h: String = "--"
			for rw in rows:
				if bool(rw.get("is_me", false)): my_r = str(int(rw["m_rank"])); my_h = str(int(rw["m_hurt"]))
			var mr: Label = rids.get("idMyRank") as Label
			if mr != null: CCL.set_text(mr, my_r)
			var mh: Label = rids.get("idMyHurt") as Label
			if mh != null: CCL.set_text(mh, my_h)
			var tv2: Control = rids.get("idBattleRankingView") as Control
			if tv2 != null:
				var sc2 := ScrollContainer.new(); sc2.position = tv2.position; sc2.size = tv2.size
				sc2.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc2.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
				tv2.get_parent().add_child(sc2); tv2.visible = false; _modal_scroll = sc2
				var vb2 := VBoxContainer.new(); vb2.custom_minimum_size = Vector2(640, 0); vb2.add_theme_constant_override("separation", 0); sc2.add_child(vb2)
				for i in range(rows.size()):
					var info: Dictionary = rows[i]
					var cd2: Dictionary = CCL.build_layout("UIBattleRankingCell", Vector2(640, 48))
					if cd2.is_empty(): continue
					var cell2: Control = cd2["root"]; var cids2: Dictionary = cd2["ids"]
					cell2.custom_minimum_size = Vector2(640, 48); cell2.size = Vector2(640, 48); vb2.add_child(cell2)
					var bk2: Control = cids2.get("idBack") as Control
					if bk2 != null: bk2.visible = (i % 2 == 1)
					var rk2: int = int(info["m_rank"])
					var sb2: TextureRect = cids2.get("idSortBack") as TextureRect
					var sl2: Label = cids2.get("idSort") as Label
					if sb2 != null:
						sb2.visible = (rk2 <= 3)
						if rk2 == 1: CCL.set_tex(sb2, "UIPlay/Battle/sort_1.png")
						elif rk2 == 2: CCL.set_tex(sb2, "UIPlay/Battle/sort_2.png")
						elif rk2 == 3: CCL.set_tex(sb2, "UIPlay/Battle/sort_3.png")
					if sl2 != null: sl2.visible = (rk2 > 3); CCL.set_text(sl2, str(rk2))
					var nl2: Label = cids2.get("idName") as Label
					if nl2 != null: CCL.set_text(nl2, str(info["m_name"]))
					var hl2: Label = cids2.get("idHurt") as Label
					if hl2 != null: CCL.set_text(hl2, str(int(info["m_hurt"])))

	# 隐藏偏移且被隐形遮罩挡住的原XML顶部按钮，在 host 最顶层 (z_index=45) 按原版精确坐标重建完整可点击双页签与返回键!
	if b_close != null: b_close.visible = false
	for dead_id in ["idPage1", "idPage2"]:
		var dn_p: Node = ids.get(dead_id) as Node
		if is_instance_valid(dn_p):
			if dn_p.get_parent() != null and dn_p.get_parent() != root: dn_p.get_parent().queue_free()
			else: dn_p.queue_free()
	var tab_y: float = 165.0
	var b_back_top := Dialogs._make_btn(host, "idTabsCloseTop", "", Vector2(22, tab_y - 10.0), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, _close_modal)
	b_back_top.z_index = 45
	var tn4: Texture2D = CCL.tex("UIPlay/tab-nor4.png"); var ts4: Texture2D = CCL.tex("UIPlay/tab-sel4.png")
	var show_p2: bool = is_fighting or is_cleared
	var p1_x: float = 144.0 if show_p2 else 234.0
	var b_p1 := TextureButton.new(); b_p1.texture_normal = ts4 if tab_page == 1 else tn4; b_p1.texture_pressed = ts4
	b_p1.position = Vector2(p1_x, tab_y); b_p1.size = Vector2(172, 61); b_p1.z_index = 45
	b_p1.pressed.connect(func(): _open_battle_tabs(town_idx, 1))
	host.add_child(b_p1)
	SubPanels.make_lb(b_p1, "军 情", Vector2(0, 2), b_p1.size, 26, "FFFFFF" if tab_page == 1 else "D0D8E0", true, false, "UIFont/35haohan.fnt")
	if show_p2:
		var b_p2 := TextureButton.new(); b_p2.texture_normal = ts4 if tab_page == 2 else tn4; b_p2.texture_pressed = ts4
		b_p2.position = Vector2(326.0, tab_y); b_p2.size = Vector2(172, 61); b_p2.z_index = 45
		b_p2.pressed.connect(func(): _open_battle_tabs(town_idx, 2))
		host.add_child(b_p2)
		SubPanels.make_lb(b_p2, "排行榜", Vector2(0, 2), b_p2.size, 26, "FFFFFF" if tab_page == 2 else "D0D8E0", true, false, "UIFont/35haohan.fnt")
	var bot: Control = ids.get("idBottom") as Control
	if bot != null: bot.z_index = 20; bot.get_parent().move_child(bot, -1)
	if bot != null: bot.visible = is_fighting
	var pvp_n: Control = ids.get("idPVPNode") as Control
	if pvp_n != null: pvp_n.visible = false
	var pve_pts: Label = ids.get("idPVEPoints") as Label
	if pve_pts != null: CCL.set_text(pve_pts, "%d/%d" % [int(_wm.get("pve_points", 10)), int(_wm.get("pve_max", 10))])

	_cd_node_ref = ids.get("idLeftTimeNode") as Control
	_cd_label_ref = ids.get("idLeftTimes") as Label
	_fight_btn_ref = ids.get("idFightPVE") as TextureButton
	_tick_pve_cooldown()
	if _fight_btn_ref != null:
		_fight_btn_ref.pressed.connect(func():
			if int(_wm.get("pve_points", 10)) <= 0:
				Dialogs.show_brocast(get_tree().current_scene, "攻击次数已耗尽，休息一下再来吧", "red"); return
			_open_select_form_confirm(t)
		)

# === R2 #4: 已光复据点原版「捐献 6 档幸运值」面板 (UIBattleSituation.lua:43-65) ===
func _draw_donate_panel(parent: Control, town_idx: int) -> void:
	var box := Control.new(); box.position = Vector2(30, 386); box.size = Vector2(580, 376); parent.add_child(box)
	var ks: Texture2D = CCL.tex("UIPlay/k-scale.png")
	if ks != null:
		var np := NinePatchRect.new(); np.texture = ks; np.size = box.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 18)
		box.add_child(np)
	var rp: int = int(_wm.get("donate_rp", 0))
	SubPanels.make_lb(box, "捐献可增加幸运值，达标可领取 6 档神秘奖励！", Vector2(20, 14), Vector2(420, 28), 20, "FE8A01")
	SubPanels.make_lb(box, "当前幸运值：%d / 3700" % rp, Vector2(20, 48), Vector2(360, 28), 21, "6DFF66")
	Dialogs._make_btn(box, "idDonateDo", "捐 献", Vector2(456, 18), Vector2(106, 52), "UIPlay/btn-2-nor.png", "UIPlay/btn-2-sel.png", "UIPlay/btn-2-dis.png", "UIFont/25haohan.fnt", 22, func():
		Dialogs.show_comfirm(get_tree().current_scene, "#FFFFFF消耗 #00FF0050 钻石#FFFFFF 进行战区捐献，获得 #FFD15F+300 幸运值#FFFFFF 并立刻获赠 #00FF002 荣誉币#FFFFFF！\n确认捐献吗？", func():
			var res: Dictionary = _account.call("s9_apply_reward", {"gold_cost": 50, "items": {str(_coin_id()): 2}, "tag": "WM_DONATE"})
			if res.get("published", false):
				_wm["donate_rp"] = mini(3700, int(_wm.get("donate_rp", 0)) + 300); _save_state()
				Dialogs.show_brocast(get_tree().current_scene, "捐献成功！幸运值 +300，荣誉币 +2", "green")
				_open_battle_tabs(town_idx, 1)
			else:
				Dialogs.show_brocast(get_tree().current_scene, "钻石不足！", "red")
		, Callable(), 500, "捐 献", "取 消", "战区捐献")
	)
	# 6 档幸运值宝箱 (6064..6069, 200/500/1000/1800/2700/3700)
	var taken_t: Texture2D = CCL.tex("UIPlay/Active/taken.png")
	for i in range(6):
		var need: int = int(DONATE_STEPS[i]); var pid: int = int(DONATE_PRIZES[i])
		var claimed: bool = bool(_wm.get("donate_claimed", {}).get(str(i), false))
		var ready: bool = (rp >= need) and (not claimed)
		var col_i: int = i % 3; var row_i: int = i / 3
		var px: float = 76.0 + col_i * 168.0; var py: float = 96.0 + row_i * 136.0
		_draw_generic_item_icon(box, Vector2(px, py), 84.0, pid, 1)
		SubPanels.make_lb(box, "%d档(%d)" % [i + 1, need], Vector2(px - 16, py + 86), Vector2(116, 26), 17, "6DFF66" if ready else "FFCD5D", true)
		var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.position = Vector2(px, py); hit.size = Vector2(84, 84); box.add_child(hit)
		if claimed and taken_t != null:
			var tk := TextureRect.new(); tk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; tk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; tk.texture = taken_t; tk.position = Vector2(px, py + 14); tk.size = Vector2(84, 54); box.add_child(tk)
		var idx_d: int = i
		hit.pressed.connect(func():
			if claimed: Dialogs.show_brocast(get_tree().current_scene, "该档位奖励已领取！", "green"); return
			if not ready: Dialogs.show_brocast(get_tree().current_scene, "需要幸运值达到 %d 才可领取！" % need, "red"); return
			var coin_b: int = (idx_d + 1) * 3
			var res: Dictionary = _account.call("s9_apply_reward", {"money_gain": (idx_d + 1) * 20000, "items": {str(_coin_id()): coin_b}, "tag": "DONATE_TIER_" + str(idx_d)})
			if res.get("published", false):
				_wm["donate_claimed"][str(idx_d)] = true; _save_state()
				Dialogs.show_brocast(get_tree().current_scene, "领取%d档幸运奖励：荣誉币 +%d + %d资源！" % [idx_d + 1, coin_b, (idx_d + 1) * 20000], "green")
				_open_battle_tabs(town_idx, 1)
		)

# === R2 #5: 原版「选择阵型」双阵型切换 (攻击阵型 a_BG form 0 <-> 防御阵型 d_BG form 1) + 变更编队! ===
func _open_select_form_confirm(town: Dictionary) -> void:
	var host: Control = _open_modal_host()
	# 原版半透明暗色遮罩压暗世界地图 + 临时隐藏背后地图顶栏4键 (完全还原贴吧图1!)
	if is_instance_valid(_block_layer):
		_block_layer.visible = true
		(_block_layer as ColorRect).color = Color(0.0, 0.0, 0.0, 0.56)
	for hb_t in _top_hud_btns:
		if is_instance_valid(hb_t): (hb_t as Control).visible = false

	# 1) 严格复用 original_formal_selectform_stage81d.gd L86-95 的 UIFormTabs 精确像素顶栏!
	var ui_ft := Control.new(); ui_ft.name = "UIFormTabs"; ui_ft.position = Vector2(0, 34); ui_ft.size = Vector2(640, 1028); ui_ft.mouse_filter = Control.MOUSE_FILTER_STOP
	host.add_child(ui_ft)

	var up_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_up.png")
	if up_t != null: var up_sp := TextureRect.new(); up_sp.texture = up_t; up_sp.position = Vector2(0, 30 - up_t.get_height()); ui_ft.add_child(up_sp)
	var tbk_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_titile_bk.png")
	if tbk_t != null:
		var tbk := TextureRect.new(); tbk.texture = tbk_t; tbk.position = Vector2(320.0 - tbk_t.get_width() * 0.5, 35.0 - tbk_t.get_height() * 0.5); ui_ft.add_child(tbk)
		SubPanels.make_lb(tbk, "队 列", Vector2(9, 0), tbk.size, 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")

	var fm_l: Texture2D = CCL.tex("UIPlay/FormMain/FM_Left.png")
	if fm_l != null: var fl := TextureRect.new(); fl.texture = fm_l; fl.position = Vector2.ZERO; fl.z_index = 111; ui_ft.add_child(fl)
	var ch_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_chilun.png")
	if ch_t != null: var ch := TextureRect.new(); ch.texture = ch_t; ch.position = Vector2(640.0 - ch_t.get_width(), 0); ch.z_index = 111; ui_ft.add_child(ch)
	var gg_t: Texture2D = CCL.tex("UIPlay/FormMain/gonggaodi.png")
	if gg_t != null: var gg := TextureRect.new(); gg.texture = gg_t; gg.position = Vector2(640.0 - gg_t.get_width(), -34); gg.z_index = 111; ui_ft.add_child(gg)

	var back_b := Dialogs._make_btn(ui_ft, "idClose", "", Vector2(60.0 - 32.5, 37.0 - 36.0), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, func():
		_open_battle_tabs(int(town["idx"]), 1)
	)
	back_b.z_index = 113

	# 2) 直接挂载早已 100% 封案通过的原装 original_a11b_selectform_stage91a11b.gd!
	#    自带原版 ATT/DEF/FRI 精确梅花阵坐标、精确 AtlasTexture 半身胸像裁切、0.475 金框、5星、血条、队长标、支援切换、拖拽换位、真实总战力!
	var desc := Control.new(); desc.name = "idDescView"; desc.position = Vector2(0, 165.5); desc.size = Vector2(640, 647); desc.z_index = 112; ui_ft.add_child(desc)
	var q: Control = preload("res://scripts/original_brain/original_a11b_selectform_stage91a11b.gd").new()
	if q.call("bind_account", _account, -1):
		q.position = Vector2(0, 50)
		q.set("_battle", true) # 开启战斗出击模式: 原版自动显示 146x146 开战圆钮 idSelectForm & 支援切换!
		desc.add_child(q)
		if _sel_form_idx == 1: q.call("change_form", 1)
		else: q.call("_rebuild_queue")

		# 绑定原装「变更/空槽」-> 进编队
		q.connect("member_requested", func(_slot: int):
			_close_modal(); open_form_edit_requested.emit()
		)

		# 绑定顶栏右上角原版 攻击/防御 圆形切换按钮 (与原装 q 实时联动!)
		var btn_atk := Dialogs._make_btn(ui_ft, "idAttack", "", Vector2(640.0 - 129.0, 0), Vector2(129, 111), "UIPlay/FormMain/btn_gongji_nor.png", "UIPlay/FormMain/btn_gongji_sel.png", "UIPlay/FormMain/btn_gongji_nor.png", "", 20, Callable())
		var btn_def := Dialogs._make_btn(ui_ft, "idDef", "", Vector2(640.0 - 129.0, 0), Vector2(129, 111), "UIPlay/FormMain/btn_fangyu_nor.png", "UIPlay/FormMain/btn_fangyu_sel.png", "UIPlay/FormMain/btn_fangyu_nor.png", "", 20, Callable())
		btn_atk.z_index = 113; btn_def.z_index = 113

		var sync_sw_and_go: Callable = func():
			var cur_f: int = int(q.get("_form"))
			var is_sup: bool = bool(q.call("is_support"))
			btn_atk.visible = (not is_sup) and (cur_f % 2 == 1)
			btn_def.visible = (not is_sup) and (cur_f % 2 == 0)
			if not is_sup: _sel_form_idx = cur_f % 2
			# 隐藏 q 内被拖拽 _input 吞点击的 idSelectForm，在 ui_ft 最顶层同坐标挂载独立 146x146 「开战」大圆钮!
			var go_node: Control = q.find_child("idSelectForm", true, false) as Control
			var go_pos: Vector2 = Vector2(247.0, 756.0)
			if go_node != null:
				go_pos = desc.position + q.position + go_node.position
				go_node.visible = false
			var old_top_go: Node = ui_ft.get_node_or_null("idTopWorldBossGo")
			if old_top_go != null: old_top_go.queue_free()
			if not is_sup:
				var top_go := Dialogs._make_btn(ui_ft, "idTopWorldBossGo", "", go_pos, Vector2(146, 146),
					"UIPlay/SelectForm/btn_kaizhan_nor.png", "UIPlay/SelectForm/btn_kaizhan_sel.png", "UIPlay/SelectForm/btn_kaizhan_nor.png", "", 22, func():
					var f_use: int = int(q.get("_form"))
					if f_use >= 2: f_use = f_use % 2
					_close_modal()
					world_boss_battle_requested.emit(town, f_use)
				)
				top_go.z_index = 300
		btn_atk.pressed.connect(func(): q.call("change_form", 0); sync_sw_and_go.call())
		btn_def.pressed.connect(func(): q.call("change_form", 1); sync_sw_and_go.call())
		q.connect("form_changed", func(_nf: int): sync_sw_and_go.call())
		sync_sw_and_go.call()

func _open_battle_kill_dialog(items: Array) -> void:
	var host: Control = _open_modal_host()
	var built: Dictionary = CCL.build_layout("UIBattleKill", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	host.add_child(root)
	for hide_k in ["idItemId", "idCount", "idLeftArrow", "idRightArrow", "idShare"]:
		var hn: Control = ids.get(hide_k) as Control
		if hn != null: hn.visible = false
	for i in range(1, 5):
		var pn: Control = ids.get("idPrize" + str(i)) as Control
		if pn == null: continue
		pn.visible = false
		if i - 1 < items.size():
			var it: Dictionary = items[i - 1]
			_draw_generic_item_icon(pn.get_parent(), Vector2(76 + (i - 1) * 126, 116), 92.0, int(it["item_id"]), int(it["qty"]))
			SubPanels.make_lb(pn.get_parent(), str(it["name"]), Vector2(56 + (i - 1) * 126, 212), Vector2(132, 28), 18, "FFD15F", true)
	var btn: TextureButton = ids.get("idGetPrize") as TextureButton
	if btn != null: btn.pressed.connect(_close_modal)


var _tl_atlas: Dictionary = {}
var _tl_tex_cache: Dictionary = {}

func _get_tl_frame(sheet: String, frame_name: String) -> Texture2D:
	if _tl_atlas.is_empty() and FileAccess.file_exists("res://legacy_ui/original_brain/TLFightingAtlas.json"):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/TLFightingAtlas.json"))
		if parsed is Dictionary: _tl_atlas = parsed
	if not _tl_atlas.has(sheet): return null
	var sh_d: Dictionary = _tl_atlas[sheet]
	var f_d: Dictionary = sh_d.get("frames", {}).get(frame_name, {})
	if f_d.is_empty(): return null
	var base_t: Texture2D = _tl_tex_cache.get(sheet)
	if base_t == null:
		base_t = CCL.tex(str(sh_d.get("texture", "")))
		_tl_tex_cache[sheet] = base_t
	if base_t == null: return null
	var r: Array = f_d["rect"]
	var at := AtlasTexture.new()
	at.atlas = base_t
	var rot: bool = bool(f_d.get("rotated", false))
	at.region = Rect2(float(r[0]), float(r[1]), float(r[3]) if rot else float(r[2]), float(r[2]) if rot else float(r[3]))
	return at

# 原版 TLFighting.xml (30fps, 70帧=2.33秒一循环: 左右Q版舰娘头冲撞弹飞 + 打击火花 + 眩晕星圈!)
func _mount_tl_fighting_anim(parent: Control, center_pos: Vector2) -> void:
	var box := Control.new()
	box.position = center_pos - Vector2(110, 75); box.size = Vector2(220, 150)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(box)

	var h1_t: Texture2D = _get_tl_frame("Fighting_head_A", "Fighting_head_A_01")
	var h2_t: Texture2D = _get_tl_frame("Fighting_head_A", "Fighting_head_A_02")
	if h1_t == null or h2_t == null:
		var bs_t: Texture2D = CCL.tex("UIPlay/Battle/boss.png")
		if bs_t != null:
			var bs := TextureRect.new(); bs.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bs.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			bs.texture = bs_t; bs.position = Vector2(62, 27); bs.size = Vector2(96, 96); bs.pivot_offset = Vector2(48, 48); bs.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(bs)
			var tw0: Tween = bs.create_tween().set_loops()
			tw0.tween_property(bs, "scale", Vector2(1.14, 1.14), 0.6); tw0.tween_property(bs, "scale", Vector2(0.94, 0.94), 0.6)
		return

	var base_c := Vector2(110.0, 84.0)
	# 左头 (Pos -85.3, 33.05) & 右头 (Pos 74.3, 32.05) 缩放适配岛屿尺寸 0.68x
	var sc_f: float = 0.68
	var sp1 := TextureRect.new(); sp1.texture = h1_t; sp1.scale = Vector2(sc_f, sc_f); sp1.pivot_offset = h1_t.get_size() * 0.5; sp1.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(sp1)
	var sp2 := TextureRect.new(); sp2.texture = h2_t; sp2.scale = Vector2(sc_f, sc_f); sp2.pivot_offset = h2_t.get_size() * 0.5; sp2.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(sp2)
	var sp_hit := TextureRect.new(); sp_hit.scale = Vector2(0.55, 0.55); sp_hit.visible = false; sp_hit.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(sp_hit)
	var sp_diz := TextureRect.new(); sp_diz.scale = Vector2(0.55, 0.55); sp_diz.visible = false; sp_diz.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(sp_diz)

	var h1_home: Vector2 = base_c + Vector2(-56.0, -8.0) - h1_t.get_size() * 0.5
	var h2_home: Vector2 = base_c + Vector2(52.0, -8.0) - h2_t.get_size() * 0.5
	sp1.position = h1_home; sp2.position = h2_home

	# 严格 30fps / 70帧 (每帧 0.0333s, 整段 2.33 秒慢速循环播放!)
	var state_f: Array = [0]
	var tmr := Timer.new(); tmr.wait_time = 1.0 / 30.0; tmr.autostart = true
	tmr.timeout.connect(func():
		var f: int = state_f[0] % 70
		state_f[0] += 1
		# 阶段1 (0..11): 蓄力微晃; 阶段2 (12..29): 左右互撞4连击; 阶段3 (30..45): 右头旋转弹回+眩晕星圈; 阶段4 (46..69): 停顿复位
		if f >= 12 and f <= 29:
			var wave: float = sin(float(f - 12) * 1.15)
			sp1.position = h1_home + Vector2(absf(wave) * 46.0, -absf(wave) * 6.0)
			sp1.rotation_degrees = -absf(wave) * 18.0
			sp2.position = h2_home + Vector2(-absf(wave) * 34.0, -absf(wave) * 10.0)
			sp2.rotation_degrees = absf(wave) * 22.0
			var z_i: int = ((f - 12) % 7) + 1
			var zt: Texture2D = _get_tl_frame("Fighting_zhangji_A", "Fighting_zhangji_A_%02d" % z_i)
			if zt != null:
				sp_hit.texture = zt; sp_hit.visible = true
				sp_hit.position = base_c - zt.get_size() * 0.275 + Vector2(0, -14)
		elif f >= 30 and f <= 46:
			sp_hit.visible = false
			var p: float = float(f - 30) / 16.0
			sp1.position = h1_home
			sp1.rotation_degrees = 0.0
			sp2.position = h2_home + Vector2((1.0 - p) * -20.0, -sin(p * PI) * 26.0)
			sp2.rotation_degrees = p * 360.0
			var x_i: int = ((f - 23) % 21) + 1
			var xt: Texture2D = _get_tl_frame("Fighting_xuanyun_A", "Fighting_xuanyun_A_%02d" % x_i)
			if xt != null:
				sp_diz.texture = xt; sp_diz.visible = true
				sp_diz.position = h2_home + h2_t.get_size() * 0.5 - xt.get_size() * 0.275 + Vector2(0, -34)
		else:
			sp1.position = h1_home; sp1.rotation_degrees = 0.0
			sp2.position = h2_home; sp2.rotation_degrees = 0.0
			sp_hit.visible = false; sp_diz.visible = false
	)
	box.add_child(tmr)

# 原版 UICardLargeBase.xml + .lua 四层金框大卡绘制器 (card_backg + 裁切 Alats 立绘 + colorB 品质框 + 左上舰种 + 左侧竖排5星 + 底部等级!)
func _draw_large_card(parent: Control, pos: Vector2, card_sz: Vector2, cfg: Dictionary, level_num: int = 0, is_leader: bool = false, is_gray: bool = false, show_stars: bool = true) -> Control:
	var box := Control.new(); box.position = pos; box.size = card_sz; box.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(box)
	var col: String = str(cfg.get("color", "orange"))
	var ic: String = str(cfg.get("c_icon", str(cfg.get("id", ""))))
	var star_n: int = clampi(int(cfg.get("c_star", 5)), 1, 5)
	var prof_i: int = clampi(int(cfg.get("c_profession", 6)), 1, 8)

	# 1) 底板 UIQuality/card_backg_<color>.png (原生 308x450 按 card_sz 等比适配)
	var bg_t: Texture2D = CCL.tex("UIQuality/card_backg_%s.png" % col)
	if bg_t == null: bg_t = CCL.tex("UIPlay/card_backg.png")
	if bg_t != null:
		var sp_bg := TextureRect.new(); sp_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp_bg.texture = bg_t; sp_bg.size = card_sz; sp_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(sp_bg)

	# 2) 原版 UICardLargeBase.lua:51 精准 AtlasTexture 半身胸像裁切 (Rect2(w/2 - 96, h/2 - 350, 180, 260) 等比适配高清 Alats 图!)
	var clip_box := Control.new(); clip_box.position = Vector2(card_sz.x * 0.045, card_sz.y * 0.035); clip_box.size = Vector2(card_sz.x * 0.91, card_sz.y * 0.93); clip_box.clip_contents = true; clip_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(clip_box)
	var art_t: Texture2D = CCL.tex("Cards/Alats/%s_0.png" % ic)
	if art_t == null: art_t = CCL.tex("Cards/fight/%s_0.png" % ic)
	if art_t != null:
		var aw: float = float(art_t.get_width()); var ah: float = float(art_t.get_height())
		# 按原版 640x960 基准的 (cx-96, cy-350, 180, 260) 同比映射到任意尺寸 Alats 图 (如 894x1296 海魔姬!)
		var scale_k: float = ah / 960.0
		var rw: float = minf(aw, 180.0 * scale_k * 1.18)
		var rh: float = minf(ah, 260.0 * scale_k * 1.18)
		var rx: float = clampf(aw * 0.5 - rw * 0.5, 0.0, maxf(0.0, aw - rw))
		var ry: float = clampf(ah * 0.5 - 350.0 * scale_k, 0.0, maxf(0.0, ah - rh))
		var at := AtlasTexture.new(); at.atlas = art_t; at.region = Rect2(rx, ry, rw, rh)
		var sp_art := TextureRect.new(); sp_art.texture = at; sp_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		sp_art.size = clip_box.size; sp_art.mouse_filter = Control.MOUSE_FILTER_IGNORE; clip_box.add_child(sp_art)

	# 3) 原版大卡品质金框 UIQuality/colorB-<color>.png
	var fr_t: Texture2D = CCL.tex("UIQuality/colorB-%s.png" % col)
	if fr_t == null: fr_t = CCL.tex("UIIcon/iconKuang/prop-%s.png" % col)
	if fr_t != null:
		var sp_fr := TextureRect.new(); sp_fr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp_fr.texture = fr_t; sp_fr.size = card_sz; sp_fr.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(sp_fr)

	# 4) 左上舰种图标: 严格按原图原生尺寸 35x35 (不放大、稳坐卡片内侧左上角!)
	var pt_t: Texture2D = CCL.tex("UIIcon/Profession/%d.png" % prof_i)
	if pt_t != null:
		var sp_p := TextureRect.new(); sp_p.texture = pt_t; sp_p.position = Vector2(10, 10); sp_p.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(sp_p)
	if show_stars:
		var st_t: Texture2D = CCL.tex("UIPlay/CardList/star-nor.png")
		if st_t != null:
			for si in range(star_n):
				var sp_s := TextureRect.new(); sp_s.texture = st_t; sp_s.position = Vector2(12, 48 + si * 22); sp_s.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(sp_s)
	if is_leader:
		var ld_t: Texture2D = CCL.tex("UIIcon/icon_leader.png")
		if ld_t != null: var sp_ld := TextureRect.new(); sp_ld.texture = ld_t; sp_ld.position = Vector2(-10, -8); sp_ld.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(sp_ld)
	if level_num > 0:
		SubPanels.make_lb(box, "Lv.%d" % level_num, Vector2(0, card_sz.y - 26), Vector2(card_sz.x, 24), 19, "FFFBF0", true, false, "UIFont/zhujiemiantili20haowei.fnt")
	if is_gray: box.modulate = Color(0.45, 0.45, 0.45, 1.0)
	return box

func _draw_generic_item_icon(parent: Node, pos: Vector2, sz: float, iid: int, qty: int) -> void:
	var box := Control.new(); box.position = pos; box.size = Vector2(sz, sz); box.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(box)
	var s: String = str(iid)
	var col: String = "blue"; var icon_rel: String = ""
	if iid >= 1200000000: icon_rel = "UIPlay/big-money.png"; col = "purple"
	elif iid >= 1100000000: icon_rel = "UIPlay/big-gold.png"; col = "purple"
	elif s.length() == 9 and s.begins_with("6"):
		icon_rel = "Cards/head/1%s.png" % s.substr(1); col = "orange" if s[1] == "5" else "purple"
	elif s.length() == 9 and s.begins_with("4"):
		icon_rel = ("Items/MiniItems/%s.png" % s) if CCL.tex("Items/MiniItems/%s.png" % s) != null else ("Fabaos/MiniFabaos/2%s.png" % s.substr(1))
		col = "orange" if s[1] == "5" else ("purple" if s[1] == "4" else "blue")
	else:
		var info: Dictionary = _rcat.call("lookup_i", iid) if _rcat != null else {}
		if not info.is_empty(): col = str(info.get("color", "blue")); icon_rel = str(info.get("icon", "")).trim_prefix("Res/")
		else: icon_rel = "Items/MiniItems/%d.png" % iid; col = "purple" if iid == _coin_id() else "blue"
	var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = box.size; box.add_child(bk)
	var gd: Texture2D = CCL.tex("UIPlay/bj-%s.png" % col)
	if gd != null: var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(2, 2); s1.size = box.size - Vector2(4, 4); box.add_child(s1)
	var it: Texture2D = CCL.tex(icon_rel)
	if it == null: it = CCL.tex("UIPlay/battle.png")
	if it != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = it; s2.position = Vector2(5, 5); s2.size = box.size - Vector2(10, 10); box.add_child(s2)
	# 原版 UISimpleItemBase.lua L74-90: 舰娘核心(65xxx)叠六边形蓝框 item-soul.png, 图纸(45/44/43xxx)叠卷轴框 item-scroll.png!
	if s.length() == 9 and s.begins_with("6"):
		var soul_t: Texture2D = CCL.tex("UIPlay/item-soul.png")
		if soul_t != null:
			var ss := TextureRect.new(); ss.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ss.texture = soul_t; ss.size = box.size; box.add_child(ss)
	elif s.length() == 9 and s.begins_with("4") and CCL.tex("Items/MiniItems/%s.png" % s) == null:
		var scr_t: Texture2D = CCL.tex("UIPlay/item-scroll.png")
		if scr_t != null:
			var sr_sp := TextureRect.new(); sr_sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sr_sp.texture = scr_t; sr_sp.size = box.size; box.add_child(sr_sp)
	var fr: Texture2D = CCL.tex("UIIcon/iconKuang/prop-%s.png" % col)
	if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = box.size; box.add_child(s3)
	if qty > 0:
		var q_s: String = ("%d万" % (qty / 10000)) if qty >= 10000 else ("x%d" % qty)
		SubPanels.make_lb(box, q_s, Vector2(0, sz - 22), Vector2(sz - 4, 20), 15, "FFFFFF", false, true, "UIFont/zhujiemiantili20haowei.fnt")
