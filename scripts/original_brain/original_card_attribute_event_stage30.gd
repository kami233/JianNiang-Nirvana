extends RefCounted
# A9P: source callback projection, not a real UI or another inventory owner.
# Reads the A9N isolated owner aliases, computes with the A9L source fixture port.
const Buff = preload("res://scripts/original_brain/original_card_form_buff_rehearsal_stage26.gd")
const Owner = preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Bus = preload("res://scripts/original_brain/original_event_dispatcher.gd")
const CARD_EVENT = "Event_Card_Changed"
const FORM_EVENT = "Event_Form_Changed"
const BAG_EVENT = "Event_FabaoList_Changed"
var _owner: RefCounted
var _record: RefCounted
var _bus: RefCounted
var _buff: RefCounted = Buff.new()
var _leases: Array = []
var _selected: int = 0
var _detail_inst: int = -1
var _main_inst: int = -1
var _active: bool = false
var _projection: Dictionary = {}
var _counts: Dictionary = {"form":0,"protect":0,"form_main":0,"enhance":0,"ignored_form":0,"unused_card":0}
var _error: String = ""
var _journal: Array = []

func _safe() -> bool:
    return _active and _record != null and _record.get("m_info") == null and not bool(_record.call("is_packet_bound")) and _owner != null and not bool(_owner.call("can_bind_master"))

func open_projection(record: RefCounted, owner: RefCounted, selected: int, detail_inst: int, main_inst: int) -> bool:
    if _active or record == null or owner == null or record.get_script() != Record or owner.get_script() != Owner:
        return false
    if record.get("m_info") != null or bool(record.call("is_packet_bound")) or selected < 0 or selected > 15:
        return false
    if (owner.call("status") as Dictionary).get("phase", "") != "ISOLATED_SUBSET_LOADED_REAL_MASTER_BLOCKED":
        return false
    _owner = owner
    _record = record
    _selected = selected
    _detail_inst = detail_inst
    _main_inst = main_inst
    _bus = Bus.new()
    _active = true
    _error = ""
    _journal.clear()
    _counts = {"form":0,"protect":0,"form_main":0,"enhance":0,"ignored_form":0,"unused_card":0}
    _projection.clear()
    _listen(CARD_EVENT, Callable(self, "_on_card"))
    _listen(FORM_EVENT, Callable(self, "_on_form"))
    _listen(BAG_EVENT, Callable(self, "_on_bag"))
    return refresh_projection(null)

func _listen(event: String, cb: Callable) -> void:
    _leases.append([event, int(_bus.call("add_listener", event, cb))])

func _forms_snapshot() -> Dictionary:
    # Runtime form maps are 1-based. A9L input rows use zero-based string keys.
    var forms: Dictionary = {}
    for idx in range(16):
        var slots: Dictionary = _owner.call("runtime_form", idx + 1)
        var rows: Array = []
        for pos in range(1, 7):
            var inst: int = int(slots.get(pos, -1))
            if inst <= 0:
                continue
            var card: Dictionary = _owner.call("card_alias", inst)
            if card.is_empty():
                _error = "MISSING_FORM_CARD"
                return {}
            rows.append({"inst_id":inst,"card_id":int(card["m_card_id"])})
        forms[str(idx)] = rows
    return forms

func _card_using_in_fixture(inst: int) -> bool:
    # SCForm.IsCardUsing returns index 0..N or false; Lua zero is truthy.
    # No expedition state supplied: this rehearsal covers normal form only.
    for idx in range(16):
        var form: Dictionary = _owner.call("runtime_form", idx + 1)
        for pos in range(1, 7):
            if int(form.get(pos, -1)) == inst:
                return true
    return false

