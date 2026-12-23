extends Control
# Detached snapshot presenter. No real battle entry, network, account, or settlement.
const Driver=preload("res://scripts/original_brain/original_fight_round_driver_stage93d6t6e.gd")
const RES="res://legacy_res/"
const M=[Vector2(-120,273),Vector2(0,346),Vector2(120,273),Vector2(-240,200),Vector2(0,200),Vector2(240,200)]
const W=[Vector2(-240,273),Vector2(0,273),Vector2(240,273),Vector2(-120,200),Vector2(0,345),Vector2(120,200)]
# Provisional display palette; native setColorByStr RGB implementation not recovered.
const COLORS={"white":"FFFFFF","green":"00FF00","blue":"00CCFF","purple":"C770FF","orange":"FE8A01","red":"FF4444"}
var _driver: RefCounted
var _visuals: Dictionary
var _forms: Dictionary
var _kind: String
var _cells: Dictionary={}
var _bars: Dictionary={}
var _missing: Array=[]
var _names: bool=true
var _players: Control
var _round_bg: TextureRect
var _round_label: Control
var _name_btn: TextureButton
var _speed: Control
var _pass: TextureButton
var _bg: TextureRect
var _top: Control
var _bottom: Control
var _font: Font
var _round_text: String="0/30"
var _prepared: bool=false

func _texture(path: String) -> Texture2D:
    if path.is_empty(): return null
    var p: String=RES+path.trim_prefix("Res/")
    if not ResourceLoader.exists(p):
        if not _missing.has(path): _missing.append(path)
        return null
    return load(p) as Texture2D
func _group(parent: Node,id: String,sz: Vector2=Vector2.ZERO) -> Control:
    var n:=Control.new();n.name=id;n.size=sz;n.mouse_filter=Control.MOUSE_FILTER_IGNORE;parent.add_child(n);return n
func _sprite(parent: Node,id: String,path: String,center: Vector2,sc: float=1.0) -> TextureRect:
    var n:=TextureRect.new();n.name=id;n.mouse_filter=Control.MOUSE_FILTER_IGNORE;n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;n.stretch_mode=TextureRect.STRETCH_SCALE;n.texture=_texture(path)
    if n.texture!=null: n.size=n.texture.get_size()*sc
    n.position=center-n.size*0.5;n.set_meta("source_path",path);n.set_meta("source_scale",sc);parent.add_child(n);return n
func _label(parent: Node,id: String,value: String,center: Vector2,fs: int=20,color: String="FFFFFF") -> Label:
    var n:=Label.new();n.name=id;n.text=value;n.mouse_filter=Control.MOUSE_FILTER_IGNORE;n.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;n.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    if _font!=null: n.add_theme_font_override("font",_font)
    n.add_theme_font_size_override("font_size",fs);n.add_theme_color_override("font_color",Color(color));n.size=Vector2(260,32);n.position=center-n.size*0.5;parent.add_child(n);return n
func _bitmap(parent: Control,value: String,font_key: String,sc: float=1.0) -> void:
    for n in parent.get_children(): parent.remove_child(n);n.queue_free()
    var metrics: Dictionary=_visuals["fonts"][font_key];var file: String="Res/UIFont/huihe35.png" if font_key=="huihe35" else "Res/UIFont/num-purple.png";var texture: Texture2D=_texture(file);var x: float=0
    for i in range(value.length()):
        var g: Array=metrics["chars"].get(str(value.unicode_at(i)),[])
        if g.size()!=7:
            if not _missing.has("glyph:"+font_key+":"+value.substr(i,1)): _missing.append("glyph:"+font_key+":"+value.substr(i,1))
            continue
        var a:=AtlasTexture.new();a.atlas=texture;a.region=Rect2(float(g[0]),float(g[1]),float(g[2]),float(g[3]));var node:=TextureRect.new();node.texture=a;node.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;node.mouse_filter=Control.MOUSE_FILTER_IGNORE;node.size=Vector2(float(g[2]),float(g[3]))*sc;node.position=Vector2(x+float(g[4])*sc,float(g[5])*sc);parent.add_child(node);x+=float(g[6])*sc
    parent.size=Vector2(x,float(metrics["line_height"])*sc);parent.set_meta("text",value)
func _bar(parent: Control,id: String,path: String) -> TextureProgressBar:
    var n:=TextureProgressBar.new();n.name=id;n.texture_progress=_texture(path);n.fill_mode=TextureProgressBar.FILL_LEFT_TO_RIGHT;n.max_value=100;n.step=0.0;n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    if n.texture_progress!=null: n.size=n.texture_progress.get_size()
    n.position=Vector2(66,167)-n.size*0.5;n.set_meta("source_path",path);parent.add_child(n);return n
