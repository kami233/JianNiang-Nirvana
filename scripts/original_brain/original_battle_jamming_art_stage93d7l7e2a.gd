extends RefCounted
# Source-tree sampler only. No damage, receiver notifications or audio dispatch.
var frames: Dictionary={}
var art: Dictionary={}
var mount: Control
var tree: Dictionary={}
var last_frame: float=-1.0
var owner: Control
var sound_held: Array=[]
func configure(p: Control,d: Dictionary) -> bool:
    if OS.get_environment("JN_O13_T8L7E2A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8F_WRITE")!="0" or not frames.is_empty():return false
    owner=p;art=d
    var images: Dictionary={}
    for key in art["atlas"]:
        var a: Dictionary=art["atlas"][key];var sheet: String=a["sheet"]
        if not images.has(sheet):
            var im:=Image.new()
            if im.load(ProjectSettings.globalize_path("res://legacy_res/"+sheet.trim_prefix("Res/")))!=OK or im.is_empty():return false
            im.convert(Image.FORMAT_RGBA8);images[sheet]=im
        var r: Array=a["rect"];var c: Array=a["color"];var sz: Array=a["size"]
        var out:=Image.create_empty(int(sz[0]),int(sz[1]),false,Image.FORMAT_RGBA8)
        out.fill(Color(0,0,0,0));out.blit_rect(images[sheet],Rect2i(int(r[0]),int(r[1]),int(r[2]),int(r[3])),Vector2i(int(c[0]),int(c[1])))
        frames[key]=ImageTexture.create_from_image(out)
    for k in art["assets"]:
        if str(k).ends_with(".mp3"):
            if k in ["legacy_res/Sounds/ganraodanxvli.mp3","legacy_res/Sounds/ganraodangongji.mp3"]:sound_held.append(k);continue
            var astream:=load("res://"+str(k)) as AudioStream
            if astream==null:return false
    return frames.size()==81 and sound_held.size()==2
func begin(name_s: String,anchor: Vector2,ticket: int) -> bool:
    if not is_instance_valid(owner) or is_instance_valid(mount) or frames.size()!=81 or not art["trees"].has(name_s) or not owner.call("allowed_order_f1",ticket,"OBSERVED"):return false
    var s: Dictionary=owner.call("snapshot")
    if int(s["clock"]["runtime"]["active"]["action"]["m_action_type"])!=71 or not str(s["clock"]["active"]["route"]["cast"]).ends_with("/TLJamming_1"):return false
    mount=owner.call("_group",owner,"JammingSourceSample");mount.position=anchor;mount.z_index=45
    tree=owner.call("build_tree_c",mount,art["trees"][name_s],"Source");last_frame=-1.0;return true
func sample(t: float) -> bool:
    if not is_instance_valid(mount) or not is_finite(t) or t<0 or t<last_frame or t>float(tree["source"]["duration"]):return false
    last_frame=t;render(tree,t,true);return true
func render(state: Dictionary,t: float,parent_visible: bool) -> void:
    var d: Dictionary=state["source"];var n: Control=state["node"];var tr: Dictionary=d["tracks"];var local: float=t-float(d["offset"])
    var active: bool=parent_visible and local>=0.0 and local<float(d["duration"]);n.visible=active
    if not active:return
    var center:=Vector2(float(d["pos"][0])+float(owner.call("num_c",tr,"NodePosX",local)),-float(d["pos"][1])-float(owner.call("num_c",tr,"NodePosY",local)))
    var sc:=Vector2(float(d["scale"][0]),float(d["scale"][1]))+Vector2.ONE*float(owner.call("num_c",tr,"NodeScale",local))
    n.modulate.a=clampf((float(d["opacity"])+float(owner.call("num_c",tr,"NodeOpacity",local)))/255.0,0.0,1.0)
    if n is TextureRect:
        var key: String=str(owner.call("value_c",tr,"SpriteFrame",local,d["frame"]));var spr: TextureRect=n as TextureRect
        spr.texture=frames[key];spr.set_meta("atlas_frame",key);var sz: Array=art["atlas"][key]["size"]
        spr.size=Vector2(float(sz[0]),float(sz[1]));spr.pivot_offset=spr.size*0.5;spr.position=center-spr.size*0.5;spr.scale=sc
    else:n.position=center;n.scale=sc
    for child in state["children"]:render(child,local,active)
func report() -> Array:
    var rows: Array=[]
    if is_instance_valid(mount):collect(tree,rows)
    return rows
func collect(state: Dictionary,out: Array) -> void:
    var n: Control=state["node"]
    if n is TextureRect and n.is_visible_in_tree():
        var spr: TextureRect=n as TextureRect
        out.append({"frame":spr.get_meta("atlas_frame",""),"pos":[spr.position.x,spr.position.y],"scale":[spr.scale.x,spr.scale.y],"alpha":spr.modulate.a,"size":[spr.size.x,spr.size.y],"z":spr.z_index,"texture_ok":spr.texture!=null and spr.texture.get_size()==spr.size})
    for child in state["children"]:collect(child,out)
func clear() -> void:
    if is_instance_valid(mount):
        mount.hide();mount.queue_free()
    mount=null;tree.clear();last_frame=-1.0
