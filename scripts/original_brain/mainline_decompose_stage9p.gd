extends Control
# Stage 9P: 100% Source-Aligned SoulPiece (分解台) + SoulShop (再造工厂)
# Matches UISoulPiece.xml/.lua + UISoulShop.xml/.lua + Decompose.lua + Help["bingjie"]!

signal close_requested

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const RewardCat = preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")
const SAVE_PATH: String = "user://jn_stage9p_decompose_v1.json"

const ITEM_SOULPIECE: int = 7002
const ITEM_ANCHOR: int = 502000002

var _account: RefCounted = null
var _cat: RefCounted = null
var _rcat: RefCounted = null
var _cfg: Dictionary = {}
var _st: Dictionary = {}
var _view: String = "DECOMPOSE" # "DECOMPOSE" (分解台) | "SHOP" (再造工厂)
var _sel_iids: Array[int] = []  # 最多 3 张待分解舰娘 inst_id
var _ui_root: Control = null
var _sub_modal: Control = null
var _cd_lbl: Label = null
var _v_scroll: ScrollContainer = null
var _drag_on: bool = false
var _drag_y: float = 0.0
var _drag_dist: float = 0.0

func configure(account: RefCounted) -> bool:
	if account == null: return false
	_account = account
	_cat = Catalog.new()
	_rcat = RewardCat.new(); _rcat.call("load_catalog_i")
	var cp: String = "res://legacy_ui/original_brain/DecomposeConfig.json"
	if FileAccess.file_exists(cp):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(cp))
		if parsed is Dictionary: _cfg = parsed
	_load_state()
	name = "NativePage_Decompose_9P"
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 260
	mouse_filter = Control.MOUSE_FILTER_STOP
	_render()
	return true

func _load_state() -> void:
	var today: String = Time.get_date_string_from_system()
	if FileAccess.file_exists(SAVE_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if d is Dictionary:
			_st = d
			if str(_st.get("day", "")) != today:
				_st["day"] = today; _st["free_ref"] = 3; _st["buy_ref"] = 20; _save_state()
			if not _st.has("soul"): _st["soul"] = 600
			if not _st.has("decomposed_iids"): _st["decomposed_iids"] = []
			if not _st.has("goods") or (_st["goods"] as Array).is_empty(): _roll_shop_goods()
			return
	_st = {"day": today, "soul": 600, "free_ref": 3, "buy_ref": 20, "decomposed_iids": [], "goods": []}
	_roll_shop_goods()
	_save_state()

func _save_state() -> void:
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(_st)); f.close()

func _roll_shop_goods() -> void:
	var pool: Array = [
		{"id": 651101001, "qty": 2, "price": 120, "ptype": 2, "name": "[战]胡德号核心",   "desc": "集齐核心可合成强力橙色战列舰胡德号"},
		{"id": 651102003, "qty": 2, "price": 120, "ptype": 2, "name": "[战]镇远号核心",   "desc": "集齐核心可合成强力橙色战列舰镇远号"},
		{"id": 655101001, "qty": 2, "price": 150, "ptype": 2, "name": "[航]赤城号核心",   "desc": "集齐核心可合成强力橙色航空母舰赤城号"},
		{"id": 656502004, "qty": 2, "price": 120, "ptype": 2, "name": "[巡]中山号核心",   "desc": "集齐核心可合成强力橙色巡洋舰中山号"},
		{"id": 7013,      "qty": 1, "price": 200, "ptype": 2, "name": "高级开发券",       "desc": "在建造界面使用，必得高阶舰娘或装备"},
		{"id": 7012,      "qty": 2, "price": 80,  "ptype": 2, "name": "中级开发券",       "desc": "在建造界面使用，获取优秀舰娘与装备"},
		{"id": 501000001, "qty": 5, "price": 50000, "ptype": 1, "name": "加速维修装置",   "desc": "立即修复受损舰娘，免除漫长维修等待"},
		{"id": 6048,      "qty": 2, "price": 60,  "ptype": 2, "name": "演习券",           "desc": "极限演武次数不足时用于额外挑战对手"},
		{"id": 441000001, "qty": 2, "price": 100, "ptype": 2, "name": "高阶装备研制零件", "desc": "高阶紫色装备合成必备研制材料"},
	]
	pool.shuffle()
	var out: Array = []
	for i in range(mini(6, pool.size())):
		var g: Dictionary = (pool[i] as Dictionary).duplicate(true)
		g["gid"] = i + 1; g["bought"] = false
		out.append(g)
	_st["goods"] = out

