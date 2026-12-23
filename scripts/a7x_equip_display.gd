extends Control
# A7X: bind ONLY original UICardDesc.UseComposeView() three time-line text owners.
# No invented equipment, no game-progression rules. Existing A7W F5 stays intact.
const STATE_PATH: String = "res://a7r_sandbox/player_state.json"
const CONFIG_PATH: String = "res://legacy_ui/a7x_equip_contract.json"
const CARD_ID: int = 156502004
var ui: Control
var cfg: Dictionary = {}
var elapsed: float = 0.0
var applied_key: String = ""
var evidence: Dictionary = {}

func configure(target: Control) -> void:
    name = "A7X_ORIGINAL_EQUIP_TEXT_BINDER"
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    ui = target
    cfg = _read_json(CONFIG_PATH)
    if str(cfg.get("scope", "")) != "CERTIFIED_ORIGINAL_CLIENT_NINGHAI":
        push_error("A7X source equip contract missing")
        return
    set_process(true)
    print("A7X_EQUIP_BINDER_READY original idZhuangbei_zi_A_01..03 only")

func _read_json(path: String) -> Dictionary:
    if not FileAccess.file_exists(path):
        return {}
    var obj: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
    return obj as Dictionary if typeof(obj) == TYPE_DICTIONARY else {}

func _owned(state: Dictionary) -> Dictionary:
    for raw in (state.get("card_instances", []) as Array):
        if typeof(raw) != TYPE_DICTIONARY:
            continue
        var card: Dictionary = raw as Dictionary
        if int(card.get("m_card_id", 0)) == CARD_ID and int(card.get("m_card_inst_id", 0)) > 0:
            return card
    return {}

func source_values(state: Dictionary) -> Dictionary:
    var card: Dictionary = _owned(state)
    var gear: Variant = card.get("equipment", {})
    var items: Array = []
    if typeof(gear) == TYPE_DICTIONARY:
        var d: Dictionary = gear as Dictionary
        if d.has("slots"):
            var raw_slots: Variant = d["slots"]
            if typeof(raw_slots) == TYPE_ARRAY:
                items = raw_slots as Array
            else:
                return {"error":"EQUIPMENT_SLOTS_SCHEMA_NOT_CERTIFIED"}
        elif d.is_empty():
            items = []
        else:
            # No silent assumptions about the original GCard equipment structure.
            return {"error":"EQUIPMENT_DICTIONARY_SCHEMA_NOT_CERTIFIED"}
    elif typeof(gear) == TYPE_ARRAY:
        items = gear as Array
    else:
        return {"error":"EQUIPMENT_SCHEMA_NOT_CERTIFIED"}
    var slotlist: Array = cfg.get("slotlist",[]) as Array
    var count: int = slotlist.size()
    if count == 0:
        return {"error":"SOURCE_SLOT_LIST_EMPTY"}
    var known_equips: Dictionary = cfg.get("attested_fabao",{}) as Dictionary
    var special_ids: Array = cfg.get("special_ids",[]) as Array
    var used: Dictionary = {}
    var sum_rate: float = 0.0
    var fit: int = 0
    var has_special: bool = false
    for raw in items:
        if typeof(raw) != TYPE_DICTIONARY:
            return {"error":"EQUIPMENT_ROW_NOT_GCARD_SHAPE"}
        var row: Dictionary = raw as Dictionary
        if not row.has("m_slot_idx") or typeof(row.get("m_fabao")) != TYPE_DICTIONARY:
            return {"error":"EQUIPMENT_ROW_NOT_GCARD_SHAPE"}
        var idx: int = int(row.get("m_slot_idx",-1))
        if idx < 0 or idx >= count or used.has(str(idx)):
            return {"error":"EQUIPMENT_SLOT_INVALID_OR_DUPLICATE"}
        used[str(idx)] = true
        var fabao: Dictionary = row["m_fabao"] as Dictionary
        var equip_id: int = int(fabao.get("m_fabao_id",0))
        var record: Dictionary = known_equips.get(str(equip_id),{}) as Dictionary
        if record.is_empty() or not fabao.has("rate"):
            return {"error":"UNKNOWN_EQUIP_OR_RATE_MISSING_NEEDS_ORIGINAL_CONFIG","equip_id":equip_id}
        var rate: float = float(fabao.get("rate",0))
        if rate < 0.0 or rate > 1.0:
            return {"error":"SOURCE_RATE_OUT_OF_RANGE"}
        sum_rate += rate  # SCCard.GetFabaosRate (sums instances' rate)
        var expected_type: String = str((slotlist[idx] as Dictionary).get("type",""))
        if str(record.get("element_type","")) == expected_type:
            fit += 1  # UIFabaoBase.UpdateElemActive
        if special_ids.has(equip_id):
            has_special = true
    var base: float = float(cfg.get("slot_effect_val",0)) * 100.0
    var shown: float = base if fit == 0 or fit == count else base * float(fit)/float(count)
    var bonus: String = str(cfg.get("slot_effect_label","")) + str(int(floor(shown))) + "% ("+str(fit)+"/"+str(count)+")"
    var special: String = str(cfg.get("special_first_item_name",""))
    return {"status":"SOURCE_OWNED_EQUIP_DISPLAY","owned":not card.is_empty(),
        "rate":str(sum_rate*100.0).trim_suffix(".0")+"%", # simple display, original numeric rate*100
        "bonus":bonus,"special":special,"special_active":has_special,
        "fit":fit,"total":count,"rate_total":sum_rate}

