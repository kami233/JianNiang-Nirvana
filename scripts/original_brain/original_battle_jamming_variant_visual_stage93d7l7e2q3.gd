extends "res://scripts/original_brain/original_battle_jamming_variant_clock_stage93d7l7e2q2.gd"
# Explicit local composition only. Never consumes an extra root event.
const ArtQ3=preload("res://scripts/original_brain/original_battle_jamming_variant_art_stage93d7l7e2q1.gd")
var art_q3: RefCounted
var layers_q3: Dictionary={}
var schedule_q3: Dictionary={}
var counts_q3: Dictionary={}
var peaks_q3: Dictionary={}
var first_q3: Dictionary={}
var last_q3: Dictionary={}
var anchors_q3: Dictionary={}
var frame_q3: float=0.0
var end_q3: float=150.0
var released_q3: bool=false
var mounts_freed_q3: bool=false
var tail_frozen_q3: bool=true
var frozen_q3: Dictionary={}
var target_keys_q4a: Array[String]=[]
var multi_q4a: bool=false
# Local Q4B audio owner, independent from visual mounts and battle consumer.
var audio_q4b: bool=false
var audio_owner_q4b: Node
var audio_streams_q4b: Dictionary={}
var audio_plan_q4b: Array[Dictionary]=[]
var audio_events_q4b: Array[Dictionary]=[]
var audio_players_q4b: Array[AudioStreamPlayer]=[]
var audio_clean_q4b: bool=false
var audio_residual_q4b: int=-1
func begin_local(page: Control,ticket: int) -> bool:
    if OS.get_environment("JN_O13_T8L7E2Q3_EXPLICIT_TEST")!="1":return false
    if not super.begin_local(page,ticket) or not variant_q2 in [3,4]:return false
    var s: Dictionary=page.call("snapshot")
    var caster: String=str(int(s["clock"]["runtime"]["active"]["action"]["m_fighter_pos"]))
    var targets: Array=s["clock"]["active"]["targets"]
    # Q3H: this is an event-derived list, not a unique fighter list.
    # Deduplicate ONLY the visual anchor keys. Do not mutate the consumer snapshot.
    var unique_targets: Array[String]=[]
    for raw_target in targets:
        var target_key: String=str(int(raw_target))
        if not unique_targets.has(target_key):unique_targets.append(target_key)
    var cells: Dictionary=page.get("_cells")
    print("93D7L7E2Q3H_TARGET_ANCHOR ticket=",ticket," variant=",variant_q2," raw=",JSON.stringify(targets)," unique=",JSON.stringify(unique_targets))
    multi_q4a=OS.get_environment("JN_O13_T8L7E2Q4A_EXPLICIT_TEST")=="1"
    if unique_targets.is_empty() or not cells.has(caster) or (not multi_q4a and unique_targets.size()!=1):return fail_local()
    for target_key in unique_targets:
        if not cells.has(target_key):return fail_local()
    target_keys_q4a=unique_targets.duplicate()
    var target: Control=cells[unique_targets[0]]
    var center: Vector2=page.call("gun_center_b",caster)
    var endpoint: Vector2=target.position+Vector2(66,80)
    # Local anchors only. Original five distinct binder positions not certified.
    var screen_center: Vector2=page.size*0.5
    var extra: Vector2=Vector2(center.x,endpoint.y) if variant_q2==3 else screen_center
    anchors_q3={"cast":[center.x,center.y],"extra":[extra.x,extra.y],"hit":[endpoint.x,endpoint.y]}
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8L7E2Q3_SCHEDULE")))
    var data_q: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8L7E2Q3_ART")))
    if not raw is Dictionary or not data_q is Dictionary:return fail_local()
    schedule_q3=raw.get(str(variant_q2),{})
    if schedule_q3.size()!=3:return fail_local()
    # Keep single-target Q3 receipts byte-for-byte compatible when the new gate is off.
    if multi_q4a:
        var hit_spec: Dictionary=schedule_q3["hit"].duplicate(true)
        schedule_q3.erase("hit");anchors_q3.erase("hit")
        for target_key in target_keys_q4a:
            var cell: Control=cells[target_key]
            var pos: Vector2=cell.position+Vector2(66,80)
            var hit_key: String="hit_"+target_key
            schedule_q3[hit_key]=hit_spec.duplicate(true)
            anchors_q3[hit_key]=[pos.x,pos.y]
    art_q3=ArtQ3.new()
    if not art_q3.call("configure",data_q):return fail_local()
    for key in schedule_q3:
        var spec: Dictionary=schedule_q3[key]
        var tree_name: String=spec["tree"]
        if not data_q["trees"].has(tree_name) or float(data_q["trees"][tree_name]["duration"])!=float(spec["duration"]):return fail_local()
        var sampler: RefCounted=ArtQ3.new()
        sampler.set("frames",art_q3.get("frames"));sampler.set("additive",art_q3.get("additive"))
        var mount:=Node2D.new();mount.name="JammingQ3_"+str(ticket)+"_"+key
        page.add_child(mount);mount.z_index=45;mount.position=Vector2(float(anchors_q3[key][0]),float(anchors_q3[key][1]));mount.hide()
        sampler.set("mount",mount);sampler.set("tree",sampler.call("build",mount,data_q["trees"][tree_name],"0"))
        layers_q3[key]=sampler;counts_q3[key]=0;peaks_q3[key]=0
        end_q3=maxf(end_q3,ceilf((float(spec["start"])+float(spec["duration"]))*2.0)/2.0)
    audio_q4b=OS.get_environment("JN_O13_T8L7E2Q4B_EXPLICIT_TEST")=="1"
    if audio_q4b and not prepare_audio_q4b(page):return fail_local()
    return draw_q3(0.0)
