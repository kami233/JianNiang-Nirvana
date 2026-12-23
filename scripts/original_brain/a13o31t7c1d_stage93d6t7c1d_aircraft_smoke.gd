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
        push_error("93D6T7C1D_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0: print("93D6T7C1D_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T7C1D_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T7C1D_CHECK_PASS "+tag);return true
func data(key: String) -> Variant: return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment(key)))
func nr() -> Dictionary: return page.call("aircraft_report_d")
func adv(dt: float) -> bool: return page.call("advance_motion_b",dt)
func visible_frames(rows: Array) -> int:
    var n: int=0
    for row in rows:
        if row["visible"] and not str(row["frame"]).is_empty(): n+=1
    return n
func shot(tag: String) -> bool:
    captures[tag]=nr()
    if not visual: return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(OS.get_environment("JN_O13_T7C1D_SHOTS").path_join(tag+".png"))==OK
func open_page(c: Dictionary,config: Dictionary,vc: Dictionary,m: Dictionary,docs: Dictionary) -> bool:
    if not scene.call("_open_t7c1d_report_preview",c["report"],config,vc,c["fight_type"]): return false
    page=scene.get("native_page_layer") as Control
    return page.call("configure_motion_b",m,docs)
func start_battle() -> bool:
    var loops: int=0
    while nr()["motion"]["phase"]=="ENTRY_MOTION" and loops<200:
        if not adv(0.05): return false
        loops+=1
    if nr()["motion"]["phase"]!="ENTRY_READY" or not page.call("begin_chuji_b1"): return false
    for i in range(30):
        if not adv(0.05): return false
    return page.call("start_replay_b")
func hp_at(key: String) -> int:
    return int(page.call("_row_b",key)["data"]["m_hp"])
func until_frame(target: float) -> bool:
    for i in range(600):
        var r: Dictionary=nr()
        if not r["active"].is_empty() and float(r["active"]["frame"])>=target: return true
        if not adv(1.0/60.0): return false
        if i%30==0: await process_frame
    return false
# The original Lua sets m_nFaBaoIndex=nil after the last queued gear.
# Fighter.snapshot() omits index for that state; never default a missing row to 0.
func gear_queue_matches(row: Dictionary, gear: int) -> bool:
    if row.is_empty() or not row.has("data") or not row["data"] is Dictionary: return false
    var d: Dictionary=row["data"]
    if int(d.get("m_pos",-1))!=0: return false
    var queue: Variant=d.get("m_fabaos")
    if not queue is Array or queue.size()!=1: return false
    if not queue[0] is Dictionary: return false
    return int(queue[0].get("m_fabao_id",-1))==gear and int(queue[0].get("m_round",-1))==1
func gear_active(gear: int) -> bool:
    var row: Dictionary=page.call("_row_b","0")
    return gear_queue_matches(row,gear) and row.has("index") and int(row["index"])==1
func gear_finished_once(r: Dictionary,gear: int,ticket: int) -> bool:
    var row: Dictionary=page.call("_row_b","0")
    if not gear_queue_matches(row,gear) or row.has("index"): return false
    var history: Array=r["equipment_history"]
    if history.size()!=1 or int(history[0]["ticket"])!=ticket: return false
    var starts: int=0
    var ends: int=0
    for event in r["motion"]["driver"]["trace"]:
        if event["kind"]=="action_begin" and int(event.get("ticket",-1))==ticket: starts+=1
        if event["kind"]=="action_end" and int(event.get("ticket",-1))==ticket: ends+=1
    return starts==1 and ends==1
func layer_visible_b(r: Dictionary,source: String) -> int:
    var n: int=0
    for l in r["active"]["layers"]:
        if l["source"]==source and visible_frames(l["leaves"])>0: n+=1
    return n
