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
        push_error("93D6T7B_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0: print("93D6T7CH1_CLEAN_EXIT T7B scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T7B_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T7B_CHECK_PASS "+tag);return true
func data(key: String) -> Variant: return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment(key)))
func mr() -> Dictionary: return page.call("motion_report_b")
func shot(tag: String) -> bool:
    captures[tag]=mr()
    if not visual: return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(OS.get_environment("JN_O13_T7B_SHOTS").path_join(tag+".png"))==OK
func close_num(a: Variant,b: Variant) -> bool: return absf(float(a)-float(b))<0.001
func _run() -> void:
    visual=OS.get_environment("JN_O13_T7B_VISUAL")=="1"
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG");var m: Dictionary=data("JN_O13_T7B_MOTION")["tracks"];var docs: Dictionary=data("JN_O13_T7B_TIMELINE")["documents"]
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    OS.set_environment("JN_O13_T7B_EXPLICIT_TEST","0")
    if not ck(not scene.call("_open_t7b_report_preview",cases[0]["report"],config,vc,cases[0]["fight_type"]) and scene.get("native_page_layer")==null,"DEFAULT_FENCE"): return
    OS.set_environment("JN_O13_T7B_EXPLICIT_TEST","1")
    if not ck(scene.call("_open_t7b_report_preview",cases[0]["report"],config,vc,cases[0]["fight_type"]),"FORMAL_ENTRY"): return
    page=scene.get("native_page_layer") as Control;await process_frame
    if not ck(page.call("configure_motion_b",m,docs) and mr()["phase"]=="ENTRY_MOTION" and not page.call("start_replay_b") and not page.call("configure_motion_b",m,docs),"MOTION_GATE"): return
    var p: Dictionary=mr()["poses"]
    if not ck(p.size()==4 and not p["0"]["visible"] and close_num(p["7"]["state"]["start"],0) and close_num(p["8"]["state"]["start"],1.0/6.0) and close_num(p["9"]["state"]["start"],2.0/6.0),"PAIR_SCHEDULE"): return
    if not ck(page.call("advance_motion_b",0.0) and mr()["poses"]["0"]["visible"] and mr()["poses"]["7"]["visible"] and not mr()["poses"]["8"]["visible"],"FIRST_PAIR"): return
    p=mr()["poses"]
    if not ck(close_num(p["0"]["position"][0]-p["0"]["stand"][0],362.05) and close_num(p["0"]["position"][1]-p["0"]["stand"][1],506.15) and close_num(p["7"]["position"][1]-p["7"]["stand"][1],-558.65),"SOURCE_FIRST_KEYFRAME"): return
    if not ck(page.call("advance_motion_b",0.25) and mr()["poses"]["8"]["visible"] and not mr()["poses"]["9"]["visible"],"STAGGERED_PAIR"): return
    if not ck(await shot("ENTRY_MOTION"),"CAPTURE_ENTRY"): return
    if not ck(not page.call("advance_motion_b",-0.01) and close_num(mr()["elapsed"],0.25),"CLOCK_FENCE"): return
    if not ck(page.call("enable_clock_b",true),"ENABLE_REAL_CLOCK"): return
    var deadline: int=Time.get_ticks_msec()+15000
    while mr()["phase"]=="ENTRY_MOTION" and Time.get_ticks_msec()<deadline: await process_frame
    if not ck(mr()["phase"]=="ENTRY_READY" and mr()["driver"]["phase"]=="INTRO","ENTRY_REAL_CLOCK_END"): return
    page.call("enable_clock_b",false)
    p=mr()["poses"];var all_stand: bool=true
    for key in p: all_stand=all_stand and p[key]["visible"] and close_num(p[key]["position"][0],p[key]["stand"][0]) and close_num(p[key]["position"][1],p[key]["stand"][1])
    if not ck(all_stand,"STAND_RESTORED"): return
    if not ck(close_num(page.call("sample_b",m["TLIdle"]["tracks"]["NodeScale"],25.0),0.055) and close_num(page.call("sample_b",m["TLIdle"]["tracks"]["NodeScale"],50.0),0.0),"IDLE_SOURCE_KEYS"): return
    if not ck(await shot("IDLE"),"CAPTURE_IDLE"): return
    if not ck(page.call("start_replay_b") and not page.call("start_replay_b") and page.call("enable_clock_b",true),"EXPLICIT_REPLAY_ACK"): return
    deadline=Time.get_ticks_msec()+60000
    var hurt_seen: bool=false;var death_seen: bool=false;var hidden_seen: bool=false
    while mr()["phase"]=="REPLAY" and Time.get_ticks_msec()<deadline:
        await process_frame
        var r: Dictionary=mr();var state: Dictionary=r["poses"]["7"]["state"]
        if not hurt_seen and float(state["hurt_age"])>=0.0 and int(state["hp"])==0 and not r["driver"]["clock"]["runtime"]["dead"]["7"]:
            hurt_seen=true;page.call("enable_clock_b",false)
            if not ck(r["poses"]["7"]["visible"],"HURT_BEFORE_DEATH"): return
            # Step the actual hit-color curve to its authored peak, still before kill.
            var rgb: Array=page.call("sample_b",m["TLHitColored"]["tracks"]["NodeColor"],4.0)
            if not ck(rgb==[0.0,-255.0,-255.0] and page.call("advance_motion_b",4.0/24.0) and mr()["poses"]["7"]["tint"]==[1.0,0.0,0.0] and not mr()["driver"]["clock"]["runtime"]["dead"]["7"],"HIT_SOURCE_PEAK"): return
            if not ck(await shot("HURT"),"CAPTURE_HURT"): return
            page.call("enable_clock_b",true)
        if not death_seen and float(state["dead_age"])>=0.0:
            death_seen=true
            if not ck(r["driver"]["clock"]["runtime"]["dead"]["7"] and r["poses"]["7"]["visible"] and float(state["dead_age"])<0.06,"DEATH_DELAY_START"): return
        if not hidden_seen and state["hidden"]:
            hidden_seen=true
            if not ck(not r["poses"]["7"]["visible"] and float(state["dead_age"])>=0.06,"DEATH_HIDE"): return
    if not ck(hurt_seen and death_seen and hidden_seen and mr()["phase"]=="COMPLETE" and mr()["driver"]["phase"]=="PLAYBACK_COMPLETE","COMPLETE_REAL_CLOCK"): return
    var final: Dictionary=page.call("view_report")
    if not ck(final["round"]=="3/30" and close_num(final["rows"]["0"]["hp"],30437.0*100.0/32798.0) and not final["rows"]["7"]["visible"] and not final["rows"]["8"]["visible"] and not final["rows"]["9"]["visible"] and not final["settlement_authorized"],"FINAL_HP_NO_SETTLEMENT"): return
    if not ck(await shot("FINAL"),"CAPTURE_FINAL"): return
    scene.call("_close_native_page");await process_frame
    if not ck(scene.get("native_page_layer")==null and not is_instance_valid(page) and scene.get("_a5_ui_account")==null,"RETURN_MAIN"): return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T7B_WITNESS"),FileAccess.WRITE)
    if f==null: finish(2);return
    f.store_string(JSON.stringify(captures));f.close()
    print("93D6T7B_PASS checks="+str(count));finish(0)
