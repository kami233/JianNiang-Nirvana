extends SceneTree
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
    watchdog=Timer.new();watchdog.one_shot=true;watchdog.wait_time=300.0
    root.add_child.call_deferred(watchdog);watchdog.timeout.connect(func():finish(3));watchdog.start.call_deferred();call_deferred("_run")
func finish(code: int) -> void:
    if done:return
    done=true;call_deferred("_shutdown",code)
func _shutdown(code: int) -> void:
    if is_instance_valid(watchdog):watchdog.stop();watchdog.queue_free()
    # Failure path must drain managed audio before dropping the page.
    if is_instance_valid(page) and page.get("_normal_ready_c"):
        page.call("prepare_normal_close_o1")
        OS.delay_msec(350);await process_frame
    if is_instance_valid(scene):scene.call("_close_native_page");scene.queue_free()
    for i in range(24):await process_frame
    OS.delay_msec(350);await process_frame
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7L7E2R3_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0:print("93D7L7E2R3_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        if is_instance_valid(page):
            print("93D7L7E2R3_DETAIL ",tag," ",JSON.stringify(page.call("snapshot")))
            print("93D7L7E2R3H_DISPATCH ",JSON.stringify(page.call("dispatch_report_i")))
            print("93D7L7E2R3_SHIELD ",JSON.stringify(page.call("status_report_e")))
        push_error("93D7L7E2R3_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L7E2R3_CHECK_PASS "+tag);return true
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

func _run() -> void:
    var routes: Dictionary=data("JN_O13_T8L7E2R3_ROUTES")
    var gears: Dictionary=data("JN_O13_T8L7E2R3_GEARS")
    var fixture: Dictionary=data("JN_O13_T8L7E2R3_FIXTURE")
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    var overlay: Dictionary=data("JN_O13_T8L7E1_VISUAL_OVERLAY");var card: Dictionary=data("JN_O13_T8L7E1_FIXTURE")
    var card_key: String=str(int(card["card_id"]));overlay["Cards"]={card_key:card["config"]}
    for group in ["Cards","Fabaos"]:
        for k in overlay[group]:
            config[group][k]=int(overlay[group][k]["att_type"]);vc[group][k]=overlay[group][k]
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    var art: Dictionary=data("JN_O13_T8L7E2A_DATA");var comp: Dictionary=data("JN_O13_T8L7E2B_DATA");var docs: Dictionary=data("JN_O13_T7B_TIMELINE")["documents"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("_a5_ui_account")==null and scene.call("_result_entry_available_k7"),"FORMAL_MAIN_UNBOUND"):return
    var initial_shell: Array=shell();var witness: Dictionary={}
    for key in ["7/1","7/2","7/3"]:
        var tag: String="CURSE_"+key.replace("/","_");var r: Dictionary=routes[key];var v: int=int(key.get_slice("/",1));var gear: int=int(r["gear"])
        var decoded: Dictionary=Parser.parse_report(fixture["wire"])
        if decoded.is_empty():finish(2);return
        var report: Dictionary=decoded["report"].duplicate(true)
        report["m_rounds"][0][0]["m_action_data"]["m_effects"][0]["m_fabao_id"]=gear
        var action: Dictionary=report["m_rounds"][0][1];action["m_action_type"]=7
        var effects: Array=[]
        for i in range(int(r["count"])):effects.append({"m_type":13,"m_defender_pos":6})
        action["m_action_data"]["m_effects"]=effects
        report["m_rounds"][1][0]["m_action_data"]["m_effects"][0]["m_hp_hurt"]=100
        var cfg: Dictionary=config.duplicate(true);var view: Dictionary=vc.duplicate(true)
        cfg["Fabaos"][str(gear)]=v;view["Fabaos"][str(gear)]=gears[str(v)]["config"]
        if not ck(r["synthetic_carrier"] and int(view["Fabaos"][str(gear)]["att_type"])==v,tag+"_FIXTURE"):return
        var ok: bool=scene.call("_open_t7d3_report_preview",report,cfg,view,"PVC")
        if ok:page=scene.get("native_page_layer") as Control
        if not ck(ok and is_instance_valid(page) and page.name=="UIFight" and scene.get("_fight_result_owner_k7")==page,tag+"_OPEN"):return
        ok=page.call("configure_order_f1") and page.call("configure_buff_g") and page.call("configure_float_d") and page.call("configure_normal_o1")
        if not ck(ok and same(hp_now(),fixture["initial_hp"]),tag+"_CONFIG"):return
        if not ck(page.call("start_dispatch_i",art,comp,docs) and page.is_processing(),tag+"_START"):return
        var run: Dictionary={};var root_seen: bool=false;var early: bool=false
        for i in range(3000):
            await process_frame
            run=page.call("dispatch_report_i");var ss: Dictionary=snap()
            if ss["phase"]=="ACTIVE" and int(ss["ticket"])==1:
                var act: Dictionary=ss["clock"]["active"]
                if int(act.get("cursor",0))==1:
                    root_seen=true
                    if not ss["clock"]["runtime"]["stacks"]["6"]["stacks"]["SSDisableUseFaBao"].is_empty():early=true
            if run["done"] or not str(run["fault"]).is_empty():break
        if not ck(run.get("done",false) and run.get("fault","")=="" and snap()["phase"]=="PLAYBACK_COMPLETE" and not page.is_processing(),tag+"_COMPLETE"):return
        var rt: Dictionary=snap()["clock"]["runtime"];var roots: Array=[];var leaves: Array=[];var curse_events: Array=[]
        for n in snap()["clock"]["notices"]:
            if int(n.get("ticket",0))==1:
                if n["kind"]=="root_event":roots.append(n)
                if n["kind"]=="receiver_leave":leaves.append(n)
        for ev in rt["events"]:
            if ev["kind"]=="effect" and ev["value"]=="jinzhou":curse_events.append(ev)
        if not ck(root_seen and not early and roots.size()==1 and roots[0]["name"]=="jinzhou" and is_equal_approx(float(roots[0]["t"]),0.95) and curse_events.size()==int(r["count"]),tag+"_ROOT_EVENT"):return
        var receipts: Array=page.call("curse_receipts_r3");var expected_stack: Array=[]
        for i in range(int(r["count"])):expected_stack.append(gear)
        if not ck(receipts.size()==int(r["count"]) and leaves.size()==receipts.size() and same(receipts.back()["stack"],expected_stack) and int(receipts.back()["frame"])==int(r["end"]),tag+"_CALLBACK"):return
        var stack: Array=rt["stacks"]["6"]["stacks"]["SSDisableUseFaBao"]
        if not ck(same(stack,expected_stack) and rt["stacks"]["6"]["stacks"]["SSDisableAttack"].is_empty() and same(hp_now(),{"0":95,"6":0}) and run["checkpoints"].size()==3 and int(run["checkpoints"][0]["gear_finishes"])==1 and run["checkpoints"][0]["delta"].is_empty(),tag+"_STACK_GEAR_HP"):return
        if not ck(not snap()["settlement_authorized"] and not run["default_player_admitted"] and not receipts[0]["native_receiver_end_certified"] and scene.get("_a5_ui_account")==null,tag+"_FENCE"):return
        var audio: Dictionary=page.call("prepare_normal_close_o1")
        if not ck(int(audio["playing"])==0 and int(audio["streams"])==0,tag+"_AUDIO"):return
        witness[key]={"receipts":receipts,"roots":roots,"leaves":leaves,"curse_events":curse_events,"root_seen":root_seen,"early":early,"stack":stack,"hp":hp_now(),"checkpoints":run["checkpoints"],"audio":{"playing":audio["playing"],"streams":audio["streams"]},"settlement_authorized":false}
        OS.delay_msec(350);await process_frame
        scene.call("_close_native_page");await process_frame;await process_frame
        OS.delay_msec(350);await process_frame
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null and same(shell(),initial_shell),tag+"_CLOSE"):return
    var out: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E2I_WITNESS"),FileAccess.WRITE)
    if out==null:finish(2);return
    out.store_string(JSON.stringify(witness));out.close();print("93D7L7E2R3_PASS checks="+str(checks));finish(0)
