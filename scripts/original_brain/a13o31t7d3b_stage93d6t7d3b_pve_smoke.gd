extends SceneTree
var scene: Control
var page: Control
var count: int=0
var done: bool=false
var visual: bool=false
var captures: Dictionary={}
var geometry: Dictionary={}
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
        push_error("93D6T7D3B_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0: print("93D6T7D3B_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T7D3B_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T7D3B_CHECK_PASS "+tag);return true
func data(key: String) -> Variant: return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment(key)))
func nr() -> Dictionary: return page.call("order_report_f1")
func row_at(key: String) -> Dictionary: return page.call("_row_b",key)
func hp_at(key: String) -> int: return int(row_at(key)["data"]["m_hp"])
func open_page(report: Dictionary,config: Dictionary,vc: Dictionary,kind: String) -> bool:
    if not scene.call("_open_t7d3_report_preview",report,config,vc,kind): return false
    page=scene.get("native_page_layer") as Control
    return page.call("configure_order_f1") and page.call("configure_float_d") and page.call("configure_drop_d2")
func shot(tag: String) -> bool:
    captures[tag]=page.call("result_report_d3")
    captures[tag]["geometry"]=geometry.duplicate(true)
    captures[tag]["pve"]=page.call("pve_report_d3b")
    if not visual: return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(OS.get_environment("JN_O13_T7D3_SHOTS").path_join(tag+".png"))==OK
func same(a: Variant,b: Variant) -> bool:
    if a is Dictionary and b is Dictionary:
        if a.size()!=b.size(): return false
        for k in a:
            if not b.has(k) or not same(a[k],b[k]): return false
        return true
    if a is Array and b is Array:
        if a.size()!=b.size(): return false
        for i in range(a.size()):
            if not same(a[i],b[i]): return false
        return true
    if (a is int or a is float) and (b is int or b is float): return float(a)==float(b)
    return typeof(a)==typeof(b) and a==b
func events_f1() -> Array: return nr()["driver"]["clock"]["runtime"]["events"]
func stack_f1(kind_s: String) -> Array: return nr()["driver"]["clock"]["runtime"]["stacks"]["7"]["stacks"][kind_s]
func fr() -> Dictionary: return page.call("float_report_d")
func tick_d(dt: float) -> bool: return page.call("tick_float_d",dt)
func dr() -> Dictionary: return page.call("drop_report_d2")
func any_visible(row: Dictionary) -> bool:
    for leaf in row["leaves"]:
        if leaf["visible"] and not str(leaf["frame"]).is_empty(): return true
    return false
