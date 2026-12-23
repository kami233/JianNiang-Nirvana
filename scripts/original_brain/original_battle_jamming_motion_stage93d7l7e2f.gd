extends "res://scripts/original_brain/original_battle_jamming_lifecycle_stage93d7l7e2d.gd"
# Local preview only. Source keyframes are literal; timing/coordinate mapping is not native certification.
const TRACKS: Dictionary = {"NodePosX":[[0.0,0.0],[1.0,-10.0],[2.0,10.0],[3.0,-5.0],[5.0,5.0],[7.0,-5.0],[9.0,5.0],[11.0,-5.0],[16.0,0.0]],"NodePosY":[[0.0,0.0],[1.0,15.0],[2.0,-20.0],[3.0,20.0],[5.0,-20.0],[7.0,15.0],[9.0,-25.0],[11.0,15.0],[16.0,0.0]],"NodeRotationX":[[0.0,0.0],[1.0,8.49],[2.0,5.4],[3.0,2.82],[5.0,-2.71],[7.0,0.0]],"NodeScaleX":[[0.0,0.0],[1.0,-0.05],[2.0,0.0],[3.0,-0.05],[5.0,0.0],[7.0,-0.05],[9.0,0.0],[11.0,-0.05],[16.0,0.0]],"NodeScaleY":[[0.0,0.0],[1.0,-0.04],[2.0,0.0],[3.0,-0.05],[5.0,0.0],[7.0,-0.05],[9.0,0.0],[11.0,-0.05],[16.0,0.0]]}
const HIT_START: float=225.2
const HIT_END: float=245.2
var caster_ref_f: WeakRef
var receiver_ref_f: WeakRef
var return_from_f: Vector2
var return_to_f: Vector2
var return_live_f: bool=false
var return_last_f: Vector2
var receiver_base_f: Array=[]
var receiver_last_f: Array=[]
var receiver_live_f: bool=false
var receiver_admitted_f: bool=false
func fence() -> bool:
    return super.fence() and OS.get_environment("JN_O13_T8L7E2F_EXPLICIT_TEST")=="1"
func sample_track_f(key: String,t: float) -> float:
    if not TRACKS.has(key) or not is_finite(t) or t<0.0 or t>=17.0:return 0.0
    var rows: Array=TRACKS[key]
    for i in range(1,rows.size()):
        if t<=float(rows[i][0]):
            return lerpf(float(rows[i-1][1]),float(rows[i][1]),(t-float(rows[i-1][0]))/(float(rows[i][0])-float(rows[i-1][0])))
    return float(rows.back()[1])
func delta_f(t: float) -> Array:
    return [sample_track_f("NodePosX",t),sample_track_f("NodePosY",t),sample_track_f("NodeRotationX",t),sample_track_f("NodeScaleX",t),sample_track_f("NodeScaleY",t)]
func receiver_transform_f(n: Control) -> Array:
    return [n.position,n.scale,n.rotation,n.visible,n.modulate,n.z_index]
func restore_receiver_f(n: Control) -> void:
    n.position=receiver_base_f[0];n.scale=receiver_base_f[1];n.rotation=receiver_base_f[2]
func release_caster() -> bool:
    var n: Control=comp.get("cell") as Control
    var r: Control=comp.get("target") as Control
    if not is_instance_valid(n) or not is_instance_valid(r):return false
    caster_ref_f=weakref(n);receiver_ref_f=weakref(r);return_from_f=n.position
    if not super.release_caster():return false
    return_to_f=n.position
    return true
func advance_frames(delta: float) -> bool:
    if not super.advance_frames(delta):return false
    if frame==150.0:
        var n: Control=caster_ref_f.get_ref() as Control
        var r: Control=receiver_ref_f.get_ref() as Control
        if not is_instance_valid(n) or not is_instance_valid(r) or n.position!=return_to_f:return fail_local()
        receiver_base_f=receiver_transform_f(r);receiver_last_f=receiver_base_f.duplicate()
        var trace: Array=clock.call("report_local")["trace"]
        var receiver_key: String=comp.get("receiver_key")
        var hp_after: Dictionary=trace[1]["hp_after"]
        if not hp_after.has(receiver_key):return fail_local()
        receiver_admitted_f=r.visible and int(hp_after[receiver_key])>0
        n.position=return_from_f;return_last_f=n.position;return_live_f=true;held_transform=transform_now()
    return true
func advance_tail(delta: float) -> bool:
    if frame<150.0 or released or fault or not is_finite(delta) or delta<=0.0 or delta>1.0:return false
    var n: Control=caster_ref_f.get_ref() as Control
    var r: Control=receiver_ref_f.get_ref() as Control
    if not is_instance_valid(n) or not is_instance_valid(r) or receiver_transform_f(r)!=receiver_last_f:return fail_local()
    if not super.advance_tail(delta):return false
    if return_live_f:
        n.position=return_from_f.lerp(return_to_f,clampf((frame-150.0)/3.0,0.0,1.0));return_last_f=n.position;held_transform=transform_now()
        if frame>=153.0:return_live_f=false
    if receiver_admitted_f and frame>=HIT_START and frame<HIT_END:
        var a: Array=delta_f(frame-HIT_START)
        r.position=receiver_base_f[0]+Vector2(float(a[0]),-float(a[1]));r.scale=receiver_base_f[1]+Vector2(float(a[3]),float(a[4]));r.rotation=float(receiver_base_f[2])-deg_to_rad(float(a[2]));receiver_live_f=true
    elif receiver_live_f:
        restore_receiver_f(r);receiver_live_f=false
    receiver_last_f=receiver_transform_f(r)
    return true
func fail_local() -> bool:
    # Never restore over a competing writer. No visibility/HP/ledger writes here.
    if receiver_live_f and receiver_ref_f!=null:
        var r: Control=receiver_ref_f.get_ref() as Control
        if is_instance_valid(r) and receiver_transform_f(r)==receiver_last_f:restore_receiver_f(r)
    if return_live_f and caster_ref_f!=null:
        var n: Control=caster_ref_f.get_ref() as Control
        if is_instance_valid(n) and n.position==return_last_f:n.position=return_to_f
    receiver_live_f=false;return_live_f=false
    return super.fail_local()
func plain_f(a: Array) -> Array:
    if a.is_empty():return []
    var p: Vector2=a[0];var s: Vector2=a[1]
    return [p.x,p.y,s.x,s.y,rad_to_deg(float(a[2])),a[3]]
func motion_report_f() -> Dictionary:
    var n: Control=caster_ref_f.get_ref() as Control
    var r: Control=receiver_ref_f.get_ref() as Control
    return {"frame":frame,"caster":[n.position.x,n.position.y],"return_from":[return_from_f.x,return_from_f.y],"return_to":[return_to_f.x,return_to_f.y],"return_live":return_live_f,"receiver_base":plain_f(receiver_base_f),"receiver_actual":plain_f(receiver_transform_f(r)),"receiver_admitted":receiver_admitted_f,"receiver_live":receiver_live_f,"delta":delta_f(frame-HIT_START),"native_receiver_end_certified":false,"native_motion_certified":false,"settlement_authorized":false}
