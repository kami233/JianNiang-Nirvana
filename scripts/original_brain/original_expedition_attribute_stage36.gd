extends "res://scripts/original_brain/original_guild_skill_transaction_stage35.gd"
# Decoded server snapshot only. No expedition activation, selection, timers,
# network, rewards, Master binding or writes to actual player state.
var _exp_contract: Dictionary = {}
var _exp_info: Dictionary = {}
var _exp_known: bool = false
var _exp_trace: Array = []

func open_guild_transaction(_r: RefCounted, _o: RefCounted, _m: int, _g: int, _a: Dictionary) -> bool:
    return false # require explicit expedition lifecycle entry

func open_expedition_fixture(record: RefCounted, owner: RefCounted, money: int, gold: int, activity: Dictionary) -> bool:
    if _active: return false
    var cfg: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A9V_EXPEDITION_SOURCE_CONTRACT.json"))
    if not (cfg is Dictionary) or cfg.get("stage")!="A9V" or cfg.get("source_sha",{}).size()!=101: return false
    if not super.open_guild_transaction(record,owner,money,gold,activity): return false
    _exp_contract=cfg
    _exp_known=false
    _exp_info.clear()
    _exp_trace.clear()
    return true

func _exp_safe() -> bool:
    return _guild_tx_safe() and not _exp_contract.is_empty()

func _wire_row(raw: Variant, fields: Array) -> bool:
    if not (raw is Dictionary): return false
    for field in fields:
        var key: String = str(field[0])
        var kind: String = str(field[1])
        if not raw.has(key): return false
        if kind=="STRING":
            if typeof(raw[key])!=TYPE_STRING: return false
        else:
            var cap: int = 4294967295
            if kind=="UCHAR": cap=255
            elif kind=="USHORT": cap=65535
            elif kind!="UINT": return false
            if not _uint(raw[key],cap): return false
    return true

func _validate_snapshot(raw: Variant) -> bool:
    if not (raw is Dictionary) or raw.size()!=1 or not (raw.get("m_info") is Array): return false
    if raw["m_info"].size()>65535: return false
    var schema: Dictionary = _exp_contract["wire_fields"]
    var seen: Dictionary = {}
    for sea in raw["m_info"]:
        if not _wire_row(sea,schema["sea"]) or sea.size()!=schema["sea"].size()+1 or not (sea.get("m_target_cards") is Array): return false
        if sea["m_target_cards"].size()>65535: return false
        for card in sea["m_target_cards"]:
            if not _wire_row(card,schema["card"]) or card.size()!=schema["card"].size()+1 or not (card.get("m_target_fabaos") is Array): return false
            if card["m_target_fabaos"].size()>65535: return false
            # Duplicate expedition memberships make pairs() order ambiguous.
            # Fixture-only fence; source is not claimed to validate this.
            var inst: int = int(card["m_inst_id"])
            if inst==0 or seen.has(inst): return false
            seen[inst]=true
            for fabao in card["m_target_fabaos"]:
                if not _wire_row(fabao,schema["fabao"]) or fabao.size()!=schema["fabao"].size(): return false
    return true

func apply_decoded_expedition(code: int, raw: Dictionary, open_sea: Variant=null) -> bool:
    if not _exp_safe(): return false
    var codes: Dictionary = _exp_contract["codes"]
    var login: bool = code==int(codes["MyPlayerInfo"])
    if not login and code!=int(codes["SyncData"]): return false
    if open_sea!=null and (login or not _uint(open_sea)): return false
    if not _validate_snapshot(raw): return false
    # Both Master callbacks replace the whole field, not merge by sea ID.
    _exp_info=raw.duplicate(true)
    _exp_known=true
    _exp_trace.append(["Assign:m_MyExplitionInfo",code,_exp_info["m_info"].size()])
    if not login and open_sea!=null:
        _exp_trace.append(["UpdateExpedition",open_sea])
        for sea in _exp_info["m_info"]:
            if int(sea["m_sea_id"])==int(open_sea):
                _exp_trace.append(["StartTimerIntent",int(open_sea),int(sea["m_explition_left_time"])])
    return true

func expedition_using(inst: int) -> Variant:
    if not _exp_safe() or not _exp_known: return null # unknown, not source false
    var rows: Array = _exp_info["m_info"]
    for i in range(rows.size()):
        for card in rows[i]["m_target_cards"]:
            if int(card["m_inst_id"])==inst: return 100+i
    return false

func _form_using(inst: int, forms: Dictionary) -> Variant:
    var normal: Variant = super._form_using(inst,forms)
    if normal!=null: return normal # zero is a valid Lua-truthy index
    var e: Variant = expedition_using(inst)
    if typeof(e)==TYPE_INT: return e
    return null # parent nil adapter; not exposed as original false

func source_membership(inst: int) -> Dictionary:
    if not _exp_safe() or not _exp_known: return {"ok":false,"reason":"EXPEDITION_SNAPSHOT_UNKNOWN"}
    var forms: Dictionary = _forms()
    if forms.is_empty(): return {"ok":false,"reason":"FORM_SNAPSHOT_INVALID"}
    var normal: Variant = super._form_using(inst,forms)
    var expedition: Variant = expedition_using(inst)
    var using_value: Variant = normal if normal!=null else expedition
    return {"ok":true,"using":using_value,"expedition":expedition,"form_selection_blocked":typeof(expedition)==TYPE_INT,"normal_form":normal}

func _stats(card: Dictionary, forms: Dictionary, idx: Variant) -> Dictionary:
    if typeof(idx)==TYPE_INT and int(idx)>=100:
        # SCForm.GetSlotsByIndex indexes m_forms[idx+1], not expedition rows.
        # At idx>=100 and paired idx-8 both slots are absent in 16-form fixture.
        # Reuse exact talent/compose calculation with an explicitly empty pair.
        # Do not pass an invented ordinary form containing expedition members.
        var empty_pair: Dictionary = {"0":[],"8":[]}
        return super._stats(card,empty_pair,0)
    return super._stats(card,forms,idx)

func source_attributes(inst: int, skip_support: bool=false) -> Dictionary:
    if not _exp_safe() or not _exp_known: return {"ok":false,"reason":"EXPEDITION_SNAPSHOT_UNKNOWN"}
    # A9T/A9R inherit _form_using and _stats. Large expedition indices skip
    # support recursion in A9R; guild and enchant contributions stay intact.
    return super.source_attributes(inst,skip_support)

func expedition_snapshot() -> Dictionary:
    return {"ready":_exp_safe(),"known":_exp_known,"info":_exp_info.duplicate(true),"trace":_exp_trace.duplicate(true),"master_blocked":14,"real_expedition":false,"real_timer":false,"real_reward":false}

func close_fixture() -> void:
    _exp_contract.clear()
    _exp_info.clear()
    _exp_known=false
    _exp_trace.clear()
    super.close_fixture()