func _process(_dt: float) -> void:
	if _view == "SHOP" and is_instance_valid(_cd_lbl):
		var rem: int = 7200 - (int(Time.get_unix_time_from_system()) % 7200)
		_cd_lbl.text = "距离下次刷新物品时间：%02d:%02d:%02d" % [rem / 3600, (rem % 3600) / 60, rem % 60]

func _protected_iids() -> Dictionary:
	var prot: Dictionary = {}
	var st: Dictionary = _account.call("account_view").get("state", {})
	for f in st.get("forms", []):
		for sl in f.get("m_slots", []):
			var iid: int = int(sl.get("m_card_inst_id", 0))
			if iid > 0: prot[iid] = true
	for dead in _st.get("decomposed_iids", []): prot[int(dead)] = true
	return prot

func _eligible_cards() -> Array:
	var prot: Dictionary = _protected_iids()
	var out: Array = []
	for c in _account.call("account_view").get("state", {}).get("cards", []):
		var iid: int = int(c.get("m_card_inst_id", 0))
		if iid > 0 and not prot.has(iid): out.append(c)
	return out

func _decompose_yield(cid: int) -> Dictionary:
	var by_c: Dictionary = _cfg.get("by_card", {})
	if by_c.has(str(cid)): return by_c[str(cid)]
	var base: int = cid - ((cid % 1000) / 100) * 100 - ((cid % 100) / 10) * 10
	if by_c.has(str(base)): return by_c[str(base)]
	var cc: Dictionary = _cat.call("config", "Cards", cid) if _cat != null else {}
	var col: String = str(cc.get("color", "blue"))
	var soul_n: int = 80 if col == "orange" else (30 if col == "purple" else (15 if col == "blue" else 5))
	var cost_m: int = 2000 if col == "orange" else (1000 if col == "purple" else 500)
	return {"money": cost_m, "items": [{"id": ITEM_SOULPIECE, "num": soul_n}, {"id": ITEM_ANCHOR, "num": soul_n * 20}]}

func _calc_selected_summary() -> Dictionary:
	var cards_by_iid: Dictionary = {}
	for c in _account.call("account_view").get("state", {}).get("cards", []):
		cards_by_iid[int(c.get("m_card_inst_id", 0))] = c
	var total_cost: int = 0
	var agg: Dictionary = {}
	for iid in _sel_iids:
		if not cards_by_iid.has(iid): continue
		var y: Dictionary = _decompose_yield(int(cards_by_iid[iid].get("m_card_id", 0)))
		total_cost += int(y.get("money", 500))
		for it in y.get("items", []):
			var k: int = int(it["id"])
			agg[k] = int(agg.get(k, 0)) + int(it["num"])
	var prizes: Array = []
	for k in agg.keys(): prizes.append({"id": int(k), "num": int(agg[k])})
	return {"cost": total_cost, "prizes": prizes}

func _close_sub() -> void:
	if is_instance_valid(_sub_modal): remove_child(_sub_modal); _sub_modal.queue_free(); _sub_modal = null
	_v_scroll = null

func _render() -> void:
	_close_sub()
	if is_instance_valid(_ui_root): remove_child(_ui_root); _ui_root.queue_free()
	var root := Control.new(); root.size = Vector2(640, 1055); root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root); _ui_root = root
	if _view == "DECOMPOSE": _render_decompose_table(root)
	else: _render_soul_shop(root)

