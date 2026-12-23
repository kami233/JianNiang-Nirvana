extends Node
# Mainline read-only adapter: no F6/F12, no lab save or pretend server authority.
# Original CardDesc source XML/Lua determines node IDs and visible labels.
const SOURCE_REL = "res://legacy_ui/a7v5_relation_source.json"
const SOURCE_GEAR = "res://legacy_ui/a7x_equip_contract.json"
const GM_FILENAME = "jn_gm_player_state_v1.json"
var ui: Control
var rel_rule: Control
var gear_rule: Control
var source_rel: Dictionary = {}
var cache: String = ""
var elapsed: float = 0.0

func _read_json(path_value: String) -> Dictionary:
    if not FileAccess.file_exists(path_value):
        return {}
    var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path_value))
    return v as Dictionary if typeof(v) == TYPE_DICTIONARY else {}

func _gm_path() -> String:
    var project_root: String = ProjectSettings.globalize_path("res://").trim_suffix("/")
    return project_root.get_base_dir().path_join("_SAVE").path_join(GM_FILENAME)

func configure(preview: Control) -> void:
    ui = preview
    source_rel = _read_json(SOURCE_REL)
    var rel_script: GDScript = load("res://scripts/a7v5_relation_formation_bridge.gd") as GDScript
    var gear_script: GDScript = load("res://scripts/a7x_equip_display.gd") as GDScript
    if rel_script == null or gear_script == null:
        push_error("A8C missing A7ZB source-rule runtime")
        return
    rel_rule = rel_script.new() as Control
    gear_rule = gear_script.new() as Control
    add_child(rel_rule)
    add_child(gear_rule)
    rel_rule.set_process(false)
    rel_rule.set_process_input(false)
    gear_rule.set_process(false)
    gear_rule.set("cfg", _read_json(SOURCE_GEAR))
    set_process(true)
    print("A10N_SIGNIN_VIRTUAL_STATE no_owned_card_lookup=true")

func _fallback_groups() -> Array:
    var rows: Array = []
    for raw in (source_rel.get("groups", []) as Array):
        var r: Dictionary = (raw as Dictionary).duplicate(true)
        r["enable"] = 0
        rows.append(r)
    return rows

func _fx(number: int) -> Control:
    if not is_instance_valid(ui) or int(ui.get("current_page")) != number:
        return null
    var effects: Array = ui.get("_fx_nodes") as Array
    if effects.size() < 2 or not is_instance_valid(effects[1]):
        return null
    return effects[1] as Control

func _detail(state: Dictionary, fx: Control) -> void:
    var result: Dictionary = {}
    if not state.is_empty() and rel_rule != null:
        result = rel_rule.call("evaluate", source_rel, state) as Dictionary
    if result.has("error"):
        push_warning("A8C player formation needs GM review: " + str(result.get("error")))
        result = {}
    var rows: Array = result.get("groups", _fallback_groups()) as Array
    var src_names: Dictionary = source_rel.get("source_card_names", {}) as Dictionary
    var cols: Dictionary = {"hp_max+":"生命", "att+":"攻击", "def+":"防御"}
    for i in range(mini(rows.size(), 3)):
        var r: Dictionary = rows[i] as Dictionary
        var cid: String = str(int(r.get("card_id", 0)))
        var value: String = str(cols.get(str(r.get("type", "")), str(r.get("type", "")))) + "+" + str(int(floor(float(r.get("val", 0)) * 100.0))) + "%"
        var texts: Array = [str(r.get("c_name", "")), value, "与[" + str(src_names.get(cid, cid)) + "]同队"]
        for col in range(3):
            var key: String = "idTujian_zi_A_" + str(24 + 3*i + col)
            var owner: Control = fx.call("_original_node", key) as Control
            if owner == null:
                continue
            var label: Label = owner.find_child("A7J_LuaBound_" + key, false, false) as Label
            if label == null:
                continue
            label.text = str(texts[col])
            label.add_theme_color_override("font_color", Color("ffd15f") if int(r.get("enable", 0)) == 1 else Color("a8a8a8"))
func _equipment(state: Dictionary, fx: Control) -> void:
    if gear_rule == null:
        return
    var fields: Dictionary = gear_rule.call("source_values", state) as Dictionary
    if fields.has("error"):
        push_warning("A8C equipment config unverified: " + str(fields.get("error")))
        return
    gear_rule.call("_bind", fx, "idZhuangbei_zi_A_01", str(fields.get("rate", "0%")), false)
    gear_rule.call("_bind", fx, "idZhuangbei_zi_A_02", str(fields.get("bonus", "")), int(fields.get("fit", 0)) == 0)
    gear_rule.call("_bind", fx, "idZhuangbei_zi_A_03", str(fields.get("special", "")), not bool(fields.get("special_active", false)))

func _process(delta: float) -> void:
    elapsed += delta
    if elapsed < 0.4:
        return
    elapsed = 0.0
    var fx: Control = _fx(int(ui.get("current_page")) if is_instance_valid(ui) else -1)
    if fx == null:
        return
    # A10N: SignIn opens UpdateUICardDesc(false), not an owned instance.
    var state: Dictionary = {}
    var signature: String = str(fx.get_instance_id()) + ":" + JSON.stringify(state)
    if signature == cache:
        return
    cache = signature
    if int(ui.get("current_page")) == 1:
        _detail(state, fx)
    elif int(ui.get("current_page")) == 3:
        _equipment(state, fx)
