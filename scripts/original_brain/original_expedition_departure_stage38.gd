extends "res://scripts/original_brain/original_expedition_draft_stage37.gd"
# A9X: decoded fixture transactions. No real network, callbacks or UI.
var _x_contract: Dictionary={}
var _x_queue: Array=[]
var _x_old: Dictionary={}
var _x_pending: Dictionary={}
var _x_seq: int=0
var _x_failed: bool=false
var _x_departed: bool=false
var _x_trace: Array=[]

func open_draft_fixture(_r: RefCounted,_o: RefCounted,_m: int,_g: int,_a: Dictionary) -> bool:
    return false

func open_departure_fixture(record: RefCounted,owner: RefCounted,money: int,gold: int,activity: Dictionary) -> bool:
    if _active: return false
    var cfg: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A9X_EXPEDITION_DEPARTURE_SOURCE_CONTRACT.json"))
    if not (cfg is Dictionary) or cfg.get("stage")!="A9X" or cfg.get("source_sha",{}).size()!=105: return false
    if not super.open_draft_fixture(record,owner,money,gold,activity): return false
    _x_contract=cfg
    return true

func _x_ready() -> bool:
    return _draft_ready() and not _x_contract.is_empty() and not _x_failed and not _x_departed and _x_pending.is_empty() and _x_queue.is_empty()

func draft_toggle(inst: int) -> String:
    if not _x_ready(): return "BLOCKED"
    return super.draft_toggle(inst)

func draft_add_projection(_success_fixture: bool) -> bool:
    return false # only correlated departure success may call parent

func draft_clear_projection() -> bool:
    if not _x_ready(): return false
    return super.draft_clear_projection()

func draft_open(sea: int,instances: Array) -> bool:
    if _x_failed or not _x_pending.is_empty() or not _x_queue.is_empty(): return false
    return super.draft_open(sea,instances)

func draft_close() -> void:
    if not _x_pending.is_empty() or not _x_queue.is_empty(): _x_failed=true
    _x_pending.clear()
    _x_queue.clear()
    _x_departed=false
    super.draft_close()

func apply_decoded_expedition(code: int,raw: Dictionary,open_sea: Variant=null) -> bool:
    if not super.apply_decoded_expedition(code,raw,open_sea): return false
    if not _x_pending.is_empty() or not _x_queue.is_empty():
        _x_pending.clear()
        _x_queue.clear()
        _x_failed=true # needs authoritative form reconciliation, not just sea snapshot
        _x_trace.append(["StaleResponseFence"])
    return true

func departure_packet(form_id: int) -> Dictionary:
    if _x_contract.is_empty() or not _draft_ready() or not _draft_aligned() or _draft_ids.is_empty() or _draft_ids.size()>5 or form_id not in [0,1]: return {}
    var positions: Array=_x_contract["positions"][str(form_id)]
    var slots: Array=[]
    var types: String=""
    for i in range(_draft_ids.size()):
        var card: Dictionary=_draft_selected[i]
        var profession: int=int(_x_contract["professions"].get(str(card["m_card_id"]),0))
        if profession<1 or profession>9: return {}
        # Owner FillInfo does not yet load c_profession; use verified source shard.
        if card.has("c_profession") and int(card["c_profession"])!=profession: return {}
        types+=str(profession)
        slots.append({"m_pos":int(positions[i]),"m_card_inst_id":int(_draft_ids[i])})
    types+="0".repeat(5-slots.size())
    return {"m_sea_id":_draft_sea,"m_form":{"m_form_idx":form_id,"m_slots":slots},"m_cardtype":types}

func _x_start(kind: String,packet: Dictionary) -> Dictionary:
    _x_seq+=1
    var codes: Dictionary=_x_contract["codes"][kind]
    _x_pending={"token":_x_seq,"kind":kind,"code":int(codes["m_codeSend"]),"dest":int(codes["m_dest"]),"packet":packet.duplicate(true)}
    _x_trace.append(["StartSessionIntent",kind,_x_seq,packet.duplicate(true)])
    return _x_pending.duplicate(true)

func departure_begin(form_id: int) -> Dictionary:
    if not _x_ready(): return {}
    for inst in _draft_ids:
        var member: Dictionary=source_membership(int(inst))
        if not member.get("ok",false) or typeof(member["using"])!=TYPE_BOOL or member["using"]!=false: return {}
    var packet: Dictionary=departure_packet(form_id)
    if packet.is_empty(): return {}
    return _x_start("departure",packet)

func departure_reply(token: int,code: int) -> bool:
    if not _draft_ready() or _x_pending.get("kind")!="departure" or int(_x_pending.get("token",-1))!=token: return false
    if code not in [9003408,2]: return false
    if code==9003408:
        var packet: Dictionary=_x_pending["packet"]
        if departure_packet(int(packet["m_form"]["m_form_idx"]))!=packet: return false
        if not super.draft_add_projection(true): return false
        _x_departed=true
        _x_trace.append(["AddSeaInfo"])
        _x_trace.append(["StartTimerIntent"]) # no argument in original success handler
        _x_trace.append(["closeSelPanelIntent"])
    else:
        _x_trace.append(["DepartureFailure"])
    _x_trace.append(["RemoveSessionIntent","departure"])
    _x_pending.clear()
    return true

