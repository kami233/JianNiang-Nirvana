extends Control
const HEADINFO_SOURCE_BINDINGS_SCRIPT = preload("res://scripts/headinfo_source_bindings.gd")

const TIMELINE_RUNTIME_SCRIPT = preload("res://scripts/legacy_timeline_runtime.gd")
const R010A6_SIGNIN_RUNTIME = preload("res://scripts/signin_a6_runtime.gd")

const CANVAS_W: float = 640.0
const CANVAS_H: float = 1138.0
const COCOS_LAYOUT_COMPAT = preload("res://scripts/cocos_layout_compat.gd")

var blueprint: Dictionary = {}
var button_nodes: Dictionary = {}
var sprite_nodes: Dictionary = {}
var selected_id: String = "idShouYe"
var _bottom_nav_hidden_flag: bool = false
var _global_chat_9v: Control = null
var status_label: Label
var pulse_tween: Tween
var transparent_hitbox_texture: ImageTexture
var quick_buttons: Dictionary = {}
var func_buttons: Dictionary = {}
var func_menu_panel: Control
var func_menu_open: bool = false
var profile_popup: Control
var hud_values: Dictionary = {}
var headinfo_source_bindings: Control
var native_page_layer: Control
var _g01_owner: Control # Only instantiated under explicit GM fence.
var _mainline_r1_owner: Control # Read-only verified local values, explicit assembly preview only.
var _a11o1bb_shell_owner: Control
var _a11o1bb_shell_snapshot: Array[Dictionary] = []
var _a11o2ba_formmain_owner: Control
var _a11o2ba_formmain_snapshot: Array[Dictionary]=[]
# Explicit in-memory fixture only; never persisted or treated as live player.
var _a11i_fixture_level: int = -1
var _a11i_last_entry: Dictionary = {}
var native_20_font
var native_30_font
var native_35_font
var native_time_font
var legacy_playerinfo_manifest: Dictionary = {}
var native_clock_runtime: Control

func _ready() -> void:
    if OS.get_environment("JN_O10DBA_ENTRY")=="1":
        _dba_entry=preload("res://scripts/original_brain/original_pilot_entry_stage90dba.gd").new()
        add_child(_dba_entry)
        return
    blueprint = _load_json("res://legacy_ui/main_shell_blueprint.json")
    _build_shell()
    _build_top_hud()
    _mount_original_headinfo_source_bindings()
    if OS.get_environment("JN_MAINLINE_R1_EXPLICIT")=="1":
        _mainline_r1_owner=preload("res://scripts/original_brain/original_mainline_recovery_r1.gd").new()
        add_child(_mainline_r1_owner)
        _mainline_r1_owner.call("mount_mainline_r1",self)
    _arrange_original_shortcut_row()
    _build_quick_hardware_row()
    _ensure_a11o1a_entry()
    _build_function_console()
    _select_button("idShouYe")
    call_deferred("_mount_stage9v_global_chat")
    if OS.get_environment("JN_MAINLINE_R4_GM") == "1":
        _mainline_r4_attach_account()
    # G01: GM-only visible entry on the existing idFB button. No real PVE/ledger admission.
    if OS.get_environment("JN_G01_GM_EXPLICIT")=="1" or OS.get_environment("JN_R10C_BATTLE_DEMO")=="1":
        _g01_owner=preload("res://scripts/original_brain/original_battle_closeout_g01.gd").new()
        add_child(_g01_owner)
        _g01_owner.call("install_g01",self)
    if status_label:
        status_label.position = Vector2(8, 162)
        status_label.size = Vector2(624, 28)
        status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
        status_label.text = ""
    print("R0.10A2_COCOS_COORDINATE_TRUTH_READY baseline=r010a1 adaptive_design=640x960..1138 parent_local=1")
    print("R0.10A4_SIGNIN_INHERITANCE_TRUTH_READY local_inherit=1 exact_cell_tree=1")
    print("R0.10A6_SIGNIN_RUNTIME_READY source_data=365/36 local_service=1")

func _load_json(path: String) -> Dictionary:
    var f: FileAccess = FileAccess.open(path, FileAccess.READ)
    if f == null:
        push_error("visual shell blueprint missing")
        return {}
    var parsed = JSON.parse_string(f.get_as_text())
    return parsed if typeof(parsed)==TYPE_DICTIONARY else {}

func _build_shell() -> void:
    var nodes: Array = blueprint.get("nodes", [])
    for raw in nodes:
        var n: Dictionary = raw
        var kind: String = str(n.get("kind",""))
        if kind=="background":
            _add_background(n)
        elif kind=="sprite":
            _add_sprite(n)
        elif kind=="button":
            _add_button(n)

    status_label = Label.new()
    status_label.position = Vector2(14, 14)
    status_label.size = Vector2(610, 34)
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    status_label.add_theme_font_size_override("font_size", 15)
    status_label.modulate = Color(1,1,1,0.70)
    status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    status_label.text = "原版视觉壳 · 硬件接管中"
    add_child(status_label)
    status_label.z_index = 100

    _start_legacy_animations()

func _tex(path_value: String):
    if path_value.is_empty():
        return null
    if path_value == "UIPlay/1px.png":
        return _virtual_hitbox_texture()
    var p: String = "res://legacy_res/" + path_value
    if ResourceLoader.exists(p):
        return load(p)
    return null

func _virtual_hitbox_texture() -> ImageTexture:
    if transparent_hitbox_texture != null:
        return transparent_hitbox_texture
    var img: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
    img.fill(Color(1.0, 1.0, 1.0, 0.0))
    transparent_hitbox_texture = ImageTexture.create_from_image(img)
    return transparent_hitbox_texture

func _add_background(n: Dictionary) -> void:
    var t = _tex(str(n.get("asset","")))
    if t==null:
        return
    var r := TextureRect.new()
    r.texture=t
    r.position=Vector2.ZERO
    r.size=Vector2(CANVAS_W,CANVAS_H)
    r.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    r.stretch_mode=TextureRect.STRETCH_SCALE
    r.mouse_filter=Control.MOUSE_FILTER_IGNORE
    r.z_index=int(n.get("z",-100))
    add_child(r)

func _add_sprite(n: Dictionary) -> void:
    var t = _tex(str(n.get("asset","")))
    if t==null:
        return
    var r := TextureRect.new()
    r.name=str(n.get("id","Sprite"))
    r.texture=t
    r.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    r.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    var sz: Vector2 = t.get_size()
    r.size=sz
    r.position=_legacy_top_left(n,sz)
    r.mouse_filter=Control.MOUSE_FILTER_IGNORE
    r.z_index=int(n.get("z",0))
    add_child(r)
    sprite_nodes[str(n.get("id",""))]=r

func _add_button(n: Dictionary) -> void:
    var normal = _tex(str(n.get("asset_normal","")))
    if normal==null:
        return

    var b := TextureButton.new()
    var node_id: String = str(n.get("id","Button"))
    b.name=node_id
    b.texture_normal=normal

    var normal_path: String = str(n.get("asset_normal",""))
    var active_path: String = str(n.get("asset_active",""))
    var active = _tex(active_path)
    if active!=null:
        b.texture_pressed=active
        b.texture_hover=active

    if normal_path == "UIPlay/1px.png":
        b.tooltip_text = str(blueprint.get("routes",{}).get(node_id,node_id)) + "（透明热区）"

    b.ignore_texture_size=true
    b.stretch_mode=TextureButton.STRETCH_KEEP_ASPECT_CENTERED
    b.toggle_mode=true

    var sz: Vector2 = _size_from_node(n,normal.get_size())
    b.size=sz
    b.position=_legacy_top_left(n,sz)
    b.z_index=int(n.get("z",1))+10
    if b.tooltip_text.is_empty():
        b.tooltip_text=str(blueprint.get("routes",{}).get(node_id,node_id))
    b.pressed.connect(func(): _select_button(node_id))
    add_child(b)
    button_nodes[node_id]=b

func _size_from_node(n: Dictionary, fallback: Vector2) -> Vector2:
    var s: Dictionary=n.get("size",{})
    if s.is_empty():
        return fallback
    return Vector2(_number(s.get("w",fallback.x),fallback.x),_number(s.get("h",fallback.y),fallback.y))

func _number(v, fallback: float=0.0) -> float:
    var s: String=str(v)
    if s.ends_with("%"):
        return fallback
    return float(s)

func _legacy_top_left(n: Dictionary, size_value: Vector2) -> Vector2:
    var p: Dictionary=n.get("pos",{})
    var a: Dictionary=n.get("anchor",{"x":"0.5","y":"0.5"})
    var rel: String=str(p.get("relative","LeftBottom"))

    var x: float=_coord(str(p.get("x","0")),CANVAS_W)
    var y: float=_coord(str(p.get("y","0")),CANVAS_H)
    var ax: float=float(a.get("x","0.5"))
    var ay: float=float(a.get("y","0.5"))

    var cocos_x: float=0.0
    var cocos_y: float=0.0

    match rel:
        "LeftBottom":
            cocos_x=x; cocos_y=y
        "RightBottom":
            cocos_x=CANVAS_W+x; cocos_y=y
        "Bottom":
            cocos_x=CANVAS_W*0.5+x; cocos_y=y
        "LeftTop":
            cocos_x=x; cocos_y=CANVAS_H+y
        "RightTop":
            cocos_x=CANVAS_W+x; cocos_y=CANVAS_H+y
        "Top":
            cocos_x=CANVAS_W*0.5+x; cocos_y=CANVAS_H+y
        "Center":
            cocos_x=CANVAS_W*0.5+x; cocos_y=CANVAS_H*0.5+y
        "Left":
            cocos_x=x; cocos_y=CANVAS_H*0.5+y
        "Right":
            cocos_x=CANVAS_W+x; cocos_y=CANVAS_H*0.5+y
        _:
            cocos_x=x; cocos_y=y

    return Vector2(
        cocos_x-ax*size_value.x,
        CANVAS_H-cocos_y-(1.0-ay)*size_value.y
    )

func _coord(v: String, base: float) -> float:
    if v.ends_with("%"):
        var n: String=v.trim_suffix("%")
        return float(n)*0.01*base
    return float(v)

func _is_nav_truly_locked() -> bool:
    if not _bottom_nav_hidden_flag: return false
    if not is_instance_valid(native_page_layer):
        _bottom_nav_hidden_flag = false
        return false
    return native_page_layer.name in ["NativePage_Expedition_9O", "NativePage_Lib_9S", "NativePage_WorldMap_9C"] or (native_page_layer.find_child("idGo", true, false) != null)

func _select_button(node_id: String) -> void:
    if _is_nav_truly_locked():
        return
    selected_id=node_id
    for key in button_nodes.keys():
        var b: TextureButton=button_nodes[key]
        b.button_pressed=(str(key)==node_id)

    var route: String=str(blueprint.get("routes",{}).get(node_id,node_id))
    if node_id=="idShouYe":
        _close_native_page()
        if status_label: status_label.text = ""
        return
    if node_id=="idFB" and (OS.get_environment("JN_G01_GM_EXPLICIT")=="1" or OS.get_environment("JN_R10C_BATTLE_DEMO")=="1"):
        if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_BATTLE_DEMO")=="1":
            if is_instance_valid(native_page_layer) and native_page_layer.name != "NativePage_FBTabs_7A": _close_native_page()
            _open_stage7a_fb_selector()
            return
        if is_instance_valid(_g01_owner):
            _g01_owner.call("launch_g01")
        return
    if node_id=="idXiuFu" and OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1":
        if is_instance_valid(native_page_layer) and native_page_layer.name != "NativePage_RepairDock_7C": _close_native_page()
        _open_stage7c_repair_dock()
        return
    if node_id=="idZhenXing":
        if is_instance_valid(native_page_layer): _close_native_page()
        _open_a11o1a_formmain()
        return
    if (node_id=="idJingJi" or route=="战斗") and OS.get_environment("JN_MAINLINE_R4_GM") == "1" and OS.get_environment("JN_R10C_STAGE7_LIVE") == "1":
        _open_stage9a_battle_hub()
        return
    if route in ["船坞", "商城", "建造"] and OS.get_environment("JN_MAINLINE_R4_GM") == "1" and OS.get_environment("JN_R10C_STAGE7_LIVE") == "1":
        _open_stage8c_shipyard()
        return
    if status_label:
        status_label.text="【%s】硬件已接入 · 新功能待安装" % route

func _start_legacy_animations() -> void:
    if sprite_nodes.has("idChuJIChiLun"):
        var gear: TextureRect=sprite_nodes["idChuJIChiLun"]
        gear.pivot_offset=gear.size*0.5
        var t:=create_tween()
        t.set_loops()
        t.tween_property(gear,"rotation",TAU,8.0).from(0.0)

    if sprite_nodes.has("idLeiDaXian"):
        var scan: TextureRect=sprite_nodes["idLeiDaXian"]
        scan.pivot_offset=scan.size*0.5
        var s:=create_tween()
        s.set_loops()
        s.tween_property(scan,"rotation",-TAU,3.2).from(0.0)

    if sprite_nodes.has("idLeiDaLiangDian"):
        var dot: TextureRect=sprite_nodes["idLeiDaLiangDian"]
        pulse_tween=create_tween()
        pulse_tween.set_loops()
        pulse_tween.tween_property(dot,"modulate:a",0.35,0.65)
        pulse_tween.tween_property(dot,"modulate:a",1.0,0.65)


func _legacy_image(path_value: String, pos: Vector2, size_value: Vector2, z_value: int) -> TextureRect:
    var tex = _tex(path_value)
    var r := TextureRect.new()
    r.texture = tex
    r.position = pos
    r.size = size_value
    r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    r.mouse_filter = Control.MOUSE_FILTER_IGNORE
    r.z_index = z_value
    add_child(r)
    return r

func _label(text_value: String, pos: Vector2, size_value: Vector2, font_size: int, z_value: int, color_value: Color = Color.WHITE) -> Label:
    var l := Label.new()
    l.text = text_value
    l.position = pos
    l.size = size_value
    l.add_theme_font_size_override("font_size", font_size)
    l.modulate = color_value
    l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    l.z_index = z_value
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(l)
    return l

func _local_save_preview() -> Dictionary:
    var path: String = "user://save_v1.json"
    if not FileAccess.file_exists(path):
        return {}
    var f: FileAccess = FileAccess.open(path, FileAccess.READ)
    if f == null:
        return {}
    var parsed = JSON.parse_string(f.get_as_text())
    return parsed if typeof(parsed) == TYPE_DICTIONARY else {}

