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
        push_error("93D6T7D1_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0: print("93D6T7D1_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T7D1_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T7D1_CHECK_PASS "+tag);return true
func data(key: String) -> Variant: return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment(key)))
func nr() -> Dictionary: return page.call("order_report_f1")
func row_at(key: String) -> Dictionary: return page.call("_row_b",key)
func hp_at(key: String) -> int: return int(row_at(key)["data"]["m_hp"])
func open_page(report: Dictionary,config: Dictionary,vc: Dictionary,kind: String) -> bool:
    if not scene.call("_open_t7d1_report_preview",report,config,vc,kind): return false
    page=scene.get("native_page_layer") as Control
    return page.call("configure_order_f1") and page.call("configure_float_d")
func shot(tag: String) -> bool:
    captures[tag]=dr()
    if not visual: return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(OS.get_environment("JN_O13_T7D1_SHOTS").path_join(tag+".png"))==OK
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
func dr() -> Dictionary: return page.call("damage_report_d1")
func _run() -> void:
    visual=OS.get_environment("JN_O13_T7D1_VISUAL")=="1"
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    var d: Dictionary=data("JN_O13_T7D1_CASES");var kind: String=cases[0]["fight_type"]
    OS.set_environment("JN_O13_T7D1_EXPLICIT_TEST","0")
    if not ck(not open_page(d["low"],config,vc,kind),"DEFAULT_FENCE"): return
    OS.set_environment("JN_O13_T7D1_EXPLICIT_TEST","1")
    if not ck(not open_page(d["missing"],config,vc,kind),"MISSING_FENCE"): return
    if not ck(not open_page(d["invalid"],config,vc,kind),"STATE_FENCE"): return
    for c in d["groups"]:
        var tag: String=c["tag"];var report: Dictionary=c["report"]
        if not ck(open_page(report,config,vc,kind) and dr()["missing"].is_empty() and not dr()["settlement_authorized"],tag+"_ENTRY"): return
        var rows: Dictionary=dr()["rows"]
        for r in report["m_fighters"]:
            var key: String=str(int(r["m_pos"]));var state: int=int(r["m_poState"]);var icon: String=str(vc["Cards"][str(int(r["m_card_id"]))]["c_icon"]);var path: String="Res/Cards/fight/"+icon+"_"+str(state-1)+".png"
            var row: Dictionary=rows[key]
            print("93D6T7D1_BIND "+JSON.stringify(row))
            if not ck(row["state"]==state and row["portrait"]==path and row["loaded"]=="res://legacy_res/"+path.trim_prefix("Res/") and float(row["size"][0])>0 and float(row["size"][1])>0 and int(row["hp"])==int(r["m_hp"]) and row["visible"],tag+"_BIND_"+key): return
        if not (await shot(tag)): finish(2);return
        if not ck(page.call("preview_intro") and page.call("step_order_f1"),tag+"_INTRO"): return
        if not ck(page.call("step_order_f1") and nr()["driver"]["mode"]=="OBSERVED",tag+"_BEGIN"): return
        var ticket: int=int(nr()["driver"]["ticket"]);var path: String=d["route"]["cast"]
        if not ck(page.call("root_order_f1",ticket,path,0.8,"pojia") and page.call("root_order_f1",ticket,path,0.8,"hurt") and hp_at("7")==7273 and hp_at("8")==7293,tag+"_HURT"): return
        var after: Dictionary=dr()["rows"];var stable: bool=true
        for key in rows: stable=stable and rows[key]["state"]==after[key]["state"] and rows[key]["loaded"]==after[key]["loaded"]
        if not ck(stable and fr()["history"].size()==2 and tick_d(1.0),tag+"_PORTRAIT_STABLE"): return
        if not ck(page.call("root_order_f1",ticket,path,0.99,"kill") and page.call("end_root_f1",ticket,path) and page.call("finish_order_f1",ticket),tag+"_FINISH"): return
        scene.call("_close_native_page");await process_frame
        if not ck(not is_instance_valid(page),tag+"_CLOSE"): return
    if not ck(open_page(d["low"],config,vc,kind),"LOW_ENTRY"): return
    var row: Dictionary=dr()["rows"]["0"]
    if not ck(row["hp"]==1 and row["state"]==1 and row["portrait"]=="Res/Cards/fight/151102002_0.png" and row["loaded"]=="res://legacy_res/Cards/fight/151102002_0.png","LOW_HP_NOT_DAMAGE_STATE"): return
    if not (await shot("NORMAL_LOW_HP")): finish(2);return
    scene.call("_close_native_page");await process_frame
    if not ck(not is_instance_valid(page),"LOW_CLOSE"): return
    var out: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T7D1_WITNESS"),FileAccess.WRITE)
    if out==null: finish(2);return
    out.store_string(JSON.stringify(captures));out.close();print("93D6T7D1_PASS checks="+str(count));finish(0)
