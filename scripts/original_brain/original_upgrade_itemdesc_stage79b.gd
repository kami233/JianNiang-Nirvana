extends "res://scripts/original_brain/original_research_itemdesc_stage76c.gd"
# Same original ItemDesc renderer, no new gameplay authorization.
func configure_upgrade_item(host_page: Control,iid: int) -> bool:
    if host_page==null or iid<=0 or not route.is_empty(): return false
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A8S_ORIGINAL_ITEM_RECIPE_CONTRACT.json"))
    if not raw is Dictionary: return false
    var item: Dictionary=raw.get("item_metadata",{}).get(str(iid),{})
    if item.is_empty(): return false
    item_config={"name":item["name"],"color":item["color"],"icon":item["c_icon"],"item_type":int(item["c_item_type"])}
    if item_config.is_empty() or int(item_config.get("item_type",-1)) not in [2,16]: return false
    # The original ItemDesc m_count defaults to zero; both count labels hidden.
    # No SignIn ledger, no real inventory, no fake quantity derived from fixture.
    metadata_view=ITEM_ADAPTER.new().call("resolve_item",iid,null)
    if not metadata_view.get("metadata_ok",false) or metadata_view.get("name")!=item_config.get("name") or metadata_view.get("ledger_status")!="UNAVAILABLE": return false
    source_item_id=iid; source_quantity=0
    _scene(host_page,"ItemDesc")
    _show_item_desc({"config_name":metadata_view["name"]},{"c_desc":" "+str(metadata_view["desc"]),"c_get":metadata_view["c_get"]},0)
    set_meta("a11j3_metadata",metadata_view.duplicate(true))
    set_meta("gameplay_authorized",false)
    return resources_missing.is_empty()
