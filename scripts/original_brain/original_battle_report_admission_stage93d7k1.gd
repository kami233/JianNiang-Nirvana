extends RefCounted
# Explicit fixture admission only. No trusted identity issuance, commit, event or page entry.
const DecoderK1=preload("res://scripts/original_brain/original_fight_report_parser_stage93d6t6a.gd")
const StoreK1=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
const PageK1=preload("res://scripts/original_brain/original_fight_result_stage93d6t7d3.gd")
const IdentityK1=preload("res://scripts/original_brain/original_battle_identity_preflight_stage93d7e.gd")
const CatalogK1=preload("res://scripts/original_brain/original_battle_reward_catalog_stage93d7i.gd")
const INPUT_SHA="dcac71e93595ac3bd10d6bcd5d13377989ffcdf0295c8e5b4e09490141c7b00e"
var _head_k1: Dictionary={}
var _fixture_k1: Dictionary={}
var _store_k1: RefCounted
func deny_k1(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"trusted_identity":false,"settlement_authorized":false,"published":false,"live_page_binding_allowed":false,"event_intents":[]}
func scope_k1() -> bool:
    return OS.get_environment("JN_O13_T8K1_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8I_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8F_WRITE")=="0" and OS.get_environment("JN_O9D_CUTPOINT").is_empty()
