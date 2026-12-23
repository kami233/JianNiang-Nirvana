extends RefCounted
# One test ledger writer; Master instances are replaceable private projections.
const Store = preload("res://scripts/original_brain/original_persistent_player_store_stage90cb.gd")
const Bridge = preload("res://scripts/original_brain/original_full_catalog_master_bridge_stage90ca.gd")
var _store: RefCounted
var _master: RefCounted
var _head: Dictionary={}
var _fault: bool=false
var _busy: bool=false
var _serial: int=0
func _enabled() -> bool:
    return OS.get_environment("JN_O10CB_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O10A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O10B_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O10C_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O10CA_EXPLICIT_TEST")=="1"
func _ack(bridge: RefCounted, p: Dictionary, code: int, body: Variant) -> bool:
    return not p.is_empty() and bridge.call("accept_response",p["session"],p["ticket"],p["request"],p["dest"],code,body)
func _project(store: RefCounted, state: Dictionary) -> RefCounted:
    var packet: Dictionary=store.call("packet_from_state",state)
    if packet.is_empty(): return null
    _serial+=1
    var b: RefCounted=Bridge.new()
    var login: Dictionary={"m_login_ok":{"m_login_str":"SYNTHETIC_ONLY","m_ip":"TEST_ONLY_NO_NETWORK","m_port":1,"m_extra_datas":[]}}
    if b.call("begin_assembly_test","O10A_TEST_CB_"+str(_serial),packet["m_MyId"]) and _ack(b,b.call("issue_request"),9000001,login) and _ack(b,b.call("issue_request"),9001001,{"m_need_create_player":false}) and _ack(b,b.call("issue_request"),1,null) and _ack(b,b.call("issue_request"),9002001,packet) and b.call("assemble_once"):
        return b
    b.call("close_assembly")
    return null
func _bind(path: String, player_id: int, initial: Dictionary, creating: bool) -> bool:
    if not _enabled() or _store!=null or _busy or player_id<=0: return false
    var s: RefCounted=Store.new()
    if not s.call("attach",path) or not s.call("acquire"): return false
    var h: Dictionary=s.call("load_latest")
    if not h.get("ok",false) or (h["generation"]==0)!=creating:
        s.call("release")
        return false
    var state: Dictionary=s.call("state_from_packet",initial,player_id) if creating else h["state"]
    if state.is_empty() or int(state["packet_context"]["m_MyId"])!=player_id:
        s.call("release")
        return false
    var b: RefCounted=_project(s,state)
    if b==null:
        s.call("release")
        return false
    if creating:
        h=s.call("genesis",state)
        if not h.get("ok",false) or not h.get("published",false):
            b.call("close_assembly")
            s.call("release")
            return false
    _store=s
    _master=b
    _head=h.duplicate(true)
    _fault=false
    return true
func create_test_account(path: String, player_id: int, packet: Dictionary) -> bool:
    return _bind(path,player_id,packet,true)
func open_test_account(path: String, player_id: int) -> bool:
    return _bind(path,player_id,{},false)
func account_view() -> Dictionary:
    if not _enabled() or _fault or _busy or _master==null or not _store.call("_owns"): return {}
    return {"generation":_head["generation"],"token":_head["token"],"state":_head["state"],"master":_master.call("full_catalog_view"),"real_player_bound":false,"master_blocked":14}.duplicate(true)
func submit_test(tx: String, ops: Array, generation: int, token: String) -> Dictionary:
    if account_view().is_empty(): return {"ok":false,"reason":"CB_NOT_ACTIVE"}
    _busy=true
    var latest: Dictionary=_store.call("load_latest")
    if not latest.get("ok",false) or latest["token"]!=_head["token"]:
        _fault=true
        _busy=false
        return {"ok":false,"reason":"CB_DISK_HEAD_CHANGED"}
    if latest["transactions"].has(tx):
        var dup: Dictionary=_store.call("commit",tx,ops,generation,token)
        _busy=false
        return dup
    if generation!=int(_head["generation"]) or token!=_head["token"]:
        _busy=false
        return {"ok":false,"reason":"CB_STALE_HEAD"}
    var preview: Dictionary=_store.call("_derive",latest["state"],ops)
    if not preview.get("ok",false):
        _busy=false
        return preview
    # All candidate startup events are private. No external events or real writes before commit.
    var candidate: RefCounted=_project(_store,preview["state"])
    if candidate==null:
        _busy=false
        return {"ok":false,"reason":"CB_MASTER_PREFLIGHT"}
    var result: Dictionary=_store.call("commit",tx,ops,generation,token)
    if not result.get("ok",false) or not result.get("published",false) or not _store.call("_same",result["state"],preview["state"]):
        candidate.call("close_assembly")
        latest=_store.call("load_latest")
        if not latest.get("ok",false) or latest["token"]!=_head["token"]: _fault=true
        _busy=false
        return {"ok":false,"reason":"CB_COMMIT_RECHECK"}
    var released: bool=_master.call("close_assembly")
    _master=candidate
    _head=result.duplicate(true)
    _fault=not released
    _busy=false
    return result if released else {"ok":false,"published":true,"reason":"CB_REOPEN_REQUIRED"}
func close_account() -> bool:
    if _busy or _store==null: return false
    var released: bool=_master==null or _master.call("close_assembly")
    var lease: bool=_store.call("release")
    _master=null
    _store=null
    _head={}
    _fault=not (released and lease)
    return released and lease
