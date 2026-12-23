extends "res://scripts/original_brain/original_fight_motion_stage93d6t7b.gd"
var _frames_b1: Dictionary={}
var _waters_b1: Dictionary={}
var _deaths_b1: Dictionary={}
var _intro_b1: Control
var _intro_nodes_b1: Array=[]
var _intro_audio_b1: AudioStreamPlayer
var _intro_age_b1: float=-1.0
var _intro_done_b1: bool=false
var _atlas_ready_b1: bool=false
var _water_age_b1: float=0.0
var _water_paused_b1: bool=false
var _log_b1: Array=[]
func v_b1(a: Array) -> Vector2: return Vector2(float(a[0]),float(a[1]))
func step_b1(frames: Array,t: float) -> String:
    var value: String=str(frames[0][1])
    for row in frames:
        if float(row[0])>t: break
        value=str(row[1])
    return value
func delta_b1(tr: Dictionary,key: String,t: float) -> float:
    return float(sample_b(tr.get(key,[]),t))
func record_b1(kind: String,details: Dictionary={}) -> void:
    var row: Dictionary={"kind":kind,"elapsed":_elapsed};row.merge(details,true);_log_b1.append(row)
func build_atlas_b1() -> bool:
    var images: Dictionary={}
    for id in EFFECT_B1["atlas"]:
        var a: Dictionary=EFFECT_B1["atlas"][id];var sheet: String=a["sheet"]
        if not images.has(sheet):
            var img:=Image.new()
            if img.load(ProjectSettings.globalize_path(RES+sheet.trim_prefix("Res/")))!=OK: return false
            if img==null or img.is_empty(): return false
            if img.is_compressed() and img.decompress()!=OK: return false
            img.convert(Image.FORMAT_RGBA8);images[sheet]=img
        var rect: Array=a["rect"];var color: Array=a["color"];var sz: Array=a["size"]
        var image: Image=Image.create_empty(int(sz[0]),int(sz[1]),false,Image.FORMAT_RGBA8)
        image.fill(Color(0,0,0,0));image.blit_rect(images[sheet],Rect2i(int(rect[0]),int(rect[1]),int(rect[2]),int(rect[3])),Vector2i(int(color[0]),int(color[1])))
        _frames_b1[id]=ImageTexture.create_from_image(image)
    return _frames_b1.size()==EFFECT_B1["atlas"].size()
func sprite_b1(parent: Node,id: String) -> TextureRect:
    var n:=TextureRect.new();n.name=id;n.mouse_filter=Control.MOUSE_FILTER_IGNORE;n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;n.stretch_mode=TextureRect.STRETCH_SCALE;parent.add_child(n);return n
func set_frame_b1(n: TextureRect,id: String,center: Vector2,sc: Vector2) -> void:
    if n.get_meta("atlas_frame","")!=id:
        n.texture=_frames_b1[id];n.set_meta("atlas_frame",id)
    n.size=v_b1(EFFECT_B1["atlas"][id]["size"])*sc;n.position=center-n.size*0.5
func configure_motion_b(m: Dictionary,docs: Dictionary) -> bool:
    if OS.get_environment("JN_O13_T7B1_EXPLICIT_TEST")!="1" or _atlas_ready_b1 or _phase_b!="NEW": return false
    if not build_atlas_b1(): return false
    var sound:=load(RES+"Sounds/Skill/chuji.mp3") as AudioStream
    if sound==null or not super.configure_motion_b(m,docs): return false
    for key in _slots:
        var parent: Control=_cells[key].get_node("idWater") as Control
        var n:=sprite_b1(parent,"Wavestand");_waters_b1[key]=n
        set_frame_b1(n,"Wavestand_A_01",Vector2(66,80),Vector2.ONE*0.83)
    var effect: Control=get_node("idEffectRoot") as Control;effect.show()
    _intro_b1=_group(effect,"TLChuji");_intro_b1.hide()
    for i in range(EFFECT_B1["intro"].size()):
        var d: Dictionary=EFFECT_B1["intro"][i];var n:=sprite_b1(_intro_b1,"Layer"+str(i));n.set_meta("source_z",int(d["z"]));n.hide();_intro_nodes_b1.append(n)
        if d.get("clipped",false):
            var shader:=Shader.new()
            var blend: String="render_mode blend_add; " if d["add"] else ""
            shader.code="shader_type canvas_item; "+blend+"uniform sampler2D mask_tex; uniform vec2 mask_pos; uniform vec2 mask_size; uniform vec2 sprite_pos; uniform vec2 sprite_size; void fragment(){ vec2 p=(sprite_pos+UV*sprite_size-mask_pos)/mask_size; if(p.x<0.0 || p.y<0.0 || p.x>1.0 || p.y>1.0){discard;} if(texture(mask_tex,p).a<0.1){discard;} }"
            var mat:=ShaderMaterial.new();mat.shader=shader;mat.set_shader_parameter("mask_tex",_frames_b1["Yuan_zhezhao"]);n.material=mat
        elif d["add"]:
            var mat:=CanvasItemMaterial.new();mat.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD;n.material=mat
    # Preserve local sprite draw order without raising other UI layers.
    for i in [4,3,2,1,0]: _intro_b1.move_child(_intro_nodes_b1[i],-1)
    _intro_audio_b1=AudioStreamPlayer.new();_intro_audio_b1.stream=sound;_intro_audio_b1.name="ChujiSound";_intro_b1.add_child(_intro_audio_b1)
    _atlas_ready_b1=true;return true
