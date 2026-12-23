extends "res://scripts/original_brain/original_fabao_enchant_attribute_stage32.gd"
# Decoded fixture only; no real sessions, timers, UI, player or network.
var tx: Dictionary = {}
var ledger: Dictionary = {}
var pending: Dictionary = {}
var delayed: Dictionary = {}
var trace: Array = []

func open_transaction(record: RefCounted, owner: RefCounted, money: int, gold: int, items: Dictionary, activity: Dictionary) -> bool:
    if money < 0 or gold < 0: return false
    var cfg: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A9S_ENCHANT_TRANSACTION_SOURCE_CONTRACT.json"))
    if not (cfg is Dictionary) or cfg.get("stage") != "A9S" or cfg.get("source_sha",{}).size()!=89: return false
    for k in items:
        if typeof(k)!=TYPE_STRING or not cfg["materials"].has(str(k)) or typeof(items[k])!=TYPE_INT or int(items[k])<0: return false
    if not activity.is_empty() and (not activity.has("consumed") or int(activity["consumed"])<0): return false
    if not open_enchant_fixture(record,owner,0,0,[]): return false
    tx=cfg
    ledger={"money":money,"gold":gold,"items":items.duplicate(true),"activity":activity.duplicate(true)}
    trace.clear()
    return true

func _tx_safe() -> bool:
    return _safe() and not tx.is_empty()

func preview_exp(level: int, exp: int, gain: int) -> Dictionary:
    if not _tx_safe() or level<0 or level>6 or exp<0 or gain<0: return {}
    var need: int=0
    while level<6:
        need=int(tx["exp_require"][str(level+1)])-exp
        if need<=0: return {} # malformed fixture blocked, not a source normalization
        if gain<need: break
        gain-=need
        exp=0
        level+=1
        if gain==0: break
    return {"level":level,"exp":exp+gain}

func _gear(inst: int) -> Dictionary:
    if not _tx_safe(): return {}
    return _owner.call("lookup_fabao",inst)

func _request(gear: Dictionary, inst: int) -> Dictionary:
    var host: int=int(gear["m_host"])
    return {"m_from_card":host>0,"m_card_inst_id":host if host>0 else 0,"m_fabao_inst_id":inst}

func begin_develop(inst: int, quantities: Dictionary) -> Dictionary:
    if not _tx_safe() or pending.has("develop") or not delayed.is_empty(): return {}
    var gear: Dictionary=_gear(inst)
    if gear.is_empty() or not gear.has("m_enchant_level") or not gear.has("m_enchant_exp") or int(gear["m_enchant_level"])>=6: return {}
    for k in quantities:
        if typeof(k)!=TYPE_STRING or not tx["materials"].has(str(k)) or typeof(quantities[k])!=TYPE_INT: return {}
    var rows: Array=[]
    var cost: int=0
    for k in ["7011","7012","7013","7014"]:
        var raw: Variant=quantities.get(k,0)
        var n: int=int(raw)
        if n<0 or float(raw)!=float(n) or n>int(ledger["items"].get(k,0)): return {}
        rows.append({"m_item_id":int(k),"m_quantity":n})
        cost+=n*int(tx["materials"][k])
    if cost<=0 or cost>int(ledger["money"]): return {}
    var req: Dictionary=_request(gear,inst)
    req["m_materials"]=rows
    pending["develop"]={"wire":req.duplicate(true),"cost":cost,"old":int(gear["m_enchant_level"]),"old_exp":int(gear["m_enchant_exp"])}
    return req

func begin_reset(inst: int, player_level: int, locks: Array, orange_confirmed: bool) -> Dictionary:
    if not _tx_safe() or pending.has("reset") or player_level<int(tx["reset_min_level"]) or locks.size()>2: return {}
    var gear: Dictionary=_gear(inst)
    if gear.is_empty() or int(gear.get("m_enchant_level",0))<1: return {}
    var selected: Array=[]
    for v in locks:
        if int(v)<0 or int(v)>2 or selected.has(int(v)) or float(v)!=float(int(v)): return {}
        selected.append(int(v))
    selected.sort()
    for i in range(3):
        var p: Dictionary=_enchant["props"].get(str(gear.get("m_enchant_prop_id"+str(i+1),0)),{})
        if p.get("color","")=="orange" and not selected.has(i) and not orange_confirmed: return {}
    var cost: int=int(tx["reset_gold"][selected.size()])
    if int(ledger["gold"])<cost: return {}
    var req: Dictionary=_request(gear,inst)
    req["m_lock_prop_idx1"]=selected[0] if selected.size()>0 else -1
    req["m_lock_prop_idx2"]=selected[1] if selected.size()>1 else -1
    pending["reset"]={"wire":req.duplicate(true),"quoted_cost":cost}
    return req

