extends "res://scripts/original_brain/original_master_packet_assembly_stage90c.gd"
const FullRegistry = preload("res://scripts/original_brain/original_full_catalog_master_registry_stage90ca.gd")
func _enabled() -> bool:
    return super._enabled() and OS.get_environment("JN_O10CA_EXPLICIT_TEST")=="1"
func assemble_once(option_speed: int=1, account_failure: bool=false) -> bool:
    if not _enabled() or _assembly_phase!="READY" or _runtime!=null: return false
    var checked: Dictionary=_bootstrap.call("validate_candidate",_raw_packet,_expected_id)
    if not checked.get("ok",false): return false
    _assembly_phase="ASSEMBLING"
    _runtime=FullRegistry.new()
    if not _runtime.call("prepare_repair_fixture",checked["packet"],option_speed,account_failure): return _assembly_failed("PREPARE")
    if not _runtime.call("begin_login_fixture",false): return _assembly_failed("LOGIN_ENDPOINT")
    if not _runtime.call("run_once"): return _assembly_failed("RUN")
    _assembly_phase="ASSEMBLED_PRIVATE"
    return true
func full_catalog_view() -> Dictionary:
    if not _enabled() or _assembly_phase!="ASSEMBLED_PRIVATE" or _runtime==null: return {}
    var v: Dictionary=private_view()
    v["catalog_witness"]=_runtime.call("catalog_witness")
    return v.duplicate(true)
