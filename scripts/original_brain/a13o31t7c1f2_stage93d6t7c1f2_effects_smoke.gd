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
        push_error("93D6T7C1F2_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0: print("93D6T7C1F2_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T7C1F2_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T7C1F2_CHECK_PASS "+tag);return true
func data(key: String) -> Variant: return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment(key)))
func nr() -> Dictionary: return page.call("order_report_f1")
func row_at(key: String) -> Dictionary: return page.call("_row_b",key)
func hp_at(key: String) -> int: return int(row_at(key)["data"]["m_hp"])
func open_page(report: Dictionary,config: Dictionary,vc: Dictionary,kind: String) -> bool:
    if not scene.call("_open_t7c1f2_report_preview",report,config,vc,kind): return false
    page=scene.get("native_page_layer") as Control
    return page.call("configure_order_f1") and page.call("configure_art_f2")
func shot(tag: String) -> bool:
    captures[tag]=page.call("art_report_f2")
    if not visual: return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(OS.get_environment("JN_O13_T7C1F2_SHOTS").path_join(tag+".png"))==OK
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
func visible_art_f2(tree_name: String) -> bool:
    var report: Dictionary=page.call("art_report_f2")
    for layer in report["layers"]:
        if not tree_name.is_empty() and layer["tree"]!=tree_name: continue
        for item in layer["leaves"]:
            if item["visible"] and not str(item["frame"]).is_empty(): return true
    return false
