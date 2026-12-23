extends "res://scripts/original_brain/original_component_registry_stage51.gd"
# Explicit private catalog mode. Never attach legacy mutable attribute ports.
func _stage_master_owner_subset() -> Dictionary:
    if OS.get_environment("JN_O10CA_EXPLICIT_TEST")!="1": return {"ok":false,"reason":"CATALOG_SCOPE_DENIED"}
    return _owner.call("stage_full_catalog_subset",_wire["m_card_set"]["m_cards"],_wire["m_fabao_set"]["m_fabaos"],_wire["m_form_set"]["m_forms"])
func prepare_repair_fixture(packet: Dictionary, option_speed: int=1, account_failure: bool=false) -> bool:
    if OS.get_environment("JN_O10CA_EXPLICIT_TEST")!="1": return _preflight_fail("CATALOG_SCOPE_DENIED")
    # This mode cannot execute the old repair/attribute chain. Reject active/wait rows before any model staging.
    if not packet.get("m_maintain_data",{}).get("m_cards",[]).is_empty() or not packet.get("m_waitmaintain_data",{}).get("m_cards",[]).is_empty():
        return _preflight_fail("FULL_CATALOG_REPAIR_NOT_CERTIFIED")
    return super.prepare_repair_fixture(packet,option_speed,account_failure)
func _apply_gap(index: int) -> bool:
    if index!=14: return super._apply_gap(index)
    if not _repair_prepared or _models_done!=ORDER: return false
    _intervals.append(index)
    _trace.append(["INTERVAL_VISITED",index])
    _live_index=Index.new()
    if not _live_index.call("attach_full_catalog_readonly",_guard,_owner): return _fail("FULL_INDEX_ATTACH")
    _repair_lifecycle.append("FULL_CATALOG_INDEX_READONLY_ATTACHED")
    _repair_lifecycle.append("REPAIR_NOT_ACTIVATED_EMPTY_QUEUE_ONLY")
    _defer("SCRepair.UpdatePosMsg:FULL_CATALOG_ATTRIBUTE_FENCE")
    for call_name in ["TaskNotice","SignInNotice","DailyTaskNotice","UpdateMainBtnList","Guide conditional calls","RemoveSession","GetAnnouncement if not reconnect","AskForSync","ENTER_FOREGROUND_SYNC"]: _defer(call_name)
    return true
func catalog_witness() -> Dictionary:
    if _registry_phase!="COMPLETE" or _live_index==null: return {}
    var cards: Array=_owner.get("_cards")
    var bag: Array=_owner.get("_bag")
    var card_aliases: bool=true
    var bag_aliases: bool=true
    var owners: Dictionary={}
    for card in cards:
        if not is_same(card,_live_index.call("card_by_inst_id",card["m_card_inst_id"])): card_aliases=false
        for slot in card["m_slots"]:
            var iid: int=slot["m_fabao"]["m_fabao_inst_id"]
            owners[iid]=_live_index.call("owner_of_fabao",iid)
    for gear in bag:
        var iid: int=gear["m_fabao_inst_id"]
        if not is_same(gear,_live_index.call("fabao_by_inst_id",iid)): bag_aliases=false
        owners[iid]=_live_index.call("owner_of_fabao",iid)
    return {"owner_phase":_owner.call("status")["phase"],"card_aliases":card_aliases,"bag_aliases":bag_aliases,"owners":owners,"revision":_live_index.call("revision"),"repair_absent":_login_repair==null,"legacy_repair_tick_disabled":tick_repair().is_empty(),"real_player_bound":false,"master_blocked":14}
