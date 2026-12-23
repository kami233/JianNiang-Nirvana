extends "res://scripts/original_brain/original_reward_owner_handoff_gate_stage41.gd"
const B_GATE=preload("res://scripts/original_brain/original_card_fabao_form_live_index_gate_stage29.gd")
func audit_index_handoff(record: RefCounted,owner: RefCounted,port: RefCounted) -> bool:
    var state: Dictionary=port.call("index_handoff_snapshot")
    var index: RefCounted=port.call("reward_index_view")
    if index==null or state.get("failed",true) or state.get("source_event_replay",true) or not audit_handoff(record,owner,port): return false
    if not index.call("_state_ok") or not is_same(index.get("_owner"),owner) or not is_same(index.get("_record"),record): return false
    var report: Dictionary=B_GATE.new().call("inspect",record,owner.call("status"),index.call("diagnostics"),{"ok":true,"master_blocked":14})
    return report.get("ok",false) and not index.call("can_bind_real_player") and not port.call("can_release_master")
