extends RefCounted
# A9Q: explicit fixture callbacks only. No scheduler, singleton, UI, network or save.
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner = preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Buff = preload("res://scripts/original_brain/original_card_form_buff_rehearsal_stage26.gd")
const Bus = preload("res://scripts/original_brain/original_event_dispatcher.gd")
const HP_EVENT = "Event_XueLiang_Changed"
const MAINTAIN_EVENT = "Event_Maintain_Changed"
const VIP_LEVELS = [0,0,1,4,6]
const SPECIAL_FORMS = ["xiandingzhan1","xiandingzhan2","yanxi","Plunder","expfb","goldfb","weixiu"]
var _record: RefCounted
var _owner: RefCounted
var _buff: RefCounted = Buff.new()
var _bus: RefCounted
var _leases: Array = []
var _active: bool = false
var _contract: Dictionary = {}
var _maintain: Array = []
var _wait: Array = []
var _events: Array = []
var _journal: Array = []
var _view: Dictionary = {}
var _refreshes: int = 0
var _selected: int = 0
var _vip: int = 0
var _form_type: String = ""
var _in_fight: bool = false
var _error: String = ""

func _safe() -> bool:
    return _active and _record != null and _owner != null and _record.get("m_info") == null and not bool(_record.call("is_packet_bound")) and not bool(_owner.call("can_bind_master")) and (_owner.call("status") as Dictionary).get("phase", "") == "ISOLATED_SUBSET_LOADED_REAL_MASTER_BLOCKED"

func open_fixture(record: RefCounted, owner: RefCounted, selected: int, vip: int) -> bool:
    if _active or record == null or owner == null or record.get_script() != Record or owner.get_script() != Owner or selected < 0 or selected > 15 or vip < 0:
        return false
    var c: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A9Q_HP_REPAIR_SYNC_SOURCE_CONTRACT.json"))
    if not (c is Dictionary) or c.get("stage", "") != "A9Q" or c.get("source_sha", {}).size() != 80:
        return false
    _contract = c
    _record = record
    _owner = owner
    _selected = selected
    _vip = vip
    _active = true
    if not _safe():
        close_fixture()
        return false
    _maintain.clear()
    _wait.clear()
    _events.clear()
    _journal.clear()
    _view.clear()
    _refreshes = 0
    _error = ""
    _form_type = ""
    _in_fight = false
    for i in range(5):
        _maintain.append(_empty_slot(i, 0, 0))
        _wait.append({"m_idx":i,"m_card_inst_id":0,"m_slot_opened":false})
    _bus = Bus.new()
    _leases.append([HP_EVENT,int(_bus.call("add_listener", HP_EVENT, Callable(self,"_on_hp")))])
    _leases.append([MAINTAIN_EVENT,int(_bus.call("add_listener", MAINTAIN_EVENT, Callable(self,"_on_maintain")))])
    return refresh_view()

func _empty_slot(pos: int, remain: int, hp_init: int) -> Dictionary:
    return {"m_pos":pos,"m_needVipLv":VIP_LEVELS[pos],"m_card_inst_id":0,"m_remain_second":remain,"m_Hp_Init_":hp_init,"m_hpAddS":0.0,"m_norTime":0,"m_cardMaxXueLiang":0}

func _uint(v: Variant, cap: int = 4294967295) -> bool:
    return typeof(v) == TYPE_INT and int(v) >= 0 and int(v) <= cap

func _card(inst: int) -> Dictionary:
    return _owner.call("card_alias", inst)

func _forms() -> Dictionary:
    var out: Dictionary = {}
    for idx in range(16):
        var rows: Array = []
        var slots: Dictionary = _owner.call("runtime_form",idx+1)
        for pos in range(1,7):
            var inst: int = int(slots.get(pos,-1))
            if inst > 0:
                var card: Dictionary = _card(inst)
                if card.is_empty():
                    return {}
                rows.append({"inst_id":inst,"card_id":int(card["m_card_id"])})
        out[str(idx)] = rows
    return out

func _form_using(inst: int, forms: Dictionary) -> Variant:
    for idx in range(16):
        for row in forms[str(idx)]:
            if int(row["inst_id"]) == inst:
                return idx
    return null # no expedition fixture; A9L nil defaults to form zero, membership still required

