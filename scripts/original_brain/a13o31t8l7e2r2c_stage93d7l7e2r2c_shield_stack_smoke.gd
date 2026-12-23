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
    if is_instance_valid(page) and page.get("_normal_ready_c"):
        page.call("prepare_shield_close_r2")
        OS.delay_msec(350);await process_frame
    if is_instance_valid(scene):scene.call("_close_native_page");scene.queue_free()
    for i in range(24):await process_frame
    OS.delay_msec(350);await process_frame
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7L7E2R2C_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0:print("93D7L7E2R2C_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        if is_instance_valid(page):
            print("93D7L7E2R2C_DETAIL ",tag," ",JSON.stringify(page.call("snapshot")))
            print("93D7L7E2R2CH_DISPATCH ",JSON.stringify(page.call("dispatch_report_i")))
            print("93D7L7E2R2C_SHIELD ",JSON.stringify(page.call("status_report_e")))
        push_error("93D7L7E2R2C_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L7E2R2C_CHECK_PASS "+tag);return true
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
    var routes: Dictionary=data("JN_O13_T8L7E2R1_ROUTES")
    var gears: Dictionary=data("JN_O13_T8L7E2R1_GEARS")
    var fixture: Dictionary=data("JN_O13_T8L7E2R1_FIXTURE")
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    var overlay: Dictionary=data("JN_O13_T8L7E1_VISUAL_OVERLAY");var card: Dictionary=data("JN_O13_T8L7E1_FIXTURE")
    var card_key: String=str(int(card["card_id"]));overlay["Cards"]={card_key:card["config"]}
    for group in ["Cards","Fabaos"]:
        for k in overlay[group]:
            config[group][k]=int(overlay[group][k]["att_type"]);vc[group][k]=overlay[group][k]
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    var art: Dictionary=data("JN_O13_T8L7E2A_DATA");var comp: Dictionary=data("JN_O13_T8L7E2B_DATA");var docs: Dictionary=data("JN_O13_T7B_TIMELINE")["documents"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("_a5_ui_account")==null and scene.call("_result_entry_available_k7"),"FORMAL_MAIN_UNBOUND"):return
    var initial_shell: Array=shell();var witness: Dictionary={}
    for v in [2,3,4]:
        var tag: String="MULTI_"+str(v);var key: String="9/"+str(v)
        var gear: int=int(gears[str(v)]["gear"]);var first: int=int(gears["1"]["gear"])
        var typ: int=int(routes[key]["shield"])
        var decoded: Dictionary=Parser.parse_report(fixture["wire"])
        if decoded.is_empty():finish(2);return
        var report: Dictionary=decoded["report"].duplicate(true)
        var ally: Dictionary=report["m_fighters"][0].duplicate(true);ally["m_pos"]=1;report["m_fighters"].append(ally)
        report["m_fighters_hp"].append({"fPos":1,"fHP":100})
        var queue: Dictionary=report["m_rounds"][0][0];queue["m_action_data"]["m_effects"][0]["m_fabao_id"]=first
        var q2: Dictionary=queue.duplicate(true);q2["m_action_data"]["m_effects"][0]["m_fabao_id"]=gear
        var a: Dictionary=report["m_rounds"][0][1];a["m_action_type"]=8
        a["m_action_data"]["m_effects"]=[{"m_type":14,"m_defender_pos":0,"m_hp_recruit":0,"m_critical":0},{"m_type":14,"m_defender_pos":1,"m_hp_recruit":0,"m_critical":0}]
        var a2: Dictionary=a.duplicate(true);a2["m_action_type"]=9
        var counter: Dictionary=report["m_rounds"][0][2]
        report["m_rounds"][0]=[queue,q2,a,a2,counter]
        report["m_rounds"][1][0]["m_action_data"]["m_effects"][0]["m_hp_hurt"]=100
        var final_data: Dictionary=report["m_rounds"][1][0]["m_action_data"]
        var trigger_rows: Array=[{"m_type":1,"m_trigger_hurt":7 if v!=4 else 0,"m_critical":0}]
        if v==3:trigger_rows.append({"m_type":1,"m_trigger_hurt":3,"m_critical":1})
        final_data["m_type"]=2;final_data["m_triggers"]=trigger_rows
        var final_hp: int=85 if v==3 else (88 if v==2 else 95)
        for row in report["m_fighters_hp"]:
            if int(row["fPos"])==0:row["fHP"]=final_hp
        var cfg: Dictionary=config.duplicate(true);var view: Dictionary=vc.duplicate(true)
        for n in [1,v]:
            var g: String=str(int(gears[str(n)]["gear"]));cfg["Fabaos"][g]=n;view["Fabaos"][g]=gears[str(n)]["config"]
        if not ck(first!=gear and int(ally["m_pos"])==1 and int(report["m_rounds"][1][0]["m_fighter_pos"])==0 and int(report["m_rounds"][1][0]["m_action_type"])==2,tag+"_FIXTURE"):return
        var ok: bool=scene.call("_open_t7d3_report_preview",report,cfg,view,"PVC")
        if ok:page=scene.get("native_page_layer") as Control
        var portrait_ok: bool=false
        if ok and is_instance_valid(page):
            var rows: Dictionary=page.call("damage_report_d1")["rows"]
            portrait_ok=rows.has("0") and rows.has("1")
            if portrait_ok:
                for pos in ["0","1"]:
                    portrait_ok=portrait_ok and str(rows[pos]["loaded"])=="res://legacy_res/Cards/fight/152202002_0.png" and str(rows[pos]["portrait"])=="Res/Cards/fight/152202002_0.png" and int(rows[pos]["state"])==1
                print("93D7L7E2R2CH_PORTRAIT_BOUND ",JSON.stringify({"0":rows["0"]["portrait"],"1":rows["1"]["portrait"],"loaded":portrait_ok}))
        if not ck(ok and is_instance_valid(page) and page.name=="UIFight" and scene.get("_fight_result_owner_k7")==page and portrait_ok,tag+"_OPEN"):return
        ok=page.call("configure_order_f1") and page.call("configure_buff_g") and page.call("configure_float_d") and page.call("configure_normal_o1") and page.call("configure_cast_e2")
        if not ck(ok and same(hp_now(),{"0":100,"1":100,"6":100}),tag+"_CONFIG"):return
        if not ck(page.call("start_dispatch_i",art,comp,docs) and page.is_processing(),tag+"_START"):return
        var seen: Dictionary={"1":[],"2":[]};var paired: Array=[];var looped: bool=false;var broken: bool=false;var run: Dictionary={};var first_ids: Dictionary={};var changed: bool=false
        for i in range(3500):
            await process_frame
            run=page.call("dispatch_report_i")
            var presentation: Dictionary=page.call("shield_overlay_report_e4")
            var cast: Dictionary=presentation["cast"];var rec: Dictionary=presentation["receiver_art"]
            if not cast.is_empty():
                var ticket: String=str(int(cast["ticket"]))
                if seen.has(ticket):
                    for j in rec:
                        for leaf in rec[j]["frames"]:
                            if leaf["visible"] and not str(leaf["frame"]).is_empty() and not seen[ticket].has(j):seen[ticket].append(j)
                    if rec.size()==2 and not paired.has(ticket):
                        var rows: Dictionary=page.get("_receive_e2");var n1: Control=rows["1"]["root"];var n2: Control=rows["2"]["root"]
                        if n1.get_parent()==page.get("_cells")["0"] and n2.get_parent()==page.get("_cells")["1"] and n1!=n2:paired.append(ticket)
            var sr: Dictionary=page.call("status_report_e");var receipts: Array=page.call("shield_multi_receipts_r2b")
            if sr["shields"].size()==2 and sr["shields"].has("0") and sr["shields"].has("1"):
                if receipts.size()==2:
                    first_ids={"0":sr["shields"]["0"]["instance"],"1":sr["shields"]["1"]["instance"]}
                    looped=looped or float(sr["shields"]["0"]["frame"])>0.0
                if receipts.size()==4 and first_ids.size()==2:
                    changed=changed or (first_ids["0"]!=sr["shields"]["0"]["instance"] and first_ids["1"]!=sr["shields"]["1"]["instance"] and int(sr["shields"]["0"]["type"])==typ and int(sr["shields"]["1"]["type"])==typ)
            if sr["breaks"].has("0"):broken=true
            if run["done"] or not str(run["fault"]).is_empty():break
        if not ck(run.get("done",false) and run.get("fault","")=="" and snap()["phase"]=="PLAYBACK_COMPLETE" and not page.is_processing(),tag+"_COMPLETE"):return
        seen["1"].sort();seen["2"].sort();paired.sort()
        if not ck(same(seen,{"1":["1","2"],"2":["1","2"]}) and same(paired,["1","2"]),tag+"_RECEIVER_ART"):return
        var receipts: Array=page.call("shield_multi_receipts_r2b")
        if not ck(receipts.size()==4 and looped and changed,tag+"_REPLACE"):return
        var sr: Dictionary=page.call("status_report_e");var rt: Dictionary=snap()["clock"]["runtime"]
        if not ck(broken and not sr["shields"].has("0") and sr["shields"].has("1") and int(sr["shields"]["1"]["type"])==typ and sr["history"].size()==5,tag+"_BREAK_ISOLATED"):return
        var stacks: Dictionary={"0":rt["stacks"]["0"]["stacks"]["SSDisableAttack"],"1":rt["stacks"]["1"]["stacks"]["SSDisableAttack"]}
        var want_stack: Array=[] if v==3 else [first]
        var trigger_events: Array=[];var positive_hp: bool=false
        for ev in rt["events"]:
            if ev["kind"] in ["status_trigger","status_pop"]:trigger_events.append(ev.duplicate(true))
            if ev["kind"]=="hp" and int(ev["value"])>0:positive_hp=true
        if not ck(same(trigger_events,[{"kind":"status_trigger","pos":0,"value":gear},{"kind":"status_pop","pos":0,"value":trigger_rows.size()}]),tag+"_TRIGGER_ORDER"):return
        if not ck(not positive_hp,tag+"_NO_RECRUIT"):return
        if not ck(same(stacks,{"0":want_stack,"1":[first,gear]}) and same(hp_now(),{"0":final_hp,"1":100,"6":0}) and run["checkpoints"].size()==4 and int(run["checkpoints"][0]["gear_finishes"])==1 and int(run["checkpoints"][1]["gear_finishes"])==1,tag+"_STACK_GEAR_HP"):return
        var releases: Array=page.call("shield_visual_receipts_r2")
        if not ck(releases.size()==2 and releases[0]["restored"] and releases[1]["restored"] and releases[0]["released"] and releases[1]["released"] and not snap()["settlement_authorized"] and not run["default_player_admitted"],tag+"_RELEASE_FENCE"):return
        var audio: Dictionary=page.call("prepare_shield_close_r2")
        if not ck(int(audio["playing"])==0 and int(audio["streams"])==0 and int(audio["cast_frames"])==0 and int(audio["status_frames"])==0,tag+"_AUDIO"):return
        witness[str(v)]={"receipts":receipts,"seen":seen,"paired":paired,"looped":looped,"changed":changed,"broken":broken,"survivor_type":int(sr["shields"]["1"]["type"]),"history":sr["history"],"stacks":stacks,"trigger_events":trigger_events,"positive_hp":positive_hp,"hp":hp_now(),"checkpoints":run["checkpoints"],"releases":releases,"audio":{"playing":audio["playing"],"streams":audio["streams"]},"settlement_authorized":false}
        OS.delay_msec(350);await process_frame
        scene.call("_close_native_page");await process_frame;await process_frame
        OS.delay_msec(350);await process_frame
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null and same(shell(),initial_shell),tag+"_CLOSE"):return
    var out: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E2I_WITNESS"),FileAccess.WRITE)
    if out==null:finish(2);return
    out.store_string(JSON.stringify(witness));out.close();print("93D7L7E2R2C_PASS checks="+str(checks));finish(0)
