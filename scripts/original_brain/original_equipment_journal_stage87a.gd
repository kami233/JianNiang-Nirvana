extends RefCounted
# Isolated single-writer append-only journal. Never points at the player save.
const ReplayScript=preload("res://scripts/original_brain/original_equipment_state_replay_stage87.gd")
const SCOPE="ISOLATED_EQUIPMENT_JOURNAL_V1"
const FENCE="A11O7A_TEST_ONLY"
const LIMIT=64
const MAX_BYTES=2097152
var _root: String=""
func _deny(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"published":false,"gameplay_authorized":false,"master_blocked":14}
func _root_prefix() -> String:
    return "JN_A11O7A_"
func _root_fence() -> String:
    return FENCE
func _journal_scope() -> String:
    return SCOPE
func _project(doc: Dictionary) -> Dictionary:
    return ReplayScript.new().call("replay",doc)
func attach(root: String) -> bool:
    _root=""
    root=root.replace("\\","/").simplify_path()
    if root.begins_with("res://") or root.begins_with("user://"): return false
    if not root.is_absolute_path() or not root.get_file().begins_with(_root_prefix()) or not DirAccess.dir_exists_absolute(root): return false
    var marker: String=root.path_join("ISOLATED_ONLY.txt")
    if not FileAccess.file_exists(marker) or FileAccess.get_file_as_string(marker)!=_root_fence(): return false
    _root=root
    return true
func _ready_root() -> bool:
    return not _root.is_empty() and FileAccess.file_exists(_root.path_join("ISOLATED_ONLY.txt")) and FileAccess.get_file_as_string(_root.path_join("ISOLATED_ONLY.txt"))==_root_fence()
func _file(n: int) -> String:
    return "commit_%06d.json"%n
func _parse(raw: String) -> Variant:
    var j: JSON=JSON.new()
    if j.parse(raw)!=OK: return null
    return j.data
func _canonical(v: Variant) -> String:
    return JSON.stringify(v,"",true,true)
func _normalize(v: Variant) -> Variant:
    return _parse(_canonical(v))
func _extends_one(prev: Dictionary,next_doc: Dictionary) -> bool:
    if not prev.get("responses") is Array or not next_doc.get("responses") is Array: return false
    if next_doc["responses"].size()!=prev["responses"].size()+1: return false
    var prefix: Dictionary=next_doc.duplicate(true)
    prefix["responses"].pop_back()
    return _canonical(prefix)==_canonical(prev)
func _read_file(path: String) -> String:
    var f: FileAccess=FileAccess.open(path,FileAccess.READ)
    if f==null or f.get_length()>MAX_BYTES: return ""
    var raw: String=f.get_as_text()
    f.close()
    return raw
func load_latest() -> Dictionary:
    if not _ready_root(): return _deny("ISOLATED_ROOT_REQUIRED")
    var files: PackedStringArray=DirAccess.get_files_at(_root)
    var records: Array[String]=[]
    var orphans: int=0
    for name in files:
        if name=="ISOLATED_ONLY.txt": continue
        if name.begins_with("pending_") and name.ends_with(".tmp"):
            orphans+=1
            continue
        if not name.begins_with("commit_") or not name.ends_with(".json"): return _deny("UNEXPECTED_JOURNAL_FILE")
        records.append(name)
    records.sort()
    if records.size()>LIMIT: return _deny("JOURNAL_LIMIT")
    var prev: Dictionary={}
    var prev_hash: String=""
    for i in range(records.size()):
        if records[i]!=_file(i+1): return _deny("JOURNAL_GENERATION_GAP")
        var raw: String=_read_file(_root.path_join(records[i]))
        var envelope: Variant=_parse(raw)
        if not envelope is Dictionary or envelope.size()!=2 or not envelope.get("payload") is String or not envelope.get("sha256") is String: return _deny("JOURNAL_ENVELOPE_INVALID")
        var hash: String=envelope["payload"].sha256_text()
        if hash!=envelope["sha256"]: return _deny("JOURNAL_DIGEST_MISMATCH")
        var body: Variant=_parse(envelope["payload"])
        if not body is Dictionary or body.size()!=4 or body.get("scope")!=_journal_scope() or body.get("generation")!=i+1 or body.get("previous")!=prev_hash or not body.get("document") is Dictionary: return _deny("JOURNAL_CHAIN_INVALID")
        var doc: Dictionary=body["document"]
        if i==0:
            if not doc.get("responses") is Array or not doc["responses"].is_empty(): return _deny("GENESIS_MUST_BE_EMPTY")
        elif not _extends_one(prev,doc): return _deny("JOURNAL_PREFIX_CHANGED")
        prev=doc
        prev_hash=hash
    if records.is_empty(): return {"ok":true,"generation":0,"token":"","orphans":orphans,"published":false,"gameplay_authorized":false,"master_blocked":14}
    var projection: Dictionary=_project(prev)
    if not projection.get("ok",false): return _deny("JOURNAL_REPLAY_"+str(projection.get("reason","INVALID")))
    return {"ok":true,"generation":records.size(),"token":prev_hash,"document":prev.duplicate(true),"projection":projection,"orphans":orphans,"published":true,"gameplay_authorized":false,"master_blocked":14}
func commit(document: Dictionary,expected_generation: int,expected_token: String) -> Dictionary:
    var current: Dictionary=load_latest()
    if not current.get("ok",false): return current
    if current["generation"]!=expected_generation or current["token"]!=expected_token: return _deny("STALE_JOURNAL_TOKEN")
    if expected_generation>=LIMIT: return _deny("JOURNAL_LIMIT")
    var normalized: Variant=_normalize(document)
    if not normalized is Dictionary: return _deny("DOCUMENT_INVALID")
    if expected_generation==0:
        if not normalized.get("responses") is Array or not normalized["responses"].is_empty(): return _deny("GENESIS_MUST_BE_EMPTY")
    elif not _extends_one(current["document"],normalized): return _deny("APPEND_EXACTLY_ONE_RESPONSE")
    var projection: Dictionary=_project(normalized)
    if not projection.get("ok",false): return _deny("COMMIT_REPLAY_"+str(projection.get("reason","INVALID")))
    var body: String=_canonical({"scope":_journal_scope(),"generation":expected_generation+1,"previous":expected_token,"document":normalized})
    var raw: String=_canonical({"payload":body,"sha256":body.sha256_text()})
    if raw.to_utf8_buffer().size()>MAX_BYTES: return _deny("JOURNAL_SIZE_LIMIT")
    var dest: String=_root.path_join(_file(expected_generation+1))
    var temp: String=_root.path_join("pending_%d_%d.tmp"%[OS.get_process_id(),Time.get_ticks_usec()])
    if FileAccess.file_exists(dest) or FileAccess.file_exists(temp): return _deny("JOURNAL_FILE_EXISTS")
    var f: FileAccess=FileAccess.open(temp,FileAccess.WRITE)
    if f==null: return _deny("JOURNAL_TEMP_OPEN")
    f.store_string(raw)
    f.flush()
    var err: int=f.get_error()
    f.close()
    if err!=OK or _read_file(temp)!=raw: return _deny("JOURNAL_TEMP_VERIFY")
    # Single writer only; rename within the same directory is the publication point.
    var again: Dictionary=load_latest()
    if not again.get("ok",false) or again.get("generation")!=expected_generation or again.get("token")!=expected_token or FileAccess.file_exists(dest): return _deny("JOURNAL_CHANGED_BEFORE_PUBLISH")
    if DirAccess.rename_absolute(temp,dest)!=OK: return _deny("JOURNAL_RENAME_FAILED")
    return load_latest()
