extends RefCounted
# Local migration receipt, not an original server gain-item packet.
const KEY = "a10s_asset_receipts"
const Debit = preload("res://scripts/original_brain/original_formal_asset_debit_journal_stage61.gd")
const CardState = preload("res://scripts/original_brain/original_formal_card_state_journal_stage62.gd")
const Equipment = preload("res://scripts/original_brain/original_formal_equipment_response_journal_stage63.gd")
const VERSION = 1
const LIMIT = 4294967295
const SOURCE_PATH = "res://legacy_ui/original_brain/A10S_SIGNIN_SOURCE_ROWS.json"
var _source_rows: Dictionary = {}

func _source_row(month: int, step: int) -> Dictionary:
    if _source_rows.is_empty():
        var f: FileAccess = FileAccess.open(SOURCE_PATH,FileAccess.READ)
        if f == null:
            return {}
        var v: Variant = JSON.parse_string(f.get_as_text())
        f.close()
        if typeof(v) != TYPE_DICTIONARY:
            return {}
        _source_rows = v
    return _source_rows.get(str(month),{}).get(str(step),{})

func _integer(v: Variant, lo: int, hi: int) -> bool:
    if typeof(v) != TYPE_INT and typeof(v) != TYPE_FLOAT:
        return false
    var n: float = float(v)
    return is_finite(n) and n >= float(lo) and n <= float(hi) and floor(n) == n

func _valid_state(s: Dictionary) -> bool:
    for k in ["year","month","step","last_claim_day","gold","money","schema"]:
        if not _integer(s.get(k),0,LIMIT):
            return false
    if int(s["schema"]) != 1 or int(s["year"]) < 1 or int(s["year"]) > 9999 or int(s["month"]) < 1 or int(s["month"]) > 12 or int(s["step"]) > 31 or int(s["last_claim_day"]) > 31:
        return false
    if typeof(s.get("signed_in")) != TYPE_BOOL or typeof(s.get("items")) != TYPE_DICTIONARY:
        return false
    for k in s["items"]:
        if typeof(k) != TYPE_STRING or not str(k).is_valid_int() or not _integer(int(k),1,LIMIT) or not _integer(s["items"][k],0,LIMIT):
            return false
    return true

func _date_key(y: int, m: int, d: int) -> String:
    return "%04d-%02d-%02d" % [y,m,d]

func _blank_journal() -> Dictionary:
    return {"version":VERSION,"scope":"LOCAL_SIGNIN_RECEIPTS_ONLY","claims":{}}

func _journal(s: Dictionary) -> Dictionary:
    if not s.has(KEY):
        return _blank_journal()
    var j: Variant = s[KEY]
    if typeof(j) != TYPE_DICTIONARY:
        return {}
    if not _integer(j.get("version"),VERSION,VERSION) or j.get("scope") != "LOCAL_SIGNIN_RECEIPTS_ONLY" or typeof(j.get("claims")) != TYPE_DICTIONARY:
        return {}
    var dates: Dictionary = {}
    for k in j["claims"]:
        var row: Variant = j["claims"][k]
        if typeof(row) != TYPE_DICTIONARY:
            return {}
        for f in ["year","month","step","day","item_id","runtime_type","quantity"]:
            if not _integer(row.get(f),0,LIMIT):
                return {}
        var y: int = int(row["year"])
        var m: int = int(row["month"])
        var step: int = int(row["step"])
        var day: int = int(row["day"])
        if y < 1 or y > 9999 or m < 1 or m > 12 or step < 1 or step > 31 or day < 1 or day > 31 or int(row["item_id"]) < 1 or int(row["quantity"]) < 1 or int(row["runtime_type"]) > 4:
            return {}
        if str(k) != _date_key(y,m,step) or row.get("status") != "LOCAL_REWARD_RECEIPT" or row.has("m_item_inst_id") or row.has("m_level"):
            return {}
        var source: Dictionary = _source_row(m,step)
        if source.is_empty() or int(row["item_id"]) != int(source["item_id"]) or int(row["quantity"]) != int(source["local_quantity"]) or int(row["runtime_type"]) != int(source["runtime_type"]) or not _integer(row.get("config_item_level"),int(source["item_level"]),int(source["item_level"])):
            return {}
        var date: String = _date_key(y,m,day)
        if dates.has(date):
            return {}
        dates[date] = true
    return j.duplicate(true)

