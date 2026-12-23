extends SceneTree
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner = preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Port = preload("res://scripts/original_brain/original_guild_skill_transaction_stage35.gd")
const Gate = preload("res://scripts/original_brain/original_guild_transaction_gate_stage35.gd")
const CODE = 9009016
var port: RefCounted = Port.new()
var passed: int = 0
func _ok(value: bool, label: String) -> bool:
    if value:
        passed += 1
        print("A9U_CHECK_PASS "+label)
        return true
    push_error("A9U_GUILD_SKILL_TRANSACTION_SMOKE_FAILED "+label)
    print(JSON.stringify(port.call("guild_snapshot")))
    print(JSON.stringify(port.call("guild_transaction_snapshot")))
    quit(1)
    return false
func _initialize() -> void:
    call_deferred("_run")
func _row(id: int, lvl: int, exp: int) -> Dictionary:
    return {"m_Id":id,"m_Level":lvl,"m_Exp":exp}
func _notify(rows: Array) -> bool:
    return bool(port.call("decoded_skill_notify",CODE,rows))
func _skills() -> Dictionary:
    return port.call("skill_additions")
func _progress(id: int) -> Dictionary:
    return port.call("skill_progress",id)
func _attrs(inst: int, skip: bool = false) -> Dictionary:
    return port.call("source_attributes",inst,skip)
func _snap() -> Dictionary:
    return port.call("guild_snapshot")
