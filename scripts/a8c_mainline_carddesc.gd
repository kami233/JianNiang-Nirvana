extends "res://scripts/a7i_native_preview.gd"
# A8C: Formal SignIn CardDesc, only for verified source card 156502004.
# This is a staged, reversible integration of the A7ZB original-source renderer.
# Explicitly suppress A7 laboratory input paths and original-disabled photo path.
signal return_to_signin

var _a8c_close: TextureButton
var _a8c_detail: TextureButton
var _a8c_equip: TextureButton
var _a8c_binding: Node

# A10N: this wrapper is the SignIn configuration preview, never an owned instance.
const A10NPreview = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
var _a10n_preview: RefCounted = A10NPreview.new()

func _a8e_level_label(_card: Dictionary) -> String:
    return "Lv.1"

func _info_text(fx: Control, source_id: String, txt: String, origin: String, size_px: int=22, x: float=0.0, width_px: float=210.0, height_px: float=40.0, grey: bool=false, wrapped: bool=false) -> void:
    if source_id in ["idLV", "idTujian_zi_A_07", "idTujian_zi_A_08", "idTujian_zi_A_09"]:
        var view: Dictionary = _a10n_preview.call("resolve_preview", 156502004, 1)
        if bool(view.get("ok", false)):
            var field_text: Dictionary = {"idLV":"Lv.1", "idTujian_zi_A_07":"兵力 " + str(view["hp"]), "idTujian_zi_A_08":"攻击 " + str(view["att"]), "idTujian_zi_A_09":"防御 " + str(view["def"])}
            txt = str(field_text[source_id])
            origin = "A10N_SOURCE_VIRTUAL_LV1_GUILD_BASELINE_ZERO"
            set_meta("a10n_card_preview", view)
            set_meta("a10o_catalog_bound", view.get("catalog_source", ""))
            if source_id == "idTujian_zi_A_09":
                print("A10N_FORMAL_CARDDESC_BOUND id=156502004 mode=VIRTUAL_LV1 hp=597 att=301 def=150 guild=BASELINE_ZERO")
    super._info_text(fx, source_id, txt, origin, size_px, x, width_px, height_px, grey, wrapped)

func setup() -> void:
    super.setup()
    name = "A8C_Formal_CardDesc_156502004"
    position = Vector2.ZERO
    size = Vector2(640, 1138)
    mouse_filter = Control.MOUSE_FILTER_PASS
    # The A7G predecessor built a lab-only photo layer: never expose it formally.
    if is_instance_valid(_photo_overlay):
        _photo_overlay.queue_free()
        _photo_overlay = null
    for old_name in ["idPage1", "idPage2", "idNewClose"]:
        # A11E1: only suppress the old direct-child controls, never the XML owner.
        var old: Control = get_node_or_null(NodePath(old_name)) as Control
        if is_instance_valid(old):
            old.hide()
            old.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _a8c_detail = _a8c_button("idPage1_SourceTabEntry", "Res/UIPlay/CardDesc/btn_xiangqing_nor.png", Vector2(419, 27), Vector2(90, 64), func(): _activate_page(1))
    _a8c_equip = _a8c_button("idPage2_SourceTabEntry", "Res/UIPlay/CardDesc/btn_zhuangbei_nor.png", Vector2(520, 27), Vector2(90, 64), func(): _activate_page(3))
    # A11E1: do not construct a second return texture/input at all.
    # The source XML idNewClose / NativeButtonInput owns the close route.
    _a8c_close = null
    # Keep compatibility references for the inherited detail-only gate,
    # but never render or intercept input with these redundant tab proxies.
    for proxy in [_a8c_detail, _a8c_equip]:
        proxy.hide()
        proxy.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var binder_script: GDScript = load("res://scripts/a8c_mainline_carddesc_state.gd") as GDScript
    if binder_script == null:
        push_error("A8C mainline data binder missing")
        return
    _a8c_binding = binder_script.new() as Node
    add_child(_a8c_binding)
    _a8c_binding.call("configure", self)
    print("A8C_FORMAL_CARDDESC_READY source=156502004 tabs=DETAIL_EQUIPMENT photo=ORIGINAL_DISABLED")

func _a8c_button(node_name: String, resource_path: String, xy: Vector2, wh: Vector2, action: Callable) -> TextureButton:
    var button := TextureButton.new()
    button.name = node_name
    button.texture_normal = _resource(resource_path)
    button.ignore_texture_size = true
    button.stretch_mode = TextureButton.STRETCH_SCALE
    button.position = xy
    button.size = wh
    button.z_index = 1900
    button.mouse_filter = Control.MOUSE_FILTER_STOP
    button.pressed.connect(action)
    add_child(button)
    return button

func next_by_original_swipe(_direction: int) -> void:
    # Current UICardDesc XML has two tabs. Old lab relation page is not an entry.
    _activate_page(3 if current_page == 1 else 1)

func _input(event: InputEvent) -> void:
    if event is InputEventKey:
        var k: InputEventKey = event as InputEventKey
        if k.pressed and not k.echo:
            if k.keycode == KEY_ESCAPE:
                return_to_signin.emit()
                get_viewport().set_input_as_handled()
                return
            # F4 / F5 were experimental, NOT the original CardDesc interface.
            if k.keycode in [KEY_F4, KEY_F5, KEY_F6, KEY_F7, KEY_F10, KEY_F12]:
                get_viewport().set_input_as_handled()
                return
            if k.keycode == KEY_F8:
                var path_value: String = "user://a8c_capture/carddesc_" + str(Time.get_unix_time_from_system()) + ".png"
                DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://a8c_capture"))
                var texture: Texture2D = get_viewport().get_texture()
                if texture != null:
                    var picture: Image = texture.get_image()
                    if picture != null and picture.save_png(path_value) == OK:
                        print("A8C_SCREENSHOT " + ProjectSettings.globalize_path(path_value))
                get_viewport().set_input_as_handled()
                return
    super._input(event)
