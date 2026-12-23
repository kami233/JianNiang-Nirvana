extends "res://scripts/original_brain/original_formal_fabaodesc_view_stage73.gd"
# Reuse only the qualified font, texture, label, panel and link helpers from G2.
# Independent source geometry; no ordinary FabaoDesc configure or gameplay handlers.
const AssistantDetailProjectionScript=preload("res://scripts/original_brain/original_formal_assistantdesc_projection_stage74.gd")
var link_node: RichTextLabel
func configure(d: Dictionary) -> bool:
    if not d.get("ok",false) or d.get("mode","")!="CONFIG_PREVIEW": return false
    var fid: int=int(d.get("fabao_id",0))
    var canonical: Dictionary=AssistantDetailProjectionScript.new().call("project_config",fid)
    if not canonical.get("ok",false) or d!=canonical: return false
    var quality: String=str(canonical["config"].get("color",""))
    if not QUALITY.has(quality) or int(canonical["config"].get("id",0))!=fid: return false
    body_font=_font(BODY_FONT_PATH)
    title_font=_font(TITLE_FONT_PATH)
    level_font=_font(LEVEL_FONT_PATH)
    if not missing.is_empty(): return false
    bound=d.duplicate(true)
    name="NativePage_AssistantDesc_A11H"
    size=Vector2(640,1138)
    mouse_filter=Control.MOUSE_FILTER_STOP
    var cfg: Dictionary=d["config"]
    var info: Dictionary=d["info"]
    _sprite(self,"idFullBackground","UIPlay/fenjie/fenjieditu.jpg",Vector2.ZERO,size)
    _sprite(self,"idFullWinTitleBack","UIPlay/fenjie/fenjieding.png",Vector2(320,0),Vector2.ZERO,Vector2(0.5,0))
    _label(self,"idFullWinTitle","船宝宝",Vector2(159,15),Vector2(340,40),"FFFFFF",30,true,false,title_font)
    var back:=TextureButton.new()
    back.name="idWinClose"
    back.texture_normal=_tex("UIPlay/btn-back.png")
    back.ignore_texture_size=true
    back.stretch_mode=TextureButton.STRETCH_SCALE
    back.size=Vector2(65,72)
    back.position=Vector2(57,40)-back.size*0.5
    back.pressed.connect(func(): close_requested.emit())
    add_child(back)
    var body: Control=_node(self,"UIAssistantDescBody",Vector2(0,179),Vector2(640,858))
    _sprite(body,"idHanger","UIPlay/FormMain/FormMain_diao.png",Vector2(320,-30),Vector2.ZERO,Vector2(0.5,1))
    _sprite(body,"idDecoration","UIDec/zs_diaojia.png",Vector2(320,0),Vector2.ZERO,Vector2(0.5,1))
    _sprite(body,"idTitleSprite","UIPlay/beijing-title.png",Vector2(320,-33),Vector2.ZERO,Vector2(0.5,1))
    _label(body,"idMainTitle","船宝宝信息",Vector2(100,-78),Vector2(440,40),"FFFFFF",30,true,false,title_font)
    var top: Control=_panel(body,"idSummary",Vector2(30,0),Vector2(580,211))
    # NodeExtend.lua exact setColorByStr palette inherited from ordinary detail.
    _label(top,"idName",str(info["name"]),Vector2(0,13),Vector2(580,34),str(QUALITY[quality]),25,true)
    _sprite(top,"idLine","UIPlay/line2.png",Vector2(290,53),Vector2.ZERO,Vector2(0.5,0.5))
    var head: Control=_node(top,"idHeadImage",Vector2(70,77),Vector2(110,110))
    _sprite(head,"idBack","UIPlay/110x110card.png",Vector2(55,55),Vector2.ZERO,Vector2(0.5,0.5))
    _sprite(head,"idGround","UIPlay/bj-"+quality+".png",Vector2(55,55),Vector2.ZERO,Vector2(0.5,0.5))
    _sprite(head,"idPortrait","Fabaos/MiniFabaos/"+str(cfg["c_icon"])+".png",Vector2(55,55),Vector2.ZERO,Vector2(0.5,0.5))
    _sprite(head,"idColor","UIIcon/iconKuang/equie-"+quality+".png",Vector2(55,55),Vector2.ZERO,Vector2(0.5,0.5))
    _sprite(head,"idType","UIIcon/EquipType/elem-"+str(cfg["element_type"])+".png",Vector2(107,3),Vector2.ZERO,Vector2(1,0))
    var level: Label=_label(head,"idLevel","",Vector2(0,84),Vector2(36,24),"FFFFFF",20,true,false,level_font)
    level.hide()
    var dev: TextureRect=_sprite(head,"idKaiFaLevelDi","UIIcon/kf_level_di.png",Vector2(5,80),Vector2.ZERO,Vector2(0,1))
    dev.hide()
    var mod_level: int=int(info["modification"])
    var modification: Label=_label(head,"idGaiZaoLevel","+"+str(mod_level),Vector2(59,84),Vector2(46,24),"FFFFFF",20,false,false,level_font)
    modification.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
    modification.visible=mod_level>0
    # Cocos LeftBottom positions converted to top-left; 34px labels are the established G2 adapter.
    _label(top,"idPropTitle","属性:",Vector2(250,62),Vector2(65,34),"FFEABD")
    _label(top,"idShuXingName",str(info["prop_name"]),Vector2(315,62),Vector2(110,34),"FFFFFF")
    _label(top,"idShuXingNum",str(info["prop_num"]),Vector2(425,62),Vector2(155,34),"66FE0A")
    _label(top,"idClassTitle","类别:",Vector2(250,102),Vector2(65,34),"FFEABD")
    _label(top,"idClassName",str(info["class"]),Vector2(315,102),Vector2(265,34),"FFFFFF")
    # Source XML nests idUseForName under a bottom-left LabelTTF parent, while
    # the child uses a top-left anchor at local y=27.5. Preserve that shared
    # text-line top when flattening the nested Cocos nodes into Godot Controls.
    var suit_title: Label = _label(top,"idSuitTitle","适用:",Vector2(250,148.5),Vector2(65,27.5),"FFEABD")
    suit_title.vertical_alignment=VERTICAL_ALIGNMENT_TOP
    _label(top,"idUseForName",str(info["suit"]),Vector2(315,148.5),Vector2(250,60),"FFFFFF",25,false,true)
    # AssistantDesc has no ScrollContainer. Source sections: 161 high, XML y=165 => 4px gap.
    var a: Control=_panel(body,"idIntroSection",Vector2(30,216),Vector2(580,161))
    _sprite(a,"idIntroTitle","UIPlay/EquipList/text-jianjie.png",Vector2(0,-4))
    var clip: Control=_node(a,"idDescDim",Vector2(48,53),Vector2(500,100))
    clip.clip_contents=true
    _label(clip,"idDesc",str(info["desc"]),Vector2.ZERO,Vector2(500,100),"FFFBF0",25,false,true)
    var e: Control=_panel(body,"idGetSection",Vector2(30,381),Vector2(580,198))
    _sprite(e,"idGetTitle","UIPlay/EquipList/text-getpath.png",Vector2(0,-4))
    link_node=RichTextLabel.new()
    link_node.name="idGetPathLink"
    link_node.bbcode_enabled=true
    link_node.scroll_active=false
    link_node.fit_content=false
    link_node.mouse_filter=Control.MOUSE_FILTER_IGNORE
    link_node.add_theme_font_override("normal_font",body_font)
    link_node.add_theme_font_size_override("normal_font_size",25)
    link_node.add_theme_color_override("default_color",Color("ADFF5C"))
    link_node.add_theme_constant_override("line_separation",15)
    link_node.size=Vector2(453,188)
    e.add_child(link_node)
    link_node.text=_links(str(info["get"]))
    sync_source_link_position()
    return missing.is_empty()
func sync_source_link_position() -> void:
    if not is_instance_valid(link_node): return
    # Original setPositionY(130-contentHeight), then convert from bottom origin.
    # Godot RichTextLabel content height is the migration adapter, not native Cocos metrics.
    link_node.position=Vector2(50,68+link_node.get_content_height())
