extends "res://scripts/original_brain/original_fight_equipment_stage93d6t7c1.gd"
# Restricted preview: the unavailable title sprite is NOT substituted. Lua label and background are distinct.
var _overlay_a: Dictionary={}
var _banner_tex_a: Texture2D
var _portrait_tex_a: Texture2D
var _portrait_path_l7a: String=PORTRAIT_PATH_A
var _overlay_ready_a: bool=false
const PORTRAIT_PATH_A="Res/Cards/Alats/151102002_0.png"
func configure_motion_b(m: Dictionary,docs: Dictionary) -> bool:
    if OS.get_environment("JN_O13_T7C1A_EXPLICIT_TEST")!="1" or not super.configure_motion_b(m,docs): return false
    var img:=Image.new()
    if img.load(ProjectSettings.globalize_path(RES+"Animation/Shengguang_wuqi_bg.png"))!=OK: return false
    if img.get_width()!=804 or img.get_height()!=83: return false
    _banner_tex_a=ImageTexture.create_from_image(img.get_region(Rect2i(2,2,800,79)))
    _portrait_tex_a=_texture(PORTRAIT_PATH_A)
    var audio:=load(RES+"Sounds/Skill/jianpaoxvli.mp3") as AudioStream
    if _portrait_tex_a==null or audio==null: return false
    _normal_sounds_c["Res/Sounds/Skill/jianpaoxvli.mp3"]=audio
    _overlay_ready_a=true;return true