func snapshot(path: String) -> Dictionary:
    if not FileAccess.file_exists(path):
        return {"ok":true,"exists":false,"hash":"","state":{}}
    var h: String = FileAccess.get_sha256(path)
    var f: FileAccess = FileAccess.open(path,FileAccess.READ)
    if f == null or h.is_empty():
        return {"ok":false,"reason":"SAVE_READ_FAILED"}
    var v: Variant = JSON.parse_string(f.get_as_text())
    f.close()
    if FileAccess.get_sha256(path) != h or typeof(v) != TYPE_DICTIONARY:
        return {"ok":false,"reason":"SAVE_INVALID_OR_CHANGED"}
    var s: Dictionary = v
    if not _valid_state(s) or _journal(s).is_empty() or not currency_status(s).get("ok",false) or not card_state_projection(s).get("ok",false) or not equipment_projection(s).get("ok",false):
        return {"ok":false,"reason":"SAVE_SCHEMA_OR_RECEIPT_INVALID"}
    return {"ok":true,"exists":true,"hash":h,"state":s}

func preserve_on_rollover(blank: Dictionary, saved: Dictionary) -> Dictionary:
    var j: Dictionary = _journal(saved)
    if j.is_empty():
        return {}
    var result: Dictionary = blank.duplicate(true)
    if saved.has(KEY):
        result[KEY] = j
    if saved.has(Debit.KEY):
        if not currency_status(saved).get("ok",false):
            return {}
        result[Debit.KEY] = saved[Debit.KEY].duplicate(true)
    if saved.has(CardState.KEY):
        if not card_state_projection(saved).get("ok",false):
            return {}
        result[CardState.KEY] = saved[CardState.KEY].duplicate(true)
    if saved.has(Equipment.KEY):
        if not equipment_projection(saved).get("ok",false):
            return {}
        result[Equipment.KEY] = saved[Equipment.KEY].duplicate(true)
    return result

func prepare(before: Dictionary, proposed: Dictionary, item_id: int, typ: int, quantity: int, day: int) -> Dictionary:
    if not _valid_state(before) or not _valid_state(proposed) or not _integer(item_id,1,LIMIT) or not _integer(typ,0,4) or not _integer(quantity,1,LIMIT) or not _integer(day,1,31):
        return {"ok":false,"reason":"INVALID_CLAIM"}
    if bool(before["signed_in"]) or int(before["last_claim_day"]) == day:
        return {"ok":false,"reason":"DAILY_ALREADY_CLAIMED"}
    if not currency_status(before).get("ok",false):
        return {"ok":false,"reason":"INVALID_DEBIT_JOURNAL"}
    if not card_state_projection(before).get("ok",false):
        return {"ok":false,"reason":"INVALID_CARD_STATE_JOURNAL"}
    if not equipment_projection(before).get("ok",false):
        return {"ok":false,"reason":"INVALID_EQUIPMENT_JOURNAL"}
    var y: int = int(before["year"])
    var m: int = int(before["month"])
    var step: int = int(before["step"])+1
    var j: Dictionary = _journal(before)
    if j.is_empty() or step > 31:
        return {"ok":false,"reason":"INVALID_RECEIPTS"}
    var key: String = _date_key(y,m,step)
    if j["claims"].has(key):
        return {"ok":false,"reason":"STEP_ALREADY_RECEIPTED"}
    for row in j["claims"].values():
        if int(row["year"]) == y and int(row["month"]) == m and int(row["day"]) == day:
            return {"ok":false,"reason":"DATE_ALREADY_RECEIPTED"}
    var source: Dictionary = _source_row(m,step)
    if source.is_empty() or item_id != int(source["item_id"]) or quantity != int(source["local_quantity"]) or typ != int(source["runtime_type"]):
        return {"ok":false,"reason":"SOURCE_REWARD_MISMATCH"}
    # Independently validate the existing A6 claim delta, no invented reward.
    var expected: Dictionary = before.duplicate(true)
    expected["step"] = step
    expected["signed_in"] = true
    expected["last_claim_day"] = day
    if typ == 3:
        expected["money"] = int(expected["money"])+quantity
    elif typ == 4:
        expected["gold"] = int(expected["gold"])+quantity
    else:
        var inv: Dictionary = expected["items"]
        inv[str(item_id)] = int(inv.get(str(item_id),0))+quantity
    if expected != proposed:
        return {"ok":false,"reason":"LEGACY_DELTA_MISMATCH"}
    j["claims"][key] = {"year":y,"month":m,"step":step,"day":day,"item_id":item_id,"runtime_type":typ,"quantity":quantity,"config_item_level":int(source["item_level"]),"status":"LOCAL_REWARD_RECEIPT"}
    expected[KEY] = j
    return {"ok":true,"state":expected,"receipt_key":key}

func _same_disk(path: String, expected: Dictionary) -> bool:
    if not bool(expected.get("ok",false)):
        return false
    if FileAccess.file_exists(path) != bool(expected.get("exists",false)):
        return false
    return not bool(expected.get("exists",false)) or FileAccess.get_sha256(path) == str(expected.get("hash",""))

