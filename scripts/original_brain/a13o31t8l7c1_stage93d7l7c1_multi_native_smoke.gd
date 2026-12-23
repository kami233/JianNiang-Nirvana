extends SceneTree
const Project=preload("res://scripts/original_brain/original_battle_multi_target_projection_stage93d7l7c.gd")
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
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7L7C1_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0:print("93D7L7C1_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:push_error("93D7L7C1_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L7C1_CHECK_PASS "+tag);return true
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
    return im!=null and not im.is_empty() and im.save_png(OS.get_environment("JN_O13_T8L7C1_SHOTS").path_join(name_s+".png"))==OK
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
func advance_clock(dt: float) -> bool:
    # Float labels have their own inherited presentation clock, not a second HP consumer.
    return page.call("tick_float_d",dt) and page.call("advance_motion_b",dt)
func hp_events() -> Array:
    var out: Array=[]
    for e in page.call("float_report_d")["history"]:
        out.append({"pos":int(e["pos"]),"value":int(e["value"]),"critical":e["critical"],"kind":e["kind"],"font":e["font"]})
    return out
func _run() -> void:
    visual=OS.get_environment("JN_O13_T8L7C1_VISUAL")=="1"
    var p: RefCounted=Project.new()
    OS.set_environment("JN_O13_T8L7C_EXPLICIT_TEST","0")
    if not ck(p.call("project_c","AIR_MIXED","LOCAL_MULTI_TARGET_TRIAL_V1").get("reason")=="READ_SCOPE","DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8L7C_EXPLICIT_TEST","1")
    var expected: Dictionary=data("JN_O13_T8L7C1_ACTUAL")["results"]
    var oracle: Dictionary=data("JN_O13_T8L7C1_EXPECTED")
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    var motion: Dictionary=data("JN_O13_T7B_MOTION")["tracks"];var docs: Dictionary=data("JN_O13_T7B_TIMELINE")["documents"]
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("_a5_ui_account")==null and scene.call("_result_entry_available_k7"),"FORMAL_MAIN_UNBOUND"):return
    var initial_shell: Array=shell();var witness: Dictionary={}
    for tag in ["AIR_MIXED","GUN_LV2_WIPE","GUN_ZS_REPEAT","GUN_ZS_LOSS","AIR_CRITICAL"]:
        var v: Dictionary=p.call("project_c",tag,"LOCAL_MULTI_TARGET_TRIAL_V1")
        var decoded: Dictionary=Parser.parse_report(v.get("wire",""));var ex: Dictionary=oracle[tag]
        if not ck(same(v,expected[tag]) and same(decoded,v["decoded"]) and v["wire"]==ex["wire"],tag+"_FRESH_WIRE"):return
        var report: Dictionary=decoded["report"].duplicate(true)
        var ok: bool=scene.call("_open_t7d3_report_preview",report,config.duplicate(true),vc.duplicate(true),"PVC")
        if ok:page=scene.get("native_page_layer") as Control
        if not ck(ok and is_instance_valid(page) and page.name=="UIFight" and page.get_parent()==scene and page.get_meta("result_entry_route_k7","")=="REPORT_PREVIEW" and scene.get("_fight_result_owner_k7")==page,tag+"_NATIVE_OWNER"):return
        page.set_process(false)
        ok=page.call("configure_motion_b",motion,docs) and page.call("configure_order_f1") and page.call("configure_float_d")
        if not ck(ok and page.call("equipment_report")["equipment_ready"] and page.call("aircraft_report_d")["aircraft_ready"] and same(hp_now(),ex["initial_hp"]),tag+"_CLOCK_CONFIG"):return
        for i in range(200):
            if page.get("_phase_b")!="ENTRY_MOTION":break
            if not advance_clock(0.05):finish(2);return
            if i%12==0:await process_frame
        ok=page.get("_phase_b")=="ENTRY_READY" and page.call("begin_chuji_b1")
        if ok:
            for i in range(30):
                if not advance_clock(0.05):ok=false;break
                if i%12==0:await process_frame
        ok=ok and page.call("start_replay_b")
        if not ck(ok and page.call("effects_report_b1")["intro_done"] and same(hp_now(),ex["initial_hp"]),tag+"_INTRO_COMPLETE"):return
        var checkpoints: Array=[];var casts: Array=[];var consumed: Array=[];var effect_tickets: Array=[];var banner_tickets: Array=[];var loop_ok: bool=true;var steps: int=0;var receiver_tickets: Array=[];var live_hurts: Array=[];var critical_seen: Array=[]
        for i in range(10000):
            if page.get("_phase_b")=="COMPLETE":break
            steps+=1
            if not advance_clock(1.0/60.0):loop_ok=false;break
            var ar: Dictionary=page.call("aircraft_report_d");var act: Dictionary=ar["active"]
            if not act.is_empty() and ar["equipment"]!="" and float(act["frame"])>=34.0 and not banner_tickets.has(int(act["ticket"])):
                var banner: Dictionary=ar["banner"];var banner_rows: Dictionary=banner.get("rows",{})
                var br: Dictionary=page.call("_row_b",act["caster"]);var bi: int=int(br.get("index",0))
                if bi<1:loop_ok=false;break
                var bg: int=int(br["data"]["m_fabaos"][bi-1]["m_fabao_id"])
                var bn: String=vc["Fabaos"][str(bg)]["name"]
                var bok: bool=banner.get("visible",false) and banner.get("name","")==bn and int(banner.get("gear",0))==bg and int(banner.get("ticket",0))==int(act["ticket"]) and banner.get("mask_bound",false)
                for id in ["idShenguang_wuqi_zi1","idShenguang_wuqi_zi2"]:
                    var label_row: Dictionary=banner_rows.get(id,{})
                    bok=bok and label_row.get("visible",false) and label_row.get("text","")==bn and float(label_row.get("alpha",0))>0.85
                for id in ["idRenwu_putong","idRenwu_putong1","idRenwu_putong2"]:
                    var portrait_row: Dictionary=banner_rows.get(id,{})
                    bok=bok and portrait_row.get("visible",false) and portrait_row.get("texture",false) and portrait_row.get("clipped",false) and portrait_row.get("shader",false)
                if not bok:print("93D7L7C1_DETAIL BANNER ",tag," ",JSON.stringify(banner));loop_ok=false;break
                banner_tickets.append(int(act["ticket"]))
            if not act.is_empty() and ar["equipment"]!="" and float(act["frame"])>=66.0 and casts.size()<ex["casts"].size():
                var ec: Dictionary=ex["casts"][casts.size()]
                if int(act["ticket"])==int(ec["ticket"]):
                    var row: Dictionary=page.call("_row_b",act["caster"]);var idx: int=int(row.get("index",0))
                    if idx<1:loop_ok=false;break
                    var gear: int=int(row["data"]["m_fabaos"][idx-1]["m_fabao_id"])
                    var tex: Texture2D=page.get("_portrait_tex_a");var path: String=page.get("_portrait_path_l7a")
                    var rows: Array=[];var name_s: String=""
                    if ar["equipment"]=="TLJianpao_D1":
                        var overlay: Dictionary=page.get("_overlay_a");name_s=overlay.get("name","")
                        for r in overlay["rows"]:
                            if r["kind"]=="portrait":rows.append(r)
                    else:
                        rows=page.get("_advanced_portrait_b")["rows"];name_s=page.get("_banner_c1c").get("name","")
                    var shown: bool=false;var identity: bool=tex!=null and tex.resource_path=="res://legacy_res/"+path.trim_prefix("Res/") and name_s==vc["Fabaos"][str(gear)]["name"]
                    for r in rows:
                        var node: TextureRect=r["node"] as TextureRect
                        identity=identity and node!=null and node.texture==tex
                        if node!=null and node.is_visible_in_tree():shown=true
                    var c: Dictionary={"ticket":int(act["ticket"]),"gear":gear,"index":idx,"portrait":path,"route":ar["equipment"]}
                    if not identity or not shown or not same(c,ec) or not same(row["data"]["m_fabaos"],ex["queue"][act["caster"]]):
                        print("93D7L7C1_DETAIL CAST ",tag," ",JSON.stringify(c)," shown=",shown," identity=",identity);loop_ok=false;break
                    casts.append(c)
                    if not await shot(tag+"_Cast"+str(casts.size())):finish(2);return
            if not act.is_empty() and ar["equipment"]!="" and not effect_tickets.has(int(act["ticket"])):
                var effect_frame: float=90.0 if ar["equipment"]=="TLFeiji_ZS" else 94.0
                if float(act["frame"])>=effect_frame:
                    var source_s: String={"TLJianpao_LV2":"TLJianpao_LV2_shifang","TLJianpao_ZS":"TLZS_jianpao_shifang","TLFeiji_ZS":"TLZS_feiji_shifang"}.get(ar["equipment"],"")
                    var found: bool=false
                    for layer in act["layers"]:
                        if layer["source"]==source_s:
                            for leaf in layer["leaves"]:
                                if leaf["visible"] and not str(leaf["frame"]).is_empty():found=true
                    if not found:print("93D7L7C1_DETAIL EFFECT ",tag," ",act["ticket"]);loop_ok=false;break
                    effect_tickets.append(int(act["ticket"]))
            if not act.is_empty() and ar["equipment"]!="" and float(act["frame"])>=110.0 and not receiver_tickets.has(int(act["ticket"])):
                var ea: Dictionary=ex["actions"][int(act["ticket"])-1]
                var targets: Array=ea["targets"]
                var anchors: Array=[];var receiver_ok: bool=same(act["targets"],targets)
                if ar["equipment"]=="TLFeiji_ZS":
                    var centers: Array=[]
                    for rr in ar["aircraft"]["receiver_rows"]:
                        anchors.append(int(rr["pos"]))
                        receiver_ok=receiver_ok and rr["active"] and not centers.has(rr["center"])
                        centers.append(rr["center"])
                else:
                    var source_s: String={"TLJianpao_LV2":"TLJianpao_LV2_shouji","TLJianpao_ZS":"TLZS_jianpao_shouji"}.get(ar["equipment"],"")
                    for layer in act["layers"]:
                        if layer["source"]==source_s:anchors.append(int(layer["anchor"]))
                if not receiver_ok or not same(anchors,targets):
                    print("93D7L7C1_DETAIL RECEIVERS ",tag," actual=",JSON.stringify(anchors)," expected=",JSON.stringify(targets));loop_ok=false;break
                receiver_tickets.append(int(act["ticket"]))
                if not await shot(tag+"_Receivers"+str(receiver_tickets.size())):finish(2);return
            var current_hurts: Array=hp_events()
            if current_hurts.size()>live_hurts.size():
                var floats: Dictionary=page.call("float_report_d")
                for j in range(live_hurts.size(),current_hurts.size()):
                    var ev: Dictionary=current_hurts[j];var found_float: bool=false
                    for pool_row in floats["pool"]:
                        if int(pool_row["pos"])==ev["pos"] and int(pool_row["value"])==ev["value"] and pool_row["critical"]==ev["critical"] and pool_row["visible"] and pool_row["bound"] and float(pool_row["base"])==(1.8 if ev["critical"] else 1.0):found_float=true
                    if not found_float:
                        print("93D7L7C1_DETAIL LIVE_FLOAT ",tag," ev=",JSON.stringify(ev)," pool=",JSON.stringify(floats["pool"]));loop_ok=false;break
                    if ev["critical"]:
                        var found_critical: bool=false
                        for ce in floats["critical_effects"]:
                            if int(ce["pos"])==ev["pos"] and ce["visible"] and ce["texture_bound"]:found_critical=true
                        if not found_critical:
                            print("93D7L7C1_DETAIL CRITICAL ",tag," ev=",JSON.stringify(ev)," effects=",JSON.stringify(floats["critical_effects"]));loop_ok=false;break
                        critical_seen.append(ev["pos"])
                    live_hurts.append(ev)
                if not loop_ok:break
                if tag=="AIR_CRITICAL" and not critical_seen.is_empty() and live_hurts.size()==2:
                    if not await shot(tag+"_Critical"):finish(2);return
            var hist: Array=page.get("_normal_history_c")
            if hist.size()>checkpoints.size():
                if hist.size()!=checkpoints.size()+1:loop_ok=false;break
                var a: Dictionary=hist.back();var d: Dictionary=page.call("snapshot");var hp: Dictionary=hp_now()
                if checkpoints.size()>=ex["actions"].size() or not hp_bars_match(hp,ex["initial_hp"]):loop_ok=false;break
                var typ: int=2
                if not page.get("_equipment_history").is_empty() and int(page.get("_equipment_history").back()["ticket"])==int(a["ticket"]):
                    typ=3
                    var row: Dictionary=page.call("_row_b",a["caster"]);var next_index: int=int(row.get("index",0));var expected_index: int=0
                    for ec in ex["casts"]:
                        if ec["ticket"]==a["ticket"] and int(ec["index"])<ex["queue"][a["caster"]].size():expected_index=int(ec["index"])+1
                    if next_index!=expected_index:loop_ok=false;break
                    consumed.append({"ticket":int(a["ticket"]),"next_index":next_index})
                checkpoints.append({"round":int(d["round"]),"caster":str(a["caster"]),"targets":a["targets"].duplicate(),"variant":int(a["variant"]),"ticket":int(a["ticket"]),"type":typ,"hp":hp})
            if i%30==0:await process_frame
        var nr: Dictionary=page.call("equipment_report");var dr: Dictionary=nr["motion"]["driver"];var rt: Dictionary=dr["clock"]["runtime"]
        print("93D7L7C1_DETAIL ",tag," casts=",JSON.stringify(casts)," checkpoints=",JSON.stringify(checkpoints)," phase=",nr["motion"]["phase"]," fault=",nr["motion"]["fault"])
        var cast_tickets: Array=[]
        for c in ex["casts"]:cast_tickets.append(int(c["ticket"]))
        if not ck(same(banner_tickets,cast_tickets),tag+"_BANNER_BINDINGS"):return
        if not ck(same(casts,ex["casts"]) and same(effect_tickets,cast_tickets),tag+"_CAST_BINDINGS"):return
        if not ck(same(receiver_tickets,cast_tickets),tag+"_RECEIVER_BINDINGS"):return
        if not ck(loop_ok and same(checkpoints,ex["actions"]),tag+"_ACTION_HP_PARITY"):return
        var equipment: Array=nr["equipment_history"];var queue_ok: bool=equipment.size()==casts.size() and consumed.size()==casts.size()
        for c in casts:
            if not queue_ok:break
            var ea: Dictionary=ex["actions"][int(c["ticket"])-1];var eqr: Dictionary=equipment[casts.find(c)]
            queue_ok=queue_ok and int(eqr["ticket"])==int(c["ticket"]) and eqr["source"]==c["route"] and same(eqr["targets"],ea["targets"])
        for k in ex["queue"]:queue_ok=queue_ok and not page.call("_row_b",k).has("index")
        if not ck(queue_ok,tag+"_GEAR_QUEUE_CONSUMED"):return
        var rounds: Array=[];var round_ends: Array=[];var begins: Array=[];var ends: Array=[]
        for e in dr["trace"]:
            if e["kind"]=="round_begin":rounds.append(int(e["round"]))
            if e["kind"]=="round_end":round_ends.append(int(e["round"]))
            if e["kind"]=="action_begin":begins.append({"round":int(e["round"]),"caster":str(int(e["pos"])),"variant":int(e["variant"]),"ticket":int(e["ticket"]),"mode":e["mode"],"type":int(e["type"])})
            if e["kind"]=="action_end":ends.append(int(e["ticket"]))
        var expect_rounds: Array=[];var expect_begins: Array=[];var expect_ends: Array=[]
        for i in range(1,int(ex["rounds"])+1):expect_rounds.append(i)
        for a in ex["actions"]:
            expect_begins.append({"round":int(a["round"]),"caster":a["caster"],"variant":int(a["variant"]),"ticket":int(a["ticket"]),"mode":"CLOCK","type":int(a["type"])});expect_ends.append(int(a["ticket"]))
        if not ck(same(rounds,expect_rounds) and same(round_ends,expect_rounds) and same(begins,expect_begins) and same(ends,expect_ends),tag+"_ROUND_ACTION_ORDER"):return
        var hurts: Array=hp_events();var events: Array=[];var deaths: Array=[]
        for e in rt["events"]:
            if e["kind"]=="hp":events.append({"pos":int(e["pos"]),"value":int(e["value"]),"critical":int(e.get("critical",0))==1,"kind":"hp","font":"red"})
            if e["kind"]=="death":deaths.append(int(e["pos"]))
        if not ck(same(hurts,ex["hurts"]) and same(events,ex["hurts"]),tag+"_FLOAT_EVENT_PARITY"):return
        if not ck(same(live_hurts,ex["hurts"]) and same(critical_seen,ex["critical_positions"]),tag+"_LIVE_FLOAT_CRITICAL"):return
        var final_hp: Dictionary=hp_now();var view: Dictionary=page.call("view_report");var dead_ok: bool=true
        for k in final_hp:
            var dead: bool=final_hp[k]==0
            dead_ok=dead_ok and rt["dead"][k]==dead and view["rows"][k]["visible"]!=dead
        if not ck(same(final_hp,ex["final_hp"]) and same(deaths,ex["deaths"]) and dead_ok and hp_bars_match(final_hp,ex["initial_hp"]) and int(page.call("outer_report_b2")["death_sound_requests"])==deaths.size(),tag+"_DEATH_AND_FINAL_HP"):return
        if not ck(nr["motion"]["phase"]=="COMPLETE" and nr["motion"]["fault"]=="" and dr["phase"]=="PLAYBACK_COMPLETE" and nr["active"].is_empty() and int(dr["round"])==int(ex["rounds"]) and steps<10000,tag+"_TAIL_COMPLETE"):return
        if not ck(not dr["settlement_authorized"] and not v["settlement_authorized"] and not v["combat_authorized"] and not v["trusted_report_bound"] and not v["published"] and scene.get("_a5_ui_account")==null and not is_instance_valid(page.get("_result_panel_d3")) and not page.get("_drop_ready_d2"),tag+"_NO_SETTLEMENT"):return
        if not await shot(tag+"_Final"):finish(2);return
        witness[tag]={"wire":v["wire"],"initial_hp":ex["initial_hp"],"actions":checkpoints,"casts":casts,"banner_tickets":banner_tickets,"effect_tickets":effect_tickets,"consumed":consumed,"receiver_tickets":receiver_tickets,"live_hurts":live_hurts,"critical_positions":critical_seen,"hurts":hurts,"deaths":deaths,"final_hp":final_hp,"phase":dr["phase"],"settlement_authorized":false}
        scene.call("_close_native_page");await process_frame;await process_frame
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null and scene.call("_result_entry_available_k7") and same(initial_shell,shell()),tag+"_CLOSE_RESTORE"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7C1_WITNESS"),FileAccess.WRITE)
    if f==null:finish(2);return
    f.store_string(JSON.stringify(witness));f.close()
    if not ck(FileAccess.file_exists(OS.get_environment("JN_O13_T8L7C1_WITNESS")),"WITNESS_WRITTEN"):return
    print("93D7L7C1_PASS checks="+str(checks));finish(0)
