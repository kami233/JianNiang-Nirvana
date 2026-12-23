extends RefCounted
# Explicit private decoded-success projection. Legacy index transaction methods remain blocked.
const Index=preload("res://scripts/original_brain/original_card_fabao_form_live_index_stage29.gd")
const Catalog=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const Fill=preload("res://scripts/original_brain/original_full_catalog_fill_stage56.gd")
const LEASE="a10r_response_port"
var _index: RefCounted
var _owner: RefCounted
var _cat: RefCounted=Catalog.new()
var _fill: RefCounted=Fill.new()
var _seen: Dictionary={}
var _busy: bool=false
var _poisoned: bool=false
func _deny(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"master_blocked":14}
func attach(index: RefCounted) -> bool:
    if _index!=null or _poisoned or index==null or index.get_script()!=Index or not index.get("_full_readonly") or not index.call("_state_ok") or index.has_meta(LEASE): return false
    if index.get("_owner").has_meta(LEASE): return false
    _index=index
    _owner=index.get("_owner")
    index.set_meta(LEASE,get_instance_id())
    _owner.set_meta(LEASE,get_instance_id())
    return true
func _ready() -> bool:
    return not _busy and not _poisoned and _index!=null and _owner!=null and _index.get_meta(LEASE,0)==get_instance_id() and _owner.get_meta(LEASE,0)==get_instance_id() and is_same(_index.get("_owner"),_owner) and _index.call("_state_ok")
func close() -> bool:
    if _busy: return false
    if _index!=null and _index.get_meta(LEASE,0)==get_instance_id(): _index.remove_meta(LEASE)
    if _owner!=null and _owner.get_meta(LEASE,0)==get_instance_id(): _owner.remove_meta(LEASE)
    _index=null
    _owner=null
    _poisoned=true
    return true
func _int(v: Variant,minimum: int=0) -> bool:
    return typeof(v)==TYPE_INT and v>=minimum and v<=4294967295
func _slot(card: Dictionary,pos: int) -> Dictionary:
    for s in card.get("m_slots",[]):
        if s["m_slot_idx"]==pos: return s
    return {}
func _allowed(card: Dictionary,pos: int,fb: Dictionary) -> bool:
    var desc: Dictionary=_cat.call("config","CardDesc",int(card["m_card_id"]))
    var rule: Dictionary=desc.get("slotList",{}).get("$n:"+str(pos+1),{})
    return not rule.is_empty() and rule.get("type")==fb.get("element_type") and float(rule.get("level_req",INF))<=float(card["m_level"])
func _remove_slot(card: Dictionary,s: Dictionary) -> void:
    var slots: Array=card["m_slots"]
    for i in range(slots.size()):
        if is_same(slots[i],s):
            slots.remove_at(i)
            return
func _remove_bag(fb: Dictionary) -> void:
    var bag: Array=_owner.get("_bag")
    for i in range(bag.size()):
        if is_same(bag[i],fb):
            bag.remove_at(i)
            return
func _put_bag(fb: Dictionary) -> void:
    fb["m_host"]=-1
    var bag: Array=_owner.get("_bag")
    bag.append(fb)
func _put_slot(card: Dictionary,pos: int,fb: Dictionary) -> void:
    var slots: Array=card["m_slots"]
    slots.append({"m_slot_idx":pos,"m_fabao":fb})
func _emit(name: String,arg: int) -> bool:
    # One original event boundary at a time; no duplicate topology visible to callbacks.
    var result: Dictionary=_index.call("_commit_topology",[[name,arg]])
    if not result.get("ok",false):
        _poisoned=true
        return false
    return true
func _bag_event(fb: Dictionary) -> bool:
    return _emit("Event_FabaoList_Changed",int(fb["m_fabao_inst_id"]))
func _card_event(card: Dictionary) -> bool:
    return _emit("Event_Card_Changed",int(card["m_card_inst_id"]))
func _finish(ok: bool) -> Dictionary:
    _busy=false
    if not ok:
        _poisoned=true
        return {"ok":false,"reason":"PARTIAL_EVENT_FAILURE_NO_REPLAY","partial_write":true,"master_blocked":14}
    return {"ok":true,"revision":_index.call("revision"),"master_blocked":14}
func _begin(response_id: String) -> void:
    _busy=true
    _seen[response_id]=true
