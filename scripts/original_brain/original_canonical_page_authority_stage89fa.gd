extends RefCounted
# Cooperative, isolated page lifetime adapter. Never binds real UI or global Master.
const Session=preload("res://scripts/original_brain/original_canonical_model_event_session_stage89f.gd")
var _session: RefCounted
var _pages: Dictionary={}
var _serial: int=0
var _writer: int=0
var _busy: bool=false

func open_session(path: String) -> bool:
    if _session!=null or _busy: return false
    var s: RefCounted=Session.new()
    if not s.call("open_session",path): return false
    _session=s
    return true

func _valid(page: Node,handle: int) -> bool:
    if _session==null or not is_instance_valid(page) or not _pages.has(handle): return false
    var row: Dictionary=_pages[handle]
    return row["node"].get_ref()==page and page.is_inside_tree() and not page.is_queued_for_deletion()

func attach_page(page: Node,writable: bool=false) -> int:
    if _session==null or _busy or not is_instance_valid(page) or not page.is_inside_tree() or page.is_queued_for_deletion(): return -1
    if writable and _writer!=0: return -1
    for row in _pages.values():
        if row["node"].get_ref()==page: return -1
    _serial+=1
    var handle: int=_serial
    var cb: Callable=Callable(self,"_on_exit").bind(handle)
    if page.tree_exiting.connect(cb,Object.CONNECT_ONE_SHOT)!=OK: return -1
    _pages[handle]={"node":weakref(page),"exit":cb,"leases":[]}
    if writable: _writer=handle
    return handle

func _consumer(handle: int) -> String:
    return "O9FA_PAGE_"+str(handle)

func subscribe(page: Node,handle: int,domain: String,owner: String,event: String,cb: Callable,priority: int=0) -> int:
    if _busy or not _valid(page,handle) or not cb.is_valid() or cb.get_object()!=page: return -1
    var lease: int=int(_session.call("subscribe",_consumer(handle),domain,owner,event,cb,priority))
    if lease>0: _pages[handle]["leases"].append(lease)
    return lease

func unsubscribe(page: Node,handle: int,lease: int) -> bool:
    if not _valid(page,handle) or not _pages[handle]["leases"].has(lease): return false
    if not _session.call("unsubscribe",_consumer(handle),lease): return false
    _pages[handle]["leases"].erase(lease)
    return true

func _drop(handle: int,exiting: bool) -> void:
    if not _pages.has(handle): return
    var row: Dictionary=_pages[handle]
    var page: Node=row["node"].get_ref()
    for lease in row["leases"]:
        _session.call("unsubscribe",_consumer(handle),int(lease))
    if not exiting and is_instance_valid(page) and page.tree_exiting.is_connected(row["exit"]):
        page.tree_exiting.disconnect(row["exit"])
    _pages.erase(handle)
    if _writer==handle: _writer=0

func _on_exit(handle: int) -> void:
    _drop(handle,true)

func detach_page(page: Node,handle: int) -> bool:
    if not _valid(page,handle): return false
    _drop(handle,false)
    return true

func snapshot(page: Node,handle: int) -> Dictionary:
    if not _valid(page,handle): return {}
    return _session.call("snapshot")

func submit(page: Node,handle: int,tx: String,ops: Array,generation: int,token: String) -> Dictionary:
    if _busy or not _valid(page,handle) or _writer!=handle:
        return {"ok":false,"published":false,"reason":"PAGE_WRITE_AUTHORITY_DENIED","master_blocked":14}
    _busy=true
    var r: Dictionary=_session.call("submit",tx,ops,generation,token)
    _busy=false
    return r

func close_session() -> bool:
    if _busy or _session==null: return false
    # F owns the actual leases and disk lock. Release only on successful close.
    if not _session.call("close_session"): return false
    for handle in _pages.keys(): _drop(int(handle),false)
    _session=null
    return true

func report() -> Dictionary:
    var r: Dictionary=_session.call("report") if _session!=null else {"active":false,"leases":0,"trace":[],"packet_bound":false,"master_blocked":14,"real_player_bound":false,"real_event_publication":false,"real_ui_owner_switched":false}
    r["pages"]=_pages.size()
    r["writer"]=_writer
    return r
