extends SceneTree
const Art=preload("res://scripts/original_brain/original_battle_jamming_variant_art_stage93d7l7e2q1.gd")
var scene: Control
var page: Control
var watchdog: Timer
var done: bool=false
var checks: int=0
var visual: bool=false
var sampler: RefCounted

func _initialize() -> void:
    watchdog=Timer.new();watchdog.one_shot=true;watchdog.wait_time=300.0
    root.add_child.call_deferred(watchdog);watchdog.timeout.connect(func():finish(3));watchdog.start.call_deferred();call_deferred("_run")
func finish(code: int) -> void:
    if done:return
    done=true;call_deferred("_shutdown",code)
func _shutdown(code: int) -> void:
    if sampler!=null:sampler.call("release");sampler=null
    if is_instance_valid(watchdog):watchdog.stop();watchdog.queue_free()
    if is_instance_valid(scene):scene.call("_close_native_page");scene.queue_free()
    for i in range(24):await process_frame
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7L7E2Q1_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0:print("93D7L7E2Q1_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        if is_instance_valid(page):
            print("93D7L7E2Q1_DETAIL FAILURE ",tag," snapshot=",JSON.stringify(page.call("snapshot"))," marks=",JSON.stringify(page.call("order_report_f1")["history"]))
        push_error("93D7L7E2Q1_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L7E2Q1_CHECK_PASS "+tag);return true
func data(key: String) -> Variant:return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment(key)))
func near(a: Variant,b: Variant) -> bool:
    if a is Dictionary and b is Dictionary:
        if a.size()!=b.size():return false
        for k in a:
            if not b.has(k) or not near(a[k],b[k]):return false
        return true
    if a is Array and b is Array:
        if a.size()!=b.size():return false
        for i in range(a.size()):
            if not near(a[i],b[i]):return false
        return true
    if (a is int or a is float) and (b is int or b is float):return absf(float(a)-float(b))<0.002
    return typeof(a)==typeof(b) and a==b
func shot(n: String) -> bool:
    if not visual:return true
    await process_frame;await RenderingServer.frame_post_draw
    var im: Image=root.get_texture().get_image()
    return im!=null and not im.is_empty() and im.save_png(OS.get_environment("JN_O13_T8L7E1_SHOTS").path_join(n+".png"))==OK
func _run() -> void:
    visual=OS.get_environment("JN_O13_T8L7E1_VISUAL")=="1"
    var data_q: Dictionary=data("JN_O13_T8L7E2Q1_DATA");var oracle: Dictionary=data("JN_O13_T8L7E2Q1_ORACLE")
    var cases: Array=data("JN_O13_T7A_CASES");var config: Dictionary=data("JN_O13_T6E_CONFIG")["config"];var vc: Dictionary=data("JN_O13_T7A_VISUAL_CONFIG")
    vc["fonts"]=data("JN_O13_T7A_FONTS");vc["forms"]=cases[0]["visual"]["forms"]
    var fixture: Dictionary=data("JN_O13_T8L7E2Q1_FIXTURE")
    var gear: String=str(int(fixture["gear"]));config["Fabaos"][gear]=int(fixture["variant"]);vc["Fabaos"][gear]=fixture["gear_config"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("_a5_ui_account")==null and scene.call("_result_entry_available_k7"),"FORMAL_MAIN_UNBOUND"):return
    var ok: bool=scene.call("_open_t7d3_report_preview",fixture["report"].duplicate(true),config,vc,"PVC")
    if ok:page=scene.get("native_page_layer") as Control
    if not ck(ok and is_instance_valid(page) and page.name=="UIFight" and scene.get("_fight_result_owner_k7")==page,"FORMAL_PAGE"):return
    page.set_process(false)
    var before: Dictionary=page.call("snapshot").duplicate(true)
    sampler=Art.new()
    if not ck(sampler.call("configure",data_q),"ATLAS_READY"):return
    for path in ["legacy_res/Sounds/ganraodangongji.mp3","legacy_res/Sounds/ganraodanxvli.mp3","legacy_res/Sounds/Skill/ganraodanshouji.mp3"]:
        var stream: AudioStream=load("res://"+path) as AudioStream
        if not ck(stream!=null and stream.get_length()>0.0,"AUDIO_"+str(path).get_file().get_basename()):return
        stream=null
    var result: Dictionary={}
    for name_s in ["TLGanraodan_LV2_shifang","TLGanraodan_LV2_shifangbaozha","TLGanraodan_LV2_shouji","TLGanraodan_B_shifang","TLGanraodan_B_quanping","TLGanraodan_B_shouji"]:
        var exp: Array=oracle[name_s];var anchor: Vector2=page.size*0.5
        if not ck(sampler.call("begin",page,name_s,anchor),name_s+"_BEGIN"):return
        var peak: int=0;var count: int=0;var shot_frame: int=0
        for i in range(exp.size()):
            if exp[i].size()>peak:peak=exp[i].size();shot_frame=i
        for i in range(exp.size()):
            if not sampler.call("sample",float(i)) or not near(sampler.call("report"),exp[i]):
                print("93D7L7E2Q1_DETAIL ",name_s," frame=",i," actual=",JSON.stringify(sampler.call("report"))," expected=",JSON.stringify(exp[i]));ck(false,name_s+"_SAMPLES");return
            count+=exp[i].size()
            if i==shot_frame:
                if not await shot(name_s):ck(false,name_s+"_SHOT");return
        if not ck(peak>0 and sampler.call("report").is_empty(),name_s+"_SAMPLES"):return
        var mount: Node2D=sampler.get("mount")
        sampler.call("clear")
        if not ck(not is_instance_valid(mount) and page.get_node_or_null("JammingVariantSourceSample")==null,name_s+"_RELEASE"):return
        result[name_s]={"samples":exp.size(),"poses":count,"peak":peak,"shot_frame":shot_frame}
    sampler.call("release");sampler=null
    if not ck(near(page.call("snapshot"),before),"BATTLE_UNCHANGED"):return
    var file:=FileAccess.open(OS.get_environment("JN_O13_T8L7E2I_WITNESS"),FileAccess.WRITE)
    if file==null:finish(2);return
    file.store_string(JSON.stringify({"trees":result,"battle_unchanged":true,"native_certified":false,"audio_playback_certified":false,"settlement_authorized":false}));file.close()
    print("93D7L7E2Q1_PASS checks=",checks);finish(0)
