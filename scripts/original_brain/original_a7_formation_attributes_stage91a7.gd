extends RefCounted
# Existing stage57 parenthesization is source-equivalent. No attribute formula changes.
const Attr=preload("res://scripts/original_brain/original_full_catalog_attributes_stage57.gd")
static func from_master(master: RefCounted,state: Dictionary,iid: int) -> Dictionary:
    if master==null: return {"ok":false,"reason":"A7_NO_MASTER"}
    var runtime: RefCounted=master.get("_runtime") as RefCounted
    if runtime==null: return {"ok":false,"reason":"A7_NO_RUNTIME"}
    var index: RefCounted=runtime.get("_live_index") as RefCounted
    var form: Variant=null
    for f in state["forms"]:
        for slot in f["m_slots"]:
            if int(slot["m_card_inst_id"])==iid:
                if form!=null: return {"ok":false,"reason":"A7_FORM_AMBIGUOUS"}
                form=int(f["m_form_idx"])
    # Explicit synthetic zero guild bonuses; never claim live guild context.
    return Attr.new().call("read_attributes",index,iid,form,0.0,0.0)
