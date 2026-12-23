extends SceneTree
var scene: Control
var page: Control
var count: int=0
var done: bool=false
var visual: bool=false
var captures: Dictionary={}
var watchdog: Timer
func _initialize() -> void:
    watchdog=Timer.new();watchdog.one_shot=true;watchdog.wait_time=120.0
    root.add_child.call_deferred(watchdog)
    watchdog.timeout.connect(_timeout)
    watchdog.start.call_deferred()
    call_deferred("_run")
func _timeout() -> void:
    finish(3)
func finish(code: int) -> void:
    if done: return
    done=true
    call_deferred("_shutdown_ch1",code)
func _shutdown_ch1(code: int) -> void:
    if is_instance_valid(watchdog):
        watchdog.stop();watchdog.queue_free()
    if is_instance_valid(scene):
        scene.call("_close_native_page");scene.queue_free()
    for i in range(24): await process_frame
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):
        push_error("93D6T7B2_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0: print("93D6T7CH1_CLEAN_EXIT T7B2 scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T7B2_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T7B2_CHECK_PASS "+tag);return true
func data(key: String) -> Variant: return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment(key)))
func er() -> Dictionary: return page.call("outer_report_b2")
func shot(tag: String) -> bool:
    captures[tag]=er()
    if not visual: return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(OS.get_environment("JN_O13_T7B2_SHOTS").path_join(tag+".png"))==OK
func adv(dt: float) -> bool: return page.call("advance_motion_b",dt)
func has_frame(rows: Array,id: String,visible: bool) -> bool:
    for row in rows:
        if row["frame"]==id and row["visible"]==visible: return true
    return false
