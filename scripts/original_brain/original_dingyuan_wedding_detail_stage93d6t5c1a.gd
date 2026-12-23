extends "res://scripts/original_brain/original_growth_marriage_detail_stage93d6b.gd"
# Reuse source-native Dingyuan identity art and the existing marriage marker renderer.
const BaseIdentity="res://legacy_ui/original_brain/A7D_DINGYUAN_IDENTITY.json"
func configure_instance(projected: Dictionary) -> bool:
    if OS.get_environment("JN_O13_STAGE93D6T5C1A_EXPLICIT_TEST")!="1" or not projected.get("t5c1a_qualified",false) or not projected.get("render_ok",false): return false
    if not projected.get("ok",false) or projected.get("mode")!="LOCAL_INSTANCE_DETAIL_READONLY" or projected.get("live_player",true) or projected.get("gameplay_authorized",true) or int(projected.get("generation",0))!=286 or int(projected.get("instance_id",0))!=902 or not projected.get("attributes",{}).get("ok",false): return false
    var packet: Dictionary=projected["packet"]
    if int(packet["m_card_id"])!=151102922 or int(packet["m_card_inst_id"])!=902 or int(packet["m_NowDamagedState"])!=2 or int(packet["m_bt_level"])!=0 or not packet["m_protected"] is bool or not packet["m_slots"].is_empty(): return false
    var loaded: Variant=JSON.parse_string(FileAccess.get_file_as_string(BaseIdentity))
    if not loaded is Dictionary: return false
    var rec: Dictionary=loaded.get("records",{}).get("151102002",{}).duplicate(true)
    var cfg: Dictionary=projected["config"]
    if rec.is_empty() or int(cfg["id"])!=151102922 or str(cfg["c_icon"])!=rec["icon"] or cfg["color"]!=rec["color"]: return false
    if str(cfg["name"])!="定远号+9": return false
    # Source Cards.c_icon, ImageLib and both CardStory records were checked against base_sign.
    rec["name"]=cfg["name"]
    if rec.has("id"): rec["id"]=151102922
    if rec["card_story"].has("id"): rec["card_story"]["id"]=151102922
    for key in ["portrait","quality","signature"]:
        var resource: String=rec[key]
        if resource.is_empty() or not ResourceLoader.exists("res://legacy_res/"+resource.trim_prefix("Res/")): return false
    var art: String=portrait_path(str(cfg["c_icon"]),2)
    if art!=projected.get("a6a_portrait","") or not ResourceLoader.exists("res://legacy_res/"+art.trim_prefix("Res/")): return false
    var rows: Array=projected.get("slots",[])
    if rows.size()!=6 or int(projected.get("equipped_count",-1))!=0: return false
    var levels: Array=[1,10,25,13,13,13];var elements: Array=["jp","yl","jp","xb","yb","tb"]
    _gear_rows.clear()
    for i in range(6):
        var row: Dictionary=rows[i].duplicate(true)
        if int(row["slot"])!=i or row["equipped"] or not row["fabao"].is_empty() or int(row["source_rule"]["level_req"])!=levels[i] or row["source_rule"]["type"]!=elements[i] or row["open"]!=(int(packet["m_level"])>=levels[i]): return false
        _gear_rows.append(row)
    _identity_contract=loaded.duplicate(true);_identity=rec;_instance_view=projected.duplicate(true)
    _a6a_portrait=art;_a6a_state=2;_a6a_protected=packet["m_protected"]
    set_meta("a11d_equipment_fixture",true)
    return true
