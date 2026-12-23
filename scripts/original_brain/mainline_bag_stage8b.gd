extends Control
# Stage 8B (Source-Exact): 100% aligned with UIItemList.xml & UIItemListCell.xml
# - Authentic 3 tabs: 1=物 品 | 2=零件材料 | 3=突破材料 (hides inherited title bar & red idNothing)
# - Connects BOTH idClose & idWinClose -> instant clean close!
# - Sets idCount = pure number (XML already draws static "数量：")
# - Uses authentic Chinese descriptions from ItemDescs.json (Items.lua)
# - Shows "使 用" ONLY on usable items (fuel packs 7004-7006 & chests 8004-8007 -> real open/consume!)

signal close_requested

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const RewardCat = preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")

var _account: RefCounted = null
var _rcat: RefCounted = null
var _items_raw_db: Dictionary = {}
var _item_descs: Dictionary = {}
var _tab: int = 1 # 1=物品, 2=零件材料, 3=突破材料
var _xml_root: Control = null
var _scroll: ScrollContainer = null
var _drag_on: bool = false
var _drag_y: float = 0.0
var _drag_dist: float = 0.0

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	_rcat = RewardCat.new()
	_rcat.call("load_catalog_i")
	var ip: String = "res://legacy_ui/original_brain/t8i_reward_catalog/Items.json"
	if FileAccess.file_exists(ip):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(ip))
		if parsed is Dictionary: _items_raw_db = parsed
	var dp: String = "res://legacy_ui/original_brain/t8i_reward_catalog/ItemDescs.json"
	if FileAccess.file_exists(dp):
		var p2: Variant = JSON.parse_string(FileAccess.get_file_as_string(dp))
		if p2 is Dictionary: _item_descs = p2
	name = "NativePage_ItemList_8B"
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

func _is_usable_item(iid: int) -> bool:
	return iid in [7004, 7005, 7006, 8004, 8005, 8006, 8007]

func _item_tab_group(iid: int, subtype: int) -> int:
	# 严格按 UIItemList.xml 3 页签分类: 1=物品, 2=零件材料(42xxxx/图纸), 3=突破材料(33xxxx)
	if iid >= 330000000 and iid < 340000000: return 3
	if (iid >= 420000000 and iid < 430000000) or subtype in [14, 16]: return 2
	return 1

func _draw_item_icon(slot: Control, iid: int) -> Dictionary:
	var info: Dictionary = _rcat.call("lookup_i", iid) if _rcat != null else {}
	var col: String = str(info.get("color", "blue"))
	var icon_rel: String = str(info.get("icon", "Items/MiniItems/%d.png" % iid)).trim_prefix("Res/")
	var bg_rel: String = str(info.get("mark_bg", "")).trim_prefix("Res/")
	var mark_rel: String = str(info.get("mark", "")).trim_prefix("Res/")
	var mark_anc: String = str(info.get("mark_anchor", "CENTER"))
	var ic_sc: float = float(info.get("icon_scale", 1.0))
	var sz: float = slot.size.x if slot.size.x > 10 else 110.0

	var box := Control.new(); box.size = Vector2(sz, sz); box.mouse_filter = Control.MOUSE_FILTER_IGNORE; slot.add_child(box)
	var gd: Texture2D = CCL.tex("UIPlay/bj-%s.png" % col)
	if gd != null:
		var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(3, 3); s1.size = Vector2(sz - 6, sz - 6); s1.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(s1)
	if not bg_rel.is_empty():
		var bgt: Texture2D = CCL.tex(bg_rel)
		if bgt != null:
			var sbg := TextureRect.new(); sbg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sbg.texture = bgt; sbg.position = Vector2(4, 4); sbg.size = Vector2(sz - 8, sz - 8); sbg.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(sbg)
	var it: Texture2D = CCL.tex(icon_rel)
	if it != null:
		var isz: float = (sz - 14.0) * ic_sc; var ioff: float = (sz - isz) * 0.5
		var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = it; s2.position = Vector2(ioff, ioff); s2.size = Vector2(isz, isz); s2.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(s2)
	if not mark_rel.is_empty():
		var mt: Texture2D = CCL.tex(mark_rel)
		if mt != null:
			var sm := TextureRect.new(); sm.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sm.texture = mt; sm.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if mark_anc == "RIGHT_TOP": sm.size = Vector2(32, 32); sm.position = Vector2(sz - 34, 4)
			else: sm.size = Vector2(sz - 8, sz - 8); sm.position = Vector2(4, 4)
			box.add_child(sm)
	var fr: Texture2D = CCL.tex("UIIcon/iconKuang/prop-%s.png" % col)
	if fr != null:
		var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = Vector2(sz, sz); s3.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(s3)
	return info

