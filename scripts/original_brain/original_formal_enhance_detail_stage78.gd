extends Control
signal close_requested
signal o8c_request_intent(intent: Dictionary)
const Port=preload("res://scripts/original_brain/original_enhance_projection_stage78.gd")
const BODY="res://legacy_res/UIFont/fzzy.ttf"
const TITLE="res://legacy_res/UIFont/a11g2/30haohan.fnt"
const LEVEL="res://legacy_res/UIFont/a11g2/20fangzheng.fnt"
var body_font: Font
var title_font: Font
var level_font: Font
var missing: Array[String]=[]
var fb: Dictionary={}
var projection: Dictionary={}
var last_intent: String=""
var last_request: Dictionary={}
var port: RefCounted=Port.new()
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
func _color(c: String) -> String:
    # Reuse the accepted list adapter's provisional native palette.
    return str({"green":"7DDE65","white":"FFFFFF","blue":"58B7FF","purple":"D57EFF","orange":"FE8A01"}.get(c,"FFFFFF"))
func _prop(p: Control,id: String,kind: String,title: String,value: String,at: Vector2) -> void:
    var n: Control=_node(p,id,at,Vector2.ZERO)
    _sprite(n,"idType","UIPlay/prop-"+kind+".png",Vector2(-10,0))
    _label(n,"idTypeMsg",title,Vector2(15,0),25,"FFEABD",Vector2(0,0.5))
    _label(n,"idOldValue",value,Vector2(80,0),25,"FFFBF0",Vector2(0,0.5))
func _panel(p: Control,id: String,xy: Vector2,wh: Vector2,rel: String) -> Control:
    var n: Control=_node(p,id,xy,wh)
    var bg:=NinePatchRect.new(); bg.texture=_tex(rel); bg.size=wh; bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: bg.set_patch_margin(side,8)
    n.add_child(bg); return n
func _portrait(p: Control,row: Dictionary) -> void:
    var cfg: Dictionary=row["config"]
    var n: Control=_node(p,"idHeadImage",Vector2(135,133.5)-Vector2(55,55),Vector2(110,110))
    var color: String=str(cfg["color"])
    _sprite(n,"idBack","UIPlay/110x110card.png",Vector2(55,55))
    _sprite(n,"idGround","UIPlay/bj-"+color+".png",Vector2(55,55))
    _sprite(n,"idHeadImage","Fabaos/MiniFabaos/"+str(cfg["c_icon"])+".png",Vector2(55,55))
    _sprite(n,"idColor","UIIcon/iconKuang/equie-"+color+".png",Vector2(55,55))
    _sprite(n,"idType","UIIcon/EquipType/elem-"+str(fb["element_type"])+".png",Vector2(107,3),Vector2(1,0))
    _label(n,"idLevel",str(projection["level"]),Vector2(18,96),20,"FFFFFF",Vector2(0.5,0.5),level_font)
    var gz: int=int(floor(float(int(projection["fabao_id"])%1000)/100.0))
    var g: Label=_label(n,"idGaiZaoLevel","+"+str(gz),Vector2(105,96),20,"FFFFFF",Vector2(1,0.5),level_font); g.visible=gz>0
    var dev: TextureRect=_sprite(n,"idKaiFaLevelDi","UIIcon/kf_level_di.png",Vector2(5,80),Vector2(0,1))
    var enchant: int=int(fb.get("m_enchant_level",-1))
    dev.visible=enchant>=0
    for i in range(6):
        var star: TextureRect=_sprite(dev,"idKaiFaLevel"+str(i+1),"UIIcon/kf_level_star.png",Vector2(0,dev.size.y-12*i),Vector2(0,1)); star.visible=i<enchant
    # Original parent Menu has touchEnabled=false. No invented equipment selector.
func _action(p: Control,id: String,t: String,at: Vector2,auto: bool,fs: int) -> void:
    var b: TextureButton=_button(p,id,"UIPlay/btn-1-nor.png",at,Vector2(174,64),Callable(self,"_request").bind(auto))
    b.texture_pressed=_tex("UIPlay/btn-1-sel.png"); b.texture_disabled=_tex("UIPlay/btn-1-dis.png")
    var font: Font=_font("res://legacy_res/UIFont/25haohan.fnt") if fs==25 else title_font
    _label(b,"idText",t,Vector2(87,32),fs,"FFFFFF",Vector2(0.5,0.5),font)
func _field(p: Control,id: String,title: String,t: String,y: float,wrap: bool=false) -> void:
    var parent: Label=_label(p,id+"Title",title,Vector2(55,y),25,"FFD15F",Vector2(0,0.5))
    # Original child relative Left x=115; use the parent's actual label height.
    if not wrap:
        _label(parent,id,t,Vector2(115,parent.size.y*0.5),25,"FFFBF0",Vector2(0,0.5))
        return
    # A11LA: follow the proven A11G2 fixed-Dim constructor order.
    # UIFabaoEnhance.xml: idDesc relative LeftTop (115,0), Dim 380x120.
    # Never measure or assign the unwrapped text's minimum size first.
    var n:=Label.new()
    n.name=id
    n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    n.add_theme_font_override("font",body_font)
    n.add_theme_font_size_override("font_size",25)
    n.add_theme_color_override("font_color",Color("FFFBF0"))
    n.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
    n.vertical_alignment=VERTICAL_ALIGNMENT_TOP
    n.clip_text=true
    n.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    parent.add_child(n)
    n.text=t
    n.position=Vector2(115,0)
    n.size=Vector2(380,120)
