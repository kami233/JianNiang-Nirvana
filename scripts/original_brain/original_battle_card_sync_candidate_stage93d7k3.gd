extends RefCounted
# Private fixture projection only: typed stream values, not a network decoder or trusted notification.
const Bridge=preload("res://scripts/original_brain/original_battle_report_candidate_stage93d7k2.gd")
const Ordered=preload("res://scripts/original_brain/original_battle_ordered_candidate_stage93d7d.gd")
const Store=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
const FIXTURE_SHA="e7443562c5bf4d25e12df2953b056532210e16ab6df3f99b43522b9394a046cd"
var _bridge: RefCounted
var _fixture: Dictionary={}
func scope_k3() -> bool:
    return OS.get_environment("JN_O13_T8K3_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8F_WRITE")=="0" and OS.get_environment("JN_O9D_CUTPOINT").is_empty()
func deny_k3(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"published":false,"settlement_authorized":false,"commit_allowed":false,"complete_settlement":false,"event_intents":[]}
func same(a: Variant,b: Variant) -> bool:
    return Store.new().call("_same",a,b)
func uint_k3(v: Variant,limit: int) -> bool:
    return (v is int or v is float) and is_finite(float(v)) and float(v)==floorf(float(v)) and float(v)>=0 and float(v)<=float(limit)
func open_k3() -> Dictionary:
    _bridge=null;_fixture={}
    if not scope_k3():return deny_k3("READ_SCOPE")
    var path: String=OS.get_environment("JN_O13_T8K3_SYNC")
    if FileAccess.get_sha256(path).to_lower()!=FIXTURE_SHA:return deny_k3("FIXTURE_HASH")
    var f: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
    if not f is Dictionary:return deny_k3("FIXTURE")
    var b: RefCounted=Bridge.new()
    var r: Dictionary=b.call("open_k2")
    if not r.get("ok",false):return deny_k3(str(r.get("reason","K2_OPEN")))
    if r["generation"]!=f["base_generation"] or r["token"]!=f["base_token"]:return deny_k3("ANCHOR")
    _bridge=b;_fixture=f
    return {"ok":true,"generation":r["generation"],"token":r["token"],"published":false,"settlement_authorized":false}
func project_sync_k3(state: Dictionary,receipt: Dictionary,notification: Dictionary) -> Dictionary:
    if not scope_k3() or _fixture.is_empty():return deny_k3("READ_SCOPE")
    return project_sync_data_k3(state,receipt,notification,_fixture)
func project_sync_data_k3(state: Dictionary,receipt: Dictionary,notification: Dictionary,fixture: Dictionary) -> Dictionary:
    # Pure projection shared with the sealed Store replay path. No attach, commit or event dispatch.
    if fixture.is_empty():return deny_k3("FIXTURE")
    for k in ["scope","code","identity","raw_sha256","transaction_key","base_generation","base_token"]:
        if not notification.has(k) or not same(notification[k],fixture[k]):return deny_k3("SYNC_BINDING")
    for k in ["identity","raw_sha256","transaction_key"]:
        if receipt.get(k)!=notification[k]:return deny_k3("SYNC_BINDING")
    var ordered: Dictionary=receipt["ordered_receipt"]
    if ordered["base_generation"]!=notification["base_generation"] or ordered["base_token"]!=notification["base_token"]:return deny_k3("SYNC_BINDING")
    var rows: Variant=notification.get("rows")
    if not rows is Array or not uint_k3(notification.get("count"),65535) or int(notification["count"])!=rows.size():return deny_k3("COUNT")
    var members: Dictionary={};var final_hp: Dictionary={};var seen: Dictionary={};var card_indices: Dictionary={}
    for m in receipt["members"]:members[int(m["instance_id"])]=m
    for h in receipt["hp_rows"]:final_hp[int(h["instance_id"])]=h
    for i in range(state["cards"].size()):
        var c: Dictionary=state["cards"][i];card_indices[int(c["m_card_inst_id"])]=i
    var candidate: Dictionary=state.duplicate(true);var changes: Array=[];var events: Array=[]
    for row in rows:
        if not row is Array or row.size()!=4:return deny_k3("ROW_SHAPE")
        if not uint_k3(row[0],4294967295) or not uint_k3(row[1],4294967295) or not uint_k3(row[2],255) or not uint_k3(row[3],4294967295):return deny_k3("WIRE_RANGE")
        var iid: int=int(row[0]);var hp: int=int(row[1]);var damage: int=int(row[2]);var maximum: int=int(row[3])
        if seen.has(iid):return deny_k3("DUPLICATE_INSTANCE")
        if not members.has(iid) or not final_hp.has(iid) or not card_indices.has(iid):return deny_k3("NON_MEMBER")
        var m: Dictionary=members[iid];var h: Dictionary=final_hp[iid];var card: Dictionary=candidate["cards"][card_indices[iid]]
        if card["m_card_id"]!=m["card_id"] or card["m_NowHp"]!=m["hp"] or card["m_NowDamagedState"]!=m["damaged_state"] or card["m_NowMaxHp"]!=m["max_hp"]:return deny_k3("PRESTATE")
        if maximum!=int(m["max_hp"]) or maximum!=int(h["m_hp_max"]):return deny_k3("MAX_HP_MISMATCH")
        if hp>maximum or hp!=int(h["m_resultHP"]):return deny_k3("REPORT_HP_MISMATCH")
        if not damage in [0,1,2,3]:return deny_k3("DAMAGE_DOMAIN")
        seen[iid]=true
        changes.append({"instance_id":iid,"card_id":m["card_id"],"pos":m["pos"],"before_hp":m["hp"],"after_hp":hp,"before_damage":m["damaged_state"],"after_damage":damage,"max_hp":maximum})
        card["m_NowHp"]=hp;card["m_NowDamagedState"]=damage
        events.append("Event_XueLiang_Changed")
    if seen.size()!=members.size():return deny_k3("COVERAGE")
    if not same(notification,fixture):return deny_k3("FIXTURE_CONTENT")
    if not Store.new().call("valid_state",candidate):return deny_k3("STATE_SCHEMA")
    return {"ok":true,"state":candidate,"changes":changes,"sync_event_intents":events}
