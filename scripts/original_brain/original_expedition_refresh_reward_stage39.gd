extends "res://scripts/original_brain/original_expedition_departure_stage38.gd"
# A9Y decoded fixtures only. Reuse A9X draft/occupancy and A9U currency ledger.
var _y_contract: Dictionary={}
var _y_next: String=""
var _y_items: Dictionary={}
var _y_yzb: int=0
var _y_status: Dictionary={}
var _y_pending: Dictionary={}
var _y_batches: Array=[]
var _y_trace: Array=[]
var _y_serial: int=0

func _y_valid_type(s: Variant) -> bool:
    if typeof(s)!=TYPE_STRING: return false
    var parts: PackedStringArray=str(s).split(",",true)
    if parts.size()!=2 or parts[0].length()!=5 or parts[1] not in ["0","1"]: return false
    for ch in parts[0]:
        if not "0123456789".contains(ch): return false
    return true

func _y_valid_four(s: Variant) -> bool:
    if typeof(s)!=TYPE_STRING: return false
    var parts: PackedStringArray=str(s).split("|",true)
    if parts.size()!=4: return false
    for part in parts:
        if not _y_valid_type(part): return false
    return true

func open_departure_fixture(_r: RefCounted,_o: RefCounted,_m: int,_g: int,_a: Dictionary) -> bool:
    return false

func open_reward_fixture(record: RefCounted,owner: RefCounted,money: int,gold: int,activity: Dictionary,yzb: int,items: Dictionary,next_types: String) -> bool:
    if _active or not _uint(yzb) or not _y_valid_four(next_types): return false
    var cfg: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A9Y_EXPEDITION_REFRESH_REWARD_SOURCE_CONTRACT.json"))
    if not (cfg is Dictionary) or cfg.get("stage")!="A9Y" or cfg.get("source_sha",{}).size()!=110: return false
    for k in items:
        if typeof(k)!=TYPE_INT or not cfg["items"].has(str(k)) or not _uint(items[k]) or int(items[k])==0: return false
    if not super.open_departure_fixture(record,owner,money,gold,activity): return false
    _y_contract=cfg
    _y_next=next_types
    _y_yzb=yzb
    _y_items=items.duplicate(true)
    return true

func _y_ready() -> bool:
    return _x_ready() and not _y_contract.is_empty() and _y_pending.is_empty() and _guild_pending.is_empty() and _draft_matching().size()==1

func draft_open(sea: int,instances: Array) -> bool:
    if not _y_pending.is_empty(): return false
    if not super.draft_open(sea,instances): return false
    _y_status.clear()
    return true

func draft_close() -> void:
    if not _y_pending.is_empty():
        _y_trace.append(["ClosedPendingResponseFence"])
    _y_pending.clear()
    _y_status.clear()
    super.draft_close()

func apply_decoded_expedition(code: int,raw: Dictionary,open_sea: Variant=null) -> bool:
    if not super.apply_decoded_expedition(code,raw,open_sea): return false
    _y_pending.clear()
    _y_status.clear()
    _y_trace.append(["SnapshotInvalidatesSeaStatusAndPending"])
    return true

func draft_toggle(inst: int) -> String:
    if not _y_pending.is_empty(): return "BLOCKED"
    return super.draft_toggle(inst)

func departure_begin(form_id: int) -> Dictionary:
    if not _y_ready() or _y_status.get("sea",-1)!=_draft_sea or _y_status.get("left",-1)!=0 or _y_status.get("reward",true): return {}
    var req: Dictionary=super.departure_begin(form_id)
    if not req.is_empty(): _y_status.clear()
    return req

func recall_begin(inst: int,guide_step: int) -> Dictionary:
    if not _y_pending.is_empty(): return {}
    return super.recall_begin(inst,guide_step)

func draft_clear_projection() -> bool:
    return false # only refresh confirmation / reward success use parent clear

# Projection of the two fields consumed by UpdateReward from 9003409. A
# correlated transport for SSGetOtherTenPlayerData is explicitly NOT implemented.
func observe_decoded_sea_status(sea: int,code: int,left: int,can_reward: bool) -> bool:
    if not _y_ready() or sea!=_draft_sea or code!=int(_y_contract["codes"]["status"]["ok"]) or not _uint(left): return false
    _y_status={"sea":sea,"left":left,"reward":can_reward}
    _y_trace.append(["UpdateRewardIntent",left,can_reward])
    return true

