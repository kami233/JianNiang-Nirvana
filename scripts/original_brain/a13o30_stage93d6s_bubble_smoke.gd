extends SceneTree
const Bubble=preload("res://scripts/original_brain/original_cultivation_phase_bubble_stage93d6s.gd")
var count: int=0
func _initialize() -> void: call_deferred("go")
func check(ok: bool,tag: String) -> bool:
    if not ok:
        print("93D6S_CHECK_FAIL "+tag);quit(1);return false
    count+=1;print("93D6S_CHECK_PASS "+tag);return true
func go() -> void:
    if not check(OS.get_environment("JN_O13_STAGE93D6S_EXPLICIT_TEST")=="1","MODE"): return
    if not check(Bubble.source_kind(148201302)=="XiaoGuai" and Bubble.source_kind(158301002)=="Boss","LUA_MONSTER_BOSS"): return
    if not check(Bubble.source_kind(158403001)=="Boss" and Bubble.source_kind(158403601)=="Boss","LUA_FLOAT_DEBT"): return
    if not check(Bubble.phase_key(148201302,158301002)=="XGJHBS" and Bubble.phase_key(158301302,158403001)=="" and Bubble.phase_key(158403601,154402001)=="MGJHJN","HISTORICAL_PHASE_KEYS"): return
    if not check(Bubble.phase_key(158301002,158301102)=="" and Bubble.phase_key(0,158301002)=="","NO_SAME_STAGE"): return
    var node: Control=Bubble.new();node.size=Vector2(640,1138);root.add_child(node)
    var font: Font=load("res://legacy_res/UIFont/fzzy.ttf") as Font
    if not check(node.call("play_transition",148201302,158301002,font),"BUBBLE_START"): return
    node.set_process(false)
    var bg: TextureRect=node.get("bubble") as TextureRect
    var label: Label=node.get("phrase") as Label
    if not check(bg.texture is AtlasTexture and (bg.texture as AtlasTexture).region==Rect2(192,66,316,177) and label.text=="终于可以脱离杂鱼身份了。" and label.size==Vector2(252,60),"SOURCE_ATLAS_TEXT"): return
    if not check(bg.scale.is_equal_approx(Vector2(0.1,0.1)) and is_equal_approx(bg.modulate.a,102.0/255.0) and is_equal_approx(label.modulate.a,20.0/255.0),"FRAME_0"): return
    node.call("apply_frame",14.0)
    if not check((bg.position+bg.size*0.5).is_equal_approx(Vector2(479,497.6)) and (label.position+label.size*0.5).is_equal_approx(Vector2(482.55,500)) and bg.scale.is_equal_approx(Vector2.ONE) and label.scale.is_equal_approx(Vector2.ONE) and is_equal_approx(label.modulate.a,1.0),"FRAME_14"): return
    var pos: Vector2=label.position
    node.call("apply_frame",59.0)
    if not check(label.position.is_equal_approx(pos) and is_equal_approx(bg.modulate.a,1.0),"FRAME_59"): return
    node.call("apply_frame",74.0)
    if not check(is_zero_approx(label.modulate.a) and is_zero_approx(bg.modulate.a) and label.scale.is_equal_approx(Vector2(0.1,0.1)),"FRAME_74"): return
    if not check(not node.call("play_transition",158403601,154402001,font) and node.get("active_key")=="XGJHBS","REENTRY_FENCE"): return
    node.call("_process",2.5)
    if not check(not bg.visible and not label.visible and node.get("busy"),"TIMELINE_END_LOCK_RETAINED"): return
    node.call("_process",1.5)
    if not check(not node.get("busy") and node.get_child_count()==0,"FOUR_SECOND_RELEASE"): return
    if not check(not node.call("play_transition",158301302,158403001,font),"RAW_LUA_SECOND_STAGE_FENCE"): return
    if not check(node.call("play_transition",158403601,154402001,font) and node.get("phrase").text=="净化之光将洗净我的核心。","TERMINAL_PHASE"): return
    node.queue_free();await process_frame
    print("93D6S_PASS checks="+str(count));quit(0)
