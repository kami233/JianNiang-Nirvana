extends Control

# R0.10A8I1: Source-contract adapter ONLY. No new GBaseInfo game rules.
# Original: UIHeadInfo.lua Update(self) reacts to Event_BaseInfo_Changed.
# Current GM adapter: refreshes the same documented fields when the saved JSON changes.
# Invalid original XML fields (idLevel y="3x") are not guessed or rendered.

const CONTRACT_FILE: String = "res://legacy_ui/R0_10A8I_HEADINFO_SOURCE_CONTRACT.json"

var _gm_path: String = ""
const Profile = preload("res://scripts/original_brain/original_formal_baseinfo_projection_stage67.gd")
var _profile: RefCounted = Profile.new()
var _last_report: Dictionary = {}
var _rows: Dictionary = {}
var _items: Dictionary = {}
var _level_label: Label = null
var _exp_bar: TextureProgressBar = null
var _exp_spark: TextureRect = null
var _last_r4_gen: int = -1
var _refresh_timer: Timer

func configure() -> bool:
    var root: String = ProjectSettings.globalize_path("res://").trim_suffix("/")
    _gm_path = ProjectSettings.globalize_path("user://jn_nirvana_save/jn_gm_player_state_v1.json")
    var contract: Dictionary = _read_json(CONTRACT_FILE)
    if contract.is_empty():
        push_error("A8I HeadInfo: source contract not found")
        return false
    var candidates: Variant = contract.get("label_contracts", {})
    if typeof(candidates) != TYPE_DICTIONARY:
        push_error("A8I HeadInfo: malformed label contract")
        return false
    _rows = candidates
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    position = Vector2.ZERO
    size = Vector2(640.0, 157.0)
    z_index = 155
    _create_source_labels()
    _refresh_from_gm(true)
    _refresh_timer = Timer.new()
    _refresh_timer.wait_time = 1.0
    _refresh_timer.autostart = true
    _refresh_timer.timeout.connect(func(): _refresh_from_gm(false))
    add_child(_refresh_timer)
    print("A8I1_HEADINFO_SOURCE_BRIDGE_READY source=UIHeadInfo.xml invalid_level_pos=3x labels=%d" % _items.size())
    return true

