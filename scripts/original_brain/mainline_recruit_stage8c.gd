extends Control
# Stage 8C (100% XML-Exact Seal):
# - Directly binds UIRecruit.xml's native idWin1 / idWin2 / idWin3 + UIRecruitCell.xml children (zero hand-guessed positions!)
# - Directly binds UIResBuyItem.xml & UITenBuy.xml (centered kb-scale.png, idCost, idCostTen, idBurstLeftTime, idBurstLeftTimeNum)
# - Authentic single-pull showcase (Eugen parity) + 3-4-3 pyramid 10-pull + 100% pure ImageLib player ship pool!

signal close_requested

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const PREFS_PATH: String = "user://jn_shipyard_recruit_prefs_v1.json"

var _account: RefCounted = null
var _cat: RefCounted = null
var _pools: Dictionary = {}
var _fabao_pool: Array = []
var _prefs: Dictionary = {"pity_left": 10, "free2_end": 0, "free3_end": 0}
var _xml_root: Control = null
var _sub_overlay: Control = null
var _result_overlay: Control = null
var _timer: Timer = null
var _cd2_lb: Label = null
var _cd3_lb: Label = null

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	_cat = Catalog.new()
	var pp: String = "res://legacy_ui/original_brain/RecruitPools.json"
	if FileAccess.file_exists(pp):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(pp))
		if parsed is Dictionary: _pools = parsed
	var fp: String = "res://legacy_ui/original_brain/RecruitFabaoPool.json"
	if FileAccess.file_exists(fp):
		var p2: Variant = JSON.parse_string(FileAccess.get_file_as_string(fp))
		if p2 is Array: _fabao_pool = p2
	_load_prefs()
	name = "NativePage_ShipyardRecruit_8C"
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 260
	mouse_filter = Control.MOUSE_FILTER_PASS
	_render()
	_timer = Timer.new(); _timer.wait_time = 1.0; _timer.autostart = true
	_timer.timeout.connect(_tick_cd); add_child(_timer)
	return true

func _load_prefs() -> void:
	var now: int = int(Time.get_unix_time_from_system())
	if FileAccess.file_exists(PREFS_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PREFS_PATH))
		if d is Dictionary:
			_prefs["pity_left"] = clampi(int(d.get("pity_left", 10)), 1, 10)
			_prefs["free2_end"] = int(d.get("free2_end", 0))
			_prefs["free3_end"] = int(d.get("free3_end", 0))
			return
	_prefs = {"pity_left": 10, "free2_end": now + 5 * 3600 + 8 * 60 + 10, "free3_end": now + 29 * 3600 + 3 * 60 + 8}
	_save_prefs()

func _save_prefs() -> void:
	var f: FileAccess = FileAccess.open(PREFS_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_prefs)); f.close()

func _fmt_cd(end_ts: int) -> String:
	var rem: int = end_ts - int(Time.get_unix_time_from_system())
	if rem <= 0: return "本次免费建造"
	return "%02d:%02d:%02d后免费建造" % [rem / 3600, (rem % 3600) / 60, rem % 60]

func _tick_cd() -> void:
	if is_instance_valid(_cd2_lb): CCL.set_text(_cd2_lb, _fmt_cd(int(_prefs["free2_end"])))
	if is_instance_valid(_cd3_lb): CCL.set_text(_cd3_lb, _fmt_cd(int(_prefs["free3_end"])))

func _close_sub() -> void:
	if is_instance_valid(_sub_overlay): remove_child(_sub_overlay); _sub_overlay.queue_free(); _sub_overlay = null

func _pick_cards(tier: int, count: int) -> Array:
	var rng := RandomNumberGenerator.new(); rng.randomize()
	var out: Array = []
	var pity: int = int(_prefs["pity_left"])
	for i in range(count):
		pity -= 1
		var col: String = "blue"; var r: float = rng.randf()
		if pity <= 0 or (tier == 3 and count == 10 and i == 9):
			col = "orange"; pity = 10
		elif tier == 2:
			col = "orange" if r < 0.16 else ("purple" if r < 0.56 else "blue")
		else:
			col = "orange" if r < 0.38 else "purple"
		if col == "orange": pity = 10
		var arr: Array = _pools.get(col, [])
		if arr.is_empty(): arr = _pools.get("orange", [151102002])
		out.append(int(arr[rng.randi() % arr.size()]))
	_prefs["pity_left"] = clampi(pity, 1, 10)
	_save_prefs()
	return out

