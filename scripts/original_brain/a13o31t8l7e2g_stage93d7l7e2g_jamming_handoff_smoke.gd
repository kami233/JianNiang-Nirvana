extends SceneTree
const Clock=preload("res://scripts/original_brain/original_battle_jamming_handoff_stage93d7l7e2g.gd")
const Composition=preload("res://scripts/original_brain/original_battle_jamming_composition_stage93d7l7e2b.gd")
const Jamming=preload("res://scripts/original_brain/original_battle_jamming_art_stage93d7l7e2a.gd")
const Adapter=preload("res://scripts/original_brain/original_battle_recruit_silence_projection_stage93d7l7e.gd")
const Codec=preload("res://scripts/original_brain/original_battle_report_projection_stage93d7l5.gd")
const Parser=preload("res://scripts/original_brain/original_fight_report_parser_stage93d6t6a.gd")
var scene: Control
var page: Control
var watchdog: Timer
var done: bool=false
var checks: int=0
var visual: bool=false
func _initialize() -> void:
    watchdog=Timer.new();watchdog.one_shot=true;watchdog.wait_time=180.0
    root.add_child.call_deferred(watchdog);watchdog.timeout.connect(func():finish(3));watchdog.start.call_deferred();call_deferred("_run")
func finish(code: int) -> void:
    if done:return
    done=true;call_deferred("_shutdown",code)
func _shutdown(code: int) -> void:
    if is_instance_valid(watchdog):watchdog.stop();watchdog.queue_free()
    if is_instance_valid(scene):scene.call("_close_native_page");scene.queue_free()
    for i in range(24):await process_frame
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7L7E2G_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0:print("93D7L7E2G_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        if is_instance_valid(page):print("93D7L7E2G_DETAIL ",tag," ",JSON.stringify(page.call("snapshot")))
        push_error("93D7L7E2G_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L7E2G_CHECK_PASS "+tag);return true
func data(key: String) -> Variant:return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment(key)))
func same(a: Variant,b: Variant) -> bool:
    if a is Dictionary and b is Dictionary:
        if a.size()!=b.size():return false
        for k in a:
            if not b.has(k) or not same(a[k],b[k]):return false
        return true
    if a is Array and b is Array:
        if a.size()!=b.size():return false
        for i in range(a.size()):
            if not same(a[i],b[i]):return false
        return true
    if (a is int or a is float) and (b is int or b is float):return a==b
    return typeof(a)==typeof(b) and a==b
func shell() -> Array:
    var out: Array=[]
    for n in scene.get_children():
        if n is CanvasItem and n.visible:out.append(n.get_instance_id())
    return out
func shot(n: String) -> bool:
    if not visual:return true
    await process_frame;await RenderingServer.frame_post_draw
    var im: Image=root.get_texture().get_image()
    return im!=null and not im.is_empty() and im.save_png(OS.get_environment("JN_O13_T8L7E1_SHOTS").path_join(n+".png"))==OK
func snap() -> Dictionary:return page.call("snapshot")
func hp_now() -> Dictionary:
    var hp: Dictionary={}
    for row in page.call("_runtime")["fighter"]["fighters"]:hp[str(int(row["data"]["m_pos"]))]=int(row["data"]["m_hp"])
    return hp
func frames_visible(rows: Array) -> bool:
    for f in rows:
        if f["visible"] and not str(f["frame"]).is_empty():return true
    return false
func bars_match() -> bool:
    var rows: Dictionary=page.call("view_report")["rows"]
    for row in page.call("_runtime")["fighter"]["fighters"]:
        var d: Dictionary=row["data"];var k: String=str(int(d["m_pos"]))
        if not rows.has(k) or absf(float(rows[k]["hp"])-100.0*float(d["m_hp"])/float(d["m_hp_max_orig"]))>0.001:return false
    return true
func glyph_match(e: Dictionary) -> bool:
    var r: Dictionary=page.call("float_report_d")
    for f in r["pool"]:
        if f["visible"] and int(f["pos"])==int(e["target"]) and int(f["value"])==int(e["delta"]) and f["font"]==("green" if int(e["delta"])>0 else "red") and f["critical"]==e["critical"] and f["bound"] and int(f["glyphs"])==str(absi(int(e["delta"]))).length() and is_equal_approx(float(f["base"]),1.8 if e["critical"] else 1.0):return true
    return false
func near(a: Variant,b: Variant) -> bool:
    if a is Dictionary and b is Dictionary:
        if a.size()!=b.size():return false
        for k in a:
            if not b.has(k) or not near(a[k],b[k]):return false
        return true
    if a is Array and b is Array:
        if a.size()!=b.size():return false
        for i in range(a.size()):
            if not near(a[i],b[i]):return false
        return true
    if (a is int or a is float) and (b is int or b is float):return absf(float(a)-float(b))<0.001
    return typeof(a)==typeof(b) and a==b
func advance_to(clock: RefCounted,target: float,step: float) -> bool:
    for i in range(1000):
        var remain: float=target-float(clock.call("report_local")["frame"])
        if remain<=0.0:return true
        if not clock.call("advance_frames",minf(step,remain)):return false
    return false
func tail_to_f(c: RefCounted,target_frame: float) -> bool:
    for i in range(1000):
        var remain: float=target_frame-float(c.call("visual_report")["frame"])
        if remain<=0.0:return true
        if not c.call("advance_tail",minf(1.0,remain)):return false
    return false
