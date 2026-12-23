extends SceneTree

func _initialize() -> void:
    var p: String="res://legacy_ui/main_shell_blueprint.json"
    if not FileAccess.file_exists(p):
        _fail("blueprint missing");return
    var f: FileAccess=FileAccess.open(p,FileAccess.READ)
    var parsed=JSON.parse_string(f.get_as_text())
    if typeof(parsed)!=TYPE_DICTIONARY:
        _fail("blueprint invalid");return
    var bp: Dictionary=parsed
    var nodes: Array=bp.get("nodes",[])
    if nodes.size()<10:
        _fail("too few nodes");return

    var buttons: int=0
    var sprites: int=0
    for value in nodes:
        var n: Dictionary=value
        var kind: String=str(n.get("kind",""))
        if kind=="button":
            buttons+=1
            var asset: String=str(n.get("asset_normal",""))
            if not asset.is_empty() and asset != "UIPlay/1px.png" and not ResourceLoader.exists("res://legacy_res/"+asset):
                _fail("missing button asset "+asset);return
        elif kind=="sprite":
            sprites+=1
            var asset2: String=str(n.get("asset",""))
            if not asset2.is_empty() and not ResourceLoader.exists("res://legacy_res/"+asset2):
                _fail("missing sprite asset "+asset2);return

    if buttons<8:
        _fail("too few buttons");return

    print("R0.7C1_SHELL_SMOKE_PASS")
    print("nodes=",nodes.size())
    print("buttons=",buttons)
    print("sprites=",sprites)
    quit(0)

func _fail(reason: String) -> void:
    push_error("R0.7C1_SHELL_SMOKE_FAIL: "+reason)
    quit(31)
