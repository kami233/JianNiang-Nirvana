extends Control
# Stage 9H (100% Source-Aligned RepairBattle — 底栏战斗 → 复兴之冀望):
# Strictly implements UIRepairBattle.xml + UIRepairBattleCell.xml + MaintainScene[20001] + Help["repair"]
# + Native SelectForm (UIFormTabs + original_a11b_selectform_stage91a11b) + Daily 3/4/5 victory counters!

signal close_requested
signal open_form_edit_requested
signal repair_battle_launch_requested(diff_info: Dictionary, form_idx: int)

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const SAVE_PATH: String = "user://jn_stage9h_repair_battle_v1.json"

var _account: RefCounted = null
var _cfg: Dictionary = {}
var _st: Dictionary = {}
var _ui_root: Control = null
var _sub_modal: Control = null
var _sel_form_idx: int = 0

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	var cp: String = "res://legacy_ui/original_brain/RepairBattleConfig.json"
	if FileAccess.file_exists(cp):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(cp))
		if parsed is Dictionary: _cfg = parsed
	_load_state()
	name = "NativePage_RepairBattle_9H"
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 220
	mouse_filter = Control.MOUSE_FILTER_PASS
	_render()
	return true

func _load_state() -> void:
	var today: String = Time.get_date_string_from_system()
	if FileAccess.file_exists(SAVE_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if d is Dictionary and str(d.get("day", "")) == today:
			_st = d; return
	_st = {"day": today, "used": {"1": 0, "2": 0, "3": 0}}
	_save_state()

func _save_state() -> void:
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_st)); f.close()

# 原版 SCFight.lua:249 — 仅胜场累加每日次数 (败场次数不变、燃料照扣!)
func on_repair_battle_finished(diff_idx: int, won: bool) -> void:
	_load_state()
	if won:
		var k: String = str(diff_idx)
		_st["used"][k] = int(_st["used"].get(k, 0)) + 1
		_save_state()
	_render()

func _close_sub() -> void:
	_help_sc = null
	if is_instance_valid(_sub_modal): remove_child(_sub_modal); _sub_modal.queue_free(); _sub_modal = null

