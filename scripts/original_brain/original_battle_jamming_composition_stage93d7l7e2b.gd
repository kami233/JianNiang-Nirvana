extends RefCounted
# Visual-only local composition. Original receiver scaling and callbacks are not certified.
const Art=preload("res://scripts/original_brain/original_battle_jamming_art_stage93d7l7e2a.gd")
const Fighter=preload("res://scripts/original_brain/original_fighter_state_stage93d6t6b.gd")
var owner: Control
var sampler: RefCounted
var mount: Control
var cell: Control
var target: Control
var old: Dictionary={}
var layers: Dictionary={}
var overlays: Dictionary={}
var cfg: Dictionary={}
var ticket: int=-1
var last: float=-1.0
var origin: Vector2
var center: Vector2
var endpoint: Vector2
var weapon: String=""
var portrait_path: String=""
var receiver_key: String=""
var label: Label
func allowed(t: int) -> bool:
    if not is_instance_valid(owner) or OS.get_environment("JN_O13_T8L7E2B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8F_WRITE")!="0" or OS.get_environment("JN_O13_T8K4_WRITE")!="0":return false
    if owner.get_meta("result_entry_route_k7","")!="REPORT_PREVIEW" or owner.get_parent()==null or owner.get_parent().get("_a5_ui_account")!=null or not owner.call("allowed_order_f1",t,"OBSERVED"):return false
    var s: Dictionary=owner.call("snapshot")
    var gear: int=current_gear_e2b(s)
    if not str(s["clock"]["active"]["route"]["cast"]).ends_with("/TLJamming_1"):return false
    if OS.get_environment("JN_O13_T8L7E2S2B3C3B_EXPLICIT_TEST")=="1":
        return owner.has_method("jam1_gear_authorized_s2b3c3b") and owner.call("jam1_gear_authorized_s2b3c3b",t,gear)
    return gear==224411001
# Observer gear_id is optional: only receiver status policies populate it.
# Match the round driver's current equipment queue; never synthesize an ID.
static func current_gear_e2b(s: Dictionary) -> int:
    var clock: Dictionary=s.get("clock",{})
    var runtime: Dictionary=clock.get("runtime",{})
    var action: Dictionary=runtime.get("active",{}).get("action",{})
    var typ: Variant=action.get("m_action_type")
    var pos: Variant=action.get("m_fighter_pos")
    if not Fighter.safe_int(typ) or int(typ)!=71 or not Fighter.safe_int(pos):return -1
    if int(pos)<0 or int(pos)>11:return -1
    var match_row: Dictionary={}
    for row in runtime.get("fighter",{}).get("fighters",[]):
        var row_pos: Variant=row.get("data",{}).get("m_pos")
        if Fighter.safe_int(row_pos) and int(row_pos)==int(pos):
            if not match_row.is_empty():return -1
            match_row=row
    if match_row.is_empty():return -1
    var idx: Variant=match_row.get("index")
    var queue: Variant=match_row.get("data",{}).get("m_fabaos",[])
    if not Fighter.safe_int(idx) or not queue is Array:return -1
    if int(idx)<1 or int(idx)>queue.size():return -1
    var entry: Variant=queue[int(idx)-1]
    if not entry is Dictionary:return -1
    var gid: Variant=entry.get("m_fabao_id")
    if not Fighter.safe_int(gid) or int(gid)<=0:return -1
    var observed: Variant=clock.get("active",{}).get("gear_id")
    if observed!=null:
        if not Fighter.safe_int(observed) or int(observed)!=int(gid):return -1
    return int(gid)
