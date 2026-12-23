extends RefCounted
# Stage 8B: Renders UICardTabs Tab 3「核心」(Ship Soul Core Synthesis) & Tab 4「出售」(Batch Card Sell)
# directly inside original_a7d_roster_detail_stage91a7d.gd's native _list container!

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")
const RewardCat = preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")

static func core_need_qty(color: String) -> int:
	return int({"white": 5, "green": 5, "blue": 10, "purple": 20, "orange": 30}.get(color, 30))

static func card_sell_price(color: String, lv: int) -> int:
	var base: int = int({"white": 200, "green": 500, "blue": 1200, "purple": 3000, "orange": 8000}.get(color, 1000))
	return base + maxi(0, lv - 1) * 100

# 由魂魄核心 ID (65xxxxxx) 映射到对应舰娘卡 ID (15xxxxxx / 14xxxxxx / 13xxxxxx / 12xxxxxx)
static func resolve_core_target_card(chip_id: int, rcat: RefCounted, cat: RefCounted) -> int:
	var info: Dictionary = rcat.call("lookup_i", chip_id) if rcat != null else {}
	var icon_s: String = str(info.get("icon", "")).get_file().get_basename()
	if icon_s.is_valid_int():
		var cand: int = int(icon_s)
		if not (cat.call("config", "Cards", cand) as Dictionary).is_empty(): return cand
	var tail: int = chip_id - 600000000
	for prefix in [100000000, 150000000]:
		var cid: int = prefix + (tail if prefix == 100000000 else (chip_id % 10000000))
		if not (cat.call("config", "Cards", cid) as Dictionary).is_empty(): return cid
	return 0

static func render_core_tab(host: Control, list_box: Control, count_lb: Label, account: RefCounted, on_refresh: Callable) -> void:
	for ch in list_box.get_children(): list_box.remove_child(ch); ch.queue_free()
	var old_bar: Node = host.get_node_or_null("S8SellFooterBar")
	if old_bar != null: old_bar.queue_free()

	var rcat: RefCounted = RewardCat.new(); rcat.call("load_catalog_i")
	var cat: RefCounted = Catalog.new()
	var chips: Dictionary = account.call("account_view").get("state", {}).get("resources", {}).get("chips", {})
	var keys: Array = []
	for k in chips.keys():
		if int(chips[k]) > 0 and str(k).is_valid_int(): keys.append(int(k))
	keys.sort()

	if count_lb != null: count_lb.text = "核心种类: %d" % keys.size()
	if keys.is_empty():
		SubPanels.make_lb(list_box, "当前暂无舰娘核心，可通过通关副本或 GM 发货台获取！", Vector2(20, 180), Vector2(600, 60), 22, "FFD15F", true)
		return

	var bg1: Texture2D = CCL.tex("UICellBack/cellBack_Style1_nor.png")
	var star_t: Texture2D = CCL.tex("UIPlay/CardList/star-nor.png")
	var soul_t: Texture2D = CCL.tex("UIPlay/item-soul.png")

	for cid in keys:
		var own_q: int = int(chips[str(cid)])
		var info: Dictionary = rcat.call("lookup_i", cid)
		var target_card_id: int = resolve_core_target_card(cid, rcat, cat)
		var ccfg: Dictionary = cat.call("config", "Cards", target_card_id) if target_card_id > 0 else {}
		var col: String = str(info.get("color", ccfg.get("color", "orange")))
		var need_q: int = core_need_qty(col)
		var can_synth: bool = (target_card_id > 0 and own_q >= need_q)

		var row := Control.new(); row.custom_minimum_size = Vector2(640, 128); row.size = Vector2(640, 128); row.mouse_filter = Control.MOUSE_FILTER_PASS; list_box.add_child(row)
		if bg1 != null:
			var cb := TextureRect.new(); cb.texture = bg1; cb.position = Vector2((640.0 - bg1.get_width()) * 0.5, 0); cb.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(cb)

		# 左侧头像 + 原版魂魄六角标 item-soul.png
		var ic_box := Control.new(); ic_box.position = Vector2(38, 12); ic_box.size = Vector2(102, 102); ic_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(ic_box)
		var bk := TextureRect.new(); bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.texture = CCL.tex("UIPlay/110x110card.png"); bk.size = ic_box.size; ic_box.add_child(bk)
		var gd: Texture2D = CCL.tex("UIPlay/bj-%s.png" % col)
		if gd != null: var s1 := TextureRect.new(); s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s1.texture = gd; s1.position = Vector2(3, 3); s1.size = Vector2(96, 96); ic_box.add_child(s1)
		var hd_rel: String = str(info.get("icon", "")).trim_prefix("Res/")
		var hd: Texture2D = CCL.tex(hd_rel)
		if hd != null: var s2 := TextureRect.new(); s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; s2.texture = hd; s2.position = Vector2(6, 6); s2.size = Vector2(90, 90); ic_box.add_child(s2)
		if soul_t != null: var ss := TextureRect.new(); ss.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ss.texture = soul_t; ss.position = Vector2(4, 4); ss.size = Vector2(94, 94); ic_box.add_child(ss)
		var fr: Texture2D = CCL.tex("UIIcon/iconKuang/prop-%s.png" % col)
		if fr != null: var s3 := TextureRect.new(); s3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s3.texture = fr; s3.size = ic_box.size; ic_box.add_child(s3)

		var disp_nm: String = str(info.get("name", "核心 %d" % cid))
		SubPanels.make_lb(row, disp_nm, Vector2(154, 14), Vector2(240, 30), 23, SubPanels.color_hex(col))
		if star_t != null:
			for si in range(mini(5, int(ccfg.get("c_star", 4)))):
				var s := TextureRect.new(); s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s.texture = star_t; s.position = Vector2(400 + si * 22, 18); s.size = Vector2(20, 20); row.add_child(s)

		SubPanels.make_lb(row, "核心进度：%d / %d" % [own_q, need_q], Vector2(154, 56), Vector2(240, 28), 21, "6DFF66" if can_synth else "FFD15F")
		var ship_nm: String = str(ccfg.get("name", "未知舰娘"))
		SubPanels.make_lb(row, "可合成：%s" % ship_nm, Vector2(154, 86), Vector2(260, 26), 19, "F0FFFC")

		var sbtn := Dialogs._make_btn(row, "idSynthBtn", "合 成", Vector2(476, 62), Vector2(118, 42),
			"UIPlay/btn-3-nor.png", "UIPlay/btn-3-sel.png", "UIPlay/btn-3-dis.png", "UIFont/25haohan.fnt", 22, func():
			var res: Dictionary = account.call("s8_synth_core", cid, need_q, target_card_id)
			if res.get("published", false):
				Dialogs.show_brocast(host.get_tree().current_scene, "合成成功！获得新舰娘【%s】" % ship_nm, "green")
				if on_refresh.is_valid(): on_refresh.call()
			else:
				var rsn: String = str(res.get("reason", ""))
				Dialogs.show_brocast(host.get_tree().current_scene, "船坞已满，请先用GM台扩容！" if rsn == "S8_CARD_DOCK_FULL" else ("合成失败: " + rsn), "red")
		)
		sbtn.disabled = not can_synth

