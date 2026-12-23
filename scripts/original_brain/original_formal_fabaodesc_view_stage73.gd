extends Control
# Source-geometry adapter. Ordinary gear is admitted only through the frozen detail oracle.
const FabaoDescProjectionScript=preload("res://scripts/original_brain/original_formal_fabaodesc_projection_stage73.gd")
const QUALITY={"green":"66FE0A","blue":"02DEFF","purple":"FD6BFF","orange":"FFD94A"}
const ELEMENT={"jp":"舰炮","fj":"飞机","gr":"干扰弹","yl":"鱼雷","hd":"护盾","dd":"导弹"}
signal close_requested
var missing: Array[String]=[]
var bound: Dictionary={}
const BODY_FONT_PATH: String="res://legacy_res/UIFont/fzzy.ttf"
const TITLE_FONT_PATH: String="res://legacy_res/UIFont/a11g2/30haohan.fnt"
const LEVEL_FONT_PATH: String="res://legacy_res/UIFont/a11g2/20fangzheng.fnt"
var body_font: Font
var title_font: Font
var level_font: Font
func _font(path: String) -> Font:
    if ResourceLoader.exists(path):
        var f: Font=load(path) as Font
        if f!=null: return f
    if not missing.has(path): missing.append(path)
    return null
func _tex(rel: String) -> Texture2D:
    var path: String="res://legacy_res/"+rel
    if ResourceLoader.exists(path):
        var tex: Texture2D=load(path) as Texture2D
        if tex!=null: return tex
    if not missing.has(rel): missing.append(rel)
    return null
func _node(parent: Control, id: String, xy: Vector2, wh: Vector2) -> Control:
    var n:=Control.new(); n.name=id; n.position=xy; n.size=wh; n.mouse_filter=Control.MOUSE_FILTER_IGNORE; parent.add_child(n); return n
func _sprite(parent: Control,id: String,rel: String,xy: Vector2, wh: Vector2=Vector2.ZERO, anchor: Vector2=Vector2.ZERO) -> TextureRect:
    var n:=TextureRect.new(); n.name=id; n.texture=_tex(rel); n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; n.stretch_mode=TextureRect.STRETCH_SCALE; n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    n.size=wh if wh!=Vector2.ZERO else (n.texture.get_size() if n.texture!=null else Vector2.ZERO); n.position=xy-n.size*anchor; parent.add_child(n); return n
func _label(parent: Control,id: String,txt: String,xy: Vector2,wh: Vector2,col: String="FFFBF0",fs: int=25,center: bool=false,wrap: bool=false,font: Font=null) -> Label:
    var n:=Label.new()
    n.name=id
    n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    n.add_theme_font_override("font",font if font!=null else body_font)
    n.add_theme_font_size_override("font_size",fs)
    n.add_theme_color_override("font_color",Color(col))
    n.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT
    n.vertical_alignment=VERTICAL_ALIGNMENT_TOP if wrap else VERTICAL_ALIGNMENT_CENTER
    # Set wrapping and horizontal clipping BEFORE the text; otherwise Label's
    # unwrapped minimum width can permanently expand the explicit XML rectangle.
    n.clip_text=true
    if wrap: n.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    parent.add_child(n)
    n.text=txt
    n.position=xy
    n.size=wh
    return n
func _panel(parent: Control,id: String,xy: Vector2,wh: Vector2) -> Control:
    var n: Control=_node(parent,id,xy,wh)
    # Scale9 border width is not explicit in this XML; use a conservative local adapter.
    var bg:=NinePatchRect.new(); bg.name="PanelTexture"; bg.texture=_tex("UIPlay/di2.png"); bg.size=wh; bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: bg.set_patch_margin(side,8)
    n.add_child(bg); return n