func configure(p: Control,d: Dictionary,c: Dictionary) -> bool:
    if is_instance_valid(owner) or p==null:return false
    owner=p;cfg=c
    if cfg["policy"]["scope"]!="LOCAL_VISUAL_COMPOSITION_ONLY" or cfg["atlas"].size()!=6:return false
    sampler=Art.new()
    if not sampler.call("configure",p,d.duplicate(true)):return false
    var atlas: Dictionary=sampler.get("art")["atlas"];var frames: Dictionary=sampler.get("frames")
    var im:=Image.new()
    if im.load(ProjectSettings.globalize_path("res://legacy_res/Animation/Shanxian_A.png"))!=OK or im.is_empty():return false
    im.convert(Image.FORMAT_RGBA8)
    for k in c["atlas"]:
        var a: Dictionary=c["atlas"][k];var r: Array=a["rect"];var co: Array=a["color"];var sz: Array=a["size"]
        var out:=Image.create_empty(int(sz[0]),int(sz[1]),false,Image.FORMAT_RGBA8);out.fill(Color(0,0,0,0));out.blit_rect(im,Rect2i(int(r[0]),int(r[1]),int(r[2]),int(r[3])),Vector2i(int(co[0]),int(co[1])))
        atlas[k]=a;frames[k]=ImageTexture.create_from_image(out)
    return frames.size()==87
func materialize(state: Dictionary) -> void:
    var n: Control=state["node"]
    if state["source"].get("additive",false):
        var mat:=CanvasItemMaterial.new();mat.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD;n.material=mat
    for child in state["children"]:materialize(child)
func layer(key: String,d: Dictionary) -> void:
    var n: Control=owner.call("_group",mount,key);var tree: Dictionary=owner.call("build_tree_c",n,d,"Source");materialize(tree);layers[key]={"root":n,"tree":tree}
# S4B2: single visual receiver, including repeated event-derived positions.
# Only the existing mixed preview may use other friendly/enemy positions.
static func geometry_keys_s4b2(caster: Variant,targets: Array,dynamic: bool) -> Dictionary:
    if not Fighter.safe_int(caster) or targets.is_empty():return {}
    var c: int=int(caster)
    if not Fighter.safe_int(targets[0]):return {}
    var r: int=int(targets[0])
    if c<0 or c>5 or r<6 or r>11:return {}
    if not dynamic and (c!=0 or r!=6):return {}
    for pos in targets:
        if not Fighter.safe_int(pos) or int(pos)!=r:return {}
    return {"caster":str(c),"receiver":str(r)}
