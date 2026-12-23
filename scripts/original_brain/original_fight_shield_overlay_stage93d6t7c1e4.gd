extends "res://scripts/original_brain/original_fight_inhale_stage93d6t7c1e3.gd"
# Source-bound shield overlays. No synthetic receiver completion or combat mutation.
var _shield_overlay_e4: Dictionary={}
var _local_recruit_ticket_e1: int=-1
# Explicit shield preview does not call configure_motion_b(). Load only the inherited
# overlay textures here, without entering ENTRY_MOTION or installing an extra clock.
func _shield_init_fail_e4(reason: String) -> bool:
    print("93D6T7C1E4H_INIT_REJECT "+reason)
    return false
func configure_cast_e2() -> bool:
    if OS.get_environment("JN_O13_T7C1E4_EXPLICIT_TEST")!="1" or not _prepared or _cast_ready_e2 or _normal_released_c or _phase_b!="NEW" or _clock_on:
        return _shield_init_fail_e4("entry_fence")
    var basic_img:=Image.new()
    if basic_img.load(ProjectSettings.globalize_path(RES+"Animation/Shengguang_wuqi_bg.png"))!=OK or basic_img.get_width()!=804 or basic_img.get_height()!=83:
        return _shield_init_fail_e4("basic_banner")
    var basic_tex: Texture2D=ImageTexture.create_from_image(basic_img.get_region(Rect2i(2,2,800,79)))
    var portrait_tex: Texture2D=_texture(PORTRAIT_PATH_A)
    if basic_tex==null or portrait_tex==null: return _shield_init_fail_e4("basic_or_portrait_texture")
    var advanced_frames: Dictionary={}
    var images: Dictionary={}
    for id in BANNER_C1C["atlas"]:
        var a: Dictionary=BANNER_C1C["atlas"][id];var sheet: String=a["sheet"]
        if not images.has(sheet):
            var img:=Image.new()
            if img.load(ProjectSettings.globalize_path(RES+sheet.trim_prefix("Res/")))!=OK or img.is_empty(): return _shield_init_fail_e4("advanced_atlas:"+sheet)
            if img.is_compressed() and img.decompress()!=OK: return _shield_init_fail_e4("advanced_atlas:"+sheet)
            img.convert(Image.FORMAT_RGBA8);images[sheet]=img
        var r: Array=a["rect"];var c: Array=a["color"];var sz: Array=a["size"]
        var img2:=Image.create_empty(int(sz[0]),int(sz[1]),false,Image.FORMAT_RGBA8)
        img2.fill(Color(0,0,0,0));img2.blit_rect(images[sheet],Rect2i(int(r[0]),int(r[1]),int(r[2]),int(r[3])),Vector2i(int(c[0]),int(c[1])))
        advanced_frames[id]=ImageTexture.create_from_image(img2)
    if advanced_frames.size()!=BANNER_C1C["atlas"].size(): return _shield_init_fail_e4("advanced_atlas_count")
    if not super.configure_cast_e2(): return _shield_init_fail_e4("parent_cast_init")
    _banner_tex_a=basic_tex;_portrait_tex_a=portrait_tex;_banner_frames_c1c=advanced_frames
    _overlay_ready_a=true;_banner_ready_c1c=true
    print("93D6T7C1E4H_INIT "+JSON.stringify(shield_init_report_e4()))
    return true
func shield_init_report_e4() -> Dictionary:
    return {"basic_ready":_overlay_ready_a,"advanced_ready":_banner_ready_c1c,"basic_texture":_banner_tex_a!=null and _banner_tex_a.get_width()==800 and _banner_tex_a.get_height()==79,"portrait_texture":_portrait_tex_a!=null,"atlas_count":_banner_frames_c1c.size(),"atlas_expected":BANNER_C1C["atlas"].size(),"cast_ready":_cast_ready_e2,"motion_phase":_phase_b,"motion_clock":_clock_on,"motion_slots":_slots.size()}
