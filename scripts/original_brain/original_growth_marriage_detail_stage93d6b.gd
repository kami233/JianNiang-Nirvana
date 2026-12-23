extends "res://scripts/original_brain/original_a6a_card_state_equipment_view_stage91a6a.gd"
signal marriage_requested
const GrowthIdentity93="res://legacy_ui/original_brain/STAGE93D6B_GROWTH_DETAIL_IDENTITIES.json"
var _marriage_modal93: bool=false
var _marriage_ready93: bool=false
func configure_instance(projected: Dictionary) -> bool:
    if OS.get_environment("JN_O13_STAGE93D6B_EXPLICIT_TEST")!="1" or not projected.get("a6a_qualified",false) or not projected.get("render_ok",false): return false
    if not projected.get("ok",false) or projected.get("mode")!="LOCAL_INSTANCE_DETAIL_READONLY" or projected.get("live_player",true) or projected.get("gameplay_authorized",true) or not projected.get("attributes",{}).get("ok",false): return false
    var packet: Dictionary=projected["packet"]
    if not packet.get("m_protected") is bool or int(packet.get("m_bt_level",-1))!=0 or not packet.get("m_slots",[1]).is_empty() or int(packet["m_NowDamagedState"]) not in [0,1]: return false
    var registry: Variant=JSON.parse_string(FileAccess.get_file_as_string(GrowthIdentity93))
    var inherited_identity: Variant=JSON.parse_string(FileAccess.get_file_as_string(IdentityPath))
    if not registry is Dictionary or not inherited_identity is Dictionary: return false
    var cid: int=int(packet["m_card_id"])
    var rec: Dictionary=registry.get("records",{}).get(str(cid),{})
    var cfg: Dictionary=projected["config"]
    if rec.is_empty() or int(cfg["id"])!=cid or cfg["name"]!=rec["name"] or str(cfg["c_icon"])!=rec["icon"] or cfg["color"]!=rec["color"]: return false
    for key in ["portrait","quality","signature"]:
        if not str(rec[key]).is_empty() and not ResourceLoader.exists("res://legacy_res/"+str(rec[key]).trim_prefix("Res/")): return false
    var slots: Array=projected.get("slots",[])
    if slots.size()!=6: return false
    _gear_rows.clear()
    for i in range(6):
        var row: Dictionary=slots[i]
        if int(row["slot"])!=i or row["equipped"]: return false
        _gear_rows.append(row.duplicate(true))
    _identity_contract=inherited_identity;_identity=rec.duplicate(true);_instance_view=projected.duplicate(true)
    _a6a_portrait=str(rec["portrait"]);_a6a_state=int(packet["m_NowDamagedState"]);_a6a_protected=packet["m_protected"]
    set_meta("a11d_equipment_fixture",true)
    return true
func set_marriage_modal(active: bool) -> void: _marriage_modal93=active
func _input(event: InputEvent) -> void:
    if _marriage_modal93: return
    super._input(event)
func _marker93(key: String,asset: String,shown: bool) -> bool:
    var n: Control=native_nodes.get(key,null)
    if not is_instance_valid(n): return false
    n.visible=shown
    var pic: TextureRect=n.get_node_or_null("OriginalTexture") as TextureRect
    if pic!=null and pic.texture!=null and pic.texture.resource_path=="res://legacy_res/"+asset: return true
    return _sprite(native_nodes,key,"Res/"+asset,shown)
func _apply_protection() -> void:
    super._apply_protection()
    _marriage_ready93=false
    var cid: int=int(_instance_view["card_id"])
    var stage: int=floori(float(cid%100)/10.0)
    var plus: int=floori(float(cid%1000)/100.0)
    var h: Control=native_nodes.get("idNodeDingHun",null)
    var holder: Control=native_nodes.get("idProtectBtnNode",null)
    var marry: Control=native_nodes.get("idMarry",null)
    if h==null or holder==null or marry==null: return
    h.visible=current_page==1 and stage in [1,2]
    var ok: bool=true
    for i in range(1,9):
        ok=_marker93("idHeartBg"+str(i),"UIPlay/Marry/heart.png",stage in [1,2]) and ok
        ok=_marker93("idHeartImg"+str(i),"UIPlay/Marry/heart_over.png",stage in [1,2] and i<=plus) and ok
    ok=_marker93("idFlowerBg","UIPlay/Marry/flower.png",stage==1) and ok
    ok=_marker93("idFlowerImg","UIPlay/Marry/flower_hover.png",stage==1 and plus==9) and ok
    ok=_marker93("idRingBg","UIPlay/Marry/ring.png",stage==2) and ok
    ok=_marker93("idRingImg","UIPlay/Marry/ring_hover.png",stage==2 and plus==9) and ok
    var show_button: bool=current_page==1 and plus==9 and stage in [0,1] and str(_instance_view["config"]["color"]) in ["purple","orange"]
    marry.visible=show_button
    if show_button:
        for key in ["idProtect","idUnProtect"]:
            var p: Control=native_nodes.get(key,null)
            if p!=null: p.position=Vector2(-177,-19)
        marry.position=Vector2(63,-19);marry.size=Vector2(114,38)
        for child in marry.get_children():
            if child is CanvasItem: child.hide()
            if child is Control: child.mouse_filter=Control.MOUSE_FILTER_IGNORE
            if child is BaseButton: child.disabled=true
        var b:=TextureButton.new();b.name="MarriageInput93";b.ignore_texture_size=true;b.stretch_mode=TextureButton.STRETCH_SCALE;b.size=marry.size
        b.texture_normal=_asset("Res/UIPlay/btn-2-nor.png");b.texture_pressed=_asset("Res/UIPlay/btn-2-sel.png");b.texture_disabled=_asset("Res/UIPlay/btn-2-dis.png");marry.add_child(b)
        b.pressed.connect(func(): marriage_requested.emit())
        var label:=Label.new();label.name="idMarriageText";label.text="订 婚" if stage==0 else "结 婚";label.size=b.size;label.mouse_filter=Control.MOUSE_FILTER_IGNORE
        var font: Font=load("res://legacy_res/UIFont/25haohan.fnt") as Font
        if font==null: ok=false
        else: label.add_theme_font_override("font",font)
        label.add_theme_font_size_override("font_size",25);label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;b.add_child(label)
        ok=ok and b.texture_normal!=null and b.texture_pressed!=null and b.texture_disabled!=null
    _marriage_ready93=ok
func marriage_report93() -> Dictionary:
    var hearts: int=0
    for i in range(1,9):
        var n: Control=native_nodes.get("idHeartImg"+str(i),null)
        if n!=null and n.is_visible_in_tree(): hearts+=1
    var flower: Control=native_nodes.get("idFlowerImg",null)
    var ring: Control=native_nodes.get("idRingImg",null)
    var flower_bg: Control=native_nodes.get("idFlowerBg",null)
    var ring_bg: Control=native_nodes.get("idRingBg",null)
    var b: Control=native_nodes.get("idMarry",null)
    return {"ok":_marriage_ready93,"iid":int(_instance_view["instance_id"]),"cfg":int(_instance_view["card_id"]),"hearts":hearts,"flower":flower!=null and flower.is_visible_in_tree(),"ring":ring!=null and ring.is_visible_in_tree(),"flower_bg":flower_bg!=null and flower_bg.is_visible_in_tree(),"ring_bg":ring_bg!=null and ring_bg.is_visible_in_tree(),"button":b!=null and b.is_visible_in_tree()}