func begin(t: int) -> bool:
    if not allowed(t) or is_instance_valid(mount) or sampler==null:return false
    var s: Dictionary=owner.call("snapshot");var a: Dictionary=s["clock"]["runtime"]["active"]["action"]
    var targets: Array=s["clock"]["active"]["targets"]
    var dynamic: bool=owner.has_method("mixed_gate_s3b3b") and owner.call("mixed_gate_s3b3b")
    var keys: Dictionary=geometry_keys_s4b2(a["m_fighter_pos"],targets,dynamic)
    if keys.is_empty():return false
    var caster: String=keys["caster"];receiver_key=keys["receiver"]
    var cells: Dictionary=owner.get("_cells")
    if not cells.has(caster) or not cells.has(receiver_key):return false
    cell=cells[caster];target=cells[receiver_key]
    if not is_instance_valid(cell) or not is_instance_valid(target):return false
    var row: Dictionary=owner.call("_row_b",caster);var rr: Dictionary=owner.call("_row_b",receiver_key)
    if row.is_empty() or rr.is_empty():return false
    var vc: Dictionary=owner.get("_visuals");var card: Dictionary=vc["Cards"][str(int(row["data"]["m_card_id"]))]
    var icon: String=str(card["c_icon"]);var profession: int=int(card["c_profession"])
    if not icon.is_valid_int() or icon.length()!=9:return false
    if (dynamic and profession not in [1,2]) or (not dynamic and profession!=2):return false
    # Keep the S4B1 source-catalog identity and protected texture admission.
    if dynamic:
        if not owner.has_method("dynamic_portrait_receipt_s2b2") or not owner.has_method("portrait_asset_s2b2"):return false
        var admitted: Dictionary=owner.call("dynamic_portrait_receipt_s2b2")
        var identity: Dictionary=admitted.get(caster,{})
        var requested: String="Res/Cards/Alats/"+icon+"_0.png"
        if identity.is_empty() or identity.get("card","")!=str(int(row["data"]["m_card_id"])) or int(identity.get("state",0))!=int(row["data"]["m_poState"]) or identity.get("skill","")!=requested:return false
        if not owner.call("portrait_asset_s2b2",requested):return false
    elif OS.get_environment("JN_O13_T8L7E1_CARD")!=icon:return false
    var gear: int=current_gear_e2b(s)
    weapon=str(vc["Fabaos"][str(gear)]["name"]);portrait_path="Res/Cards/Alats/"+icon+"_0.png"
    var tex: Texture2D=owner.call("_texture",portrait_path);var im:=Image.new()
    if weapon.is_empty() or tex==null or im.load(ProjectSettings.globalize_path("res://legacy_res/Animation/Shengguang_wuqi_bg.png"))!=OK or im.get_size()!=Vector2i(804,83):return false
    var bg: Texture2D=ImageTexture.create_from_image(im.get_region(Rect2i(2,2,800,79)))
    old={"position":cell.position,"scale":cell.scale,"rotation":cell.rotation,"modulate":cell.modulate,"z":cell.z_index};origin=cell.position+Vector2(66,80);center=owner.call("gun_center_b",caster);endpoint=target.position+Vector2(66,80)
    if center.distance_to(endpoint)<1.0:return false
    ticket=t;mount=owner.call("_group",owner,"JammingCompositionB");mount.z_index=1200;cell.z_index+=1000
    layer("Departure",cfg["trees"]["TLChulie_kapai_A_01"]);layer("Arrival",cfg["trees"]["TLChulie_kapai_A_02"])
    var trees: Dictionary=sampler.get("art")["trees"]
    layer("Charge",trees["TLGanraodan_Danti_A_xuli"]);layer("Flight",trees["TLGanraodan_Danti_A_shifang"]);layer("Receiver",trees["TLGanraodan_Danti_A_shouji"])
    for k in ["banner","portrait"]:
        var root_n: Control=owner.call("_group",mount,k);root_n.z_index=52 if k=="banner" else 53;var rows: Array=[]
        for pd in cfg["overlay"][k]["nodes"]:
            var tex_n: Texture2D=tex if k=="portrait" else (bg if pd["frame"]=="Shengguang_wuqi_bg" else null)
            var n: Control=owner.call("make_overlay_a",root_n,pd,tex_n)
            if k=="banner" and pd["frame"]=="Shengguang_wuqi_zi":
                label=owner.call("_label",n,"LuaWeaponName",weapon,Vector2.ZERO,55);label.size=Vector2(800,80);label.position=-label.size*0.5
            rows.append({"node":n,"source":pd})
        overlays[k]={"root":root_n,"rows":rows}
    return sample(0.0)
func _track_value_e2b(d: Dictionary,k: String,t: float) -> float:return float(owner.call("overlay_track_a",d,k,t))
func overlay(k: String,t: float,anchor: Vector2) -> void:
    var o: Dictionary=overlays[k];var r: Control=o["root"];r.position=anchor;r.visible=t>=0.0 and t<float(cfg["overlay"][k]["duration"])
    for item in o["rows"]:
        var n: Control=item["node"];var d: Dictionary=item["source"];var l: float=t-float(d["offset"])
        n.visible=r.visible and l>=0.0 and l<float(d["duration"])
        if not n.visible:continue
        var pos:=Vector2(float(d["pos"][0])+_track_value_e2b(d,"NodePosX",l),-float(d["pos"][1])-_track_value_e2b(d,"NodePosY",l))
        n.scale=Vector2(float(d["scale"][0]),float(d["scale"][1]))+Vector2.ONE*_track_value_e2b(d,"NodeScale",l)+Vector2(_track_value_e2b(d,"NodeScaleX",l),_track_value_e2b(d,"NodeScaleY",l))
        n.rotation_degrees=-float(d["rotation"][0])-_track_value_e2b(d,"NodeRotation",l)-_track_value_e2b(d,"NodeRotationX",l);n.position=pos-n.pivot_offset;n.modulate.a=clampf((float(d["opacity"])+_track_value_e2b(d,"NodeOpacity",l))/255.0,0.0,1.0)
