extends "res://scripts/original_brain/original_research_itemdesc_stage76c.gd"
# Same original ItemDesc shell; expand canonical material metadata only.
func configure_high_item(host_page: Control,iid: int) -> bool:
    if host_page==null or iid<=0 or not route.is_empty(): return false
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A8S_ORIGINAL_ITEM_RECIPE_CONTRACT.json"))
    if not raw is Dictionary: return false
    var cfg: Dictionary=raw.get("item_metadata",{}).get(str(iid),{})
    if int(cfg.get("id",0))!=iid or int(cfg.get("c_item_type",0)) not in [2,16]: return false
    item_config={"color":cfg["color"],"icon":cfg["c_icon"],"name":cfg["name"],"item_type":cfg["c_item_type"]}
    metadata_view=ITEM_ADAPTER.new().call("resolve_item",iid,null)
    if not metadata_view.get("metadata_ok",false) or metadata_view.get("name")!=cfg["name"] or metadata_view.get("ledger_status")!="UNAVAILABLE": return false
    source_item_id=iid; source_quantity=0
    _scene(host_page,"ItemDesc")
    _show_item_desc({"config_name":metadata_view["name"]},{"c_desc":" "+str(metadata_view["desc"]),"c_get":metadata_view["c_get"]},0)
    set_meta("gameplay_authorized",false)
    return resources_missing.is_empty()