func _render() -> void:
	_close_sub()
	if is_instance_valid(_ui_root): remove_child(_ui_root); _ui_root.queue_free()

	var wrapper := Control.new(); wrapper.size = Vector2(640, 1055); wrapper.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(wrapper); _ui_root = wrapper

	# 原版深海金属背景 (绝不露母港蓝天!)
	var bg_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieditu.jpg")
	if bg_t != null:
		var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.texture = bg_t; bg.size = wrapper.size; wrapper.add_child(bg)

	# 100% 直读 UIRepairBattle.json (640x644, 居中偏下 + 顶部关闭/帮助 + 底部 k-scale4 奖励说明!)
	var built: Dictionary = CCL.build_layout("UIRepairBattle", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	wrapper.add_child(root)

	for cb in root.find_children("idWinClose", "TextureButton", true, false):
		(cb as TextureButton).pressed.connect(func(): close_requested.emit())
	var b_help: TextureButton = ids.get("idHelp") as TextureButton
	if b_help != null: b_help.pressed.connect(_open_help_dialog)
	var tt: Label = ids.get("idTitleText") as Label
	if tt != null: CCL.set_text(tt, "复兴之冀望")

	# 原版底部奖励说明富文本 (修复原版拼写 Buttom->Bottom 多偏移 320px，精准居中 x=29!)
	var des_n: Node = ids.get("idDes") as Node
	if des_n is RichTextLabel:
		var rtl: RichTextLabel = des_n as RichTextLabel
		var des_box: Control = rtl.get_parent() as Control
		if des_box != null: des_box.position.x = (640.0 - des_box.size.x) * 0.5
		rtl.position = Vector2(130, 26); rtl.size = Vector2(442, 36)
		rtl.text = CCL.rich_bbcode(str(_cfg.get("desc", "#ffffff击败敌人可获得大量#18ff00加速维修装置")))

	# 隐藏原生 LuaTableView 占位，按精确 Pos LeftBottom(28, 100), ViewSize(582, 520) 挂载 3 行原版 UIRepairBattleCell!
	var old_tv: Control = ids.get("idChildView") as Control
	var tv_pos: Vector2 = old_tv.position if old_tv != null else Vector2(28, 24)
	var tv_sz: Vector2 = old_tv.size if old_tv != null else Vector2(584, 520)
	if old_tv != null: old_tv.visible = false

	var vb := VBoxContainer.new(); vb.position = tv_pos; vb.size = tv_sz
	vb.add_theme_constant_override("separation", 6); vb.mouse_filter = Control.MOUSE_FILTER_PASS
	(old_tv.get_parent() if old_tv != null else root).add_child(vb)

	var acc_st: Dictionary = _account.call("account_view").get("state", {})
	var cur_lv: int = int(acc_st.get("packet_context", {}).get("m_level", 1))
	var cur_en: int = int(acc_st.get("packet_context", {}).get("m_energy", 0))

	for diff in _cfg.get("difficulties", []):
		var d_idx: int = int(diff["index"])
		var req_lv: int = int(diff["level_req"])
		var max_t: int = int(diff["times"])
		var used_t: int = int(_st.get("used", {}).get(str(d_idx), 0))
		var energy_c: int = int(diff["energy"])

		var cb: Dictionary = CCL.build_layout("UIRepairBattleCell", Vector2(584, 129))
		if cb.is_empty(): continue
		var cell: Control = cb["root"]; var cids: Dictionary = cb["ids"]
		cell.custom_minimum_size = Vector2(584, 129); cell.size = Vector2(584, 129); cell.mouse_filter = Control.MOUSE_FILTER_PASS
		vb.add_child(cell)

		# 原版 SetIcon -> Res/UIIcon/wxzIcon/wxz_{1,2,3}.png
		var sp_ic: TextureRect = cids.get("idSprite") as TextureRect
		if sp_ic != null:
			CCL.set_tex(sp_ic, "UIIcon/wxzIcon/%s.png" % str(diff["icon"]))
			sp_ic.z_index = 4
		var id_lay: Node = cids.get("idLayer") as Node
		var nl: Label = (id_lay.get_node_or_null("idName") as Label) if id_lay != null else null
		if nl == null:
			var nls: Array = cell.find_children("idName", "Label", true, false)
			if not nls.is_empty(): nl = nls[-1] as Label
		if nl != null:
			nl.visible = true; nl.z_index = 6
			CCL.set_text(nl, str(diff["name"]))
		var ll: Label = cids.get("idLevel") as Label
		if ll != null:
			CCL.set_text(ll, str(req_lv))
			if cur_lv < req_lv: ll.add_theme_color_override("font_color", Color("FF5252"))
		var cl: Label = cids.get("idCap") as Label
		if cl != null: CCL.set_text(cl, str(energy_c))
		var tl_b: Label = cids.get("idTimes") as Label
		if tl_b != null:
			CCL.set_text(tl_b, "%d/%d" % [used_t, max_t])
			if used_t >= max_t: tl_b.add_theme_color_override("font_color", Color("FF5252"))

		var sel_sp: Control = cids.get("idBackSel") as Control
		var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = cell.size; hit.z_index = 10
		cell.add_child(hit)
		hit.button_down.connect(func(): if sel_sp != null: sel_sp.visible = true)
		hit.button_up.connect(func(): if sel_sp != null: sel_sp.visible = false)

		var d_cap: Dictionary = diff
		hit.pressed.connect(func():
			if cur_lv < req_lv:
				Dialogs.show_brocast(get_tree().current_scene, "等级不足，不能挑战", "red"); return
			if used_t >= max_t:
				Dialogs.show_brocast(get_tree().current_scene, "挑战次数已用完!", "red"); return
			if cur_en < energy_c:
				Dialogs.show_energy_not_enough(get_tree().current_scene, _account, func(): _render()); return
			# 严格按原版 SCRepairBattle.lua -> 必先打开原装透明「队 列」(SelectForm weixiu 模式)!
			_open_select_form(d_cap)
		)

# === 100% 复用已封案原装透明「队 列」(UIFormTabs + original_a11b_selectform_stage91a11b, weixiu 特殊模式!) ===
func _open_select_form(diff: Dictionary) -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1138); ov.z_index = 120; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var qbg_t: Texture2D = CCL.tex("UIPlay/DeskTop/otherDi.jpg")
	if qbg_t == null: qbg_t = CCL.tex("UIPlay/fenjie/fenjieditu.jpg")
	if qbg_t != null:
		var qbg := TextureRect.new(); qbg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; qbg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		qbg.texture = qbg_t; qbg.size = ov.size; qbg.mouse_filter = Control.MOUSE_FILTER_STOP; ov.add_child(qbg)
	else:
		var dim := ColorRect.new(); dim.color = Color(0.03, 0.11, 0.16, 1.0); dim.size = ov.size; ov.add_child(dim)

	var ui_ft := Control.new(); ui_ft.name = "UIFormTabs"; ui_ft.position = Vector2(0, 34); ui_ft.size = Vector2(640, 1028); ui_ft.mouse_filter = Control.MOUSE_FILTER_STOP
	ov.add_child(ui_ft)
	var up_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_up.png")
	if up_t != null: var up_sp := TextureRect.new(); up_sp.texture = up_t; up_sp.position = Vector2(0, 30 - up_t.get_height()); ui_ft.add_child(up_sp)
	var tbk_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_titile_bk.png")
	if tbk_t != null:
		var tbk := TextureRect.new(); tbk.texture = tbk_t; tbk.position = Vector2(320.0 - tbk_t.get_width() * 0.5, 35.0 - tbk_t.get_height() * 0.5); ui_ft.add_child(tbk)
		var sf_tl: Label = SubPanels.make_lb(tbk, "队 列", Vector2(0, 6), tbk.size, 30, "FFFFFF", true, false, "UIFont/30haohan.fnt"); sf_tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var fm_l: Texture2D = CCL.tex("UIPlay/FormMain/FM_Left.png")
	if fm_l != null: var fl := TextureRect.new(); fl.texture = fm_l; fl.position = Vector2.ZERO; fl.z_index = 111; ui_ft.add_child(fl)
	var ch_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_chilun.png")
	if ch_t != null: var ch := TextureRect.new(); ch.texture = ch_t; ch.position = Vector2(640.0 - ch_t.get_width(), 0); ch.z_index = 111; ui_ft.add_child(ch)
	var gg_t: Texture2D = CCL.tex("UIPlay/FormMain/gonggaodi.png")
	if gg_t != null: var gg := TextureRect.new(); gg.texture = gg_t; gg.position = Vector2(640.0 - gg_t.get_width(), -34); gg.z_index = 111; ui_ft.add_child(gg)

	var back_b := Dialogs._make_btn(ui_ft, "idClose", "", Vector2(60.0 - 32.5, 37.0 - 36.0), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, _close_sub)
	back_b.z_index = 113

	var desc := Control.new(); desc.name = "idDescView"; desc.position = Vector2(0, 165.5); desc.size = Vector2(640, 647); desc.z_index = 112; ui_ft.add_child(desc)
	var q: Control = preload("res://scripts/original_brain/original_a11b_selectform_stage91a11b.gd").new()
	if q.call("bind_account", _account, -1):
		q.position = Vector2(0, 50)
		q.set("_battle", true)
		desc.add_child(q)
		if _sel_form_idx == 1: q.call("change_form", 1)
		else: q.call("_rebuild_queue")
		q.connect("member_requested", func(_slot: int): _close_sub(); open_form_edit_requested.emit())

		var btn_atk := Dialogs._make_btn(ui_ft, "idAttack", "", Vector2(640.0 - 129.0, 0), Vector2(129, 111), "UIPlay/FormMain/btn_gongji_nor.png", "UIPlay/FormMain/btn_gongji_sel.png", "UIPlay/FormMain/btn_gongji_nor.png", "", 20, Callable())
		var btn_def := Dialogs._make_btn(ui_ft, "idDef", "", Vector2(640.0 - 129.0, 0), Vector2(129, 111), "UIPlay/FormMain/btn_fangyu_nor.png", "UIPlay/FormMain/btn_fangyu_sel.png", "UIPlay/FormMain/btn_fangyu_nor.png", "", 20, Callable())
		btn_atk.z_index = 113; btn_def.z_index = 113

		var sync_go: Callable = func():
			var cur_f: int = int(q.get("_form"))
			var is_sup: bool = bool(q.call("is_support"))
			btn_atk.visible = (not is_sup) and (cur_f % 2 == 1)
			btn_def.visible = (not is_sup) and (cur_f % 2 == 0)
			if not is_sup: _sel_form_idx = cur_f % 2
			var go_node: Control = q.find_child("idSelectForm", true, false) as Control
			var go_pos: Vector2 = Vector2(247.0, 756.0)
			if go_node != null:
				go_pos = desc.position + q.position + go_node.position
				go_node.visible = false
			var old_top: Node = ui_ft.get_node_or_null("idTopRepairGo")
			if old_top != null: old_top.queue_free()
			if not is_sup:
				var top_go := Dialogs._make_btn(ui_ft, "idTopRepairGo", "", go_pos, Vector2(146, 146),
					"UIPlay/SelectForm/btn_kaizhan_nor.png", "UIPlay/SelectForm/btn_kaizhan_sel.png", "UIPlay/SelectForm/btn_kaizhan_nor.png", "", 22, func():
					var f_use: int = int(q.get("_form"))
					if f_use >= 2: f_use = f_use % 2
					_close_sub()
					repair_battle_launch_requested.emit(diff, f_use)
				)
				top_go.z_index = 300
		btn_atk.pressed.connect(func(): q.call("change_form", 0); sync_go.call())
		btn_def.pressed.connect(func(): q.call("change_form", 1); sync_go.call())
		q.connect("form_changed", func(_nf: int): sync_go.call())
		sync_go.call()

