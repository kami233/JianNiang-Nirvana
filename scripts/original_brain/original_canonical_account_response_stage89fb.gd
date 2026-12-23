extends RefCounted
# Synthetic account-owned response routing. No network or actual page attachment.
const Pages=preload("res://scripts/original_brain/original_canonical_page_authority_stage89fa.gd")
const Store=preload("res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd")
# Only the two request families covered by the four certified lifecycle witnesses.
const FIELDS={1058:["m_from_card","m_card_inst_id","m_fabao_inst_id","m_IsAuto"],1059:["m_recipe_id","m_card_inst_id","m_fabao_inst_id","m_equipFabao_SlotIdx","m_fabao_to_card_inst_id"]}
const SUCCESS={1058:[9002005],1059:[9002006,9002021]}
var _pages: RefCounted
var _account: Node
var _handle: int=-1
var _pending: Dictionary={}
var _issued: Dictionary={}
var _busy: bool=false
var _fault: bool=false

func _denied(reason: String) -> Dictionary:
    return {"ok":false,"published":false,"reason":reason,"master_blocked":14}

func open_session(host: Node,path: String) -> bool:
    if _pages!=null or _busy or not is_instance_valid(host) or not host.is_inside_tree() or host.is_queued_for_deletion(): return false
    var a: RefCounted=Pages.new()
    if not a.call("open_session",path): return false
    var account: Node=Node.new()
    account.name="O9FB_TestAccountOwner"
    host.add_child(account)
    var h: int=int(a.call("attach_page",account,true))
    if h<=0:
        account.free()
        a.call("close_session")
        return false
    _pages=a
    _account=account
    _handle=h
    _pending.clear()
    _issued.clear()
    _fault=false
    return true

func _active() -> bool:
    return _pages!=null and not _fault and is_instance_valid(_account) and _account.is_inside_tree() and not _account.is_queued_for_deletion() and not _pages.call("snapshot",_account,_handle).is_empty()

func attach_view(page: Node) -> int:
    if not _active() or _busy or page==_account: return -1
    return int(_pages.call("attach_page",page,false))

func snapshot(page: Node,handle: int) -> Dictionary:
    if not _active() or page==_account: return {}
    return _pages.call("snapshot",page,handle)

func subscribe(page: Node,handle: int,domain: String,owner: String,event: String,cb: Callable) -> int:
    if not _active() or _busy or page==_account: return -1
    return int(_pages.call("subscribe",page,handle,domain,owner,event,cb))

func pending_ticket() -> Dictionary:
    return _pending.duplicate(true)

func _fields_for(code: int) -> Array:
    return FIELDS.get(code,[])

func _replies_for(code: int) -> Array:
    return SUCCESS.get(code,[])

func _response_wire(pending: Dictionary,response_code: int,body: Variant) -> Dictionary:
    if not body is Dictionary: return {}
    return {"seq":1,"tx_id":pending["tx_id"],"request_code":pending["code"],"dest":pending["dest"],"response_code":response_code,"packet":pending["packet"],"result":body.duplicate(true)}

func issue(page: Node,handle: int,tx: String,code: int,dest: int,packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not _active() or _busy or not _pending.is_empty(): return _denied("ACCOUNT_BUSY_OR_INACTIVE")
    var view: Dictionary=snapshot(page,handle)
    if view.is_empty() or view.get("generation")!=generation or view.get("token")!=token: return _denied("VIEW_LEASE_OR_CAS")
    if _fields_for(code).is_empty() or dest!=122 or not Store.new().call("_tx_valid",tx): return _denied("REQUEST_FAMILY_OR_ID")
    if packet.size()!=_fields_for(code).size(): return _denied("REQUEST_SHAPE")
    for key in _fields_for(code):
        if not packet.has(key): return _denied("REQUEST_SHAPE")
    if _issued.has(tx) or view.get("transactions",{}).has(tx) or _issued.size()>=64: return _denied("REQUEST_ID_OR_LIMIT")
    var ticket: String=Crypto.new().generate_random_bytes(24).hex_encode()
    if ticket.length()!=48: return _denied("TICKET_FAILED")
    _issued[tx]=true
    _pending={"ticket":ticket,"tx_id":tx,"code":code,"dest":dest,"packet":packet.duplicate(true),"generation":generation,"token":token}
    return {"ok":true,"published":false,"ticket":ticket,"tx_id":tx,"master_blocked":14}

func accept(ticket: String,code: int,dest: int,response_code: int,body: Variant) -> Dictionary:
    if not _active() or _busy or _pending.is_empty(): return _denied("NO_ACCOUNT_PENDING")
    if _pending["ticket"]!=ticket or _pending["code"]!=code or _pending["dest"]!=dest: return _denied("RESPONSE_CORRELATION")
    if response_code==2 and body==null:
        _pending.clear()
        return _denied("SOURCE_OPERATION_FAILED")
    if not _replies_for(code).has(response_code): return _denied("RESPONSE_SCHEMA")
    var pending: Dictionary=_pending.duplicate(true)
    var wire: Dictionary=_response_wire(pending,response_code,body)
    if wire.is_empty(): return _denied("RESPONSE_SCHEMA")
    _busy=true
    var r: Dictionary=_pages.call("submit",_account,_handle,pending["tx_id"],[{"kind":Store.KIND,"wire":wire}],int(pending["generation"]),str(pending["token"]))
    _busy=false
    if r.get("ok",false) and r.get("published",false):
        _pending.clear()
    elif r.get("published",false) or not _active():
        # Ambiguous commit: never retry blindly. The caller must reconcile externally.
        _fault=true
    return r

func close_session() -> bool:
    if _pages==null or _busy or not _pending.is_empty(): return false
    if not _pages.call("close_session"): return false
    if is_instance_valid(_account): _account.free()
    _account=null
    _pages=null
    _handle=-1
    _issued.clear()
    return true

func report() -> Dictionary:
    var r: Dictionary=_pages.call("report") if _pages!=null else {"active":false,"pages":0,"writer":0,"leases":0,"trace":[]}
    r["pending"]=not _pending.is_empty()
    r["fault"]=_fault
    r["master_blocked"]=14
    r["real_player_bound"]=false
    r["real_transport"]=false
    return r
