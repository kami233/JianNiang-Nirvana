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
        push_error("93D6T7C1E3_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0: print("93D6T7C1E3_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T7C1E3_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T7C1E3_CHECK_PASS "+tag);return true
func data(key: String) -> Variant: return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment(key)))
func nr() -> Dictionary: return page.call("particle_report_e3")
func row_at(key: String) -> Dictionary: return page.call("_row_b",key)
func hp_at(key: String) -> int: return int(row_at(key)["data"]["m_hp"])
func open_page(report: Dictionary,config: Dictionary,vc: Dictionary,kind: String) -> bool:
    if not scene.call("_open_t7c1e3_report_preview",report,config,vc,kind): return false
    page=scene.get("native_page_layer") as Control
    return page.call("configure_particle_e3")
func advance(ticket: int,p: float) -> bool: return page.call("advance_inhale_e3",ticket,p)
func enter(ticket: int,i: int) -> bool: return page.call("inhale_enter_e3",ticket,i,"Model/Fight/Skill/TLInhaleFaBaoReceiver","idEffect","EffectStatusChanged")
func shot(tag: String) -> bool:
    captures[tag]=nr()
    if not visual: return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(OS.get_environment("JN_O13_T7C1E3_SHOTS").path_join(tag+".png"))==OK
func same(a: Variant,b: Variant) -> bool:
    if a is Dictionary and b is Dictionary:
        if a.size()!=b.size(): return false
        for k in a:
            if not b.has(k) or not same(a[k],b[k]): return false
        return true
    if a is Array and b is Array:
        if a.size()!=b.size(): return false
        for i in range(a.size()):
            if not same(a[i],b[i]): return false
        return true
    if (a is int or a is float) and (b is int or b is float): return float(a)==float(b)
    return typeof(a)==typeof(b) and a==b
func near_pair(a: Array,b: Array) -> bool:
    return Vector2(float(a[0]),float(a[1])).distance_to(Vector2(float(b[0]),float(b[1])))<0.001
