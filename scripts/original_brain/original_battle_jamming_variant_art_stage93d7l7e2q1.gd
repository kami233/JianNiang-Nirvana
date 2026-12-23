extends RefCounted
# Local source-tree sampling only. Never consumes battle events or plays audio.
var frames: Dictionary={}
var mount: Node2D
var tree: Dictionary={}
var art: Dictionary={}
var additive: CanvasItemMaterial
func configure(d: Dictionary) -> bool:
    if OS.get_environment("JN_O13_T8L7E2Q1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8F_WRITE")!="0" or not frames.is_empty():return false
    art=d
    additive=CanvasItemMaterial.new();additive.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
    var images: Dictionary={}
    for key in art["atlas"]:
        var a: Dictionary=art["atlas"][key];var path: String=a["path"]
        if not images.has(path):
            var im:=Image.new()
            if im.load(ProjectSettings.globalize_path("res://"+path))!=OK or im.is_empty():return false
            im.convert(Image.FORMAT_RGBA8);images[path]=im
        var r: Array=a["rect"];var c: Array=a["color"];var sz: Array=a["size"]
        var out:=Image.create_empty(int(sz[0]),int(sz[1]),false,Image.FORMAT_RGBA8)
        out.fill(Color(0,0,0,0));out.blit_rect(images[path],Rect2i(int(r[0]),int(r[1]),int(r[2]),int(r[3])),Vector2i(int(c[0]),int(c[1])))
        frames[key]=ImageTexture.create_from_image(out)
    return frames.size()==121
func xy(a: Array) -> Vector2:return Vector2(float(a[0]),float(a[1]))
func build(p: Node2D,d: Dictionary,id: String) -> Dictionary:
    var n: Node2D=Sprite2D.new() if d["kind"]=="Sprite" else Node2D.new()
    p.add_child(n);n.z_index=int(d["z"])
    if n is Sprite2D and d["additive"]:n.material=additive
    var children: Array=[];var i: int=0
    for c in d["children"]:
        children.append(build(n,c,id+"."+str(i)));i+=1
    return {"node":n,"source":d,"id":id,"children":children}
func begin(p: Control,name_s: String,anchor: Vector2) -> bool:
    if is_instance_valid(mount) or frames.size()!=121 or not art["trees"].has(name_s) or p.name!="UIFight" or p.is_processing():return false
    mount=Node2D.new();mount.name="JammingVariantSourceSample";p.add_child(mount);mount.position=anchor;mount.z_index=45
    tree=build(mount,art["trees"][name_s],"0");return true
func value(tr: Dictionary,key: String,t: float,default: Variant) -> Variant:
    if not tr.has(key):return default
    var x: Dictionary=tr[key];var fs: Array=x["frames"];var v: Variant=fs[0][1]
    if x["step"]:
        for f in fs:
            if float(f[0])>t:break
            v=f[1]
        return v
    for i in range(1,fs.size()):
        var a: Array=fs[i-1];var b: Array=fs[i]
        if t<=float(b[0]):
            var q: float=(t-float(a[0]))/(float(b[0])-float(a[0]))
            if a[1] is Array:
                var vals: Array=[]
                for j in range(a[1].size()):vals.append(lerpf(float(a[1][j]),float(b[1][j]),q))
                return vals
            return lerpf(float(a[1]),float(b[1]),q)
    return fs[-1][1]
func num(tr: Dictionary,key: String,t: float) -> float:return float(value(tr,key,t,0.0))
func render(st: Dictionary,t: float) -> void:
    var d: Dictionary=st["source"];var n: Node2D=st["node"];var tr: Dictionary=d["tracks"]
    var local: float=t-float(d["offset"]);var duration: float=float(d["duration"])
    n.visible=local>=0.0 and (d["loop"] or local<duration)
    if not n.visible:return
    if d["loop"]:local=fposmod(local,duration)
    n.position=Vector2(float(d["pos"][0])+num(tr,"NodePosX",local),-float(d["pos"][1])-num(tr,"NodePosY",local))
    n.scale=xy(d["scale"])+Vector2.ONE*num(tr,"NodeScale",local)+Vector2(num(tr,"NodeScaleX",local),num(tr,"NodeScaleY",local))
    var rot: Vector2=xy(d["rotation"])+Vector2.ONE*num(tr,"NodeRotation",local)+Vector2(num(tr,"NodeRotationX",local),num(tr,"NodeRotationY",local))
    n.set_meta("source_rotation_xy",[rot.x,rot.y]);n.rotation_degrees=-rot.x if is_equal_approx(rot.x,rot.y) else 0.0
    var rgb: Array=value(tr,"NodeColor",local,[0,0,0]);var base: Array=d["rgb"]
    n.modulate=Color(clampf((float(base[0])+float(rgb[0]))/255.0,0.0,1.0),clampf((float(base[1])+float(rgb[1]))/255.0,0.0,1.0),clampf((float(base[2])+float(rgb[2]))/255.0,0.0,1.0),clampf((float(d["opacity"])+num(tr,"NodeOpacity",local))/255.0,0.0,1.0))
    if n is Sprite2D:
        var spr: Sprite2D=n as Sprite2D;var key: String=str(value(tr,"SpriteFrame",local,d["frame"]))
        spr.texture=frames[key];spr.set_meta("atlas_frame",key)
    for child in st["children"]:render(child,local)
func sample(t: float) -> bool:
    if not is_instance_valid(mount) or not is_finite(t) or t<0.0 or t>float(tree["source"]["duration"]):return false
    render(tree,t);return true
func report() -> Array:
    var out: Array=[]
    if is_instance_valid(mount):collect(tree,out)
    return out
func collect(st: Dictionary,out: Array) -> void:
    var n: Node2D=st["node"]
    if not n.is_visible_in_tree():return
    if n is Sprite2D:
        var spr: Sprite2D=n as Sprite2D;var key: String=spr.get_meta("atlas_frame","");var c: Color=spr.modulate
        if spr.texture==null or not frames.has(key) or spr.texture!=frames[key]:return
        out.append({"id":st["id"],"frame":key,"pos":[spr.position.x,spr.position.y],"scale":[spr.scale.x,spr.scale.y],"rotation":spr.get_meta("source_rotation_xy"),"rgba":[c.r,c.g,c.b,c.a],"z":spr.z_index,"additive":spr.material==additive})
    for child in st["children"]:collect(child,out)
func clear() -> void:
    if is_instance_valid(mount):mount.free()
    mount=null;tree.clear()
func release() -> void:
    clear();frames.clear();art={};additive=null
