extends "res://scripts/original_brain/original_master_unified_startup_stage46.gd"

# Only private fixtures. Sidecar fields are not actual global components.
const IntervalGate = preload("res://scripts/original_brain/original_master_interval_gate_stage47.gd")
const BASE0 = {"m_christmas_begin_time":"m_christmas_begin_time", "m_christmas_end_time":"m_christmas_end_time", "m_christmas_mask":"m_christmas_mask", "m_country_fight_times":"m_country_fight_times", "m_yzb":"m_yuanzhengbi", "m_expedition_rob_times":"m_explition_rob_times"}
const BASE1 = ["m_rob_times", "m_rob_times_restore_left", "m_get_vip_card", "m_is_get_today_gold", "m_next_explition_card_type", "m_MyExplitionInfo", "m_trade_infos", "m_MyId"]
var _interval_base: Dictionary = {}
var _interval_active: Dictionary = {}
var _icon_list: Array = []
var _repair_intents: Array = []
var _wait_maintain: Array = []
var _intervals: Array = []
var _deferred_calls: Array = []
var _search_events: Array = []
var _option_speed: int = 1
var _alias_ready: bool = false

func _uint(v: Variant, max_value: int = 4294967295) -> bool:
    return typeof(v) == TYPE_INT and v >= 0 and v <= max_value

func _extra_valid(packet: Dictionary) -> bool:
    for k in ["m_christmas_begin_time", "m_christmas_end_time", "m_next_explition_card_type", "m_continue_charge_begin_time", "m_continue_charge_end_time"]:
        if typeof(packet.get(k)) != TYPE_STRING: return false
    for k in ["m_country_fight_times", "m_yuanzhengbi", "m_explition_rob_times", "m_rob_times", "m_rob_times_restore_left", "m_MyId", "m_search_times", "m_GetGoldMask"]:
        if not _uint(packet.get(k)): return false
    for k in ["m_get_vip_card", "m_is_get_today_gold"]:
        if typeof(packet.get(k)) != TYPE_BOOL: return false
    for k in ["m_christmas_mask", "m_icon_list"]:
        if not (packet.get(k) is Array): return false
        for v in packet[k]:
            if not _uint(v): return false
    for k in ["m_MyExplitionInfo", "m_trade_infos", "m_hatch_info", "m_continuecharge_info", "m_maintain_data", "m_waitmaintain_data"]:
        if not (packet.get(k) is Dictionary): return false
    if not (packet["m_MyExplitionInfo"].get("m_info") is Array) or not (packet["m_trade_infos"].get("m_trade_info") is Array): return false
    var h: Dictionary = packet["m_hatch_info"]
    if not _uint(h.get("m_target_item_id")) or not _uint(h.get("m_quantity"), 65535) or not _uint(h.get("m_begin_time")): return false
    var c: Dictionary = packet["m_continuecharge_info"]
    if not _uint(c.get("m_continuecharge_num")) or not _uint(c.get("m_cur_day")) or not (c.get("m_chargeinfo") is Array): return false
    for row in c["m_chargeinfo"]:
        if not (row is Dictionary) or not _uint(row.get("m_charged_num")) or not (row.get("misCanGet") is Array): return false
        for v in row["misCanGet"]:
            if typeof(v) != TYPE_BOOL: return false
    for k in ["m_maintain_data", "m_waitmaintain_data"]:
        if not (packet[k].get("m_cards") is Array): return false
        for row in packet[k]["m_cards"]:
            if not (row is Dictionary) or not _uint(row.get("m_card_inst_id")): return false
            if k == "m_maintain_data":
                if not _uint(row.get("m_slot"),255) or not _uint(row.get("m_remain_second")) or not _uint(row.get("m_Hp_Init_")): return false
            else:
                if typeof(row.get("m_slot_opened")) != TYPE_BOOL or not _uint(row.get("m_idx"),255): return false
    return not packet.has("m_speed_fight") or packet["m_speed_fight"] == null or typeof(packet["m_speed_fight"]) == TYPE_INT