func begin_cast_e2(ticket: int) -> bool:
    if not _shield_overlay_e4.is_empty(): return false
    var s: Dictionary=snapshot();var active: Dictionary=s["clock"]["active"]
    var typ: int=int(active.get("policy",{}).get("shield",0))
    if typ not in [1,2,3] or s["phase"]!="ACTIVE": return false
    var caster: String=str(int(s["clock"]["runtime"]["active"]["action"]["m_fighter_pos"]))
    if not _cells.has(caster): return false
    var row: Dictionary=_row_b(caster);var idx: int=int(row.get("index",0))
    if idx<1: return false
    var gear: int=int(row["data"]["m_fabaos"][idx-1]["m_fabao_id"])
    var weapon: String=str(_visuals["Fabaos"].get(str(gear),{}).get("name",""))
    var cfg: Dictionary=_visuals["Cards"].get(str(int(row["data"]["m_card_id"])),{})
    if typ<3:
        if not _overlay_ready_a or not _banner_ready_c1c or weapon.is_empty(): return false
        var icon: String=str(cfg.get("c_icon",""))
        if not icon.is_valid_int() or icon.length()!=9: return false
        var portrait_tex: Texture2D=_texture("Res/Cards/Alats/"+icon+"_0.png")
        if portrait_tex==null: return false
        _portrait_tex_a=portrait_tex
    if not super.begin_cast_e2(ticket): return false
    var cell: Control=_cells[caster]
    _shield_overlay_e4={"ticket":ticket,"type":typ,"caster":caster,"gear":gear,"name":weapon,"position":cell.position,"scale":cell.scale,"rotation":cell.rotation,"frame":0.0,"rows":[],"roots":[],"label":null,"motion":"","motion_local":-1.0}
    if typ<3:
        var banner:=_group(self,"ShieldWeaponBannerE4");banner.z_index=52;banner.hide()
        var portrait:=_group(self,"ShieldPortraitE4");portrait.z_index=53;portrait.hide()
        _shield_overlay_e4["roots"]=[banner,portrait];_shield_overlay_e4["banner"]=banner;_shield_overlay_e4["portrait"]=portrait
        if typ==1:
            for d in OVERLAY_A["banner"]["nodes"]:
                var n: Control=make_overlay_a(banner,d,_banner_tex_a if d["frame"]=="Shengguang_wuqi_bg" else null)
                if d["frame"]=="Shengguang_wuqi_zi":
                    var label: Label=_label(n,"LuaWeaponName",weapon,Vector2.ZERO,55);label.size=Vector2(800,80);label.position=-label.size*0.5;_shield_overlay_e4["label"]=label
                _shield_overlay_e4["rows"].append({"node":n,"source":d,"kind":"banner"})
        else:
            _shield_overlay_e4["tree"]=build_banner_c1c(banner,BANNER_C1C["tree"],"Root",weapon)
        for d in OVERLAY_A["portrait"]["nodes"]:
            _shield_overlay_e4["rows"].append({"node":make_overlay_a(portrait,d,_portrait_tex_a),"source":d,"kind":"portrait"})
    draw_shield_overlay_e4(0.0)
    return true
