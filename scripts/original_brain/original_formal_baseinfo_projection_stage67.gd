extends RefCounted
# Source response field projection only; never claims a live session or a shared owner.
const Truth = preload("res://scripts/headinfo_original_truth.gd")
const Receipt = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const GUIDE_LIMIT: int = 6 # GameValues.lua; UIOption.openCancelLimit is not invoked.
const GUIDE_MESSAGE: String = "7级开启" # SCCardList.lua literal, not the threshold.
const UINT_MAX: int = 4294967295

func _integer(v: Variant, lo: int, hi: int) -> bool:
    if typeof(v)!=TYPE_INT and typeof(v)!=TYPE_FLOAT:
        return false
    var n: float=float(v)
    return is_finite(n) and n>=float(lo) and n<=float(hi) and floor(n)==n

func _failure(reason: String, scope: String) -> Dictionary:
    return {"ok":false,"reason":reason,"scope":scope,"labels":{},"live_player":false,"owned_detail":false,"master_blocked":14}

func _vip_text(v: int) -> String:
    return "VIP  %d" % v if v<10 else "VIP%d" % v

func project_response(raw: Dictionary) -> Dictionary:
    # A subset of the decoded SSGetMyPlayer fields. Not a full packet validator.
    var limits: Dictionary={"m_level":[1,65535],"m_exp":[0,UINT_MAX],"m_money":[0,UINT_MAX],"m_gold":[0,UINT_MAX],"m_energy":[0,255],"m_total_gold_charged":[0,UINT_MAX],"m_num_card_slots":[0,65535],"m_icon":[0,UINT_MAX]}
    if typeof(raw.get("m_name"))!=TYPE_STRING:
        return _failure("INVALID_NAME","RESPONSE_FIXTURE_ONLY")
    for key in limits:
        if not _integer(raw.get(key),int(limits[key][0]),int(limits[key][1])):
            return _failure("INVALID_FIELD:"+str(key),"RESPONSE_FIXTURE_ONLY")
    var truth: RefCounted=Truth.new()
    if not truth.call("configure"):
        return _failure("SOURCE_CONTRACT_UNAVAILABLE","RESPONSE_FIXTURE_ONLY")
    var level: int=int(raw["m_level"])
    var vip: int=int(truth.call("get_vip_level",int(raw["m_total_gold_charged"])))
    var next_exp: int=int(truth.call("get_master_level_exp",level))
    var labels: Dictionary={"idName":raw["m_name"],"idVipLevel":_vip_text(vip),"idMoney":str(int(raw["m_money"])),"idGold":str(int(raw["m_gold"])),"idEnergyProgressText":"%d/100" % int(raw["m_energy"])}
    return {"ok":true,"scope":"RESPONSE_FIXTURE_ONLY","labels":labels,"level":level,"level_text":"Lv. %d" % level,"level_pos":"UNRESOLVED_3x","vip":vip,"exp":int(raw["m_exp"]),"next_exp":next_exp,"exp_percentage":float(raw["m_exp"])*100.0/float(next_exp),"energy_percentage":float(raw["m_energy"]),"card_capacity":int(raw["m_num_card_slots"]),"avatar_path":truth.call("head_texture_path",int(raw["m_icon"])),"source_gate_pass":level>=GUIDE_LIMIT,"source_gate_limit":GUIDE_LIMIT,"source_gate_message":GUIDE_MESSAGE,"live_player":false,"owned_detail":false,"master_blocked":14}

func project_gm(state: Dictionary) -> Dictionary:
    # Existing A8I developer schema, not SSGetMyPlayer. Partial data stays partial.
    var p: Variant=state.get("player",{})
    var r: Variant=state.get("dev_resources",{})
    if typeof(p)!=TYPE_DICTIONARY or typeof(r)!=TYPE_DICTIONARY:
        return _failure("GM_SCHEMA_INVALID","GM_DEV_ONLY")
    var labels: Dictionary={}
    if typeof(p.get("master_name"))==TYPE_STRING and not str(p["master_name"]).is_empty():
        labels["idName"]=str(p["master_name"])
    if _integer(p.get("vip_level"),0,12):
        labels["idVipLevel"]=_vip_text(int(p["vip_level"]))
    if _integer(r.get("diamonds"),0,UINT_MAX):
        labels["idGold"]=str(int(r["diamonds"]))
    if _integer(r.get("money"),0,UINT_MAX):
        labels["idMoney"]=str(int(r["money"]))
    # Original energy text clamps negative values, but malformed GM input is not a response.
    if _integer(r.get("fuel"),0,255):
        labels["idEnergyProgressText"]="%d/100" % int(r["fuel"])
    var level: Variant=null
    if _integer(p.get("level"),1,65535):
        level=int(p["level"])
    return {"ok":true,"scope":"GM_DEV_ONLY","labels":labels,"level":level,"level_pos":"UNRESOLVED_3x","source_gate_limit":GUIDE_LIMIT,"live_player":false,"owned_detail":false,"master_blocked":14}

func read_gm(path: String) -> Dictionary:
    if not FileAccess.file_exists(path):
        return _failure("GM_SAVE_ABSENT","GM_DEV_ONLY")
    var h: String=FileAccess.get_sha256(path)
    var f: FileAccess=FileAccess.open(path,FileAccess.READ)
    if f==null or h.is_empty():
        return _failure("GM_READ_FAILED","GM_DEV_ONLY")
    var parser:=JSON.new()
    var err: Error=parser.parse(f.get_as_text())
    f.close()
    var v: Variant=parser.data
    if FileAccess.get_sha256(path)!=h or err!=OK or typeof(v)!=TYPE_DICTIONARY:
        return _failure("GM_INVALID_OR_CHANGED","GM_DEV_ONLY")
    return project_gm(v)

func local_account_status(snapshot: Dictionary) -> Dictionary:
    if not snapshot.get("ok",false) or typeof(snapshot.get("state"))!=TYPE_DICTIONARY:
        return _failure("LOCAL_RECEIPT_INVALID","LOCAL_RECEIPT_ONLY")
    var receipt: RefCounted=Receipt.new()
    var r: Dictionary=receipt.call("currency_status",snapshot["state"])
    if not r.get("ok",false):
        return _failure("LOCAL_ACCOUNT_INVALID","LOCAL_RECEIPT_ONLY")
    # Never present this subset as GBaseInfo's total money/gold.
    return {"ok":true,"scope":"LOCAL_RECEIPT_ONLY","labels":{},"account":r.duplicate(true),"live_player":false,"owned_detail":false,"master_blocked":14}
