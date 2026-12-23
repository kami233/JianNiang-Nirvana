extends "res://scripts/original_brain/original_fight_status_cast_stage93d6t7c1e2.gd"
# Explicit source-bound preview. Particle sampling cannot mutate Fighter or ledger.
const INHALE_PATH_E3="Model/Fight/Skill/TLInhaleFaBaoReceiver"
const INHALE_TEXTURE_E3="res://legacy_res/Animation/ParticleSystem/InhaleFaBao.png"
var _particle_texture_e3: Texture2D
var _particle_material_e3: CanvasItemMaterial
var _inhale_e3: Dictionary={}
var _emitters_e3: Dictionary={}
var _particle_ready_e3: bool=false
func configure_particle_e3() -> bool:
    if OS.get_environment("JN_O13_T7C1E3_EXPLICIT_TEST")!="1" or _particle_ready_e3 or not configure_cast_e2(): return false
    _particle_texture_e3=load(INHALE_TEXTURE_E3) as Texture2D
    if _particle_texture_e3==null or _particle_texture_e3.get_size()!=Vector2(64,64): return false
    _particle_material_e3=CanvasItemMaterial.new();_particle_material_e3.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
    _particle_ready_e3=true;return true
func begin_inhale_e3(ticket: int) -> bool:
    if not _particle_ready_e3 or _normal_released_c or (not _inhale_e3.is_empty() and _inhale_e3["active"]) or not _emitters_e3.is_empty(): return false
    var s: Dictionary=snapshot();var a: Dictionary=s["clock"]["active"]
    if s["phase"]!="ACTIVE" or s["mode"]!="CLOCK" or int(s["ticket"])!=ticket or a.get("route",{}).get("cast","")!="Model/Fight/Skill/TLInhaleFaBao" or float(a.get("progress",-1.0))!=0.0: return false
    var caster: String=str(int(s["clock"]["runtime"]["active"]["action"]["m_fighter_pos"]))
    if not _cells.has(caster): return false
    var gear: Control=_cells[caster].get_node("idFabao1") as Control
    _inhale_e3={"ticket":ticket,"caster":caster,"base_pos":gear.position,"base_scale":gear.scale,"progress":0.0,"entered":[],"active":true}
    return true
func gear_track_e3(p: float) -> void:
    var gear: Control=_cells[_inhale_e3["caster"]].get_node("idFabao1") as Control
    var t: float=p*28.0
    var gain: float=minf(clampf(t/2.0,0.0,1.0),clampf((28.0-t)/2.0,0.0,1.0))
    var base_pos: Vector2=_inhale_e3["base_pos"];var base_scale: Vector2=_inhale_e3["base_scale"]
    gear.position=base_pos+Vector2(-79.0,25.0)*gain
    gear.scale=base_scale+Vector2.ONE*2.2*gain
func gear_point_e3(key: String) -> Vector2:
    var g: Control=_cells[key].get_node("idFabao1") as Control
    # T7A represents original LeftBottom(155,105) with a top-left Control.
    # Original anchor mapped to its center in the Godot page's local space.
    return get_global_transform().affine_inverse()*(g.get_global_transform()*Vector2(32,32))
func inhale_enter_e3(ticket: int,i: int,path: String,node: String,handler: String) -> bool:
    if _normal_released_c or _inhale_e3.is_empty() or not _inhale_e3["active"] or int(_inhale_e3["ticket"])!=ticket or path!=INHALE_PATH_E3 or node!="idEffect" or handler!="EffectStatusChanged": return false
    var s: Dictionary=snapshot();var a: Dictionary=s["clock"]["active"]
    var f: float=float(_inhale_e3["progress"])*28.0
    if s["phase"]!="ACTIVE" or int(s["ticket"])!=ticket or f<2.0-0.00001 or f>26.0+0.00001 or i<1 or i>a["targets"].size() or _inhale_e3["entered"].has(i): return false
    var target: String=str(int(a["targets"][i-1]));var c: Vector2=gear_point_e3(_inhale_e3["caster"]);var r: Vector2=gear_point_e3(target)
    var root_node:=Node2D.new();root_node.name="InhaleReceiver"+str(i);root_node.position=c;root_node.z_index=70;add_child(root_node)
    var rng:=RandomNumberGenerator.new();rng.seed=930000+i
    var rows: Array=[];var params: Dictionary=PARTICLE_E3["parameters"]
    var rate: float=float(params["maxParticles"])/float(params["particleLifespan"])
    var number: int=int(round(rate*float(params["duration"])))
    for j in range(number):
        var spr:=Sprite2D.new();spr.texture=_particle_texture_e3;spr.material=_particle_material_e3;spr.hide();root_node.add_child(spr)
        var color:=Color(clampf(float(params["startColorRed"])+rng.randf_range(-float(params["startColorVarianceRed"]),float(params["startColorVarianceRed"])),0.0,1.0),clampf(float(params["startColorGreen"])+rng.randf_range(-float(params["startColorVarianceGreen"]),float(params["startColorVarianceGreen"])),0.0,1.0),clampf(float(params["startColorBlue"])+rng.randf_range(-float(params["startColorVarianceBlue"]),float(params["startColorVarianceBlue"])),0.0,1.0),clampf(1.0+rng.randf_range(-float(params["startColorVarianceAlpha"]),float(params["startColorVarianceAlpha"])),0.0,1.0))
        rows.append({"sprite":spr,"birth":float(j+1)/rate,"size":float(params["startParticleSize"])+rng.randf_range(-5.0,5.0),"color":color,"jitter":Vector2(rng.randf_range(-5.0,5.0),rng.randf_range(-5.0,5.0))})
    _emitters_e3[str(i)]={"root":root_node,"rows":rows,"age":0.0,"caster":c,"target":r,"radius":c.distance_to(r),"source_angle":Vector2(c.x-r.x,r.y-c.y).angle(),"visible":0}
    _inhale_e3["entered"].append(i);return true
