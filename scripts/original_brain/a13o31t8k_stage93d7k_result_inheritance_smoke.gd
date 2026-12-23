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
        push_error("93D7K_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0: print("93D7K_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D7K_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D7K_CHECK_PASS "+tag);return true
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
func title_witness(key: String) -> Dictionary:
    var panel: Control=page.get("_result_panel_d3") as Control
    var top: Control=panel.get_node("ResultHeader") as Control
    var text: Control=top.get_node("idText") as Control
    var art: TextureRect=top.get_node("idResultBack") as TextureRect
    var labels_visible: int=0
    for n in text.get_children():
        if n is CanvasItem and n.is_visible_in_tree(): labels_visible+=1
    return {"bitmap_hidden":not text.visible and not text.is_visible_in_tree(),"glyphs_visible":labels_visible,"glyphs":text.get_child_count(),"art_visible":art.is_visible_in_tree(),"art_path":art.get_meta("source_path"),"art_native_size":art.texture!=null and art.size.is_equal_approx(art.texture.get_size()),"xml_order":text.get_index()<art.get_index(),"art_alpha":art.modulate.a,"art_center":[art.position.x+art.size.x*0.5,art.position.y+art.size.y*0.5],"bitmap_scale":text.scale.x,"bitmap_alpha":text.modulate.a,"title":text.get_meta("text"),"key":key}
func title_ok(w: Dictionary,key: String,txt: String) -> bool:
    return w["bitmap_hidden"] and w["glyphs_visible"]==0 and w["glyphs"]==4 and w["art_visible"] and w["art_native_size"] and w["xml_order"] and w["art_alpha"]==1.0 and w["art_path"]=="Res/UIFight/Result/"+key+".png" and w["title"]==txt
func tick_title(dt: float,neutral: bool) -> bool:
    return page.call("tick_pve_d3b",dt) if neutral else page.call("tick_result_d3",dt)
func _run() -> void:
    visual=OS.get_environment("JN_O13_T7D3_VISUAL")=="1"
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    for kind in ["PVC","PVE"]:
        var neutral: bool=kind=="PVE"
        var d: Dictionary=data("JN_O13_T7D3_CASES" if neutral else "JN_O13_T7D3_PVC_CASES")
        for k in ["win","loss"]:
            var tag: String=kind+"_"+str(k).to_upper();var win: bool=k=="win";var report: Dictionary=d[k]
            var key: String="drawn" if neutral else ("victory" if win else "lose")
            var txt: String="战斗结算" if neutral else ("战斗胜利" if win else "战斗失败")
            if not ck(open_page(report,config,vc,kind),tag+"_ENTRY"): return
            if not ck(page.call("preview_intro") and page.call("step_order_f1") and page.call("step_order_f1") and nr()["driver"]["mode"]=="OBSERVED",tag+"_BEGIN"): return
            var ticket: int=int(nr()["driver"]["ticket"]);var path: String=d["route"]["cast"]
            if not ck(page.call("root_order_f1",ticket,path,0.8,"pojia") and page.call("root_order_f1",ticket,path,0.8,"hurt") and page.call("root_order_f1",ticket,path,0.99,"kill") and page.call("end_root_f1",ticket,path) and page.call("finish_order_f1",ticket),tag+"_FINISH"): return
            if not ck(page.call("tick_drop_d2",1.2) and page.call("step_order_f1") and page.call("step_order_f1") and nr()["driver"]["phase"]=="TAIL" and page.call("preview_tail",1.2),tag+"_TAIL"): return
            var snap: Dictionary=nr()["driver"].duplicate(true)
            if not ck(page.call("open_result_pve_d3b" if neutral else "open_result_d3",d["context"]),tag+"_OPEN"): return
            var initial: Dictionary=title_witness(key)
            if not ck(title_ok(initial,key,txt) and is_equal_approx(float(initial["bitmap_scale"]),5.0 if neutral or win else 2.0),tag+"_TITLE_INITIAL"): return
            if not ck(tick_title(0.1,neutral),tag+"_MID_TICK"): return
            var mid: Dictionary=title_witness(key)
            if not ck(title_ok(mid,key,txt) and mid["art_center"]==initial["art_center"] and mid["bitmap_scale"]<initial["bitmap_scale"] and mid["bitmap_scale"]>1.0,tag+"_TITLE_MID"): return
            if not ck(tick_title(1.2,neutral),tag+"_FINAL_TICK"): return
            if neutral:
                if not page.call("begin_pve_drop_d3b") or not tick_title(1.2,true): finish(2);return
            var final: Dictionary=title_witness(key)
            if not ck(title_ok(final,key,txt) and final["art_center"]==initial["art_center"] and is_equal_approx(float(final["bitmap_scale"]),1.0),tag+"_TITLE_FINAL"): return
            if not ck(same(snap,nr()["driver"]) and not page.call("result_report_d3")["settlement_authorized"],tag+"_READ_ONLY"): return
            var panel: Control=page.get_node("UIResult") as Control
            var portrait: TextureRect=panel.find_child("idCartoon",true,false) as TextureRect
            var expected_path: String="Res/Cards/Alats/"+str(d["context"]["leader_icon"])+"_"+str(int(d["context"]["leader_state"])-1)+".png"
            if not ck(is_instance_valid(portrait) and portrait.is_visible_in_tree() and portrait.texture!=null and portrait.get_meta("source_path")==expected_path,tag+"_PORTRAIT_INHERITED"):return
            var expected_bars: Array=[]
            if report.has("m_fighters_hp"):
                for fighter in report["m_fighters"]:
                    if int(fighter["m_pos"])>=6:continue
                    var hp: float=1.0
                    for row in report["m_fighters_hp"]:
                        if int(row["fPos"])==int(fighter["m_pos"]):hp=float(row["fHP"])
                    expected_bars.append(hp*100.0/float(fighter["m_hp_max"]))
            var rr: Dictionary=page.call("result_report_d3");var actual_bars: Array=rr["bars"];var hp_ok: bool=actual_bars.size()==expected_bars.size() and panel.has_node("idDescExpendLabel")
            if hp_ok:
                for i in range(actual_bars.size()):hp_ok=hp_ok and is_equal_approx(float(actual_bars[i]),float(expected_bars[i])) and panel.has_node("idSprite"+str(i+1))
            if not ck(hp_ok,tag+"_DAMAGE_INHERITED"):return
            if not ck(int(rr["stars"])==(int(report["m_result"].get("m_star",0)) if not neutral and win else 0),tag+"_STAR_MODE"):return
            var text: Control=panel.get_node("idBack/Text") as Control
            var glyphs: Array=[[210,66,32,32],[560,330,17,32],[105,0,32,32]]
            var font_ok: bool=text!=null and not (text is Label) and text.get_meta("text","")=="关 闭" and text.size==Vector2(75,30) and text.position==Vector2(49.5,19) and text.get_child_count()==3
            if font_ok:
                for i in range(3):
                    var node: TextureRect=text.get_child(i) as TextureRect
                    var atlas: AtlasTexture=node.texture as AtlasTexture
                    var g: Array=glyphs[i]
                    font_ok=font_ok and atlas!=null and atlas.region==Rect2(g[0],g[1],g[2],g[3]) and node.mouse_filter==Control.MOUSE_FILTER_IGNORE
            if not ck(font_ok,tag+"_CLOSE_SOURCE_FONT"):return
            captures[tag]={"initial":initial,"mid":mid,"final":final,"settlement_authorized":false,"portrait":expected_path,"bars":actual_bars,"stars":rr["stars"],"close_font":"30haohan"}
            if visual:
                await process_frame
                await RenderingServer.frame_post_draw
                var img: Image=root.get_texture().get_image()
                if img==null or img.is_empty() or img.save_png(OS.get_environment("JN_O13_T7D3_SHOTS").path_join(tag+".png"))!=OK: finish(2);return
            scene.call("_close_native_page");await process_frame
            if not ck(not is_instance_valid(page),tag+"_CLOSE"): return
    var out: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T7D3_WITNESS"),FileAccess.WRITE)
    if out==null: finish(2);return
    out.store_string(JSON.stringify(captures));out.close();print("93D7K_PASS checks="+str(count));finish(0)