func reply_develop(code: int, final_level: int=0, final_exp: int=0) -> bool:
    if not _tx_safe() or not pending.has("develop"): return false
    var p: Dictionary=pending["develop"]
    if code==2:
        trace.append(["开发失败","RemoveSession:SSEnchantFabao"])
        pending.erase("develop")
        return true
    if code!=int(tx["protocols"]["SSEnchantFabao"]["ok"]) or final_level<0 or final_level>6 or final_exp<0: return false
    var req: Dictionary=p["wire"]
    var inst: int=int(req["m_fabao_inst_id"])
    var gear: Dictionary=_gear(inst)
    # Quarantine preflight: no partially applied invalid fixture.
    if gear.is_empty() or int(gear["m_enchant_level"])!=int(p["old"]) or int(gear["m_enchant_exp"])!=int(p["old_exp"]) or _request(gear,inst)["m_card_inst_id"]!=req["m_card_inst_id"] or int(ledger["money"])<int(p["cost"]): return false
    for row in req["m_materials"]:
        if int(ledger["items"].get(str(row["m_item_id"]),0))<int(row["m_quantity"]): return false
    # Coroutine scheduling is represented as two explicit phases; no real timing.
    trace.append(["StartCoroutine:PlayEnchant"])
    trace.append(["UILockScreen",true])
    for row in req["m_materials"]:
        var n: int=int(row["m_quantity"])
        if n<=0: continue
        var k: String=str(row["m_item_id"])
        ledger["items"][k]-=n
        if int(ledger["items"][k])<=0: ledger["items"].erase(k)
        trace.append(["DelItem",int(k),n,"EnchantFabao"])
        trace.append(["Event_ItemList_Changed"])
    if int(p["old"])==0 and final_level>=1: trace.append(["ResetPropState"])
    trace.append(["ResetSpendItems"])
    ledger["money"]-=int(p["cost"])
    trace.append(["AddMoney",-int(p["cost"]),"PlayEnchant"])
    trace.append(["Event_Money_Changed"])
    gear["m_enchant_level"]=final_level
    gear["m_enchant_exp"]=final_exp
    trace.append(["SetFabaoEnchantLevelAndExp",inst,final_level,final_exp])
    var host: int=int(gear["m_host"])
    if host>0: trace.append(["Event_Card_Changed",host])
    else:
        trace.append(["Event_FabaoList_Changed",inst])
        trace.append(["OnFabaoListChanged:UpdateFabaoEnchantUI"])
    trace.append(["TLFumo",110,630])
    trace.append(["UpdateFabaoEnchantUI"])
    trace.append(["UILockScreen",false])
    trace.append(["WaitForSeconds",0.8])
    delayed={"inst":inst,"old":p["old"],"final":final_level,"remaining":0.8}
    pending.erase("develop")
    trace.append(["RemoveSession:SSEnchantFabao"])
    return true

func advance_result(seconds: float) -> Dictionary:
    if not _tx_safe() or delayed.is_empty() or seconds<0.0: return {}
    delayed["remaining"]=maxf(0.0,float(delayed["remaining"])-seconds)
    if float(delayed["remaining"])>0.0000001: return {}
    var p: Dictionary=delayed.duplicate(true)
    delayed.clear()
    if p["old"]!=p["final"]:
        var gear: Dictionary=_gear(int(p["inst"]))
        if gear.is_empty(): return {}
        trace.append(["FabaoEnchantResult",p["inst"],p["old"]])
        return {"kind":"FabaoEnchantResult","m_fabaoinfo":gear,"m_oldenchantlevel":p["old"]}
    trace.append(["开发成功","green"])
    return {"kind":"broadcast"}

func reply_reset(code: int, props: Array=[], actual_cost: int=0) -> bool:
    if not _tx_safe() or not pending.has("reset"): return false
    if code==2:
        trace.append(["精研失败","RemoveSession:SSResetFabaoProps"])
        pending.erase("reset")
        return true
    if code!=int(tx["protocols"]["SSResetFabaoProps"]["ok"]) or props.size()!=3 or actual_cost<0 or actual_cost>int(ledger["gold"]): return false
    var req: Dictionary=pending["reset"]["wire"]
    var inst: int=int(req["m_fabao_inst_id"])
    var gear: Dictionary=_gear(inst)
    if gear.is_empty() or _request(gear,inst)["m_card_inst_id"]!=req["m_card_inst_id"]: return false
    for v in props:
        if float(v)!=float(int(v)) or (int(v)!=0 and not _enchant["props"].has(str(int(v)))): return false
    # Server result owns all three property IDs. The client does not rewrite locked IDs.
    for i in range(3): gear["m_enchant_prop_id"+str(i+1)]=int(props[i])
    trace.append(["SetFabaoEnchantProps",inst,props.duplicate()])
    trace.append(["Event_FabaoList_Changed",inst])
    trace.append(["OnFabaoListChanged:UpdateFabaoEnchantUI"])
    if actual_cost!=0:
        ledger["gold"]-=actual_cost
        trace.append(["AddGold",-actual_cost,"ResetFabaoProps"])
        trace.append(["Event_Gold_Changed"])
        trace.append(["AddActive4Consume",actual_cost])
        if ledger["activity"].has("consumed"):
            ledger["activity"]["consumed"]+=actual_cost
            trace.append(["Event_ActiveList_Changed",4])
    for i in range(3):
        if i!=int(req["m_lock_prop_idx1"]) and i!=int(req["m_lock_prop_idx2"]): trace.append(["attachCartoon",i+1,"Res/Animation/xilian.plist","Xilian_",12,1,0.6/12.0,100,0])
    pending.erase("reset")
    trace.append(["RemoveSession:SSResetFabaoProps"])
    return true

func transaction_snapshot() -> Dictionary:
    return {"ledger":ledger.duplicate(true),"trace":trace.duplicate(true),"pending":pending.duplicate(true),"delayed":delayed.duplicate(true),"master_blocked":14,"real_transaction":false}

func close_fixture() -> void:
    tx.clear()
    ledger.clear()
    pending.clear()
    delayed.clear()
    trace.clear()
    super.close_fixture()