func prepare_interval_fixture(packet: Dictionary, option_speed: int = 1, account_failure: bool = false) -> bool:
    if _phase != "UNCONFIGURED": return _fail("PREPARE_ONCE_ONLY")
    if not IntervalGate.new().call("valid_fixture") or not _extra_valid(packet): return _preflight_fail("INTERVAL_PACKET_OR_GATE")
    if not super.prepare_fixture(packet, account_failure): return false
    _option_speed = option_speed
    # The parent validated all these structures. Replace only redundant private
    # copies with references to the already-cloned root; no caller alias.
    _owner.set("_cards", _wire["m_card_set"]["m_cards"])
    _owner.set("_bag", _wire["m_fabao_set"]["m_fabaos"])
    _owner.set("_forms_wire", _wire["m_form_set"]["m_forms"])
    var pw: Dictionary = _pure.get("_wire")
    pw["m_counters"] = _wire["m_fight_counter_set"]["m_fight_counters"]
    pw["m_mails"] = _wire["m_mail_box"]["m_mails"]
    pw["m_cardbook_damagestatus"] = _wire["m_cardbook_damagestatus"]
    # Keep the two packed book tables in their validated Lua-keyed representation.
    var rw: Dictionary = _remaining.get("_wire")
    rw["m_tasks"] = _wire["m_task_set"]["m_tasks"]
    rw["m_activities"] = _wire["m_activity_set"]["m_activities"]
    for k in ROOT_KEYS.slice(5): rw[k] = _wire[k]
    var token: int = int(_bus.call("add_listener", "Event_SearchTimes_Changed", Callable(self,"_observe_search")))
    if token <= 0: return _preflight_fail("SEARCH_LISTENER")
    _tokens["Event_SearchTimes_Changed"] = token
    _alias_ready = true
    return true

# Reject bypass of the additional packet validation.
func prepare_fixture(_packet: Dictionary, _account_failure: bool = false) -> bool:
    return _fail("USE_PREPARE_INTERVAL_FIXTURE")

func _observe_search(args: Variant) -> void:
    _search_events.append({"value":_wire["m_search_times"],"completed":_models_done.duplicate(),"nil_args":args == null})
    _trace.append(["INTERVAL_EVENT","Event_SearchTimes_Changed"])

func _defer(call_name: String, args: Array = []) -> void:
    _deferred_calls.append([call_name,args])
    _trace.append(["EXTERNAL_NOT_EXECUTED",call_name])

func _apply_gap(index: int) -> bool:
    _intervals.append(index)
    _trace.append(["INTERVAL_VISITED",index])
    match index:
        0:
            _defer("DeskTop.setZOrder",[-2])
            for k in BASE0: _interval_base[k] = _wire[BASE0[k]]
        1:
            # Lua 0 is truthy. Input fallback is a decoded private option, not actual options.
            var speed: Variant = _wire.get("m_speed_fight")
            if speed == null: speed = _option_speed
            _wire["m_speed_fight"] = speed
            _defer("OptionManager.SetOption.SaveOption",[str(speed)])
            for k in BASE1: _interval_base[k] = _wire[k]
            _icon_list = _wire["m_icon_list"]
            _defer("GIconList.UpdateIconData")
            _defer("GSociatyInfo.Event_SociatyClearSociatyData")
            var charge: Dictionary = _wire["m_continuecharge_info"]
            _interval_active["continueChargeInfo"] = charge["m_chargeinfo"].duplicate(true)
            _interval_active["continueChargeNum"] = charge["m_continuecharge_num"]
            _interval_active["continueCurDay"] = charge["m_cur_day"]
        4:
            for k in ["m_continue_charge_begin_time", "m_continue_charge_end_time"]: _interval_active[k] = _wire[k]
            _interval_base["m_hatch_info"] = _wire["m_hatch_info"]
        9:
            _defer("GPlay.ResetRoleImg")
        13:
            # Source setter writes the existing m_info and dispatches nil.
            var search_times: int = int(_wire["m_search_times"])
            var info: Dictionary = _record.get("m_info")
            info["m_search_times"] = search_times
            if not _record.call("dispatch_event","Event_SearchTimes_Changed"): return false
            _interval_base["getGoldMask"] = _wire["m_GetGoldMask"]
        14:
            for row in _wire["m_maintain_data"]["m_cards"]:
                _repair_intents.append([int(row["m_slot"])+1,row["m_card_inst_id"],row["m_remain_second"],row["m_Hp_Init_"],true])
            _defer("SCRepair.UpdatePosMsg",_repair_intents.duplicate(true))
            for row in _wire["m_waitmaintain_data"]["m_cards"]:
                _wait_maintain.append({"m_card_inst_id":row["m_card_inst_id"],"m_slot_opened":row["m_slot_opened"],"m_idx":row["m_idx"]})
            for call_name in ["TaskNotice","SignInNotice","DailyTaskNotice","UpdateMainBtnList","Guide conditional calls","RemoveSession","GetAnnouncement if not reconnect","AskForSync","ENTER_FOREGROUND_SYNC"]: _defer(call_name)
        _:
            _trace.append(["PREBOUND_OR_GROUPED_NOT_INDEPENDENT",index])
    return true