func _derive_hud_values() -> Dictionary:
    var state: Dictionary = _local_save_preview()
    var money: int = int(state.get("money", 54757803))
    var energy: int = int(state.get("energy", 100))
    var level: int = 1
    var owned = state.get("owned_cards", {})
    if typeof(owned) == TYPE_DICTIONARY:
        for key in owned.keys():
            var row = owned[key]
            if typeof(row) == TYPE_DICTIONARY:
                level = maxi(level, int(row.get("level", 1)))
    return {
        "nickname":"愉悦……",
        "vip":3,
        "diamonds":39916,
        "money":money,
        "energy":energy,
        "energy_max":100,
        "level":level,
        "exp":30290,
        "exp_max":int(JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/MasterLevelUp.json")).get(str(int(level) + 1), 81570)) if FileAccess.file_exists("res://legacy_ui/original_brain/MasterLevelUp.json") else 81570,
        "guild":"舰娘出击"
    }

func _build_top_hud() -> void:
    # R0.7E: 顶栏只装“硬件槽位”，不再手写玩家数据。
    # 后续 ProfileService / EconomyService 接上以后再向这些槽位灌值。
    hud_values = {}

    _legacy_image("UIPlay/MainMenu/ding.png", Vector2(0, 0), Vector2(640, 158), 150)

    var pi_cls = preload("res://scripts/original_brain/mainline_player_info_stage9i.gd")
    var avatar_tex = _tex(pi_cls.current_head_rel())
    if avatar_tex == null: avatar_tex = _tex("Cards/head/0.png")
    if avatar_tex != null:
        var avatar := TextureButton.new()
        avatar.name = "idMasterHead"
        avatar.texture_normal = avatar_tex
        avatar.texture_pressed = avatar_tex
        avatar.texture_hover = avatar_tex
        avatar.ignore_texture_size = true
        avatar.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
        avatar.position = Vector2(-24, 11)
        avatar.size = Vector2(143, 113)
        avatar.z_index = 152
        avatar.tooltip_text = "玩家信息"
        avatar.pressed.connect(_open_profile_popup)
        add_child(avatar)

    _hud_add_button("idAddTiLi", Vector2(174, 96), "补充燃料")
    _hud_add_button("idAddRanLiao", Vector2(421, 96), "补充资源")
    _hud_add_button("idAddZuanShi", Vector2(447, 45), "补充钻石")

func _hud_add_button(node_id: String, pos_value: Vector2, route_name: String) -> void:
    var normal = _tex("UIPlay/MainMenu/btn_add_normal.png")
    if normal == null:
        return
    var b := TextureButton.new()
    b.name = node_id
    b.texture_normal = normal
    var active = _tex("UIPlay/MainMenu/btn_add_select.png")
    if active != null:
        b.texture_pressed = active
        b.texture_hover = active
    b.ignore_texture_size = true
    b.stretch_mode = TextureButton.STRETCH_SCALE
    b.position = pos_value
    b.size = Vector2(172, 29)
    b.z_index = 156
    b.tooltip_text = route_name
    b.pressed.connect(func(): _hardware_action(route_name))
    add_child(b)

func _mount_original_headinfo_source_bindings() -> void:
    headinfo_source_bindings = HEADINFO_SOURCE_BINDINGS_SCRIPT.new()
    add_child(headinfo_source_bindings)
    if not bool(headinfo_source_bindings.call("configure")):
        push_error("A8I original HeadInfo source binding configuration failed")

func _arrange_original_shortcut_row() -> void:
    # UIMainMenu.xml 里这些按钮存在模板槽位，部分活动按钮会重叠；
    # 原 UIMainMenu.lua / Timeline 运行时再排位。
    # 这里按已确认的原版 6 键母港布局复位。
    var old_ids: Array = ["idChenkIn","idMail","idJuBaoPen","idLevelReward"]
    for key in old_ids:
        if button_nodes.has(key):
            var b: TextureButton = button_nodes[key]
            b.visible = false

    var defs: Array = [
        {"id":"idChenkIn2","name":"签到","x":10.0,"normal":"UIPlay/MainMenu/btn-checkin-nor.png","active":"UIPlay/MainMenu/btn-checkin-select.png"},
        {"id":"idMarketTop","name":"商城","x":112.0,"normal":"UIPlay/MainMenu/btn-chongzhi-nor.png","active":"UIPlay/MainMenu/btn-chongzhi-select.png"},
        {"id":"idMail2","name":"邮箱","x":214.0,"normal":"UIPlay/MainMenu/btn-mail-nor.png","active":"UIPlay/MainMenu/btn-mail-select.png"},
        {"id":"idJuBaoPen2","name":"精彩活动","x":316.0,"normal":"UIPlay/MainMenu/btn-huodong-nor.png","active":"UIPlay/MainMenu/btn-huodong-select.png"},
        {"id":"idLevelReward2","name":"等级奖励","x":418.0,"normal":"UIPlay/MainMenu/btn-levelReward-nor.png","active":"UIPlay/MainMenu/btn-levelReward-sel.png"},
        {"id":"idSociaty2","name":"公会","x":520.0,"normal":"UIPlay/MainMenu/btn-gonghui-nor.png","active":"UIPlay/MainMenu/btn-gonghui-sel.png"}
    ]

    for raw in defs:
        var d: Dictionary = raw
        var b := TextureButton.new()
        b.name = str(d["id"])
        b.texture_normal = _tex(str(d["normal"]))
        var active = _tex(str(d["active"]))
        if active != null:
            b.texture_pressed = active
            b.texture_hover = active
        b.ignore_texture_size = true
        b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
        b.position = Vector2(float(d["x"]), 208.0)
        b.size = Vector2(94, 104)
        b.z_index = 145
        b.tooltip_text = str(d["name"])
        var route_name: String = str(d["name"])
        if route_name == "签到":
            b.pressed.connect(_open_signin_shell)
        elif route_name == "邮箱":
            b.pressed.connect(_open_mail_shell)
        elif route_name == "公会":
            b.pressed.connect(_open_guild_shell)
        elif route_name == "商城":
            b.pressed.connect(_open_market_shell)
        else:
            b.pressed.connect(func(): _hardware_action(route_name))
        add_child(b)

func _build_quick_hardware_row() -> void:
    _legacy_image("UIPlay/MainMenu/di2.png", Vector2(0, 1006), Vector2(522, 48), 118)

    var defs: Array = [
        {"id":"idJianJi", "name":"舰娘", "x":102, "normal":"UIPlay/MainMenu/btn-jianji-nor.png", "active":"UIPlay/MainMenu/btn_jianji_select.png"},
        {"id":"idZhuangBei", "name":"装备", "x":193, "normal":"UIPlay/MainMenu/btn-zhuangbei-nor.png", "active":"UIPlay/MainMenu/btn_zhuangbei_select.png"},
        {"id":"idZhuShou", "name":"助手", "x":284, "normal":"UIPlay/MainMenu/btn_zhushou_normal.png", "active":"UIPlay/MainMenu/btn_zhushou_select.png"},
        {"id":"idFenJie", "name":"培养", "x":375, "normal":"UIPlay/MainMenu/btn_peiyang_normal.png", "active":"UIPlay/MainMenu/btn_peiyang_select.png"}
    ]
    for raw in defs:
        var d: Dictionary = raw
        var b: TextureButton = _absolute_button(
            str(d["id"]), str(d["name"]),
            Vector2(float(d["x"]), 967), Vector2(86, 82),
            str(d["normal"]), str(d["active"]), 126
        )
        quick_buttons[str(d["id"])] = b

    var announce: TextureButton = _absolute_button(
        "idGongGao", "公告", Vector2(546, 873), Vector2(94, 85),
        "UIPlay/MainMenu/btn_gonggao_nor.png", "UIPlay/MainMenu/btn_gonggao_sel.png", 126
    )
    quick_buttons["idGongGao"] = announce

func _absolute_button(node_id: String, route_name: String, pos_value: Vector2, size_value: Vector2, normal_path: String, active_path: String, z_value: int) -> TextureButton:
    var b := TextureButton.new()
    b.name = node_id
    b.texture_normal = _tex(normal_path)
    var active = _tex(active_path)
    if active != null:
        b.texture_pressed = active
        b.texture_hover = active
    b.ignore_texture_size = true
    b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
    b.position = pos_value
    b.size = size_value
    b.z_index = z_value
    b.tooltip_text = route_name
    b.pressed.connect(func(): _hardware_action(route_name))
    add_child(b)
    return b

var _func_in_action: bool = false

func _spin_gear_forever(sp: TextureRect, dur: float, cw: bool = true) -> void:
    if sp == null: return
    sp.pivot_offset = sp.size * 0.5
    var tw := create_tween().set_loops()
    tw.tween_property(sp, "rotation", TAU if cw else -TAU, dur).from(0.0)

func _build_function_console() -> void:
    # 100% 对齐 UIFuncMenu.xml + UIFuncMenu.lua: 5 组齿轮常驻永久旋转!
    var g_back := _legacy_image("UIPlay/MainMenu/btn-gongneng2-nor.png", Vector2(-22, 936), Vector2(120, 120), 127)
    _legacy_image("UIPlay/MainMenu/btn-gongneng-nor.png", Vector2(0, 936), Vector2(99, 120), 130)
    var g_q1 := _legacy_image("UIPlay/MainMenu/icon_gnzs_1.png", Vector2(-20, 1024), Vector2(57, 57), 131)
    var g_h2 := _legacy_image("UIPlay/MainMenu/icon_gnzs_2.png", Vector2(64, 951), Vector2(62, 63), 128)
    var g_h1 := _legacy_image("UIPlay/MainMenu/icon_gnzs_3.png", Vector2(-22, 922), Vector2(51, 51), 128)
    _spin_gear_forever(g_back, 38.0, true)
    _spin_gear_forever(g_q1, 20.0, true)
    _spin_gear_forever(g_h1, 15.0, false)
    _spin_gear_forever(g_h2, 25.0, false)

    var hit := TextureButton.new()
    hit.name = "idFuncBtn"
    hit.texture_normal = _virtual_hitbox_texture()
    hit.texture_pressed = _tex("UIPlay/MainMenu/btn_gongneng_select.png")
    hit.ignore_texture_size = true
    hit.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
    hit.position = Vector2(-22, 936)
    hit.size = Vector2(120, 120)
    hit.z_index = 136
    hit.tooltip_text = "功能"
    hit.pressed.connect(_toggle_function_menu)
    add_child(hit)

    # 100% 对齐 UIFuncMenu.xml: idMenuList 初始在下方隐藏 (y = 437 + 508 = 945, clip_contents=false), 展开垂直 BounceOut 滑入至 y=437!
    var func_clip := Control.new()
    func_clip.name = "LegacyFunctionMenuClip"
    func_clip.position = Vector2(0, 0)
    func_clip.size = Vector2(110, 960)
    func_clip.clip_contents = true
    func_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
    func_clip.z_index = 124
    add_child(func_clip)

    func_menu_panel = Control.new()
    func_menu_panel.name = "LegacyFunctionMenu"
    func_menu_panel.position = Vector2(0, 960)
    func_menu_panel.size = Vector2(100, 520)
    func_menu_panel.visible = false
    func_clip.add_child(func_menu_panel)

    var side_tex = _tex("UIPlay/MainMenu/zuobian.png")
    if side_tex != null:
        var side := TextureRect.new()
        side.texture = side_tex
        side.position = Vector2(0, 12)
        side.size = Vector2(29, 510)
        side.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        side.stretch_mode = TextureRect.STRETCH_SCALE
        side.mouse_filter = Control.MOUSE_FILTER_IGNORE
        func_menu_panel.add_child(side)

    var defs: Array = [
        {"id":"idFenJieMenu","name":"分解","normal":"UIPlay/MainMenu/btn-fenjie-nor.png","active":"UIPlay/MainMenu/btn_fenjie_select.png"},
        {"id":"idBeiBao","name":"背包","normal":"UIPlay/MainMenu/btn_beibao_normal.png","active":"UIPlay/MainMenu/btn_beibao_select.png"},
        {"id":"idRenWu","name":"任务","normal":"UIPlay/MainMenu/btn_rw_normal.png","active":"UIPlay/MainMenu/btn_rw_select.png"},
        {"id":"idJiangLi","name":"奖励","normal":"UIPlay/MainMenu/btn_jl_normal.png","active":"UIPlay/MainMenu/btn_jl_select.png"},
        {"id":"idHaoYou","name":"好友","normal":"UIPlay/MainMenu/btn_friend_normal.png","active":"UIPlay/MainMenu/btn_friend_select.png"},
        {"id":"idTuJian","name":"图鉴","normal":"UIPlay/MainMenu/btn-tujian-nor.png","active":"UIPlay/MainMenu/btn_tujian_select.png"},
        {"id":"idGongLue","name":"攻略","normal":"UIPlay/MainMenu/btn_gl_normal.png","active":"UIPlay/MainMenu/btn_gl_select.png"}
    ]
    for i in range(defs.size()):
        var d: Dictionary = defs[i]
        var b := TextureButton.new()
        b.name = str(d["id"])
        b.texture_normal = _tex(str(d["normal"]))
        var active = _tex(str(d["active"]))
        if active != null:
            b.texture_pressed = active
            b.texture_hover = active
        b.ignore_texture_size = true
        b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
        # 严格对齐 UIFuncMenu.xml: x=7, 间距=69 (顶 y=437..918)!
        b.position = Vector2(7, float(i * 69))
        b.size = Vector2(86, 67)
        b.tooltip_text = str(d["name"])
        var route_name: String = str(d["name"])
        b.pressed.connect(func():
            if route_name == "分解" and _a5_ui_account != null:
                var lv_now: int = int(_a5_ui_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_level", 1))
                if lv_now < 30:
                    preload("res://scripts/original_brain/mainline_dialogs_stage7.gd").show_brocast(self, "30级开启", "red")
                    return
            _hardware_action(route_name)
        )
        func_menu_panel.add_child(b)

func _toggle_function_menu() -> void:
    if _func_in_action: return
    _func_in_action = true
    func_menu_open = not func_menu_open
    var tw := create_tween()
    if func_menu_open:
        func_menu_panel.visible = true
        func_menu_panel.position = Vector2(0, 960)
        tw.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
        tw.tween_property(func_menu_panel, "position:y", 437.0, 0.72)
        tw.tween_callback(func(): _func_in_action = false)
    else:
        tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
        tw.tween_property(func_menu_panel, "position:y", 960.0, 0.45)
        tw.tween_callback(func(): func_menu_panel.visible = false; _func_in_action = false)


func _open_a10x_cardtabs() -> void:
    if _a5_ui_account!=null and OS.get_environment("JN_O11A9_EXPLICIT_TEST")=="1" and not (OS.get_environment("JN_O11A14A_EXPLICIT_TEST")=="1"): return
    if OS.get_environment("JN_O11A14A_EXPLICIT_TEST")=="1" and (_a5_ui_account==null or is_instance_valid(native_page_layer)): return
    _close_native_page()
    var page: Control
    if _a5_ui_account!=null:
        if OS.get_environment("JN_O11A7_EXPLICIT_TEST")=="1":
            if OS.get_environment("JN_O11A7A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A6_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A6A_EXPLICIT_TEST")=="1":
                if OS.get_environment("JN_O11A7C_EXPLICIT_TEST")=="1":
                    if OS.get_environment("JN_O11A7D_EXPLICIT_TEST")=="1":
                        page=preload("res://scripts/original_brain/original_a7d_roster_detail_stage91a7d.gd").new()
                    else:
                        page=preload("res://scripts/original_brain/original_a7c_roster_detail_stage91a7c.gd").new()
                else:
                    page=preload("res://scripts/original_brain/original_a7a_roster_detail_stage91a7a.gd").new()
            else:
                page=preload("res://scripts/original_brain/original_a5_roster_page_stage91a5.gd").new()
        elif OS.get_environment("JN_O11A6_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A6A_EXPLICIT_TEST")=="1":
            page=preload("res://scripts/original_brain/original_a6a_roster_detail_page_stage91a6a.gd").new()
        elif OS.get_environment("JN_O11A6_EXPLICIT_TEST")=="1":
            page=preload("res://scripts/original_brain/original_a6_roster_detail_page_stage91a6.gd").new()
        else:
            page=preload("res://scripts/original_brain/original_a5_roster_page_stage91a5.gd").new()
        page.call("set_test_owner",_a5_ui_account)
    else:
        page=preload("res://scripts/original_brain/original_formal_cardtabs_readonly_stage64.gd").new()
        page.set_meta("mainline_r3_readonly",true)
    native_page_layer = page
    page.z_index = 300
    add_child(page)
    page.connect("close_requested",_close_native_page)
    page.call("configure")

func _open_a11f_fabaotabs() -> void:
    if _a5_ui_account!=null and OS.get_environment("JN_O11A12B_EXPLICIT_TEST")=="1":
        if _o7c_session!=null or _fe_bridge!=null or is_instance_valid(native_page_layer): return
        var owned_page: Control=preload("res://scripts/original_brain/original_a12b_fabaotabs_stage91a12b.gd").new()
        add_child(owned_page);owned_page.z_index=300
        if not owned_page.call("bind_a12b_account",_a5_ui_account):
            remove_child(owned_page);owned_page.queue_free();return
        native_page_layer=owned_page
        owned_page.connect("close_requested",func():
            if native_page_layer==owned_page: _close_native_page())
        return
    if _a5_ui_account!=null and OS.get_environment("JN_O11A7_EXPLICIT_TEST")=="1": return
    var retired: Control = native_page_layer
    _close_native_page()
    if is_instance_valid(retired) and retired.get_parent()==self:
        retired.hide()
        remove_child(retired)
    var state: Dictionary=_o7c_read_for_entry()
    if _o7c_session!=null and not state.get("ok",false): return
    var page: Control = preload("res://scripts/original_brain/original_formal_fabaotabs_stage72.gd").new()
    # R3: original source tabs are visible read-only; never attach a ledger or fake player level.
    page.set_meta("mainline_r3_readonly",true)
    native_page_layer=page
    page.z_index=300
    add_child(page)
    page.connect("close_requested",func():
        if native_page_layer==page:
            page.hide()
            _close_native_page())
    if _o7c_session!=null: page.set_meta("o7c_skip_receipt",true)
    page.call("configure")
    if _o7c_session!=null and not page.call("bind_o7c_state",state):
        _o7c_last_status["ok"]=false; _o7c_last_status["reason"]="PAGE_PROJECTION_REJECTED"
        page.hide(); _close_native_page(); return

func _open_a11i_assistant() -> void:
    if _a5_ui_account!=null and OS.get_environment("JN_O11A14B2D3B1_EXPLICIT_TEST")=="1":
        if _o7c_session!=null or _fe_bridge!=null or is_instance_valid(native_page_layer) or not _a5_ui_account.call("a14b2d3b1_enabled"): return
        var owned: Control=preload("res://scripts/original_brain/original_formal_assistant_list_stage75.gd").new()
        add_child(owned);owned.z_index=300;native_page_layer=owned
        if not owned.call("bind_d3b1_account",_a5_ui_account):
            native_page_layer=null;remove_child(owned);owned.queue_free();return
        owned.connect("close_requested",func():
            if native_page_layer==owned: _close_native_page())
        return
    if _fe_bridge!=null and not _fe_bridge.call("assistant_enabled"): return
    var fixture_level: int = _a11i_fixture_level
    _a11i_fixture_level = -1
    var root_path: String = ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()
    var profile: RefCounted = preload("res://scripts/original_brain/original_formal_baseinfo_projection_stage67.gd").new()
    var status: Dictionary = profile.call("read_gm",ProjectSettings.globalize_path("user://jn_nirvana_save/jn_gm_player_state_v1.json"))
    var state: Dictionary=_o7c_read_for_entry()
    if _o7c_session!=null and not state.get("ok",false): return
    var level: Variant = state.get("level") if _o7c_session!=null else (fixture_level if fixture_level >= 0 else status.get("level"))
    var scope: String = "ISOLATED_RESOURCE_JOURNAL_UI_READONLY" if _o7c_session!=null else ("RESPONSE_FIXTURE_ONLY" if fixture_level >= 0 else "GM_DEV_ONLY")
    _a11i_last_entry = {"ok":level != null and int(level)>=13,"scope":scope,"live_player":false,"master_blocked":14}
    if not _a11i_last_entry["ok"]:
        _a11i_last_entry["reason"] = "PLAYER_LEVEL_UNQUALIFIED" if level==null else "13级开启"
        if status_label: status_label.text = "玩家等级未接入" if level==null else "13级开启"
        print("A11I_ASSISTANT_ENTRY "+JSON.stringify(_a11i_last_entry))
        return
    var retired: Control = native_page_layer
    _close_native_page()
    if is_instance_valid(retired) and retired.get_parent()==self:
        retired.hide()
        remove_child(retired)
    var page: Control = preload("res://scripts/original_brain/original_formal_assistant_list_stage75.gd").new()
    native_page_layer=page
    page.z_index=300
    add_child(page)
    page.connect("close_requested",func():
        if native_page_layer==page:
            page.hide()
            _close_native_page())
    if _o7c_session!=null: page.set_meta("o7c_skip_receipt",true)
    page.call("configure")
    if _o7c_session!=null and not page.call("bind_o7c_state",state):
        page.hide(); _close_native_page(); return
    print("A11I_ASSISTANT_ENTRY "+JSON.stringify(_a11i_last_entry))

func _ensure_a11o1a_entry() -> void:
    # Prefer original blueprint button. If absent, use UIBottomMenu.xml anchor(0,0), (110,8), size98x68.
    if button_nodes.has("idZhenXing"):
        return
    # Some earlier shell imports may have renamed the original button. Reuse it, not a second overlay.
    for raw in blueprint.get("nodes",[]):
        if str(raw.get("asset_normal",""))=="UIPlay/MainMenu/btn-biandui-nor.png":
            var existing: TextureButton=button_nodes.get(str(raw.get("id",""))) as TextureButton
            if is_instance_valid(existing):
                button_nodes["idZhenXing"]=existing
                existing.pressed.connect(_open_a11o1a_formmain)
                return
    var b: TextureButton=_absolute_button("idZhenXing","编队",Vector2(110,1062),Vector2(98,68),"UIPlay/MainMenu/btn-biandui-nor.png","UIPlay/MainMenu/btn_biandui_select.png",126)
    button_nodes["idZhenXing"]=b

func _open_a11o1a_formmain() -> void:
    if _is_nav_truly_locked(): return
    if _a5_ui_account!=null and OS.get_environment("JN_O11A9_EXPLICIT_TEST")=="1":
        if OS.get_environment("JN_O11A11_EXPLICIT_TEST")=="1": _open_a11_formmain()
        elif OS.get_environment("JN_O11A10D_EXPLICIT_TEST")=="1": _open_a10d_formmain()
        elif OS.get_environment("JN_O11A10C_EXPLICIT_TEST")=="1": _open_a10c_formmain()
        elif OS.get_environment("JN_O11A9A_EXPLICIT_TEST")=="1": _open_a9a_formmain()
        else: _open_a9_formmain()
        return
    if _a5_ui_account!=null and OS.get_environment("JN_O11A7_EXPLICIT_TEST")=="1":
        if OS.get_environment("JN_O11A7B_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A7A_EXPLICIT_TEST")=="1":
            _open_a7b_formmain()
        return
    if _fe_bridge!=null and not _fe_bridge.call("form_enabled"): return
    var retired: Control=native_page_layer
    _close_native_page()
    if is_instance_valid(retired) and retired.get_parent()==self:
        retired.hide()
        remove_child(retired)
    var state: Dictionary=_o7c_read_for_entry()
    if _o7c_session!=null and not state.get("ok",false): return
    var page: Control=preload("res://scripts/original_brain/original_formal_formmain_stage81b.gd").new()
    native_page_layer=page
    page.z_index=300
    add_child(page)
    page.connect("close_requested",func():
        if native_page_layer==page:
            page.hide()
            _close_native_page())
    page.connect("queue_opened",func(owner: Control): _a11o1bb_enter_formbattle_shell(owner))
    page.connect("queue_closed",func(owner: Control): _a11o1bb_restore_formbattle_shell(owner))
    page.call("configure")
    if _o7c_session!=null and not page.call("bind_o7c_state",state):
        _o7c_last_status["ok"]=false; _o7c_last_status["reason"]="PAGE_PROJECTION_REJECTED"
        page.hide(); _close_native_page(); return
    _a11o2ba_enter_formmain_shell(page)

# FormMain OnActivate also invokes ShowFuncMenuAndBottomSomeMenu(false).
# Keep its scope separate from the nested queue / battle owner.
func _a11o2ba_enter_formmain_shell(page: Control) -> void:
    if is_instance_valid(_a11o2ba_formmain_owner):
        _a11o2ba_restore_formmain_shell(_a11o2ba_formmain_owner)
    _a11o2ba_formmain_owner=page
    for item in get_children():
        if not item is CanvasItem: continue
        var n: CanvasItem=item as CanvasItem
        var role: String=_a11o1bb_shell_role(n)
        if role.is_empty(): continue
        _a11o2ba_formmain_snapshot.append({"node":n,"visible":n.visible,"z":n.z_index,"role":role})
        if role=="hidden": n.hide()
        else:
            n.z_index=300+n.z_index
            move_child(n, get_child_count() - 1)
    page.tree_exiting.connect(func():
        if _a11o2ba_formmain_owner==page:
            if is_instance_valid(_a11o1bb_shell_owner): _a11o1bb_restore_formbattle_shell(_a11o1bb_shell_owner)
            _a11o2ba_restore_formmain_shell(page))

func _a11o2ba_restore_formmain_shell(page: Control) -> void:
    if _a11o2ba_formmain_owner!=page: return
    for row in _a11o2ba_formmain_snapshot:
        var n: CanvasItem=row["node"] as CanvasItem
        if is_instance_valid(n):
            n.visible=bool(row["visible"]); n.z_index=int(row["z"])
    _a11o2ba_formmain_snapshot.clear(); _a11o2ba_formmain_owner=null

# Internal detached verification bridge. The source SelectForm.idBtnEquip route is not yet connected.
# Keep current FormMain owner alive; this cannot be triggered by an added public button.
func _open_a11o1b_formbattle_preview(rows: Array,level: int,card_instance_id: int,form_id: int) -> bool:
    var prior: Control=native_page_layer
    if not is_instance_valid(prior) or prior.name!="NativePage_FormMain_A11O1A":
        return false
    if is_instance_valid(_a11o1bb_shell_owner) or prior.get_node_or_null("NativePage_FormBattle_A11O1B")!=null:
        return false
    var panel: Control=prior.get_node_or_null("UIFormMain") as Control
    if not is_instance_valid(panel) or not panel.visible:
        return false
    var page: Control=preload("res://scripts/original_brain/original_formal_formbattle_stage81c.gd").new()
    prior.add_child(page)
    page.call("configure")
    if not page.call("bind_context",rows,level,card_instance_id,form_id):
        prior.remove_child(page)
        page.queue_free()
        return false
    panel.hide()
    _a11o1bb_enter_formbattle_shell(page)
    page.connect("close_requested",func():
        if is_instance_valid(page) and page.get_parent()==prior:
            _a11o1bb_restore_formbattle_shell(page)
            page.hide()
            prior.remove_child(page)
            page.queue_free()
            if is_instance_valid(panel): panel.show())
    return true

# Explicit FormTabs.OpenSelectForm context adapter. No battle caller is fabricated.
func _open_a11o1c_formtabs_preview(forms: Dictionary,level: int,form_id: int,form_count: int) -> bool:
    var prior: Control=native_page_layer
    if not is_instance_valid(prior) or prior.name!="NativePage_FormMain_A11O1A" or is_instance_valid(_a11o1bb_shell_owner): return false
    var panel: Control=prior.get_node_or_null("UIFormMain") as Control
    if panel==null or not panel.visible: return false
    var tabs: Control=preload("res://scripts/original_brain/original_formal_selectform_stage81d.gd").new()
    prior.add_child(tabs)
    if not tabs.call("setup",forms,level,form_id,true,-1,true,form_count): prior.remove_child(tabs); tabs.queue_free(); return false
    panel.hide(); _a11o1bb_enter_formbattle_shell(tabs)
    tabs.connect("equip_requested",func(rows: Array,lv: int,iid: int,fid: int): _a11o1c_open_from_selectform(tabs,rows,lv,iid,fid))
    tabs.connect("close_requested",func():
        if is_instance_valid(tabs) and tabs.get_parent()==prior and tabs.get_node_or_null("NativePage_FormBattle_A11O1B")==null:
            _a11o1bb_restore_formbattle_shell(tabs); prior.remove_child(tabs); tabs.queue_free(); panel.show())
    return true

func _a11o1c_open_from_selectform(tabs: Control,rows: Array,level: int,iid: int,form_id: int) -> bool:
    if not is_instance_valid(tabs) or _a11o1bb_shell_owner!=tabs or tabs.get_node_or_null("NativePage_FormBattle_A11O1B")!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_formal_formbattle_stage81c.gd").new()
    tabs.add_child(page); page.call("configure")
    if not page.call("bind_context",rows,level,iid,form_id): tabs.remove_child(page); page.queue_free(); return false
    var panel: Control=tabs.get_node("UIFormTabs") as Control
    panel.hide()
    page.connect("close_requested",func():
        if is_instance_valid(page) and page.get_parent()==tabs:
            tabs.remove_child(page); page.queue_free(); panel.show())
    return true

# Detached BottomMenu.idFormDi lifecycle adapter. Existing shell is flat rather than
# original nested Cocos layers: preserve primary navigation above the opaque background.
func _a11o1bb_shell_role(n: CanvasItem) -> String:
    var id: String=str(n.name)
    var asset: String=""
    if n is TextureRect:
        var t: Texture2D=(n as TextureRect).texture
        if t!=null: asset=t.resource_path.get_file()
    elif n is TextureButton:
        var t: Texture2D=(n as TextureButton).texture_normal
        if t!=null: asset=t.resource_path.get_file()
    if n is TextureRect and (n as TextureRect).texture!=null and (n as TextureRect).texture.resource_path.ends_with("/UIPlay/MainMenu/di.png"): return "primary"
    if id in ["idShouYe","idZhenXing","idJingJi","idXiuFu","idShangDian","idFB","idChuJIChiLun","idLeiDaXian","idLeiDaLiangDian","idFBBack"] or asset in ["btn-mugang-nor.png","btn-biandui-nor.png","btn-zhandou-nor.png","btn-xiufu-nor.png","btn-shangcheng-nor.png","btn-chuji1-nor.png","btn-chuji2-nor.png","btn_chujisaomiao3_nor.png","btn_chujisaomiao2_nor.png","btn_chujisaomiao1_nor.png","btn-chuji-nor.png"]:
        return "primary" if id!="idGongGao" else "hidden"
    if id in ["idGongGao","idJianJi","idZhuangBei","idFenJie","idZhuShou","idMoveButton","idFuncBtn","LegacyFunctionMenu","LegacyFunctionMenuClip","idChenkIn","idMail","idJuBaoPen","idLevelReward","idChenkIn2","idMarketTop","idMail2","idJuBaoPen2","idLevelReward2","idSociaty2"] or asset in ["di2.png","btn-gongneng2-nor.png","btn-gongneng-nor.png","icon_gnzs_1.png","icon_gnzs_2.png","icon_gnzs_3.png","btn-jianji-nor.png","btn-zhuangbei-nor.png","btn_zhushou_normal.png","btn_peiyang_normal.png","btn_gonggao_nor.png","btn-checkin-nor.png","btn-chongzhi-nor.png","btn-mail-nor.png","btn-huodong-nor.png","btn-levelReward-nor.png","btn-gonghui-nor.png"]:
        return "hidden"
    return ""

func _a11o1bb_enter_formbattle_shell(page: Control) -> void:
    if is_instance_valid(_a11o1bb_shell_owner):
        _a11o1bb_restore_formbattle_shell(_a11o1bb_shell_owner)
    _a11o1bb_shell_owner=page
    for item in get_children():
        if not item is CanvasItem: continue
        var n: CanvasItem=item as CanvasItem
        var role: String=_a11o1bb_shell_role(n)
        if role.is_empty(): continue
        _a11o1bb_shell_snapshot.append({"node":n,"visible":n.visible,"z":n.z_index,"role":role})
        if role=="hidden": n.hide()
        else: n.z_index=300+n.z_index
    page.tree_exiting.connect(func(): _a11o1bb_restore_formbattle_shell(page))

func _a11o1bb_restore_formbattle_shell(page: Control) -> void:
    if _a11o1bb_shell_owner!=page: return
    for row in _a11o1bb_shell_snapshot:
        var n: CanvasItem=row["node"] as CanvasItem
        if is_instance_valid(n):
            n.visible=bool(row["visible"])
            n.z_index=int(row["z"])
    _a11o1bb_shell_snapshot.clear()
    _a11o1bb_shell_owner=null

func _hardware_action(route_name: String) -> void:
    if _is_nav_truly_locked(): return
    if str(route_name) == "分解":
        if func_menu_open: func_menu_open = false; if is_instance_valid(func_menu_panel): func_menu_panel.visible = false
        _open_stage9p_decompose()
        return
    if str(route_name) == "奖励":
        if func_menu_open: func_menu_open = false; if is_instance_valid(func_menu_panel): func_menu_panel.visible = false
        _open_stage9q_task_award()
        return
    if str(route_name) == "好友":
        if func_menu_open: func_menu_open = false; if is_instance_valid(func_menu_panel): func_menu_panel.visible = false
        _open_stage9r_friend()
        return
    if str(route_name) == "图鉴":
        if func_menu_open: func_menu_open = false; if is_instance_valid(func_menu_panel): func_menu_panel.visible = false
        _open_stage9s_lib()
        return
    if str(route_name) == "公告":
        if func_menu_open: func_menu_open = false; if is_instance_valid(func_menu_panel): func_menu_panel.visible = false
        _open_stage9u_server_notice()
        return
    if str(route_name) == "攻略":
        if func_menu_open: func_menu_open = false; if is_instance_valid(func_menu_panel): func_menu_panel.visible = false
        _open_stage9t_option()
        return
    if str(route_name) == "背包" and OS.get_environment("JN_MAINLINE_R4_GM") == "1" and OS.get_environment("JN_R10C_STAGE7_LIVE") == "1":
        _open_stage8b_bag(); return
    if str(route_name) == "等级奖励" and OS.get_environment("JN_MAINLINE_R4_GM") == "1" and OS.get_environment("JN_R10C_STAGE7_LIVE") == "1":
        _open_stage8c_leveltask(); return
    if str(route_name) in ["任务", "每日任务"] and OS.get_environment("JN_MAINLINE_R4_GM") == "1" and OS.get_environment("JN_R10C_STAGE7_LIVE") == "1":
        _open_stage9b_daily_task(); return
    if str(route_name) in ["精彩活动", "活动"] and OS.get_environment("JN_MAINLINE_R4_GM") == "1" and OS.get_environment("JN_R10C_STAGE7_LIVE") == "1":
        _open_stage9a_active(); return
    if str(route_name) in ["战斗", "竞技", "演习", "远征"] and OS.get_environment("JN_MAINLINE_R4_GM") == "1" and OS.get_environment("JN_R10C_STAGE7_LIVE") == "1":
        _open_stage9a_battle_hub(); return
    if str(route_name) in ["船坞", "建造", "商城", "商城招募"] and OS.get_environment("JN_MAINLINE_R4_GM") == "1" and OS.get_environment("JN_R10C_STAGE7_LIVE") == "1":
        _open_stage8c_shipyard(); return
    if route_name == "补充燃料" and _a5_ui_account != null and OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1":
        _open_stage7c_buy_energy_dialog()
        return
    if route_name == "培养" and OS.get_environment("JN_O13_STAGE93D6M_EXPLICIT_TEST")=="1":
        _open_hatch93_m()
        return
    if route_name=="编队":
        _open_a11o1a_formmain()
        return
    if route_name == "助手":
        _open_a11i_assistant()
        return
    if route_name == "装备":
        _open_a11f_fabaotabs()
        return
    if route_name == "舰娘":
        _open_a10x_cardtabs()
        return
    if status_label:
        status_label.text = "【%s】硬件已接入 · 新功能待安装" % route_name

func _load_native_fonts() -> void:
    if native_20_font == null and ResourceLoader.exists("res://legacy_res/UIFont/20haohan.fnt"):
        native_20_font = load("res://legacy_res/UIFont/20haohan.fnt")
    if native_30_font == null and ResourceLoader.exists("res://legacy_res/UIFont/30haohan.fnt"):
        native_30_font = load("res://legacy_res/UIFont/30haohan.fnt")
    if native_35_font == null and ResourceLoader.exists("res://legacy_res/UIFont/35haohan.fnt"):
        native_35_font = load("res://legacy_res/UIFont/35haohan.fnt")
    if native_time_font == null and ResourceLoader.exists("res://legacy_res/UIFont/shijian40hao.fnt"):
        native_time_font = load("res://legacy_res/UIFont/shijian40hao.fnt")

func _load_json_dict(path_value: String) -> Dictionary:
    if not FileAccess.file_exists(path_value):
        return {}
    var f: FileAccess = FileAccess.open(path_value, FileAccess.READ)
    if f == null:
        return {}
    var parsed: Variant = JSON.parse_string(f.get_as_text())
    if typeof(parsed) == TYPE_DICTIONARY:
        return parsed
    return {}

func _manifest_node_by_id(manifest: Dictionary, node_id: String) -> Dictionary:
    var raw_nodes: Variant = manifest.get("nodes", [])
    if typeof(raw_nodes) != TYPE_ARRAY:
        return {}
    var nodes: Array = raw_nodes
    for raw in nodes:
        if typeof(raw) == TYPE_DICTIONARY:
            var d: Dictionary = raw
            if str(d.get("id", "")) == node_id:
                return d
    return {}

func _manifest_node_by_asset_suffix(manifest: Dictionary, suffix_value: String) -> Dictionary:
    var raw_nodes: Variant = manifest.get("nodes", [])
    if typeof(raw_nodes) != TYPE_ARRAY:
        return {}
    var nodes: Array = raw_nodes
    for raw in nodes:
        if typeof(raw) == TYPE_DICTIONARY:
            var d: Dictionary = raw
            var asset: String = str(d.get("asset", ""))
            if asset.ends_with(suffix_value):
                return d
    return {}

func _manifest_rect(node: Dictionary) -> Rect2:
    var raw: Variant = node.get("godot_rect", {})
    if typeof(raw) != TYPE_DICTIONARY:
        return Rect2()
    var d: Dictionary = raw
    return Rect2(
        float(d.get("x", 0.0)),
        float(d.get("y", 0.0)),
        float(d.get("w", 0.0)),
        float(d.get("h", 0.0))
    )

func _manifest_anchor_point(node: Dictionary) -> Vector2:
    var raw: Variant = node.get("godot_anchor", {})
    if typeof(raw) != TYPE_DICTIONARY:
        return Vector2.ZERO
    var d: Dictionary = raw
    return Vector2(float(d.get("x", 0.0)), float(d.get("y", 0.0)))

func _manifest_xml_anchor(node: Dictionary) -> Vector2:
    var raw: Variant = node.get("anchor", {})
    if typeof(raw) != TYPE_DICTIONARY:
        return Vector2.ZERO
    var d: Dictionary = raw
    return Vector2(float(d.get("x", 0.0)), float(d.get("y", 0.0)))

func _rect_from_anchor_and_texture(node: Dictionary, tex: Texture2D) -> Rect2:
    if tex == null:
        return Rect2()
    var size_value: Vector2 = tex.get_size()
    var point: Vector2 = _manifest_anchor_point(node)
    var anchor: Vector2 = _manifest_xml_anchor(node)
    # Cocos anchor is measured from bottom-left.
    # Godot top-left Y = anchorPointY - (1-anchorY)*height.
    var pos_value := Vector2(
        point.x - anchor.x * size_value.x,
        point.y - (1.0 - anchor.y) * size_value.y
    )
    return Rect2(pos_value, size_value)

func _add_abs_texture(parent: Control, tex: Texture2D, rect: Rect2, z_value: int = 0) -> TextureRect:
    var r := TextureRect.new()
    r.texture = tex
    r.position = rect.position
    r.size = rect.size
    r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    r.mouse_filter = Control.MOUSE_FILTER_IGNORE
    r.z_index = z_value
    parent.add_child(r)
    return r

func _add_manifest_button(parent: Control, node_id: String, text_value: String, route_name: String, close_action: bool = false) -> TextureButton:
    var node: Dictionary = _manifest_node_by_id(legacy_playerinfo_manifest, node_id)
    var rect: Rect2 = _manifest_rect(node)
    var b := TextureButton.new()
    b.name = node_id

    var normal_path: String = ""
    if node_id == "idOk":
        normal_path = "UIPlay/PlayerInfo/btn_ok_normal.png"
        b.texture_pressed = _tex("UIPlay/PlayerInfo/btn_ok_disable.png")
    else:
        normal_path = "UIPlay/btn-2-nor.png"
        b.texture_pressed = _tex("UIPlay/btn-2-sel.png")

    b.texture_normal = _tex(normal_path)
    b.ignore_texture_size = true
    b.stretch_mode = TextureButton.STRETCH_SCALE
    b.position = rect.position
    b.size = rect.size
    b.z_index = 420
    if close_action:
        b.pressed.connect(_close_profile_popup)
    else:
        b.pressed.connect(func(): _hardware_action(route_name))
    parent.add_child(b)

    if not text_value.is_empty():
        var l := Label.new()
        l.text = text_value
        l.position = rect.position
        l.size = rect.size
        l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        if native_20_font != null:
            l.add_theme_font_override("font", native_20_font)
        l.add_theme_font_size_override("font_size", 20)
        l.mouse_filter = Control.MOUSE_FILTER_IGNORE
        l.z_index = 421
        parent.add_child(l)

    return b

func _open_profile_popup() -> void:
    if profile_popup != null:
        return

    _load_native_fonts()
    legacy_playerinfo_manifest = _load_json_dict("res://legacy_ui/generated/PlayerInfo/UIPlayerInfo.final.json")
    if legacy_playerinfo_manifest.is_empty():
        _hardware_action("PlayerInfo 翻译清单缺失")
        return

    profile_popup = Control.new()
    profile_popup.name = "PlayerInfoPopup"
    profile_popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    profile_popup.z_index = 400
    add_child(profile_popup)

    var dim := ColorRect.new()
    dim.color = Color(0.0, 0.0, 0.0, 0.42)
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    dim.mouse_filter = Control.MOUSE_FILTER_STOP
    profile_popup.add_child(dim)

    # Background is no longer manually positioned:
    # its final rect comes directly from the calibrated translator.
    var bg_node: Dictionary = _manifest_node_by_asset_suffix(legacy_playerinfo_manifest, "UIPlay/PlayerInfo/xinxidiban.png")
    var bg_rect: Rect2 = _manifest_rect(bg_node)
    _add_abs_texture(profile_popup, _tex("UIPlay/PlayerInfo/xinxidiban.png"), bg_rect, 410)

    # Dynamic avatar: XML has the exact anchor point but no static asset/size.
    # We use the current avatar texture size and reconstruct the rect from that anchor.
    var pi_cls = preload("res://scripts/original_brain/mainline_player_info_stage9i.gd")
    var avatar_node: Dictionary = _manifest_node_by_id(legacy_playerinfo_manifest, "idMasterHead")
    var avatar_tex: Texture2D = _tex(pi_cls.current_head_rel())
    if avatar_tex == null: avatar_tex = _tex("Cards/head/0.png")
    var av_tr: TextureRect = null
    if avatar_tex != null and not avatar_node.is_empty():
        var avatar_rect: Rect2 = _rect_from_anchor_and_texture(avatar_node, avatar_tex)
        av_tr = _add_abs_texture(profile_popup, avatar_tex, avatar_rect, 418)

    # Exact XML-translated buttons (100% untouched positions, wired to real ChangeNickname / ChangeHeadIcon!)
    var b_ren := _add_manifest_button(profile_popup, "idChangeCamp", "更换昵称", "昵称设置", false)
    var b_hd := _add_manifest_button(profile_popup, "idChangeHead", "更换头像", "头像设置", false)
    _add_manifest_button(profile_popup, "idOk", "", "关闭", true)

    _build_manifest_clock()

    if _a5_ui_account != null:
        var live_layer: Control = pi_cls.new()
        live_layer.call("attach_to_native_popup", profile_popup, _a5_ui_account, bg_rect, func():
            var nt: Texture2D = _tex(pi_cls.current_head_rel())
            if nt != null:
                if is_instance_valid(av_tr): av_tr.texture = nt
                var top_av: Node = find_child("idMasterHead", true, false)
                if top_av is TextureButton:
                    (top_av as TextureButton).texture_normal = nt
                    (top_av as TextureButton).texture_pressed = nt
                    (top_av as TextureButton).texture_hover = nt
            if is_instance_valid(headinfo_source_bindings) and headinfo_source_bindings.has_method("_refresh_from_gm"):
                headinfo_source_bindings.call("_refresh_from_gm", true)
        )
        if b_ren != null:
            for c in b_ren.pressed.get_connections(): b_ren.pressed.disconnect(c["callable"])
            b_ren.pressed.connect(func(): live_layer.call("open_change_nickname"))
        if b_hd != null:
            for c in b_hd.pressed.get_connections(): b_hd.pressed.disconnect(c["callable"])
            b_hd.pressed.connect(func(): live_layer.call("open_change_head"))


func _build_manifest_clock() -> void:
    # R0.7G: the clock is no longer a hand-authored Tween.
    # It consumes compiled original Cocos Timeline tracks + Wanjiaxinxi_A atlas.
    native_clock_runtime = TIMELINE_RUNTIME_SCRIPT.new()
    # R0.7G1 regression fix: PlayerInfo background lives around z=410, while
    # the R0.7F clock lived at z=422..425.  R0.7G left the runtime root at
    # z=0, so its children were rendered behind xinxidiban and looked missing.
    native_clock_runtime.z_index = 422
    profile_popup.add_child(native_clock_runtime)
    if not bool(native_clock_runtime.call("configure", legacy_playerinfo_manifest)):
        push_error("R0.7G PlayerInfo Timeline Runtime configure failed")


func _close_profile_popup() -> void:
    if native_clock_runtime != null:
        native_clock_runtime.queue_free()
        native_clock_runtime = null
    legacy_playerinfo_manifest = {}
    if profile_popup != null:
        profile_popup.queue_free()
        profile_popup = null

func _close_native_page() -> void:
    if _bottom_nav_hidden_flag: _set_bottom_nav_hidden(false)
    _o8b_cancel_pending()
    if is_instance_valid(_a11o1bb_shell_owner):
        _a11o1bb_restore_formbattle_shell(_a11o1bb_shell_owner)
    if is_instance_valid(_a11o2ba_formmain_owner):
        _a11o2ba_restore_formmain_shell(_a11o2ba_formmain_owner)
    if native_page_layer != null:
        if not native_page_layer.has_meta("t8j_receipt_only") and native_page_layer.has_method("release_normal_c"):
            native_page_layer.call("release_normal_c")
        if not native_page_layer.has_meta("t8j_receipt_only") and native_page_layer.has_method("release_fight_audio_b1"):
            var audio_release: Dictionary=native_page_layer.call("release_fight_audio_b1")
            print("93D6T7CH1_AUDIO_RELEASE "+JSON.stringify(audio_release))
        native_page_layer.queue_free()
        native_page_layer = null
func _begin_native_page(title_text: String) -> Control:
    _close_native_page()
    _load_native_fonts()

    native_page_layer = Control.new()
    native_page_layer.name = "NativePage_" + title_text
    native_page_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    native_page_layer.z_index = 300
    add_child(native_page_layer)

    var cover := ColorRect.new()
    cover.color = Color("#063d58")
    cover.position = Vector2(0, 84)
    cover.size = Vector2(640, 970)
    cover.mouse_filter = Control.MOUSE_FILTER_STOP
    native_page_layer.add_child(cover)

    # UIWinBackBase: mid panel + title + ornament + back
    var mid := NinePatchRect.new()
    mid.texture = _tex("UIPlay/beijing-mid.png")
    mid.position = Vector2(0, 84)
    mid.size = Vector2(640, 970)
    mid.patch_margin_left = 45
    mid.patch_margin_right = 45
    mid.patch_margin_top = 45
    mid.patch_margin_bottom = 45
    native_page_layer.add_child(mid)

    var title_bg := TextureRect.new()
    title_bg.texture = _tex("UIPlay/beijing-title.png")
    title_bg.position = Vector2(129, 84)
    title_bg.size = Vector2(382, 58)
    title_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    title_bg.stretch_mode = TextureRect.STRETCH_SCALE
    native_page_layer.add_child(title_bg)

    var hanger := TextureRect.new()
    hanger.texture = _tex("UIDec/zs_diaojia.png")
    hanger.position = Vector2(4, 132)
    hanger.size = Vector2(631, 36)
    hanger.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    hanger.stretch_mode = TextureRect.STRETCH_SCALE
    native_page_layer.add_child(hanger)

    var back := TextureButton.new()
    back.texture_normal = _tex("UIPlay/btn-back.png")
    back.ignore_texture_size = true
    back.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
    back.position = Vector2(22.5, 91)
    back.size = Vector2(65, 72)
    back.pressed.connect(_close_native_page)
    native_page_layer.add_child(back)

    var title := Label.new()
    title.text = title_text
    title.position = Vector2(175, 89)
    title.size = Vector2(290, 48)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    if native_30_font != null:
        title.add_theme_font_override("font", native_30_font)
    title.add_theme_font_size_override("font_size", 30)
    title.mouse_filter = Control.MOUSE_FILTER_IGNORE
    native_page_layer.add_child(title)

    return native_page_layer

func _open_mail_shell() -> void:
    if OS.get_environment("JN_MAINLINE_R4_GM") == "1" and OS.get_environment("JN_R10C_STAGE7_LIVE") == "1" and _a5_ui_account != null:
        if is_instance_valid(native_page_layer) or is_instance_valid(profile_popup): return
        var page: Control = preload("res://scripts/original_brain/mainline_mail_stage8a.gd").new()
        if not page.call("configure", _a5_ui_account):
            page.free(); return
        native_page_layer = page
        add_child(page)
        _a11o2ba_enter_formmain_shell(page)
        page.connect("close_requested", func():
            if native_page_layer == page: _close_native_page()
        )
        return
    var page := _begin_native_page("邮    件")

    # UIMailList.xml + UIMailListCell.xml 的硬件层。
    var y: float = 190.0
    for i in range(5):
        var cell := TextureButton.new()
        cell.texture_normal = _tex("UICellBack/cellBack_Style2_nor.png")
        cell.texture_pressed = _tex("UICellBack/cellBack_sel_hui.png")
        cell.ignore_texture_size = true
        cell.stretch_mode = TextureButton.STRETCH_SCALE
        cell.position = Vector2(25, y + float(i) * 137.0)
        cell.size = Vector2(589, 131)
        cell.tooltip_text = "邮件槽位 %d（数据待 MailService 接入）" % (i + 1)
        cell.pressed.connect(func(): _hardware_action("邮件详情"))
        page.add_child(cell)

    var page_bar := TextureRect.new()
    page_bar.texture = _tex("UIPlay/CardList/page.png")
    page_bar.position = Vector2(252, 900)
    page_bar.size = Vector2(136, 45)
    page_bar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    page_bar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    page.add_child(page_bar)

func _open_guild_shell() -> void:
    if OS.get_environment("JN_MAINLINE_R4_GM") == "1" and OS.get_environment("JN_R10C_STAGE7_LIVE") == "1" and _a5_ui_account != null:
        _open_stage9f_guild(); return
    var page := _begin_native_page("公    会")

    # UISociatyManage.xml: 原版四页签
    var hanger := TextureRect.new()
    hanger.texture = _tex("UIPlay/FormMain/FormMain_diao.png")
    hanger.position = Vector2(0, 202)
    hanger.size = Vector2(640, 194)
    hanger.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    hanger.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    page.add_child(hanger)

    var tabs: Array = [
        {"name":"公会","x":79.0},
        {"name":"成员","x":200.0},
        {"name":"活动","x":321.0},
        {"name":"商店","x":442.0}
    ]
    for raw in tabs:
        var d: Dictionary = raw
        var b := TextureButton.new()
        b.texture_normal = _tex("UIPlay/tab-nor.png")
        b.texture_pressed = _tex("UIPlay/tab-sel.png")
        b.texture_hover = _tex("UIPlay/tab-sel.png")
        b.ignore_texture_size = true
        b.stretch_mode = TextureButton.STRETCH_SCALE
        b.position = Vector2(float(d["x"]), 178)
        b.size = Vector2(118, 61)
        var route_name: String = str(d["name"])
        b.pressed.connect(func(): _hardware_action("公会/" + route_name))
        page.add_child(b)

        var l := Label.new()
        l.text = route_name
        l.position = b.position
        l.size = b.size
        l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        if native_35_font != null:
            l.add_theme_font_override("font", native_35_font)
        l.add_theme_font_size_override("font_size", 35)
        l.mouse_filter = Control.MOUSE_FILTER_IGNORE
        page.add_child(l)

    var rank := TextureButton.new()
    rank.texture_normal = _tex("UIPlay/Sociaty/rank_normal.png")
    rank.texture_pressed = _tex("UIPlay/Sociaty/rank_hover.png")
    rank.ignore_texture_size = true
    rank.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
    rank.position = Vector2(510, 96)
    rank.size = Vector2(129, 111)
    rank.pressed.connect(func(): _hardware_action("公会排行榜"))
    page.add_child(rank)

func _open_market_shell() -> void:
    if OS.get_environment("JN_MAINLINE_R4_GM") == "1" and OS.get_environment("JN_R10C_STAGE7_LIVE") == "1" and _a5_ui_account != null:
        if is_instance_valid(native_page_layer) or is_instance_valid(profile_popup): return
        var page: Control = preload("res://scripts/original_brain/mainline_market_stage8c.gd").new()
        if not page.call("configure", _a5_ui_account): page.free(); return
        native_page_layer = page; add_child(page); _a11o2ba_enter_formmain_shell(page)
        page.connect("close_requested", func(): if native_page_layer == page: _close_native_page())
        return
    _close_native_page()
    native_page_layer = Control.new()
    native_page_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    native_page_layer.z_index = 300
    add_child(native_page_layer)

    var bg := TextureRect.new()
    bg.texture = _tex("UIPlay/Market/shouchongBg.png")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    bg.stretch_mode = TextureRect.STRETCH_SCALE
    bg.mouse_filter = Control.MOUSE_FILTER_STOP
    native_page_layer.add_child(bg)

    var back := TextureButton.new()
    back.texture_normal = _tex("UIPlay/btn-back.png")
    back.ignore_texture_size = true
    back.position = Vector2(18, 86)
    back.size = Vector2(65, 72)
    back.pressed.connect(_close_native_page)
    native_page_layer.add_child(back)

# R0.10A ---------------------------------------------------------------------
# First-door manual reconstruction: SignIn.
# Source truth:
#   UISignIn.xml / UISignIn.lua
#   UISignInCell.xml / UISignInCell.lua
#   UIMaterialItemBase.xml / .lua
# We deliberately do NOT route this through the generic R0.8 renderer.

func _signin_days_in_month(year_value: int, month_value: int) -> int:
    if month_value == 2:
        var leap: bool = (year_value % 400 == 0) or (year_value % 4 == 0 and year_value % 100 != 0)
        return 29 if leap else 28
    if month_value == 4 or month_value == 6 or month_value == 9 or month_value == 11:
        return 30
    return 31

func _signin_texture(parent: Control, path_value: String, pos_value: Vector2, size_value: Vector2, z_value: int = 0) -> TextureRect:
    var r := TextureRect.new()
    r.texture = _tex(path_value)
    r.position = pos_value
    r.size = size_value
    r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    r.mouse_filter = Control.MOUSE_FILTER_IGNORE
    r.z_index = z_value
    parent.add_child(r)
    return r

func _signin_exact_sprite(parent: Control, node_name: String, asset_path: String, center: Vector2, z_value: int = 0, visible_value: bool = true) -> TextureRect:
    var r := TextureRect.new()
    r.name = node_name
    r.texture = _tex(asset_path)
    if r.texture != null:
        r.size = r.texture.get_size()
    r.position = center - r.size * 0.5
    r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    r.mouse_filter = Control.MOUSE_FILTER_IGNORE
    r.z_index = z_value
    r.visible = visible_value
    parent.add_child(r)
    return r

func _signin_marker(parent: Control, node_name: String, z_value: int = 0, visible_value: bool = false) -> Control:
    var n := Control.new()
    n.name = node_name
    n.z_index = z_value
    n.visible = visible_value
    n.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(n)
    return n

func _signin_make_reward(row_menu: Control, day_index: int, center_x: float, current_day: int) -> void:
    # Source: UISignInCell -> same-folder SignIn/UIMaterialItemBase -> /Model/Play/UISimpleItemBase.
    # Keep Content=110x110 + Scale=0.8 instead of flattening it into an 88x88 substitute.
    var item := TextureButton.new()
    item.name = "SignInDay%02d" % day_index
    item.texture_normal = _virtual_hitbox_texture()
    item.ignore_texture_size = true
    item.stretch_mode = TextureButton.STRETCH_SCALE
    item.position = Vector2(center_x - 55.0, -9.0)
    item.size = Vector2(110.0, 110.0)
    item.pivot_offset = Vector2(55.0, 55.0)
    item.scale = Vector2(0.8, 0.8)
    item.tooltip_text = "签到第 %d 天奖励槽" % day_index
    row_menu.add_child(item)

    # /Model/Play/UISimpleItemBase.xml
    _signin_exact_sprite(item, "idBack", "UIPlay/110x110card.png", Vector2(55, 55), 0, true)
    _signin_marker(item, "idGround", 0, true)
    _signin_marker(item, "idHeadImage", 0, true)
    _signin_exact_sprite(item, "idGod", "UIPlay/110x110cover.png", Vector2(55, 55), 0, false)
    _signin_marker(item, "idColor", 0, true)
    _signin_marker(item, "idRecipe", 0, true)
    _signin_marker(item, "idName", 0, false)
    _signin_marker(item, "idCount", 0, false)
    _signin_marker(item, "idNum", 0, true)
    _signin_marker(item, "idItemQuantity", 1, false)
    _signin_marker(item, "idQuantity", 1, false)

    # Model/Play/SignIn/UIMaterialItemBase.xml (local inheritance target).
    _signin_exact_sprite(item, "idCover", "UIPlay/SignIn/cell-back.png", Vector2(53.5, 55), 2, day_index < current_day)
    _signin_exact_sprite(item, "idCellBack", "UIPlay/SignIn/cell-back.png", Vector2(55, 55), -1, false)
    _signin_marker(item, "idMulti", 0, false)
    _signin_exact_sprite(item, "idTaken", "UIPlay/SignIn/taken.png", Vector2(55, 55), 3, day_index < current_day)
    var can_take := _signin_exact_sprite(item, "idCanTake", "UIPlay/SignIn/enabled.png", Vector2(55, 55), 1, day_index == current_day)
    _signin_marker(item, "idSelfQuantity", 1, false)
    var action_bg := _signin_marker(item, "idActionBg", 1, day_index == 3 or day_index == 7)
    action_bg.set_meta("timeline", "Model/Play/Effect/TLKuang_kapaitouxiangkuang_AEx")

    if day_index == 3 or day_index == 7:
        var badge_path: String = "UIPlay/SignIn/disantian.png" if day_index == 3 else "UIPlay/SignIn/diqitian.png"
        var badge_tex = _tex(badge_path)
        if badge_tex != null:
            var badge := TextureRect.new()
            badge.name = "idDayBg"
            badge.texture = badge_tex
            badge.size = badge_tex.get_size()
            badge.position = Vector2(95, 9) - badge.size * 0.5
            badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
            badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
            badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
            badge.z_index = 10
            item.add_child(badge)
    else:
        _signin_marker(item, "idDayBg", 10, false)


func _open_signin_shell() -> void:
    if _a5_ui_account!=null and OS.get_environment("JN_O11A9_EXPLICIT_TEST")=="1" and not (OS.get_environment("JN_MAINLINE_R9_ROUTE_FIX")=="1" and OS.get_environment("JN_MAINLINE_R4_GM")=="1"): return
    _close_native_page()
    _load_native_fonts()

    native_page_layer = Control.new()
    native_page_layer.name = "NativePage_SignIn_R010A"
    native_page_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    native_page_layer.z_index = 300
    add_child(native_page_layer)

    # UISignIn.xml outer Layer.
    # Application.lua proves design height is adaptive: 640x960 .. 640x1138.
    # On this current 640x1138 host: h=100%-316 => 822, bottom=83,
    # therefore Godot top=233 and bottom=1055.
    # Its huge idDiBtn acts as the click-blocking dim layer.
    var dim := ColorRect.new()
    dim.color = Color(0.025, 0.10, 0.14, 0.70)
    dim.position = Vector2(0, 0)
    dim.size = Vector2(640, 1055)
    dim.mouse_filter = Control.MOUSE_FILTER_STOP
    native_page_layer.add_child(dim)

    # UIWinBackBase inherits the 640x644 SignIn Layer. Parent-relative top
    # coordinates stay fixed; only percentage-derived heights use the 960 design stage.
    var mid := NinePatchRect.new()
    mid.texture = _tex("UIPlay/beijing-mid.png")
    var signin_layer_h: float = COCOS_LAYOUT_COMPAT.eval_axis("100%-316", CANVAS_H)
    mid.position = Vector2(0, CANVAS_H - 83.0 - signin_layer_h)
    mid.size = Vector2(640, signin_layer_h)
    mid.patch_margin_left = 45
    mid.patch_margin_right = 45
    mid.patch_margin_top = 45
    mid.patch_margin_bottom = 45
    mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
    native_page_layer.add_child(mid)

    var title_bg := _signin_texture(native_page_layer, "UIPlay/beijing-title.png", Vector2(129, 174), Vector2(382, 58), 2)
    title_bg.stretch_mode = TextureRect.STRETCH_SCALE
    _signin_texture(native_page_layer, "UIDec/zs_diaojia.png", Vector2(4.5, 227), Vector2(631, 36), 3)

    var back := TextureButton.new()
    back.name = "idWinClose_SignIn"
    back.texture_normal = _tex("UIPlay/btn-back.png")
    back.ignore_texture_size = true
    back.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
    back.position = Vector2(22.5, 167)
    back.size = Vector2(65, 72)
    back.z_index = 10
    back.pressed.connect(_close_native_page)
    native_page_layer.add_child(back)

    var now: Dictionary = Time.get_date_dict_from_system()
    var year_value: int = int(now.get("year", 2026))
    var month_value: int = int(now.get("month", 1))
    var current_day: int = int(now.get("day", 1))
    if _a5_ui_account!=null and OS.get_environment("JN_MAINLINE_R4_GM")!="1":
        year_value=2026;month_value=11;current_day=3
    var days: int = _signin_days_in_month(year_value, month_value)
    var rows: int = 7 if days >= 31 else 6

    var title := Label.new()
    title.name = "labTitle_SignIn"
    title.text = "%d月签到奖励" % month_value
    title.position = Vector2(180, 182)
    title.size = Vector2(290, 48)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    if native_30_font != null:
        title.add_theme_font_override("font", native_30_font)
    title.add_theme_font_size_override("font_size", 30)
    title.mouse_filter = Control.MOUSE_FILTER_IGNORE
    title.z_index = 11
    native_page_layer.add_child(title)

    # UISignIn.xml Scale9Sprite: h=100%-50, resolved against UISignIn's immediate parent Content.
    var inner := NinePatchRect.new()
    inner.name = "SignInInnerScale9"
    inner.texture = _tex("UIPlay/k-scale.png")
    inner.position = Vector2(26, 263)
    inner.size = Vector2(590, COCOS_LAYOUT_COMPAT.eval_axis("100%-50", signin_layer_h))
    inner.patch_margin_left = 35
    inner.patch_margin_right = 35
    inner.patch_margin_top = 35
    inner.patch_margin_bottom = 35
    inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
    inner.z_index = 4
    native_page_layer.add_child(inner)

    # LuaTableView: ViewSize h=100%-70 resolved against UISignIn layer.
    # UISignInCell Content is intentionally 666px while CellSize/ViewSize are 640px.
    # Cocos keeps the template left-aligned and clips its right-side overflow; do NOT center it.
    var scroll := ScrollContainer.new()
    scroll.name = "idItemView"
    scroll.position = Vector2(-3, 273)
    scroll.size = Vector2(640, COCOS_LAYOUT_COMPAT.eval_axis("100%-70", signin_layer_h))
    scroll.z_index = 5
    native_page_layer.add_child(scroll)

    var content := Control.new()
    content.name = "SignInRows"
    content.custom_minimum_size = Vector2(640, float(rows * 116))
    content.size = Vector2(640, float(rows * 116))
    scroll.add_child(content)

    var item_centers: Array = [94.0, 210.0, 326.0, 442.0, 558.0]
    var day_index: int = 1
    for row_index in range(rows):
        var row := Control.new()
        row.name = "SignInRow%02d" % (row_index + 1)
        row.position = Vector2(0, float(row_index * 116))
        row.size = Vector2(666, 116)
        content.add_child(row)

        # UISignInCell/idLayer: Content 666x108, Pos LeftBottom(0,0) inside Cell 666x116.
        var id_layer := Control.new()
        id_layer.name = "idLayer_Row%02d" % (row_index + 1)
        id_layer.position = Vector2(0, 8)
        id_layer.size = Vector2(666, 108)
        row.add_child(id_layer)

        # Preserve the real Menu parent. MenuItems remain logical 110x110 with Scale=.8.
        var menu := Control.new()
        menu.name = "Menu_Row%02d" % (row_index + 1)
        menu.position = Vector2.ZERO
        menu.size = Vector2(666, 108)
        id_layer.add_child(menu)

        for center_raw in item_centers:
            if day_index > days:
                break
            _signin_make_reward(menu, day_index, float(center_raw), current_day)
            day_index += 1

        # idline is a sibling of Menu under idLayer.
        # Cocos y=6, Anchor(0,0), parent h=108, line h=2 -> Godot local top y=100.
        var line_tex = _tex("UIPlay/line2.png")
        if line_tex != null:
            var line := TextureRect.new()
            line.name = "idline_Row%02d" % (row_index + 1)
            line.texture = line_tex
            line.position = Vector2(36, 100)
            line.size = line_tex.get_size()
            line.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
            line.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
            line.mouse_filter = Control.MOUSE_FILTER_IGNORE
            id_layer.add_child(line)

    if status_label:
        status_label.text = ""
    # A6: bind original SignInRewards2 data to the existing A4 hierarchy.
    # This adapter owns local SaveService behavior without altering other pages.
    var a6_runtime: Node
    if _a5_ui_account!=null:
        a6_runtime=preload("res://scripts/original_brain/original_a5_signin_runtime_stage91a5.gd").new()
        a6_runtime.call("set_test_owner",_a5_ui_account)
    else:
        a6_runtime=R010A6_SIGNIN_RUNTIME.new()
    a6_runtime.name = "R010A6_SignInRuntime"
    native_page_layer.add_child(a6_runtime)
    a6_runtime.call("configure", native_page_layer)


# A11O7C: no automatic attach to actual player files; explicit isolated session only.
var _o7c_session: RefCounted
var _o7c_last_status: Dictionary={}
func bind_o7c_isolated_journal(path: String,level: int,roster_ids: Array) -> bool:
    if _fe_bridge!=null: return false
    if is_instance_valid(native_page_layer) or _o7d_writer!=null: return false
    var reader: RefCounted=preload("res://scripts/original_brain/original_equipment_ui_bridge_stage87c.gd").new()
    if not reader.call("attach",path,level,roster_ids): return false
    _o7c_session=reader
    _o7c_last_status={"ok":true,"scope":"ISOLATED_RESOURCE_JOURNAL_UI_READONLY","gameplay_authorized":false}
    return true
func detach_o7c_isolated_journal() -> bool:
    if _fe_bridge!=null: return detach_o9fe_test_account()
    if is_instance_valid(native_page_layer): return false
    if _o8b_gate!=null:
        if not _o8b_gate.call("close_session"): return false
        _o8b_gate=null; _o8b_ticket={}; _o8b_last={}
    _o7d_disconnect()
    _o7c_session=null; _o7c_last_status={}; return true
func _o7c_read_for_entry() -> Dictionary:
    if _o7c_session==null: return {}
    var state: Dictionary=_o7c_session.call("read_state")
    if _fe_bridge!=null and state.get("ok",false): _o7d_generation=int(state["generation"])
    _o7c_last_status={"ok":state.get("ok",false),"generation":state.get("generation",0),"reason":state.get("reason",""),"scope":"ISOLATED_RESOURCE_JOURNAL_UI_READONLY","gameplay_authorized":false}
    if not state.get("ok",false): print("A11O7C_UI_ENTRY_BLOCKED "+JSON.stringify(_o7c_last_status))
    return state

# A11O7D: opt-in isolated publication subscription. Ordinary O7C sessions
# keep their already-certified pinned-on-entry behavior.
const O7DWriter=preload("res://scripts/original_brain/original_equipment_event_journal_stage87d.gd")
var _o7d_writer: RefCounted
var _o7d_generation: int=0
var _o7d_last: Dictionary={}
var _o7d_refreshes: int=0
func bind_o7d_isolated_journal(writer: RefCounted,level: int,roster_ids: Array) -> bool:
    if writer==null or writer.get_script()!=O7DWriter or _o7c_session!=null or _o7d_writer!=null or is_instance_valid(native_page_layer): return false
    var path: String=str(writer.get("_root"))
    if not bind_o7c_isolated_journal(path,level,roster_ids): return false
    _o7d_generation=int(_o7c_session.get("_generation"))
    _o7d_refreshes=0
    _o7d_last={"ok":true,"generation":_o7d_generation,"scope":"ISOLATED_COMMIT_EVENT_ONLY","master_blocked":14}
    _o7d_writer=writer
    if writer.connect("committed",Callable(self,"_o7d_on_commit"))!=OK:
        _o7d_disconnect(); _o7c_session=null; _o7c_last_status={}; return false
    return true
func _o7d_disconnect() -> void:
    if _o7d_writer!=null and _o7d_writer.is_connected("committed",Callable(self,"_o7d_on_commit")):
        _o7d_writer.disconnect("committed",Callable(self,"_o7d_on_commit"))
    _o7d_writer=null; _o7d_generation=0; _o7d_last={}; _o7d_refreshes=0
func _o7d_block(reason: String) -> void:
    _o7d_last={"ok":false,"reason":reason,"scope":"ISOLATED_COMMIT_EVENT_ONLY","master_blocked":14}
    print("A11O7D_REFRESH_BLOCKED "+JSON.stringify(_o7d_last))
    # No fallback to stale receipt. Only close a scoped page, not unrelated UI.
    if is_instance_valid(native_page_layer) and native_page_layer.has_meta("o7c_generation"):
        native_page_layer.hide(); _close_native_page()
func _o7d_on_commit(generation: int,token: String,events: Array) -> void:
    if _o7d_writer==null or _o7c_session==null or generation<=_o7d_generation: return
    var state: Dictionary=_o7c_read_for_entry()
    if not state.get("ok",false) or int(state.get("generation",0))!=generation or str(state.get("token",""))!=token:
        _o7d_block("PUBLISHED_STATE_WITNESS_MISMATCH"); return
    _o7d_generation=generation
    _o7d_last={"ok":true,"generation":generation,"events":events.duplicate(true),"scope":"ISOLATED_COMMIT_EVENT_ONLY","master_blocked":14,"action":"NO_SCOPED_PAGE","actual_master_dispatch":false}
    var page: Control=native_page_layer
    if not is_instance_valid(page) or not page.has_meta("o7c_generation"): return
    if int(page.get_meta("o7c_generation",0))==generation: return
    if not page.has_method("refresh_o7d_state") or not bool(page.call("refresh_o7d_state",state,events)):
        _o7d_block("SCOPED_PAGE_REFRESH_REJECTED"); return
    _o7d_refreshes+=1
    _o7d_last["action"]="REFRESHED_SAME_PAGE"
    print("A11O7D_REFRESH "+JSON.stringify(_o7d_last))

# A11O8B: explicit detached UI-intent owner. No real transport or auto-ACK.
const O8BGate=preload("res://scripts/original_brain/original_equipment_request_gate_stage88.gd")
var _o8b_gate: RefCounted
var _o8b_ticket: Dictionary={}
var _o8b_last: Dictionary={}
func bind_o8b_isolated_journal(writer: RefCounted,level: int,roster_ids: Array) -> bool:
    if _fe_bridge!=null: return false
    if _o8b_gate!=null: return false
    var gate: RefCounted=O8BGate.new()
    if not gate.call("open_session",writer): return false
    if not bind_o7d_isolated_journal(writer,level,roster_ids):
        gate.call("close_session"); return false
    _o8b_gate=gate; _o8b_ticket={}; _o8b_last={}
    return true
func _o8b_denied(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"published":false,"gameplay_authorized":false,"master_blocked":14}
func o8b_pending_request() -> Dictionary:
    if _fe_bridge!=null: return _fe_bridge.call("pending_for_ui")
    if _o8b_gate==null or not _o8b_gate.call("has_pending"):
        _o8b_ticket={}; return {}
    return _o8b_ticket.duplicate(true)
func _o8b_cancel_pending() -> void:
    if _fe_bridge!=null: return # account owns issued request
    if _o8b_gate!=null and not _o8b_ticket.is_empty():
        _o8b_gate.call("cancel",str(_o8b_ticket["ticket"]))
    _o8b_ticket={}
func _o8b_begin_from_form(page: Control,intent: Dictionary) -> Dictionary:
    if _o8b_gate==null and (_fe_bridge==null or not _fe_bridge.call("form_enabled")): return _o8b_denied("NO_EXPLICIT_UI_SESSION")
    if not is_instance_valid(page) or page!=native_page_layer or page.is_queued_for_deletion() or not page.is_visible_in_tree() or page.get_script()!=preload("res://scripts/original_brain/original_formal_formmain_stage81b.gd"):
        return _o8b_denied("FORM_OWNER_MISMATCH")
    if intent.get("status")!="PREVIEW_ONLY" or intent.get("gameplay_authorized",true) or intent.get("session_started",true) or not intent.get("code") in [1056,1077] or intent.get("dest")!=122:
        return _o8b_denied("UNSUPPORTED_OR_BLOCKED_INTENT")
    var packet: Dictionary=intent.get("packet",{})
    var card: Dictionary=page.call("_wearing_card")
    var state: Dictionary=page.get("_o7c_state")
    if state.get("scope")!="ISOLATED_RESOURCE_JOURNAL_UI_READONLY" or state.get("master_blocked")!=14 or state.get("gameplay_authorized",true) or packet.get("m_card_inst_id")!=card.get("iid") or state.get("generation")!=page.get_meta("o7c_generation",0) or state.get("generation")!=_o7d_generation:
        return _o8b_denied("FORM_STATE_MISMATCH")
    var tx: String="o8b:"+Crypto.new().generate_random_bytes(16).hex_encode()
    if _fe_bridge!=null:
        if not page.call("_wearing_main_mode"): return _o8b_denied("FEC_FORM_MODE")
        var fe_result: Dictionary=_fe_bridge.call("issue_form",page,tx,int(intent["code"]),packet,int(state["generation"]),str(state["token"]))
        _o8b_last={"ok":fe_result.get("ok",false),"reason":fe_result.get("reason","REQUEST_PENDING"),"code":intent["code"],"generation":state["generation"],"published":false}
        return fe_result
    var result: Dictionary=_o8b_gate.call("begin",tx,int(intent["code"]),122,packet,int(state["generation"]),str(state["token"]))
    if result.get("ok",false): _o8b_ticket=result.duplicate(true)
    _o8b_last={"ok":result.get("ok",false),"reason":result.get("reason","REQUEST_PENDING"),"code":intent["code"],"generation":state["generation"],"published":false}
    print("A11O8B_UI_REQUEST "+JSON.stringify(_o8b_last))
    return result
# Only an explicit detached caller can deliver a response. No button calls this.
func o8b_accept_isolated_response(ticket: String,code: int,dest: int,response_code: int,body: Variant=null) -> Dictionary:
    if _fe_bridge!=null: return _fe_accept(ticket,code,dest,response_code,body)
    if _o8b_gate==null or not is_instance_valid(native_page_layer) or _o8b_ticket.is_empty(): return _o8b_denied("NO_UI_PENDING_REQUEST")
    var receipt: Dictionary=_o8b_gate.call("accept",ticket,code,dest,response_code,body)
    if not _o8b_gate.call("has_pending"): _o8b_ticket={}
    return receipt

# A11O8C shares the existing O8B root-owned request session. No auto-ACK.
func _o8c_begin_from_list(page: Control,child: Control,intent: Dictionary) -> Dictionary:
    if _o8b_gate==null and _fe_bridge==null: return _o8b_denied("NO_EXPLICIT_UI_SESSION")
    if not is_instance_valid(page) or page!=native_page_layer or page.is_queued_for_deletion() or not page.is_visible_in_tree() or page.get_script()!=preload("res://scripts/original_brain/original_formal_fabaotabs_stage72.gd"):
        return _o8b_denied("LIST_OWNER_MISMATCH")
    if not page.call("_o8c_validate_child_intent",child,intent): return _o8b_denied("LIST_CHILD_INTENT_MISMATCH")
    var state: Dictionary=page.get("_o7c_state")
    if state.get("scope")!="ISOLATED_RESOURCE_JOURNAL_UI_READONLY" or state.get("master_blocked")!=14 or state.get("gameplay_authorized",true) or state.get("generation")!=page.get_meta("o7c_generation",0) or state.get("generation")!=_o7d_generation:
        return _o8b_denied("LIST_STATE_MISMATCH")
    var tx: String="o8c:"+Crypto.new().generate_random_bytes(16).hex_encode()
    if _fe_bridge!=null:
        var fe_result: Dictionary=_fe_bridge.call("issue_enhance",page,tx,int(intent["code"]),intent["packet"],int(state["generation"]),str(state["token"]))
        _o8b_last={"ok":fe_result.get("ok",false),"reason":fe_result.get("reason","REQUEST_PENDING"),"code":intent["code"],"generation":state["generation"],"published":false}
        return fe_result
    var result: Dictionary=_o8b_gate.call("begin",tx,int(intent["code"]),122,intent["packet"],int(state["generation"]),str(state["token"]))
    if result.get("ok",false): _o8b_ticket=result.duplicate(true)
    _o8b_last={"ok":result.get("ok",false),"reason":result.get("reason","REQUEST_PENDING"),"code":intent["code"],"generation":state["generation"],"published":false}
    print("A11O8C_UI_REQUEST "+JSON.stringify(_o8b_last))
    return result

# O8D: current sale tab, source quote and confirmation are validated again.
func _o8d_begin_from_sale(page: Control,confirmed: bool) -> Dictionary:
    if _o8b_gate==null and (_fe_bridge==null or not _fe_bridge.call("extra_enabled")): return _o8b_denied("NO_EXPLICIT_UI_SESSION")
    if not is_instance_valid(page) or page!=native_page_layer or page.is_queued_for_deletion() or not page.is_visible_in_tree() or page.get_script()!=preload("res://scripts/original_brain/original_formal_fabaotabs_stage72.gd"):
        return _o8b_denied("SALE_OWNER_MISMATCH")
    var state: Dictionary=page.get("_o7c_state")
    if state.get("scope")!="ISOLATED_RESOURCE_JOURNAL_UI_READONLY" or state.get("master_blocked")!=14 or state.get("gameplay_authorized",true) or state.get("generation")!=page.get_meta("o7c_generation",0) or state.get("generation")!=_o7d_generation:
        return _o8b_denied("SALE_STATE_MISMATCH")
    var packet: Dictionary=page.call("_o8d_sale_packet",confirmed)
    if packet.is_empty(): return _o8b_denied("SALE_SELECTION_OR_CONFIRMATION_MISMATCH")
    var tx: String="o8d:"+Crypto.new().generate_random_bytes(16).hex_encode()
    if _fe_bridge!=null:
        var fe_result: Dictionary=_fe_bridge.call("issue_sale",page,tx,packet,int(state["generation"]),str(state["token"]))
        _o8b_last={"ok":fe_result.get("ok",false),"reason":fe_result.get("reason","REQUEST_PENDING"),"code":1065,"generation":state["generation"],"published":false}
        return fe_result
    var result: Dictionary=_o8b_gate.call("begin",tx,1065,122,packet,int(state["generation"]),str(state["token"]))
    if result.get("ok",false): _o8b_ticket=result.duplicate(true)
    _o8b_last={"ok":result.get("ok",false),"reason":result.get("reason","REQUEST_PENDING"),"code":1065,"generation":state["generation"],"published":false}
    print("A11O8D_UI_REQUEST "+JSON.stringify(_o8b_last))
    return result

# O8F: reuse root-owned O8B session and existing O7D journal, never auto-ACK.
func _o8f_list_session_ready(page: Control) -> bool:
    return (_o8b_gate!=null or (_fe_bridge!=null and _fe_bridge.call("make_enabled"))) and is_instance_valid(page) and page==native_page_layer and not page.is_queued_for_deletion() and page.is_visible_in_tree() and page.get_script()==preload("res://scripts/original_brain/original_formal_fabaotabs_stage72.gd")
func _o8f_begin_from_make(page: Control,child: Control) -> Dictionary:
    if not _o8f_list_session_ready(page): return _o8b_denied("MAKE_OWNER_MISMATCH")
    var state: Dictionary=page.get("_o7c_state")
    if state.get("scope")!="ISOLATED_RESOURCE_JOURNAL_UI_READONLY" or state.get("master_blocked")!=14 or state.get("gameplay_authorized",true) or state.get("generation")!=page.get_meta("o7c_generation",0) or state.get("generation")!=_o7d_generation:
        return _o8b_denied("MAKE_STATE_MISMATCH")
    var packet: Dictionary=page.call("_o8f_make_packet",child)
    if packet.is_empty(): return _o8b_denied("MAKE_CHILD_OR_RECIPE_MISMATCH")
    var tx: String="o8f:"+Crypto.new().generate_random_bytes(16).hex_encode()
    if _fe_bridge!=null:
        var fe_result: Dictionary=_fe_bridge.call("issue_make",page,tx,packet,int(state["generation"]),str(state["token"]))
        _o8b_last={"ok":fe_result.get("ok",false),"reason":fe_result.get("reason","REQUEST_PENDING"),"code":1059,"generation":state["generation"],"published":false}
        return fe_result
    var result: Dictionary=_o8b_gate.call("begin",tx,1059,122,packet,int(state["generation"]),str(state["token"]))
    if result.get("ok",false): _o8b_ticket=result.duplicate(true)
    _o8b_last={"ok":result.get("ok",false),"reason":result.get("reason","REQUEST_PENDING"),"code":1059,"generation":state["generation"],"published":false}
    print("A11O8F_UI_REQUEST "+JSON.stringify(_o8b_last))
    return result

# O8GDAA: separate assistant page ownership. Never authorize ordinary list via this route.
func _o8gdaa_session_ready(page: Control) -> bool:
    return (_o8b_gate!=null or (_fe_bridge!=null and _fe_bridge.call("assistant_enabled"))) and is_instance_valid(page) and page==native_page_layer and not page.is_queued_for_deletion() and page.is_visible_in_tree() and page.get_script()==preload("res://scripts/original_brain/original_formal_assistant_list_stage75.gd")
func _o8gdaa_begin_from_assistant(page: Control,child: Control) -> Dictionary:
    if not _o8gdaa_session_ready(page): return _o8b_denied("ASSISTANT_OWNER_MISMATCH")
    var state: Dictionary=page.get("_o7c_state")
    if state.get("scope")!="ISOLATED_RESOURCE_JOURNAL_UI_READONLY" or state.get("master_blocked")!=14 or state.get("gameplay_authorized",true) or state.get("generation")!=page.get_meta("o7c_generation",0) or state.get("generation")!=_o7d_generation:
        return _o8b_denied("ASSISTANT_STATE_MISMATCH")
    var packet: Dictionary=page.call("_o8gdaa_packet",child)
    if packet.is_empty(): return _o8b_denied("ASSISTANT_INTENT_MISMATCH")
    var tx: String="o8gdaa:"+Crypto.new().generate_random_bytes(16).hex_encode()
    if _fe_bridge!=null:
        var fe_result: Dictionary=_fe_bridge.call("issue_assistant_make",page,tx,packet,int(state["generation"]),str(state["token"]))
        _o8b_last={"ok":fe_result.get("ok",false),"reason":fe_result.get("reason","REQUEST_PENDING"),"code":1059,"generation":state["generation"],"published":false}
        return fe_result
    var result: Dictionary=_o8b_gate.call("begin",tx,1059,122,packet,int(state["generation"]),str(state["token"]))
    if result.get("ok",false): _o8b_ticket=result.duplicate(true)
    _o8b_last={"ok":result.get("ok",false),"reason":result.get("reason","REQUEST_PENDING"),"code":1059,"generation":state["generation"],"published":false}
    print("A11O8GDAA_REQUEST "+JSON.stringify(_o8b_last))
    return result

# O8GDB: independent Assistant sale owner. No network and no automatic ACK.
func _o8gdb_begin_assistant_sale(page: Control) -> Dictionary:
    if not _o8gdaa_session_ready(page): return _o8b_denied("ASSISTANT_SALE_OWNER_MISMATCH")
    var state: Dictionary=page.get("_o7c_state")
    if state.get("scope")!="ISOLATED_RESOURCE_JOURNAL_UI_READONLY" or state.get("master_blocked")!=14 or state.get("gameplay_authorized",true) or state.get("generation")!=page.get_meta("o7c_generation",0) or state.get("generation")!=_o7d_generation:
        return _o8b_denied("ASSISTANT_SALE_STATE_MISMATCH")
    var packet: Dictionary=page.call("_o8gdb_sale_packet")
    if packet.is_empty(): return _o8b_denied("ASSISTANT_SALE_INTENT_MISMATCH")
    var tx: String="o8gdb:"+Crypto.new().generate_random_bytes(16).hex_encode()
    if _fe_bridge!=null:
        var fe_result: Dictionary=_fe_bridge.call("issue_assistant_sale",page,tx,packet,int(state["generation"]),str(state["token"]))
        _o8b_last={"ok":fe_result.get("ok",false),"reason":fe_result.get("reason","REQUEST_PENDING"),"code":1065,"generation":state["generation"],"published":false}
        return fe_result
    var result: Dictionary=_o8b_gate.call("begin",tx,1065,122,packet,int(state["generation"]),str(state["token"]))
    if result.get("ok",false): _o8b_ticket=result.duplicate(true)
    _o8b_last={"ok":result.get("ok",false),"reason":result.get("reason","REQUEST_PENDING"),"code":1065,"generation":state["generation"],"published":false}
    print("A11O8GDB_REQUEST "+JSON.stringify(_o8b_last))
    return result

# O8GDBA: the formation's current-slot child is a separate owner, not FabaoTabs.
func _gdba_session_ready(page: Control,candidate: Control) -> bool:
    if _o8b_gate==null or not is_instance_valid(page) or page!=native_page_layer or page.is_queued_for_deletion() or not page.is_visible_in_tree() or page.get_script()!=preload("res://scripts/original_brain/original_formal_formmain_stage81b.gd") or not page.call("_wearing_main_mode"): return false
    if not is_instance_valid(candidate) or candidate!=page.get("_wearing_page") or candidate.get_parent()!=page or candidate.is_queued_for_deletion() or not candidate.is_visible_in_tree() or candidate.get_script() not in [preload("res://scripts/original_brain/original_wearing_candidates_stage82a.gd"),load("res://scripts/original_brain/original_wearing_research_stage83a.gd")]: return false
    var state: Dictionary=page.get("_o7c_state")
    return state.get("scope")=="ISOLATED_RESOURCE_JOURNAL_UI_READONLY" and state.get("master_blocked")==14 and not state.get("gameplay_authorized",true) and state.get("generation")==page.get_meta("o7c_generation",0) and state.get("generation")==candidate.get_meta("o7c_generation",-1) and state.get("generation")==_o7d_generation
func _gdba_begin_internal(page: Control,candidate: Control,child: Control) -> Dictionary:
    if not _gdba_session_ready(page,candidate): return _o8b_denied("FORMATION_CHILD_OWNER_MISMATCH")
    var op: Dictionary=candidate.call("_gdba_operation",child)
    if op.is_empty(): return _o8b_denied("FORMATION_CHILD_INTENT_MISMATCH")
    var state: Dictionary=page.get("_o7c_state")
    var code: int=int(op["code"])
    var tx: String="o8gdba:"+Crypto.new().generate_random_bytes(16).hex_encode()
    var result: Dictionary=_o8b_gate.call("begin",tx,code,122,op["packet"],int(state["generation"]),str(state["token"]))
    if result.get("ok",false): _o8b_ticket=result.duplicate(true)
    _o8b_last={"ok":result.get("ok",false),"reason":result.get("reason","REQUEST_PENDING"),"code":code,"generation":state["generation"],"published":false}
    print("A11O8GDBA_REQUEST "+JSON.stringify(_o8b_last))
    return result
func _gdba_cancel_internal(page: Control,candidate: Control,ticket: String) -> void:
    if ticket.is_empty() or not _gdba_session_ready(page,candidate): return
    var current: Dictionary=o8b_pending_request()
    if current.get("ticket","")==ticket: _o8b_cancel_pending()

# O9FE: explicit synthetic account route binding; no automatic activation or network.
var _fe_bridge: RefCounted
func bind_o9fe_test_account(path: String) -> bool:
    if OS.get_environment("JN_O9FE_EXPLICIT_TEST")!="1" or _fe_bridge!=null or _o7c_session!=null or _o7d_writer!=null or _o8b_gate!=null or is_instance_valid(native_page_layer): return false
    var bridge: RefCounted=preload("res://scripts/original_brain/original_formal_enhance_route_stage89fe.gd").new()
    if not bridge.call("open_session",self,path): return false
    _fe_bridge=bridge
    _o7c_session=bridge
    _o7d_generation=int(bridge.call("read_state").get("generation",0))
    return true

func detach_o9fe_test_account() -> bool:
    if _fe_bridge==null or is_instance_valid(native_page_layer): return false
    if not _fe_bridge.call("close_session"): return false
    _fe_bridge=null
    _o7c_session=null
    _o7c_last_status={}
    _o8b_ticket={}
    _o8b_last={}
    _o7d_generation=0
    return true

func _fe_accept(ticket: String,code: int,dest: int,response_code: int,body: Variant) -> Dictionary:
    var r: Dictionary=_fe_bridge.call("accept",ticket,code,dest,response_code,body)
    if not r.get("ok",false) or not r.get("published",false): return r
    var state: Dictionary=_o7c_read_for_entry()
    var page: Control=native_page_layer
    if not state.get("ok",false) or state.get("generation")!=r.get("generation") or state.get("token")!=r.get("token"):
        _o7d_block("FE_COMMITTED_PROJECTION_MISMATCH")
        return r
    if is_instance_valid(page) and page.has_meta("o7c_generation") and page.get_meta("o7c_generation")!=state["generation"]:
        var events: Array=r["event_intents"][0]["events"]
        if not page.has_method("refresh_o7d_state") or not page.call("refresh_o7d_state",state,events):
            _o7d_block("FE_COMMITTED_PAGE_REFRESH_REJECTED")
        else:
            _o7d_refreshes+=1
    return r

# Explicit offline pilot route only; original default _ready path is unchanged.
var _dba_entry: Control
func _dba_mount_pilot_shell(entry: Control, packet: Dictionary) -> bool:
    if OS.get_environment("JN_O10DBA_ENTRY")!="1" or entry!=_dba_entry or headinfo_source_bindings!=null: return false
    blueprint = _load_json("res://legacy_ui/main_shell_blueprint.json")
    if blueprint.is_empty(): return false
    _build_shell()
    _build_top_hud()
    headinfo_source_bindings=HEADINFO_SOURCE_BINDINGS_SCRIPT.new()
    add_child(headinfo_source_bindings)
    if not headinfo_source_bindings.call("configure_pilot_readonly",packet): return false
    _arrange_original_shortcut_row()
    _build_quick_hardware_row()
    _ensure_a11o1a_entry()
    _build_function_console()
    _select_button("idShouYe")
    if status_label: status_label.text=""
    for child in get_children():
        if child!=entry: _dba_lock_controls(child)
    return true
func _dba_lock_controls(node: Node) -> void:
    if node is BaseButton:
        node.disabled=true
        node.focus_mode=Control.FOCUS_NONE
    if node is Control: node.mouse_filter=Control.MOUSE_FILTER_IGNORE
    for child in node.get_children(): _dba_lock_controls(child)

# Stage91A5 explicit test-only page authority; default routes are unchanged.
var _a5_ui_account: RefCounted
func bind_a5_test_ui(path: String,fixture: Dictionary) -> bool:
    if OS.get_environment("JN_O11A5_EXPLICIT_TEST")!="1" or _a5_ui_account!=null or _o7c_session!=null or _fe_bridge!=null or is_instance_valid(native_page_layer): return false
    var a: RefCounted
    if OS.get_environment("JN_O11A11B_EXPLICIT_TEST")=="1":
        a=preload("res://scripts/original_brain/original_a11b_member_ui_account_stage91a11b.gd").new()
    elif OS.get_environment("JN_O11A11_EXPLICIT_TEST")=="1":
        a=preload("res://scripts/original_brain/original_a11_formation_account_stage91a11.gd").new()
    elif OS.get_environment("JN_O11A10D_EXPLICIT_TEST")=="1":
        a=preload("res://scripts/original_brain/original_a10d_ui_account_stage91a10d.gd").new()
    elif OS.get_environment("JN_O11A10C_EXPLICIT_TEST")=="1":
        a=preload("res://scripts/original_brain/original_a10c_ui_account_stage91a10c.gd").new()
    elif OS.get_environment("JN_O11A9A_EXPLICIT_TEST")=="1":
        a=preload("res://scripts/original_brain/original_a9a_wearing_account_stage91a9a.gd").new()
    elif OS.get_environment("JN_O11A9_EXPLICIT_TEST")=="1":
        a=preload("res://scripts/original_brain/original_a9_unload_all_account_stage91a9.gd").new()
    elif OS.get_environment("JN_O11A7_EXPLICIT_TEST")=="1":
        a=preload("res://scripts/original_brain/original_a7_formation_ui_account_stage91a7.gd").new()
    else:
        a=preload("res://scripts/original_brain/original_a5_ui_account_stage91a5.gd").new()
    if not a.call("open_ui_test",path,fixture): return false
    _a5_ui_account=a
    return true
func detach_a5_test_ui() -> bool:
    if _a5_ui_account==null or is_instance_valid(native_page_layer): return false
    if not _a5_ui_account.call("close_account"): return false
    _a5_ui_account=null
    return true

# A7B: scoped read-only FormMain, never bind old O7C or O8B session.
func _open_a7b_formmain() -> void:
    if _a5_ui_account==null or _o7c_session!=null or _fe_bridge!=null: return
    if OS.get_environment("JN_O11A7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O11A7A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O11A6A_EXPLICIT_TEST")!="1": return
    var projection: Control=preload("res://scripts/original_brain/original_a7a_roster_detail_stage91a7a.gd").new()
    projection.call("set_test_owner",_a5_ui_account)
    projection.hide();add_child(projection)
    projection.call("configure")
    var f: Dictionary=projection.call("formation_read")
    remove_child(projection);projection.queue_free()
    var account: Dictionary=_a5_ui_account.call("account_view")
    if not f.get("ok",false) or f.get("token","")!=account.get("token","BAD") or int(account.get("generation",0))!=13:
        print("A12O11A7B_ROUTE_DENIED "+str(f.get("reason","TOKEN_OR_GENERATION")))
        return
    var page: Control
    if OS.get_environment("JN_O11A7E_EXPLICIT_TEST")=="1":
        page=preload("res://scripts/original_brain/original_a7e_formmain_queue_stage91a7e.gd").new()
    else:
        page=preload("res://scripts/original_brain/original_a7b_formmain_readonly_stage91a7b.gd").new()
    page.z_index=300
    add_child(page);page.hide()
    page.call("configure")
    if not page.call("bind_account_projection",f,account):
        remove_child(page);page.queue_free();return
    var retired: Control=native_page_layer
    _close_native_page()
    if is_instance_valid(retired) and retired.get_parent()==self:
        retired.hide();remove_child(retired)
    native_page_layer=page;page.show()
    if OS.get_environment("JN_O11A7E_EXPLICIT_TEST")=="1":
        page.connect("queue_opened",func(q: Control): _a11o1bb_enter_formbattle_shell(q))
        page.connect("queue_closed",func(q: Control): _a11o1bb_restore_formbattle_shell(q))
    page.connect("close_requested",func():
        if native_page_layer==page:
            page.hide();_close_native_page())
    _a11o2ba_enter_formmain_shell(page)

# Scoped V16/V17 native FormMain 1077 test only.
func _open_a9_formmain() -> void:
    if _a5_ui_account==null or _o7c_session!=null or _fe_bridge!=null or is_instance_valid(native_page_layer): return
    var page: Control=preload("res://scripts/original_brain/original_a9_formmain_unload_stage91a9.gd").new()
    page.z_index=300;add_child(page);page.hide();page.call("configure")
    if not page.call("bind_a9_account",_a5_ui_account):
        remove_child(page);page.queue_free();return
    native_page_layer=page;page.show()
    page.connect("close_requested",func():
        if native_page_layer==page:
            page.hide();_close_native_page())
    _a11o2ba_enter_formmain_shell(page)

func _open_a9a_formmain() -> void:
    if _a5_ui_account==null or _o7c_session!=null or _fe_bridge!=null or is_instance_valid(native_page_layer): return
    var page: Control=preload("res://scripts/original_brain/original_a9a_formmain_wearing_stage91a9a.gd").new()
    page.z_index=300;add_child(page);page.hide();page.call("configure")
    if not page.call("bind_a9a_account",_a5_ui_account):
        remove_child(page);page.queue_free();return
    native_page_layer=page;page.show()
    page.connect("close_requested",func():
        if native_page_layer==page:
            page.hide();_close_native_page())
    _a11o2ba_enter_formmain_shell(page)

func _open_a10c_formmain() -> void:
    if _a5_ui_account==null or _o7c_session!=null or _fe_bridge!=null or is_instance_valid(native_page_layer): return
    var page: Control=preload("res://scripts/original_brain/original_a10c_formmain_stage91a10c.gd").new()
    page.z_index=300;add_child(page);page.hide();page.call("configure")
    if not page.call("bind_a10c_account",_a5_ui_account):
        remove_child(page);page.queue_free();return
    native_page_layer=page;page.show()
    page.connect("close_requested",func():
        if native_page_layer==page:
            page.hide();_close_native_page())
    _a11o2ba_enter_formmain_shell(page)

func _open_a10d_formmain() -> void:
    if _a5_ui_account==null or _o7c_session!=null or _fe_bridge!=null or is_instance_valid(native_page_layer): return
    var page: Control=preload("res://scripts/original_brain/original_a10d_formmain_stage91a10d.gd").new()
    page.z_index=300;add_child(page);page.hide();page.call("configure")
    if not page.call("bind_a10d_account",_a5_ui_account):
        remove_child(page);page.queue_free();return
    native_page_layer=page;page.show()
    page.connect("close_requested",func():
        if native_page_layer==page:
            page.hide();_close_native_page())
    _a11o2ba_enter_formmain_shell(page)

func _open_a11_formmain() -> void:
    if _a5_ui_account==null or _o7c_session!=null or _fe_bridge!=null or is_instance_valid(native_page_layer): return
    var page: Control=preload("res://scripts/original_brain/original_a11b_formmain_stage91a11b.gd").new() if OS.get_environment("JN_O11A11B_EXPLICIT_TEST")=="1" else preload("res://scripts/original_brain/original_a11_formmain_stage91a11.gd").new()
    page.z_index=300;add_child(page);page.hide();page.call("configure")
    if not page.call("bind_a11_account",_a5_ui_account):
        remove_child(page);page.queue_free();return
    native_page_layer=page;page.show()
    page.connect("close_requested",func():
        if native_page_layer==page:
            page.hide();_close_native_page())
    _a11o2ba_enter_formmain_shell(page)

# Stage93D6M: native hatch page, explicit historical private-account scope only.
func _open_hatch93_m() -> void:
    if _a5_ui_account==null or is_instance_valid(native_page_layer): return
    var page: Control=preload("res://scripts/original_brain/original_hatch_stage93d6m.gd").new()
    add_child(page);page.z_index=300
    if not page.call("bind_hatch",_a5_ui_account,int(OS.get_environment("JN_O13_STAGE93D6M_NOW"))):
        remove_child(page);page.queue_free();return
    native_page_layer=page
    page.connect("close_requested",_close_native_page)
    _a11o2ba_enter_formmain_shell(page)

# T7A: explicit detached report preview, not a live sortie or a new UI route.
func _open_t7a_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_page_stage93d6t7a.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

# T7B: motion preview; original T7A snapshot remains unchanged.
func _open_t7b_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_motion_stage93d6t7b.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

# T7B1: atlas effect preview, retains T7B entry.
func _open_t7b1_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_atlas_stage93d6t7b1.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

# T7B2: outer death effect preview; existing entrances retained.
func _open_t7b2_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7B2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_outer_death_stage93d6t7b2.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

# T7C: normal attack effect preview; prior entrances retained.
func _open_t7c_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_normal_effects_stage93d6t7c.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

# T7C1: equipment preview; prior entrances retained.
func _open_t7c1_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7C1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_equipment_stage93d6t7c1.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

# T7C1A: overlay preview; prior entrances retained.
func _open_t7c1a_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7C1A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_equipment_overlay_stage93d6t7c1a.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

# T7C1B: advanced gun preview; prior entrances retained.
func _open_t7c1b_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7C1B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_advanced_gun_stage93d6t7c1b.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

# T7C1C: advanced banner preview; prior entrances retained.
func _open_t7c1c_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7C1C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_advanced_banner_stage93d6t7c1c.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

# T7C1D: advanced banner preview; prior entrances retained.
func _open_t7c1d_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7C1D_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_aircraft_stage93d6t7c1d.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

# T7C1E1: explicit shield preview; prior entrances retained.
func _open_t7c1e1_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7C1E1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1D_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_shield_stage93d6t7c1e1.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

# T7C1E2: explicit shield cast preview; prior entrances retained.
func _open_t7c1e2_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7C1E2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1D_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_status_cast_stage93d6t7c1e2.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

# T7C1E3: explicit shield cast preview; prior entrances retained.
func _open_t7c1e3_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7C1E3_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1D_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_inhale_stage93d6t7c1e3.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

# T7C1E4: explicit shield cast preview; prior entrances retained.
func _open_t7c1e4_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7C1E4_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E3_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1D_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_shield_overlay_stage93d6t7c1e4.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

# T7C1F1: explicit received-order status preview.

func _open_t7c1f1_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7C1F1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E4_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E3_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1D_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_status_order_stage93d6t7c1f1.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

# T7C1F2: presentation-only observed route sampling.
func _open_t7c1f2_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7C1F2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1F1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E4_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E3_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1D_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_missile_torpedo_stage93d6t7c1f2.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

# T7C1G: explicit persistent status presentation.
func _open_t7c1g_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7C1G_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1F2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1F1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E4_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E3_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1D_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_persistent_status_stage93d6t7c1g.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

# T7D: detached HP float presentation.
func _open_t7d_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7D_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1G_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1F2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1F1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E4_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E3_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1D_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_hp_float_stage93d6t7d.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

func _open_t7d1_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7D1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7D_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1G_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1F2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1F1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E4_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E3_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1D_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_damage_portrait_stage93d6t7d1.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

func _open_t7d2_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7D2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7D1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7D_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1G_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1F2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1F1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E4_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E3_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1D_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account!=null: return false
    var page: Control=preload("res://scripts/original_brain/original_fight_drop_stage93d6t7d2.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    native_page_layer=page
    page.name="UIFight";page.z_index=300;add_child(page)
    page.tree_exiting.connect(func():
        for node in shell:
            if is_instance_valid(node): node.show())
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

# T8K7: result-only ownership; do not admit live accounts or transport.
var _fight_result_owner_k7: Control
func _result_entry_available_k7() -> bool:
    return not is_instance_valid(_fight_result_owner_k7) and not is_instance_valid(native_page_layer) and not is_instance_valid(profile_popup) and (_a5_ui_account==null or (OS.get_environment("JN_MAINLINE_R4_GM")=="1" and (OS.get_environment("JN_G01_GM_EXPLICIT")=="1" or OS.get_environment("JN_R10C_BATTLE_DEMO")=="1")))

func _mount_result_entry_k7(page: Control,route: String) -> bool:
    if not _result_entry_available_k7() or not is_instance_valid(page) or page.get_parent()!=null or route not in ["REPORT_PREVIEW","HISTORICAL_PAID","COMBINED_PAID"]: return false
    var shell: Array[CanvasItem]=[]
    for child in get_children():
        var item: CanvasItem=child as CanvasItem
        if item!=null and item.visible:
            shell.append(item);item.hide()
    _fight_result_owner_k7=page
    native_page_layer=page
    page.name="UIFight";page.z_index=300
    page.set_meta("result_entry_route_k7",route)
    if route!="REPORT_PREVIEW": page.set_meta("t8j_receipt_only",true)
    page.tree_exiting.connect(func():
        if _fight_result_owner_k7==page:
            _fight_result_owner_k7=null
            if native_page_layer==page: native_page_layer=null
            for node in shell:
                if is_instance_valid(node): node.show())
    add_child(page)
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return true

func _open_t7d3_report_preview(report: Dictionary, config: Dictionary, visuals: Dictionary, fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7D3_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7D2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7D1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7D_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1G_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1F2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1F1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E4_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E3_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1E1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1D_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7C_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B2_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1" or not _result_entry_available_k7(): return false
    var page: Control=preload("res://scripts/original_brain/original_fight_result_stage93d6t7d3.gd").new()
    if not page.call("configure",report,config,visuals,fight_type):
        page.free();return false
    if not _mount_result_entry_k7(page,"REPORT_PREVIEW"):
        page.free();return false
    return true

# Keep the original test entry as a compatibility adapter, not a second renderer.
func _open_t8j_paid_result(key: String) -> bool:
    var route: String="COMBINED_PAID" if OS.get_environment("JN_O13_T8K5_EXPLICIT_TEST")=="1" else "HISTORICAL_PAID"
    return _open_paid_result_k7(route,key)

func _open_paid_result_k7(route: String,key: String) -> bool:
    if route not in ["HISTORICAL_PAID","COMBINED_PAID"] or key.is_empty() or not _result_entry_available_k7(): return false
    if OS.get_environment("JN_O13_T8J_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8F_WRITE")!="0": return false
    var joint: bool=OS.get_environment("JN_O13_T8K5_EXPLICIT_TEST")=="1"
    if (route=="COMBINED_PAID")!=joint: return false
    if joint and (OS.get_environment("JN_O13_T8K4_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8K4_WRITE")!="0"): return false
    var page: Control=preload("res://scripts/original_brain/original_fight_paid_result_entry_stage93d7j.gd").new()
    if not _mount_result_entry_k7(page,route):
        page.free();return false
    if not page.call("open_paid_result_t8j",key):
        page.free();return false
    page.call("start_paid_clock_t8j")
    return true

# MAINLINE_RECOVERY_R4: Explicit, private, cloned GM ledger. No live account or general release.
var _mainline_r4_report_cache: Dictionary={}
func _mainline_r4_attach_account() -> bool:
    var base_root: String=OS.get_environment("JN_O9D_SANDBOX_ROOT")
    if base_root.is_empty() or not base_root.replace("\\","/").ends_with("/MAINLINE_RECOVERY_R4_GM_SANDBOX/A14B_LEDGER/A3_LEDGER"):
        _mainline_r4_report_cache={"ok":false,"reason":"R4_GM_CLONE_PATH_REQUIRED"}
        print("MAINLINE_R4_ACCOUNT_DENIED reason=CLONE_PATH")
        return false
    var account_path: String=base_root.path_join("JN_A11O9D_o9e_cb_a2_account")
    if not bind_a5_test_ui(account_path,{}):
        _mainline_r4_report_cache={"ok":false,"reason":"A11B_ACCOUNT_BIND_DENIED"}
        print("MAINLINE_R4_ACCOUNT_DENIED reason=A11B_BIND")
        return false
    var v: Dictionary=_a5_ui_account.call("account_view")
    if v.is_empty() or v.get("real_player_bound",true) or int(v.get("master_blocked",0))!=14:
        _mainline_r4_report_cache={"ok":false,"reason":"MASTER_FENCE_NOT_PROVEN"}
        _a5_ui_account.call("close_account")
        _a5_ui_account=null
        print("MAINLINE_R4_ACCOUNT_DENIED reason=MASTER_FENCE")
        return false
    var state: Dictionary=v.get("state",{})
    var resources: Dictionary=state.get("resources",{})
    var packet: Dictionary=preload("res://scripts/original_brain/original_persistent_player_store_stage90cb.gd").new().call("packet_from_state",state)
    var projected: Dictionary=preload("res://scripts/original_brain/original_formal_baseinfo_projection_stage67.gd").new().call("project_response",packet)
    if not projected.get("ok",false):
        _mainline_r4_report_cache={"ok":false,"reason":"HEADINFO_PACKET_PROJECTION_DENIED"}
        _a5_ui_account.call("close_account")
        _a5_ui_account=null
        print("MAINLINE_R4_ACCOUNT_DENIED reason=HUD_PROJECTION")
        return false
    var timer: Timer=headinfo_source_bindings.get("_refresh_timer") as Timer
    if timer!=null and OS.get_environment("JN_MAINLINE_R4_GM")!="1": timer.stop()
    projected["scope"]="R4_PRIVATE_GM_ACCOUNT_READONLY_HUD"
    headinfo_source_bindings.set("_last_report",projected.duplicate(true))
    headinfo_source_bindings.call("_apply_labels",projected)
    var owned: int=(state.get("cards",[]) as Array).size()
    var bag: int=(state.get("bag",[]) as Array).size()
    _mainline_r4_report_cache={"ok":true,"scope":"PRIVATE_GM_CLONED_MASTER","generation":int(v.get("generation",0)),"master_blocked":14,"real_player_bound":false,"card_instances":owned,"bag_gear_instances":bag,"money_present":resources.has("m_money"),"gold_present":resources.has("m_gold"),"items_count":(resources.get("items",{}) as Dictionary).size(),"source_only":false,"real_transport":false,"auto_provision":false}
    print("MAINLINE_R4_ACCOUNT_BOUND generation=%d cards=%d gear=%d master_blocked=14 real_player=false" % [int(v.get("generation",0)),owned,bag])
    _ensure_energy_auto_timer()
    _ensure_repair_mgr_7c()
    _check_stage7_daily_reset()
    return true

func mainline_r4_report() -> Dictionary:
    return _mainline_r4_report_cache.duplicate(true)

func _exit_tree() -> void:
    if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and _a5_ui_account!=null:
        _a5_ui_account.call("close_account")
        _a5_ui_account=null

func _open_stage7a_fb_selector() -> void:
    if _is_nav_truly_locked(): return
    if is_instance_valid(native_page_layer) or is_instance_valid(profile_popup):
        return
    var page: Control = preload("res://scripts/original_brain/mainline_fb_selector_stage7a.gd").new()
    if not page.call("configure", _a5_ui_account, _ensure_repair_mgr_7c()):
        page.free()
        return
    native_page_layer = page
    add_child(page)
    _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func():
        if native_page_layer == page:
            _close_native_page()
    )
    page.connect("open_repair_dock_requested", func(): call_deferred("_open_stage7c_repair_dock"))
    page.connect("stage_launch_requested", func(scene_id: int, fight_idx: int, stage_data: Dictionary):
        if native_page_layer == page:
            _close_native_page()
        _launch_stage7b_real_battle(scene_id, fight_idx, stage_data)
    )

var _repair_mgr_7c: Node = null

func _ensure_repair_mgr_7c() -> Node:
    if _repair_mgr_7c == null and _a5_ui_account != null:
        _repair_mgr_7c = preload("res://scripts/original_brain/mainline_repair_manager_stage7c.gd").new()
        _repair_mgr_7c.name = "Stage7CRepairManager"
        add_child(_repair_mgr_7c)
        _repair_mgr_7c.call("setup", _a5_ui_account)
    return _repair_mgr_7c

func _open_stage7c_repair_dock() -> void:
    if is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account == null:
        return
    var mgr: Node = _ensure_repair_mgr_7c()
    var page: Control = preload("res://scripts/original_brain/mainline_repair_dock_stage7c.gd").new()
    if not page.call("configure", _a5_ui_account, mgr):
        page.free()
        return
    native_page_layer = page
    add_child(page)
    _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func():
        if native_page_layer == page:
            _close_native_page()
    )

var _stage7b_engine: Control = null
var _energy_auto_timer: Timer = null
const Stage7Dialogs = preload("res://scripts/original_brain/mainline_dialogs_stage7.gd")

func _ensure_energy_auto_timer() -> void:
    if _energy_auto_timer != null or OS.get_environment("JN_MAINLINE_R4_GM") != "1":
        return
    _energy_auto_timer = Timer.new()
    _energy_auto_timer.wait_time = 360.0 # 原版 UIHeadInfo.lua L180-195: 每6分钟自动恢复1点至100
    _energy_auto_timer.autostart = true
    _energy_auto_timer.timeout.connect(func():
        if _a5_ui_account != null:
            var cur_e: int = int(_a5_ui_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_energy", 100))
            if cur_e < 100:
                _a5_ui_account.call("s7_refill_energy", 1, 0, true)
    )
    add_child(_energy_auto_timer)

# 严格对齐原版 UIHeadInfo.lua:219-253 (255上限 / VIP每日次数 / Charges 20档阶梯价 / UIComfirm富文本 / GoldNotEnough)
const STAGE7_DAILY_PREFS: String = "user://jn_stage7_daily_v1.json"

func _check_stage7_daily_reset() -> void:
    if _a5_ui_account == null or OS.get_environment("JN_MAINLINE_R4_GM") != "1": return
    var today: String = Time.get_date_string_from_system()
    var last_day: String = ""
    if FileAccess.file_exists(STAGE7_DAILY_PREFS):
        var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(STAGE7_DAILY_PREFS))
        if parsed is Dictionary: last_day = str(parsed.get("last_energy_reset_day", ""))
    if last_day != today:
        var cur_bought: int = int(_a5_ui_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_energy_buy_times", 0))
        if cur_bought > 0:
            var dr: Dictionary = _a5_ui_account.call("s7_daily_reset", today)
            print("STAGE7C_DAILY_RESET day=%s prev_bought=%d published=%s gen=%s" % [today, cur_bought, str(dr.get("published", false)), str(dr.get("generation", -1))])
        var f: FileAccess = FileAccess.open(STAGE7_DAILY_PREFS, FileAccess.WRITE)
        if f != null:
            f.store_string(JSON.stringify({"last_energy_reset_day": today}))
            f.close()

func _open_stage7c_buy_energy_dialog() -> void:
    _ensure_energy_auto_timer()
    _check_stage7_daily_reset()
    if _a5_ui_account == null:
        return
    var st: Dictionary = _a5_ui_account.call("account_view").get("state", {})
    var ctx: Dictionary = st.get("packet_context", {})
    var res_d: Dictionary = st.get("resources", {})
    var energy: int = int(ctx.get("m_energy", 0))
    var gold: int = int(res_d.get("m_gold", 0))
    var vip_lv: int = Stage7Dialogs.vip_level_from_charged(int(ctx.get("m_total_gold_charged", 0)))
    var bought: int = int(ctx.get("m_energy_buy_times", 0))
    var max_times: int = Stage7Dialogs.buy_energy_max_times(vip_lv)

    if energy >= 255:
        Stage7Dialogs.show_brocast(self, "燃料已达上限，无法购买", "red")
        return
    if bought >= max_times:
        if vip_lv < 12:
            Stage7Dialogs.show_gold_not_enough(self, "#FFFFFF今日已购买燃料次数%d次！购买燃料次数不足，提高VIP等级可获得更多次数" % bought)
        else:
            Stage7Dialogs.show_brocast(self, "亲,你的今日购买燃料次数已达上限！", "red")
        return

    var left_n: int = max_times - bought
    var cost: int = Stage7Dialogs.buy_energy_cost(bought)
    var up_tip: String = "\n#FFFFFF部分燃料将超过最大上限无法获得,确定要购买吗？" if energy + 100 > 255 else ""
    var body_txt: String = "#FFFFFF你可花费#00FF00%d钻石#FFFFFF购买一管燃料。今天还可购买#00FF00%d次。%s" % [cost, left_n, up_tip]

    Stage7Dialogs.show_comfirm(self, body_txt, func():
        if cost > gold:
            Stage7Dialogs.show_gold_not_enough(self, "钻石不足，是否前往充值？")
            return
        var r: Dictionary = _a5_ui_account.call("s7_refill_energy", 100, cost, false)
        print("STAGE7C_BUY_ENERGY tier_cost=%d published=%s gen=%s reason=%s" % [cost, str(r.get("published", false)), str(r.get("generation", -1)), str(r.get("reason", ""))])
        if r.get("published", false):
            Stage7Dialogs.show_brocast(self, "购买燃料成功", "green")
        else:
            Stage7Dialogs.show_brocast(self, "购买燃料失败", "red")
    , Callable(), 0, "购买", "取消", "提 示")

func _launch_stage7b_real_battle(scene_id: int, fight_idx: int, stage_data: Dictionary) -> void:
    _ensure_energy_auto_timer()
    if not is_instance_valid(_stage7b_engine):
        _stage7b_engine = preload("res://scripts/original_brain/mainline_battle_engine_stage7b.gd").new()
        add_child(_stage7b_engine)
    _stage7b_engine.call("launch_stage_battle", self, _a5_ui_account, scene_id, fight_idx, stage_data)

func _open_stage8b_bag() -> void:
    if is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account == null: return
    var page: Control = preload("res://scripts/original_brain/mainline_bag_stage8b.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page
    add_child(page)
    _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func():
        if native_page_layer == page: _close_native_page()
    )

func _open_stage8c_leveltask() -> void:
    if is_instance_valid(native_page_layer) or is_instance_valid(profile_popup) or _a5_ui_account == null: return
    var page: Control = preload("res://scripts/original_brain/mainline_leveltask_stage8c.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func(): if native_page_layer == page: _close_native_page())

func _open_stage8c_shipyard() -> void:
    if is_instance_valid(profile_popup) or _a5_ui_account == null: return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_ShipyardRecruit_8C": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_recruit_stage8c.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func(): if native_page_layer == page: _close_native_page())

func _open_stage9a_active() -> void:
    if is_instance_valid(profile_popup) or _a5_ui_account == null: return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_Active_9A": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_active_stage9a.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func(): if native_page_layer == page: _close_native_page())

func _open_stage9a_battle_hub() -> void:
    if _is_nav_truly_locked(): return
    if is_instance_valid(profile_popup) or _a5_ui_account == null: return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_BattleHub_9A": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_battle_hub_stage9a.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func(): if native_page_layer == page: _close_native_page())
    page.connect("open_expedition_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_stage9o_expedition()
    )
    page.connect("open_country_war_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_stage9n_country_war()
    )
    page.connect("open_limited_battle_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_stage9m_limited_battle()
    )
    page.connect("open_huanhai_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_stage9l_huanhai()
    )
    page.connect("open_plunder_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_stage9k_plunder()
    )
    page.connect("open_athletics_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_stage9j_athletics()
    )
    page.connect("open_repair_battle_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_stage9h_repair_battle()
    )
    page.connect("open_worldmap_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_stage9c_worldmap(false)
    )
    page.connect("arena_battle_requested", func(opp: Dictionary):
        _close_native_page()
        _launch_stage7b_real_battle(0, clampi(int(opp.get("idx", 1)), 1, 5), {"c_name": str(opp.get("name", "演习")), "energy": 0, "money": int(opp.get("money", 15000)), "exp": int(opp.get("exp", 30)), "c_drops": "501000001"})
    )

func _open_stage9b_daily_task() -> void:
    if is_instance_valid(profile_popup) or _a5_ui_account == null: return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_DailyTask_9B": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_daily_task_stage9b.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func(): if native_page_layer == page: _close_native_page())
    page.connect("navigate_requested", func(rt: String):
        if native_page_layer == page: _close_native_page()
        if _is_nav_truly_locked(): return
        if rt == "出击": _select_button("idFB")
        elif rt == "战斗": _select_button("idJingJi")
        elif rt == "船坞": _select_button("idShangDian")
        elif rt == "修复": _select_button("idXiuFu")
        else: _hardware_action(rt)
    )

func _open_stage9c_worldmap(skip_unopen_cover: bool = false) -> void:
    if is_instance_valid(profile_popup) or _a5_ui_account == null: return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_WorldMap_9C": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_worldmap_stage9c.gd").new()
    if not page.call("configure", _a5_ui_account, skip_unopen_cover): page.free(); return
    native_page_layer = page; add_child(page)
    page.connect("open_form_edit_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_a11o1a_formmain()
    )
    page.connect("sea_fullscreen_changed", func(is_sea: bool):
        _set_bottom_nav_hidden(is_sea)
    )
    page.connect("close_requested", func():
        _set_bottom_nav_hidden(false)
        if native_page_layer == page: _close_native_page()
        _open_stage9a_battle_hub()
    )
    page.connect("world_boss_battle_requested", func(town: Dictionary, form_idx: int):
        var tidx: int = int(town.get("idx", 0))
        var max_hp_wb: int = int(town.get("c_boss_hp", 9040300))
        var cur_pp_wb: int = int(town.get("hp_pp", 10000))
        var rem_hp_wb: int = maxi(10000, int(round(float(max_hp_wb) * float(cur_pp_wb) / 10000.0)))
        if native_page_layer == page: _close_native_page()
        _launch_stage7b_real_battle(0, clampi(tidx + 1, 1, 5), {
            "c_name": "深海灾厄 · " + str(town.get("name", "")),
            "energy": 0, "money": 5000, "exp": 40, "c_drops": "6063",
            "world_boss_town_idx": tidx,
            "world_boss_id": int(town.get("c_boss_id", 158201001)),
            "world_boss_hp": rem_hp_wb,
            "world_boss_level": int(town.get("c_boss_level", 60)),
            "form_idx": form_idx,
        })
        get_tree().create_timer(0.45).timeout.connect(_poll_world_boss_battle_done.bind(tidx))
    )

func _poll_world_boss_battle_done(tidx: int) -> void:
    var still_fighting: bool = is_instance_valid(native_page_layer) or (is_instance_valid(_stage7b_engine) and bool(_stage7b_engine.get("is_battle_running")))
    if still_fighting:
        get_tree().create_timer(0.25).timeout.connect(_poll_world_boss_battle_done.bind(tidx))
        return
    _open_stage9c_worldmap(true)
    if is_instance_valid(native_page_layer) and native_page_layer.has_method("on_boss_battle_finished"):
        var real_dmg: int = int(_stage7b_engine.get("last_player_total_damage")) if is_instance_valid(_stage7b_engine) else 0
        native_page_layer.call("on_boss_battle_finished", tidx, maxi(1, real_dmg))

func _open_stage9f_guild() -> void:
    if is_instance_valid(profile_popup) or _a5_ui_account == null: return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_Guild_9F": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_guild_stage9f.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func(): if native_page_layer == page: _close_native_page())
    page.connect("guild_combat_requested", func(bi: Dictionary):
        var bkind: String = str(bi.get("kind", "GUILD_EXERCISE"))
        var ch_id: int = int(bi.get("chapter_id", 405))
        var stg_idx: int = int(bi.get("stage_idx", 1))
        var stg_money: int = int(bi.get("stage_money", 8700))
        var last_c: int = int(bi.get("last_coin", 10))
        if native_page_layer == page: _close_native_page()
        var rolled_drop_id: int = 0
        if bkind == "GUILD_RAID":
            var raw_g_drops: PackedStringArray = str(bi.get("c_drops", "")).split(",")
            var gp_list: Array[int] = []
            for d_it in raw_g_drops:
                if d_it.strip_edges().is_valid_int() and int(d_it.strip_edges()) > 0: gp_list.append(int(d_it.strip_edges()))
            if not gp_list.is_empty():
                var rng_gd := RandomNumberGenerator.new(); rng_gd.randomize()
                rolled_drop_id = gp_list[rng_gd.randi() % gp_list.size()]
        _launch_stage7b_real_battle(0, clampi(int(bi.get("idx", 1)), 1, 5), {
            "c_name": str(bi.get("name", "公会战")),
            "energy": 0, "money": 0, "exp": 0,
            "c_drops": "", "no_fallback_drop": true,
            "guild_raid": (bkind == "GUILD_RAID"),
            "guild_last_coin": last_c,
            "guild_stage_money": stg_money,
            "guild_drop_id": rolled_drop_id,
        })
        if bkind == "GUILD_RAID":
            get_tree().create_timer(0.45).timeout.connect(_poll_guild_raid_done.bind(ch_id, stg_money, stg_idx, last_c, rolled_drop_id))
    )

func _poll_guild_raid_done(ch_id: int, stg_money: int = 8700, stg_idx: int = 1, last_c: int = 10, drop_id: int = 0) -> void:
    var still_f: bool = is_instance_valid(native_page_layer) or (is_instance_valid(_stage7b_engine) and bool(_stage7b_engine.get("is_battle_running")))
    if still_f:
        get_tree().create_timer(0.25).timeout.connect(_poll_guild_raid_done.bind(ch_id, stg_money, stg_idx, last_c, drop_id))
        return
    _open_stage9f_guild()
    if is_instance_valid(native_page_layer) and native_page_layer.has_method("on_guild_raid_finished"):
        var rdmg: int = int(_stage7b_engine.get("last_player_total_damage")) if is_instance_valid(_stage7b_engine) else 45000
        native_page_layer.call("on_guild_raid_finished", ch_id, maxi(1000, rdmg), stg_money, stg_idx, last_c, drop_id)

func _open_stage9h_repair_battle() -> void:
    if is_instance_valid(profile_popup) or _a5_ui_account == null: return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_RepairBattle_9H": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_repair_battle_stage9h.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_stage9a_battle_hub()
    )
    page.connect("open_form_edit_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_a11o1a_formmain()
    )
    page.connect("repair_battle_launch_requested", func(diff: Dictionary, form_idx: int):
        var d_idx: int = int(diff.get("index", 1))
        var drop_cnt: int = [3, 5, 7][clampi(d_idx - 1, 0, 2)]
        var drops_arr: Array[String] = []
        for _k in range(drop_cnt): drops_arr.append("501000001")
        if native_page_layer == page: _close_native_page()
        _launch_stage7b_real_battle(0, clampi(d_idx, 1, 3), {
            "c_name": "复兴之冀望 · " + str(diff.get("name", "简单")),
            "energy": int(diff.get("energy", 5)),
            "money": int(diff.get("money", 200)),
            "exp": int(diff.get("exp", 20)),
            "c_drops": ",".join(drops_arr),
            "form_idx": form_idx,
        })
        get_tree().create_timer(0.45).timeout.connect(_poll_repair_battle_done.bind(d_idx))
    )

func _poll_repair_battle_done(diff_idx: int) -> void:
    var still_f: bool = is_instance_valid(native_page_layer) or (is_instance_valid(_stage7b_engine) and bool(_stage7b_engine.get("is_battle_running")))
    if still_f:
        get_tree().create_timer(0.25).timeout.connect(_poll_repair_battle_done.bind(diff_idx))
        return
    _open_stage9h_repair_battle()
    if is_instance_valid(native_page_layer) and native_page_layer.has_method("on_repair_battle_finished"):
        native_page_layer.call("on_repair_battle_finished", diff_idx, true)

func _open_stage9j_athletics() -> void:
    if is_instance_valid(profile_popup) or _a5_ui_account == null: return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_Athletics_9J": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_athletics_stage9j.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_stage9a_battle_hub()
    )
    page.connect("open_form_edit_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_a11o1a_formmain()
    )
    page.connect("arena_fight_launch_requested", func(opp: Dictionary):
        if native_page_layer == page: _close_native_page()
        _launch_stage7b_real_battle(0, clampi(int(opp.get("ranking", 1)) % 5 + 1, 1, 5), {
            "c_name": "极限演武 · " + str(opp.get("name", "对手")),
            "energy": 0, "money": 5000, "exp": 30, "c_drops": "", "no_fallback_drop": true,
        })
        get_tree().create_timer(0.45).timeout.connect(_poll_athletics_done.bind(opp))
    )

func _poll_athletics_done(opp: Dictionary) -> void:
    var still_f: bool = is_instance_valid(native_page_layer) or (is_instance_valid(_stage7b_engine) and bool(_stage7b_engine.get("is_battle_running")))
    if still_f:
        get_tree().create_timer(0.25).timeout.connect(_poll_athletics_done.bind(opp))
        return
    _open_stage9j_athletics()
    if is_instance_valid(native_page_layer) and native_page_layer.has_method("on_arena_battle_finished"):
        native_page_layer.call("on_arena_battle_finished", opp, true)

func _open_stage9k_plunder() -> void:
    if is_instance_valid(profile_popup) or _a5_ui_account == null: return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_Plunder_9K": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_plunder_stage9k.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_stage9a_battle_hub()
    )
    page.connect("open_form_edit_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_a11o1a_formmain()
    )
    page.connect("plunder_fight_launch_requested", func(slot_info: Dictionary, opp: Dictionary, form_idx: int):
        var rate_s: String = str(opp.get("rate", "高概率"))
        var prob: float = 0.90 if rate_s == "高概率" else (0.70 if rate_s == "中概率" else 0.50)
        var rng_pl := RandomNumberGenerator.new(); rng_pl.randomize()
        var got_p: bool = rng_pl.randf() <= prob
        var drop_str: String = str(int(slot_info.get("part_id", 437100001))) if got_p else ""
        if native_page_layer == page: _close_native_page()
        _launch_stage7b_real_battle(0, clampi(int(slot_info.get("tag", 1)), 1, 5), {
            "c_name": "豪夺之野望 · " + str(opp.get("name", "对手")),
            "energy": 0, "money": 3000, "exp": 25, "c_drops": drop_str, "no_fallback_drop": true, "form_idx": form_idx,
        })
        get_tree().create_timer(0.45).timeout.connect(_poll_plunder_done.bind(slot_info, opp, got_p))
    )

