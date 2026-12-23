extends "res://scripts/original_brain/original_battle_jamming_motion_stage93d7l7e2f.gd"
# Explicit local preview only. At 153F relinquish ALL fighter transforms.
var detached_g: bool=false
var frozen_receipt_g: Dictionary={}
func fence() -> bool:
    return super.fence() and OS.get_environment("JN_O13_T8L7E2G_EXPLICIT_TEST")=="1"
func detach_g() -> bool:
    if detached_g or fault or released or frame!=153.0 or return_live_f or receiver_live_f or not fence() or not owner_live():return false
    var p: Control=owner_ref.get_ref() as Control
    var s: Dictionary=p.call("snapshot")
    if s!=held_snapshot or s["phase"]!="ACTION_READY" or p.call("allowed_order_f1",ticket,"OBSERVED"):return false
    var old: Dictionary=comp.get("old")
    if not old.is_empty():return false
    frozen_receipt_g=report_local().duplicate(true)
    if not frozen_receipt_g["done"]:return false
    detached_g=true
    return true
func advance_tail(delta: float) -> bool:
    if not detached_g:return super.advance_tail(delta)
    if released or fault or not is_finite(delta) or delta<=0.0 or delta>1.0:return false
    if not fence() or not owner_live() or comp==null or not is_instance_valid(comp.get("mount")) or report_local()!=frozen_receipt_g:return fail_local()
    # No calls to motion or event consumers. Endpoints are frozen E2B local anchors.
    frame=minf(frame+delta,529.0)
    var center: Vector2=comp.get("center");var endpoint: Vector2=comp.get("endpoint")
    var r: float=(frame-95.0)/434.0;var q: float=clampf(r/0.35,0.0,1.0)
    var ft: float=fposmod(frame-95.0,24.0) if r>=0.0 and r<0.35 else -1.0
    comp.call("draw","Flight",ft,center+(endpoint-center)*0.75*q,Vector2.UP.angle_to(endpoint-center))
    comp.call("draw","Receiver",frame-(95.0+434.0*0.3),endpoint)
    comp.set("last",frame)
    if frame>=529.0:
        for row in comp.call("report")["layers"].values():
            if int(row["count"])!=0:return fail_local()
        comp.call("clear");comp=null;released=true
    return true
func handoff_report_g() -> Dictionary:
    return {"frame":frame,"detached":detached_g,"released":released,"fault":fault,"old_ticket":ticket,"root_receipt":report_local(),"fighter_motion_authorized":not detached_g and not released,"native_receiver_end_certified":false,"settlement_authorized":false}
