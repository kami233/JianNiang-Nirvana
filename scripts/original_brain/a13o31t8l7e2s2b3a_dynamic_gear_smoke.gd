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
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7L7E2S2B3A_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0:print("93D7L7E2S2B3A_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        if is_instance_valid(page):
            print("93D7L7E2S2B3A_DETAIL ",tag," ",JSON.stringify(page.call("snapshot")))
            print("93D7L7E2S2B3AH_DISPATCH ",JSON.stringify(page.call("dispatch_report_i")))
            print("93D7L7E2S2B3A_SHIELD ",JSON.stringify(page.call("status_report_e")))
        push_error("93D7L7E2S2B3A_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L7E2S2B3A_CHECK_PASS "+tag);return true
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
    var catalog: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/s2b2_portrait_catalog.json"))
    var gc: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/s2b3a_gear_catalog.json"))["gears"]
    var gear_cases: Dictionary={"8/1":222211101,"8/3":222241101,"9/1":232211001}
    var variants: Dictionary={"8/1":[151102008,1],"8/3":[158203002,2],"9/1":[158103002,3]}
    for key in ["8/1","8/3","9/1"]:
        var tag: String="SHIELD_"+key.replace("/","_");var r: Dictionary=routes[key];var v: int=int(key.get_slice("/",1));var typ: int=int(key.get_slice("/",0));var gear: int=int(gear_cases[key])
        var decoded: Dictionary=Parser.parse_report(fixture["wire"])
        if decoded.is_empty():finish(2);return
        var report: Dictionary=decoded["report"].duplicate(true)
        report["m_rounds"][0][0]["m_action_data"]["m_effects"][0]["m_fabao_id"]=gear
        report["m_rounds"][0][1]["m_action_type"]=typ
        report["m_rounds"][0][1]["m_action_data"]["m_effects"]=[{"m_type":14,"m_defender_pos":0,"m_hp_recruit":0,"m_critical":0}]
        report["m_rounds"][1][0]["m_action_data"]["m_effects"][0]["m_hp_hurt"]=100
        var cfg: Dictionary=config.duplicate(true);var view: Dictionary=vc.duplicate(true)
        cfg["Fabaos"][str(gear)]=v;view["Fabaos"][str(gear)]=gc[str(gear)].duplicate(true)
        var selected: Array=variants[key]
        for fighter in report["m_fighters"]:
            if int(fighter["m_pos"])==0:
                fighter["m_card_id"]=selected[0];fighter["m_poState"]=selected[1]
            var id: String=str(int(fighter["m_card_id"]))
            if not catalog["cards"].has(id):finish(2);return
            view["Cards"][id]=catalog["cards"][id].duplicate(true);cfg["Cards"][id]=int(catalog["cards"][id]["att_type"])
        var bad: Dictionary=view.duplicate(true);bad["Cards"][str(selected[0])]["c_icon"]="151102002"
        if not ck(not scene.call("_open_t7d3_report_preview",report,cfg,bad,"PVC") and scene.get("native_page_layer")==null,tag+"_REJECT_ICON"):return
        var bad_state: Dictionary=report.duplicate(true);bad_state["m_fighters"][0]["m_poState"]=4
        if not ck(not scene.call("_open_t7d3_report_preview",bad_state,cfg,view,"PVC") and scene.get("native_page_layer")==null,tag+"_REJECT_STATE"):return
        var bad_variant: Dictionary=cfg.duplicate(true);bad_variant["Cards"][str(selected[0])]=1
        if not ck(not scene.call("_open_t7d3_report_preview",report,bad_variant,view,"PVC") and scene.get("native_page_layer")==null,tag+"_REJECT_VARIANT"):return
        var missing_report: Dictionary=report.duplicate(true);missing_report["m_fighters"][0]["m_card_id"]=111101001
        var missing_view: Dictionary=view.duplicate(true);missing_view["Cards"]["111101001"]=catalog["cards"]["111101001"]
        var missing_cfg: Dictionary=cfg.duplicate(true);missing_cfg["Cards"]["111101001"]=1
        if not ck(not scene.call("_open_t7d3_report_preview",missing_report,missing_cfg,missing_view,"PVC") and scene.get("native_page_layer")==null,tag+"_REJECT_MISSING"):return
        var multi_receipt: Dictionary={}
        if key=="8/1":
            var multi: Dictionary=report.duplicate(true);var ally: Dictionary=multi["m_fighters"][0].duplicate(true)
            ally["m_pos"]=1;ally["m_card_id"]=158203002;ally["m_poState"]=2;multi["m_fighters"].append(ally);multi["m_fighters_hp"].append({"fPos":1,"fHP":100})
            var multi_view: Dictionary=view.duplicate(true);multi_view["Cards"]["158203002"]=catalog["cards"]["158203002"]
            var multi_cfg: Dictionary=cfg.duplicate(true);multi_cfg["Cards"]["158203002"]=4
            var opened: bool=scene.call("_open_t7d3_report_preview",multi,multi_cfg,multi_view,"PVC")
            if opened:page=scene.get("native_page_layer") as Control
            if not ck(opened and is_instance_valid(page),tag+"_MULTI_OPEN"):return
            var multi_rows: Dictionary=page.call("damage_report_d1")["rows"]
            multi_receipt=page.call("dynamic_portrait_receipt_s2b2")
            var multi_ok: bool=multi_receipt.size()==3 and multi_rows.has("1") and multi_rows["1"]["loaded"]=="res://legacy_res/Cards/fight/158203002_1.png" and int(multi_rows["1"]["state"])==2
            scene.call("_close_native_page");await process_frame;await process_frame
            if not ck(multi_ok and not is_instance_valid(page) and scene.get("native_page_layer")==null and same(shell(),initial_shell),tag+"_MULTI_CLOSE"):return

        if not ck(int(view["Fabaos"][str(gear)]["att_type"])==v and gc[str(gear)]["routes"].has(key),tag+"_GEAR"):return
        var ok: bool=scene.call("_open_t7d3_report_preview",report,cfg,view,"PVC")
        if ok:page=scene.get("native_page_layer") as Control
        if not ck(ok and is_instance_valid(page) and page.name=="UIFight" and scene.get("_fight_result_owner_k7")==page,tag+"_OPEN"):return
        var admission: Dictionary=page.call("dynamic_portrait_receipt_s2b2")
        var expected_path: String="Res/Cards/fight/"+str(catalog["cards"][str(selected[0])]["c_icon"])+"_"+str(int(selected[1])-1)+".png"
        var row: Dictionary=page.call("damage_report_d1")["rows"]["0"]
        if not ck(admission.size()==report["m_fighters"].size() and row["portrait"]==expected_path and row["loaded"]=="res://legacy_res/"+expected_path.trim_prefix("Res/") and int(row["state"])==int(selected[1]),tag+"_PORTRAIT"):return
        if not ck(page.call("gear_route_s2b3a",gear,key,cfg["Fabaos"],view["Fabaos"]),tag+"_DYNAMIC_GEAR"):return
        var wrong_skill: Dictionary=view["Fabaos"].duplicate(true);wrong_skill[str(gear)]["skill"]="attack"
        if not ck(not page.call("gear_route_s2b3a",gear,key,cfg["Fabaos"],wrong_skill),tag+"_REJECT_GEAR_SKILL"):return
        var wrong_variant: Dictionary=cfg["Fabaos"].duplicate(true);wrong_variant[str(gear)]=6
        if not ck(not page.call("gear_route_s2b3a",gear,key,wrong_variant,view["Fabaos"]),tag+"_REJECT_GEAR_VARIANT"):return
        var attack_id: int=221111001 if v==1 else 225141001
        var attack_cfg: Dictionary={str(attack_id):gc[str(attack_id)]["att_type"]}
        var attack_view: Dictionary={str(attack_id):gc[str(attack_id)]}
        if not ck(int(gc[str(attack_id)]["att_type"])==v and not page.call("gear_route_s2b3a",attack_id,key,attack_cfg,attack_view),tag+"_REJECT_ATTACK_GEAR"):return
        ok=page.call("configure_order_f1") and page.call("configure_buff_g") and page.call("configure_float_d") and page.call("configure_normal_o1") and page.call("configure_cast_e2")
        if not ck(ok and same(hp_now(),fixture["initial_hp"]),tag+"_CONFIG"):return
        if not ck(page.call("start_dispatch_i",art,comp,docs) and page.is_processing(),tag+"_START"):return
        var art_seen: Dictionary={};var banner_seen: bool=false;var portrait_seen: bool=false;var motion_seen: bool=false;var captured: bool=false;var skill_path_seen: bool=false
        var run: Dictionary={};var seen: bool=false;var broken: bool=false;var looped: bool=false
        for i in range(3000):
            await process_frame
            run=page.call("dispatch_report_i")
            var presentation: Dictionary=page.call("shield_overlay_report_e4")
            var cast: Dictionary=presentation["cast"];var ov: Dictionary=presentation["overlay"]
            if not cast.is_empty():
                for layer in cast["layers"]:
                    for leaf in layer["frames"]:
                        if leaf["visible"] and not str(leaf["frame"]).is_empty():art_seen[layer["source"]]=true
                if not ov.is_empty():
                    banner_seen=banner_seen or (ov["banner_visible"] and ov["names"].has(gc[str(gear)]["name"]))
                    portrait_seen=portrait_seen or (ov["portrait_visible"] and int(ov["portrait_layers"])>0)
                    if ov["portrait_visible"] and int(ov["portrait_layers"])>0:
                        var tex: Texture2D=page.get("_portrait_tex_a")
                        skill_path_seen=skill_path_seen or (tex!=null and tex.resource_path=="res://legacy_res/"+str(admission["0"]["skill"]).trim_prefix("Res/"))
                    motion_seen=motion_seen or Vector2(float(ov["delta_position"][0]),float(ov["delta_position"][1])).length()>0.001 or Vector2(float(ov["delta_scale"][0]),float(ov["delta_scale"][1])).length()>0.001
                if visual and not captured and typ==8 and v in [1,3,4] and float(cast["frame"])>=(65.0 if v==4 else 84.0):
                    captured=true
                    if not (await shot(tag+"_CAST")):finish(2);return
            var sr: Dictionary=page.call("status_report_e")
            if sr["shields"].has("0"):
                var shield: Dictionary=sr["shields"]["0"]
                seen=seen or (int(shield["type"])==int(r["shield"]) and int(shield["tag"])==200)
                looped=looped or float(shield["frame"])>0.0
            if sr["breaks"].has("0"):broken=true
            if run["done"] or not str(run["fault"]).is_empty():break
        if not ck(run.get("done",false) and run.get("fault","")=="" and snap()["phase"]=="PLAYBACK_COMPLETE" and not page.is_processing(),tag+"_COMPLETE"):return
        var wanted: Array=[]
        for spec in data("JN_O13_T8L7E2R2A_ART")["routes"][str(int(r["shield"]))]["layers"]:wanted.append(spec["tree"])
        var rr: Array=page.call("shield_visual_receipts_r2")
        var keys_seen: Array=art_seen.keys();keys_seen.sort();wanted.sort()
        if not ck(same(keys_seen,wanted) and motion_seen and skill_path_seen and (int(r["shield"])==3 or (banner_seen and portrait_seen)) and (not visual or typ!=8 or v not in [1,3,4] or captured),tag+"_CAST_ART"):return
        if not ck(rr.size()==1 and rr[0]["restored"] and rr[0]["released"] and int(rr[0]["gear"])==gear and int(rr[0]["type"])==int(r["shield"]),tag+"_CAST_RELEASE"):return
        var receipts: Array=page.call("dispatch_report_r1")["receipts"]
        if not ck(receipts.size()==1 and receipts[0]["key"]==key and int(receipts[0]["gear"])==gear and int(receipts[0]["frame"])==int(r["duration"]) and int(receipts[0]["tag"])==200 and int(receipts[0]["type"])==int(r["shield"]) and same(receipts[0]["stack"],[gear]),tag+"_CALLBACK"):return
        var gear_proof: Dictionary=page.call("dynamic_gear_receipt_s2b3a")
        if not ck(gear_proof=={"1":{"gear":gear,"route":key,"caster":0,"index":1}},tag+"_QUEUE_IDENTITY"):return
        var sr: Dictionary=page.call("status_report_e")
        if not ck(seen and looped and broken and sr["shields"].is_empty() and sr["history"].size()==2 and sr["history"][1]["kind"]=="shield_break" and int(sr["history"][1]["pos"])==0,tag+"_SHIELD_BREAK"):return
        var rt: Dictionary=snap()["clock"]["runtime"]
        if not ck(same(rt["stacks"]["0"]["stacks"]["SSDisableAttack"],[gear]) and same(hp_now(),{"0":95,"6":0}) and run["checkpoints"].size()==3 and int(run["checkpoints"][0]["gear_finishes"])==1 and run["checkpoints"][0]["delta"].is_empty(),tag+"_HP_STACK_GEAR"):return
        if not ck(not snap()["settlement_authorized"] and not run["default_player_admitted"] and not receipts[0]["native_receiver_end_certified"] and scene.get("_a5_ui_account")==null,tag+"_FENCE"):return
        var audio: Dictionary=page.call("prepare_shield_close_r2")
        if not ck(int(audio["playing"])==0 and int(audio["streams"])==0 and int(audio["cast_frames"])==0 and int(audio["status_frames"])==0,tag+"_AUDIO"):return
        witness[key]={"receipt":receipts[0],"seen":seen,"looped":looped,"broken":broken,"history":sr["history"],"stack":rt["stacks"]["0"]["stacks"]["SSDisableAttack"],"hp":hp_now(),"checkpoints":run["checkpoints"],"audio":{"playing":audio["playing"],"streams":audio["streams"]},"settlement_authorized":false}
        witness[key]["gear_proof"]=gear_proof;witness[key]["admission"]=admission;witness[key]["skill_path_seen"]=skill_path_seen;witness[key]["multi_receipt"]=multi_receipt
        witness[key]["cast_art"]={"layers":keys_seen,"banner":banner_seen,"portrait":portrait_seen,"motion":motion_seen,"release":rr[0],"cache_empty":int(audio["cast_frames"])==0 and int(audio["status_frames"])==0}
        OS.delay_msec(350);await process_frame
        scene.call("_close_native_page");await process_frame;await process_frame
        OS.delay_msec(350);await process_frame
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null and same(shell(),initial_shell),tag+"_CLOSE"):return
    var out: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E2I_WITNESS"),FileAccess.WRITE)
    if out==null:finish(2);return
    out.store_string(JSON.stringify(witness));out.close();print("93D7L7E2S2B3A_PASS checks="+str(checks));finish(0)
