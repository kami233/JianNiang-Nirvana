extends Control
# Box #2 (100% CCLReader XML + Plist TimeLine driven):
# Directly instantiates UIRepair.xml + 5x UIRepairCell.xml with zero hand-guessed coordinates,
# crisp Scale9Sprite di2.png, native 439x64 repair_xuetiao.png with 0.98s smooth Tween,
# and authentic 30fps TLWeixiu_A_01Ex (sparkle+beam) + TLWeixiu_A_02Ex (rotating clock) animations!

signal close_requested

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")

var _account: RefCounted = null
var _mgr: Node = null
var _xml_root: Control = null
var _ids: Dictionary = {}
var _sub: Control = null
var _last_sig: String = ""
var _slot_widgets: Dictionary = {}

func configure(account: RefCounted, repair_mgr: Node) -> bool:
	if account == null or repair_mgr == null: return false
	_account = account; _mgr = repair_mgr
	name = "NativePage_RepairDock_7C"
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 260
	mouse_filter = Control.MOUSE_FILTER_PASS
	if not _mgr.is_connected("maintain_changed", _on_maintain_changed):
		_mgr.connect("maintain_changed", _on_maintain_changed)
	_render()
	return true

func _exit_tree() -> void:
	if is_instance_valid(_mgr) and _mgr.is_connected("maintain_changed", _on_maintain_changed):
		_mgr.disconnect("maintain_changed", _on_maintain_changed)

func _dock_sig() -> String:
	var p: PackedStringArray = []
	for sl in _mgr.main_slots: p.append(str(int(sl["m_card_inst_id"])))
	for w in _mgr.wait_slots: p.append("%d:%d" % [1 if bool(w["m_slot_opened"]) else 0, int(w["m_card_inst_id"])])
	p.append("T1" if _mgr.tong_dao_enabled else "T0")
	return "|".join(p)

func _on_maintain_changed() -> void:
	if not is_visible_in_tree() or is_instance_valid(_sub): return
	if _dock_sig() != _last_sig: _render()
	else: _smooth_tick()

func _smooth_tick() -> void:
	var st: Dictionary = _account.call("account_view").get("state", {})
	var glb: Label = _ids.get("idGold") as Label
	var mlb: Label = _ids.get("idMoney") as Label
	if glb != null: CCL.set_text(glb, str(int(st.get("resources", {}).get("m_gold", 0))))
	if mlb != null: CCL.set_text(mlb, str(int(st.get("resources", {}).get("m_money", 0))))
	for i in _slot_widgets.keys():
		var w: Dictionary = _slot_widgets[i]
		var sl: Dictionary = _mgr.main_slots[i]
		var iid: int = int(sl["m_card_inst_id"])
		if iid <= 0 or iid != int(w["iid"]): continue
		var max_hp: int = maxi(1, int(sl["m_cardMaxXueLiang"]))
		var live_hp: int = _mgr.get_card_live_hp(iid)
		var nor_t: int = maxi(1, int(sl["m_norTime"]))
		var rem_t: int = maxi(0, int(sl["m_remain_second"]))
		var pct: float = clampf(float(nor_t - rem_t) / float(nor_t) * 100.0, 0.0, 100.0)
		var pb: TextureProgressBar = w["pbar"]
		if is_instance_valid(pb):
			pb.create_tween().tween_property(pb, "value", pct, 0.98)
		var fx: Control = w["fx"]
		if is_instance_valid(fx):
			# 严格按 UIRepairCell.lua:145: x = 439 * (newpercentage / 100)
			fx.create_tween().tween_property(fx, "position:x", 439.0 * (pct / 100.0), 0.98)
		var tlb: Label = w["time_lb"]
		if is_instance_valid(tlb): CCL.set_text(tlb, SubPanels.fmt_hms(rem_t))
		var hlb: Label = w["hp_lb"]
		if is_instance_valid(hlb): CCL.set_text(hlb, "%d/%d" % [live_hp, max_hp])

func _close_sub() -> void:
	if is_instance_valid(_sub): remove_child(_sub); _sub.queue_free(); _sub = null
	_render()

