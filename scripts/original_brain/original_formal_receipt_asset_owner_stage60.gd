extends RefCounted
# Local earned-asset projection. The persisted A10S journal is the sole authority.
# Never merge GM/server IDs, assign current HP, or expose mutable asset references.
const Receipt = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner = preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Index = preload("res://scripts/original_brain/original_card_fabao_form_live_index_stage29.gd")
const Attributes = preload("res://scripts/original_brain/original_full_catalog_attributes_stage57.gd")
const Partition = preload("res://scripts/original_brain/original_master_item_partition_stage7.gd")
const Items = preload("res://scripts/original_brain/original_scitem_port_stage7.gd")
const Bus = preload("res://scripts/original_brain/original_event_dispatcher.gd")
const ID_BASE: int = 1000000000
const MAX_TOTAL: int = 2147483647
var _owner: RefCounted
var _index: RefCounted
var _items: RefCounted
var _record: RefCounted
var _chip_rows: Dictionary = {}
var _provenance: Dictionary = {}
var _status: Dictionary = {"ok":false,"reason":"NOT_LOADED"}

func close() -> void:
    if _index != null:
        _index.call("close_quarantine")
    if _owner != null:
        _owner.call("close_isolated")
    _owner = null
    _index = null
    _items = null
    _record = null
    _chip_rows.clear()
    _provenance.clear()
    _status = {"ok":false,"reason":"CLOSED"}

func _fail(reason: String) -> Dictionary:
    close()
    _status = {"ok":false,"reason":reason,"master_blocked":14,"spendable":false}
    return status()

# Source schedule has exactly one card per card receipt, quantity one.
# Reserve a date/step-derived numeric namespace ONLY inside this local projection.
func local_card_id(year: int, month: int, step: int) -> int:
    if year < 1 or year > 9999 or month < 1 or month > 12 or step < 1 or step > 31:
        return 0
    return ID_BASE + ((year-1)*12+month-1)*31+step

func load_receipt_snapshot(snapshot: Dictionary) -> Dictionary:
    close()
    if snapshot.get("ok") != true or typeof(snapshot.get("state")) != TYPE_DICTIONARY:
        return _fail("SAVE_SNAPSHOT_INVALID")
    var s: Dictionary = snapshot["state"]
    if not snapshot.get("exists",false) and not s.is_empty():
        return _fail("ABSENT_SNAPSHOT_HAS_STATE")
    var validator: RefCounted = Receipt.new()
    if snapshot.get("exists",false) and not validator.call("_valid_state",s):
        return _fail("SAVE_SCHEMA_INVALID")
    var journal: Dictionary = validator.call("_journal",s)
    if journal.is_empty() or not validator.call("currency_status",s).get("ok",false):
        return _fail("RECEIPT_JOURNAL_INVALID")
    var card_state: Dictionary = validator.call("card_state_projection",s)
    if not card_state.get("ok",false):
        return _fail("CARD_STATE_JOURNAL_INVALID")
    var equipment: Dictionary = validator.call("equipment_projection",s)
    if not equipment.get("ok",false):
        return _fail("EQUIPMENT_JOURNAL_INVALID")
    var claims: Dictionary = journal["claims"]
    var keys: Array = claims.keys()
    keys.sort()
    var cards: Array = []
    var totals: Dictionary = {}
    var gold: int = 0
    var money: int = 0
    var catalog: RefCounted = Catalog.new()
    for key in keys:
        var row: Dictionary = claims[key]
        var typ: int = int(row["runtime_type"])
        var cid: int = int(row["item_id"])
        var qty: int = int(row["quantity"])
        if typ == 0:
            var level: int = int(row["config_item_level"])
            var iid: int = local_card_id(int(row["year"]),int(row["month"]),int(row["step"]))
            if qty != 1 or iid == 0 or _provenance.has(iid) or not catalog.call("base_card",cid,level).get("ok",false):
                return _fail("CARD_RECEIPT_UNSUPPORTED")
            # Local genesis level from config, not a received server m_level.
            var persisted: Dictionary = card_state["cards"][iid]
            var card_row: Dictionary = {"m_card_id":cid,"m_card_inst_id":iid,"m_level":persisted["m_level"],"m_slots":[]}
            for field in ["m_exp","m_NowHp"]:
                if persisted.has(field):
                    card_row[field] = persisted[field]
            cards.append(card_row)
            _provenance[iid] = str(key)
        elif typ == 2:
            totals[cid] = int(totals.get(cid,0))+qty
            if int(totals[cid]) > MAX_TOTAL:
                return _fail("ITEM_TOTAL_OVERFLOW")
        elif typ == 3:
            money += qty
        elif typ == 4:
            gold += qty
        else:
            return _fail("REWARD_TYPE_NOT_CERTIFIED")
        if gold > MAX_TOTAL or money > MAX_TOTAL:
            return _fail("CURRENCY_TOTAL_OVERFLOW")
    var rows: Array = []
    var ids: Array = totals.keys()
    ids.sort()
    for cid in ids:
        rows.append({"m_item_id":int(cid),"m_quantity":int(totals[cid])})
    var partition: RefCounted = Partition.new()
    if not partition.call("configure"):
        return _fail("PARTITION_CONFIG_UNAVAILABLE")
    var split: Dictionary = partition.call("partition_original_items",rows)
    if not split.get("valid",false) or not split.get("unknown_config_ids",[]).is_empty():
        return _fail("ITEM_PARTITION_INVALID")
    for row in split["chips"]:
        _chip_rows[int(row["m_item_id"])] = int(row["m_quantity"])
    _items = Items.new()
    if not _items.call("configure",split["items"],Bus.new()) or not _items.call("on_loaded_once"):
        return _fail("SCITEM_LOAD_FAILED")
    _record = Record.new()
    _owner = Owner.new()
    _index = Index.new()
    if not _owner.call("open_isolated",_record):
        return _fail("OWNER_OPEN_FAILED")
    var bag: Array = equipment.get("bag",[])
    if equipment.get("present",false):
        cards = equipment["cards"]
    if not _owner.call("stage_full_catalog_subset",cards,bag,[]).get("ok",false) or not _owner.call("run_source_onloaded_subset").get("ok",false):
        return _fail("OWNER_LOAD_FAILED")
    if not _index.call("attach_full_catalog_readonly",_record,_owner):
        return _fail("INDEX_ATTACH_FAILED")
    _status = {"ok":true,"scope":"LOCAL_SIGNIN_EARNED_ASSETS_ONLY","receipt_count":claims.size(),"cards":cards.size(),"item_kinds":split["items"].size(),"chip_kinds":_chip_rows.size(),"earned_gold":gold,"earned_money":money,"card_state_transactions":card_state["transaction_count"],"equipment_authorized":false,"equipment_transactions":equipment["transaction_count"],"equipment_count":equipment["fabaos"],"equipment_authority":"UNVERIFIED_LOCAL_RESPONSE_ONLY","spendable":false,"server_authority":false,"master_blocked":14}
    return status()

