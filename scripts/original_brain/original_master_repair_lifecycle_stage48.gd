extends "res://scripts/original_brain/original_master_interval_state_stage47.gd"
const Repair = preload("res://scripts/original_brain/original_login_repair_runtime_stage48.gd")
const Index = preload("res://scripts/original_brain/original_card_fabao_form_live_index_stage29.gd")
const REPAIR_CONTRACT = "res://legacy_ui/original_brain/A10H_MASTER_REPAIR_LIFECYCLE_SOURCE_CONTRACT.json"
var _login_repair: RefCounted
var _live_index: RefCounted
var _repair_prepared: bool = false
var _repair_lifecycle: Array = []
var _vip_level: int = -1

func prepare_repair_fixture(packet: Dictionary, option_speed: int = 1, account_failure: bool = false) -> bool:
    if _phase != "UNCONFIGURED": return _fail("PREPARE_ONCE_ONLY")
    var c: Variant = JSON.parse_string(FileAccess.get_file_as_string(REPAIR_CONTRACT))
    if not (c is Dictionary) or c.get("stage") != "A10H" or c.get("master_blocked") != 14 or c.get("activation_allowed") != false or c.get("lifecycle",{}).size() != 19 or c.get("vip_thresholds",[]).size() != 13:
        return _preflight_fail("REPAIR_CONTRACT")
    if not _uint(packet.get("m_total_gold_charged")): return _preflight_fail("MISSING_RECHARGE")
    for i in range(c["vip_thresholds"].size()):
        if int(packet["m_total_gold_charged"]) < int(c["vip_thresholds"][i]): break
        _vip_level = i
    if not super.prepare_interval_fixture(packet,option_speed,account_failure): return false
    for card in _wire["m_card_set"]["m_cards"]:
        if not _uint(card.get("m_NowHp")) or not _uint(card.get("m_NowDamagedState"),255): return _preflight_fail("MISSING_CARD_HP_STATE")
    _repair_prepared = true
    _repair_lifecycle.append("PREPARED_PRIVATE_NO_REAL_ACTIVATE")
    return true

func prepare_interval_fixture(_packet: Dictionary, _option_speed: int = 1, _account_failure: bool = false) -> bool:
    return _fail("USE_PREPARE_REPAIR_FIXTURE")

func _apply_gap(index: int) -> bool:
    if index != 14: return super._apply_gap(index)
    # Actual integration at original Master restoration position, after SCBattle.
    if not _repair_prepared or _models_done != ORDER: return false
    _intervals.append(index)
    _trace.append(["INTERVAL_VISITED",index])
    _live_index = Index.new()
    if not _live_index.call("attach_quarantine",_guard,_owner): return _fail("REPAIR_INDEX_ATTACH")
    _repair_lifecycle.append("INDEX_ATTACHED")
    _login_repair = Repair.new()
    if not _login_repair.call("open_login_repair",_guard,_owner,_bus,_interval_base["m_MyExplitionInfo"],_vip_level): return _fail("REPAIR_OPEN")
    _repair_lifecycle.append("PRIVATE_REPAIR_OPENED")
    var active_rows: Array = _wire["m_maintain_data"]["m_cards"]
    var wait_rows: Array = _wire["m_waitmaintain_data"]["m_cards"]
    if not _login_repair.call("restore_login",active_rows,wait_rows): return _fail("REPAIR_RESTORE")
    for row in active_rows: _repair_intents.append([int(row["m_slot"])+1,row["m_card_inst_id"],row["m_remain_second"],row["m_Hp_Init_"],true])
    _wait_maintain = _login_repair.get("_wait")
    _repair_lifecycle.append("ACTIVE_THEN_WAIT_RESTORED")
    for call_name in ["TaskNotice","SignInNotice","DailyTaskNotice","UpdateMainBtnList","Guide conditional calls","RemoveSession","GetAnnouncement if not reconnect","AskForSync","ENTER_FOREGROUND_SYNC"]: _defer(call_name)
    return true

func tick_repair(session_pending: bool = false, repair_ui_open: bool = false, anim_state: Dictionary = {}) -> Array:
    if _phase != "COMPLETE_INTERVAL_PRIVATE_ONLY" or _login_repair == null: return []
    return _login_repair.call("manual_tick",session_pending,repair_ui_open,anim_state)

func report() -> Dictionary:
    var r: Dictionary = super.report()
    r["repair_lifecycle"] = _repair_lifecycle.duplicate()
    r["vip"] = _vip_level
    r["repair_runtime"] = {} if _login_repair == null else _login_repair.call("login_report")
    r["index_revision"] = 0 if _live_index == null else _live_index.call("revision")
    return r

func close_fixture() -> bool:
    if _phase == "RUNNING_PRIVATE": return false
    if _login_repair != null:
        _login_repair.call("close_fixture")
        _login_repair = null
        _repair_lifecycle.append("REPAIR_LEASES_CLOSED")
    if _live_index != null:
        _live_index.call("close_quarantine")
        _live_index = null
        _repair_lifecycle.append("INDEX_CLOSED")
    if not super.close_fixture(): return false
    _repair_prepared = false
    _repair_lifecycle.append("OWNER_AND_STARTUP_CLOSED")
    return true