func open_k1() -> Dictionary:
    if not scope_k1(): return deny_k1("READ_SCOPE")
    var path: String=OS.get_environment("JN_O13_T8K1_INPUT")
    if FileAccess.get_sha256(path).to_lower()!=INPUT_SHA: return deny_k1("FIXTURE_HASH")
    var f: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
    if not f is Dictionary or f.get("scope")!="T8K1_EXPLICIT_PRIVATE_FIXTURE_ONLY": return deny_k1("FIXTURE")
    var store: RefCounted=StoreK1.new()
    if not store.call("attach",OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")) or not store.call("t8f_scope") or store.call("_owns"): return deny_k1("PRIVATE_STORE")
    var h: Dictionary=store.call("load_latest")
    if not h.get("ok",false) or h.get("published",true) or h.get("real_player_bound",true) or h.get("master_blocked")!=14 or h.get("orphans",-1)!=0: return deny_k1("PRIVATE_HEAD")
    if h.get("generation")!=287 or h.get("token")!=f["token_287"]: return deny_k1("ANCHOR_V287")
    if h["transactions"].has(f["historical_key"]): return deny_k1("HISTORIC_KEY")
    _store_k1=store;_head_k1=h;_fixture_k1=f
    return {"ok":true,"generation":287,"token":h["token"],"published":false,"settlement_authorized":false}
func integer_k1(v: Variant) -> bool:
    return (v is int or v is float) and is_finite(float(v)) and float(v)==floorf(float(v)) and absf(float(v))<=9007199254740991.0
func members_k1(formidx: int) -> Array:
    if _head_k1.is_empty():return []
    var s: Dictionary=_head_k1["state"];var cards: Dictionary={};var result: Array=[];var used: Dictionary={};var ids: Dictionary={}
    for c in s["cards"]:cards[int(c["m_card_inst_id"])]=c
    for f in s["forms"]:
        if int(f["m_form_idx"])!=formidx:continue
        for sl in f["m_slots"]:
            var pos: int=int(sl["m_pos"]);var iid: int=int(sl["m_card_inst_id"])
            if pos<0 or pos>=6 or used.has(pos) or ids.has(iid) or not cards.has(iid):return []
            used[pos]=true;ids[iid]=true
            var c: Dictionary=cards[iid]
            result.append({"pos":pos,"instance_id":iid,"card_id":int(c["m_card_id"]),"hp":int(c["m_NowHp"]),"max_hp":int(c["m_NowMaxHp"]),"damaged_state":int(c["m_NowDamagedState"])})
    result.sort_custom(func(a: Dictionary,b: Dictionary)->bool:return int(a["pos"])<int(b["pos"]))
    return result
func match_report_k1(report: Dictionary,members: Array) -> Dictionary:
    # Narrow explicit fixtures: direct player positions, exact initial HP snapshot.
    # General battle buffs / changing maxHP / formation transformations are NOT certified.
    if members.is_empty() or not report.get("m_fighters") is Array: return deny_k1("FORMATION")
    var by_pos: Dictionary={};var found: Dictionary={};var all_pos: Dictionary={};var hp: Dictionary={};var rows: Array=[]
    for m in members:by_pos[int(m["pos"])]=m
    for f in report["m_fighters"]:
        if not f is Dictionary or not integer_k1(f.get("m_pos")):return deny_k1("FIGHTER")
        var p: int=int(f["m_pos"])
        if p<0 or p>11 or all_pos.has(p):return deny_k1("FIGHTER_POSITION")
        all_pos[p]=true
        if p>=6:continue
        if not by_pos.has(p):return deny_k1("FORMATION_POSITION")
        var m: Dictionary=by_pos[p]
        if f.get("m_card_id")!=m["card_id"]:return deny_k1("CARD_CONFIG")
        if f.get("m_hp")!=m["hp"] or f.get("m_hp_max")!=m["max_hp"] or int(m["max_hp"])<=0:return deny_k1("INITIAL_HP")
        found[p]=f
    if found.size()!=by_pos.size():return deny_k1("FORMATION_COVERAGE")
    if not report.has("m_fighters_hp") or not report["m_fighters_hp"] is Array:return deny_k1("FINAL_HP_ABSENT")
    for h in report["m_fighters_hp"]:
        if not h is Dictionary or not integer_k1(h.get("fPos")) or not integer_k1(h.get("fHP")):return deny_k1("FINAL_HP_FORMAT")
        var p: int=int(h["fPos"]);var v: int=int(h["fHP"])
        if not found.has(p) or hp.has(p):return deny_k1("FINAL_HP_POSITION")
        if v<0 or v>int(found[p]["m_hp_max"]):return deny_k1("FINAL_HP_RANGE")
        hp[p]=v
    if hp.size()!=by_pos.size():return deny_k1("FINAL_HP_COVERAGE")
    # Preserve SCFight's fighter traversal order, not compacted form order.
    for f in report["m_fighters"]:
        var p: int=int(f["m_pos"])
        if p>=6:continue
        var m: Dictionary=by_pos[p]
        rows.append({"pos":p,"instance_id":m["instance_id"],"card_id":m["card_id"],"m_hp_max":f["m_hp_max"],"m_resultHP":hp[p],"percentage":float(hp[p])*100.0/float(f["m_hp_max"])})
    return {"ok":true,"rows":rows}
func probe_k1(name: String,request: Dictionary,raw: String) -> Dictionary:
    if not scope_k1() or _head_k1.is_empty():return deny_k1("READ_SCOPE")
    if not _fixture_k1["cases"].has(name):return deny_k1("TEST_IDENTITY")
    var f: Dictionary=_fixture_k1["cases"][name]
    if not _store_k1.call("_same",request,f["packet"]):return deny_k1("REQUEST_BINDING")
    if raw!=f["raw"] or raw.sha256_text()!=f["raw_sha256"]:return deny_k1("RAW_BINDING")
    var decoded: Dictionary=DecoderK1.parse_report(raw)
    if decoded.is_empty() or not _store_k1.call("_same",decoded,f["decoded"]):return deny_k1("DECODER")
    var mode: String=f["mode"];var report: Dictionary=decoded["report"];var typ: int=int(report["m_result"]["m_type"])
    if not ((mode=="PVC" and typ in [1,2]) or (mode=="PVE" and typ in [7,8]) or (mode=="PVP" and typ in [5,6])):return deny_k1("RESULT_MODE")
    var members: Array=members_k1(int(request["m_form_idx"]))
    if not _store_k1.call("_same",members,f["members"]):return deny_k1("FORMATION_SNAPSHOT")
    var binding: Dictionary=match_report_k1(report,members)
    if not binding.get("ok",false):return binding
    var catalog: RefCounted=CatalogK1.new()
    if not catalog.call("load_catalog_i"):return deny_k1("CATALOG")
    var leader: Dictionary=members[0];var c: Dictionary=catalog.call("lookup_i",leader["card_id"])
    if c.is_empty():return deny_k1("LEADER_CONFIG")
    # UIResult takes the post-settlement damage state. This is explicitly the PRE-battle reference.
    var state: int=int(leader["damaged_state"]);var suffix: int=state-1 if state in [1,2,3] else 0
    var path: String="Res/Cards/Alats/"+str(c["icon"]).get_file().get_basename()+"_"+str(suffix)+".png"
    var page: Control=PageK1.new();var projected: Dictionary=page.call("project_result_d3",report,mode)
    var boxes: Array=projected.get("m_drop_items",{}).get("m_boxes",[]);var box: Dictionary={}
    if not boxes.is_empty():
        if not page.call("bind_reward_catalog_t8i"):
            page.free();return deny_k1("BOX_CATALOG")
        box=page.call("project_box_d3c1",boxes)
    page.free()
    if projected.is_empty() or (not boxes.is_empty() and not box.get("ok",false)):return deny_k1("RESULT_PROJECTION")
    var identity: RefCounted=IdentityK1.new();var key: String=identity.call("key_e",int(_head_k1["state"]["packet_context"]["m_MyId"]),str(f["identity"]))
    if key.is_empty() or _head_k1["transactions"].has(key):return deny_k1("TEST_IDENTITY_CONFLICT")
    return {"ok":true,"scope":"T8K1_UNTRUSTED_FIXTURE_PROJECTION_ONLY","identity":f["identity"],"transaction_key":key,"generation":287,"token":_head_k1["token"],"request_code":f["request_code"],"response_code":f["response_code"],"dest":f["dest"],"packet":request.duplicate(true),"raw_sha256":raw.sha256_text(),"formation_orientation":decoded["player_form"],"members":members,"leader_instance":leader["instance_id"],"leader_prebattle_path":path,"leader_postbattle_bound":false,"hp_rows":binding["rows"],"result":projected,"box":box,"trusted_identity":false,"settlement_authorized":false,"published":false,"live_page_binding_allowed":false,"event_intents":[]}
func unchanged_k1() -> bool:
    return scope_k1() and _store_k1!=null and not _store_k1.call("_owns") and _store_k1.call("_same",_store_k1.call("load_latest"),_head_k1)
