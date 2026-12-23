extends "res://scripts/original_brain/original_formal_formmain_stage81b.gd"
# FormBattle host + FabaoEquip child. Only detached, explicitly supplied context.
# No SelectForm upload, GForm mutations, or invented public entry.
const BUFF_NAMES={"hp_max+": "生命+", "att+": "攻击+", "def+": "防御+", "fabao_power+": "武器伤害+", "hurt-": "伤害抵挡+", "hurt+": "伤害增加+", "cured+": "治疗+", "cure+": "治疗+", "hp_max_hurt-": "抵抗摄魂 已废弃+", "hp_max_hurt+": "摄魂 已废弃+", "inhale_fabao+": "收宝 已废弃+", "fabao_inhaled-": "抵抗收宝 已废弃+", "inhale_hp+": "收宝吸血 已废弃+", "disable_att_hurt+": "定身 已废弃+", "disable_att_hurt-": "抵抗定身 已废弃+", "disable_use_fabao_hurt+": "禁咒 已废弃+", "disable_use_fabao_hurt-": "抵抗禁咒 已废弃+", "fabao_hurt+": "装备伤害+", "fabao_hurt-": "装备抗性+", "critical_hurt+": "普攻暴击+", "critical_rate+": "特攻暴击+", "fabao_critical_hurt+": "装备暴击伤害+", "fabao_critical_rate+": "装备暴击概率+", "shield": "护盾专精+", "break": "破甲专精+", "stun": "定身专精+", "silence": "沉默专精+", "defense": "破甲耐性+", "guard": "干扰耐性+", "atkadd": "攻势渐增+", "defadd": "防御渐增+", "fixed_hp_max+": "生命", "fixed_att+": "攻击", "fixed_def+": "防御", "fixed_fabao_power+": "武器伤害", "fixed_hurt+": "伤害增加", "fixed_hurt-": "伤害抵挡", "fixed_fabao_hurt+": "特攻增加", "fixed_fabao_hurt-": "特殊抗性", "fixed_critical_hurt+": "暴击增加", "fixed_fabao_critical_hurt+": "武器暴击", "fixed_atkadd": "攻势渐增", "fixed_defadd": "防御渐增"}
var _form_id: int=-1
var _child: Control
var _desc_view: Control
var _summary: Control

func configure() -> void:
    name="NativePage_FormBattle_A11O1B"; size=Vector2(640,1138); mouse_filter=Control.MOUSE_FILTER_STOP
    # UIBottomMenu.setidFormDiVisible(true): original full-canvas JPEG, top anchor.
    # The XML FormBattle background is commented; host activation supplies it instead.
    var form_bg: TextureRect=_image(self,"idFormDi", "UIPlay/FormMain/FormMain_bk.jpg",Vector2.ZERO,Vector2.ZERO)
    form_bg.z_index=-1
    form_bg.set_meta("source_owner","BottomMenu.setidFormDiVisible")
    _panel=_node(self,"UIFormBattle",Vector2(0,34),Vector2(640,1028)); _panel.mouse_filter=Control.MOUSE_FILTER_STOP
    var deco: TextureRect=_image(_panel,"idRightUpSpr","UIPlay/FormMain/FormMain_chilun.png",Vector2(640,0),Vector2(1,0)); deco.z_index=111
    var left: TextureRect=_image(_panel,"idLeftUpSpr","UIPlay/FormMain/FM_Left.png",Vector2.ZERO,Vector2.ZERO); left.z_index=111
    var gong: TextureRect=_image(_panel,"idAnnouncementBG","UIPlay/FormMain/gonggaodi.png",Vector2(640,-34),Vector2(1,0)); gong.z_index=111
    var up: Control=_node(_panel,"idSelectUp",Vector2.ZERO,Vector2(640,260)); up.z_index=1
    _image(up,"idTopStrip","UIPlay/FormMain/FormMain_up.png",Vector2(0,30),Vector2(0,1))
    var title: TextureRect=_image(up,"idTitleBG","UIPlay/FormMain/FormMain_titile_bk.png",Vector2(320,35))
    _label(title,"idTitleLabel","穿 戴",Vector2(title.size.x*0.5+9,35),30,"ffffff",Vector2(0.5,0.5),"UIFont/a11g2/30haohan.fnt")
    _desc_view=_node(_panel,"idDescView",Vector2(0,30),Vector2(640,918)); _desc_view.z_index=112
    # Child setPositionY(0): bottom aligned to idDescView, not global screen.
    _child=_node(_desc_view,"idPage_2",Vector2(0,271),Vector2(640,647))
    var hidden_title: Label=_label(_child,"idMainTitle","穿    戴",Vector2(325,-27),30,"ffffff",Vector2(0.5,0.5),"UIFont/a11g2/30haohan.fnt"); hidden_title.hide()
    _image(_child,"idJibanBG","UIPlay/FormMain/jiban_BG.png",Vector2(320,583))
    _summary=_node(_child,"idSummary",Vector2(30,526),Vector2(570,115))
    _cover=_node(_child,"idFabaoCover",Vector2(31.5,22),INNER); _cover.z_index=1
    var back: TextureButton=_button(_panel,"idClose","UIPlay/btn-back.png",Vector2(60,37),Vector2(65,72),func(): close_requested.emit()); back.z_index=1000
    _static_missing=_missing.duplicate(); _rebuild()