func _poll_plunder_done(slot_info: Dictionary, opp: Dictionary, got_p: bool = false) -> void:
    var still_f: bool = is_instance_valid(native_page_layer) or (is_instance_valid(_stage7b_engine) and bool(_stage7b_engine.get("is_battle_running")))
    if still_f:
        get_tree().create_timer(0.25).timeout.connect(_poll_plunder_done.bind(slot_info, opp, got_p))
        return
    _open_stage9k_plunder()
    if is_instance_valid(native_page_layer) and native_page_layer.has_method("on_plunder_battle_finished"):
        native_page_layer.call("on_plunder_battle_finished", slot_info, opp, true, got_p)

func _open_stage9l_huanhai() -> void:
    if is_instance_valid(profile_popup) or _a5_ui_account == null: return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_HuanHai_9L": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_huanhai_stage9l.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_stage9a_battle_hub()
    )
    page.connect("open_form_edit_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_a11o1a_formmain()
    )
    page.connect("huanhai_fight_launch_requested", func(sc_cfg: Dictionary, fight_type: String, form_idx: int):
        if native_page_layer == page: _close_native_page()
        var drawn_ships: Array = []
        if fight_type == "expfb":
            var pool_s: Array[int] = []
            for ds in str(sc_cfg.get("drops", "")).split(","):
                var s0: String = ds.strip_edges()
                if s0.is_valid_int() and s0.length() == 9 and s0.begins_with("1"): pool_s.append(int(s0))
            if not pool_s.is_empty():
                var cnt_s: int = clampi(int(sc_cfg.get("head_idx", 1)), 1, 3)
                for _ci in range(cnt_s): drawn_ships.append(pool_s[randi() % pool_s.size()])
        _launch_stage7b_real_battle(0, clampi(int(sc_cfg.get("head_idx", 1)), 1, 3), {
            "c_name": str(sc_cfg.get("group_name", "幻海秘境")) + " · " + str(sc_cfg.get("name", "普通")),
            "energy": int(sc_cfg.get("energy", 5)),
            "money": int(sc_cfg.get("money", 200)),
            "exp": int(sc_cfg.get("exp", 20)),
            "c_drops": "", "no_fallback_drop": true, "huanhai_ships": drawn_ships, "form_idx": form_idx,
        })
        get_tree().create_timer(0.45).timeout.connect(_poll_huanhai_done.bind(sc_cfg, drawn_ships))
    )