func _run() -> void:
    visual=OS.get_environment("JN_O13_T7C1D_VISUAL")=="1"
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG");var m: Dictionary=data("JN_O13_T7B_MOTION")["tracks"];var docs: Dictionary=data("JN_O13_T7B_TIMELINE")["documents"]
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    OS.set_environment("JN_O13_T7C1D_EXPLICIT_TEST","0")
    if not ck(not open_page(cases[0],config,vc,m,docs),"DEFAULT_FENCE"): return
    OS.set_environment("JN_O13_T7C1D_EXPLICIT_TEST","1")
    var fixtures: Array=data("JN_O13_T7C1D_CASES")
    for fixture in fixtures:
        var tag: String=fixture["tag"];var c: Dictionary=cases[0].duplicate(true);c["report"]=fixture["report"]
        if not ck(open_page(c,config,vc,m,docs) and start_battle() and nr()["aircraft_ready"],tag+"_ENTRY"): return
        if not ck(await until_frame(7.0),tag+"_DEPARTURE"): return
        var r: Dictionary=nr();var act: Dictionary=r["active"];var ticket: int=int(act["ticket"])
        if not ck(r["equipment"]==fixture["source"] and int(act["variant"])==int(fixture["variant"]) and gear_active(int(fixture["gear"])) and act["targets"].size()==2 and visible_frames(act["layers"][0]["leaves"])>0,tag+"_ROUTE"): return
        if not ck(await until_frame(30.0),tag+"_BANNER_EARLY_CLOCK"): return
        r=nr();var banner: Dictionary=r["banner"];var rows: Dictionary=banner["rows"]
        if not ck(banner["visible"] and int(banner["nodes"])==94 and rows.size()==5 and float(rows["idRenwu_putong2"]["alpha"])>0.9 and float(rows["idShenguang_wuqi_zi2"]["scale"][0])>5.0 and hp_at("7")==7280 and hp_at("8")==7312,tag+"_BANNER_EARLY"): return
        if not ck(await shot(tag+"_BANNER_EARLY"),tag+"_BANNER_EARLY_SHOT"): return
        if not ck(await until_frame(32.0),tag+"_CENTER_CLOCK"): return
        r=nr()
        if not ck(r["aircraft"]["actual_center"]==r["aircraft"]["advanced_center"] and r["banner_ready"] and hp_at("7")==7280 and hp_at("8")==7312,tag+"_HALF_CENTER"): return
        if not ck(await until_frame(34.0),tag+"_BANNER_FULL_CLOCK"): return
        r=nr();banner=r["banner"];rows=banner["rows"]
        var gear_name: String=str(vc["Fabaos"][str(int(fixture["gear"]))]["name"])
        var bindings: bool=banner["visible"] and banner["name"]==gear_name and int(banner["gear"])==int(fixture["gear"]) and int(banner["ticket"])==ticket
        for id in ["idShenguang_wuqi_zi1","idShenguang_wuqi_zi2"]: bindings=bindings and rows[id]["visible"] and rows[id]["text"]==gear_name and float(rows[id]["alpha"])>0.85
        for id in ["idRenwu_putong","idRenwu_putong1","idRenwu_putong2"]: bindings=bindings and rows[id]["texture"] and rows[id]["visible"]
        if not ck(bindings and gear_active(int(fixture["gear"])),tag+"_BANNER_BINDINGS"): return
        var clip_ok: bool=banner["mask_bound"] and int(banner["clipped"])>3 and int(banner["active_sprites"])>3
        for id in ["idRenwu_putong","idRenwu_putong1","idRenwu_putong2"]: clip_ok=clip_ok and rows[id]["clipped"] and rows[id]["shader"]
        if not ck(clip_ok and not r["banner_native_certified"],tag+"_BANNER_MASK"): return
        if not ck(await shot(tag+"_BANNER_FULL"),tag+"_BANNER_FULL_SHOT"): return
        if not ck(await until_frame(40.0),tag+"_BANNER_LOOP_CLOCK"): return
        r=nr();banner=r["banner"]
        if not ck(banner["visible"] and int(banner["loops"])>0 and hp_at("7")==7280 and hp_at("8")==7312,tag+"_BANNER_LOOP"): return
        if not ck(await until_frame(54.5),tag+"_BANNER_END_CLOCK"): return
        r=nr();banner=r["banner"]
        if not ck(not banner["visible"] and int(banner["active_sprites"])==0 and gear_active(int(fixture["gear"])) and int(r["motion"]["driver"]["clock"]["active"]["cursor"])==0,tag+"_BANNER_END"): return
        if not (await until_frame(66.0)): finish(2);return
        r=nr();var portraits: Array=r["advanced_portrait"]
        if not ck(portraits.size()==2 and portraits[0]["visible"] and portraits[1]["visible"] and portraits[0]["texture"] and portraits[1]["texture"],tag+"_PORTRAIT"): return
        if not ck(await shot(tag+"_PORTRAIT"),tag+"_PORTRAIT_SHOT"): return
        if not ck(await until_frame(90.0),tag+"_CAST_CLOCK"): return
        r=nr();act=r["active"]
        if not ck(not r["advanced_portrait"][0]["visible"] and hp_at("7")==7280 and hp_at("8")==7312 and gear_active(int(fixture["gear"])) and int(r["motion"]["driver"]["clock"]["active"]["cursor"])==0 and layer_visible_b(r,fixture["cast"])==1,tag+"_NO_EARLY_HURT"): return
        if not ck(r["aircraft"]["bomb_visible"]==(int(fixture["variant"])==4),tag+"_BOMB_DELAY"): return
        if not ck(await shot(tag+"_CAST"),tag+"_CAST_SHOT"): return
        if not ck(await until_frame(110.0 if int(fixture["variant"])==3 else 132.0),tag+"_BOMB_CLOCK"): return
        r=nr()
        if not ck(layer_visible_b(r,fixture["bomb"])==1 and r["aircraft"]["bomb_actual"]==r["aircraft"]["bomb_center"] and is_zero_approx(float(r["aircraft"]["bomb_rotation"])) and hp_at("7")==7280 and hp_at("8")==7312,tag+"_SINGLE_SCREEN_BOMB"): return
        if not ck(await shot(tag+"_BOMB"),tag+"_BOMB_SHOT"): return
        var hurt_frame: float=float(fixture["duration"])*float(fixture["hurt"])
        if not (await until_frame(hurt_frame-1.0)): finish(2);return
        r=nr();act=r["active"];var receivers: Array=r["aircraft"]["receiver_rows"]
        if not ck(receivers.size()==2 and receivers[0]["active"] and receivers[1]["active"] and int(receivers[0]["pos"])==7 and int(receivers[1]["pos"])==8 and hp_at("7")==7280 and hp_at("8")==7312 and int(r["motion"]["driver"]["clock"]["active"]["cursor"])==0,tag+"_RECEIVER_WINDOW"): return
        if not ck(await until_frame(hurt_frame+1.0),tag+"_HURT_CLOCK"): return
        r=nr();act=r["active"]
        if not ck(hp_at("7")==7180 and hp_at("8")==7192 and gear_active(int(fixture["gear"])) and int(r["motion"]["driver"]["clock"]["active"]["cursor"])==1 and not r["motion"]["driver"]["clock"]["runtime"]["dead"]["7"] and not r["motion"]["driver"]["clock"]["runtime"]["dead"]["8"],tag+"_HURT_ONCE"): return
        if not ck(await shot(tag+"_RECEIVER"),tag+"_RECEIVER_SHOT"): return
        var ok: bool=true
        for i in range(300):
            if nr()["motion"]["phase"]=="COMPLETE": break
            if not adv(1.0/60.0): ok=false;break
            if i%30==0: await process_frame
        r=nr()
        if not ck(ok and r["motion"]["phase"]=="COMPLETE" and hp_at("7")==7180 and hp_at("8")==7192 and gear_finished_once(r,int(fixture["gear"]),ticket) and r["advanced_portrait"].is_empty() and r["banner"].is_empty() and not r["settlement_authorized"],tag+"_FINAL_GEAR_ONCE"): return
        page.call("sound_c",page,"Res/Sounds/Skill/jianpaoshouji.mp3")
        var before: Dictionary=page.call("audio_release_view_c",page);var after: Dictionary=page.call("release_normal_c")
        if not ck(int(before["streams"])>0 and int(after["streams"])==0 and int(after["playing"])==0,tag+"_AUDIO_RELEASE"): return
        scene.call("_close_native_page");await process_frame
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null,tag+"_RETURN"): return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T7C1D_WITNESS"),FileAccess.WRITE)
    if f==null: finish(2);return
    f.store_string(JSON.stringify(captures));f.close();print("93D6T7C1D_PASS checks="+str(count));finish(0)