func _bind(fx: Control, node_name: String, text_value: String, grey: bool) -> bool:
    var owner: Control = fx.call("_original_node",node_name) as Control
    if not is_instance_valid(owner):
        return false
    var label: Label = owner.find_child("A7J_LuaBound_"+node_name,false,false) as Label
    if label == null:
        if not bool(fx.call("bind_source_text",node_name,text_value,25,-120.0,350.0,42.0,grey,false)):
            return false
        label = owner.find_child("A7J_LuaBound_"+node_name,false,false) as Label
    if label == null:
        return false
    label.text = text_value
    label.add_theme_color_override("font_color",Color("a8a8a8") if grey else Color("ffd15f"))
    label.set_meta("a7x_source_owner",node_name)
    return true

func update_now() -> Dictionary:
    if ui == null or not is_instance_valid(ui) or int(ui.get("current_page")) != 3:
        return {"status":"NO_GEAR_PAGE"}
    var effects: Array = ui.get("_fx_nodes") as Array
    if effects.size() != 2 or not is_instance_valid(effects[1]):
        return {"status":"ORIGINAL_GEAR_FX_NOT_READY"}
    var fx: Control = effects[1] as Control
    var state: Dictionary = _read_json(STATE_PATH)
    var d: Dictionary = source_values(state)
    if d.has("error"):
        push_error("A7X " + str(d.get("error")))
        return d
    var key: String = str(fx.get_instance_id()) + ":" + JSON.stringify(d)
    if key == applied_key:
        return evidence
    var a: bool = _bind(fx,"idZhuangbei_zi_A_01",str(d.get("rate","")),false)
    var b: bool = _bind(fx,"idZhuangbei_zi_A_02",str(d.get("bonus","")),int(d.get("fit",0))==0)
    var c: bool = _bind(fx,"idZhuangbei_zi_A_03",str(d.get("special","")),not bool(d.get("special_active",false)))
    evidence = {"status":"BOUND_TO_ORIGINAL_TIMELINE","first":a,"second":b,"third":c,
        "values":d,"fx_name":fx.name,"original_source_not_mutated":true}
    if a and b and c:
        applied_key = key
        print("A7X_ORIGINAL_EQUIP_FIELDS_BOUND "+JSON.stringify(evidence))
    return evidence

func _process(delta: float) -> void:
    elapsed += delta
    if elapsed < 0.18:
        return
    elapsed = 0.0
    update_now()