func _prop(parent: Control,id: String,kind: String,txt: String,value: String,xy: Vector2) -> void:
    var n: Control=_node(parent,id,xy,Vector2(260,40))
    _sprite(n,"idType","UIPlay/prop-"+kind+".png",Vector2(-10,20),Vector2.ZERO,Vector2(0.5,0.5))
    _label(n,"idTypeMsg",txt,Vector2(15,0),Vector2(65,40),"FFEABD")
    _label(n,"idOldValue",value,Vector2(80,0),Vector2(175,40))
func _field(parent: Control,id: String,title: String,txt: String,y: float,wrap: bool=false,col: String="FFFBF0") -> void:
    if not title.is_empty(): _label(parent,id+"Title",title,Vector2(50,y-17),Vector2(125,34),"FFD15F")
    if wrap:
        # XML idDesc: parent center y=240; child top anchor +13 in Cocos.
        var clip: Control=_node(parent,"idDescDim",Vector2(170,y-13),Vector2(380,100))
        clip.clip_contents=true
        _label(clip,id,txt,Vector2.ZERO,Vector2(380,100),col,25,false,true)
    elif id.begins_with("idEnchant"):
        # Original Dim 430x60; top anchor +14 relative to title center.
        _label(parent,id,txt,Vector2(170,y-14),Vector2(430,60),col,25,false,true)
    else:
        _label(parent,id,txt,Vector2(170,y-17),Vector2(380,34),col)
func _links(raw: String,interactive: bool=false) -> String:
    var pattern:=RegEx.new()
    pattern.compile("【(.*?)】(.*?)【(.*?)】")
    var output: String=""
    var index: int=1
    if interactive: _source_link_entries.clear()
    for row in pattern.search_all(raw):
        var text: String=row.get_string(2)
        # Original Lua string.len counts UTF-8 bytes; even links or long links end the line.
        var display: String=" "+text+" "
        var token: String=row.get_string(1)
        if interactive: _source_link_entries[index-1]={"token":token,"label":text}
        if not token.is_empty():
            if interactive: display="[url=source_link:"+str(index-1)+"]"+display+"[/url]"
            display="[u]"+display+"[/u]"
        output+="•"+display
        if index%2==0 or text.to_utf8_buffer().size()>25: output+="\n"
        index+=1
    return output
func _link_view(parent: Control,raw: String) -> void:
    # UILinkTextBase: retain geometry and line breaks; dispatch only source ordinals.
    var clip: Control=_node(parent,"idGetPathDim",Vector2(50,68),Vector2(453,130))
    clip.clip_contents=true
    var n:=RichTextLabel.new()
    n.name="idGetPathLink"
    n.bbcode_enabled=true
    n.scroll_active=false
    n.fit_content=false
    n.mouse_filter=Control.MOUSE_FILTER_PASS
    n.add_theme_font_override("normal_font",body_font)
    n.add_theme_font_size_override("normal_font_size",25)
    n.add_theme_color_override("default_color",Color("ADFF5C"))
    n.add_theme_constant_override("line_separation",15)
    n.size=Vector2(453,188)
    clip.add_child(n)
    n.text=_links(raw,true)
    n.meta_clicked.connect(_source_link_clicked)
