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
    await audio_drain_o1h()
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7L7E2O1_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0:print("93D7L7E2O1_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
# Fixed-fps virtual time alone is not an audio backend drain.
func audio_drain_o1h() -> void:
    var until: int=Time.get_ticks_msec()+350
    while Time.get_ticks_msec()<until:
        OS.delay_msec(8)
        await process_frame
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        if is_instance_valid(page):
            print("93D7L7E2O1_DETAIL FAILURE ",tag," snapshot=",JSON.stringify(page.call("snapshot"))," marks=",JSON.stringify(page.call("order_report_f1")["history"]))
        push_error("93D7L7E2O1_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L7E2O1_CHECK_PASS "+tag);return true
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
func normal_leaves(layer: Dictionary) -> bool:
    for leaf in layer["leaves"]:
        if leaf["visible"] and not str(leaf["frame"]).is_empty():return true
    return false
func _run() -> void:
    visual=OS.get_environment("JN_O13_T8L7E1_VISUAL")=="1"
    var oracle: Dictionary=data("JN_O13_T8L7E2O1_ORACLE")
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    var art: Dictionary=data("JN_O13_T8L7E2A_DATA");var comp: Dictionary=data("JN_O13_T8L7E2B_DATA");var docs: Dictionary=data("JN_O13_T7B_TIMELINE")["documents"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("_a5_ui_account")==null and scene.call("_result_entry_available_k7"),"FORMAL_MAIN_UNBOUND"):return
    var initial_shell: Array=shell();var witness: Dictionary={}
    for tag in ["HIST","SYNTH"]:
        var ex: Dictionary=oracle[tag];var cfg: Dictionary=config.duplicate(true);var visuals: Dictionary=vc.duplicate(true)
        if tag=="SYNTH":
            cfg["Cards"]["151102912"]=2;visuals["Cards"]["151102912"]["att_type"]=2
        var ok: bool=scene.call("_open_t7d3_report_preview",cases[0]["report"].duplicate(true),cfg,visuals,cases[0]["fight_type"])
        if ok:page=scene.get("native_page_layer") as Control
        if not ck(ok and is_instance_valid(page) and page.name=="UIFight" and scene.get("_fight_result_owner_k7")==page,tag+"_OPEN"):return
        ok=page.call("configure_order_f1") and page.call("configure_buff_g") and page.call("configure_float_d")
        if not ck(ok and page.call("configure_normal_o1"),tag+"_CONFIG"):return
        var n: Dictionary=page.call("normal_report_o1")
        if not ck(n["ready"] and n["frames"]==139 and n["sounds"]==6 and not n["legacy_clock"],tag+"_RESOURCE_READY"):return
        if not ck(page.call("start_dispatch_i",art,comp,docs) and page.is_processing(),tag+"_START"):return
        var r: Dictionary={};var casts: Dictionary={};var receivers: Dictionary={};var motion_seen: bool=false;var legacy_off: bool=true
        for i in range(18000):
            await process_frame
            r=page.call("dispatch_report_i");n=page.call("normal_report_o1");legacy_off=legacy_off and not n["legacy_clock"]
            var a: Dictionary=n["active"]
            if not a.is_empty():
                var v: String=str(int(a["variant"]))
                var pose: Dictionary=n["poses"][a["caster"]]
                if not same(pose["position"],pose["stand"]):motion_seen=true
                if not casts.has(v) and normal_leaves(a["layers"][0]) and float(a["frame"])>=float(a["layers"][0]["start"])+3.0:
                    casts[v]=true
                    if (tag=="HIST" and v in ["1","3","4"]) or (tag=="SYNTH" and v=="2"):
                        if not await shot("CAST_"+v):finish(2);return
                for layer in a["layers"]:
                    if str(layer["source"]).ends_with("shouji") or str(layer["source"]).ends_with("beiji"):
                        if not receivers.has(v) and normal_leaves(layer) and float(a["frame"])>=float(layer["start"])+2.0:
                            receivers[v]=true
                            if (tag=="HIST" and v in ["1","3","4"]) or (tag=="SYNTH" and v=="2"):
                                if not await shot("RECEIVER_"+v):finish(2);return
            if r["done"] or not str(r["fault"]).is_empty():break
        if not ck(r["done"] and r["fault"]=="" and not r["running"] and not page.is_processing() and snapshot_now()["phase"]=="PLAYBACK_COMPLETE",tag+"_COMPLETE"):return
        var expected_variants: Array=["1","3","4"] if tag=="HIST" else ["1","2","3"]
        var expected_visible: Dictionary={}
        for v in expected_variants:expected_visible[v]=true
        if not ck(same(casts,expected_visible) and same(receivers,expected_visible) and motion_seen and int(n["sound_requests"])>0,tag+"_VISUAL_TRACKS"):return
        if not ck(same(n["history"],ex["history"]) and n["active"].is_empty() and n["mounts"]==0,tag+"_ATTACH_RELEASE"):return
        var ss: Dictionary=snapshot_now();var rt: Dictionary=ss["clock"]["runtime"]
        if not ck(same(rt["events"],ex["events"]) and same(ss["clock"]["notices"],ex["notices"]) and same(hp_now(),ex["final_hp"]),tag+"_EVENT_PARITY"):return
        var stable: bool=true
        for key in n["poses"]:
            var pose: Dictionary=n["poses"][key]
            stable=stable and same(pose["position"],pose["stand"]) and bool(pose["visible"])!=bool(ex["dead"][key])
        if not ck(stable and same(rt["dead"],ex["dead"]),tag+"_POSE_DEATH_FENCE"):return
        if not ck(legacy_off and n["enabled"] and not ss["settlement_authorized"] and not r["settlement_authorized"] and not n["default_player_admitted"] and not r["root_live"] and not r["tail_live"] and scene.get("_a5_ui_account")==null,tag+"_FENCE"):return
        witness[tag]={"history":n["history"],"events":rt["events"],"notices":ss["clock"]["notices"],"final_hp":hp_now(),"dead":rt["dead"],"casts":casts,"receivers":receivers,"motion":motion_seen,"released":true,"legacy_clock":false,"default_player_admitted":false,"settlement_authorized":false}
        var release: Dictionary=page.call("prepare_normal_close_o1")
        print("93D7L7E2O1H_AUDIO_DRAIN ",tag," ",JSON.stringify(release))
        if int(release["managed"])<=0 or int(release["playing"])!=0 or int(release["streams"])!=0 or int(release["frames"])!=0 or int(release["sounds"])!=0:
            push_error("93D7L7E2O1_CHECK_FAIL AUDIO_OWNER_RELEASE "+tag);finish(2);return
        await audio_drain_o1h()
        scene.call("_close_native_page");await process_frame;await process_frame
        await audio_drain_o1h()
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null and scene.call("_result_entry_available_k7") and same(initial_shell,shell()),tag+"_CLOSE"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E2I_WITNESS"),FileAccess.WRITE)
    if f==null:finish(2);return
    f.store_string(JSON.stringify(witness));f.close();print("93D7L7E2O1_PASS checks="+str(checks));finish(0)
