extends "res://scripts/original_brain/original_research_itemdesc_stage76c.gd"
# Type 3 development tickets: ordinary item icon, no recipe badge.
const DEVELOP_SOURCE="res://legacy_ui/original_brain/A11K1_DEVELOP_DETAIL_SOURCE.json"
func _base_card(parent: Control,nm: String,_detail: Dictionary,_qty: int,pos: Vector2) -> Control:
    var card:=Control.new()
    card.name=nm; card.position=pos; card.size=Vector2(110,110); card.mouse_filter=Control.MOUSE_FILTER_IGNORE; parent.add_child(card)
    var color: String=str(item_config["color"])
    _icon(card,"idBack","UIPlay/110x110card.png",Vector2(55,55))
    _icon(card,"idGround","UIPlay/bj-"+color+".png",Vector2(55,55))
    _icon(card,"idHeadImage","Items/MiniItems/"+str(item_config["c_icon"])+".png",Vector2(55,55))
    _icon(card,"idColor","UIIcon/iconKuang/prop-"+color+".png",Vector2(55,55))
    return card
func configure_develop_item(host_page: Control,iid: int) -> bool:
    if host_page==null or iid not in [7011,7012,7013] or not route.is_empty(): return false
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(DEVELOP_SOURCE))
    if not raw is Dictionary: return false
    item_config=raw.get("materials",{}).get(str(iid),{})
    if item_config.is_empty() or int(item_config.get("c_item_type",-1))!=3: return false
    metadata_view=ITEM_ADAPTER.new().call("resolve_item",iid,null)
    if not metadata_view.get("metadata_ok",false) or metadata_view.get("ledger_status")!="UNAVAILABLE": return false
    if metadata_view.get("name")!=item_config.get("name") or metadata_view.get("desc")!=item_config.get("c_desc") or metadata_view.get("c_get")!=item_config.get("c_get"): return false
    source_item_id=iid; source_quantity=0
    _scene(host_page,"ItemDesc")
    _show_item_desc({"config_name":metadata_view["name"]},{"c_desc":" "+str(metadata_view["desc"]),"c_get":metadata_view["c_get"]},0)
    set_meta("gameplay_authorized",false)
    return resources_missing.is_empty()