# T8L7A: original D1/LV2Base uses caster c_icon + _0.png, not stored HP.
# Only source-checked portrait identities admitted by this stage may extend the legacy fixture.
func bind_skill_portrait_l7a(cfg: Dictionary) -> bool:
    var icon: String=str(cfg.get("c_icon",""))
    if icon!="151102002" and not (OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1") and (OS.get_environment("JN_O13_T8L7A_EXPLICIT_TEST")!="1" or icon not in ["146502001","151102003","155102002"]): return false
    var path: String="Res/Cards/Alats/"+icon+"_0.png"
    var tex: Texture2D=_texture(path)
    if tex==null:return false
    _portrait_tex_a=tex;_portrait_path_l7a=path
    return true
func make_overlay_a(parent: Control,source: Dictionary,texture: Texture2D) -> Control:
    var n: Control
    if texture==null: n=_group(parent,str(source["id"]))
    else:
        var spr:=sprite_b1(parent,str(source["id"]));spr.texture=texture;spr.size=texture.get_size();spr.pivot_offset=spr.size*0.5;n=spr
    n.z_index=int(source["z"]);n.hide()
    if source["additive"]:
        var mat:=CanvasItemMaterial.new();mat.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD;n.material=mat
    return n
func attach_c(s: Dictionary) -> bool:
    if not super.attach_c(s): return false
    if not _normal_active_c.has("equipment"): return true
    var caster: String=_normal_active_c["caster"]
    var row: Dictionary=_row_b(caster);var cfg: Dictionary=_visuals["Cards"].get(str(int(row["data"]["m_card_id"])),{})
    var idx: int=int(row.get("index",0))
    if not _overlay_ready_a or idx<1 or not bind_skill_portrait_l7a(cfg): return false
    var gear: int=int(row["data"]["m_fabaos"][idx-1]["m_fabao_id"]);var name_e: String=str(_visuals["Fabaos"].get(str(gear),{}).get("name",""))
    if name_e.is_empty(): return false
    var banner:=_group(_normal_layer_c,"T7C1AWeaponBanner");banner.z_index=50
    var portrait:=_group(_normal_layer_c,"T7C1APortrait");portrait.z_index=51
    var rows: Array=[];var label: Label
    for d in OVERLAY_A["banner"]["nodes"]:
        var n: Control=make_overlay_a(banner,d,_banner_tex_a if d["frame"]=="Shengguang_wuqi_bg" else null)
        if d["frame"]=="Shengguang_wuqi_zi":
            label=_label(n,"LuaWeaponName",name_e,Vector2.ZERO,55);label.size=Vector2(800,80);label.position=-label.size*0.5
        rows.append({"node":n,"source":d,"kind":"banner"})
    for d in OVERLAY_A["portrait"]["nodes"]:
        rows.append({"node":make_overlay_a(portrait,d,_portrait_tex_a),"source":d,"kind":"portrait"})
    _overlay_a={"banner":banner,"portrait":portrait,"rows":rows,"name":name_e,"gear":gear,"label":label,"caster":caster,"sound":false,"frame":0.0,"ticket":_normal_active_c["ticket"]}
    return true
func overlay_track_a(d: Dictionary,k: String,t: float) -> float:
    if not d["tracks"].has(k): return 0.0
    return float(sample_b(d["tracks"][k],t))
func apply_normal_c(frame_no: float) -> void:
    super.apply_normal_c(frame_no)
    if _overlay_a.is_empty(): return
    var banner: Control=_overlay_a["banner"];var portrait: Control=_overlay_a["portrait"]
    banner.position=size*0.5;portrait.position=(_cells[_overlay_a["caster"]] as Control).position+Vector2(66,80)
    var bt: float=frame_no-25.0;var pt: float=frame_no-50.5
    banner.visible=bt>=0.0 and bt<25.0;portrait.visible=pt>=0.0 and pt<19.0
    if portrait.visible and not _overlay_a["sound"]:
        _overlay_a["sound"]=true;sound_c(portrait,"Res/Sounds/Skill/jianpaoxvli.mp3")
    for r in _overlay_a["rows"]:
        var d: Dictionary=r["source"];var n: Control=r["node"];var t: float=(bt if r["kind"]=="banner" else pt)-float(d["offset"])
        n.visible=t>=0.0 and t<float(d["duration"])
        var center:=Vector2(float(d["pos"][0])+overlay_track_a(d,"NodePosX",t),-float(d["pos"][1])-overlay_track_a(d,"NodePosY",t))
        n.scale=v_b1(d["scale"])+Vector2.ONE*overlay_track_a(d,"NodeScale",t)+Vector2(overlay_track_a(d,"NodeScaleX",t),overlay_track_a(d,"NodeScaleY",t))
        var rot: Vector2=v_b1(d["rotation"])+Vector2.ONE*overlay_track_a(d,"NodeRotation",t)+Vector2(overlay_track_a(d,"NodeRotationX",t),overlay_track_a(d,"NodeRotationY",t))
        n.rotation_degrees=-rot.x;n.set_meta("source_rotation_xy",rot)
        n.position=center-n.pivot_offset;n.modulate.a=clampf((float(d["opacity"])+overlay_track_a(d,"NodeOpacity",t))/255.0,0.0,1.0)
    _overlay_a["frame"]=frame_no
func detach_c() -> void:
    if not _overlay_a.is_empty():
        for k in ["banner","portrait"]:
            var n: Control=_overlay_a[k];stop_audio_tree_c(n);n.hide();n.queue_free()
        _overlay_a.clear()
    super.detach_c()
    if _portrait_path_l7a!=PORTRAIT_PATH_A:
        _portrait_tex_a=_texture(PORTRAIT_PATH_A);_portrait_path_l7a=PORTRAIT_PATH_A
func overlay_report_a() -> Dictionary:
    var r: Dictionary=equipment_report();var rows: Dictionary={}
    if not _overlay_a.is_empty():
        for row in _overlay_a["rows"]:
            var n: Control=row["node"];rows[str(row["source"]["id"]) ]={"visible":n.is_visible_in_tree(),"alpha":n.modulate.a,"scale":[n.scale.x,n.scale.y],"has_texture":n is TextureRect and (n as TextureRect).texture!=null}
        r["overlay"]={"rows":rows,"name":_overlay_a["name"],"label_text":(_overlay_a["label"] as Label).text,"label_visible":(_overlay_a["label"] as Label).is_visible_in_tree(),"gear":_overlay_a["gear"],"frame":_overlay_a["frame"],"ticket":_overlay_a["ticket"],"sound":_overlay_a["sound"],"portrait_path":_portrait_path_l7a,"missing_frame":OVERLAY_A["missing_frame"]}
    else: r["overlay"]={}
    r["overlay_ready"]=_overlay_ready_a;return r

const OVERLAY_A={"source":{"assets/Model/Fight/Action/TLShengguang_wuqi.xml":"9B65E8F13DA193753CBAC99D117FC7F70F4DBCED457C7A732E24A01FA302893B","assets/Model/Fight/Action/TLKapai_chukuang_A.xml":"BC7A5CB4D50EA71D4D85005ED46497FCD83201B0FB2DA470FFCF9104B2A964B2","assets/Model/Fight/Skill/SkillAttack/NavalGun/TLJianpao_D1.lua":"8B862DC977C4663C42257733DE3BA62D8C7C63BF51B5844E6746FA880FBDAC56","assets/Model/Fight/Skill/SkillAttack/Missile/TLDaodan_LV1.lua":"68C0EB9CA4A7F6EF654DF8260A60C72EEB7043046D687D908CB3E3F8BC71A1AA","assets/Model/Fight/UIFight.xml":"B6F1205B10739555DAF6D60044108465998B1ED8F30A4190FE9D01A00587B074","assets/Model/Fight/Fighter/UIFighter.lua":"EFD95C5F3F59588976905FDF6EDCAC66A1E394D173343BECD8BEF4E3C8785767","assets/Application.lua":"887D067C4FE694E52C762E2EAFCED6CDD079D48A1D068FCE7B5C52D17C024617","assets/Res/Animation/Shengguang_wuqi_bg.plist":"F33413DE67B6F2E289BECD3E4B731C7C16FBC19964448E55DC6D7282710E66D7"},"assets":{"legacy_res/Animation/Shengguang_wuqi_bg.png":{"source":"assets/Res/Animation/Shengguang_wuqi_bg.png","sha256":"37FBE1421324BF3A3983FB275904CDD8254C5FF8D3458D3889BDF284BFC240DB"},"legacy_res/Sounds/Skill/jianpaoxvli.mp3":{"source":"assets/Res/Sounds/Skill/jianpaoxvli.mp3","sha256":"B425C344911810FCFBE8C8F7FCCE33E11519B0F9B55653B2F437BED1017F026E"},"legacy_res/Cards/Alats/151102002_0.png":{"source":"assets/Res/Cards/Alats/151102002_0.png","sha256":"B4DE7E1E91285918C1B970CEE3E8D795A8FF73FC9071E2654E35AD84C7501E5D"}},"banner":{"fps":30,"duration":25,"nodes":[{"id":"idShenguang_wuqi_zi","z":1,"offset":0.0,"duration":24.0,"pos":[-830.3,-521.15],"scale":[1,1],"rotation":[-15.25,-15.25],"opacity":255.0,"additive":false,"frame":"Shengguang_wuqi_zi","tracks":{"NodePosX":[[0.0,0.0],[6.0,859.2],[9.0,822.2],[13.0,833.2]],"NodePosY":[[0.0,0.0],[6.0,225.05],[9.0,216.05],[13.0,219.05]],"NodeOpacity":[[0.0,0.0],[20.0,0.0],[23.0,-255.0]],"NodeRotation":[[0.0,0.0],[20.0,0.0],[23.0,0.22]],"NodeScaleX":[[0.0,0.0],[6.0,-0.05],[9.0,0.03],[13.0,0.0],[20.0,0.0],[23.0,0.02]],"NodeScaleY":[[0.0,0.0],[6.0,0.17],[9.0,-0.18],[13.0,0.0],[20.0,0.0],[23.0,0.03]]}},{"id":"background","z":0,"offset":0.0,"duration":24.0,"pos":[-576.5,-456.55],"scale":[0.05,1.31],"rotation":[-15.05,-15.06],"opacity":255.0,"additive":false,"frame":"Shengguang_wuqi_bg","tracks":{"NodePosX":[[0.0,0.0],[6.0,575.8],[9.0,593.15],[13.0,589.5],[20.0,607.2],[23.0,604.2]],"NodePosY":[[0.0,0.0],[6.0,152.75],[9.0,157.95],[13.0,156.8],[20.0,160.75],[23.0,160.6]],"NodeOpacity":[[0.0,0.0],[20.0,0.0],[23.0,-255.0]],"NodeRotationX":[[0.0,0.0],[6.0,0.03]],"NodeRotationY":[[0.0,0.0],[6.0,0.04]],"NodeScaleX":[[0.0,0.0],[6.0,1.51],[9.0,1.55],[13.0,1.55],[20.0,1.55]],"NodeScaleY":[[0.0,0.0],[6.0,0.25],[9.0,-0.28],[13.0,0.0],[20.0,0.0],[23.0,0.19]]}}]},"portrait":{"fps":30,"duration":19,"nodes":[{"id":"idRenwu_putong01","z":1,"offset":0.0,"duration":19.0,"pos":[0,0],"scale":[0.68,0.68],"rotation":[0,0],"opacity":0.0,"additive":true,"frame":"","tracks":{"NodeOpacity":[[0.0,0.0],[5.0,0.0],[11.0,255.0],[18.0,0.0]],"NodeScale":[[0.0,0.0],[5.0,0.0],[11.0,0.07],[18.0,-0.27]]}},{"id":"idRenwu_putong","z":0,"offset":0.0,"duration":19.0,"pos":[0,0],"scale":[0.45,0.45],"rotation":[0,0],"opacity":255.0,"additive":false,"frame":"","tracks":{"NodeOpacity":[[0.0,0.0],[11.0,0.0],[18.0,-255.0]],"NodeScale":[[0.0,0.0],[5.0,0.23],[11.0,0.3],[18.0,-0.04]]}}]},"portrait_start":50.5,"banner_start":25.0,"missing_frame":"Shengguang_wuqi_zi","full_original_certified":false}