func _run() -> void:
    var record: RefCounted = Record.new()
    var owner: RefCounted = Owner.new()
    var gate: RefCounted = Gate.new()
    if not _ok(bool(owner.call("open_isolated",record)),"OWNER_OPEN"): return
    var gear: Dictionary = {"m_fabao_id":221111001,"m_fabao_inst_id":701,"m_level":1,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200}
    var cards: Array = [{"m_card_id":145101001,"m_card_inst_id":901,"m_level":1,"m_slots":[{"m_slot_idx":1,"m_fabao":gear}],"m_NowHp":400,"m_NowDamagedState":2},{"m_card_id":151102002,"m_card_inst_id":902,"m_level":1,"m_slots":[],"m_NowHp":3000,"m_NowDamagedState":3}]
    var forms: Array = [{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":901}]},{"m_form_idx":8,"m_slots":[{"m_pos":0,"m_card_inst_id":902}]}]
    if not _ok(bool((owner.call("stage_isolated_subset",cards,[],forms) as Dictionary).get("ok",false)) and bool((owner.call("run_source_onloaded_subset") as Dictionary).get("ok",false)),"OWNER_SUBSET"): return
    if not _ok(not bool(port.call("open_guild_fixture",record,owner,0,0)) and not _notify([]),"CLOSED_OLD_ENTRY"): return
    if not _ok(bool(port.call("open_guild_transaction",record,owner,150000,1500,{"consumed":7})),"OPEN_TX"): return
    if not _ok(not bool(port.call("open_guild_transaction",record,owner,0,0,{})),"REOPEN_BLOCKED"): return
    var base: Dictionary=_attrs(901)
    if not _ok(base["hp"]==829 and base["att"]==553 and base["def"]==306,"A9T_BASELINE"): return
    if not _ok((port.call("begin_upgrade",1,true) as Dictionary)["status"]=="BUTTON_DISABLED_OR_UNKNOWN" and (port.call("begin_donate",1,false) as Dictionary)["status"]=="BLOCKED","TOUCH_AND_UPGRADE_GATE"): return
    var d: Dictionary=port.call("begin_donate",1)
    if not _ok(d["wire"]=={"m_Id":1} and d["code"]==1935 and d["dest"]==122 and _ledger()["money"]==150000,"DONATE_WIRE_ONLY_NO_PREDEBIT"): return
    if not _ok(bool(port.call("reply_guild","donate",d["serial"],2)) and _ledger()["money"]==150000 and _progress(1)["cumulative_exp"]==0,"DONATE_FAILURE"): return
    if not _ok(not bool(port.call("reply_guild","donate",d["serial"],1)),"REPLAY_BLOCKED"): return
    if not _ok(_notify([_row(1,1,4990),_row(2,1,750)]),"SOURCE_NOTIFY_SEED"): return
    var before: Dictionary=_attrs(901)
    d=port.call("begin_donate",1)
    if not _ok(bool(port.call("reply_guild","donate",d["serial"],1)) and _ledger()["money"]==100000 and _progress(1)["cumulative_exp"]==4990 and _attrs(901)==before,"DONATE_ACK_NO_SKILL_MUTATION"): return
    var events: Array=_tx()["trace"]
    if not _ok(events.slice(events.size()-4)==[["Broadcast","捐献成功","green"],["AddMoney",-50000],["Event_Money_Changed"],["RemoveSession","SSConsortiaSkillAddExp"]],"DONATE_CALLBACK_ORDER"): return
    if not _ok(_notify([_row(1,1,5000)]) and _progress(1)["cumulative_exp"]==5000 and _progress(2)["cumulative_exp"]==750 and _attrs(901)["att"]>before["att"] and _ledger()["money"]==100000,"NOTIFY_ONLY_ATTR_REFRESH"): return
    if not _ok((port.call("begin_donate",1) as Dictionary)["status"]=="NEED_UPGRADE" and (port.call("upgrade_button",1) as Dictionary)["enabled"]==true,"EXACT_FULL_GATE"): return
    if not _ok((port.call("begin_upgrade",1,false) as Dictionary)=={"status":"CONFIRM_REQUIRED","quoted_gold":500} and _tx()["pending"].is_empty(),"UPGRADE_CONFIRMATION"): return
    var u: Dictionary=port.call("begin_upgrade",1,true)
    if not _ok(u["wire"]=={"m_Id":1} and u["code"]==1936 and u["dest"]==122 and _ledger()["gold"]==1500,"UPGRADE_WIRE_NO_PREDEBIT"): return
    if not _ok(bool(port.call("reply_guild","upgrade",u["serial"],2)) and _ledger()["gold"]==1500 and _ledger()["activity"]["consumed"]==7,"UPGRADE_FAILURE"): return
    u=port.call("begin_upgrade",1,true)
    d=port.call("begin_donate",2)
    if not _ok(_tx()["pending"].size()==2 and u["status"]=="STARTED" and d["status"]=="STARTED","INDEPENDENT_SESSIONS"): return
    if not _ok(not bool(port.call("reply_guild","upgrade",d["serial"],1)) and not bool(port.call("reply_guild","upgrade",u["serial"],99)),"CORRELATION_AND_CODE_FENCE"): return
    before=_attrs(901)
    if not _ok(bool(port.call("reply_guild","upgrade",u["serial"],1)) and _ledger()["gold"]==1000 and _ledger()["activity"]["consumed"]==507 and _progress(1)["level"]==1 and _attrs(901)==before,"UPGRADE_ACK_NO_LEVEL_MUTATION"): return
    events=_tx()["trace"]
    if not _ok(events.slice(events.size()-6)==[["Broadcast","技能升级成功","green"],["AddGold",-500],["Event_Gold_Changed"],["AddActive4Consume",500],["Event_ActiveList_Changed",4],["RemoveSession","SSConsortiaSkillLevelUp"]],"UPGRADE_ACTIVITY_EVENT_ORDER"): return
    if not _ok(_notify([_row(1,2,5000),_row(2,1,765)]) and _progress(1)["level"]==2 and _progress(1)["now_exp"]==0 and _skills()["def"]==51 and _ledger()["money"]==100000,"NOTIFY_BEFORE_OTHER_ACK"): return
    if not _ok(bool(port.call("reply_guild","donate",d["serial"],1)) and _ledger()["money"]==50000 and _progress(2)["cumulative_exp"]==765,"ACK_AFTER_NOTIFY_NO_DOUBLE_EXP"): return
    if not _ok(_notify([_row(1,1,5001)]) and (port.call("upgrade_button",1) as Dictionary)["enabled"]==null and (port.call("upgrade_button",1,true) as Dictionary)["enabled"]==true and (port.call("upgrade_button",1,false) as Dictionary)["enabled"]==false,"ABOVE_CAP_PRESERVE_BUTTON_STATE"): return
    d=port.call("begin_donate",1)
    if not _ok(d["status"]=="STARTED" and bool(port.call("reply_guild","donate",d["serial"],1)) and _ledger()["money"]==0 and (port.call("begin_donate",1) as Dictionary)["status"]=="MONEY_NOT_ENOUGH","ABOVE_CAP_DONATE_EQUALITY_AND_FUNDS"): return
    if not _ok(_notify([_row(1,10,170000)]) and (port.call("upgrade_button",1) as Dictionary)["enabled"]==false and (port.call("begin_donate",1) as Dictionary)["status"]=="NEED_UPGRADE","MAX_LEVEL_BUTTON"): return
    if not _ok(_notify([_row(1,3,20000)]) and (port.call("begin_upgrade",1,true) as Dictionary)["status"]=="GOLD_NOT_ENOUGH","UPGRADE_FUNDS_GATE"): return
    if not _ok(_notify([_row(1,1,5000),_row(2,2,10000)]),"DUPLICATE_CONTEXT_SEED"): return
    u=port.call("begin_upgrade",1,true)
    var second: Dictionary=port.call("begin_upgrade",2,true)
    if not _ok(u["status"]=="STARTED" and second["status"]=="SESSION_EXISTS" and _tx()["pending"]["upgrade"]["wire"]=={"m_Id":1} and _tx()["context"]["upgrade"]==1000,"ORIGINAL_CONTEXT_ASSIGNMENT_BEFORE_GUARD"): return
    if not _ok(bool(port.call("reply_guild","upgrade",u["serial"],1)) and _ledger()["gold"]==0 and _ledger()["activity"]["consumed"]==1507 and _progress(1)["level"]==1 and _progress(2)["level"]==2,"LATEST_CONTEXT_COST_SOURCE_BEHAVIOR"): return
    var c: Dictionary=owner.call("card_alias",901)
    if not _ok(c["m_NowHp"]==400 and c["m_NowDamagedState"]==2 and _attrs(901)["hp"]==829 and bool(gate.call("audit_guild_transaction",record,owner,port)),"HP_UNCHANGED_MASTER_FENCE"): return
    port.call("close_fixture")
    if not _ok(not bool(_tx()["ready"]) and _tx()["ledger"].is_empty() and not _notify([]),"CLOSE_FENCE"): return
    if not _ok(bool(port.call("open_guild_transaction",record,owner,0,500,{})) and _skills()=={"ok":true,"hp":0,"att":0,"def":0},"REOPEN_FRESH_LEDGER_AND_SKILLS"): return
    if not _ok(_notify([_row(1,1,5000)]),"NO_ACTIVITY_SEED"): return
    var old_serial: int=int(u["serial"])
    u=port.call("begin_upgrade",1,true)
    if not _ok(not bool(port.call("reply_guild","upgrade",old_serial,1)) and bool(port.call("reply_guild","upgrade",u["serial"],1)) and _ledger()["gold"]==0 and _ledger()["activity"].is_empty(),"NO_ACTIVITY_AND_STALE_SERIAL"): return
    events=_tx()["trace"]
    if not _ok(events.slice(events.size()-5)==[["Broadcast","技能升级成功","green"],["AddGold",-500],["Event_Gold_Changed"],["AddActive4Consume",500],["RemoveSession","SSConsortiaSkillLevelUp"]],"ABSENT_ACTIVITY_NO_EVENT"): return
    port.call("close_fixture")
    owner.call("close_isolated")
    if not _ok(record.get("m_info")==null and not bool(record.call("is_packet_bound")),"RECORD_UNBOUND"): return
    print("A9U_GUILD_SKILL_TRANSACTION_SMOKE_PASS checks=%d master_blocked=14" % passed)
    quit(0)

func _tx() -> Dictionary:
    return port.call("guild_transaction_snapshot")
func _ledger() -> Dictionary:
    return _tx()["ledger"]
