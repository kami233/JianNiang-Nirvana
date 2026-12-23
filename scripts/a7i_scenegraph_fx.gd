extends Control
# R0.10A7I: each A7H TimeLine remains a real parent node.
# Opacity, rotation and scale are resolved locally; Godot multiplies the
# transform through the inherited NodeRGBA / TimeLine / clipping ancestry.
# Clipping alpha, 3D perspective and rotated atlas frames remain uncertified.

const ATLAS_SPEC = "res://legacy_ui/a7g_atlases.json"
var graph: Dictionary = {}
var atlases: Dictionary = {}
var active_nodes: Array[Dictionary] = []
var node_by_uid: Dictionary = {}
var elapsed: float = 0.0
var fps: float = 30.0
var end_frame: float = 0.0
var requested_delay: float = 0.0
var image_nodes: int = 0
var skipped_assets: int = 0
var clip_nodes: int = 0
var unresolved_alpha_clips: int = 0
# Source ClippingNode is not an ordinary container: stencil sprite owns an
# independent alpha mask, while the content branch retains its OWN transform.
# Reparenting compensation is applied after every Timeline frame.
var _stencil_links: Array[Dictionary] = []
var _clip_config_failures: Array[String] = []
var _planar_rotation_fixes: int = 0
# A7O: precision evidence and safe, full-matrix stencil compensation.
var _a7o_bridge_max_origin_error: float = 0.0
var _a7o_bridge_max_basis_error: float = 0.0
var _a7o_bridge_sample_count: int = 0
var _a7o_bridge_bad_links: Array[String] = []
var owner_id: String = ""
var missing: Array[String] = []
var _cache: Dictionary = {}

func _json(path_value: String) -> Dictionary:
    if not FileAccess.file_exists(path_value):
        return {}
    var f := FileAccess.open(path_value, FileAccess.READ)
    var raw: Variant = JSON.parse_string(f.get_as_text())
    return raw if typeof(raw) == TYPE_DICTIONARY else {}

func _num(v: Variant, default_value: float = 0.0) -> float:
    return float(v) if v != null and str(v) != "" else default_value

func _xy(v: Variant, dx: float=0.0, dy: float=0.0) -> Vector2:
    if typeof(v) != TYPE_DICTIONARY:
        return Vector2(dx,dy)
    return Vector2(_num(v.get("x",dx),dx),_num(v.get("y",dy),dy))

func _sprite_frame(frame: Dictionary) -> Dictionary:
    var nm: String = str(frame.get("file", ""))
    var sheet: String = str(frame.get("sheet", ""))
    if nm.is_empty():
        return {}
    if sheet.is_empty():
        var direct: String = "res://legacy_res/" + nm.trim_prefix("Res/")
        if ResourceLoader.exists(direct):
            return {"texture":load(direct),"source_size":Vector2.ZERO,"offset":Vector2.ZERO}
        missing.append(direct)
        return {}
    var stem: String = sheet.get_file().get_basename()
    var atlas: Dictionary = atlases.get(stem,{})
    if atlas.is_empty():
        missing.append("atlas:"+stem)
        return {}
    var rec: Dictionary = (atlas.get("frames",{}) as Dictionary).get(nm.trim_suffix(".png"),{})
    if rec.is_empty():
        missing.append(stem+":"+nm)
        return {}
    if bool(rec.get("rotated",false)):
        # Never render a rotated frame as an unrotated arbitrary rectangle.
        missing.append("rotated-atlas-frame:"+stem+":"+nm)
        return {}
    var tex_path: String = str(atlas.get("atlas_texture",""))
    var rp: String = "res://legacy_res/" + tex_path.trim_prefix("Res/")
    if not _cache.has(rp):
        if not ResourceLoader.exists(rp):
            missing.append(rp)
            return {}
        _cache[rp] = load(rp)
    var base: Texture2D = _cache[rp] as Texture2D
    if base == null:
        return {}
    var r: Array = rec.get("region",[])
    if r.size()!=4:
        return {}
    var rect := Rect2(float(r[0]),float(r[1]),float(r[2]),float(r[3]))
    if rect.size.x <= 0.0 or rect.size.y <= 0.0:
        return {}
    var crop := AtlasTexture.new()
    crop.atlas = base
    crop.region = rect
    var src: Array = rec.get("source_size",[])
    var of: Array = rec.get("offset",[])
    var ss: Vector2 = Vector2(float(src[0]),float(src[1])) if src.size()>=2 else rect.size
    var offset: Vector2 = Vector2(float(of[0]),float(of[1])) if of.size()>=2 else Vector2.ZERO
    return {"texture":crop,"source_size":ss,"offset":offset}

