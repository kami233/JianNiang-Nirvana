extends Node2D
# Geometry from UIFabaoEnhance.xml; source glyphs from qiang40/45.fnt.
const ROOT_PATH="res://legacy_res/UIPlay/FabaoEnhance/"
const GLYPHS={"40":{"height":47,"rows":{"0":[44,0,35,49,-6,-1,27],"1":[167,0,27,49,-6,-1,19],"2":[85,0,35,49,-6,-1,27],"3":[126,0,35,49,-6,-1,27],"4":[0,50,35,49,-6,-1,27],"5":[41,50,35,49,-6,-1,27],"6":[82,50,35,49,-6,-1,27],"7":[82,100,34,49,-6,-1,26],"8":[123,50,35,49,-6,-1,27],"9":[0,100,35,49,-6,-1,27]}},"45":{"height":53,"rows":{"0":[44,0,38,55,-6,-1,30],"1":[147,112,29,55,-6,-1,21],"2":[85,0,38,55,-6,-1,30],"3":[126,0,38,55,-6,-1,30],"4":[167,0,38,55,-6,-1,30],"5":[0,56,38,55,-6,-1,30],"6":[41,56,38,55,-6,-1,30],"7":[0,112,36,55,-6,-1,28],"8":[82,56,38,55,-6,-1,30],"9":[123,56,38,55,-6,-1,30]}}}
var light1: Sprite2D
var light2: Sprite2D
var words: Node2D
var title_sprite: Sprite2D
var power_group: Node2D
var level_group: Node2D
var power_digits: Node2D
var level_digits: Node2D
var active: bool=false
var history: Array=[]
var _anim: Tween
var _pop: Tween
func sprite_at(parent: Node2D,n: String,path: String,at: Vector2) -> Sprite2D:
    var s:=Sprite2D.new()
    s.name=n;s.texture=load(path) as Texture2D;s.position=at;parent.add_child(s)
    return s
func build() -> bool:
    name="A12B_Effects"
    light1=sprite_at(self,"idEffectBack1",ROOT_PATH+"enhanceeffect-di.png",Vector2(320,274))
    light2=sprite_at(self,"idEffectBack2",ROOT_PATH+"enhanceeffect-di.png",Vector2(320,274))
    for s in [light1,light2]:
        var mat:=CanvasItemMaterial.new();mat.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD;s.material=mat;s.hide()
    words=Node2D.new();words.name="idEffectNode";words.position=Vector2(320,344);add_child(words)
    title_sprite=sprite_at(words,"idTextSucess",ROOT_PATH+"text-success.png",Vector2(0,-80))
    power_group=Node2D.new();power_group.name="idWeiLi";power_group.position=Vector2(-40,-150);words.add_child(power_group)
    var a: Sprite2D=sprite_at(power_group,"idTextWeiLi",ROOT_PATH+"text-weili.png",Vector2.ZERO)
    power_digits=Node2D.new();power_digits.name="idPowerNum";power_digits.position=Vector2(65,0);power_group.add_child(power_digits)
    level_group=Node2D.new();level_group.name="idDengJi";level_group.position=Vector2(0,-10);words.add_child(level_group)
    var b: Sprite2D=sprite_at(level_group,"idTextTiShen",ROOT_PATH+"text-tishen.png",Vector2.ZERO)
    level_digits=Node2D.new();level_digits.name="idLevelNum";level_digits.position=Vector2(25,0);level_group.add_child(level_digits)
    words.hide()
    return light1.texture!=null and light2.texture!=null and title_sprite.texture!=null and a.texture!=null and b.texture!=null and ResourceLoader.exists(ROOT_PATH+"text-baoji.png") and ResourceLoader.exists("res://legacy_res/UIFont/qiang40_0.png") and ResourceLoader.exists("res://legacy_res/UIFont/qiang45_0.png")
func digits(parent: Node2D,value: int,font_size: int,centered: bool) -> void:
    for c in parent.get_children():
        parent.remove_child(c);c.queue_free()
    var table: Dictionary=GLYPHS[str(font_size)];var atlas: Texture2D=load("res://legacy_res/UIFont/qiang"+str(font_size)+"_0.png") as Texture2D
    var text: String=str(value);var width: float=0.0
    for ch in text: width+=float(table["rows"][ch][6])
    var x: float=-width*0.5 if centered else 0.0
    for ch in text:
        var row: Array=table["rows"][ch];var t:=AtlasTexture.new();t.atlas=atlas;t.region=Rect2(float(row[0]),float(row[1]),float(row[2]),float(row[3]));t.filter_clip=true
        var g:=Sprite2D.new();g.centered=false;g.texture=t;g.position=Vector2(x+float(row[4]),-float(table["height"])*0.5+float(row[5]));parent.add_child(g);x+=float(row[6])
    parent.set_meta("value",value)
func begin_effect(delta: int,power: int) -> void:
    end_effect()
    var file: String="text-baoji.png" if delta>1 else "text-success.png"
    title_sprite.texture=load(ROOT_PATH+file) as Texture2D
    digits(power_digits,power,40,false);digits(level_digits,delta,45,true)
    for s in [light1,light2]:
        s.scale=Vector2.ONE;s.modulate=Color.WHITE;s.show()
    words.scale=Vector2(2.5,2.5);words.show();active=true
    _anim=create_tween().set_parallel(true)
    _anim.tween_property(light1,"scale",Vector2(2.6,2.6),0.3)
    _anim.tween_property(light2,"scale",Vector2(3.2,3.2),0.6)
    _anim.tween_property(light1,"modulate:a",0.0,0.6)
    _anim.tween_property(light2,"modulate:a",0.0,0.6)
    _pop=create_tween()
    for factor in [1.2,1.3,1.2]: _pop.tween_property(words,"scale",Vector2(factor,factor),0.1)
    history.append({"delta":delta,"power":power,"texture":file})
func end_effect() -> void:
    if _anim!=null and _anim.is_valid(): _anim.kill()
    if _pop!=null and _pop.is_valid(): _pop.kill()
    active=false
    light1.hide();light2.hide();words.hide()
func report() -> Dictionary:
    var mat1: CanvasItemMaterial=light1.material as CanvasItemMaterial
    var mat2: CanvasItemMaterial=light2.material as CanvasItemMaterial
    return {"active":active,"visible":words.is_visible_in_tree(),"lights":light1.is_visible_in_tree() and light2.is_visible_in_tree(),"additive":mat1!=null and mat2!=null and mat1.blend_mode==CanvasItemMaterial.BLEND_MODE_ADD and mat2.blend_mode==CanvasItemMaterial.BLEND_MODE_ADD,"alpha":light1.modulate.a,"scale":light1.scale.x,"word_scale":words.scale.x,"title":title_sprite.texture.resource_path.get_file(),"power":power_digits.get_meta("value",-1),"delta":level_digits.get_meta("value",-1),"glyph_count":power_digits.get_child_count(),"history":history.duplicate(true)}
