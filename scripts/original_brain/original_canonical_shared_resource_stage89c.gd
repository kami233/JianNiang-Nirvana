extends RefCounted
# Detached projection only. No writer, real account, packet, or event dispatcher.
const CARD_MAP = [155101001, 151102002, 156501001, 155102001, 154401001, 151101001, 153302001, 156501002, 155102002, 151102003, 152201001, 151101005, 151102006, 156501003, 156501004, 156501005, 156501006, 156502001, 156502002, 156502003, 151102001, 154401002, 156501007, 151101002, 151101003, 151101004, 156501008, 151101006, 151102004, 151102005, 156501009, 154401003, 151102007, 155101002, 156502004, 156502005, 153301001, 152202002, 154402001, 155102003, 156502006, 156502007, 153301002, 151102008, 154402002, 156502008, 154402003, 158101001, 158201001, 158301001, 158101002, 158201002, 158301002, 158101003, 158201003, 158401002, 158602008, 158103002, 158403002, 158203002, 158503001, 158403001, 158303001, 158503005, 158103003, 158403003, 158603008, 146502001, 146502002, 146502003, 146502004, 146501001, 141101001, 141102001, 146501002, 146501003, 146501004, 146501005, 141101002, 143301001, 141101003, 145102001, 146501006, 141101004, 141101005, 147101001, 148101001, 148201001, 148301001, 148101002, 148201002, 148301002, 136501001, 136501002, 134401001, 134401002, 132201001, 136501003, 134401003, 134401004, 134401005, 134401006, 134401007, 137101001, 138101001, 138201001, 138301001, 124401001, 124401002, 124401003, 121101001, 126501001, 127101001, 128101001, 128201001, 128301001, 117101001]
const GEAR_MAP = [251111001, 251121001, 251131001, 251141001, 251161001, 252211001, 252241001, 252251001, 253311001, 253331001, 253341001, 253351001, 253361001, 254411001, 254441001, 254461001, 255141001, 255151001, 255161001, 255161002, 256511001, 256541001, 256551001, 256561002, 251112001, 251122001, 251132001, 251142001, 251162001, 252212001, 252242001, 252252001, 253312001, 253332001, 253342001, 253352001, 253362001, 254412001, 254442001, 254462001, 255142001, 255152001, 255162001, 255162002, 256512001, 256542001, 256552001, 256562002, 241111001, 241121001, 241131001, 241141001, 241161001, 242211001, 242241001, 242251001, 243311001, 243331001, 243341001, 243351001, 243361001, 244411001, 244441001, 244461001, 245141001, 245151001, 245161001, 245161002, 246511001, 246541001, 246551001, 246561002, 241112001, 241122001, 241132001, 241142001, 241162001, 242212001, 242242001, 242252001, 243312001, 243332001, 243342001, 243352001, 243362001, 244412001, 244442001, 244462001, 245142001, 245152001, 245162001, 245162002, 246512001, 246542001, 246552001, 246562002, 231111001, 231121001, 231131001, 231141001, 231161001, 232211001, 232241001, 232251001, 233311001, 233331001, 233341001, 233351001, 233361001, 234411001, 234441001, 234461001, 235141001, 235151001, 235161001, 235161002, 236511001, 236541001, 236551001, 236561002, 231112001, 231122001, 231132001, 231142001, 231162001, 232212001, 232242001, 232252001, 233312001, 233332001, 233342001, 233352001, 233362001, 234412001, 234442001, 234462001, 235142001, 235152001, 235162001, 235162002, 236512001, 236542001, 236552001, 236562002, 221111001, 221121001, 221131001, 221141001, 221161001, 222211001, 222241001, 222251001, 223311001, 223331001, 223341001, 223351001, 223361001, 224411001, 224441001, 224461001, 225141001, 225151001, 225161001, 225161002, 226511001, 226541001, 226551001, 226561002, 221112001, 221122001, 221132001, 221142001, 221162001, 222212001, 222242001, 222252001, 223312001, 223332001, 223342001, 223352001, 223362001, 224412001, 224442001, 224462001, 225142001, 225152001, 225162001, 225162002, 226512001, 226542001, 226552001, 226562002]
const Graph = preload("res://scripts/original_brain/original_canonical_reference_graph_stage89b.gd")
const Plan = preload("res://scripts/original_brain/original_canonical_import_plan_stage89a.gd")
const ITEM_PATH = "res://legacy_ui/original_brain/A8S_ORIGINAL_ITEM_RECIPE_CONTRACT.json"
const LIMIT = 2147483647

func deny(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"real_player_bound":false,"migration_authorized":false,"master_blocked":14}

func integer(v: Variant, lo: int=0, hi: int=LIMIT) -> bool:
    return (typeof(v)==TYPE_INT or typeof(v)==TYPE_FLOAT) and is_finite(float(v)) and float(v)>=lo and float(v)<=hi and floor(float(v))==float(v)