# Explicit local preview only: original TLShield_1 has no recruit root event.
# Invoke the already certified consumer after root progress=1, before Receiver Leave.
func local_recruit_e1(ticket: int) -> bool:
    if OS.get_environment("JN_O13_T8L7E1_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8K4_WRITE")!="0" or OS.get_environment("JN_O13_T8F_WRITE")!="0" or _normal_released_c or not _cast_ready_e2 or ticket==_local_recruit_ticket_e1: return false
    if get_meta("result_entry_route_k7","")!="REPORT_PREVIEW" or get_parent()==null or get_parent().get("_a5_ui_account")!=null: return false
    var s: Dictionary=snapshot()
    if s["phase"]!="ACTIVE" or s["mode"]!="CLOCK" or int(s["ticket"])!=ticket: return false
    var a: Dictionary=s["clock"]["active"];var rt: Dictionary=s["clock"]["runtime"];var action: Dictionary=rt["active"]["action"]
    if int(action["m_action_type"]) not in [8,9] or int(a.get("gear_id",0))!=222211001 or int(a["policy"].get("shield",0))!=1 or float(a["progress"])!=1.0 or not a["received"].is_empty() or a["skip"]: return false
    if _cast_e2.is_empty() or int(_cast_e2["ticket"])!=ticket or int(action["m_fighter_pos"])!=0: return false
    var effects: Array=action["m_action_data"].get("m_effects",[])
    if effects.size()!=1 or int(effects[0]["m_type"])!=14 or int(effects[0]["m_defender_pos"])!=0 or int(effects[0]["m_hp_recruit"])<=0: return false
    var row: Dictionary=_row_b("0")
    var card_id: int=int(row["data"]["m_card_id"])
    var cfg: Dictionary=_visuals["Cards"].get(str(card_id),{})
    if card_id not in [122201001,132201001,142201001,152201001,152202002] or OS.get_environment("JN_O13_T8L7E1_CARD")!=str(card_id) or int(cfg.get("c_profession",-1))!=2 or str(cfg.get("c_icon",""))!=str(card_id): return false
    if int(row["data"]["m_hp"])+int(effects[0]["m_hp_recruit"])>int(row["data"]["m_hp_max"]): return false
    var clock: RefCounted=_driver.get("_clock") as RefCounted
    var consumer: RefCounted=clock.get("_runtime") as RefCounted
    if consumer==null or not consumer.call("event","recruit",int(a["consumer_serial"])): return false
    _local_recruit_ticket_e1=ticket
    _refresh();return true
func draw_shield_overlay_e4(frame_no: float) -> void:
    var x: Dictionary=_shield_overlay_e4;var typ: int=int(x["type"]);var cell: Control=_cells[x["caster"]]
    x["frame"]=frame_no
    var motion: String="TLKapai_hudun_LV1_shifang" if typ==1 else "TLKapai_hudun_B_shifang"
    if typ==3: motion="TLKapai_ZS_yubei" if int(x["caster"])<6 else "TLKapai_ZS_yubei_t"
    var local: float=frame_no-(0.0 if typ==3 else 73.9);var m: Dictionary=SHIELD_OVERLAY_E4["motion"][motion]
    x["motion"]=motion;x["motion_local"]=local
    cell.position=x["position"];cell.scale=x["scale"];cell.rotation=x["rotation"]
    if local>=0.0 and local<float(m["duration"]):
        var tr: Dictionary=m["tracks"];cell.position+=Vector2(num_c(tr,"NodePosX",local),-num_c(tr,"NodePosY",local));cell.scale+=Vector2.ONE*num_c(tr,"NodeScale",local)
    if typ==3: return
    var banner: Control=x["banner"];var portrait: Control=x["portrait"]
    var bt: float=frame_no-25.0;var pt: float=frame_no-55.0
    banner.position=size*0.5;portrait.position=cell.position+Vector2(66,80)
    banner.visible=bt>=0.0 and bt<(25.0 if typ==1 else 29.0);portrait.visible=pt>=0.0 and pt<19.0
    if typ==2:
        apply_banner_node_c1c(x["tree"],bt,banner.visible)
        if banner.visible: update_mask_c1c()
    for item in x["rows"]:
        var d: Dictionary=item["source"];var n: Control=item["node"];var t: float=(bt if item["kind"]=="banner" else pt)-float(d["offset"])
        n.visible=t>=0.0 and t<float(d["duration"])
        var center:=Vector2(float(d["pos"][0])+overlay_track_a(d,"NodePosX",t),-float(d["pos"][1])-overlay_track_a(d,"NodePosY",t))
        n.scale=v_b1(d["scale"])+Vector2.ONE*overlay_track_a(d,"NodeScale",t)+Vector2(overlay_track_a(d,"NodeScaleX",t),overlay_track_a(d,"NodeScaleY",t))
        var rot: Vector2=v_b1(d["rotation"])+Vector2.ONE*overlay_track_a(d,"NodeRotation",t)+Vector2(overlay_track_a(d,"NodeRotationX",t),overlay_track_a(d,"NodeRotationY",t))
        n.rotation_degrees=-rot.x;n.set_meta("source_rotation_xy",rot);n.position=center-n.pivot_offset;n.modulate.a=clampf((float(d["opacity"])+overlay_track_a(d,"NodeOpacity",t))/255.0,0.0,1.0)
