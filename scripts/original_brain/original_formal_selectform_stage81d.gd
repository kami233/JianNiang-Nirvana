extends Control
# SelectForm: source coordinates and detached formation snapshots, no option/upload writes.
signal equip_requested(rows: Array, level: int, iid: int, form_id: int)
signal form_changed(form_id: int)
signal close_requested
const Catalog=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const ATT=[Vector2(-103,238),Vector2(9999,9999),Vector2(103,238),Vector2(-203,-93),Vector2(0,-27),Vector2(203,-93)]
const DEF=[Vector2(-203,238),Vector2(0,172),Vector2(203,238),Vector2(-104,-93),Vector2(99999,99999),Vector2(103,-93)]
const FRI=[Vector2(-203,238),Vector2(0,238),Vector2(203,238),Vector2(-203,-93),Vector2(0,-93),Vector2(203,-93)]
var _catalog: RefCounted=Catalog.new()
var _missing: Array[String]=[]
var _forms: Dictionary={}
var _level: int=-1
var _form: int=0
var _form_count: int=-1
var _selected: int=-1
var _battle: bool=false
var _last_intent: String=""
var _host: Control
var _body: Control
var _standalone: bool=false
var _host_missing: Array[String]=[]

func _tex(rel: String) -> Texture2D:
    var path: String="res://legacy_res/"+rel
    if ResourceLoader.exists(path):
        var t: Texture2D=load(path) as Texture2D
        if t!=null: return t
    if not _missing.has(rel): _missing.append(rel)
    return null

func _node(p: Control,id: String,xy: Vector2,wh: Vector2) -> Control:
    var n:=Control.new(); n.name=id; n.position=xy; n.size=wh
    n.mouse_filter=Control.MOUSE_FILTER_IGNORE; p.add_child(n); return n

func _image(p: Control,id: String,rel: String,point: Vector2,anchor: Vector2=Vector2(0.5,0.5),sc: float=1.0,wh: Vector2=Vector2.ZERO) -> TextureRect:
    var n:=TextureRect.new(); n.name=id; n.texture=_tex(rel)
    n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; n.stretch_mode=TextureRect.STRETCH_SCALE
    n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    if n.texture!=null: n.size=wh if wh!=Vector2.ZERO else n.texture.get_size()*sc
    n.position=point-n.size*anchor; p.add_child(n); return n

func _label(p: Control,id: String,value: String,point: Vector2,px: int,col: String,anchor: Vector2=Vector2(0.5,0.5),font_rel: String="UIFont/fzzy.ttf") -> Label:
    var n:=Label.new(); n.name=id; n.text=value; n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    var path: String="res://legacy_res/"+font_rel
    if ResourceLoader.exists(path):
        var f: Font=load(path) as Font
        if f!=null: n.add_theme_font_override("font",f)
    elif not _missing.has(font_rel): _missing.append(font_rel)
    n.add_theme_font_size_override("font_size",px); n.add_theme_color_override("font_color",Color(col))
    p.add_child(n); n.size=n.get_minimum_size(); n.position=point-n.size*anchor; return n

func _button(p: Control,id: String,rel: String,point: Vector2,wh: Vector2,action: Callable,disabled: bool=false) -> TextureButton:
    var b:=TextureButton.new(); b.name=id; b.texture_normal=_tex(rel); b.texture_disabled=b.texture_normal
    b.ignore_texture_size=true; b.stretch_mode=TextureButton.STRETCH_SCALE; b.size=wh; b.position=point-wh*0.5
    b.disabled=disabled; b.pressed.connect(action); p.add_child(b); return b

func _clear(p: Node) -> void:
    for child in p.get_children():
        p.remove_child(child); child.queue_free()

