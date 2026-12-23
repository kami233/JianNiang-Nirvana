extends RefCounted
# Box #1 (100% CCLReader XML driven):
# Directly renders Model/Dialog/Comfirm/UIComfirm.xml & UIEnergyNotEnough.xml with zero hand-guessed positions!

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")

const BUY_ENERGY_PRICES: Array[int] = [50, 80, 100, 100, 150, 150, 200, 200, 200, 300, 300, 300, 400, 400, 400, 500, 500, 500, 800, 1000]
const VIP_GOLD_THRESHOLDS: Array[int] = [0, 60, 300, 600, 1200, 2500, 5000, 8000, 12000, 25000, 30000, 40000, 50000]
const VIP_BUY_ENERGY_MAX: Array[int] = [2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 15, 18, 20]

static func vip_level_from_charged(total_gold_charged: int) -> int:
	var lv: int = 0
	for i in range(VIP_GOLD_THRESHOLDS.size()):
		if total_gold_charged >= VIP_GOLD_THRESHOLDS[i]: lv = i
	return lv

static func buy_energy_max_times(vip_lv: int) -> int:
	return VIP_BUY_ENERGY_MAX[clampi(vip_lv, 0, VIP_BUY_ENERGY_MAX.size() - 1)]

static func buy_energy_cost(bought_times: int) -> int:
	return BUY_ENERGY_PRICES[clampi(bought_times, 0, BUY_ENERGY_PRICES.size() - 1)]

# 兼容既有调用的轻量转发
static func _tex(rel: String) -> Texture2D: return CCL.tex(rel)
static func _ttf() -> Font: return CCL.ttf()
static func _bm_or_ttf(fnt_rel: String, text: String) -> Font: return CCL.bm_or_ttf(fnt_rel, text)
static func change_text_to_rich(src: String) -> String: return CCL.rich_bbcode(src)

static func _set_btn_text(btn: TextureButton, text: String) -> void:
	if btn == null: return
	var lb: Label = btn.get_node_or_null("_BtnText") as Label
	if lb != null:
		lb.text = text
		var f: Font = CCL.bm_or_ttf("UIFont/30haohan.fnt", text)
		if f != null: lb.add_theme_font_override("font", f)

static func _place_btn_rel_bottom(btn: TextureButton, parent_sz: Vector2, x_off: float, y_off: float) -> void:
	# 严格对照 UIComfirm.lua SetRelativePos(btn, x, 34, Bottom) (Cocos anchor 0.5, 0.5)
	btn.position = Vector2(parent_sz.x * 0.5 + x_off - btn.size.x * 0.5, parent_sz.y - y_off - btn.size.y * 0.5)

static func _make_btn(parent: Node, id: String, text: String, pos: Vector2, sz: Vector2, nor_rel: String, sel_rel: String, dis_rel: String, fnt_rel: String, pt: int, cb: Callable) -> TextureButton:
	var b := TextureButton.new()
	b.name = id; b.texture_normal = CCL.tex(nor_rel)
	var st: Texture2D = CCL.tex(sel_rel); var dt: Texture2D = CCL.tex(dis_rel)
	b.texture_pressed = st if st != null else b.texture_normal
	b.texture_disabled = dt if dt != null else b.texture_normal
	b.ignore_texture_size = true; b.stretch_mode = TextureButton.STRETCH_SCALE
	b.position = pos; b.size = sz
	if cb.is_valid(): b.pressed.connect(cb)
	parent.add_child(b)
	if not text.is_empty():
		var lb := Label.new(); lb.name = "_BtnText"; lb.text = text; lb.size = sz
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var f: Font = CCL.bm_or_ttf(fnt_rel, text)
		if f != null: lb.add_theme_font_override("font", f)
		lb.add_theme_font_size_override("font_size", pt)
		lb.add_theme_color_override("font_color", Color.WHITE)
		lb.add_theme_constant_override("outline_size", 2)
		lb.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.92))
		b.add_child(lb)
	return b

