extends SceneTree
const Composition=preload("res://scripts/original_brain/original_battle_jamming_composition_stage93d7l7e2b.gd")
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
        page.call("prepare_shield_close_r2");await audio_drain_o2()
    if is_instance_valid(scene):scene.call("_close_native_page");scene.queue_free()
    for i in range(24):await process_frame
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7L7E2S4B2_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    await audio_drain_o2()
    if code==0:print("93D7L7E2S4B2_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func audio_drain_o2() -> void:
    var until: int=Time.get_ticks_msec()+350
    while Time.get_ticks_msec()<until:
        OS.delay_msec(8)
        await process_frame
func visible_layer_o2(a: Dictionary,source: String) -> bool:
    for layer in a.get("layers",[]):
        if layer["source"]!=source:continue
        for leaf in layer["leaves"]:
            if leaf["visible"] and not str(leaf["frame"]).is_empty():return true
    return false
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        if is_instance_valid(page):
            print("93D7L7E2S4B2_DETAIL FAILURE ",tag," snapshot=",JSON.stringify(page.call("snapshot"))," marks=",JSON.stringify(page.call("order_report_f1")["history"]))
        push_error("93D7L7E2S4B2_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L7E2S4B2_CHECK_PASS "+tag);return true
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
func _run() -> void:
    var oracle: Dictionary=data("JN_O13_T8L7E2S3B3B_FIXTURES")
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    var gc: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/s2b3a_gear_catalog.json"))["gears"]
    var cc: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/s2b2_portrait_catalog.json"))["cards"]
    var art: Dictionary=data("JN_O13_T8L7E2A_DATA");var comp: Dictionary=data("JN_O13_T8L7E2B_DATA");var docs: Dictionary=data("JN_O13_T7B_TIMELINE")["documents"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("_a5_ui_account")==null and scene.call("_result_entry_available_k7"),"FORMAL_MAIN_UNBOUND"):return
    if not ck(same(Composition.geometry_keys_s4b2(2,[8,8],true),{"caster":"2","receiver":"8"}) and same(Composition.geometry_keys_s4b2(0,[6],false),{"caster":"0","receiver":"6"}) and Composition.geometry_keys_s4b2(2,[8],false).is_empty() and Composition.geometry_keys_s4b2(2,[6,8],true).is_empty() and Composition.geometry_keys_s4b2(2,[2],true).is_empty() and Composition.geometry_keys_s4b2(6,[2],true).is_empty() and Composition.geometry_keys_s4b2(2,[8.5],true).is_empty() and Composition.geometry_keys_s4b2(2,[],true).is_empty(),"GEOMETRY_KEY_POLICY"):return
    var initial_shell: Array=shell();var witness: Dictionary={}
    for tag in ["MIX_CHAFF_JAM3_BREAK_AIR"]:
        var ex: Dictionary=oracle[tag];var tr: Dictionary=ex["ticket_routes"]
        var cfg: Dictionary=config.duplicate(true);var view: Dictionary=vc.duplicate(true)
        for f in ex["report"]["m_fighters"]:
            var id: String=str(int(f["m_card_id"]));cfg["Cards"][id]=cc[id]["att_type"];view["Cards"][id]=cc[id].duplicate(true)
        var gear: int=int(ex["chaff_gear"]);var ids: Array=[gear,int(tr["3"]["gear"]),int(tr["5"]["gear"]),int(ex["jam_gear"])]
        for g in ids:
            var id: String=str(g);cfg["Fabaos"][id]=gc[id]["att_type"];view["Fabaos"][id]=gc[id].duplicate(true)
        var ok: bool=scene.call("_open_t7d3_report_preview",ex["report"].duplicate(true),cfg,view,"PVC")
        if ok:page=scene.get("native_page_layer") as Control
        if not ck(ok and is_instance_valid(page) and page.name=="UIFight" and scene.get("_fight_result_owner_k7")==page,tag+"_OPEN"):return
        var ad: Dictionary=page.call("dynamic_portrait_receipt_s2b2")
        if not ck(ad.size()==4 and ad["2"]["card"]!=ad["1"]["card"] and page.call("mixed_gate_s3b3b") and page.call("gear_gate_s2b3a") and page.call("missile_gate_s2b3c1") and page.call("special_gate_s2b3c2") and page.call("jam_gate_s2b3c3a") and page.call("jam1_gate_s2b3c3b"),tag+"_JOINT_GATES"):return
        var identity: Dictionary={"card":ad["2"]["card"],"icon":str(cc[str(int(ex["chaff_card"]))]["c_icon"]),"legacy_icon":OS.get_environment("JN_O13_T8L7E1_CARD"),"skill":ad["2"]["skill"],"fight":ad["2"]["fight"],"state":int(ad["2"]["state"]),"visible":false}
        if not ck(identity["card"]=="151102008" and identity["icon"]=="151102008" and identity["legacy_icon"]=="152202002" and identity["skill"]=="Res/Cards/Alats/151102008_0.png" and identity["fight"]=="Res/Cards/fight/151102008_0.png" and identity["state"]==1,tag+"_NEW_CARD_IDENTITY"):return
        var admit: bool=page.call("gear_route_s2b3a",gear,"71/1",cfg["Fabaos"],view["Fabaos"]) and page.call("gear_route_s2b3a",int(ex["jam_gear"]),"71/"+str(int(ex["jam_variant"])),cfg["Fabaos"],view["Fabaos"]) and not page.call("gear_route_s2b3a",int(ex["jam_gear"]),"71/1",cfg["Fabaos"],view["Fabaos"])
        for t in ["3","5"]:admit=admit and page.call("gear_route_s2b3a",int(tr[t]["gear"]),tr[t]["key"],cfg["Fabaos"],view["Fabaos"])
        if not ck(admit and not page.call("gear_route_s2b3a",gear,"3/1",cfg["Fabaos"],view["Fabaos"]) and not page.call("gear_route_s2b3a",int(tr["3"]["gear"]),"71/1",cfg["Fabaos"],view["Fabaos"]),tag+"_ROUTES"):return
        ok=page.call("configure_order_f1") and page.call("configure_buff_g") and page.call("configure_float_d") and page.call("configure_equipment_o2") and page.call("configure_cast_e2") and page.call("configure_art_f2")
        if not ck(ok and same(hp_now(),ex["initial_hp"]),tag+"_CONFIG"):return
        var cells: Dictionary=page.get("_cells")
        var caster_cell: Control=cells["2"];var receiver_cell: Control=cells["8"]
        var caster_stand: Vector2=caster_cell.position+Vector2(66,80)
        var receiver_stand: Vector2=receiver_cell.position+Vector2(66,80)
        var source_center: Vector2=Vector2(page.size.x*0.5,page.size.y-440.0-maxf(page.size.y-960.0,0.0)*0.5)
        var geom: Dictionary={"caster":2,"receiver":8,"profession":int(cc[identity["card"]]["c_profession"]),"root_bound":false,"origin_correct":false,"center_correct":false,"receiver_correct":false,"tail_receiver_visible":false,"tail_anchor_frozen":true,"caster_returned":false}
        if not ck(page.call("start_dispatch_i",art,comp,docs) and page.is_processing(),tag+"_START"):return
        var r: Dictionary={};var v: Dictionary={};var visual_seen: Dictionary={};var normal_seen: bool=false;var legacy_off: bool=true;var ownership_ok: bool=true
        var special_seen: Dictionary={};var receiver_wait: bool=false;var special_owner_ok: bool=true
        var jam_seen: Dictionary={};var jam_owner_ok: bool=true;var jam_active: bool=false;var jam_wait: bool=false;var jam_nodes: Array=[]
        var chaff_banner: bool=false;var chaff_portrait: bool=false;var tail_ref: WeakRef;var detached_seen: bool=false;var overlap_jam: bool=false;var overlap_special: bool=false;var tail_motion_safe: bool=true
        for i in range(18000):
            await process_frame
            r=page.call("dispatch_report_i");v=page.call("equipment_visual_report_o2");legacy_off=legacy_off and not v["legacy_clock"]
            var pres: Dictionary=page.call("shield_overlay_report_e4");var cast: Dictionary=pres["cast"];var ov: Dictionary=pres["overlay"];var va: Dictionary=v["active"]
            ownership_ok=ownership_ok and (cast.is_empty() or va.is_empty())
            var sl: Dictionary=page.call("dispatch_report_l");var ar: Dictionary=page.call("art_report_f2")
            var jq: Dictionary=page.call("dispatch_report_q2");var jv: Dictionary=page.call("dispatch_report_q3")["live"]
            if jq["live"]:
                jam_active=true;jam_owner_ok=jam_owner_ok and cast.is_empty() and va.is_empty() and not sl["live"] and not ar["active"] and not r["root_live"]
                if not jv.is_empty():
                    for key in jv["counts"]:
                        if int(jv["counts"][key])>0:jam_seen[key]=true
                    jam_wait=jam_wait or float(jv["frame"])>150.0
                    if jam_nodes.is_empty():
                        for child in page.get_children():
                            if str(child.name).begins_with("JammingQ3_2_"):jam_nodes.append(weakref(child))
            if sl["live"]:
                var sc: Dictionary=sl["clock"]
                special_owner_ok=special_owner_ok and str(int(sc["ticket"]))==ex["special_ticket"] and cast.is_empty() and va.is_empty()
                receiver_wait=receiver_wait or (sc["root_done"] and not sc["done"])
                for tree in ex["special_trees"]:
                    if visible_art(str(tree)):special_seen[tree]=true
            elif ar["active"]:special_owner_ok=false
            var root_clock: RefCounted=page.get("_auto_root_i")
            if root_clock!=null:
                var cv: Dictionary=root_clock.call("visual_report")["composition"]
                var rc: RefCounted=root_clock.get("comp")
                var ec: RefCounted=root_clock.get("clock")
                if rc!=null and not cv.is_empty():
                    geom["root_bound"]=geom["root_bound"] or (rc.get("cell")==caster_cell and rc.get("target")==receiver_cell and rc.get("receiver_key")=="8" and ec.get("_single_receiver_key")=="8")
                    geom["origin_correct"]=geom["origin_correct"] or (same(cv["origin"],[caster_stand.x,caster_stand.y]))
                    geom["center_correct"]=geom["center_correct"] or (same(cv["center"],[source_center.x,source_center.y]))
                    geom["receiver_correct"]=geom["receiver_correct"] or (same(cv["endpoint"],[receiver_stand.x,receiver_stand.y]))
                chaff_banner=chaff_banner or (cv.get("banner",false) and cv.get("weapon","")==ex["chaff_banner"])
                chaff_portrait=chaff_portrait or cv.get("portrait_path","")==ad["2"]["skill"]
                identity["visible"]=identity["visible"] or (cv.get("portrait_path","")==identity["skill"] and int(cv.get("portrait_layers",0))>0)
            var jr: Dictionary=page.call("dispatch_report_j")
            if int(jr["count"])>0:
                if tail_ref==null:
                    var mount: Node=page.get_node_or_null("JammingTailJ_1")
                    if mount==null:finish(2);return
                    tail_ref=weakref(mount)
                detached_seen=true
                overlap_jam=overlap_jam or jq["live"]
                overlap_special=overlap_special or sl["live"]
                for tail in page.get("_auto_tails_i"):
                    var proof: Dictionary=tail.call("handoff_report_g")
                    if int(proof["old_ticket"])==1:
                        if is_equal_approx(float(proof["frame"]),153.0):
                            geom["caster_returned"]=(caster_cell.position+Vector2(66,80)).is_equal_approx(caster_stand)
                        var tail_comp: RefCounted=tail.get("comp")
                        if tail_comp!=null:
                            var tv: Dictionary=tail_comp.call("report")
                            var hit: Dictionary=tv.get("layers",{}).get("Receiver",{})
                            if hit.get("visible",false) and int(hit.get("count",0))>0:
                                geom["tail_receiver_visible"]=true
                                geom["tail_anchor_frozen"]=geom["tail_anchor_frozen"] and same(hit["position"],[receiver_stand.x,receiver_stand.y]) and same(tv["endpoint"],[receiver_stand.x,receiver_stand.y])
                    tail_motion_safe=tail_motion_safe and proof["detached"] and not proof["fighter_motion_authorized"] and int(proof["old_ticket"])==1
            if not va.is_empty():
                var t: String=str(int(va["ticket"]))
                if v["equipment"].is_empty():normal_seen=normal_seen or t=="4"
                else:
                    if not tr.has(t):finish(2);return
                    var er: Dictionary=tr[t]
                    if not visual_seen.has(t):visual_seen[t]={"cast":false,"hit":false,"banner":false,"portrait":false,"identity":true}
                    var pr: Dictionary=visual_seen[t]
                    pr["identity"]=pr["identity"] and v["equipment"]==str(er["cast"]).get_file() and int(va["variant"])==int(er["variant"]) and int(v["gear"])==int(er["gear"]) and v["weapon"]==er["weapon"]
                    pr["banner"]=pr["banner"] or v["banner_visible"]
                    if v["portrait_visible"]:
                        var tex: Texture2D=page.get("_portrait_tex_a")
                        pr["identity"]=pr["identity"] and tex!=null and tex.resource_path=="res://legacy_res/"+str(ad["1"]["skill"]).trim_prefix("Res/")
                    pr["portrait"]=pr["portrait"] or v["portrait_visible"]
                    pr["cast"]=pr["cast"] or visible_layer_o2(va,er["visual_cast"])
                    pr["hit"]=pr["hit"] or visible_layer_o2(va,er["visual_hit"])
            if r["done"] or not str(r["fault"]).is_empty():break
        if not ck(r.get("done",false) and r.get("fault","")=="" and not page.is_processing() and snapshot_now()["phase"]=="PLAYBACK_COMPLETE",tag+"_COMPLETE"):return
        if not ck(geom["profession"]==1 and geom["root_bound"] and geom["origin_correct"] and geom["center_correct"] and geom["receiver_correct"] and geom["tail_receiver_visible"] and geom["tail_anchor_frozen"] and geom["caster_returned"],tag+"_GEOMETRY_RUNTIME"):return
        var jr_final: Dictionary=page.call("dispatch_report_j")
        if not ck(detached_seen and overlap_jam and overlap_special and tail_motion_safe and int(jr_final["peak"])==1 and int(jr_final["count"])==0 and r["released"]==1 and tail_ref!=null and tail_ref.get_ref()==null and same(r["receipts"],[ex["chaff_receipt"]]) and r["overlap"].has(2) and r["overlap"].has(3),tag+"_CHAFF_TAIL"):return
        if not ck(chaff_banner and chaff_portrait and identity["visible"],tag+"_CHAFF_IDENTITY"):return
        var wanted: Dictionary={}
        for t in ex["gear_proof"]:wanted[t]={"cast":true,"hit":true,"banner":true,"portrait":true,"identity":true}
        var special_final: Dictionary=page.call("dispatch_report_l")
        var special_proof: Dictionary=page.call("special_gear_receipt_s2b3c2")
        var all_trees: bool=special_seen.size()==ex["special_trees"].size()
        for tree in ex["special_trees"]:all_trees=all_trees and special_seen.has(tree)
        if not ck(all_trees and special_owner_ok and not special_final["live"] and not page.call("art_report_f2")["active"] and same(special_final["receipts"],[ex["special_receipt"]]),tag+"_SPECIAL_CLOCK"):return
        if not ck(receiver_wait==ex["receiver_wait"] and same(special_proof,ex["special_proof"]),tag+"_RECEIVER_QUEUE"):return
        var jf: Dictionary=page.call("dispatch_report_q2");var jart: Dictionary=page.call("dispatch_report_q3");var jp: Dictionary=page.call("jam_gear_receipt_s2b3c3a")
        if not ck(jam_active and jam_owner_ok and not jf["live"] and same(jf["receipts"],[ex["jam_receipt"]]) and same(jp,ex["jam_proof"]),tag+"_JAM_CLOCK_QUEUE"):return
        if not ck(jam_wait==(int(ex["jam_variant"])==4) and same(jam_seen,{"cast":true,"extra":true,"hit_6":true,"hit_8":true}) and jart["live"].is_empty() and same(jart["receipts"],[ex["jam_visual"]]),tag+"_JAM_VISUAL_AUDIO"):return
        var jam_clean: bool=jam_nodes.size()==4
        for ref in jam_nodes:jam_clean=jam_clean and ref.get_ref()==null
        if not ck(jam_clean,tag+"_JAM_MOUNTS_FREED"):return
        if not ck(same(visual_seen,wanted) and normal_seen and legacy_off and ownership_ok and v["active"].is_empty() and v["mounts"]==0 and v["overlay_clear"] and same(v["equipment_history"],ex["equipment_history"]),tag+"_VISUAL_HANDOFF"):return
        if not ck(same(r["checkpoints"],ex["checkpoints"]) and same(hp_now(),ex["final_hp"]) and hp_bars_match(hp_now(),ex["initial_hp"]) and same(hp_events(),ex["hurts"]),tag+"_HP_EVENTS"):return
        var ss: Dictionary=snapshot_now();var deaths: Array=[];var ends: Array=[];var root_events: Array=[]
        for e in ss["clock"]["runtime"]["events"]:
            if e["kind"]=="death":deaths.append(int(e["pos"]))
        for e in ss["trace"]:
            if e["kind"]=="action_end":ends.append(int(e["ticket"]))
        for e in ss["clock"]["notices"]:
            if e["kind"]=="root_event" and int(e["ticket"]) not in [1,2] and str(int(e["ticket"]))!=ex["special_ticket"]:root_events.append(e)
        if not ck(same(deaths,ex["deaths"]) and same(ends,[1,2,3,4,5]) and same(root_events,ex["root_events"]) and same(page.call("dispatch_report_m")["receipts"],ex["damage_receipts"]),tag+"_TRACE"):return
        var shield_proof: Dictionary=page.call("dynamic_gear_receipt_s2b3a");var attack_proof: Dictionary=page.call("attack_receipt_s2b3b")
        if not ck(shield_proof.is_empty() and same(attack_proof["gear"],ex["gear_proof"]) and same(attack_proof["portraits"],ex["portraits"]),tag+"_QUEUE_PORTRAITS"):return
        if not ck(page.call("status_report_e")["shields"].is_empty() and not ss["settlement_authorized"] and not r["default_player_admitted"] and not r["root_live"] and not r["tail_live"] and scene.get("_a5_ui_account")==null,tag+"_FENCE"):return
        var release: Dictionary=page.call("prepare_shield_close_r2");var clean: bool=int(release["managed"])>0
        for k in ["playing","streams","frames","sounds","banner_frames","banner_shaders","cast_frames","status_frames"]:clean=clean and int(release[k])==0
        if not ck(clean and int(page.call("art_report_f2")["atlas_count"])==0,tag+"_RELEASE"):return
        witness[tag]={"geometry":geom,"chaff_identity":identity,"checkpoints":r["checkpoints"],"hp":hp_now(),"shield_gear":shield_proof,"chaff_receipts":r["receipts"],"chaff_banner":chaff_banner,"chaff_portrait":chaff_portrait,"tail_freed":tail_ref.get_ref()==null,"overlap_jam":overlap_jam,"overlap_special":overlap_special,"tail_motion_safe":tail_motion_safe,"attack":attack_proof,"equipment_history":v["equipment_history"],"visual_seen":visual_seen,"deaths":deaths,"ends":ends,"root_events":root_events,"damage":page.call("dispatch_report_m")["receipts"],"release":release,"settlement_authorized":false,"ownership_ok":ownership_ok,"special_owner_ok":special_owner_ok,"special_seen":special_seen,"receiver_wait":receiver_wait,"special_receipts":special_final["receipts"],"special_proof":special_proof,"jam_receipt":jf["receipts"],"jam_visual":jart["receipts"],"jam_proof":jp,"jam_seen":jam_seen,"jam_owner_ok":jam_owner_ok,"jam_wait":jam_wait,"jam_mounts_freed":jam_clean}
        await audio_drain_o2();scene.call("_close_native_page");await process_frame;await process_frame;await audio_drain_o2()
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null and same(shell(),initial_shell),tag+"_CLOSE"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E2I_WITNESS"),FileAccess.WRITE)
    if f==null:finish(2);return
    f.store_string(JSON.stringify(witness));f.close();print("93D7L7E2S4B2_PASS checks="+str(checks));finish(0)