# === 屏 1: 原版分解台 UISoulPiece.xml ===
func _render_decompose_table(root: Control) -> void:
	var base_di: Texture2D = CCL.tex("UIPlay/DeskTop/otherDi.jpg")
	if base_di != null:
		var bdi := TextureRect.new(); bdi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bdi.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bdi.texture = base_di; bdi.size = root.size; root.add_child(bdi)
	var bg_t: Texture2D = CCL.tex("UIPlay/fenjie/fenjieditu.png")
	if bg_t != null:
		var bg := TextureRect.new(); bg.texture = bg_t
		bg.position = Vector2((640.0 - float(bg_t.get_width())) * 0.5, 185.5)
		root.add_child(bg)

	# 顶栏 UIFullWinBackBase + 标题「分  解」+ 右上「帮助」
	var up_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_up.png")
	if up_t != null: var ups := TextureRect.new(); ups.texture = up_t; root.add_child(ups)
	var tb_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_titile_bk.png")
	if tb_t != null:
		var tb := TextureRect.new(); tb.texture = tb_t; tb.position = Vector2((640.0 - tb_t.get_width()) * 0.5, 4); root.add_child(tb)
		var tl: Label = SubPanels.make_lb(tb, "分  解", Vector2(0, 6), tb.size, 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
		tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var fm_l: Texture2D = CCL.tex("UIPlay/FormMain/FM_Left.png")
	if fm_l != null: var fl := TextureRect.new(); fl.texture = fm_l; fl.z_index = 12; root.add_child(fl)
	var ch_t: Texture2D = CCL.tex("UIPlay/FormMain/FormMain_chilun.png")
	if ch_t != null: var cr := TextureRect.new(); cr.texture = ch_t; cr.position = Vector2(640.0 - ch_t.get_width(), 0); cr.z_index = 12; root.add_child(cr)
	Dialogs._make_btn(root, "idBack", "", Vector2(18, 6), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, func(): close_requested.emit()).z_index = 16
	Dialogs._make_btn(root, "idHelp", "", Vector2(552, 8), Vector2(65, 72), "UIPlay/DeskTop/help-mid.png", "UIPlay/DeskTop/help-mid.png", "UIPlay/DeskTop/help-mid.png", "", 20, _open_help_dialog).z_index = 16

	# 顶部 3 个大卡槽 (idCard1..3, 108x166 半身立绘卡!)
	var cards_by_iid: Dictionary = {}
	for c in _account.call("account_view").get("state", {}).get("cards", []): cards_by_iid[int(c.get("m_card_inst_id", 0))] = c
	# 严格按 UISoulPiece.xml: 3 大卡槽精准嵌入 fenjieditu.png 顶部 3 个金属窗!
	var xs: Array[float] = [69.0, 253.0, 437.0]
	for si in range(3):
		var slot := Control.new(); slot.position = Vector2(xs[si], 256); slot.size = Vector2(142, 198); root.add_child(slot)
		if si < _sel_iids.size() and cards_by_iid.has(_sel_iids[si]):
			var cd: Dictionary = cards_by_iid[_sel_iids[si]]
			_draw_large_card(slot, int(cd.get("m_card_id", 0)), int(cd.get("m_level", 1)))
		else:
			var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/card_backg.png"); bk.size = slot.size; slot.add_child(bk)
			var add_t: Texture2D = CCL.tex("UIPlay/DeskTop/add.png")
			if add_t != null: var asp := TextureRect.new(); asp.texture = add_t; asp.position = (slot.size - add_t.get_size()) * 0.5; slot.add_child(asp)
		var tap := Button.new(); tap.flat = true; tap.focus_mode = Control.FOCUS_NONE; tap.size = slot.size; slot.add_child(tap)
		tap.pressed.connect(_open_pick_ships_modal)

	# 严格按 UISoulPiece.xml 坐标对齐贴吧原版图 (Row 4 #1)!
	Dialogs._make_btn(root, "idAutoSelect", "自动添加", Vector2((640.0 - 160.0) * 0.5, 468), Vector2(160, 56),
		"UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/25haohan.fnt", 25, _on_auto_select)

	Dialogs._make_btn(root, "idShop", "", Vector2(12, 558), Vector2(112, 103),
		"UIPlay/fenjie/btn_zaizaogongchang_nor.png", "UIPlay/fenjie/btn_zaizaogongchang_sel.png", "UIPlay/fenjie/btn_zaizaogongchang_nor.png", "", 20, func():
		_view = "SHOP"; _render()
	)
	var sum: Dictionary = _calc_selected_summary()
	var b_dec := Dialogs._make_btn(root, "idSoulPiece", "", Vector2(254.0, 562), Vector2(133, 133),
		"UIPlay/fenjie/btn_fenjie_nor.png", "UIPlay/fenjie/btn_fenjie_sel.png", "UIPlay/fenjie/btn_fenjie_dis.png", "", 22, _on_do_decompose)
	b_dec.disabled = _sel_iids.is_empty()
	if not _sel_iids.is_empty():
		SubPanels.make_lb(root, "消耗资源：%d" % int(sum["cost"]), Vector2(180, 700), Vector2(280, 26), 20, "FFD15F", true)

	# 底部 4 格产出预览 (UISoulPiece.xml Center -189/-63/+63/+189, y=-265 -> 稳坐「分解后可获得以下物品」下方!)
	var prizes: Array = sum.get("prizes", [])
	for pi in range(4):
		var px: float = 84.0 + pi * 126.0
		if pi < prizes.size():
			var pid: int = int(prizes[pi]["id"]); var pnum: int = int(prizes[pi]["num"])
			_draw_prize_icon(root, Vector2(px, 784), 94.0, pid, pnum)
			var pname: String = "稀土" if pid == ITEM_SOULPIECE else ("铁锚" if pid == ITEM_ANCHOR else "核心")
			SubPanels.make_lb(root, pname, Vector2(px - 10, 882), Vector2(114, 26), 20, "FFFBF0", true)
		else:
			var emp := TextureRect.new(); emp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; emp.texture = CCL.tex("UIPlay/110x110card.png")
			emp.position = Vector2(px, 784); emp.size = Vector2(94, 94); emp.modulate = Color(1, 1, 1, 0.35); root.add_child(emp)

	SubPanels.make_lb(root, "当前拥有稀土：%d" % int(_st.get("soul", 0)), Vector2(160, 966), Vector2(320, 30), 22, "FFD15F", true)

func _on_auto_select() -> void:
	var cands: Array = _eligible_cards()
	if cands.is_empty():
		Dialogs.show_brocast(get_tree().current_scene, "当前没有可分解的闲置舰娘！", "red"); return
	cands.sort_custom(func(a, b):
		var ca: Dictionary = _cat.call("config", "Cards", int(a.get("m_card_id", 0))) if _cat != null else {}
		var cb: Dictionary = _cat.call("config", "Cards", int(b.get("m_card_id", 0))) if _cat != null else {}
		var w_map: Dictionary = {"white": 1, "green": 2, "blue": 50, "purple": 150, "orange": 200}
		var sa: int = int(w_map.get(str(ca.get("color", "white")), 1)) * 100 + int(a.get("m_level", 1))
		var sb: int = int(w_map.get(str(cb.get("color", "white")), 1)) * 100 + int(b.get("m_level", 1))
		return sa < sb
	)
	_sel_iids.clear()
	for i in range(mini(3, cands.size())):
		_sel_iids.append(int(cands[i].get("m_card_inst_id", 0)))
	_render()

func _on_do_decompose() -> void:
	if _sel_iids.is_empty(): return
	var sum: Dictionary = _calc_selected_summary()
	var cost_m: int = int(sum["cost"])
	var my_m: int = int(_account.call("account_view").get("state", {}).get("resources", {}).get("m_money", 0))
	if my_m < cost_m:
		Dialogs.show_brocast(get_tree().current_scene, "资源不足，需要 %d 资源！" % cost_m, "red"); return
	Dialogs.show_comfirm(get_tree().current_scene, "#FFFFFF分解的舰姬将永久消失（消耗资源 %d），确定要分解吗？" % cost_m, func():
		var gain_items: Dictionary = {}; var gain_chips: Dictionary = {}; var soul_add: int = 0
		for pr in sum.get("prizes", []):
			var pid: int = int(pr["id"]); var pnum: int = int(pr["num"])
			if pid == ITEM_SOULPIECE: soul_add += pnum; gain_items[str(pid)] = pnum
			elif str(pid).length() == 9 and str(pid).begins_with("6"): gain_chips[str(pid)] = pnum
			else: gain_items[str(pid)] = pnum
		var pay: Dictionary = {"money_cost": cost_m}
		if not gain_items.is_empty(): pay["gain_items"] = gain_items
		if not gain_chips.is_empty(): pay["gain_chips"] = gain_chips
		var tr: Dictionary = _account.call("s9d_trade", pay)
		if not tr.get("published", false):
			Dialogs.show_brocast(get_tree().current_scene, "分解提交失败", "red"); return
		var dead_arr: Array = _st.get("decomposed_iids", [])
		for iid in _sel_iids:
			if not dead_arr.has(iid): dead_arr.append(iid)
		_st["decomposed_iids"] = dead_arr
		_st["soul"] = int(_st.get("soul", 0)) + soul_add
		_sel_iids.clear()
		_save_state(); _render()
		Dialogs.show_brocast(get_tree().current_scene, "分解成功！获得稀土 +%d 及拆解材料！" % soul_add, "green")
	, Callable(), 500, "分 解", "取 消", "提 示")

func _open_pick_ships_modal() -> void:
	_close_sub()
	var ov := Control.new(); ov.size = Vector2(640, 1055); ov.z_index = 140; ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov); _sub_modal = ov
	var dm := ColorRect.new(); dm.color = Color(0, 0, 0, 0.65); dm.size = ov.size; ov.add_child(dm)
	var box := Control.new(); box.position = Vector2(24, 150); box.size = Vector2(592, 740); ov.add_child(box)
	var kb := NinePatchRect.new(); kb.texture = CCL.tex("UIPlay/kb-scale.png"); kb.size = box.size
	for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: kb.set_patch_margin(s, 48)
	box.add_child(kb)
	SubPanels.make_lb(box, "选择待分解闲置舰娘（最多 3 艘）", Vector2(40, 18), Vector2(512, 34), 24, "FFD15F", true)
	Dialogs._make_btn(box, "idPkClose", "", Vector2(520, -22), Vector2(75, 77), "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "UIPlay/btn-closedlg.png", "", 20, _close_sub)

	var sc := ScrollContainer.new(); sc.position = Vector2(46, 72); sc.size = Vector2(500, 560); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	box.add_child(sc); _v_scroll = sc
	var grid := GridContainer.new(); grid.columns = 5; grid.add_theme_constant_override("h_separation", 8); grid.add_theme_constant_override("v_separation", 10); grid.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(grid)

	var tk_t: Texture2D = CCL.tex("UIPlay/SignIn/taken.png")
	for c in _eligible_cards():
		var iid: int = int(c.get("m_card_inst_id", 0)); var cid: int = int(c.get("m_card_id", 0))
		var cell := Control.new(); cell.custom_minimum_size = Vector2(92, 92); cell.size = Vector2(92, 92); cell.mouse_filter = Control.MOUSE_FILTER_PASS; grid.add_child(cell)
		_draw_small_card(cell, cid, int(c.get("m_level", 1)))
		if _sel_iids.has(iid) and tk_t != null:
			var tk := TextureRect.new(); tk.texture = tk_t; tk.position = Vector2(14, 14); tk.mouse_filter = Control.MOUSE_FILTER_IGNORE; cell.add_child(tk)
		var hit := Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE; hit.size = cell.size; hit.mouse_filter = Control.MOUSE_FILTER_PASS; cell.add_child(hit)
		hit.pressed.connect(func():
			if _drag_dist >= 8.0: return
			if _sel_iids.has(iid): _sel_iids.erase(iid)
			elif _sel_iids.size() < 3: _sel_iids.append(iid)
			else: Dialogs.show_brocast(get_tree().current_scene, "每次最多分解 3 艘舰娘！", "red"); return
			_open_pick_ships_modal()
		)
	Dialogs._make_btn(box, "idPkOk", "确 定", Vector2((592.0 - 174.0) * 0.5, 656), Vector2(174, 64), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, func():
		_close_sub(); _render()
	)

# === 屏 2: 原版再造工厂动态商店 UISoulShop.xml ===
func _render_soul_shop(root: Control) -> void:
	var bg_t: Texture2D = CCL.tex("UIPlay/DeskTop/otherDi.jpg")
	if bg_t != null: var bg := TextureRect.new(); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture = bg_t; bg.size = root.size; root.add_child(bg)

	var win := Control.new(); win.position = Vector2(0, 74); win.size = Vector2(640, 964); root.add_child(win)
	var mid_t: Texture2D = CCL.tex("UIPlay/beijing-mid.png")
	if mid_t != null:
		var np := NinePatchRect.new(); np.texture = mid_t; np.size = win.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 40)
		win.add_child(np)
	var zs_t: Texture2D = CCL.tex("UIDec/zs_diaojia.png")
	if zs_t != null: var zsp := TextureRect.new(); zsp.texture = zs_t; zsp.position = Vector2((640.0 - zs_t.get_width()) * 0.5, -12); zsp.z_index = 15; win.add_child(zsp)
	var bt_t: Texture2D = CCL.tex("UIPlay/beijing-title.png")
	if bt_t != null: var bsp := TextureRect.new(); bsp.texture = bt_t; bsp.position = Vector2((640.0 - bt_t.get_width()) * 0.5, -59); bsp.z_index = 12; win.add_child(bsp)
	var tl: Label = SubPanels.make_lb(win, "再造工厂", Vector2(129, -56), Vector2(382, 54), 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; tl.z_index = 14
	Dialogs._make_btn(win, "idSsBack", "", Vector2(18, -62), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, func():
		_view = "DECOMPOSE"; _render()
	).z_index = 18

	# 顶部信息条 di2.png: 可购买刷新次数 + 拥有稀土
	var top_b := Control.new(); top_b.position = Vector2(28, 20); top_b.size = Vector2(584, 52); win.add_child(top_b)
	var d2: Texture2D = CCL.tex("UIPlay/di2.png")
	if d2 != null:
		var npd := NinePatchRect.new(); npd.texture = d2; npd.size = top_b.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: npd.set_patch_margin(s, 14)
		top_b.add_child(npd)
	SubPanels.make_lb(top_b, "可购买刷新次数: %d" % int(_st.get("buy_ref", 20)), Vector2(16, 12), Vector2(260, 28), 22, "FFD15F")
	SubPanels.make_lb(top_b, "拥有稀土:", Vector2(336, 12), Vector2(110, 28), 22, "FFD15F")
	var sp_ic: Texture2D = CCL.tex("UIPlay/soulpiece.png")
	if sp_ic != null: var ssp := TextureRect.new(); ssp.texture = sp_ic; ssp.position = Vector2(448, 12); top_b.add_child(ssp)
	SubPanels.make_lb(top_b, str(int(_st.get("soul", 0))), Vector2(486, 12), Vector2(90, 28), 23, "F0FFFC")

	# 中部动态 6 品列表
	var sc := ScrollContainer.new(); sc.position = Vector2(10, 82); sc.size = Vector2(620, 748); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	win.add_child(sc); _v_scroll = sc
	var vb := VBoxContainer.new(); vb.custom_minimum_size = Vector2(620, 0); vb.add_theme_constant_override("separation", 6); vb.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(vb)

	var cbg: Texture2D = CCL.tex("UICellBack/cellBack_Style2_nor.png")
	var ex_t: Texture2D = CCL.tex("UIPlay/Decompose/exchanged.png")
	for g in _st.get("goods", []):
		var row := Control.new(); row.custom_minimum_size = Vector2(620, 126); row.size = Vector2(620, 126); row.mouse_filter = Control.MOUSE_FILTER_PASS; vb.add_child(row)
		if cbg != null: var bsp2 := TextureRect.new(); bsp2.texture = cbg; bsp2.position = Vector2((620.0 - cbg.get_width()) * 0.5, 0); bsp2.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(bsp2)
		_draw_prize_icon(row, Vector2(32, 16), 92.0, int(g["id"]), int(g["qty"]))
		SubPanels.make_lb(row, str(g["name"]), Vector2(142, 14), Vector2(300, 30), 23, "F0FFFC")
		SubPanels.make_lb(row, str(g["desc"]), Vector2(142, 48), Vector2(300, 32), 18, "FECD93")
		var pt_ic: Texture2D = CCL.tex("UIPlay/soulpiece.png" if int(g["ptype"]) == 2 else "UIPlay/prop-money.png")
		if pt_ic != null: var psp := TextureRect.new(); psp.texture = pt_ic; psp.position = Vector2(144, 86); row.add_child(psp)
		SubPanels.make_lb(row, str(int(g["price"])), Vector2(182, 86), Vector2(160, 28), 22, "FFFBF0")

		if bool(g.get("bought", false)):
			if ex_t != null: var esp := TextureRect.new(); esp.texture = ex_t; esp.position = Vector2(462, 34); row.add_child(esp)
			else: SubPanels.make_lb(row, "已兑换", Vector2(462, 46), Vector2(120, 34), 22, "6DFF66", true)
		else:
			var g_cap: Dictionary = g
			Dialogs._make_btn(row, "idEx_%d" % int(g["gid"]), "兑 换", Vector2(468, 42), Vector2(118, 44), "UIPlay/btn-2-nor.png", "UIPlay/btn-2-sel.png", "UIPlay/btn-2-dis.png", "UIFont/25haohan.fnt", 21, func():
				if _drag_dist >= 8.0: return
				_buy_soul_good(g_cap)
			)

	# 底部刷新栏 di2.png
	var bot_b := Control.new(); bot_b.position = Vector2(30, 842); bot_b.size = Vector2(580, 96); win.add_child(bot_b)
	if d2 != null:
		var npd2 := NinePatchRect.new(); npd2.texture = d2; npd2.size = bot_b.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: npd2.set_patch_margin(s, 14)
		bot_b.add_child(npd2)
	_cd_lbl = SubPanels.make_lb(bot_b, "距离下次刷新物品时间：02:00:00", Vector2(16, 14), Vector2(380, 28), 20, "FFD15F")
	SubPanels.make_lb(bot_b, "使用 20 钻石可手动刷新一次！（剩余免费 %d 次）" % int(_st.get("free_ref", 0)), Vector2(16, 52), Vector2(386, 28), 18, "6DFF66")
	Dialogs._make_btn(bot_b, "idRefreshSS", "刷 新", Vector2(400, 14), Vector2(164, 66), "UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 25, func():
		var free_n: int = int(_st.get("free_ref", 0))
		if free_n > 0:
			_st["free_ref"] = free_n - 1; _roll_shop_goods(); _save_state(); _render()
			Dialogs.show_brocast(get_tree().current_scene, "已使用免费刷新！", "green")
		else:
			if int(_st.get("buy_ref", 0)) <= 0: Dialogs.show_brocast(get_tree().current_scene, "今日刷新次数已耗尽", "red"); return
			var g_now: int = int(_account.call("account_view").get("state", {}).get("resources", {}).get("m_gold", 0))
			if g_now < 20: Dialogs.show_brocast(get_tree().current_scene, "钻石不足（需要20钻）", "red"); return
			_account.call("s9d_trade", {"gold_cost": 20})
			_st["buy_ref"] = int(_st.get("buy_ref", 0)) - 1; _roll_shop_goods(); _save_state(); _render()
			Dialogs.show_brocast(get_tree().current_scene, "刷新成功（消耗20钻石）！", "green")
	)

func _buy_soul_good(g: Dictionary) -> void:
	var pr: int = int(g["price"]); var pt: int = int(g["ptype"])
	if pt == 2 and int(_st.get("soul", 0)) < pr:
		Dialogs.show_brocast(get_tree().current_scene, "稀土不足，不能兑换！", "red"); return
	if pt == 1 and int(_account.call("account_view").get("state", {}).get("resources", {}).get("m_money", 0)) < pr:
		Dialogs.show_brocast(get_tree().current_scene, "资源不足！", "red"); return
	var cur_nm: String = "稀土" if pt == 2 else "资源"
	Dialogs.show_comfirm(get_tree().current_scene, "#FFFFFF兑换【%s】×%d 需要花费 #00FF00%d %s#FFFFFF，是否兑换？" % [str(g["name"]), int(g["qty"]), pr, cur_nm], func():
		var pay: Dictionary = {}
		if pt == 1: pay["money_cost"] = pr
		var s_id: String = str(int(g["id"]))
		if s_id.length() == 9 and s_id.begins_with("6"): pay["gain_chips"] = {s_id: int(g["qty"])}
		else: pay["gain_items"] = {s_id: int(g["qty"])}
		if not bool(_account.call("s9d_trade", pay).get("published", false)): return
		if pt == 2: _st["soul"] = maxi(0, int(_st.get("soul", 0)) - pr)
		for gg in _st.get("goods", []):
			if int(gg["gid"]) == int(g["gid"]): gg["bought"] = true; break
		_save_state(); _render()
		Dialogs.show_brocast(get_tree().current_scene, "兑换成功！获得【%s】×%d" % [str(g["name"]), int(g["qty"])], "green")
	, Callable(), 500, "确 定", "取 消", "再造工厂")

func _draw_large_card(box: Control, cid: int, lv: int) -> void:
	var cc: Dictionary = _cat.call("config", "Cards", cid) if _cat != null else {}
	var col: String = str(cc.get("color", "blue")); var ic: String = str(cc.get("c_icon", str(cid)))
	var p_i: int = int(cc.get("c_profession", int(str(cid).substr(2, 1)) if str(cid).length() >= 3 else 1))
	var bk_t: Texture2D = CCL.tex("UIQuality/card_backg_%s.png" % col)
	if bk_t != null: var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = bk_t; bk.size = box.size; box.add_child(bk)
	var it: Texture2D = CCL.tex("Cards/fight/%s_0.png" % ic)
	if it == null: it = CCL.tex("Cards/head/%s.png" % ic)
	if it != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; s2.texture = it; s2.position = Vector2(6, 7); s2.size = box.size - Vector2(12, 14); box.add_child(s2)
	var fr: Texture2D = CCL.tex("UIQuality/colorB-%s.png" % col)
	if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = box.size; box.add_child(s3)
	var pt: Texture2D = CCL.tex("UIIcon/Profession/%d.png" % clampi(p_i, 1, 8))
	if pt != null: var psp := TextureRect.new(); psp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; psp.texture = pt; psp.position = Vector2(5, 5); psp.size = Vector2(22, 22); box.add_child(psp)
	var _m_dig: int = (cid / 10) % 10
	if _m_dig >= 1:
		var _mt: Texture2D = CCL.tex("UIPlay/Marry/ring_small.png" if _m_dig >= 2 else "UIPlay/Marry/flower_small.png")
		if _mt != null:
			var _msp := TextureRect.new(); _msp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _msp.texture = _mt
			_msp.position = Vector2(box.size.x - 32.0, box.size.y - 34.0); _msp.size = Vector2(26, 26); _msp.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(_msp)
	var _dlv: Label = SubPanels.make_lb(box, "Lv.%d" % lv, Vector2(4, box.size.y - 30), Vector2(box.size.x - 8, 20), 17, "FFFBF0", true, false, "UIFont/zhujiemiantili20haowei.fnt")
	_dlv.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func _draw_small_card(box: Control, cid: int, lv: int) -> void:
	var cc: Dictionary = _cat.call("config", "Cards", cid) if _cat != null else {}
	var col: String = str(cc.get("color", "blue")); var ic: String = str(cc.get("c_icon", str(cid)))
	var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = box.size; box.add_child(bk)
	var gd: Texture2D = CCL.tex("UIPlay/bj-%s.png" % col)
	if gd != null: var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(3, 3); s1.size = box.size - Vector2(6, 6); box.add_child(s1)
	var it: Texture2D = CCL.tex("Cards/head/%s.png" % ic)
	if it != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = it; s2.position = Vector2(6, 6); s2.size = box.size - Vector2(12, 12); box.add_child(s2)
	var fr: Texture2D = CCL.tex("UIIcon/iconKuang/equie-%s.png" % col)
	if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = box.size; box.add_child(s3)
	SubPanels.make_lb(box, str(lv), Vector2(6, box.size.y - 24), Vector2(44, 22), 17, "FFFBF0", false, false, "UIFont/zhujiemiantili20haowei.fnt")

func _draw_prize_icon(parent: Node, pos: Vector2, sz: float, iid: int, qty: int) -> void:
	var box := Control.new(); box.position = pos; box.size = Vector2(sz, sz); box.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(box)
	var s: String = str(iid); var col: String = "purple"; var rel: String = ""
	if iid == ITEM_SOULPIECE: rel = "Items/MiniItems/7002.png" if CCL.tex("Items/MiniItems/7002.png") != null else "UIPlay/soulpiece.png"; col = "purple"
	elif s.length() == 9 and s.begins_with("6"):
		var cc: Dictionary = _cat.call("config", "Cards", int("1" + s.substr(1))) if _cat != null else {}
		rel = "Cards/head/%s.png" % str(cc.get("c_icon", "1" + s.substr(1))); col = "orange" if s[1] == "5" else "purple"
	else:
		var info: Dictionary = _rcat.call("lookup_i", iid) if _rcat != null else {}
		if not info.is_empty(): col = str(info.get("color", "blue")); rel = str(info.get("icon", "")).trim_prefix("Res/")
		else: rel = "Items/MiniItems/%d.png" % iid; col = "blue"
	var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = box.size; box.add_child(bk)
	var gd: Texture2D = CCL.tex("UIPlay/bj-%s.png" % col)
	if gd != null: var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(2, 2); s1.size = box.size - Vector2(4, 4); box.add_child(s1)
	var it: Texture2D = CCL.tex(rel)
	if it != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = it; s2.position = Vector2(6, 6); s2.size = box.size - Vector2(12, 12); box.add_child(s2)
	if s.length() == 9 and s.begins_with("6"):
		var sl: Texture2D = CCL.tex("UIPlay/item-soul.png")
		if sl != null: var ss := TextureRect.new(); ss.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ss.texture = sl; ss.size = box.size; box.add_child(ss)
	var fr: Texture2D = CCL.tex("UIIcon/iconKuang/prop-%s.png" % col)
	if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = box.size; box.add_child(s3)
	if qty > 0:
		SubPanels.make_lb(box, "x%d" % qty, Vector2(0, sz - 22), Vector2(sz - 4, 20), 16, "FFFFFF", false, true, "UIFont/zhujiemiantili20haowei.fnt")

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
		dv.get_parent().add_child(sc); dv.visible = false; _v_scroll = sc
		var rl := RichTextLabel.new(); rl.bbcode_enabled = true; rl.fit_content = true; rl.scroll_active = false
		rl.custom_minimum_size = Vector2(dv.size.x - 16, 0)
		var tf: Font = CCL.ttf()
		if tf != null: rl.add_theme_font_override("normal_font", tf)
		rl.add_theme_font_size_override("normal_font_size", 24); rl.add_theme_constant_override("line_separation", 10)
		rl.text = _convert_help_rich(str(_cfg.get("help", "")))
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
			if ci >= 0 and ci + 9 <= tag.length(): out += "[color=#" + tag.substr(ci + 3, 6) + "]"; stack.push_back(true)
			else: stack.push_back(false)
			i = end_i + 1
		else: out += s[i]; i += 1
	while not stack.is_empty():
		if stack.pop_back(): out += "[/color]"
	return out.strip_edges()

func _input(ev: InputEvent) -> void:
	if not is_visible_in_tree() or not is_instance_valid(_v_scroll): return
	var bar: ScrollBar = _v_scroll.get_v_scroll_bar()
	var hi: int = maxi(0, int(floor(bar.max_value - bar.page)))
	if hi <= 0: return
	var cur: Vector2 = get_global_mouse_position()
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed and _v_scroll.get_global_rect().has_point(cur):
			_v_scroll.scroll_vertical = clampi(_v_scroll.scroll_vertical - 96, 0, hi); get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed and _v_scroll.get_global_rect().has_point(cur):
			_v_scroll.scroll_vertical = clampi(_v_scroll.scroll_vertical + 96, 0, hi); get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and _v_scroll.get_global_rect().has_point(cur): _drag_on = true; _drag_y = cur.y; _drag_dist = 0.0
			elif not mb.pressed: _drag_on = false
	elif ev is InputEventMouseMotion and _drag_on:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): _drag_on = false; return
		var dy: float = cur.y - _drag_y; _drag_y = cur.y; _drag_dist += absf(dy)
		if _drag_dist >= 6.0: _v_scroll.scroll_vertical = clampi(_v_scroll.scroll_vertical - int(round(dy)), 0, hi); get_viewport().set_input_as_handled()