func advance_cast_e2(ticket: int,p: float) -> bool:
    if _shield_overlay_e4.is_empty() or not super.advance_cast_e2(ticket,p): return false
    draw_shield_overlay_e4(float(_cast_e2["frame"]));return true
func clear_shield_overlay_e4() -> void:
    if _shield_overlay_e4.is_empty(): return
    var x: Dictionary=_shield_overlay_e4;var cell: Control=_cells.get(x["caster"]) as Control
    if is_instance_valid(cell): cell.position=x["position"];cell.scale=x["scale"];cell.rotation=x["rotation"]
    for n in x["roots"]:
        stop_audio_tree_c(n);n.hide();n.queue_free()
    _shield_overlay_e4.clear();_banner_nodes_c1c.clear();_banner_clipped_c1c.clear();_banner_mask_c1c=null
func finish_cast_e2(ticket: int) -> bool:
    if not super.finish_cast_e2(ticket): return false
    clear_shield_overlay_e4();return true
func release_normal_c() -> Dictionary:
    clear_shield_overlay_e4();return super.release_normal_c()
func shield_overlay_report_e4() -> Dictionary:
    var r: Dictionary=cast_report_e2();r["overlay"]={};r["resource_fences"]={"curse_visual_pending":true,"native_receiver_end_certified":false,"native_particle_certified":false,"advanced_motion_secondary_binding_pending":true,"basic_banner_frame_missing":true,"native_animation_certified":false}
    if _shield_overlay_e4.is_empty(): return r
    var x: Dictionary=_shield_overlay_e4;var typ: int=int(x["type"]);var cell: Control=_cells[x["caster"]]
    var names: Array=[];var portraits: int=0;var textures: int=0
    for item in x["rows"]:
        var n: Control=item["node"]
        if item["kind"]=="portrait" and n is TextureRect and (n as TextureRect).texture==_portrait_tex_a and n.is_visible_in_tree(): portraits+=1
    if typ==1:
        var label: Label=x["label"]
        if is_instance_valid(label) and label.is_visible_in_tree(): names.append(label.text)
    elif typ==2:
        for state in _banner_nodes_c1c:
            var n: Control=state["node"];var label: Label=state["label"]
            if is_instance_valid(label) and label.is_visible_in_tree(): names.append(label.text)
            if state["source"]["kind"]=="Portrait" and n.is_visible_in_tree() and (n as TextureRect).texture==_portrait_tex_a: textures+=1
    r["overlay"]={"type":typ,"ticket":x["ticket"],"frame":x["frame"],"name":x["name"],"names":names,"banner_portraits":textures,"portrait_layers":portraits,"banner_visible":typ<3 and (x.get("banner") as Control).is_visible_in_tree(),"portrait_visible":typ<3 and (x.get("portrait") as Control).is_visible_in_tree(),"mask_bound":typ==2 and is_instance_valid(_banner_mask_c1c) and _banner_mask_c1c.texture!=null,"motion":x["motion"],"motion_local":x["motion_local"],"delta_position":[cell.position.x-float(x["position"].x),cell.position.y-float(x["position"].y)],"delta_scale":[cell.scale.x-float(x["scale"].x),cell.scale.y-float(x["scale"].y)]}
    return r

