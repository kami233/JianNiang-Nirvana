extends "res://scripts/original_brain/original_expedition_attribute_stage36.gd"
# A9W: local cloned selection state + ID-only table mutation projection.
# No actual UI, form recall, session, timer, or rewards.
var _draft_contract: Dictionary = {}
var _draft_sea: int = -1
var _draft_stale: bool = false
var _draft_ids: Array = []
var _draft_selected: Array = []
var _draft_cards: Dictionary = {}
var _draft_trace: Array = []
var _draft_origins: Dictionary = {}

func open_expedition_fixture(_r: RefCounted, _o: RefCounted, _m: int, _g: int, _a: Dictionary) -> bool:
    return false

func open_draft_fixture(record: RefCounted, owner: RefCounted, money: int, gold: int, activity: Dictionary) -> bool:
    if _active: return false
    var cfg: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A9W_EXPEDITION_DRAFT_SOURCE_CONTRACT.json"))
    if not (cfg is Dictionary) or cfg.get("stage")!="A9W" or cfg.get("source_sha",{}).size()!=103: return false
    if not super.open_expedition_fixture(record,owner,money,gold,activity): return false
    _draft_contract=cfg
    return true

func _draft_safe() -> bool:
    return _exp_safe() and not _draft_contract.is_empty() and _exp_known

func apply_decoded_expedition(code: int, raw: Dictionary, open_sea: Variant=null) -> bool:
    if _draft_contract.is_empty(): return false
    if not super.apply_decoded_expedition(code,raw,open_sea): return false
    _draft_origins.clear()
    for row in _exp_info["m_info"]:
        _draft_origins[int(row["m_sea_id"]) ]="SERVER_SNAPSHOT"
    # Source replaces the shared table, not local arrays. Retain them as evidence;
    # additional fixture safety requires close/reopen before any local mutation.
    if _draft_sea>=0: _draft_stale=true
    return true

func _draft_ready() -> bool:
    return _draft_safe() and _draft_sea>=0 and not _draft_stale

func original_draft_card_id(id: int) -> int:
    return id-id%1000+id%10

func _draft_matching() -> Array:
    var result: Array=[]
    for row in _exp_info.get("m_info",[]):
        if int(row["m_sea_id"])==_draft_sea: result.append(row)
    return result

func _draft_aligned() -> bool:
    if _draft_ids.size()!=_draft_selected.size(): return false
    for i in range(_draft_ids.size()):
        if int(_draft_selected[i]["m_card_inst_id"])!=int(_draft_ids[i]): return false
    return true

func draft_open(sea: int, instances: Array) -> bool:
    if not _draft_safe() or _draft_sea>=0 or sea not in [0,1,2,3]: return false
    var clones: Dictionary={}
    for raw in instances:
        if not _uint(raw) or int(raw)==0 or clones.has(int(raw)): return false
        var card: Dictionary=_owner.call("card_alias",int(raw))
        if card.is_empty(): return false
        clones[int(raw)]=card.duplicate(true)
    # Refuse ambiguous duplicate sea rows in this fixture before mutation.
    var matches: Array=[]
    for row in _exp_info["m_info"]:
        if int(row["m_sea_id"])==sea: matches.append(row)
    if matches.size()>1: return false
    if matches.size()==1:
        for card in matches[0]["m_target_cards"]:
            if not clones.has(int(card["m_inst_id"])): return false
    _draft_sea=sea
    _draft_cards=clones
    _draft_stale=false
    if matches.is_empty():
        _exp_info["m_info"].append({"m_sea_id":sea,"m_target_cards":[]})
        _draft_origins[sea]="LOCAL_EMPTY_ROW"
    else:
        for card in matches[0]["m_target_cards"]:
            _draft_ids.append(int(card["m_inst_id"]))
    # checkHaveSeaInfo restores IDs only, not m_selCards.
    _draft_trace.append(["checkHaveSeaInfo",sea,_draft_ids.duplicate()])
    _draft_refresh()
    return true

