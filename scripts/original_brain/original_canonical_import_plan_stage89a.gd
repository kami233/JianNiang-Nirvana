extends RefCounted
# Pure, detached candidate. Not a packet, save, spendable owner or live model.
const Receipt = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Owner = preload("res://scripts/original_brain/original_formal_receipt_asset_owner_stage60.gd")
const LIMIT = 2147483647
func _blocked(reason: String) -> Dictionary:
    return {"ok":false,"status":"BLOCKED","reason":reason,"migration_authorized":false,"master_blocked":14}

func _legacy_month_gap(s: Dictionary, claims: Dictionary) -> Dictionary:
    var expected: Dictionary={"money":0,"gold":0,"items":{}}
    for row in claims.values():
        if int(row["year"])!=int(s["year"]) or int(row["month"])!=int(s["month"]): continue
        var t: int=int(row["runtime_type"])
        var q: int=int(row["quantity"])
        if t==3: expected["money"]+=q
        elif t==4: expected["gold"]+=q
        else:
            var key: String=str(int(row["item_id"]))
            expected["items"][key]=int(expected["items"].get(key,0))+q
    var keys: Dictionary={}
    for k in expected["items"]: keys[k]=true
    for k in s["items"]: keys[k]=true
    var mismatches: int=0
    for k in keys:
        if int(expected["items"].get(k,0))!=int(s["items"].get(k,0)): mismatches+=1
    return {"money_matches":int(s["money"])==int(expected["money"]),"gold_matches":int(s["gold"])==int(expected["gold"]),"item_mismatch_kinds":mismatches,"imported":false,"scope":"MONTHLY_DISPLAY_COUNTERS_NOT_SECOND_CREDIT_SOURCE"}

