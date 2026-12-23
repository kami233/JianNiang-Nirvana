extends Node
signal completed(result)
var _page: Control
var _ticket: int = 0
var _route_path: String = ""
var _source: Dictionary = {}
var _player: AnimationPlayer
var _trace: Array = []
var _method_callbacks: int = 0
var _visible_samples: int = 0
var _last_pos: float = 0.0
var _fault: bool = false
var _finished_signal: bool = false
var _done: bool = false
func begin(page: Control, ticket: int, route_path: String, source: Dictionary) -> bool:
    if OS.get_environment("JN_D18_EXPLICIT") != "1" or _player != null or not is_instance_valid(page):
        return false
    var snap: Dictionary = page.call("snapshot")
    if snap["phase"] != "ACTIVE" or snap["mode"] != "OBSERVED" or int(snap["ticket"]) != ticket:
        return false
    if bool(snap.get("settlement_authorized", true)):
        return false
    if route_path != str(snap["clock"]["active"]["route"]["cast"]):
        return false
    if int(source.get("fps",0)) != 30 or int(source.get("duration_frames",0)) != 165:
        return false
    var groups: Array = source.get("groups",[])
    if groups.size() != 2 or groups[0]["events"].size() != 2 or groups[1]["events"].size() != 1:
        return false
    _page=page;_ticket=ticket;_route_path=route_path;_source=source.duplicate(true)
    if not bool(_page.call("begin_art_f2",_ticket)) or not bool(_page.call("sample_art_f2",_ticket,0.0)):
        return false
    _player=AnimationPlayer.new();add_child(_player);_player.root_node=NodePath("..")
    var anim:=Animation.new();anim.length=float(source["duration_frames"])/float(source["fps"]);anim.loop_mode=Animation.LOOP_NONE
    var track:int=anim.add_track(Animation.TYPE_METHOD);anim.track_set_path(track,NodePath("."))
    for g in groups:
        var payload: Array=g["events"].duplicate(true)
        anim.track_insert_key(track,float(g["seconds"]),{"method":&"_source_frame_callback","args":[payload]})
    var lib:=AnimationLibrary.new();lib.add_animation(&"source_callback",anim);_player.add_animation_library(&"",lib)
    _player.animation_finished.connect(_on_animation_finished)
    _player.callback_mode_method=AnimationMixer.ANIMATION_CALLBACK_MODE_METHOD_IMMEDIATE
    _player.speed_scale=8.0;set_process(true);_player.play(&"source_callback")
    return true
func _source_frame_callback(events: Array) -> void:
    if _fault or _done or not is_instance_valid(_page):
        _fault=true;return
    _method_callbacks+=1
    print("D18_METHOD_CALLBACK ",_method_callbacks," position=",_player.current_animation_position)
    for raw in events:
        var e: Dictionary=raw
        if not bool(_page.call("root_order_f1",_ticket,_route_path,float(e["source_t"]),str(e["name"]))):
            _fault=true;return
        _trace.append({"name":str(e["name"]),"source_t":float(e["source_t"]),"source_index":int(e["source_index"]),"callback":_method_callbacks})
func _process(_delta: float) -> void:
    if _done or _fault or _player==null or not is_instance_valid(_page):
        return
    var pos: float=_player.current_animation_position
    var delta_source: float=maxf(0.0,pos-_last_pos)
    if delta_source>0.0:
        if not bool(_page.call("tick_float_d",delta_source)):
            _fault=true;return
        var frame: float=minf(float(_source["duration_frames"]),pos*float(_source["fps"]))
        if not bool(_page.call("sample_art_f2",_ticket,frame)):
            _fault=true;return
        if bool(_page.call("art_report_f2")["active"]): _visible_samples+=1
        _last_pos=pos
func _on_animation_finished(name: StringName) -> void:
    if name != &"source_callback" or _done:return
    _finished_signal=true
    print("D18_ANIMATION_FINISHED callbacks=",_method_callbacks," fault=",_fault," trace=",JSON.stringify(_trace))
    if _fault or not is_instance_valid(_page):
        _done=true;set_process(false);completed.emit(report());return
    var duration: float=float(_source["duration_frames"])/float(_source["fps"])
    if _last_pos<duration:
        if not bool(_page.call("tick_float_d",duration-_last_pos)):_fault=true
        if not bool(_page.call("sample_art_f2",_ticket,float(_source["duration_frames"]))):_fault=true
        _last_pos=duration
    if not _fault and not bool(_page.call("end_root_f1",_ticket,_route_path)):_fault=true
    if not _fault and not bool(_page.call("finish_order_f1",_ticket)):_fault=true
    _done=true;set_process(false);completed.emit(report())
func report() -> Dictionary:
    return {"ok":_done and not _fault,"done":_done,"fault":_fault,"trace":_trace.duplicate(true),"method_callbacks":_method_callbacks,"visible_samples":_visible_samples,"animation_finished_signal":_finished_signal,"native_godot_method_track":true,"cocos_runtime":false}
func close() -> void:
    set_process(false)
    if _player!=null and is_instance_valid(_player):
        _player.stop();_player.queue_free()
    _player=null;_page=null
