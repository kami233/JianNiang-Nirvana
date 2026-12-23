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
        push_error("93D6T7C1E2_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0: print("93D6T7C1E2_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T7C1E2_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T7C1E2_CHECK_PASS "+tag);return true
func data(key: String) -> Variant: return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment(key)))
func nr() -> Dictionary: return page.call("cast_report_e2")
func stack_at(key: String) -> Array: return nr()["driver"]["clock"]["runtime"]["stacks"][key]["stacks"]["SSDisableAttack"]
func hp(key: String) -> int: return int(page.call("_row_b",key)["data"]["m_hp"])
func open_page(report: Dictionary,config: Dictionary,vc: Dictionary,kind: String) -> bool:
    if not scene.call("_open_t7c1e2_report_preview",report,config,vc,kind): return false
    page=scene.get("native_page_layer") as Control
    return page.call("configure_cast_e2")
func enter(f: Dictionary,ticket: int,i: int) -> bool: return page.call("status_enter_e",ticket,i,f["path"],f["node"],f["handler"])
func leave(f: Dictionary,ticket: int,i: int) -> bool: return page.call("status_leave_e",ticket,i,f["path"],f["node"],f["handler"])
func advance(ticket: int,p: float) -> bool: return page.call("status_advance_e",ticket,p)
func step() -> bool: return page.call("status_step_e")
func tick(seconds: float) -> bool: return page.call("tick_status_e",seconds)
func frame_visible(row: Dictionary) -> bool:
    for f in row["frames"]:
        if f["visible"] and not str(f["frame"]).is_empty(): return true
    return false
func shot(tag: String) -> bool:
    captures[tag]=nr()
    if not visual: return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(OS.get_environment("JN_O13_T7C1E2_SHOTS").path_join(tag+".png"))==OK
