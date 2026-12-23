extends "res://scripts/original_brain/original_guide_signin_roster_adapter_stage91a1.gd"
const A2Handoff=preload("res://scripts/original_brain/original_guide_signin_handoff_stage91a2.gd")
# Private notification only. Original coroutine/UI timing is not claimed.
signal committed_event(event_name: String,generation: int)
var _pending: Dictionary={}
var _dispatching: bool=false
var _scope: Dictionary={}
var _option_head: Dictionary={}
var _option_root: String=""
func _enabled() -> bool:
    return OS.get_environment("JN_O11A2_EXPLICIT_TEST")=="1" and super._enabled()
func bind_test(account: RefCounted) -> bool:
    if not _enabled() or _groups.is_empty() or _account!=null or account==null or account.get_script()!=A2Handoff: return false
    var v: Dictionary=account.call("account_view")
    if v.is_empty() or v.get("real_player_bound",true) or v.get("master_blocked",0)!=14 or v["state"]["packet_context"]["m_MyId"]!=123: return false
    _account=account
    return true
func close() -> void:
    if _dispatching: return
    _pending.clear()
    _scope.clear()
    _option_head.clear()
    _option_root=""
    super.close()
func pending() -> Dictionary:
    return _pending.duplicate(true)
func issue(code: int,arg: Variant) -> Dictionary:
    if _dispatching or not _pending.is_empty() or code==1382: return _deny("A2_SESSION_OR_UNRESOLVED_1382")
    var p: Dictionary=request_projection(code,arg)
    if not p.get("ok",false): return p
    _pending={"ticket":"A2_"+Crypto.new().generate_random_bytes(16).hex_encode(),"request":p}
    return {"ok":true,"ticket":_pending["ticket"],"request":p.duplicate(true),"transport":false}
func cancel(ticket: String) -> bool:
    if _dispatching or _pending.is_empty() or _pending["ticket"]!=ticket: return false
    _pending.clear()
    return true
func accept(ticket: String,request: int,dest: int,code: int,body: Variant) -> Dictionary:
    if not _enabled() or _dispatching or _pending.is_empty() or _pending["ticket"]!=ticket or _pending["request"]["request"]!=request or dest!=122: return _deny("A2_SESSION_IDENTITY")
    var p: Dictionary=_pending["request"].duplicate(true)
    _pending.clear() # matched response consumes the session; no replay after invalid ACK
    var plan: Dictionary=response_projection(p,code,body)
    if not plan.get("ok",false): return plan
    if not plan.get("accepted",false): return {"ok":true,"accepted":false,"published":false,"events":[]}
    if plan.get("callback_unresolved",false): return _deny("A2_CALLBACK_UNRESOLVED")
    var wire: Dictionary={"tx_id":ticket,"request":request,"dest":dest,"packet":p["packet"],"response":code,"body":body}
    _dispatching=true
    var out: Dictionary=_account.call("submit_test",ticket,[{"kind":"GUIDE_SIGNIN_RESPONSE_V1","wire":wire}],int(p["generation"]),str(p["token"]))
    # No real bus / no premature dispatch. Failure or duplicate does not notify.
    if out.get("ok",false) and out.get("published",false):
        for ev in out["event_intents"]: committed_event.emit(str(ev),int(out["generation"]))
    _dispatching=false
    return out
func _option_store() -> RefCounted:
    if _dispatching or _view().is_empty(): return null
    var s: RefCounted=_account.get("_store")
    if s==null or not s.call("_owns"): return null
    return s