func layer_b1(n: TextureRect,d: Dictionary,t: float) -> void:
    var tr: Dictionary=d["tracks"];var local: float=t-float(d["offset"])
    n.visible=local>=0.0 and local<float(d["duration"]) and not d.get("mask",false)
    var frame: String=step_b1(tr["SpriteFrame"],local) if tr.has("SpriteFrame") else str(d["frame"])
    var center: Vector2=v_b1(d["pos"])+Vector2(delta_b1(tr,"NodePosX",local),delta_b1(tr,"NodePosY",local));center.y=-center.y
    var sc: Vector2=v_b1(d["scale"])+Vector2(delta_b1(tr,"NodeScaleX",local),delta_b1(tr,"NodeScaleY",local))
    set_frame_b1(n,frame,center,sc)
    n.self_modulate.a=clampf((float(d["opacity"])+delta_b1(tr,"NodeOpacity",local))/255.0,0.0,1.0)
    n.set_meta("source_rotation_xy",[delta_b1(tr,"NodeRotationX",local),delta_b1(tr,"NodeRotationY",local)])
func pause_water_b1(value: bool) -> bool:
    if not _atlas_ready_b1: return false
    _water_paused_b1=value;return true
func begin_chuji_b1() -> bool:
    if not _atlas_ready_b1 or _phase_b!="ENTRY_READY" or _intro_age_b1>=0.0: return false
    _intro_age_b1=0.0;_intro_b1.show();_intro_audio_b1.play();record_b1("chuji_begin",{"sound":"Res/Sounds/Skill/chuji.mp3"});update_chuji_b1();return true
func update_chuji_b1() -> void:
    _intro_b1.position=size*0.5-Vector2(0,80)
    var t: float=_intro_age_b1*30.0
    for i in range(_intro_nodes_b1.size()): layer_b1(_intro_nodes_b1[i],EFFECT_B1["intro"][i],t)
    var mask: TextureRect=_intro_nodes_b1[2]
    for i in [3,4]:
        var n: TextureRect=_intro_nodes_b1[i];var mat: ShaderMaterial=n.material as ShaderMaterial
        mat.set_shader_parameter("mask_pos",mask.position);mat.set_shader_parameter("mask_size",mask.size);mat.set_shader_parameter("sprite_pos",n.position);mat.set_shader_parameter("sprite_size",n.size)
    if t>=31.0: _intro_b1.hide()
    if _intro_age_b1>=31.0/30.0+0.3 and not _intro_done_b1:
        _intro_done_b1=true;record_b1("chuji_elapsed")
func start_replay_b() -> bool:
    if not _intro_done_b1: return false
    return super.start_replay_b()
func _present_changes_b() -> void:
    super._present_changes_b()
    for key in _slots:
        if float(_slots[key]["dead_age"])<0 or _deaths_b1.has(key): continue
        var cell: Control=_cells[key];var root_b1:=_group(get_node("idDieLayer"),"TLDie_"+key);root_b1.position=cell.get_meta("standPos")
        var group:=_group(root_b1,"ColorGroup");var nodes: Array=[]
        for i in range(EFFECT_B1["die"].size()):
            var d: Dictionary=EFFECT_B1["die"][i];var n:=sprite_b1(group,"Layer"+str(i));n.set_meta("source_z",int(d["z"]));nodes.append(n)
        for i in [2,1,0]: group.move_child(nodes[i],-1)
        var base: float=1.92 if bool(cell.get_meta("boss",false)) else 1.15;root_b1.scale=Vector2.ONE*base
        _deaths_b1[key]={"root":root_b1,"group":group,"nodes":nodes,"age":0.0,"base":base}
        update_die_b1(key);record_b1("die_begin",{"pos":int(key),"base":base})
