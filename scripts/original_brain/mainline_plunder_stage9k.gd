extends Control
# Stage 9K: 100% Source-Aligned Plunder (豪夺之野望 · 掠夺)
# Matches UIPlunder.xml/.lua + UIPlunderChallenge.xml/.lua + UIPlunderChallengeCell.xml/.lua + SCPlunder.lua + RobList/p0.lua!

signal close_requested
signal open_form_edit_requested
signal plunder_fight_launch_requested(slot_info: Dictionary, opp: Dictionary, form_idx: int)

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const SAVE_PATH: String = "user://jn_stage9k_plunder_v1.json"

var _account: RefCounted = null
var _cfg: Dictionary = {}
var _st: Dictionary = {}
var _view: String = "MAIN" # "MAIN" (六角星) | "CHALLENGE" (挑 战)
var _sel_tag: int = 1
var _ui_root: Control = null
var _sub_modal: Control = null
var _times_lbl: Label = null
var _timer_lbl: Label = null
var _jiantou: TextureRect = null
var _yuandi: TextureRect = null
var _txt_lueduo: TextureRect = null
var _txt_hecheng: TextureRect = null
var _slot_sel_frames: Dictionary = {}
var _opponents: Array = []
var _refresh_cd_until: float = 0.0
var _sel_form_idx: int = 0

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	var cp: String = "res://legacy_ui/original_brain/PlunderConfig.json"
	if FileAccess.file_exists(cp):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(cp))
		if parsed is Dictionary: _cfg = parsed
	_load_state()
	_roll_opponents()
	name = "NativePage_Plunder_9K"
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 220
	mouse_filter = Control.MOUSE_FILTER_STOP
	_render()
	return true

func _load_state() -> void:
	var now: int = int(Time.get_unix_time_from_system())
	if FileAccess.file_exists(SAVE_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if d is Dictionary:
			_st = d
			if not _st.has("parts"): _st["parts"] = {}
			_sel_tag = clampi(int(_st.get("last_tag", 1)), 1, 6)
			_tick_restore(now)
			return
	_st = {"times": 25, "last_ts": now, "parts": {}, "last_tag": 1}
	_save_state()

func _save_state() -> void:
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_st)); f.close()

func _tick_restore(now: int) -> void:
	var max_t: int = int(_cfg.get("max_times", 25))
	var step_s: int = int(_cfg.get("restore_sec", 600))
	var cur: int = int(_st.get("times", max_t))
	if cur >= max_t:
		_st["times"] = max_t; _st["last_ts"] = now; return
	var last_ts: int = int(_st.get("last_ts", now))
	var diff: int = maxi(0, now - last_ts)
	if diff >= step_s:
		var add_n: int = diff / step_s
		_st["times"] = mini(max_t, cur + add_n)
		_st["last_ts"] = now if int(_st["times"]) >= max_t else (last_ts + add_n * step_s)
		_save_state()

func _process(_dt: float) -> void:
	var now: int = int(Time.get_unix_time_from_system())
	_tick_restore(now)
	var max_t: int = int(_cfg.get("max_times", 25))
	var step_s: int = int(_cfg.get("restore_sec", 600))
	var cur: int = int(_st.get("times", max_t))
	if is_instance_valid(_times_lbl): _times_lbl.text = "%d/%d" % [cur, max_t]
	if is_instance_valid(_timer_lbl):
		if cur >= max_t: _timer_lbl.text = "00:00"
		else:
			var rem: int = maxi(0, step_s - (now - int(_st.get("last_ts", now))))
			_timer_lbl.text = "%02d:%02d" % [rem / 60, rem % 60]

func _get_part_count(part_id: int) -> int:
	var saved_c: int = int(_st.get("parts", {}).get(str(part_id), 0))
	var led_c: int = 0
	var raw: Variant = _account.call("account_view").get("state", {}).get("items", [])
	if raw is Dictionary:
		led_c = int((raw as Dictionary).get(str(part_id), (raw as Dictionary).get(part_id, 0)))
	elif raw is Array:
		for it in raw:
			if it is Dictionary and int(it.get("m_item_id", it.get("id", 0))) == part_id:
				led_c = int(it.get("m_quantity", it.get("num", it.get("count", 0))))
	return maxi(saved_c, led_c)