func refresh_projection(idx: Variant = null) -> bool:
    if not _safe():
        return false
    # UISelectForm.UpdateUISelectForm: if idx and idx ~= self.m_form_idx return.
    if idx != null and int(idx) != _selected:
        _counts["ignored_form"] += 1
        return true
    var forms: Dictionary = _forms_snapshot()
    if not _error.is_empty():
        return false
    var new_view: Dictionary = {}
    for entry in forms[str(_selected)]:
        var inst: int = int(entry["inst_id"])
        var card: Dictionary = _owner.call("card_alias", inst)
        if not card.has("m_NowHp"):
            _error = "MISSING_CURRENT_HP_NO_DEFAULT"
            return false
        var p: Dictionary = _buff.call("preview_source_card_hp", int(card["m_card_id"]), inst, int(card["m_level"]), card["m_slots"], forms, _selected)
        if not bool(p.get("ok", false)):
            _error = str(p.get("reason", "BUFF_FAILED"))
            return false
        var stats: Dictionary = p["source_buff"]
        # UISelectForm.lua lines 125-127. Never write m_NowHp.
        var max_hp: int = int(float(card["hp"]) * (1.0 + float(stats["hp_max"])) * (1.0 + float(stats["hp_max_relation"])))
        var powers: Dictionary = {}
        for slot in card["m_slots"]:
            var gear: Dictionary = slot["m_fabao"]
            powers[str(gear["m_fabao_inst_id"])] = int(gear["power"])
        new_view[inst] = {"max_hp":max_hp,"now_hp":card["m_NowHp"],"compose_fit":p["compose_fit_count"],"buff":stats,"gear_power_observed":powers}
    _projection = new_view
    _counts["form"] += 1
    _journal.append({"kind":"ATTRIBUTE_PROJECTION_COMPUTED","selected_form":_selected,"rows":new_view.duplicate(true),"actual_UI":false})
    return true

func _on_card(args: Variant) -> void:
    if not _safe() or typeof(args) != TYPE_INT:
        return
    var inst: int = int(args)
    _journal.append({"kind":CARD_EVENT,"arg":inst})
    if _card_using_in_fixture(inst):
        if not refresh_projection(null):
            _error = "CARD_EVENT_PROJECTION_FAILED " + _error
    else:
        _counts["unused_card"] += 1
    # SCCardDesc.OnCardListChanged -> UpdateUICardProtect(true), not ShowDesc.
    if inst == _detail_inst:
        _counts["protect"] += 1
    # SCFormMain.OnCardChanged only for its own maincard.
    if inst == _main_inst:
        _counts["form_main"] += 1
    # SCFabaoEnhance listens to BOTH event names; this is a callback intent.
    _counts["enhance"] += 1

func _on_form(args: Variant) -> void:
    if not _safe():
        return
    _journal.append({"kind":FORM_EVENT,"arg":args})
    if not refresh_projection(args):
        _error = "FORM_EVENT_PROJECTION_FAILED " + _error

func _on_bag(args: Variant) -> void:
    if not _safe():
        return
    _journal.append({"kind":BAG_EVENT,"arg":args})
    _counts["enhance"] += 1

# Events are passed only by the smoke harness after its isolated fixture mutation.
# A9O's actual mutation/index regression runs separately; no guessed stage29 API.
func replay_source_event(event: String, arg: Variant) -> bool:
    if not _safe() or not [CARD_EVENT,FORM_EVENT,BAG_EVENT].has(event):
        return false
    if typeof(arg) != TYPE_INT and not (event == FORM_EVENT and arg == null):
        return false
    return bool(_bus.call("dispatch_event", event, arg)) and _error.is_empty()

func snapshot() -> Dictionary:
    return {"view":_projection.duplicate(true),"counts":_counts.duplicate(true),"journal":_journal.duplicate(true),"error":_error,"actual_ui":false,"real_hp_write":false,"master_blocked":14,"active":_active}

func close_projection() -> void:
    for entry in _leases:
        _bus.call("remove_listener", entry[0], entry[1])
    _leases.clear()
    _bus = null
    _owner = null
    _record = null
    _active = false

func can_release_master() -> bool:
    return false
