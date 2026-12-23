extends RefCounted
# Private synthetic session. No global model binding or actual UI/event cutover.
const Store=preload("res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd")
const Graph=preload("res://scripts/original_brain/original_canonical_reference_graph_stage89b.gd")
const Bus=preload("res://scripts/original_brain/original_event_dispatcher.gd")
const Record=preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const SOURCE="SOURCE_EQUIPMENT_CALLBACKS"
const SHARED="SHARED_RESOURCE_DELTA"
const ROUTES={"Event_Money_Changed":"GBaseInfo","Event_Gold_Changed":"GBaseInfo","Event_ItemList_Changed":"GItem","Event_GainUseItem_Changed":"GItem","Event_ItemShouShenLing_Changed":"GItem","Event_ChipList_Changed":"GChip","Event_CardList_Changed":"GCard","Event_Card_Changed":"GCard","Event_FabaoList_Changed":"GFabao"}
var _store: RefCounted
var _record: RefCounted
var _view: Dictionary={}
var _graph: Dictionary={}
var _buses: Dictionary={}
var _leases: Dictionary={}
var _serial: int=0
var _busy: bool=false
var _trace: Array=[]
var _fault: bool=false

func _active() -> bool:
    return _store!=null and _record!=null and not bool(_record.call("is_packet_bound")) and not _fault

func open_session(path: String) -> bool:
    if _store!=null or _busy: return false
    var candidate: RefCounted=Store.new()
    if not candidate.call("attach",path) or not candidate.call("acquire"): return false
    var loaded: Dictionary=candidate.call("load_latest")
    if not loaded.get("ok",false) or int(loaded.get("generation",0))<1:
        candidate.call("release")
        return false
    var state: Dictionary=loaded["state"]
    var graph: Dictionary=Graph.new().call("build_subset",state["cards"],state["bag"],state["forms"])
    if not graph.get("ok",false):
        candidate.call("release")
        return false
    _record=Record.new()
    _store=candidate
    _view=loaded.duplicate(true)
    _graph=graph
    _fault=false
    _trace.clear()
    return true

func snapshot() -> Dictionary:
    return _view.duplicate(true) if _active() else {}

func gear(iid: int) -> Dictionary:
    return (_graph.get("gear",{}).get(str(iid),{}) as Dictionary).duplicate(true) if _active() else {}

func card(iid: int) -> Dictionary:
    return (_graph.get("cards",{}).get(str(iid),{}) as Dictionary).duplicate(true) if _active() else {}

func form(idx: int) -> Dictionary:
    return (_graph.get("forms",{}).get(str(idx),{}) as Dictionary).duplicate(true) if _active() else {}

func _key(domain: String,owner: String) -> String:
    return domain+"/"+owner

func _allowed(domain: String,owner: String,event: String) -> bool:
    if not [SOURCE,SHARED].has(domain) or not ROUTES.has(event) or ROUTES.get(event,"")!=owner: return false
    return domain!=SHARED or ["GBaseInfo","GItem","GChip"].has(owner)

func subscribe(consumer: String,domain: String,owner: String,event: String,callback: Callable,priority: int=0) -> int:
    if not _active() or _busy or consumer.is_empty() or not callback.is_valid() or not _allowed(domain,owner,event): return -1
    for lease in _leases.values():
        if lease["consumer"]==consumer and lease["domain"]==domain and lease["owner"]==owner and lease["event"]==event: return -1
    var key: String=_key(domain,owner)
    if not _buses.has(key): _buses[key]=Bus.new()
    var bus: RefCounted=_buses[key]
    var token: int=int(bus.call("add_listener",event,callback,priority))
    if token<=0: return -1
    _serial+=1
    _leases[_serial]={"consumer":consumer,"domain":domain,"owner":owner,"event":event,"bus":key,"token":token}
    return _serial

func unsubscribe(consumer: String,handle: int) -> bool:
    if not _leases.has(handle) or _leases[handle]["consumer"]!=consumer: return false
    var lease: Dictionary=_leases[handle]
    _buses[lease["bus"]].call("remove_listener",lease["event"],lease["token"])
    _leases.erase(handle)
    return true

func close_session() -> bool:
    if _busy or _store==null: return false
    if not _store.call("release"): return false
    for handle in _leases.keys():
        unsubscribe(str(_leases[handle]["consumer"]),int(handle))
    _buses.clear()
    _store=null
    _record=null
    _view.clear()
    _graph.clear()
    _trace.clear()
    _fault=false
    return true

func _denied(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"published":false,"master_blocked":14}

func _event_rows(intents: Array) -> Dictionary:
    var rows: Array=[]
    for raw in intents:
        var domain: String=SHARED
        var entries: Array=[]
        if raw is String:
            entries=[raw]
        elif raw is Dictionary and raw.get("events") is Array:
            domain=str(raw.get("kind",""))
            entries=raw["events"]
        else: return {"ok":false}
        for item in entries:
            var event: String=""
            var arg: Variant=null
            if domain==SOURCE and item is Dictionary and item.has("arg"):
                event=str(item.get("event",""))
                arg=item["arg"]
            elif domain==SHARED and item is String: event=item
            else: return {"ok":false}
            var owner: String=str(ROUTES.get(event,""))
            if not _allowed(domain,owner,event): return {"ok":false}
            rows.append({"domain":domain,"owner":owner,"event":event,"arg":arg})
    return {"ok":true,"rows":rows}

func submit(tx: String,ops: Array,generation: int,token: String) -> Dictionary:
    if not _active() or _busy: return _denied("SESSION_INACTIVE_OR_REENTRANT")
    _busy=true
    # Store remains the sole publisher. No event is dispatched before durable readback.
    var r: Dictionary=_store.call("commit",tx,ops,generation,token)
    if not r.get("ok",false):
        # Fail closed if disk advanced despite a failed response.
        var latest: Dictionary=_store.call("load_latest")
        if not latest.get("ok",false) or latest.get("token")!=_view.get("token"): _fault=true
        _busy=false
        return r
    if not r.get("published",false):
        if r.get("token")!=_view.get("token"): _fault=true
        _busy=false
        return r
    var state: Dictionary=r["state"]
    var graph: Dictionary=Graph.new().call("build_subset",state["cards"],state["bag"],state["forms"])
    var events: Dictionary=_event_rows(r["event_intents"])
    if not graph.get("ok",false) or not events.get("ok",false) or int(r["generation"])!=int(_view["generation"])+1:
        _fault=true
        _busy=false
        return {"ok":false,"published":true,"reason":"COMMITTED_REOPEN_REQUIRED","master_blocked":14}
    _view=r.duplicate(true)
    _graph=graph
    for row in events["rows"]:
        _trace.append(row.duplicate(true))
        var key: String=_key(row["domain"],row["owner"])
        if _buses.has(key):
            if not _buses[key].call("dispatch_event",row["event"],row["arg"]):
                _fault=true
                _busy=false
                return {"ok":false,"published":true,"reason":"COMMITTED_DISPATCH_FAILED","master_blocked":14}
    _busy=false
    return r

func report() -> Dictionary:
    return {"active":_active(),"leases":_leases.size(),"trace":_trace.duplicate(true),"packet_bound":_record!=null and bool(_record.call("is_packet_bound")),"master_blocked":14,"real_player_bound":false,"real_event_publication":false,"real_ui_owner_switched":false}
