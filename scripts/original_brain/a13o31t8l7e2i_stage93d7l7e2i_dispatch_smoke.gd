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
    watchdog=Timer.new();watchdog.one_shot=true;watchdog.wait_time=180.0
    root.add_child.call_deferred(watchdog);watchdog.timeout.connect(func():finish(3));watchdog.start.call_deferred();call_deferred("_run")
func finish(code: int) -> void:
    if done:return
    done=true;call_deferred("_shutdown",code)
func _shutdown(code: int) -> void:
    if is_instance_valid(watchdog):watchdog.stop();watchdog.queue_free()
    if is_instance_valid(scene):scene.call("_close_native_page");scene.queue_free()
    for i in range(24):await process_frame
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7L7E2I_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0:print("93D7L7E2I_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        if is_instance_valid(page):print("93D7L7E2I_DETAIL ",tag," ",JSON.stringify(page.call("snapshot")))
        push_error("93D7L7E2I_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L7E2I_CHECK_PASS "+tag);return true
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
    var p: RefCounted=Adapter.new();var actual: Dictionary=data("JN_O13_T8L7E1_ACTUAL")["results"];var oracle: Dictionary=data("JN_O13_T8L7E1_EXPECTED")
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG");var overlay: Dictionary=data("JN_O13_T8L7E1_VISUAL_OVERLAY")
    var fixture: Dictionary=data("JN_O13_T8L7E1_FIXTURE")
    var card_id: int=int(fixture["card_id"]);var card_key: String=str(card_id);var card_cfg: Dictionary=fixture["config"]
    if fixture["scope"]!="SYNTHETIC_VISUAL_FIXTURE_ONLY" or card_id not in [122201001,132201001,142201001,152201001,152202002] or int(card_cfg["c_profession"])!=2 or str(card_cfg["c_icon"])!=card_key or OS.get_environment("JN_O13_T8L7E1_CARD")!=card_key:finish(2);return
    overlay["Cards"]={card_key:card_cfg}
    for group in ["Cards","Fabaos"]:
        for k in overlay[group]:
            config[group][k]=int(overlay[group][k]["att_type"]);vc[group][k]=overlay[group][k]
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("_a5_ui_account")==null and scene.call("_result_entry_available_k7"),"FORMAL_MAIN_UNBOUND"):return
    var initial_shell: Array=shell();var witness: Dictionary={}
    for tag in ["SILENCE_CONTROL","SILENCE_KILL","SILENCE_MARK"]:
        var ex: Dictionary=oracle[tag];var v: Dictionary=p.call("project_e",tag,"LOCAL_RECRUIT_SILENCE_TRIAL_V1");var decoded: Dictionary=Parser.parse_report(v.get("wire",""))
        if not ck(same(v,actual[tag]) and v["wire"]==ex["wire"] and not decoded["has_drop_event"],tag+"_FRESH_WIRE"):return
        # Rebuild only the first fighter record; old logic report remains intact.
        var parts: PackedStringArray=str(v["wire"]).split(".")
        var fighters: PackedStringArray=parts[0].split(";")
        var fields: PackedStringArray=fighters[0].split(",")
        if fields.size()!=8 or fields[2]!=Codec.new().b62(122201001):finish(2);return
        fields[2]=Codec.new().b62(card_id);fighters[0]=",".join(fields);parts[0]=";".join(fighters)
        var visual_wire: String=".".join(parts);var visual_decoded: Dictionary=Parser.parse_report(visual_wire)
        var expected_report: Dictionary=decoded["report"].duplicate(true);expected_report["m_fighters"][0]["m_card_id"]=card_id
        if visual_wire!=fixture["wires"][tag] or visual_decoded.is_empty() or not same(visual_decoded["report"],expected_report) or visual_decoded["has_drop_event"]:finish(2);return
        var ok: bool=scene.call("_open_t7d3_report_preview",visual_decoded["report"].duplicate(true),config.duplicate(true),vc.duplicate(true),"PVC")
        if ok:page=scene.get("native_page_layer") as Control
        if not ck(ok and is_instance_valid(page) and page.name=="UIFight" and scene.get("_fight_result_owner_k7")==page and page.get_meta("result_entry_route_k7","")=="REPORT_PREVIEW",tag+"_NATIVE_OWNER"):return
        var art: Dictionary=data("JN_O13_T8L7E2A_DATA");var comp: Dictionary=data("JN_O13_T8L7E2B_DATA");var docs: Dictionary=data("JN_O13_T7B_TIMELINE")["documents"]
        if not ck(page.call("configure_order_f1") and page.call("configure_buff_g") and page.call("configure_float_d") and same(hp_now(),ex["initial_hp"]),tag+"_CONFIG"):return
        var before: Dictionary=snap().duplicate(true)
        OS.set_environment("JN_O13_T8L7E2I_EXPLICIT_TEST","0")
        var denied: bool=not page.call("start_dispatch_i",art,comp,docs)
        OS.set_environment("JN_O13_T8L7E2I_EXPLICIT_TEST","1")
        OS.set_environment("JN_O13_T8F_WRITE","1")
        var write_denied: bool=not page.call("start_dispatch_i",art,comp,docs)
        OS.set_environment("JN_O13_T8F_WRITE","0")
        if not ck(denied and write_denied and same(snap(),before),tag+"_EXPLICIT_FENCE"):return
        if not ck(page.call("start_dispatch_i",art,comp,docs) and page.is_processing() and not page.call("start_dispatch_i",art,comp,docs),tag+"_START"):return
        var r: Dictionary={};var overlap_shot: bool=false;var active_seen: bool=false
        for i in range(4000):
            await process_frame
            r=page.call("dispatch_report_i")
            if not str(r["fault"]).is_empty():break
            if r["root_live"]:active_seen=true
            if not overlap_shot and not r["overlap"].is_empty() and r["tail_live"]:
                overlap_shot=true
                if not await shot(tag+"_Overlap"):finish(2);return
            if r["done"]:break
        if not ck(r.get("done",false) and r.get("fault","")=="" and int(r.get("steps",0))>=1058 and active_seen and not page.is_processing(),tag+"_PROCESS_COMPLETE"):return
        if not ck(same(r["checkpoints"],ex["checkpoints"]) and same(hp_now(),ex["final_hp"]),tag+"_HP_EVENT_PARITY"):return
        var expected_overlap: Array=[] if tag=="SILENCE_KILL" else [2,3]
        if not ck(same(r["overlap"],expected_overlap) and int(r["released"])==1 and not r["root_live"] and not r["tail_live"],tag+"_HANDOFF_RELEASE"):return
        if not ck(r["receipts"].size()==1 and r["receipts"][0]["detached"] and r["receipts"][0]["released"] and not r["receipts"][0]["fighter_motion_authorized"] and not r["receipts"][0]["fault"] and r["receipts"][0]["frame"]==529.0,tag+"_FROZEN_RECEIPT"):return
        await process_frame
        if not ck(not page.has_node("JammingCompositionB") and not (page.get("_cells")["6"] as Control).visible and snap()["phase"]=="PLAYBACK_COMPLETE" and not snap()["settlement_authorized"] and not page.get("_drop_ready_d2") and not is_instance_valid(page.get("_result_panel_d3")) and scene.get("_a5_ui_account")==null,tag+"_NO_SETTLEMENT"):return
        if not await shot(tag+"_Final"):finish(2);return
        witness[tag]=r
        scene.call("_close_native_page");await process_frame;await process_frame
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null and scene.call("_result_entry_available_k7") and same(initial_shell,shell()),tag+"_CLOSE"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E2I_WITNESS"),FileAccess.WRITE)
    if f==null:finish(2);return
    f.store_string(JSON.stringify(witness));f.close()
    print("93D7L7E2I_PASS checks="+str(checks));finish(0)
