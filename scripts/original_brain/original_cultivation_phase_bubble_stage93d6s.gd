extends Control
# Original SCPeiYang.getCardType: retain literal double fractional comparison.
# Known debt: native runtime precision not proven; do not silently repair ==3.
const MESSAGES={"XGJHBS":"终于可以脱离杂鱼身份了。","BSJHMG":"有一个意志在呼唤光芒。","MGJHJN":"净化之光将洗净我的核心。"}
const ATLAS="res://legacy_res/Animation/Peiyang_A_guangxiao.png"
var elapsed: float=0.0
var busy: bool=false
var active_key: String=""
var bubble: TextureRect
var phrase: Label
static func source_kind(id: int) -> String:
    var group: float=floorf(float(id)/1000000.0)
    var digits: float=floorf(float(id)/1000.0)/10.0
    var sixth: float=(digits-floorf(digits))*10.0
    if group==148.0: return "XiaoGuai"
    if group==158.0 and sixth==3.0: return "MoGaiJianNiang"
    if group==158.0: return "Boss"
    return "Other"
static func phase_key(old_id: int,new_id: int) -> String:
    if old_id<=0 or new_id<=0: return ""
    var old_kind: String=source_kind(old_id)
    var new_kind: String=source_kind(new_id)
    if old_kind==new_kind: return ""
    return str({"Boss":"XGJHBS","MoGaiJianNiang":"BSJHMG","Other":"MGJHJN"}.get(new_kind,""))
func _ready() -> void:
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    set_process(false)
func play_transition(old_id: int,new_id: int,font: Font) -> bool:
    var key: String=phase_key(old_id,new_id)
    if busy or key.is_empty() or font==null: return false
    var atlas: Texture2D=load(ATLAS) as Texture2D
    if atlas==null or atlas.get_width()<508 or atlas.get_height()<243: return false
    var region:=AtlasTexture.new();region.atlas=atlas;region.region=Rect2(192,66,316,177)
    bubble=TextureRect.new();bubble.name="Peiyang_A_qipaokuang";bubble.texture=region;bubble.size=Vector2(316,177);bubble.pivot_offset=bubble.size*0.5;bubble.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(bubble)
    phrase=Label.new();phrase.name="idPeiyang_A_qipaokuang_zi";phrase.text=MESSAGES[key];phrase.add_theme_font_override("font",font);phrase.add_theme_font_size_override("font_size",20);phrase.add_theme_color_override("font_color",Color("60381A"));phrase.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;phrase.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;phrase.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;phrase.size=Vector2(252,60);phrase.pivot_offset=phrase.size*0.5;phrase.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(phrase)
    elapsed=0.0;busy=true;active_key=key;apply_frame(0.0);set_process(true);return true
func apply_frame(frame: float) -> void:
    if not is_instance_valid(bubble) or not is_instance_valid(phrase): return
    # Keyframes are relative to their own initial transforms. Cocos Y is up.
    var weight: float=clampf(frame/14.0,0.0,1.0) if frame<=59.0 else clampf((74.0-frame)/15.0,0.0,1.0)
    var center: Vector2=size*0.5
    bubble.position=center+Vector2(87.8,-125.8)+Vector2(71.2,54.4)*weight-bubble.size*0.5
    phrase.position=center+Vector2(87.75,-125.5)+Vector2(74.8,56.5)*weight-phrase.size*0.5
    bubble.scale=Vector2.ONE*(0.1+0.9*weight);phrase.scale=Vector2.ONE*(0.1+0.9*weight)
    bubble.modulate.a=(102.0+153.0*weight)/255.0 if frame<=59.0 else weight
    phrase.modulate.a=(20.0+235.0*weight)/255.0 if frame<=59.0 else weight
func _process(delta: float) -> void:
    elapsed+=delta
    if elapsed<75.0/30.0: apply_frame(elapsed*30.0)
    else:
        if is_instance_valid(bubble): bubble.hide()
        if is_instance_valid(phrase): phrase.hide()
    if elapsed>=4.0:
        if is_instance_valid(bubble): remove_child(bubble);bubble.queue_free()
        if is_instance_valid(phrase): remove_child(phrase);phrase.queue_free()
        bubble=null;phrase=null;busy=false;active_key="";set_process(false)
