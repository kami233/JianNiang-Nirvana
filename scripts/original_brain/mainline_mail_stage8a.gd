extends Control
# Stage 8A (Source-Exact): 100% aligned with UIMailList.xml, UIMailListCell.xml/lua & UIMailDesc.xml
# - Relative timestamps ("刚刚 / N分钟前 / N小时前 / N天前") matching UIMailListCell.lua:75-91
# - No invented "查看" button: click anywhere on row to read; "删 除" shown only after claiming / notice-only
# - UIMailDesc ViewSize(508x390) ScrollContainer with bright body + dikuang4 "  附件：" + up to 8 slots + "收 取"
# - TextureButton idBack lookup fixes close button freeze; 1.5s hot-poll syncs live with GM_Console.py!

signal close_requested

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const RewardCat = preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")

const MAILBOX_PATH: String = "user://jn_nirvana_save/GM_MAILBOX.json"
const ITEMS_PER_PAGE: int = 8

var _account: RefCounted = null
var _rcat: RefCounted = null
var _mails: Array = []
var _page_idx: int = 0
var _last_mtime: int = -1
var _xml_root: Control = null
var _desc_overlay: Control = null
var _poll_timer: Timer = null
var _scroll: ScrollContainer = null
var _drag_on: bool = false
var _drag_y: float = 0.0
var _drag_dist: float = 0.0

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	_rcat = RewardCat.new()
	_rcat.call("load_catalog_i")
	name = "NativePage_MailList_8A"
	position = Vector2.ZERO; size = Vector2(640, 1138); z_index = 200
	mouse_filter = Control.MOUSE_FILTER_PASS
	_ensure_mailbox_exists()
	_load_mailbox()
	_render_list()
	_poll_timer = Timer.new()
	_poll_timer.wait_time = 1.5
	_poll_timer.autostart = true
	_poll_timer.timeout.connect(_on_poll_mailbox)
	add_child(_poll_timer)
	return true

func _input(ev: InputEvent) -> void:
	if not is_visible_in_tree() or is_instance_valid(_desc_overlay) or not is_instance_valid(_scroll): return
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

# 原版 UIMailListCell.lua:75-91 相对时间格式 ("刚刚 / N分钟前 / N小时前 / N天前")
func _fmt_relative_date(mail: Dictionary) -> String:
	var ts: int = int(mail.get("ts", 0))
	if ts <= 0:
		var ds: String = str(mail.get("date", "")).strip_edges()
		if ds.length() >= 19:
			ts = int(Time.get_unix_time_from_datetime_string(ds.replace(" ", "T")))
	if ts <= 0: return "刚刚"
	var diff: int = maxi(0, int(Time.get_unix_time_from_system()) - ts)
	if diff < 60: return "刚刚"
	if diff < 3600: return "%d分钟前" % (diff / 60)
	if diff < 86400: return "%d小时前" % (diff / 3600)
	return "%d天前" % (diff / 86400)

func _ensure_mailbox_exists() -> void:
	if FileAccess.file_exists(MAILBOX_PATH): return
	var init_data: Dictionary = {
		"next_id": 2,
		"mails": [{
			"id": 1, "sender": "系统邮件", "title": "欢迎使用原版邮箱与GM发货台",
			"date": Time.get_datetime_string_from_system().replace("T", " "),
			"ts": int(Time.get_unix_time_from_system()),
			"content": "#FFFFFF提督你好！本邮件由#00FF00原版邮箱系统#FFFFFF送达。\n请点击下方#FFD15F「收 取」#FFFFFF测试真实入账，也可随时打开桌面 #00FF00JN_Nirvana_GM_发货台#FFFFFF 发送任意舰娘、装备、核心、钻石或扩容！",
			"read": false, "taken": false,
			"attachments": [
				{"kind": "gold", "id": 1100000500, "qty": 500, "name": "钻石"},
				{"kind": "item", "id": 501000001, "qty": 10, "name": "加速维修装置"},
				{"kind": "item", "id": 7011, "qty": 10, "name": "普通开发券"},
				{"kind": "card_slots", "id": 0, "qty": 20, "name": "舰娘船坞+20格"},
				{"kind": "fabao_slots", "id": 0, "qty": 20, "name": "装备仓库+20格"}
			]
		}]
	}
	var f: FileAccess = FileAccess.open(MAILBOX_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(init_data, "  ")); f.close()