func update_die_b1(key: String) -> void:
    var d: Dictionary=_deaths_b1[key];var t: float=float(d["age"])*30.0;var tr: Dictionary=EFFECT_B1["die_parent"];var group: Control=d["group"];var nroot: Control=d["root"]
    nroot.position=_cells[key].get_meta("standPos")
    group.scale=Vector2.ONE*(1.0+delta_b1(tr,"NodeScale",t));var c: Array=sample_b(tr["NodeColor"],t)
    group.modulate=Color(clampf(1.0+float(c[0])/255.0,0,1),clampf(1.0+float(c[1])/255.0,0,1),clampf(1.0+float(c[2])/255.0,0,1),clampf(1.0+delta_b1(tr,"NodeOpacity",t)/255.0,0,1))
    for i in range(d["nodes"].size()): layer_b1(d["nodes"][i],EFFECT_B1["die"][i],t)
func _effects_b(dt: float) -> void:
    super._effects_b(dt)
    if not _atlas_ready_b1: return
    if not _water_paused_b1: _water_age_b1+=dt
    var frame: String=step_b1(EFFECT_B1["water"],fposmod(_water_age_b1*30.0,12.0))
    for key in _waters_b1: set_frame_b1(_waters_b1[key],frame,Vector2(66,80),Vector2.ONE*0.83)
    for key in _deaths_b1:
        _deaths_b1[key]["age"]=float(_deaths_b1[key]["age"])+dt;update_die_b1(key)
    if _intro_age_b1>=0.0 and not _intro_done_b1:
        _intro_age_b1+=dt;update_chuji_b1()
func layer_report_b1(n: TextureRect) -> Dictionary:
    return {"frame":str(n.get_meta("atlas_frame","")),"visible":n.is_visible_in_tree(),"position":[n.position.x,n.position.y],"size":[n.size.x,n.size.y],"alpha":n.self_modulate.a,"z":n.get_meta("source_z",0),"rotation_xy":n.get_meta("source_rotation_xy",[0,0])}
func effects_report_b1() -> Dictionary:
    var w: Dictionary={};var die: Dictionary={};var intro: Array=[]
    for key in _waters_b1: w[key]=layer_report_b1(_waters_b1[key])
    for key in _deaths_b1:
        var d: Dictionary=_deaths_b1[key];var layers: Array=[];var g: Control=d["group"]
        for n in d["nodes"]: layers.append(layer_report_b1(n))
        die[key]={"age":d["age"],"base":d["base"],"layers":layers,"group_alpha":g.modulate.a,"source_duration":100000}
    for n in _intro_nodes_b1: intro.append(layer_report_b1(n))
    return {"ready":_atlas_ready_b1,"frame_count":_frames_b1.size(),"water_age":_water_age_b1,"water":w,"intro":intro,"intro_age":_intro_age_b1,"intro_done":_intro_done_b1,"sound_loaded":is_instance_valid(_intro_audio_b1) and _intro_audio_b1.stream!=null,"deaths":die,"events":_log_b1.duplicate(true),"motion":motion_report_b(),"full_original_certified":false}

