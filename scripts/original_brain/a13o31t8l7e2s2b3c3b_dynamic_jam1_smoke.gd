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
    watchdog=Timer.new();watchdog.one_shot=true;watchdog.wait_time=180.0
    root.add_child.call_deferred(watchdog);watchdog.timeout.connect(func():finish(3));watchdog.start.call_deferred();call_deferred("_run")
func finish(code: int) -> void:
    if done:return
    done=true;call_deferred("_shutdown",code)
func _shutdown(code: int) -> void:
    if is_instance_valid(watchdog):watchdog.stop();watchdog.queue_free()
    if is_instance_valid(scene):scene.call("_close_native_page");scene.queue_free()
    for i in range(24):await process_frame
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7L7E2S2B3C3B_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0:print("93D7L7E2S2B3C3B_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        if is_instance_valid(page):print("93D7L7E2S2B3C3B_DETAIL ",tag," ",JSON.stringify(page.call("snapshot")))
        push_error("93D7L7E2S2B3C3B_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L7E2S2B3C3B_CHECK_PASS "+tag);return true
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
    var p: RefCounted=Adapter.new();var actual: Dictionary=data("JN_O13_T8L7E1_ACTUAL")["results"];var oracle: Dictionary=data("JN_O13_T8L7E1_EXPECTED")
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG");var overlay: Dictionary=data("JN_O13_T8L7E1_VISUAL_OVERLAY")
    var fixture: Dictionary=data("JN_O13_T8L7E1_FIXTURE")
    var card_id: int=int(fixture["card_id"]);var card_key: String=str(card_id);var card_cfg: Dictionary=fixture["config"]
    if fixture["scope"]!="SYNTHETIC_VISUAL_FIXTURE_ONLY" or card_id not in [122201001,132201001,142201001,152201001,152202002] or int(card_cfg["c_profession"])!=2 or str(card_cfg["c_icon"])!=card_key or OS.get_environment("JN_O13_T8L7E1_CARD")!=card_key:finish(2);return
    overlay["Cards"]={card_key:card_cfg}
    for group in ["Cards","Fabaos"]:
        for k in overlay[group]:
            config[group][k]=int(overlay[group][k]["att_type"]);vc[group][k]=overlay[group][k]
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("_a5_ui_account")==null and scene.call("_result_entry_available_k7"),"FORMAL_MAIN_UNBOUND"):return
    var initial_shell: Array=shell();var witness: Dictionary={}
    OS.set_environment("JN_O13_T8L7E2J_EXPLICIT_TEST","1")
    var source_wire: String=fixture["wires"]["SILENCE_CONTROL"]
    var parts: PackedStringArray=source_wire.split(".")
    # Two gear queue declarations, two type-71 casts. Second hit consumes remaining 33 HP.
    # Synthetic report only, not an archived original battle or a new damage formula.
    parts[1]="0#0#0|1#0#3@f,fbByh,0|71#0#3@4,6,15,0,0;1#0#3@f,fbByh,1|71#0#3@5,6,x,0,0"
    parts[4]="4#0,100"
    var decoded: Dictionary=Parser.parse_report(".".join(parts))
    if decoded.is_empty() or decoded["has_drop_event"]:finish(2);return
    var ids: Array=[224411101,224411201]
    var gear_catalog: Dictionary=data("JN_O13_T8L7E2S2B3C3B_FIXTURES")
    var card_catalog: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/s2b2_portrait_catalog.json"))["cards"]
    var changed: int=0
    for round_ in decoded["report"]["m_rounds"]:
        for act in round_:
            for ef in act["m_action_data"]["m_effects"]:
                if ef.has("m_fabao_id") and int(ef["m_fabao_id"])==224411001:
                    if changed>=ids.size():finish(2);return
                    ef["m_fabao_id"]=ids[changed];changed+=1
    for f in decoded["report"]["m_fighters"]:
        var id: String=str(int(f["m_card_id"]))
        var row: Dictionary=vc["Cards"].get(id,{}).duplicate(true)
        row.merge(card_catalog[id],true);vc["Cards"][id]=row;config["Cards"][id]=int(row["att_type"])
    for id in gear_catalog:
        vc["Fabaos"][id]=gear_catalog[id].duplicate(true);config["Fabaos"][id]=int(gear_catalog[id]["att_type"])
    if not ck(changed==2,"GEAR_CONFIG"):return
    if not ck(not decoded.is_empty() and not decoded["has_drop_event"],"SYNTHETIC_TWO_CAST_WIRE"):return
    var art: Dictionary=data("JN_O13_T8L7E2A_DATA");var comp: Dictionary=data("JN_O13_T8L7E2B_DATA");var docs: Dictionary=data("JN_O13_T7B_TIMELINE")["documents"]
    for mode in ["COMPLETE","CANCEL","CLOSE"]:
        var ok: bool=scene.call("_open_t7d3_report_preview",decoded["report"].duplicate(true),config.duplicate(true),vc.duplicate(true),"PVC")
        if ok:page=scene.get("native_page_layer") as Control
        if not ck(ok and is_instance_valid(page) and page.name=="UIFight" and scene.get("_fight_result_owner_k7")==page,mode+"_OPEN"):return
        if not ck(page.call("gear_route_s2b3a",ids[0],"71/1",config["Fabaos"],vc["Fabaos"]) and page.call("gear_route_s2b3a",ids[1],"71/1",config["Fabaos"],vc["Fabaos"]),mode+"_DYNAMIC_GEAR"):return
        if not ck(not page.call("gear_route_s2b3a",221111101,"71/1",config["Fabaos"],vc["Fabaos"]) and not page.call("gear_route_s2b3a",ids[0],"71/2",config["Fabaos"],vc["Fabaos"]),mode+"_REJECT_CROSS_ROUTE"):return
        if not ck(page.call("configure_order_f1") and page.call("configure_buff_g") and page.call("configure_float_d") and same(hp_now(),{"0":100,"6":100}),mode+"_CONFIG"):return
        if not ck(page.call("start_dispatch_i",art,comp,docs) and page.is_processing(),mode+"_START"):return
        var r: Dictionary={};var j: Dictionary={};var peak_seen: bool=false;var refs: Array=[];var banners: Dictionary={}
        for i in range(4000):
            await process_frame
            r=page.call("dispatch_report_i");j=page.call("dispatch_report_j")
            var clock: RefCounted=page.get("_auto_root_i")
            if clock!=null:
                var visual_report: Dictionary=clock.call("visual_report")["composition"]
                if visual_report.get("banner",false):
                    var ticket: String=str(int(clock.call("report_local")["ticket"]))
                    banners[ticket]=visual_report["weapon"]
            if not str(r["fault"]).is_empty():break
            if int(j["count"])==2 and not peak_seen:
                peak_seen=true
                for key in j["mounts"]:
                    var n: Node=page.get_node_or_null(NodePath(str(key)))
                    if n==null:finish(2);return
                    refs.append(weakref(n))
                if not ck(same(j["tickets"],[1,2]) and same(j["mounts"],["JammingTailJ_1","JammingTailJ_2"]) and refs[0].get_ref()!=refs[1].get_ref(),mode+"_TWO_MOUNTS"):return
                if mode=="COMPLETE":
                    if not await shot("Multi_Overlap"):finish(2);return
                else:break
            if r["done"]:break
        if not ck(peak_seen and int(j["peak"])==2 and same(hp_now(),{"0":100,"6":0}),mode+"_PEAK_AND_HP"):return
        if mode=="COMPLETE":
            if not ck(r["done"] and r["fault"]=="" and int(r["released"])==2 and not r["root_live"] and not r["tail_live"] and not page.is_processing(),"COMPLETE_RELEASE"):return
            var expected: Array=[{"hp":{"0":100,"6":33},"delta":[{"pos":6,"delta":-67,"critical":0}],"death":[],"visual_marks":0,"gear_finishes":1},{"hp":{"0":100,"6":0},"delta":[{"pos":6,"delta":-33,"critical":0}],"death":[6],"visual_marks":0,"gear_finishes":1}]
            if not ck(same(r["checkpoints"],expected) and r["receipts"].size()==2 and same(r["overlap"],[2]),"COMPLETE_EVENTS"):return
            for idx in range(2):
                var receipt: Dictionary=r["receipts"][idx]
                if not ck(receipt["old_ticket"]==idx+1 and receipt["root_receipt"]["ticket"]==idx+1 and receipt["root_receipt"]["cursor"]==3 and receipt["detached"] and receipt["released"] and not receipt["fault"] and not receipt["fighter_motion_authorized"] and receipt["frame"]==529.0,"COMPLETE_RECEIPT_"+str(idx+1)):return
            await process_frame
            if not ck(refs[0].get_ref()==null and refs[1].get_ref()==null and not (page.get("_cells")["6"] as Control).visible,"COMPLETE_FREED"):return
            if not await shot("Multi_Final"):finish(2);return
        elif mode=="CANCEL":
            var before: Dictionary=snap().duplicate(true)
            if not ck(page.call("cancel_dispatch_j") and not page.call("cancel_dispatch_j"),"CANCEL_ONCE"):return
            for i in range(6):await process_frame
            r=page.call("dispatch_report_i");j=page.call("dispatch_report_j")
            if not ck(r["fault"]=="CANCELLED_J" and not r["running"] and not r["root_live"] and not r["tail_live"] and not page.is_processing() and same(snap(),before) and refs[0].get_ref()==null and refs[1].get_ref()==null,"CANCEL_FREED_FROZEN"):return
        if not ck(not snap()["settlement_authorized"] and not r["settlement_authorized"] and not r["default_player_admitted"] and scene.get("_a5_ui_account")==null,mode+"_NO_SETTLEMENT"):return
        var proof: Dictionary=page.call("jam_gear_receipt_s2b3c3a")
        if not ck(same(proof,{"1":{"gear":ids[0],"route":"71/1","caster":0,"index":1},"2":{"gear":ids[1],"route":"71/1","caster":0,"index":2}}),mode+"_QUEUE_PROOF"):return
        if not ck(same(banners,{"1":gear_catalog[str(ids[0])]["name"],"2":gear_catalog[str(ids[1])]["name"]}),mode+"_BANNER_PROOF"):return
        witness[mode]={"dispatch":r,"multi":j,"hp":hp_now(),"dynamic":proof,"banners":banners}
        scene.call("_close_native_page");await process_frame;await process_frame
        if not ck(not is_instance_valid(page) and refs[0].get_ref()==null and refs[1].get_ref()==null and scene.get("native_page_layer")==null and scene.call("_result_entry_available_k7") and same(initial_shell,shell()),mode+"_CLOSED"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L7E2I_WITNESS"),FileAccess.WRITE)
    if f==null:finish(2);return
    f.store_string(JSON.stringify(witness));f.close()
    print("93D7L7E2S2B3C3B_PASS checks="+str(checks));finish(0)