func _stats(card: Dictionary, forms: Dictionary, idx: Variant) -> Dictionary:
    if card.is_empty() or forms.is_empty():
        return {}
    var p: Dictionary = _buff.call("preview_source_card_hp", int(card["m_card_id"]), int(card["m_card_inst_id"]), int(card["m_level"]), card["m_slots"], forms, idx)
    if not bool(p.get("ok", false)):
        return {}
    return p["source_buff"]

# Pure arithmetic of the two explicit GetHpAttandDefNum branches; no claim that
# caller-supplied enchant aggregates are verified live. Actual repair path below
# refuses equipped fixtures until GFABAO/Levels enchant resolution is closed.
func source_helper_hp(base: float, talent: float, relation: float, equipped: bool, enchant_pct: float, enchant_flat: float) -> int:
    if equipped:
        return int(floor((base+enchant_flat)*(1.0+talent+enchant_pct+relation)))
    return int(floor(base*(1.0+talent)*(1.0+relation)))

func repair_max_hp(inst: int) -> Dictionary:
    if not _safe():
        return {"ok":false,"reason":"FENCE_CLOSED"}
    var card: Dictionary = _card(inst)
    if card.is_empty():
        return {"ok":false,"reason":"UNKNOWN_CARD"}
    if not (card["m_slots"] as Array).is_empty():
        return {"ok":false,"reason":"ENCHANT_AGGREGATES_NOT_CLOSED"}
    var forms: Dictionary = _forms()
    if forms.is_empty():
        return {"ok":false,"reason":"FORM_SNAPSHOT_INVALID"}
    var stats: Dictionary = _stats(card,forms,_form_using(inst,forms))
    if stats.is_empty():
        return {"ok":false,"reason":"SOURCE_BUFF_UNAVAILABLE"}
    var hp: int = source_helper_hp(float(card["hp"]),float(stats["hp_max"]),float(stats["hp_max_relation"]),false,0.0,0.0)
    return {"ok":hp>0,"hp":hp,"gear_branch":false}

func source_normal_time(level: int, color: String, hp: int, max_hp: int) -> int:
    # Original time equation, no invented full-heal shortcut. Fence rejects
    # unknown color/level or zero max (undefined fixture), not source branches.
    if max_hp <= 0 or level < 1 or level > 100:
        return -1
    var n_values: Dictionary = {"white":0.8,"green":0.9,"blue":1.0,"purple":1.1,"orange":1.2}
    if not n_values.has(color):
        return -1
    var t: float = 10.0
    if level > 90: t = 18.0
    elif level > 70: t = 16.0
    elif level > 50: t = 14.0
    elif level > 30: t = 12.0
    var m: float = float(max_hp-hp)/float(max_hp)
    return int(ceil((float(level)/5.0+pow(float(level)/20.0,3.0))*(float(n_values[color])*(t-9.0)/5.0)*(-1.2*m*m+3.0*m+0.1)))+10

func _set_hp(inst: int, hp: int) -> bool:
    # SCCard.SetCardNowXueLiangByInstId writes only HP, no event and no clamp.
    var card: Dictionary = _card(inst)
    if card.is_empty():
        return false
    card["m_NowHp"] = hp
    return true

func _emit(event: String) -> bool:
    _events.append(event)
    return bool(_bus.call("dispatch_event",event)) and _error.is_empty()

func _on_hp(_arg: Variant = null) -> void:
    if not refresh_view(): _error = "HP_VIEW_FAILED"

func _on_maintain(_arg: Variant = null) -> void:
    if not refresh_view(): _error = "MAINTAIN_VIEW_FAILED"

func sync_decoded_rows(rows: Array) -> bool:
    if not _safe(): return false
    # Validate decoded wire shapes only. No socket or byte-order claim.
    for raw in rows:
        if not (raw is Dictionary): return false
        if not _uint(raw.get("m_card_inst_id")) or not _uint(raw.get("m_card_NowHp")) or not _uint(raw.get("m_NowDamagedState"),255) or not _uint(raw.get("m_NowMaxHp")):
            return false
    for raw in rows:
        var inst: int = int(raw["m_card_inst_id"])
        var card: Dictionary = _card(inst)
        if card.is_empty():
            _journal.append({"kind":"SYNC_UNKNOWN_CARD_SKIPPED","inst":inst})
            continue
        card["m_NowHp"] = raw["m_card_NowHp"]
        card["m_NowDamagedState"] = raw["m_NowDamagedState"]
        _journal.append({"kind":"SYNC_KNOWN_CARD","inst":inst,"wire_max_ignored":raw["m_NowMaxHp"]})
        if not _emit(HP_EVENT): return false
    return true