func draw_q3(f: float) -> bool:
    for key in layers_q3:
        var sampler: RefCounted=layers_q3[key];var spec: Dictionary=schedule_q3[key]
        var mount: Node2D=sampler.get("mount") as Node2D
        if not is_instance_valid(mount):return false
        var local: float=f-float(spec["start"])
        mount.visible=local>=0.0 and local<float(spec["duration"])
        if mount.visible and not sampler.call("sample",local):return false
        var rows: Array=sampler.call("report")
        counts_q3[key]=rows.size();peaks_q3[key]=maxi(int(peaks_q3[key]),rows.size())
        if not rows.is_empty():
            if not first_q3.has(key):first_q3[key]=f
            last_q3[key]=f
    if audio_q4b and not tick_audio_q4b(f):return false
    frame_q3=f;return true
func advance_frames(delta: float) -> bool:
    if OS.get_environment("JN_O13_T8L7E2Q3_EXPLICIT_TEST")!="1" or not is_finite(delta) or delta<=0.0 or delta>1.0 or released_q3:return fail_local()
    var page: Control=_page.get_ref() as Control
    if not is_instance_valid(page):return fail_local()
    if not _done:
        if not super.advance_frames(delta):return fail_local()
        if not draw_q3(_frame):return fail_local()
        if _done:frozen_q3=page.call("snapshot").duplicate(true)
    else:
        if page.call("snapshot")!=frozen_q3:tail_frozen_q3=false;return fail_local()
        if not draw_q3(minf(frame_q3+delta,end_q3)):return fail_local()
        if page.call("snapshot")!=frozen_q3:tail_frozen_q3=false;return fail_local()
    if _done and frame_q3>=end_q3:
        release_q3();released_q3=true
    return true
func release_q3() -> void:
    if audio_q4b:release_audio_q4b()
    var old: Array=[]
    for key in layers_q3:
        var sampler: RefCounted=layers_q3[key]
        old.append(sampler.get("mount"));sampler.call("clear");counts_q3[key]=0
    layers_q3.clear()
    if art_q3!=null:art_q3.call("release");art_q3=null
    mounts_freed_q3=true
    for n in old:
        if is_instance_valid(n):mounts_freed_q3=false
