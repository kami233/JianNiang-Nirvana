extends SceneTree
var scene: Control
var page: Control
var count: int=0
var done: bool=false
var visual: bool=false
var captures: Dictionary={}
var watchdog: Timer
func _initialize() -> void:
    watchdog=Timer.new();watchdog.one_shot=true;watchdog.wait_time=180.0
    root.add_child.call_deferred(watchdog)
    watchdog.timeout.connect(_timeout)
    watchdog.start.call_deferred()
    call_deferred("_run")
func _timeout() -> void:
    finish(3)
func finish(code: int) -> void:
    if done: return
    done=true
    # Do not quit from inside the _run coroutine or a render callback.
    call_deferred("_shutdown",code)
func _shutdown(code: int) -> void:
    if is_instance_valid(watchdog):
        watchdog.stop();watchdog.queue_free()
    if is_instance_valid(scene):
        scene.call("_close_native_page");scene.queue_free()
    # Let the scene tree flush queue_free and the audio backend process stop commands.
    for i in range(24): await process_frame
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):
        push_error("93D6T7CH_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0: print("93D6T7CH_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T7C_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T7C_CHECK_PASS "+tag);return true
func data(key: String) -> Variant: return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment(key)))
func nr() -> Dictionary: return page.call("normal_report_c")
func adv(dt: float) -> bool: return page.call("advance_motion_b",dt)
func visible_frames(rows: Array) -> int:
    var n: int=0
    for row in rows:
        if row["visible"] and not str(row["frame"]).is_empty(): n+=1
    return n
func shot(tag: String) -> bool:
    captures[tag]=nr()
    if not visual: return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(OS.get_environment("JN_O13_T7C_SHOTS").path_join(tag+".png"))==OK
func open_page(c: Dictionary,config: Dictionary,vc: Dictionary,m: Dictionary,docs: Dictionary) -> bool:
    if not scene.call("_open_t7c_report_preview",c["report"],config,vc,c["fight_type"]): return false
    page=scene.get("native_page_layer") as Control
    return page.call("configure_motion_b",m,docs)
func start_battle() -> bool:
    var loops: int=0
    while nr()["motion"]["phase"]=="ENTRY_MOTION" and loops<200:
        if not adv(0.05): return false
        loops+=1
    if nr()["motion"]["phase"]!="ENTRY_READY" or not page.call("begin_chuji_b1"): return false
    for i in range(30):
        if not adv(0.05): return false
    return page.call("start_replay_b")
func replay_c(prefix: String) -> bool:
    for i in range(3500):
        var r: Dictionary=nr()
        if r["motion"]["phase"]=="COMPLETE": return true
        if not adv(1.0/60.0): return false
        r=nr();var a: Dictionary=r["active"]
        if not a.is_empty():
            var v: int=int(a["variant"]);var cast_tag: String=prefix+"CAST_"+str(v);var recv_tag: String=prefix+"RECEIVER_"+str(v)
            if prefix=="SYNTH_" and v!=2:
                if i%30==0: await process_frame
                continue
            if not captures.has(cast_tag) and visible_frames(a["layers"][0]["leaves"])>0 and float(a["frame"])>=float(a["layers"][0]["start"])+3.0:
                if not await shot(cast_tag): return false
            for layer in a["layers"]:
                if str(layer["source"]).ends_with("shouji") or str(layer["source"]).ends_with("beiji"):
                    if not captures.has(recv_tag) and visible_frames(layer["leaves"])>0 and float(a["frame"])>=float(layer["start"])+2.0:
                        if not await shot(recv_tag): return false
        # Yield periodically to release queued visual nodes and keep window responsive.
        if i%30==0: await process_frame
    return false
func audio_release_probe() -> bool:
    # Probe explicit cancellation of an in-flight player, after all gameplay snapshots.
    page.call("sound_c",page,"Res/Sounds/Skill/jianpaoshouji.mp3")
    var before: Dictionary=page.call("audio_release_view_c",page)
    var after: Dictionary=page.call("release_normal_c")
    var twice: Dictionary=page.call("release_normal_c")
    return int(before["streams"])>0 and int(after["players"])==int(before["players"]) and int(after["playing"])==0 and int(after["streams"])==0 and twice==after
func final_ok() -> bool:
    var r: Dictionary=nr();var final: Dictionary=page.call("view_report")
    return r["motion"]["phase"]=="COMPLETE" and r["active"].is_empty() and r["history"].size()==6 and r["motion"]["driver"]["phase"]=="PLAYBACK_COMPLETE" and final["round"]=="3/30" and absf(float(final["rows"]["0"]["hp"])-30437.0*100.0/32798.0)<0.001 and not final["settlement_authorized"] and page.call("outer_report_b2")["death_sound_requests"]==3