func _set_bar(n: TextureProgressBar,value: float) -> void:
    # Keep requested value separately: native ProgressTimer overshoot behavior is unresolved.
    n.set_meta("raw_percentage",value);n.value=clampf(value,0,100)
func configure(report: Dictionary,config: Dictionary,visuals: Dictionary,fight_type: String) -> bool:
    if _prepared or OS.get_environment("JN_O13_T7A_EXPLICIT_TEST")!="1": return false
    if not visuals.has("forms") or not visuals.has("Cards") or not visuals.has("Fabaos") or not visuals.has("fonts"): return false
    for k in ["player_form","enemy_form"]:
        if int(visuals["forms"].get(k,99)) not in [-1,0,1]: return false
    _driver=Driver.new()
    if not _driver.call("prepare",report,config): return false
    _visuals=visuals.duplicate(true);_forms=_visuals["forms"];_kind=fight_type
    _font=load(RES+"UIFont/fzzy.ttf") as Font
    if _font==null: return false
    size=Vector2(640,1138);mouse_filter=Control.MOUSE_FILTER_STOP;clip_contents=true
    var cover:=ColorRect.new();cover.color=Color.BLACK;cover.mouse_filter=Control.MOUSE_FILTER_IGNORE;cover.name="LayerColor";add_child(cover);cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _bg=_sprite(self,"idBeiJingSprite","Res/UIFight/ground-1.jpg",Vector2.ZERO)
    _group(self,"idDieLayer");_players=_group(self,"idPlayers");_top=_group(self,"idTopCenter");_bottom=_group(self,"idBottomCenter")
    for i in range(12):
        var n:=_group(_players,"idPlayer"+str(i+1),Vector2(132,160));n.pivot_offset=Vector2(66,80);n.hide();n.set_meta("faceUpScale",1 if i<6 else -1);_cells[str(i)]=n
    for id in ["idSkillMask","idEffectBottom","idEffectFire","idEffectRoot","idEffectNoScale","idHpRoot","idSpecialEffectRoot","idFabaoStatus","idCountBack","idFabaoBuff","idBilibili","idAuto","idCancelAuto","idDanMuOpen","idDanMuClose"]:
        var n:=_group(self,id);n.hide()
    for row in _runtime()["fighter"]["fighters"]:
        if not _build_fighter(row): return false
    _round_bg=_sprite(self,"RoundBackground","Res/UIFight/round.png",Vector2.ZERO);_round_label=_group(_round_bg,"idRound");_bitmap(_round_label,"0/30","huihe35");_round_label.position=Vector2(85,_round_bg.size.y-_round_label.size.y)
    _name_btn=TextureButton.new();_name_btn.name="idNameBtn";_name_btn.texture_normal=_texture("Res/UIPlay/1px.png");_name_btn.ignore_texture_size=true;_name_btn.stretch_mode=TextureButton.STRETCH_SCALE;_name_btn.modulate.a=0;_name_btn.mouse_filter=Control.MOUSE_FILTER_STOP;add_child(_name_btn);_name_btn.pressed.connect(_toggle_names)
    _pass=TextureButton.new();_pass.name="idPass";_pass.texture_normal=_texture("Res/UIFight/btn-pass-nor.png");_pass.texture_pressed=_texture("Res/UIFight/btn-pass-sel.png");_pass.ignore_texture_size=true;_pass.stretch_mode=TextureButton.STRETCH_SCALE;_pass.size=Vector2(95,52);_pass.disabled=true;_pass.hide();add_child(_pass)
    _speed=_group(self,"idScaleWin",Vector2(100,100));_sprite(_speed,"ScaleX","Res/UIFight/scale-x.png",Vector2(50,56));_sprite(_speed,"idScaleSprite","Res/UIFight/scale-1.png",Vector2(90,50));_speed.hide()
    _layout();resized.connect(_layout);_prepared=_missing.is_empty();return _prepared