func configure(stem: String, delay_seconds: float = 0.0, owner_name: String = "") -> bool:
    name="SourceTree_"+stem
    graph=_json("res://legacy_ui/a7i_timelines/"+stem+".json")
    atlases=_json(ATLAS_SPEC)
    if graph.is_empty() or atlases.is_empty():
        push_error("A7I source scenegraph/atlas absent: "+stem)
        return false
    owner_id=owner_name
    fps=float(graph.get("fps",30.0))
    end_frame=float(graph.get("playback_end_frames",0.0))
    requested_delay=delay_seconds
    elapsed=-delay_seconds
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    size=Vector2.ZERO
    var nodes: Array=graph.get("nodes",[])
    for raw in nodes:
        var r: Dictionary=raw
        var uid: String=str(r.get("uid",""))
        # Each original timeline has a root with JSON parent_uid=null.
        # Never turn that null into the literal node name "<null>".
        var parent_value: Variant=r.get("parent_uid",null)
        var par_id: String="" if parent_value==null else str(parent_value)
        var parent_node: Control=self if par_id.is_empty() else node_by_uid.get(par_id,null)
        if parent_node == null:
            push_error("A7I Timeline parent not found: "+par_id)
            return false
        var c := Control.new()
        c.name=uid
        c.mouse_filter=Control.MOUSE_FILTER_IGNORE
        c.size=Vector2.ZERO
        var creators: Array=r.get("creators",[])
        var creator: Dictionary=creators[0] if not creators.is_empty() else {}
        c.z_index=clampi(int(_num(creator.get("z_order",0))),-3500,3500)
        parent_node.add_child(c)
        node_by_uid[uid]=c
        var kind: String=str(creator.get("kind",""))
        if kind=="ClippingNode":
            clip_nodes+=1
            # A7M installs the source atlas stencil after all children exist.
            # A missing or invalid stencil remains an explicit failure.
        if kind=="Sprite":
            var frame: Dictionary=creator.get("frame",{})
            var is_mask: bool=false
            if str(frame.get("file", "")).to_lower().contains("zhezhao"):
                var cur: String=par_id
                while not cur.is_empty():
                    var ancestor: Dictionary={}
                    for a in nodes:
                        if str(a.get("uid",""))==cur:
                            ancestor=a
                            break
                    var cr: Array=ancestor.get("creators",[])
                    if not cr.is_empty() and str((cr[0] as Dictionary).get("kind",""))=="ClippingNode":
                        is_mask=true
                        break
                    var ancestor_parent: Variant=ancestor.get("parent_uid",null)
                    cur="" if ancestor_parent==null else str(ancestor_parent)
            var frame_data: Dictionary=_sprite_frame(frame)
            if not frame_data.is_empty():
                var image: Texture2D=frame_data.get("texture") as Texture2D
                if image!=null:
                    var t:=TextureRect.new()
                    t.name="Image"
                    t.texture=image
                    t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
                    t.stretch_mode=TextureRect.STRETCH_KEEP
                    t.mouse_filter=Control.MOUSE_FILTER_IGNORE
                    var src_size: Vector2=frame_data.get("source_size",image.get_size())
                    var offset: Vector2=frame_data.get("offset",Vector2.ZERO)
                    t.size=image.get_size()
                    t.position=Vector2(-src_size.x/2.0+(src_size.x-t.size.x)/2.0+offset.x,
                        -src_size.y/2.0+(src_size.y-t.size.y)/2.0-offset.y)
                    c.add_child(t)
                    if is_mask:
                        t.name="SourceAlphaStencil"
                        t.clip_children=CanvasItem.CLIP_CHILDREN_ONLY
                        t.set_meta("source_stencil_frame",str(frame.get("file","")))
                    else:
                        image_nodes+=1
            elif not str(frame.get("file","")).is_empty():
                skipped_assets+=1
            if not str(creator.get("id","")).is_empty():
                c.set_meta("cocos_id",str(creator.get("id")))
        active_nodes.append({"node":c,"record":r,"creator":creator})
    _install_stencil_links(nodes)
    _apply(0.0)
    # A7N confirmed temporal lifecycle defect: configure() previously drew
    # the time-zero frame while requested_delay was still positive, before
    # the first _process() could hide the Timeline. This creates a brief
    # pre-start flash, especially visible on bright cyan stencil lines.
    # Hide the complete Timeline root synchronously until the source delay
    # has elapsed; no keyframe, position or mask geometry is altered.
    visible = requested_delay <= 0.0
    set_process(true)
    print("A7I_GRAPH_BOUND %s owner=%s tree=%d images=%d skipped=%d mask=%d" % [stem,owner_id,nodes.size(),image_nodes,skipped_assets,unresolved_alpha_clips])
    return true