func bind_context(rows: Array,level: int,card_instance_id: int,form_id: int) -> bool:
    if form_id<0 or card_instance_id<=0: return false
    var target: int=-1
    for i in range(rows.size()):
        if not rows[i] is Dictionary: return false
        if int(rows[i].get("instance_id",-1))==card_instance_id: target=i
    if target<0: return false
    if not bind_fixture(rows,level): return false
    _form_id=form_id; _selected=target; _rebuild(); return true

func _step(delta: int) -> void:
    if _form_id<0 or _cards.is_empty() or _selected<0: return
    _selected=posmod(_selected+delta,_cards.size()); _rebuild()

func _arrow(id: String,side: String,start_point: Vector2,end_point: Vector2,delta: int) -> void:
    var b: TextureButton=_button(_cover,id,"UIPlay/SelectForm/arrow-"+side+".png",start_point,Vector2(44,48),func(): _step(delta))
    b.texture_pressed=_tex("UIPlay/SelectForm/arrow-"+side+"_sel.png"); b.set_meta("source_center_start",start_point); b.set_meta("source_center_end",end_point)
    var t:=b.create_tween().set_loops(); t.tween_property(b,"position",end_point-b.size*0.5,0.2); t.tween_property(b,"position",start_point-b.size*0.5,0.2)

func _rebuild() -> void:
    _missing=_static_missing.duplicate(); _clear(_cover); _clear(_summary)
    var row: Dictionary=_cards[_selected] if _selected>=0 else {}
    var slots: Array=row.get("slots",[]); var count: int=slots.size() if not row.is_empty() else 6
    _image(_cover,"idEquipBG","UIPlay/FormMain/FM_infoBG_"+str(count)+".png",Vector2(288.5,211.5))
    _portrait(_cover,row)
    var drawn: Array=[]; var fit: int=0; var rate: float=0.0
    var gear: Dictionary=row.get("gear",{})
    for i in range(6):
        var center: Vector2=CENTERS[i]
        if count==2 and i<2: center=Vector2(60 if i==0 else 519,184)
        var cell: Control=_node(_cover,"idItem"+str(i+1),center-Vector2(55,55),Vector2(110,110))
        cell.visible=i<count; cell.set_meta("cocos_center",Vector2(center.x,483-center.y))
        if i>=count: continue
        _slot(cell,row,i)
        var e: Dictionary=gear.get(i,{})
        if not e.is_empty():
            rate+=float(e["config"].get("rate",0))
            if str(e["config"]["element_type"])==str(slots[i]["type"]): fit+=1
        drawn.append({"slot":i,"center":[center.x,center.y],"locked":not row.is_empty() and int(row["level"])<int(slots[i]["level_req"]),"equipped":gear.has(i)})
    if not row.is_empty() and _form_id>=0:
        _arrow("idLeftBtn","left",Vector2(160,142),Vector2(164,142),-1)
        _arrow("idRightBtn","right",Vector2(415,142),Vector2(411,142),1)
    if not gear.is_empty():
        _unload_button(_cover)
    var effect: String=""; var special: String=""; var matched: bool=false
    if not row.is_empty():
        var spec: Dictionary=row["desc"]["slotList"]; var val: float=float(spec["val"])*100.0
        if fit>0 and fit<count: val=val*fit/count
        effect=str(BUFF_NAMES.get(str(spec["type"]),""))+str(int(floor(val)))+"% ("+str(fit)+"/"+str(count)+")"
        var specials: Dictionary=row["desc"].get("spFabaoList",{})
        if specials.has("$n:1"):
            var item: Dictionary=_catalog.call("config","Fabaos",int(specials["$n:1"]["id"]))
            special=str(item.get("name",""))
            for e in gear.values():
                for sp in specials.values():
                    if sp is Dictionary and int(sp.get("id",-1))==int(e["config"]["id"]): matched=true
    var rate_text: String="" if row.is_empty() else _format_rate_percent(rate)
    _summary_line("idChuJiGaiLv","idRate","出击概率：",rate_text,20.7,22,"ffd15f")
    _summary_line("idJiHuoShuXing","idEffect","激活属性：",effect,55.2,25,"66fe0a" if fit>0 else "808080")
    _summary_line("idZhuanShuEqu","idSpecialCard","专属装备：",special,89.7,25,"66fe0a" if matched else "808080")
    _report={"scope":"DETACHED_BATTLE_CONTEXT" if _form_id>=0 else "FORMATION_UNAVAILABLE","selected":int(row.get("iid",-1)),"form_id":_form_id,"slots":drawn,"fit":fit,"rate":rate,"effect":effect,"special":special,"special_matched":matched,"missing":_missing.duplicate(),"master_blocked":14,"gameplay_authorized":false,"stats_scope":"SOURCE_BASE_ONLY" if not row.is_empty() else "UNKNOWN"}
    print("A11O1B_BATTLE_REPORT "+JSON.stringify(_report))

