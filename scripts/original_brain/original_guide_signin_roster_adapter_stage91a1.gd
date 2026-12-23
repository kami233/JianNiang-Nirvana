extends RefCounted
# A1: isolated read adapter and unpublished source operation projections.
# No transport, OptionManager IO, actual rewards, UI routing or ledger mutation.
const Handoff = preload("res://scripts/original_brain/original_persistent_master_handoff_stage90cb.gd")
const Receipt = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Assets = preload("res://scripts/original_brain/original_formal_receipt_asset_owner_stage60.gd")
const ContractPath = "res://legacy_ui/original_brain/A12O11A1_OWNER_ADAPTER_CONTRACT.json"
var _groups: Dictionary={}
var _account: RefCounted
func _deny(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"published":false,"master_blocked":14}
func _enabled() -> bool:
    return OS.get_environment("JN_O11A1_EXPLICIT_TEST")=="1"
func _uint(v: Variant, max_value: int, min_value: int=0) -> bool:
    if typeof(v)!=TYPE_INT and typeof(v)!=TYPE_FLOAT: return false
    var f: float=float(v)
    return is_finite(f) and f==floor(f) and f>=min_value and f<=max_value
func configure() -> bool:
    if not _enabled(): return false
    var f: FileAccess=FileAccess.open(ContractPath,FileAccess.READ)
    if f==null: return false
    var c: Variant=JSON.parse_string(f.get_as_text())
    f.close()
    if not c is Dictionary or c.get("scope")!="O11A1_SYNTHETIC_PREFLIGHT_ONLY" or not c.get("groups") is Dictionary or c["groups"].size()!=25: return false
    var total: int=0
    for key in c["groups"]:
        var row: Variant=c["groups"][key]
        if not row is Dictionary or not _uint(row.get("count"),255,1) or row.get("initial")!=1 or row.get("rollback")!=1: return false
        total+=int(row["count"])
    if total!=146: return false
    _groups=c["groups"].duplicate(true)
    return true
func bind_test(account: RefCounted) -> bool:
    if not _enabled() or _groups.is_empty() or _account!=null or account==null or account.get_script()!=Handoff: return false
    var v: Dictionary=account.call("account_view")
    if v.is_empty() or v.get("real_player_bound",true) or v.get("master_blocked",0)!=14: return false
    _account=account
    return true
func close() -> void:
    _account=null
    _groups.clear()
func _view() -> Dictionary:
    if not _enabled() or _account==null: return {}
    var v: Dictionary=_account.call("account_view")
    if v.is_empty() or v.get("real_player_bound",true) or v.get("master_blocked",0)!=14: return {}
    return v
func _local_key(username: String,server: String) -> String:
    # Refuse missing identities; source uses exactly this concatenation, not account ID.
    if username.is_empty() or server.is_empty(): return ""
    return "GUIDE_STR_"+username+"_"+server
func _valid_steps(steps: Dictionary) -> bool:
    if steps.size()!=_groups.size(): return false
    for key in _groups:
        if not _uint(steps.get(key),int(_groups[key]["count"])+1,1): return false
    return true
func local_load(username: String,server: String,raw: String) -> Dictionary:
    if not _enabled() or _groups.is_empty() or _local_key(username,server).is_empty(): return _deny("LOCAL_SCOPE")
    var steps: Dictionary={}
    for key in _groups: steps[key]=int(_groups[key]["initial"])
    var seen: Dictionary={}
    # Source saves unordered name=step pairs; strict malformed input fence is
    # adapter safety, not a claim about original Lua's malformed-data behavior.
    for entry in raw.split(",",false):
        var pair: PackedStringArray=entry.split("=",true)
        if pair.size()!=2 or not _groups.has(pair[0]) or seen.has(pair[0]) or not pair[1].is_valid_int(): return _deny("LOCAL_BAD_OPTION")
        var value: int=int(pair[1])
        if not _uint(value,int(_groups[pair[0]]["count"])+1,1): return _deny("LOCAL_STEP_RANGE")
        seen[pair[0]]=true
        steps[pair[0]]=value
    for key in _groups:
        var row: Dictionary=_groups[key]
        if steps[key]!=int(row["count"])+1 and steps[key]!=1 and steps[key]>int(row["rollback"]): steps[key]=int(row["rollback"])
    return {"ok":true,"key":_local_key(username,server),"steps":steps,"published":false,"option_save_intent":true}