func _sample_particle_e3(seconds: float) -> bool:
    if not _particle_ready_e3 or _normal_released_c or not is_finite(seconds) or seconds<0.0: return false
    for key in _emitters_e3.keys():
        var e: Dictionary=_emitters_e3[key];e["age"]=float(e["age"])+seconds
        if float(e["age"])>=1.04-0.0000001:
            var root_node: Node2D=e["root"];root_node.hide();root_node.queue_free();_emitters_e3.erase(key);continue
        var visible_count: int=0;var delta: Vector2=e["target"]-e["caster"]
        for row in e["rows"]:
            var spr: Sprite2D=row["sprite"];var age: float=float(e["age"])-float(row["birth"])
            spr.visible=age>=0.0 and age<0.6
            if not spr.visible: continue
            visible_count+=1
            var u: float=age/0.6
            var jitter: Vector2=row["jitter"]
            spr.position=delta.rotated(-deg_to_rad(90.0)*age)*(1.0-u)+jitter
            spr.scale=Vector2.ONE*lerpf(float(row["size"]),10.0,u)/64.0
            var start_color: Color=row["color"]
            spr.modulate=start_color.lerp(Color(0.137255,0.0,0.152941,1.0),u)
        e["visible"]=visible_count
    return true
func advance_inhale_e3(ticket: int,p: float) -> bool:
    if _normal_released_c or _inhale_e3.is_empty() or not _inhale_e3["active"] or int(_inhale_e3["ticket"])!=ticket or not is_finite(p) or p<0.0 or p>1.0 or p<float(_inhale_e3["progress"]): return false
    var dt: float=(p-float(_inhale_e3["progress"]))*28.0/24.0
    if not status_advance_e(ticket,p): return false
    _inhale_e3["progress"]=p;gear_track_e3(p);return _sample_particle_e3(dt)
func tick_particle_e3(seconds: float) -> bool:
    if _inhale_e3.is_empty() or _inhale_e3["active"]: return false
    return _sample_particle_e3(seconds)
func finish_inhale_e3(ticket: int) -> bool:
    if _normal_released_c or _inhale_e3.is_empty() or not _inhale_e3["active"] or int(_inhale_e3["ticket"])!=ticket or float(_inhale_e3["progress"])!=1.0: return false
    if _inhale_e3["entered"].size()!=snapshot()["clock"]["active"]["targets"].size(): return false
    # Preview requires explicit Enter for every row; original receiver has no state-bearing Leave callback.
    if not preview_finish(ticket): return false
    gear_track_e3(1.0);_inhale_e3["active"]=false
    return true
func particle_report_e3() -> Dictionary:
    var out: Dictionary={"driver":snapshot(),"ready":_particle_ready_e3,"emitters":{},"entered":[],"gear":{},"native_particle_certified":false,"native_receiver_end_certified":false,"curse_visual_pending":true,"settlement_authorized":false}
    if not _inhale_e3.is_empty():
        var g: Control=_cells[_inhale_e3["caster"]].get_node("idFabao1") as Control
        out["entered"]=_inhale_e3["entered"].duplicate();out["gear"]={"position":[g.position.x,g.position.y],"scale":[g.scale.x,g.scale.y],"base_position":[_inhale_e3["base_pos"].x,_inhale_e3["base_pos"].y],"base_scale":[_inhale_e3["base_scale"].x,_inhale_e3["base_scale"].y],"visible":g.visible,"active":_inhale_e3["active"]}
    for key in _emitters_e3:
        var e: Dictionary=_emitters_e3[key];var c: Vector2=e["caster"];var r: Vector2=e["target"]
        out["emitters"][key]={"age":e["age"],"visible":e["visible"],"allocated":e["rows"].size(),"caster":[c.x,c.y],"target":[r.x,r.y],"radius":e["radius"],"angle":e["source_angle"]}
    return out

