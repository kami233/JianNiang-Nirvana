extends RefCounted
# Detached, source-backed reference index. Not a live owner or a packet.
const Plan = preload("res://scripts/original_brain/original_canonical_import_plan_stage89a.gd")
const Receipt = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
var _catalog: RefCounted = Catalog.new()
func _deny(reason: String) -> Dictionary:
    return {"ok":false,"status":"BLOCKED","reason":reason,"migration_authorized":false,"real_player_bound":false,"master_blocked":14}
func _uint(v: Variant, lo: int=0, hi: int=4294967295) -> bool:
    if typeof(v)!=TYPE_INT and typeof(v)!=TYPE_FLOAT: return false
    var n: float=float(v)
    return is_finite(n) and n>=lo and n<=hi and floor(n)==n
func _card_valid(c: Variant) -> bool:
    return c is Dictionary and _uint(c.get("m_card_inst_id"),1) and _uint(c.get("m_card_id"),1) and _uint(c.get("m_level"),1,255) and c.has("m_slots") and (c["m_slots"]==null or c["m_slots"] is Array) and not (_catalog.call("config","Cards",int(c["m_card_id"])) as Dictionary).is_empty()
func _gear_valid(g: Variant) -> bool:
    return g is Dictionary and _uint(g.get("m_fabao_inst_id"),1) and _uint(g.get("m_fabao_id"),1) and _uint(g.get("m_level"),1,255) and not (_catalog.call("config","Fabaos",int(g["m_fabao_id"])) as Dictionary).is_empty()
func _insert_gear(g: Variant, loc: Dictionary, cards: Dictionary, gear: Dictionary) -> String:
    if not _gear_valid(g): return "GEAR_ROW_OR_CONFIG_INVALID"
    var key: String=str(int(g["m_fabao_inst_id"]))
    if gear.has(key): return "DUPLICATE_GEAR_INSTANCE"
    # Local receipt-import fence inherited from A10W/O9A, not a server-wide ID law.
    if cards.has(key): return "LOCAL_CROSS_DOMAIN_ID_COLLISION"
    var cache_mismatch: bool=false
    if g.has("m_host"):
        cache_mismatch=g["m_host"]!=loc.get("card",-1)
    if loc["where"]=="EQUIPPED" and g.has("m_slot"):
        cache_mismatch=cache_mismatch or g["m_slot"]!=loc["slot"]
    gear[key]={"instance_id":int(key),"config_id":int(g["m_fabao_id"]),"level":int(g["m_level"]),"location":loc.duplicate(true),"cache_mismatch":cache_mismatch,"observed_row":g.duplicate(true)}
    return ""

# Explicit raw subset. null means unknown, not an empty bag/form/slot list.
# Normal six-slot projection only; no slot unlock, type eligibility, expedition,
# capacity, player level or server authority inferred here.
func build_subset(raw_cards: Variant, raw_bag: Variant, raw_forms: Variant) -> Dictionary:
    if not raw_cards is Array or (raw_bag!=null and not raw_bag is Array) or (raw_forms!=null and not raw_forms is Array): return _deny("GRAPH_INPUT_SHAPE")
    var cards: Dictionary={}
    var gear: Dictionary={}
    var forms: Variant=null if raw_forms==null else {}
    var bag: Variant=null if raw_bag==null else []
    var unknown_slots: int=0
    for c in raw_cards:
        if not _card_valid(c): return _deny("CARD_ROW_OR_CONFIG_INVALID")
        var key: String=str(int(c["m_card_inst_id"]))
        if cards.has(key): return _deny("DUPLICATE_CARD_INSTANCE")
        var payload: Dictionary=c.duplicate(true)
        payload.erase("m_slots")
        cards[key]={"instance_id":int(key),"config_id":int(c["m_card_id"]),"level":int(c["m_level"]),"slots":null if c["m_slots"]==null else {},"observed_row":payload}
        if c["m_slots"]==null: unknown_slots+=1
    for c in raw_cards:
        if c["m_slots"]==null: continue
        var key: String=str(int(c["m_card_inst_id"]))
        var slots: Dictionary=cards[key]["slots"]
        for sl in c["m_slots"]:
            if not sl is Dictionary or not _uint(sl.get("m_slot_idx"),0,5): return _deny("REGULAR_SLOT_OUT_OF_SCOPE")
            var pos: int=int(sl["m_slot_idx"])
            var slot_key: String=str(pos)
            if slots.has(slot_key): return _deny("DUPLICATE_EQUIPMENT_SLOT")
            var reason: String=_insert_gear(sl.get("m_fabao"),{"where":"EQUIPPED","card":int(key),"slot":pos},cards,gear)
            if not reason.is_empty(): return _deny(reason)
            slots[slot_key]=int(sl["m_fabao"]["m_fabao_inst_id"])
    if raw_bag!=null:
        for g in raw_bag:
            var reason: String=_insert_gear(g,{"where":"BAG"},cards,gear)
            if not reason.is_empty(): return _deny(reason)
            bag.append(int(g["m_fabao_inst_id"]))
    if raw_forms!=null:
        for f in raw_forms:
            if not f is Dictionary or not _uint(f.get("m_form_idx"),0,255) or not f.get("m_slots") is Array: return _deny("FORM_ROW_INVALID")
            var key: String=str(int(f["m_form_idx"]))
            if forms.has(key): return _deny("DUPLICATE_FORM_INDEX")
            var positions: Dictionary={}
            var seen: Dictionary={}
            for sl in f["m_slots"]:
                if not sl is Dictionary or not _uint(sl.get("m_pos"),0,5) or not _uint(sl.get("m_card_inst_id"),1): return _deny("FORM_SLOT_INVALID")
                var pos: String=str(int(sl["m_pos"]))
                var ci: String=str(int(sl["m_card_inst_id"]))
                if not cards.has(ci): return _deny("FORM_CARD_REFERENCE_MISSING")
                if positions.has(pos): return _deny("DUPLICATE_FORM_POSITION")
                if seen.has(ci): return _deny("DUPLICATE_CARD_IN_FORM")
                seen[ci]=true
                positions[pos]=int(ci)
            forms[key]=positions
    return {"ok":true,"scope":"DETACHED_REFERENCE_SUBSET_ONLY","cards":cards,"gear":gear,"bag":bag,"forms":forms,"unknown_slots":unknown_slots,"migration_authorized":false,"real_player_bound":false,"master_blocked":14}.duplicate(true)