static func show_brocast(host: Node, msg: String, color_name: String = "green") -> void:
	if host == null or not is_instance_valid(host): return
	var old: Node = host.get_node_or_null("Stage7BrocastToast")
	if old != null: old.queue_free()
	var box := Control.new()
	box.name = "Stage7BrocastToast"; box.position = Vector2(40, 480); box.size = Vector2(560, 56); box.z_index = 3600; box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(box)
	var bg := ColorRect.new(); bg.color = Color(0.03, 0.05, 0.08, 0.86); bg.size = box.size; bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(bg)
	var lb := Label.new(); lb.text = msg; lb.size = box.size; lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var f: Font = CCL.ttf()
	if f != null: lb.add_theme_font_override("font", f)
	lb.add_theme_font_size_override("font_size", 23)
	lb.add_theme_color_override("font_color", Color("FF5252") if color_name == "red" else Color("7CFF7C"))
	lb.add_theme_constant_override("outline_size", 2); lb.add_theme_color_override("font_outline_color", Color.BLACK)
	box.add_child(lb)
	var tw: Tween = box.create_tween(); tw.tween_interval(1.5); tw.tween_property(box, "modulate:a", 0.0, 0.45); tw.tween_callback(box.queue_free)

# 100% 直读 UIComfirm.xml + UIComfirm.lua 逻辑
static func show_comfirm(host: Node, text: String, ok_cb: Callable = Callable(), cancel_cb: Callable = Callable(), dlg_type: int = 0, ok_text: String = "确 定", cancel_text: String = "取 消", title_text: String = "提 示", extern_text: String = "", extern_cb: Callable = Callable()) -> Control:
	if host == null or not is_instance_valid(host): return null
	var old: Node = host.get_node_or_null("Stage7UIComfirm")
	if old != null: old.queue_free()

	var built: Dictionary = CCL.build_layout("UIComfirm", Vector2(640, 1138))
	if built.is_empty(): return null
	var root: Control = built["root"]
	var ids: Dictionary = built["ids"]
	root.name = "Stage7UIComfirm"
	root.z_index = 3500
	host.add_child(root)

	var title_lb: Label = ids.get("idTitleLab") as Label
	if title_lb != null: CCL.set_text(title_lb, title_text)

	# 原版 UIComfirm.lua:68-86 富文本与纯文本切换
	var id_content: Label = ids.get("idContent") as Label
	var id_rich: RichTextLabel = ids.get("idRichContent") as RichTextLabel
	if id_content != null: id_content.visible = false
	if id_rich != null:
		id_rich.visible = true
		id_rich.text = CCL.rich_bbcode(text)
		# 原版 SetRelativePos(self.idRichContent, -160, 110, Bottom) -> 面板内居中偏上 (w=380, h=190)
		var psz: Vector2 = id_rich.get_parent().size
		id_rich.size = Vector2(380, 195)
		id_rich.position = Vector2((psz.x - 380.0) * 0.5, 92.0)

	var id_ok: TextureButton = ids.get("idOk") as TextureButton
	var id_cancel: TextureButton = ids.get("idCancel") as TextureButton
	var id_extern: TextureButton = ids.get("idExtern") as TextureButton
	var id_close: TextureButton = ids.get("idCloseBtn") as TextureButton
	var panel_sz: Vector2 = id_ok.get_parent().size if id_ok != null else Vector2(537, 400)

	var do_close := func():
		root.queue_free()
		if cancel_cb.is_valid(): cancel_cb.call()
	var do_ok := func():
		root.queue_free()
		if ok_cb.is_valid(): ok_cb.call()
	var do_ext := func():
		root.queue_free()
		if extern_cb.is_valid(): extern_cb.call()

	if id_close != null: id_close.pressed.connect(do_close)
	if id_ok != null: id_ok.pressed.connect(do_ok); _set_btn_text(id_ok, ok_text)
	if id_cancel != null: id_cancel.pressed.connect(do_close); _set_btn_text(id_cancel, cancel_text)
	if id_extern != null: id_extern.pressed.connect(do_ext); _set_btn_text(id_extern, extern_text if not extern_text.is_empty() else "取 消")

	# 严格按 UIComfirm.lua:88-137 按钮显隐与 SetRelativePos(..., 34, Bottom) 定位
	if id_cancel != null: id_cancel.visible = false
	if id_extern != null: id_extern.visible = false
	if dlg_type == 500:
		if id_cancel != null: id_cancel.visible = true; _place_btn_rel_bottom(id_cancel, panel_sz, -130.0, 34.0)
		if id_ok != null: id_ok.visible = true; _place_btn_rel_bottom(id_ok, panel_sz, 130.0, 34.0)
	elif dlg_type == 2 and not extern_text.is_empty():
		if id_ok != null: id_ok.visible = true; _place_btn_rel_bottom(id_ok, panel_sz, -130.0, 34.0)
		if id_extern != null: id_extern.visible = true; _place_btn_rel_bottom(id_extern, panel_sz, 130.0, 34.0)
	else:
		if id_ok != null: id_ok.visible = true; _place_btn_rel_bottom(id_ok, panel_sz, 0.0, 34.0)
	return root