func status() -> Dictionary:
    return _status.duplicate(true)

func card_ids() -> Array:
    if not _status.get("ok",false):
        return []
    var ids: Array = _provenance.keys()
    ids.sort()
    return ids

func card(instance_id: int) -> Dictionary:
    if not _status.get("ok",false) or not _provenance.has(instance_id):
        return {"ok":false,"reason":"LOCAL_INSTANCE_NOT_FOUND"}
    var row: Dictionary = _index.call("card_by_inst_id",instance_id)
    if row.is_empty():
        return {"ok":false,"reason":"INDEX_QUERY_FAILED"}
    var attrs: Dictionary = Attributes.new().call("read_attributes",_index,instance_id,null,0.0,0.0)
    var result: Dictionary = {"ok":true,"instance_id":instance_id,"card_id":row["m_card_id"],"level":row["m_level"],"receipt_key":_provenance[instance_id],"base_hp":row["hp"],"base_att":row["att"],"base_def":row["def"],"attributes":attrs,"current_hp_status":"UNKNOWN","level_origin":"LOCAL_SIGNIN_CONFIG","authority":"LOCAL_RECEIPT_DERIVED","spendable":false}
    if row.has("m_exp"):
        result["m_exp"] = row["m_exp"]
        result["level_origin"] = "LOCAL_CARD_STATE_JOURNAL"
    if row.has("m_NowHp"):
        result["m_NowHp"] = row["m_NowHp"]
        result["current_hp_status"] = "LOCAL_CARD_STATE_JOURNAL"
    return result

func item_quantity(item_id: int) -> Dictionary:
    if not _status.get("ok",false):
        return {"ok":false,"reason":"LOCAL_ASSET_UNAVAILABLE"}
    if _chip_rows.has(item_id):
        return {"ok":true,"kind":"CHIP_PARTITION_ONLY","earned_quantity":_chip_rows[item_id],"spendable":false}
    var row: Variant = _items.call("get_item_by_id",item_id)
    if row == null:
        return {"ok":false,"reason":"NOT_IN_EARNED_ITEMS"}
    return {"ok":true,"kind":"SCITEM","earned_quantity":_items.call("get_item_num",item_id),"spendable":false}

# Explicitly unverified response projection, returned as a detached copy.
func equipment(instance_id: int) -> Dictionary:
    if not _status.get("ok",false):
        return {"ok":false,"reason":"LOCAL_ASSET_UNAVAILABLE"}
    var row: Dictionary = _index.call("fabao_by_inst_id",instance_id)
    if row.is_empty():
        return {"ok":false,"reason":"LOCAL_EQUIPMENT_NOT_FOUND"}
    return {"ok":true,"instance_id":instance_id,"fabao":row.duplicate(true),"location":_index.call("owner_of_fabao",instance_id).duplicate(true),"authority":"UNVERIFIED_LOCAL_RESPONSE_ONLY","gameplay_authorized":false}