func build(snapshot: Dictionary) -> Dictionary:
    if snapshot.get("ok")!=true or not snapshot.get("state") is Dictionary: return _blocked("SNAPSHOT_INVALID")
    if snapshot.get("exists")!=true:
        return _blocked("ABSENT_NO_GENESIS" if snapshot["state"].is_empty() else "ABSENT_WITH_STATE")
    var state: Dictionary=snapshot["state"]
    var receipt: RefCounted=Receipt.new()
    if not receipt.call("_valid_state",state): return _blocked("SCHEMA_INVALID")
    var j: Dictionary=receipt.call("_journal",state)
    if j.is_empty(): return _blocked("RECEIPTS_INVALID")
    var claims: Dictionary=j["claims"]
    var currency: Dictionary=receipt.call("currency_status",state)
    var card_state: Dictionary=receipt.call("card_state_projection",state)
    var equipment: Dictionary=receipt.call("equipment_projection",state)
    if not currency.get("ok",false) or not card_state.get("ok",false) or not equipment.get("ok",false): return _blocked("JOURNAL_REPLAY_INVALID")
    var owner: RefCounted=Owner.new()
    var report: Dictionary=owner.call("load_receipt_snapshot",snapshot)
    if not report.get("ok",false) or report.get("scope")!="LOCAL_SIGNIN_EARNED_ASSETS_ONLY" or report.get("spendable")!=false or report.get("server_authority")!=false or report.get("equipment_authorized")!=false:
        owner.call("close")
        return _blocked("OWNER_PROJECTION_INVALID")
    var totals: Dictionary={}
    var keys: Array=claims.keys()
    keys.sort()
    var credit_rows: Dictionary={"money":[],"gold":[]}
    for key in keys:
        var r: Dictionary=claims[key]
        var t: int=int(r["runtime_type"])
        if t==3 or t==4: credit_rows["money" if t==3 else "gold"].append({"receipt_key":key,"quantity":int(r["quantity"])})
        elif t==2:
            var cid: int=int(r["item_id"])
            if not totals.has(cid): totals[cid]={"quantity":0,"receipts":[]}
            totals[cid]["quantity"]+=int(r["quantity"])
            totals[cid]["receipts"].append(key)
    var items: Dictionary={}
    var chips: Dictionary={}
    for cid in totals:
        var row: Dictionary=owner.call("item_quantity",int(cid))
        if not row.get("ok",false) or row.get("spendable")!=false or int(row.get("earned_quantity",-1))!=int(totals[cid]["quantity"]) or int(totals[cid]["quantity"])>LIMIT or not row.get("kind") in ["SCITEM","CHIP_PARTITION_ONLY"]:
            owner.call("close")
            return _blocked("ITEM_PARTITION_DISAGREEMENT")
        var dest: Dictionary=chips if row["kind"]=="CHIP_PARTITION_ONLY" else items
        dest[str(cid)]=totals[cid].duplicate(true)
    var cards: Dictionary={}
    for iid in owner.call("card_ids"):
        var row: Dictionary=owner.call("card",int(iid))
        if not row.get("ok",false) or row.get("authority")!="LOCAL_RECEIPT_DERIVED" or row.get("spendable")!=false or cards.has(str(iid)) or not card_state["cards"].has(iid):
            owner.call("close")
            return _blocked("CARD_PROJECTION_DISAGREEMENT")
        var persisted: Dictionary=card_state["cards"][iid]
        var key: String=str(row["receipt_key"])
        if not claims.has(key) or int(row["card_id"])!=int(persisted["card_id"]) or int(row["level"])!=int(persisted["m_level"]) or key!=str(persisted["receipt_key"]):
            owner.call("close")
            return _blocked("CARD_IDENTITY_DISAGREEMENT")
        # Journal fields are evidence, NOT approved gameplay mutations.
        var fields: Dictionary={"level":persisted["m_level"],"level_origin":row["level_origin"],"exp":null,"current_hp":null,"damaged_state":null}
        if persisted.has("m_exp"): fields["exp"]=persisted["m_exp"]
        if persisted.has("m_NowHp"): fields["current_hp"]=persisted["m_NowHp"]
        cards[str(iid)]={"instance_id":int(iid),"config_id":int(row["card_id"]),"receipt_key":key,"genesis_level":int(claims[key]["config_item_level"]),"observed_state":fields,"state_authorized":false,"slots":null}
    owner.call("close")
    if cards.size()!=card_state["cards"].size() or cards.size()!=int(report["cards"]) or items.size()!=int(report["item_kinds"]) or chips.size()!=int(report["chip_kinds"]): return _blocked("CANDIDATE_COUNT_DISAGREEMENT")
    var local_currency: Dictionary={}
    for c in ["money","gold"]:
        var earned: int=0
        for row in credit_rows[c]: earned+=int(row["quantity"])
        var spent: int=int(currency["spent"][c])
        if earned!=int(currency["earned"][c]) or earned-spent!=int(currency["remaining"][c]) or spent<0 or earned<spent: return _blocked("CURRENCY_CONSERVATION")
        local_currency[c]={"earned":earned,"spent":spent,"remaining":earned-spent,"credits":credit_rows[c],"spendable":false}
    # Guide equipment is validated and replayed by its existing port; keep only
    # detached evidence, not an imported bag, equipped graph or spendable asset.
    var quarantine: Dictionary={"authority":"UNVERIFIED_LOCAL_RESPONSE_ONLY","admitted":false,"transactions":int(equipment["transaction_count"]),"equipment_count":int(equipment["fabaos"]),"journal":state.get("a10w_equipment_journal",null)}
    return {"ok":true,"status":"PARTIAL_CANDIDATE_NO_AUTHORITY","schema":1,"scope":"LOCAL_RECEIPT_IMPORT_PLAN_ONLY","receipt_count":claims.size(),"currency":local_currency,"items":items,"chips":chips,"cards":cards,"equipment":null,"equipment_quarantine":quarantine,"profile":null,"account_balance":null,"capacity":null,"forms":null,"book":null,"repair":null,"recipes":null,"tasks":null,"mail":null,"fight":null,"provenance":{"claims":claims,"debit_journal":state.get("a10u_asset_debits",null),"card_state_journal":state.get("a10v_card_state_journal",null)},"monthly_counters":_legacy_month_gap(state,claims),"excluded_sources":["GM","LEGACY_PREVIEW","O7_ISOLATED_EQUIPMENT","MONTHLY_COUNTERS"],"migration_authorized":false,"real_player_bound":false,"master_blocked":14}.duplicate(true)

func public_summary(plan: Dictionary) -> Dictionary:
    # No instance IDs, names, balances, receipt keys, journal entries or save content exported.
    if not plan.get("ok",false): return {"status":"BLOCKED","reason":plan.get("reason","UNKNOWN"),"migration_authorized":false,"master_blocked":14}
    var missing_hp: int=0
    var missing_exp: int=0
    for row in plan["cards"].values():
        if row["observed_state"]["current_hp"]==null: missing_hp+=1
        if row["observed_state"]["exp"]==null: missing_exp+=1
    return {"status":plan["status"],"receipt_count":plan["receipt_count"],"cards":plan["cards"].size(),"items":plan["items"].size(),"chips":plan["chips"].size(),"missing_hp":missing_hp,"missing_exp":missing_exp,"equipment_quarantined":plan["equipment_quarantine"]["equipment_count"],"monthly_counters":plan["monthly_counters"],"account_balance_known":false,"migration_authorized":false,"real_player_bound":false,"master_blocked":14}
