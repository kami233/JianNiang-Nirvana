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
        push_error("93D6T7D2_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0: print("93D6T7D2_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T7D2_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T7D2_CHECK_PASS "+tag);return true
func data(key: String) -> Variant: return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment(key)))
func nr() -> Dictionary: return page.call("order_report_f1")
func row_at(key: String) -> Dictionary: return page.call("_row_b",key)
func hp_at(key: String) -> int: return int(row_at(key)["data"]["m_hp"])
func open_page(report: Dictionary,config: Dictionary,vc: Dictionary,kind: String) -> bool:
    if not scene.call("_open_t7d2_report_preview",report,config,vc,kind): return false
    page=scene.get("native_page_layer") as Control
    return page.call("configure_order_f1") and page.call("configure_float_d") and page.call("configure_drop_d2")
func shot(tag: String) -> bool:
    captures[tag]=dr()
    if not visual: return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(OS.get_environment("JN_O13_T7D2_SHOTS").path_join(tag+".png"))==OK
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
func dr() -> Dictionary: return page.call("drop_report_d2")
func any_visible(row: Dictionary) -> bool:
    for leaf in row["leaves"]:
        if leaf["visible"] and not str(leaf["frame"]).is_empty(): return true
    return false
func _run() -> void:
    visual=OS.get_environment("JN_O13_T7D2_VISUAL")=="1"
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    var d: Dictionary=data("JN_O13_T7D2_CASES");var kind: String=cases[0]["fight_type"]
    OS.set_environment("JN_O13_T7D2_EXPLICIT_TEST","0")
    if not ck(not open_page(d["report"],config,vc,kind),"DEFAULT_FENCE"): return
    OS.set_environment("JN_O13_T7D2_EXPLICIT_TEST","1")
    if not ck(open_page(d["report"],config,vc,kind),"ENTRY"): return
    if not ck(dr()["ready"] and dr()["atlas_count"]==42 and not dr()["fallback_pending"] and not dr()["settlement_authorized"],"INIT"): return
    if not ck(same(dr()["items"],d["expected"]),"FORMAT_ALL"): return
    var swapped: Dictionary=page.call("format_drops_d2",d["report"]["m_drops"],2,"PVE")
    if not ck(same(swapped["m_normaldrops"],d["expected"]["m_extradrops"]) and same(swapped["m_extradrops"],d["expected"]["m_normaldrops"]) and same(swapped["m_boxes"],d["expected"]["m_boxes"]) and same(swapped["m_sociatydrops"],d["expected"]["m_sociatydrops"]),"PVE_SWAP"): return
    if not ck(page.call("drop_route_d2",0,8004,kind,false)=="" and page.call("drop_route_d2",7,8004,"GUIDE_FIGHT_1",false)=="" and page.call("drop_route_d2",7,8004,"GUIDE_FIGHT_2",false)=="","GUIDE_ALLY_FENCE"): return
    if not ck(page.call("needs_drop_fallback_d2",d["fallback"]) and page.call("drop_route_d2",7,null,kind,true)=="UNRESOLVED_RANDOM_POSITION","RANDOM_FENCE"): return
    if not ck(page.call("preview_intro") and page.call("step_order_f1") and page.call("step_order_f1") and nr()["driver"]["mode"]=="OBSERVED","BEGIN"): return
    var ticket: int=int(nr()["driver"]["ticket"]);var path: String=d["route"]["cast"]
    if not ck(page.call("root_order_f1",ticket,path,0.8,"pojia") and page.call("root_order_f1",ticket,path,0.8,"hurt") and dr()["history"].is_empty(),"HURT_NOT_DROP"): return
    if not ck(page.call("root_order_f1",ticket,path,0.99,"kill"),"KILL"): return
    var state: Dictionary=dr();print("93D6T7D2_DEATH "+JSON.stringify(state["history"]))
    if not ck(state["history"].size()==2 and state["active"].size()==2 and int(state["history"][0]["pos"])==7 and state["history"][0]["route"]=="TLDiaoluo_zhuangbei" and int(state["history"][1]["pos"])==8 and state["history"][1]["route"]=="TLDiaoluo_ziyuan","DEATH_ROUTES"): return
    var snap: Dictionary=nr()["driver"].duplicate(true)
    if not ck(page.call("tick_drop_d2",0.05) and not any_visible(dr()["active"][0]) and not any_visible(dr()["active"][1]),"WAIT_006"): return
    if not ck(page.call("tick_drop_d2",0.25) and any_visible(dr()["active"][0]) and any_visible(dr()["active"][1]),"BOTH_VISIBLE"): return
    if not (await shot("DROP_DUAL")): finish(2);return
    if not ck(page.call("tick_drop_d2",0.55) and dr()["active"].size()==1 and dr()["active"][0]["route"]=="TLDiaoluo_ziyuan","EQUIPMENT_END"): return
    if not (await shot("DROP_RESOURCE_TAIL")): finish(2);return
    if not ck(page.call("tick_drop_d2",0.3) and dr()["active"].is_empty(),"RESOURCE_END"): return
    if not ck(same(snap,nr()["driver"]) and same(dr()["items"],d["expected"]),"VISUAL_READ_ONLY"): return
    page.call("_refresh")
    if not ck(dr()["history"].size()==2 and dr()["active"].is_empty(),"NO_REPLAY"): return
    if not ck(page.call("end_root_f1",ticket,path) and page.call("finish_order_f1",ticket),"FINISH"): return
    scene.call("_close_native_page");await process_frame
    if not ck(not is_instance_valid(page),"CLOSE"): return
    var out: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T7D2_WITNESS"),FileAccess.WRITE)
    if out==null: finish(2);return
    out.store_string(JSON.stringify(captures));out.close();print("93D6T7D2_PASS checks="+str(count));finish(0)