func commit(path: String, expected: Dictionary, prepared: Dictionary) -> Dictionary:
    if not bool(prepared.get("ok",false)) or typeof(prepared.get("state")) != TYPE_DICTIONARY:
        return {"ok":false,"reason":"NO_PREPARED_CLAIM"}
    var next: Dictionary = prepared["state"]
    var j: Dictionary = _journal(next)
    if not _valid_state(next) or j.is_empty() or not j["claims"].has(str(prepared.get("receipt_key",""))):
        return {"ok":false,"reason":"INVALID_PREPARED_CLAIM"}
    if not _same_disk(path,expected):
        return {"ok":false,"reason":"STALE_DISK"}
    var disk: Dictionary = snapshot(path)
    if not disk.get("ok",false) or disk.get("hash") != expected.get("hash"):
        return {"ok":false,"reason":"STALE_DISK"}
    var prior: Dictionary = disk["state"]
    var old_j: Dictionary = _journal(prior)
    if old_j.is_empty() or prior.has(Debit.KEY)!=next.has(Debit.KEY) or prior.get(Debit.KEY)!=next.get(Debit.KEY):
        return {"ok":false,"reason":"DEBIT_HISTORY_CHANGED"}
    if prior.has(CardState.KEY)!=next.has(CardState.KEY) or prior.get(CardState.KEY)!=next.get(CardState.KEY):
        return {"ok":false,"reason":"CARD_STATE_HISTORY_CHANGED"}
    if prior.has(Equipment.KEY)!=next.has(Equipment.KEY) or prior.get(Equipment.KEY)!=next.get(Equipment.KEY):
        return {"ok":false,"reason":"EQUIPMENT_HISTORY_CHANGED"}
    var key: String = str(prepared["receipt_key"])
    if old_j["claims"].has(key) or j["claims"].size()!=old_j["claims"].size()+1:
        return {"ok":false,"reason":"CLAIM_APPEND_ONLY"}
    for k in old_j["claims"]:
        if not j["claims"].has(k) or j["claims"][k]!=old_j["claims"][k]:
            return {"ok":false,"reason":"CLAIM_HISTORY_CHANGED"}
    return _commit_state(path,expected,next,key)

func currency_status(s: Dictionary) -> Dictionary:
    var j: Dictionary = _journal(s)
    if j.is_empty():
        return {"ok":false,"reason":"INVALID_RECEIPTS","spendable":false}
    return Debit.new().call("project",s,j["claims"])

# Infrastructure entry only. No gameplay consumer or price authority in A10U.
# Reconstruct proposed state from fresh disk and explicit operation fields.
func commit_local_debit(path: String, expected: Dictionary, tx_id: Variant, currency: Variant, amount: Variant) -> Dictionary:
    if not _same_disk(path,expected):
        return {"ok":false,"reason":"STALE_DISK"}
    var disk: Dictionary = snapshot(path)
    if not disk.get("ok",false) or not disk.get("exists",false) or disk.get("hash")!=expected.get("hash"):
        return {"ok":false,"reason":"NO_VALID_DISK_CREDITS"}
    var s: Dictionary = disk["state"]
    var j: Dictionary = _journal(s)
    var prepared: Dictionary = Debit.new().call("prepare",s,j["claims"],tx_id,currency,amount)
    if not prepared.get("ok",false):
        return prepared
    var result: Dictionary = _commit_state(path,disk,prepared["state"],"")
    if result.get("ok",false):
        result["tx_id"] = tx_id
    return result

func card_state_projection(s: Dictionary) -> Dictionary:
    var j: Dictionary = _journal(s)
    if j.is_empty():
        return {"ok":false,"reason":"INVALID_RECEIPTS"}
    return CardState.new().call("project",s,j["claims"])

# Infrastructure only; no formal gameplay caller, no reward/repair/cost authority.
func commit_local_card_state(path: String, expected: Dictionary, tx_id: Variant, instance_id: Variant, op: String, fields: Dictionary) -> Dictionary:
    if not _same_disk(path,expected):
        return {"ok":false,"reason":"STALE_DISK"}
    var disk: Dictionary = snapshot(path)
    if not disk.get("ok",false) or not disk.get("exists",false) or disk.get("hash")!=expected.get("hash"):
        return {"ok":false,"reason":"NO_VALID_DISK_CARD"}
    var s: Dictionary = disk["state"]
    var j: Dictionary = _journal(s)
    var prepared: Dictionary = CardState.new().call("prepare",s,j["claims"],tx_id,instance_id,op,fields)
    if not prepared.get("ok",false):
        return prepared
    return _commit_state(path,disk,prepared["state"],"")

func equipment_projection(s: Dictionary) -> Dictionary:
    return Equipment.new().call("project",s,card_state_projection(s))