func setup(forms: Dictionary,level: int,form_id: int,battle: bool,selected: int=-1,standalone: bool=false,form_count: int=-1) -> bool:
    if form_count!=-1 and (form_count<2 or form_count%2!=0): return false
    var valid: Array=[0,1]
    if form_count>=2: valid.append_array([form_count,form_count+1])
    if not (form_id in valid) or level < -1 or level > 100: return false
    for key in forms:
        if typeof(key)!=TYPE_INT or not (key in valid) or not forms[key] is Array or forms[key].size()!=6: return false
        var seen: Array=[]
        for i in range(6):
            var raw: Variant=forms[key][i]
            if raw==null: continue
            if not raw is Dictionary: return false
            var row: Dictionary=raw
            var iid: int=int(row.get("instance_id",-1)); var cid: int=int(row.get("card_id",-1))
            var cfg: Dictionary=_catalog.call("config","Cards",cid)
            if iid<=0 or seen.has(iid) or cfg.is_empty() or int(row.get("level",0))<1 or int(row.get("level",0))>int(cfg.get("level_max",0)): return false
            if (key==0 and i==1) or (key==1 and i==4): return false
            seen.append(iid)
    _forms=forms.duplicate(true); _form_count=form_count; _level=level; _form=form_id; _battle=battle; _selected=selected; _standalone=standalone
    name="NativePage_FormTabs_A11O1C" if standalone else "idPage_1"
    size=Vector2(640,1138) if standalone else Vector2(640,647)
    mouse_filter=Control.MOUSE_FILTER_STOP
    if standalone:
        var bg: TextureRect=_image(self,"idFormDi","UIPlay/FormMain/FormMain_bk.jpg",Vector2.ZERO,Vector2.ZERO); bg.z_index=-1
        _host=_node(self,"UIFormTabs",Vector2(0,34),Vector2(640,1028))
        _image(_host,"idRightUpSpr","UIPlay/FormMain/FormMain_chilun.png",Vector2(640,0),Vector2(1,0)).z_index=111
        _image(_host,"idLeftUpSpr","UIPlay/FormMain/FM_Left.png",Vector2.ZERO,Vector2.ZERO).z_index=111
        _image(_host,"idAnnouncementBG","UIPlay/FormMain/gonggaodi.png",Vector2(640,-34),Vector2(1,0)).z_index=111
        _image(_host,"idTopStrip","UIPlay/FormMain/FormMain_up.png",Vector2(0,30),Vector2(0,1))
        var title: TextureRect=_image(_host,"idTitleBG","UIPlay/FormMain/FormMain_titile_bk.png",Vector2(320,35))
        _label(title,"idTitleLabel","队 列",Vector2(title.size.x*0.5+9,35),30,"ffffff",Vector2(0.5,0.5),"UIFont/a11g2/30haohan.fnt")
        var back: TextureButton=_button(_host,"idClose","UIPlay/btn-back.png",Vector2(60,37),Vector2(65,72),func(): close_requested.emit()); back.z_index=113
        var desc: Control=_node(_host,"idDescView",Vector2(0,165.5),Vector2(640,647)); desc.z_index=112
        _body=_node(desc,"idPage_1",Vector2(0,50),Vector2(640,647))
    else:
        _host=self; _body=_node(self,"UISelectForm",Vector2.ZERO,Vector2(640,647))
    _host_missing=_missing.duplicate(); _rebuild_queue(); return true

func _rows() -> Array:
    return _forms.get(_form,[])
func _active_rows() -> Array:
    var rows: Array=[]
    for row in _rows():
        if row is Dictionary: rows.append(row.duplicate(true))
    return rows
func _select_iid(iid: int) -> void:
    if iid<=0:
        _selected=-1; _last_intent="OPEN_CARDLIST_BLOCKED"
    else: _selected=-1 if _selected==iid else iid
    _rebuild_queue()
func is_support() -> bool:
    return _form_count>=2 and _form>=_form_count
func change_form(form_id: int) -> void:
    var valid: Array=[0,1]
    if _form_count>=2: valid.append_array([_form_count,_form_count+1])
    if not (form_id in valid) or form_id==_form: return
    _form=form_id; _rebuild_queue(); form_changed.emit(_form)
func _ask_equip() -> void:
    if not _battle or _selected<=0: return
    for row in _active_rows():
        if int(row["instance_id"])==_selected:
            equip_requested.emit(_active_rows(),_level,_selected,_form); return
func _action(p: Control,id: String,rel: String,point: Vector2,wh: Vector2,action: Callable,off: bool=false) -> TextureButton:
    var b: TextureButton=_button(p,id,rel,point,wh,action,off)
    if rel.ends_with("_nor.png"): b.texture_pressed=_tex(rel.replace("_nor.png","_sel.png"))
    return b
