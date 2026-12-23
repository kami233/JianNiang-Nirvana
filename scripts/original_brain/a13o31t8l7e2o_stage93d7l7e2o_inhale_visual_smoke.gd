extends SceneTree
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
    if is_instance_valid(scene):scene.call("_close_native_page");scene.queue_free()
    for i in range(24):await process_frame
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7L7E2O_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0:print("93D7L7E2O_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        if is_instance_valid(page):
            print("93D7L7E2O_DETAIL FAILURE ",tag," snapshot=",JSON.stringify(page.call("snapshot"))," marks=",JSON.stringify(page.call("order_report_f1")["history"]))
        push_error("93D7L7E2O_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L7E2O_CHECK_PASS "+tag);return true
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
func shot(name_s: String) -> bool:
    if not visual:return true
    await process_frame;await RenderingServer.frame_post_draw
    var im: Image=root.get_texture().get_image()
    return im!=null and not im.is_empty() and im.save_png(OS.get_environment("JN_O13_T8L7E1_SHOTS").path_join(name_s+".png"))==OK
# Only the existing renderer's clock may mutate the detached fighter state.
# No manual clock progression or battle event writes.
func hp_now() -> Dictionary:
    var hp: Dictionary={}
    for row in page.call("_runtime")["fighter"]["fighters"]:
        hp[str(int(row["data"]["m_pos"]))]=int(row["data"]["m_hp"])
    return hp
func hp_bars_match(hp: Dictionary,initial: Dictionary) -> bool:
    var rows: Dictionary=page.call("view_report")["rows"]
    if rows.size()!=hp.size():return false
    for k in hp:
        if not rows.has(k) or absf(float(rows[k]["hp"])-float(hp[k])*100.0/float(initial[k]))>0.001:return false
    return true
func hp_events() -> Array:
    var out: Array=[]
    for e in page.call("float_report_d")["history"]:
        out.append({"pos":int(e["pos"]),"value":int(e["value"]),"critical":e["critical"],"kind":e["kind"],"font":e["font"]})
    return out
func snapshot_now() -> Dictionary:return page.call("snapshot")
func ordered_marks(start: int) -> Array:
    var rows: Array=[]
    for e in page.call("order_report_f1")["history"].slice(start):
        if e["kind"]=="effect" and e["value"] in ["pojia","dingshen"]:
            var row: Dictionary={"pos":int(e["pos"]),"kind":e["value"]}
            if not rows.has(row):rows.append(row)
    return rows
func visible_art(tree: String) -> bool:
    for l in page.call("art_report_f2")["layers"]:
        if l["tree"]!=tree:continue
        for leaf in l["leaves"]:
            if leaf["visible"] and not str(leaf["frame"]).is_empty():return true
    return false
func queue_now() -> Dictionary:
    var out: Dictionary={}
    for row in page.call("_runtime")["fighter"]["fighters"]:
        out[str(int(row["data"]["m_pos"]))]=int(row.get("index",0))
    return out
func _run() -> void:
    visual=OS.get_environment("JN_O13_T8L7E1_VISUAL")=="1"
    var oracle: Dictionary=data("JN_O13_T8L7E2N_FIXTURES")
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    var art: Dictionary=data("JN_O13_T8L7E2A_DATA");var comp: Dictionary=data("JN_O13_T8L7E2B_DATA");var docs: Dictionary=data("JN_O13_T7B_TIMELINE")["documents"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("_a5_ui_account")==null and scene.call("_result_entry_available_k7"),"FORMAL_MAIN_UNBOUND"):return
    var initial_shell: Array=shell();var witness: Dictionary={}
    for tag in oracle:
        var ex: Dictionary=oracle[tag]
        var valid: bool=true
        for key in ex["gear"]:
            var gid: String=str(int(ex["gear"][key]))
            valid=valid and config["Fabaos"].has(gid) and vc["Fabaos"].has(gid)
        if not ck(valid,tag+"_GEAR_CONFIG"):return
        var ok: bool=scene.call("_open_t7d3_report_preview",ex["report"].duplicate(true),config.duplicate(true),vc.duplicate(true),"PVC")
        if ok:page=scene.get("native_page_layer") as Control
        if not ck(ok and is_instance_valid(page) and page.name=="UIFight" and scene.get("_fight_result_owner_k7")==page,tag+"_OPEN"):return
        ok=page.call("configure_order_f1") and page.call("configure_buff_g") and page.call("configure_float_d")
        if not ck(ok and same(hp_now(),ex["initial_hp"]) and same(queue_now(),ex["initial_queue"]),tag+"_CONFIG"):return
        if not ck(page.call("configure_particle_e3"),tag+"_PARTICLE_READY"):return
        if not ck(page.call("start_dispatch_i",art,comp,docs) and page.is_processing(),tag+"_START"):return
        var r: Dictionary={};var n: Dictionary={};var before_seen: bool=false;var recruit_seen: bool=false;var early_ok: bool=true;var recruit_ok: bool=true
        var saw_particles: bool=false;var saw_motion: bool=false;var saw_two: bool=false
        var event_prefix: Array=ex["events"].slice(0,ex["events"].size()-1)
        var recruit_queue: Dictionary=ex["final_queue"].duplicate(true);recruit_queue["0"]=1
        for i in range(18000):
            await process_frame
            r=page.call("dispatch_report_i");n=page.call("dispatch_report_n")
            var o: Dictionary=page.call("dispatch_report_o");var particle: Dictionary=o["particle"]
            var g: Dictionary=particle["gear"]
            if not g.is_empty() and g["active"] and not same(g["position"],g["base_position"]) and not same(g["scale"],g["base_scale"]):saw_motion=true
            if particle["emitters"].size()==2:saw_two=true
            var visible_count: int=0
            for emitter in particle["emitters"].values():visible_count+=int(emitter["visible"])
            if visible_count>0 and not saw_particles:
                saw_particles=true
                if not await shot(tag):finish(2);return
            var s: Dictionary=snapshot_now()
            if s["phase"]=="ACTIVE" and s["mode"]=="CLOCK":
                var a: Dictionary=s["clock"]["active"]
                var progress: float=float(a["progress"])
                if progress<0.8:
                    before_seen=true;early_ok=early_ok and same(queue_now(),ex["initial_queue"]) and same(hp_now(),ex["initial_hp"]) and s["clock"]["runtime"]["events"].is_empty()
                elif progress<1.0:
                    recruit_seen=true;recruit_ok=recruit_ok and same(queue_now(),recruit_queue) and same(hp_now(),ex["final_hp"]) and same(s["clock"]["runtime"]["events"],event_prefix)
            if r["done"] or not str(r["fault"]).is_empty():break
        if not ck(r["done"] and r["fault"]=="" and not r["running"] and not page.is_processing() and snapshot_now()["phase"]=="PLAYBACK_COMPLETE",tag+"_COMPLETE"):return
        if not ck(before_seen and early_ok,tag+"_NO_EARLY_RECRUIT"):return
        if not ck(recruit_seen and recruit_ok,tag+"_RECRUIT_BEFORE_FINISH"):return
        if not ck(saw_particles and saw_two and saw_motion,tag+"_PARTICLE_MOTION"):return
        var final_particle: Dictionary=page.call("dispatch_report_o")["particle"]
        var final_gear: Dictionary=final_particle["gear"]
        if not ck(final_particle["emitters"].is_empty() and same(final_particle["entered"],[1,2]) and not final_gear["active"] and same(final_gear["position"],final_gear["base_position"]) and same(final_gear["scale"],final_gear["base_scale"]) and not page.has_node("InhaleReceiver1") and not page.has_node("InhaleReceiver2"),tag+"_PARTICLE_RELEASE"):return
        var ss: Dictionary=snapshot_now();var events: Array=ss["clock"]["runtime"]["events"];var root_events: Array=[];var begins: Array=[];var ends: Array=[]
        for e in ss["clock"]["notices"]:
            if e["kind"]=="root_event":root_events.append({"ticket":e["ticket"],"name":e["name"],"t":e["t"]})
        for e in ss["trace"]:
            if e["kind"]=="action_end":ends.append(int(e["ticket"]))
            if e["kind"]=="action_begin":begins.append([int(e["ticket"]),int(e["type"]),int(e["variant"]),e["mode"]])
        if not ck(same(events,ex["events"]) and same(queue_now(),ex["final_queue"]),tag+"_QUEUE_EVENTS"):return
        if not ck(same(hp_now(),ex["final_hp"]) and absf(float(page.call("view_report")["rows"]["0"]["hp"])-94.0)<0.001 and same(hp_events(),[{"pos":0,"value":19,"critical":true,"kind":"hp","font":"green"}]),tag+"_HEAL"):return
        if not ck(same(begins,[[1,5,1,"CLOCK"]]) and same(ends,[1]) and same(root_events,[{"ticket":1,"name":"recruit","t":0.8}]) and same(n["receipts"],[{"ticket":1,"key":"5/1","cast":"Model/Fight/Skill/TLInhaleFaBao","duration":28,"fps":24}]),tag+"_ROOT_EVENTS"):return
        if not ck(r["checkpoints"].size()==1 and same(r["checkpoints"][0]["hp"],ex["final_hp"]) and int(r["checkpoints"][0]["gear_finishes"])==ex["success"].size()+1 and r["checkpoints"][0]["death"].is_empty(),tag+"_CHECKPOINT"):return
        if not ck(not ss["settlement_authorized"] and not r["settlement_authorized"] and not n["default_player_admitted"] and not n["settlement_authorized"] and not n["native_particle_certified"] and not r["root_live"] and not r["tail_live"] and scene.get("_a5_ui_account")==null,tag+"_FENCE"):return
        witness[tag]={"events":events,"final_hp":hp_now(),"final_queue":queue_now(),"root_events":root_events,"begins":begins,"ends":ends,"dispatch":r,"inhale":n,"before_seen":before_seen,"early_ok":early_ok,"recruit_seen":recruit_seen,"recruit_ok":recruit_ok,"floats":hp_events()}
        witness[tag]["visual_o"]={"motion":saw_motion,"two_emitters":saw_two,"particles":saw_particles,"released":true,"native_particle_certified":false}
        scene.call("_close_native_page");await process_frame;await process_frame
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null and scene.call("_result_entry_available_k7") and same(initial_shell,shell()),tag+"_CLOSE"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E2I_WITNESS"),FileAccess.WRITE)
    if f==null:finish(2);return
    f.store_string(JSON.stringify(witness));f.close()
    print("93D7L7E2O_PASS checks="+str(checks));finish(0)
