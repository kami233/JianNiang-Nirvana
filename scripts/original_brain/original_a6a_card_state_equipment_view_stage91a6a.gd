extends "res://scripts/original_brain/original_formal_equipment_carddesc_stage70.gd"
# A6A scoped read-only view. Reuse source native geometry and six-slot renderer.
var _a6a_portrait: String=""
var _a6a_state: int=0
var _a6a_protected: bool=false
var _a6a_protection_ready: bool=false

static func portrait_path(icon: String,state: int) -> String:
    var suffix: int=1 if state==2 else (2 if state==3 else 0)
    return "Res/Cards/Alats/"+icon+"_"+str(suffix)+".png"

func configure_instance(projected: Dictionary) -> bool:
    if OS.get_environment("JN_O11A6A_EXPLICIT_TEST")!="1" or not projected.get("a6a_qualified",false): return false
    var packet: Dictionary=projected.get("packet",{})
    var s7_v: bool = OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1"
    if not s7_v and (not packet.get("m_protected") is bool or int(packet.get("m_bt_level",-1))!=0 or not packet.get("m_slots",[1]).is_empty()): return false
    var state: int=clampi(int(packet.get("m_NowDamagedState",0)),0,3)
    var cfg: Dictionary=projected.get("config",{})
    var path: String=str(projected.get("a6a_portrait",""))
    if path.is_empty(): path = portrait_path(str(cfg.get("c_icon","")),state)
    if not ResourceLoader.exists("res://legacy_res/"+path.trim_prefix("Res/")): return false
    if not s7_v and (path!=portrait_path(str(cfg.get("c_icon","")),state) or (state in [2,3] and (state!=2 or OS.get_environment("JN_O11A6A_ADMITTED_ART")!="1" or path!="Res/Cards/Alats/156502004_1.png"))): return false
    if not super.configure_instance(projected): return false
    _a6a_portrait=path
    _a6a_state=state
    _a6a_protected=packet["m_protected"]
    return true

func _asset(path: String) -> Texture2D:
    # The inherited XML native maker requests the normal art; substitute only
    # this exact card portrait, never any other source resource.
    if not _a6a_portrait.is_empty() and path==portrait_path(str(_instance_view["config"]["c_icon"]),0):
        return super._asset(_a6a_portrait)
    return super._asset(path)

func _activate_page(number: int) -> void:
    if number not in [1,3]: return
    super._activate_page(number)
    _apply_protection()

