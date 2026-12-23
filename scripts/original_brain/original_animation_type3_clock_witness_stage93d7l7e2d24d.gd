extends Node
# D24D formally-gated type-3 CLOCK/O2 source METHOD-track receipt.
# Does not consume HP, start equipment effects, finish actions or touch settlement.
# All source records below are byte/semantic validated against D22 XML via D24C.
const SOURCE_ROUTES: Dictionary = {"3/1":{"name":"TLJianpao_D1","source_path":"SOURCE/Model/Fight/Skill/SkillAttack/NavalGun/TLJianpao_D1.xml","fps":30,"duration_frames":114,"groups":[{"source_t":0.8,"seconds":3.04,"events":[{"source_index":0,"source_t":0.8,"name":"hurt"}]},{"source_t":0.99,"seconds":3.762,"events":[{"source_index":1,"source_t":0.99,"name":"kill"}]}],"events":[{"source_index":0,"source_t":0.8,"name":"hurt"},{"source_index":1,"source_t":0.99,"name":"kill"}],"cast":"Model/Fight/Skill/SkillAttack/NavalGun/TLJianpao_D1"},"3/2":{"name":"TLJianpao_D1","source_path":"SOURCE/Model/Fight/Skill/SkillAttack/NavalGun/TLJianpao_D1.xml","fps":30,"duration_frames":114,"groups":[{"source_t":0.8,"seconds":3.04,"events":[{"source_index":0,"source_t":0.8,"name":"hurt"}]},{"source_t":0.99,"seconds":3.762,"events":[{"source_index":1,"source_t":0.99,"name":"kill"}]}],"events":[{"source_index":0,"source_t":0.8,"name":"hurt"},{"source_index":1,"source_t":0.99,"name":"kill"}],"cast":"Model/Fight/Skill/SkillAttack/NavalGun/TLJianpao_D1"},"3/3":{"name":"TLFeiji_LV1","source_path":"SOURCE/Model/Fight/Skill/SkillAttack/Plane/TLFeiji_LV1.xml","fps":30,"duration_frames":180,"groups":[{"source_t":0.8,"seconds":4.8,"events":[{"source_index":0,"source_t":0.8,"name":"hurt"}]},{"source_t":0.99,"seconds":5.9399999999999995,"events":[{"source_index":1,"source_t":0.99,"name":"kill"}]}],"events":[{"source_index":0,"source_t":0.8,"name":"hurt"},{"source_index":1,"source_t":0.99,"name":"kill"}],"cast":"Model/Fight/Skill/SkillAttack/Plane/TLFeiji_LV1"},"3/4":{"name":"TLFeiji_ZS","source_path":"SOURCE/Model/Fight/Skill/SkillAttack/Plane/TLFeiji_ZS.xml","fps":30,"duration_frames":185,"groups":[{"source_t":0.95,"seconds":5.858333333333333,"events":[{"source_index":0,"source_t":0.95,"name":"hurt"}]},{"source_t":0.99,"seconds":6.105,"events":[{"source_index":1,"source_t":0.99,"name":"kill"}]}],"events":[{"source_index":0,"source_t":0.95,"name":"hurt"},{"source_index":1,"source_t":0.99,"name":"kill"}],"cast":"Model/Fight/Skill/SkillAttack/Plane/TLFeiji_ZS"},"3/5":{"name":"TLJianpao_LV2","source_path":"SOURCE/Model/Fight/Skill/SkillAttack/NavalGun/TLJianpao_LV2.xml","fps":30,"duration_frames":135,"groups":[{"source_t":0.95,"seconds":4.275,"events":[{"source_index":0,"source_t":0.95,"name":"hurt"}]},{"source_t":0.99,"seconds":4.455,"events":[{"source_index":1,"source_t":0.99,"name":"kill"}]}],"events":[{"source_index":0,"source_t":0.95,"name":"hurt"},{"source_index":1,"source_t":0.99,"name":"kill"}],"cast":"Model/Fight/Skill/SkillAttack/NavalGun/TLJianpao_LV2"},"3/6":{"name":"TLJianpao_ZS","source_path":"SOURCE/Model/Fight/Skill/SkillAttack/NavalGun/TLJianpao_ZS.xml","fps":30,"duration_frames":135,"groups":[{"source_t":0.95,"seconds":4.275,"events":[{"source_index":0,"source_t":0.95,"name":"hurt"}]},{"source_t":0.99,"seconds":4.455,"events":[{"source_index":1,"source_t":0.99,"name":"kill"}]}],"events":[{"source_index":0,"source_t":0.95,"name":"hurt"},{"source_index":1,"source_t":0.99,"name":"kill"}],"cast":"Model/Fight/Skill/SkillAttack/NavalGun/TLJianpao_ZS"}}
var _page: Control
var _ticket: int=-1
var _variant: int=-1
var _spec: Dictionary={}
var _player: AnimationPlayer
var _trace: Array=[]
var _callbacks: int=0
var _done: bool=false
var _fault: bool=false
var _signal: bool=false
func begin(page: Control, ticket: int) -> bool:
    if OS.get_environment("JN_D24D_EXPLICIT")!="1" or _player!=null or not is_instance_valid(page):return false
    if OS.get_environment("JN_O13_T8L7E2M_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8L7E2O2_EXPLICIT_TEST")!="1":return false
    var s: Dictionary=page.call("snapshot")
    var route: Dictionary=s.get("clock",{}).get("active",{}).get("route",{})
    var variant: int=int(route.get("variant",-1))
    var key: String="3/"+str(variant)
    if not SOURCE_ROUTES.has(key) or s.get("phase","")!="ACTIVE" or s.get("mode","")!="CLOCK":return false
    if ticket<=0 or int(s.get("ticket",-1))!=ticket or bool(s.get("settlement_authorized",true)):return false
    var spec: Dictionary=SOURCE_ROUTES[key]
    if str(route.get("cast",""))!=str(spec.get("cast","")) or not bool(route.get("root_clock_supported",false)) or not route.get("receiver_policy",{}).is_empty():return false
    var window: Dictionary=route.get("receiver_window",{})
    if int(window.get("fps",-1))!=30 or int(window.get("parent_duration",-1))!=int(spec["duration_frames"]):return false
    var events: Array=route.get("events",[])
    var desired: Array=spec.get("events",[])
    if events.size()!=2 or desired.size()!=2:return false
    for i in range(2):
        if str(events[i].get("name",""))!=str(desired[i].get("name","")) or not is_equal_approx(float(events[i].get("t",-1)),float(desired[i].get("source_t",-2))):return false
    _page=page;_ticket=ticket;_variant=variant;_spec=spec
    _player=AnimationPlayer.new();add_child(_player);_player.root_node=NodePath("..")
    var anim:=Animation.new();anim.length=float(spec["duration_frames"])/30.0;anim.loop_mode=Animation.LOOP_NONE
    var track: int=anim.add_track(Animation.TYPE_METHOD);anim.track_set_path(track,NodePath("."))
    for g in spec["groups"]:
        anim.track_insert_key(track,float(g["seconds"]),{"method":&"_on_source_method","args":[g["events"].duplicate(true)]})
    var lib:=AnimationLibrary.new();lib.add_animation(&"type3_source",anim);_player.add_animation_library(&"",lib)
    _player.callback_mode_method=AnimationMixer.ANIMATION_CALLBACK_MODE_METHOD_IMMEDIATE
    _player.animation_finished.connect(_on_finished)
    _player.play(&"type3_source")
    return true