func candidate_k3(name: String,packet: Dictionary,raw: String,notification: Dictionary) -> Dictionary:
    if not scope_k3() or _bridge==null:return deny_k3("READ_SCOPE")
    var r: Dictionary=_bridge.call("candidate_k2",name,packet,raw)
    if not r.get("ok",false):return deny_k3(str(r.get("reason","REWARD")))
    var rc: Dictionary=r["receipt"]
    var s: Dictionary=project_sync_k3(r["state"],rc,notification)
    if not s.get("ok",false):return s
    var bound: Dictionary=_bridge.call("binding_k2",name,packet,raw)
    if not bound.get("ok",false):return deny_k3("REPORT_BINDING")
    var leader: int=int(bound["leader_instance"]);var leader_row: Dictionary={}
    for c in s["changes"]:
        if int(c["instance_id"])==leader:leader_row=c
    if leader_row.is_empty():return deny_k3("LEADER")
    var pre: String=bound["leader_prebattle_path"]
    var ds: int=int(leader_row["after_damage"]);var suffix: int=ds-1 if ds in [1,2,3] else 0
    # K1 source path already resolved through catalog; only replace final state suffix.
    var post: String=pre.substr(0,pre.length()-6)+"_"+str(suffix)+".png"
    var d: RefCounted=Ordered.new();var reward_events: Array=[]
    for step in rc["ordered_receipt"]["steps"]:reward_events.append_array(step["event_intents"])
    var combined: Dictionary={"kind":"REPORT_AND_CARD_SYNC_PRIVATE_CANDIDATE_V1","scope":"T8K3_SYNTHETIC_NOTIFICATION_ONLY","identity":rc["identity"],"transaction_key":rc["transaction_key"],"base_generation":notification["base_generation"],"base_token":notification["base_token"],"reward_receipt":rc,"notification":notification.duplicate(true),"notification_sha256":d.call("hash_d",notification),"candidate_sha256":d.call("hash_d",s["state"]),"changes":s["changes"],"reward_event_intents":reward_events,"sync_event_intents":s["sync_event_intents"],"cross_stream_order_certified":false,"leader_instance":leader,"leader_postbattle_path":post,"leader_postbattle_fixture_bound":true,"trusted_identity":false,"published":false,"commit_allowed":false,"complete_settlement":false}
    combined["receipt_sha256"]=d.call("hash_d",combined)
    return {"ok":true,"state":s["state"],"receipt":combined,"published":false,"settlement_authorized":false,"commit_allowed":false,"complete_settlement":false,"event_intents":[]}
func verify_k3(name: String,packet: Dictionary,raw: String,notification: Dictionary,receipt: Dictionary) -> bool:
    var r: Dictionary=candidate_k3(name,packet,raw,notification)
    return r.get("ok",false) and same(r["receipt"],receipt)
func unchanged_k3() -> bool:
    return scope_k3() and _bridge!=null and _bridge.call("unchanged_k2")
