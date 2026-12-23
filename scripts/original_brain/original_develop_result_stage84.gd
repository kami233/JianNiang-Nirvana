extends Control
signal close_requested
const Develop=preload("res://scripts/original_brain/original_formal_develop_preview_stage77.gd")
const BODY="res://legacy_res/UIFont/fzzy.ttf"
const TITLE="res://legacy_res/UIFont/a11g2/30haohan.fnt"
const LEVEL="res://legacy_res/UIFont/a11g2/20fangzheng.fnt"
var missing: Array[String]=[]
var body_font: Font
var title_font: Font
var level_font: Font
var rows: Array[Control]=[]
var values: Array=[]
var old_level: int
var new_level: int
var halo: TextureRect
var started: bool=false
var reveal: Tween
var rotation_tween: Tween
func _font(path: String) -> Font:
    var f: Font=load(path) as Font if ResourceLoader.exists(path) else null
    if f==null and not missing.has(path): missing.append(path)
    return f
func _tex(rel: String) -> Texture2D:
    var path: String="res://legacy_res/"+rel
    var t: Texture2D=load(path) as Texture2D if ResourceLoader.exists(path) else null
    if t==null and not missing.has(rel): missing.append(rel)
    return t
func _node(p: Control,id: String,xy: Vector2,wh: Vector2) -> Control:
    var n:=Control.new()
    n.name=id; n.position=xy; n.size=wh; n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    p.add_child(n)
    return n
func _sprite(p: Control,id: String,rel: String,at: Vector2,anchor: Vector2=Vector2(0.5,0.5),factor: float=1.0) -> TextureRect:
    var n:=TextureRect.new()
    n.name=id; n.texture=_tex(rel); n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; n.stretch_mode=TextureRect.STRETCH_SCALE; n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    if n.texture!=null: n.size=n.texture.get_size()*factor
    n.position=at-n.size*anchor
    p.add_child(n)
    return n
func _label(p: Control,id: String,txt: String,at: Vector2,fs: int,col: String,anchor: Vector2=Vector2(0.5,0.5),font: Font=null) -> Label:
    var n:=Label.new()
    n.name=id; n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    n.add_theme_font_override("font",font if font!=null else body_font)
    n.add_theme_font_size_override("font_size",fs); n.add_theme_color_override("font_color",Color(col))
    n.text=txt
    p.add_child(n)
    n.size=n.get_combined_minimum_size()
    n.position=at-n.size*anchor
    return n
func _button(p: Control,id: String,rel: String,at: Vector2,wh: Vector2,action: Callable) -> TextureButton:
    var n:=TextureButton.new()
    n.name=id; n.texture_normal=_tex(rel); n.ignore_texture_size=true; n.stretch_mode=TextureButton.STRETCH_SCALE; n.size=wh; n.position=at-wh*0.5
    n.pressed.connect(action); p.add_child(n)
    return n
func _panel(p: Control,id: String,xy: Vector2,wh: Vector2,rel: String) -> Control:
    var n: Control=_node(p,id,xy,wh)
    var bg:=NinePatchRect.new(); bg.name="idPanelBackground"; bg.texture=_tex(rel); bg.size=wh; bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
    if bg.texture!=null:
        var margin: Vector2=bg.texture.get_size()/3.0
        bg.set_patch_margin(SIDE_LEFT,int(margin.x)); bg.set_patch_margin(SIDE_RIGHT,int(margin.x))
        bg.set_patch_margin(SIDE_TOP,int(margin.y)); bg.set_patch_margin(SIDE_BOTTOM,int(margin.y))
    n.add_child(bg); return n
func _portrait(p: Control,id: String,xy: Vector2,cfg: Dictionary,lv: int,dev: int) -> Control:
    var n: Control=_node(p,id,xy,Vector2(110,110))
    var color: String=str(cfg["color"])
    _sprite(n,"idBack","UIPlay/110x110card.png",Vector2(55,55))
    _sprite(n,"idGround","UIPlay/bj-"+color+".png",Vector2(55,55))
    _sprite(n,"idHeadImage","Fabaos/MiniFabaos/"+str(cfg["c_icon"])+".png",Vector2(55,55))
    var strip: TextureRect=_sprite(n,"idKaiFaLevelDi","UIIcon/kf_level_di.png",Vector2(5,80),Vector2(0,1))
    for i in range(6):
        var star: TextureRect=_sprite(strip,"idKaiFaLevel"+str(i+1),"UIIcon/kf_level_star.png",Vector2(0,strip.size.y-12*i),Vector2(0,1)); star.visible=i<dev
    _sprite(n,"idColor","UIIcon/iconKuang/equie-"+color+".png",Vector2(55,55))
    _sprite(n,"idType","UIIcon/EquipType/elem-"+str(cfg["element_type"])+".png",Vector2(107,3),Vector2(1,0))
    _label(n,"idLevel",str(lv),Vector2(18,96),20,"FFFFFF",Vector2(0.5,0.5),level_font)
    var gz: int=int(str(int(cfg["id"])).substr(6,1))
    var g: Label=_label(n,"idGaiZaoLevel","+"+str(gz),Vector2(105,96),20,"FFFFFF",Vector2(1,0.5),level_font); g.visible=gz>0
    return n
func _value(p: Dictionary) -> String:
    if p.get("kind","")=="": return "0"
    return String.num(float(p["value"]),8).trim_suffix(".0")+("%" if p["percent"] else "")