func draw(k: String,t: float,anchor: Vector2,rot: float=0.0) -> void:
    var a: Dictionary=layers[k];var n: Control=a["root"];n.position=anchor;n.rotation=rot;n.visible=t>=0.0 and t<float(a["tree"]["source"]["duration"]);sampler.call("render",a["tree"],t,n.visible)
func sample(f: float) -> bool:
    if not is_instance_valid(mount) or not allowed(ticket) or not is_finite(f) or f<0.0 or f<last or f>529.0:return false
    last=f;var current: Vector2=origin if f<16.0 else center
    if f>=150.0:current=center.lerp(origin,clampf((f-150.0)/3.0,0.0,1.0))
    cell.position=current-Vector2(66,80);cell.scale=old["scale"];cell.rotation=old["rotation"];cell.modulate=old["modulate"]
    # Die2/Die3 source fps=24; whole-cell fade is a local visual approximation.
    var fade: float=1.0
    if f>=5.0 and f<16.0:fade=1.0-clampf((f-5.0)/6.25,0.0,1.0)
    elif f>=16.0 and f<27.25:fade=clampf((f-21.0)/6.25,0.0,1.0)
    cell.modulate.a=float(old["modulate"].a)*fade
    var t: float=f-73.9
    if t>=0.0 and t<float(cfg["motion"]["duration"]):
        cell.position+=Vector2(_track_value_e2b(cfg["motion"],"NodePosX",t),-_track_value_e2b(cfg["motion"],"NodePosY",t));cell.scale+=Vector2.ONE*_track_value_e2b(cfg["motion"],"NodeScale",t)
    draw("Departure",f-6.0,origin);draw("Arrival",f-16.0,center);overlay("banner",f-25.0,owner.size*0.5);overlay("portrait",f-55.0,cell.position+Vector2(66,80));draw("Charge",t,cell.position+Vector2(66,80))
    # Local interpretation of receiver fractions; source-native ScaleWithDuration is held.
    var r: float=(f-95.0)/434.0;var q: float=clampf(r/0.35,0.0,1.0);var flight_pos: Vector2=center+(endpoint-center)*0.75*q
    var ft: float=fposmod(f-95.0,24.0) if r>=0.0 and r<0.35 else -1.0
    draw("Flight",ft,flight_pos,Vector2.UP.angle_to(endpoint-center));draw("Receiver",f-(95.0+434.0*0.3),endpoint)
    return true
func report() -> Dictionary:
    if not is_instance_valid(mount):return {}
    var ls: Dictionary={}
    for k in layers:
        var a: Dictionary=layers[k];var n: Control=a["root"];var rows: Array=[];sampler.call("collect",a["tree"],rows);ls[k]={"position":[n.position.x,n.position.y],"rotation":n.rotation,"count":rows.size(),"visible":n.is_visible_in_tree()}
    var portraits: int=0
    for item in overlays["portrait"]["rows"]:
        var n: TextureRect=item["node"]
        if n.is_visible_in_tree() and n.texture!=null:portraits+=1
    return {"frame":last,"layers":ls,"caster":[cell.position.x+66,cell.position.y+80],"banner":label.is_visible_in_tree(),"weapon":label.text,"portrait_layers":portraits,"portrait_path":portrait_path,"origin":[origin.x,origin.y],"center":[center.x,center.y],"endpoint":[endpoint.x,endpoint.y],"native_receiver_end_certified":false,"audio_playback_certified":false}
func clear() -> void:
    if is_instance_valid(cell) and not old.is_empty():cell.position=old["position"];cell.scale=old["scale"];cell.rotation=old["rotation"];cell.modulate=old["modulate"];cell.z_index=old["z"]
    if is_instance_valid(mount):mount.hide();mount.queue_free()
    mount=null;layers.clear();overlays.clear();old.clear();ticket=-1;last=-1.0;label=null
