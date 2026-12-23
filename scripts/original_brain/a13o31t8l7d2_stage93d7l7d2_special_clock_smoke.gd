extends SceneTree
const Project=preload("res://scripts/original_brain/original_battle_stun_break_projection_stage93d7l7d.gd")
const Clock=preload("res://scripts/original_brain/original_battle_special_clock_stage93d7l7d2.gd")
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
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7L7D2_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0:print("93D7L7D2_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        if is_instance_valid(page):
            print("93D7L7D2_DETAIL FAILURE ",tag," snapshot=",JSON.stringify(page.call("snapshot"))," marks=",JSON.stringify(page.call("order_report_f1")["history"]))
        push_error("93D7L7D2_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L7D2_CHECK_PASS "+tag);return true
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
    return im!=null and not im.is_empty() and im.save_png(OS.get_environment("JN_O13_T8L7D2_SHOTS").path_join(name_s+".png"))==OK
# Only the existing renderer's clock may mutate the detached fighter state.
# No call to settlement, preview_advance, preview_finish or direct HP writes.
func hp_now() -> Dictionary:
    var hp: Dictionary={}
    for row in page.call("_runtime")["fighter"]["fighters"]:
        hp[str(int(row["data"]["m_pos"]))]=int(row["data"]["m_hp"])
    return hp
func hp_bars_match(hp: Dictionary,initial: Dictionary) -> bool:
    var rows: Dictionary=page.call("view_report")["rows"]
    if rows.size()!=hp.size():return false
    for k in hp:
        if not rows.has(k) or absf(float(rows[k]["hp"])-float(hp[k])*100.0/float(initial[k]))>0.001:return false
    return true
func hp_events() -> Array:
    var out: Array=[]
    for e in page.call("float_report_d")["history"]:
        out.append({"pos":int(e["pos"]),"value":int(e["value"]),"critical":e["critical"],"kind":e["kind"],"font":e["font"]})
    return out
func snapshot_now() -> Dictionary:return page.call("snapshot")
func ordered_marks(start: int) -> Array:
    var rows: Array=[]
    for e in page.call("order_report_f1")["history"].slice(start):
        if e["kind"]=="effect" and e["value"] in ["pojia","dingshen"]:
            var row: Dictionary={"pos":int(e["pos"]),"kind":e["value"]}
            if not rows.has(row):rows.append(row)
    return rows
func visible_art(tree: String) -> bool:
    for l in page.call("art_report_f2")["layers"]:
        if l["tree"]!=tree:continue
        for leaf in l["leaves"]:
            if leaf["visible"] and not str(leaf["frame"]).is_empty():return true
    return false
func advance_to(clock: RefCounted,target: float) -> bool:
    for i in range(600):
        var r: Dictionary=clock.call("report_local")
        if float(r["frame"])>=target:return true
        if not clock.call("advance_frames",minf(1.0,target-float(r["frame"]))):return false
    return false
func _run() -> void:
    visual=OS.get_environment("JN_O13_T8L7D2_VISUAL")=="1"
    var p: RefCounted=Project.new()
    OS.set_environment("JN_O13_T8L7D_EXPLICIT_TEST","0")
    if not ck(p.call("project_d","STUN_MIXED","LOCAL_STUN_BREAK_PROJECTION_V1").get("reason")=="READ_SCOPE","DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8L7D_EXPLICIT_TEST","1")
    var actual: Dictionary=data("JN_O13_T8L7D2_ACTUAL")["results"]
    var oracle: Dictionary=data("JN_O13_T8L7D2_EXPECTED")
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("_a5_ui_account")==null and scene.call("_result_entry_available_k7"),"FORMAL_MAIN_UNBOUND"):return
    var initial_shell: Array=shell();var witness: Dictionary={}
    for tag in oracle:
        var v: Dictionary=p.call("project_d",tag,"LOCAL_STUN_BREAK_PROJECTION_V1");var ex: Dictionary=oracle[tag]
        var decoded: Dictionary=Parser.parse_report(v.get("wire",""))
        if not ck(same(v,actual[tag]) and same(decoded,v["decoded"]) and v["wire"]==ex["wire"],tag+"_FRESH_WIRE"):return
        var ok: bool=scene.call("_open_t7d3_report_preview",decoded["report"].duplicate(true),config.duplicate(true),vc.duplicate(true),"PVC")
        if ok:page=scene.get("native_page_layer") as Control
        if not ck(ok and is_instance_valid(page) and page.name=="UIFight" and page.get_parent()==scene and scene.get("_fight_result_owner_k7")==page and page.get_meta("result_entry_route_k7","")=="REPORT_PREVIEW",tag+"_NATIVE_OWNER"):return
        page.set_process(false)
        ok=page.call("configure_order_f1") and page.call("configure_art_f2") and page.call("configure_buff_g") and page.call("configure_float_d")
        if not ck(ok and page.call("art_report_f2")["atlas_count"]==240 and page.call("buff_report_g")["atlas_count"]==42 and page.call("float_report_d")["fonts"]==3 and same(hp_now(),ex["initial_hp"]),tag+"_ART_CONFIG"):return
        if not ck(page.call("preview_intro") and snapshot_now()["phase"]=="ROUND_READY",tag+"_INTRO"):return
        var checkpoints: Array=[];var receiver_witness: Array=[];var mark_witness: Array=[];var all_hurts: Array=[];var cast_count: int=0;var clocks: Array=[]
        for a in ex["actions"]:
            var label: String=tag+"_A"+str(int(a["ticket"]))
            var prior_buff: Dictionary=page.call("buff_report_g")["buffs"].get(a["actor"],{})
            var before_hp: Dictionary=hp_now();var start_hurt: int=hp_events().size();var start_mark: int=page.call("order_report_f1")["history"].size()
            # Existing driver owns all state. Advance round/action boundaries only.
            for j in range(8):
                if snapshot_now()["phase"]=="ACTIVE":break
                if not page.call("step_order_f1"):finish(2);return
            var s: Dictionary=snapshot_now();var ticket: int=int(s["ticket"]);var active: Dictionary=s["clock"]["active"]
            var typ: int=int(a["type"]);var route: Dictionary=active["route"]
            var actual_action: Dictionary=s["clock"]["runtime"]["active"]["action"]
            var trigger_ok: bool=actual_action["m_action_data"].get("m_triggers",[]).size()==int(a["trigger_count"])
            var route_ok: bool=s["phase"]=="ACTIVE" and ticket==int(a["ticket"]) and int(s["round"])==int(a["round"]) and int(actual_action["m_action_type"])==typ and str(int(actual_action["m_fighter_pos"]))==a["actor"] and same(active["targets"],a["targets"]) and trigger_ok and same(hp_now(),before_hp)
            if prior_buff.get("kind","")=="dingshen":
                route_ok=route_ok and not page.call("buff_report_g")["buffs"].has(a["actor"])
                var cleared: bool=false
                for b in page.call("buff_report_g")["history"]:
                    if b["op"]=="remove" and int(b["pos"])==int(a["actor"]) and b["kind"]=="dingshen" and b.get("reason","")=="action_begin":cleared=true
                route_ok=route_ok and cleared
            if typ!=2:
                route_ok=route_ok and s["mode"]=="OBSERVED" and route["cast"]==a["route"]["cast"] and route["receiver"]==a["route"]["receiver"] and int(route["variant"])==4 and not route["root_clock_supported"] and same(active["policy"],a["route"]["receiver_policy"]) and int(page.call("_row_b",a["actor"]).get("index",0))==int(a["index"])
            else:route_ok=route_ok and s["mode"]=="CLOCK"
            print("93D7L7D2_DETAIL ROUTE ",label," ",JSON.stringify({"mode":s["mode"],"targets":active["targets"],"route":route,"expected_targets":a["targets"]}))
            if not ck(route_ok,label+"_ROUTE"):return
            if typ!=2:
                cast_count+=1
                var clock: RefCounted=Clock.new()
                var before: Dictionary=snapshot_now()
                OS.set_environment("JN_O13_T8L7D2_EXPLICIT_TEST","0")
                ok=not clock.call("begin_local",page,ticket)
                OS.set_environment("JN_O13_T8L7D2_EXPLICIT_TEST","1")
                ok=ok and not clock.call("begin_local",page,ticket+1) and clock.call("begin_local",page,ticket) and not clock.call("begin_local",page,ticket)
                ok=ok and not clock.call("advance_frames",0.0) and not clock.call("advance_frames",-1.0) and not clock.call("advance_frames",2.0)
                for spec in a["layers"]:
                    ok=ok and advance_to(clock,float(spec["sample"])) and visible_art(spec["tree"])
                    var anchors: Array=[]
                    for l in page.call("art_report_f2")["layers"]:
                        if l["tree"]==spec["tree"]:anchors.append(int(l["pos"]))
                    ok=ok and same(anchors,a["targets"] if spec["anchor"]=="target" else [int(a["actor"])])
                if not ck(ok and same(before,snapshot_now()),label+"_ART_BINDINGS"):return
                if not await shot(label+"_Art"):finish(2);return
                var dur: float=float(a["duration"])
                ok=advance_to(clock,dur*0.95) and same(before,snapshot_now())
                ok=ok and advance_to(clock,dur*0.96) and int(clock.call("report_local")["cursor"])==2
                ok=ok and advance_to(clock,dur*0.99) and int(clock.call("report_local")["cursor"])==3
                if not ck(ok and same(hp_now(),a["hp"]) and same(hp_events().slice(start_hurt),a["hurts"]),label+"_ROOT_EVENTS"):return
                var marks: Array=ordered_marks(start_mark);var buff: Dictionary=page.call("buff_report_g")["buffs"]
                ok=same(marks,a["marks"]) and page.call("tick_float_d",0.05)
                for m in marks:
                    var found: bool=false
                    for e in page.call("order_report_f1")["effects"]:
                        if e["pos"]==m["pos"] and e["effect"]==m["kind"] and e["visible"] and e["texture_bound"]:found=true
                    ok=ok and found
                    if m["kind"]=="dingshen":ok=ok and buff.get(str(int(m["pos"])),{}).get("kind","")=="dingshen"
                if not ck(ok,label+"_MARKS"):return
                mark_witness.append({"ticket":ticket,"marks":marks})
                if not await shot(label+"_Hurt"):finish(2);return
                var ending: float=float(clock.call("report_local")["end"])
                ok=advance_to(clock,dur)
                if ending>dur:
                    ok=ok and snapshot_now()["phase"]=="ACTIVE" and not clock.call("report_local")["done"] and advance_to(clock,ending-1.0) and snapshot_now()["phase"]=="ACTIVE" and not clock.call("report_local")["done"]
                    ok=ok and advance_to(clock,ending)
                var report: Dictionary=clock.call("report_local");var entered: Array=[]
                for ev in report["trace"]:
                    if ev["kind"]=="enter":entered.append(int(ev["index"]))
                if not ck(ok and report["done"] and not report["fault"] and report["root_done"] and not report["native_receiver_end_certified"] and not clock.call("advance_frames",1.0) and same(hp_now(),a["hp"]),label+"_LOCAL_CLOCK_COMPLETE"):return
                receiver_witness.append({"ticket":ticket,"indices":entered,"targets":active["targets"].duplicate()})
                clocks.append(report)
                var row: Dictionary=page.call("_row_b",a["actor"])
                if not ck(int(row.get("index",0))==int(a["next_index"]) and not page.call("art_report_f2")["active"],label+"_GEAR_ONCE"):return
            else:
                ok=page.call("preview_advance",ticket,1.0) and page.call("preview_finish",ticket)
                page.call("sync_order_f1")
                if not ck(ok,label+"_CLOCK_CONSUMER"):return
            var hurts: Array=hp_events().slice(start_hurt)
            if not ck(same(hp_now(),a["hp"]) and hp_bars_match(hp_now(),ex["initial_hp"]) and same(hurts,a["hurts"]),label+"_HP_PARITY"):return
            checkpoints.append({"ticket":ticket,"hp":hp_now()});all_hurts.append_array(hurts)
            if not page.call("tick_float_d",1.0):finish(2);return
            await process_frame
        for j in range(8):
            if snapshot_now()["phase"]=="TAIL":break
            if not page.call("step_order_f1"):finish(2);return
        var ok_tail: bool=page.call("preview_tail",1.2)
        var ss: Dictionary=snapshot_now();var rt: Dictionary=ss["clock"]["runtime"];var deaths: Array=[];var valid: bool=true
        for e in rt["events"]:
            if e["kind"]=="death":deaths.append(int(e["pos"]))
        for k in ex["final_hp"]:
            valid=valid and rt["dead"][k]==(int(ex["final_hp"][k])==0) and page.call("view_report")["rows"][k]["visible"]==(int(ex["final_hp"][k])>0)
        if not ck(same(hp_now(),ex["final_hp"]) and same(all_hurts,ex["hurts"]) and same(deaths,ex["deaths"]) and valid,tag+"_FINAL_HP"):return
        var begins: Array=[];var ends: Array=[];var rounds: Array=[];var round_ends: Array=[]
        for e in ss["trace"]:
            if e["kind"]=="action_begin":begins.append({"ticket":int(e["ticket"]),"type":int(e["type"]),"round":int(e["round"]),"pos":str(int(e["pos"])),"mode":e["mode"]})
            if e["kind"]=="action_end":ends.append(int(e["ticket"]))
            if e["kind"]=="round_begin":rounds.append(int(e["round"]))
            if e["kind"]=="round_end":round_ends.append(int(e["round"]))
        var eb: Array=[];var ee: Array=[];var er: Array=[]
        for a in ex["actions"]:
            eb.append({"ticket":int(a["ticket"]),"type":int(a["type"]),"round":int(a["round"]),"pos":a["actor"],"mode":"CLOCK" if int(a["type"])==2 else "OBSERVED"});ee.append(int(a["ticket"]))
        for j in range(1,int(ex["rounds"])+1):er.append(j)
        if not ck(ok_tail and ss["phase"]=="PLAYBACK_COMPLETE" and same(begins,eb) and same(ends,ee) and same(rounds,er) and same(round_ends,er) and cast_count==int(v["cast_count"]),tag+"_TRACE"):return
        if not ck(not ss["settlement_authorized"] and not v["settlement_authorized"] and not v["combat_authorized"] and not v["trusted_report_bound"] and not v["published"] and not page.call("art_report_f2")["native_receiver_end_certified"] and scene.get("_a5_ui_account")==null and not is_instance_valid(page.get("_result_panel_d3")) and not page.get("_drop_ready_d2"),tag+"_NO_SETTLEMENT"):return
        if not await shot(tag+"_Final"):finish(2);return
        witness[tag]={"wire":v["wire"],"actions":checkpoints,"marks":mark_witness,"receivers":receiver_witness,"hurts":all_hurts,"deaths":deaths,"final_hp":hp_now(),"phase":ss["phase"],"clocks":clocks,"native_receiver_end_certified":false,"settlement_authorized":false}
        scene.call("_close_native_page");await process_frame;await process_frame
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null and scene.call("_result_entry_available_k7") and same(initial_shell,shell()),tag+"_CLOSE_RESTORE"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7D2_WITNESS"),FileAccess.WRITE)
    if f==null:finish(2);return
    f.store_string(JSON.stringify(witness));f.close()
    if not ck(FileAccess.file_exists(OS.get_environment("JN_O13_T8L7D2_WITNESS")),"WITNESS_WRITTEN"):return
    print("93D7L7D2_PASS checks="+str(checks));finish(0)