func _check(response_id: String) -> String:
    if not _ready(): return "PORT_NOT_READY"
    if response_id.is_empty() or _seen.has(response_id): return "RESPONSE_ID_INVALID_OR_REPLAY"
    return ""
func equip_success(response_id: String,card_id: int,pos: int,fb_id: int,from_card: bool,from_id: int) -> Dictionary:
    var err: String=_check(response_id)
    if not err.is_empty(): return _deny(err)
    if not _int(card_id,1) or not _int(fb_id,1) or pos<0 or pos>255: return _deny("BAD_PACKET")
    var card: Dictionary=_index.call("card_by_inst_id",card_id)
    var loc: Dictionary=_index.call("owner_of_fabao",fb_id)
    if card.is_empty() or loc.is_empty(): return _deny("MISSING_INSTANCE")
    var src: Dictionary={}
    var src_slot: Dictionary={}
    var fb: Dictionary={}
    if from_card:
        if loc.get("where")!="EQUIPPED" or loc.get("card")!=from_id: return _deny("SOURCE_OWNER_MISMATCH")
        src=_index.call("card_by_inst_id",from_id)
        src_slot=_slot(src,int(loc["slot"]))
        if src_slot.is_empty() or (from_id==card_id and int(loc["slot"])==pos): return _deny("SOURCE_SLOT_INVALID")
        fb=src_slot["m_fabao"]
    else:
        if loc.get("where")!="BAG": return _deny("SOURCE_OWNER_MISMATCH")
        fb=_owner.call("bag_alias",fb_id)
    if fb.is_empty() or not _allowed(card,pos,fb): return _deny("SLOT_LEVEL_OR_TYPE_BLOCKED")
    var old_slot: Dictionary=_slot(card,pos)
    var old: Dictionary=old_slot.get("m_fabao",{})
    if from_card and from_id==card_id and not old.is_empty() and not _allowed(src,int(loc["slot"]),old): return _deny("SWAP_SLOT_LEVEL_OR_TYPE_BLOCKED")
    _begin(response_id)
    if not old.is_empty():
        _remove_slot(card,old_slot)
        _put_bag(old)
        if not _bag_event(old): return _finish(false)
    if from_card:
        _remove_slot(src,src_slot)
        _put_slot(card,pos,fb)
        if from_id==card_id and not old.is_empty():
            _put_slot(card,int(loc["slot"]),old)
            _remove_bag(old)
            if not _bag_event(old): return _finish(false)
    else:
        _put_slot(card,pos,fb)
        _remove_bag(fb)
        if not _bag_event(fb): return _finish(false)
    return _finish(_card_event(card))
func unequip_success(response_id: String,card_id: int,pos: int,all_slots: bool=false) -> Dictionary:
    var err: String=_check(response_id)
    if not err.is_empty(): return _deny(err)
    var card: Dictionary=_index.call("card_by_inst_id",card_id)
    if card.is_empty(): return _deny("MISSING_CARD")
    var slots: Array=card["m_slots"]
    var chosen: Array=[]
    if all_slots:
        for i in range(slots.size()-1,-1,-1): chosen.append(slots[i])
    else:
        var s: Dictionary=_slot(card,pos)
        if s.is_empty(): return _deny("SLOT_EMPTY")
        chosen.append(s)
    _begin(response_id)
    for s in chosen:
        var fb: Dictionary=s["m_fabao"]
        _remove_slot(card,s)
        _put_bag(fb)
        if not _bag_event(fb): return _finish(false)
    return _finish(_card_event(card))
func level_success(response_id: String,fb_id: int,level: int) -> Dictionary:
    var err: String=_check(response_id)
    if not err.is_empty(): return _deny(err)
    if not _int(level,1): return _deny("LEVEL_INVALID")
    var loc: Dictionary=_index.call("owner_of_fabao",fb_id)
    if loc.is_empty(): return _deny("MISSING_FABAO")
    var fb: Dictionary=_index.call("fabao_by_inst_id",fb_id)
    if fb.is_empty() or not _fill.call("known","Fabaos",fb.get("m_fabao_id")): return _deny("CONFIG_MISSING")
    _begin(response_id)
    fb["m_level"]=level
    _fill.call("fill_fabao",fb)
    if loc["where"]=="EQUIPPED": return _finish(_emit("Event_Card_Changed",int(loc["card"])))
    return _finish(_bag_event(fb))