func _draft_refresh() -> void:
    for inst in _draft_cards:
        var c: Dictionary=_draft_cards[inst]
        var membership: Dictionary=source_membership(int(inst))
        var used: Variant=membership.get("using",null)
        c["m_ecpedition_state"]=used
        if typeof(used)!=TYPE_BOOL or used==true:
            c["m_enabled"]=false
            continue
        c["m_enabled"]=true
        for other in _draft_ids:
            if int(other)==int(inst):
                c["m_enabled"]=false
                c["m_ecpedition_state"]=100
                c["m_expedition_sel"]=true
                break
            var other_card: Dictionary=_draft_cards[int(other)]
            if original_draft_card_id(int(c["m_card_id"]))==original_draft_card_id(int(other_card["m_card_id"])):
                c["m_enabled"]=false
                c["m_ecpedition_state"]=100
                c["m_expedition_sel"]=false
                break
    _draft_trace.append(["updateSameNameIntent"])
    _draft_trace.append(["updateSelCardsIntent",_draft_selected.size()])

func draft_toggle(inst: int) -> String:
    if not _draft_ready() or not _draft_cards.has(inst) or not _draft_aligned(): return "BLOCKED"
    var c: Dictionary=_draft_cards[inst]
    var used: Variant=c.get("m_ecpedition_state",false)
    if typeof(used)==TYPE_INT and int(used) not in [100,101,102,103]:
        _draft_trace.append(["RecallConfirmIntent",inst,int(used)])
        return "RECALL_CONFIRM_INTENT"
    if bool(c.get("m_expedition_sel",false)):
        var i: int=_draft_ids.find(inst)
        if i<0: return "BLOCKED"
        _draft_ids.remove_at(i)
        _draft_selected.remove_at(i)
        c["m_expedition_sel"]=false
        c["m_enabled"]=true
        c["m_ecpedition_state"]=false
        _draft_refresh()
        return "REMOVED"
    if not bool(c.get("m_enabled",false)): return "DISABLED"
    if _draft_ids.size()>=5: return "FULL"
    for other in _draft_ids:
        if int(other)==inst: return "DUPLICATE"
        if original_draft_card_id(int(c["m_card_id"]))==original_draft_card_id(int(_draft_cards[int(other)]["m_card_id"])): return "SAME_NAME"
    _draft_ids.append(inst)
    _draft_selected.append(c)
    c["m_expedition_sel"]=true
    _draft_refresh()
    return "SELECTED"

func draft_add_projection(success_fixture: bool) -> bool:
    # Only a deliberately supplied success-callback fixture may reach AddSeaInfo.
    # Does not claim protocol authentication or confirmed departure.
    if not _draft_ready() or not success_fixture or not _draft_aligned() or _draft_ids.is_empty(): return false
    var matches: Array=_draft_matching()
    if matches.size()!=1: return false
    var rows: Array=[]
    for inst in _draft_ids: rows.append({"m_inst_id":inst})
    matches[0]["m_target_cards"]=rows
    _draft_origins[_draft_sea]="LOCAL_ID_ONLY_SUCCESS_PROJECTION"
    _draft_trace.append(["AddSeaInfo",_draft_sea,_draft_ids.duplicate()])
    return true

func draft_clear_projection() -> bool:
    if not _draft_ready(): return false
    var matches: Array=_draft_matching()
    if matches.size()!=1: return false
    matches[0]["m_target_cards"]=[]
    for i in range(_draft_ids.size()-1,-1,-1):
        _draft_ids.remove_at(i)
        if i<_draft_selected.size():
            var c: Dictionary=_draft_selected[i]
            c["m_expedition_sel"]=false
            c["m_enabled"]=true
            c["m_ecpedition_state"]=false
            _draft_selected.remove_at(i)
    _draft_origins[_draft_sea]="LOCAL_CLEARED_ROW"
    _draft_trace.append(["CleanSeaInfo",_draft_sea])
    _draft_refresh()
    return true

func draft_close() -> void:
    _draft_ids.clear()
    _draft_selected.clear()
    _draft_cards.clear()
    _draft_sea=-1
    _draft_stale=false
    _draft_trace.append(["OnDeactivateLocalOnly"])

func draft_snapshot() -> Dictionary:
    return {"ready":_draft_ready(),"sea":_draft_sea,"stale":_draft_stale,"ids":_draft_ids.duplicate(),"selected":_draft_selected.duplicate(true),"cards":_draft_cards.duplicate(true),"aligned":_draft_aligned(),"origins":_draft_origins.duplicate(),"trace":_draft_trace.duplicate(true),"shared":expedition_snapshot(),"real_departure":false,"real_recall":false,"master_blocked":14}

func close_fixture() -> void:
    draft_close()
    _draft_trace.clear()
    _draft_contract.clear()
    _draft_origins.clear()
    super.close_fixture()
