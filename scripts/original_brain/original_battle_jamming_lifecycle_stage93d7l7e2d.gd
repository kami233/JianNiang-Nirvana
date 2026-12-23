extends RefCounted
# Explicit diagnostic only. Root event clock is unchanged; tail has no event authority.
const Clock=preload("res://scripts/original_brain/original_battle_jamming_clock_stage93d7l7e2c.gd")
const Composition=preload("res://scripts/original_brain/original_battle_jamming_composition_stage93d7l7e2b.gd")
var clock: RefCounted=Clock.new()
var comp: RefCounted
var owner_ref: WeakRef
var art_data: Dictionary={}
var comp_data: Dictionary={}
var frame: float=0.0
var ticket: int=-1
var released: bool=false
var fault: bool=false
var held_snapshot: Dictionary={}
var held_transform: Array=[]
func fence() -> bool:
    return OS.get_environment("JN_O13_T8L7E2D_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8L7E2C_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8L7E2B_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8F_WRITE")=="0" and OS.get_environment("JN_O13_T8K4_WRITE")=="0"
func configure_visual(a: Dictionary,b: Dictionary) -> bool:
    if owner_ref!=null or not art_data.is_empty() or a.is_empty() or b.is_empty():return false
    art_data=a;comp_data=b;return true
func begin_local(page: Control,t: int) -> bool:
    if owner_ref!=null or fault or not fence() or art_data.is_empty() or not clock.call("begin_local",page,t):return false
    owner_ref=weakref(page);ticket=t
    comp=Composition.new()
    if not comp.call("configure",page,art_data,comp_data) or not comp.call("begin",t):return fail_local()
    return true
func fail_local() -> bool:
    fault=true
    if comp!=null:comp.call("clear");comp=null
    return false
func owner_live() -> bool:
    if owner_ref==null:return false
    var p: Control=owner_ref.get_ref() as Control
    return is_instance_valid(p) and not p.is_queued_for_deletion() and p.get_meta("result_entry_route_k7","")=="REPORT_PREVIEW" and p.get_parent()!=null and p.get_parent().get("_a5_ui_account")==null
func transform_now() -> Array:
    var c: Control=comp.get("cell") as Control
    return [c.position,c.scale,c.rotation,c.modulate,c.z_index]
func release_caster() -> bool:
    var c: Control=comp.get("cell") as Control
    var old: Dictionary=comp.get("old")
    if not is_instance_valid(c) or old.is_empty():return false
    c.position=old["position"];c.scale=old["scale"];c.rotation=old["rotation"];c.modulate=old["modulate"];c.z_index=old["z"]
    # Disable old composition's caster restore on later clear: tail no longer owns it.
    old.clear()
    return true
func advance_frames(delta: float) -> bool:
    if owner_ref==null or fault or released or frame>=150.0 or not is_finite(delta) or delta<=0.0 or delta>1.0:return false
    if not fence() or not owner_live():return fail_local()
    var p: Control=owner_ref.get_ref() as Control
    var target_frame: float=minf(frame+delta,150.0)
    if not comp.call("sample",target_frame):return fail_local()
    if target_frame>=150.0 and not release_caster():return fail_local()
    if not clock.call("advance_frames",delta):return fail_local()
    frame=target_frame
    if frame>=150.0:
        var s: Dictionary=p.call("snapshot")
        if s["phase"]!="ACTION_READY" or not clock.call("report_local")["done"] or p.call("allowed_order_f1",ticket,"OBSERVED"):return fail_local()
        held_snapshot=s.duplicate(true);held_transform=transform_now()
        # Root layers stop; only Flight and Receiver remain under the old preview mount.
        for k in ["Departure","Arrival","Charge"]:comp.call("draw",k,-1.0,Vector2.ZERO)
        for k in ["banner","portrait"]:comp.call("overlay",k,-1.0,Vector2.ZERO)
    return true
func advance_tail(delta: float) -> bool:
    if frame<150.0 or released or fault or not is_finite(delta) or delta<=0.0 or delta>1.0:return false
    if not fence() or not owner_live():return fail_local()
    var p: Control=owner_ref.get_ref() as Control
    if p.call("snapshot")!=held_snapshot or transform_now()!=held_transform:return fail_local()
    frame=minf(frame+delta,529.0)
    var center: Vector2=comp.get("center");var endpoint: Vector2=comp.get("endpoint")
    # Same local interpretation as E2B, not native ScaleWithDuration certification.
    var r: float=(frame-95.0)/434.0;var q: float=clampf(r/0.35,0.0,1.0)
    var ft: float=fposmod(frame-95.0,24.0) if r>=0.0 and r<0.35 else -1.0
    comp.call("draw","Flight",ft,center+(endpoint-center)*0.75*q,Vector2.UP.angle_to(endpoint-center))
    comp.call("draw","Receiver",frame-(95.0+434.0*0.3),endpoint)
    comp.set("last",frame)
    if p.call("snapshot")!=held_snapshot or transform_now()!=held_transform:return fail_local()
    if frame>=529.0:
        var report: Dictionary=comp.call("report")
        for row in report["layers"].values():
            if int(row["count"])!=0:return fail_local()
        comp.call("clear");comp=null;released=true
    return true
func report_local() -> Dictionary:return clock.call("report_local")
func visual_report() -> Dictionary:
    return {"frame":frame,"root_frame":clock.call("report_local")["frame"],"released":released,"fault":fault,"composition":comp.call("report") if comp!=null else {},"local_only":true,"native_receiver_end_certified":false,"settlement_authorized":false}
