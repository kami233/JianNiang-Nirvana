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
        push_error("93D6T7D_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0: print("93D6T7D_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T7D_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T7D_CHECK_PASS "+tag);return true
func data(key: String) -> Variant: return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment(key)))
func nr() -> Dictionary: return page.call("order_report_f1")
func row_at(key: String) -> Dictionary: return page.call("_row_b",key)
func hp_at(key: String) -> int: return int(row_at(key)["data"]["m_hp"])
func open_page(report: Dictionary,config: Dictionary,vc: Dictionary,kind: String) -> bool:
    if not scene.call("_open_t7d_report_preview",report,config,vc,kind): return false
    page=scene.get("native_page_layer") as Control
    return page.call("configure_order_f1") and page.call("configure_float_d")
func shot(tag: String) -> bool:
    captures[tag]=fr()
    if not visual: return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(OS.get_environment("JN_O13_T7D_SHOTS").path_join(tag+".png"))==OK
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
func events_f1() -> Array: return nr()["driver"]["clock"]["runtime"]["events"]
func stack_f1(kind_s: String) -> Array: return nr()["driver"]["clock"]["runtime"]["stacks"]["7"]["stacks"][kind_s]
func fr() -> Dictionary: return page.call("float_report_d")
func tick_d(dt: float) -> bool: return page.call("tick_float_d",dt)
func _run() -> void:
    visual=OS.get_environment("JN_O13_T7D_VISUAL")=="1"
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    var d: Dictionary=data("JN_O13_T7D_CASES");var kind: String=cases[0]["fight_type"]
    OS.set_environment("JN_O13_T7D_EXPLICIT_TEST","0")
    if not ck(not open_page(d["damage"],config,vc,kind),"DEFAULT_FENCE"): return
    OS.set_environment("JN_O13_T7D_EXPLICIT_TEST","1")
    if not ck(open_page(d["damage"],config,vc,kind) and fr()["ready"] and int(fr()["fonts"])==3 and fr()["pool"].is_empty(),"FONT_INIT"): return
    if not ck(same(page.call("float_spec_d","max_hp",-35,1),{"font":"purple","text":"35","base":1.0,"critical":true,"tint":false}) and same(page.call("float_spec_d","max_hp",35,0),{"font":"purple","text":"35","base":1.0,"critical":false,"tint":false}),"MAX_HP_SPEC_ONLY"): return
    if not ck(same(page.call("float_spec_d","hp",0,2),{"font":"red","text":"0","base":1.0,"critical":false,"tint":true}),"ZERO_HP_SPEC"): return
    if not ck(page.call("preview_intro") and page.call("step_order_f1"),"INTRO"): return
    var ids: Array=[]
    for i in range(2):
        var tag: String="DAMAGE_"+str(i+1)
        if not ck(page.call("step_order_f1") and nr()["driver"]["mode"]=="OBSERVED",tag+"_BEGIN"): return
        var ticket: int=int(nr()["driver"]["ticket"]);var path: String=d["route"]["cast"];var before: Dictionary=nr()["driver"]
        if not ck(not page.call("root_order_f1",ticket+1,path,0.8,"hurt") and same(before,nr()["driver"]) and fr()["history"].size()==2*i,tag+"_FENCE"): return
        if not ck(page.call("root_order_f1",ticket,path,0.8,"pojia") and page.call("root_order_f1",ticket,path,0.8,"hurt") and hp_at("7")==7280-7*(i+1) and hp_at("8")==7312-19*(i+1),tag+"_HP"): return
        var r: Dictionary=fr();var p: Array=r["pool"]
        print("93D6T7D_FLOAT "+JSON.stringify(r))
        if not ck(p.size()==2 and r["history"].size()==2*(i+1) and p[0]["text"]=="7" and p[1]["text"]=="19" and p[0]["font"]=="red" and p[1]["font"]=="red" and p[0]["visible"] and p[1]["visible"] and p[0]["bound"] and p[1]["bound"] and int(p[0]["glyphs"])==1 and int(p[1]["glyphs"])==2,tag+"_GLYPHS"): return
        if i==0: ids=[p[0]["id"],p[1]["id"]]
        if not ck(same(ids,[p[0]["id"],p[1]["id"]]) and p[0]["position"]!=p[1]["position"],tag+"_POOL"): return
        if not ck(is_equal_approx(float(p[0]["base"]),1.0) and is_equal_approx(float(p[1]["base"]),1.8 if i==0 else 1.0) and r["critical_effects"].size()==(1 if i==0 else 0),tag+"_CRITICAL"): return
        before=nr()["driver"]
        if not ck(not page.call("root_order_f1",ticket,path,0.8,"hurt") and same(before,nr()["driver"]) and fr()["history"].size()==2*(i+1),tag+"_ONCE"): return
        if not ck(tick_d(2.0/24.0) and same(before,nr()["driver"]) and is_equal_approx(float(fr()["pool"][0]["scale"]),1.69) and is_equal_approx(float(fr()["pool"][0]["alpha"]),186.0/255.0),tag+"_TRACK"): return
        if not ck(tick_d(2.0/24.0) and same(fr()["tints"]["7"]["head"],[1.0,0.0,0.0]) and same(fr()["tints"]["7"]["frame"],[1.0,0.0,0.0]) and same(fr()["tints"]["0"]["head"],[1.0,1.0,1.0]),tag+"_TINT"): return
        if i==0:
            if not (await shot("DAMAGE_CRITICAL")): finish(2);return
        if not ck(tick_d(3.0/24.0) and same(fr()["tints"]["7"]["head"],[1.0,1.0,1.0]) and same(fr()["tints"]["8"]["frame"],[1.0,1.0,1.0]),tag+"_TINT_RESTORE"): return
        if not ck(tick_d(1.0) and not fr()["pool"][0]["visible"] and not fr()["pool"][1]["visible"] and fr()["critical_effects"].is_empty() and same(before,nr()["driver"]),tag+"_HIDE"): return
        if not ck(page.call("root_order_f1",ticket,path,0.99,"kill") and page.call("end_root_f1",ticket,path) and page.call("finish_order_f1",ticket),tag+"_FINISH"): return
    scene.call("_close_native_page");await process_frame
    if not ck(not is_instance_valid(page),"DAMAGE_RETURN"): return
    if not ck(open_page(d["heal"],config,vc,kind) and page.call("configure_particle_e3") and page.call("preview_intro") and page.call("status_step_e") and page.call("status_step_e"),"HEAL_ENTRY"): return
    var ticket: int=int(nr()["driver"]["ticket"])
    if not ck(page.call("begin_inhale_e3",ticket) and page.call("advance_inhale_e3",ticket,2.0/28.0) and page.call("inhale_enter_e3",ticket,1,"Model/Fight/Skill/TLInhaleFaBaoReceiver","idEffect","EffectStatusChanged") and page.call("advance_inhale_e3",ticket,0.4) and page.call("inhale_enter_e3",ticket,2,"Model/Fight/Skill/TLInhaleFaBaoReceiver","idEffect","EffectStatusChanged") and page.call("advance_inhale_e3",ticket,0.79) and fr()["pool"].is_empty(),"HEAL_EARLY"): return
    if not ck(page.call("advance_inhale_e3",ticket,0.8) and hp_at("0")==30704 and fr()["history"].size()==1,"HEAL_EVENT"): return
    var r: Dictionary=fr();var p: Dictionary=r["pool"][0]
    if not ck(p["font"]=="green" and p["text"]=="19" and p["bound"] and int(p["glyphs"])==2 and is_equal_approx(float(p["base"]),1.8) and r["critical_effects"].size()==1 and same(r["tints"]["0"]["head"],[1.0,1.0,1.0]),"HEAL_GLYPHS"): return
    var before: Dictionary=nr()["driver"]
    if not ck(page.call("advance_inhale_e3",ticket,0.8) and same(before,nr()["driver"]) and fr()["history"].size()==1 and tick_d(2.0/24.0),"HEAL_ONCE"): return
    if not (await shot("HEAL_CRITICAL")): finish(2);return
    if not ck(page.call("advance_inhale_e3",ticket,1.0) and page.call("finish_inhale_e3",ticket) and tick_d(1.0) and not fr()["pool"][0]["visible"] and fr()["critical_effects"].is_empty(),"HEAL_FINISH"): return
    scene.call("_close_native_page");await process_frame
    if not ck(not is_instance_valid(page),"HEAL_RETURN"): return
    var out: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T7D_WITNESS"),FileAccess.WRITE)
    if out==null: finish(2);return
    out.store_string(JSON.stringify(captures));out.close();print("93D6T7D_PASS checks="+str(count));finish(0)