func configure(cfg: Dictionary,fb: Dictionary,final_level: int) -> bool:
    var port: RefCounted=Develop.new()
    if not port.call("load_source"): return false
    old_level=int(fb.get("m_enchant_level",-1)); new_level=final_level
    if old_level<0 or new_level<=old_level or new_level>6 or int(cfg.get("id",0))!=int(fb.get("m_fabao_id",-1)) or cfg.get("element_type","") in ["xb","yb","tb"]: return false
    for i in range(1,4):
        var pid: int=int(fb.get("m_enchant_prop_id"+str(i),-1))
        var a: Dictionary=port.call("property",pid,old_level)
        var b: Dictionary=port.call("property",pid,new_level)
        if a.is_empty() or b.is_empty(): return false
        var title: String="" if pid==0 else str(port.get("ui").get("source_buff_text",{}).get(a["kind"],""))
        values.append({"title":title,"old":_value(a),"new":_value(b)})
    name="NativeModal_FabaoEnchantResult_A11O4"; size=Vector2(640,1138); mouse_filter=Control.MOUSE_FILTER_STOP; z_index=11
    body_font=_font(BODY); title_font=_font(TITLE); level_font=_font(LEVEL)
    _panel(self,"idScreenCover",Vector2.ZERO,size,"UIPlay/screencover.png")
    var panel: Control=_panel(self,"idResultPanel",Vector2(51.5,369),Vector2(537,400),"UIPlay/kb-scale.png")
    _sprite(panel,"idBottomDecor","UIPlay/kb-scale_zs.png",Vector2(268.5,390),Vector2(0.5,1))
    halo=_sprite(panel,"idEffect","UIPlay/CardUpgrade/halo.png",Vector2(268.5,-20)); halo.pivot_offset=halo.size*0.5; halo.z_index=3
    var title_sprite: TextureRect=_sprite(panel,"idResultTitle","UIPlay/EquipList/text-fumoshengji.png",Vector2(268.5,-20)); title_sprite.z_index=4
    var hidden_title: Label=_label(panel,"idHiddenTitle","进阶成功",Vector2(268.5,0),30,"FFFFFF",Vector2(0.5,0.5),title_font); hidden_title.hide()
    var content: Control=_node(panel,"idContent",Vector2(26,-30),Vector2(450,380))
    var pair: Control=_node(content,"idPair",Vector2(0,90),Vector2(450,90))
    _portrait(pair,"idFabao",Vector2(70,-20),cfg,int(fb["m_level"]),old_level)
    _portrait(pair,"idNewFabao",Vector2(280,-20),cfg,int(fb["m_level"]),new_level)
    var col: String=str({"white":"BDFFF1","green":"66FE0A","blue":"02DEFF","purple":"FD6BFF","orange":"FFD94A"}.get(cfg["color"],"BDFFF1"))
    _sprite(pair,"idArrow","UIPlay/CardUpgrade/arrow-result.png",Vector2(235,35))
    _label(pair,"idName",str(cfg["name"]),Vector2(125,105),26,col)
    _label(pair,"idNewName",str(cfg["name"]),Vector2(335,105),26,col)
    for i in range(3):
        var row: Control=_node(content,"idProp"+str(i+1),Vector2(50,260+30*i),Vector2.ZERO)
        var v: Dictionary=values[i]
        _label(row,"idTypeStr",v["title"],Vector2(10,0),25,"FFD15F",Vector2(0,0.5))
        _label(row,"idValue",v["old"],Vector2(210,0),24,"FFFBF0")
        _sprite(row,"idArrow","UIPlay/CardUpgrade/arrow-result.png",Vector2(260,0))
        _label(row,"idNewValue",v["new"],Vector2(320,0),25,"9BE651")
        row.modulate.a=0; rows.append(row)
    var ok: TextureButton=_button(panel,"idGetPrize","UIPlay/btn-1-nor.png",Vector2(268.5,362),Vector2(174,68),func(): close_requested.emit())
    ok.texture_pressed=_tex("UIPlay/btn-1-sel.png"); ok.texture_disabled=_tex("UIPlay/btn-1-dis.png")
    # Source Normal text has no independent offset. Use the full button box;
    # configure() runs before the modal enters the tree, so do not anchor
    # this label using the pre-tree minimum size of the shaped bitmap text.
    var caption:=Label.new()
    caption.name="idText"; caption.mouse_filter=Control.MOUSE_FILTER_IGNORE
    caption.add_theme_font_override("font",title_font)
    caption.add_theme_font_size_override("font_size",30)
    caption.add_theme_color_override("font_color",Color("FFFFFF"))
    caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    caption.text="确 定"
    ok.add_child(caption)
    caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return missing.is_empty()
func start_reveal() -> void:
    if started or not is_inside_tree(): return
    started=true
    reveal=create_tween().set_parallel(true)
    for i in range(3): reveal.tween_property(rows[i],"modulate:a",1.0,0.4).set_delay(0.6*i)
    rotation_tween=create_tween(); rotation_tween.tween_property(halo,"rotation_degrees",200000.0,1000.0)
func report() -> Dictionary:
    return {"old":old_level,"new":new_level,"values":values.duplicate(true),"started":started,"missing":missing.duplicate(),"gameplay_authorized":false,"master_blocked":14}