func _poll_huanhai_done(sc_cfg: Dictionary, drawn_ships: Array = []) -> void:
    var still_f: bool = is_instance_valid(native_page_layer) or (is_instance_valid(_stage7b_engine) and bool(_stage7b_engine.get("is_battle_running")))
    if still_f:
        get_tree().create_timer(0.25).timeout.connect(_poll_huanhai_done.bind(sc_cfg, drawn_ships))
        return
    if not drawn_ships.is_empty() and _a5_ui_account != null:
        _a5_ui_account.call("s8_recruit_cards", 0, 0, drawn_ships)
    _open_stage9l_huanhai()
    if is_instance_valid(native_page_layer) and native_page_layer.has_method("on_huanhai_battle_finished"):
        native_page_layer.call("on_huanhai_battle_finished", sc_cfg, true)

func _open_stage9m_limited_battle() -> void:
    if is_instance_valid(profile_popup) or _a5_ui_account == null: return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_LimitedBattle_9M": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_limited_battle_stage9m.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_stage9a_battle_hub()
    )
    page.connect("open_form_edit_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_a11o1a_formmain()
    )
    page.connect("limited_fight_launch_requested", func(sc_cfg: Dictionary, df_cfg: Dictionary, form_idx: int):
        if native_page_layer == page: _close_native_page()
        var sid: int = int(sc_cfg.get("scene_id", 10001))
        var didx: int = int(df_cfg.get("index", 1))
        _launch_stage7b_real_battle(0, clampi(didx, 1, 3), {
            "c_name": str(sc_cfg.get("title", "约束之考验")) + " · " + str(df_cfg.get("name", "简单")),
            "energy": int(df_cfg.get("energy", 5)),
            "money": int(df_cfg.get("money", 200)),
            "exp": int(df_cfg.get("exp", 20)),
            "c_drops": str(df_cfg.get("drops", "")),
            "no_fallback_drop": true,
            "form_idx": form_idx,
        })
        get_tree().create_timer(0.45).timeout.connect(_poll_limited_done.bind(sid, didx))
    )