func _open_select(pref_slot: int) -> void:
	_close_sub()
	var s: Control = SubPanels.new(); add_child(s); _sub = s
	s.connect("closed", _close_sub); s.call("open_select", _account, _mgr, pref_slot)

func _open_quick(slot_idx: int) -> void:
	_close_sub()
	var s: Control = SubPanels.new(); add_child(s); _sub = s
	s.connect("closed", _close_sub); s.call("open_quick", _account, _mgr, slot_idx)

func _render() -> void:
	_last_sig = _dock_sig()
	_slot_widgets.clear()
	if is_instance_valid(_xml_root): remove_child(_xml_root); _xml_root.queue_free()

	# 1) 底图 (全屏金属背景)
	var wrapper := Control.new()
	wrapper.size = Vector2(640, 1055); wrapper.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(wrapper); _xml_root = wrapper

	var bg_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieditu.jpg")
	if bg_t != null:
		var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = wrapper.size; wrapper.add_child(bg)

	# 2) 100% 直读 UIRepair.xml 构建整套顶栏/吊架/资源条/表格容器/底部5等待槽/勾选条！
	var built: Dictionary = CCL.build_layout("UIRepair", Vector2(640, 1138))
	if built.is_empty(): return
	var ui_node: Control = built["root"]
	_ids = built["ids"]
	wrapper.add_child(ui_node)

	var full_title: Label = _ids.get("idFullWinTitle") as Label
	if full_title != null: CCL.set_text(full_title, "修 复")
	var win_close: TextureButton = _ids.get("idWinClose") as TextureButton
	if win_close != null: win_close.pressed.connect(func(): close_requested.emit())

	var st: Dictionary = _account.call("account_view").get("state", {})
	var vip_lv: int = _mgr.get_vip_level()
	var glb: Label = _ids.get("idGold") as Label
	if glb != null: CCL.set_text(glb, str(int(st.get("resources", {}).get("m_gold", 0))))
	var mlb: Label = _ids.get("idMoney") as Label
	if mlb != null: CCL.set_text(mlb, str(int(st.get("resources", {}).get("m_money", 0))))

	# 3) 在原版 idTableView 位置精确挂载 5 个直读 UIRepairCell.xml 的槽位
	var tv_holder: Control = _ids.get("idTableView") as Control
	if tv_holder != null:
		var sc := ScrollContainer.new()
		sc.position = Vector2(5, -4); sc.size = Vector2(640, 628)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		tv_holder.add_child(sc)
		var vb := VBoxContainer.new()
		vb.custom_minimum_size = Vector2(640, 0)
		vb.add_theme_constant_override("separation", -6)
		sc.add_child(vb)

		for i in range(5):
			var c_built: Dictionary = CCL.build_layout("UIRepairCell", Vector2(640, 133))
			if c_built.is_empty(): continue
			var cell: Control = c_built["root"]
			var cids: Dictionary = c_built["ids"]
			cell.custom_minimum_size = Vector2(640, 133)
			cell.position = Vector2.ZERO
			vb.add_child(cell)
			_bind_repair_cell(i, cell, cids, vip_lv)

	# 4) 绑定底部 5 个原版等待队列槽 (idHead1..5 / idAddImg1..5 / idLockImg1..5 / idWaitImg1..5 / idTime1..5 / idCellBtn1..5)
	for wi in range(5):
		var idx1: int = wi + 1
		var ws: Dictionary = _mgr.wait_slots[wi]
		var head_node: Control = _ids.get("idHead%d" % idx1) as Control
		var add_sp: Control = _ids.get("idAddImg%d" % idx1) as Control
		var lock_sp: Control = _ids.get("idLockImg%d" % idx1) as Control
		var wait_sp: Control = _ids.get("idWaitImg%d" % idx1) as Control
		var time_lb: Label = _ids.get("idTime%d" % idx1) as Label
		var qual_sp: TextureRect = _ids.get("idQuality%d" % idx1) as TextureRect
		var cell_btn: TextureButton = _ids.get("idCellBtn%d" % idx1) as TextureButton


		if not bool(ws["m_slot_opened"]):
			if add_sp != null: add_sp.visible = false
			if lock_sp != null: lock_sp.visible = true
			if wait_sp != null: wait_sp.visible = false
			if time_lb != null: time_lb.visible = false
			if qual_sp != null: qual_sp.visible = false
		elif int(ws["m_card_inst_id"]) == 0:
			if add_sp != null:
				add_sp.visible = true
				var tw: Tween = add_sp.create_tween().set_loops()
				tw.tween_property(add_sp, "modulate:a", 0.25, 1.0); tw.tween_property(add_sp, "modulate:a", 1.0, 1.0)
			if lock_sp != null: lock_sp.visible = false
			if wait_sp != null: wait_sp.visible = false
			if time_lb != null: time_lb.visible = false
			if qual_sp != null: qual_sp.visible = false
		else:
			var w_iid: int = int(ws["m_card_inst_id"])
			var w_cfg: Dictionary = _mgr.get_card_cfg(int(_mgr.get_card_raw(w_iid).get("m_card_id", 0)))
			if head_node != null: SubPanels.draw_card(head_node, Vector2.ZERO, 110.0, w_cfg, false)
			if add_sp != null: add_sp.visible = false
			if lock_sp != null: lock_sp.visible = false
			if wait_sp != null: wait_sp.visible = true
			if time_lb != null: time_lb.visible = true; CCL.set_text(time_lb, SubPanels.fmt_hms(_mgr.get_need_repair_seconds(w_iid)))
			if qual_sp != null:
				var qn: int = int(w_cfg.get("c_quality", 0))
				qual_sp.visible = qn > 0
				if qn > 0: CCL.set_tex(qual_sp, "UIIcon/Profession/%d.png" % qn)

		if cell_btn != null:
			var w_cap: int = wi
			cell_btn.pressed.connect(func(): _on_wait_click(w_cap))

	# 5) 绑定原版 idTongDao 与 idTongDaoCheck
	var td_btn: TextureButton = _ids.get("idTongDao") as TextureButton
	var td_chk: Control = _ids.get("idTongDaoCheck") as Control
	if td_chk != null: td_chk.visible = (vip_lv >= 3 and _mgr.tong_dao_enabled)
	if td_btn != null:
		td_btn.pressed.connect(func():
			if vip_lv < 3: Dialogs.show_brocast(get_tree().current_scene, "VIP3开启", "red"); return
			_mgr.set_tong_dao(not _mgr.tong_dao_enabled)
		)