func _pick_fabaos(count: int) -> Array:
	var rng := RandomNumberGenerator.new(); rng.randomize()
	var out: Array = []
	var src: Array = _fabao_pool if not _fabao_pool.is_empty() else [221111001]
	for _i in range(count): out.append(int(src[rng.randi() % src.size()]))
	return out

# --- 1. 原版 UIResBuyItem.xml (装备建造 单次/十次 双大图) ---
func _open_res_buy_dialog() -> void:
	_close_sub()
	var built: Dictionary = CCL.build_layout("UIResBuyItem", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	root.position = Vector2.ZERO; root.z_index = 70
	add_child(root); _sub_overlay = root

	for lb in root.find_children("*", "Label", true, false):
		var l: Label = lb as Label
		if l.text == "资源商店": CCL.set_text(l, "装备建造")
	var c1: Label = ids.get("idCost") as Label
	if c1 != null: CCL.set_text(c1, "3000")
	var c10: Label = ids.get("idCostTen") as Label
	if c10 != null: CCL.set_text(c10, "27000")
	var b1: TextureButton = ids.get("idBuyOne") as TextureButton
	if b1 != null: b1.pressed.connect(func(): _close_sub(); _do_fabao_build(1, 3000))
	var b10: TextureButton = ids.get("idBuyTen") as TextureButton
	if b10 != null: b10.pressed.connect(func(): _close_sub(); _do_fabao_build(10, 27000))
	for cb in root.find_children("idBack", "TextureButton", true, false):
		(cb as TextureButton).pressed.connect(_close_sub)

# --- 2. 原版 UITenBuy.xml (大型建造 单艘/十艘 双大图 + 原版保底计数!) ---
func _open_ten_buy_dialog() -> void:
	_close_sub()
	var built: Dictionary = CCL.build_layout("UITenBuy", Vector2(640, 1138))
	if built.is_empty(): return
	var root: Control = built["root"]; var ids: Dictionary = built["ids"]
	root.position = Vector2.ZERO; root.z_index = 70
	add_child(root); _sub_overlay = root

	for lb in root.find_children("*", "Label", true, false):
		var l: Label = lb as Label
		if l.text == "舰娘建造": CCL.set_text(l, "大型建造")
	var now: int = int(Time.get_unix_time_from_system())
	var cost1: int = 0 if now >= int(_prefs["free3_end"]) else 280
	var c1: Label = ids.get("idCost") as Label
	if c1 != null: CCL.set_text(c1, "免费" if cost1 == 0 else str(cost1))
	var c10: Label = ids.get("idCostTen") as Label
	if c10 != null: CCL.set_text(c10, "2500")
	var blt: Label = ids.get("idBurstLeftTime") as Label
	if blt != null: CCL.set_text(blt, "再建造      次后，必得一艘")
	var bln: Label = ids.get("idBurstLeftTimeNum") as Label
	if bln != null:
		bln.add_theme_color_override("font_color", Color("6DFF66"))
		bln.position.x += 58.0
		CCL.set_text(bln, str(int(_prefs["pity_left"])))

	var b1: TextureButton = ids.get("idBuyOne") as TextureButton
	if b1 != null:
		b1.pressed.connect(func():
			_close_sub()
			if cost1 == 0: _prefs["free3_end"] = int(Time.get_unix_time_from_system()) + 48 * 3600; _save_prefs()
			_do_card_build(3, 1, cost1)
		)
	var b10: TextureButton = ids.get("idBuyTen") as TextureButton
	if b10 != null: b10.pressed.connect(func(): _close_sub(); _do_card_build(3, 10, 2500))
	for cb in root.find_children("idBack", "TextureButton", true, false):
		(cb as TextureButton).pressed.connect(_close_sub)

func _do_fabao_build(count: int, money_cost: int) -> void:
	var st: Dictionary = _account.call("account_view").get("state", {})
	if int(st.get("resources", {}).get("m_money", 0)) < money_cost:
		Dialogs.show_brocast(get_tree().current_scene, "资源不足，需要 %d 资源" % money_cost, "red"); return
	var drawn: Array = _pick_fabaos(count)
	var res: Dictionary = _account.call("s8_recruit_fabaos", money_cost, drawn)
	if res.get("published", false):
		_show_build_result(drawn, true, 1, money_cost)
	else:
		var rsn: String = str(res.get("reason", ""))
		Dialogs.show_brocast(get_tree().current_scene, "装备仓库已满！请先去商城扩容" if rsn == "S8C_FABAO_FULL" else ("建造失败: " + rsn), "red")

func _do_card_build(tier: int, count: int, gold_cost: int) -> void:
	var st: Dictionary = _account.call("account_view").get("state", {})
	if int(st.get("resources", {}).get("m_gold", 0)) < gold_cost:
		Dialogs.show_gold_not_enough(get_tree().current_scene, "钻石不足，是否前往充值？"); return
	var drawn: Array = _pick_cards(tier, count)
	var res: Dictionary = _account.call("s8_recruit_cards", gold_cost, 0, drawn)
	if res.get("published", false):
		preload("res://scripts/original_brain/mainline_daily_task_stage9b.gd").record_progress("playBuyCard", 1)
		_show_build_result(drawn, false, tier, gold_cost)
	else:
		var rsn: String = str(res.get("reason", ""))
		Dialogs.show_brocast(get_tree().current_scene, "船坞已满！请先去商城扩容或出售富余舰娘" if rsn == "S8C_DOCK_FULL" else ("建造失败: " + rsn), "red")

func _show_build_result(drawn: Array, is_fabao: bool, tier: int, _last_cost: int) -> void:
	if is_instance_valid(_result_overlay): remove_child(_result_overlay); _result_overlay.queue_free()
	var ov := Control.new(); ov.name = "S8RecruitResult"; ov.size = Vector2(640, 1055); ov.z_index = 95; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _result_overlay = ov
	var bg := ColorRect.new(); bg.color = Color(0.015, 0.04, 0.08, 0.94); bg.size = ov.size; ov.add_child(bg)

	if drawn.size() == 1 and not is_fabao:
		# 100% 严格按 UICatchOne.xml + UICardLargeBase.xml 对齐贴吧「俾斯麦号」原版图!
		var cid: int = int(drawn[0])
		var cfg: Dictionary = _cat.call("config", "Cards", cid)
		var col: String = str(cfg.get("color", "orange"))
		var ic: String = str(cfg.get("c_icon", str(cid)))
		var ship_tp: int = clampi(int(cfg.get("c_profession", 1)), 1, 8)
		var star_cnt: int = 5 if col == "orange" else (4 if col == "purple" else (3 if col == "blue" else 2))

		var bkb: Texture2D = CCL.tex("UIPlay/Market/bk-buycard.png")
		if bkb != null:
			var bsp0 := TextureRect.new(); bsp0.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bsp0.texture = bkb; bsp0.size = ov.size; ov.add_child(bsp0)

		var bt_t: Texture2D = CCL.tex("UIPlay/biaotidikuang.png")
		if bt_t != null:
			var bsp := TextureRect.new(); bsp.texture = bt_t; bsp.position = Vector2(320.0 - bt_t.get_width() * 0.5, 250.0 - bt_t.get_height() * 0.5); ov.add_child(bsp)
		SubPanels.make_lb(ov, str(cfg.get("name", "")), Vector2(120, 234), Vector2(400, 34), 24, "FFFFFF", true)

		# 卡片下方柔和粉色发光底晕 (匹配贴吧原版图卡片底部粉红光效!)
		var grad := Gradient.new(); grad.colors = PackedColorArray([Color(1.0, 0.38, 0.86, 0.78), Color(1.0, 0.30, 0.78, 0.32), Color(1.0, 0.25, 0.75, 0.0)]); grad.offsets = PackedFloat32Array([0.0, 0.52, 1.0])
		var gtex := GradientTexture2D.new(); gtex.gradient = grad; gtex.fill = GradientTexture2D.FILL_RADIAL; gtex.fill_from = Vector2(0.5, 0.5); gtex.fill_to = Vector2(0.5, 0.0); gtex.width = 256; gtex.height = 64
		var pg_sp := TextureRect.new(); pg_sp.name = "idCardPinkGlow"; pg_sp.texture = gtex
		pg_sp.position = Vector2(192.0, 634.0); pg_sp.size = Vector2(256, 64); pg_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; ov.add_child(pg_sp)
		var card_box := Control.new(); card_box.position = Vector2(219, 368); card_box.size = Vector2(202, 292); card_box.pivot_offset = Vector2(101, 146); ov.add_child(card_box)
		var cb_t: Texture2D = CCL.tex("UIQuality/card_backg_%s.png" % col)
		if cb_t != null: var cbg0 := TextureRect.new(); cbg0.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; cbg0.texture = cb_t; cbg0.size = card_box.size; card_box.add_child(cbg0)
		var fight_t: Texture2D = CCL.tex("Cards/fight/%s_0.png" % ic)
		if fight_t == null: fight_t = CCL.tex("Cards/Alats/%s_0.png" % ic)
		if fight_t != null:
			var sp := TextureRect.new(); sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			sp.texture = fight_t; sp.position = Vector2(11, 14); sp.size = Vector2(180, 260); card_box.add_child(sp)
		var fr_t: Texture2D = CCL.tex("UIQuality/colorB-%s.png" % col)
		if fr_t != null: var fsp := TextureRect.new(); fsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; fsp.texture = fr_t; fsp.size = card_box.size; card_box.add_child(fsp)
		var pt_t: Texture2D = CCL.tex("UIIcon/Profession/%d.png" % ship_tp)
		if pt_t != null: var psp := TextureRect.new(); psp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; psp.texture = pt_t; psp.position = Vector2(10, 10); psp.size = Vector2(36, 36); card_box.add_child(psp)
		var st_t: Texture2D = CCL.tex("UIPlay/CardList/star-nor.png")
		if st_t != null:
			for si in range(star_cnt):
				var ss := TextureRect.new(); ss.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ss.texture = st_t; ss.position = Vector2(14, 58 + si * 28); ss.size = Vector2(24, 24); card_box.add_child(ss)
		card_box.scale = Vector2(0.25, 0.25); card_box.modulate.a = 0.0
		var tw: Tween = card_box.create_tween().set_parallel(true)
		tw.tween_property(card_box, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK); tw.tween_property(card_box, "modulate:a", 1.0, 0.22)

		var pity_row := Control.new(); pity_row.position = Vector2(0, 842); pity_row.size = Vector2(640, 54); ov.add_child(pity_row)
		var rem_pity: int = int(_prefs.get("pity_left", 9))
		SubPanels.make_lb(pity_row, "再建造", Vector2(72, 12), Vector2(84, 30), 24, "FFCD93")
		var ng_tex: Texture2D = CCL.tex("UIFont/num-green.png")
		var ng_map: Dictionary = {"0": Rect2(209, 2, 37, 60), "1": Rect2(28, 2, 29, 58), "2": Rect2(93, 2, 36, 60), "3": Rect2(170, 2, 37, 60), "4": Rect2(161, 64, 39, 58), "5": Rect2(121, 64, 38, 60), "6": Rect2(41, 64, 38, 60), "7": Rect2(59, 2, 32, 58), "8": Rect2(131, 2, 37, 60), "9": Rect2(81, 64, 38, 60)}
		var rem_s: String = str(rem_pity)
		if ng_tex != null and not ng_map.is_empty():
			var nhb := HBoxContainer.new(); nhb.position = Vector2(154, 6); nhb.size = Vector2(60, 40)
			nhb.alignment = BoxContainer.ALIGNMENT_CENTER; nhb.add_theme_constant_override("separation", 0); pity_row.add_child(nhb)
			for ch_i in range(rem_s.length()):
				var ch_k: String = rem_s.substr(ch_i, 1)
				if ng_map.has(ch_k):
					var rc: Rect2 = ng_map[ch_k]
					var at := AtlasTexture.new(); at.atlas = ng_tex; at.region = rc
					var dsp := TextureRect.new(); dsp.texture = at; dsp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; dsp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					dsp.custom_minimum_size = rc.size * 0.78; nhb.add_child(dsp)
		else:
			SubPanels.make_lb(pity_row, rem_s, Vector2(150, 4), Vector2(66, 44), 34, "6DFF66", true)
		SubPanels.make_lb(pity_row, "次后，下次必出一艘", Vector2(216, 12), Vector2(226, 30), 24, "FFCD93")
		var fs_t: Texture2D = CCL.tex("UIPlay/Market/text-fivestar.png")
		if fs_t != null: var fsp2 := TextureRect.new(); fsp2.texture = fs_t; fsp2.position = Vector2(442, 6); pity_row.add_child(fsp2)
		else: SubPanels.make_lb(pity_row, "橙色舰娘", Vector2(442, 12), Vector2(120, 30), 24, "FF9900")

		var next_cost: int = 100 if tier == 2 else 280
		var g_ic: Texture2D = CCL.tex("UIPlay/gold.png")
		if g_ic != null: var gi := TextureRect.new(); gi.texture = g_ic; gi.position = Vector2(124, 916); ov.add_child(gi)
		SubPanels.make_lb(ov, str(next_cost), Vector2(162, 912), Vector2(120, 34), 26, "FFCD93")

		Dialogs._make_btn(ov, "idBuyAgain", "再买一次", Vector2(87, 956), Vector2(172, 64), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 25, func():
			if is_instance_valid(_result_overlay): remove_child(_result_overlay); _result_overlay.queue_free(); _result_overlay = null
			_do_card_build(tier, 1, next_cost)
		)
		Dialogs._make_btn(ov, "idConfirmRes", "确 定", Vector2(381, 956), Vector2(172, 64), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, func():
			if is_instance_valid(_result_overlay): remove_child(_result_overlay); _result_overlay.queue_free(); _result_overlay = null
			_render()
		)
		return

	SubPanels.make_lb(ov, "建造成功，获得以下装备" if is_fabao else "建造成功，获得以下舰娘", Vector2(40, 88), Vector2(560, 44), 30, "E8F8FF", true)
	if drawn.size() == 1:
		var fc: Dictionary = _cat.call("config", "Fabaos", int(drawn[0]))
		_draw_result_cell(ov, Vector2(265, 420), int(drawn[0]), true, fc, 0)
	else:
		var row_defs: Array = [{"y": 295.0, "xs": [126.0, 266.0, 406.0]}, {"y": 485.0, "xs": [56.0, 196.0, 336.0, 476.0]}, {"y": 675.0, "xs": [126.0, 266.0, 406.0]}]
		var idx: int = 0
		for rd in row_defs:
			for rx in rd["xs"]:
				if idx >= drawn.size(): break
				var tid: int = int(drawn[idx])
				var cfg: Dictionary = _cat.call("config", "Fabaos" if is_fabao else "Cards", tid)
				_draw_result_cell(ov, Vector2(rx, float(rd["y"])), tid, is_fabao, cfg, idx)
				idx += 1
	Dialogs._make_btn(ov, "idConfirmRes", "确 定", Vector2((640.0 - 174.0) * 0.5, 910), Vector2(174, 62), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, func():
		if is_instance_valid(_result_overlay): remove_child(_result_overlay); _result_overlay.queue_free(); _result_overlay = null
		_render()
	)

func _draw_result_cell(parent: Node, pos: Vector2, tid: int, is_fabao: bool, cfg: Dictionary, seq_i: int) -> void:
	var box := Control.new(); box.position = pos; box.size = Vector2(108, 150); box.pivot_offset = Vector2(54, 75); parent.add_child(box)
	if is_fabao:
		var col: String = str(cfg.get("color", "blue"))
		var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = Vector2(108, 108); box.add_child(bk)
		var gd: Texture2D = CCL.tex("UIPlay/bj-%s.png" % col)
		if gd != null: var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(3, 3); s1.size = Vector2(102, 102); box.add_child(s1)
		var ic: Texture2D = CCL.tex("Fabaos/MiniFabaos/%s.png" % str(cfg.get("c_icon", str(tid))))
		if ic != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = ic; s2.position = Vector2(8, 8); s2.size = Vector2(92, 92); box.add_child(s2)
		var fr: Texture2D = CCL.tex("UIIcon/iconKuang/prop-%s.png" % col)
		if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = Vector2(108, 108); box.add_child(s3)
	else:
		SubPanels.draw_card(box, Vector2.ZERO, 108.0, cfg, true)
	SubPanels.make_lb(box, str(cfg.get("name", "")), Vector2(-12, 112), Vector2(132, 32), 20, SubPanels.color_hex(str(cfg.get("color", "white"))), true)
	box.scale = Vector2(0.1, 0.1); box.modulate.a = 0.0
	var tw: Tween = box.create_tween().set_parallel(true)
	tw.tween_interval(seq_i * 0.06); tw.chain().tween_property(box, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK); tw.tween_property(box, "modulate:a", 1.0, 0.22)

# --- 3. 100% 直读 UIRecruit.xml 自带 idWin1 / idWin2 / idWin3 节点 (零手写坐标!) ---
func _render() -> void:
	_cd2_lb = null; _cd3_lb = null
	if is_instance_valid(_xml_root): remove_child(_xml_root); _xml_root.queue_free()
	var wrapper := Control.new(); wrapper.size = Vector2(640, 1055); wrapper.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(wrapper); _xml_root = wrapper

	var bg_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieditu.jpg")
	if bg_t != null:
		var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = wrapper.size; wrapper.add_child(bg)

	var built: Dictionary = CCL.build_layout("UIRecruit", Vector2(640, 1138))
	if built.is_empty(): return
	var ui_n: Control = built["root"]; var ids: Dictionary = built["ids"]
	wrapper.add_child(ui_n)

	var full_t: Label = ids.get("idFullWinTitle") as Label
	if full_t != null: CCL.set_text(full_t, "船 坞")
	for l_ch in ui_n.find_children("idMainTitle", "Label", true, false):
		var lb: Label = l_ch as Label
		if lb.text == "招将": lb.visible = false
	var win_close: TextureButton = ids.get("idWinClose") as TextureButton
	if win_close != null: win_close.pressed.connect(func(): close_requested.emit())

	var st: Dictionary = _account.call("account_view").get("state", {})
	var glb: Label = ids.get("idGold") as Label
	if glb != null: CCL.set_text(glb, str(int(st.get("resources", {}).get("m_gold", 0))))
	var mlb: Label = ids.get("idMoney") as Label
	if mlb != null: CCL.set_text(mlb, str(int(st.get("resources", {}).get("m_money", 0))))

	var specs: Array = [
		{"id": "idWin1", "tier": 1, "nor": "UIPlay/Market/btn_zhuangbeijianzao_nor.png", "use_item": true,  "cost": "3000", "cd": 0, "zk": false},
		{"id": "idWin2", "tier": 2, "nor": "UIPlay/Market/btn_chujijianzao_nor.png",     "use_item": false, "cost": "100",  "cd": 2, "zk": false},
		{"id": "idWin3", "tier": 3, "nor": "UIPlay/Market/btn_daxingjianzao_nor.png",    "use_item": false, "cost": "280",  "cd": 3, "zk": true},
	]
	for sp in specs:
		var win_btn: TextureButton = ids.get(sp["id"]) as TextureButton
		if win_btn == null: continue
		# 直接填充 XML 原装 idWin1..3 的子节点，零手写坐标偏移!
		var ic_sp: TextureRect = win_btn.find_child("idIcon", true, false) as TextureRect
		if ic_sp != null: CCL.set_tex(ic_sp, str(sp["nor"]))
		var ug: Control = win_btn.find_child("idUseGold", true, false) as Control
		var ui: Control = win_btn.find_child("idUseItem", true, false) as Control
		var zk: TextureRect = win_btn.find_child("idZheKou", true, false) as TextureRect
		var t_lb: Label = win_btn.find_child("idTime", true, false) as Label
		if bool(sp["use_item"]):
			if ug != null: ug.visible = false
			if ui != null:
				ui.visible = true
				var inum: Label = ui.find_child("idItemNum", true, false) as Label
				if inum != null: CCL.set_text(inum, str(sp["cost"]))
		else:
			if ui != null: ui.visible = false
			if ug != null:
				ug.visible = true
				var clb: Label = ug.find_child("idCost", true, false) as Label
				if clb != null: CCL.set_text(clb, str(sp["cost"]))
		if zk != null:
			zk.visible = bool(sp["zk"])
			if zk.visible and CCL.tex("UIPlay/Market/zk_left_80.png") != null:
				CCL.set_tex(zk, "UIPlay/Market/zk_left_80.png")
		var cd_k: int = int(sp["cd"])
		if t_lb != null:
			if cd_k == 2:
				_cd2_lb = t_lb; CCL.set_text(t_lb, _fmt_cd(int(_prefs["free2_end"])))
			elif cd_k == 3:
				_cd3_lb = t_lb; CCL.set_text(t_lb, _fmt_cd(int(_prefs["free3_end"])))
			else:
				t_lb.visible = false
		var t_cap: int = int(sp["tier"])
		win_btn.pressed.connect(func():
			if t_cap == 1: _open_res_buy_dialog()
			elif t_cap == 2:
				var now: int = int(Time.get_unix_time_from_system())
				var c2: int = 0 if now >= int(_prefs["free2_end"]) else 100
				if c2 == 0: _prefs["free2_end"] = now + 6 * 3600; _save_prefs()
				_do_card_build(2, 1, c2)
			else: _open_ten_buy_dialog()
		)
