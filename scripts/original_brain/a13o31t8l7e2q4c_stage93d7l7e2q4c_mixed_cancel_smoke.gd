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
    if is_instance_valid(page) and page.get("_equipment_visual_o2"):
        page.call("prepare_equipment_close_o2")
        OS.delay_msec(350);await process_frame
    if is_instance_valid(scene):scene.call("_close_native_page");scene.queue_free()
    for i in range(24):await process_frame
    OS.delay_msec(350);await process_frame
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7L7E2Q4C_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0:print("93D7L7E2Q4C_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        if is_instance_valid(page):
            print("93D7L7E2Q4C_DETAIL ",tag," ",JSON.stringify(page.call("snapshot")))
            print("93D7L7E2Q4CH_DISPATCH ",JSON.stringify(page.call("dispatch_report_i")))
            print("93D7L7E2Q4CH_EQUIPMENT ",JSON.stringify(page.call("equipment_visual_report_o2")))
        push_error("93D7L7E2Q4C_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L7E2Q4C_CHECK_PASS "+tag);return true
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
    var oracle: Dictionary=data("JN_O13_T8L7E2Q4A_FIXTURES")
    var plans: Dictionary=data("JN_O13_T8L7E2Q4C_CASES")
    var old: Dictionary=data("JN_O13_T8L7E2Q4C_OLD")
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    var overlay: Dictionary=data("JN_O13_T8L7E1_VISUAL_OVERLAY");var fixture: Dictionary=data("JN_O13_T8L7E1_FIXTURE")
    var card_key: String=str(int(fixture["card_id"]))
    overlay["Cards"]={card_key:fixture["config"]}
    for group in ["Cards","Fabaos"]:
        for k in overlay[group]:
            config[group][k]=int(overlay[group][k]["att_type"]);vc[group][k]=overlay[group][k]
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    var art: Dictionary=data("JN_O13_T8L7E2A_DATA");var comp: Dictionary=data("JN_O13_T8L7E2B_DATA");var docs: Dictionary=data("JN_O13_T7B_TIMELINE")["documents"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("_a5_ui_account")==null and scene.call("_result_entry_available_k7"),"FORMAL_MAIN_UNBOUND"):return
    var initial_shell: Array=shell();var witness: Dictionary={}
    for tag in ["MIX_LV2_MISSILE","MIX_B_AIR","CANCEL_LV2_CAST","CANCEL_B_HIT_TAIL"]:
        var plan: Dictionary=plans[tag];var ex: Dictionary=oracle[plan["case"]];var ref: Dictionary=old[plan["case"]]
        var cancel_at: float=float(plan["cancel_at"]);var mixed: bool=cancel_at==0.0
        for flag in ["O1","O2","O3"]:OS.set_environment("JN_O13_T8L7E2"+flag+"_EXPLICIT_TEST","1" if mixed else "0")
        var gid: int=int(ex["gear"]);var key: String=str(gid);var variant: int=int(ex["variant"])
        var decoded: Dictionary=Parser.parse_report(ex["wire"])
        if decoded.is_empty() or decoded["has_drop_event"]:finish(2);return
        var report: Dictionary=decoded["report"].duplicate(true);var changed: int=0
        for round_ in report["m_rounds"]:
            for act in round_:
                for ef in act["m_action_data"]["m_effects"]:
                    if ef.has("m_fabao_id") and int(ef["m_fabao_id"])==224411001:
                        ef["m_fabao_id"]=gid;changed+=1
        var cfg: Dictionary=config.duplicate(true);var view: Dictionary=vc.duplicate(true)
        cfg["Fabaos"][key]=variant;view["Fabaos"][key]=ex["gear_config"].duplicate(true)
        var route: Dictionary=plan.get("route",{})
        var gear_ok: bool=changed==1
        if mixed:
            var gear_key: String=str(int(route["gear"]))
            gear_ok=gear_ok and int(cfg["Fabaos"].get(gear_key,0))==int(route["variant"]) and view["Fabaos"].has(gear_key) and view["Fabaos"][gear_key]["name"]==route["weapon"]
            # The original Q4B report has one gear prep, one jam, one counter, one final normal attack.
            gear_ok=gear_ok and report["m_rounds"].size()==2 and report["m_rounds"][0].size()==3 and report["m_rounds"][1].size()==1
            report["m_rounds"][0].insert(2,plan["gear_prep"].duplicate(true))
            report["m_rounds"][1][0]=plan["last_action"].duplicate(true)
        if not ck(gear_ok,tag+"_GEAR_CONFIG"):return
        var ok: bool=scene.call("_open_t7d3_report_preview",report,cfg,view,"PVC")
        if ok:page=scene.get("native_page_layer") as Control
        if not ck(ok and is_instance_valid(page) and page.name=="UIFight" and scene.get("_fight_result_owner_k7")==page,tag+"_OPEN"):return
        ok=page.call("configure_order_f1") and page.call("configure_buff_g") and page.call("configure_float_d") and same(hp_now(),ex["initial_hp"])
        if mixed:ok=ok and page.call("configure_equipment_o2")
        if not ck(ok,tag+"_CONFIG"):return
        if not ck(page.call("start_dispatch_i",art,comp,docs) and page.is_processing(),tag+"_START"):return
        if mixed:
            var r: Dictionary={};var q: Dictionary={};var q3: Dictionary={};var v: Dictionary={};var normal_seen: bool=false;var equip_seen: bool=false;var portrait_seen: bool=false;var overlap: bool=false;var released_before_next: bool=true;var legacy_off: bool=true
            for i in range(10000):
                await process_frame
                r=page.call("dispatch_report_i");q=page.call("dispatch_report_q2");q3=page.call("dispatch_report_q3");v=page.call("equipment_visual_report_o2")
                legacy_off=legacy_off and not v["legacy_clock"]
                var va: Dictionary=v["active"]
                if not va.is_empty():
                    overlap=overlap or not q3["live"].is_empty()
                    released_before_next=released_before_next and q3["receipts"].size()==1 and q3["receipts"][0]["released"] and q3["receipts"][0]["audio_q4b"]["released"]
                    if int(va["ticket"])==2:normal_seen=normal_seen or str(v["equipment"]).is_empty()
                    if int(va["ticket"])==3:
                        portrait_seen=portrait_seen or (v["portrait_visible"] and page.get("_portrait_path_l7a")=="Res/Cards/Alats/152202002_0.png")
                    if int(va["ticket"])==3:equip_seen=equip_seen or (v["equipment"]==str(route["cast"]).get_file() and int(va["variant"])==int(route["variant"]) and int(v["gear"])==int(route["gear"]))
                if r["done"] or not str(r["fault"]).is_empty():break
            if not ck(r.get("done",false) and r.get("fault","")=="" and not page.is_processing() and snap()["phase"]=="PLAYBACK_COMPLETE",tag+"_COMPLETE"):return
            if not ck(q3["live"].is_empty() and q3["receipts"].size()==1 and same(q3["receipts"][0],ref["visual"]) and q["receipts"].size()==1 and same(q["receipts"][0],ref["variant"]["receipts"][0]),tag+"_JAM_PARITY"):return
            var expected: Array=ex["checkpoints"].duplicate(true);expected[2]["gear_finishes"]=1
            if not ck(same(r["checkpoints"],expected) and same(hp_now(),ex["final_hp"]),tag+"_HP_GEAR_PARITY"):return
            if not ck(normal_seen and equip_seen and portrait_seen and not overlap and released_before_next and legacy_off,tag+"_HANDOFF"):return
            var history: Array=v["equipment_history"]
            if not ck(history.size()==1 and int(history[0]["ticket"])==3 and history[0]["source"]==str(route["cast"]).get_file() and int(history[0]["variant"])==int(route["variant"]) and float(history[0]["frame"])==float(route["duration"]) and v["active"].is_empty() and int(v["mounts"])==0 and v["overlay_clear"],tag+"_EQUIPMENT_RELEASE"):return
            var damage: Dictionary=page.call("dispatch_report_m")
            if not ck(damage["receipts"].size()==1 and int(damage["receipts"][0]["ticket"])==3 and damage["receipts"][0]["key"]==route["key"] and not snap()["settlement_authorized"] and not r["settlement_authorized"] and not r["default_player_admitted"] and not r["root_live"] and not r["tail_live"] and scene.get("_a5_ui_account")==null,tag+"_FENCE"):return
            var close_audio: Dictionary=page.call("prepare_equipment_close_o2")
            var clean: bool=int(close_audio["managed"])>0
            for k in ["playing","streams","frames","sounds","banner_frames","banner_shaders"]:clean=clean and int(close_audio[k])==0
            if not ck(clean,tag+"_AUDIO_RELEASE"):return
            witness[tag]={"checkpoints":r["checkpoints"],"final_hp":hp_now(),"jam":q3["receipts"][0],"root":q["receipts"][0],"normal_seen":normal_seen,"equipment_seen":equip_seen,"portrait_seen":portrait_seen,"overlap":overlap,"released_before_next":released_before_next,"legacy_off":legacy_off,"history":history,"damage":damage["receipts"][0],"audio_release":close_audio,"settlement_authorized":false}
            OS.delay_msec(350);await process_frame
            scene.call("_close_native_page");await process_frame;await process_frame
            OS.delay_msec(350);await process_frame
        else:
            var clock: RefCounted=null
            var live: Dictionary={}
            for i in range(3000):
                await process_frame
                var q3: Dictionary=page.call("dispatch_report_q3")
                live=q3["live"]
                if not live.is_empty() and float(live["frame"])>=cancel_at:
                    clock=page.get("_variant_clock_q2") as RefCounted;break
                var r: Dictionary=page.call("dispatch_report_i")
                if r["done"] or not str(r["fault"]).is_empty():break
            if not ck(clock!=null and float(live.get("frame",-1))==cancel_at,tag+"_AT_FRAME"):return
            var before_clock: Dictionary=clock.call("report_local");var before_hp: Dictionary=hp_now();var before_audio: Dictionary=live["audio_q4b"]
            var expected_requests: int=2 if variant==3 else 4
            if not ck(before_audio["events"].size()==expected_requests and int(before_audio["players"])==expected_requests and not before_audio["released"] and not live["released"] and before_clock["done"]==(variant==4) and not before_clock["fault"],tag+"_ACTIVE_AUDIO"):return
            var expected_hp: Dictionary=ex["initial_hp"] if variant==3 else ex["checkpoints"][0]["hp"]
            if not ck(same(before_hp,expected_hp) and not snap()["settlement_authorized"] and scene.get("_a5_ui_account")==null,tag+"_PRE_CANCEL_FENCE"):return
            # Close through the actual Main page entry. Hold only the RefCounted clock for inspection,
            # never a child node, and drop the reference before final quit.
            scene.call("_close_native_page");await process_frame;await process_frame
            OS.delay_msec(350);await process_frame
            var after_clock: Dictionary=clock.call("report_local");var after_visual: Dictionary=clock.call("visual_report_q3");var after_audio: Dictionary=after_visual["audio_q4b"]
            if not ck(after_clock["fault"] and same(before_clock["trace"],after_clock["trace"]) and before_clock["cursor"]==after_clock["cursor"] and before_clock["frame"]==after_clock["frame"],tag+"_NO_EXTRA_EVENTS"):return
            if not ck(after_visual["mounts_freed"] and after_audio["released"] and after_audio["owner_freed"] and int(after_audio["players"])==0 and int(after_audio["streams"])==0 and int(after_audio["residual"])==0 and same(before_audio["events"],after_audio["events"]),tag+"_CANCEL_RELEASE"):return
            witness[tag]={"frame":cancel_at,"hp":before_hp,"before_clock":before_clock,"after_clock":after_clock,"before_audio":before_audio,"after_audio":after_audio,"mounts_freed":after_visual["mounts_freed"],"settlement_authorized":false}
            clock=null
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null and scene.call("_result_entry_available_k7") and same(initial_shell,shell()),tag+"_CLOSE"):return
    var out: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E2I_WITNESS"),FileAccess.WRITE)
    if out==null:finish(2);return
    out.store_string(JSON.stringify(witness));out.close()
    print("93D7L7E2Q4C_PASS checks="+str(checks));finish(0)