const EFFECT_B1={"atlas":{"Chuji_bg":{"color":[0,0,351,93],"offset":[0,0],"rect":[2,2,351,93],"sheet":"Res/Animation/Chuji_zi.png","size":[351,93]},"Chuji_zi01":{"color":[0,0,269,109],"offset":[0,0],"rect":[2,97,269,109],"sheet":"Res/Animation/Chuji_zi.png","size":[269,109]},"Chuji_zi02":{"color":[0,0,253,111],"offset":[0,0],"rect":[2,208,253,111],"sheet":"Res/Animation/Chuji_zi.png","size":[253,111]},"Chuji_zi03":{"color":[0,0,239,114],"offset":[0,0],"rect":[257,208,239,114],"sheet":"Res/Animation/Chuji_zi.png","size":[239,114]},"Kapai_xiachen_01":{"color":[3,0,113,160],"offset":[0,20],"rect":[2,2,113,160],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_03":{"color":[5,3,113,162],"offset":[2,16],"rect":[117,2,113,162],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_05":{"color":[6,8,113,162],"offset":[3,11],"rect":[232,2,113,162],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_07":{"color":[6,15,113,160],"offset":[3,5],"rect":[347,2,113,160],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_09":{"color":[4,19,115,160],"offset":[2,1],"rect":[2,166,115,160],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_11":{"color":[4,24,115,158],"offset":[2,-3],"rect":[119,166,115,158],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_13":{"color":[5,27,113,158],"offset":[2,-6],"rect":[236,166,113,158],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_15":{"color":[5,29,113,158],"offset":[2,-8],"rect":[351,166,113,158],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_17":{"color":[5,30,113,160],"offset":[2,-10],"rect":[2,328,113,160],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_19":{"color":[4,31,113,160],"offset":[1,-11],"rect":[117,328,113,160],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_21":{"color":[2,34,115,158],"offset":[0,-13],"rect":[232,328,115,158],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_23":{"color":[1,33,113,160],"offset":[-2,-13],"rect":[349,328,113,160],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_25":{"color":[0,30,115,160],"offset":[-2,-10],"rect":[2,490,115,160],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_27":{"color":[4,31,113,156],"offset":[1,-9],"rect":[119,490,113,156],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_29":{"color":[6,30,113,162],"offset":[3,-11],"rect":[234,490,113,162],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_31":{"color":[6,33,113,160],"offset":[3,-13],"rect":[349,490,113,160],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_33":{"color":[2,36,115,158],"offset":[0,-15],"rect":[2,654,115,158],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_35":{"color":[2,39,113,160],"offset":[-1,-19],"rect":[119,654,113,160],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_37":{"color":[3,40,113,160],"offset":[0,-20],"rect":[234,654,113,160],"sheet":"Res/Animation/Kapai_xiachen.png","size":[119,200]},"Kapai_xiachen_heiying_YJ":{"color":[2,2,96,112],"offset":[0,0],"rect":[2,2,96,112],"sheet":"Res/Animation/Kapai_xiachen_heiying.png","size":[100,116]},"Kapai_xiachen_yinying_YJ":{"color":[1,2,124,172],"offset":[-1,0],"rect":[2,2,124,172],"sheet":"Res/Animation/Kapai_xiachen_yinying.png","size":[128,176]},"Shengguang_beijing":{"color":[0,0,400,153],"offset":[0,0],"rect":[481,66,400,153],"sheet":"Res/Animation/Shengguang_tiao.png","size":[400,153]},"Shengguang_changtiao":{"color":[0,0,400,7],"offset":[0,0],"rect":[2,2,400,7],"sheet":"Res/Animation/Shengguang_tiao.png","size":[400,7]},"Shengguang_faguangtiao":{"color":[2,2,860,53],"offset":[-2,2],"rect":[2,11,860,53],"sheet":"Res/Animation/Shengguang_tiao.png","size":[868,61]},"Shengguang_jiantiao":{"color":[0,0,477,70],"offset":[0,0],"rect":[2,66,477,70],"sheet":"Res/Animation/Shengguang_tiao.png","size":[477,70]},"Wavestand_A_01":{"color":[0,12,209,254],"offset":[0,2],"rect":[2,2,209,254],"sheet":"Res/Animation/Wavestand_A.png","size":[209,282]},"Wavestand_A_02":{"color":[2,15,207,254],"offset":[1,-1],"rect":[213,2,207,254],"sheet":"Res/Animation/Wavestand_A.png","size":[209,282]},"Wavestand_A_03":{"color":[6,19,197,236],"offset":[0,4],"rect":[2,258,197,236],"sheet":"Res/Animation/Wavestand_A.png","size":[209,282]},"Wavestand_A_04":{"color":[7,25,197,232],"offset":[1,0],"rect":[201,258,197,232],"sheet":"Res/Animation/Wavestand_A.png","size":[209,282]},"Wavestand_A_05":{"color":[19,25,175,230],"offset":[2,1],"rect":[2,496,175,230],"sheet":"Res/Animation/Wavestand_A.png","size":[209,282]},"Wavestand_A_06":{"color":[21,26,173,226],"offset":[3,2],"rect":[179,496,173,226],"sheet":"Res/Animation/Wavestand_A.png","size":[209,282]},"Yuan_zhezhao":{"color":[0,0,100,100],"offset":[0,0],"rect":[2,324,100,100],"sheet":"Res/Animation/Chuji_zi.png","size":[100,100]}},"water":[[0.0,"Wavestand_A_01"],[2.0,"Wavestand_A_02"],[4.0,"Wavestand_A_03"],[6.0,"Wavestand_A_04"],[8.0,"Wavestand_A_05"],[10.0,"Wavestand_A_06"]],"die":[{"add":false,"duration":100000,"frame":"Kapai_xiachen_heiying_YJ","offset":0,"opacity":204,"pos":[-0.05,2.25],"scale":[1.02,1.26],"tracks":{"NodeOpacity":[[0.0,0.0],[2.0,-51.0],[8.0,-51.0],[10.0,-69.0],[11.0,-82.0],[13.0,-105.0],[14.0,-130.0],[15.0,-166.0],[17.0,-204.0]],"NodePosX":[[0.0,0.0],[2.0,2.0],[5.0,1.8],[6.0,0.85],[8.0,0.95],[10.0,-0.85],[11.0,-3.15],[13.0,-2.0],[14.0,1.65],[15.0,2.45],[17.0,-2.2]],"NodePosY":[[0.0,0.0],[2.0,-9.0],[5.0,-22.0],[6.0,-24.3],[8.0,-26.3],[10.0,-29.4],[11.0,-29.55],[13.0,-26.8],[14.0,-27.85],[15.0,-29.5],[17.0,-33.05]],"NodeRotationX":[[0.0,0.0],[2.0,0.0],[5.0,0.25],[6.0,0.28],[8.0,0.51],[10.0,-0.56],[11.0,-0.47],[13.0,1.63],[14.0,-0.55],[15.0,-0.3],[17.0,1.01]],"NodeRotationY":[[0.0,0.0],[2.0,0.0],[5.0,-1.77],[6.0,-1.52],[8.0,-1.27],[10.0,-0.43],[11.0,0.88],[13.0,-0.53],[14.0,2.13],[15.0,1.88],[17.0,0.03]],"NodeScaleX":[[0.0,0.0],[2.0,0.0],[5.0,0.02],[6.0,0.01],[10.0,0.01],[11.0,-0.02],[13.0,-0.01]],"NodeScaleY":[[0.0,0.0],[2.0,0.0],[5.0,-0.02],[6.0,-0.03],[8.0,-0.01],[10.0,-0.01],[11.0,0.0],[13.0,-0.02],[14.0,-0.01],[15.0,-0.01],[17.0,0.0]]},"z":2},{"add":false,"duration":100000,"frame":"Kapai_xiachen_01","offset":0,"opacity":255,"pos":[-1.0,-16.0],"scale":[0.89,0.9],"tracks":{"SpriteFrame":[[0.0,"Kapai_xiachen_01"],[1.0,"Kapai_xiachen_03"],[2.0,"Kapai_xiachen_05"],[3.0,"Kapai_xiachen_07"],[4.0,"Kapai_xiachen_09"],[5.0,"Kapai_xiachen_11"],[6.0,"Kapai_xiachen_13"],[7.0,"Kapai_xiachen_15"],[8.0,"Kapai_xiachen_17"],[9.0,"Kapai_xiachen_19"],[10.0,"Kapai_xiachen_21"],[11.0,"Kapai_xiachen_23"],[12.0,"Kapai_xiachen_25"],[13.0,"Kapai_xiachen_27"],[14.0,"Kapai_xiachen_29"],[15.0,"Kapai_xiachen_31"],[16.0,"Kapai_xiachen_33"],[17.0,"Kapai_xiachen_35"],[18.0,"Kapai_xiachen_37"]]},"z":1},{"add":false,"duration":100000,"frame":"Kapai_xiachen_yinying_YJ","offset":0,"opacity":204,"pos":[13.8,-15.9],"scale":[0.93,0.9],"tracks":{"NodePosX":[[0.0,0.0],[2.0,-0.4],[6.0,-3.45],[8.0,-5.5],[12.0,-11.9],[18.0,-14.5]],"NodePosY":[[0.0,0.0],[2.0,-6.9],[6.0,-15.85],[8.0,-19.2],[12.0,-14.05],[18.0,-23.65]],"NodeRotationY":[[0.0,0.0],[2.0,-0.87],[6.0,-1.95],[8.0,-1.0],[12.0,0.0]]},"z":0}],"die_parent":{"NodeColor":[[0.0,[0.0,0.0,0.0]],[8.0,[0.0,0.0,0.0]],[11.0,[-33.0,-23.0,-15.0]],[15.0,[-87.0,-59.0,-41.0]],[16.0,[-76.0,-48.0,-31.0]],[17.0,[-64.0,-36.0,-18.0]],[18.0,[-46.0,-18.0,0.0]],[19.0,[-28.0,0.0,0.0]],[20.0,[0.0,0.0,0.0]]],"NodeOpacity":[[0.0,0.0],[3.0,-18.0],[6.0,-33.0],[7.0,-36.0],[8.0,-46.0],[11.0,-61.0],[15.0,-87.0],[16.0,-94.0],[17.0,-64.0],[18.0,-15.0],[19.0,0.0]],"NodeScale":[[0.0,0.0],[8.0,0.0],[11.0,-0.02],[15.0,-0.06],[16.0,-0.07],[17.0,-0.08],[18.0,-0.1]]},"intro":[{"add":true,"duration":10,"frame":"Shengguang_changtiao","offset":20,"opacity":0,"pos":[-1.65,49.9],"scale":[3.7,16.83],"tracks":{"NodeOpacity":[[0.0,0.0],[4.0,110.0],[6.0,255.0],[9.0,0.0]],"NodePosX":[[0.0,0.0],[4.0,-0.05],[6.0,0.0]]},"z":4},{"add":false,"duration":25,"frame":"Chuji_zi01","offset":5,"opacity":255,"pos":[-540.05,49.95],"scale":[1,1],"tracks":{"NodeOpacity":[[0.0,0.0],[21.0,0.0],[24.0,-255.0]],"NodePosX":[[0.0,0.0],[4.0,462.5],[5.0,544.5],[6.0,553.05]],"NodePosY":[[0.0,0.0],[5.0,0.0],[6.0,0.55]],"SpriteFrame":[[0.0,"Chuji_zi01"],[4.0,"Chuji_zi01"],[5.0,"Chuji_zi02"],[6.0,"Chuji_zi03"]]},"z":3},{"add":false,"duration":30,"frame":"Yuan_zhezhao","mask":true,"offset":0,"opacity":255,"pos":[-993.25,49.95],"scale":[4.64,4.64],"tracks":{"NodePosX":[[0.0,0.0],[2.0,673.0],[4.0,978.2]],"NodePosY":[[0.0,0.0],[2.0,-7.15],[4.0,-11.95]],"NodeScaleX":[[0.0,0.0],[2.0,5.96],[4.0,12.47]],"NodeScaleY":[[0.0,0.0],[2.0,0.98],[4.0,3.64]]},"z":2},{"add":true,"clipped":true,"duration":10,"frame":"Chuji_bg","offset":20,"opacity":0,"pos":[0.0,50.0],"scale":[4.6,1.99],"tracks":{"NodeOpacity":[[0.0,0.0],[6.0,158.0],[9.0,0.0]],"NodePosY":[[0.0,0.0],[6.0,0.0],[9.0,1.0]]},"z":1},{"add":false,"clipped":true,"duration":30,"frame":"Chuji_bg","offset":0,"opacity":255,"pos":[0.0,50.0],"scale":[4.6,1.99],"tracks":{"NodeOpacity":[[0.0,0.0],[26.0,0.0],[29.0,-255.0]],"NodePosY":[[0.0,0.0],[26.0,0.0],[29.0,1.0]]},"z":0}]}

# T7CH1: common battle audio owner. Explicitly invoked before queue_free by Main.
var _fight_audio_released_b1: bool=false
func _fight_audio_scan_b1(node: Node, stop: bool) -> Dictionary:
    var out: Dictionary={"players":0,"streams":0,"playing":0}
    if not is_instance_valid(node): return out
    if node is AudioStreamPlayer:
        var player: AudioStreamPlayer=node as AudioStreamPlayer
        if stop:
            if player.finished.is_connected(player.queue_free): player.finished.disconnect(player.queue_free)
            player.stop()
            player.stream=null
        out["players"]=1
        out["streams"]=1 if player.stream!=null else 0
        out["playing"]=1 if player.playing else 0
    for child in node.get_children():
        var row: Dictionary=_fight_audio_scan_b1(child,stop)
        for key in out: out[key]=int(out[key])+int(row[key])
    return out
func release_fight_audio_b1() -> Dictionary:
    var before: Dictionary=_fight_audio_scan_b1(self,false)
    if not _fight_audio_released_b1:
        _fight_audio_released_b1=true
        set_process(false)
        _fight_audio_scan_b1(self,true)
    var after: Dictionary=_fight_audio_scan_b1(self,false)
    return {"before":before,"after":after,"death_cache_clear":true}
func _exit_tree() -> void:
    if not _fight_audio_released_b1: release_fight_audio_b1()