# Every source clip has two immediate subtrees: a NodeRGBA subtree
# containing Xian_zhezhao_01 and a separate content subtree.  Godot's
# CanvasItem.clip_children uses its own drawn alpha (not an arbitrary
# rectangular guess).  The masked content has to be reparented beneath that
# actual TextureRect, with original clip-local transforms restored each frame.
func _install_stencil_links(source_nodes: Array) -> void:
    var children_by_parent: Dictionary={}
    for raw in source_nodes:
        var row: Dictionary=raw
        var par: Variant=row.get("parent_uid",null)
        if par == null:
            continue
        var k: String=str(par)
        if not children_by_parent.has(k):
            children_by_parent[k]=[]
        (children_by_parent[k] as Array).append(str(row.get("uid","")))
    for raw in source_nodes:
        var row: Dictionary=raw
        var creator: Array=row.get("creators",[])
        if creator.is_empty() or str((creator[0] as Dictionary).get("kind",""))!="ClippingNode":
            continue
        var uid: String=str(row.get("uid",""))
        var branch_ids: Array=children_by_parent.get(uid,[])
        var mask_branch: Control=null
        var content_branch: Control=null
        var stencil: TextureRect=null
        for branch_id in branch_ids:
            var branch: Control=node_by_uid.get(branch_id,null)
            if branch==null:
                continue
            var stack: Array=[branch]
            var found: TextureRect=null
            while not stack.is_empty():
                var candidate: Node=stack.pop_back()
                if candidate is TextureRect and candidate.name=="SourceAlphaStencil":
                    found=candidate as TextureRect
                    break
                for ch in candidate.get_children():
                    stack.append(ch)
            if found != null:
                mask_branch=branch
                stencil=found
            else:
                content_branch=branch
        if stencil==null or content_branch==null or mask_branch==null:
            _clip_config_failures.append(uid+":source_stencil_or_content_missing")
            continue
        var clip: Control=node_by_uid.get(uid,null)
        if clip==null:
            _clip_config_failures.append(uid+":clip_owner_missing")
            continue
        # The stencil's source drawable area is the mask. Keep the physical
        # branch transforms; after reparent we compensate the content local
        # matrix with the mask's inverse global matrix at every source frame.
        # A7O ROOT FIX: Control has get_transform() but no writable
        # `transform` property. A7M's per-frame target.transform access
        # raises SCRIPT ERROR and left EVERY clipped line inheriting the
        # moving stencil coordinate system. Use an actual Node2D affine
        # bridge instead: its transform property is writable and supports
        # the complete 2D matrix without losing skew/sign in decomposition.
        var bridge := Node2D.new()
        bridge.name="A7O_AffineContentBridge_"+uid
        stencil.add_child(bridge)
        content_branch.reparent(bridge,false)
        _stencil_links.append({"clip":clip,"mask":stencil,"content":content_branch,
            "bridge":bridge,"source_uid":uid})
    unresolved_alpha_clips=clip_nodes-_stencil_links.size()
    if unresolved_alpha_clips>0:
        push_warning("A7M unresolved source alpha stencils "+str(_clip_config_failures))

