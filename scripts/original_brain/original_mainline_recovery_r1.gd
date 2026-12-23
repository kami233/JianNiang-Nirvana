extends Control
# MAINLINE_RECOVERY_R1: ONLY display keys actually present in the existing A5 local save.
# No fixture levels, guessed currency, account creation, settlement, or real-player authority.
var host: Control
var fields: Dictionary={}
var labels: Dictionary={}
var source_kind: String="NO_LOCAL_A5_SAVE"
var last_fault: String=""

func _file_state() -> Dictionary:
    var path: String="user://save_v1.json"
    if not FileAccess.file_exists(path):return {}
    var f: FileAccess=FileAccess.open(path,FileAccess.READ)
    if f==null:return {}
    var parsed: Variant=JSON.parse_string(f.get_as_text())
    if parsed is Dictionary:return parsed
    last_fault="SAVE_JSON_INVALID"
    return {}

func mount_mainline_r1(main: Control) -> bool:
    if OS.get_environment("JN_MAINLINE_R1_EXPLICIT")!="1":return false
    host=main
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    z_index=157
    name="Mainline_R1_ReadonlyHud"
    var definitions: Array=[
        {"key":"money","text":"金币","x":298.0,"y":104.0},
        {"key":"energy","text":"燃料","x":90.0,"y":104.0},
        {"key":"diamonds","text":"钻石","x":337.0,"y":48.0},
    ]
    for d in definitions:
        var label: Label=Label.new()
        label.name="R1_"+str(d["key"])
        label.position=Vector2(float(d["x"]),float(d["y"]))
        label.size=Vector2(110,22)
        label.add_theme_font_size_override("font_size",14)
        label.add_theme_color_override("font_color",Color(1.0,0.92,0.75))
        label.mouse_filter=Control.MOUSE_FILTER_IGNORE
        add_child(label)
        labels[str(d["key"])]=label
    _refresh()
    print("MAINLINE_R1_HUD ",JSON.stringify(receipt_mainline_r1()))
    return true

func _refresh() -> void:
    var save: Dictionary=_file_state()
    source_kind="LOCAL_A5_SAVE_READONLY" if not save.is_empty() else "NO_LOCAL_A5_SAVE"
    fields.clear()
    for key in labels.keys():
        var label: Label=labels[key]
        if save.has(key) and (typeof(save[key])==TYPE_INT or typeof(save[key])==TYPE_FLOAT) and float(save[key])>=0.0:
            fields[key]=save[key]
            label.text=str(save[key])
        else:
            label.text="—"
    # A dash is intentional. Missing fields must not be invented or borrowed from old fixtures.

func receipt_mainline_r1() -> Dictionary:
    return {"source":source_kind,"keys":fields.keys(),"values":fields.duplicate(),"writes":0,"live_player":false,"master_blocked":14,"save_missing":source_kind=="NO_LOCAL_A5_SAVE","fault":last_fault}
