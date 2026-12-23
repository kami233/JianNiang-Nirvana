extends Control
# Stage 8C Authentic Market (对齐 UIMarket.lua):
# - Tab 1: 商 店 (道具 / 燃料包 / 开发券 / 扩容)
# - Tab 2: VIP礼包 (VIP0~VIP6 专属特惠礼包，按当前VIP等级真实购买入账!)
# (船坞建造已完整归位底栏「船坞」UIRecruit.xml!)

signal close_requested

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const VIP_SAVE_PATH: String = "user://jn_vip_gifts_bought_v1.json"

const SHOP_GOODS: Array = [
	{"id": 7004, "name": "大型燃料包", "desc": "使用后立即恢复 100 点燃料", "gold": 50, "money": 0, "items": {"7004": 1}, "icon": "Items/MiniItems/7004.png", "color": "purple"},
	{"id": 7011, "name": "低级开发券 ×5", "desc": "用于装备开发与研制的 5 张开发券", "gold": 100, "money": 0, "items": {"7011": 5}, "icon": "Items/MiniItems/7011.png", "color": "green"},
	{"id": 501000001, "name": "加速维修装置 ×10", "desc": "船坞高速修复专用消耗道具", "gold": 80, "money": 0, "items": {"501000001": 10}, "icon": "Items/MiniItems/501000001.png", "color": "blue"},
	{"id": 8001, "name": "黄金钥匙 ×5", "desc": "开启珍贵宝箱的黄金钥匙", "gold": 100, "money": 0, "items": {"8001": 5}, "icon": "Items/MiniItems/8001.png", "color": "purple"},
	{"id": 8007, "name": "青铜宝箱 ×5", "desc": "在背包中开启可获得资源与钻石", "gold": 0, "money": 10000, "items": {"8007": 5}, "icon": "Items/MiniItems/8007.png", "color": "green"},
	{"id": 990001, "name": "扩充船坞上限 (+5格)", "desc": "永久增加 5 个舰娘持有上限", "gold": 100, "money": 0, "card_slots": 5, "icon": "UIPlay/big-fame.png", "color": "orange"},
	{"id": 990002, "name": "扩充装备仓库 (+5格)", "desc": "永久增加 5 个装备持有上限", "gold": 100, "money": 0, "fabao_slots": 5, "icon": "UIPlay/big-fame.png", "color": "orange"},
	{"id": 331000004, "name": "突破材料包 (4种各×10)", "desc": "铁板/柴油轮机/警戒雷达/四叶螺旋桨各10个", "gold": 200, "money": 0, "items": {"331000001": 10, "331000002": 10, "331000003": 10, "331000004": 10}, "icon": "Items/MiniItems/331000004.png", "color": "blue"},
]

const VIP_GIFTS: Array = [
	{"vip": 0, "name": "VIP0 新手启航礼包", "desc": "大型燃料包×2 + 加速维修×10 + 低级开发券×10", "gold": 10, "items": {"7004": 2, "501000001": 10, "7011": 10}, "color": "green"},
	{"vip": 1, "name": "VIP1 提督专属礼包", "desc": "黄金钥匙×10 + 青铜宝箱×10 + 船坞上限+5", "gold": 88, "items": {"8001": 10, "8007": 10}, "card_slots": 5, "color": "blue"},
	{"vip": 2, "name": "VIP2 精锐整备礼包", "desc": "突破4材料各×20 + 加速维修×20", "gold": 168, "items": {"331000001": 20, "331000002": 20, "331000003": 20, "331000004": 20, "501000001": 20}, "color": "blue"},
	{"vip": 3, "name": "VIP3 旗舰强化礼包", "desc": "低级开发券×30 + 装备仓库+10 + 大型燃料包×3", "gold": 268, "items": {"7011": 30, "7004": 3}, "fabao_slots": 10, "color": "purple"},
	{"vip": 4, "name": "VIP4 舰队司令礼包", "desc": "突破4材料各×40 + 黄金钥匙×20 + 船坞上限+10", "gold": 388, "items": {"331000001": 40, "331000002": 40, "331000003": 40, "331000004": 40, "8001": 20}, "card_slots": 10, "color": "orange"},
	{"vip": 5, "name": "VIP5 王牌提督礼包", "desc": "需 VIP5 解锁：大型燃料包×5 + 突破材各×60", "gold": 588, "items": {"7004": 5, "331000001": 60, "331000002": 60, "331000003": 60, "331000004": 60}, "color": "orange"},
]