func _run() -> void:
    visual=OS.get_environment("JN_O13_T7C1E2_VISUAL")=="1"
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    var fixtures: Array=data("JN_O13_T7C1E2_CASES")
    OS.set_environment("JN_O13_T7C1E2_EXPLICIT_TEST","0")
    if not ck(not open_page(fixtures[0]["report"],config,vc,cases[0]["fight_type"]),"DEFAULT_FENCE"): return
    OS.set_environment("JN_O13_T7C1E2_EXPLICIT_TEST","1")
    for f in fixtures:
        var tag: String=f["tag"];var gear: int=int(f["gear"]);var typ: int=int(f["shield"])
        if not ck(open_page(f["report"],config,vc,cases[0]["fight_type"]) and page.call("preview_intro") and step() and step(),tag+"_ENTRY"): return
        var r: Dictionary=nr();var ticket: int=int(r["driver"]["ticket"]);var a: Dictionary=r["driver"]["clock"]["active"]
        if not ck(r["driver"]["phase"]=="ACTIVE" and int(a["route"]["variant"])==int(f["variant"]) and int(a["policy"]["shield"])==typ and a["targets"]==[7,7,8],tag+"_ROUTE"): return
        if not ck(page.call("begin_cast_e2",ticket) and not page.call("begin_cast_e2",ticket) and nr()["cast"]["type"]==typ,tag+"_CAST_BEGIN"): return
        var root_duration: float=float(nr()["cast"]["route"]["duration"])
        var cast_frame: float=80.0 if typ<3 else 60.0
        if not ck(page.call("advance_cast_e2",ticket,cast_frame/root_duration) and hp("7")==7280 and stack_at("7").is_empty() and not page.call("advance_cast_e2",ticket,0.0),tag+"_CAST_CLOCK"): return
        var visible_count: int=0
        for layer in nr()["cast"]["layers"]:
            if frame_visible(layer): visible_count+=1
        if not ck(visible_count>0 and nr()["shields"].is_empty(),tag+"_CAST_VISIBLE"): return
        if f["shot"]:
            if not ck(await shot(tag+"_CAST"),tag+"_CAST_SHOT"): return
        if not ck(page.call("advance_cast_e2",ticket,1.0) and nr()["shields"].is_empty() and stack_at("7").is_empty() and hp("7")==7280 and not page.call("preview_finish",ticket),tag+"_NO_AUTO_LEAVE"): return
        var before: Dictionary=nr()
        if not ck(not leave(f,ticket,1) and not enter(f,ticket+1,1) and not enter(f,ticket,0) and not page.call("status_enter_e",ticket,1,"WRONG",f["node"],f["handler"]) and nr()==before,tag+"_IDENTITY_FENCE"): return
        if not ck(not page.call("receiver_art_e2",ticket,1,4.0),tag+"_RECEIVER_ART_FENCE"): return
        if not ck(enter(f,ticket,1) and not enter(f,ticket,1) and stack_at("7").is_empty() and nr()["shields"].is_empty(),tag+"_ENTER_NO_STATE"): return
        if not ck(page.call("receiver_art_e2",ticket,1,4.0) and frame_visible(nr()["receiver_art"]["1"]) and stack_at("7").is_empty() and nr()["shields"].is_empty(),tag+"_RECEIVER_ART_VISIBLE"): return
        if f["shot"]:
            if not ck(await shot(tag+"_RECEIVER"),tag+"_RECEIVER_SHOT"): return
        if not ck(leave(f,ticket,1) and not nr()["receiver_art"].has("1") and not page.call("receiver_art_e2",ticket,1,5.0) and stack_at("7")==[gear] and nr()["shields"]["7"]["tag"]==200 and frame_visible(nr()["shields"]["7"]) and not page.call("preview_finish",ticket),tag+"_FIRST_LEAVE"): return
        r=nr();var old_id: int=int(r["shields"]["7"]["instance"])
        if not ck(not leave(f,ticket,1) and nr()==r and enter(f,ticket,2) and leave(f,ticket,2) and stack_at("7")==[gear,gear] and int(nr()["shields"]["7"]["instance"])!=old_id,tag+"_REPLACE_NOT_POP"): return
        if not ck(enter(f,ticket,3) and leave(f,ticket,3) and stack_at("8")==[gear] and nr()["shields"].size()==2 and hp("7")==7280 and hp("8")==7312,tag+"_INDEPENDENT_TARGETS"): return
        r=nr();var loop_dur: float=float(r["shields"]["7"]["duration"])
        if not ck(tick((loop_dur+4.0)/30.0) and is_equal_approx(float(nr()["shields"]["7"]["frame"]),4.0) and frame_visible(nr()["shields"]["7"]) and bool(nr()["shields"]["7"]["mask"])==(typ==3) and int(nr()["shields"]["7"]["clipped"])==(1 if typ==3 else 0),tag+"_LOOP_MASK"): return
        if f["shot"]:
            if not ck(await shot(tag+"_LOOP"),tag+"_LOOP_SHOT"): return
        if not ck(page.call("finish_cast_e2",ticket) and nr()["cast"].is_empty() and nr()["receiver_art"].is_empty() and not page.call("finish_cast_e2",ticket) and not leave(f,ticket,3) and not (page.call("_row_b","0") as Dictionary).has("index") and nr()["shields"].size()==2,tag+"_FINISH_ONCE"): return
        if not ck(step() and int(nr()["driver"]["ticket"])!=ticket,tag+"_NEXT_ACTION"): return
        var attack: int=int(nr()["driver"]["ticket"])
        if not ck(advance(attack,0.59) and hp("7")==7280 and nr()["shields"].size()==2,tag+"_NO_EARLY_BREAK"): return
        if not ck(advance(attack,0.6) and hp("7")==7180 and not nr()["shields"].has("7") and nr()["shields"].has("8") and nr()["breaks"].has("7") and stack_at("7")==[gear,gear] and stack_at("8")==[gear],tag+"_BREAK_WITHOUT_POP"): return
        if not ck(tick(6.0/30.0) and frame_visible(nr()["breaks"]["7"]) and advance(attack,0.6) and hp("7")==7180 and nr()["history"].size()==4,tag+"_BREAK_ONCE"): return
        if f["shot"]:
            if not ck(await shot(tag+"_BREAK"),tag+"_BREAK_SHOT"): return
        if not ck(tick(2.0) and nr()["breaks"].is_empty() and nr()["shields"].has("8") and advance(attack,1.0) and page.call("preview_finish",attack) and step() and step() and page.call("preview_tail",1.2) and nr()["driver"]["phase"]=="PLAYBACK_COMPLETE" and not nr()["settlement_authorized"],tag+"_END"): return
        if not ck(nr()["curse_visual_pending"] and not nr()["native_particle_certified"] and not nr()["native_receiver_end_certified"],tag+"_RESOURCE_FENCE"): return
        var audio: Dictionary=page.call("release_normal_c")
        if not ck(int(audio["streams"])==0 and int(audio["playing"])==0,tag+"_AUDIO_RELEASE"): return
        scene.call("_close_native_page");await process_frame
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null,tag+"_RETURN"): return
    var out: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T7C1E2_WITNESS"),FileAccess.WRITE)
    if out==null: finish(2);return
    out.store_string(JSON.stringify(captures));out.close();print("93D6T7C1E2_PASS checks="+str(count));finish(0)