func definitions() -> Dictionary:
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(ITEM_PATH))
    if not raw is Dictionary or not raw.get("item_metadata") is Dictionary or raw["item_metadata"].size()!=569: return {}
    return raw["item_metadata"]

func stack_domain(defs: Dictionary, key: String) -> String:
    if not defs.has(key): return ""
    var t: int=int(defs[key]["c_item_type"])
    return "chips" if t==4 or t==17 else "items"

# Input is explicit complete test subset, NOT a candidate elevated to spendable
# account. No default on missing fields. Atomic detached result, no publication.
func prepare_resource_delta(raw: Dictionary, ops: Array) -> Dictionary:
    if not integer(raw.get("m_money")) or not integer(raw.get("m_gold")) or not raw.get("items") is Dictionary or not raw.get("chips") is Dictionary or ops.is_empty(): return deny("RESOURCE_FIXTURE_INCOMPLETE")
    var defs: Dictionary=definitions()
    if defs.is_empty(): return deny("ITEM_CONFIG_UNAVAILABLE")
    for domain in ["items","chips"]:
        for key in raw[domain]:
            if typeof(key)!=TYPE_STRING or stack_domain(defs,key)!=domain or not integer(raw[domain][key],1 if domain=="items" else 0): return deny("STACK_DOMAIN_OR_QUANTITY_INVALID")
    var out: Dictionary=raw.duplicate(true)
    var events: Array=[]
    for op in ops:
        if not op is Dictionary or not integer(op.get("delta"),-LIMIT,LIMIT): return deny("DELTA_INVALID")
        var n: int=int(op["delta"])
        var domain: String=str(op.get("domain",""))
        if domain=="m_money" or domain=="m_gold":
            if op.size()!=2: return deny("CURRENCY_OP_SHAPE")
            if n==0: continue
            var next: int=int(out[domain])+n
            if not integer(next): return deny("CURRENCY_OVERDRAW_OR_OVERFLOW")
            out[domain]=next
            events.append("Event_Money_Changed" if domain=="m_money" else "Event_Gold_Changed")
        elif domain=="items" or domain=="chips":
            if op.size()!=3 or not integer(op.get("id"),1) or n==0: return deny("STACK_OP_SHAPE")
            var key: String=str(int(op["id"]))
            if stack_domain(defs,key)!=domain: return deny("STACK_WRONG_DOMAIN")
            var old: int=int(out[domain].get(key,0))
            var next: int=old+n
            if not integer(next): return deny("STACK_OVERDRAW_OR_OVERFLOW")
            # Source SCItem removes exhausted rows, SCChip retains zero rows.
            if domain=="items":
                var t: int=int(defs[key]["c_item_type"])
                if n>0 and t in [7,11,15]: events.append("Event_GainUseItem_Changed")
                if key=="6061": events.append("Event_ItemShouShenLing_Changed")
                if next==0: out[domain].erase(key)
                else: out[domain][key]=next
                events.append("Event_ItemList_Changed")
            else:
                out[domain][key]=next
                events.append("Event_ChipList_Changed")
        else: return deny("RESOURCE_DOMAIN_UNSUPPORTED")
    return {"ok":true,"state":out,"event_intents":events,"published":false,"migration_authorized":false,"real_player_bound":false,"master_blocked":14}

# Source capacity counts only bag gear, not equipped gear. Unknown remains null.
func capacity_view(cards: Variant, bag: Variant, forms: Variant, caps: Variant) -> Dictionary:
    var g: Dictionary=Graph.new().call("build_subset",cards,bag,forms)
    if not g.get("ok",false): return deny(str(g.get("reason","GRAPH_INVALID")))
    if caps!=null and (not caps is Dictionary or not integer(caps.get("m_num_card_slots")) or not integer(caps.get("m_num_fabao_slots"))): return deny("CAPACITY_FIELDS_INVALID")
    var card_count: int=g["cards"].size()
    var bag_count: Variant=null if g["bag"]==null else g["bag"].size()
    var card_full: Variant=null if caps==null else card_count>=int(caps["m_num_card_slots"])
    var bag_full: Variant=null if caps==null or bag_count==null else int(bag_count)>=int(caps["m_num_fabao_slots"])
    return {"ok":true,"cards":card_count,"bag_gear":bag_count,"observed_total_gear":g["gear"].size(),"card_full":card_full,"bag_full":bag_full,"card_capacity":null if caps==null else caps["m_num_card_slots"],"bag_capacity":null if caps==null else caps["m_num_fabao_slots"],"master_blocked":14}