func _run() -> void:
    visual=OS.get_environment("JN_O13_T7C1E3_VISUAL")=="1"
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    var fixtures: Array=data("JN_O13_T7C1E3_CASES")
    OS.set_environment("JN_O13_T7C1E3_EXPLICIT_TEST","0")
    var compare_ok: bool=same([{"kind":"hp","value":19.0}],[{"kind":"hp","value":19}]) and not same([{"value":19.01}],[{"value":19}]) and not same([{"value":"19"}],[{"value":19}]) and not same([{"pos":7},{"pos":8}],[{"pos":8},{"pos":7}]) and not same([{"value":19,"extra":true}],[{"value":19}])
    if not ck(not open_page(fixtures[0]["report"],config,vc,cases[0]["fight_type"]) and compare_ok,"DEFAULT_FENCE"): return
    OS.set_environment("JN_O13_T7C1E3_EXPLICIT_TEST","1")
    for f in fixtures:
        var tag: String=f["tag"];var success: String=str(int(f["success"]));var failure: String=str(int(f["failure"]));var gear_id: int=int(f["gear"])
        if not ck(open_page(f["report"],config,vc,cases[0]["fight_type"]) and page.call("preview_intro") and page.call("status_step_e") and page.call("status_step_e"),tag+"_ENTRY"): return
        var r: Dictionary=nr();var ticket: int=int(r["driver"]["ticket"]);var a: Dictionary=r["driver"]["clock"]["active"]
        if not ck(r["driver"]["phase"]=="ACTIVE" and r["driver"]["mode"]=="CLOCK" and a["route"]["cast"]=="Model/Fight/Skill/TLInhaleFaBao" and a["targets"]==[7,8],tag+"_ROUTE"): return
        if not ck(page.call("begin_inhale_e3",ticket) and not page.call("begin_inhale_e3",ticket) and not enter(ticket,1) and not page.call("finish_inhale_e3",ticket),tag+"_BEGIN_FENCE"): return
        var base: Dictionary=nr()["gear"]
        if not ck(advance(ticket,2.0/28.0) and near_pair(nr()["gear"]["position"],[base["base_position"][0]-79.0,base["base_position"][1]+25.0]) and near_pair(nr()["gear"]["scale"],[base["base_scale"][0]+2.2,base["base_scale"][1]+2.2]) and nr()["emitters"].is_empty(),tag+"_SOURCE_GEAR_TRACK"): return
        var before: Dictionary=nr()
        if not ck(not enter(ticket+1,1) and not enter(ticket,0) and not enter(ticket,3) and not page.call("inhale_enter_e3",ticket,1,"WRONG","idEffect","EffectStatusChanged") and nr()==before,tag+"_IDENTITY_FENCE"): return
        if not ck(enter(ticket,1) and not enter(ticket,1) and nr()["entered"]==[1] and nr()["emitters"]["1"]["allocated"]==220 and nr()["emitters"]["1"]["visible"]==0,tag+"_FIRST_ENTER"): return
        if not ck(advance(ticket,0.4) and int(nr()["emitters"]["1"]["visible"])>0 and hp_at("0")==30685 and int(row_at(success)["index"])==1 and int(row_at(failure)["index"])==1,tag+"_PARTICLES_NO_EARLY_RECRUIT"): return
        if not ck(await shot(tag+"_PARTICLE"),tag+"_PARTICLE_SHOT"): return
        if not ck(enter(ticket,2) and nr()["entered"]==[1,2] and nr()["emitters"].size()==2 and nr()["emitters"]["1"]["target"]!=nr()["emitters"]["2"]["target"],tag+"_INDEPENDENT_ENTER"): return
        for key in ["1","2"]:
            var em: Dictionary=nr()["emitters"][key];var c:=Vector2(float(em["caster"][0]),float(em["caster"][1]));var t:=Vector2(float(em["target"][0]),float(em["target"][1]))
            if not ck(is_equal_approx(float(em["radius"]),c.distance_to(t)) and is_equal_approx(float(em["angle"]),Vector2(c.x-t.x,t.y-c.y).angle()),tag+"_GEOMETRY_"+key): return
        if not ck(advance(ticket,0.79) and hp_at("0")==30685 and int(row_at(success)["index"])==1 and int(row_at(failure)["index"])==1 and nr()["driver"]["clock"]["runtime"]["events"].is_empty() and not page.call("tick_particle_e3",1.0),tag+"_NO_EARLY_RECRUIT"): return
        if not ck(await shot(tag+"_DUAL"),tag+"_DUAL_SHOT"): return
        if not ck(advance(ticket,0.8) and hp_at("0")==30704 and not row_at(success).has("index") and int(row_at(failure)["index"])==1 and int(row_at("0")["index"])==1,tag+"_RECRUIT_ONCE"): return
        var events: Array=nr()["driver"]["clock"]["runtime"]["events"]
        var expected: Array=[]
        for pos in [7,8]:
            if str(pos)==success: expected.append({"kind":"finish_gear","pos":pos});expected.append({"kind":"effect","pos":pos,"value":"shoubaochengong"})
            else: expected.append({"kind":"effect","pos":pos,"value":"shoubaoshibai"})
        expected.append({"kind":"hp","pos":0,"value":19,"critical":1})
        # T6C comparator: preserve keys, order, count and exact numeric value;
        # only normalize int/float representation of the same number.
        var event_match: bool=same(events,expected)
        print("93D6T7C1E3H_EVENT_COMPARE "+JSON.stringify({"case":tag,"match":event_match,"raw_equal":events==expected,"actual":events,"expected":expected,"actual_hp_value_type":typeof(events.back().get("value")) if not events.is_empty() else -1,"expected_hp_value_type":typeof(expected.back().get("value"))}))
        var repeated_ok: bool=false
        var backward_rejected: bool=false
        if event_match:
            repeated_ok=advance(ticket,0.8)
            if repeated_ok: backward_rejected=not advance(ticket,0.7)
        var after_events: Array=nr()["driver"]["clock"]["runtime"]["events"]
        var unchanged: bool=same(after_events,events)
        print("93D6T7C1E3H_REPLAY_FENCE "+JSON.stringify({"case":tag,"repeat_accepted":repeated_ok,"backward_rejected":backward_rejected,"events_unchanged":unchanged,"hp":hp_at("0"),"after":after_events}))
        if not ck(event_match and repeated_ok and backward_rejected and unchanged and hp_at("0")==30704,tag+"_SUCCESS_FAILURE_EVENTS"): return
        if not ck(advance(ticket,1.0) and near_pair(nr()["gear"]["position"],base["base_position"]) and near_pair(nr()["gear"]["scale"],base["base_scale"]) and nr()["emitters"].has("2") and not nr()["emitters"].has("1"),tag+"_RESTORE_AND_TAIL"): return
        if not ck(page.call("finish_inhale_e3",ticket) and not page.call("finish_inhale_e3",ticket) and not row_at("0").has("index") and not row_at(success).has("index") and int(row_at(failure)["index"])==1 and int(row_at("0")["data"]["m_fabaos"][0]["m_fabao_id"])==gear_id and same(nr()["driver"]["clock"]["runtime"]["events"],expected+[{"kind":"finish_gear","pos":0}]),tag+"_FINAL_GEAR_ONCE"): return
        if not ck(page.call("tick_particle_e3",0.5) and nr()["emitters"].is_empty() and not enter(ticket,2),tag+"_AUTO_REMOVE_PREVIEW"): return
        if not ck(page.call("status_step_e") and page.call("status_step_e") and page.call("preview_tail",1.2) and nr()["driver"]["phase"]=="PLAYBACK_COMPLETE" and not nr()["settlement_authorized"] and not nr()["native_particle_certified"] and nr()["curse_visual_pending"],tag+"_END_FENCE"): return
        var audio: Dictionary=page.call("release_normal_c")
        if not ck(int(audio["streams"])==0 and int(audio["playing"])==0,tag+"_AUDIO_RELEASE"): return
        scene.call("_close_native_page");await process_frame
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null,tag+"_RETURN"): return
    var out: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T7C1E3_WITNESS"),FileAccess.WRITE)
    if out==null: finish(2);return
    out.store_string(JSON.stringify(captures));out.close();print("93D6T7C1E3_PASS checks="+str(count));finish(0)