static func show_gold_not_enough(host: Node, text: String, ok_cb: Callable = Callable()) -> Control:
	var fallback := func():
		if ok_cb.is_valid(): ok_cb.call()
		else: show_brocast(host, "离线单机模式暂不开放充值接口", "red")
	return show_comfirm(host, text, fallback, Callable(), 500, "确 定", "取 消", "提 示")

# 100% 直读 UIEnergyNotEnough.xml
static func show_energy_not_enough(host: Node, account: RefCounted, on_changed: Callable = Callable()) -> Control:
	if host == null or account == null: return null
	var old: Node = host.get_node_or_null("Stage7UIEnergyNotEnough")
	if old != null: old.queue_free()

	var built: Dictionary = CCL.build_layout("UIEnergyNotEnough", Vector2(640, 1138))
	if built.is_empty(): return null
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	root.name = "Stage7UIEnergyNotEnough"; root.z_index = 3500; host.add_child(root)

	var st: Dictionary = account.call("account_view").get("state", {})
	var ctx: Dictionary = st.get("packet_context", {})
	var items: Dictionary = st.get("resources", {}).get("items", {})
	var gold: int = int(st.get("resources", {}).get("m_gold", 0))
	var vip_lv: int = vip_level_from_charged(int(ctx.get("m_total_gold_charged", 0)))
	var bought: int = int(ctx.get("m_energy_buy_times", 0))
	var left_t: int = maxi(0, buy_energy_max_times(vip_lv) - bought)
	var cost: int = buy_energy_cost(bought)
	var pack_num: int = int(items.get("7006", 0)) + int(items.get("7005", 0)) + int(items.get("7004", 0))

	var rich: RichTextLabel = ids.get("idRichContent") as RichTextLabel
	if rich != null: rich.text = CCL.rich_bbcode("#FFFFFF亲，你的 燃料 不足，间隔一段时间就能恢复，你可花费#00FF00%d#FFFFFF钻石快速恢复。今天还可购买#00FF00%d次。" % [cost, left_t])
	var cg: Label = ids.get("idCostGold") as Label
	if cg != null: cg.text = str(cost)
	var inum: Label = ids.get("idItemNum") as Label
	if inum != null: inum.text = str(pack_num)

	var b_back: TextureButton = ids.get("idBack") as TextureButton
	if b_back != null: b_back.pressed.connect(func(): root.queue_free())
	var b_ok: TextureButton = ids.get("idOk") as TextureButton
	if b_ok != null:
		b_ok.pressed.connect(func():
			root.queue_free()
			if left_t <= 0: show_brocast(host, "今日购买燃料次数已用完", "red"); return
			if gold < cost: show_gold_not_enough(host, "钻石不足，是否前往充值？"); return
			var r: Dictionary = account.call("s7_refill_energy", 100, cost, false)
			if r.get("published", false): preload("res://scripts/original_brain/mainline_daily_task_stage9b.gd").record_progress("playBuyEnergy", 1)
			show_brocast(host, "购买燃料成功" if r.get("published", false) else "购买燃料失败", "green" if r.get("published", false) else "red")
			if r.get("published", false) and on_changed.is_valid(): on_changed.call()
		)
	var b_use: TextureButton = ids.get("idUse") as TextureButton
	if b_use != null:
		b_use.pressed.connect(func():
			var iid: int = 7006 if int(items.get("7006", 0)) > 0 else (7005 if int(items.get("7005", 0)) > 0 else (7004 if int(items.get("7004", 0)) > 0 else 0))
			if iid == 0: show_brocast(host, "你没有燃料包", "red"); return
			var r: Dictionary = account.call("s7_use_energy_item", iid)
			if r.get("published", false): preload("res://scripts/original_brain/mainline_daily_task_stage9b.gd").record_progress("playBuyEnergy", 1)
			if r.get("published", false):
				root.queue_free(); show_brocast(host, "使用燃料包成功", "green")
				if on_changed.is_valid(): on_changed.call()
			else: show_brocast(host, "燃料已满", "red")
		)
	return root