func configure(row: Dictionary,player_level: int,money: int) -> bool:
    projection=port.call("project",row,player_level,money)
    if not projection.get("ok",false): return false
    fb=row["fabao"].duplicate(true)
    body_font=_font(BODY); title_font=_font(TITLE); level_font=_font(LEVEL)
    if not missing.is_empty(): return false
    name="NativePage_FabaoEnhance_A11L"; size=Vector2(640,1138); mouse_filter=Control.MOUSE_FILTER_STOP
    _sprite(self,"idFullBackground","UIPlay/fenjie/fenjieditu.jpg",Vector2(0,1138),Vector2(0,1))
    _sprite(self,"idFullWinTitleBack","UIPlay/fenjie/fenjieding.png",Vector2(320,0),Vector2(0.5,0))
    _label(self,"idFullWinTitle","装 备",Vector2(329,35),30,"FFFFFF",Vector2(0.5,0.5),title_font)
    _button(self,"idWinClose","UIPlay/btn-back.png",Vector2(57,40),Vector2(65,72),func(): close_requested.emit())
    # UIFabaoEnhance outer Layer: LeftTop y=-90.625%, bottom anchored; H=688.
    var outer: Control=_node(self,"UIFabaoEnhanceBody",Vector2(0,1138.0*0.90625-688.0),Vector2(640,688))
    _sprite(outer,"idHanger","UIPlay/FormMain/FormMain_diao.png",Vector2(320,-30),Vector2(0.5,1))
    _sprite(outer,"idDecoration","UIDec/zs_diaojia.png",Vector2(320,0),Vector2(0.5,1))
    _sprite(outer,"idTitleSprite","UIPlay/beijing-title.png",Vector2(320,-33),Vector2(0.5,1))
    _label(outer,"idMainTitle","强    化",Vector2(320,-58),30,"FFFFFF",Vector2(0.5,0.5),title_font)
    var panel: Control=_panel(outer,"idContent",Vector2(30,0),Vector2(580,688),"UIPlay/di2.png")
    var cfg: Dictionary=row["config"]
    var info: Dictionary=projection["info"]
    _label(panel,"idName",str(cfg["name"]),Vector2(290,33),25,_color(str(cfg["color"])))
    for y in [58,209,580]: _sprite(panel,"idLine"+str(y),"UIPlay/line2.png",Vector2(290,y))
    _portrait(panel,row)
    _prop(panel,"idPower","hp","威力:",str(projection["power"]),Vector2(300,86))
    var power: Control=panel.get_node("idPower") as Control
    var hidden_next: Label=_label(power,"idNewValue",str(projection["next_power"]),Vector2(180,0),25,"9BE651",Vector2(0,0.5)); hidden_next.hide()
    var delta: int=int(projection["power_delta"])
    _label(power,"idAddValue","+"+str(delta) if delta!=0 else "",Vector2(150,0),25,"7CFC00",Vector2(0,0.5))
    _prop(panel,"idSkill","def","效果:",str(projection["skill"]),Vector2(300,134))
    _prop(panel,"idElemType","elem","类别:",str(projection["element"]),Vector2(300,182))
    _field(panel,"idSkillName","装备技能:",str(projection["skill"]),249)
    _field(panel,"idRange","攻击范围:",str(info.get("range","")),289)
    _field(panel,"idSkillDesc","效果说明:",str(info.get("skill_desc","")),329)
    _field(panel,"idRate","施放概率:",str(info.get("rate","")),369)
    _field(panel,"idSuitForDesc","适用舰型:",str(info.get("suit","")),409)
    _field(panel,"idDesc","装备介绍:",str(info.get("desc","")),449,true)
    var money_label: Label=_label(panel,"idMoney","消耗资源：",Vector2(185,606),25,"FFD15F",Vector2(0,0.5))
    _sprite(money_label,"idMoneyIcon","UIPlay/prop-money.png",Vector2(140,money_label.size.y*0.5))
    _label(money_label,"idNeedMoney",str(projection["cost"]),Vector2(170,money_label.size.y*0.5),25,"FF0000" if money>=0 and money<int(projection["cost"]) else "FFFBF0",Vector2(0,0.5))
    _action(panel,"idAutoEnhance","自动强化",Vector2(150,648),true,25)
    _action(panel,"idEnhance","强 化",Vector2(430,648),false,30)
    return missing.is_empty()
func _request(auto: bool) -> void:
    last_intent=str(projection.get("gate","UNQUALIFIED"))
    last_request=port.call("request",projection,auto)
    print("A11L_ENHANCE_INTENT "+JSON.stringify(report()))
    if not last_request.is_empty():
        var packet: Dictionary={}
        for key in ["m_from_card","m_card_inst_id","m_fabao_inst_id","m_IsAuto"]:
            packet[key]=last_request[key]
        o8c_request_intent.emit({"code":1058,"dest":122,"packet":packet,"gameplay_authorized":false,"sent":false})
func report() -> Dictionary:
    return {"projection":projection.duplicate(true),"last_intent":last_intent,"last_request":last_request.duplicate(true),"missing":missing.duplicate(),"gameplay_authorized":false,"master_blocked":14}