func _compensate_stencil_branches() -> void:
    for link in _stencil_links:
        var clip: Control=link["clip"]
        var stencil: TextureRect=link["mask"]
        var target: Control=link["content"]
        var bridge: Node2D=link["bridge"]
        if not is_instance_valid(clip) or not is_instance_valid(stencil) or not is_instance_valid(target) or not is_instance_valid(bridge):
            continue
        # Cocos source: content is an immediate child of ClippingNode.
        # Godot alpha stencil: content must descend from SourceAlphaStencil.
        # Exact affine identity (including rotation, shear, negative scale):
        #   stencil_world * bridge_local * content_local
        #       == clip_world * content_local
        # Therefore bridge_local = inverse(stencil_world) * clip_world.
        # Do not read/write Control.transform: that property DOES NOT EXIST.
        var mask_world: Transform2D=stencil.get_global_transform()
        if absf(mask_world.determinant())<0.000001:
            bridge.visible=false
            continue
        bridge.visible=true
        var clip_world: Transform2D=clip.get_global_transform()
        bridge.transform=mask_world.affine_inverse()*clip_world
        # Runtime truth gate: sampled world-space matrix equality. No
        # manual per-line x/y offsets and no nearest-text heuristics.
        var expected: Transform2D=clip_world*target.get_transform()
        var actual: Transform2D=target.get_global_transform()
        var origin_error: float=actual.origin.distance_to(expected.origin)
        var basis_error: float=maxf((actual.x-expected.x).length(),(actual.y-expected.y).length())
        _a7o_bridge_sample_count+=1
        _a7o_bridge_max_origin_error=maxf(_a7o_bridge_max_origin_error,origin_error)
        _a7o_bridge_max_basis_error=maxf(_a7o_bridge_max_basis_error,basis_error)
        if origin_error>0.75 or basis_error>0.02:
            var source_uid: String=str(link.get("source_uid","unknown"))
            if not _a7o_bridge_bad_links.has(source_uid):
                _a7o_bridge_bad_links.append(source_uid)

func _sample(track: Variant, at_frame: float) -> float:
    if typeof(track)!=TYPE_ARRAY or track.is_empty():
        return 0.0
    var a: Array=track
    var first: Dictionary=a[0]
    if at_frame<=float(first.get("t",0.0)):
        return float(first.get("v",0.0))
    for k in range(a.size()-1):
        var f: Dictionary=a[k]
        var g: Dictionary=a[k+1]
        var lo: float=float(f.get("t",0.0))
        var hi: float=float(g.get("t",0.0))
        if at_frame<=hi:
            if hi<=lo:
                return float(g.get("v",0.0))
            return lerpf(float(f.get("v",0.0)),float(g.get("v",0.0)),(at_frame-lo)/(hi-lo))
    return float((a.back() as Dictionary).get("v",0.0))

func _track(r: Dictionary, key_name: String, local_frame: float) -> float:
    var tracks: Dictionary=r.get("tracks",{})
    return _sample(tracks.get(key_name,[]),local_frame)