func run_once() -> bool:
    if not _alias_ready or _phase != "PREPARED_PRIVATE" or _guard.call("is_packet_bound") or not is_same(_record.get("m_info"), _wire): return _fail("NOT_PREPARED_OR_ALREADY_CONSUMED")
    _phase = "RUNNING_PRIVATE"
    if not _apply_gap(0): return _run_fail("INTERVAL_0")
    if not _record.call("set_icon_before_onloaded", _wire["m_icon"]): return _run_fail("SET_ICON")
    _trace.append(["PRIVATE_SET_ICON", _wire["m_icon"]])
    if not _base.call("rehearse_onloaded_once"): return _run_fail("SCBaseInfo:" + str(_base.get("last_error")))
    _done("SCBaseInfo")
    if not _apply_gap(1): return _run_fail("INTERVAL_1")
    if not _item.call("on_loaded_once"): return _run_fail("SCItem")
    _done("SCItem")
    if not _apply_gap(2): return _run_fail("INTERVAL_2")
    if not _chip.call("on_loaded_once"): return _run_fail("SCChip")
    _done("SCChip")
    if not _apply_gap(3): return _run_fail("INTERVAL_3")
    if not _recipe.call("on_loaded_once"): return _run_fail("SCRecipe")
    _done("SCRecipe")
    if not _apply_gap(4): return _run_fail("INTERVAL_4")
    if not _pure.call("load_next", "SCFightCounter"): return _run_fail("SCFightCounter")
    _done("SCFightCounter")
    if not _apply_gap(5): return _run_fail("INTERVAL_5")
    if not _remaining.call("load_next", "SCFightStar"): return _run_fail("SCFightStar")
    _done("SCFightStar")
    if not _apply_gap(6): return _run_fail("INTERVAL_6")
    # A9N exposes one contiguous three-model call, not three independent calls.
    # Its actual event order is verified below; no fake intermediate returns.
    var result: Dictionary = _owner.call("run_source_onloaded_subset")
    if not result.get("ok", false): return _run_fail("SCCard_SCFabao_SCForm")
    _models_done.append_array(["SCCard", "SCFabao", "SCForm"])
    _trace.append(["OWNER_SUBSET_RETURNED", ["SCCard", "SCFabao", "SCForm"]])
    if not _apply_gap(7): return _run_fail("INTERVAL_7")
    if not _apply_gap(8): return _run_fail("INTERVAL_8")
    if not _apply_gap(9): return _run_fail("INTERVAL_9")
    if not _remaining.call("load_next", "SCTask"): return _run_fail("SCTask")
    _done("SCTask")
    if not _apply_gap(10): return _run_fail("INTERVAL_10")
    if not _pure.call("load_next", "SCMail"): return _run_fail("SCMail")
    _done("SCMail")
    if not _apply_gap(11): return _run_fail("INTERVAL_11")
    if not _remaining.call("load_next", "SCActive"): return _run_fail("SCActive")
    _done("SCActive")
    if not _apply_gap(12): return _run_fail("INTERVAL_12")
    if not _pure.call("load_next", "SCBook"): return _run_fail("SCBook")
    _done("SCBook")
    if not _apply_gap(13): return _run_fail("INTERVAL_13")
    if not _pure.call("load_next", "SCBattle"): return _run_fail("SCBattle")
    _done("SCBattle")
    if not _apply_gap(14): return _run_fail("INTERVAL_14")
    var expected: Array = [EVENTS[0], EVENTS[1]]
    for i in range(76): expected.append(EVENTS[2])
    expected.append_array(EVENTS.slice(3))
    if _models_done != ORDER or _events != expected or _event_states.has("unexpected_args") or _guard.call("is_packet_bound"): return _run_fail("OBSERVED_SEQUENCE_OR_GUARD_DRIFT")
    if _search_events.size() != 1 or _intervals.size() != 15: return _run_fail("INTERVAL_EVENT_COUNT")
    _phase = "COMPLETE_INTERVAL_PRIVATE_ONLY"
    last_error = ""
    return true

func report() -> Dictionary:
    var r: Dictionary = super.report()
    # No entire original interval is claimed complete.
    r.erase("source_intervals_not_executed")
    r["source_intervals_not_fully_executed"] = 15
    r["intervals_visited"] = _intervals.duplicate()
    var partial: Array = []
    for i in [0,1,4,13,14]:
        if _intervals.has(i): partial.append(i)
    r["source_intervals_partial"] = partial
    r["search_events"] = _search_events.duplicate(true)
    r["base_fields"] = _interval_base.duplicate(true)
    r["active_fields"] = _interval_active.duplicate(true)
    r["repair_intents"] = _repair_intents.duplicate(true)
    r["wait_maintain_projection"] = _wait_maintain.duplicate(true)
    r["deferred_calls"] = _deferred_calls.duplicate(true)
    return r

func close_fixture() -> bool:
    if not super.close_fixture(): return false
    _interval_base = {}
    _interval_active = {}
    _icon_list = []
    _repair_intents = []
    _wait_maintain = []
    _alias_ready = false
    return true
