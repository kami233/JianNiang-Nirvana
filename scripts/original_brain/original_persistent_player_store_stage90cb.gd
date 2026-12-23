extends "res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd"
# Synthetic account only. Context is immutable, assets exist only in core state.
const LegacyEquipmentOwner = preload("res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd")
const LEGACY_CARD_FIELDS = ["m_card_inst_id","m_card_id","m_level","m_slots","m_NowHp","m_exp"]
const PacketPort = preload("res://scripts/original_brain/original_player_packet_contract_stage90b.gd")
const ASSET_KEYS = ["m_money","m_gold","m_num_card_slots","m_num_fabao_slots","m_card_set","m_fabao_set","m_form_set","m_other_item_set"]
func attach(path: String) -> bool:
    if OS.get_environment("JN_O10CB_EXPLICIT_TEST")!="1" or not _absolute(path).get_file().begins_with("JN_A11O9D_o9e_cb_"): return false
    return super.attach(path)
func _decode_typed(spec: Variant, value: Variant) -> Variant:
    # JSON numbers are floats after disk load. Convert only exact integers in source bounds.
    if spec is Dictionary:
        if not value is Dictionary or value.size()!=spec.size(): return null
        var out: Dictionary={}
        for key in spec:
            if not value.has(key): return null
            var child: Variant=_decode_typed(spec[key],value[key])
            if child==null: return null
            out[key]=child
        return out
    if spec is Array:
        if not value is Array or value.size()>65535: return null
        var out: Array=[]
        for row in value:
            var child: Variant=_decode_typed(spec[0],row)
            if child==null: return null
            out.append(child)
        return out
    if spec=="BOOL": return value if typeof(value)==TYPE_BOOL else null
    if spec=="STRING": return value if typeof(value)==TYPE_STRING else null
    if PacketPort.NUM_RANGES.has(spec):
        var bounds: Array=PacketPort.NUM_RANGES[spec]
        if _integer(value,bounds[0],bounds[1]): return int(value)
    return null
func packet_from_state(state: Dictionary) -> Dictionary:
    if not state.get("packet_context") is Dictionary: return {}
    var packet: Dictionary=state["packet_context"].duplicate(true)
    for key in ASSET_KEYS:
        if packet.has(key): return {}
    for key in ["m_money","m_gold"]: packet[key]=state["resources"][key]
    for key in ["m_num_card_slots","m_num_fabao_slots"]: packet[key]=state["capacity"][key]
    packet["m_card_set"]={"m_cards":state["cards"]}
    packet["m_fabao_set"]={"m_fabaos":state["bag"]}
    packet["m_form_set"]={"m_forms":state["forms"]}
    var rows: Array=[]
    for domain in ["items","chips"]:
        var keys: Array=state["resources"][domain].keys()
        keys.sort()
        for key in keys: rows.append({"m_item_id":int(key),"m_quantity":state["resources"][domain][key]})
    packet["m_other_item_set"]={"m_items":rows}
    var typed: Variant=_decode_typed(PacketPort.PACKET_SCHEMA,packet)
    if not typed is Dictionary: return {}
    return typed
func state_from_packet(packet: Dictionary, player_id: int) -> Dictionary:
    if OS.get_environment("JN_O10CB_EXPLICIT_TEST")!="1": return {}
    var checked: Dictionary=PacketPort.new().call("validate_candidate",packet,player_id)
    if not checked.get("ok",false): return {}
    var context: Dictionary=packet.duplicate(true)
    for key in ASSET_KEYS: context.erase(key)
    var state: Dictionary={"schema":1,"scope":SCOPE,"resources":{"m_money":packet["m_money"],"m_gold":packet["m_gold"],"items":checked["items"],"chips":checked["chips"]},"cards":packet["m_card_set"]["m_cards"],"bag":packet["m_fabao_set"]["m_fabaos"],"forms":packet["m_form_set"]["m_forms"],"capacity":{"m_num_card_slots":packet["m_num_card_slots"],"m_num_fabao_slots":packet["m_num_fabao_slots"]},"book":null,"packet_context":context}
    return state.duplicate(true) if valid_state(state) else {}
func valid_state(state: Variant) -> bool:
    if not state is Dictionary or not state.get("packet_context") is Dictionary: return false
    var core: Dictionary=state.duplicate(true)
    core.erase("packet_context")
    if not super.valid_state(core): return false
    var packet: Dictionary=packet_from_state(state)
    if packet.is_empty(): return false
    var checked: Dictionary=PacketPort.new().call("validate_candidate",packet,packet["m_MyId"])
    if not checked.get("ok",false): return false
    # The projection must not repartition or change any stack.
    return _same(checked["items"],state["resources"]["items"]) and _same(checked["chips"],state["resources"]["chips"]) and packet["m_maintain_data"]["m_cards"].is_empty() and packet["m_waitmaintain_data"]["m_cards"].is_empty()
# The legacy equipment replay is strict about card fields. Project only its
# certified inputs on a detached core, never change the persisted packet.
func _equipment_core(state: Dictionary) -> Dictionary:
    var core: Dictionary=state.duplicate(true)
    core.erase("packet_context")
    for card in core["cards"]:
        for key in card.keys():
            if not LEGACY_CARD_FIELDS.has(key): card.erase(key)
    return core
func _derive(state: Dictionary, ops: Array) -> Dictionary:
    if not _is_equipment(ops):
        var resource_result: Dictionary=super._derive(state,ops)
        if resource_result.get("ok",false) and not _same(resource_result["state"]["packet_context"],state["packet_context"]): return deny("CB_CONTEXT_CHANGED")
        return resource_result
    if not _shape(ops[0],["kind","wire"]) or not ops[0].get("wire") is Dictionary or ops[0]["wire"].get("request_code")!=1058: return deny("CB_EQUIPMENT_SCOPE")
    if not valid_state(state): return deny("CB_FULL_STATE_INVALID")
    var core: Dictionary=_equipment_core(state)
    # Plain O9E instance, pure calculation only: never attach/acquire/commit.
    var legacy: RefCounted=LegacyEquipmentOwner.new()
    var result: Dictionary=legacy.call("_derive",core,ops)
    if not result.get("ok",false): return result
    var next: Dictionary=state.duplicate(true)
    var projected: Dictionary=result["state"]
    var by_id: Dictionary={}
    for card in projected["cards"]:
        var iid: String=str(int(card["m_card_inst_id"]))
        if by_id.has(iid): return deny("CB_DUPLICATE_CARD_OUTPUT")
        by_id[iid]=card
    if by_id.size()!=next["cards"].size(): return deny("CB_CARD_COUNT_CHANGED")
    for card in next["cards"]:
        var iid: String=str(int(card["m_card_inst_id"]))
        if not by_id.has(iid): return deny("CB_CARD_ID_CHANGED")
        var updated: Dictionary=by_id[iid]
        for key in LEGACY_CARD_FIELDS:
            if key=="m_slots": continue
            if not _same(card[key],updated.get(key)): return deny("CB_CARD_FIELD_CHANGED")
        card["m_slots"]=updated["m_slots"].duplicate(true)
    next["bag"]=projected["bag"].duplicate(true)
    next["resources"]=projected["resources"].duplicate(true)
    # Require lossless round-trip to the exact core result, including forms,
    # capacities and all fields not owned by the equipment operation.
    if not _same(_equipment_core(next),projected): return deny("CB_CORE_ROUNDTRIP_CHANGED")
    if not _same(next["packet_context"],state["packet_context"]): return deny("CB_CONTEXT_CHANGED")
    if not valid_state(next): return deny("CB_FULL_POST_STATE_INVALID")
    result["state"]=next
    return result
