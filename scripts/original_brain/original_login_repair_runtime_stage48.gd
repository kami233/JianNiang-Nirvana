extends "res://scripts/original_brain/original_expedition_attribute_stage36.gd"
# Source login restoration is not the maintenance reply. Keep manual tick from A9Q.
var _login_restored: bool = false
var _login_trace: Array = []
var _login_error: String = ""
var _shared_exp_alias: bool = false

func open_login_repair(record: RefCounted, owner: RefCounted, bus: RefCounted, expedition: Dictionary, vip: int) -> bool:
    if _active or owner == null or record == null or bus == null or vip < 0 or vip > 12 or not is_same(owner.get("_bus"),bus): return false
    # A9V's inherited guild fixture starts at source defaults, not an asserted live guild.
    if not super.open_expedition_fixture(record,owner,0,0,{}): return false
    if not apply_decoded_expedition(9002001,expedition):
        close_fixture()
        return false
    _exp_info = expedition
    _shared_exp_alias = true
    _vip = vip
    # Replace adapter-only bus; the source SCRepair itself does not register these UI observers.
    for lease in _leases: _bus.call("remove_listener",lease[0],lease[1])
    _leases.clear()
    _bus = bus
    _leases.append([HP_EVENT,int(_bus.call("add_listener",HP_EVENT,Callable(self,"_on_hp")))])
    _leases.append([MAINTAIN_EVENT,int(_bus.call("add_listener",MAINTAIN_EVENT,Callable(self,"_on_maintain")))])
    if int(_leases[0][1]) <= 0 or int(_leases[1][1]) <= 0:
        close_fixture()
        return false
    # Literal SCRepair.OnActivate initial slot fields (no hpInit/rate before UpdatePosMsg).
    for slot in _maintain:
        slot.erase("m_Hp_Init_")
        slot.erase("m_hpAddS")
    _login_trace = [["PRIVATE_REPAIR_OPEN_AFTER_BATTLE","SOURCE_ACTIVATION_NOT_EXECUTED"],["EXPEDITION_SNAPSHOT_ALIAS"],["SCOPED_VIEW_OBSERVERS"]]
    _login_error = ""
    return true

func restore_login(active_rows: Array, wait_rows: Array) -> bool:
    if not _exp_safe() or not _exp_known or _login_restored or not _login_error.is_empty(): return false
    # New fence: supported distinct slots and known cards; validate before any HP write.
    var slots: Dictionary = {}
    var cards: Dictionary = {}
    var waiting: Dictionary = {}
    for row in active_rows:
        if not (row is Dictionary) or not _uint(row.get("m_slot"),4) or not _uint(row.get("m_card_inst_id")) or not _uint(row.get("m_remain_second")) or not _uint(row.get("m_Hp_Init_")):
            _login_error = "BAD_ACTIVE_ROW"; return false
        var inst: int = int(row["m_card_inst_id"])
        if slots.has(row["m_slot"]) or (inst != 0 and (cards.has(inst) or _card(inst).is_empty())):
            _login_error = "DUPLICATE_OR_UNKNOWN_ACTIVE"; return false
        slots[row["m_slot"]] = true
        if inst != 0: cards[inst] = true
    var next_wait: Array = []
    for row in wait_rows:
        if not (row is Dictionary) or not _uint(row.get("m_idx"),4) or not _uint(row.get("m_card_inst_id")) or typeof(row.get("m_slot_opened")) != TYPE_BOOL:
            _login_error = "BAD_WAIT_ROW"; return false
        if waiting.has(row["m_idx"]) or (int(row["m_card_inst_id"]) != 0 and _card(int(row["m_card_inst_id"])).is_empty()):
            _login_error = "DUPLICATE_OR_UNKNOWN_WAIT"; return false
        waiting[row["m_idx"]] = true
        next_wait.append({"m_card_inst_id":row["m_card_inst_id"],"m_slot_opened":row["m_slot_opened"],"m_idx":row["m_idx"]})
    var plans: Array = []
    for row in active_rows:
        var plan: Dictionary = _plan_slot(row) # original A9Q formula + A9V attributes
        if plan.is_empty():
            _login_error = "SOURCE_REPAIR_PLAN_UNAVAILABLE"; return false
        plans.append(plan)
    # Master: active slots first, one by one; then replace whole wait table in wire order.
    for plan in plans:
        var slot: Dictionary = plan["slot"]
        _maintain[int(slot["m_pos"])] = slot
        if plan.has("hp") and not _set_hp(int(slot["m_card_inst_id"]),int(plan["hp"])):
            _login_error = "HP_WRITE_FAILED"; return false
        _login_trace.append(["UpdatePosMsg",int(slot["m_pos"])+1,slot["m_card_inst_id"],slot["m_remain_second"],slot["m_Hp_Init_"],true])
    _wait = next_wait
    _login_trace.append(["Assign:m_waitmaintain_data",_wait.size()])
    # Diagnostic projection only: no MAINTAIN_EVENT or HP_EVENT from login restore.
    if not refresh_view():
        _login_error = "VIEW_PROJECTION_FAILED"; return false
    _login_restored = true
    return true

# The login queue is an ordered replacement, not guaranteed to be five dense rows.
# Do not run the inherited maintenance response merge against this representation.
func apply_decoded_maintenance_reply(_code: int, _maintain_rows: Array, _wait_rows: Array) -> bool:
    return false

func sync_decoded_rows(rows: Array) -> bool:
    if not _login_restored: return false
    return super.sync_decoded_rows(rows)

func manual_tick(session_pending: bool, repair_ui_open: bool, anim_state: Dictionary = {}) -> Array:
    if not _login_restored: return []
    return super.manual_tick(session_pending,repair_ui_open,anim_state)

func login_report() -> Dictionary:
    var r: Dictionary = snapshot()
    r["restored"] = _login_restored
    r["login_error"] = _login_error
    r["login_trace"] = _login_trace.duplicate(true)
    r["vip"] = _vip
    r["expedition_alias"] = _shared_exp_alias
    return r

func close_fixture() -> void:
    # A9V clears its private snapshot in-place. Detach shared root first.
    if _shared_exp_alias: _exp_info = {}
    _shared_exp_alias = false
    _login_restored = false
    super.close_fixture()
    _maintain = []
    _wait = []
    _view = {}