# === 原版 UIHelp.xml 帮助弹窗 (Help.lua["repair"] 三段富文本!) ===
func _open_help_dialog() -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 140; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.55); dim.size = ov.size; ov.add_child(dim)
	var built: Dictionary = CCL.build_layout("UIHelp", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	ov.add_child(root)
	for cb in root.find_children("idWinClose", "TextureButton", true, false): (cb as TextureButton).pressed.connect(_close_sub)
	for lb in root.find_children("idMainTitle", "Label", true, false): CCL.set_text(lb as Label, "复兴之冀望")
	var dv: Control = ids.get("idDescView") as Control
	if dv != null:
		var sc := ScrollContainer.new(); sc.position = dv.position; sc.size = dv.size
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		dv.get_parent().add_child(sc); dv.visible = false; _help_sc = sc
		var rl := RichTextLabel.new(); rl.bbcode_enabled = true; rl.fit_content = true; rl.scroll_active = false
		rl.custom_minimum_size = Vector2(dv.size.x - 16, 0)
		var tf: Font = CCL.ttf()
		if tf != null: rl.add_theme_font_override("normal_font", tf)
		rl.add_theme_font_size_override("normal_font_size", 24)
		rl.add_theme_constant_override("line_separation", 10)
		rl.text = _convert_help_rich(str(_cfg.get("help_repair", "")))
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