var _account: RefCounted = null
var _tab: int = 1 # 1=商店, 2=VIP礼包
var _vip_bought: Dictionary = {}
var _xml_root: Control = null
var _scroll: ScrollContainer = null
var _drag_on: bool = false
var _drag_y: float = 0.0
var _drag_dist: float = 0.0

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	if FileAccess.file_exists(VIP_SAVE_PATH):
		var p: Variant = JSON.parse_string(FileAccess.get_file_as_string(VIP_SAVE_PATH))
		if p is Dictionary: _vip_bought = p
	name = "NativePage_Market_8C"
	position = Vector2.ZERO; size = Vector2(640, 1138); z_index = 200
	mouse_filter = Control.MOUSE_FILTER_PASS
	_render()
	return true

func _save_vip_bought() -> void:
	var f: FileAccess = FileAccess.open(VIP_SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_vip_bought)); f.close()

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
		var ds := TextureRect.new(); ds.texture = diao; ds.position = Vector2((640.0 - diao.get_width()) * 0.5, -10); ds.z_index = 15; panel.add_child(ds)

	Dialogs._make_btn(root, "idClose", "", Vector2(20, 8), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 22, func(): close_requested.emit())

	var tn: Texture2D = CCL.tex("UIPlay/tab-nor.png"); var ts: Texture2D = CCL.tex("UIPlay/tab-sel.png")
	for pair in [[1, "商 店", 136.0], [2, "VIP礼包", 336.0]]:
		var tid: int = pair[0]
		var tb := TextureButton.new(); tb.texture_normal = ts if _tab == tid else tn; tb.texture_pressed = ts
		tb.ignore_texture_size = true; tb.stretch_mode = TextureButton.STRETCH_SCALE
		tb.position = Vector2(pair[2], 14); tb.size = Vector2(174, 66)
		tb.pressed.connect(func(): _tab = tid; _render())
		root.add_child(tb)
		SubPanels.make_lb(tb, pair[1], Vector2.ZERO, tb.size, 28, "FFFFFF" if _tab == tid else "CCCCCC", true, false, "UIFont/30haohan.fnt")

	var sc := ScrollContainer.new(); sc.position = Vector2(0, 22); sc.size = Vector2(640, panel.size.y - 40)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	panel.add_child(sc); _scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 4); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	var bg2: Texture2D = CCL.tex("UICellBack/cellBack_Style2_nor.png")
	if _tab == 1:
		for g in SHOP_GOODS:
			var row := Control.new(); row.custom_minimum_size = Vector2(640, 128); row.size = Vector2(640, 128); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
			if bg2 != null: var cb := TextureRect.new(); cb.texture = bg2; cb.position = Vector2((640.0 - bg2.get_width()) * 0.5, 0); cb.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(cb)
			var ic := Control.new(); ic.position = Vector2(40, 14); ic.size = Vector2(100, 100); row.add_child(ic)
			var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = ic.size; ic.add_child(bk)
			var it: Texture2D = CCL.tex(str(g["icon"]))
			if it != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = it; s2.position = Vector2(8, 8); s2.size = Vector2(84, 84); ic.add_child(s2)
			var fr: Texture2D = CCL.tex("UIIcon/iconKuang/prop-%s.png" % str(g["color"]))
			if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = ic.size; ic.add_child(s3)
			SubPanels.make_lb(row, str(g["name"]), Vector2(156, 16), Vector2(300, 30), 23, SubPanels.color_hex(str(g["color"])))
			SubPanels.make_lb(row, str(g["desc"]), Vector2(156, 52), Vector2(300, 56), 19, "F0FFFC").autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
			SubPanels.make_lb(row, ("%d 钻石" % int(g["gold"])) if int(g["gold"]) > 0 else ("%d 资源" % int(g["money"])), Vector2(468, 18), Vector2(130, 28), 20, "FFD15F", true)
			var g_cap: Dictionary = g
			Dialogs._make_btn(row, "idBuyBtn", "购 买", Vector2(476, 56), Vector2(118, 42), "UIPlay/btn-3-nor.png", "UIPlay/btn-3-sel.png", "UIPlay/btn-3-dis.png", "UIFont/25haohan.fnt", 22, func():
				var pay: Dictionary = {"gold_cost": int(g_cap["gold"]), "money_cost": int(g_cap["money"])}
				if g_cap.has("items"): pay["items"] = g_cap["items"]
				if g_cap.has("card_slots"): pay["card_slots"] = int(g_cap["card_slots"])
				if g_cap.has("fabao_slots"): pay["fabao_slots"] = int(g_cap["fabao_slots"])
				var res: Dictionary = _account.call("s8_shop_buy", pay)
				if res.get("published", false):
					Dialogs.show_brocast(get_tree().current_scene, "购买【%s】成功！" % str(g_cap["name"]), "green"); _render()
				else: Dialogs.show_brocast(get_tree().current_scene, "余额不足，购买失败！", "red")
			)
	else:
		var ctx: Dictionary = _account.call("account_view").get("state", {}).get("packet_context", {})
		var cur_vip: int = Dialogs.vip_level_from_charged(int(ctx.get("m_total_gold_charged", 0)))
		for vg in VIP_GIFTS:
			var req_v: int = int(vg["vip"])
			var bought: bool = bool(_vip_bought.get(str(req_v), false))
			var can_buy: bool = (cur_vip >= req_v) and (not bought)
			var row := Control.new(); row.custom_minimum_size = Vector2(640, 128); row.size = Vector2(640, 128); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
			if bg2 != null: var cb := TextureRect.new(); cb.texture = bg2; cb.position = Vector2((640.0 - bg2.get_width()) * 0.5, 0); cb.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(cb)
			SubPanels.make_lb(row, str(vg["name"]), Vector2(46, 14), Vector2(410, 32), 23, SubPanels.color_hex(str(vg["color"])))
			SubPanels.make_lb(row, str(vg["desc"]), Vector2(46, 52), Vector2(400, 56), 19, "F0FFFC").autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
			if bought:
				SubPanels.make_lb(row, "已购买", Vector2(468, 42), Vector2(126, 36), 23, "9BE651", true)
			else:
				SubPanels.make_lb(row, "%d 钻石" % int(vg["gold"]), Vector2(468, 18), Vector2(130, 28), 20, "FFD15F", true)
				var v_cap: Dictionary = vg
				var vb_btn := Dialogs._make_btn(row, "idBuyVip", "购 买" if can_buy else ("VIP%d" % req_v), Vector2(476, 56), Vector2(118, 42),
					"UIPlay/btn-3-nor.png", "UIPlay/btn-3-sel.png", "UIPlay/btn-3-dis.png", "UIFont/25haohan.fnt", 22, func():
					var pay: Dictionary = {"gold_cost": int(v_cap["gold"]), "money_cost": 0, "items": v_cap.get("items", {})}
					if v_cap.has("card_slots"): pay["card_slots"] = int(v_cap["card_slots"])
					if v_cap.has("fabao_slots"): pay["fabao_slots"] = int(v_cap["fabao_slots"])
					var res: Dictionary = _account.call("s8_shop_buy", pay)
					if res.get("published", false):
						_vip_bought[str(v_cap["vip"])] = true; _save_vip_bought(); _render()
						Dialogs.show_brocast(get_tree().current_scene, "购买【%s】成功！" % str(v_cap["name"]), "green")
					else: Dialogs.show_brocast(get_tree().current_scene, "钻石不足！", "red")
				)
				vb_btn.disabled = not can_buy
