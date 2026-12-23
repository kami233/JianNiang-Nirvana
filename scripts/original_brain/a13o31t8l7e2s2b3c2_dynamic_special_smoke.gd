extends SceneTree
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
    if is_instance_valid(page):
        page.call("prepare_normal_close_o1");await audio_drain_p()
    if is_instance_valid(scene):scene.call("_close_native_page");scene.queue_free()
    for i in range(24):await process_frame
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7L7E2S2B3C2_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0:print("93D7L7E2S2B3C2_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        if is_instance_valid(page):
            print("93D7L7E2S2B3C2_DETAIL FAILURE ",tag," snapshot=",JSON.stringify(page.call("snapshot"))," marks=",JSON.stringify(page.call("order_report_f1")["history"]))
        push_error("93D7L7E2S2B3C2_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L7E2S2B3C2_CHECK_PASS "+tag);return true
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
    return im!=null and not im.is_empty() and im.save_png(OS.get_environment("JN_O13_T8L7E1_SHOTS").path_join(name_s+".png"))==OK
# Only the existing renderer's clock may mutate the detached fighter state.
# No manual clock progression or battle event writes.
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
func audio_drain_p() -> void:
    var until: int=Time.get_ticks_msec()+350
    while Time.get_ticks_msec()<until:
        OS.delay_msec(8)
        await process_frame
func _run() -> void:
    visual=OS.get_environment("JN_O13_T8L7E1_VISUAL")=="1"
    var oracle: Dictionary=data("JN_O13_T8L7E2P_FIXTURES")
    var gear_catalog: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/s2b3a_gear_catalog.json"))["gears"]
    var card_catalog: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/s2b2_portrait_catalog.json"))["cards"]
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    var art: Dictionary=data("JN_O13_T8L7E2A_DATA");var comp: Dictionary=data("JN_O13_T8L7E2B_DATA");var docs: Dictionary=data("JN_O13_T7B_TIMELINE")["documents"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("_a5_ui_account")==null and scene.call("_result_entry_available_k7"),"FORMAL_MAIN_UNBOUND"):return
    var initial_shell: Array=shell();var witness: Dictionary={}
    OS.set_environment("JN_O13_T8L7E2L_EXPLICIT_TEST","1")
    OS.set_environment("JN_O13_T8L7D2_EXPLICIT_TEST","1")
    for tag in oracle:
        var ex: Dictionary=oracle[tag];var gear: String=str(int(ex["gear"]))
        var cfg: Dictionary=config.duplicate(true);var view: Dictionary=vc.duplicate(true)
        var legacy_l: bool=ex["legacy_l"]
        OS.set_environment("JN_O13_T8L7E2O1_EXPLICIT_TEST","0" if legacy_l else "1")
        for f in ex["report"]["m_fighters"]:
            var id: String=str(int(f["m_card_id"]))
            var expected_card: Dictionary=card_catalog[id]
            cfg["Cards"][id]=expected_card["att_type"]
            var row: Dictionary=view["Cards"].get(id,{}).duplicate(true)
            row.merge(expected_card,true);view["Cards"][id]=row
        cfg["Fabaos"][gear]=int(ex["variant"]);view["Fabaos"][gear]=gear_catalog[gear].duplicate(true)
        if not ck(int(cfg["Fabaos"][gear])==int(ex["variant"]) and int(view["Fabaos"][gear]["att_type"])==int(ex["variant"]),tag+"_GEAR_CONFIG"):return
        var ok: bool=scene.call("_open_t7d3_report_preview",ex["report"].duplicate(true),cfg,view,"PVC")
        if ok:page=scene.get("native_page_layer") as Control
        if not ck(ok and is_instance_valid(page) and page.name=="UIFight" and scene.get("_fight_result_owner_k7")==page,tag+"_OPEN"):return
        if not ck(page.call("gear_route_s2b3a",int(gear),ex["key"],cfg["Fabaos"],view["Fabaos"]),tag+"_DYNAMIC_GEAR"):return
        var bad: Dictionary=view["Fabaos"].duplicate(true);bad[gear]["skill"]="shield"
        if not ck(not page.call("gear_route_s2b3a",int(gear),ex["key"],cfg["Fabaos"],bad),tag+"_REJECT_SKILL"):return
        var bad_cfg: Dictionary=cfg["Fabaos"].duplicate(true);bad_cfg[gear]=99
        if not ck(not page.call("gear_route_s2b3a",int(gear),ex["key"],bad_cfg,view["Fabaos"]),tag+"_REJECT_VARIANT"):return
        var other: String=("11/" if str(ex["key"]).begins_with("10/") else "10/")+str(int(ex["variant"]))
        if not ck(not page.call("gear_route_s2b3a",int(gear),other,cfg["Fabaos"],view["Fabaos"]),tag+"_REJECT_CROSS_ROUTE"):return
        if legacy_l:
            ok=page.call("configure_order_f1") and page.call("configure_art_f2") and page.call("configure_buff_g") and page.call("configure_float_d")
        else:
            ok=page.call("configure_order_f1") and page.call("configure_buff_g") and page.call("configure_float_d") and page.call("configure_normal_o1") and page.call("configure_art_f2")
        if not ck(ok and same(hp_now(),ex["initial_hp"]),tag+"_CONFIG"):return
        if not ck(page.call("start_dispatch_i",art,comp,docs) and page.is_processing(),tag+"_START"):return
        var r: Dictionary={};var l: Dictionary={};var shot_done: bool=false;var receiver_wait: bool=false;var seen: Dictionary={};var route_gears: Dictionary={};var route_keys: Dictionary={}
        for i in range(18000):
            await process_frame
            r=page.call("dispatch_report_i");l=page.call("dispatch_report_l")
            if l["live"]:
                var c: Dictionary=l["clock"];var ticket: String=str(int(c["ticket"]))
                var live: Dictionary=snapshot_now()
                if live["phase"]=="ACTIVE":
                    var a: Dictionary=live["clock"]["active"];var typ: int=int(live["clock"]["runtime"]["active"]["action"]["m_action_type"])
                    route_keys[ticket]=str(typ)+"/"+str(int(a["route"]["variant"]))
                    var pos: int=int(live["clock"]["runtime"]["active"]["action"]["m_fighter_pos"])
                    for row in live["clock"]["runtime"]["fighter"]["fighters"]:
                        if int(row["data"]["m_pos"])==pos:
                            var idx: int=int(row["index"])
                            if idx>0:route_gears[ticket]=int(row["data"]["m_fabaos"][idx-1]["m_fabao_id"])
                if not seen.has(ticket):seen[ticket]=[]
                for tree in ex["trees"]:
                    if visible_art(str(tree)) and not seen[ticket].has(tree):seen[ticket].append(tree)
                if not shot_done and int(c["ticket"])==1 and visible_art(str(ex["trees"][0])):
                    shot_done=true
                    if not await shot(tag+"_Art"):finish(2);return
                if c["root_done"] and not c["done"]:receiver_wait=true
            if r["done"] or not str(r["fault"]).is_empty():break
        if not ck(r["done"] and r["fault"]=="" and not r["running"] and not l["live"] and not page.is_processing() and snapshot_now()["phase"]=="PLAYBACK_COMPLETE",tag+"_COMPLETE"):return
        var expected_hp: Array=[];var got_hp: Array=[];var special_actions: Array=[]
        for a in ex["actions"]:
            expected_hp.append(a["hp"])
            if int(a["type"])!=2:special_actions.append(a)
        for cp in r["checkpoints"]:got_hp.append(cp["hp"])
        if not ck(same(got_hp,expected_hp) and same(hp_now(),ex["final_hp"]) and hp_bars_match(hp_now(),ex["initial_hp"]) and same(hp_events(),ex["hurts"]),tag+"_HP_PARITY"):return
        var ss: Dictionary=snapshot_now();var deaths: Array=[];var ends: Array=[];var begins: Array=[]
        for e in ss["clock"]["runtime"]["events"]:
            if e["kind"]=="death":deaths.append(int(e["pos"]))
        for e in ss["trace"]:
            if e["kind"]=="action_end":ends.append(int(e["ticket"]))
            if e["kind"]=="action_begin":begins.append([int(e["ticket"]),int(e["type"])])
        var eb: Array=[];var ee: Array=[]
        for a in ex["actions"]:eb.append([int(a["ticket"]),int(a["type"])]);ee.append(int(a["ticket"]))
        if not ck(same(deaths,ex["deaths"]) and same(ends,ee) and same(begins,eb),tag+"_ACTION_TRACE"):return
        if not ck(l["receipts"].size()==special_actions.size() and receiver_wait==(ex["key"]=="11/4"),tag+"_RECEIVER_WAIT"):return
        for i in range(special_actions.size()):
            var a: Dictionary=special_actions[i];var rec: Dictionary=l["receipts"][i];var c: Dictionary=rec["clock"]
            if not ck(c["done"] and not c["fault"] and c["cursor"]==3 and int(c["ticket"])==int(a["ticket"]) and float(c["end"])==(466.0 if ex["key"]=="11/4" else float(a["duration"])) and same(rec["marks"],a["marks"]) and not rec["art_active"],tag+"_SPECIAL_"+str(i+1)):return
        if not ck(not ss["settlement_authorized"] and not r["settlement_authorized"] and not l["default_player_admitted"] and not l["settlement_authorized"] and scene.get("_a5_ui_account")==null and not page.call("art_report_f2")["active"],tag+"_FENCE"):return
        var gear_proof: Dictionary=page.call("special_gear_receipt_s2b3c2")
        var expect_proof: Dictionary={}
        for a in special_actions:
            expect_proof[str(int(a["ticket"]))]={"gear":int(a["gear"]),"route":ex["key"],"caster":int(a["actor"]),"index":int(a["index"])}
        if not ck(same(gear_proof,expect_proof),tag+"_QUEUE_PROOF"):return
        witness[tag]={"dispatch":r,"special":l,"final_hp":hp_now(),"hurts":hp_events(),"deaths":deaths,"begins":begins,"ends":ends,"receiver_wait":receiver_wait,"dynamic":gear_proof}
        if not legacy_l:
            var good: bool=shot_done and seen.size()==special_actions.size() and route_gears.size()==special_actions.size() and route_keys.size()==special_actions.size()
            for a in special_actions:
                var ticket_s: String=str(int(a["ticket"]))
                good=good and route_keys.get(ticket_s,"")==ex["key"] and int(route_gears.get(ticket_s,0))==int(ex["gear"])
                for tree in ex["trees"]:good=good and seen.get(ticket_s,[]).has(tree)
            if not ck(good,tag+"_VISUAL_ROUTE"):return
            var release: Dictionary=page.call("prepare_normal_close_o1")
            var ar: Dictionary=page.call("art_report_f2")
            if not ck(int(release["managed"])>0 and int(release["playing"])==0 and int(release["streams"])==0 and int(release["frames"])==0 and int(release["sounds"])==0 and not ar["active"] and int(ar["atlas_count"])==0,tag+"_AUDIO_RELEASE"):return
            witness[tag].merge({"seen":seen,"gears":route_gears,"keys":route_keys,"release":release,"art_released":not ar["active"] and int(ar["atlas_count"])==0})
            await audio_drain_p()
        scene.call("_close_native_page");await process_frame;await process_frame
        await audio_drain_p()
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null and scene.call("_result_entry_available_k7") and same(initial_shell,shell()),tag+"_CLOSE"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E2I_WITNESS"),FileAccess.WRITE)
    if f==null:finish(2);return
    f.store_string(JSON.stringify(witness));f.close()
    print("93D7L7E2S2B3C2_PASS checks="+str(checks));finish(0)