func _bind_repair_cell(slot_idx: int, cell: Control, cids: Dictionary, vip_lv: int) -> void:
	var sl: Dictionary = _mgr.main_slots[slot_idx]
	var nv: int = int(sl["m_needVipLv"]); var iid: int = int(sl["m_card_inst_id"])
	var back_sp: TextureRect = cids.get("idBack") as TextureRect
	var role_layer: Control = cids.get("idRoleMsglayer") as Control
	var po_cell: Control = cids.get("idPoCell") as Control
	var choose_btn: TextureButton = cids.get("idxuanzejianji") as TextureButton
	var other_lb: Control = cids.get("idOtherMsg") as Control

	if nv > vip_lv:
		# State 1: VIP锁槽 -> cellBack_Style3_nor + 原版 vip_open_lv_N.png
		if back_sp != null: CCL.set_tex(back_sp, "UICellBack/cellBack_Style3_nor.png")
		if role_layer != null: role_layer.visible = false
		if po_cell != null: po_cell.visible = false
		if choose_btn != null: choose_btn.visible = false
		if other_lb != null: other_lb.visible = false
		var vt: Texture2D = CCL.tex("UIPlay/Repair/vip_open_lv_%d.png" % nv)
		if vt != null:
			var vs := TextureRect.new(); vs.texture = vt; vs.position = Vector2(320.0 + 5.5 - vt.get_width() * 0.5, 66.5 + 1.0 - vt.get_height() * 0.5); vs.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(vs)
		var hit := Button.new(); hit.flat = true; hit.size = cell.size; hit.focus_mode = Control.FOCUS_NONE
		hit.pressed.connect(func():
			Dialogs.show_comfirm(get_tree().current_scene, "#FFD15F\n        VIP等级达到%d#FFD15F级解锁该功能" % nv,
				func(): Dialogs.show_brocast(get_tree().current_scene, "当前 VIP%d，需 VIP%d 解锁" % [vip_lv, nv], "red"),
				Callable(), 2, "VIP特权", "取消", "提 示", "充 值",
				func(): Dialogs.show_brocast(get_tree().current_scene, "离线单机模式暂不开放充值接口", "red"))
		)
		cell.add_child(hit)
	elif iid == 0:
		# State 2: 空槽 -> cellBack_Style3_nor + 原版 idxuanzejianji ("选择舰娘")
		if back_sp != null: CCL.set_tex(back_sp, "UICellBack/cellBack_Style3_nor.png")
		if role_layer != null: role_layer.visible = false
		if po_cell != null: po_cell.visible = false
		if other_lb != null: other_lb.visible = false
		var sc: int = slot_idx
		if choose_btn != null:
			choose_btn.visible = true
			choose_btn.pressed.connect(func(): _open_select(sc))
		var hit := Button.new(); hit.flat = true; hit.size = cell.size; hit.focus_mode = Control.FOCUS_NONE; hit.mouse_filter = Control.MOUSE_FILTER_PASS
		hit.pressed.connect(func(): _open_select(sc)); cell.add_child(hit)
		if choose_btn != null: cell.move_child(choose_btn, -1)
	else:
		# State 3: 维修中 -> cellBack_Style4_nor + 真实原版 439x64 repair_xuetiao + TLWeixiu_A_01Ex + TLWeixiu_A_02Ex!
		if back_sp != null: CCL.set_tex(back_sp, "UICellBack/cellBack_Style4_nor.png")
		if role_layer != null: role_layer.visible = true
		if po_cell != null: po_cell.visible = true
		if choose_btn != null: choose_btn.visible = false
		if other_lb != null: other_lb.visible = false

		var raw: Dictionary = _mgr.get_card_raw(iid); var cfg: Dictionary = _mgr.get_card_cfg(int(raw.get("m_card_id", 0)))
		var max_hp: int = maxi(1, int(sl["m_cardMaxXueLiang"])); var live_hp: int = _mgr.get_card_live_hp(iid)
		var nor_t: int = maxi(1, int(sl["m_norTime"])); var rem_t: int = maxi(0, int(sl["m_remain_second"]))
		var pct: float = clampf(float(nor_t - rem_t) / float(nor_t) * 100.0, 0.0, 100.0)

		var sp_holder: Control = cids.get("idSprite") as Control
		if sp_holder != null: SubPanels.draw_card(sp_holder, Vector2.ZERO, 110.0, cfg, false)
		var lv_lb: Label = cids.get("idLevel") as Label
		if lv_lb != null: CCL.set_text(lv_lb, str(int(raw.get("m_level", 1))))
		var nm_lb: Label = cids.get("idName") as Label
		if nm_lb != null:
			CCL.set_text(nm_lb, str(cfg.get("name", "")))
			nm_lb.add_theme_color_override("font_color", Color(SubPanels.color_hex(str(cfg.get("color", "orange")))))
		var q_sp: TextureRect = cids.get("idQuality") as TextureRect
		if q_sp != null:
			var qn: int = int(cfg.get("c_quality", 0))
			if qn > 0:
				CCL.set_tex(q_sp, "UIIcon/Profession/%d.png" % qn)
		var pr_sp: Control = cids.get("idProtected") as Control
		if pr_sp != null: pr_sp.visible = bool(raw.get("m_protected", false))
		var u: int = _mgr.get_card_form_usage(iid)
		var us_sp: TextureRect = cids.get("idUsed") as TextureRect
		var zy_sp: Control = cids.get("idZhiYuanState") as Control
		if us_sp != null: us_sp.visible = (u == 0)
		if zy_sp != null: zy_sp.visible = (u == 8)

		var sn: int = mini(5, int(cfg.get("c_star", 0)))
		for si in range(1, 6):
			var stn: Control = cids.get("idStarCon%d" % si) as Control
			if stn != null: stn.visible = (si <= sn)

		# 中破/大破角标
		var po_sp: TextureRect = cids.get("idPoSprite") as TextureRect
		var po: int = int(raw.get("m_NowDamagedState", 0))
		if po_sp != null:
			po_sp.visible = (po >= 2)
			if po >= 2: CCL.set_tex(po_sp, "UIPlay/Repair/icon_dapo1.png" if po >= 3 else "UIPlay/Repair/icon_zhongpo1.png")

		# 原版 439x64 进度条 + TLWeixiu_A_01Ex 20帧青色光条粒子!
		var pb: TextureProgressBar = cids.get("idXueLiangProgress") as TextureProgressBar
		var fx_node: Control = null
		if pb != null:
			pb.value = pct
			var fx_holder: Control = cids.get("idJinDuTiaoXG") as Control
			if fx_holder != null:
				fx_holder.position = Vector2(439.0 * (pct / 100.0), 32.0)
				fx_holder.z_index = 5
				CCL.play_timeline(fx_holder, "TLWeixiu_A_01Ex", Vector2.ZERO)
				fx_node = fx_holder

		# 原版 25帧旋转时钟动画 TLWeixiu_A_02Ex + 倒计时 + 血量文字!
		var t_lb: Label = cids.get("idTime") as Label
		if t_lb != null:
			CCL.set_text(t_lb, SubPanels.fmt_hms(rem_t))
			var t_tx: Control = cids.get("idTimeTx") as Control
			if t_tx != null:
				t_tx.position = Vector2(t_lb.size.x * 0.5 - 78.0, t_lb.size.y * 0.5)
				CCL.play_timeline(t_tx, "TLWeixiu_A_02Ex", Vector2.ZERO)
		var h_lb: Label = cids.get("idXueLiangTxt") as Label
		if h_lb != null: CCL.set_text(h_lb, "%d/%d" % [live_hp, max_hp])

		var rbtn: TextureButton = cids.get("idRepairBtn") as TextureButton
		if rbtn != null:
			var sq: int = slot_idx
			rbtn.pressed.connect(func(): _open_quick(sq))

		_slot_widgets[slot_idx] = {"iid": iid, "pbar": pb, "fx": fx_node, "time_lb": t_lb, "hp_lb": h_lb}