const SHIELD_OVERLAY_E4={"motion":{"TLKapai_ZS_yubei":{"all_children":{"default":{"duration":36,"tracks":{"NodePosY":{"frames":[[0,0.0],[3,10.0],[6,-10.0],[9,36.0],[32,36.0],[35,0.0]],"step":false},"NodeScale":{"frames":[[0,0.0],[3,1.0],[6,-0.54],[9,1.0],[32,1.0],[35,0.0]],"step":false}}}},"duration":36,"fps":30,"tracks":{"NodePosY":{"frames":[[0,0.0],[3,10.0],[6,-10.0],[9,36.0],[32,36.0],[35,0.0]],"step":false},"NodeScale":{"frames":[[0,0.0],[3,1.0],[6,-0.54],[9,1.0],[32,1.0],[35,0.0]],"step":false}}},"TLKapai_ZS_yubei_t":{"all_children":{"default":{"duration":36,"tracks":{"NodePosY":{"frames":[[0,0.0],[3,-10.0],[6,10.0],[9,-36.0],[32,-36.0],[35,0.0]],"step":false},"NodeScale":{"frames":[[0,0.0],[3,1.0],[6,-0.54],[9,1.0],[32,1.0],[35,0.0]],"step":false}}}},"duration":36,"fps":30,"tracks":{"NodePosY":{"frames":[[0,0.0],[3,-10.0],[6,10.0],[9,-36.0],[32,-36.0],[35,0.0]],"step":false},"NodeScale":{"frames":[[0,0.0],[3,1.0],[6,-0.54],[9,1.0],[32,1.0],[35,0.0]],"step":false}}},"TLKapai_hudun_B_shifang":{"all_children":{"idTLKapai":{"duration":30,"tracks":{"NodeScale":{"frames":[[0,0.0],[4,-0.37],[9,0.02],[17,0.07],[21,-0.3],[25,0.13],[29,0.0]],"step":false}}},"idTLKapai01":{"duration":22,"tracks":{"NodeOpacity":{"frames":[[0,0.0],[4,0.0],[9,255.0],[17,255.0],[21,0.0]],"step":false},"NodeScale":{"frames":[[0,0.0],[4,0.0],[9,0.39],[17,0.68],[21,0.15]],"step":false}}},"idTLKapai02":{"duration":22,"tracks":{"NodeOpacity":{"frames":[[0,0.0],[9,0.0],[17,255.0],[21,0.0]],"step":false},"NodeScale":{"frames":[[0,0.0],[9,0.0],[17,0.37],[21,0.08]],"step":false}}}},"duration":30,"fps":30,"tracks":{"NodeScale":{"frames":[[0,0.0],[4,-0.37],[9,0.02],[17,0.07],[21,-0.3],[25,0.13],[29,0.0]],"step":false}}},"TLKapai_hudun_LV1_shifang":{"all_children":{"idTLKapai":{"duration":23,"tracks":{"NodePosX":{"frames":[[0,0.0],[2,-8.0],[3,-9.0],[4,3.0],[5,-9.0],[6,3.0],[7,-2.0],[8,2.0],[9,6.0],[10,2.0],[11,0.0],[12,2.0],[13,-4.0],[14,5.0],[15,-1.3],[16,0.0]],"step":false},"NodePosY":{"frames":[[0,0.0],[3,0.0],[4,-3.0],[5,0.0],[6,-3.0],[7,-8.0],[8,1.0],[9,0.9],[10,-4.1],[11,-1.1],[12,-4.1],[13,-3.1],[14,-5.1],[15,-2.6],[16,0.0]],"step":false},"NodeScale":{"frames":[[0,0.0],[2,0.0],[3,0.01],[4,0.02],[5,0.01],[6,0.02],[7,0.04],[8,0.05],[9,0.07],[10,0.09],[11,0.1],[12,0.24],[13,0.3],[14,0.41],[15,0.49],[16,0.67],[22,0.0]],"step":false}}}},"duration":23,"fps":30,"tracks":{"NodePosX":{"frames":[[0,0.0],[2,-8.0],[3,-9.0],[4,3.0],[5,-9.0],[6,3.0],[7,-2.0],[8,2.0],[9,6.0],[10,2.0],[11,0.0],[12,2.0],[13,-4.0],[14,5.0],[15,-1.3],[16,0.0]],"step":false},"NodePosY":{"frames":[[0,0.0],[3,0.0],[4,-3.0],[5,0.0],[6,-3.0],[7,-8.0],[8,1.0],[9,0.9],[10,-4.1],[11,-1.1],[12,-4.1],[13,-3.1],[14,-5.1],[15,-2.6],[16,0.0]],"step":false},"NodeScale":{"frames":[[0,0.0],[2,0.0],[3,0.01],[4,0.02],[5,0.01],[6,0.02],[7,0.04],[8,0.05],[9,0.07],[10,0.09],[11,0.1],[12,0.24],[13,0.3],[14,0.41],[15,0.49],[16,0.67],[22,0.0]],"step":false}}}},"scope":{"advanced_motion_secondary_binding_pending":true,"basic_banner_frame_missing":true,"curse_visual_pending":true,"exclusive_screen_move_pending":true,"full_original_certified":false,"native_animation_certified":false,"native_receiver_end_certified":false,"portrait_scope":"151102002_only"},"source":{"assets/Model/Fight/Action/Only/TLKapai_ZS_yubei.xml":"3126CA7965CEB19ED1CE440A7DFDB9508229B19924BA08BB1B5BE7D71695E443","assets/Model/Fight/Action/Only/TLKapai_ZS_yubei_t.xml":"07EED553F4549350349784EC4E62687DEC5F59686ED62B0007B53B46D4098F38","assets/Model/Fight/Action/Shield/TLKapai_hudun_B_shifang.xml":"11BE4DE36FD70426A16FFC871BC6C283396592D069C8700422A1D88DA988634F","assets/Model/Fight/Action/Shield/TLKapai_hudun_LV1_shifang.xml":"D461A25E0AA1CA0E695618FB20BECAD26FFC3AADE33ED008B4025D09507401AF","assets/Model/Fight/Action/TLKapai_chukuang_A.xml":"BC7A5CB4D50EA71D4D85005ED46497FCD83201B0FB2DA470FFCF9104B2A964B2","assets/Model/Fight/Action/TLShengguang.xml":"1912056552DF624460E6BAEB363EA556594AF63763419517EF9E813F4D171499","assets/Model/Fight/Action/TLShengguang_wuqi.xml":"9B65E8F13DA193753CBAC99D117FC7F70F4DBCED457C7A732E24A01FA302893B","assets/Model/Fight/Skill/SkillAttack/Only/TLHudun.lua":"179BF3D3852FAA044CCE841F7439D54BD9E31259F15DF22668F411D52A13019B","assets/Model/Fight/Skill/SkillAttack/Only/TLHudun.xml":"888E94619F81C9C557F26B2D702C9F5FA363FDD69184F3D45823F40BA4E49EC8","assets/Model/Fight/Skill/SkillAttack/Shield/TLShield_1.lua":"133110F394BE15A11F48455FBAF109120C7D6FBB68EFCE299DF59B936F32F937","assets/Model/Fight/Skill/SkillAttack/Shield/TLShield_1.xml":"0267AF512E3F810D5D62A610B8DCB906ADDC0E536EE3D32BADC7AFDF8ADC4E02","assets/Model/Fight/Skill/SkillAttack/Shield/TLShield_2.lua":"F68CE8B80025DC8B72A9EEB402E1271513DA89D03987BA3F625A3A06D4DB3BED","assets/Model/Fight/Skill/SkillAttack/Shield/TLShield_2.xml":"1E0B0E315339FF97095253D055F327B6A10FBA5F2C308D7F4BA91AD63857B9E0"},"timing":{"banner":25,"cast":73.9,"exclusive_prepare":36,"portrait":55}}