func local_serialize(steps: Dictionary) -> Dictionary:
    if not _enabled() or _groups.is_empty() or not _valid_steps(steps): return _deny("LOCAL_STEP_RANGE")
    var keys: Array=steps.keys()
    keys.sort() # deterministic serialization; source pairs() order unspecified.
    var raw: String=""
    for key in keys: raw+=str(key)+"="+str(int(steps[key]))+","
    return {"ok":true,"raw":raw,"published":false}
func local_show(steps: Dictionary,name: String,index: int,trigger_result: Variant) -> Dictionary:
    if not _enabled() or _groups.is_empty() or not _valid_steps(steps) or not _groups.has(name): return _deny("LOCAL_INVALID")
    if typeof(trigger_result)!=TYPE_BOOL or not trigger_result or index!=int(steps[name]) or index>int(_groups[name]["count"]): return _deny("SOURCE_SHOW_FENCE")
    var next: Dictionary=steps.duplicate(true)
    next[name]=index+1
    return {"ok":true,"steps":next,"option_save_intent":true,"save_before_display":true,"trigger_evaluated_by_adapter":false,"published":false}
func owner_read() -> Dictionary:
    var v: Dictionary=_view()
    if v.is_empty(): return _deny("NO_TEST_OWNER")
    var state: Dictionary=v["state"]
    var ctx: Dictionary=state["packet_context"]
    var master: Dictionary=v["master"]
    var raw: Dictionary=master.get("raw",{})
    for key in ["m_client_guide_step","m_client_guide_data","m_sign_in_step","m_signed_in"]:
        if not ctx.has(key) or not raw.has(key) or raw[key]!=ctx[key]: return _deny("MASTER_CONTEXT_MISMATCH")
    if not _uint(ctx["m_client_guide_step"],255) or not ctx["m_client_guide_data"] is String or not _uint(ctx["m_sign_in_step"],255) or typeof(ctx["m_signed_in"])!=TYPE_BOOL: return _deny("CONTEXT_SHAPE")
    if not master.get("cards") is Array or master["cards"].size()!=state["cards"].size(): return _deny("ROSTER_COUNT")
    var rows: Array=[]
    var by_id: Dictionary={}
    for card in state["cards"]:
        var iid: int=int(card["m_card_inst_id"])
        if iid<=0 or by_id.has(iid): return _deny("ROSTER_INSTANCE")
        by_id[iid]=card
    var seen: Dictionary={}
    for card in master["cards"]:
        var iid: int=int(card["m_card_inst_id"])
        if not by_id.has(iid) or seen.has(iid): return _deny("ROSTER_MASTER_ALIAS")
        for key in ["m_card_id","m_level","m_NowHp","m_exp","m_protected"]:
            if not card.has(key) or card[key]!=by_id[iid][key]: return _deny("ROSTER_FIELD_MISMATCH "+key)
        seen[iid]=true
        rows.append(by_id[iid].duplicate(true))
    return {"ok":true,"generation":v["generation"],"token":v["token"],"player_id":ctx["m_MyId"],"server_guide_step":ctx["m_client_guide_step"],"server_guide_data":ctx["m_client_guide_data"],"signin_step":ctx["m_sign_in_step"],"signed_in":ctx["m_signed_in"],"roster":rows,"authority":"O10CB_SYNTHETIC_ACCOUNT_READ_ONLY","master_blocked":14,"published":false}
func local_receipt_read(snapshot: Dictionary) -> Dictionary:
    if not _enabled(): return _deny("LOCAL_SCOPE")
    var a: RefCounted=Assets.new()
    var status: Dictionary=a.call("load_receipt_snapshot",snapshot)
    if not status.get("ok",false):
        a.call("close")
        return _deny("RECEIPT_INVALID")
    var rows: Array=[]
    for iid in a.call("card_ids"):
        var row: Dictionary=a.call("card",iid)
        if not row.get("ok",false):
            a.call("close")
            return _deny("RECEIPT_CARD_INVALID")
        rows.append(row)
    a.call("close")
    return {"ok":true,"authority":"LOCAL_RECEIPT_DERIVED_ONLY","rows":rows,"receipt_count":status["receipt_count"],"spendable":false,"merge_authorized":false,"published":false}