func _poll_limited_done(scene_id: int, diff_idx: int) -> void:
    var still_f: bool = is_instance_valid(native_page_layer) or (is_instance_valid(_stage7b_engine) and bool(_stage7b_engine.get("is_battle_running")))
    if still_f:
        get_tree().create_timer(0.25).timeout.connect(_poll_limited_done.bind(scene_id, diff_idx))
        return
    _open_stage9m_limited_battle()
    if is_instance_valid(native_page_layer) and native_page_layer.has_method("on_limited_battle_finished"):
        native_page_layer.call("on_limited_battle_finished", scene_id, diff_idx, true)

func _open_stage9n_country_war() -> void:
    if is_instance_valid(profile_popup) or _a5_ui_account == null: return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_CountryWar_9N": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_country_war_stage9n.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_stage9a_battle_hub()
    )
    page.connect("country_war_fight_launch_requested", func(day_cfg: Dictionary, stg_cfg: Dictionary):
        if native_page_layer == page: _close_native_page()
        var sid: int = int(day_cfg.get("scene_id", 3001))
        var sidx: int = int(stg_cfg.get("index", 1))
        _launch_stage7b_real_battle(0, clampi(sidx, 1, 5), {
            "c_name": str(day_cfg.get("boss_name", "绝海之救赎")) + " · " + str(stg_cfg.get("name", "初级")),
            "energy": int(stg_cfg.get("energy", 5)),
            "money": int(stg_cfg.get("money", 100)),
            "exp": int(stg_cfg.get("exp", 20)),
            "c_drops": str(stg_cfg.get("drops", "")),
            "no_fallback_drop": true,
        })
        get_tree().create_timer(0.45).timeout.connect(_poll_country_war_done.bind(sid, sidx))
    )

