extends "res://scripts/original_brain/original_generic_reward_asset_stage40.gd"
# A10A: adopt finalized staged instances into the existing A9N fixture owner.
# No source-event replay, no second index, no real Master/inventory binding.
var _a10_contract: Dictionary={}
var _a10_receipts: Array=[]

func open_asset_fixture(_r: RefCounted,_o: RefCounted,_m: int,_g: int,_a: Dictionary,_y: int,_i: Dictionary,_n: String,_e: int,_rp: int,_cc: int,_fc: int,_b: bool) -> bool:
    return false

func open_owner_handoff_fixture(record: RefCounted,owner: RefCounted,money: int,gold: int,activity: Dictionary,yzb: int,items: Dictionary,next_types: String,energy: int,reputation: int,card_cap: int,fabao_cap: int,book: bool) -> bool:
    if _active: return false
    var c: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A10A_REWARD_OWNER_HANDOFF_SOURCE_CONTRACT.json"))
    if not (c is Dictionary) or c.get("stage")!="A10A" or c.get("source_sha",{}).size()!=114 or int(c.get("master_blocked",0))!=14: return false
    if not super.open_asset_fixture(record,owner,money,gold,activity,yzb,items,next_types,energy,reputation,card_cap,fabao_cap,book): return false
    _a10_contract=c
    _a10_receipts.clear()
    return true

func _a10_safe() -> bool:
    return _z_safe() and not _a10_contract.is_empty() and _exp_known and _draft_sea<0 and _x_queue.is_empty() and not _x_departed and _y_batches.is_empty()

func _a10_plan() -> Dictionary:
    # Preflight all current owner IDs and both pending buckets before any append.
    if not _a10_safe(): return {"ok":false,"reason":"LIFECYCLE_BLOCKED"}
    var cards: Array=_owner.get("_cards")
    var bag: Array=_owner.get("_bag")
    var card_ids: Dictionary={}
    var fb_ids: Dictionary={}
    for card in cards:
        if not (card is Dictionary) or not _uint(card.get("m_card_inst_id")) or int(card["m_card_inst_id"])==0 or not (card.get("m_slots") is Array): return {"ok":false,"reason":"BAD_OWNER_CARD"}
        var cid: int=int(card["m_card_inst_id"])
        if card_ids.has(cid): return {"ok":false,"reason":"OWNER_CARD_COLLISION"}
        card_ids[cid]=true
        for slot in card["m_slots"]:
            if not (slot is Dictionary) or not (slot.get("m_fabao") is Dictionary): return {"ok":false,"reason":"BAD_OWNER_SLOT"}
            var fb: Dictionary=slot["m_fabao"]
            if not _uint(fb.get("m_fabao_inst_id")) or int(fb["m_fabao_inst_id"])==0: return {"ok":false,"reason":"BAD_OWNER_FABAO"}
            var fid: int=int(fb["m_fabao_inst_id"])
            if fb_ids.has(fid): return {"ok":false,"reason":"OWNER_FABAO_COLLISION"}
            fb_ids[fid]=true
    for fb in bag:
        if not (fb is Dictionary) or not _uint(fb.get("m_fabao_inst_id")) or int(fb["m_fabao_inst_id"])==0: return {"ok":false,"reason":"BAD_OWNER_BAG"}
        var fid: int=int(fb["m_fabao_inst_id"])
        if fb_ids.has(fid): return {"ok":false,"reason":"OWNER_FABAO_COLLISION"}
        fb_ids[fid]=true
    var ordered: Array=[]
    # Recover staging order from A9Z1's original list-event intent trace. This is
    # a handoff order, not re-dispatch of Lua AddCard/AddFabao at a later time.
    var seen_cards: Dictionary={}
    var seen_fabaos: Dictionary={}
    for entry in _z_trace:
        if not (entry is Array) or entry.size()<2: continue
        var kind: String=""
        if entry[0]=="Event_CardList_ChangedIntent": kind="cards"
        elif entry[0]=="Event_FabaoList_ChangedIntent": kind="fabaos"
        else: continue
        var inst: int=int(entry[1])
        if not _z_assets[kind].has(inst): continue
        var row: Dictionary=_z_assets[kind][inst]
        if kind=="cards":
            if seen_cards.has(inst) or card_ids.has(inst): return {"ok":false,"reason":"STAGED_CARD_COLLISION"}
            if not _a10_contract["cards"].has(str(row.get("m_card_id"))) or row.get("m_card_inst_id")!=inst or not (row.get("m_slots") is Array) or not row["m_slots"].is_empty() or not _uint(row.get("m_NowHp")) or int(row["m_NowHp"])==0: return {"ok":false,"reason":"INVALID_STAGED_CARD"}
            seen_cards[inst]=true
        else:
            if seen_fabaos.has(inst) or fb_ids.has(inst): return {"ok":false,"reason":"STAGED_FABAO_COLLISION"}
            if not _a10_contract["fabaos"].has(str(row.get("m_fabao_id"))) or row.get("m_fabao_inst_id")!=inst or row.get("m_host")!=-1: return {"ok":false,"reason":"INVALID_STAGED_FABAO"}
            seen_fabaos[inst]=true
        ordered.append([kind,inst,row])
    if seen_cards.size()!=_z_assets["cards"].size() or seen_fabaos.size()!=_z_assets["fabaos"].size(): return {"ok":false,"reason":"STAGING_TRACE_MISMATCH"}
    if ordered.is_empty(): return {"ok":false,"reason":"NOTHING_TO_HANDOFF"}
    return {"ok":true,"ordered":ordered}

func handoff_pending_assets() -> Dictionary:
    var plan: Dictionary=_a10_plan()
    if not plan.get("ok",false): return plan
    # No external callbacks or yield between preflight and commit. Append the
    # actual finalized Dictionary, then erase its staging reference; never clone.
    var cards: Array=_owner.get("_cards")
    var bag: Array=_owner.get("_bag")
    var moved: Array=[]
    for entry in plan["ordered"]:
        var kind: String=entry[0]
        var inst: int=entry[1]
        var row: Dictionary=entry[2]
        if kind=="cards": cards.append(row)
        else: bag.append(row)
        _z_assets[kind].erase(inst)
        moved.append([kind,inst])
    _a10_receipts.append(moved.duplicate(true))
    return {"ok":true,"moved":moved,"index_integration":"PENDING_A9O_SOURCE_CAPTURE","source_event_replay":false}

func handoff_snapshot() -> Dictionary:
    return {"active":_a10_safe(),"receipts":_a10_receipts.duplicate(true),"staged_cards":_z_assets.get("cards",{}).size(),"staged_fabaos":_z_assets.get("fabaos",{}).size(),"index_integration":"PENDING_A9O_SOURCE_CAPTURE","source_event_replay":false,"real_owner_handoff":false,"master_blocked":14}

func close_fixture() -> void:
    _a10_contract.clear()
    _a10_receipts.clear()
    super.close_fixture()