func _get_slot_by_tag(tag: int) -> Dictionary:
	for s in _cfg.get("slots", []):
		if int(s["tag"]) == tag: return s
	return _cfg.get("slots", [{}])[0]

func on_plunder_battle_finished(slot_info: Dictionary, _opp: Dictionary, won: bool, got_part: bool = false) -> void:
	_load_state()
	var now: int = int(Time.get_unix_time_from_system())
	var cur: int = int(_st.get("times", 25))
	var max_t: int = int(_cfg.get("max_times", 25))
	if cur >= max_t: _st["last_ts"] = now
	_st["times"] = maxi(0, cur - 1)
	_save_state()

	_view = "MAIN"
	var pid: int = int(slot_info.get("part_id", 437100001))
	_sel_tag = clampi(int(slot_info.get("tag", _sel_tag)), 1, 6)
	_st["last_tag"] = _sel_tag
	var drop_msg: String = "战斗结束，未抢到部件，再接再厉！"
	if won and got_part:
		if not _st.has("parts"): _st["parts"] = {}
		_st["parts"][str(pid)] = _get_part_count(pid) + 1
		_save_state()
		var now_c: int = _get_part_count(pid)
		drop_msg = "掠夺成功！获得【%s部件】×1（当前 %d/5）" % [str(slot_info.get("name", "助手")), now_c]
	_render()
	Dialogs.show_brocast(get_tree().current_scene, drop_msg, "green" if got_part else "yellow")

func _roll_opponents() -> void:
	var pool: Array = [
		{"name": "爱丽希亚",     "lv": 36, "icon": "141101001", "cap": 6688},
		{"name": "温柔如梦?",     "lv": 41, "icon": "141101002", "cap": 6271},
		{"name": "主公宅品",     "lv": 48, "icon": "141101003", "cap": 6029},
		{"name": "幼容维生素",   "lv": 45, "icon": "141101004", "cap": 5500},
		{"name": "无月肥肥",     "lv": 45, "icon": "141101005", "cap": 4187},
		{"name": "深海巡洋舰长", "lv": 39, "icon": "151102002", "cap": 7420},
		{"name": "碧蓝星海提督", "lv": 34, "icon": "145102001", "cap": 5190},
		{"name": "南海守护舰队", "lv": 42, "icon": "143301001", "cap": 6810},
	]
	pool.shuffle()
	# 严格按 UIPlunderChallenge.lua:19-28 -> 2高 + 1中 + 2低!
	var rates: Array[String] = ["高概率", "高概率", "中概率", "低概率", "低概率"]
	_opponents = []
	for i in range(5):
		var e: Dictionary = (pool[i] as Dictionary).duplicate(true)
		e["rate"] = rates[i]
		e["ranking"] = 120 + i * 17
		_opponents.append(e)

func _close_sub() -> void:
	_help_sc = null
	if is_instance_valid(_sub_modal): remove_child(_sub_modal); _sub_modal.queue_free(); _sub_modal = null

