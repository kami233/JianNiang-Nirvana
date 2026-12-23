extends "res://scripts/original_brain/original_canonical_account_response_stage89fb.gd"
# One immutable request per explicit synthetic account root in this stage.
# Metadata lives in a separate sibling directory: never an asset publisher.
const META_MARKER="A11O9FC_REQUEST_TEST_ONLY_V1"
var _meta_path: String=""
var _asset_path: String=""
var _durable: Dictionary={}
var _resolution: String="NONE"
var _owner_lease: String=""

func _hex_string(v: Variant,n: int) -> bool:
    if not v is String or v.length()!=n: return false
    for i in range(n):
        if not "0123456789abcdef".contains(v.substr(i,1)): return false
    return true

func _lease_ok() -> bool:
    return not _owner_lease.is_empty() and Store.new().call("_read",_asset_path.path_join("writer.lock/owner.txt"))==_owner_lease

func _file_path(name: String) -> String:
    return _meta_path.path_join(name)

func _decode_record(name: String) -> Dictionary:
    var helper: RefCounted=Store.new()
    var v: Variant=helper.call("_parse",helper.call("_read",_file_path(name)))
    if not helper.call("_shape",v,["payload","sha256"]) or not v["payload"] is String or v["sha256"]!=v["payload"].sha256_text(): return {}
    var row: Variant=helper.call("_parse",v["payload"])
    return row if row is Dictionary else {}

func _publish_record(name: String,row: Dictionary) -> bool:
    var helper: RefCounted=Store.new()
    var body: String=helper.call("_canon",helper.call("_parse",helper.call("_canon",row)))
    var raw: String=helper.call("_canon",{"payload":body,"sha256":body.sha256_text()})
    var temp: String=_file_path(name+".tmp")
    var dest: String=_file_path(name)
    if not _lease_ok() or FileAccess.file_exists(dest) or not helper.call("_write_new",temp,raw): return false
    if not _lease_ok() or FileAccess.file_exists(dest): return false
    if DirAccess.rename_absolute(temp,dest)!=OK: return false
    return helper.call("_same",_decode_record(name),row)

func _valid_request(row: Dictionary) -> bool:
    var helper: RefCounted=Store.new()
    if not helper.call("_shape",row,["scope","schema","root","ticket","tx_id","code","dest","packet","generation","token"]): return false
    if row["scope"]!=META_MARKER or not helper.call("_integer",row["schema"],1,1) or row["root"]!=_asset_path.get_file(): return false
    if not _hex_string(row["ticket"],48) or not helper.call("_tx_valid",row["tx_id"]): return false
    if not helper.call("_integer",row["code"],1,2147483647) or _fields_for(int(row["code"])).is_empty() or row["dest"]!=122 or not helper.call("_integer",row["generation"],1,63): return false
    if not _hex_string(row["token"],64): return false
    return bool(helper.call("_shape",row["packet"],_fields_for(int(row["code"]))))