# Rebuild from the verified receipt snapshot rather than accepting a caller's
# arbitrary candidate. Guide replay is an independent quarantine graph.
func build(snapshot: Dictionary) -> Dictionary:
    var candidate: Dictionary=Plan.new().call("build",snapshot)
    if not candidate.get("ok",false): return _deny(str(candidate.get("reason","CANDIDATE_INVALID")))
    var rows: Array=[]
    for c in candidate["cards"].values():
        rows.append({"m_card_inst_id":c["instance_id"],"m_card_id":c["config_id"],"m_level":c["observed_state"]["level"],"m_slots":null,"receipt_key":c["receipt_key"],"observed_state":c["observed_state"].duplicate(true)})
    var graph: Dictionary=build_subset(rows,null,null)
    if not graph.get("ok",false): return graph
    var guide: Variant=null
    var evidence: Dictionary=Receipt.new().call("equipment_projection",snapshot["state"])
    if not evidence.get("ok",false) or int(evidence.get("fabaos",-1))!=int(candidate["equipment_quarantine"]["equipment_count"]): return _deny("GUIDE_COUNT_DISAGREEMENT")
    if evidence.get("present",false):
        guide=build_subset(evidence.get("cards"),evidence.get("bag"),null)
        if not guide.get("ok",false): return _deny("GUIDE_GRAPH_"+str(guide.get("reason","FAILED")))
        if guide["gear"].size()!=int(evidence["fabaos"]) or guide["cards"].size()!=graph["cards"].size(): return _deny("GUIDE_GRAPH_COUNT_DISAGREEMENT")
        for k in graph["cards"]:
            if not guide["cards"].has(k) or guide["cards"][k]["config_id"]!=graph["cards"][k]["config_id"] or guide["cards"][k]["level"]!=graph["cards"][k]["level"]: return _deny("GUIDE_CARD_IDENTITY_DISAGREEMENT")
            var observed: Dictionary=graph["cards"][k]["observed_row"]["observed_state"]
            var replay_row: Dictionary=guide["cards"][k]["observed_row"]
            if replay_row.get("m_NowHp")!=observed["current_hp"] or replay_row.get("m_exp")!=observed["exp"]: return _deny("GUIDE_CARD_STATE_DISAGREEMENT")
    return {"ok":true,"status":"PARTIAL_REFERENCE_GRAPH_NO_AUTHORITY","graph":graph,"guide_quarantine":guide,"guide_admitted":false,"migration_authorized":false,"real_player_bound":false,"master_blocked":14}.duplicate(true)
func public_summary(v: Dictionary) -> Dictionary:
    if not v.get("ok",false): return {"status":"BLOCKED","reason":v.get("reason","UNKNOWN"),"migration_authorized":false,"real_player_bound":false,"master_blocked":14}
    var q: Variant=v["guide_quarantine"]
    return {"status":v["status"],"cards":v["graph"]["cards"].size(),"guide_gear":0 if q==null else q["gear"].size(),"guide_graph_verified":q!=null,"forms_known":false,"bag_known":false,"slots_known":false,"migration_authorized":false,"real_player_bound":false,"master_blocked":14}