# Scratch-only infrastructure. No actual guide/GM/server or gameplay caller authorized.
func commit_local_equipment_fixture(path: String, expected: Dictionary, tx_id: Variant, op: String, fields: Dictionary) -> Dictionary:
    var parent: String = path.get_base_dir()
    if path.simplify_path()!=path or path.get_file()!="signin.json" or parent.get_base_dir()!=OS.get_user_data_dir() or not parent.get_file().begins_with("A10W_SMOKE_"):
        return {"ok":false,"reason":"EQUIPMENT_REAL_WRITE_BLOCKED"}
    if not _same_disk(path,expected):
        return {"ok":false,"reason":"STALE_DISK"}
    var disk: Dictionary = snapshot(path)
    if not disk.get("ok",false) or not disk.get("exists",false) or disk.get("hash")!=expected.get("hash"):
        return {"ok":false,"reason":"NO_VALID_DISK_STATE"}
    var s: Dictionary = disk["state"]
    var prepared: Dictionary = Equipment.new().call("prepare",s,card_state_projection(s),tx_id,op,fields)
    if not prepared.get("ok",false):
        return prepared
    return _commit_state(path,disk,prepared["state"],"")

func _commit_state(path: String, expected: Dictionary, next: Dictionary, receipt_key: String) -> Dictionary:
    if not _valid_state(next) or not currency_status(next).get("ok",false) or not card_state_projection(next).get("ok",false) or not equipment_projection(next).get("ok",false):
        return {"ok":false,"reason":"INVALID_COMMIT_STATE"}
    if not _same_disk(path,expected):
        return {"ok":false,"reason":"STALE_DISK"}
    var dir: String = path.get_base_dir()
    if DirAccess.make_dir_recursive_absolute(dir) != OK:
        return {"ok":false,"reason":"SAVE_DIRECTORY_FAILED"}
    var suffix: String = ".a10s-%d-%d" % [OS.get_process_id(),Time.get_ticks_usec()]
    var tmp: String = path+suffix+".tmp"
    if FileAccess.file_exists(tmp):
        return {"ok":false,"reason":"TEMP_COLLISION"}
    var f: FileAccess = FileAccess.open(tmp,FileAccess.WRITE)
    if f == null:
        return {"ok":false,"reason":"TEMP_OPEN_FAILED"}
    f.store_string(JSON.stringify(next,"  "))
    f.flush()
    var err: int = f.get_error()
    f.close()
    if err != OK:
        DirAccess.remove_absolute(tmp)
        return {"ok":false,"reason":"TEMP_WRITE_FAILED"}
    var verified: Dictionary = snapshot(tmp)
    if not bool(verified.get("ok",false)) or verified.get("state") != JSON.parse_string(JSON.stringify(next)) or not _same_disk(path,expected):
        DirAccess.remove_absolute(tmp)
        return {"ok":false,"reason":"TEMP_VERIFY_OR_STALE"}
    # Keep an exact local preimage on each successful attempt, never upload it.
    if bool(expected.get("exists",false)):
        var backup: String = path+suffix+".bak"
        if FileAccess.file_exists(backup) or DirAccess.copy_absolute(path,backup) != OK or FileAccess.get_sha256(backup) != str(expected["hash"]):
            DirAccess.remove_absolute(tmp)
            return {"ok":false,"reason":"BACKUP_FAILED"}
    if not _same_disk(path,expected):
        DirAccess.remove_absolute(tmp)
        return {"ok":false,"reason":"STALE_BEFORE_RENAME"}
    # Never delete the old save before renaming; no copy-over fallback.
    if DirAccess.rename_absolute(tmp,path) != OK:
        DirAccess.remove_absolute(tmp)
        return {"ok":false,"reason":"RENAME_FAILED"}
    var after: Dictionary = snapshot(path)
    if not bool(after.get("ok",false)) or after.get("hash") != verified.get("hash"):
        return {"ok":false,"reason":"POSTCOMMIT_UNCERTAIN_REOPEN_REQUIRED"}
    return {"ok":true,"snapshot":after,"receipt_key":receipt_key}

func summary(s: Dictionary) -> Dictionary:
    var j: Dictionary = _journal(s)
    if j.is_empty():
        return {"ok":false,"reason":"INVALID_RECEIPTS"}
    var totals: Dictionary = {}
    for row in j["claims"].values():
        var key: String = "%d:%d" % [int(row["runtime_type"]),int(row["item_id"])]
        totals[key] = int(totals.get(key,0))+int(row["quantity"])
    return {"ok":true,"receipt_count":j["claims"].size(),"receipt_quantities":totals,"scope":"LOCAL_SIGNIN_RECEIPTS_ONLY","owned_instances":false,"spendable":false}
