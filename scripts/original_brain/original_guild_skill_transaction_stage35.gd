extends "res://scripts/original_brain/original_guild_skill_attribute_stage34.gd"
# Decoded request/response fixture. No session, network, UI, real currency or listeners.
var _guild_tx_contract: Dictionary = {}
var _guild_ledger: Dictionary = {}
var _guild_pending: Dictionary = {}
var _guild_context: Dictionary = {}
var _guild_tx_trace: Array = []
var _guild_serial: int = 0

func open_guild_fixture(_r: RefCounted, _o: RefCounted, _s: int, _v: int) -> bool:
    return false # A9U requires explicit ledger initialization.

func open_guild_transaction(record: RefCounted, owner: RefCounted, money: int, gold: int, activity: Dictionary) -> bool:
    if _active or money < 0 or gold < 0: return false
    if not activity.is_empty() and (activity.size()!=1 or not activity.has("consumed") or typeof(activity["consumed"])!=TYPE_INT or int(activity["consumed"])<0): return false
    var cfg: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A9U_GUILD_TRANSACTION_SOURCE_CONTRACT.json"))
    if not (cfg is Dictionary) or cfg.get("stage")!="A9U" or cfg.get("source_sha",{}).size()!=99: return false
    if not super.open_guild_fixture(record,owner,0,0): return false
    _guild_tx_contract=cfg
    _guild_ledger={"money":money,"gold":gold,"activity":activity.duplicate(true)}
    _guild_context.clear()
    _guild_pending.clear()
    _guild_tx_trace.clear()
    return true

func _guild_tx_safe() -> bool:
    return _guild_safe() and not _guild_tx_contract.is_empty()

func _session_name(kind: String) -> String:
    return "SSConsortiaSkillAddExp" if kind=="donate" else "SSConsortiaSkillLevelUp"

func upgrade_button(skill_id: int, prior_enabled: Variant=null) -> Dictionary:
    if not _guild_tx_safe(): return {}
    var p: Dictionary=skill_progress(skill_id)
    if p.is_empty(): return {}
    if int(p["now_exp"])<int(p["big_exp"]) or int(p["level"])==10:
        return {"action":"SetUpLevelGray","enabled":false,"touch_enabled":false}
    if int(p["now_exp"])==int(p["big_exp"]):
        return {"action":"SetUpLevelYes","enabled":true,"touch_enabled":true}
    # Source has no else for greater-than-cap at nonmax level.
    return {"action":"NO_CHANGE","enabled":prior_enabled,"touch_enabled":prior_enabled}

func begin_donate(skill_id: int, ended: bool=true) -> Dictionary:
    if not _guild_tx_safe() or not ended: return {"status":"BLOCKED"}
    var p: Dictionary=skill_progress(skill_id)
    if p.is_empty(): return {"status":"BLOCKED"}
    if bool(p["exact_full"]): return {"status":"NEED_UPGRADE"}
    if int(_guild_ledger["money"])<int(p["donate_money"]): return {"status":"MONEY_NOT_ENOUGH"}
    return controller_request("donate",skill_id,int(p["donate_money"]))

func begin_upgrade(skill_id: int, confirmed: bool, ended: bool=true, prior_enabled: Variant=null) -> Dictionary:
    if not _guild_tx_safe() or not ended: return {"status":"BLOCKED"}
    var p: Dictionary=skill_progress(skill_id)
    if p.is_empty() or upgrade_button(skill_id,prior_enabled).get("enabled")!=true: return {"status":"BUTTON_DISABLED_OR_UNKNOWN"}
    if not confirmed: return {"status":"CONFIRM_REQUIRED","quoted_gold":p["level_gold"]}
    if int(_guild_ledger["gold"])<int(p["level_gold"]): return {"status":"GOLD_NOT_ENOUGH"}
    return controller_request("upgrade",skill_id,int(p["level_gold"]))