func _runtime() -> Dictionary: return _driver.call("snapshot")["clock"]["runtime"]
func _build_fighter(row: Dictionary) -> bool:
    var d: Dictionary=row["data"];var key: String=str(int(d["m_pos"]));var cfg: Dictionary=_visuals["Cards"].get(str(int(d["m_card_id"])),{})
    if cfg.is_empty() or int(d.get("m_hp_max_orig",0))<=0: return false
    var n: Control=_cells[key];var boss: bool=int(d.get("m_boss",0))==1;var color: String="red" if boss else str(cfg["color"]);var icon: String=str(cfg["c_icon"]);var big: bool=floori(float(int(icon)%100000000)*0.0000001)>3;var sc: float=0.6 if boss or big else 1.0
    n.scale=Vector2.ONE*(1.67 if boss else 1.0);n.set_meta("card_id",int(d["m_card_id"]));n.set_meta("boss",boss)
    _sprite(n,"idShader","Res/UIPlay/card_shadows.png",Vector2(94,110));_group(n,"idWater");_group(n,"idEffBottom")
    _sprite(n,"idCardBG","Res/UIQuality/card_backg_"+color+".png",Vector2(66,80),0.38);_group(n,"idGround")
    _sprite(n,"idHeadImage","Res/Cards/fight/"+icon+"_"+str(int(d["m_poState"])-1)+".png",Vector2(66,78),sc)
    var maxbar:=_bar(n,"idHpMaxProgress","Res/UIFight/xue-di.png");var pale:=_bar(n,"idHpAProgress","Res/UIFight/xue-hongA.png");var hpbar:=_bar(n,"idHpProgress","Res/UIFight/xue-hong.png")
    _sprite(n,"idColor","Res/UIQuality/colorB-"+color+"_m.png",Vector2(66,80));_sprite(n,"idFabaoBack","Res/UIPlay/Race/b-white.png",Vector2(115,128),0.7).hide();_group(n,"idProfession").hide()
    var race:=_sprite(n,"idRace","Res/UIIcon/Profession/"+str(int(cfg["c_profession"]))+".png",Vector2(23,10),0.63);race.visible=not str(cfg.get("race","")).is_empty()
    var flower:=_sprite(n,"idDingHun","Res/UIPlay/Marry/flower_small.png",Vector2(110,156),0.63);flower.position.y=156-flower.size.y;flower.visible=int(d["m_card_id"]/10)%10==1
    var ring:=_sprite(n,"idJieHun","Res/UIPlay/Marry/ring_small.png",Vector2(110,156),0.63);ring.position.y=156-ring.size.y;ring.visible=int(d["m_card_id"]/10)%10==2
    _label(n,"idCardLabel","",Vector2(0,80)).hide();_label(n,"idFaBaoLabel","",Vector2(0,100)).hide();_label(n,"idHpLabel","",Vector2(70,180)).hide();_label(n,"idNameLabel",str(cfg["name"]),Vector2(68,185),20,str(COLORS.get(color,"FFFFFF")));_label(n,"idPosLabel",str(int(key)+1),Vector2(66,80),30).hide()
    _group(n,"idRoundLabel").hide();_group(n,"idEffectLow");var gear:=_group(n,"idFabao1",Vector2(64,64));gear.position=Vector2(155,55)-Vector2(32,32)*0.83;gear.scale=Vector2.ONE*0.83;gear.hide();var gi:=TextureRect.new();gi.name="idHeadImage";gi.hide();gear.add_child(gi)
    _group(n,"idEffect");var face:=_group(n,"idEffectFace");face.rotation_degrees=180 if int(key)>=6 else 0;_group(n,"idHuDunSprite");_group(n,"idPoJia")
    _bars[key]={"max":maxbar,"pale":pale,"hp":hpbar,"last":[],"off":0.0,"cut":0.0};_sync_row(row,0,true);n.show();return true
func _layout() -> void:
    if _bg==null: return
    _bg.position=size*0.5-_bg.size*0.5;_round_bg.position=Vector2(size.x-150,46)-_round_bg.size*0.5;_name_btn.position=(size-Vector2(640,1138))*0.5;_name_btn.size=Vector2(640,1138);_pass.position=Vector2(569.5,size.y-42)-_pass.size*0.5;_speed.position=Vector2(40,size.y-47)-_speed.size*0.5
    _top.position=Vector2(size.x*0.5,200);_bottom.position=Vector2(size.x*0.5,size.y-200)
    for i in range(12):
        var n: Control=_cells[str(i)];var form: int=int(_forms["player_form" if i<6 else "enemy_form"]);var p: Vector2=(W if form==1 else M)[i%6]
        if i==10 and form==1: p.y=346
        var center:=Vector2(size.x*0.5+p.x,size.y-p.y if i<6 else p.y);n.position=center-Vector2(66,80);n.set_meta("standPos",center)
func _toggle_names() -> void:
    _names=not _names
    for key in _bars: (_cells[key].get_node("idNameLabel") as Label).visible=_names