func _on_wait_click(idx: int) -> void:
	if not bool(_mgr.wait_slots[idx]["m_slot_opened"]):
		var need_g: int = 100 if (idx + 1) == 4 else 200
		var gold: int = int(_account.call("account_view").get("state", {}).get("resources", {}).get("m_gold", 0))
		Dialogs.show_comfirm(get_tree().current_scene, "#FFD15F花费钻石#FFD15F%d#FFD15F购买队列栏,是否继续？\n#FFEABD(当前拥有钻石#FFEABD%d#FFEABD)" % [need_g, gold], func():
			if gold < need_g: Dialogs.show_comfirm(get_tree().current_scene, "#FFD15F钻石不足", Callable(), Callable(), 1, "确 定", "", "确 定"); return
			var res: Dictionary = _mgr.open_wait_slot(idx)
			Dialogs.show_brocast(get_tree().current_scene, "队列栏开启成功" if res.get("published", false) else "队列栏开启失败", "green" if res.get("published", false) else "red")
		, Callable(), 500, "确 定", "取 消", "提 示")
	else:
		_open_select(-1)

func _set_main_titles_vis(vis: bool) -> void:
	if not is_instance_valid(_xml_root): return
	for lb in _xml_root.find_children("idMainTitle", "Label", true, false): (lb as Control).visible = vis
	for sp in _xml_root.find_children("idTitleSprite", "*", true, false): (sp as Control).visible = vis