func _load_mailbox() -> void:
	if not FileAccess.file_exists(MAILBOX_PATH): _mails = []; return
	_last_mtime = int(FileAccess.get_modified_time(MAILBOX_PATH))
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MAILBOX_PATH))
	if parsed is Dictionary and parsed.get("mails") is Array:
		_mails = parsed["mails"]
		_mails.sort_custom(func(a, b):
			var ta: int = 1 if bool(a.get("taken", false)) else 0
			var tb: int = 1 if bool(b.get("taken", false)) else 0
			if ta != tb: return ta < tb
			return int(a.get("id", 0)) > int(b.get("id", 0))
		)

func _save_mailbox() -> void:
	var next_id: int = 1
	for m in _mails: next_id = maxi(next_id, int(m.get("id", 0)) + 1)
	var f: FileAccess = FileAccess.open(MAILBOX_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"next_id": next_id, "mails": _mails}, "  "))
		f.close()
		_last_mtime = int(FileAccess.get_modified_time(MAILBOX_PATH))

func _on_poll_mailbox() -> void:
	if not FileAccess.file_exists(MAILBOX_PATH): return
	var mt: int = int(FileAccess.get_modified_time(MAILBOX_PATH))
	if mt != _last_mtime:
		_load_mailbox()
		if not is_instance_valid(_desc_overlay): _render_list()

func _draw_attachment_in_slot(slot_node: Control, att: Dictionary, box_sz: float = 104.0) -> void:
	if slot_node == null: return
	for ch in slot_node.get_children():
		if ch.name.begins_with("S8Att"): ch.queue_free()
	var kind: String = str(att.get("kind", "item"))
	var iid: int = int(att.get("id", 0))
	var qty: int = maxi(1, int(att.get("qty", 1)))
	var sz: float = slot_node.size.x if slot_node.size.x > 10.0 else box_sz

	var col: String = "purple"; var icon_rel: String = "UIPlay/big-gold.png"
	var bg_rel: String = ""; var mark_rel: String = ""; var mark_anc: String = "CENTER"; var ic_sc: float = 1.0
	if kind == "gold": icon_rel = "UIPlay/big-gold.png"; col = "purple"
	elif kind == "money": icon_rel = "UIPlay/big-money.png"; col = "purple"
	elif kind == "energy": icon_rel = "UIPlay/big-energy.png"; col = "purple"
	elif kind in ["card_slots", "fabao_slots"]: icon_rel = "UIPlay/big-fame.png"; col = "orange"
	else:
		var info: Dictionary = _rcat.call("lookup_i", iid) if _rcat != null else {}
		if not info.is_empty():
			col = str(info.get("color", "blue"))
			icon_rel = str(info.get("icon", "")).trim_prefix("Res/")
			bg_rel = str(info.get("mark_bg", "")).trim_prefix("Res/")
			mark_rel = str(info.get("mark", "")).trim_prefix("Res/")
			mark_anc = str(info.get("mark_anchor", "CENTER"))
			ic_sc = float(info.get("icon_scale", 1.0))
		else:
			icon_rel = ("Cards/head/%d.png" % iid) if kind == "card" else (("Fabaos/MiniFabaos/%d.png" % iid) if kind == "fabao" else ("Items/MiniItems/%d.png" % iid))

	var box := Control.new(); box.name = "S8AttRoot"; box.size = Vector2(sz, sz); box.mouse_filter = Control.MOUSE_FILTER_IGNORE; slot_node.add_child(box)
	var bk_t: Texture2D = CCL.tex("UIPlay/110x110card.png")
	if bk_t != null:
		var s0 := TextureRect.new(); s0.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s0.texture = bk_t; s0.size = box.size; s0.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(s0)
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
	var q_txt: String = ("+%d格" % qty) if kind in ["card_slots", "fabao_slots"] else ("x%d" % qty)
	SubPanels.make_lb(box, q_txt, Vector2(0, sz - 24), Vector2(sz - 5, 22), 17, "FFFFFF", false, true, "UIFont/zhujiemiantili20haowei.fnt")