func _on_source_method(events: Array) -> void:
    if _done or _fault or OS.get_environment("JN_D24D_EXPLICIT")!="1" or not is_instance_valid(_page):_fault=true;return
    _callbacks+=1
    if _callbacks>2 or events.size()!=1:_fault=true;return
    for raw in events:
        _trace.append({"name":str(raw["name"]),"source_index":int(raw["source_index"]),"source_t":float(raw["source_t"]),"callback":_callbacks})
    print("D24D_METHOD_CALLBACK index=",_callbacks," variant=",_variant," events=",JSON.stringify(events))
func _on_finished(name: StringName) -> void:
    if name!=&"type3_source" or _done:return
    _signal=true;_done=true
    var expected: Array=_spec.get("events",[])
    if _callbacks!=2 or _trace.size()!=2 or expected.size()!=2:
        _fault=true;return
    for i in range(2):
        if str(_trace[i].get("name",""))!=str(expected[i].get("name","")) or int(_trace[i].get("source_index",-1))!=int(expected[i].get("source_index",-2)) or not is_equal_approx(float(_trace[i].get("source_t",-1)),float(expected[i].get("source_t",-2))):_fault=true
func report() -> Dictionary:
    return {"ok":_done and not _fault,"done":_done,"fault":_fault,"animation_finished_signal":_signal,"method_callbacks":_callbacks,"trace":_trace.duplicate(true),"clock_consumer":false,"clock_owner":"O2","source_cast":str(_spec.get("cast","")),"variant":_variant,"ticket":_ticket,"duration_frames":int(_spec.get("duration_frames",0)),"fps":int(_spec.get("fps",0)),"godot_method_track":true,"cocos_runtime":false,"settlement":false}
func close() -> void:
    if is_instance_valid(_player):_player.stop();_player.queue_free()
    _player=null;_page=null