func in_maintain(inst: int) -> bool:
    if not _safe() or inst == 0: return false
    for slot in _maintain:
        if int(slot["m_needVipLv"]) <= _vip and int(slot["m_card_inst_id"]) == inst:
            return true
    return false

func in_wait(inst: int) -> bool:
    if not _safe() or inst == 0: return false
    for slot in _wait:
        if bool(slot["m_slot_opened"]) and int(slot["m_card_inst_id"]) == inst:
            return true
    return false

func set_view_context(form_type: String, in_fight: bool) -> bool:
    if not _safe(): return false
    _form_type = form_type
    _in_fight = in_fight
    return true

func refresh_view() -> bool:
    if not _safe(): return false
    # UISelectForm.refCardState: guard special forms and in-fight views.
    if SPECIAL_FORMS.has(_form_type) or _in_fight: return true
    var forms: Dictionary = _forms()
    if forms.is_empty(): return false
    var new_view: Dictionary = {}
    for row in forms[str(_selected)]:
        var inst: int = int(row["inst_id"])
        var card: Dictionary = _card(inst)
        if not card.has("m_NowHp") or not card.has("m_NowDamagedState"): return false
        var stats: Dictionary = _stats(card,forms,_selected)
        if stats.is_empty(): return false
        var max_hp: int = int(float(card["hp"])*(1.0+float(stats["hp_max"]))*(1.0+float(stats["hp_max_relation"])))
        var now_hp: int = int(card["m_NowHp"])
        var state: int = 4 if in_wait(inst) or in_maintain(inst) else int(card["m_NowDamagedState"])
        # Original refCardState does this after refRepairState, even during repair.
        if now_hp == max_hp: state = 1
        new_view[inst] = {"now_hp":now_hp,"max_hp":max_hp,"display_state":state,"model_state":card["m_NowDamagedState"]}
    _view = new_view
    _refreshes += 1
    return true

func _plan_slot(raw: Dictionary) -> Dictionary:
    if not _uint(raw.get("m_slot"),4) or not _uint(raw.get("m_card_inst_id")) or not _uint(raw.get("m_remain_second")) or not _uint(raw.get("m_Hp_Init_")):
        return {}
    var pos: int = int(raw["m_slot"])
    var inst: int = int(raw["m_card_inst_id"])
    var remain: int = int(raw["m_remain_second"])
    var hp_init: int = int(raw["m_Hp_Init_"])
    var slot: Dictionary = _empty_slot(pos,remain,hp_init)
    if inst == 0: return {"slot":slot}
    var card: Dictionary = _card(inst)
    var max_row: Dictionary = repair_max_hp(inst)
    if card.is_empty() or not bool(max_row.get("ok",false)) or not card.has("m_NowHp"): return {}
    var max_hp: int = int(max_row["hp"])
    var color: String = str(_contract["fixture_colors"].get(str(card["m_card_id"]),""))
    var normal: int = source_normal_time(int(card["m_level"]),color,int(card["m_NowHp"]),max_hp)
    if normal <= 0: return {}
    var rate: float = float(max_hp-hp_init)/float(normal)
    slot["m_card_inst_id"] = inst
    slot["m_cardMaxXueLiang"] = max_hp
    slot["m_norTime"] = normal
    slot["m_hpAddS"] = rate
    # Source UpdatePosMsg does NOT clamp, unlike the tick path.
    return {"slot":slot,"hp":int(ceil(float(hp_init)+float(normal-remain)*rate))}

