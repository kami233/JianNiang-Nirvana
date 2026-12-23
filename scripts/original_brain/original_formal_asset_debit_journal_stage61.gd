extends RefCounted
# Local migration accounting only. Not a server response or a gameplay price.
const KEY = "a10u_asset_debits"
const LIMIT = 2147483647
const MAX_ENTRIES = 10000

func _integer(v: Variant, lo: int, hi: int) -> bool:
    if typeof(v) != TYPE_INT and typeof(v) != TYPE_FLOAT:
        return false
    var n: float = float(v)
    return is_finite(n) and n >= lo and n <= hi and floor(n) == n

func _id_valid(v: Variant) -> bool:
    if typeof(v) != TYPE_STRING:
        return false
    var s: String = v
    if s.length() < 1 or s.length() > 96:
        return false
    for i in range(s.length()):
        var c: int = s.unicode_at(i)
        if not ((c>=48 and c<=57) or (c>=65 and c<=90) or (c>=97 and c<=122) or c==45 or c==95 or c==58):
            return false
    return true

func _bad(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"spendable":false}

# Claims must already have passed the A10S source validator.
func project(state: Dictionary, claims: Dictionary) -> Dictionary:
    var j: Variant = state.get(KEY,{"version":1,"scope":"LOCAL_SIGNIN_CURRENCY_DEBITS_ONLY","entries":[]})
    if typeof(j)!=TYPE_DICTIONARY or j.size()!=3 or not _integer(j.get("version"),1,1) or j.get("scope")!="LOCAL_SIGNIN_CURRENCY_DEBITS_ONLY" or typeof(j.get("entries"))!=TYPE_ARRAY:
        return _bad("DEBIT_SCHEMA_INVALID")
    if j["entries"].size()>MAX_ENTRIES:
        return _bad("DEBIT_LIMIT")
    var earned: Dictionary = {"money":0,"gold":0}
    var spent: Dictionary = {"money":0,"gold":0}
    var credits: Dictionary = {"money":{},"gold":{}}
    for key in claims:
        var r: Dictionary = claims[key]
        var typ: int = int(r["runtime_type"])
        if typ!=3 and typ!=4:
            continue
        var currency: String = "money" if typ==3 else "gold"
        credits[currency][key] = int(r["quantity"])
        earned[currency] += int(r["quantity"])
        if earned[currency]>LIMIT:
            return _bad("CURRENCY_TOTAL_OVERFLOW")
    var seen: Dictionary = {}
    var last_keys: Dictionary = {"money":[],"gold":[]}
    var seq: int = 0
    for row in j["entries"]:
        seq += 1
        if typeof(row)!=TYPE_DICTIONARY or row.size()!=5 or not _integer(row.get("seq"),seq,seq) or not _id_valid(row.get("tx_id")) or not _integer(row.get("amount"),1,LIMIT) or typeof(row.get("credit_keys"))!=TYPE_ARRAY:
            return _bad("DEBIT_ROW_INVALID")
        var id: String = row["tx_id"]
        var c: Variant = row.get("currency")
        if typeof(c)!=TYPE_STRING or not credits.has(c) or seen.has(id):
            return _bad("DEBIT_ID_OR_CURRENCY_INVALID")
        var keys: Array = row["credit_keys"]
        var previous: String = ""
        var available: int = 0
        for k in keys:
            if typeof(k)!=TYPE_STRING or not credits[c].has(k) or (not previous.is_empty() and str(k)<=previous):
                return _bad("DEBIT_CREDIT_INVALID")
            previous = k
            available += int(credits[c][k])
        for k in last_keys[c]:
            if not keys.has(k):
                return _bad("DEBIT_CREDIT_REGRESSION")
        spent[c] += int(row["amount"])
        if spent[c]>available:
            return _bad("DEBIT_OVERDRAWN")
        last_keys[c] = keys
        seen[id] = true
    return {"ok":true,"scope":"LOCAL_SIGNIN_CURRENCY_DEBITS_ONLY","earned":earned,"spent":spent,"remaining":{"money":earned["money"]-spent["money"],"gold":earned["gold"]-spent["gold"]},"transaction_count":seq,"spendable":false,"gameplay_authorized":false,"master_blocked":14}

func prepare(state: Dictionary, claims: Dictionary, tx_id: Variant, currency: Variant, amount: Variant) -> Dictionary:
    var report: Dictionary = project(state,claims)
    if not report.get("ok",false):
        return report
    if not _id_valid(tx_id) or typeof(currency)!=TYPE_STRING or not report["remaining"].has(currency) or not _integer(amount,1,LIMIT):
        return _bad("INVALID_DEBIT_REQUEST")
    var next: Dictionary = state.duplicate(true)
    var j: Dictionary = next.get(KEY,{"version":1,"scope":"LOCAL_SIGNIN_CURRENCY_DEBITS_ONLY","entries":[]})
    for r in j["entries"]:
        if r["tx_id"]==tx_id:
            return _bad("DUPLICATE_TX_ID" if r["currency"]==currency and int(r["amount"])==int(amount) else "TX_ID_CONFLICT")
    if int(report["remaining"][currency])<int(amount):
        return _bad("INSUFFICIENT_LOCAL_CREDITS")
    var keys: Array = []
    for k in claims:
        var t: int = int(claims[k]["runtime_type"])
        if (currency=="money" and t==3) or (currency=="gold" and t==4):
            keys.append(k)
    keys.sort()
    j["entries"].append({"seq":j["entries"].size()+1,"tx_id":tx_id,"currency":currency,"amount":int(amount),"credit_keys":keys})
    next[KEY] = j
    var after: Dictionary = project(next,claims)
    if not after.get("ok",false):
        return after
    return {"ok":true,"state":next,"report":after}