func _y_start(kind: String,packet: Dictionary) -> Dictionary:
    _y_serial+=1
    var p: Dictionary=_y_contract["codes"][kind]
    _y_pending={"kind":kind,"token":_y_serial,"code":int(p["send"]),"dest":int(p["dest"]),"packet":packet.duplicate(true)}
    _y_trace.append(["StartSessionIntent",kind,packet.duplicate(true)])
    return _y_pending.duplicate(true)

func _y_done(kind: String) -> void:
    _y_trace.append(["RemoveSessionIntent",kind])
    _y_pending.clear()

func refresh_begin(use_gold: bool,confirmed: bool,ended: bool=true) -> Dictionary:
    if not _y_ready() or not ended or not _draft_aligned() or _y_status.get("sea",-1)!=_draft_sea or _y_status.get("left",-1)!=0 or _y_status.get("reward",true): return {"status":"BLOCKED"}
    if not _draft_matching()[0]["m_target_cards"].is_empty(): return {"status":"OCCUPIED"}
    if (use_gold and int(_guild_ledger["gold"])<5) or (not use_gold and int(_y_items.get(6071,0))<1): return {"status":"INSUFFICIENT"}
    if not _draft_ids.is_empty():
        if not confirmed: return {"status":"CONFIRM_REQUIRED"}
        if not super.draft_clear_projection(): return {"status":"BLOCKED"}
        _y_trace.append(["CleanSeaInfoBeforeRefresh"])
    return _y_start("refresh",{"m_sea_id":_draft_sea,"m_use_gold":use_gold})

func _y_response(kind: String,token: int,code: int) -> bool:
    if not _draft_ready() or _x_failed or _x_departed or not _x_pending.is_empty() or not _guild_pending.is_empty() or _y_pending.get("kind")!=kind or int(_y_pending.get("token",-1))!=token or int(_y_pending.get("packet",{}).get("m_sea_id",-1))!=_draft_sea: return false
    var c: Dictionary=_y_contract["codes"][kind]
    return code in [int(c["ok"]),int(c["ng"])]

func refresh_reply(token: int,code: int,new_type: String="") -> bool:
    if not _y_response("refresh",token,code): return false
    if code==2:
        _y_trace.append(["RefreshFailure"])
        _y_done("refresh")
        return true
    if not _y_valid_type(new_type): return false
    var use_gold: bool=bool(_y_pending["packet"]["m_use_gold"])
    if use_gold:
        if int(_guild_ledger["gold"])<5: return false
        _guild_ledger["gold"]-=5
        _y_trace.append(["AddGold",-5,"ERefreshCost"])
        _y_trace.append(["Event_Gold_ChangedIntent"])
        _y_trace.append(["AddActive4ConsumeIntent",5])
        if _guild_ledger["activity"].has("consumed"): _guild_ledger["activity"]["consumed"]+=5
    else:
        if int(_y_items.get(6071,0))<1: return false
        _y_items[6071]-=1
        if int(_y_items[6071])==0: _y_items.erase(6071)
        _y_trace.append(["DelItem",6071,1,"ERefreshCost"])
        _y_trace.append(["Event_ItemList_ChangedIntent"])
    _y_trace.append(["onRefrshCardsIntent"])
    var rows: PackedStringArray=_y_next.split("|")
    rows[_draft_sea]=new_type
    _y_next="|".join(rows)
    _y_trace.append(["setNewCardType",new_type])
    _y_trace.append(["setFormTab2Intent",new_type])
    _y_trace.append(["setFormPosIntent"])
    _y_trace.append(["updateUIIntent"])
    _draft_refresh()
    _y_trace.append(["updateSameNameIntent"])
    _y_trace.append(["updateSelCardsIntent"])
    _y_done("refresh")
    return true

func reward_begin(ended: bool=true) -> Dictionary:
    if not _y_ready() or not ended or _y_status.get("sea",-1)!=_draft_sea or _y_status.get("left",-1)!=0 or _y_status.get("reward",false)!=true: return {}
    # Do not turn A9X's ID-only departure into a completed voyage.
    if _draft_origins.get(_draft_sea)!="SERVER_SNAPSHOT" or _draft_matching()[0]["m_target_cards"].is_empty(): return {}
    _y_trace.append(["setFormTabIntent",_y_next])
    _y_trace.append(["setFormPosIntent"])
    return _y_start("reward",{"m_sea_id":_draft_sea})

