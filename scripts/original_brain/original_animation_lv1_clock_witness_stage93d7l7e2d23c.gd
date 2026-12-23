extends Node
# D23C: formal, test-gated LV1 CLOCK source-method receipt; O3 remains the ONLY
# damage/visual consumer. This adapter records original XML callbacks and
# NEVER calls root_order_f1, preview_advance/finish or any HP/settlement API.
const SOURCE_CAST: String = "Model/Fight/Skill/SkillAttack/Missile/TLDaodan_LV1"
const SOURCE_XML_SHA256: String = "14D54874824C23ADB8B2969493BF24D1005A71A385A012BB75195D1FEAEA019F"
const SOURCE_FPS: int = 30
const SOURCE_FRAMES: int = 125
const SOURCE_GROUPS: Array = [
    {"source_t":0.8,"events":[{"name":"hurt","source_t":0.8,"source_index":0}]},
    {"source_t":0.99,"events":[{"name":"kill","source_t":0.99,"source_index":1}]}
]
var _page: Control
var _ticket: int = -1
var _variant: int = -1
var _player: AnimationPlayer
var _trace: Array = []
var _callbacks: int = 0
var _finished: bool = false
var _done: bool = false
var _fault: bool = false
func begin(page: Control, ticket: int) -> bool:
    if OS.get_environment("JN_D23C_EXPLICIT")!="1" or _player!=null or not is_instance_valid(page):return false
    if OS.get_environment("JN_O13_T8L7E2M_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O13_T8L7E2O3_EXPLICIT_TEST")!="1":return false
    var s: Dictionary=page.call("snapshot")
    if s.get("phase","")!="ACTIVE" or s.get("mode","")!="CLOCK" or int(s.get("ticket",-1))!=ticket or bool(s.get("settlement_authorized",true)):return false
    var route: Dictionary=s.get("clock",{}).get("active",{}).get("route",{})
    if str(route.get("cast",""))!=SOURCE_CAST or int(route.get("variant",-1)) not in [1,2] or not bool(route.get("root_clock_supported",false)):return false
    if not route.get("receiver_policy",{}).is_empty():return false
    var ev: Array=route.get("events",[])
    if ev.size()!=2 or str(ev[0].get("name",""))!="hurt" or str(ev[1].get("name",""))!="kill":return false
    if not is_equal_approx(float(ev[0].get("t",-1)),0.8) or not is_equal_approx(float(ev[1].get("t",-1)),0.99):return false
    _page=page;_ticket=ticket;_variant=int(route["variant"])
    _player=AnimationPlayer.new();add_child(_player);_player.root_node=NodePath("..")
    var anim:=Animation.new();anim.length=float(SOURCE_FRAMES)/float(SOURCE_FPS);anim.loop_mode=Animation.LOOP_NONE
    var track: int=anim.add_track(Animation.TYPE_METHOD);anim.track_set_path(track,NodePath("."))
    for group in SOURCE_GROUPS:
        anim.track_insert_key(track,float(group["source_t"])*float(SOURCE_FRAMES)/float(SOURCE_FPS),{"method":&"_on_source_method","args":[group["events"].duplicate(true)]})
    var lib:=AnimationLibrary.new();lib.add_animation(&"lv1_xml",anim);_player.add_animation_library(&"",lib)
    _player.callback_mode_method=AnimationMixer.ANIMATION_CALLBACK_MODE_METHOD_IMMEDIATE
    _player.animation_finished.connect(_on_animation_finished)
    _player.play(&"lv1_xml")
    return true
func _on_source_method(events: Array) -> void:
    if _done or _fault or not is_instance_valid(_page) or OS.get_environment("JN_D23C_EXPLICIT")!="1":_fault=true;return
    _callbacks+=1
    if _callbacks>2 or events.size()!=1:_fault=true;return
    for raw in events:
        var ev: Dictionary=raw
        _trace.append({"name":str(ev["name"]),"source_index":int(ev["source_index"]),"source_t":float(ev["source_t"]),"callback":_callbacks})
    print("D23C_METHOD_CALLBACK index=",_callbacks," variant=",_variant," events=",JSON.stringify(events))
func _on_animation_finished(name: StringName) -> void:
    if name!=&"lv1_xml" or _done:return
    _finished=true;_done=true
    if _callbacks!=2 or _trace.size()!=2 or str(_trace[0].get("name",""))!="hurt" or str(_trace[1].get("name",""))!="kill" or int(_trace[0].get("source_index",-1))!=0 or int(_trace[1].get("source_index",-1))!=1:_fault=true
func report() -> Dictionary:
    return {"ok":_done and not _fault,"done":_done,"fault":_fault,"method_callbacks":_callbacks,"trace":_trace.duplicate(true),"animation_finished_signal":_finished,"clock_consumer":false,"clock_owner":"O3","route":SOURCE_CAST,"variant":_variant,"ticket":_ticket,"godot_method_track":true,"cocos_runtime":false,"settlement":false}
func close() -> void:
    if is_instance_valid(_player):_player.stop();_player.queue_free()
    _player=null;_page=null
