extends "res://scripts/original_brain/original_canonical_persistence_stage89d.gd"
# Synthetic owner adapter. The inherited O9D journal is the sole publisher.
# Never attach O7B/O7D journals, invoke network or activate Master.
const EquipmentReplay=preload("res://scripts/original_brain/original_equipment_resource_replay_stage87b.gd")
const EventProjection=preload("res://scripts/original_brain/original_equipment_event_journal_stage87d.gd")
const KIND="EQUIPMENT_RESPONSE_V1"

func attach(path: String) -> bool:
    if not _absolute(path).get_file().begins_with("JN_A11O9D_o9e_"): return false
    return super.attach(path)

func _is_equipment(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==KIND

func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if _is_equipment(ops):
        if not _shape(ops[0],["kind","wire"]) or not ops[0]["wire"] is Dictionary or ops[0]["wire"].get("tx_id")!=tx_id:
            return deny("EQUIPMENT_TX_BINDING")
    return super.commit(tx_id,ops,expected_generation,expected_token)

func load_latest() -> Dictionary:
    var v: Dictionary=super.load_latest()
    if not v.get("ok",false): return v
    for tx in v["transactions"]:
        var ops: Array=v["transactions"][tx]["ops"]
        if _is_equipment(ops) and ops[0]["wire"].get("tx_id")!=tx:
            return deny("EQUIPMENT_REPLAY_TX_BINDING")
    return v

func _wire_snapshot(state: Dictionary) -> Dictionary:
    var cards: Array=[]
    for raw in state["cards"]:
        var card: Dictionary=raw.duplicate(true)
        # Only absent optional fields are omitted on the disposable wire copy.
        # Original canonical fields are restored untouched from the owner.
        for k in ["m_NowHp","m_exp"]:
            if card[k]==null: card.erase(k)
        cards.append(card)
    var rows: Array=[]
    for domain in ["items","chips"]:
        for key in state["resources"][domain]:
            var qty: int=int(state["resources"][domain][key])
            if qty>0: rows.append({"m_item_id":int(key),"m_quantity":qty})
    return {"m_card_set":{"m_cards":cards},"m_fabao_set":{"m_fabaos":state["bag"].duplicate(true)},"m_other_item_set":{"m_items":rows},"m_money":state["resources"]["m_money"],"m_gold":state["resources"]["m_gold"]}

func _resource_projection(before: Dictionary,snapshot: Dictionary) -> Dictionary:
    var shared: RefCounted=Shared.new()
    var defs: Dictionary=shared.call("definitions")
    var target: Dictionary={"m_money":snapshot["m_money"],"m_gold":snapshot["m_gold"],"items":{},"chips":{}}
    # SCChip retains zero rows; old replay wire accepts only positive stacks.
    for key in before["chips"]: target["chips"][key]=0
    var seen: Dictionary={}
    for row in snapshot["m_other_item_set"]["m_items"]:
        var key: String=str(int(row["m_item_id"]))
        var domain: String=shared.call("stack_domain",defs,key)
        if seen.has(key) or not domain in ["items","chips"]: return deny("EQUIPMENT_STACK_PARTITION")
        seen[key]=true
        target[domain][key]=int(row["m_quantity"])
    var delta: Array=[]
    for field in ["m_money","m_gold"]:
        var amount: int=int(target[field])-int(before[field])
        if amount!=0: delta.append({"domain":field,"delta":amount})
    for domain in ["items","chips"]:
        var keys: Array=before[domain].keys()
        for key in target[domain]:
            if not keys.has(key): keys.append(key)
        keys.sort()
        for key in keys:
            var amount: int=int(target[domain].get(key,0))-int(before[domain].get(key,0))
            if amount!=0: delta.append({"domain":domain,"id":int(key),"delta":amount})
    if delta.is_empty(): delta.append({"domain":"m_money","delta":0})
    var result: Dictionary=shared.call("prepare_resource_delta",before,delta)
    if not result.get("ok",false) or not _same(result["state"],target): return deny("EQUIPMENT_RESOURCE_RECONCILIATION")
    return result

func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if not _is_equipment(ops):
        return super._derive(state,ops)
    if not valid_state(state) or not _shape(ops[0],["kind","wire"]) or not ops[0]["wire"] is Dictionary: return deny("EQUIPMENT_OWNER_INPUT")
    var wire: Dictionary=ops[0]["wire"]
    if not _tx_valid(wire.get("tx_id")) or not _integer(wire.get("seq"),1,1): return deny("EQUIPMENT_WIRE_ID_OR_SEQUENCE")
    var snapshot: Dictionary=_wire_snapshot(state)
    var replay: Dictionary=EquipmentReplay.new().call("replay",{"version":1,"scope":EquipmentReplay.RESOURCE_SCOPE,"snapshot":snapshot,"responses":[wire.duplicate(true)]})
    if not replay.get("ok",false): return deny("EQUIPMENT_"+str(replay.get("reason","REPLAY_FAILED")))
    var after: Dictionary=replay["snapshot"]
    var next: Dictionary=state.duplicate(true)
    var by_id: Dictionary={}
    for card in after["m_card_set"]["m_cards"]: by_id[str(int(card["m_card_inst_id"]))]=card
    if by_id.size()!=next["cards"].size(): return deny("EQUIPMENT_CARD_SET_CHANGED")
    for card in next["cards"]:
        var id: String=str(int(card["m_card_inst_id"]))
        if not by_id.has(id): return deny("EQUIPMENT_CARD_IDENTITY_CHANGED")
        var new_card: Dictionary=by_id[id]
        for key in card:
            if key=="m_slots": continue
            if not _same(card[key],new_card.get(key)): return deny("EQUIPMENT_CARD_FIELD_CHANGED")
        card["m_slots"]=new_card["m_slots"].duplicate(true)
    next["bag"]=after["m_fabao_set"]["m_fabaos"].duplicate(true)
    var resource: Dictionary=_resource_projection(state["resources"],after)
    if not resource.get("ok",false): return resource
    next["resources"]=resource["state"]
    if not valid_state(next): return deny("EQUIPMENT_POST_STATE_INVALID")
    # Local test admission only, not a rewrite of the source warning+insert.
    var shared: RefCounted=Shared.new()
    var increase: int=next["bag"].size()-state["bag"].size()
    if increase>0:
        var cap: Dictionary=shared.call("capacity_view",state["cards"],state["bag"],state["forms"],state["capacity"])
        if not shared.call("admission",cap,"bag",increase).get("ok",false): return deny("EQUIPMENT_LOCAL_BAG_CAPACITY")
    # Call existing pure source callback projection only. Never call its commit.
    var source_events: Array=EventProjection.new().call("_source_events",{"projection":{"snapshot":snapshot,"m_money":snapshot["m_money"]}},{"generation":2,"document":{"responses":[wire]},"projection":{"m_money":after["m_money"]}})
    # Keep two intention domains separate: no real bus, no repeated notification.
    var events: Array=[{"kind":"SOURCE_EQUIPMENT_CALLBACKS","events":source_events},{"kind":"SHARED_RESOURCE_DELTA","events":resource["event_intents"]}]
    return {"ok":true,"state":next,"event_intents":events,"published":false}