func _apply_protection() -> void:
    _a6a_protection_ready=false
    var holder: Control=native_nodes.get("idProtectBtnNode",null)
    var protect: Control=native_nodes.get("idProtect",null)
    var unprotect: Control=native_nodes.get("idUnProtect",null)
    var marry: Control=native_nodes.get("idMarry",null)
    if not is_instance_valid(holder) or not is_instance_valid(protect) or not is_instance_valid(unprotect) or not is_instance_valid(marry): return
    holder.visible=current_page==1
    marry.hide()
    var tex: Texture2D=super._asset("Res/UIPlay/btn-2-nor.png")
    var font: Font=load("res://legacy_res/UIFont/25haohan.fnt") as Font if ResourceLoader.exists("res://legacy_res/UIFont/25haohan.fnt") else null
    if tex==null or font==null: return
    # XML PreSize 114x38; Lua sets x=0 for non-marriage controls. The
    # centered-button anchor conversion is a visual review item.
    for node in [protect,unprotect]:
        var shown: bool=current_page==1 and ((node==unprotect)==_a6a_protected)
        node.visible=shown
        node.position=Vector2(-57,-19)
        node.size=Vector2(114,38)
        node.mouse_filter=Control.MOUSE_FILTER_IGNORE
        for existing in node.get_children():
            if existing is CanvasItem: existing.hide()
            if existing is Control: existing.mouse_filter=Control.MOUSE_FILTER_IGNORE
            if existing is BaseButton: existing.disabled=true
        var pic: TextureRect=TextureRect.new()
        pic.name="A6A_SourceButtonTexture"
        pic.texture=tex;pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;pic.stretch_mode=TextureRect.STRETCH_SCALE
        pic.size=node.size;pic.mouse_filter=Control.MOUSE_FILTER_IGNORE;node.add_child(pic)
        var label: Label=Label.new()
        label.name="A6A_SourceButtonLabel";label.text="解除保护" if node==unprotect else "保 护"
        var _rt_s := get_tree().current_scene if get_tree() != null else null; var _npl_s: Variant = _rt_s.get("native_page_layer") if _rt_s != null else null; if _npl_s is Node and ("签到" in (_npl_s as Node).name or "SignIn" in (_npl_s as Node).name): node.visible = false
        label.add_theme_font_override("font",font);label.add_theme_font_size_override("font_size",25)
        label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
        label.size=node.size;label.mouse_filter=Control.MOUSE_FILTER_IGNORE;node.add_child(label)
        if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1":
            var hit_p: Button = node.get_node_or_null("S7ProtectHit") as Button
            if hit_p == null:
                hit_p = Button.new(); hit_p.name = "S7ProtectHit"; hit_p.flat = true; hit_p.size = node.size; hit_p.focus_mode = Control.FOCUS_NONE
                var want_val: bool = (node == protect)
                hit_p.pressed.connect(func():
                    var acct: RefCounted = get_meta("s7_account_owner", null) as RefCounted
                    if acct == null and is_inside_tree() and get_tree().current_scene != null: acct = get_tree().current_scene.get("_a5_ui_account") as RefCounted
                    var ciid: int = int(_instance_view.get("instance_id", 0))
                    if acct == null or ciid <= 0: return
                    var r_p: Dictionary = acct.call("s7_toggle_protect", ciid, want_val)
                    var host_s: Node = get_tree().current_scene if is_inside_tree() else null
                    if r_p.get("published", false):
                        _a6a_protected = want_val
                        _apply_protection()
                        if host_s != null:
                            preload("res://scripts/original_brain/mainline_dialogs_stage7.gd").show_brocast(host_s, "舰娘已保护" if want_val else "已解除保护", "green")
                )
                node.add_child(hit_p)
        var readonly_button: Button=Button.new();readonly_button.name="A6A_ReadOnlyInput";readonly_button.flat=true;readonly_button.disabled=true
        readonly_button.mouse_filter=Control.MOUSE_FILTER_IGNORE;readonly_button.focus_mode=Control.FOCUS_NONE;readonly_button.size=node.size;node.add_child(readonly_button)
    _a6a_protection_ready=true

func state_report() -> Dictionary:
    var p: Control=native_nodes.get("idProtect",null)
    var u: Control=native_nodes.get("idUnProtect",null)
    var h: Control=native_nodes.get("idProtectBtnNode",null)
    var pic: TextureRect=card_root_node.get_node_or_null("OriginalTexture") as TextureRect if is_instance_valid(card_root_node) else null
    var okay: bool=_a6a_protection_ready and is_instance_valid(p) and is_instance_valid(u) and is_instance_valid(h) and is_instance_valid(pic) and pic.texture!=null
    var no_write: bool=okay
    var labels: Array=[]
    for node in [p,u]:
        if not is_instance_valid(node): no_write=false;continue
        var b: Button=node.get_node_or_null("A6A_ReadOnlyInput") as Button
        var lbl: Label=node.get_node_or_null("A6A_SourceButtonLabel") as Label
        var surface: TextureRect=node.get_node_or_null("A6A_SourceButtonTexture") as TextureRect
        okay=okay and is_instance_valid(surface) and surface.texture!=null and surface.texture.resource_path=="res://legacy_res/UIPlay/btn-2-nor.png" and is_instance_valid(lbl) and node.size==Vector2(114,38) and node.get_parent()==h
        no_write=no_write and is_instance_valid(b) and b.disabled and b.mouse_filter==Control.MOUSE_FILTER_IGNORE and b.pressed.get_connections().is_empty()
        labels.append(lbl.text if is_instance_valid(lbl) else "")
    return {"ok":okay,"iid":int(_instance_view.get("instance_id",0)),"page":current_page,"damage":_a6a_state,"protected":_a6a_protected,"portrait":pic.texture.resource_path if okay else "","protect_visible":p.is_visible_in_tree() if okay else false,"unprotect_visible":u.is_visible_in_tree() if okay else false,"holder_visible":h.is_visible_in_tree() if okay else false,"labels":labels,"read_only":no_write,"packet":_instance_view.get("packet",{}).duplicate(true),"token":_instance_view.get("token","")}