func _run() -> void:
    visual=OS.get_environment("JN_O13_T7C1F2_VISUAL")=="1"
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    var fixtures: Array=data("JN_O13_T7C1F2_CASES")
    OS.set_environment("JN_O13_T7C1F2_EXPLICIT_TEST","0")
    if not ck(not open_page(fixtures[0]["report"],config,vc,cases[0]["fight_type"]),"DEFAULT_FENCE"): return
    OS.set_environment("JN_O13_T7C1F2_EXPLICIT_TEST","1")
    for f in fixtures:
        var tag: String=f["tag"];var gear_id: int=int(f["gear"])
        if not ck(open_page(f["report"],config,vc,cases[0]["fight_type"]) and nr()["ready"] and int(nr()["atlas_count"])==5 and not nr()["motion_clock"] and page.call("preview_intro") and page.call("step_order_f1") and page.call("step_order_f1"),tag+"_ENTRY"): return
        var s: Dictionary=nr()["driver"];var ticket: int=int(s["ticket"]);var a: Dictionary=s["clock"]["active"];var path: String=f["route"]["cast"];var policy: Dictionary=f["policy"];var rec: String=f["route"]["receiver"]
        if not ck(s["phase"]=="ACTIVE" and s["mode"]==f["mode"] and a["route"]["cast"]==path and int(a["route"]["variant"])==int(f["att"]) and same(a["policy"],policy) and int(row_at("0")["index"])==1 and hp_at("7")==7280,tag+"_ROUTE"): return
        var before: Dictionary=nr()
        if not ck(not page.call("finish_order_f1",ticket) and not page.call("root_order_f1",ticket+1,path,0.99,"kill") and not page.call("root_order_f1",ticket,"WRONG",0.99,"kill") and not page.call("end_root_f1",ticket,path) and not page.call("leave_order_f1",ticket,1,rec,"ROOT","EffectStatusChanged") and same(before,nr()),tag+"_EARLY_FENCE"): return
        var art_before: Dictionary=nr()
        var init_art: Dictionary=page.call("art_report_f2")
        if not ck(init_art["ready"] and int(init_art["atlas_count"])==240 and not init_art["active"],tag+"_ART_INIT"): return
        if not ck(not page.call("begin_art_f2",ticket+1) and page.call("begin_art_f2",ticket) and not page.call("begin_art_f2",ticket) and same(art_before,nr()),tag+"_ART_BEGIN"): return
        if not ck(page.call("sample_art_f2",ticket,0.0) and not page.call("sample_art_f2",ticket,-1.0) and not page.call("sample_art_f2",ticket+1,78.0) and not visible_art_f2(""),tag+"_ART_EARLY"): return
        var layer_i: int=0
        for spec in f["art_layers"]:
            layer_i+=1
            var ok_art: bool=page.call("sample_art_f2",ticket,float(spec["sample"])) and visible_art_f2(spec["tree"]) and same(art_before,nr())
            if not ck(ok_art,tag+"_ART_SAMPLE_"+str(layer_i)): return
            if f["art_shot"] and not (await shot(tag+"_ART_"+str(layer_i))): finish(2);return
        var current_art: Dictionary=page.call("art_report_f2")
        if not ck(not page.call("sample_art_f2",ticket,0.0) and not page.call("sample_art_f2",ticket,9999.0) and same(current_art,page.call("art_report_f2")) and same(art_before,nr()),tag+"_ART_FENCE"): return
        if f["mode"]=="OBSERVED":
            if not ck(not page.call("advance_curse_f1",ticket,1.0) and same(before,nr()),tag+"_NO_AUTO_CLOCK"): return
            var ok: bool=true;var names: Array=[]
            for e in f["events"]:
                var name_s: String=e["name"];var t: float=float(e["t"])
                ok=ok and page.call("root_order_f1",ticket,path,t,name_s);names.append(name_s);before=nr()
                ok=ok and not page.call("root_order_f1",ticket,path,t,name_s) and same(before,nr())
            var seen: Array=[]
            for n in nr()["driver"]["clock"]["notices"]:
                if n["kind"]=="observed_root_event": seen.append(n["name"])
            print("93D6T7C1F2_EVENT_ORDER "+JSON.stringify({"case":tag,"expected":names,"actual":seen,"events":events_f1()}))
            if not ck(ok and same(seen,names) and hp_at("7")==7273 and int(row_at("0")["index"])==1 and same(events_f1(),f["ops"].slice(0,f["ops"].size()-1)),tag+"_DISPATCH_ONCE"): return
            var art: Array=nr()["effects"];var expected_art: int=1 if int(f["action"]["m_action_type"])==10 else 2
            ok=art.size()==expected_art
            for item in art: ok=ok and item["visible"] and item["texture_bound"] and int(item["pos"])==7 and is_equal_approx(float(item["scale"]),0.05)
            if not ck(ok,tag+"_ATLAS_BINDINGS"): return
            ok=page.call("tick_order_f1",0.05)
            for item in nr()["effects"]: ok=ok and is_equal_approx(float(item["scale"]),1.0) and is_equal_approx(float(item["alpha"]),1.0)
            if not ck(ok,tag+"_SCALE_FULL"): return
            if f["shot"] and not (await shot(tag+"_EFFECT")): finish(2);return
            if not ck(not page.call("finish_order_f1",ticket) and page.call("end_root_f1",ticket,path) and not page.call("end_root_f1",ticket,path),tag+"_ROOT_END"): return
        else:
            if not ck(page.call("advance_curse_f1",ticket,0.94) and events_f1().is_empty() and page.call("advance_curse_f1",ticket,1.0) and nr()["effects"].is_empty() and nr()["history"].size()==2 and hp_at("7")==7280,tag+"_CURSE_GAP"): return
        if not policy.is_empty():
            var kind_s: String=policy["kind"];var node_s: String=policy["node"];var handler: String=policy["handler"]
            before=nr()
            if not ck(stack_f1(kind_s).is_empty() and not page.call("finish_order_f1",ticket) and not page.call("leave_order_f1",ticket,1,rec,node_s,handler) and not page.call("enter_order_f1",ticket,1,rec,"WRONG",handler) and same(before,nr()),tag+"_LEAVE_FENCE"): return
            if not ck(page.call("enter_order_f1",ticket,1,rec,node_s,handler) and not page.call("enter_order_f1",ticket,1,rec,node_s,handler) and stack_f1(kind_s).is_empty() and page.call("leave_order_f1",ticket,1,rec,node_s,handler) and not page.call("leave_order_f1",ticket,1,rec,node_s,handler) and same(stack_f1(kind_s),[gear_id]) and not page.call("finish_order_f1",ticket),tag+"_FIRST_LEAVE"): return
            if not ck(page.call("enter_order_f1",ticket,2,rec,node_s,handler) and page.call("leave_order_f1",ticket,2,rec,node_s,handler) and same(stack_f1(kind_s),[gear_id,gear_id]),tag+"_SECOND_LEAVE"): return
        if not ck(page.call("finish_order_f1",ticket) and not page.call("finish_order_f1",ticket) and not row_at("0").has("index") and int(row_at("0")["data"]["m_fabaos"][0]["m_fabao_id"])==gear_id,tag+"_GEAR_ONCE"): return
        var after_art: Dictionary=page.call("art_report_f2")
        if not ck(not after_art["active"] and not page.call("sample_art_f2",ticket,100.0),tag+"_ART_CLEARED"): return
        var expected: Array=f["ops"] if f["mode"]=="OBSERVED" else [{"kind":"effect","pos":7,"value":"jinzhou"},{"kind":"effect","pos":7,"value":"jinzhou"},{"kind":"finish_gear","pos":0}]
        if not ck(same(events_f1(),expected),tag+"_FINAL_EVENTS"): return
        if f["mode"]=="OBSERVED":
            var ok: bool=page.call("tick_order_f1",0.525)
            for item in nr()["effects"]: ok=ok and is_equal_approx(float(item["alpha"]),0.5)
            if not ck(ok and not nr()["effects"].is_empty() and page.call("tick_order_f1",0.025) and nr()["effects"].is_empty(),tag+"_FADE_CLEAR"): return
        if not ck(page.call("step_order_f1") and page.call("step_order_f1") and page.call("preview_tail",1.2) and nr()["driver"]["phase"]=="PLAYBACK_COMPLETE" and not nr()["settlement_authorized"] and not nr()["native_order_certified"] and not nr()["native_receiver_end_certified"] and nr()["curse_visual_pending"] and nr()["persistent_buff_visual_pending"],tag+"_END_FENCE"): return
        scene.call("_close_native_page");await process_frame
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null,tag+"_RETURN"): return
    var out: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T7C1F2_WITNESS"),FileAccess.WRITE)
    if out==null: finish(2);return
    out.store_string(JSON.stringify(captures));out.close();print("93D6T7C1F2_PASS checks="+str(count));finish(0)