func fail_local() -> bool:
    release_q3();return super.fail_local()
func visual_report_q3() -> Dictionary:
    var result: Dictionary={"variant":variant_q2,"ticket":_ticket,"frame":frame_q3,"end":end_q3,"counts":counts_q3.duplicate(true),"peaks":peaks_q3.duplicate(true),"first":first_q3.duplicate(true),"last":last_q3.duplicate(true),"anchors":anchors_q3.duplicate(true),"released":released_q3,"mounts_freed":mounts_freed_q3,"tail_frozen":tail_frozen_q3,"native_certified":false,"audio_playback_certified":false,"fighter_motion_certified":false,"settlement_authorized":false}
    if multi_q4a:result["target_keys"]=target_keys_q4a.duplicate()
    if audio_q4b:result["audio_q4b"]={"events":audio_events_q4b.duplicate(true),"planned":audio_plan_q4b.size(),"released":audio_clean_q4b,"residual":audio_residual_q4b,"players":audio_players_q4b.size(),"streams":audio_streams_q4b.size(),"owner_freed":not is_instance_valid(audio_owner_q4b),"missing_root_sound":"jinzhan.mp3" if variant_q2==4 else ""}
    return result

func prepare_audio_q4b(page: Control) -> bool:
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8L7E2Q4B_AUDIO")))
    if not raw is Dictionary or not raw.has(str(variant_q2)):return false
    audio_owner_q4b=Node.new();audio_owner_q4b.name="JammingAudioQ4B_"+str(_ticket);page.add_child(audio_owner_q4b)
    for row in raw[str(variant_q2)]:
        var path: String=str(row["path"])
        if not path in ["legacy_res/Sounds/ganraodanxvli.mp3","legacy_res/Sounds/ganraodangongji.mp3","legacy_res/Sounds/Skill/ganraodanshouji.mp3"]:return false
        if not audio_streams_q4b.has(path):
            var stream: AudioStream=load("res://"+path) as AudioStream
            if stream==null or stream.get_length()<=0.0:return false
            audio_streams_q4b[path]=stream
        for key in schedule_q3:
            if key!=row["layer"] and not (row["layer"]=="hit" and str(key).begins_with("hit_")):continue
            var start: float=float(schedule_q3[key]["start"])+float(row["offset"])
            audio_plan_q4b.append({"layer":key,"path":path,"start":start})
    return audio_plan_q4b.size()==2+target_keys_q4a.size()

func tick_audio_q4b(f: float) -> bool:
    if not is_instance_valid(audio_owner_q4b):return false
    for i in range(audio_plan_q4b.size()):
        var row: Dictionary=audio_plan_q4b[i]
        if f<float(row["start"]):continue
        var seen: bool=false
        for event in audio_events_q4b:
            if int(event["index"])==i:seen=true;break
        if seen:continue
        var player:=AudioStreamPlayer.new();player.stream=audio_streams_q4b[row["path"]]
        audio_owner_q4b.add_child(player);audio_players_q4b.append(player);player.play()
        if not player.playing:return false
        audio_events_q4b.append({"index":i,"layer":row["layer"],"path":row["path"],"start":row["start"],"frame":f,"play_accepted":true})
    return true

func release_audio_q4b() -> void:
    if audio_clean_q4b:return
    audio_residual_q4b=0
    for player in audio_players_q4b:
        if is_instance_valid(player):
            player.stop();player.stream=null
            if player.playing or player.stream!=null:audio_residual_q4b+=1
    audio_players_q4b.clear();audio_streams_q4b.clear()
    if is_instance_valid(audio_owner_q4b):audio_owner_q4b.free()
    audio_owner_q4b=null;audio_clean_q4b=audio_residual_q4b==0