func _poll_country_war_done(scene_id: int, stage_idx: int) -> void:
    var still_f: bool = is_instance_valid(native_page_layer) or (is_instance_valid(_stage7b_engine) and bool(_stage7b_engine.get("is_battle_running")))
    if still_f:
        get_tree().create_timer(0.25).timeout.connect(_poll_country_war_done.bind(scene_id, stage_idx))
        return
    _open_stage9n_country_war()
    if is_instance_valid(native_page_layer) and native_page_layer.has_method("on_country_war_battle_finished"):
        native_page_layer.call("on_country_war_battle_finished", scene_id, stage_idx, true)

func _open_stage9o_expedition() -> void:
    if is_instance_valid(profile_popup) or _a5_ui_account == null: return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_Expedition_9O": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_expedition_stage9o.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); page.tree_exiting.connect(func(): _set_bottom_nav_hidden(false)); _a11o2ba_enter_formmain_shell(page)
    page.connect("sea_fullscreen_changed", func(is_sea: bool):
        _set_bottom_nav_hidden(is_sea)
        if is_sea and is_instance_valid(page):
            page.z_index = 600
            move_child(page, get_child_count() - 1)
    )
    page.connect("close_requested", func():
        _set_bottom_nav_hidden(false)
        if native_page_layer == page: _close_native_page()
        _open_stage9a_battle_hub()
    )
    page.connect("open_form_edit_requested", func():
        if native_page_layer == page: _close_native_page()
        _open_a11o1a_formmain()
    )
    page.connect("expedition_rob_fight_requested", func(sea_cfg: Dictionary, tgt: Dictionary):
        if native_page_layer == page: _close_native_page()
        _launch_stage7b_real_battle(0, clampi(int(sea_cfg.get("sea_id", 0)) + 1, 1, 4), {
            "c_name": "远征拦截 · " + str(tgt.get("name", "舰队")),
            "energy": 0, "money": 0, "exp": 20, "c_drops": "", "no_fallback_drop": true,
        })
        get_tree().create_timer(0.45).timeout.connect(_poll_expedition_rob_done.bind(sea_cfg, tgt))
    )