func configure(d: Dictionary) -> bool:
    if not d.get("ok",false): return false
    var id: int=int(d.get("fabao_id",0))
    var canonical: Dictionary=FabaoDescProjectionScript.new().call("project_config",id,int(d.get("level",0)),int(d.get("enchant",-1)))
    if not canonical.get("ok",false) or d.get("config",{})!=canonical.get("config",{}) or d.get("info",{})!=canonical.get("info",{}): return false
    var c0: Dictionary=canonical["config"]
    var color: String=str(c0.get("color","")); var elem: String=str(c0.get("element_type",""))
    if int(c0.get("id",0))!=id or not QUALITY.has(color) or not ELEMENT.has(elem) or d.get("props",[]).size()!=3: return false
    body_font=_font(BODY_FONT_PATH)
    title_font=_font(TITLE_FONT_PATH)
    level_font=_font(LEVEL_FONT_PATH)
    if not missing.is_empty(): return false
    bound=d.duplicate(true); name="NativePage_FabaoDesc_A11G"; size=Vector2(640,1138); mouse_filter=Control.MOUSE_FILTER_STOP
    var cfg: Dictionary=d["config"]; var info: Dictionary=d["info"]
    _sprite(self,"idFullBackground","UIPlay/fenjie/fenjieditu.jpg",Vector2.ZERO,size)
    _sprite(self,"idFullWinTitleBack","UIPlay/fenjie/fenjieding.png",Vector2(320,0),Vector2.ZERO,Vector2(0.5,0))
    _label(self,"idFullWinTitle","装 备",Vector2(159,15),Vector2(340,40),"FFFFFF",30,true,false,title_font)
    var back:=TextureButton.new(); back.name="idWinClose"; back.texture_normal=_tex("UIPlay/btn-back.png"); back.ignore_texture_size=true; back.stretch_mode=TextureButton.STRETCH_SCALE; back.size=Vector2(65,72); back.position=Vector2(57,40)-back.size*0.5; back.pressed.connect(func(): close_requested.emit()); add_child(back)
    # Source layer top: H-(101+(H-280))=179. Top panel and its title ornament overlap by design.
    var body: Control=_node(self,"UIFabaoDescBody",Vector2(0,179),Vector2(640,858))
    _sprite(body,"idHanger","UIPlay/FormMain/FormMain_diao.png",Vector2(320,-30),Vector2.ZERO,Vector2(0.5,1))
    _sprite(body,"idDecoration","UIDec/zs_diaojia.png",Vector2(320,0),Vector2.ZERO,Vector2(0.5,1))
    _sprite(body,"idTitleSprite","UIPlay/beijing-title.png",Vector2(320,-33),Vector2.ZERO,Vector2(0.5,1))
    _label(body,"idMainTitle","装备信息",Vector2(100,-78),Vector2(440,40),"FFFFFF",30,true,false,title_font)
    var top: Control=_panel(body,"idSummary",Vector2(30,0),Vector2(580,211))
    _label(top,"idName",str(cfg["name"]),Vector2(0,13),Vector2(580,34),str(QUALITY[color]),25,true)
    _sprite(top,"idLine","UIPlay/line2.png",Vector2(290,53),Vector2.ZERO,Vector2(0.5,0.5))
    var head: Control=_node(top,"idHeadImage",Vector2(70,77),Vector2(110,110))
    _sprite(head,"idBack","UIPlay/110x110card.png",Vector2(55,55),Vector2.ZERO,Vector2(0.5,0.5))
    _sprite(head,"idGround","UIPlay/bj-"+color+".png",Vector2(55,55),Vector2.ZERO,Vector2(0.5,0.5))
    _sprite(head,"idPortrait","Fabaos/MiniFabaos/"+str(cfg["c_icon"])+".png",Vector2(55,55),Vector2.ZERO,Vector2(0.5,0.5))
    var dev: TextureRect=_sprite(head,"idKaiFaLevelDi","UIIcon/kf_level_di.png",Vector2(5,80),Vector2.ZERO,Vector2(0,1))
    for i in range(1,7):
        var star: TextureRect=_sprite(dev,"idKaiFaLevel"+str(i),"UIIcon/kf_level_star.png",Vector2(0,dev.size.y-(i-1)*12),Vector2.ZERO,Vector2(0,1)); star.visible=i<=int(d["enchant"])
    _sprite(head,"idColor","UIIcon/iconKuang/equie-"+color+".png",Vector2(55,55),Vector2.ZERO,Vector2(0.5,0.5))
    _sprite(head,"idType","UIIcon/EquipType/elem-"+elem+".png",Vector2(107,3),Vector2.ZERO,Vector2(1,0))
    _label(head,"idLevel",str(d["level"]),Vector2(0,84),Vector2(36,24),"FFFFFF",20,true,false,level_font)
    var gz: int=int(floor(float(id%1000)/100.0))
    var gz_label: Label=_label(head,"idGaiZaoLevel","+"+str(gz),Vector2(65,84),Vector2(40,24),"FFFFFF",20,false,false,level_font)
    gz_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
    gz_label.visible=gz>0
    _prop(top,"idPower","hp","威力:",str(d["power"]),Vector2(300,62))
    _prop(top,"idSkill","def","效果:",str(info["skill"]),Vector2(300,112))
    _prop(top,"idElemType","elem","类别:",str(ELEMENT[elem]),Vector2(300,162))
    var scroll:=ScrollContainer.new(); scroll.name="idDescView"; scroll.clip_contents=true; scroll.position=Vector2(30,216); scroll.size=Vector2(580,688); scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER; body.add_child(scroll)
    var content:=Control.new(); content.name="idDescContent"; content.custom_minimum_size=Vector2(580,870); content.mouse_filter=Control.MOUSE_FILTER_IGNORE; scroll.add_child(content)
    var a: Control=_panel(content,"idAttributes",Vector2.ZERO,Vector2(580,327))
    _sprite(a,"idAttributeTitle","UIPlay/EquipList/text-att.png",Vector2(0,-4))
    _field(a,"idSkillName","装备技能：",str(info["skill"]),65)
    _field(a,"idRange","攻击范围：",str(info["range"]),100)
    _field(a,"idSkillDesc","效果说明：",str(info["skill_desc"]),135)
    _field(a,"idRate","施放概率：",str(info["rate"]),170)
    _field(a,"idSuitForDesc","适用舰型：",str(info["suit"]),205)
    _field(a,"idDesc","装备介绍：",str(info["desc"]),240,true)
    var b: Control=_panel(content,"idSpecialSection",Vector2(0,332),Vector2(580,132))
    _sprite(b,"idSpecialTitle","UIPlay/EquipList/text-own.png",Vector2(0,-4))
    _field(b,"idSpecailCards","专属舰娘：",str(info["special"]),65)
    _field(b,"idPowerRatio","专属属性：",str(info["ratio"]),100)
    var c: Control=_panel(content,"idEnchantSection",Vector2(0,469),Vector2(580,198))
    _sprite(c,"idEnchantTitle","UIPlay/EquipList/text-fumo.png",Vector2(0,-4))
    _field(c,"idEnchantLevel","开发等级：",str(d["enchant"])+" 级开发",65)
    for i in range(3):
        var prop: Dictionary=d["props"][i]
        _field(c,"idEnchantProp"+str(i+1),"开发属性：" if i==0 else "",str(prop["text"]),100+i*35,false,str(prop["color"]))
    var e: Control=_panel(content,"idGetSection",Vector2(0,672),Vector2(580,198))
    _sprite(e,"idGetTitle","UIPlay/EquipList/text-getpath.png",Vector2(0,-4))
    _link_view(e,str(info["get"]))
    return missing.is_empty()