func _apply(global_frame: float) -> void:
    for entry in active_nodes:
        var c: Control=entry["node"]
        var r: Dictionary=entry["record"]
        var maker: Dictionary=entry["creator"]
        var offset: float=float(r.get("offset_absolute",0.0))
        c.visible=global_frame>=offset
        if not c.visible:
            continue
        var f: float=maxf(0.0,global_frame-offset)
        var pos: Vector2=_xy(maker.get("position",{}))
        c.position=Vector2(pos.x+_track(r,"NodePosX",f),-pos.y-_track(r,"NodePosY",f))
        var sc: Vector2=_xy(maker.get("scale",{}),1.0,1.0)
        var rr: Vector2=_xy(maker.get("rotation",{}))
        var uniform_delta: float=_track(r,"NodeScale",f)
        # Cocos keyframe tracks store DELTAS; creator rotation is the base.
        # Missing creator RotationY compressed orange quality to cos(-48.89°).
        var rx: float=rr.x+_track(r,"NodeRotationX",f)
        var ry: float=rr.y+_track(r,"NodeRotationY",f)
        var rot: float=_track(r,"NodeRotation",f)
        # Original Cocos RotationX == RotationY represents an ordinary 2D
        # rotated sprite (stencil strips are full-width at ~45/135 degrees).
        # Only unequal axes should receive the perspective approximation.
        var planar: bool=absf(rx-ry)<0.02
        var projection_x: float=1.0 if planar else cos(deg_to_rad(ry))
        var projection_y: float=1.0 if planar else cos(deg_to_rad(rx))
        c.scale=Vector2((sc.x+uniform_delta+_track(r,"NodeScaleX",f))*projection_x,
                        (sc.y+uniform_delta+_track(r,"NodeScaleY",f))*projection_y)
        c.rotation_degrees=(rx if planar else rr.x)+rot
        if planar and absf(rx)>0.1:
            _planar_rotation_fixes+=1
        c.set_meta("a7k_effective_rotation_y",ry)
        c.set_meta("a7k_effective_rotation_x",rx)
        c.modulate.a=clampf((_num(maker.get("opacity",255),255)+_track(r,"NodeOpacity",f))/255.0,0.0,1.0)
    _compensate_stencil_branches()

func _process(delta: float) -> void:
    elapsed+=delta
    if elapsed<0.0:
        visible=false
        return
    visible=true
    var f: float=minf(elapsed*fps,end_frame)
    _apply(f)
    if f>=end_frame:
        set_process(false)

func evidence() -> Dictionary:
    return {"stem":graph.get("name",""),"owner":owner_id,
        "tree_count":node_by_uid.size(),"drawable_image_nodes":image_nodes,
        "skipped_images":skipped_assets,"clipping_nodes":clip_nodes,
        "alpha_stencil_links_installed":_stencil_links.size(),
        "alpha_stencil_link_failures":_clip_config_failures,
        "source_planar_rotation_semantics_enabled":true,
        "unresolved_alpha_stencil":unresolved_alpha_clips,
        "end_frame":end_frame,"fps":fps,
        "sentinel_as_duration":false,"original_visual_certified":false,
        "missing_assets":missing,
        "a7o_affine_bridge_count":_stencil_links.size(),
        "a7o_affine_samples":_a7o_bridge_sample_count,
        "a7o_max_origin_error_px":_a7o_bridge_max_origin_error,
        "a7o_max_basis_error":_a7o_bridge_max_basis_error,
        "a7o_bad_link_uids":_a7o_bridge_bad_links,
        "a7o_uses_writable_node2d_transform":true}

func bind_original_named_label(source_id: String, value: String, font_size: int=25, x_offset: float=0.0) -> bool:
    # Lua does obj.<source_id>:addChild(CCLabelTTF) after TimeLine creation.
    # Bind to the exact original Timeline creator, never a screen-space guess.
    for raw in active_nodes:
        var c: Control=raw["node"]
        if c.has_meta("cocos_id") and str(c.get_meta("cocos_id"))==source_id:
            var label:=Label.new()
            label.name="A7I_SourceBound_"+source_id
            label.text=value
            label.position=Vector2(x_offset,-float(font_size)*0.5)
            label.size=Vector2(220.0,float(font_size)+14.0)
            label.add_theme_font_size_override("font_size",font_size)
            label.add_theme_color_override("font_color",Color("d9eff4"))
            label.mouse_filter=Control.MOUSE_FILTER_IGNORE
            c.add_child(label)
            return true
    return false