func controller_request(kind: String, skill_id: int, context_cost: int) -> Dictionary:
    # Raw controller projection, separate from UI conditions. In original Lua
    # context assignment precedes the duplicate-session test. Reproduce that
    # ordering, including the latest-context overwrite on a rejected request.
    # Fixture limits: known ID, nonnegative UINT cost, no real session creation.
    if not _guild_tx_safe() or kind not in ["donate","upgrade"] or skill_progress(skill_id).is_empty() or context_cost<0 or context_cost>4294967295: return {"status":"BLOCKED"}
    var session: String=_session_name(kind)
    _guild_context[kind]=context_cost
    _guild_tx_trace.append(["AssignContext",kind,context_cost])
    if _guild_pending.has(kind):
        _guild_tx_trace.append(["SessionExists",session])
        return {"status":"SESSION_EXISTS"}
    _guild_serial+=1
    var wire: Dictionary={"m_Id":skill_id}
    var protocol: Dictionary=_guild_tx_contract["protocols"][session]
    _guild_pending[kind]={"serial":_guild_serial,"wire":wire.duplicate(true)}
    _guild_tx_trace.append(["StartSession",session,"Main"])
    return {"status":"STARTED","serial":_guild_serial,"wire":wire,"code":int(protocol["send"]),"dest":int(protocol["dest"])}

func reply_guild(kind: String, serial: int, code: int) -> bool:
    # Correlation and funds preflight are added fixture safeguards, NOT claims
    # about the original controller's checks. No decoded response payload.
    if not _guild_tx_safe() or not _guild_pending.has(kind) or int(_guild_pending[kind]["serial"])!=serial: return false
    var session: String=_session_name(kind)
    var p: Dictionary=_guild_tx_contract["protocols"][session]
    if code!=int(p["ok"]) and code!=int(p["ng"]): return false
    var cost: int=int(_guild_context[kind])
    var currency: String="money" if kind=="donate" else "gold"
    if code==int(p["ok"]) and cost>int(_guild_ledger[currency]): return false
    if code==int(p["ok"]):
        _guild_tx_trace.append(["Broadcast","捐献成功" if kind=="donate" else "技能升级成功","green"])
        _guild_tx_trace.append(["AddMoney" if kind=="donate" else "AddGold",-cost])
        if cost!=0:
            _guild_ledger[currency]-=cost
            _guild_tx_trace.append(["Event_Money_Changed" if kind=="donate" else "Event_Gold_Changed"])
            if kind=="upgrade":
                _guild_tx_trace.append(["AddActive4Consume",cost])
                if _guild_ledger["activity"].has("consumed"):
                    _guild_ledger["activity"]["consumed"]+=cost
                    _guild_tx_trace.append(["Event_ActiveList_Changed",4])
    else:
        _guild_tx_trace.append(["Broadcast","捐献失败" if kind=="donate" else "升级失败","red"])
    _guild_pending.erase(kind)
    _guild_tx_trace.append(["RemoveSession",session])
    return true

func decoded_skill_notify(code: int, items: Array) -> bool:
    if not _guild_tx_safe() or not super.decoded_skill_notify(code,items): return false
    _guild_tx_trace.append(["Notify",code,items.duplicate(true)])
    _guild_tx_trace.append(["Event_SociatySkillList_Changed"])
    _guild_tx_trace.append(["SCGuildSkill:UpTableView",2])
    return true

func guild_transaction_snapshot() -> Dictionary:
    return {"ready":_guild_tx_safe(),"ledger":_guild_ledger.duplicate(true),"pending":_guild_pending.duplicate(true),"context":_guild_context.duplicate(true),"trace":_guild_tx_trace.duplicate(true),"master_blocked":14,"real_transaction":false}

func close_fixture() -> void:
    _guild_tx_contract.clear()
    _guild_ledger.clear()
    _guild_pending.clear()
    _guild_context.clear()
    _guild_tx_trace.clear()
    # Serial never reused across reopen of same fixture object.
    super.close_fixture()
