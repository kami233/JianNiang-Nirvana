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
        push_error("93D6T7D3C_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0: print("93D6T7D3C_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T7D3C_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T7D3C_CHECK_PASS "+tag);return true
func data(key: String) -> Variant: return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment(key)))
func nr() -> Dictionary: return page.call("order_report_f1")
func row_at(key: String) -> Dictionary: return page.call("_row_b",key)
func hp_at(key: String) -> int: return int(row_at(key)["data"]["m_hp"])
func open_page(report: Dictionary,config: Dictionary,vc: Dictionary,kind: String) -> bool:
    if not scene.call("_open_t7d3_report_preview",report,config,vc,kind): return false
    page=scene.get("native_page_layer") as Control
    return page.call("configure_order_f1") and page.call("configure_float_d") and page.call("configure_drop_d2")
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
func check_kill_atlas(panel: Control) -> bool:
    var title: Control=panel.get_node("Panel/idTitle") as Control
    var button: Control=panel.get_node("Panel/idGetPrize/ButtonText") as Control
    if title.get_child_count()!=4 or button.get_child_count()!=3: return false
    var shared_atlas: Texture2D=null
    for group in [title,button]:
        for child in group.get_children():
            var glyph: TextureRect=child as TextureRect
            if glyph==null or not glyph.texture is AtlasTexture: return false
            var atlas: AtlasTexture=glyph.texture as AtlasTexture
            if atlas.atlas==null or not atlas.atlas is ImageTexture or atlas.atlas.get_size()!=Vector2(580,580): return false
            if shared_atlas==null: shared_atlas=atlas.atlas
            if atlas.atlas!=shared_atlas or atlas.region.size!=glyph.size: return false
            if atlas.region.position.x<0 or atlas.region.position.y<0 or atlas.region.end.x>580 or atlas.region.end.y>580: return false
    return true
func _run() -> void:
    visual=OS.get_environment("JN_O13_T7D3_VISUAL")=="1"
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    var d: Dictionary=data("JN_O13_T7D3_CASES")
    for n in [1,2,3,4,5]:
        var tag: String="N"+str(n);var report: Dictionary=d["win"].duplicate(true)
        # Preserve normal drops and box, construct extra rows using the exact supported source IDs.
        var drops: Array=[]
        for item in report["m_drops"]:
            if int(item["m_type"]) not in [1,2]: drops.append(item)
        for i in range(n):
            if i==1: drops.append({"m_type":1,"m_item_id":251121001,"m_item_type":1,"m_item_level":1,"m_item_inst_id":201})
            elif i==2: drops.append({"m_type":1,"m_item_id":151102912,"m_item_type":0,"m_item_level":1,"m_item_inst_id":202})
            else: drops.append({"m_type":2,"m_item_id":6076,"m_item_type":2,"m_item_level":1,"m_quantity":i+1})
        report["m_drops"]=drops
        if not ck(open_page(report,config,vc,"PVE"),tag+"_ENTRY"): return
        if not ck(not page.call("open_kill_d3c"),tag+"_EARLY"): return
        if not ck(page.call("preview_intro") and page.call("step_order_f1") and page.call("step_order_f1") and nr()["driver"]["mode"]=="OBSERVED",tag+"_BEGIN"): return
        var ticket: int=int(nr()["driver"]["ticket"]);var path: String=d["route"]["cast"]
        if not ck(page.call("root_order_f1",ticket,path,0.8,"pojia") and page.call("root_order_f1",ticket,path,0.8,"hurt") and page.call("root_order_f1",ticket,path,0.99,"kill") and page.call("end_root_f1",ticket,path) and page.call("finish_order_f1",ticket),tag+"_FINISH"): return
        if not ck(page.call("tick_drop_d2",1.2) and page.call("step_order_f1") and page.call("step_order_f1") and nr()["driver"]["phase"]=="TAIL" and page.call("preview_tail",1.2),tag+"_TAIL"): return
        var snap: Dictionary=nr()["driver"].duplicate(true)
        if not ck(page.call("open_result_pve_d3b",d["context"]) and page.call("tick_pve_d3b",1.2) and page.call("begin_pve_drop_d3b"),tag+"_RESULT"): return
        var queue: Array=page.call("pve_report_d3b")["popup_queue"]
        if not ck(queue.size()==2 and queue[0]["entry"]=="ShowBattleKill" and queue[0]["items"].size()==n and queue[1]["entry"]=="ShowBattleEnemyWin",tag+"_QUEUE"): return
        if not ck(not page.call("open_kill_d3c") and page.call("tick_pve_d3b",0.59) and not page.call("open_kill_d3c"),tag+"_WAIT"): return
        if not ck(page.call("tick_pve_d3b",0.02) and page.call("open_kill_d3c") and not page.call("open_kill_d3c"),tag+"_OPEN_ONCE"): return
        var panel: Control=page.get("_kill_panel_d3c") as Control
        var rows: Array=page.call("kill_report_d3c")["rows"]
        var expected: Array=[[300],[200,400],[150,300,450],[142,247,353,458],[142,247,353,458]][n-1]
        var cells_ok: bool=rows.size()==mini(n,4) and panel.get_meta("overflow")==maxi(0,n-4)
        for i in range(4):
            var cell: Control=panel.get_node("Panel/Menu/idPrize"+str(i+1)) as Control
            if i>=rows.size(): cells_ok=cells_ok and not cell.visible;continue
            cells_ok=cells_ok and cell.visible and is_equal_approx(cell.position.x+55,float(expected[i])) and is_equal_approx(cell.position.y+55,143.5) and cell.get_node("idName").visible and not cell.get_node("idQuantity").visible and cell.get_node("idQuantity").get_meta("text")==("" if i in [0,1,2] else "x"+str(i+1))
        if not ck(cells_ok,tag+"_CELLS"): return
        if not ck(panel.z_index==254 and not panel.get_node("Panel/idShare").visible and panel.get_node("Panel/idGetPrize") is TextureButton and panel.get_node("Panel/idTitle").get_meta("text")=="最后一击" and check_kill_atlas(panel),tag+"_UI"): return
        var w: Dictionary=page.call("kill_report_d3c")
        if not ck(same(w["queue"],queue) and w["box_pending"] and not w["settlement_authorized"] and same(snap,nr()["driver"]),tag+"_READ_ONLY"): return
        captures[tag]=w
        if visual and n in [1,4]:
            await process_frame;await RenderingServer.frame_post_draw
            var img: Image=root.get_texture().get_image()
            if img==null or img.is_empty() or img.save_png(OS.get_environment("JN_O13_T7D3_SHOTS").path_join(tag+".png"))!=OK: finish(2);return
        var btn: TextureButton=panel.get_node("Panel/idGetPrize") as TextureButton;btn.pressed.emit();await process_frame
        if not ck(not is_instance_valid(panel) and page.call("kill_report_d3c")["closed"] and not page.call("open_kill_d3c"),tag+"_CLOSE"): return
        scene.call("_close_native_page");await process_frame
        if not ck(not is_instance_valid(page),tag+"_FREE"): return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T7D3_WITNESS"),FileAccess.WRITE)
    if f==null: finish(2);return
    f.store_string(JSON.stringify(captures));f.close();print("93D6T7D3C_PASS checks="+str(count));finish(0)
