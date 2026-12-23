extends Control
# Stage 8C (Polished): Level Reward Milestones with Back button + Wheel & Left-Drag Scroll!

signal close_requested

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const SAVE_PATH: String = "user://jn_level_tasks_claimed_v1.json"

const MILESTONES: Array = [
	{"lv": 5,  "gold": 100,  "money": 10000,  "items": {"7011": 5}, "desc": "100钻石 + 1万资源 + 5开发券"},
	{"lv": 10, "gold": 200,  "money": 20000,  "items": {"501000001": 10}, "desc": "200钻石 + 2万资源 + 10加速维修"},
	{"lv": 15, "gold": 300,  "money": 30000,  "items": {"331000001": 10, "331000002": 10}, "desc": "300钻石 + 3万资源 + 突破材料×20"},
	{"lv": 20, "gold": 500,  "money": 50000,  "items": {"8001": 5, "8007": 5}, "desc": "500钻石 + 5万资源 + 5金钥匙 + 5青铜箱"},
	{"lv": 25, "gold": 600,  "money": 80000,  "items": {"331000003": 15, "331000004": 15}, "desc": "600钻石 + 8万资源 + 高级突破材×30"},
	{"lv": 30, "gold": 800,  "money": 120000, "items": {"7011": 20}, "desc": "800钻石 + 12万资源 + 20开发券"},
	{"lv": 40, "gold": 1200, "money": 200000, "items": {"501000001": 30}, "desc": "1200钻石 + 20万资源 + 30加速维修"},
	{"lv": 50, "gold": 2000, "money": 500000, "items": {"8001": 20}, "desc": "2000钻石 + 50万资源 + 20金钥匙"},
]

var _account: RefCounted = null
var _claimed: Dictionary = {}
var _xml_root: Control = null
var _scroll: ScrollContainer = null
var _drag_on: bool = false
var _drag_y: float = 0.0
var _drag_dist: float = 0.0

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	if FileAccess.file_exists(SAVE_PATH):
		var p: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if p is Dictionary: _claimed = p
	name = "NativePage_LevelTask_8C"
	position = Vector2.ZERO; size = Vector2(640, 1138); z_index = 200
	mouse_filter = Control.MOUSE_FILTER_PASS
	_render()
	return true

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

func _save_claimed() -> void:
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_claimed)); f.close()

func _render() -> void:
	_scroll = null; _drag_on = false; _drag_dist = 0.0
	if is_instance_valid(_xml_root): remove_child(_xml_root); _xml_root.queue_free()

	var root := Control.new(); root.position = Vector2(0, 158); root.size = Vector2(640, 898); root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root); _xml_root = root

	var panel := Control.new(); panel.position = Vector2(0, 80); panel.size = Vector2(640, 818); panel.mouse_filter = Control.MOUSE_FILTER_STOP; root.add_child(panel)
	var mid_t: Texture2D = CCL.tex("UIPlay/beijing-mid.png")
	if mid_t != null:
		var m := NinePatchRect.new(); m.texture = mid_t; m.size = panel.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: m.set_patch_margin(s, 41)
		panel.add_child(m)
	var diao: Texture2D = CCL.tex("UIDec/zs_diaojia.png")
	if diao != null:
		var ds := TextureRect.new(); ds.texture = diao; ds.position = Vector2((640.0 - diao.get_width()) * 0.5, -10); panel.add_child(ds)

	var tbg: Texture2D = CCL.tex("UIPlay/beijing-title.png")
	if tbg != null:
		var ts := TextureRect.new(); ts.texture = tbg; ts.position = Vector2((640.0 - tbg.get_width()) * 0.5, 16); root.add_child(ts)
	SubPanels.make_lb(root, "等级礼包", Vector2(160, 20), Vector2(320, 50), 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	Dialogs._make_btn(root, "idWinClose", "", Vector2(20, 8), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 22, func(): close_requested.emit())

	var cur_lv: int = int(_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_level", 1))
	var sc := ScrollContainer.new(); sc.position = Vector2(0, 22); sc.size = Vector2(640, panel.size.y - 42)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	panel.add_child(sc); _scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 4); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	var bg2: Texture2D = CCL.tex("UICellBack/cellBack_Style2_nor.png")
	for m in MILESTONES:
		var req_lv: int = int(m["lv"])
		var taken: bool = bool(_claimed.get(str(req_lv), false))
		var ready: bool = (cur_lv >= req_lv) and (not taken)
		var row := Control.new(); row.custom_minimum_size = Vector2(640, 124); row.size = Vector2(640, 124); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
		if bg2 != null:
			var cb := TextureRect.new(); cb.texture = bg2; cb.position = Vector2((640.0 - bg2.get_width()) * 0.5, 0); cb.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(cb)
		SubPanels.make_lb(row, "提督等级达到 Lv.%d" % req_lv, Vector2(46, 16), Vector2(360, 32), 24, "6DFF66" if ready else ("AAAAAA" if taken else "FFD15F"))
		SubPanels.make_lb(row, str(m["desc"]), Vector2(46, 56), Vector2(390, 44), 20, "F0FFFC").autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		if taken:
			SubPanels.make_lb(row, "已领取", Vector2(468, 40), Vector2(120, 40), 24, "9BE651", true)
		else:
			var m_cap: Dictionary = m
			var btn := Dialogs._make_btn(row, "idClaimLv", "领 取" if ready else "未达成", Vector2(466, 38), Vector2(124, 46),
				"UIPlay/btn-3-nor.png", "UIPlay/btn-3-sel.png", "UIPlay/btn-3-dis.png", "UIFont/25haohan.fnt", 22, func():
				var res: Dictionary = _account.call("s8_claim_level_task", int(m_cap["lv"]), int(m_cap["gold"]), int(m_cap["money"]), m_cap["items"])
				if res.get("published", false):
					_claimed[str(m_cap["lv"])] = true; _save_claimed(); _render()
					Dialogs.show_brocast(get_tree().current_scene, "领取 Lv.%d 等级奖励成功！" % int(m_cap["lv"]), "green")
			)
			btn.disabled = not ready