# A11B: Detached, configuration-independent instance detail projection.
# The renderer is separately qualified; a valid data projection is not live authorization.
func owned_detail(instance_id: int) -> Dictionary:
    var result: Dictionary = card(instance_id)
    if not result.get("ok",false): return result
    if not result.get("attributes",{}).get("ok",false):
        return {"ok":false,"reason":"ATTRIBUTES_UNAVAILABLE"}
    var raw: Dictionary = _index.call("card_by_inst_id",instance_id)
    var catalog: RefCounted = Catalog.new()
    var cfg: Dictionary = catalog.call("config","Cards",int(result["card_id"]))
    var desc: Dictionary = catalog.call("config","CardDesc",int(result["card_id"]))
    if cfg.is_empty() or desc.is_empty() or not desc.get("slotList") is Dictionary:
        return {"ok":false,"reason":"CARD_DETAIL_CONFIG_UNAVAILABLE"}
    var rules: Dictionary = desc["slotList"]
    var slots: Array = []
    var by_slot: Dictionary = {}
    for item in raw["m_slots"]:
        var idx: int = int(item["m_slot_idx"])
        var fb: Dictionary = item["m_fabao"]
        var loc: Dictionary = _index.call("owner_of_fabao",int(fb["m_fabao_inst_id"]))
        if by_slot.has(idx) or loc.get("where")!="EQUIPPED" or loc.get("card")!=instance_id or loc.get("slot")!=idx:
            return {"ok":false,"reason":"DETAIL_SLOT_OWNERSHIP_MISMATCH"}
        by_slot[idx]=fb.duplicate(true)
    for n in range(1,7):
        var key: String = "$n:"+str(n)
        if not rules.has(key): continue
        var rule: Dictionary = rules[key]
        var fb: Dictionary = by_slot.get(n-1,{})
        slots.append({"slot":n-1,"source_rule":rule.duplicate(true),"open":int(result["level"])>=int(rule["level_req"]),"equipped":not fb.is_empty(),"fabao":fb})
        by_slot.erase(n-1)
    if not by_slot.is_empty(): return {"ok":false,"reason":"DETAIL_UNMAPPED_SLOT"}
    result["config"]=cfg
    result["desc"]=desc
    result["slots"]=slots
    result["equipped_count"]=raw["m_slots"].size()
    result["mode"]="LOCAL_INSTANCE_DETAIL_READONLY"
    result["live_player"]=false
    result["gameplay_authorized"]=false
    result["master_blocked"]=14
    result["renderer_qualified"]=int(result["card_id"])==156502004 and int(result["equipped_count"])==0
    return result.duplicate(true)

# A11F: bag + equipped, matching UIFabaoList.CreateNewFabaoInfos. No exposed aliases.
func equipment_rows() -> Dictionary:
    if not _status.get("ok",false) or _index==null or _owner==null or not _index.call("_state_ok"):
        return {"ok":false,"reason":"EQUIPMENT_INDEX_UNAVAILABLE","rows":[]}
    var ids: Array=[]
    for fb in _owner.get("_bag"):
        ids.append(int(fb["m_fabao_inst_id"]))
    for c in _owner.get("_cards"):
        for slot in c["m_slots"]:
            ids.append(int(slot["m_fabao"]["m_fabao_inst_id"]))
    if ids.size()!=int(_status.get("equipment_count",-1)):
        return {"ok":false,"reason":"EQUIPMENT_COUNT_MISMATCH","rows":[]}
    var seen: Dictionary={}
    var rows: Array=[]
    var catalog: RefCounted=Catalog.new()
    for iid in ids:
        if seen.has(iid): return {"ok":false,"reason":"EQUIPMENT_DUPLICATE","rows":[]}
        seen[iid]=true
        var row: Dictionary=equipment(iid)
        if not row.get("ok",false): return {"ok":false,"reason":"EQUIPMENT_QUERY_FAILED","rows":[]}
        var loc: Dictionary=row["location"]
        var fb: Dictionary=row["fabao"]
        var cfg: Dictionary=catalog.call("config","Fabaos",int(fb["m_fabao_id"]))
        if cfg.is_empty() or loc.get("where","") not in ["BAG","EQUIPPED"]:
            return {"ok":false,"reason":"EQUIPMENT_CONFIG_OR_LOCATION","rows":[]}
        row["config"]=cfg
        row["host_name"]=""
        row["host_color"]=""
        if loc["where"]=="EQUIPPED":
            var host: Dictionary=_index.call("card_by_inst_id",int(loc["card"]))
            if host.is_empty(): return {"ok":false,"reason":"EQUIPMENT_HOST_MISSING","rows":[]}
            var host_cfg: Dictionary=catalog.call("config","Cards",int(host["m_card_id"]))
            if host_cfg.is_empty(): return {"ok":false,"reason":"EQUIPMENT_HOST_CONFIG","rows":[]}
            row["host_name"]=str(host_cfg["name"])
            row["host_color"]=str(host_cfg["color"])
        rows.append(row)
    return {"ok":true,"rows":rows.duplicate(true),"gameplay_authorized":false,"master_blocked":14}
