extends "res://scripts/original_brain/original_a6a_card_state_equipment_view_stage91a6a.gd"
# Explicit V13 fixture: bypass only earlier fixture-specific admission checks.
# Preserve Stage69 identity, Stage70 native gear renderer and A6A protection UI.
func configure_instance(projected: Dictionary) -> bool:
    if OS.get_environment("JN_O11A7C_EXPLICIT_TEST")!="1" or not projected.get("a7c_qualified",false): return false
    if not projected.get("ok",false) or projected.get("mode")!="LOCAL_INSTANCE_DETAIL_READONLY" or projected.get("live_player",true) or projected.get("gameplay_authorized",true): return false
    if int(projected.get("instance_id",0))!=901 or (int(projected.get("generation",0))!=13 and not (OS.get_environment("JN_O11A14A_EXPLICIT_TEST")=="1" and (int(projected.get("generation",0))==67 or (OS.get_environment("JN_O11A14B_EXPLICIT_TEST")=="1" and int(projected.get("generation",0))>=67)))) or not projected.get("attributes",{}).get("ok",false): return false
    var packet: Dictionary=projected["packet"]
    var s7_cv: bool = OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1"
    if int(packet["m_card_id"])!=156502004 or int(packet["m_card_inst_id"])!=901 or (not s7_cv and (int(packet["m_NowDamagedState"])!=3 or int(packet["m_bt_level"])!=0)) or not packet["m_protected"] is bool: return false
    var unified: bool=OS.get_environment("JN_O11A14A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A14B_EXPLICIT_TEST")=="1" and int(projected.get("generation",0))>=67 and projected.get("a14b_qualified",false)
    if not unified and (packet["m_slots"].size()!=1 or int(projected.get("equipped_count",0))!=1): return false
    if unified and (packet["m_slots"].size()!=int(projected.get("equipped_count",-1)) or packet["m_slots"].size()>6): return false
    var loaded: Variant=JSON.parse_string(FileAccess.get_file_as_string(IdentityPath))
    if not loaded is Dictionary: return false
    var cfg: Dictionary=projected["config"]
    var rec: Dictionary=loaded.get("records",{}).get("156502004",{})
    if rec.is_empty() or int(cfg["id"])!=156502004 or cfg["name"]!=rec["name"] or str(cfg["c_icon"])!=rec["icon"] or cfg["color"]!=rec["color"]: return false
    for key in ["portrait","quality","signature"]:
        var resource: String=rec[key]
        if not resource.is_empty() and not ResourceLoader.exists("res://legacy_res/"+resource.trim_prefix("Res/")): return false
    var art: String=str(projected.get("a6a_portrait","")) if s7_cv else portrait_path(str(cfg["c_icon"]),3)
    if art!=projected.get("a6a_portrait","") or not ResourceLoader.exists("res://legacy_res/"+art.trim_prefix("Res/")): return false
    var rows: Array=projected.get("slots",[])
    if rows.size()!=6: return false
    _gear_rows.clear()
    for i in range(6):
        var row: Dictionary=rows[i].duplicate(true)
        if int(row["slot"])!=i or (not unified and row["equipped"]!=(i==0)): return false
        if row["equipped"]:
            var fb: Dictionary=row["fabao"]
            if not unified and (int(fb["m_fabao_inst_id"])!=702 or int(fb["m_fabao_id"])!=231111001): return false
            var gear_cfg: Dictionary=_gear_catalog.call("config","Fabaos",int(fb["m_fabao_id"]))
            if gear_cfg.is_empty() or gear_cfg["element_type"]!=fb["element_type"] or float(gear_cfg["rate"])!=float(fb["rate"]): return false
            if not unified and (gear_cfg["color"]!="blue" or str(gear_cfg["c_icon"])!="251111001"): return false
            if unified:
                if not row["open"]: return false
                var matching: int=0
                for sl in packet["m_slots"]:
                    if int(sl["m_slot_idx"])!=i: continue
                    var raw: Dictionary=sl["m_fabao"]
                    if raw.is_empty(): return false
                    for k in raw:
                        if not fb.has(k) or fb[k]!=raw[k]: return false
                    matching+=1
                if matching!=1: return false
                for path in ["Fabaos/MiniFabaos/"+str(gear_cfg["c_icon"])+".png","UIPlay/bj-"+str(gear_cfg["color"])+".png","UIIcon/iconKuang/equie-"+str(gear_cfg["color"])+".png"]:
                    if not ResourceLoader.exists("res://legacy_res/"+path): return false
            row["gear_config"]=gear_cfg
        elif unified:
            if not row["fabao"].is_empty(): return false
            for sl in packet["m_slots"]:
                if int(sl["m_slot_idx"])==i: return false
        _gear_rows.append(row)
    _identity_contract=loaded.duplicate(true)
    _identity=rec.duplicate(true)
    _instance_view=projected.duplicate(true)
    _a6a_portrait=art
    _a6a_state=3
    _a6a_protected=packet["m_protected"]
    set_meta("a11d_equipment_fixture",true)
    return true
