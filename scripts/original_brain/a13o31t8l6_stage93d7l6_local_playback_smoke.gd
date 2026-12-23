extends SceneTree
const Project=preload("res://scripts/original_brain/original_battle_report_projection_stage93d7l5.gd")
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
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7L6_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0:print("93D7L6_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:push_error("93D7L6_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L6_CHECK_PASS "+tag);return true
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
    return im!=null and not im.is_empty() and im.save_png(OS.get_environment("JN_O13_T8L6_SHOTS").path_join(name_s+".png"))==OK
func _run() -> void:
    visual=OS.get_environment("JN_O13_T8L6_VISUAL")=="1"
    var p: RefCounted=Project.new()
    OS.set_environment("JN_O13_T8L5_EXPLICIT_TEST","0")
    if not ck(p.call("cases_l5")==null,"DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8L5_EXPLICIT_TEST","1")
    var rows: Variant=p.call("cases_l5")
    var expected: Variant=data("JN_O13_T8L6_EXPECTED")
    if not ck(rows is Array and rows.size()==20 and expected is Dictionary,"PINNED_CASES"):return
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("_a5_ui_account")==null and scene.call("_result_entry_available_k7"),"FORMAL_MAIN_UNBOUND"):return
    var initial_shell: Array=shell();var witness: Dictionary={}
    for tag in ["WIRE_ALLY_WIN","WIRE_ENEMY_WIN","WIRE_MULTI_ROUND"]:
        var selected: Dictionary={}
        for row in rows:
            if row["name"]==tag:selected=row;break
        var v: Dictionary=p.call("project_l5",selected["input"],true,"LOCAL_REPORT_PROJECTION_V1")
        var decoded: Dictionary=Parser.parse_report(v.get("wire",""))
        if not ck(same(v,expected[tag]) and same(decoded,v["decoded"]) and v["hold"]=="SYNTHETIC_PREVIEW_ONLY",tag+"_FRESH_WIRE"):return
        var report: Dictionary=decoded["report"].duplicate(true)
        var ok: bool=scene.call("_open_t7d3_report_preview",report,config.duplicate(true),vc.duplicate(true),"PVC")
        if ok:
            page=scene.get("native_page_layer") as Control
            ok=page.call("configure_order_f1") and page.call("configure_float_d") and page.call("configure_drop_d2")
        if not ck(ok,tag+"_NATIVE_ENTRY"):return
        await process_frame
        if not ck(is_instance_valid(page) and page.name=="UIFight" and page.get_parent()==scene and page.get_meta("result_entry_route_k7","")=="REPORT_PREVIEW" and scene.get("_fight_result_owner_k7")==page and not scene.call("_result_entry_available_k7"),tag+"_OWNER"):return
        var hp: Dictionary={};var hp_ok: bool=true
        for f in decoded["report"]["m_fighters"]:
            var pos: String=str(int(f["m_pos"]));var r: Dictionary=page.call("_row_b",pos)
            if not r.has("data"):hp_ok=false;continue
            hp[pos]=int(r["data"]["m_hp"])
            hp_ok=hp_ok and hp[pos]==int(f["m_hp"]) and int(r["data"]["m_card_id"])==int(f["m_card_id"])
        if not ck(hp_ok,tag+"_INITIAL_HP"):return
        if not await shot(tag+"_Opening"):finish(2);return
        var begin: bool=page.call("preview_intro") and page.call("step_order_f1") and page.call("step_order_f1")
        var d: Dictionary=page.call("order_report_f1").get("driver",{})
        var act: Dictionary=d.get("clock",{}).get("runtime",{}).get("active",{}).get("action",{})
        var first: Dictionary=decoded["report"]["m_rounds"][0][0]
        print("93D7L6_DETAIL ",tag," driver=",JSON.stringify(d))
        if not ck(begin and d.get("phase")=="ACTIVE" and int(d.get("round",0))==1 and int(d.get("ticket",0))>0 and same(act,first),tag+"_FIRST_ACTION"):return
        if not ck(not d.get("settlement_authorized",true) and not v["settlement_authorized"] and not v["combat_authorized"] and not v["trusted_report_bound"] and scene.get("_a5_ui_account")==null and not page.has_node("UIResult"),tag+"_NO_SETTLEMENT"):return
        if not await shot(tag+"_FirstAction"):finish(2);return
        witness[tag]={"wire":v["wire"],"initial_hp":hp,"first_action":act,"round":d["round"],"phase":d["phase"],"mode":d.get("mode",""),"settlement_authorized":false}
        scene.call("_close_native_page");await process_frame;await process_frame
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null and scene.call("_result_entry_available_k7") and same(initial_shell,shell()),tag+"_CLOSE_RESTORE"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L6_WITNESS"),FileAccess.WRITE)
    if f==null:finish(2);return
    f.store_string(JSON.stringify(witness));f.close()
    if not ck(FileAccess.file_exists(OS.get_environment("JN_O13_T8L6_WITNESS")),"WITNESS_WRITTEN"):return
    print("93D7L6_PASS checks="+str(checks));finish(0)