func _render() -> void:
	_close_sub()
	if is_instance_valid(_ui_root): remove_child(_ui_root); _ui_root.queue_free()
	_slot_sel_frames.clear()

	var root := Control.new(); root.size = Vector2(640, 1055); root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root); _ui_root = root

	var bg_t: Texture2D = CCL.tex("UIPlay/DeskTop/otherDi.jpg")
	if bg_t != null:
		var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.texture = bg_t; bg.size = root.size; root.add_child(bg)

	# 原版 UIFullWinBackBase 顶栏
	var up_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_up.png")
	if up_t != null: var ups := TextureRect.new(); ups.texture = up_t; root.add_child(ups)
	var tb_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_titile_bk.png")
	if tb_t != null:
		var tb := TextureRect.new(); tb.texture = tb_t; tb.position = Vector2((640.0 - tb_t.get_width()) * 0.5, 4); root.add_child(tb)
		var tl: Label = SubPanels.make_lb(tb, "掠  夺" if _view == "MAIN" else "挑  战", Vector2(0, 6), tb.size, 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
		tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var fm_l: Texture2D = CCL.tex("UIPlay/FormMain/FM_Left.png")
	if fm_l != null: var fl := TextureRect.new(); fl.texture = fm_l; fl.z_index = 12; root.add_child(fl)
	var ch_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_chilun.png")
	if ch_t != null: var ch := TextureRect.new(); ch.texture = ch_t; ch.position = Vector2(640.0 - ch_t.get_width(), 0); ch.z_index = 12; root.add_child(ch)

	var b_back := Dialogs._make_btn(root, "idBack", "", Vector2(18, 6), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, func():
		if _view == "CHALLENGE": _view = "MAIN"; _render()
		else: close_requested.emit()
	)
	b_back.z_index = 16

	if _view == "MAIN":
		_render_hexagon_main(root)
	else:
		_render_challenge_list(root)

# === 1. 六角星主界面 (严格对齐 UIPlunder.xml & 贴吧原版图 4!) ===
func _render_hexagon_main(root: Control) -> void:
	# 右上帮助键 Res/UIPlay/DeskTop/help-mid.png (RightTop -25,-5, 65x72)
	var bh := Dialogs._make_btn(root, "idHelpBtn", "", Vector2(548, 8), Vector2(65, 72), "UIPlay/DeskTop/help-mid.png", "UIPlay/DeskTop/help-mid.png", "UIPlay/DeskTop/help-mid.png", "", 20, _open_help_dialog)
	bh.z_index = 16

	# 剩余次数 & 次数回复倒计时 (严格对齐 UIPlunder.xml:30-50!)
	SubPanels.make_lb(root, "剩余次数：", Vector2(88, 128), Vector2(130, 32), 24, "FFD15F")
	_times_lbl = SubPanels.make_lb(root, "25/25", Vector2(214, 128), Vector2(100, 32), 24, "F0FFFC")
	SubPanels.make_lb(root, "次数回复：", Vector2(336, 128), Vector2(130, 32), 24, "FFD15F")
	_timer_lbl = SubPanels.make_lb(root, "00:00", Vector2(462, 128), Vector2(100, 32), 24, "F0FFFC")

	# 六角星核心中心 (320, 540)
	var center := Vector2(320.0, 540.0)
	var md_t: Texture2D = CCL.tex("UIPlay/Plunder/plunder_middleDi.png")
	if md_t != null:
		var md := TextureRect.new(); md.texture = md_t; md.position = center - md_t.get_size() * 0.5; md.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(md)

	# 中央旋转圆盘 idYuanDi + 金色指针 idJianTou (居中 center + (-5, -8))
	var dial_c := Vector2(center.x - 5.0, center.y - 8.0)
	var yd_t: Texture2D = CCL.tex("UIPlay/Plunder/plunder_yuanpan.png")
	if yd_t != null:
		_yuandi = TextureRect.new(); _yuandi.texture = yd_t; _yuandi.size = yd_t.get_size()
		_yuandi.pivot_offset = yd_t.get_size() * 0.5; _yuandi.position = dial_c - yd_t.get_size() * 0.5
		_yuandi.rotation_degrees = float(60 * (_sel_tag - 1)); _yuandi.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(_yuandi)

	var jt_t: Texture2D = CCL.tex("UIPlay/Plunder/plunder_jiantou.png")
	if jt_t != null:
		_jiantou = TextureRect.new(); _jiantou.texture = jt_t; _jiantou.size = jt_t.get_size()
		_jiantou.pivot_offset = jt_t.get_size() * 0.5; _jiantou.position = dial_c - jt_t.get_size() * 0.5
		_jiantou.rotation_degrees = float(60 * (_sel_tag - 1) + 30); _jiantou.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(_jiantou)

	# 中央 225x226 大圆钮 idFuncBtn + 自动切换「掠 夺 / 合 成」文字贴图!
	var b_fn := Dialogs._make_btn(root, "idFuncBtn", "", dial_c - Vector2(112.5, 113.0), Vector2(225, 226),
		"UIPlay/Plunder/plunder_btn_nor.png", "UIPlay/Plunder/plunder_btn_sel.png", "UIPlay/Plunder/plunder_btn_nor.png", "", 22, _on_center_func_pressed)
	b_fn.z_index = 6
	var t_ld: Texture2D = CCL.tex("UIPlay/Plunder/plunder_txt_lueduo.png")
	if t_ld != null:
		_txt_lueduo = TextureRect.new(); _txt_lueduo.texture = t_ld; _txt_lueduo.position = (b_fn.size - t_ld.get_size()) * 0.5; _txt_lueduo.mouse_filter = Control.MOUSE_FILTER_IGNORE; b_fn.add_child(_txt_lueduo)
	var t_hc: Texture2D = CCL.tex("UIPlay/Plunder/plunder_txt_hecheng.png")
	if t_hc != null:
		_txt_hecheng = TextureRect.new(); _txt_hecheng.texture = t_hc; _txt_hecheng.position = (b_fn.size - t_hc.get_size()) * 0.5; _txt_hecheng.mouse_filter = Control.MOUSE_FILTER_IGNORE; b_fn.add_child(_txt_hecheng)

	# 6 个助手碎片槽 (严格按 UIPlunder.xml:55-79 六边形坐标!)
	for sl in _cfg.get("slots", []):
		var tag: int = int(sl["tag"])
		var sx: float = center.x + float(sl["cx"])
		var sy: float = center.y - float(sl["cy"]) # Cocos Y 向上 -> Godot Y 向下
		var cell := Control.new(); cell.position = Vector2(sx - 58.0, sy - 58.0); cell.size = Vector2(116, 116); cell.z_index = 8
		root.add_child(cell)

		var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = cell.size; bk.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(bk)
		var gd: Texture2D = CCL.tex("UIPlay/bj-%s.png" % str(sl.get("color", "blue")))
		if gd != null: var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(3, 3); s1.size = Vector2(110, 110); s1.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(s1)
		var ic_t: Texture2D = CCL.tex("Fabaos/MiniFabaos/%s.png" % str(sl["icon"]))
		if ic_t != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = ic_t; s2.position = Vector2(8, 8); s2.size = Vector2(100, 100); s2.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(s2)
		var fr_t: Texture2D = CCL.tex("UIIcon/iconKuang/equie-%s.png" % str(sl.get("color", "blue")))
		if fr_t == null: fr_t = CCL.tex("UIIcon/iconKuang/prop-%s.png" % str(sl.get("color", "blue")))
		if fr_t != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr_t; s3.size = cell.size; s3.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(s3)

		# 100% 原版右上角标 UIIcon/EquipType/elem-<xb/yb/tb>.png (白字无暗框，严格对齐 UIFabaoBase.xml:87-90!)
		var et_t: Texture2D = CCL.tex("UIIcon/EquipType/elem-%s.png" % str(sl.get("elem", "xb")))
		if et_t != null:
			var etsp := TextureRect.new(); etsp.texture = et_t
			etsp.position = Vector2(cell.size.x - et_t.get_width() - 4.0, 4.0)
			etsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(etsp)

		# 选中高亮框 110x110cover.png
		var sel_f := TextureRect.new(); sel_f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sel_f.texture = CCL.tex("UIPlay/110x110cover.png")
		sel_f.size = cell.size; sel_f.visible = (tag == _sel_tag); sel_f.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(sel_f)
		_slot_sel_frames[tag] = sel_f

		# 底部助手名称 + 碎片进度 x/5 (UIPlunder/UIFabaoBase.xml)
		var has_n: int = _get_part_count(int(sl["part_id"]))
		var need_n: int = int(sl.get("need", 5))
		SubPanels.make_lb(cell, str(sl["name"]), Vector2(-12, 118), Vector2(140, 24), 20, "FFFFFF", true)
		SubPanels.make_lb(cell, "%d/%d" % [has_n, need_n], Vector2(-12, 140), Vector2(140, 24), 20, "6DFF66" if has_n >= need_n else "FFFFFF", true)

		var tap := Button.new(); tap.flat = true; tap.focus_mode = Control.FOCUS_NONE; tap.size = cell.size; cell.add_child(tap)
		tap.pressed.connect(func(): _select_slot_tag(tag))

	_sync_center_btn_label()

func _select_slot_tag(tag: int) -> void:
	if tag == _sel_tag: return
	_sel_tag = tag
	_st["last_tag"] = tag; _save_state()
	for k in _slot_sel_frames.keys():
		(_slot_sel_frames[k] as Control).visible = (int(k) == _sel_tag)
	# 原版 UIPlunder.lua:149 moveJianTouByItemTag 弹性旋转动画!
	var target_deg: float = float(60 * (tag - 1) + 30)
	if is_instance_valid(_jiantou):
		var tw1: Tween = _jiantou.create_tween()
		tw1.tween_property(_jiantou, "rotation_degrees", target_deg, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	if is_instance_valid(_yuandi):
		var tw2: Tween = _yuandi.create_tween()
		tw2.tween_property(_yuandi, "rotation_degrees", target_deg - 30.0, 0.30).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	_sync_center_btn_label()

func _sync_center_btn_label() -> void:
	var sl: Dictionary = _get_slot_by_tag(_sel_tag)
	var can_make: bool = _get_part_count(int(sl.get("part_id", 0))) >= int(sl.get("need", 5))
	if is_instance_valid(_txt_lueduo): _txt_lueduo.visible = not can_make
	if is_instance_valid(_txt_hecheng): _txt_hecheng.visible = can_make

func _on_center_func_pressed() -> void:
	var sl: Dictionary = _get_slot_by_tag(_sel_tag)
	var pid: int = int(sl.get("part_id", 437100001))
	var fid: int = int(sl.get("fabao_id", 237100001))
	var need_n: int = int(sl.get("need", 5))
	var has_n: int = _get_part_count(pid)
	if has_n >= need_n:
		# 原版 SCPlunder.lua:MakeItem — 消耗 5 部件并真实合成船宝宝法宝入库!
		_account.call("s9d_trade", {"consume_items": {str(pid): need_n}})
		if not _st.has("parts"): _st["parts"] = {}
		_st["parts"][str(pid)] = maxi(0, _get_part_count(pid) - need_n)
		_save_state()
		var tr2: Dictionary = _account.call("s8_recruit_fabaos", 0, [fid])
		if not tr2.get("published", false):
			Dialogs.show_brocast(get_tree().current_scene, "装备栏已满，合成失败！", "red"); return
		_render()
		Dialogs.show_comfirm(get_tree().current_scene, "#FFD15F恭喜你获得舰娘助手！#FFFFFF\n成功合成 #00FF00【%s】×1#FFFFFF，已存入装备库！" % str(sl["name"]), Callable(), Callable(), 1, "确 定", "", "合成获得")
	else:
		_view = "CHALLENGE"
		_render()

# === 2. 「挑 战」对手列表 (严格对齐 UIPlunderChallenge.xml & 贴吧原版图 3!) ===
func _render_challenge_list(root: Control) -> void:
	# 右上刷新键 Res/UIPlay/Plunder/update_btn_nor/sel.png (113x88, 2秒冷却!)
	var b_up := Dialogs._make_btn(root, "idUpdateBtn", "", Vector2(526, 0), Vector2(113, 88),
		"UIPlay/Plunder/update_btn_nor.png", "UIPlay/Plunder/update_btn_sel.png", "UIPlay/Plunder/update_btn_nor.png", "", 20, func():
		var now_s: float = float(Time.get_ticks_msec()) / 1000.0
		if now_s < _refresh_cd_until:
			Dialogs.show_brocast(get_tree().current_scene, "操作过快,请稍后再试!", "red"); return
		_refresh_cd_until = now_s + 2.0
		_roll_opponents()
		_render()
	)
	b_up.z_index = 16

	# 顶部次数条 + lineBg + diTuBg 列表容器
	SubPanels.make_lb(root, "剩余次数：", Vector2(88, 108), Vector2(130, 32), 24, "FFD15F")
	_times_lbl = SubPanels.make_lb(root, "25/25", Vector2(214, 108), Vector2(100, 32), 24, "F0FFFC")
	SubPanels.make_lb(root, "次数回复：", Vector2(336, 108), Vector2(130, 32), 24, "FFD15F")
	_timer_lbl = SubPanels.make_lb(root, "00:00", Vector2(462, 108), Vector2(100, 32), 24, "F0FFFC")

	var dt_t: Texture2D = CCL.tex("UIPlay/FB/diTuBg.png")
	if dt_t != null:
		var dt := NinePatchRect.new(); dt.texture = dt_t; dt.position = Vector2(16, 152); dt.size = Vector2(608, 868)
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: dt.set_patch_margin(s, 22)
		root.add_child(dt)
	var ln_t: Texture2D = CCL.tex("UIPlay/FB/lineBg.png")
	if ln_t != null: var ln := TextureRect.new(); ln.texture = ln_t; ln.position = Vector2(0, 144); root.add_child(ln)

	var vb := VBoxContainer.new(); vb.position = Vector2(10, 174); vb.size = Vector2(620, 826)
	vb.add_theme_constant_override("separation", 4); root.add_child(vb)

	var bb_t: Texture2D = CCL.tex("UIPlay/FB/battleBack.png")
	var bs_t: Texture2D = CCL.tex("UICellBack/cellBack_sel_hui4.png")
	var fbg_t: Texture2D = CCL.tex("UIPlay/FormMain/FightCap_BG.png")
	var fzd_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_zhandouli.png")

	for opp in _opponents:
		var row := Control.new(); row.custom_minimum_size = Vector2(620, 158); row.size = Vector2(620, 158); vb.add_child(row)
		if bb_t != null: var bsp := TextureRect.new(); bsp.texture = bb_t; bsp.position = Vector2((620.0 - bb_t.get_width()) * 0.5, 0); bsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(bsp)
		var sel_sp: TextureRect = null
		if bs_t != null: sel_sp = TextureRect.new(); sel_sp.texture = bs_t; sel_sp.position = Vector2((620.0 - bs_t.get_width()) * 0.5, 0); sel_sp.visible = false; sel_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(sel_sp)

		SubPanels.make_lb(row, "等级:%d" % int(opp["lv"]), Vector2(46, 10), Vector2(130, 26), 22, "FFFFFF")
		# 头像
		var av := Control.new(); av.position = Vector2(48, 46); av.size = Vector2(96, 96); av.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(av)
		var bk0 := TextureRect.new(); bk0.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk0.texture = CCL.tex("UIPlay/110x110card.png"); bk0.size = av.size; av.add_child(bk0)
		var it0: Texture2D = CCL.tex("Cards/head/%s.png" % str(opp["icon"]))
		if it0 != null: var sp0 := TextureRect.new(); sp0.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp0.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; sp0.texture = it0; sp0.position = Vector2(4, 4); sp0.size = Vector2(88, 88); av.add_child(sp0)
		var fr0: Texture2D = CCL.tex("UIIcon/iconKuang/prop-blue.png")
		if fr0 != null: var fsp0 := TextureRect.new(); fsp0.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; fsp0.texture = fr0; fsp0.size = av.size; av.add_child(fsp0)

		# 战斗力 + 昵称
		if fbg_t != null: var f1 := TextureRect.new(); f1.texture = fbg_t; f1.position = Vector2(158, 52); f1.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(f1)
		if fzd_t != null: var f2 := TextureRect.new(); f2.texture = fzd_t; f2.position = Vector2(172, 26); f2.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(f2)
		SubPanels.make_lb(row, str(int(opp["cap"])), Vector2(302, 46), Vector2(180, 38), 33, "FFEBA3")
		SubPanels.make_lb(row, str(opp["name"]), Vector2(174, 100), Vector2(280, 32), 24, "F0FFFC")

		# 原版右侧掉率标 idDiaol: diaolv_gao / diaolv_zhong / diaolv_di.png!
		var rate_s: String = str(opp.get("rate", "高概率"))
		var r_rel: String = "UIPlay/CardList/diaolv_gao.png" if rate_s == "高概率" else ("UIPlay/CardList/diaolv_zhong.png" if rate_s == "中概率" else "UIPlay/CardList/diaolv_di.png")
		var rt: Texture2D = CCL.tex(r_rel)
		if rt != null:
			var rsp := TextureRect.new(); rsp.texture = rt; rsp.position = Vector2(510, 96); rsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(rsp)

		var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = row.size; row.add_child(hit)
		hit.button_down.connect(func(): if sel_sp != null: sel_sp.visible = true)
		hit.button_up.connect(func(): if sel_sp != null: sel_sp.visible = false)
		var o_cap: Dictionary = opp
		hit.pressed.connect(func():
			if int(_st.get("times", 0)) <= 0:
				Dialogs.show_brocast(get_tree().current_scene, "掠夺次数不足，每10分钟恢复1次!", "red"); return
			_open_select_form(o_cap)
		)

# === 3. 原版「队 列」选阵型开战 (SCPlunderChallenge.lua:SelectFight -> UIFormTabs.OpenSelectForm("Plunder")) ===
func _open_select_form(opp: Dictionary) -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 140; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var qbg_t: Texture2D = CCL.tex("UIPlay/DeskTop/otherDi.jpg")
	if qbg_t == null: qbg_t = CCL.tex("UIPlay/fenjie/fenjieditu.jpg")
	if qbg_t != null:
		var qbg := TextureRect.new(); qbg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; qbg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		qbg.texture = qbg_t; qbg.size = ov.size; qbg.mouse_filter = Control.MOUSE_FILTER_STOP; ov.add_child(qbg)

	var ui_ft := Control.new(); ui_ft.name = "UIFormTabs"; ui_ft.position = Vector2(0, 34); ui_ft.size = Vector2(640, 1021); ov.add_child(ui_ft)
	var up_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_up.png")
	if up_t != null: var ups := TextureRect.new(); ups.texture = up_t; ups.position = Vector2(0, 30 - up_t.get_height()); ui_ft.add_child(ups)
	var tbk_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_titile_bk.png")
	if tbk_t != null:
		var tbk := TextureRect.new(); tbk.texture = tbk_t; tbk.position = Vector2(320.0 - tbk_t.get_width() * 0.5, 35.0 - tbk_t.get_height() * 0.5); ui_ft.add_child(tbk)
		var ttl: Label = SubPanels.make_lb(tbk, "队 列", Vector2(0, 6), tbk.size, 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
		ttl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var fm_l: Texture2D = CCL.tex("UIPlay/FormMain/FM_Left.png")
	if fm_l != null: var fl := TextureRect.new(); fl.texture = fm_l; fl.z_index = 111; ui_ft.add_child(fl)
	var ch_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_chilun.png")
	if ch_t != null: var ch := TextureRect.new(); ch.texture = ch_t; ch.position = Vector2(640.0 - ch_t.get_width(), 0); ch.z_index = 111; ui_ft.add_child(ch)
	Dialogs._make_btn(ui_ft, "idClose", "", Vector2(27.5, 1.0), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, _close_sub).z_index = 113

	var desc := Control.new(); desc.position = Vector2(0, 165.5); desc.size = Vector2(640, 647); desc.z_index = 112; ui_ft.add_child(desc)
	var q: Control = preload("res://scripts/original_brain/original_a11b_selectform_stage91a11b.gd").new()
	if q.call("bind_account", _account, -1):
		q.position = Vector2(0, 50); q.set("_battle", true); desc.add_child(q)
		if _sel_form_idx == 1: q.call("change_form", 1)
		else: q.call("_rebuild_queue")
		q.connect("member_requested", func(_slot: int): _close_sub(); open_form_edit_requested.emit())
		var go_node: Control = q.find_child("idSelectForm", true, false) as Control
		var go_pos: Vector2 = (desc.position + q.position + go_node.position) if go_node != null else Vector2(247.0, 756.0)
		if go_node != null: go_node.visible = false
		var top_go := Dialogs._make_btn(ui_ft, "idTopPlunderGo", "", go_pos, Vector2(146, 146),
			"UIPlay/SelectForm/btn_kaizhan_nor.png", "UIPlay/SelectForm/btn_kaizhan_sel.png", "UIPlay/SelectForm/btn_kaizhan_nor.png", "", 22, func():
			var f_use: int = int(q.get("_form")) % 2
			_sel_form_idx = f_use
			_close_sub()
			plunder_fight_launch_requested.emit(_get_slot_by_tag(_sel_tag), opp, f_use)
		)
		top_go.z_index = 300

# === 4. 原版帮助弹窗 UIHelp (Help.lua["plunder"]!) ===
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
		dv.get_parent().add_child(sc); dv.visible = false; _help_sc = sc
		var rl := RichTextLabel.new(); rl.bbcode_enabled = true; rl.fit_content = true; rl.scroll_active = false
		rl.custom_minimum_size = Vector2(dv.size.x - 16, 0)
		var tf: Font = CCL.ttf()
		if tf != null: rl.add_theme_font_override("normal_font", tf)
		rl.add_theme_font_size_override("normal_font_size", 24); rl.add_theme_constant_override("line_separation", 10)
		rl.text = _convert_help_rich(str(_cfg.get("help_plunder", "")))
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
			if ci >= 0 and ci + 9 <= tag.length():
				out += "[color=#" + tag.substr(ci + 3, 6) + "]"; stack.push_back(true)
			else: stack.push_back(false)
			i = end_i + 1
		else:
			out += s[i]; i += 1
	while not stack.is_empty():
		if stack.pop_back(): out += "[/color]"
	return out.strip_edges()

var _help_sc: ScrollContainer = null
var _hdrag_on: bool = false
var _hdrag_y: float = 0.0
var _hdrag_d: float = 0.0

func _input(ev: InputEvent) -> void:
	if not is_visible_in_tree() or not is_instance_valid(_help_sc): return
	var bar: ScrollBar = _help_sc.get_v_scroll_bar()
	var hi: int = maxi(0, int(floor(bar.max_value - bar.page)))
	if hi <= 0: return
	var cur: Vector2 = get_global_mouse_position()
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed and _help_sc.get_global_rect().has_point(cur):
			_help_sc.scroll_vertical = clampi(_help_sc.scroll_vertical - 96, 0, hi); get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed and _help_sc.get_global_rect().has_point(cur):
			_help_sc.scroll_vertical = clampi(_help_sc.scroll_vertical + 96, 0, hi); get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and _help_sc.get_global_rect().has_point(cur): _hdrag_on = true; _hdrag_y = cur.y; _hdrag_d = 0.0
			elif not mb.pressed: _hdrag_on = false
	elif ev is InputEventMouseMotion and _hdrag_on:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): _hdrag_on = false; return
		var dy: float = cur.y - _hdrag_y; _hdrag_y = cur.y; _hdrag_d += absf(dy)
		if _hdrag_d >= 6.0: _help_sc.scroll_vertical = clampi(_help_sc.scroll_vertical - int(round(dy)), 0, hi); get_viewport().set_input_as_handled()
