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
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7L7E2O3_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    await audio_drain_o2()
    if code==0:print("93D7L7E2O3_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func audio_drain_o2() -> void:
    var until: int=Time.get_ticks_msec()+350
    while Time.get_ticks_msec()<until:
        OS.delay_msec(8)
        await process_frame
func visible_layer_o2(a: Dictionary,source: String) -> bool:
    for layer in a.get("layers",[]):
        if layer["source"]!=source:continue
        for leaf in layer["leaves"]:
            if leaf["visible"] and not str(leaf["frame"]).is_empty():return true
    return false
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        if is_instance_valid(page):
            print("93D7L7E2O3_DETAIL FAILURE ",tag," snapshot=",JSON.stringify(page.call("snapshot"))," marks=",JSON.stringify(page.call("order_report_f1")["history"]))
        push_error("93D7L7E2O3_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L7E2O3_CHECK_PASS "+tag);return true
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
func _run() -> void:
    visual=OS.get_environment("JN_O13_T8L7E1_VISUAL")=="1"
    var oracle: Dictionary=data("JN_O13_T8L7E2O3_FIXTURES")
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    var art: Dictionary=data("JN_O13_T8L7E2A_DATA");var comp: Dictionary=data("JN_O13_T8L7E2B_DATA");var docs: Dictionary=data("JN_O13_T7B_TIMELINE")["documents"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("_a5_ui_account")==null and scene.call("_result_entry_available_k7"),"FORMAL_MAIN_UNBOUND"):return
    var initial_shell: Array=shell();var witness: Dictionary={}
    for tag in oracle:
        var ex: Dictionary=oracle[tag];var tr: Dictionary=ex["ticket_routes"]
        var gears_ok: bool=true
        for t in ["1","3"]:
            var er: Dictionary=tr[t];var gear: String=str(int(er["gear"]))
            gears_ok=gears_ok and int(config["Fabaos"][gear])==int(er["variant"]) and int(vc["Fabaos"][gear]["att_type"])==int(er["variant"])
        if not ck(gears_ok,tag+"_GEAR_CONFIG"):return
        var ok: bool=scene.call("_open_t7d3_report_preview",ex["report"].duplicate(true),config.duplicate(true),vc.duplicate(true),"PVC")
        if ok:page=scene.get("native_page_layer") as Control
        if not ck(ok and is_instance_valid(page) and page.name=="UIFight" and scene.get("_fight_result_owner_k7")==page,tag+"_OPEN"):return
        ok=page.call("configure_order_f1") and page.call("configure_buff_g") and page.call("configure_float_d")
        if not ck(ok and same(hp_now(),ex["initial_hp"]) and page.call("configure_equipment_o2"),tag+"_CONFIG"):return
        var v: Dictionary=page.call("equipment_visual_report_o2")
        if not ck(v["ready_o2"] and not v["legacy_clock"] and int(v["frames"])>139 and int(v["sounds"])>6,tag+"_VISUAL_READY"):return
        if not ck(page.call("start_dispatch_i",art,comp,docs) and page.is_processing(),tag+"_START"):return
        var r: Dictionary={};var m: Dictionary={};var active_gears: Array=[];var seen: Array=[];var visual_seen: Dictionary={};var normal_seen: bool=false;var legacy_off: bool=true
        for i in range(18000):
            await process_frame
            r=page.call("dispatch_report_i");m=page.call("dispatch_report_m")
            var s: Dictionary=snapshot_now()
            if s["phase"]=="ACTIVE" and not seen.has(int(s["ticket"])):
                seen.append(int(s["ticket"]))
                var typ: int=int(s["clock"]["runtime"]["active"]["action"]["m_action_type"])
                if typ!=2:
                    var pos: int=int(s["clock"]["runtime"]["active"]["action"]["m_fighter_pos"])
                    for row in s["clock"]["runtime"]["fighter"]["fighters"]:
                        if int(row["data"]["m_pos"])==pos:
                            var index: int=int(row["index"])
                            if index>0:active_gears.append(int(row["data"]["m_fabaos"][index-1]["m_fabao_id"]))
            v=page.call("equipment_visual_report_o2");legacy_off=legacy_off and not v["legacy_clock"]
            var va: Dictionary=v["active"]
            if not va.is_empty():
                var ticket_s: String=str(int(va["ticket"]))
                if v["equipment"].is_empty():normal_seen=normal_seen or int(va["ticket"])==2
                else:
                    if not visual_seen.has(ticket_s):visual_seen[ticket_s]={"cast":false,"hit":false,"banner":false,"portrait":false,"identity":true}
                    if not tr.has(ticket_s):finish(2);return
                    var er: Dictionary=tr[ticket_s]
                    var proof: Dictionary=visual_seen[ticket_s]
                    proof["identity"]=proof["identity"] and v["equipment"]==str(er["cast"]).get_file() and int(va["variant"])==int(er["variant"]) and int(v["gear"])==int(er["gear"]) and v["weapon"]==er["weapon"]
                    proof["banner"]=proof["banner"] or v["banner_visible"]
                    proof["portrait"]=proof["portrait"] or v["portrait_visible"]
                    if not proof["cast"] and visible_layer_o2(va,er["visual_cast"]):
                        proof["cast"]=true
                        if (ticket_s=="1" or tag.begins_with("MIX_")) and not await shot(tag+"_"+ticket_s+"_CAST"):finish(2);return
                    if not proof["hit"] and visible_layer_o2(va,er["visual_hit"]):
                        proof["hit"]=true
                        if (ticket_s=="1" or tag.begins_with("MIX_")) and not await shot(tag+"_"+ticket_s+"_HIT"):finish(2);return
            if r["done"] or not str(r["fault"]).is_empty():break
        if not ck(r["done"] and r["fault"]=="" and not r["running"] and not page.is_processing() and snapshot_now()["phase"]=="PLAYBACK_COMPLETE",tag+"_COMPLETE"):return
        var expected_visual: Dictionary={"1":{"cast":true,"hit":true,"banner":true,"portrait":true,"identity":true},"3":{"cast":true,"hit":true,"banner":true,"portrait":true,"identity":true}}
        if not ck(same(visual_seen,expected_visual) and normal_seen and legacy_off and int(v["sound_requests"])>0,tag+"_VISUAL_TRACKS"):return
        var history: Array=v["equipment_history"];var release_ok: bool=history.size()==2 and v["active"].is_empty() and v["mounts"]==0 and v["overlay_clear"]
        for row in history:
            var t: String=str(int(row["ticket"]))
            if not tr.has(t):finish(2);return
            var er: Dictionary=tr[t]
            release_ok=release_ok and row["source"]==str(er["cast"]).get_file() and int(row["variant"])==int(er["variant"]) and float(row["frame"])==float(er["duration"])
        if not ck(release_ok and int(history[0]["ticket"])==1 and int(history[1]["ticket"])==3,tag+"_VISUAL_RELEASE"):return
        var expected_hp: Array=[];var got_hp: Array=[]
        for a in ex["actions"]:expected_hp.append(a["hp"])
        for cp in r["checkpoints"]:got_hp.append(cp["hp"])
        if not ck(same(got_hp,expected_hp) and same(hp_now(),ex["final_hp"]) and hp_bars_match(hp_now(),ex["initial_hp"]) and same(hp_events(),ex["hurts"]),tag+"_HP_PARITY"):return
        var ss: Dictionary=snapshot_now();var deaths: Array=[];var ends: Array=[];var begins: Array=[];var root_events: Array=[]
        for e in ss["clock"]["runtime"]["events"]:
            if e["kind"]=="death":deaths.append(int(e["pos"]))
        for e in ss["trace"]:
            if e["kind"]=="action_end":ends.append(int(e["ticket"]))
            if e["kind"]=="action_begin":begins.append([int(e["ticket"]),int(e["type"]),int(e["variant"]),e["mode"]])
        for e in ss["clock"]["notices"]:
            if e["kind"]=="root_event":root_events.append(e)
        if not ck(same(deaths,ex["deaths"]) and same(ends,[1,2,3]) and begins.size()==3 and same(begins[0],[1,int(tr["1"]["type"]),int(tr["1"]["variant"]),"CLOCK"]) and same(begins[2],[3,int(tr["3"]["type"]),int(tr["3"]["variant"]),"CLOCK"]) and int(begins[1][1])==2,tag+"_ACTION_TRACE"):return
        if not ck(same(active_gears,[int(tr["1"]["gear"]),int(tr["3"]["gear"])]) and r["checkpoints"].size()==3 and int(r["checkpoints"][0]["gear_finishes"])==1 and int(r["checkpoints"][1]["gear_finishes"])==0 and int(r["checkpoints"][2]["gear_finishes"])==1,tag+"_GEAR_CONSUMPTION"):return
        var valid: bool=m["receipts"].size()==2
        for rec in m["receipts"]:
            var t: String=str(int(rec["ticket"]))
            if not tr.has(t):finish(2);return
            var er: Dictionary=tr[t]
            valid=valid and rec["key"]==er["key"] and rec["cast"]==er["cast"] and is_equal_approx(float(rec["duration"]),float(er["duration"])) and is_equal_approx(float(rec["fps"]),float(er["fps"]))
        for ticket in [1,3]:
            var events: Array=[]
            for e in root_events:
                if int(e["ticket"])==ticket:events.append({"name":e["name"],"t":e["t"]})
            valid=valid and same(events,tr[str(ticket)]["events"])
        if not ck(valid,tag+"_ROOT_EVENTS"):return
        if not ck(not ss["settlement_authorized"] and not r["settlement_authorized"] and not m["default_player_admitted"] and not m["settlement_authorized"] and not m["native_motion_certified"] and not r["tail_live"] and not r["root_live"] and scene.get("_a5_ui_account")==null,tag+"_FENCE"):return
        witness[tag]={"dispatch":r,"damage":m,"final_hp":hp_now(),"hurts":hp_events(),"deaths":deaths,"begins":begins,"ends":ends,"gears":active_gears,"root_events":root_events}
        var release: Dictionary=page.call("prepare_equipment_close_o2")
        var clean: bool=int(release["managed"])>0
        for key in ["playing","streams","frames","sounds","banner_frames","banner_shaders"]:clean=clean and int(release[key])==0
        if not ck(clean,tag+"_AUDIO_RELEASE"):return
        witness[tag]["visual"]={"seen":visual_seen,"history":history,"normal_seen":normal_seen,"legacy_off":legacy_off,"release":release,"mounts":v["mounts"],"overlay_clear":v["overlay_clear"]}
        await audio_drain_o2()
        scene.call("_close_native_page");await process_frame;await process_frame
        await audio_drain_o2()
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null and scene.call("_result_entry_available_k7") and same(initial_shell,shell()),tag+"_CLOSE"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E2I_WITNESS"),FileAccess.WRITE)
    if f==null:finish(2);return
    f.store_string(JSON.stringify(witness));f.close()
    print("93D7L7E2O3_PASS checks="+str(checks));finish(0)