func _sync_row(row: Dictionary,round_no: int,initial: bool=false) -> void:
    var d: Dictionary=row["data"];var key: String=str(int(d["m_pos"]));var n: Control=_cells[key];var b: Dictionary=_bars[key];var hp: int=int(d["m_hp"]);var mx: int=int(d["m_hp_max"]);var orig: int=int(d["m_hp_max_orig"]);var prev: int=int(row["beforeHP"]);var current: Array=[hp,mx,prev]
    if initial or current!=b["last"]:
        _set_bar(b["max"],float(mx)*100/orig);_set_bar(b["hp"],float(hp)*100/orig);b["off"]=float(prev-hp);b["cut"]=float(b["off"])/30.0;b["last"]=current
        if initial: _set_bar(b["pale"],float(hp)*100/orig)
        (n.get_node("idHpLabel") as Label).text=str(hp)+"/"+str(prev)+"$"+str(orig)
    var idx: int=int(row.get("index",0));var gi: TextureRect=n.get_node("idFabao1/idHeadImage") as TextureRect;var old_id: int=int(gi.get_meta("gear_id",0));var gid: int=0
    if idx>0:
        gid=int(d["m_fabaos"][idx-1]["m_fabao_id"]);var cfg: Dictionary=_visuals["Fabaos"].get(str(gid),{})
        if not cfg.is_empty() and old_id!=gid:
            gi.texture=_texture("Res/Fabaos/MiniFabaos/"+str(cfg["c_icon"])+".png")
            if gi.texture!=null: gi.size=gi.texture.get_size()*0.5;gi.position=Vector2(32,32)-gi.size*0.5
        elif cfg.is_empty() and not _missing.has("gear:"+str(gid)): _missing.append("gear:"+str(gid))
        if round_no>0:
            var left: int=int(d["m_fabaos"][idx-1]["m_round"])+1-round_no
            if left!=0: n.get_node("idRoundLabel").set_meta("text",str(left))
    gi.set_meta("gear_id",gid);gi.hide();n.get_node("idRoundLabel").hide()
func tick_hp() -> void:
    # Source UpdateTimer: one callback, no assumption about native timer scheduling.
    for key in _bars:
        var b: Dictionary=_bars[key];b["off"]=maxf(float(b["off"])-float(b["cut"]),0.0);var last: Array=b["last"];var row: Dictionary={}
        for r in _runtime()["fighter"]["fighters"]:
            if str(int(r["data"]["m_pos"]))==key: row=r;break
        if not row.is_empty(): _set_bar(b["pale"],(float(last[0])+float(b["off"]))*100/float(row["data"]["m_hp_max_orig"]))
func _refresh(hide_finished_dead: bool=false) -> void:
    var s: Dictionary=_driver.call("snapshot");var rt: Dictionary=s["clock"]["runtime"]
    for row in rt["fighter"]["fighters"]:
        _sync_row(row,int(s["round"]));var key: String=str(int(row["data"]["m_pos"]))
        if hide_finished_dead and rt["dead"][key]: _cells[key].hide()
    var label: String=str(s["round"])+"/30"
    if label!=_round_text: _round_text=label;_bitmap(_round_label,label,"huihe35")
    _speed.visible=int(s["round"])>0 and not _kind.begins_with("GUIDE_FIGHT_")
func preview_intro() -> bool: return _driver.call("acknowledge_intro")
func preview_step() -> bool:
    var ok: bool=_driver.call("step")
    if ok: _refresh()
    return ok
func preview_advance(ticket: int,p: float) -> bool:
    var ok: bool=_driver.call("advance",ticket,p)
    if ok: _refresh()
    return ok
func preview_finish(ticket: int) -> bool:
    var ok: bool=_driver.call("finish",ticket)
    if ok: _refresh(true)
    return ok
func preview_tail(seconds: float) -> bool: return _driver.call("acknowledge_tail",seconds)
func snapshot() -> Dictionary: return _driver.call("snapshot")
func view_report() -> Dictionary:
    var rows: Dictionary={}
    for key in _bars:
        var n: Control=_cells[key];var b: Dictionary=_bars[key];var head: TextureRect=n.get_node("idHeadImage") as TextureRect;var nm: Label=n.get_node("idNameLabel") as Label
        rows[key]={"center":[n.position.x+66,n.position.y+80],"visible":n.visible,"card_id":n.get_meta("card_id"),"scale":n.scale.x,"portrait":head.get_meta("source_path"),"portrait_loaded":head.texture.resource_path if head.texture!=null else "","portrait_scale":head.get_meta("source_scale"),"frame":n.get_node("idColor").get_meta("source_path"),"bg":n.get_node("idCardBG").get_meta("source_path"),"race":n.get_node("idRace").get_meta("source_path"),"name":nm.text,"name_visible":nm.visible,"gear_hidden":not n.get_node("idFabao1/idHeadImage").visible,"round_hidden":not n.get_node("idRoundLabel").visible,"dinghun":n.get_node("idDingHun").visible,"jiehun":n.get_node("idJieHun").visible,"hp":b["hp"].get_meta("raw_percentage"),"hp_rendered":b["hp"].value,"max_rendered":b["max"].value,"pale_rendered":b["pale"].value,"max":b["max"].get_meta("raw_percentage"),"pale":b["pale"].get_meta("raw_percentage")}
    return {"rows":rows,"missing":_missing.duplicate(),"round":_round_label.get_meta("text"),"round_glyph_count":_round_label.get_child_count(),"speed_visible":_speed.visible,"pass_visible":_pass.visible,"size":[size.x,size.y],"settlement_authorized":false}