func _reconcile() -> bool:
    var helper: RefCounted=Store.new()
    var view: Dictionary=_pages.call("snapshot",_account,_handle)
    var dir: DirAccess=DirAccess.open(_meta_path)
    if dir==null or not DirAccess.get_directories_at(_meta_path).is_empty(): return false
    for name in DirAccess.get_files_at(_meta_path):
        if dir.is_link(name) or not name in ["ISOLATED_ONLY.txt","request.json","failed.json"]: return false
    if helper.call("_read",_file_path("ISOLATED_ONLY.txt"))!=META_MARKER: return false
    if not FileAccess.file_exists(_file_path("request.json")):
        return not FileAccess.file_exists(_file_path("failed.json"))
    var row: Dictionary=_decode_record("request.json")
    if not _valid_request(row): return false
    var anchor: Variant=helper.call("_parse",helper.call("_read",_asset_path.path_join("commit_%06d.json"%int(row["generation"]))))
    if not anchor is Dictionary or anchor.get("sha256")!=row["token"]: return false
    var tx: String=row["tx_id"]
    var prior: Dictionary=view.get("transactions",{}).get(tx,{})
    var pending: Dictionary=row.duplicate(true)
    for k in ["scope","schema","root"]: pending.erase(k)
    if FileAccess.file_exists(_file_path("failed.json")):
        if not prior.is_empty() or not helper.call("_same",_decode_record("failed.json"),{"ticket":row["ticket"],"tx_id":tx,"status":"SOURCE_OPERATION_FAILED"}) or view.get("generation")!=row["generation"] or view.get("token")!=row["token"]: return false
        _resolution="FAILED"
    elif not prior.is_empty():
        var ops: Array=prior.get("ops",[])
        if prior.get("generation")!=int(row["generation"])+1 or ops.size()!=1 or ops[0].get("kind")!=Store.KIND: return false
        var wire: Dictionary=ops[0].get("wire",{})
        if wire.get("seq")!=1 or wire.get("tx_id")!=tx or wire.get("request_code")!=row["code"] or wire.get("dest")!=row["dest"] or not _replies_for(int(row["code"])).has(int(wire.get("response_code",0))) or not helper.call("_same",wire.get("packet"),row["packet"]): return false
        _resolution="COMMITTED"
    else:
        if view.get("generation")!=row["generation"] or view.get("token")!=row["token"]: return false
        _pending=pending
        _resolution="PENDING"
    _durable=row
    _issued[tx]=true
    return true

func open_session(host: Node,path: String) -> bool:
    if not super.open_session(host,path): return false
    _asset_path=Store.new().call("_absolute",path)
    _meta_path=_asset_path+"_O9FC_REQUEST"
    _owner_lease=Store.new().call("_read",_asset_path.path_join("writer.lock/owner.txt"))
    _resolution="NONE"
    _durable.clear()
    var parent: DirAccess=DirAccess.open(_asset_path.get_base_dir())
    if not _owner_lease.begins_with(str(OS.get_process_id())+"|") or not _lease_ok() or parent==null or parent.is_link(_meta_path.get_file()) or not _reconcile():
        _pending.clear()
        super.close_session()
        _meta_path=""
        _asset_path=""
        return false
    return true

func issue(page: Node,handle: int,tx: String,code: int,dest: int,packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not _durable.is_empty() or _meta_path.is_empty() or not _lease_ok(): return _denied("FC_SINGLE_DURABLE_REQUEST_LIMIT")
    var r: Dictionary=super.issue(page,handle,tx,code,dest,packet,generation,token)
    if not r.get("ok",false): return r
    var row: Dictionary=_pending.duplicate(true)
    row["scope"]=META_MARKER
    row["schema"]=1
    row["root"]=_asset_path.get_file()
    if not _valid_request(row) or not _publish_record("request.json",row):
        _fault=true
        return _denied("FC_REQUEST_PUBLICATION_UNCERTAIN")
    _durable=row
    _resolution="PENDING"
    return r

func accept(ticket: String,code: int,dest: int,response_code: int,body: Variant) -> Dictionary:
    if not _lease_ok(): return _denied("FC_OWNER_LEASE_LOST")
    if _active() and not _busy and not _pending.is_empty() and _pending["ticket"]==ticket and _pending["code"]==code and _pending["dest"]==dest and response_code==2 and body==null:
        if not _publish_record("failed.json",{"ticket":ticket,"tx_id":_pending["tx_id"],"status":"SOURCE_OPERATION_FAILED"}):
            _fault=true
            return _denied("FC_FAILURE_PUBLICATION_UNCERTAIN")
        _resolution="FAILED"
    var r: Dictionary=super.accept(ticket,code,dest,response_code,body)
    if r.get("ok",false) and r.get("published",false): _resolution="COMMITTED"
    return r

func durable_status() -> String:
    return _resolution
