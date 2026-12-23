extends RefCounted
# Local response projection only. No gameplay action, level-up cost or healing authority.
const KEY = "a10v_card_state_journal"
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const MAX_UINT = 4294967295

func _uint(v: Variant, minimum: int = 0) -> bool:
    if typeof(v)!=TYPE_INT and typeof(v)!=TYPE_FLOAT:
        return false
    var n: float = float(v)
    return is_finite(n) and n>=minimum and n<=MAX_UINT and floor(n)==n

func _id(y: int,m: int,step: int) -> int:
    return 1000000000+((y-1)*12+m-1)*31+step

func _fail(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"gameplay_authorized":false,"master_blocked":14}

func _valid_tx(v: Variant) -> bool:
    if typeof(v)!=TYPE_STRING:
        return false
    var text: String = v
    if text.is_empty() or text.length()>96:
        return false
    for i in range(text.length()):
        var c: int = text.unicode_at(i)
        if not ((c>=48 and c<=57) or (c>=65 and c<=90) or (c>=97 and c<=122) or c==45 or c==95 or c==58 or c==46):
            return false
    return true

func _blank() -> Dictionary:
    return {"version":1,"scope":"LOCAL_SIGNIN_CARD_STATE_ONLY","entries":[]}

# claims must have passed the A10S source journal validator.
func project(state: Dictionary, claims: Dictionary) -> Dictionary:
    var by_id: Dictionary = {}
    var catalog: RefCounted = Catalog.new()
    for key in claims:
        var row: Dictionary = claims[key]
        if int(row["runtime_type"])!=0:
            continue
        var iid: int = _id(int(row["year"]),int(row["month"]),int(row["step"]))
        if by_id.has(iid) or int(row["quantity"])!=1:
            return _fail("INVALID_CARD_GENESIS")
        by_id[iid] = {"receipt_key":str(key),"card_id":int(row["item_id"]),"m_level":int(row["config_item_level"])}
    var journal: Variant = state.get(KEY,_blank())
    if not journal is Dictionary or journal.size()!=3 or not _uint(journal.get("version"),1) or int(journal["version"])!=1 or journal.get("scope")!="LOCAL_SIGNIN_CARD_STATE_ONLY" or not journal.get("entries") is Array:
        return _fail("CARD_JOURNAL_SCHEMA")
    var txs: Dictionary = {}
    var entries: Array = journal["entries"]
    if entries.size()>10000:
        return _fail("CARD_JOURNAL_LIMIT")
    for i in range(entries.size()):
        var entry: Variant = entries[i]
        if not entry is Dictionary or not _uint(entry.get("seq"),1) or int(entry["seq"])!=i+1 or not _valid_tx(entry.get("tx_id")) or not _uint(entry.get("instance_id"),1):
            return _fail("CARD_ENTRY_INVALID")
        var tx: String = entry["tx_id"]
        if txs.has(tx):
            return _fail("CARD_TX_DUPLICATE")
        var iid: int = int(entry["instance_id"])
        if not by_id.has(iid) or entry.get("receipt_key")!=by_id[iid]["receipt_key"]:
            return _fail("CARD_RECEIPT_IDENTITY")
        var card: Dictionary = by_id[iid]
        if entry.get("op")=="LEVEL_EXP":
            if entry.size()!=7 or not _uint(entry.get("level"),1) or not _uint(entry.get("exp")):
                return _fail("CARD_LEVEL_EXP_INVALID")
            if not catalog.call("base_card",int(card["card_id"]),int(entry["level"])).get("ok",false):
                return _fail("CARD_LEVEL_CONFIG_FENCE")
            card["m_level"] = int(entry["level"])
            card["m_exp"] = int(entry["exp"])
        elif entry.get("op")=="CURRENT_HP":
            if entry.size()!=6 or not _uint(entry.get("hp")):
                return _fail("CARD_HP_INVALID")
            # Source setter stores exact reported current HP; no inferred max or healing.
            card["m_NowHp"] = int(entry["hp"])
        else:
            return _fail("CARD_OPERATION_NOT_CERTIFIED")
        txs[tx] = true
    return {"ok":true,"cards":by_id,"transaction_count":entries.size(),"gameplay_authorized":false,"equipment_authorized":false,"master_blocked":14}

func prepare(state: Dictionary, claims: Dictionary, tx_id: Variant, instance_id: Variant, op: String, fields: Dictionary) -> Dictionary:
    var projected: Dictionary = project(state,claims)
    if not projected.get("ok",false):
        return projected
    if not _valid_tx(tx_id) or not _uint(instance_id,1):
        return _fail("CARD_TX_INVALID")
    var iid: int = int(instance_id)
    if not projected["cards"].has(iid):
        return _fail("CARD_INSTANCE_NOT_FOUND")
    var journal: Dictionary = state.get(KEY,_blank()).duplicate(true)
    for prior in journal["entries"]:
        if prior["tx_id"]==tx_id:
            return _fail("CARD_TX_ALREADY_RECORDED")
    var entry: Dictionary = {"seq":journal["entries"].size()+1,"tx_id":tx_id,"instance_id":iid,"receipt_key":projected["cards"][iid]["receipt_key"],"op":op}
    if op=="LEVEL_EXP" and fields.size()==2 and fields.has("level") and fields.has("exp"):
        entry["level"] = fields["level"]
        entry["exp"] = fields["exp"]
    elif op=="CURRENT_HP" and fields.size()==1 and fields.has("hp"):
        entry["hp"] = fields["hp"]
    else:
        return _fail("CARD_OPERATION_NOT_CERTIFIED")
    journal["entries"].append(entry)
    var next: Dictionary = state.duplicate(true)
    next[KEY] = journal
    var result: Dictionary = project(next,claims)
    if not result.get("ok",false):
        return result
    return {"ok":true,"state":next}
