extends SceneTree
const Project=preload("res://scripts/original_brain/original_battle_report_projection_stage93d7l5.gd")
const ResultPreview=preload("res://scripts/original_brain/original_battle_local_result_preview_stage93d7l6b.gd")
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
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7L6B_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0:print("93D7L6B_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:push_error("93D7L6B_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L6B_CHECK_PASS "+tag);return true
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
    if not visual or not name_s.ends_with("_Result"):return true
    await process_frame;await RenderingServer.frame_post_draw
    var im: Image=root.get_texture().get_image()
    return im!=null and not im.is_empty() and im.save_png(OS.get_environment("JN_O13_T8L6B_SHOTS").path_join(name_s+".png"))==OK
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
    visual=OS.get_environment("JN_O13_T8L6B_VISUAL")=="1"
    var p: RefCounted=Project.new()
    var result_preview: RefCounted=ResultPreview.new()
    OS.set_environment("JN_O13_T8L5_EXPLICIT_TEST","0")
    if not ck(p.call("cases_l5")==null,"DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8L5_EXPLICIT_TEST","1")
    var rows: Variant=p.call("cases_l5")
    var expected: Variant=data("JN_O13_T8L6_EXPECTED")
    var oracle: Variant=data("JN_O13_T8L6B_EXPECTED")
    if not ck(rows is Array and rows.size()==20 and expected is Dictionary and oracle is Dictionary and oracle.size()==3,"PINNED_CASES"):return
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    var motion: Dictionary=data("JN_O13_T7B_MOTION")["tracks"];var docs: Dictionary=data("JN_O13_T7B_TIMELINE")["documents"]
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("_a5_ui_account")==null and scene.call("_result_entry_available_k7"),"FORMAL_MAIN_UNBOUND"):return
    var initial_shell: Array=shell();var witness: Dictionary={}
    for tag in ["WIRE_ALLY_WIN","WIRE_ENEMY_WIN","WIRE_MULTI_ROUND"]:
        var selected: Dictionary={}
        for row in rows:
            if row["name"]==tag:selected=row;break
        var v: Dictionary=p.call("project_l5",selected["input"],true,"LOCAL_REPORT_PROJECTION_V1")
        var decoded: Dictionary=Parser.parse_report(v.get("wire",""));var ex: Dictionary=oracle[tag]
        if not ck(same(v,expected[tag]) and same(decoded,v["decoded"]) and v["wire"]==ex["wire"] and v["hold"]=="SYNTHETIC_PREVIEW_ONLY",tag+"_FRESH_WIRE"):return
        var report: Dictionary=decoded["report"].duplicate(true)
        var ok: bool=scene.call("_open_t7d3_report_preview",report,config.duplicate(true),vc.duplicate(true),"PVC")
        if ok:page=scene.get("native_page_layer") as Control
        if not ck(ok and is_instance_valid(page) and page.name=="UIFight" and page.get_parent()==scene and page.get_meta("result_entry_route_k7","")=="REPORT_PREVIEW" and scene.get("_fight_result_owner_k7")==page and not scene.call("_result_entry_available_k7"),tag+"_NATIVE_OWNER"):return
        # Manual stepping disables automatic _process to avoid double clock advancement.
        page.set_process(false)
        if not ck(result_preview.call("open_l6b",page).is_empty() and not is_instance_valid(page.get("_result_panel_d3")),tag+"_EARLY_RESULT_FENCE"):return
        ok=page.call("configure_motion_b",motion,docs) and page.call("configure_order_f1") and page.call("configure_float_d")
        if not ck(ok and page.call("normal_report_c")["ready"] and page.call("float_report_d")["ready"] and page.get("_phase_b")=="ENTRY_MOTION" and not page.get("_clock_on") and same(hp_now(),ex["initial_hp"]),tag+"_CLOCK_CONFIG"):return
        for i in range(200):
            if page.get("_phase_b")!="ENTRY_MOTION":break
            if not advance_clock(0.05):push_error("93D7L6B_CHECK_FAIL "+tag+"_ENTRY_CLOCK");finish(2);return
            if i%12==0:await process_frame
        ok=page.get("_phase_b")=="ENTRY_READY" and page.call("begin_chuji_b1")
        if ok:
            for i in range(30):
                if not advance_clock(0.05):ok=false;break
                if i%12==0:await process_frame
        ok=ok and page.call("start_replay_b")
        if not ck(ok and page.call("effects_report_b1")["intro_done"] and page.get("_phase_b")=="REPLAY" and same(hp_now(),ex["initial_hp"]) and hp_bars_match(ex["initial_hp"],ex["initial_hp"]),tag+"_INTRO_COMPLETE"):return
        if not await shot(tag+"_Opening"):finish(2);return
        var checkpoints: Array=[];var first_hurt: Dictionary={};var loop_ok: bool=true;var steps: int=0
        for i in range(4000):
            if page.get("_phase_b")=="COMPLETE":break
            steps+=1
            if not advance_clock(1.0/60.0):loop_ok=false;break
            var floats: Array=page.get("_hp_history_d")
            if first_hurt.is_empty() and not floats.is_empty():
                var fp: Dictionary=page.call("float_report_d");var glyph_ok: bool=false
                for f in fp["pool"]:
                    if f["visible"] and f["bound"] and int(f["glyphs"])>0:glyph_ok=true
                first_hurt={"hp":hp_now(),"event":hp_events()[0],"glyph_ok":glyph_ok}
                if not await shot(tag+"_FirstHurt"):finish(2);return
            var hist: Array=page.get("_normal_history_c")
            if hist.size()>checkpoints.size():
                if hist.size()!=checkpoints.size()+1:loop_ok=false;break
                var a: Dictionary=hist.back();var d: Dictionary=page.call("snapshot");var hp: Dictionary=hp_now()
                if a["targets"].size()!=1 or not hp_bars_match(hp,ex["initial_hp"]):loop_ok=false;break
                checkpoints.append({"round":int(d["round"]),"caster":str(a["caster"]),"target":int(a["targets"][0]),"variant":int(a["variant"]),"ticket":int(a["ticket"]),"hp":hp})
            if i%30==0:await process_frame
        var nr: Dictionary=page.call("normal_report_c");var dr: Dictionary=nr["motion"]["driver"];var rt: Dictionary=dr["clock"]["runtime"]
        print("93D7L6B_DETAIL ",tag," checkpoints=",JSON.stringify(checkpoints)," first_hurt=",JSON.stringify(first_hurt)," phase=",nr["motion"]["phase"]," fault=",nr["motion"]["fault"])
        if not ck(not first_hurt.is_empty() and first_hurt.get("glyph_ok",false) and same(first_hurt.get("hp",{}),ex["actions"][0]["hp"]) and same(first_hurt.get("event",{}),ex["hurts"][0]),tag+"_FIRST_HURT"):return
        if not ck(loop_ok and same(checkpoints,ex["actions"]),tag+"_ACTION_HP_PARITY"):return
        var rounds: Array=[];var round_ends: Array=[];var begins: Array=[];var ends: Array=[]
        for e in dr["trace"]:
            if e["kind"]=="round_begin":rounds.append(int(e["round"]))
            if e["kind"]=="round_end":round_ends.append(int(e["round"]))
            if e["kind"]=="action_begin":begins.append({"round":int(e["round"]),"caster":str(int(e["pos"])),"variant":int(e["variant"]),"ticket":int(e["ticket"]),"mode":e["mode"],"type":int(e["type"])})
            if e["kind"]=="action_end":ends.append(int(e["ticket"]))
        var expect_rounds: Array=[];var expect_begins: Array=[];var expect_ends: Array=[]
        for i in range(1,int(ex["rounds"])+1):expect_rounds.append(i)
        for a in ex["actions"]:
            expect_begins.append({"round":int(a["round"]),"caster":a["caster"],"variant":int(a["variant"]),"ticket":int(a["ticket"]),"mode":"CLOCK","type":2});expect_ends.append(int(a["ticket"]))
        if not ck(same(rounds,expect_rounds) and same(round_ends,expect_rounds) and same(begins,expect_begins) and same(ends,expect_ends),tag+"_ROUND_ACTION_ORDER"):return
        var hurts: Array=hp_events();var events: Array=[];var deaths: Array=[]
        for e in rt["events"]:
            if e["kind"]=="hp":events.append({"pos":int(e["pos"]),"value":int(e["value"]),"critical":int(e.get("critical",0))==1,"kind":"hp","font":"red"})
            if e["kind"]=="death":deaths.append(int(e["pos"]))
        if not ck(same(hurts,ex["hurts"]) and same(events,ex["hurts"]),tag+"_FLOAT_EVENT_PARITY"):return
        var final_hp: Dictionary=hp_now();var view: Dictionary=page.call("view_report");var dead_ok: bool=true
        for k in final_hp:
            var dead: bool=final_hp[k]==0
            dead_ok=dead_ok and rt["dead"][k]==dead and view["rows"][k]["visible"]!=dead
        if not ck(same(final_hp,ex["final_hp"]) and same(deaths,ex["deaths"]) and dead_ok and hp_bars_match(final_hp,ex["initial_hp"]) and int(page.call("outer_report_b2")["death_sound_requests"])==deaths.size(),tag+"_DEATH_AND_FINAL_HP"):return
        if not ck(nr["motion"]["phase"]=="COMPLETE" and nr["motion"]["fault"]=="" and dr["phase"]=="PLAYBACK_COMPLETE" and nr["active"].is_empty() and int(dr["round"])==int(ex["rounds"]) and view["round"]==str(int(ex["rounds"]))+"/30" and steps<4000 and not page.get("_clock_on"),tag+"_TAIL_COMPLETE"):return
        if not ck(not dr["settlement_authorized"] and not v["settlement_authorized"] and not v["combat_authorized"] and not v["trusted_report_bound"] and not v["published"] and scene.get("_a5_ui_account")==null and not is_instance_valid(page.get("_result_panel_d3")) and not page.get("_drop_ready_d2"),tag+"_NO_SETTLEMENT"):return
        if not await shot(tag+"_Final"):finish(2);return
        witness[tag]={"wire":v["wire"],"initial_hp":ex["initial_hp"],"first_hurt":first_hurt,"actions":checkpoints,"rounds":rounds,"round_ends":round_ends,"hurts":hurts,"deaths":deaths,"final_hp":final_hp,"phase":dr["phase"],"motion_phase":nr["motion"]["phase"],"result_type":report["m_result"]["m_type"],"steps":steps,"settlement_authorized":false}
        # Original PlayResult waits two frames after settling. Here there is NO settling.
        # Give the completed playback two frames before the detached result projection.
        await process_frame;await process_frame
        var snapshot_before: Dictionary=page.call("snapshot").duplicate(true)
        OS.set_environment("JN_O13_T8L6B_EXPLICIT_TEST","0")
        if not ck(result_preview.call("open_l6b",page).is_empty() and not is_instance_valid(page.get("_result_panel_d3")),tag+"_RESULT_DEFAULT_FENCE"):return
        OS.set_environment("JN_O13_T8L6B_EXPLICIT_TEST","1")
        var rp: Dictionary=result_preview.call("prepare_l6b",page)
        var ally_key: String="2" if tag=="WIRE_ENEMY_WIN" else "0"
        var win: bool=int(ex["result_type"])==1
        var percent: float=float(ex["final_hp"][ally_key])*100.0/float(ex["initial_hp"][ally_key])
        print("93D7L6B_DETAIL ",tag," projection=",JSON.stringify(rp))
        if not ck(not rp.is_empty() and same(rp.get("final_hp",{}),ex["final_hp"]) and rp.get("leader_pos",-1)==int(ally_key) and rp.get("leader_card_id",0)==151102912 and rp.get("portrait","")=="Res/Cards/Alats/151102002_0.png" and rp.get("portrait_source","")=="INITIAL_REPORT_STATE_ONLY" and rp.get("portrait_state",0)==1,tag+"_RESULT_SOURCE"):return
        var opened: Dictionary=result_preview.call("open_l6b",page)
        var panel: Control=page.get("_result_panel_d3") as Control
        if not ck(same(opened,rp) and is_instance_valid(panel) and panel.name=="UIResult" and panel.get_parent()==page and scene.get("_fight_result_owner_k7")==page and page.get_parent()==scene,tag+"_RESULT_NATIVE_OWNER"):return
        if not ck(page.call("tick_result_d3",1.2),tag+"_RESULT_TICK"):return
        var rr: Dictionary=page.call("result_report_d3");var rd: Dictionary=rr["data"]
        var portrait: TextureRect=panel.get_node_or_null("ResultHeader/PortraitClip/idCartoon") as TextureRect
        var head: TextureRect=panel.get_node_or_null("idSprite1") as TextureRect
        var close: TextureButton=panel.get_node_or_null("idBack") as TextureButton
        var close_text: Control=null
        if is_instance_valid(close):close_text=close.get_node_or_null("Text") as Control
        if not ck(rr["ready"] and rr["title"]==("战斗胜利" if win else "战斗失败") and rr["stars"]==0 and rr["bars"].size()==1 and absf(float(rr["bars"][0])-percent)<0.001 and rd["m_attacker_win"]==win and int(rd["m_cardsXueLiang"][0]["m_resultHP"])==int(ex["final_hp"][ally_key]) and is_instance_valid(portrait) and portrait.texture!=null and portrait.get_meta("source_path","")==rp["portrait"] and is_instance_valid(head) and head.texture!=null and head.get_meta("source_path","")=="Res/Cards/head/151102002.png" and is_instance_valid(close_text) and close_text.get_meta("text","")=="关 闭",tag+"_RESULT_VISUAL_BIND"):return
        var reward_free: bool=true
        for k in ["m_exp","m_money","m_gold","m_star","m_yuanzhengbi","m_exploit","m_reputation"]:
            reward_free=reward_free and int(rd[k])==0
        for k in rd["m_drop_items"]:reward_free=reward_free and rd["m_drop_items"][k].is_empty()
        var no_prize: Label=panel.get_node_or_null("idNoPrize") as Label
        if not ck(reward_free and not rr["normal_items_pending"] and is_instance_valid(no_prize) and no_prize.visible and no_prize.text=="没有获得道具" and panel.get_node_or_null("idMoneyLB")==null and panel.get_node_or_null("idGoldLB")==null and not is_instance_valid(page.get("_kill_panel_d3c")),tag+"_RESULT_ZERO_REWARD"):return
        if not ck(not rr["settlement_authorized"] and not rp["settlement_authorized"] and same(snapshot_before,page.call("snapshot")) and same(hp_now(),ex["final_hp"]) and result_preview.call("open_l6b",page).is_empty() and not page.call("open_result_d3",{}) and scene.get("_a5_ui_account")==null and scene.get("_fight_result_owner_k7")==page,tag+"_RESULT_READ_ONLY"):return
        witness[tag]["result"]={"title":rr["title"],"win":win,"stars":rr["stars"],"bars":rr["bars"],"leader_pos":rp["leader_pos"],"leader_card_id":rp["leader_card_id"],"portrait":rp["portrait"],"portrait_source":rp["portrait_source"],"final_hp":rp["final_hp"],"reward_free":reward_free,"settlement_authorized":false}
        if not await shot(tag+"_Result"):finish(2);return
        # Exercise the existing result close button callback, not a direct Main close.
        close.pressed.emit();await process_frame;await process_frame;await process_frame
        if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null and scene.call("_result_entry_available_k7") and same(initial_shell,shell()),tag+"_CLOSE_RESTORE"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L6B_WITNESS"),FileAccess.WRITE)
    if f==null:finish(2);return
    f.store_string(JSON.stringify(witness));f.close()
    if not ck(FileAccess.file_exists(OS.get_environment("JN_O13_T8L6B_WITNESS")),"WITNESS_WRITTEN"):return
    print("93D7L6B_PASS checks="+str(checks));finish(0)