static func render_sell_tab(host: Control, list_box: Control, count_lb: Label, account: RefCounted, sell_draft: Array, on_refresh: Callable) -> void:
	for ch in list_box.get_children(): list_box.remove_child(ch); ch.queue_free()
	var old_bar: Node = host.get_node_or_null("S8SellFooterBar")
	if old_bar != null: old_bar.queue_free()

	var cat: RefCounted = Catalog.new()
	var st: Dictionary = account.call("account_view").get("state", {})
	var used_set: Dictionary = {}
	for f in st.get("forms", []):
		for sl in f.get("m_slots", []): used_set[int(sl.get("m_card_inst_id", 0))] = true

	var sellable: Array[Dictionary] = []
	for c in st.get("cards", []):
		var iid: int = int(c["m_card_inst_id"])
		if used_set.has(iid) or bool(c.get("m_protected", false)) or not (c.get("m_slots", []) as Array).is_empty(): continue
		var cfg: Dictionary = cat.call("config", "Cards", int(c["m_card_id"]))
		var price: int = card_sell_price(str(cfg.get("color", "white")), int(c.get("m_level", 1)))
		sellable.append({"iid": iid, "raw": c, "cfg": cfg, "price": price})

	if count_lb != null: count_lb.text = "可出售: %d" % sellable.size()
	var bg1: Texture2D = CCL.tex("UICellBack/cellBack_Style1_nor.png")
	var ck_k: Texture2D = CCL.tex("UIPlay/CardList/check-k.png")
	var ck_v: Texture2D = CCL.tex("UIPlay/CardList/check.png")
	var star_t: Texture2D = CCL.tex("UIPlay/CardList/star-nor.png")

	if sellable.is_empty():
		SubPanels.make_lb(list_box, "没有可出售舰娘（已上阵、已保护或穿着装备的舰娘不可出售）", Vector2(20, 180), Vector2(600, 60), 21, "FFD15F", true)
	else:
		for it in sellable:
			var iid: int = int(it["iid"]); var cfg: Dictionary = it["cfg"]
			var is_sel: bool = sell_draft.has(iid)
			var row := Control.new(); row.custom_minimum_size = Vector2(640, 128); row.size = Vector2(640, 128); row.mouse_filter = Control.MOUSE_FILTER_PASS; list_box.add_child(row)
			if bg1 != null:
				var cb := TextureRect.new(); cb.texture = bg1; cb.position = Vector2((640.0 - bg1.get_width()) * 0.5, 0); cb.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(cb)
			SubPanels.draw_card(row, Vector2(38, 12), 102.0, cfg, true)
			SubPanels.make_lb(row, str(int(it["raw"].get("m_level", 1))), Vector2(44, 92), Vector2(46, 22), 18, "FFFFFF", false, false, "UIFont/zhujiemiantili20haowei.fnt")
			SubPanels.make_lb(row, str(cfg.get("name", "")), Vector2(154, 14), Vector2(220, 30), 24, SubPanels.color_hex(str(cfg.get("color", "white"))))
			if star_t != null:
				for si in range(mini(5, int(cfg.get("c_star", 0)))):
					var s := TextureRect.new(); s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s.texture = star_t; s.position = Vector2(390 + si * 22, 18); s.size = Vector2(20, 20); row.add_child(s)
			SubPanels.make_lb(row, "出售可得资源：%d" % int(it["price"]), Vector2(154, 62), Vector2(280, 28), 21, "FFD15F")
			if ck_k != null:
				var ck := TextureRect.new(); ck.texture = ck_k; ck.position = Vector2(532, 56); ck.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(ck)
				if is_sel and ck_v != null:
					var cv := TextureRect.new(); cv.texture = ck_v; cv.position = Vector2(4, 4); ck.add_child(cv)
			var tap := Button.new(); tap.flat = true; tap.size = row.size; tap.focus_mode = Control.FOCUS_NONE; tap.mouse_filter = Control.MOUSE_FILTER_PASS
			tap.pressed.connect(func():
				if sell_draft.has(iid): sell_draft.erase(iid)
				else: sell_draft.append(iid)
				if on_refresh.is_valid(): on_refresh.call()
			)
			row.add_child(tap)

	# 底部出售操作条
	var total_m: int = 0
	for it in sellable:
		if sell_draft.has(int(it["iid"])): total_m += int(it["price"])
	var bar := Control.new(); bar.name = "S8SellFooterBar"; bar.position = Vector2(20, 962); bar.size = Vector2(600, 84); bar.z_index = 40; host.add_child(bar)
	var bbg := ColorRect.new(); bbg.color = Color(0.05, 0.14, 0.22, 0.94); bbg.size = bar.size; bar.add_child(bbg)
	SubPanels.make_lb(bar, "已选舰娘：%d 艘" % sell_draft.size(), Vector2(20, 8), Vector2(260, 30), 22, "FFFFFF")
	SubPanels.make_lb(bar, "可得资源：%d" % total_m, Vector2(20, 42), Vector2(280, 30), 22, "FFD15F")
	var s_btn := Dialogs._make_btn(bar, "idDoSellCards", "出 售", Vector2(416, 12), Vector2(166, 60),
		"UIPlay/btn-1-nor.png", "UIPlay/btn-1-sel.png", "UIPlay/btn-1-dis.png", "UIFont/30haohan.fnt", 26, func():
		Dialogs.show_comfirm(host.get_tree().current_scene, "#FFFFFF确定出售选中的 #00FF00%d 艘#FFFFFF 舰娘，换取 #FFD15F%d 资源#FFFFFF 吗？" % [sell_draft.size(), total_m], func():
			var res: Dictionary = account.call("s8_sell_cards", sell_draft, total_m)
			if res.get("published", false):
				sell_draft.clear()
				Dialogs.show_brocast(host.get_tree().current_scene, "出售成功！资源 +%d" % total_m, "green")
				if on_refresh.is_valid(): on_refresh.call()
			else:
				Dialogs.show_brocast(host.get_tree().current_scene, "出售失败: %s" % str(res.get("reason", "")), "red")
		, Callable(), 500, "确 定", "取 消", "提 示")
	)
	s_btn.disabled = sell_draft.is_empty()
