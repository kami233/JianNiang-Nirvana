extends RefCounted
# Bounded bridge: correlated complete decoded synthetic packet -> existing A10K model registry.
# Never mounts native/global models or grants real account ownership.
const PacketPort = preload("res://scripts/original_brain/original_player_packet_contract_stage90b.gd")
const Registry = preload("res://scripts/original_brain/original_component_registry_stage51.gd")
var _bootstrap: RefCounted = PacketPort.new()
var _runtime: RefCounted = null
var _assembly_phase: String = "NEW"
var _assembly_error: String = ""
var _expected_id: int = 0
var _raw_packet: Dictionary = {}
var _cleanup: Dictionary = {}
var _failed_trace: Dictionary = {}
func _enabled() -> bool:
    return OS.get_environment("JN_O10A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O10B_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O10C_EXPLICIT_TEST")=="1"
func begin_assembly_test(session: String, player_id: int) -> bool:
    if not _enabled() or _assembly_phase!="NEW": return false
    if not _bootstrap.call("begin_packet_test",session,player_id): return false
    _expected_id=player_id
    _assembly_phase="BOOTSTRAP"
    return true
func issue_request() -> Dictionary:
    if not _enabled() or _assembly_phase!="BOOTSTRAP": return {}
    return _bootstrap.call("issue")
func accept_response(session: String,ticket: int,request: int,dest: int,code: int,body: Variant) -> bool:
    if not _enabled() or _assembly_phase!="BOOTSTRAP": return false
    if not _bootstrap.call("accept",session,ticket,request,dest,code,body): return false
    var rep: Dictionary=_bootstrap.call("report")
    if rep["phase"]=="FAILED": _assembly_phase="BOOTSTRAP_FAILED"
    if rep["phase"]=="PACKET_OBSERVED_UNVALIDATED":
        var candidate: Dictionary=_bootstrap.call("candidate_report")["candidate"]
        if not candidate.get("ok",false): return false
        _raw_packet=candidate["packet"].duplicate(true)
        _assembly_phase="READY"
    return true
func _release_runtime() -> bool:
    if _runtime==null: return true
    var ep: RefCounted=_runtime.call("component_endpoint_fixture","SCMaster")
    # Failed registry intentionally hides endpoints; use recorded private registry for cleanup witness.
    if ep==null:
        var entries: Dictionary=_runtime.get("_registry")
        if entries.has("SCMaster"): ep=entries["SCMaster"]["endpoint"]
    var ok: bool=_runtime.call("close_fixture")
    _cleanup={"closed":ok,"registry_phase":_runtime.call("registry_report")["phase"],"live_leases":_runtime.call("owner_report")["live_leases"],"master_net_refs":0 if ep==null else ep.get("net_refs"),"record_released":_runtime.get("_record")==null}
    _runtime=null
    return ok and _cleanup["live_leases"]==0 and _cleanup["master_net_refs"]==0 and _cleanup["record_released"]
func assemble_once(option_speed: int=1, account_failure: bool=false) -> bool:
    if not _enabled() or _assembly_phase!="READY" or _runtime!=null: return false
    # No caller-supplied packet or arbitrary model object enters this method.
    var checked: Dictionary=_bootstrap.call("validate_candidate",_raw_packet,_expected_id)
    if not checked.get("ok",false): return false
    _assembly_phase="ASSEMBLING"
    _runtime=Registry.new()
    if not _runtime.call("prepare_repair_fixture",checked["packet"],option_speed,account_failure):
        return _assembly_failed("PREPARE")
    if not _runtime.call("begin_login_fixture",false): return _assembly_failed("LOGIN_ENDPOINT")
    if not _runtime.call("run_once"): return _assembly_failed("RUN")
    _assembly_phase="ASSEMBLED_PRIVATE"
    return true
func _assembly_failed(stage: String) -> bool:
    _assembly_error=stage+":"+str(_runtime.get("last_error"))
    _failed_trace={"model":_runtime.call("report"),"registry":_runtime.call("registry_report")}
    var released: bool=_release_runtime()
    _bootstrap.call("reset_bootstrap_session")
    _raw_packet={}
    _assembly_phase="FAILED_CLOSED" if released else "FAILED_CLEANUP"
    return false
func private_view() -> Dictionary:
    if not _enabled() or _assembly_phase!="ASSEMBLED_PRIVATE" or _runtime==null: return {}
    var wire: Dictionary=_runtime.get("_wire")
    var record: RefCounted=_runtime.get("_record")
    var owner: RefCounted=_runtime.get("_owner")
    var pure: RefCounted=_runtime.get("_pure")
    var remaining: RefCounted=_runtime.get("_remaining")
    var item: RefCounted=_runtime.get("_item")
    var info: Dictionary=record.get("m_info")
    var alias={"base":is_same(info,wire),"cards":is_same(owner.get("_cards"),wire["m_card_set"]["m_cards"]),"bag":is_same(owner.get("_bag"),wire["m_fabao_set"]["m_fabaos"]),"forms":is_same(owner.get("_forms_wire"),wire["m_form_set"]["m_forms"]),"fleet_runtime":is_same(_runtime.call("component_runtime_fixture","SCCard"),_runtime.call("component_runtime_fixture","SCFabao")) and is_same(_runtime.call("component_runtime_fixture","SCCard"),_runtime.call("component_runtime_fixture","SCForm")),"guard_unbound":not _runtime.get("_guard").call("is_packet_bound")}
    var domain: Dictionary={}
    for name in ["SCFightCounter","SCMail","SCBook","SCBattle"]: domain[name]=pure.call("snapshot",name)
    for name in ["SCFightStar","SCTask","SCActive"]: domain[name]=remaining.call("snapshot",name)
    var missing: Array=[]
    for name in ["SCFriend","SCSelectLimitedBattle","SCSociatyInfo","SCIconList"]:
        if _runtime.call("component_runtime_fixture",name)==null: missing.append(name)
    return {"raw":_raw_packet,"money":info["m_money"],"gold":info["m_gold"],"player_id":info["m_MyId"],"cards":owner.get("_cards"),"bag":owner.get("_bag"),"form1":owner.call("runtime_form",1),"item8001":item.call("get_item_num",8001),"models":domain,"aliases":alias,"unimplemented_runtime":missing,"startup":_runtime.call("report"),"registry":_runtime.call("registry_report"),"event_owner":_runtime.call("owner_report")}.duplicate(true)
func assembly_report() -> Dictionary:
    return {"phase":_assembly_phase,"last_error":_assembly_error,"cleanup":_cleanup,"failed_trace":_failed_trace,"real_player_bound":false,"global_model_assembly_certified":false,"migration_authorized":false,"master_blocked":14}.duplicate(true)
func close_assembly() -> bool:
    if _assembly_phase in ["CLOSED","ASSEMBLING","FAILED_CLOSED","FAILED_CLEANUP"]: return false
    var ok: bool=_release_runtime()
    _bootstrap.call("reset_bootstrap_session")
    _raw_packet={}
    _assembly_phase="CLOSED" if ok else "FAILED_CLEANUP"
    return ok
