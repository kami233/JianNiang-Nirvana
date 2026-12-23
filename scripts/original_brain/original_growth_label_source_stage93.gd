extends "res://scripts/original_brain/original_formal_cardtabs_readonly_stage64.gd"
# Application.lua: CCLabelTTF:setDefaultFontName("Res/UIFont/fzzy.ttf")
# Growth-only bridge: preserve explicit BMFont paths and all geometry/size/color.
const GROWTH_BODY_FONT: String = "UIFont/fzzy.ttf"
func _label(parent: Control, id: String, value: String, xy: Vector2, wh: Vector2, fs: int, col: String, font_rel: String = "", centered: bool = false) -> Label:
    var resolved: String = GROWTH_BODY_FONT if font_rel.is_empty() else font_rel
    var n: Label = super._label(parent,id,value,xy,wh,fs,col,resolved,centered)
    var f: Font = n.get_theme_font("font")
    var actual: String = f.resource_path if f != null else ""
    var ok: bool = n.has_theme_font_override("font") and actual == "res://legacy_res/"+resolved and n.get_theme_font_size("font_size") == fs
    if not ok:
        push_error("93FONT_BIND_FAIL "+id+" expected="+resolved+" actual="+actual)
    if OS.get_environment("JN_O13_STAGE93FONT_AUDIT")=="1":
        print("93FONT_BIND "+JSON.stringify({"scope":get_script().resource_path,"id":id,"text":value,"font":actual,"requested":font_rel,"resolved":resolved,"size":n.get_theme_font_size("font_size"),"expected_size":fs,"ok":ok}))
    return n