func _run() -> void:
    visual=OS.get_environment("JN_O13_T7D3_VISUAL")=="1"
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    var d: Dictionary=data("JN_O13_T7D3_CASES")
    for k in ["win","loss"]:
        var tag: String=str(k).to_upper();var win: bool=k=="win";var report: Dictionary=d[k]
        if not ck(open_page(report,config,vc,"PVE"),tag+"_ENTRY"): return
        var projected: Dictionary=page.call("project_pve_d3b",report)
        if not ck(not projected.is_empty() and projected["data"]["m_attacker_win"]==win and projected["data"]["m_consume_cell_pve_times"] and int(projected["data"]["m_rank"])==(12 if win else 19),tag+"_DATA"): return
        var bad: Dictionary=report.duplicate(true);bad["m_result"].erase("m_rank")
        if not ck(page.call("project_pve_d3b",bad).is_empty(),tag+"_MISSING_FIELD"): return
        var q: Array=projected["queue"];var rows: Array=projected["rows"]
        if not ck(rows.size()==(2 if win else 0) and q.size()==(2 if win else 0),tag+"_CLASSIFY"): return
        if win:
            if not ck(rows[0]["id"]==251121001 and rows[0]["text"]=="x1" and rows[1]["id"]==6076 and rows[1]["text"]=="x12" and q[0]["entry"]=="ShowBattleKill" and q[0]["items"][0]["m_item_inst_id"]==3 and q[1]["entry"]=="ShowBattleEnemyWin",tag+"_SWAP_QUEUE"): return
        if not ck(not page.call("open_result_pve_d3b",d["context"]),tag+"_EARLY_FENCE"): return
        if not ck(page.call("preview_intro") and page.call("step_order_f1") and page.call("step_order_f1") and nr()["driver"]["mode"]=="OBSERVED",tag+"_BEGIN"): return
        var ticket: int=int(nr()["driver"]["ticket"]);var path: String=d["route"]["cast"]
        if not ck(page.call("root_order_f1",ticket,path,0.8,"pojia") and page.call("root_order_f1",ticket,path,0.8,"hurt") and page.call("root_order_f1",ticket,path,0.99,"kill") and page.call("end_root_f1",ticket,path) and page.call("finish_order_f1",ticket),tag+"_FINISH"): return
        if not ck(page.call("tick_drop_d2",1.2) and page.call("step_order_f1") and page.call("step_order_f1") and nr()["driver"]["phase"]=="TAIL" and not page.call("open_result_pve_d3b",d["context"]) and page.call("preview_tail",1.2),tag+"_TAIL"): return
        var snap: Dictionary=nr()["driver"].duplicate(true)
        OS.set_environment("JN_O13_T7D3B_EXPLICIT_TEST","0")
        if not ck(not page.call("open_result_pve_d3b",d["context"]),tag+"_DEFAULT_FENCE"): return
        OS.set_environment("JN_O13_T7D3B_EXPLICIT_TEST","1")
        var forged: Dictionary=d["context"].duplicate(true);forged["pve_explicit_d3b"]=true
        if not ck(not page.call("open_result_d3",forged),tag+"_CORE_FENCE"): return
        if not ck(page.call("open_result_pve_d3b",d["context"]),tag+"_OPEN"): return
        var pr: Dictionary=page.call("pve_report_d3b")
        if not ck(pr["title"]=="战斗结算" and pr["back"]=="Res/UIFight/Result/drawn.png" and not pr["halo"] and pr["off_stars"]==0 and pr["stars"]==0 and not pr["no_prize_visible"],tag+"_TITLE_INITIAL"): return
        if not ck(page.call("tick_pve_d3b",0.04) and not page.call("pve_report_d3b")["halo"],tag+"_HALO_DELAY"): return
        if not ck(page.call("tick_pve_d3b",0.06) and page.call("pve_report_d3b")["halo"],tag+"_HALO_ON"): return
        pr=page.call("pve_report_d3b")
        if not ck(not page.call("begin_pve_drop_d3b") and not pr["drop_started"] and (not win or not pr["rows"][0]["visible"]),tag+"_REWARD_EARLY_FENCE"): return
        if not ck(page.call("tick_pve_d3b",0.3) and page.call("begin_pve_drop_d3b") and not page.call("begin_pve_drop_d3b"),tag+"_REWARD_STAGE"): return
        if not ck(page.call("tick_pve_d3b",0.19) and (not win or not page.call("pve_report_d3b")["rows"][0]["visible"]),tag+"_REWARD_DELAY"): return
        if not ck(page.call("tick_pve_d3b",1.2),tag+"_TICK"): return
        pr=page.call("pve_report_d3b")
        if not ck(pr["stars"]==0 and pr["off_stars"]==0 and pr["halo"] and pr["title"]=="战斗结算",tag+"_NO_STARS"): return
        if not ck(pr["hurt"]=="14592" and pr["total"]=="28312" and pr["rank"]==("12" if win else "19") and pr["town"]=="测试阵营据点之战",tag+"_STATS"): return
        if not ck(not pr["notify_visible"],tag+"_NOTIFY_PARENT_HIDDEN"): return
        if not ck(pr["rows"].size()==(2 if win else 0) and pr["no_prize_visible"]==(not win) and same(pr["popup_queue"],q) and not pr["popup_dispatched"],tag+"_QUEUE"): return
        if win:
            if not ck(pr["rows"][0]["visible"] and pr["rows"][1]["visible"] and is_equal_approx(float(pr["rows"][1]["scale"]),0.9) and pr["rows"][1]["text"]=="x12",tag+"_CELLS"): return
        var panel: Control=page.get("_result_panel_d3") as Control;var clip: Control=panel.get_node("ResultHeader/PortraitClip") as Control;var portrait: TextureRect=clip.get_node("idCartoon") as TextureRect;var bar: TextureProgressBar=panel.get_node("idSpr1Progress") as TextureProgressBar;var slot: TextureRect=panel.get_node("idSpr1ProgressSlot") as TextureRect
        if not ck(clip.clip_contents and clip.size.y==300 and portrait.position.y==-108 and bar.size.is_equal_approx(Vector2(89,10)) and slot.size.is_equal_approx(Vector2(95,16)) and (bar.position-slot.position).is_equal_approx(Vector2(3,3)),tag+"_GEOMETRY"): return
        geometry={"source_window_y":[-portrait.position.y,clip.size.y-portrait.position.y],"inset":[bar.position.x-slot.position.x,bar.position.y-slot.position.y],"slot_size":[slot.size.x,slot.size.y],"fill_size":[bar.size.x,bar.size.y]}
        if not ck(pr["textback_other_pending"] and not pr["settlement_authorized"] and same(snap,nr()["driver"]) and not page.call("open_result_pve_d3b",d["context"]),tag+"_READ_ONLY"): return
        if not (await shot(tag+"_PVE_RESULT")): finish(2);return
        scene.call("_close_native_page");await process_frame
        if not ck(not is_instance_valid(page),tag+"_CLOSE"): return
    var out: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T7D3_WITNESS"),FileAccess.WRITE)
    if out==null: finish(2);return
    out.store_string(JSON.stringify(captures));out.close();print("93D6T7D3B_PASS checks="+str(count));finish(0)
