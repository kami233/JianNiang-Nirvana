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
        push_error("93D6T7D3C1_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0: print("93D6T7D3C1_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T7D3C1_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T7D3C1_CHECK_PASS "+tag);return true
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
func _run() -> void:
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    var d: Dictionary=data("JN_O13_T7D3_CASES")
    for n in [1,2,3]:
        var tag: String="S"+str(n);var report: Dictionary=d["win"].duplicate(true)
        if n!=1: report["m_result"]["m_box_type"]=2
        var drops: Array=[]
        for item in report["m_drops"]:
            if int(item["m_type"]) not in [6,7]: drops.append(item)
        drops.append({"m_type":7,"m_item_id":6076,"m_item_type":2,"m_item_level":1,"m_quantity":12,"m_hit":0})
        drops.append({"m_type":6,"m_item_id":251121001,"m_item_type":1,"m_item_level":1,"m_item_inst_id":99,"m_hit":1})
        drops.append({"m_type":6,"m_item_id":151102912,"m_item_type":0,"m_item_level":1,"m_item_inst_id":100,"m_hit":0})
        report["m_drops"]=drops
        if not ck(open_page(report,config,vc,"PVE"),tag+"_ENTRY"): return
        if not ck(not page.call("open_box_logic_d3c1") and not page.call("open_box_visual_d3c1"),tag+"_EARLY"): return
        if not ck(page.call("preview_intro") and page.call("step_order_f1") and page.call("step_order_f1") and nr()["driver"]["mode"]=="OBSERVED",tag+"_BEGIN"): return
        var ticket: int=int(nr()["driver"]["ticket"]);var path: String=d["route"]["cast"]
        if not ck(page.call("root_order_f1",ticket,path,0.8,"pojia") and page.call("root_order_f1",ticket,path,0.8,"hurt") and page.call("root_order_f1",ticket,path,0.99,"kill") and page.call("end_root_f1",ticket,path) and page.call("finish_order_f1",ticket),tag+"_FINISH"): return
        if not ck(page.call("tick_drop_d2",1.2) and page.call("step_order_f1") and page.call("step_order_f1") and nr()["driver"]["phase"]=="TAIL" and page.call("preview_tail",1.2),tag+"_TAIL"): return
        var snap: Dictionary=nr()["driver"].duplicate(true)
        if not ck(page.call("open_result_pve_d3b",d["context"]) and page.call("tick_pve_d3b",1.2) and page.call("begin_pve_drop_d3b"),tag+"_RESULT"): return
        var queue: Array=page.call("pve_report_d3b")["popup_queue"]
        if not ck(queue.size()==2 and queue[0]["entry"]=="ShowBattleKill" and queue[1]["entry"]=="ShowBattleEnemyWin" and queue[1]["items"].size()==3,tag+"_QUEUE"): return
        var items: Array=queue[1]["items"].duplicate(true)
        if not ck(int(items[0]["m_item_inst_id"])==12 and int(items[1]["m_item_inst_id"])==99 and int(items[2]["m_item_inst_id"])==100 and int(items[1]["m_hit"])==1,tag+"_ITEMS"): return
        if not ck(not page.call("open_box_logic_d3c1") and page.call("tick_pve_d3b",0.61) and not page.call("open_box_logic_d3c1"),tag+"_WAIT_ORDER"): return
        if not ck(page.call("open_kill_d3c") and page.call("open_box_logic_d3c1") and not page.call("open_box_logic_d3c1"),tag+"_OPEN_ONCE"): return
        var panel: Control=page.get("_kill_panel_d3c") as Control
        var w: Dictionary=page.call("box_logic_report_d3c1")
        if not ck(is_instance_valid(panel) and w["state"]==2 and w["phase"]=="READY" and not w["confirm_enabled"] and not w["locked"] and w["rows"].all(func(r): return r["covered"] and not r["name_visible"] and not r["taken"]),tag+"_READY"): return
        var expected_cover: String="Res/UIPlay/Active/cardback.png" if n==1 else "Res/UIPlay/Active/cardback-2.png"
        if not ck(w["rows"].all(func(r): return r["cover_path"]==expected_cover) and w["rows"][0]["quantity"]==12 and w["rows"][1]["quantity"]==1 and w["rows"][2]["quantity"]==1,tag+"_COVER_QUANTITY"): return
        if not ck(not w["visual_ready"] and w["visual_blockers"].size()==(3 if n==1 else 4) and not page.call("open_box_visual_d3c1") and not page.call("close_box_logic_d3c1"),tag+"_VISUAL_FENCE"): return
        if n==1:
            var bad: Array=items.duplicate(true);bad[1]["m_hit"]=0
            if not ck(page.call("project_box_d3c1",bad)["reason"]=="NO_HIT","NO_HIT_FENCE"): return
            bad=items.duplicate(true);bad[0]["m_hit"]=1
            if not ck(page.call("project_box_d3c1",bad)["reason"]=="MULTIPLE_HITS","MULTI_HIT_FENCE"): return
            bad=items.duplicate(true);bad.append(items[0])
            if not ck(page.call("project_box_d3c1",bad)["reason"]=="VISIBLE_SLOT_SCOPE" and page.call("project_box_d3c1",[])["reason"]=="VISIBLE_SLOT_SCOPE","SLOT_FENCE"): return
            bad=items.duplicate(true);bad[0]["m_item_inst_id"]=0
            if not ck(page.call("project_box_d3c1",bad)["reason"]=="QUANTITY","QUANTITY_FENCE"): return
            bad=items.duplicate(true);bad[0]["m_box_type"]=-1
            if not ck(page.call("project_box_d3c1",bad)["rows"][0]["cover_path"]==expected_cover,"NEGATIVE_COVER"): return
            bad=items.duplicate(true);bad[0]["m_item_id"]=0
            if not ck(page.call("project_box_d3c1",bad)["reason"]=="ITEM_CONFIG","CONFIG_FENCE"): return
        if not ck(not page.call("choose_box_logic_d3c1",0) and not page.call("choose_box_logic_d3c1",4) and not page.call("tick_box_logic_d3c1",0.3) and same(w,page.call("box_logic_report_d3c1")),tag+"_INPUT_FENCE"): return
        if not ck(page.call("choose_box_logic_d3c1",n) and not page.call("choose_box_logic_d3c1",n),tag+"_SELECT_ONCE"): return
        w=page.call("box_logic_report_d3c1")
        var expected: Array=items.duplicate(true);expected[n-1]=items[1];expected[1]=items[n-1]
        var actual: Array=[]
        for row in w["rows"]: actual.append(row["item"])
        if not ck(same(actual,expected) and w["selected"]==n and w["locked"] and w["phase"]=="FLIP_SELECTED",tag+"_SWAP"): return
        if not ck(not page.call("tick_box_logic_d3c1",-1.0) and same(w,page.call("box_logic_report_d3c1")) and page.call("tick_box_logic_d3c1",0.29),tag+"_CLOCK_FENCE"): return
        w=page.call("box_logic_report_d3c1")
        if not ck(w["rows"].all(func(r): return r["covered"]) and page.call("tick_box_logic_d3c1",0.01),tag+"_WAIT_030"): return
        w=page.call("box_logic_report_d3c1")
        if not ck(w["phase"]=="FIRST_EFFECT" and not w["rows"][n-1]["covered"] and w["rows"][n-1]["name_visible"] and not w["rows"][n-1]["taken"] and not w["confirm_enabled"],tag+"_REVEAL_SELECTED"): return
        if not ck(page.call("tick_box_logic_d3c1",0.7) and page.call("box_logic_report_d3c1")["phase"]=="SECOND_EFFECT",tag+"_WAIT_070"): return
        if not ck(page.call("tick_box_logic_d3c1",0.2) and page.call("box_logic_report_d3c1")["phase"]=="FLIP_OTHERS" and page.call("box_logic_report_d3c1")["rows"][n-1]["taken"],tag+"_WAIT_020"): return
        if not ck(page.call("tick_box_logic_d3c1",0.29) and not page.call("close_box_logic_d3c1") and page.call("tick_box_logic_d3c1",0.01),tag+"_WAIT_FINAL"): return
        w=page.call("box_logic_report_d3c1")
        if not ck(w["state"]==3 and w["phase"]=="REVEALED" and w["confirm_enabled"] and not w["locked"] and w["rows"].all(func(r): return not r["covered"] and r["name_visible"]) and not page.call("open_box_visual_d3c1"),tag+"_REVEALED"): return
        if not ck(same(queue,page.call("pve_report_d3b")["popup_queue"]) and same(snap,nr()["driver"]) and not w["settlement_authorized"] and is_instance_valid(panel),tag+"_READ_ONLY"): return
        captures[tag]=w
        if not ck(page.call("close_box_logic_d3c1") and not page.call("close_box_logic_d3c1") and not page.call("choose_box_logic_d3c1",n) and page.call("box_logic_report_d3c1")["closed"],tag+"_CLOSE_LOGIC"): return
        var btn: TextureButton=panel.get_node("Panel/idGetPrize") as TextureButton;btn.pressed.emit();await process_frame
        if not ck(not is_instance_valid(panel) and page.call("kill_report_d3c")["closed"],tag+"_KILL_CLOSE"): return
        scene.call("_close_native_page");await process_frame
        if not ck(not is_instance_valid(page),tag+"_FREE"): return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T7D3_WITNESS"),FileAccess.WRITE)
    if f==null: finish(2);return
    f.store_string(JSON.stringify(captures));f.close();print("93D6T7D3C1_PASS checks="+str(count));finish(0)
