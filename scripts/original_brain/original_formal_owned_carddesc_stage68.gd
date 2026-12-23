extends "res://scripts/a8c_mainline_carddesc.gd"
# Reuse the original formal Ninghai renderer, never its virtual Lv1 stat override.
# This first owned visual slice is DETAIL ONLY, empty equipment, no writes.
var _instance_view: Dictionary = {}

func configure_instance(projected: Dictionary) -> bool:
    if not projected.get("ok",false) or not projected.get("renderer_qualified",false) or projected.get("card_id")!=156502004 or projected.get("equipped_count")!=0 or projected.get("mode")!="LOCAL_INSTANCE_DETAIL_READONLY":
        return false
    if not projected.get("attributes",{}).get("ok",false): return false
    _instance_view=projected.duplicate(true)
    return true

func setup() -> void:
    if _instance_view.is_empty(): return
    super.setup()
    name="A11B_Formal_Owned_CardDesc"
    set_meta("a11b_instance_id",_instance_view["instance_id"])
    set_meta("a11b_scope","RESPONSE_FIXTURE_ONLY")
    # Source equipment tab remains visible but disabled; original prefab is not
    # yet qualified for owned slot lock / icons / enchant. Swipes are also fenced.
    _a8c_equip.disabled=true
    _a8c_equip.tooltip_text="持有装备视图尚未认证"
    var native_tab: Control=native_nodes.get("idPage2",null)
    if is_instance_valid(native_tab):
        var native_input: Button=native_tab.get_node_or_null("NativeButtonInput") as Button
        if is_instance_valid(native_input):
            native_input.disabled=true
            native_input.tooltip_text="持有装备视图尚未认证"
    mouse_filter=Control.MOUSE_FILTER_STOP

func _activate_page(number: int) -> void:
    if number!=1 and not (number==3 and get_meta("a11d_equipment_fixture",false)): return
    super._activate_page(number)

func _a8e_close_carddesc() -> void:
    # Native XML close input must return to the same CardList, not free an
    # unrecognized modal and leave the list hidden.
    return_to_signin.emit()

func next_by_original_swipe(_direction: int) -> void:
    pass

func _a8e_level_label(_card: Dictionary) -> String:
    return "Lv."+str(int(_instance_view.get("level",0)))

func _info_text(fx: Control, source_id: String, txt: String, origin: String, size_px: int=22, x: float=0.0, width_px: float=210.0, height_px: float=40.0, grey: bool=false, wrapped: bool=false) -> void:
    if source_id not in ["idLV","idTujian_zi_A_07","idTujian_zi_A_08","idTujian_zi_A_09"]:
        super._info_text(fx,source_id,txt,origin,size_px,x,width_px,height_px,grey,wrapped)
        return
    var a: Dictionary=_instance_view["attributes"]
    var fields: Dictionary={"idLV":_a8e_level_label({}),"idTujian_zi_A_07":"兵力 "+str(int(a["hp"])),"idTujian_zi_A_08":"攻击 "+str(int(a["att"])),"idTujian_zi_A_09":"防御 "+str(int(a["def"]))}
    # Direct call to the same original timeline text binder; bypass A8C's
    # SignIn-only virtual Lv1 rewrite without modifying the certified parent.
    txt=fields[source_id]
    var ok: bool=bool(fx.call("bind_source_text",source_id,txt,size_px,x,width_px,height_px,grey,wrapped))
    info_source_bindings[source_id]={"bound":ok,"origin":"A11B_LOCAL_INSTANCE_ATTRIBUTES","text":txt,"requires_player_state":true}
    if not ok: info_unresolved.append(source_id)

func instance_report() -> Dictionary:
    return _instance_view.duplicate(true)
