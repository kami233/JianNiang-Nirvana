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
    if is_instance_valid(scene):scene.call("_close_native_page");scene.queue_free()
    for i in range(24):await process_frame
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7L7E2S2B3C3A_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0:print("93D7L7E2S2B3C3A_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        if is_instance_valid(page):print("93D7L7E2S2B3C3A_DETAIL ",tag," ",JSON.stringify(page.call("snapshot")))
        push_error("93D7L7E2S2B3C3A_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L7E2S2B3C3A_CHECK_PASS "+tag);return true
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
    visual=OS.get_environment("JN_O13_T8L7E1_VISUAL")=="1"
    var oracle: Dictionary=data("JN_O13_T8L7E2Q4A_FIXTURES")
    var card_catalog: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/s2b2_portrait_catalog.json"))["cards"]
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
    for tag in oracle:
        var ex: Dictionary=oracle[tag];var gid: int=int(ex["gear"]);var key: String=str(gid);var variant: int=int(ex["variant"])
        var decoded: Dictionary=Parser.parse_report(ex["wire"])
        if decoded.is_empty() or decoded["has_drop_event"]:finish(2);return
        var report: Dictionary=decoded["report"].duplicate(true);var changed: int=0
        for round_ in report["m_rounds"]:
            for act in round_:
                for ef in act["m_action_data"]["m_effects"]:
                    if ef.has("m_fabao_id") and int(ef["m_fabao_id"])==224411001:
                        ef["m_fabao_id"]=gid;changed+=1
        var cfg: Dictionary=config.duplicate(true);var view: Dictionary=vc.duplicate(true)
        for f in report["m_fighters"]:
            var id: String=str(int(f["m_card_id"]))
            var card_cfg: Dictionary=card_catalog[id]
            cfg["Cards"][id]=int(card_cfg["att_type"])
            var row: Dictionary=view["Cards"].get(id,{}).duplicate(true)
            row.merge(card_cfg,true);view["Cards"][id]=row
        cfg["Fabaos"][key]=variant;view["Fabaos"][key]=ex["gear_config"].duplicate(true)
        if not ck(changed==1 and int(view["Fabaos"][key]["att_type"])==variant,tag+"_GEAR_CONFIG"):return
        var ok: bool=scene.call("_open_t7d3_report_preview",report,cfg,view,"PVC")
        if ok:page=scene.get("native_page_layer") as Control
        if not ck(ok and is_instance_valid(page) and page.name=="UIFight" and scene.get("_fight_result_owner_k7")==page,tag+"_OPEN"):return
        var route: String="71/"+str(variant)
        if not ck(page.call("gear_route_s2b3a",gid,route,cfg["Fabaos"],view["Fabaos"]),tag+"_DYNAMIC_GEAR"):return
        var bad: Dictionary=view["Fabaos"].duplicate(true);bad[key]["skill"]="attack"
        if not ck(not page.call("gear_route_s2b3a",gid,route,cfg["Fabaos"],bad),tag+"_REJECT_SKILL"):return
        var bad_cfg: Dictionary=cfg["Fabaos"].duplicate(true);bad_cfg[key]=99
        if not ck(not page.call("gear_route_s2b3a",gid,route,bad_cfg,view["Fabaos"]),tag+"_REJECT_VARIANT"):return
        var other: String="71/"+str(3 if variant==2 else 2)
        if not ck(not page.call("gear_route_s2b3a",gid,other,cfg["Fabaos"],view["Fabaos"]),tag+"_REJECT_ROUTE"):return
        if not ck(page.call("configure_order_f1") and page.call("configure_buff_g") and page.call("configure_float_d") and same(hp_now(),ex["initial_hp"]),tag+"_CONFIG"):return
        if not ck(page.call("start_dispatch_i",art,comp,docs) and page.is_processing(),tag+"_START"):return
        var r: Dictionary={};var q: Dictionary={};var active_seen: bool=false
        var q3: Dictionary={};var seen: Dictionary={}
        for i in range(6000):
            await process_frame
            r=page.call("dispatch_report_i");q=page.call("dispatch_report_q2")
            if q["live"]:active_seen=true
            q3=page.call("dispatch_report_q3")
            if not q3["live"].is_empty():
                var live: Dictionary=q3["live"]
                for k in live["counts"]:
                    if int(live["counts"][k])>0:
                        seen[k]=true
            if r["done"] or not str(r["fault"]).is_empty():break
        if not ck(r.get("done",false) and r.get("fault","")=="" and not page.is_processing() and active_seen and not q["live"] and q["enabled"],tag+"_COMPLETE"):return
        if not ck(same(r["checkpoints"],ex["checkpoints"]) and same(hp_now(),ex["final_hp"]),tag+"_HP_EVENT_PARITY"):return
        if not ck(q["receipts"].size()==1 and int(q["receipts"][0]["gear"])==gid and int(q["receipts"][0]["variant"])==variant,tag+"_GEAR_RECEIPT"):return
        var c: Dictionary=q["receipts"][0]["clock"];var t: Array=c["trace"];var mark: bool=ex["case"]=="SILENCE_MARK";var f: float=142.5 if variant==2 else 144.0
        if not ck(c["done"] and not c["fault"] and int(c["ticket"])==1 and int(c["cursor"])==3 and t.size()==5 and t[0]["name"]=="chenmo" and t[1]["name"]=="hurt" and t[2]["name"]=="kill" and float(t[0]["frame"])==f and float(t[1]["frame"])==f and t[0]["marked"]==mark and t[1]["marked"]==mark and t[2]["marked"]==mark and t[3]["kind"]=="root_end" and t[4]["kind"]=="finish",tag+"_ROOT_TRACE"):return
        if not ck(snap()["phase"]=="PLAYBACK_COMPLETE" and not snap()["settlement_authorized"] and not q["settlement_authorized"] and not q["default_player_admitted"] and not q["visual_composition_certified"] and not r["root_live"] and not r["tail_live"] and scene.get("_a5_ui_account")==null,tag+"_FENCE"):return
        var proof: Dictionary=page.call("jam_gear_receipt_s2b3c3a")
        if not ck(same(proof,{"1":{"gear":gid,"route":route,"caster":0,"index":1}}),tag+"_QUEUE_PROOF"):return
        witness[tag]={"dispatch":r,"variant":q,"final_hp":hp_now(),"dynamic":proof}
        if variant==2:
            if not ck(q3["live"].is_empty() and q3["receipts"].is_empty(),tag+"_ROOT_ONLY"):return
        else:
            if not ck(seen.size()==4 and seen.has("cast") and seen.has("extra") and seen.has("hit_6") and seen.has("hit_8"),tag+"_VISUAL_LAYERS"):return
            if not ck(q3["live"].is_empty() and q3["receipts"].size()==1 and q3["receipts"][0]["released"] and q3["receipts"][0]["mounts_freed"] and q3["receipts"][0]["tail_frozen"] and not q3["native_certified"] and not q3["settlement_authorized"],tag+"_VISUAL_RELEASE"):return
            var vr: Dictionary=q3["receipts"][0]
            if not ck(same(vr["target_keys"],ex["targets"]) and vr["anchors"]["hit_6"]!=vr["anchors"]["hit_8"] and vr["first"]["hit_6"]==vr["first"]["hit_8"] and vr["last"]["hit_6"]==vr["last"]["hit_8"],tag+"_DISTINCT_ANCHORS"):return
            if not ck(not (page.get("_cells")["8"] as Control).visible and not (page.get("_cells")["6"] as Control).visible,tag+"_DEATH_FENCE"):return
            var ar: Dictionary=vr.get("audio_q4b",{})
            if not ck(ar.get("planned",0)==4 and ar.get("events",[]).size()==4 and ar["events"].all(func(e):return e["play_accepted"]),tag+"_AUDIO_REQUESTS"):return
            if not ck(ar["released"] and ar["residual"]==0 and ar["players"]==0 and ar["streams"]==0 and ar["owner_freed"],tag+"_AUDIO_RELEASE"):return
            witness[tag]["visual"]=q3["receipts"][0]
        await process_frame;OS.delay_msec(350);await process_frame
        scene.call("_close_native_page");await process_frame;await process_frame
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null and scene.call("_result_entry_available_k7") and same(initial_shell,shell()),tag+"_CLOSE"):return
    var out: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E2I_WITNESS"),FileAccess.WRITE)
    if out==null:finish(2);return
    out.store_string(JSON.stringify(witness));out.close()
    print("93D7L7E2S2B3C3A_PASS checks="+str(checks));finish(0)