func apply_decoded_maintenance_reply(code: int, maintain_rows: Array, wait_rows: Array) -> bool:
    if not _safe(): return false
    if not [9004160,9004161,9004162,2].has(code): return false
    if (code == 9004160 and not wait_rows.is_empty()) or (code == 9004161 and not maintain_rows.is_empty()) or (code == 2 and (not wait_rows.is_empty() or not maintain_rows.is_empty())): return false
    # Local fence rejects ambiguous/unsupported fixtures before writes. This
    # is not a claim that the original client validates corrupted packets.
    var plans: Array = []
    var seen_slots: Dictionary = {}
    var seen_cards: Dictionary = {}
    for raw in maintain_rows:
        if not (raw is Dictionary): return false
        var plan: Dictionary = _plan_slot(raw)
        if plan.is_empty(): return false
        var slot: Dictionary = plan["slot"]
        var pos: int = int(slot["m_pos"])
        var inst: int = int(slot["m_card_inst_id"])
        if seen_slots.has(pos) or (inst != 0 and seen_cards.has(inst)): return false
        seen_slots[pos] = true
        if inst != 0: seen_cards[inst] = true
        plans.append(plan)
    var wait_seen: Dictionary = {}
    for raw in wait_rows:
        if not (raw is Dictionary) or not _uint(raw.get("m_idx"),4) or not _uint(raw.get("m_card_inst_id")) or typeof(raw.get("m_slot_opened")) != TYPE_BOOL: return false
        if wait_seen.has(raw["m_idx"]): return false
        wait_seen[raw["m_idx"]] = true
    # Combined source response: wait rows FIRST, then active maintenance.
    for raw in wait_rows:
        _wait[int(raw["m_idx"])] = raw.duplicate(true)
        _journal.append({"kind":"WAIT_ROW_UPDATED","idx":raw["m_idx"]})
    for plan in plans:
        var slot: Dictionary = plan["slot"]
        _maintain[int(slot["m_pos"])] = slot
        if plan.has("hp"):
            _set_hp(int(slot["m_card_inst_id"]),int(plan["hp"]))
        _journal.append({"kind":"MAINTAIN_ROW_UPDATED","pos":slot["m_pos"]})
    # Source callback dispatches at function tail, including OpNg (if invoked).
    return _emit(MAINTAIN_EVENT)

func manual_tick(session_pending: bool, repair_ui_open: bool, anim_state: Dictionary = {}) -> Array:
    if not _safe(): return []
    var intents: Array = []
    # One invocation is one second, regardless of dt; no live timer hooked.
    for slot in _maintain:
        var inst: int = int(slot["m_card_inst_id"])
        if inst == 0: continue
        var card: Dictionary = _card(inst)
        if card.is_empty():
            _error = "TICK_CARD_MISSING"
            return []
        if int(slot["m_remain_second"]) >= -1:
            slot["m_remain_second"] = int(slot["m_remain_second"])-1
            var hp: int = mini(int(slot["m_cardMaxXueLiang"]),int(ceil(float(slot["m_hpAddS"])+float(card["m_NowHp"]))))
            _set_hp(inst,hp)
        if int(slot["m_remain_second"]) < -1 and not session_pending:
            var pos: int = int(slot["m_pos"])
            var anim: int = int(anim_state.get(pos,0))
            if anim == 1: continue
            if repair_ui_open and anim != 2:
                intents.append({"kind":"WEIXIU_OVER_ANIMATION_INTENT","pos":pos,"inst":inst})
            else:
                intents.append({"kind":"TAKE_BACK_SESSION_INTENT","pos":pos,"inst":inst})
                session_pending = true # source shared session name suppresses later requests
    _journal.append({"kind":"MANUAL_TICK","intents":intents.duplicate(true)})
    return intents

func direct_quick_ack_projection(code: int) -> bool:
    if not _safe() or not [1,2].has(code): return false
    # SendSSQuickMaintain calls caller handler then RemoveSession, not its
    # similarly named OnSSQuickMaintain helper. No synthetic HP/queue update.
    _journal.append({"kind":"DIRECT_QUICK_CALLER_CALLBACK_INTENT","code":code,"real_cost":false,"real_session":false})
    return true

func snapshot() -> Dictionary:
    return {"active":_active,"master_blocked":14,"real_hp_write":false,"real_timer":false,"real_network":false,"real_ui":false,"maintain":_maintain.duplicate(true),"wait":_wait.duplicate(true),"events":_events.duplicate(true),"journal":_journal.duplicate(true),"view":_view.duplicate(true),"refreshes":_refreshes,"error":_error}

func close_fixture() -> void:
    if _bus != null:
        for lease in _leases:
            _bus.call("remove_listener",lease[0],lease[1])
    _leases.clear()
    _bus = null
    _record = null
    _owner = null
    _active = false

func can_release_master() -> bool:
    return false