func _rebuild_queue() -> void:
    _clear(_body); _missing=_host_missing.duplicate()
    var rows: Array=_rows(); var known: bool=_forms.has(_form)
    var selected_exists: bool=false
    for row in rows:
        if row is Dictionary and int(row["instance_id"])==_selected: selected_exists=true
    if not selected_exists: _selected=-1
    var friend: bool=is_support()
    var attack: bool=_form%2==0
    var positions: Array=FRI if friend else (ATT if attack else DEF)
    var board: Control=_node(_body,"xxx",Vector2(323,321.5),Vector2.ZERO); board.z_index=111
    _image(board,"idFriBG" if friend else ("idAttackBG" if attack else "idDefBG"),"UIPlay/FormMain/"+("xiaohuobandikuang.png" if friend else ("a_BG.png" if attack else "d_BG.png")),Vector2(0,-30))
    for i in range(6):
        var pos: Vector2=positions[i]; var center:=Vector2(pos.x,-pos.y)
        var slot: Control=_node(board,"idForm"+str(i+1),center-Vector2(65,100),Vector2(130,200))
        slot.set_meta("cocos_center",pos); slot.visible=pos.x<9000
        if not slot.visible: continue
        var raw: Variant=rows[i] if known else null
        var row: Dictionary=raw if raw is Dictionary else {}
        var iid: int=int(row.get("instance_id",-1)); slot.set_meta("instance_id",iid)
        var cfg: Dictionary=_catalog.call("config","Cards",int(row.get("card_id",-1))) if not row.is_empty() else {}
        var color: String=str(cfg.get("color","")); var locked: bool=friend and _level>=0 and _level<(i+3)*10
        _image(slot,"idBack","UIPlay/card_backg.png" if cfg.is_empty() else "UIQuality/card_backg_"+color+".png",Vector2(65,100),Vector2(0.5,0.5),0.47)
        if not cfg.is_empty():
            var tex: Texture2D=_tex("Cards/Alats/"+str(cfg["c_icon"])+"_0.png")
            if tex!=null:
                var region:=AtlasTexture.new(); region.atlas=tex; region.region=Rect2(tex.get_width()*0.5-96,tex.get_height()*0.5-350,180,260)
                var pic:=TextureRect.new(); pic.name="idHeadImg"; pic.texture=region; pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; pic.size=Vector2(180,260)*0.74; pic.position=Vector2(65,95)-pic.size*0.5; pic.mouse_filter=Control.MOUSE_FILTER_IGNORE; slot.add_child(pic)
        elif known and not locked:
            var add: TextureRect=_image(slot,"idAdd","UIPlay/DeskTop/add.png",Vector2(65,100))
            var tween:=add.create_tween().set_loops(); tween.tween_property(add,"modulate:a",0.0,1.0); tween.tween_property(add,"modulate:a",1.0,1.0)
        if iid>0 and iid==_selected: _image(slot,"idSelect","UIPlay/card-selected.png",Vector2(65,99)).z_index=1
        _image(slot,"idColor","UIQuality/color_null.png" if cfg.is_empty() else "UIQuality/colorB-"+color+".png",Vector2(65,100),Vector2(0.5,0.5),0.47 if cfg.is_empty() else 0.475)
        if not cfg.is_empty():
            _image(slot,"idProfession","UIIcon/Profession/"+str(int(cfg["c_profession"]))+".png",Vector2(13,14),Vector2(0.5,0.5),0.8)
            _label(slot,"idLevel","Lv."+str(row["level"]),Vector2(62,182),20,"ffffff",Vector2(0.5,0.5),"UIFont/zhujiemiantili20haowei.fnt")
            for j in range(mini(5,int(cfg["c_star"]))): _image(slot,"idStarCon"+str(j+1),"UIPlay/CardList/star-nor.png",Vector2(17,50+22*j),Vector2(0.5,0.5),0.9).z_index=111
            var marry: String=str(int(row["card_id"]))
            if marry.length()>=2:
                var state: String=marry.substr(marry.length()-2,1)
                if state in ["1","2"]: _image(slot,"idDingHun" if state=="1" else "idJieHun","UIPlay/Marry/flower_small.png" if state=="1" else "UIPlay/Marry/ring_small.png",Vector2(102,200),Vector2(0,1))
        if i==0: _image(slot,"idLeader","UIIcon/icon_leader.png",Vector2(-12.5,-9.5),Vector2.ZERO).z_index=129
        if locked:
            _image(slot,"idOpenLevelBG","UIPlay/SelectForm/suoding.png",Vector2(-18,132),Vector2(0,1))
            _label(slot,"idOpenLevel",str((i+3)*10)+"级解锁",Vector2(65,100),20,"000000")
        var tap:=Button.new(); tap.name="idTap"; tap.flat=true; tap.size=slot.size; tap.mouse_filter=Control.MOUSE_FILTER_STOP; tap.disabled=not known or locked; tap.pressed.connect(func(): _select_iid(iid)); slot.add_child(tap)
    _image(_body,"idCapBG","UIPlay/FormMain/FightCap_BG.png",Vector2(212.5,692.29))
    var cap: TextureRect=_image(_body,"idFriCapBG" if friend else "idMainCapBG","UIPlay/SelectForm/zhanlijiacheng.png" if friend else "UIPlay/FormMain/FormMain_zhandouli.png",Vector2(80,692.29))
    _label(cap,"idCap","?",Vector2(180 if friend else 136,cap.size.y-30),30,"ffeba3",Vector2(0,0.5))
    var friend_btn: TextureButton=_action(_body,"idBtnMain" if friend else "idBtnFriend","UIPlay/SelectForm/btn_zhuli_nor.png" if friend else "UIPlay/SelectForm/btn_friends_nor.png",Vector2(72,248 if _battle else 598),Vector2(144,98),func(): change_form(_form-_form_count if friend else _form+_form_count),_form_count<2); friend_btn.z_index=1000
    if not _battle: _action(_body,"idBtnChange","UIPlay/SelectForm/btn_change_nor.png",Vector2(568,598),Vector2(144,98),func(): _last_intent="CARDLIST_BLOCKED",true)
    var decor: Control=_node(_body,"idDecoration",Vector2(320,602),Vector2.ZERO); decor.visible=_battle
    _image(decor,"idFunLeft","UIPlay/SelectForm/funLeft.png",Vector2(-214,0)); _image(decor,"idFunRight","UIPlay/SelectForm/funRight.png",Vector2(214,0))
    for i in range(4):
        var b: TextureButton=_button(decor,["idBtnEat","idBtnForm","idBtnEquip","idBtnDesc"][i],"UIPlay/btn-3-nor.png",Vector2(-200 if i<2 else 200,-30 if i%2==0 else 30),Vector2(105,38),func(): _dispatch_action(i),i!=2)
        b.texture_pressed=_tex("UIPlay/btn-3-sel.png"); b.texture_disabled=_tex("UIPlay/btn-3-dis.png")
        _label(b,"idText",["升 级","变 更","穿 戴","详 情"][i],Vector2(52.5,19),25,"ffffff",Vector2(0.5,0.5),"UIFont/25haohan.fnt"); b.visible=_selected>0
    if _battle and not _active_rows().is_empty() and _form<6: _action(_body,"idSelectForm","UIPlay/SelectForm/btn_kaizhan_nor.png",Vector2(324,607),Vector2(146,146),func(): _last_intent="BATTLE_BLOCKED",true)
    if friend:
        var addpanel: TextureRect=_image(_body,"idFirAddPanel","UIPlay/SelectForm/capAddBG.png",Vector2(323,589.5)); addpanel.z_index=300
        _label(addpanel,"idAttLabel","主队攻击",addpanel.size*0.5+Vector2(0,-10),20,"ffcd93",Vector2(1,0.5)); _label(addpanel,"idDefLabel","主队防御",addpanel.size*0.5+Vector2(0,25),20,"ffcd93",Vector2(1,0.5))
        _label(addpanel,"idAttAdd","?",addpanel.size*0.5+Vector2(10,-10),20,"ffcd93",Vector2(0,0.5)); _label(addpanel,"idDefAdd","?",addpanel.size*0.5+Vector2(10,25),20,"ffcd93",Vector2(0,0.5))
    if _standalone:
        for id in ["idAttack","idDef"]:
            var old: Node=_host.get_node_or_null(id)
            if old!=null: _host.remove_child(old); old.queue_free()
        if not friend:
            var mode: TextureButton=_action(_host,"idDef" if attack else "idAttack","UIPlay/FormMain/btn_fangyu_nor.png" if attack else "UIPlay/FormMain/btn_gongji_nor.png",Vector2(575,55),Vector2(129,111),func(): change_form(1 if attack else 0)); mode.z_index=113
func _dispatch_action(i: int) -> void:
    if i==2: _ask_equip()
    else: _blocked_action()
func _blocked_action() -> void:
    _last_intent="TRANSACTION_BLOCKED"
func report() -> Dictionary:
    return {"scope":"DETACHED_FORM_SNAPSHOT" if _forms.has(_form) else "FORMATION_UNAVAILABLE","form_id":_form,"selected":_selected,"battle":_battle,"gameplay_authorized":false,"master_blocked":14,"missing":_missing.duplicate(),"last_intent":_last_intent}