func _run() -> void:
    visual=OS.get_environment("JN_O13_T7C_VISUAL")=="1"
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG");var m: Dictionary=data("JN_O13_T7B_MOTION")["tracks"];var docs: Dictionary=data("JN_O13_T7B_TIMELINE")["documents"]
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    OS.set_environment("JN_O13_T7C_EXPLICIT_TEST","0")
    if not ck(not scene.call("_open_t7c_report_preview",cases[0]["report"],config,vc,cases[0]["fight_type"]) and scene.get("native_page_layer")==null,"DEFAULT_FENCE"): return
    OS.set_environment("JN_O13_T7C_EXPLICIT_TEST","1")
    if not ck(open_page(cases[0],config,vc,m,docs),"FORMAL_ENTRY"): return
    await process_frame
    if not ck(nr()["ready"] and nr()["frames"]==139 and nr()["sounds"]==6 and nr()["sound_requests"]==0,"ATLAS_AUDIO_READY"): return
    if not ck(start_battle(),"INTRO_GATE"): return
    # Root clock owns damage: capture before hurt then after hurt but before kill.
    var r: Dictionary={};var guard: int=0
    while guard<300:
        if not adv(1.0/60.0): finish(2);return
        r=nr();guard+=1
        if not r["active"].is_empty() and float(r["active"]["frame"])>=30.0: break
    if not ck(not r["active"].is_empty() and r["active"]["variant"]==4 and r["active"]["caster"]=="0" and r["active"]["targets"]==[7] and visible_frames(r["active"]["layers"][0]["leaves"])>0,"CAST_4_SOURCE"): return
    if not ck(absf(float(page.call("view_report")["rows"]["7"]["hp"])-100.0)<0.001 and int(r["motion"]["driver"]["clock"]["active"]["cursor"])==0,"NO_EARLY_HURT"): return
    if not ck(await shot("HIST_CAST_4"),"CAPTURE_CAST_4"): return
    for i in range(80):
        if nr()["active"].is_empty(): finish(2);return
        if float(nr()["active"]["frame"])>=46.0: break
        if not adv(1.0/60.0): finish(2);return
    r=nr()
    if not ck(int(r["motion"]["driver"]["clock"]["active"]["cursor"])==1 and float(page.call("view_report")["rows"]["7"]["hp"])==0.0 and not r["motion"]["driver"]["clock"]["runtime"]["dead"]["7"],"HURT_ONCE_BEFORE_KILL"): return
    if not ck(visible_frames(r["active"]["layers"][1]["leaves"])>0,"RECEIVER_4_SOURCE"): return
    if not ck(await shot("HIST_RECEIVER_4"),"CAPTURE_RECEIVER_4"): return
    if not ck(await replay_c("HIST_"),"HISTORICAL_REPLAY"): return
    r=nr();var variants: Array=[]
    for row in r["history"]: variants.append(int(row["variant"]))
    if not ck(variants==[4,3,1,4,1,4],"HISTORICAL_VARIANTS"): return
    if not ck(captures.has("HIST_CAST_1") and captures.has("HIST_CAST_3") and captures.has("HIST_RECEIVER_1") and captures.has("HIST_RECEIVER_3"),"HISTORICAL_FRAMES"): return
    if not ck(final_ok(),"HISTORICAL_FINAL_HP"): return
    if not ck(await shot("HIST_FINAL"),"CAPTURE_FINAL"): return
    if not ck(audio_release_probe(),"HIST_AUDIO_RELEASE"): return
    scene.call("_close_native_page");await process_frame
    if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null,"HIST_RETURN"): return
    # Constructed coverage only: replace attack type of the same historical caster.
    var synthetic: Dictionary=config.duplicate(true);synthetic["Cards"]["151102912"]=2
    if not ck(open_page(cases[0],synthetic,vc,m,docs) and start_battle(),"SYNTHETIC_TYPE2_ENTRY"): return
    if not ck(await replay_c("SYNTH_"),"SYNTHETIC_REPLAY"): return
    variants=[]
    for row in nr()["history"]: variants.append(int(row["variant"]))
    if not ck(variants==[2,3,1,2,1,2] and captures.has("SYNTH_CAST_2") and captures.has("SYNTH_RECEIVER_2"),"TYPE2_EFFECTS"): return
    if not ck(final_ok(),"SYNTHETIC_HP_PARITY"): return
    if not ck(audio_release_probe(),"SYNTH_AUDIO_RELEASE"): return
    scene.call("_close_native_page");await process_frame
    if not ck(scene.get("native_page_layer")==null and not is_instance_valid(page) and scene.get("_a5_ui_account")==null,"RETURN_MAIN"): return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T7C_WITNESS"),FileAccess.WRITE)
    if f==null: finish(2);return
    f.store_string(JSON.stringify(captures));f.close();print("93D6T7C_PASS checks="+str(count));finish(0)
