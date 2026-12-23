extends "res://scripts/original_brain/original_a13_develop_store_stage91a13.gd"
# Explicit private fixture, not player progression or a server reward.
const A13A_SETUP={"kind":"A13A_TEST_SETUP_V1","wire":{"tx_id":"A10B_A13A_SETUP_60"},"level":16,"materials":{"7011":11}}
func a13a_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")=="A13A_TEST_SETUP_V1"
func a10b_op(ops: Array) -> bool:
    return a13a_op(ops) or super.a10b_op(ops)
func attach(path: String) -> bool:
    return OS.get_environment("JN_O11A13A_EXPLICIT_TEST")=="1" and super.attach(path)
func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if a13a_op(ops) and (tx_id!="A10B_A13A_SETUP_60" or expected_generation!=60 or not _same(ops[0],A13A_SETUP)): return deny("A13A_SETUP_BINDING")
    return super.commit(tx_id,ops,expected_generation,expected_token)
func load_latest() -> Dictionary:
    var h: Dictionary=super.load_latest()
    if not h.get("ok",false): return h
    for tx in h["transactions"]:
        var r: Dictionary=h["transactions"][tx]
        if a13a_op(r["ops"]) and (tx!="A10B_A13A_SETUP_60" or int(r["generation"])!=61 or not _same(r["ops"][0],A13A_SETUP)): return deny("A13A_SETUP_REPLAY")
    return h
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if not a13a_op(ops): return super._derive(state,ops)
    if OS.get_environment("JN_O11A13A_EXPLICIT_TEST")!="1" or not valid_state(state) or not _same(ops[0],A13A_SETUP): return deny("A13A_SETUP_SCOPE")
    if int(state["packet_context"]["m_MyId"])!=123 or int(state["packet_context"]["m_level"])!=12 or int(state["resources"]["m_money"])!=10114 or not _same(state["resources"]["items"],{"8001":14}): return deny("A13A_SETUP_PRESTATE")
    var next: Dictionary=state.duplicate(true)
    next["packet_context"]["m_level"]=16
    next["resources"]["items"]["7011"]=11
    if not valid_state(next): return deny("A13A_SETUP_STATE")
    return {"ok":true,"state":next,"event_intents":["TEST_ONLY_LEVEL_AND_MATERIAL_STOCK"],"published":false}