func _read_json(path_value: String) -> Dictionary:
    if not FileAccess.file_exists(path_value):
        return {}
    var f: FileAccess = FileAccess.open(path_value, FileAccess.READ)
    if f == null:
        return {}
    var parsed: Variant = JSON.parse_string(f.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        return {}
    return parsed

func _create_source_labels() -> void:
    for raw_key in _rows.keys():
        var key: String = str(raw_key)
        var r: Variant = _rows[key]
        if typeof(r) != TYPE_DICTIONARY:
            continue
        var spec: Dictionary = r
        if str(spec.get("position_status", "")) != "SOURCE_EXACT":
            print("A8I1_HEADINFO_UNRESOLVED id=%s pos=%s" % [key, str(spec.get("raw_pos", {}))])
            continue
        var font_path: String = str(spec.get("font_resource", ""))
        if not font_path.is_empty() and not ResourceLoader.exists("res://legacy_res/" + font_path):
            print("A8I1_HEADINFO_FONT_UNRESOLVED id=%s font=%s" % [key, font_path])
            continue
        var row := Label.new()
        row.name = key
        row.text = ""
        row.mouse_filter = Control.MOUSE_FILTER_IGNORE
        row.visible = false
        var fs: int = int(spec.get("font_size", 24))
        row.add_theme_font_size_override("font_size", fs)
        if not font_path.is_empty():
            var native_font: Font = load("res://legacy_res/" + font_path)
            if native_font != null:
                row.add_theme_font_override("font", native_font)
        row.modulate = Color.WHITE
        if font_path.is_empty():
            row.add_theme_constant_override("outline_size", 2)
            row.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
        var box_h: float = 30.0
        var by_raw: float = float(spec.get("baseline_y", 0.0))
        # 对齐 ding.png 上排 29px 槽位 (y=45..74) 与下排 29px 槽位 (y=96..125) 严格垂直居中!
        var slot_y: float = 95.0 if by_raw > 90.0 else 44.0
        if not font_path.is_empty(): slot_y = 46.0
        row.position = Vector2(float(spec.get("screen_x", 0.0)), slot_y)
        row.size = Vector2(float(spec.get("max_width", 220.0)), box_h)
        row.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        add_child(row)
        _items[key] = row
    if OS.get_environment("JN_O10DBA_ENTRY") != "1":
        _ensure_extra_hud_nodes()


func _ensure_extra_hud_nodes() -> void:
    if _level_label == null:
        var lv := Label.new()
        lv.name = "idLevel_Fixed"
        lv.mouse_filter = Control.MOUSE_FILTER_IGNORE
        lv.visible = false
        lv.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        lv.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        lv.position = Vector2(4.0, 126.0)
        lv.size = Vector2(88.0, 24.0)
        if ResourceLoader.exists("res://legacy_res/UIFont/zhujiemiantili20haowei.fnt"):
            var fnt: Font = load("res://legacy_res/UIFont/zhujiemiantili20haowei.fnt")
            if fnt != null:
                lv.add_theme_font_override("font", fnt)
        else:
            lv.add_theme_font_size_override("font_size", 18)
        add_child(lv)
        _level_label = lv
    if _exp_bar == null and ResourceLoader.exists("res://legacy_res/UIPlay/MainMenu/jingyan.png"):
        var tex: Texture2D = load("res://legacy_res/UIPlay/MainMenu/jingyan.png")
        if tex != null:
            var bar := TextureProgressBar.new()
            bar.name = "idExpProgress"
            bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
            bar.texture_progress = tex
            bar.fill_mode = TextureProgressBar.FILL_LEFT_TO_RIGHT
            bar.min_value = 0.0
            bar.max_value = 100.0
            bar.step = 0.1
            bar.value = 0.0
            var th_px: float = tex.get_height()
            bar.position = Vector2(94.0, 137.0)
            bar.size = tex.get_size()
            bar.visible = false
            add_child(bar)
            _exp_bar = bar
            if ResourceLoader.exists("res://legacy_res/UIPlay/MainMenu/btn-jingyan-nor.png"):
                var stex: Texture2D = load("res://legacy_res/UIPlay/MainMenu/btn-jingyan-nor.png")
                if stex != null:
                    var sp := TextureRect.new()
                    sp.name = "idExpSprite"
                    sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
                    sp.texture = stex
                    sp.position = Vector2(0.0, 0.0)
                    bar.add_child(sp)
                    _exp_spark = sp

func _apply_labels(report: Dictionary) -> void:
    var vals: Dictionary = report.get("labels", {}) if report.get("ok",false) else {}
    for key in _items:
        var label_node: Label = _items[key]
        label_node.text = str(vals.get(key,""))
        label_node.visible = vals.has(key)
        label_node.tooltip_text = "GM_DEV_ONLY" if report.get("scope")=="GM_DEV_ONLY" else ""
    if _level_label != null:
        var lv_txt: String = str(report.get("level_text", ""))
        if lv_txt.is_empty() and report.get("level") != null:
            lv_txt = "Lv. %d" % int(report["level"])
        _level_label.text = lv_txt.replace("Lv. ", "Lv.")
        _level_label.visible = report.get("ok", false) and not lv_txt.is_empty()
    if _exp_bar != null:
        var pct: float = clampf(float(report.get("exp_percentage", 0.0)), 0.0, 100.0)
        _exp_bar.value = pct
        _exp_bar.visible = report.get("ok", false)
        if _exp_spark != null:
            var bw: float = _exp_bar.size.x
            _exp_spark.position = Vector2(clampf(bw * pct / 100.0 - _exp_spark.size.x * 0.5, -8.0, bw - 8.0), -7.0)

func _refresh_from_gm(force_value: bool) -> void:
    if OS.get_environment("JN_MAINLINE_R4_GM") == "1" and get_parent() != null:
        var acct: Variant = get_parent().get("_a5_ui_account")
        if acct != null and acct is Object:
            var head: Variant = acct.get("_head")
            if head is Dictionary and head.get("ok", false):
                var gen: int = int(head.get("generation", -1))
                if not force_value and gen == _last_r4_gen:
                    return
                _last_r4_gen = gen
                var st: Dictionary = head.get("state", {})
                var store_sc: Script = preload("res://scripts/original_brain/original_persistent_player_store_stage90cb.gd")
                var pkt: Dictionary = store_sc.new().call("packet_from_state", st)
                var proj: Dictionary = _profile.call("project_response", pkt)
                if proj.get("ok", false):
                    proj["scope"] = "R4_PRIVATE_GM_ACCOUNT_LIVE_HUD"
                    _last_report = proj.duplicate(true)
                    _apply_labels(proj)
                    return
    var report: Dictionary = _profile.call("read_gm",_gm_path)
    if not force_value and report==_last_report:
        return
    _last_report=report.duplicate(true)
    _apply_labels(report)
    # No account values or personal names in return ZIP logs.
    print("A11A_HUD_QUALIFICATION scope=%s ok=%s reason=%s fields=%d live_player=false" % [str(report.get("scope","")),str(report.get("ok",false)),str(report.get("reason","")),report.get("labels",{}).size()])

func qualification_status() -> Dictionary:
    var root_path: String=ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()
    var receipt: RefCounted=preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd").new()
    var local: Dictionary=_profile.call("local_account_status",receipt.call("snapshot",root_path.path_join("_SAVE/signin_local_state.json")))
    return {"gm_ok":_last_report.get("ok",false),"gm_reason":_last_report.get("reason",""),"gm_fields":_last_report.get("labels",{}).size(),"local_account_ok":local.get("ok",false),"source_gate_limit":Profile.GUIDE_LIMIT,"live_player":false,"owned_detail":false,"master_blocked":14}

# Explicit pilot uses the existing source positions/fonts and projection, never GM refresh.
func configure_pilot_readonly(packet: Dictionary) -> bool:
    if OS.get_environment("JN_O10DBA_ENTRY")!="1" or _refresh_timer!=null or not _items.is_empty(): return false
    var report: Dictionary=_profile.call("project_response",packet)
    if not report.get("ok",false): return false
    var contract: Dictionary=_read_json(CONTRACT_FILE)
    var candidates: Variant=contract.get("label_contracts",{})
    if not candidates is Dictionary or candidates.is_empty(): return false
    _rows=candidates
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    position=Vector2.ZERO
    size=Vector2(640.0,157.0)
    z_index=155
    _create_source_labels()
    if _items.size()!=5: return false
    report["scope"]="OFFLINE_PILOT_READONLY"
    _last_report=report.duplicate(true)
    _apply_labels(report)
    return true
func pilot_hud_witness() -> Dictionary:
    if OS.get_environment("JN_O10DBA_ENTRY")!="1" or _last_report.get("scope")!="OFFLINE_PILOT_READONLY": return {}
    var labels: Dictionary={}
    for key in _items:
        var item: Label=_items[key]
        if item.visible: labels[key]=item.text
    return {"labels":labels,"gm_timer_absent":_refresh_timer==null,"scope":_last_report["scope"]}