# Separate admission policy from the source AddCard/AddFabao warning+insert.
# Use only for proposed local positive acquisition, not to drop a server record.
func admission(view: Dictionary, domain: String, count: int) -> Dictionary:
    if not view.get("ok",false) or count<=0 or not domain in ["cards","bag"]: return deny("ADMISSION_INPUT")
    var used: Variant=view.get("cards" if domain=="cards" else "bag_gear")
    var cap: Variant=view.get("card_capacity" if domain=="cards" else "bag_capacity")
    if not integer(used) or not integer(cap): return deny("CAPACITY_UNKNOWN")
    if int(used)+count>int(cap): return deny("LOCAL_ADMISSION_CAPACITY_EXCEEDED")
    return {"ok":true,"remaining":int(cap)-int(used)-count,"scope":"LOCAL_PROPOSAL_ONLY","master_blocked":14}

# Exact source branch observation. Not an approved purchase or a corrected cap.
func capacity_source_preview(caps: Dictionary, domain: String, amount: int) -> Dictionary:
    if not integer(caps.get("m_num_card_slots")) or not integer(caps.get("m_num_fabao_slots")) or not integer(amount) or not domain in ["cards","bag"]: return deny("CAPACITY_INPUT")
    var out: Dictionary=caps.duplicate(true)
    if amount==0: return {"ok":true,"state":out,"source_message":false,"anomaly":false,"purchase_authorized":false}
    var field: String="m_num_card_slots" if domain=="cards" else "m_num_fabao_slots"
    if not integer(int(out[field])+amount): return deny("CAPACITY_OVERFLOW")
    out[field]=int(out[field])+amount
    var clamped: bool=int(out["m_num_card_slots"])>=240
    if clamped: out["m_num_card_slots"]=240
    return {"ok":true,"state":out,"source_message":not clamped,"anomaly":domain=="bag","purchase_authorized":false}

# to_bits is least significant bit first. OnLoaded writes into original tables;
# retain original packed prefix for non-one card offset (not a corrected model).
func decode_book(card_bytes: Variant, gear_bytes: Variant, first: Variant) -> Dictionary:
    if not card_bytes is Array or not gear_bytes is Array or not integer(first,1,LIMIT-4096) or card_bytes.size()>512 or gear_bytes.size()>512: return deny("BOOK_FIELDS_UNKNOWN_OR_INVALID")
    var cards: Dictionary={}
    var gear: Dictionary={}
    for i in range(card_bytes.size()):
        if not integer(card_bytes[i],0,255): return deny("BOOK_BYTE_INVALID")
        cards[str(i+1)]=int(card_bytes[i])
    for i in range(gear_bytes.size()):
        if not integer(gear_bytes[i],0,255): return deny("BOOK_BYTE_INVALID")
    for i in range(card_bytes.size()):
        for j in range(8): cards[str(int(first)+i*8+j)]=(int(card_bytes[i])>>j)&1
    for i in range(gear_bytes.size()):
        for j in range(8): gear[str(1+i*8+j)]=(int(gear_bytes[i])>>j)&1
    return {"ok":true,"card_book":cards,"fabao_book":gear,"first_card_id":int(first),"event_intents":["Event_FabaoBook_Changed","Event_CardBook_Changed"],"card_offset_ambiguous":int(first)!=1,"write_authorized":false,"master_blocked":14}

func acquisition_book_intent(kind: String, config: int, first: Variant) -> Dictionary:
    if not kind in ["card","fabao"] or config<=0: return deny("BOOK_ACQUISITION_INPUT")
    var ids: Array=CARD_MAP if kind=="card" else GEAR_MAP
    var idx: int=ids.find(config)+1
    if idx==0: return {"ok":true,"mapped":false,"index":null,"write_authorized":false,"reason":"SOURCE_NO_MAP_MATCH"}
    # The source SetFabaoState(self,n) references free variable state; do NOT
    # silently replace it with the ignored third argument, or claim it is nil
    # without global-state evidence. For card offset, do not guess equivalence.
    var reason: String="SOURCE_CARD_STATE_INTENT_ONLY"
    if kind=="fabao": reason="SOURCE_FREE_STATE_UNRESOLVED"
    elif first!=1: reason="SOURCE_CARD_OFFSET_UNRESOLVED"
    return {"ok":true,"mapped":true,"index":idx,"requested_state":1,"reason":reason,"write_authorized":false}

func live_summary(snapshot: Dictionary) -> Dictionary:
    var p: Dictionary=Plan.new().call("build",snapshot)
    var g: Dictionary=Graph.new().call("build",snapshot)
    if not p.get("ok",false) or not g.get("ok",false): return {"status":"BLOCKED","account_known":false,"capacity_known":false,"book_known":false,"migration_authorized":false,"real_player_bound":false,"master_blocked":14}
    return {"status":"PARTIAL_SHARED_DEPENDENCIES_NO_AUTHORITY","receipt_count":p["receipt_count"],"item_kinds":p["items"].size(),"chip_kinds":p["chips"].size(),"cards_observed":g["graph"]["cards"].size(),"account_known":false,"capacity_known":false,"book_known":false,"migration_authorized":false,"real_player_bound":false,"master_blocked":14}