func release_normal_c() -> Dictionary:
    if not _normal_released_c and not _inhale_e3.is_empty() and _inhale_e3["active"]: gear_track_e3(1.0)
    for key in _emitters_e3:
        var n: Node2D=_emitters_e3[key]["root"]
        if is_instance_valid(n): n.hide();n.queue_free()
    _emitters_e3.clear();_inhale_e3.clear();_particle_texture_e3=null;_particle_material_e3=null
    return super.release_normal_c()

const PARTICLE_E3={"gear_track":{"position":[[0,[0,0]],[2,[-79,-25]],[26,[-79,-25]],[28,[0,0]]],"scale":[[0,0],[2,2.2],[26,2.2],[28,0]]},"parameters":{"angle":90.0,"angleVariance":0.0,"blendFuncDestination":1,"blendFuncSource":771,"duration":0.44,"emitterType":1.0,"finishColorAlpha":1.0,"finishColorBlue":0.152941,"finishColorGreen":0.0,"finishColorRed":0.137255,"finishColorVarianceAlpha":0.0,"finishColorVarianceBlue":0.0,"finishColorVarianceGreen":0.0,"finishColorVarianceRed":0.0,"finishParticleSize":10.0,"finishParticleSizeVariance":0.0,"gravityx":0.0,"gravityy":60.0,"maxParticles":300.0,"maxRadius":300.0,"maxRadiusVariance":0.0,"minRadius":0.0,"particleLifespan":0.6,"particleLifespanVariance":0.0,"radialAccelVariance":0.0,"radialAcceleration":0.0,"rotatePerSecond":90.0,"rotatePerSecondVariance":0.0,"rotationEnd":0.0,"rotationEndVariance":0.0,"rotationStart":0.0,"rotationStartVariance":0.0,"sourcePositionVariancex":5.0,"sourcePositionVariancey":5.0,"sourcePositionx":147.0,"sourcePositiony":319.0,"speed":0.1,"speedVariance":0.1,"startColorAlpha":1.0,"startColorBlue":0.333333,"startColorGreen":0.07451,"startColorRed":0.286275,"startColorVarianceAlpha":0.07451,"startColorVarianceBlue":0.121569,"startColorVarianceGreen":0.101961,"startColorVarianceRed":0.2,"startParticleSize":60.0,"startParticleSizeVariance":5.0,"tangentialAccelVariance":0.0,"tangentialAcceleration":0.0,"textureFileName":"InhaleFaBao.png"},"receiver_duration":16,"receiver_offset":2,"receiver_window":24,"recruit":0.8,"root_duration":28,"root_fps":24,"scope":{"curse_visual_pending":true,"explicit_enter_only":true,"missing_audio":"Res/Sounds/Skill/shoubao.mp3","missing_special_effect":"Res/UIFight/SpecialEffect.plist","native_particle_certified":false,"native_receiver_end_certified":false,"particle_adaptation":"deterministic radial sprite sampler; 500/s; 220 emissions; radius linear to zero; source variance seeded; additive approximation","shield_overlay_pending":true},"source":{"assets/Animation/ParticleSystem/InhaleFaBao.plist":"8F3E60884660EBEA94F059D9BB7871439AA8C0234A35C8BD8315243DCE54E4F3","assets/Model/Fight/Skill/SAInhaleFaBao.lua":"DD3BD55EAE73AEDBD777A2D28410D0A23BE844C3FE116288DE2C1C6F2693A79B","assets/Model/Fight/Skill/TLInhaleFaBao.lua":"15B436403D04F881F7EAE17BA4093BCB1D6D582B79BE406E37065E676DA72369","assets/Model/Fight/Skill/TLInhaleFaBao.xml":"C1668DF746A213DD4D7C8A12086E3E3B52A311F7DAB04B387104A9EA2D0B9D23","assets/Model/Fight/Skill/TLInhaleFaBaoReceiver.lua":"D0661D823DF4E747F5CCB66467EA4FDACC0FB8682E558F12284C74385576F101","assets/Model/Fight/Skill/TLInhaleFaBaoReceiver.xml":"D8231A105023CA072BACDDA437E4F0CE411C2963D00041864318C23A6798AEFB"},"texture":"legacy_res/Animation/ParticleSystem/InhaleFaBao.png","texture_sha256":"21A2A04D957A51A6ADEA68905501C34A1B0226D26D3998D9956BC1E66EA1B388"}