# A7J: only bind to original Cocos creator IDs. Source Timeline transform,
# alpha, parent, Z order and keyframe visibility remain authoritative.
func _original_node(source_id: String) -> Control:
    for entry in active_nodes:
        var c: Control=entry["node"]
        if c.has_meta("cocos_id") and str(c.get_meta("cocos_id"))==source_id:
            return c
    return null

var _a7k_reference_font: Font=null

func _a7k_font() -> Font:
    if _a7k_reference_font!=null:
        return _a7k_reference_font
    # Prefer an exact GFontDiff file only when the install-time Lua audit
    # found both a literal assignment and one matching source font resource.
    var resolution: String="res://legacy_ui/a7k_font_authority.json"
    if FileAccess.file_exists(resolution):
        var f: FileAccess=FileAccess.open(resolution,FileAccess.READ)
        if f!=null:
            var parsed: Variant=JSON.parse_string(f.get_as_text())
            if typeof(parsed)==TYPE_DICTIONARY:
                var font_path: String=str(parsed.get("runtime_font_resource",""))
                if not font_path.is_empty() and ResourceLoader.exists(font_path):
                    var exact: Font=load(font_path) as Font
                    if exact!=null:
                        _a7k_reference_font=exact
                        return _a7k_reference_font
    # Original Lua calls GFontDiff. If exact source font is absent, this
    # Windows fallback remains explicitly NOT visually certified.
    var sysfont:=SystemFont.new()
    sysfont.font_names=PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","SimSun"])
    _a7k_reference_font=sysfont
    return _a7k_reference_font

# Lua-source contracts derived from Model/Play/CardDesc/UICardDesc.lua +
# Model/Base/UIBase.lua.  SetRelativePos LeftBottom = (x,y) in the immediate
# parent's Cocos content box, NOT a screen-space margin.
func _a7m_label_contract(source_id: String, fallback_size: int, x_offset: float, w: float, h: float) -> Dictionary:
    var font_px: int=fallback_size
    var anchor: Vector2=Vector2(0.5,0.5)
    var pos: Vector2=Vector2(x_offset,0.0)
    var fixed: bool=false
    var dims: Vector2=Vector2(w,h)
    if source_id in ["idTujian_zi_A_07","idTujian_zi_A_08","idTujian_zi_A_09"]:
        font_px=25
        anchor=Vector2(0.0,0.5)
        pos=Vector2(-70.0,0.0)
    elif source_id in ["idTujian_zi_A_05","idTujian_zi_A_06"]:
        font_px=25
        anchor=Vector2(0.0,0.5)
        pos=Vector2(-115.0,0.0)
    elif source_id=="idTujian_zi_A_16":
        font_px=20
        anchor=Vector2(0.0,0.5)
        pos=Vector2(-100.0,0.0)
    elif source_id=="idTujian_zi_A_17":
        font_px=20
        anchor=Vector2(0.0,0.5)
        pos=Vector2(-80.0,0.0)
    elif source_id in ["idTujian_zi_A_22","idTujian_zi_A_23"]:
        font_px=25
        # CCLabelTTF default anchor (.5,.5), CCSizeMake(450,140),
        # SetRelativePos(label,0,10,LeftBottom) and bottom/left alignment.
        dims=Vector2(450.0,140.0)
        pos=Vector2(0.0,10.0)
        fixed=true
    elif source_id.begins_with("idZhuangbei_zi_A_"):
        # Original UICardDesc.UseComposeView lines 303-369:
        # CCLabelTTF(GFontDiff,25), anchor(0,.5), SetRelativePos(-120,0,LeftBottom)
        font_px=25
        anchor=Vector2(0.0,0.5)
        pos=Vector2(-120.0,0.0)
    elif source_id.begins_with("idTujian_zi_A_"):
        var suffix: int=int(source_id.trim_prefix("idTujian_zi_A_"))
        if suffix>=24 and suffix<=35:
            font_px=20
            if (suffix-24)%3==1:
                anchor=Vector2(0.0,0.5)
                pos=Vector2(-73.0,0.0)
            elif (suffix-24)%3==2:
                anchor=Vector2(0.0,0.5)
                pos=Vector2(-110.0,0.0)
    return {"font":font_px,"anchor":anchor,"pos_cocos":pos,
        "fixed_dimensions":fixed,"dimensions":dims}

