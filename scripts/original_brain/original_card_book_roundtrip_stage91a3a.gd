extends RefCounted
const Shared=preload("res://scripts/original_brain/original_canonical_shared_resource_stage89c.gd")
func enabled() -> bool:
    return OS.get_environment("JN_O11A3A_EXPLICIT_TEST")=="1"
func decode(cards: Array,gear: Array,first: int) -> Dictionary:
    if not enabled(): return {}
    return Shared.new().call("decode_book",cards,gear,first)
# Inverse only for a specified byte domain. Never infer offset or resize bytes.
# Re-decode and compare the entire mixed-key map (including original byte keys).
func card_write_preview(cards: Array,gear: Array,first: int,index: int) -> Dictionary:
    var d: Dictionary=decode(cards,gear,first)
    if not d.get("ok",false): return {"ok":false}
    var runtime: Dictionary=d["card_book"].duplicate(true)
    runtime[str(index)]=1
    var offset: int=index-first
    if offset<0 or offset>=cards.size()*8:
        return {"ok":true,"representable":false,"reason":"OUTSIDE_PACKET_BIT_DOMAIN","runtime":runtime,"write_authorized":false}
    var packed: Array=cards.duplicate(true)
    var byte_index: int=offset>>3
    packed[byte_index]=int(packed[byte_index]) | (1<<(offset&7))
    var reread: Dictionary=decode(packed,gear,first)
    var exact: bool=reread.get("ok",false) and reread["card_book"]==runtime and reread["fabao_book"]==d["fabao_book"]
    return {"ok":true,"representable":exact,"reason":"EXACT_ROUNDTRIP" if exact else "MIXED_KEY_COLLISION","runtime":runtime,"candidate_bytes":packed,"write_authorized":false}
# The free variable is deliberately an explicit hypothetical environment value.
# The ignored third argument is never substituted for it.
func gear_write_preview(cards: Array,gear: Array,first: int,index: int,free_state: Variant) -> Dictionary:
    var d: Dictionary=decode(cards,gear,first)
    if not d.get("ok",false): return {}
    var runtime: Dictionary=d["fabao_book"].duplicate(true)
    if free_state==null: runtime.erase(str(index))
    else: runtime[str(index)]=free_state
    return {"ok":true,"runtime":runtime,"requested_state":1,"free_state":free_state,"write_authorized":false,"representable_as_fixed_bit":runtime.has(str(index)) and typeof(free_state)==TYPE_INT and free_state in [0,1] and index>=1 and index<=gear.size()*8}
# Ordinary reward row has no m_NowHp/m_NowDamagedState. Source passes these
# into m_exp/m_slots, not hp/damage. Restrict to the proven Ninghai LV1 sample.
func card_creation_preview(row: Dictionary,free_bt: Variant=null) -> Dictionary:
    if not enabled() or row.get("m_type")!=0 or row.get("m_item_id")!=156502004 or row.get("m_level")!=1 or typeof(row.get("m_item_inst_id"))!=TYPE_INT or int(row["m_item_inst_id"])<=0: return {"ok":false}
    var slots: Variant=row.get("m_NowDamagedState")
    if slots!=null and not (typeof(slots)==TYPE_BOOL and slots==false) and not slots is Array: return {"ok":false,"reason":"SOURCE_POSITIONAL_SLOTS_NOT_ARRAY"}
    if slots is Array and not slots.is_empty(): return {"ok":false,"reason":"NONEMPTY_SLOTS_OUTSIDE_SCOPE"}
    var exp_value: Variant=row.get("m_NowHp")
    if exp_value==null or (typeof(exp_value)==TYPE_BOOL and exp_value==false): exp_value=0
    var bt: Variant=free_bt if free_bt!=null and not (typeof(free_bt)==TYPE_BOOL and free_bt==false) else 0
    var early: Dictionary={"m_card_id":156502004,"m_card_inst_id":row["m_item_inst_id"],"m_level":1,"m_bt_level":bt,"m_exp":exp_value,"m_slots":[],"m_nowHp":0,"m_nowDamagedState":0,"hp":597,"att":301,"def":150}
    var late: Dictionary=early.duplicate(true);late["m_NowHp"]=597
    return {"ok":true,"before_card_list_event":early,"after_gain":late,"missing_packet_fields":["m_protected","m_NowDamagedState","m_NowMaxHp"],"commit_allowed":false,"source_event_intents":["Event_CardList_Changed"]}
