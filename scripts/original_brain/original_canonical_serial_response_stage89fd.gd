extends "res://scripts/original_brain/original_canonical_durable_response_stage89fc.gd"
# Explicit synthetic scope. Multiple historical tickets, ONE in-flight request.
# No real route, network, migration or global model activation.
const FD_ROOT="JN_A11O9D_o9e_fd"
const FD_LIMIT=16
var _fd_index: int=0

func open_session(host: Node,path: String) -> bool:
    if Store.new().call("_absolute",path).get_file()!=FD_ROOT: return false
    return super.open_session(host,path)

func _file_path(name: String) -> String:
    if name.begins_with("request.json"):
        return _meta_path.path_join(name.replace("request.json","request_%06d.json"%_fd_index))
    if name.begins_with("failed.json"):
        return _meta_path.path_join(name.replace("failed.json","failed_%06d.json"%_fd_index))
    return super._file_path(name)

func route_for(code: int,packet: Dictionary) -> String:
    if code==1058: return "_o8c_begin_from_list"
    if code==1059:
        var rid: Variant=packet.get("m_recipe_id")
        if not Store.new().call("_integer",rid,1,2147483647): return ""
        if int(rid) in [1221111001,1241111001]: return "_o8f_begin_from_make"
        if int(rid)==1237300101: return "_o8gdaa_begin_from_assistant"
    return ""

func issue_route(route: String,page: Node,handle: int,tx: String,code: int,dest: int,packet: Dictionary,generation: int,token: String) -> Dictionary:
    if route.is_empty() or route_for(code,packet)!=route: return _denied("FD_ROUTE_SCOPE")
    return issue(page,handle,tx,code,dest,packet,generation,token)

func issue(page: Node,handle: int,tx: String,code: int,dest: int,packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not _active() or _busy or not _pending.is_empty() or _fd_index>=FD_LIMIT or generation>=64 or route_for(code,packet).is_empty(): return _denied("FD_SERIAL_OR_SCOPE")
    var prior: Dictionary=_durable.duplicate(true)
    var resolution: String=_resolution
    _durable.clear()
    _fd_index+=1
    var r: Dictionary=super.issue(page,handle,tx,code,dest,packet,generation,token)
    if not r.get("ok",false) and not _fault:
        _fd_index-=1
        _durable=prior
        _resolution=resolution
    return r

func _reconcile() -> bool:
    var helper: RefCounted=Store.new()
    var view: Dictionary=_pages.call("snapshot",_account,_handle)
    var dir: DirAccess=DirAccess.open(_meta_path)
    _fd_index=0
    if dir==null or not DirAccess.get_directories_at(_meta_path).is_empty(): return false
    if helper.call("_read",_file_path("ISOLATED_ONLY.txt"))!=META_MARKER: return false
    var names: Array[String]=[]
    var failures: Array[String]=[]
    for name in DirAccess.get_files_at(_meta_path):
        if dir.is_link(name): return false
        if name=="ISOLATED_ONLY.txt": continue
        if name.begins_with("request_") and name.ends_with(".json"): names.append(name)
        elif name.begins_with("failed_") and name.ends_with(".json"): failures.append(name)
        else: return false
    names.sort()
    if names.size()>FD_LIMIT: return false
    var tickets: Dictionary={}
    var seen_commits: Dictionary={}
    var generation: int=1
    var transactions: Dictionary=view.get("transactions",{})
    for i in range(names.size()):
        _fd_index=i+1
        if names[i]!="request_%06d.json"%_fd_index: return false
        var row: Dictionary=_decode_record("request.json")
        if not _valid_request(row) or route_for(int(row["code"]),row["packet"]).is_empty() or row["generation"]!=generation: return false
        var tx: String=row["tx_id"]
        var ticket: String=row["ticket"]
        if _issued.has(tx) or tickets.has(ticket): return false
        var anchor: Variant=helper.call("_parse",helper.call("_read",_asset_path.path_join("commit_%06d.json"%generation)))
        if not anchor is Dictionary or anchor.get("sha256")!=row["token"]: return false
        var prior: Dictionary=transactions.get(tx,{})
        var failed_name: String="failed_%06d.json"%_fd_index
        if failures.has(failed_name):
            if not prior.is_empty() or not helper.call("_same",_decode_record("failed.json"),{"ticket":ticket,"tx_id":tx,"status":"SOURCE_OPERATION_FAILED"}): return false
            failures.erase(failed_name)
            _resolution="FAILED"
        elif not prior.is_empty():
            var ops: Array=prior.get("ops",[])
            if prior.get("generation")!=generation+1 or ops.size()!=1 or ops[0].get("kind")!=Store.KIND: return false
            var wire: Dictionary=ops[0].get("wire",{})
            if wire.get("seq")!=1 or wire.get("tx_id")!=tx or wire.get("request_code")!=row["code"] or wire.get("dest")!=row["dest"] or not _replies_for(int(row["code"])).has(int(wire.get("response_code",0))) or not helper.call("_same",wire.get("packet"),row["packet"]): return false
            seen_commits[tx]=true
            generation+=1
            _resolution="COMMITTED"
        else:
            if i!=names.size()-1 or view.get("token")!=row["token"]: return false
            _pending=row.duplicate(true)
            for k in ["scope","schema","root"]: _pending.erase(k)
            _resolution="PENDING"
        _issued[tx]=true
        tickets[ticket]=true
        _durable=row
    return failures.is_empty() and seen_commits.size()==transactions.size() and view.get("generation")==generation

func serial_count() -> int:
    return _fd_index