func request_projection(code: int,arg: Variant) -> Dictionary:
    var v: Dictionary=owner_read()
    if not v.get("ok",false): return v
    var packet: Dictionary={}
    if code==1380 and _uint(arg,255): packet={"m_step":int(arg)}
    elif code==1382 and typeof(arg)==TYPE_STRING: packet={"m_data":arg}
    elif code==1383 and _uint(arg,4): packet={"m_guide_id":int(arg)}
    elif code==1350 and _uint(arg,254) and not v["signed_in"] and arg==v["signin_step"]: packet={"m_step":int(arg)}
    else: return _deny("REQUEST_SCOPE_OR_STEP")
    return {"ok":true,"request":code,"dest":122,"packet":packet,"generation":v["generation"],"token":v["token"],"player_id":v["player_id"],"published":false,"transport":false}
func _gain_valid(rows: Variant) -> bool:
    if not rows is Array or rows.size()>65535: return false
    for row in rows:
        if not row is Dictionary or row.size()!=4 or not _uint(row.get("m_type"),255) or not _uint(row.get("m_item_id"),4294967295) or not _uint(row.get("m_item_inst_id"),4294967295) or not _uint(row.get("m_level"),255): return false
    return true
func response_projection(req: Dictionary,code: int,body: Variant) -> Dictionary:
    # Only a wire/callback plan. No session registry, ACK consumption or reward authority.
    if not req.get("ok",false) or not req.get("packet") is Dictionary: return _deny("REQUEST_MISSING")
    var p: Dictionary=req["packet"]
    var request: int=int(req.get("request",-1))
    var key: String="m_data" if request==1382 else ("m_guide_id" if request==1383 else "m_step")
    if not p.has(key) or req!=request_projection(request,p[key]): return _deny("STALE_OR_WRONG_REQUEST")
    if code==2 and body==null: return {"ok":true,"accepted":false,"owner_calls":[],"published":false}
    var calls: Array=[]
    if request==1380 and code==1 and body==null:
        calls=[{"owner":"GBaseInfo","method":"SetClientGuide","args":[p["m_step"]]}]
    elif request==1382 and code==1 and body==null:
        # SS packet exists, but no owner callback established by captured SCGuide.
        return {"ok":true,"accepted":true,"owner_calls":[],"callback_unresolved":true,"published":false}
    elif request==1383 and code==9002013 and body is Dictionary and body.size()==1 and _gain_valid(body.get("m_gain_items")):
        calls=[{"owner":"GMaster","method":"GainItemBatch","args":[body["m_gain_items"],"Guide"]}]
    elif request==1350 and code==9002018 and body is Dictionary and body.size()==3:
        var batch: Variant=body.get("m_gain_item_batch")
        var gold: Variant=body.get("m_gain_gold")
        var money: Variant=body.get("m_gain_money")
        if not batch is Dictionary or batch.size()!=1 or not _gain_valid(batch.get("m_gain_items")) or not gold is Dictionary or gold.size()!=1 or not _uint(gold.get("m_gold"),4294967295) or not money is Dictionary or money.size()!=1 or not _uint(money.get("m_money"),4294967295): return _deny("SIGNIN_WIRE_INVALID")
        calls=[{"owner":"GBaseInfo","method":"AddSignInStep","args":[1]},{"owner":"GBaseInfo","method":"SetSignIn","args":[true]},{"owner":"GMaster","method":"GainItemBatch","args":[batch["m_gain_items"],"SignIn"]},{"owner":"GBaseInfo","method":"AddGold","args":[gold["m_gold"],"SignIn"]},{"owner":"GBaseInfo","method":"AddMoney","args":[money["m_money"],"SignIn"]}]
    else: return _deny("RESPONSE_WIRE_INVALID")
    return {"ok":true,"accepted":true,"owner_calls":calls.duplicate(true),"published":false,"grant_authorized":false,"transport":false}
