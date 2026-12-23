extends Control
# Stage 9U: 100% Source-Aligned ServerNotice (母港「公告」-> 本服公告 / UIServerNotice.xml)
# Exposes Mother Port top HUD (UIHeadInfo) and bottom nav bar, exact 640x822 window!

signal close_requested

const CCL = preload("res://scripts/original_brain/original_ccl_runtime.gd")
const Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")
const SubPanels = preload("res://scripts/original_brain/mainline_repair_subpanels_stage7c.gd")

var _v_scroll: ScrollContainer = null
var _drag_on: bool = false
var _drag_y: float = 0.0
var _drag_dist: float = 0.0

func configure(_account: RefCounted = null) -> bool:
	name = "NativePage_ServerNotice_9U"
	position = Vector2.ZERO; size = Vector2(640, 1055); z_index = 120
	mouse_filter = Control.MOUSE_FILTER_PASS
	_render()
	return true

func _render() -> void:
	for ch in get_children(): ch.queue_free()
	_v_scroll = null

	# 严格按 UIServerNotice.xml: Pos LeftBottom(0, 83), Content(640, 100%-316=822) -> y=233..1055 (完美露母港顶栏与底栏!)
	var win := Control.new(); win.position = Vector2(0, 233); win.size = Vector2(640, 822); win.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(win)

	var mid_t: Texture2D = CCL.tex("UIPlay/beijing-mid.png")
	if mid_t != null:
		var np := NinePatchRect.new(); np.texture = mid_t; np.size = win.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: np.set_patch_margin(s, 40)
		win.add_child(np)

	var zs_t: Texture2D = CCL.tex("UIDec/zs_diaojia.png")
	if zs_t != null:
		var zsp := TextureRect.new(); zsp.texture = zs_t; zsp.position = Vector2((640.0 - zs_t.get_width()) * 0.5, -12)
		zsp.z_index = 15; zsp.mouse_filter = Control.MOUSE_FILTER_IGNORE; win.add_child(zsp)

	var bt_t: Texture2D = CCL.tex("UIPlay/beijing-title.png")
	if bt_t != null:
		var bsp := TextureRect.new(); bsp.texture = bt_t; bsp.position = Vector2((640.0 - bt_t.get_width()) * 0.5, -59)
		bsp.z_index = 12; win.add_child(bsp)

	var tl: Label = SubPanels.make_lb(win, "本服公告", Vector2(129, -56), Vector2(382, 54), 30, "FFFFFF", true, false, "UIFont/30haohan.fnt")
	tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; tl.z_index = 14

	Dialogs._make_btn(win, "idNoticeBack", "", Vector2(18, -62), Vector2(65, 72), "UIPlay/btn-back.png", "UIPlay/btn-back.png", "UIPlay/btn-back.png", "", 20, func(): close_requested.emit()).z_index = 18

	# 内部 k-scale.png (Content 100%-40 = 600x782, Center 0,-5 -> pos 20,25)
	var ks := Control.new(); ks.position = Vector2(20, 26); ks.size = Vector2(600, 774); win.add_child(ks)
	var ks_t: Texture2D = CCL.tex("UIPlay/k-scale.png")
	if ks_t != null:
		var npk := NinePatchRect.new(); npk.texture = ks_t; npk.size = ks.size
		for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: npk.set_patch_margin(s, 20)
		ks.add_child(npk)

	var sc := ScrollContainer.new(); sc.position = Vector2(22, 24); sc.size = Vector2(556, 726); sc.clip_contents = true
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	ks.add_child(sc); _v_scroll = sc

	var rl := RichTextLabel.new(); rl.bbcode_enabled = true; rl.fit_content = true; rl.scroll_active = false
	rl.custom_minimum_size = Vector2(544, 0); rl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tf: Font = CCL.ttf()
	if tf != null: rl.add_theme_font_override("normal_font", tf)
	rl.add_theme_font_size_override("normal_font_size", 22)
	rl.add_theme_constant_override("line_separation", 12)
	rl.text = """[center][color=#FFD15F]· 涅槃重逢通告 ·[/color][/center]

[color=#F0FFFC]　　看到这则公告，说明您依然热爱并守护着《舰娘出击》！当年那句「祝大家在今后的日子里开心快乐！后会有期！」，如今终于在离线单机复刻版《舰娘 · 涅槃》中如约重逢。[/color]

[color=#FFD15F]【本服已全线贯通系统】[/color]
[color=#FECD93]1. 剧情出击 & 3星多场扫荡 & 舰娘编队 / 船坞建造 / 维修船坞
2. 底栏「战斗」8 大玩法全开：
   · 复兴之冀望（维修补给本）
   · 极限演武（演习排名 + VS 阵型对决 + 20品声望商店）
   · 豪夺之野望（六角星 6 助手轮盘 + 掠夺 + 5/5 合成船宝宝）
   · 幻海秘境（蓝海试炼补给舰 / 资源争夺海量资源）
   · 约束之考验（炮华轮舞 / 绯炎之海装备零件本）
   · 深海灾厄（世界地图讨伐）
   · 绝海之救赎（周轮换 7 大 Boss + 6 天敌情预测 + 8 国选船）
   · 雄途之远征（4 大海域远征 + 海面拦截 + 43品功勋商店）
3. 公会全系：成员/膜拜/切磋/管理/团队副本/战利品分配/全服榜
4. 母港功能全系：分解台 & 再造工厂 / 背包 / 任务 / 奖励 / 好友 / 图鉴 / 攻略[/color]

[color=#6DFF66]【提督专属福利兑换码】[/color]
[color=#FFFFFF]　　前往「功能 → 攻略 → 兑换码」输入 [color=#FFD15F]JNNIRVANA[/color] 或 [color=#FFD15F]VIP666[/color]，可免费领取钻石 +200 与资源 +50000！[/color]

[center][color=#9BE651]碧海蓝天，铁血舰魂，提督大人欢迎归港！[/color][/center]"""
	sc.add_child(rl)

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