func _poll_expedition_rob_done(sea_cfg: Dictionary, tgt: Dictionary) -> void:
    var still_f: bool = is_instance_valid(native_page_layer) or (is_instance_valid(_stage7b_engine) and bool(_stage7b_engine.get("is_battle_running")))
    if still_f:
        get_tree().create_timer(0.25).timeout.connect(_poll_expedition_rob_done.bind(sea_cfg, tgt))
        return
    _open_stage9o_expedition()
    if is_instance_valid(native_page_layer) and native_page_layer.has_method("on_expedition_rob_finished"):
        native_page_layer.call("on_expedition_rob_finished", sea_cfg, tgt, true)

func _set_bottom_nav_hidden(hide_nav: bool) -> void:
    _bottom_nav_hidden_flag = hide_nav
    # 关键根治: _a11o2ba_enter_formmain_shell 把底栏所有节点提到了 z=300+原z 并挪到末尾! 必须同步关停快照内全部底栏节点!
    for row in _a11o2ba_formmain_snapshot:
        var rn: CanvasItem = row.get("node") as CanvasItem
        if is_instance_valid(rn) and str(row.get("role", "")) != "hidden":
            rn.visible = not hide_nav
            rn.z_index = -100 if hide_nav else (300 + int(row.get("z", 0)))
            if rn is Control: (rn as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE if hide_nav else Control.MOUSE_FILTER_STOP
            if rn is BaseButton: (rn as BaseButton).disabled = hide_nav
    var b_ids: Array[String] = ["idShouYe", "idZhenXing", "idJingJi", "idXiuFu", "idShangDian", "idFB", "idChuJIChiLun", "idLeiDaXian", "idLeiDaLight", "idDiTu", "idBottomBack"]
    for bid in b_ids:
        if button_nodes.has(bid):
            var btn_k: Control = button_nodes[bid] as Control
            if btn_k != null:
                btn_k.visible = not hide_nav
                btn_k.mouse_filter = Control.MOUSE_FILTER_IGNORE if hide_nav else Control.MOUSE_FILTER_STOP
                if btn_k is BaseButton: (btn_k as BaseButton).disabled = hide_nav
        var n: Node = find_child(bid, true, false)
        if n is Control:
            (n as Control).visible = not hide_nav
            (n as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE if hide_nav else Control.MOUSE_FILTER_STOP
        if n is BaseButton: (n as BaseButton).disabled = hide_nav
    for nd in find_children("*", "Control", true, false):
        if nd == native_page_layer or (is_instance_valid(native_page_layer) and native_page_layer.is_ancestor_of(nd)):
            continue
        var c_nd: Control = nd as Control
        if c_nd.global_position.y >= 920.0 and c_nd.size.y <= 240.0:
            c_nd.visible = not hide_nav
            if c_nd is BaseButton:
                (c_nd as BaseButton).disabled = hide_nav
                c_nd.mouse_filter = Control.MOUSE_FILTER_IGNORE if hide_nav else Control.MOUSE_FILTER_STOP

func _open_stage9p_decompose() -> void:
    if is_instance_valid(profile_popup) or _a5_ui_account == null: return
    var lv_d: int = int(_a5_ui_account.call("account_view").get("state", {}).get("packet_context", {}).get("m_level", 1))
    if lv_d < 30:
        preload("res://scripts/original_brain/mainline_dialogs_stage7.gd").show_brocast(self, "分解系统30级开启!", "red")
        return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_Decompose_9P": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_decompose_stage9p.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func():
        if native_page_layer == page: _close_native_page()
    )

func _open_stage9q_task_award() -> void:
    if is_instance_valid(profile_popup) or _a5_ui_account == null: return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_TaskAward_9Q": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_task_award_stage9q.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func():
        if native_page_layer == page: _close_native_page()
    )