func _y_reward_valid(raw: Dictionary) -> bool:
    if raw.size()!=5 or not _wire_row(raw,_y_contract["reward_fields"]) or not _y_valid_four(raw["m_four_seas_next_card_type"]): return false
    var pack: Variant=raw.get("m_rewards")
    if not (pack is Dictionary) or pack.size()!=1 or not (pack.get("m_gain_items") is Array) or pack["m_gain_items"].size()>65535: return false
    for row in pack["m_gain_items"]:
        if not _wire_row(row,_y_contract["gain_fields"]) or row.size()!=4 or int(row["m_type"])>3: return false
    return true

func reward_reply(token: int,code: int,raw: Dictionary={}) -> bool:
    if not _y_response("reward",token,code): return false
    if code==2:
        _y_trace.append(["RewardFailure"])
        _y_done("reward")
        return true
    if not _y_reward_valid(raw) or not super.draft_clear_projection(): return false
    _y_trace.append(["CleanSeaInfo"])
    var g: int=int(raw["m_gold"])
    var m: int=int(raw["m_money"])
    var y: int=int(raw["m_yuanzhengbi"])
    _guild_ledger["gold"]+=g
    _y_trace.append(["AddGold",g,"ExpeditionReward",true,true])
    if g!=0: _y_trace.append(["Event_Gold_ChangedIntent"])
    _guild_ledger["money"]+=m
    _y_trace.append(["AddMoney",m,"ExpeditionReward"])
    if m!=0: _y_trace.append(["Event_Money_ChangedIntent"])
    _y_yzb+=y
    _y_trace.append(["AddYzb",y])
    var rows: Array=raw["m_rewards"]["m_gain_items"].duplicate(true)
    _y_batches.append({"token":token,"rows":rows,"reason":"ExpeditionReward"})
    _y_trace.append(["GainItemBatchCoroutineIntent",token,rows.duplicate(true)])
    _y_trace.append(["ShowRPByPackageIntent",{"m_gain_item_batch":{"m_gain_items":rows.duplicate(true)},"m_gain_money":{"m_money":m},"m_gain_gold":{"m_gold":g},"m_gain_yzb":{"m_yzb":y}}])
    _y_next=raw["m_four_seas_next_card_type"]
    _y_trace.append(["AssignFourSeas",_y_next])
    _y_trace.append(["setFormTabIntent",_y_next])
    _y_trace.append(["setFormPosIntent"])
    _y_trace.append(["GetRewardsSuccessIntent"])
    _y_status={"sea":_draft_sea,"left":0,"reward":false}
    _y_done("reward")
    return true

# Explicit manual ordinary-item projection, not a claim about coroutine timing.
# Unsupported item routes are retained without partial grants.
func project_next_ordinary_batch() -> bool:
    if not _guild_tx_safe() or _y_batches.is_empty() or not _y_pending.is_empty(): return false
    var batch: Dictionary=_y_batches[0]
    for row in batch["rows"]:
        if int(row["m_type"])!=2 or not _y_contract["items"].has(str(row["m_item_id"])): return false
    for row in batch["rows"]:
        var id: int=int(row["m_item_id"])
        var qty: int=maxi(1,int(row["m_item_inst_id"])) # CreateItemInfo maps zero to one
        _y_items[id]=int(_y_items.get(id,0))+qty
        _y_trace.append(["AddItemIntent",id,qty,"Event_ItemList_ChangedIntent"])
    _y_batches.pop_front()
    return true

func reward_snapshot() -> Dictionary:
    return {"departure":departure_snapshot(),"ledger":_guild_ledger.duplicate(true),"yzb":_y_yzb,"items":_y_items.duplicate(true),"next_types":_y_next,"status":_y_status.duplicate(true),"pending":_y_pending.duplicate(true),"batches":_y_batches.duplicate(true),"trace":_y_trace.duplicate(true),"master_blocked":14,"real_rewards":false,"real_currency":false,"real_inventory":false,"real_network":false}

func close_fixture() -> void:
    _y_pending.clear()
    _y_status.clear()
    _y_contract.clear()
    _y_batches.clear()
    _y_items.clear()
    _y_trace.clear()
    _y_yzb=0
    _y_next=""
    super.close_fixture()
