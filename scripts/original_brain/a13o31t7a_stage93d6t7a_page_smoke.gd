extends SceneTree
var scene: Control
var page: Control
var checks: int=0
var visual: bool=false
var _done: bool=false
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
    if _done: return
    _done=true
    call_deferred("_shutdown_ch1",code)
func _shutdown_ch1(code: int) -> void:
    if is_instance_valid(watchdog):
        watchdog.stop();watchdog.queue_free()
    if is_instance_valid(scene):
        scene.call("_close_native_page");scene.queue_free()
    for i in range(24): await process_frame
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):
        push_error("93D6T7A_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0: print("93D6T7CH1_CLEAN_EXIT T7A scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T7A_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D6T7A_CHECK_PASS "+tag);return true
func data(key: String) -> Variant: return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment(key)))
func vr() -> Dictionary: return page.call("view_report")
func snap() -> Dictionary: return page.call("snapshot")
func shot(tag: String) -> bool:
    if not visual: return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(OS.get_environment("JN_O13_T7A_SHOTS").path_join(tag+".png"))==OK
func same_number(a: Variant,b: Variant) -> bool: return absf(float(a)-float(b))<0.0001
func _run() -> void:
    visual=OS.get_environment("JN_O13_T7A_VISUAL")=="1"
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG");var fonts: Dictionary=data("JN_O13_T7A_FONTS");var oracle: Dictionary=data("JN_O13_T7A_ORACLE")
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("native_page_layer")==null and scene.get("_a5_ui_account")==null and cases.size()==6,"FORMAL_ROOT_UNBOUND"): return
    vc["fonts"]=fonts;vc["forms"]=cases[0]["visual"]["forms"]
    OS.set_environment("JN_O13_T7A_EXPLICIT_TEST","0")
    var denied: bool=not scene.call("_open_t7a_report_preview",cases[0]["report"],config,vc,"ARCHIVED_PREVIEW") and scene.get("native_page_layer")==null
    OS.set_environment("JN_O13_T7A_EXPLICIT_TEST","1")
    if not ck(denied,"DEFAULT_FENCE"): return
    var all_rows: int=0;var witnesses: Dictionary={}
    for x in cases:
        var tag: String=x["tag"];vc["forms"]=x["visual"]["forms"]
        if not ck(scene.call("_open_t7a_report_preview",x["report"],config,vc,x["fight_type"]),tag+"_ENTRY"): return
        page=scene.get("native_page_layer") as Control;await process_frame
        var report: Dictionary=vr();var rows: Dictionary=report["rows"];var expected: Array=x["visual"]["fighters"];all_rows+=expected.size()
        if not ck(page.get_parent()==scene and page.name=="UIFight" and report["missing"].is_empty() and report["round"]=="0/30" and report["round_glyph_count"]==4 and not report["settlement_authorized"] and not report["pass_visible"] and not report["speed_visible"] and not scene.call("_open_t7a_report_preview",x["report"],config,vc,x["fight_type"]),tag+"_SHELL"): return
        var geom: bool=rows.size()==expected.size();var appearance: bool=true;var health: bool=true;var hidden: bool=true
        var f: Dictionary=x["visual"]["forms"];var form_key: String=str(int(f["player_form"]))+":"+str(int(f["enemy_form"]))
        for pos in range(12):
            var cell: Control=page.get_node("idPlayers/idPlayer"+str(pos+1)) as Control
            var key: String=str(pos);var center: Vector2=cell.position+Vector2(66,80)
            geom=geom and cell.visible==rows.has(key)
            var matched: bool=false
            for line in oracle["geometry"]:
                var v: PackedStringArray=str(line).split("\t")
                if v[0]==form_key and v[1]=="640" and int(v[3])==pos+1:
                    # Oracle Cocos y is measured from bottom. Adapt relative to actual parent size.
                    var want_x: float=float(v[4])+(page.size.x-640)*0.5
                    var want_y: float=page.size.y-float(v[5]) if pos<6 else 1138-float(v[5])
                    matched=same_number(center.x,want_x) and same_number(center.y,want_y) and cell.get_meta("faceUpScale")==int(v[7]);break
            geom=geom and matched
        if not ck(geom,tag+"_ALL_SLOTS"): return
        for frow in expected:
            var key: String=str(int(frow["pos"]));var actual: Dictionary=rows[key];var match_found: bool=false
            for line in oracle["portrait"]:
                var v: PackedStringArray=str(line).split("\t")
                if v[0]==tag and int(v[1])==int(frow["pos"]):
                    match_found=actual["portrait"]==v[2] and same_number(actual["scale"],v[3]) and same_number(actual["portrait_scale"],v[4]) and actual["bg"]==v[5] and actual["frame"]==v[6] and actual["race"]==v[7] and actual["name"]==v[8] and actual["dinghun"]==(v[10]=="true") and actual["jiehun"]==(v[11]=="true");break
            appearance=appearance and match_found and actual["card_id"]==int(frow["card_id"]) and actual["portrait_loaded"]=="res://legacy_res/"+str(frow["portrait"]).trim_prefix("Res/")
            var percentage: float=float(frow["hp"])*100.0/float(frow["hp_max"])
            health=health and same_number(actual["hp"],percentage) and same_number(actual["pale"],percentage) and same_number(actual["max"],100) and same_number(actual["hp_rendered"],percentage) and same_number(actual["pale_rendered"],percentage) and same_number(actual["max_rendered"],100)
            hidden=hidden and actual["gear_hidden"] and actual["round_hidden"] and actual["name_visible"]
        if not ck(appearance,tag+"_PORTRAITS"): return
        if not ck(health and hidden,tag+"_HP_HIDDEN"): return
        var button: BaseButton=page.get_node("idNameBtn") as BaseButton;button.pressed.emit();var toggle: bool=true
        for r in vr()["rows"].values(): toggle=toggle and not r["name_visible"]
        button.pressed.emit()
        for r in vr()["rows"].values(): toggle=toggle and r["name_visible"]
        if not ck(toggle,tag+"_NAME_TOGGLE"): return
        witnesses[tag]=vr()
        if tag in ["ARCHIVED_FIGHTSTR","PARSER_EXAMPLE_3","GUIDE_2"]:
            if not ck(await shot(tag+"_INITIAL"),tag+"_CAPTURE"): return
        if tag=="ARCHIVED_FIGHTSTR":
            var ok: bool=page.call("preview_intro") and page.call("preview_step") and page.call("preview_step") and snap()["phase"]=="ACTIVE"
            var t: int=int(snap()["ticket"]);var before: Dictionary=snap()
            if not ck(ok and not page.call("preview_finish",t) and not page.call("preview_advance",t+1,1.0) and snap()==before and vr()["round"]=="1/30","REPLAY_TICKET_FENCE"): return
            if not ck(page.call("preview_advance",t,0.6) and same_number(vr()["rows"]["7"]["hp"],0) and not snap()["clock"]["runtime"]["dead"]["7"] and vr()["rows"]["7"]["visible"],"HURT_BEFORE_DEATH"): return
            for i in range(30): page.call("tick_hp")
            if not ck(same_number(vr()["rows"]["7"]["pale"],0),"PALE_30_CALLBACKS"): return
            if not ck(page.call("preview_advance",t,1.0) and snap()["clock"]["runtime"]["dead"]["7"] and page.call("preview_finish",t) and not vr()["rows"]["7"]["visible"],"FINISHED_DEATH_SNAPSHOT"): return
            for attempt in range(100):
                if snap()["phase"]=="TAIL": break
                ok=page.call("preview_step")
                if not ok: break
                if snap()["phase"]=="ACTIVE":
                    t=int(snap()["ticket"]);ok=page.call("preview_advance",t,1.0) and page.call("preview_finish",t)
                    if not ok: break
            for i in range(30): page.call("tick_hp")
            var final: Dictionary=vr();var row0: Dictionary=final["rows"]["0"]
            if not ck(ok and snap()["phase"]=="TAIL" and final["round"]=="3/30" and same_number(row0["hp"],30437.0*100.0/32798.0) and same_number(row0["pale"],row0["hp"]) and row0["visible"] and not final["rows"]["8"]["visible"] and not final["rows"]["9"]["visible"] and final["missing"].is_empty(),"ARCHIVED_FINAL_HP"): return
            if not ck(not page.call("preview_tail",1.19) and page.call("preview_tail",1.2) and not snap()["settlement_authorized"],"TAIL_NO_SETTLEMENT"): return
            if not ck(await shot("ARCHIVED_FINAL"),"ARCHIVED_FINAL_CAPTURE"): return
            witnesses["ARCHIVED_FINAL"]=vr()
        scene.call("_close_native_page");await process_frame
        if not ck(scene.get("native_page_layer")==null and not is_instance_valid(page) and scene.get("_a5_ui_account")==null,tag+"_RETURN"): return
    if not ck(all_rows==33,"ALL_FIGHTERS"): return
    var file: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T7A_WITNESS"),FileAccess.WRITE)
    if file==null:
        push_error("93D6T7A_CHECK_FAIL WITNESS_WRITE");finish(2);return
    file.store_string(JSON.stringify(witnesses));file.close()
    print("93D6T7A_PASS checks="+str(checks)+" fighters="+str(all_rows));finish(0)