func _open_stage9r_friend() -> void:
    if is_instance_valid(profile_popup) or _a5_ui_account == null: return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_Friend_9R": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_friend_stage9r.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func(): if native_page_layer == page: _close_native_page())

func _open_stage9s_lib() -> void:
    if is_instance_valid(profile_popup) or _a5_ui_account == null: return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_Lib_9S": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_lib_stage9s.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); page.tree_exiting.connect(func(): _set_bottom_nav_hidden(false)); _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func(): if native_page_layer == page: _close_native_page())

func _open_stage9t_option() -> void:
    if is_instance_valid(profile_popup) or _a5_ui_account == null: return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_Option_9T": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_option_stage9t.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func(): if native_page_layer == page: _close_native_page())
    page.connect("open_invite_over_home_requested", func():
        if native_page_layer == page: _close_native_page()
        var inv: Control = preload("res://scripts/original_brain/mainline_option_stage9t.gd").new()
        if inv.call("configure_invite_standalone", _a5_ui_account):
            native_page_layer = inv; add_child(inv)
            inv.connect("close_requested", func(): if native_page_layer == inv: _close_native_page())
        else: inv.free()
    )

func _open_stage9u_server_notice() -> void:
    if is_instance_valid(profile_popup): return
    if is_instance_valid(native_page_layer):
        if native_page_layer.name == "NativePage_ServerNotice_9U": return
        _close_native_page()
    var page: Control = preload("res://scripts/original_brain/mainline_server_notice_stage9u.gd").new()
    if not page.call("configure", _a5_ui_account): page.free(); return
    native_page_layer = page; add_child(page); _a11o2ba_enter_formmain_shell(page)
    page.connect("close_requested", func(): if native_page_layer == page: _close_native_page())

func _mount_stage9v_global_chat() -> void:
    if is_instance_valid(_global_chat_9v): return
    var ch: Control = preload("res://scripts/original_brain/mainline_chat_stage9v.gd").new()
    if ch.call("configure", _a5_ui_account):
        _global_chat_9v = ch
        add_child(ch)
        var t_vis := Timer.new(); t_vis.wait_time = 0.35; t_vis.autostart = true
        t_vis.timeout.connect(func():
            if is_instance_valid(_global_chat_9v):
                var in_fight: bool = is_instance_valid(_stage7b_engine) and bool(_stage7b_engine.get("is_battle_running"))
                _global_chat_9v.call("set_widget_visible", not in_fight)
        )
        add_child(t_vis)
    else:
        ch.free()
