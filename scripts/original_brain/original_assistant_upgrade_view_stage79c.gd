extends "res://scripts/original_brain/original_formal_upgrade_detail_stage79.gd"
# Keep M1A shared geometry and texture layering unchanged; source-specific overrides only.
const AssistantPort=preload("res://scripts/original_brain/original_assistant_upgrade_projection_stage79c.gd")
func configure(row: Dictionary,inv: Array,counts: Dictionary,level: int,money: int) -> bool:
    port=AssistantPort.new()
    if not super.configure(row,inv,counts,level,money): return false
    name="NativePage_AssistantUpgrade_A11M2"
    var title: Label=get_node("idFullWinTitle") as Label
    title.text="船宝宝"
    title.size=title.get_combined_minimum_size()
    title.position=Vector2(329,35)-title.size*0.5
    return true
func _portrait(p: Control,id: String,cfg: Dictionary,lv: int,enchant: int,at: Vector2,target: bool) -> void:
    super._portrait(p,id,cfg,lv,-1,at,target)
    var portrait: Control=p.get_node(id) as Control
    portrait.get_node("idLevel").hide()
    portrait.get_node("idKaiFaLevelDi").hide()
func _level_rich_line(parent: Label,is_target: bool) -> void:
    super._level_rich_line(parent,is_target)
    var suffix: Label=parent.get_node("idEquieLevel" if is_target else "idNowEquieLevel") as Label
    suffix.add_theme_color_override("font_color",Color("FFFBF0"))
func _number(v: float) -> String:
    # Lua tostring does not append .0 to integral values; decimal adapter only.
    if is_equal_approx(v,round(v)): return str(int(round(v)))
    var t: String="%.8f" % v
    while t.ends_with("0"): t=t.trim_suffix("0")
    return t.trim_suffix(".")
func _column(p: Control,cfg: Dictionary,center: Vector2,is_target: bool,enchant: int) -> void:
    super._column(p,cfg,center,is_target,enchant)
    var n: Control=p.get_node("Target" if is_target else "Current") as Control
    var lab: Label=n.get_node("idPowerObjLab" if is_target else "idNowPowerObj") as Label
    lab.text=str(cfg["stat_label"]); lab.size=lab.get_combined_minimum_size()
    lab.position=Vector2(-15,190)-lab.size*Vector2(1,0.5)
    var val: Label=lab.get_node("idPower" if is_target else "idNowPower") as Label
    val.text=_number(float(projection["old_power"])); val.size=val.get_combined_minimum_size()
    val.position=Vector2(lab.size.x,(lab.size.y-val.size.y)*0.5)
    if is_target:
        var delta: Label=val.get_node("idAddPower") as Label
        delta.text="+"+_number(float(projection["power_delta"])); delta.size=delta.get_combined_minimum_size()
        delta.position=Vector2(val.size.x+3,(val.size.y-delta.size.y)*0.5)
func _material(p: Control,idx: int,at: Vector2) -> void:
    if projection.get("multi_material",false) or idx!=1:
        super._material(p,idx,at); return
    # Material config may be the base assistant rather than the source tier.
    var n: Control=_node(p,"idItem1",at-Vector2(55,55),Vector2(110,110))
    _sprite(n,"idBack","UIPlay/110x110card.png",Vector2(55,55))
    var m: Dictionary=projection["material"]; var cfg: Dictionary=projection["material_config"]
    n.set_meta("item_id",int(m["item_id"])); n.set_meta("required",int(m["num"])); n.set_meta("require_level",int(m["item_level"]))
    var col: String=str(cfg["color"])
    _sprite(n,"idGround","UIPlay/bj-"+col+".png",Vector2(55,55))
    _sprite(n,"idHeadImage","Fabaos/MiniFabaos/"+str(cfg["c_icon"])+".png",Vector2(55,55))
    _sprite(n,"idColor","UIIcon/iconKuang/prop-"+col+".png",Vector2(55,55))
    _label(n,"idMaterialLevel",str(int(m["item_level"])),Vector2(25,94),20,"FFFFFF",Vector2(0.5,0.5),material_font)
    var gz: int=port.call("gz",int(m["item_id"]))
    var g: Label=_label(n,"idGaiZaoLevel","+"+str(gz),Vector2(105,96),20,"FFFFFF",Vector2(1,0.5),level_font); g.visible=gz>0
    var qty: Label=_label(n,"idNum",str(projection["candidates"].size())+"/",Vector2(50,125),24,"FFFFFF")
    _label(n,"idSecondNum",str(int(m["num"])),Vector2(qty.position.x+qty.size.x,125),24,"FFFFFF",Vector2(0,0.5))
    var tip: TextureRect=_sprite(n,"idCanDo","UIPlay/num-tip.png",Vector2(100,10)); tip.visible=projection["can_create_material"]
    var hit:=Button.new(); hit.name="idMaterialTap"; hit.flat=true; hit.size=Vector2(110,110); hit.focus_mode=Control.FOCUS_NONE; n.add_child(hit)
    hit.pressed.connect(Callable(self,"_m3_open_material"))

# Only the existing confirmation button can emit an equipped-material intent.
var _o8gdaa_confirming: bool=false
func _m3_close_confirmation(accepted: bool) -> void:
    if not is_instance_valid(_m3_confirm): return
    super._m3_close_confirmation(accepted)
    if accepted and _o8f_enabled and not _o8f_dispatching and last_intent=="EQUIPPED_CONFIRM_ACCEPTED_TRANSACTION_BLOCKED":
        _o8gdaa_confirming=true
        _o8f_dispatching=true
        o8f_make_intent.emit()
        _o8f_dispatching=false
        _o8gdaa_confirming=false