func _att_display_name(att: Dictionary) -> String:
	var custom: String = str(att.get("name", ""))
	if not custom.is_empty(): return custom
	match str(att.get("kind", "")):
		"gold": return "钻石"
		"money": return "资源"
		"energy": return "燃料"
		"card_slots": return "舰娘船坞上限"
		"fabao_slots": return "装备仓库上限"
	var info: Dictionary = _rcat.call("lookup_i", int(att.get("id", 0))) if _rcat != null else {}
	return str(info.get("name", "物品 %d" % int(att.get("id", 0))))

# =========================================================================
# 1. 原版 UIMailList.xml 列表页
# =========================================================================
func _render_list() -> void:
	_scroll = null; _drag_on = false; _drag_dist = 0.0
	if is_instance_valid(_xml_root): remove_child(_xml_root); _xml_root.queue_free()

	var built: Dictionary = CCL.build_layout("UIMailList", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	add_child(root); _xml_root = root

	var close_b: TextureButton = ids.get("idWinClose") as TextureButton
	if close_b != null: close_b.pressed.connect(func(): close_requested.emit())

	var total_cnt: int = _mails.size()
	var total_pages: int = maxi(1, int(ceil(float(total_cnt) / float(ITEMS_PER_PAGE))))
	_page_idx = clampi(_page_idx, 0, total_pages - 1)

	var p_lb: Label = ids.get("idPage") as Label
	if p_lb != null: CCL.set_text(p_lb, "%d/%d" % [_page_idx + 1, total_pages])
	var t_lb: Label = ids.get("idTotalNum") as Label
	if t_lb != null: CCL.set_text(t_lb, str(total_cnt))

	var pre_b: TextureButton = ids.get("idPrePage") as TextureButton
	if pre_b != null: pre_b.pressed.connect(func(): if _page_idx > 0: _page_idx -= 1; _render_list())
	var nxt_b: TextureButton = ids.get("idNextPage") as TextureButton
	if nxt_b != null: nxt_b.pressed.connect(func(): if _page_idx + 1 < total_pages: _page_idx += 1; _render_list())

	var mv: Control = ids.get("idMailView") as Control
	if mv == null: mv = ids.get("idView") as Control
	if mv != null:
		var sc := ScrollContainer.new()
		sc.position = Vector2.ZERO; sc.size = mv.size if mv.size.y > 100.0 else Vector2(640, 720)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		mv.add_child(sc); _scroll = sc
		var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(640, 0); vb.add_theme_constant_override("separation", 2); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

		var start_i: int = _page_idx * ITEMS_PER_PAGE
		var end_i: int = mini(total_cnt, start_i + ITEMS_PER_PAGE)
		if start_i >= end_i:
			SubPanels.make_lb(vb, "当前邮箱为空，可通过桌面 GM 发货台发送任意测试资产！", Vector2(20, 220), Vector2(600, 60), 22, "FFD15F", true)
		else:
			for mi in range(start_i, end_i):
				var mail: Dictionary = _mails[mi]
				var cb: Dictionary = CCL.build_layout("UIMailListCell", Vector2(640, 128))
				if cb.is_empty(): continue
				var cell: Control = cb["root"]; var cids: Dictionary = cb["ids"]
				cell.custom_minimum_size = Vector2(640, 128); cell.position = Vector2.ZERO; cell.mouse_filter = Control.MOUSE_FILTER_PASS
				vb.add_child(cell)
				_bind_mail_cell(cell, cids, mail)

func _bind_mail_cell(cell: Control, cids: Dictionary, mail: Dictionary) -> void:
	var mid: int = int(mail.get("id", 0))
	var raw_atts: Variant = mail.get("attachments", [])
	var atts: Array = raw_atts if raw_atts is Array else []
	var taken: bool = bool(mail.get("taken", false))
	var has_unclaimed: bool = (not atts.is_empty()) and (not taken)

	var sp_slot: Control = cids.get("idSprite") as Control
	if sp_slot != null:
		if not atts.is_empty():
			_draw_attachment_in_slot(sp_slot, atts[0])
		else:
			# 原版 UIMailListCell.lua: 无附件邮件按已读/未读显示原版信封图标 mailReaded.png / mailUnread.png!
			var m_ic_rel: String = "UIIcon/mailReaded.png" if bool(mail.get("read", false)) else "UIIcon/mailUnread.png"
			var m_ic: Texture2D = CCL.tex(m_ic_rel)
			if m_ic != null:
				var msp := TextureRect.new(); msp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; msp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				msp.texture = m_ic; msp.position = Vector2(10, 10); msp.size = Vector2(88, 88); msp.mouse_filter = Control.MOUSE_FILTER_IGNORE; sp_slot.add_child(msp)

	var all_names: Array = cell.find_children("idName", "Label", true, false)
	var sender_lb: Label = all_names[-1] as Label if not all_names.is_empty() else null
	if sender_lb != null: CCL.set_text(sender_lb, str(mail.get("sender", "系统邮件")))
	var cap_lb: Label = cids.get("idCaption") as Label
	if cap_lb != null:
		CCL.set_text(cap_lb, str(mail.get("title", "系统邮件")))
		cap_lb.add_theme_color_override("font_color", Color("F0FFFC") if has_unclaimed else Color("AAAAAA"))
	var date_lb: Label = cids.get("idDate") as Label
	if date_lb != null: CCL.set_text(date_lb, _fmt_relative_date(mail))

	# 整行点击打开邮件详情 (严格对齐 UIMailList.lua: 无「查看」按钮!)
	var hit := Button.new(); hit.flat = true; hit.size = Vector2(640 if has_unclaimed else 448, 128); hit.focus_mode = Control.FOCUS_NONE; hit.mouse_filter = Control.MOUSE_FILTER_PASS
	hit.pressed.connect(func():
		if _drag_dist >= 6.0: return
		_open_mail_desc(mid)
	)
	cell.add_child(hit)

	# 原版 idLianGong 仅在附件已领取或纯通知邮件时显示为「删 除」，未领附件时隐藏！
	var del_btn: TextureButton = cids.get("idLianGong") as TextureButton
	if del_btn != null:
		del_btn.visible = not has_unclaimed
		if del_btn.visible:
			Dialogs._set_btn_text(del_btn, "删 除")
			del_btn.position.y = 54.0 # 避开右上角时间标签
			var p_del: Node = del_btn.get_parent()
			if p_del != null: p_del.move_child(del_btn, -1)
			del_btn.z_index = 10
			del_btn.pressed.connect(func():
				Dialogs.show_comfirm(get_tree().current_scene, "#FFFFFF确定要删除这封邮件吗？", func():
					_delete_mail(mid)
				, Callable(), 500, "确 定", "取 消", "提 示")
			)

func _find_mail(mid: int) -> Dictionary:
	for m in _mails:
		if int(m.get("id", 0)) == mid: return m
	return {}

func _delete_mail(mid: int) -> void:
	for i in range(_mails.size() - 1, -1, -1):
		if int(_mails[i].get("id", 0)) == mid:
			_mails.remove_at(i); break
	_save_mailbox(); _render_list()

# =========================================================================
# 2. 原版 UIMailDesc.xml 邮件详情 (对照图3原版: 正文 + dikuang4「附件：」+ 8格附件 +「收 取」+ 正确关闭!)
# =========================================================================
func _open_mail_desc(mid: int) -> void:
	var mail: Dictionary = _find_mail(mid)
	if mail.is_empty(): return
	mail["read"] = true
	_save_mailbox()
	if is_instance_valid(_desc_overlay): remove_child(_desc_overlay); _desc_overlay.queue_free()

	var built: Dictionary = CCL.build_layout("UIMailDesc", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	root.position = Vector2.ZERO
	root.z_index = 60
	add_child(root); _desc_overlay = root

	# 把主对话框居中对齐 (原版图3: 640x498 面板居中于屏幕中上部)
	var title_lb: Label = ids.get("idName") as Label
	if title_lb != null: CCL.set_text(title_lb, str(mail.get("sender", "系统邮件")))

	for hid in ["idReply", "idAgree", "idRefuse", "idShare"]:
		var bn: Control = ids.get(hid) as Control
		if bn != null: bn.visible = false

	# 定位真正的关闭按钮 TextureButton idBack (避开 UISimpleItemBase 里同名的 Sprite idBack!)
	var close_btns: Array = root.find_children("idBack", "TextureButton", true, false)
	var close_b: TextureButton = close_btns[0] as TextureButton if not close_btns.is_empty() else null
	if close_b != null:
		close_b.z_index = 40
		close_b.pressed.connect(func():
			if is_instance_valid(_desc_overlay): remove_child(_desc_overlay); _desc_overlay.queue_free(); _desc_overlay = null
			_render_list()
		)

	# 修复原版 XML ScrollView Content h=4000 把正文推到 y=-3572 的问题：改用真实 ViewSize 508x382 ScrollContainer!
	var old_dv: Control = ids.get("idDescView") as Control
	var panel_box: Control = old_dv.get_parent() if old_dv != null else root
	if old_dv != null: old_dv.visible = false

	var sc := ScrollContainer.new()
	sc.name = "S8MailDescScroll"
	sc.position = Vector2(62, 42)
	sc.size = Vector2(516, 376)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	sc.z_index = 15
	panel_box.add_child(sc)

	var vbox := VBoxContainer.new()
	vbox.custom_minimum_size = Vector2(508, 0)
	vbox.add_theme_constant_override("separation", 12)
	sc.add_child(vbox)

	# 1) 邮件正文 (原版图3: 清晰大号白字/彩色富文本)
	var body_r := RichTextLabel.new()
	body_r.bbcode_enabled = true
	body_r.fit_content = true
	body_r.scroll_active = false
	body_r.custom_minimum_size = Vector2(504, 48)
	var tf: Font = CCL.ttf()
	if tf != null: body_r.add_theme_font_override("normal_font", tf)
	body_r.add_theme_font_size_override("normal_font_size", 24)
	body_r.add_theme_color_override("default_color", Color("FFFBF0"))
	body_r.add_theme_constant_override("line_separation", 10)
	var full_txt: String = "#FFD15F【%s】#FFFFFF\n%s" % [str(mail.get("title", "系统邮件")), str(mail.get("content", ""))]
	body_r.text = CCL.rich_bbcode(full_txt)
	vbox.add_child(body_r)

	# 2) 原版附件框 dikuang4.png ("附件：" + 最多8格 UISimpleItemBase, 100%对齐图3!)
	var raw_atts: Variant = mail.get("attachments", [])
	var atts: Array = raw_atts if raw_atts is Array else []
	var taken: bool = bool(mail.get("taken", false))
	if not atts.is_empty():
		var rows_n: int = 1 if atts.size() <= 4 else 2
		var att_h: float = 178.0 if rows_n == 1 else 296.0
		var att_box := Control.new()
		att_box.custom_minimum_size = Vector2(508, att_h)
		vbox.add_child(att_box)

		var dk_t: Texture2D = CCL.tex("UIPlay/EquipList/dikuang4.png")
		if dk_t != null:
			var np := NinePatchRect.new(); np.texture = dk_t; np.size = Vector2(508, att_h)
			var mx: int = maxi(1, int(floor(float(dk_t.get_width()) / 3.0)))
			var my: int = maxi(1, int(floor(float(dk_t.get_height()) / 3.0)))
			np.patch_margin_left = mx; np.patch_margin_right = mx; np.patch_margin_top = my; np.patch_margin_bottom = my
			att_box.add_child(np)

		SubPanels.make_lb(att_box, "附件：", Vector2(14, 10), Vector2(160, 34), 24, "FFFFFF")
		if taken:
			SubPanels.make_lb(att_box, "（已收取）", Vector2(110, 10), Vector2(180, 34), 22, "9BE651")

		for i in range(mini(8, atts.size())):
			var col_i: int = i % 4
			var row_i: int = i / 4
			var slot := Control.new()
			slot.position = Vector2(16 + col_i * 122, 52 + row_i * 118)
			slot.size = Vector2(106, 106)
			att_box.add_child(slot)
			_draw_attachment_in_slot(slot, atts[i], 106.0)
			if taken: slot.modulate = Color(0.65, 0.65, 0.65, 1.0)
			var att_cap: Dictionary = atts[i]
			var tap := Button.new(); tap.flat = true; tap.size = slot.size; tap.focus_mode = Control.FOCUS_NONE
			tap.pressed.connect(func():
				Dialogs.show_brocast(get_tree().current_scene, "%s ×%d" % [_att_display_name(att_cap), int(att_cap.get("qty", 1))], "green")
			)
			slot.add_child(tap)

	# 3) 底部原版「收 取」按钮 (UIMailDesc.xml:105 精确文案 "收 取")
	var take_btn: TextureButton = ids.get("idTakeOut") as TextureButton
	if take_btn != null:
		take_btn.z_index = 25
		take_btn.visible = (not atts.is_empty() and not taken)
		Dialogs._set_btn_text(take_btn, "收 取")
		take_btn.pressed.connect(func(): _claim_mail_attachments(mid))

func _claim_mail_attachments(mid: int) -> void:
	var mail: Dictionary = _find_mail(mid)
	if mail.is_empty() or bool(mail.get("taken", false)): return
	var raw_atts: Variant = mail.get("attachments", [])
	var atts: Array = raw_atts if raw_atts is Array else []
	if atts.is_empty(): return

	var payload: Dictionary = {"mail_id": mid, "gold": 0, "money": 0, "energy": 0, "card_slots": 0, "fabao_slots": 0, "items": {}, "chips": {}, "fabaos": [], "cards": []}
	for att in atts:
		var k: String = str(att.get("kind", "item"))
		var iid: int = int(att.get("id", 0))
		var q: int = maxi(1, int(att.get("qty", 1)))
		match k:
			"gold": payload["gold"] = int(payload["gold"]) + q
			"money": payload["money"] = int(payload["money"]) + q
			"energy": payload["energy"] = int(payload["energy"]) + q
			"card_slots": payload["card_slots"] = int(payload["card_slots"]) + q
			"fabao_slots": payload["fabao_slots"] = int(payload["fabao_slots"]) + q
			"chip": payload["chips"][str(iid)] = int(payload["chips"].get(str(iid), 0)) + q
			"fabao":
				for _i in range(mini(20, q)): (payload["fabaos"] as Array).append(iid)
			"card":
				for _i in range(mini(20, q)): (payload["cards"] as Array).append(iid)
			_:
				if iid >= 600000000 and iid < 700000000: payload["chips"][str(iid)] = int(payload["chips"].get(str(iid), 0)) + q
				else: payload["items"][str(iid)] = int(payload["items"].get(str(iid), 0)) + q

	var res: Dictionary = _account.call("s8_claim_mail", payload)
	print("STAGE8A_MAIL_CLAIM mail_id=%d published=%s gen=%s reason=%s" % [mid, str(res.get("published", false)), str(res.get("generation", -1)), str(res.get("reason", ""))])
	if res.get("published", false):
		mail["taken"] = true
		_save_mailbox()
		Dialogs.show_brocast(get_tree().current_scene, "收取成功！附件已真实存入账本", "green")
		_open_mail_desc(mid)
	else:
		var rsn: String = str(res.get("reason", ""))
		var tip: String = "船坞舰娘已满！请先领取含「船坞扩容」的邮件！" if rsn == "S8_CARD_DOCK_FULL" else ("装备仓库已满！请先扩容！" if rsn == "S8_FABAO_BAG_FULL" else ("收取失败: " + rsn))
		Dialogs.show_brocast(get_tree().current_scene, tip, "red")
