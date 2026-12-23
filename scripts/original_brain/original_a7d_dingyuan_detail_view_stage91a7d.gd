extends "res://scripts/original_brain/original_a6a_card_state_equipment_view_stage91a6a.gd"
const A7DIdentityPath="res://legacy_ui/original_brain/A7D_DINGYUAN_IDENTITY.json"
func configure_instance(projected: Dictionary) -> bool:
    if OS.get_environment("JN_O11A7D_EXPLICIT_TEST")!="1" or not projected.get("a7d_qualified",false): return false
    if not projected.get("ok",false) or projected.get("mode")!="LOCAL_INSTANCE_DETAIL_READONLY" or projected.get("live_player",true) or projected.get("gameplay_authorized",true): return false
    if int(projected.get("instance_id",0))!=902 or ((int(projected.get("generation",0))!=13 and not (OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1")) and not (OS.get_environment("JN_O11A14A_EXPLICIT_TEST")=="1" and (int(projected.get("generation",0))==67 or (OS.get_environment("JN_O11A14B_EXPLICIT_TEST")=="1" and int(projected.get("generation",0))>=67)))) or not projected.get("attributes",{}).get("ok",false): return false
    var packet: Dictionary=projected["packet"]
    var s7_dv: bool = OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1"
    if int(packet["m_card_id"])!=151102002 or int(packet["m_card_inst_id"])!=902 or (not s7_dv and (int(packet["m_NowDamagedState"])!=2 or int(packet["m_bt_level"])!=0 or not packet["m_slots"].is_empty())) or not packet["m_protected"] is bool: return false
    var loaded: Variant=JSON.parse_string(FileAccess.get_file_as_string(A7DIdentityPath))
    if not loaded is Dictionary: return false
    var rec: Dictionary=loaded.get("records",{}).get("151102002",{})
    var cfg: Dictionary=projected["config"]
    if rec.is_empty() or int(cfg["id"])!=151102002 or cfg["name"]!=rec["name"] or str(cfg["c_icon"])!=rec["icon"] or cfg["color"]!=rec["color"]: return false
    for key in ["portrait","quality","signature"]:
        var resource: String=rec[key]
        if resource.is_empty() or not ResourceLoader.exists("res://legacy_res/"+resource.trim_prefix("Res/")): return false
    var art: String=str(projected.get("a6a_portrait","")) if s7_dv else portrait_path(str(cfg["c_icon"]),2)
    if art!=projected.get("a6a_portrait","") or not ResourceLoader.exists("res://legacy_res/"+art.trim_prefix("Res/")): return false
    var rows: Array=projected.get("slots",[])
    if rows.size()!=6 or int(projected.get("equipped_count",-1))!=0: return false
    var levels: Array=[1,10,25,13,13,13]
    var elements: Array=["jp","yl","jp","xb","yb","tb"]
    _gear_rows.clear()
    for i in range(6):
        var row: Dictionary=rows[i].duplicate(true)
        if int(row["slot"])!=i or row["equipped"] or not row["fabao"].is_empty() or int(row["source_rule"]["level_req"])!=levels[i] or row["source_rule"]["type"]!=elements[i] or row["open"]!=(int(packet["m_level"])>=levels[i]): return false
        _gear_rows.append(row)
    _identity_contract=loaded.duplicate(true);_identity=rec.duplicate(true);_instance_view=projected.duplicate(true)
    _a6a_portrait=art;_a6a_state=2;_a6a_protected=packet["m_protected"]
    set_meta("a11d_equipment_fixture",true)
    return true
