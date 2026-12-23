extends SceneTree

func _fail(msg: String, code: int) -> void:
    push_error("R0.7F_SMOKE_FAIL: " + msg)
    quit(code)

func _load_json(path_value: String) -> Dictionary:
    if not FileAccess.file_exists(path_value):
        return {}
    var f: FileAccess = FileAccess.open(path_value, FileAccess.READ)
    if f == null:
        return {}
    var v: Variant = JSON.parse_string(f.get_as_text())
    return v if typeof(v) == TYPE_DICTIONARY else {}

func _find_id(m: Dictionary, node_id: String) -> Dictionary:
    var raw: Variant = m.get("nodes", [])
    if typeof(raw) != TYPE_ARRAY:
        return {}
    for item in raw:
        if typeof(item) == TYPE_DICTIONARY:
            var d: Dictionary = item
            if str(d.get("id","")) == node_id:
                return d
    return {}

func _initialize() -> void:
    var cat := _load_json("res://legacy_ui/generated/CATALOG.json")
    if cat.is_empty():
        _fail("catalog missing", 41)
        return
    var total: int = int(cat.get("ui_blueprints", 0))
    if total < 300:
        _fail("too few compiled UI blueprints: %d" % total, 42)
        return

    var p := _load_json("res://legacy_ui/generated/PlayerInfo/UIPlayerInfo.final.json")
    if p.is_empty():
        _fail("PlayerInfo final manifest missing", 43)
        return

    var ok := _find_id(p, "idOk")
    var rect: Dictionary = ok.get("godot_rect", {})
    if abs(float(rect.get("x",0.0)) - 432.0) > 0.1:
        _fail("idOk X mismatch", 44)
        return
    if abs(float(rect.get("y",0.0)) - 667.5) > 0.1:
        _fail("idOk Y mismatch", 45)
        return

    print("R0.7F_SMOKE_PASS")
    print("ui_blueprints=", total)
    print("pages=", cat.get("pages",0), " cells=", cat.get("cells",0),
          " subpanels=", cat.get("subpanels",0), " bases=", cat.get("bases",0))
    quit(0)
