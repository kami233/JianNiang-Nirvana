extends "res://scripts/original_brain/original_guide_signin_store_stage91a2.gd"
# Source-proven fixture subset. No invented ID allocator, no book writer.
const GEAR={221111001:{"element":"jp","power":80,"grow":4,"props":[151,31,51]},237300001:{"element":"tb","power":0,"grow":0,"props":[600,0,0]}}
const RECIPE=1221111001
func attach(path: String) -> bool:
    return OS.get_environment("JN_O11A3_EXPLICIT_TEST")=="1" and _absolute(path).get_base_dir().get_file()=="A3_LEDGER" and super.attach(path)
func _gear_exists(state: Dictionary,iid: int) -> bool:
    for gear in state["bag"]:
        if int(gear["m_fabao_inst_id"])==iid: return true
    for card in state["cards"]:
        for slot in card["m_slots"]:
            if int(slot["m_fabao"]["m_fabao_inst_id"])==iid: return true
    return false
func acquisition_plan(state: Dictionary,row: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O11A3_EXPLICIT_TEST")!="1" or not valid_state(state): return deny("A3_SCOPE_OR_STATE")
    if not _shape(row,["m_type","m_item_id","m_item_inst_id","m_level"]) or not _integer(row.get("m_type"),0,3) or not _integer(row.get("m_item_id"),1,4294967295) or not _integer(row.get("m_item_inst_id"),0,4294967295) or not _integer(row.get("m_level"),0,255): return deny("A3_ROW")
    var typ: int=int(row["m_type"])
    var cfg: int=int(row["m_item_id"])
    var iid: int=int(row["m_item_inst_id"])
    var lv: int=int(row["m_level"])
    if typ==0:
        if cfg!=156502004 or iid==0 or lv<1 or lv>60: return deny("A3_CARD_FIXTURE_SCOPE")
        for card in state["cards"]:
            if int(card["m_card_inst_id"])==iid: return deny("A3_CARD_DUPLICATE_INSTANCE")
        # New card is not in a form, slots empty: no active relation/compose.
        # Ninghai has only break +.13, NOT hp_max+.
        var book: Dictionary=Shared.new().call("acquisition_book_intent","card",cfg,state["packet_context"]["m_first_card_id"])
        return {"ok":true,"commit_allowed":false,"reason":"A3_CARD_PACKET_DEFAULTS_AND_BOOK_UNRESOLVED","source_warning":state["cards"].size()>=int(state["capacity"]["m_num_card_slots"]),"source_would_insert":true,"book":book,"source_fields":{"m_card_id":cfg,"m_card_inst_id":iid,"m_level":lv,"m_exp":0,"m_slots":[],"m_nowHp":0,"m_nowDamagedState":0,"hp":570+lv*27,"att":288+lv*13,"def":142+lv*8,"m_NowHp":570+lv*27},"event_intents":["Event_CardList_Changed"],"source_event_before_hp_assignment":true,"published":false}
    if typ==1:
        if not GEAR.has(cfg) or iid==0 or lv<1: return deny("A3_GEAR_FIXTURE_SCOPE")
        if _gear_exists(state,iid): return deny("A3_GEAR_DUPLICATE_INSTANCE")
        var d: Dictionary=GEAR[cfg]
        var book: Dictionary=Shared.new().call("acquisition_book_intent","fabao",cfg,state["packet_context"]["m_first_card_id"])
        if not book.get("ok",false): return book
        var special: bool=d["element"] in ["xb","yb","tb"]
        # This stage supports only the exact lv1 special fixture or lv1 ordinary preview.
        if lv!=1: return deny("A3_GEAR_LEVEL_SCOPE")
        var packet: Dictionary={"m_fabao_id":cfg,"m_fabao_inst_id":iid,"m_level":lv,"m_enchant_exp":0,"m_enchant_level":1 if special else 0,"m_enchant_prop_id1":d["props"][0],"m_enchant_prop_id2":d["props"][1],"m_enchant_prop_id3":d["props"][2]}
        var full: bool=state["bag"].size()>=int(state["capacity"]["m_num_fabao_slots"])
        return {"ok":true,"commit_allowed":not book.get("mapped",true) and not full,"reason":"A3_LOCAL_CAPACITY" if full else ("A3_BOOK_FREE_STATE" if book.get("mapped",true) else "A3_NO_BOOK_MATCH"),"source_warning":full,"source_would_insert":true,"book":book,"packet":packet,"source_runtime":{"m_host":-1,"m_exp":0,"m_quality_level":0,"power":int(d["power"])+lv*int(d["grow"])},"event_intents":["Event_FabaoList_Changed"],"event_instance":iid,"published":false}
    if typ==3:
        # SCRecipe.AddRecipe dereferences Fabaos[target] before duplicate check.
        if cfg!=RECIPE: return deny("A3_RECIPE_TARGET_OR_FIXTURE_UNCLOSED")
        var exists: bool=false
        for rid in state["packet_context"]["m_recipe_set"]["m_recipe_ids"]:
            if int(rid)==cfg: exists=true; break
        return {"ok":true,"commit_allowed":true,"recipe_id":cfg,"target_id":221111001,"already_owned":exists,"source_message_before_duplicate":true,"event_intents":[] if exists else ["Event_RecipeList_Changed"],"published":false}
    return deny("A3_USE_EXISTING_RESOURCE_OWNER")
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    # Keep every A2 historical operation and all resource-only requests unchanged.
    if not _a2(ops) or not ops[0].get("wire") is Dictionary: return super._derive(state,ops)
    var wire: Dictionary=ops[0]["wire"]
    if wire.get("request")!=1383 or wire.get("response")!=9002013 or not wire.get("body") is Dictionary or not wire["body"].get("m_gain_items") is Array: return super._derive(state,ops)
    var rows: Array=wire["body"]["m_gain_items"]
    var has_acquisition: bool=false
    for r in rows:
        if r is Dictionary and r.get("m_type")!=2: has_acquisition=true
    if not has_acquisition: return super._derive(state,ops)
    if rows.size()>128 or not _shape(wire["body"],["m_gain_items"]): return deny("A3_GAIN_SHAPE")
    var base_ops: Array=ops.duplicate(true)
    base_ops[0]["wire"]["body"]["m_gain_items"]=[]
    var base: Dictionary=super._derive(state,base_ops)
    if not base.get("ok",false): return base
    var next: Dictionary=base["state"]
    var events: Array=[]
    for row in rows:
        if not row is Dictionary: return deny("A3_GAIN_ROW")
        if row.get("m_type")==2:
            var part: Array=base_ops.duplicate(true)
            part[0]["wire"]["body"]["m_gain_items"]=[row]
            var result: Dictionary=super._derive(next,part)
            if not result.get("ok",false): return result
            next=result["state"]
            events.append_array(result["event_intents"])
        else:
            var plan: Dictionary=acquisition_plan(next,row)
            if not plan.get("ok",false) or not plan.get("commit_allowed",false): return deny(str(plan.get("reason","A3_ACQUISITION_BLOCKED")))
            if row["m_type"]==1: next["bag"].append(plan["packet"])
            elif row["m_type"]==3 and not plan["already_owned"]: next["packet_context"]["m_recipe_set"]["m_recipe_ids"].append(plan["recipe_id"])
            events.append_array(plan["event_intents"])
    if not valid_state(next): return deny("A3_POST_STATE")
    return {"ok":true,"state":next,"event_intents":events,"published":false}