# Display-only adapter: Godot String.num retains .0 for integral values.
# Keep fractional rates and the original unbounded raw sum unchanged.
func _format_rate_percent(rate: float) -> String:
    return String.num(rate*100.0,8).trim_suffix(".0")+"%"

func _summary_line(id: String,value_id: String,caption: String,value: String,y: float,px: int,col: String) -> void:
    var title: Label=_label(_summary,id,caption,Vector2(20,y),25,"ffffff",Vector2(0,0.5))
    _label(_summary,value_id,value,Vector2(title.position.x+title.size.x+5,title.position.y+title.size.y),px,col,Vector2(0,1))

func _portrait(p: Control,row: Dictionary) -> void:
    # FabaoEquip's Menu is at LeftBottom(-2,105), not FormMain's clipped ScrollView.
    var card: Control=_node(p,"idMainCard",Vector2(191.5,16.5),Vector2(190,240)); var center:=Vector2(95,120)
    var cfg: Dictionary=row.get("config",{}); var color: String=str(cfg.get("color",""))
    _image(card,"idBack","UIPlay/card_backg.png" if row.is_empty() else "UIQuality/card_backg_"+color+".png",center,Vector2(0.5,0.5),0.63)
    if not row.is_empty():
        var tex: Texture2D=_tex("Cards/Alats/"+str(cfg["c_icon"])+"_0.png")
        if tex!=null:
            var region:=AtlasTexture.new(); region.atlas=tex; region.region=Rect2(tex.get_width()*0.5-96,tex.get_height()*0.5-350,180,260)
            var pic:=TextureRect.new(); pic.name="idHeadImg"; pic.texture=region; pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; pic.size=Vector2(180,260); pic.position=Vector2(5,-13); pic.mouse_filter=Control.MOUSE_FILTER_IGNORE; card.add_child(pic)
    _image(card,"idColor","UIQuality/color_null.png" if row.is_empty() else "UIQuality/colorB-"+color+".png",center,Vector2(0.5,0.5),0.6 if row.is_empty() else 0.63)
    if row.is_empty(): return
    _image(card,"idProfession","UIIcon/Profession/"+str(int(cfg["c_profession"]))+".png",Vector2(24,4))
    for i in range(mini(5,int(cfg["c_star"]))): _image(card,"idStarCon"+str(i+1),"UIPlay/CardList/star-nor.png",Vector2(27,42+28*i))
    _label(card,"idLevel","Lv."+str(row["level"]),Vector2(53,232),20,"ffffff",Vector2(0,0.5),"UIFont/zhujiemiantili20haowei.fnt")
    _label(p,"idName",str(cfg["name"]),Vector2(288.5,-44.5),25,"000000")
    var stats: Dictionary=row["stats"]
    for i in range(3):
        var y: float=333+26*i
        var icon: TextureRect=_image(p,["idTypeHp","idTypeAtt","idTypeDef"][i],["UIPlay/card_hp.png","UIPlay/prop-att.png","UIPlay/card_def.png"][i],Vector2(220,y),Vector2(0.5,0.5),0.9)
        var stat_label: Label=_label(p,["idValueHp","idValueAtt","idValueDef"][i],["血量：","攻击：","防御："][i]+str(stats.get(["hp","att","def"][i],"")),Vector2(icon.position.x+45,y),25,"fffbf0",Vector2(0,0.5))
        stat_label.scale=Vector2(0.9,0.9); stat_label.position.y=y-stat_label.size.y*0.45
        icon.z_index=11; stat_label.z_index=11