# O5E: exact source ordinal links; no account ownership or network sender.
var link_research: Control
var last_link_route: Dictionary={}
var link_inventory_fixture: Dictionary={}
var _link_hidden: Array[Control]=[]
var _link_scroll_y: int=0
var _source_link_entries: Dictionary={}
func bind_link_inventory_fixture(rows: Array,items: Dictionary,complete: bool,funds: int,player_level: int) -> bool:
    if not complete or bound.is_empty() or is_instance_valid(link_research): return false
    link_inventory_fixture={"rows":rows.duplicate(true),"items":items.duplicate(true),"funds":funds,"level":player_level}
    return true
func _link_intent(reason: String,ordinal: int,target: int=0) -> void:
    last_link_route={"reason":reason,"ordinal":ordinal,"source_id":int(bound.get("fabao_id",0)),"target_id":target,"transaction_authorized":false}
    print("A11O5E_LINK "+JSON.stringify(last_link_route))
func _source_link_clicked(meta: Variant) -> void:
    if not is_inside_tree() or not is_visible_in_tree() or is_queued_for_deletion(): return
    if is_instance_valid(link_research): return
    var key: String=str(meta)
    if not key.begins_with("source_link:"):
        _link_intent("UNKNOWN_LINK",-1); return
    var suffix: String=key.substr(12)
    if not suffix.is_valid_int() or str(int(suffix))!=suffix:
        _link_intent("UNKNOWN_LINK",-1); return
    var ordinal: int=int(suffix)
    var engine_script: Script=load("res://scripts/original_brain/original_research_route_contract_stage85c.gd") as Script
    if engine_script==null:
        _link_intent("ROUTE_SOURCE_MISSING",ordinal); return
    var engine: RefCounted=engine_script.new()
    if not engine.load_source():
        _link_intent("ROUTE_SOURCE_MISSING",ordinal); return
    var source_id: int=int(bound.get("fabao_id",0))
    var entries: Array=engine.links(source_id)
    if ordinal<0 or ordinal>=entries.size():
        _link_intent("UNKNOWN_LINK",ordinal); return
    var entry: Dictionary=entries[ordinal]
    if _source_link_entries.get(ordinal,{})!=entry:
        _link_intent("SOURCE_LINK_MISMATCH",ordinal); return
    if str(entry.get("token","")).is_empty():
        _link_intent("PLAIN_TEXT",ordinal); return
    var session: Dictionary=engine.open_from_link(source_id,ordinal)
    if not session.get("ok",false):
        _link_intent(str(session.get("reason","OTHER_DESTINATION_NOT_QUALIFIED")),ordinal); return
    var target: int=int(session["target_id"])
    # GPlay:AddUI rejects an already existing FabaoCreate. Do not recurse through
    # its target detail or open a second research window elsewhere in this tree.
    for other in get_tree().root.find_children("NativePage_FabaoCreate_*","Control",true,false):
        if not other.is_queued_for_deletion():
            _link_intent("RESEARCH_ALREADY_OPEN",ordinal,target); return
    var view_script: Script=load("res://scripts/original_brain/original_high_research_instances_stage85da.gd") as Script
    if view_script==null:
        _link_intent("RESEARCH_VIEW_MISSING",ordinal,target); return
    var v: Control=view_script.new()
    add_child(v)
    var ok: bool=false
    if link_inventory_fixture.is_empty():
        ok=bool(v.call("configure_high_preview",target,{},false,false,-1))
    else:
        var f: Dictionary=link_inventory_fixture
        ok=bool(v.call("configure_instance_preview",target,f["rows"],f["items"],true,f["funds"],f["level"]))
    if not ok:
        remove_child(v); v.queue_free(); _link_intent("RESEARCH_PREVIEW_BLOCKED",ordinal,target); return
    link_research=v
    var scroll: ScrollContainer=find_child("idDescView",true,false) as ScrollContainer
    _link_scroll_y=scroll.scroll_vertical if scroll!=null else 0
    _link_hidden.clear()
    for child in get_children():
        if child!=v and child is Control and child.visible:
            _link_hidden.append(child); child.hide()
    v.z_index=100
    v.connect("close_requested",Callable(self,"_close_link_research"))
    _link_intent("CREATE_READONLY_OPEN",ordinal,target)
func _close_link_research() -> void:
    if not is_instance_valid(link_research): return
    var v: Control=link_research
    link_research=null
    v.hide(); remove_child(v); v.queue_free()
    for child in _link_hidden:
        if is_instance_valid(child): child.show()
    _link_hidden.clear()
    var scroll: ScrollContainer=find_child("idDescView",true,false) as ScrollContainer
    if scroll!=null:
        scroll.scroll_vertical=_link_scroll_y
        scroll.set_deferred("scroll_vertical",_link_scroll_y)
