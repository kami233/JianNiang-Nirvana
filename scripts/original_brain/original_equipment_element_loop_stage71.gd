extends Control
# TLKuangTouxiangkuangAEx -> TLKuang_kapaitouxiangkuang_A.
# The source sprite stencil is evaluated in fixed local coordinates, not rotated
# with the swept highlight. This specialized adapter does not modify A7I.
const CONTRACT="res://legacy_ui/original_brain/A11E_ELEMENT_LOOP_CONTRACT.json"
const ATLAS="res://legacy_res/Animation/Kuang_guang.png"
const CODE="""
shader_type canvas_item;
render_mode unshaded, blend_add;
uniform sampler2D atlas_tex : source_color, filter_linear, repeat_disable;
uniform vec2 atlas_size=vec2(840.0,377.0);
uniform vec4 sprite_region;
uniform vec4 mask_region;
uniform vec2 sprite_center=vec2(0.0);
uniform vec2 sprite_scale=vec2(1.0);
uniform float angle=0.0;
uniform float strength=0.0;
uniform float threshold=0.1;
uniform bool clipped=false;
vec4 region_sample(vec4 region, vec2 xy) {
    vec2 local=xy+region.zw*0.5;
    if (any(lessThan(local,vec2(0.0))) || any(greaterThanEqual(local,region.zw))) { return vec4(0.0); }
    vec2 safe_pixel=clamp(local,vec2(0.5),region.zw-vec2(0.5));
    return texture(atlas_tex,(region.xy+safe_pixel)/atlas_size);
}
void fragment() {
    vec2 p=(UV-vec2(0.5))*108.0;
    vec2 d=p-sprite_center;
    float c=cos(angle);
    float s=sin(angle);
    vec2 local=vec2(c*d.x+s*d.y,-s*d.x+c*d.y)/sprite_scale;
    vec4 pixel=region_sample(sprite_region,local);
    float mask=1.0;
    if (clipped) { mask=region_sample(mask_region,p).a>threshold ? 1.0 : 0.0; }
    COLOR=vec4(pixel.rgb,pixel.a*strength*mask);
}
"""
var contract: Dictionary={}
var elapsed: float=0.0
var _ready_loop: bool=false
var _atlas: Texture2D
var _bottom: ShaderMaterial
var _sweep: ShaderMaterial
var _shown_frame: float=0.0

func _region(key: String) -> Vector4:
    var a: Array=contract["frames"][key]["frame"]
    return Vector4(float(a[0]),float(a[1]),float(a[2]),float(a[3]))

func _layer(label: String, key: String, clipped: bool, scale_value: Vector2, sh: Shader) -> ShaderMaterial:
    var rect: ColorRect=ColorRect.new()
    rect.name=label
    rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
    rect.position=Vector2(-54,-54)
    rect.size=Vector2(108,108)
    rect.color=Color.WHITE
    var mat: ShaderMaterial=ShaderMaterial.new()
    mat.shader=sh
    mat.set_shader_parameter("atlas_tex",_atlas)
    mat.set_shader_parameter("sprite_region",_region(key))
    mat.set_shader_parameter("mask_region",_region("Kuang_guang_touxiang_baibian_A"))
    mat.set_shader_parameter("threshold",float(contract["threshold"]))
    mat.set_shader_parameter("clipped",clipped)
    mat.set_shader_parameter("sprite_scale",scale_value)
    rect.material=mat
    add_child(rect)
    return mat

func configure() -> bool:
    if _ready_loop: return false
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(CONTRACT))
    if not raw is Dictionary: return false
    contract=raw
    if int(contract.get("fps",0))!=30 or int(contract.get("period",0))!=60: return false
    if not ResourceLoader.exists(ATLAS): return false
    _atlas=load(ATLAS) as Texture2D
    if _atlas==null or _atlas.get_size()!=Vector2(840,377): return false
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    size=Vector2.ZERO
    position=Vector2.ZERO
    var sh: Shader=Shader.new()
    sh.code=CODE
    var bs: Array=contract["bottom_scale"]
    _bottom=_layer("SourceBottomGlow","Kuang_guang_diguang",false,Vector2(float(bs[0]),float(bs[1])),sh)
    var sc: float=float(contract["sweep_scale"])
    _sweep=_layer("SourceClippedSweep","Kuang_guang_bianyuanguang_A",true,Vector2(sc,sc),sh)
    _ready_loop=true
    show_frame(0.0)
    set_process(true)
    return true

func _track(key: String, f: float) -> float:
    var a: Array=contract[key]
    if f<=float(a[0][0]): return float(a[0][1])
    for i in range(1,a.size()):
        var hi: float=float(a[i][0])
        var lo: float=float(a[i-1][0])
        if f<=hi: return lerpf(float(a[i-1][1]),float(a[i][1]),(f-lo)/(hi-lo))
    return float(a.back()[1])

func sample_frame(frame_value: float) -> Dictionary:
    var f: float=fposmod(frame_value,float(contract["period"]))
    var alpha: float=0.0
    if f<float(contract["sweep_duration"]): alpha=clampf((float(contract["sweep_base_alpha"])+_track("sweep_alpha",f))/255.0,0.0,1.0)
    return {"frame":f,"sweep_alpha":alpha,"rotation":_track("sweep_rotation",f),"bottom_alpha":clampf((float(contract["bottom_base_alpha"])+_track("bottom_alpha",f))/255.0,0.0,1.0),"bottom_x":float(contract["bottom_pos"][0])+_track("bottom_x",f)}

func show_frame(frame_value: float) -> void:
    if not _ready_loop: return
    var s: Dictionary=sample_frame(frame_value)
    _shown_frame=float(s["frame"])
    _sweep.set_shader_parameter("angle",deg_to_rad(float(s["rotation"])))
    _sweep.set_shader_parameter("strength",float(s["sweep_alpha"]))
    _bottom.set_shader_parameter("strength",float(s["bottom_alpha"]))
    # The packed bottom sprite has a +1 Cocos Y trim offset, hence -1 here.
    var off: Array=contract["frames"]["Kuang_guang_diguang"]["offset"]
    _bottom.set_shader_parameter("sprite_center",Vector2(float(s["bottom_x"])+float(off[0]),-float(contract["bottom_pos"][1])-float(off[1])))

func _process(delta: float) -> void:
    if not _ready_loop: return
    elapsed+=delta
    show_frame(elapsed*float(contract["fps"]))

func loop_report() -> Dictionary:
    return {"ok":_ready_loop,"atlas_size":Vector2i(_atlas.get_size()) if _atlas!=null else Vector2i.ZERO,"mask_threshold":float(contract.get("threshold",0.0)),"frame":_shown_frame,"fps":30,"period":60,"scope":"SOURCE_KEYFRAMES_SHADER_ADAPTER"}
