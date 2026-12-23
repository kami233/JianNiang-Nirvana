extends RefCounted
# T8H: read-only bridge from a semantically replayed, sealed private T8F receipt.
# Does not make a trusted battle identity, write a ledger, dispatch events, or drive a page.
const StoreH=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
const PageH=preload("res://scripts/original_brain/original_fight_result_stage93d6t7d3.gd")
const PHASES_H=["SETTLING","LAST_HIT","BOX_REVEAL_COMPLETE"]
func deny_h(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"published":false,"settlement_authorized":false,"event_intents":[]}
func scope_h() -> bool:
    return OS.get_environment("JN_O13_T8H_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8F_WRITE")=="0" and OS.get_environment("JN_O9D_CUTPOINT").is_empty()
func read_h(key: String) -> Dictionary:
    if not scope_h(): return deny_h("READ_SCOPE")
    var store: RefCounted=StoreH.new()
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not store.call("attach",path) or not store.call("t8f_scope") or store.call("_owns"): return deny_h("PRIVATE_STORE")
    var fixture: Dictionary=store.call("t8f_fixture")
    if fixture.is_empty() or key!=fixture["key"]: return deny_h("IDENTITY")
    var head: Dictionary=store.call("load_latest")
    if not head.get("ok",false) or head.get("real_player_bound",true) or head.get("master_blocked")!=14 or head.get("published",true) or head.get("orphans",-1)!=0: return deny_h("PRIVATE_HEAD")
    if int(head.get("generation",0))!=288 or not head["transactions"].has(key): return deny_h("NOT_PERSISTED")
    var tx: Dictionary=head["transactions"][key]
    if tx.get("generation")!=288 or tx.get("token")!=head.get("token") or not tx.get("ops") is Array or tx["ops"].size()!=1: return deny_h("TX_BINDING")
    var op: Dictionary=tx["ops"][0]
    if op.get("kind")!="STAGE93D7F_PRIVATE_SETTLEMENT_V1" or not store.call("t8f_binding",key,tx["ops"],288) or not store.call("_same",head["state"],fixture["expected"]): return deny_h("REPLAY_BINDING")
    var receipt: Dictionary=op["receipt"]
    var normal: Array=[];var last: Array=[];var box: Array=[];var rewards: Dictionary={};var historical_events: Array=[]
    for step in receipt["steps"]: historical_events.append_array(step["event_intents"])
    if not store.call("_same",historical_events,fixture["events"]): return deny_h("HISTORICAL_EVENTS")
    for intent in fixture["plan"]["intents"]:
        var phase: String=intent["phase"];var operation: String=intent["operation"]
        if phase=="SETTLING" and operation in ["AddMoney","AddGold","AddExploit","AddExp"]: rewards[operation]=int(intent["requested_delta"])
        if operation!="GainItem": continue
        var row: Dictionary=intent["source_row"].duplicate(true)
        match phase:
            "SETTLING": normal.append(row)
            "LAST_HIT": last.append(row)
            "BOX_REVEAL_COMPLETE":
                if row.get("m_hit")!=1: return deny_h("BOX_HIT")
                box.append(row)
            _: return deny_h("PHASE")
    var page: Control=PageH.new()
    var normal_view: Dictionary=page.call("project_reward_rows_d3a",normal)
    var kill_view: Dictionary=page.call("project_kill_d3c",last)
    # This is ONLY the paid hit row. Unclaimed rows are not preserved by the receipt.
    var box_probe: Dictionary=page.call("project_box_d3c1",box)
    page.free()
    var blockers: Array=["TRUSTED_REPORT_UNBOUND","PVE_NONZERO_CURRENCY_BRANCH_HELD","FULL_BOX_CHOICES_UNBOUND","BOX_VISUAL_HELD","LIVE_ACCOUNT_EVENT_OWNER_HELD","FORMAL_ENTRY_ACCOUNT_BOUND_FENCE"]
    if normal_view.is_empty(): blockers.append("NORMAL_ITEM_CATALOG_HELD")
    if kill_view.is_empty(): blockers.append("LAST_HIT_ITEM_CATALOG_HELD")
    return {"ok":true,"scope":"T8H_PERSISTED_PRIVATE_RECEIPT_ONLY","generation":288,"token":head["token"],"identity":receipt["identity"],"tx_id":key,"receipt_sha256":receipt["receipt_sha256"],"phase_order":PHASES_H.duplicate(),"normal":normal,"last_hit":last,"box_hit_only":box,"reward_amounts":rewards,"account":head["state"].duplicate(true),"historical_events":historical_events,"normal_catalog_ready":not normal_view.is_empty(),"last_hit_catalog_ready":not kill_view.is_empty(),"box_hit_projection_ok":box_probe.get("ok",false),"box_visual_ready":false,"blockers":blockers,"skip_settling":true,"skip_popup_grants":true,"published":false,"settlement_authorized":false,"live_page_binding_allowed":false,"event_intents":[]}