func close_num(a: Variant,b: Variant) -> bool: return absf(float(a)-float(b))<0.001
func _run() -> void:
    visual=OS.get_environment("JN_O13_T7B2_VISUAL")=="1"
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG");var m: Dictionary=data("JN_O13_T7B_MOTION")["tracks"];var docs: Dictionary=data("JN_O13_T7B_TIMELINE")["documents"]
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    OS.set_environment("JN_O13_T7B2_EXPLICIT_TEST","0")
    if not ck(not scene.call("_open_t7b2_report_preview",cases[0]["report"],config,vc,cases[0]["fight_type"]) and scene.get("native_page_layer")==null,"DEFAULT_FENCE"): return
    OS.set_environment("JN_O13_T7B2_EXPLICIT_TEST","1")
    if not ck(scene.call("_open_t7b2_report_preview",cases[0]["report"],config,vc,cases[0]["fight_type"]),"FORMAL_ENTRY"): return
    page=scene.get("native_page_layer") as Control;await process_frame
    if not ck(page.call("configure_motion_b",m,docs) and er()["ready"] and er()["frame_count"]==36 and er()["sound_loaded"],"ATLAS_LOAD"): return
    if not ck(er()["outer_ready"] and er()["outer_atlas_count"]==49 and er()["outer"].is_empty() and er()["death_sound_requests"]==0,"OUTER_ATLAS_READY"): return
    if not ck(er()["source_frame_aliases"]=={"Kapai_xiachen_shuiwen_YJ":"Kapai_xiachen_shuiwen"},"ALIAS_EXPLICIT"): return
    if not ck(not page.call("begin_chuji_b1") and not page.call("start_replay_b") and adv(0.0) and er()["water"].size()==4 and er()["water"]["0"]["frame"]=="Wavestand_A_01","WATER_START"): return
    if not ck(adv(0.075) and er()["water"]["0"]["frame"]=="Wavestand_A_02" and close_num(er()["water"]["0"]["size"][0],209.0*0.83),"WATER_STEP"): return
    if not ck(page.call("pause_water_b1",true) and adv(0.12) and close_num(er()["water_age"],0.075) and er()["water"]["0"]["frame"]=="Wavestand_A_02","WATER_PAUSE"): return
    if not ck(page.call("pause_water_b1",false) and adv(0.20) and adv(0.14) and er()["water"]["0"]["frame"]=="Wavestand_A_01","WATER_LOOP"): return
    if not ck(page.call("enable_clock_b",true),"ENABLE_CLOCK"): return
    var deadline: int=Time.get_ticks_msec()+15000
    while er()["motion"]["phase"]=="ENTRY_MOTION" and Time.get_ticks_msec()<deadline: await process_frame
    page.call("enable_clock_b",false)
    if not ck(er()["motion"]["phase"]=="ENTRY_READY" and er()["water"]["0"]["visible"] and not page.call("start_replay_b"),"ENTRY_READY_FENCE"): return
    if not ck(await shot("WATER_IDLE"),"CAPTURE_WATER"): return
    if not ck(page.call("begin_chuji_b1") and not page.call("begin_chuji_b1") and not page.call("start_replay_b"),"CHUJI_BEGIN"): return
    if not ck(adv(0.20) and adv(0.18) and er()["intro"][1]["frame"]=="Chuji_zi03" and er()["intro"][1]["visible"] and not er()["intro"][2]["visible"] and er()["intro"][4]["visible"],"CHUJI_STENCIL_TEXT"): return
    if not ck(await shot("CHUJI_TEXT"),"CAPTURE_CHUJI_TEXT"): return
    if not ck(adv(0.25) and adv(0.24) and er()["intro"][0]["frame"]=="Shengguang_changtiao" and er()["intro"][0]["alpha"]>0.9 and er()["intro"][3]["visible"],"CHUJI_FLASH"): return
    if not ck(await shot("CHUJI_FLASH"),"CAPTURE_CHUJI_FLASH"): return
    if not ck(adv(0.20) and not er()["intro"][1]["visible"] and not er()["intro_done"] and not page.call("start_replay_b"),"CHUJI_TAIL_FENCE"): return
    if not ck(adv(0.25) and adv(0.05) and er()["intro_done"] and page.call("start_replay_b") and page.call("enable_clock_b",true),"CHUJI_REPLAY"): return
    deadline=Time.get_ticks_msec()+60000
    var captured: bool=false
    while er()["motion"]["phase"]=="REPLAY" and Time.get_ticks_msec()<deadline:
        await process_frame
        var r: Dictionary=er()
        if not captured and r["deaths"].has("7"):
            page.call("enable_clock_b",false)
            var d: Dictionary=r["deaths"]["7"]
            if not ck(r["motion"]["poses"]["7"]["visible"] and d["layers"].size()==3 and d["layers"][1]["frame"]=="Kapai_xiachen_01" and close_num(d["base"],1.15),"DEATH_SOURCE_BEGIN"): return
            var outer: Dictionary=r["outer"]["7"]
            if not ck(outer["lower"].size()==5 and outer["upper"].size()==5 and outer["order"][0]<outer["order"][1] and outer["order"][1]<outer["order"][2],"OUTER_LAYER_ORDER"): return
            if not ck(outer["lower_active"] and outer["upper_active"] and close_num(outer["base"][0],1.15) and close_num(outer["base"][1],1.15) and close_num(outer["base"][2],1.15) and outer["sound_loaded"] and r["death_sound_requests"]==1,"OUTER_BEGIN"): return
            if not ck(has_frame(outer["upper"],"Kapai_xiachen_baozha3_01",true) and has_frame(outer["lower"],"Kapai_xiachen_shuihua_01",true),"FRAME_ZERO"): return
            if not ck(await shot("DEATH_BEGIN"),"CAPTURE_DEATH_BEGIN"): return
            if not ck(adv(0.21) and not er()["motion"]["poses"]["7"]["visible"] and er()["deaths"]["7"]["age"]>=0.20 and er()["deaths"]["7"]["layers"][1]["frame"]!="Kapai_xiachen_01" and er()["deaths"]["7"]["layers"][1]["visible"],"DEATH_INDEPENDENT_LAYER"): return
            outer=er()["outer"]["7"]
            if not ck(outer["lower_active"] and outer["upper_active"] and has_frame(outer["lower"],"Kapai_xiachen_shuiwen",true) and has_frame(outer["upper"],"Kapai_xiachen_baozha_05",true),"OUTER_AT_FRAME6"): return
            if not ck(await shot("DEATH_SINK"),"CAPTURE_DEATH"): return
            captured=true;page.call("enable_clock_b",true)
    if not ck(captured and er()["motion"]["phase"]=="COMPLETE" and er()["motion"]["driver"]["phase"]=="PLAYBACK_COMPLETE" and er()["deaths"].size()==3,"COMPLETE_REPLAY"): return
    var final: Dictionary=page.call("view_report");var deaths: Dictionary=er()["deaths"]
    if not ck(final["round"]=="3/30" and close_num(final["rows"]["0"]["hp"],30437.0*100.0/32798.0) and not final["settlement_authorized"] and deaths["7"]["layers"][1]["frame"]=="Kapai_xiachen_37" and deaths["7"]["source_duration"]==100000,"FINAL_NO_SYNTHETIC_END"): return
    var o: Dictionary=er()["outer"]["7"]
    if not ck(not o["lower_active"] and not o["upper_active"] and o["lower_duration"]==23 and o["upper_duration"]==27 and er()["death_sound_requests"]==3 and er()["outer"].size()==3,"OUTER_END_NO_DUPLICATE"): return
    if not ck(await shot("FINAL"),"CAPTURE_FINAL"): return
    scene.call("_close_native_page");await process_frame
    if not ck(scene.get("native_page_layer")==null and not is_instance_valid(page) and scene.get("_a5_ui_account")==null,"RETURN_MAIN"): return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T7B2_WITNESS"),FileAccess.WRITE)
    if f==null: finish(2);return
    f.store_string(JSON.stringify(captures));f.close();print("93D6T7B2_PASS checks="+str(count));finish(0)