func _collect_rows() -> Array[Dictionary]:
	var items_d: Dictionary = _account.call("account_view").get("state", {}).get("resources", {}).get("items", {})
	var out: Array[Dictionary] = []
	for k in items_d.keys():
		var qty: int = int(items_d[k])
		if qty <= 0 or not str(k).is_valid_int(): continue
		var iid: int = int(k)
		var info: Dictionary = _rcat.call("lookup_i", iid) if _rcat != null else {}
		var st: int = int(info.get("subtype", int(_items_raw_db.get(str(iid), {}).get("c_item_type", 0))))
		if _item_tab_group(iid, st) != _tab: continue
		var desc_s: String = str(_item_descs.get(str(iid), ""))
		out.append({
			"id": iid, "qty": qty, "name": str(info.get("name", "道具 %d" % iid)),
			"color": str(info.get("color", "blue")), "subtype": st, "desc": desc_s,
		})
	out.sort_custom(func(a, b): return int(a["id"]) < int(b["id"]))
	return out

func _render() -> void:
	_scroll = null; _drag_on = false; _drag_dist = 0.0
	if is_instance_valid(_xml_root): remove_child(_xml_root); _xml_root.queue_free()

	var built: Dictionary = CCL.build_layout("UIItemList", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	add_child(root); _xml_root = root

	# 1) 隐藏继承自 UIWinTitleBase 的标题板，让原版 3 个页签干净展示在顶部!
	for hid in ["idTitleSprite", "idMainTitle", "idVipGiftNum", "idBottom", "idSell"]:
		var hn: Control = ids.get(hid) as Control
		if hn != null: hn.visible = false

	# 2) 同时绑定 idClose 与 idWinClose 并提到最前，确保「返回」100% 灵敏退出!
	for cname in ["idClose", "idWinClose"]:
		for cb in root.find_children(cname, "TextureButton", true, false):
			var btn: TextureButton = cb as TextureButton
			btn.z_index = 40
			btn.pressed.connect(func(): close_requested.emit())

	# 3) 按原版 UIItemList.xml L15-41 在顶部绘制 3 个标准页签 (物 品 / 零件材料 / 突破材料)
	var tab_defs: Array = [
		{"id": 1, "text": "物 品", "x": 114.0},
		{"id": 2, "text": "零件材料", "x": 284.0},
		{"id": 3, "text": "突破材料", "x": 454.0},
	]
	for old_p in ["idPage1", "idPage2", "idPage3"]:
		var op: Control = ids.get(old_p) as Control
		if op != null: op.visible = false
	var tn: Texture2D = CCL.tex("UIPlay/tab-nor4.png")
	var ts: Texture2D = CCL.tex("UIPlay/tab-sel4.png")
	if tn == null: tn = CCL.tex("UIPlay/tab-nor.png")
	if ts == null: ts = CCL.tex("UIPlay/tab-sel.png")
	for td in tab_defs:
		var tid: int = int(td["id"])
		var tb := TextureButton.new()
		tb.texture_normal = ts if _tab == tid else tn; tb.texture_pressed = ts
		tb.ignore_texture_size = true; tb.stretch_mode = TextureButton.STRETCH_SCALE
		tb.position = Vector2(float(td["x"]), -66.0); tb.size = Vector2(160, 66); tb.z_index = 20
		tb.pressed.connect(func(): _tab = tid; _render())
		root.add_child(tb)
		SubPanels.make_lb(tb, str(td["text"]), Vector2.ZERO, tb.size, 26, "FFFFFF" if _tab == tid else "CCCCCC", true, false, "UIFont/30haohan.fnt")

	var rows: Array[Dictionary] = _collect_rows()
	# 4) 正确控制原版红字 idNothing ("当前没有物品"): 有物品时隐藏!
	var nothing_lb: Control = ids.get("idNothing") as Control
	if nothing_lb != null: nothing_lb.visible = rows.is_empty()

	var p_lb: Label = ids.get("idPage") as Label
	if p_lb != null: CCL.set_text(p_lb, "1/1")
	var t_lb: Label = ids.get("idTotalNum") as Label
	if t_lb != null: CCL.set_text(t_lb, str(rows.size()))

	var iv: Control = ids.get("idItemView") as Control
	if iv != null:
		var sc := ScrollContainer.new()
		sc.position = Vector2.ZERO; sc.size = iv.size if iv.size.y > 120.0 else Vector2(640, 740)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		iv.add_child(sc); _scroll = sc
		var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 2); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

		for r in rows:
			var cb: Dictionary = CCL.build_layout("UIItemListCell", Vector2(640, 128))
			if cb.is_empty(): continue
			var cell: Control = cb["root"]; var cids: Dictionary = cb["ids"]
			cell.custom_minimum_size = Vector2(640, 128); cell.position = Vector2.ZERO; cell.mouse_filter = Control.MOUSE_FILTER_PASS
			vb.add_child(cell)
			_bind_item_cell(cell, cids, r)