func cells_g() -> Dictionary:
    var out: Dictionary={}
    for k in page.get("_cells"):
        var n: Control=page.get("_cells")[k]
        out[k]=[n.position,n.scale,n.rotation,n.visible,n.modulate,n.z_index]
    return out
func isolated_tail_g(c: RefCounted,target_frame: float) -> bool:
    var before: Dictionary=snap().duplicate(true);var transforms: Dictionary=cells_g();var events: Array=page.call("_runtime")["events"].duplicate(true)
    return tail_to_f(c,target_frame) and same(snap(),before) and cells_g()==transforms and same(page.call("_runtime")["events"],events)
func motion_ok_f(w: Dictionary,expected: Array,active: bool) -> bool:
    var b: Array=w["receiver_base"];var actual: Array=w["receiver_actual"];var wanted: Array=b.duplicate()
    if active and w["receiver_admitted"]:
        wanted[0]+=expected[0];wanted[1]-=expected[1];wanted[2]+=expected[3];wanted[3]+=expected[4];wanted[4]-=expected[2]
    return near(w["delta"],expected) and near(actual,wanted) and w["receiver_live"]==(active and w["receiver_admitted"]) and not w["native_motion_certified"] and not w["native_receiver_end_certified"] and not w["settlement_authorized"]
func _run() -> void:
    var probe: RefCounted=Clock.new()
    var tracks: Dictionary=data("JN_O13_T8L7E2F_TRACKS")
    var literal_count: int=0;var literal_ok: bool=tracks.size()==5
    for k in tracks:
        for f in tracks[k]:
            literal_ok=literal_ok and absf(float(probe.call("sample_track_f",k,float(f[0])))-float(f[1]))<0.0001;literal_count+=1
    if not ck(literal_ok and literal_count==42,"MOTION_42_KEYFRAMES"):return
    if not ck(near(probe.call("delta_f",1.5),[0.0,-2.5,6.945,-0.025,-0.02]) and near(probe.call("delta_f",-1.0),[0,0,0,0,0]) and near(probe.call("delta_f",17.0),[0,0,0,0,0]),"MOTION_INTERPOLATION_AND_ZERO"):return
    if not ck(not probe.call("advance_tail",1.0) and not probe.call("detach_g"),"MOTION_UNBOUND_FENCE"):return
    var motion_witness: Dictionary={};var handoff_witness: Dictionary={}
    visual=OS.get_environment("JN_O13_T8L7E1_VISUAL")=="1"
    var p: RefCounted=Adapter.new();var actual: Dictionary=data("JN_O13_T8L7E1_ACTUAL")["results"];var oracle: Dictionary=data("JN_O13_T8L7E1_EXPECTED")
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG");var overlay: Dictionary=data("JN_O13_T8L7E1_VISUAL_OVERLAY")
    var fixture: Dictionary=data("JN_O13_T8L7E1_FIXTURE")
    var card_id: int=int(fixture["card_id"]);var card_key: String=str(card_id);var card_cfg: Dictionary=fixture["config"]
    if fixture["scope"]!="SYNTHETIC_VISUAL_FIXTURE_ONLY" or card_id not in [122201001,132201001,142201001,152201001,152202002] or int(card_cfg["c_profession"])!=2 or str(card_cfg["c_icon"])!=card_key or OS.get_environment("JN_O13_T8L7E1_CARD")!=card_key:finish(2);return
    overlay["Cards"]={card_key:card_cfg}
    for group in ["Cards","Fabaos"]:
        for k in overlay[group]:
            config[group][k]=int(overlay[group][k]["att_type"]);vc[group][k]=overlay[group][k]
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("_a5_ui_account")==null and scene.call("_result_entry_available_k7"),"FORMAL_MAIN_UNBOUND"):return
    var initial_shell: Array=shell();var witness: Dictionary={};var composition_witness: Dictionary={};var clock_witness: Dictionary={};var life_witness: Dictionary={};var total: int=0
    for tag in oracle:
        var ex: Dictionary=oracle[tag];var v: Dictionary=p.call("project_e",tag,"LOCAL_RECRUIT_SILENCE_TRIAL_V1");var decoded: Dictionary=Parser.parse_report(v.get("wire",""))
        if not ck(same(v,actual[tag]) and v["wire"]==ex["wire"] and not decoded["has_drop_event"],tag+"_FRESH_WIRE"):return
        # Rebuild only the first fighter record; old logic report remains intact.
        var parts: PackedStringArray=str(v["wire"]).split(".")
        var fighters: PackedStringArray=parts[0].split(";")
        var fields: PackedStringArray=fighters[0].split(",")
        if fields.size()!=8 or fields[2]!=Codec.new().b62(122201001):finish(2);return
        fields[2]=Codec.new().b62(card_id);fighters[0]=",".join(fields);parts[0]=";".join(fighters)
        var visual_wire: String=".".join(parts);var visual_decoded: Dictionary=Parser.parse_report(visual_wire)
        var expected_report: Dictionary=decoded["report"].duplicate(true);expected_report["m_fighters"][0]["m_card_id"]=card_id
        if visual_wire!=fixture["wires"][tag] or visual_decoded.is_empty() or not same(visual_decoded["report"],expected_report) or visual_decoded["has_drop_event"]:finish(2);return
        var ok: bool=scene.call("_open_t7d3_report_preview",visual_decoded["report"].duplicate(true),config.duplicate(true),vc.duplicate(true),"PVC")
        if ok:page=scene.get("native_page_layer") as Control
        if not ck(ok and is_instance_valid(page) and page.name=="UIFight" and scene.get("_fight_result_owner_k7")==page and page.get_meta("result_entry_route_k7","")=="REPORT_PREVIEW",tag+"_NATIVE_OWNER"):return
        page.set_process(false)
        var shield: bool=int(ex["steps"][0]["type"]) in [8,9]
        ok=page.call("configure_order_f1") and page.call("configure_buff_g") and page.call("configure_float_d")
        if shield:ok=ok and page.call("configure_cast_e2")
        var vr: Dictionary=page.call("view_report")
        if not ck(ok and same(hp_now(),ex["initial_hp"]) and bars_match() and int(vr["rows"]["0"]["card_id"])==card_id and str(vr["rows"]["0"]["portrait_loaded"]).ends_with("/Cards/fight/"+card_key+"_0.png"),tag+"_VISUAL_CONFIG"):return
        if not ck(page.call("preview_intro"),tag+"_INTRO"):return
        var checkpoints: Array=[];var first: bool=true;var break_seen: bool=false
        var pending_g: RefCounted=null;var handoff_g: Dictionary={}
        for e in ex["steps"]:
            var before_hp: Dictionary=hp_now();var off: int=page.call("_runtime")["events"].size();var typ: int=int(e["type"])
            for j in range(8):
                if snap()["phase"]=="ACTIVE":break
                if not page.call("step_order_f1"):finish(2);return
            var s: Dictionary=snap();var ticket: int=int(s["ticket"]);var a: Dictionary=s["clock"]["active"];var action: Dictionary=s["clock"]["runtime"]["active"]["action"]
            var label: String=tag+"_A"+str(ticket)
            if not ck(s["phase"]=="ACTIVE" and ticket==checkpoints.size()+1 and int(s["round"])==int(e["round"]) and int(action["m_action_type"])==typ and int(action["m_fighter_pos"])==int(e["actor"]) and same(hp_now(),before_hp),label+"_ROUTE"):return
            if typ in [8,9]:
                var route: Dictionary=a["route"];var policy: Dictionary=a["policy"]
                ok=s["mode"]=="CLOCK" and str(route["cast"]).ends_with("/TLShield_1") and int(a["gear_id"])==222211001 and same(a["targets"],[0]) and int(policy["shield"])==1
                if not ck(ok and page.call("begin_cast_e2",ticket) and not page.call("local_recruit_e1",ticket),tag+"_SHIELD_BEGIN"):return
                if not page.call("advance_cast_e2",ticket,60.0/135.0):finish(2);return
                var ov: Dictionary=page.call("shield_overlay_report_e4")["overlay"]
                if not ck(ov["portrait_visible"] and int(ov["portrait_layers"])>0 and ov["name"]=="铁胁木壳" and page.get("_portrait_tex_a")!=null and str(page.get("_portrait_tex_a").resource_path).ends_with("/Cards/Alats/"+card_key+"_0.png"),tag+"_CAST_PORTRAIT"):return
                if not await shot(tag+"_Cast"):finish(2);return
                ok=page.call("advance_cast_e2",ticket,80.0/135.0);var cast: Dictionary=page.call("cast_report_e2")["cast"];var cast_ok: bool=false
                for l in cast["layers"]:
                    if l["source"]=="TLHudun_LV1_shifang" and frames_visible(l["frames"]):cast_ok=true
                if not ck(ok and cast_ok and page.call("status_enter_e",ticket,1,route["receiver"],policy["node"],policy["handler"]) and page.call("receiver_art_e2",ticket,1,4.0) and frames_visible(page.call("cast_report_e2")["receiver_art"]["1"]["frames"]),tag+"_CAST_RECEIVER_ART"):return
                if not ck(page.call("advance_cast_e2",ticket,1.0) and same(hp_now(),before_hp) and page.call("status_report_e")["shields"].is_empty() and not page.call("finish_cast_e2",ticket),tag+"_NO_NATIVE_RECRUIT"):return
                OS.set_environment("JN_O13_T8L7E1_EXPLICIT_TEST","0");var denied: bool=not page.call("local_recruit_e1",ticket);OS.set_environment("JN_O13_T8L7E1_EXPLICIT_TEST","1")
                if not ck(denied and not page.call("local_recruit_e1",ticket+1) and page.call("local_recruit_e1",ticket) and not page.call("local_recruit_e1",ticket) and same(hp_now(),e["hp"]) and glyph_match(e) and bars_match(),tag+"_LOCAL_RECRUIT_ONCE"):return
                if not ck(page.call("status_leave_e",ticket,1,route["receiver"],policy["node"],policy["handler"]) and not page.call("status_leave_e",ticket,1,route["receiver"],policy["node"],policy["handler"]) and same(page.call("_runtime")["stacks"]["0"]["stacks"]["SSDisableAttack"],[222211001]) and page.call("status_report_e")["shields"]["0"]["tag"]==200,tag+"_RECEIVER_LEAVE"):return
                var loop_dur: float=float(page.call("status_report_e")["shields"]["0"]["duration"])
                if not ck(page.call("tick_status_e",(loop_dur+4.0)/30.0) and frames_visible(page.call("status_report_e")["shields"]["0"]["frames"]) and is_equal_approx(float(page.call("status_report_e")["shields"]["0"]["frame"]),4.0),tag+"_SHIELD_LOOP"):return
                if not await shot(tag+"_Recover"):finish(2);return
                if not ck(page.call("finish_cast_e2",ticket) and not page.call("finish_cast_e2",ticket) and page.call("cast_report_e2")["cast"].is_empty(),tag+"_SHIELD_FINISH"):return
            elif typ==71:
                var route: Dictionary=a["route"];var path: String=route["cast"]
                if not ck(s["mode"]=="OBSERVED" and str(path).ends_with("/TLJamming_1") and same(a["targets"],[6,6] if e["mark"] else [6]) and not page.call("local_recruit_e1",ticket),tag+"_SILENCE_ROUTE"):return
                var jam: RefCounted=Jamming.new()
                var art_data: Dictionary=data("JN_O13_T8L7E2A_DATA");var art_oracle: Dictionary=data("JN_O13_T8L7E2A_ORACLE")
                if not ck(jam.call("configure",page,art_data),tag+"_JAM_ATLAS_AUDIO_GATE"):return
                var cells: Dictionary=page.get("_cells");var caster: Control=cells["0"];var receiver: Control=cells["6"]
                var ca: Vector2=caster.position+Vector2(66,80);var ra: Vector2=receiver.position+Vector2(66,80)
                var art_before: Dictionary=snap().duplicate(true)
                var names: Array=["TLGanraodan_Danti_A_xuli","TLGanraodan_Danti_A_shifang","TLGanraodan_Danti_A_shouji"]
                var anchors: Array=[ca,(ca+ra)*0.5,ra];var labels: Array=["Charge","Launch","Receiver"]
                for i in range(3):
                    var nm: String=names[i];var expected: Array=art_oracle[nm]
                    if not jam.call("begin",nm,anchors[i],ticket):finish(2);return
                    var parity: bool=true
                    for fno in range(expected.size()):
                        if not jam.call("sample",float(fno)) or not near(jam.call("report"),expected[fno]):parity=false;break
                    if not ck(parity and jam.call("report").is_empty(),tag+"_JAM_"+labels[i].to_upper()):return
                    jam.call("clear");await process_frame
                if not ck(same(snap(),art_before) and same(hp_now(),before_hp) and not page.has_node("JammingSourceSample"),tag+"_JAM_READONLY_RELEASE"):return
                var comp: RefCounted=Composition.new()
                var original_transform: Array=[caster.position,caster.scale,caster.rotation,caster.modulate,caster.z_index]
                var comp_data: Dictionary=data("JN_O13_T8L7E2B_DATA")
                if not ck(comp.call("configure",page,art_data,comp_data) and not comp.call("begin",ticket+1) and comp.call("begin",ticket) and not comp.call("begin",ticket) and not comp.call("sample",-1.0),tag+"_COMPOSE_BEGIN"):return
                var cr: Dictionary=comp.call("report");var composition_record: Dictionary={"start":cr};var start: Vector2=Vector2(float(cr["origin"][0]),float(cr["origin"][1]));var mid: Vector2=Vector2(float(cr["center"][0]),float(cr["center"][1]));var endp: Vector2=Vector2(float(cr["endpoint"][0]),float(cr["endpoint"][1]))
                if not ck(comp.call("sample",9.0) and comp.call("report")["layers"]["Departure"]["count"]>0 and near(comp.call("report")["caster"],[start.x,start.y]) and caster.modulate.a<1.0,tag+"_COMPOSE_DEPARTURE"):return
                composition_record["departure"]=comp.call("report")
                if not ck(comp.call("sample",20.0) and comp.call("report")["layers"]["Arrival"]["count"]>0 and near(comp.call("report")["caster"],[mid.x,mid.y]),tag+"_COMPOSE_ARRIVAL"):return
                composition_record["arrival"]=comp.call("report")
                if not ck(comp.call("sample",33.0) and comp.call("report")["banner"] and comp.call("report")["weapon"]=="箔条干扰弹",tag+"_COMPOSE_BANNER"):return
                composition_record["banner"]=comp.call("report")
                if not await shot(tag+"_ComposeBanner"):finish(2);return
                if not ck(comp.call("sample",60.0) and int(comp.call("report")["portrait_layers"])==2 and str(comp.call("report")["portrait_path"]).ends_with(card_key+"_0.png") and not comp.call("report")["banner"],tag+"_COMPOSE_PORTRAIT"):return
                composition_record["portrait"]=comp.call("report")
                if not await shot(tag+"_ComposePortrait"):finish(2);return
                if not comp.call("sample",84.0):finish(2);return
                var delta_m: Array=comp_data["motion_84"]
                if not ck(comp.call("report")["layers"]["Charge"]["count"]>0 and near(comp.call("report")["caster"],[mid.x+float(delta_m[0]),mid.y+float(delta_m[1])]),tag+"_COMPOSE_CHARGE"):return
                composition_record["charge"]=comp.call("report")
                if not await shot(tag+"_ComposeCharge"):finish(2);return
                if not comp.call("sample",95.0):finish(2);return
                var flight0: Dictionary=comp.call("report")["layers"]["Flight"]
                if not ck(flight0["count"]>0 and near(flight0["position"],[mid.x,mid.y]) and is_equal_approx(float(flight0["rotation"]),Vector2.UP.angle_to(endp-mid)),tag+"_COMPOSE_FLIGHT_START"):return
                composition_record["flight_start"]=comp.call("report")
                if not ck(comp.call("sample",153.0) and near(comp.call("report")["caster"],[start.x,start.y]) and caster.modulate==original_transform[3] and not comp.call("report")["banner"] and int(comp.call("report")["portrait_layers"])==0,tag+"_COMPOSE_ROOT_RETURN"):return
                composition_record["root_return"]=comp.call("report")
                if not comp.call("sample",171.0):finish(2);return
                var flight1: Dictionary=comp.call("report")["layers"]["Flight"];var fly: Vector2=mid+(endp-mid)*float(comp_data["flight_171_factor"])
                if not ck(flight1["count"]>0 and near(flight1["position"],[fly.x,fly.y]) and not comp.call("sample",170.0),tag+"_COMPOSE_FLIGHT_PATH"):return
                composition_record["flight_path"]=comp.call("report")
                if not await shot(tag+"_ComposeFlight"):finish(2);return
                if not comp.call("sample",230.0):finish(2);return
                var receive: Dictionary=comp.call("report")["layers"]["Receiver"]
                if not ck(receive["count"]>0 and near(receive["position"],[endp.x,endp.y]) and not comp.call("report")["native_receiver_end_certified"] and not comp.call("report")["audio_playback_certified"],tag+"_COMPOSE_RECEIVER"):return
                composition_record["receiver"]=comp.call("report")
                if not await shot(tag+"_ComposeReceiver"):finish(2);return
                if not comp.call("sample",529.0):finish(2);return
                var all_clear: bool=true
                for lr in comp.call("report")["layers"].values():all_clear=all_clear and int(lr["count"])==0
                composition_record["end"]=comp.call("report")
                comp.call("clear");await process_frame
                if not ck(all_clear and comp.call("report").is_empty() and not page.has_node("JammingCompositionB") and same(snap(),art_before) and same(hp_now(),before_hp) and [caster.position,caster.scale,caster.rotation,caster.modulate,caster.z_index]==original_transform,tag+"_COMPOSE_RELEASE"):return
                composition_witness[tag]=composition_record
                var clock: RefCounted=Clock.new()
                if not clock.call("configure_visual",art_data,comp_data):finish(2);return
                OS.set_environment("JN_O13_T8L7E2F_EXPLICIT_TEST","0")
                var motion_blocked: bool=not clock.call("begin_local",page,ticket)
                OS.set_environment("JN_O13_T8L7E2F_EXPLICIT_TEST","1")
                if not ck(motion_blocked and same(snap(),art_before),tag+"_MOTION_FENCE"):return
                OS.set_environment("JN_O13_T8L7E2D_EXPLICIT_TEST","0")
                var life_blocked: bool=not clock.call("begin_local",page,ticket)
                OS.set_environment("JN_O13_T8L7E2D_EXPLICIT_TEST","1")
                if not ck(life_blocked and not clock.call("advance_tail",1.0),tag+"_LIFE_FENCE"):return
                OS.set_environment("JN_O13_T8L7E2C_EXPLICIT_TEST","0")
                var blocked: bool=not clock.call("begin_local",page,ticket)
                OS.set_environment("JN_O13_T8L7E2C_EXPLICIT_TEST","1")
                if not ck(blocked and not clock.call("begin_local",page,ticket+1) and same(snap(),art_before),tag+"_CLOCK_FENCE"):return
                if not ck(clock.call("begin_local",page,ticket) and not clock.call("begin_local",page,ticket) and not clock.call("advance_frames",0.0) and not clock.call("advance_frames",-1.0) and not clock.call("advance_frames",1.01) and same(snap(),art_before),tag+"_CLOCK_BEGIN"):return
                var stride: float=0.7 if tag=="SILENCE_MARK" else (0.25 if tag=="SILENCE_KILL" else 1.0)
                var life: Dictionary={};var motion: Dictionary={}
                if not ck(advance_to(clock,95.0,stride) and clock.call("visual_report")["frame"]==95.0 and clock.call("visual_report")["root_frame"]==95.0 and near(clock.call("visual_report")["composition"],composition_record["flight_start"]) and same(hp_now(),before_hp),tag+"_LIFE_FLIGHT_START"):return
                life["flight_start"]=clock.call("visual_report")
                if not ck(advance_to(clock,142.0,stride) and clock.call("report_local")["cursor"]==0 and same(hp_now(),before_hp),tag+"_CLOCK_BEFORE_MARK"):return
                if not clock.call("advance_frames",0.75):finish(2);return
                var trace: Array=clock.call("report_local")["trace"]
                if not ck(trace.size()==2 and trace[0]["name"]=="chenmo" and trace[1]["name"]=="hurt" and trace[0]["frame"]==142.5 and trace[1]["frame"]==142.5 and same(trace[0]["hp_before"],before_hp) and same(trace[0]["hp_after"],before_hp) and trace[0]["marked"]==bool(e["mark"]) and not page.call("root_order_f1",ticket,path,0.95,"chenmo"),tag+"_SILENCE_MARK_ONCE"):return
                var buffs: Dictionary=page.call("buff_report_g")["buffs"]
                var mark_ok: bool=buffs.has("6")==bool(e["mark"])
                if e["mark"]:mark_ok=mark_ok and buffs["6"]["kind"]=="chenmo" and int(buffs["6"]["tag"])==100 and advance_to(clock,146.75,stride) and frames_visible(page.call("buff_report_g")["buffs"]["6"]["leaves"])
                if not ck(mark_ok,tag+"_SILENCE_VISUAL"):return
                if not ck(not page.call("root_order_f1",ticket,path,0.8,"hurt") and same(trace[1]["hp_before"],before_hp) and same(trace[1]["hp_after"],e["hp"]) and glyph_match(e) and bars_match() and same(hp_now(),e["hp"]),tag+"_SILENCE_HURT"):return
                if not ck(clock.call("visual_report")["frame"]==clock.call("visual_report")["root_frame"] and clock.call("visual_report")["composition"]["layers"]["Flight"]["count"]>0 and not clock.call("advance_tail",1.0),tag+"_LIFE_ROOT_SYNC"):return
                life["hit"]=clock.call("visual_report")
                if not await shot(tag+"_Hit"):finish(2);return
                if not ck(advance_to(clock,148.0,stride) and clock.call("report_local")["cursor"]==2 and not clock.call("report_local")["done"],tag+"_CLOCK_BEFORE_KILL"):return
                if not ck(advance_to(clock,148.5,stride) and clock.call("report_local")["cursor"]==3 and not clock.call("report_local")["done"] and not page.call("root_order_f1",ticket,path,0.99,"kill"),tag+"_CLOCK_KILL"):return
                if not ck(advance_to(clock,149.75,stride) and not clock.call("report_local")["done"] and snap()["phase"]=="ACTIVE",tag+"_CLOCK_BEFORE_END"):return
                if not ck(advance_to(clock,150.0,stride) and clock.call("report_local")["done"] and not clock.call("advance_frames",0.5) and not page.call("finish_order_f1",ticket),tag+"_SILENCE_FINISH"):return
                var receipt: Dictionary=clock.call("report_local")
                if not ck(receipt["trace"].size()==5 and receipt["trace"][2]["name"]=="kill" and receipt["trace"][2]["frame"]==148.5 and receipt["trace"][3]["kind"]=="root_end" and receipt["trace"][4]["kind"]=="finish" and not receipt["fault"] and not receipt["native_order_certified"] and not receipt["native_receiver_end_certified"] and not receipt["visual_sync_certified"] and not receipt["settlement_authorized"],tag+"_CLOCK_TRACE"):return
                clock_witness[tag]=receipt
                var after_root: Dictionary=snap().duplicate(true)
                var mw: Dictionary=clock.call("motion_report_f")
                var start_return: Vector2=Vector2(float(mw["return_from"][0]),float(mw["return_from"][1]))
                var end_return: Vector2=original_transform[0]
                if not ck(clock.call("visual_report")["frame"]==150.0 and not clock.call("visual_report")["released"] and start_return.distance_to(end_return)>1.0 and caster.position==start_return and near(mw["return_to"],[end_return.x,end_return.y]) and mw["return_live"] and [caster.scale,caster.rotation,caster.modulate,caster.z_index]==original_transform.slice(1) and not page.call("allowed_order_f1",ticket,"OBSERVED") and not clock.call("detach_g"),tag+"_MOTION_HANDOFF"):return
                life["handoff"]=clock.call("visual_report");motion["handoff"]=mw
                if not tail_to_f(clock,151.5):finish(2);return
                mw=clock.call("motion_report_f");motion["return_mid"]=mw
                if not ck(caster.position.is_equal_approx(start_return.lerp(end_return,0.5)) and mw["return_live"] and same(snap(),after_root),tag+"_MOTION_RETURN_MID"):return
                if not await shot(tag+"_MotionReturn"):finish(2);return
                if not tail_to_f(clock,153.0):finish(2);return
                mw=clock.call("motion_report_f");motion["return_end"]=mw
                if not ck([caster.position,caster.scale,caster.rotation,caster.modulate,caster.z_index]==original_transform and not mw["return_live"] and same(snap(),after_root),tag+"_MOTION_RETURN_END"):return
                if tag=="SILENCE_KILL":
                    if not tail_to_f(clock,171.0):finish(2);return
                    var lf: Dictionary=clock.call("visual_report")
                    if not ck(lf["frame"]==171.0 and lf["root_frame"]==150.0 and near(lf["composition"]["layers"]["Flight"],composition_record["flight_path"]["layers"]["Flight"]) and same(snap(),after_root),tag+"_LIFE_TAIL_FLIGHT"):return
                    life["tail_flight"]=lf
                    if not await shot(tag+"_SyncFlight"):finish(2);return
                    if not tail_to_f(clock,225.2):finish(2);return
                    mw=clock.call("motion_report_f");motion["hit_start"]=mw
                    if not ck(motion_ok_f(mw,[0,0,0,0,0],true) and mw["receiver_admitted"]==(int(e["hp"]["6"])>0 and receiver.visible) and same(snap(),after_root),tag+"_MOTION_RECEIVER_START"):return
                    if not tail_to_f(clock,226.2):finish(2);return
                    mw=clock.call("motion_report_f");motion["hit_1"]=mw
                    if not ck(motion_ok_f(mw,[-10,15,8.49,-0.05,-0.04],true) and same(snap(),after_root),tag+"_MOTION_RECEIVER_KEY1"):return
                    if not await shot(tag+"_MotionHit"):finish(2);return
                    if not tail_to_f(clock,226.7):finish(2);return
                    mw=clock.call("motion_report_f");motion["hit_1_5"]=mw
                    if not ck(motion_ok_f(mw,[0,-2.5,6.945,-0.025,-0.02],true) and same(snap(),after_root),tag+"_MOTION_RECEIVER_HALF"):return
                    if not tail_to_f(clock,227.2):finish(2);return
                    mw=clock.call("motion_report_f");motion["hit_2"]=mw
                    if not ck(motion_ok_f(mw,[10,-20,5.4,0,0],true) and same(snap(),after_root),tag+"_MOTION_RECEIVER_KEY2"):return
                    if not tail_to_f(clock,230.0):finish(2);return
                    var lr: Dictionary=clock.call("visual_report")
                    if not ck(lr["frame"]==230.0 and lr["root_frame"]==150.0 and near(lr["composition"]["layers"]["Receiver"],composition_record["receiver"]["layers"]["Receiver"]) and same(snap(),after_root),tag+"_LIFE_TAIL_RECEIVER"):return
                    life["tail_receiver"]=lr
                    if not await shot(tag+"_SyncReceiver"):finish(2);return
                    if not tail_to_f(clock,241.2):finish(2);return
                    mw=clock.call("motion_report_f");motion["hit_16"]=mw
                    if not ck(motion_ok_f(mw,[0,0,0,0,0],true) and same(snap(),after_root),tag+"_MOTION_RECEIVER_ZERO"):return
                    if not tail_to_f(clock,245.2):finish(2);return
                    mw=clock.call("motion_report_f");motion["hit_end"]=mw
                    if not ck(motion_ok_f(mw,[0,0,0,0,0],false) and same(snap(),after_root),tag+"_MOTION_RECEIVER_RELEASE"):return
                    if not tail_to_f(clock,529.0):finish(2);return
                    await process_frame
                    var le: Dictionary=clock.call("visual_report")
                    if not ck(le["frame"]==529.0 and le["root_frame"]==150.0 and le["released"] and not le["fault"] and le["composition"].is_empty() and not page.has_node("JammingCompositionB") and same(snap(),after_root) and same(hp_now(),e["hp"]) and same(clock.call("report_local"),receipt) and [caster.position,caster.scale,caster.rotation,caster.modulate,caster.z_index]==original_transform and not clock.call("advance_tail",1.0),tag+"_LIFE_RELEASE"):return
                    life["end"]=le;life_witness[tag]=life
                    mw=clock.call("motion_report_f");motion["end"]=mw
                    if not ck(motion_ok_f(mw,[0,0,0,0,0],false) and not mw["return_live"] and same(snap(),after_root),tag+"_MOTION_FINAL_FENCE"):return
                    motion_witness[tag]=motion
                else:
                    if not ck(clock.call("detach_g") and not clock.call("detach_g") and not clock.call("advance_frames",0.5) and not clock.call("advance_tail",0.0) and not clock.call("advance_tail",1.01) and same(snap(),after_root),tag+"_G_DETACH"):return
                    pending_g=clock;handoff_g["detach"]=clock.call("handoff_report_g")
                    life_witness[tag]=life;motion_witness[tag]=motion
            else:
                if pending_g!=null:
                    var target_g: float=171.0 if ticket==2 else 245.2
                    if not ck(ticket in [2,3] and int(pending_g.call("handoff_report_g")["old_ticket"])==1 and not page.call("allowed_order_f1",1,"OBSERVED") and isolated_tail_g(pending_g,target_g) and not pending_g.call("handoff_report_g")["released"] and pending_g.call("handoff_report_g")["detached"] and (ticket!=2 or pending_g.call("visual_report")["composition"]["layers"]["Flight"]["count"]>0),label+"_G_ACTIVE_TAIL"):return
                    handoff_g["active_"+str(ticket)]={"tail":pending_g.call("handoff_report_g"),"phase":snap()["phase"],"ticket":ticket,"hp":hp_now()}
                    if ticket==2:
                        if not await shot(tag+"_OverlapFlight"):finish(2);return
                if not ck(typ==2 and s["mode"]=="CLOCK" and page.call("preview_advance",ticket,1.0) and glyph_match(e) and same(hp_now(),e["hp"]) and bars_match(),label+"_NORMAL_HP"):return
                page.call("sync_order_f1")
                if shield and not break_seen:
                    var st: Dictionary=page.call("status_report_e")
                    if not ck(int(e["target"])==0 and st["shields"].is_empty() and st["breaks"].has("0") and page.call("tick_status_e",6.0/30.0) and frames_visible(page.call("status_report_e")["breaks"]["0"]["frames"]),tag+"_BREAK_VISUAL"):return
                    if not await shot(tag+"_Break"):finish(2);return
                    if not ck(page.call("tick_status_e",2.0) and page.call("status_report_e")["breaks"].is_empty() and same(page.call("_runtime")["stacks"]["0"]["stacks"]["SSDisableAttack"],[222211001]),tag+"_BREAK_NO_STACK_POP"):return
                    break_seen=true
                if not page.call("preview_finish",ticket):finish(2);return
                if pending_g!=null:
                    if ticket==2:
                        if not ck(isolated_tail_g(pending_g,230.0) and pending_g.call("visual_report")["composition"]["layers"]["Receiver"]["count"]>0 and same(hp_now(),e["hp"]),tag+"_G_RECEIVER_EFFECT_ONLY"):return
                        handoff_g["after_2"]={"tail":pending_g.call("handoff_report_g"),"phase":snap()["phase"],"hp":hp_now()}
                        if not await shot(tag+"_OverlapReceiver"):finish(2);return
                    else:
                        var dead: Control=page.get("_cells")["6"]
                        var death_visible: bool=dead.visible
                        if not ck(int(hp_now()["6"])==0 and not death_visible and isolated_tail_g(pending_g,529.0) and dead.visible==death_visible and pending_g.call("handoff_report_g")["released"] and not pending_g.call("handoff_report_g")["fault"] and not pending_g.call("advance_tail",1.0) and same(pending_g.call("report_local"),clock_witness[tag]),tag+"_G_DEATH_RELEASE"):return
                        await process_frame
                        if not ck(not page.has_node("JammingCompositionB") and not dead.visible and same(hp_now(),e["hp"]),tag+"_G_MOUNT_FREED"):return
                        handoff_g["after_3"]={"tail":pending_g.call("handoff_report_g"),"phase":snap()["phase"],"hp":hp_now(),"death_visibility_unchanged":dead.visible==death_visible,"mount_freed":true}
                        handoff_witness[tag]=handoff_g;pending_g=null
            var delta: Array=[];var death: Array=[];var marks: int=0;var gear_finishes: int=0
            for ev in page.call("_runtime")["events"].slice(off):
                match ev["kind"]:
                    "hp":delta.append({"pos":ev["pos"],"delta":ev["value"],"critical":ev["critical"]})
                    "death":death.append(ev["pos"])
                    "buff_visual":
                        if ev["value"]=="chenmo":marks+=1
                    "finish_gear":gear_finishes+=1
            var cp: Dictionary={"hp":hp_now(),"delta":delta,"death":death,"visual_marks":marks,"gear_finishes":gear_finishes}
            if not ck(same(cp,ex["checkpoints"][checkpoints.size()]) and snap()["phase"]=="ACTION_READY" and (not first or not page.call("_row_b","0").has("index")),label+"_CHECKPOINT"):return
            checkpoints.append(cp);first=false;total+=1
            if not page.call("tick_float_d",1.0):finish(2);return
            await process_frame
        for j in range(8):
            if snap()["phase"]=="TAIL":break
            if not page.call("step_order_f1"):finish(2);return
        if not ck(page.call("preview_tail",1.2) and snap()["phase"]=="PLAYBACK_COMPLETE" and same(hp_now(),ex["final_hp"]) and (not shield or break_seen),tag+"_FINAL_HP"):return
        if not ck(not snap()["settlement_authorized"] and not page.get("_drop_ready_d2") and not is_instance_valid(page.get("_result_panel_d3")) and scene.get("_a5_ui_account")==null,tag+"_NO_SETTLEMENT"):return
        if not await shot(tag+"_Final"):finish(2);return
        witness[tag]={"wire":visual_wire,"original_logic_wire":v["wire"],"visual_card_id":card_id,"checkpoints":checkpoints,"final_hp":hp_now(),"phase":snap()["phase"],"explicit_recruit":shield,"shield_break":break_seen,"jamming_art_held":true,"native_receiver_end_certified":false,"settlement_authorized":false}
        scene.call("_close_native_page");await process_frame;await process_frame
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null and scene.call("_result_entry_available_k7") and same(initial_shell,shell()),tag+"_CLOSE_RESTORE"):return
    if not ck(total==22 and witness.size()==6,"ACTION_COUNT"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E1_WITNESS"),FileAccess.WRITE)
    if f==null:finish(2);return
    f.store_string(JSON.stringify(witness));f.close()
    if not ck(FileAccess.file_exists(OS.get_environment("JN_O13_T8L7E1_WITNESS")),"WITNESS_WRITTEN"):return
    var cw: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E2B_WITNESS"),FileAccess.WRITE)
    if cw==null or composition_witness.size()!=3:finish(2);return
    cw.store_string(JSON.stringify(composition_witness));cw.close()
    var cl: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E2C_WITNESS"),FileAccess.WRITE)
    if cl==null or clock_witness.size()!=3:finish(2);return
    cl.store_string(JSON.stringify(clock_witness));cl.close()
    var lw: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E2D_WITNESS"),FileAccess.WRITE)
    if lw==null or life_witness.size()!=3:finish(2);return
    lw.store_string(JSON.stringify(life_witness));lw.close()
    var mf: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E2F_WITNESS"),FileAccess.WRITE)
    if mf==null or motion_witness.size()!=3:finish(2);return
    mf.store_string(JSON.stringify(motion_witness));mf.close()
    var gf: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E2G_WITNESS"),FileAccess.WRITE)
    if gf==null or handoff_witness.size()!=2:finish(2);return
    gf.store_string(JSON.stringify(handoff_witness));gf.close()
    print("93D7L7E2G_PASS checks="+str(checks));finish(0)
