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
        push_error("93D6T7D3A_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0: print("93D6T7D3A_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T7D3A_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T7D3A_CHECK_PASS "+tag);return true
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
    captures[tag]["reward"]=page.call("reward_report_d3a")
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
    OS.set_environment("JN_O13_T7D3_EXPLICIT_TEST","0")
    if not ck(not open_page(d["win"],config,vc,"PVC"),"DEFAULT_FENCE"): return
    OS.set_environment("JN_O13_T7D3_EXPLICIT_TEST","1")
    for k in ["win"]:
        var tag: String=str(k).to_upper();var win: bool=k=="win";var report: Dictionary=d[k]
        if not ck(open_page(report,config,vc,"PVC"),tag+"_ENTRY"): return
        var projected: Dictionary=page.call("project_result_d3",report,"PVC")
        if not ck(projected["m_attacker_win"]==win and int(projected["m_star"])==(3 if win else 0) and int(projected["m_money"])==(73124 if win else 0),tag+"_DATA"): return
        var hp: Dictionary=projected["m_cardsXueLiang"][0]
        if not ck(projected["m_cardsXueLiang"].size()==1 and is_equal_approx(float(hp["percentage"]),(30685.0 if win else 1.0)*100.0/32798.0) and hp.has("m_resultHP")==win,tag+"_REPORT_HP"): return
        if not ck(projected["m_drop_items"]["m_normaldrops"].size()==9,tag+"_DROPS"): return
        if not ck(not page.call("open_result_d3",d["context"]),tag+"_EARLY_FENCE"): return
        if not ck(page.call("preview_intro") and page.call("step_order_f1") and page.call("step_order_f1") and nr()["driver"]["mode"]=="OBSERVED",tag+"_BEGIN"): return
        var ticket: int=int(nr()["driver"]["ticket"]);var path: String=d["route"]["cast"]
        if not ck(page.call("root_order_f1",ticket,path,0.8,"pojia") and page.call("root_order_f1",ticket,path,0.8,"hurt") and page.call("root_order_f1",ticket,path,0.99,"kill") and page.call("end_root_f1",ticket,path) and page.call("finish_order_f1",ticket),tag+"_FINISH"): return
        if not ck(page.call("tick_drop_d2",1.2) and page.call("step_order_f1") and page.call("step_order_f1") and nr()["driver"]["phase"]=="TAIL" and not page.call("open_result_d3",d["context"]) and page.call("preview_tail",1.2),tag+"_TAIL"): return
        var snap: Dictionary=nr()["driver"].duplicate(true)
        var rc: Dictionary=d["reward_context"]
        var bad: Dictionary=rc.duplicate(true);bad["guide_pending"]=true
        if not ck(not page.call("open_result_rewards_d3a",d["context"],bad),"GUIDE_FENCE"): return
        OS.set_environment("JN_O13_T7D3A_EXPLICIT_TEST","0")
        if not ck(not page.call("open_result_rewards_d3a",d["context"],rc),"REWARD_DEFAULT_FENCE"): return
        OS.set_environment("JN_O13_T7D3A_EXPLICIT_TEST","1")
        if not ck(page.call("open_result_rewards_d3a",d["context"],rc),tag+"_OPEN"): return
        if not ck(page.call("tick_result_d3",1.2),tag+"_TICK"): return
        var rr: Dictionary=page.call("result_report_d3")
        if not ck(rr["ready"] and rr["title"]==("战斗胜利" if win else "战斗失败") and int(rr["stars"])==(3 if win else 0) and not rr["normal_items_pending"] and rr["bars"].size()==1 and is_equal_approx(float(rr["bars"][0]),float(hp["percentage"])),tag+"_VISUAL_BIND"): return
        var panel: Control=page.get("_result_panel_d3") as Control
        var clip: Control=panel.get_node("ResultHeader/PortraitClip") as Control
        var portrait: TextureRect=clip.get_node("idCartoon") as TextureRect
        var bar: TextureProgressBar=panel.get_node("idSpr1Progress") as TextureProgressBar
        var slot: TextureRect=panel.get_node("idSpr1ProgressSlot") as TextureRect
        if not ck(clip.clip_contents and is_equal_approx(clip.size.y,300.0) and clip.position.is_equal_approx(Vector2(0,25)),tag+"_CLIP"): return
        if not ck(portrait.size.is_equal_approx(portrait.texture.get_size()) and is_equal_approx(portrait.position.y,clip.size.y+72.0-portrait.size.y*0.5) and is_equal_approx(portrait.position.x+portrait.size.x*0.5,clip.size.x*0.5),tag+"_PORTRAIT_ANCHOR"): return
        if not ck(portrait.size.is_equal_approx(Vector2(640,960)) and is_equal_approx(portrait.position.y,-108.0),tag+"_PORTRAIT_SOURCE_WINDOW"): return
        if not ck(slot.size.is_equal_approx(Vector2(95,16)) and slot.texture.get_size().is_equal_approx(Vector2(95,16)) and slot.get_index()<bar.get_index(),tag+"_HP_SLOT"): return
        if not ck(bar.size.is_equal_approx(Vector2(89,10)) and bar.texture_progress.get_size().is_equal_approx(Vector2(89,10)) and bar.texture_under==null and (bar.position-slot.position).is_equal_approx(Vector2(3,3)) and bar.texture_progress_offset==Vector2.ZERO and bar.fill_mode==TextureProgressBar.FILL_LEFT_TO_RIGHT,tag+"_HP_INSET"): return
        var v: float=bar.value;var fixed_rect: Rect2=bar.get_rect();bar.value=0.0;var zero: bool=bar.value==0.0 and bar.get_rect()==fixed_rect;bar.value=100.0;var full: bool=bar.value==100.0 and bar.get_rect()==fixed_rect;bar.value=v
        if not ck(zero and full and is_equal_approx(bar.value,float(hp["percentage"])),tag+"_HP_RANGE_RESTORE"): return
        geometry={"clip_height":clip.size.y,"portrait_y":portrait.position.y,"portrait_size":[portrait.size.x,portrait.size.y],"source_window_y":[-portrait.position.y,clip.size.y-portrait.position.y],"slot_size":[slot.size.x,slot.size.y],"fill_size":[bar.size.x,bar.size.y],"inset":[bar.position.x-slot.position.x,bar.position.y-slot.position.y],"value":bar.value}
        print("93D6T7D3A_GEOMETRY "+tag+" "+JSON.stringify(geometry))
        var reward: Dictionary=page.call("reward_report_d3a")
        if not ck(reward["count"]==8 and reward["overflow"]==1 and reward["rows"][0]["text"]=="x1" and reward["rows"][1]["text"]=="x1" and reward["rows"][2]["text"]=="x12","REWARD_LIMIT_QUANTITY"): return
        if not ck(reward["rows"][0]["icon"]=="Res/Cards/head/151102002.png" and reward["rows"][1]["icon"]=="Res/Fabaos/MiniFabaos/251121001.png" and reward["rows"][2]["icon"]=="Res/Items/MiniItems/6076.png","REWARD_ICONS"): return
        if not ck(not reward["rows"][0]["visible"] and not reward["rows"][7]["visible"] and reward["exp"]=="0","REWARD_EARLY"): return
        var unknown: Dictionary=page.call("project_reward_rows_d3a",[{"m_item_id":9999,"m_type":2,"m_item_inst_id":1}])
        if not ck(unknown.is_empty(),"REWARD_UNKNOWN_FENCE"): return
        if not ck(page.call("tick_rewards_d3a",0.15,true),"REWARD_TICK"): return
        reward=page.call("reward_report_d3a")
        if not ck(reward["exp"]=="1" and reward["money"]=="4570" and is_equal_approx(float(reward["percent"]),31.0),"REWARD_INTERMEDIATE"): return
        for i in range(16):
            if not page.call("tick_rewards_d3a",0.01,true): finish(2);return
        reward=page.call("reward_report_d3a")
        if not ck(reward["exp"]=="24" and reward["money"]=="73124" and is_equal_approx(float(reward["percent"]),62.0),"REWARD_FINAL_TOTALS"): return
        if not ck(page.call("tick_rewards_d3a",0.29,false) and not page.call("reward_report_d3a")["rows"][0]["visible"],"REWARD_DELAY"): return
        if not ck(page.call("tick_rewards_d3a",1.0,false),"REWARD_REVEAL"): return
        reward=page.call("reward_report_d3a")
        var all_ok: bool=true
        for i in range(8):
            var r: Dictionary=reward["rows"][i];all_ok=all_ok and r["visible"] and is_equal_approx(float(r["scale"]),0.9) and is_equal_approx(float(r["center"][0]),90.0+115.0*(i%5)) and is_equal_approx(float(r["center"][1]),page.size.y*0.24375*(0.37 if i<5 else 0.80))
        if not ck(all_ok,"REWARD_GRID"): return
        if not ck(reward["scene_name"]=="零二章 提督的作用" and reward["fight_name"]=="世界的变化" and not (panel.get_node("ResultRewards/idFBName") as Label).visible,"REWARD_SCENE_BIND"): return
        if not ck(not reward["settlement_authorized"] and same(snap,nr()["driver"]),"REWARD_READ_ONLY"): return
        if not ck(not rr["settlement_authorized"] and same(snap,nr()["driver"]) and not page.call("open_result_d3",d["context"]),tag+"_READ_ONLY"): return
        if not (await shot(tag+"_REWARDS")): finish(2);return
        scene.call("_close_native_page");await process_frame
        if not ck(not is_instance_valid(page),tag+"_CLOSE"): return
    var out: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T7D3_WITNESS"),FileAccess.WRITE)
    if out==null: finish(2);return
    out.store_string(JSON.stringify(captures));out.close();print("93D6T7D3A_PASS checks="+str(count));finish(0)
