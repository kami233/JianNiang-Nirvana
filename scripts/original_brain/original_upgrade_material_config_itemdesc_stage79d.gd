extends "res://scripts/original_brain/original_research_itemdesc_stage76c.gd"
const MATERIAL_SOURCE="res://legacy_ui/original_brain/A11M3_MATERIAL_CONFIG_SOURCE.json"
var _cfg: Dictionary={}
var _need: int=0
func _base_card(parent: Control,nm: String,_detail: Dictionary,_qty: int,pos: Vector2) -> Control:
    # Original UIItemDesc uses UIMaterialItemBase, not UIItemBase, for a fabao.
    var card:=Control.new(); card.name=nm; card.position=pos; card.size=Vector2(110,110); card.mouse_filter=Control.MOUSE_FILTER_IGNORE; parent.add_child(card)
    var color: String=str(_cfg["color"])
    _icon(card,"idBack","UIPlay/110x110card.png",Vector2(55,55))
    _icon(card,"idGround","UIPlay/bj-"+color+".png",Vector2(55,55))
    _icon(card,"idHeadImage","Fabaos/MiniFabaos/"+str(_cfg["c_icon"])+".png",Vector2(55,55))
    _icon(card,"idColor","UIIcon/iconKuang/prop-"+color+".png",Vector2(55,55))
    var lv: Label=_label(card,"idMaterialLevel",str(_need),Vector2(0,80),Vector2(50,28),20,Color.WHITE,"res://legacy_res/UIFont/zhujiemiantili20haowei.fnt")
    lv.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; lv.vertical_alignment=VERTICAL_ALIGNMENT_CENTER; lv.visible=_need>0
    return card
func configure_material_config(host_page: Control,iid: int,need: int) -> bool:
    if host_page==null or iid<=0 or need<1 or not route.is_empty(): return false
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(MATERIAL_SOURCE))
    if not raw is Dictionary or raw.get("configs",{}).size()!=486: return false
    _cfg=raw["configs"].get(str(iid),{})
    if _cfg.is_empty() or int(_cfg["id"])!=iid: return false
    _need=need; source_item_id=iid; source_quantity=0
    _scene(host_page,"ItemDesc")
    _show_item_desc({"config_name":_cfg["name"]},{"c_desc":" "+str(_cfg["c_skill_desc"]),"c_get":_cfg["c_get"]},0)
    # The certified ItemDesc scaffold initially creates the item card and an
    # invisible fabao placeholder. Keep the original distinct ids and visibility.
    var frame: Control=get_node("idFBDescLayer") as Control
    var card: Control=frame.get_node("idHeadImage") as Control
    var placeholder: Control=frame.get_node("idHeadImage_fabao") as Control
    frame.remove_child(placeholder); placeholder.queue_free()
    card.name="idHeadImage_fabao"; card.set_meta("original_inherit","/Model/Play/UIMaterialItemBase")
    var hidden:=Control.new(); hidden.name="idHeadImage"; hidden.hide(); frame.add_child(hidden)
    set_meta("source_config_id",iid); set_meta("source_virtual_level",need); set_meta("gameplay_authorized",false)
    return resources_missing.is_empty()
