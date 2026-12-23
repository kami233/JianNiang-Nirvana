extends "res://scripts/original_brain/original_equipment_resource_journal_stage87b.gd"
# One opt-in publisher around the existing O7B journal. No new disk format,
# no real player listeners, no timer hook. Emit only after verified publication.
const O8EBRecipeReplay=preload("res://scripts/original_brain/original_equipment_resource_replay_stage87b.gd")
signal committed(generation: int,token: String,events: Array)
var _publishing: bool=false

func attach(root_path: String) -> bool:
    if not _root.is_empty() or _publishing: return false
    var path: String=root_path.replace("\\","/").simplify_path()
    var project: String=ProjectSettings.globalize_path("res://").replace("\\","/").trim_suffix("/")
    var user_root: String=ProjectSettings.globalize_path("user://").replace("\\","/").trim_suffix("/")
    for denied in [project,project.get_base_dir().path_join("_SAVE"),user_root]:
        if path.to_lower()==str(denied).to_lower() or path.to_lower().begins_with(str(denied).to_lower()+"/"): return false
    return super.attach(path)

func _event(name_value: String,arg: Variant) -> Dictionary:
    return {"event":name_value,"arg":arg}
func _slot_id(snapshot: Dictionary,card_id: int,slot: int) -> int:
    for c in snapshot["m_card_set"]["m_cards"]:
        if int(c["m_card_inst_id"])!=card_id: continue
        for entry in c["m_slots"]:
            if int(entry["m_slot_idx"])==slot: return int(entry["m_fabao"]["m_fabao_inst_id"])
    return 0

# Source callback intentions, not original event timing. The animation-driven
# enhancement callbacks are coalesced after one atomic response. For unload-all
# use the existing replay snapshot's reverse slot traversal; native Lua pairs
# ordering of material rows is not asserted.
func _source_events(before: Dictionary,after: Dictionary) -> Array:
    var out: Array=[]
    if int(after["generation"])==1: return out
    var op: Dictionary=after["document"]["responses"].back()
    var p: Dictionary=op["packet"]
    var snap: Dictionary=before["projection"]["snapshot"]
    var code: int=int(op["request_code"])
    # SSMakeItem has two instance-ID arrays, not the scalar fields of
    # 1056/1057/1058/1077/1450/1451. Dispatch before any scalar conversion.
    # The resource replay already validated the committed packet and result.
    if code==1059:
        # Source callback intentions only; all writes precede notification.
        # DelCardBatch emits CardListChanged even with an empty array.
        out.append(_event("Event_CardList_Changed",null))
        for consumed in p["m_fabao_inst_id"]:
            for c in snap["m_card_set"]["m_cards"]:
                for sl in c["m_slots"]:
                    if int(sl["m_fabao"]["m_fabao_inst_id"])==int(consumed): out.append(_event("Event_Card_Changed",int(c["m_card_inst_id"])))
        out.append(_event("Event_FabaoList_Changed",null))
        # The committed replay has already checked membership and material shape.
        # Ordinary and assistant recipes live in disjoint source-derived tables.
        var recipe_id: int=int(p["m_recipe_id"])
        var recipe: Dictionary={}
        if O8EBRecipeReplay.MAKE_RECIPES.has(recipe_id):
            recipe=O8EBRecipeReplay.MAKE_RECIPES[recipe_id]
        else:
            recipe=O8EBRecipeReplay.ASSISTANT_MAKE_RECIPES[recipe_id]
        for item_id in recipe["items"]: out.append(_event("Event_ItemList_Changed",null))
        var body: Dictionary=op["result"]
        var gain: Dictionary=body["m_gain_item"] if int(op["response_code"])==9002021 else body
        var new_id: int=int(gain["m_item_inst_id"])
        out.append(_event("Event_FabaoList_Changed",new_id))
        if int(p["m_fabao_to_card_inst_id"])>0:
            out.append(_event("Event_FabaoList_Changed",new_id))
            out.append(_event("Event_Card_Changed",int(p["m_fabao_to_card_inst_id"])))
        out.append(_event("Event_Money_Changed",null))
        if int(op["response_code"])==9002021:
            for item in body["m_return_item"]["m_gain_items"]: out.append(_event("Event_ItemList_Changed",null))
        return out
    var card: int=int(p.get("m_card_inst_id",0))
    var iid: int=int(p.get("m_fabao_inst_id",0))
    match code:
        1065:
            if int(after["projection"]["m_money"])!=int(before["projection"]["m_money"]): out.append(_event("Event_Money_Changed",null))
            # SCFabao.DelFabaoBatch sends one event without an instance argument.
            out.append(_event("Event_FabaoList_Changed",null))
        1058,1450:
            if code==1450:
                for mat in p["m_materials"]:
                    if int(mat["m_quantity"])>0: out.append(_event("Event_ItemList_Changed",null))
            # SetFabaoEnchantLevelAndExp and AddFabaoLevel branch by m_host.
            out.append(_event("Event_Card_Changed",card) if card>0 else _event("Event_FabaoList_Changed",iid))
        1451:
            # SetFabaoEnchantProps dispatches FabaoList even for equipped gear.
            out.append(_event("Event_FabaoList_Changed",iid))
        1056:
            var previous: int=_slot_id(snap,card,int(p["m_slot_idx"]))
            if previous>0: out.append(_event("Event_FabaoList_Changed",previous))
            if not bool(p["m_from_card"]):
                out.append(_event("Event_FabaoList_Changed",iid))
            elif previous>0 and int(p["m_from_card_inst_id"])==card:
                out.append(_event("Event_FabaoList_Changed",previous))
            out.append(_event("Event_Card_Changed",card))
        1057:
            var previous: int=_slot_id(snap,card,int(p["m_slot_idx"]))
            if previous>0: out.append(_event("Event_FabaoList_Changed",previous))
            out.append(_event("Event_Card_Changed",card))
        1077:
            for c in snap["m_card_set"]["m_cards"]:
                if int(c["m_card_inst_id"])!=card: continue
                var slots: Array=c["m_slots"]
                for i in range(slots.size()-1,-1,-1):
                    out.append(_event("Event_FabaoList_Changed",int(slots[i]["m_fabao"]["m_fabao_inst_id"])))
            out.append(_event("Event_Card_Changed",card))
    return out

func commit(document: Dictionary,expected_generation: int,expected_token: String) -> Dictionary:
    if _publishing: return _deny("EVENT_REENTRANT_COMMIT")
    var before: Dictionary=load_latest()
    if not before.get("ok",false): return before
    if int(before.get("generation",-1))!=expected_generation or str(before.get("token",""))!=expected_token: return _deny("STALE_JOURNAL_TOKEN")
    var receipt: Dictionary=super.commit(document,expected_generation,expected_token)
    if receipt.get("ok",false) and receipt.get("published",false) and int(receipt.get("generation",0))==expected_generation+1:
        var events: Array=_source_events(before,receipt)
        _publishing=true
        committed.emit(int(receipt["generation"]),str(receipt["token"]),events)
        _publishing=false
    return receipt