func _bind_item_cell(cell: Control, cids: Dictionary, r: Dictionary) -> void:
	var iid: int = int(r["id"]); var qty: int = int(r["qty"])
	var sp: Control = cids.get("idSprite") as Control
	if sp != null: _draw_item_icon(sp, iid)

	var all_nm: Array = cell.find_children("idName", "Label", true, false)
	var nm_lb: Label = all_nm[-1] as Label if not all_nm.is_empty() else null
	if nm_lb != null:
		CCL.set_text(nm_lb, str(r["name"]))
		nm_lb.add_theme_color_override("font_color", Color(SubPanels.color_hex(str(r["color"]))))

	# XML 已自带静态 "数量："，idCount 只填纯数字!
	var all_cnt: Array = cell.find_children("idCount", "Label", true, false)
	var cnt_lb: Label = all_cnt[-1] as Label if not all_cnt.is_empty() else null
	if cnt_lb != null: CCL.set_text(cnt_lb, str(qty))

	var desc_lb: Label = cids.get("idDesc") as Label
	if desc_lb != null:
		desc_lb.text = str(r["desc"])
		desc_lb.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY

	# 隐藏出售模式控件
	for hid in ["idCheckBox", "idCheckBoxSelect", "idSellMoney", "idTenBtn"]:
		var hn: Control = cids.get(hid) as Control
		if hn != null: hn.visible = false

	# 仅对真正可消耗使用的物品 (燃料包 / 宝箱) 显示「使 用」按钮!
	var use_btn: TextureButton = cids.get("idLianGong") as TextureButton
	var usable: bool = _is_usable_item(iid)
	if use_btn != null:
		use_btn.visible = usable
		if usable:
			use_btn.z_index = 10
			use_btn.pressed.connect(func(): _use_item(r))

	var hit := Button.new(); hit.flat = true; hit.size = Vector2(460 if usable else 640, 128); hit.focus_mode = Control.FOCUS_NONE; hit.mouse_filter = Control.MOUSE_FILTER_PASS
	hit.pressed.connect(func():
		if _drag_dist >= 6.0: return
		var body: String = "#FFD15F%s#FFFFFF (ID:%d)\n当前持有：#00FF00%d#FFFFFF\n%s" % [str(r["name"]), iid, qty, str(r["desc"])]
		Dialogs.show_comfirm(get_tree().current_scene, body, Callable(), Callable(), 1, "确 定", "", "物品详情")
	)
	cell.add_child(hit)

func _use_item(r: Dictionary) -> void:
	var iid: int = int(r["id"])
	if iid in [7004, 7005, 7006]:
		var res: Dictionary = _account.call("s7_use_energy_item", iid)
		if res.get("published", false):
			Dialogs.show_brocast(get_tree().current_scene, "使用【%s】成功！燃料已恢复" % str(r["name"]), "green")
			_render()
		else:
			Dialogs.show_brocast(get_tree().current_scene, "燃料已满，无法使用", "red")
	elif iid in [8004, 8005, 8006, 8007]:
		var m_gain: int = 2000 if iid == 8007 else (5000 if iid == 8006 else 10000)
		var g_gain: int = 10 if iid == 8007 else (30 if iid == 8006 else 80)
		var res: Dictionary = _account.call("s8_open_box", iid, m_gain, g_gain)
		if res.get("published", false):
			Dialogs.show_brocast(get_tree().current_scene, "开启【%s】成功！资源+%d 钻石+%d" % [str(r["name"]), m_gain, g_gain], "green")
			_render()
		else:
			Dialogs.show_brocast(get_tree().current_scene, "开启失败", "red")