func bind_source_text(source_id: String, value: String, font_size: int=22,
        x_offset: float=0.0, width_px: float=210.0, height_px: float=40.0,
        grey: bool=false, wrap_text: bool=false) -> bool:
    var source_node: Control=_original_node(source_id)
    if source_node==null:
        push_error("A7M original text creator missing: "+source_id)
        return false
    var style: Dictionary=_a7m_label_contract(source_id,font_size,x_offset,width_px,height_px)
    var face: Font=_a7k_font()
    var px: int=int(style["font"])
    var fixed: bool=bool(style["fixed_dimensions"])
    var dimensions: Vector2=style["dimensions"]
    var label:=Label.new()
    label.name="A7J_LuaBound_"+source_id
    label.add_theme_font_override("font",face)
    label.add_theme_font_size_override("font_size",px)
    label.add_theme_color_override("font_color",Color("a8a8a8") if grey else Color("bcc5c8"))
    label.mouse_filter=Control.MOUSE_FILTER_IGNORE
    # In the original only story labels setDimensions(450,140). All other
    # CCLabelTTF labels use glyph-measured content sizes, not the ad-hoc
    # 200/220/265px widths from the A7J laboratory.
    if fixed:
        label.autowrap_mode=TextServer.AUTOWRAP_ARBITRARY
        label.custom_maximum_size=dimensions
        label.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
        label.vertical_alignment=VERTICAL_ALIGNMENT_BOTTOM
        label.clip_text=true
    else:
        label.autowrap_mode=TextServer.AUTOWRAP_OFF
        var measured: Vector2=face.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px)
        dimensions=Vector2(maxf(1.0,ceilf(measured.x)+2.0),maxf(float(px)+4.0,ceilf(measured.y)+2.0))
    label.text=value
    source_node.add_child(label)
    # Assign width AFTER autowrap and text so Godot's intrinsic minimum size
    # cannot expand 450px boxes into the measured 784/960px found by A7L.
    label.custom_minimum_size=Vector2.ZERO
    label.size=dimensions
    var anchor: Vector2=style["anchor"]
    var cocos: Vector2=style["pos_cocos"]
    # Cocos Y up, Godot Y down.  The Label top-left follows the child's
    # normalized CCLabelTTF anchor (0/.5) around SetRelativePos(x,y).
    label.position=Vector2(cocos.x-anchor.x*dimensions.x,
                           -cocos.y-(1.0-anchor.y)*dimensions.y)
    label.set_meta("cocos_set_relative_pos",[cocos.x,cocos.y,"LeftBottom"])
    label.set_meta("cocos_anchor",[anchor.x,anchor.y])
    label.set_meta("cocos_dimensions_source",[dimensions.x,dimensions.y])
    label.set_meta("source_fixed_dimensions",fixed)
    return true

func bind_dynamic_sprite(source_id: String, source_path: String) -> bool:
    var target: Control=_original_node(source_id)
    if target==null:
        push_error("A7J original sprite creator missing: "+source_id)
        return false
    var rp: String="res://legacy_res/"+source_path.trim_prefix("Res/")
    if not ResourceLoader.exists(rp):
        push_warning("A7J source dynamic sprite not present in lab: "+rp)
        return false
    var texture: Texture2D=load(rp) as Texture2D
    if texture==null:
        return false
    var img:=TextureRect.new()
    img.name="A7J_Dynamic_"+source_id
    img.texture=texture
    img.size=texture.get_size()
    img.position=-texture.get_size()*0.5
    img.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    img.stretch_mode=TextureRect.STRETCH_KEEP
    img.mouse_filter=Control.MOUSE_FILTER_IGNORE
    target.add_child(img)
    return true