func _read_options(s: RefCounted,username: String,server: String) -> Dictionary:
    var key: String=_local_key(username,server)
    var stem: String=key.sha256_text()+"_"
    var names: Array[String]=[]
    var dir: DirAccess=DirAccess.open(_option_root)
    if dir==null: return _deny("A2_OPTION_ROOT")
    for n in DirAccess.get_files_at(_option_root):
        if n.begins_with(stem):
            if dir.is_link(n): return _deny("A2_OPTION_LINK")
            names.append(n)
    names.sort()
    if names.size()>64: return _deny("A2_OPTION_LIMIT")
    var head: Dictionary={"ok":true,"revision":0,"token":"","raw":"","steps":{}}
    for i in range(names.size()):
        if names[i]!=stem+"%06d.json"%(i+1): return _deny("A2_OPTION_GAP_OR_ORPHAN")
        var env: Variant=JSON.parse_string(s.call("_read",_option_root.path_join(names[i])))
        if not env is Dictionary or env.size()!=2 or not env.get("payload") is String or env["payload"].sha256_text()!=env.get("sha256"): return _deny("A2_OPTION_DIGEST")
        var row: Variant=JSON.parse_string(env["payload"])
        if not row is Dictionary or row.size()!=8 or row.get("scope")!="A2_TEST_ONLY" or row.get("key")!=key or row.get("username")!=username or row.get("server")!=server or row.get("revision")!=i+1 or row.get("previous")!=head["token"] or not row.get("op") is Dictionary or not row.get("raw") is String: return _deny("A2_OPTION_CHAIN")
        var op: Dictionary=row["op"]
        var next: Dictionary={}
        if op=={"kind":"LOAD"}: next=local_load(username,server,head["raw"])
        elif op.size()==3 and op.get("kind")=="SHOW" and op.get("name") is String and _uint(op.get("index"),255,1): next=local_show(head["steps"],op["name"],int(op["index"]),true)
        if not next.get("ok",false): return _deny("A2_OPTION_SEMANTIC_REPLAY")
        var serial: Dictionary=local_serialize(next["steps"])
        if not serial.get("ok",false) or row["raw"]!=serial["raw"]: return _deny("A2_OPTION_RAW_REPLAY")
        head={"ok":true,"revision":i+1,"token":env["sha256"],"raw":row["raw"],"steps":next["steps"]}
    return head
func _publish_option(s: RefCounted,head: Dictionary,op: Dictionary,steps: Dictionary) -> Dictionary:
    if not s.call("_owns") or int(head["revision"])>=64: return _deny("A2_OPTION_LEASE_LIMIT")
    var username: String=_scope["username"]
    var server: String=_scope["server"]
    var key: String=_local_key(username,server)
    var check: Dictionary=_read_options(s,username,server)
    if not check.get("ok",false) or check["token"]!=head["token"]: return _deny("A2_OPTION_STALE")
    var serial: Dictionary=local_serialize(steps)
    if not serial.get("ok",false): return serial
    var rev: int=int(head["revision"])+1
    var payload: String=JSON.stringify({"key":key,"username":username,"server":server,"revision":rev,"previous":head["token"],"op":op,"raw":serial["raw"],"scope":"A2_TEST_ONLY"},"",true,true)
    # Scope is checked in addition to the other fields by the replay below.
    var dest: String=_option_root.path_join(key.sha256_text()+"_%06d.json"%rev)
    var tmp: String=_option_root.path_join("pending_"+Crypto.new().generate_random_bytes(16).hex_encode()+".tmp")
    var raw: String=JSON.stringify({"payload":payload,"sha256":payload.sha256_text()},"",true,true)
    if not s.call("_write_new",tmp,raw) or not s.call("_owns") or FileAccess.file_exists(dest) or DirAccess.rename_absolute(tmp,dest)!=OK: return _deny("A2_OPTION_WRITE")
    var actual: Dictionary=_read_options(s,username,server)
    if not actual.get("ok",false) or actual["token"]!=payload.sha256_text(): return _deny("A2_OPTION_PUBLISHED_RECHECK")
    _option_head=actual.duplicate(true)
    actual["published"]=true
    return actual
func open_options(username: String,server: String) -> Dictionary:
    if _dispatching: return _deny("A2_OPTION_BUSY")
    _scope.clear()
    _option_head.clear()
    var s: RefCounted=_option_store()
    if s==null or _local_key(username,server).is_empty() or username.length()>128 or server.length()>128: return _deny("A2_OPTION_SCOPE")
    var parent: String=str(s.get("_root")).get_base_dir()
    var dir: DirAccess=DirAccess.open(parent)
    if dir==null or dir.is_link("A2_OPTIONS") or not DirAccess.dir_exists_absolute(parent.path_join("A2_OPTIONS")): return _deny("A2_OPTION_ROOT")
    _option_root=parent.path_join("A2_OPTIONS")
    var h: Dictionary=_read_options(s,username,server)
    if not h.get("ok",false): return h
    var loaded: Dictionary=local_load(username,server,h["raw"])
    if not loaded.get("ok",false): return loaded
    _scope={"username":username,"server":server}
    _option_head.clear()
    return _publish_option(s,h,{"kind":"LOAD"},loaded["steps"])
func show_and_save(name: String,index: int,trigger_result: Variant) -> Dictionary:
    var s: RefCounted=_option_store()
    if s==null or _option_head.is_empty(): return _deny("A2_OPTION_NOT_OPEN")
    var next: Dictionary=local_show(_option_head["steps"],name,index,trigger_result)
    if not next.get("ok",false): return next
    var out: Dictionary=_publish_option(s,_option_head,{"kind":"SHOW","name":name,"index":index},next["steps"])
    if out.get("ok",false): out["save_before_display"]=true
    return out