# Source changeEvolveForm uses a dense wire list from sparse 1-based local slots.
func recall_slots(idx: int,local_slots: Dictionary,guide_step: int) -> Array:
    var slots: Array=[]
    for i in range(1,7):
        if local_slots.has(i): slots.append({"m_pos":i-1,"m_card_inst_id":int(local_slots[i])})
    if idx%2==0:
        var pos: Array=[]
        for slot in slots: pos.append(slot["m_pos"])
        if 1 in pos and slots.size()>=2:
            # Original loops over every absent dense index, with unchanged tabPos.
            for i in range(slots.size(),6):
                for j in range(6):
                    if j>=pos.size() or pos[j]!=j:
                        slots[1]["m_pos"]=j
                        break
    elif slots.size()>=5 and slots[4]["m_pos"]==4:
        slots[4]["m_pos"]=5
    if guide_step==7:
        for slot in slots:
            if slot["m_pos"]==3: slot["m_pos"]=4
    return slots

func _x_write_form(idx: int,slots: Dictionary) -> void:
    # Owner was explicitly opened as a quarantined fixture. Only existing rows
    # are mutated; preserve dictionary identity for inherited membership queries.
    var target: Dictionary=_owner.call("runtime_form",idx+1)
    target.clear()
    target.merge(slots,true)

func recall_begin(inst: int,guide_step: int) -> Dictionary:
    if not _x_ready() or not _draft_aligned() or not _draft_cards.has(inst): return {}
    if int(_draft_ids.size())>0 and inst in _draft_ids: return {}
    var member: Dictionary=source_membership(inst)
    if typeof(member.get("normal_form"))!=TYPE_INT or typeof(member.get("expedition"))!=TYPE_BOOL or member.get("expedition")!=false: return {}
    var planned: Array=[]
    var before: Dictionary={}
    for idx in range(16):
        var original: Dictionary=_owner.call("runtime_form",idx+1)
        var next: Dictionary=original.duplicate(true)
        var found: bool=false
        for p in range(1,7):
            if int(next.get(p,-1))==inst:
                next.erase(p)
                found=true
        if found:
            before[idx]=original.duplicate(true)
            planned.append({"idx":idx,"local":next,"wire":recall_slots(idx,next,guide_step)})
    if planned.is_empty(): return {}
    _x_old=before
    _x_queue=planned
    # Original optimistic changes happen before the first send. Event intent only.
    for row in _x_queue:
        _x_write_form(int(row["idx"]),row["local"])
        _x_trace.append(["SetFormSlots",row["idx"],"Event_Form_ChangedIntent"])
    var first: Dictionary=_x_send_recall()
    var card: Dictionary=_draft_cards[inst]
    card["m_expedition_sel"]=false
    card["m_enabled"]=true
    card["m_ecpedition_state"]=false
    _draft_refresh()
    return first

func _x_send_recall() -> Dictionary:
    var row: Dictionary=_x_queue[0]
    return _x_start("recall",{"m_form":{"m_form_idx":row["idx"],"m_slots":row["wire"]}})

func recall_reply(token: int,code: int) -> bool:
    if not _draft_ready() or _x_pending.get("kind")!="recall" or int(_x_pending.get("token",-1))!=token or _x_queue.is_empty() or code not in [1,2]: return false
    var row: Dictionary=_x_queue[0]
    var idx: int=int(row["idx"])
    _x_trace.append(["RemoveSessionIntent","recall"])
    _x_pending.clear()
    if code==2:
        _x_write_form(idx,_x_old[idx])
        _x_trace.append(["RecoverForm",idx,"Event_Form_ChangedIntent"])
        _x_failed=true
        # Source leaves remaining optimistic rows and does not advance callback.
        return true
    var confirmed: Dictionary={}
    for slot in row["wire"]: confirmed[int(slot["m_pos"])+1]=int(slot["m_card_inst_id"])
    _x_write_form(idx,confirmed)
    _x_trace.append(["SetFormSlotsFromServer",idx,"Event_Form_ChangedIntent"])
    _x_trace.append(["OnFormSYS",idx])
    _x_queue.pop_front()
    if not _x_queue.is_empty(): _x_send_recall()
    else: _x_old.clear()
    return true

func departure_snapshot() -> Dictionary:
    return {"draft":draft_snapshot(),"pending":_x_pending.duplicate(true),"queue":_x_queue.duplicate(true),"failed":_x_failed,"success_projection":_x_departed,"trace":_x_trace.duplicate(true),"master_blocked":14,"real_network":false,"real_departure":false,"real_recall":false}

func close_fixture() -> void:
    _x_pending.clear()
    _x_queue.clear()
    _x_old.clear()
    _x_contract.clear()
    _x_trace.clear()
    _x_failed=false
    super.close_fixture()
