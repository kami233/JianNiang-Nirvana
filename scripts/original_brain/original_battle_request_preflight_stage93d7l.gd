extends RefCounted
# Explicit private preflight. No send, battle ID issuance, debit, generation or page entry.
const K1=preload("res://scripts/original_brain/original_battle_report_admission_stage93d7k1.gd")
const CONFIG_SHA="8d4abeed1ebba2fbe1d876095f510ab4bac43fe4fe509ef64a26a599892e278c"
var _bridge: RefCounted
var _config: Dictionary={}
var _head: Dictionary={}
func deny_l(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"source_ready":false,"admitted":false,"trusted_identity":false,"published":false,"settlement_authorized":false,"real_transport":false,"event_intents":[]}
func scope_l() -> bool:
    return OS.get_environment("JN_O13_T8L_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8F_WRITE")=="0" and OS.get_environment("JN_O9D_CUTPOINT").is_empty()
func open_l() -> Dictionary:
    _head={};_config={};_bridge=null
    if not scope_l():return deny_l("READ_SCOPE")
    var path: String=OS.get_environment("JN_O13_T8L_CONFIG")
    if not FileAccess.file_exists(path) or FileAccess.get_sha256(path).to_lower()!=CONFIG_SHA:return deny_l("CONFIG_HASH")
    var data: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
    if not data is Dictionary:return deny_l("CONFIG")
    var b: RefCounted=K1.new()
    var opened: Dictionary=b.call("open_k1")
    if not opened.get("ok",false):return deny_l(str(opened.get("reason","ANCHOR")))
    _bridge=b;_head=b.get("_head_k1");_config=data
    return {"ok":true,"generation":_head["generation"],"token":_head["token"],"admitted":false,"published":false}
func int_l(v: Variant,maximum: int) -> bool:
    return (v is int or v is float) and is_finite(float(v)) and float(v)==floorf(float(v)) and float(v)>=0.0 and float(v)<=float(maximum)
func scene_l(scene: int,idx: int) -> Dictionary:
    return _config.get("normal_scenes",{}).get(str(scene),{}).get(str(idx),{}).duplicate(true)
func source_gate_l(mode: String,row: Dictionary,c: Dictionary) -> String:
    # Pure local source-gate diagnostic; never creates an anchored receipt.
    if mode=="PVC":
        if row.is_empty():return "SCENE_CONFIG"
        if int(row["times"])>0 and int(c["count"])>=int(row["times"]):return "TIMES"
        if int(row["level"])>int(c["level"]):return "LEVEL"
    elif mode=="PVE":
        if int(c["pve"])<=0:return "PVE_POINTS"
        if int(c["money"])<0:return "MONEY"
    elif mode=="PVP":
        if int(c["pvp"])<=0:return "PVP_POINTS"
    else:return "MODE"
    if c["card_full"]:return "CARD_FULL"
    if c["gear_full"]:return "GEAR_FULL"
    if c["empty"]:return "EMPTY_FORM"
    # SCForm.IsEnabled returns true on either prestige branch.
    if mode=="PVC" and int(c["energy"])<int(row["energy"]):return "ENERGY"
    return "SOURCE_READY"
func conditions_l(members: Array,scene: int,idx: int) -> Dictionary:
    var st: Dictionary=_head["state"];var c: Dictionary=st["packet_context"];var count: int=0
    for r in c["m_fight_counter_set"]["m_fight_counters"]:
        if int(r["m_scene_id"])==scene and int(r["m_fight_idx"])==idx:count=int(r["m_fight_times"])
    return {"level":int(c["m_level"]),"energy":int(c["m_energy"]),"money":int(st["resources"]["m_money"]),"pve":int(c["m_camp_war_pve_points"]),"pvp":int(c["m_camp_war_pvp_points"]),"count":count,"card_full":st["cards"].size()>=int(st["capacity"]["m_num_card_slots"]),"gear_full":st["bag"].size()>=int(st["capacity"]["m_num_fabao_slots"]),"empty":members.is_empty()}
func probe_l(mode: String,packet: Dictionary) -> Dictionary:
    if not scope_l() or _bridge==null or _head.is_empty() or not _bridge.call("scope_k1"):return deny_l("READ_SCOPE")
    if not _config["routes"].has(mode):return deny_l("MODE")
    var route: Dictionary=_config["routes"][mode];var fields: Array=route["fields"];var maxes: Array=route["max"]
    if packet.size()!=fields.size():return deny_l("REQUEST_FIELDS")
    var wire: Array=[];var normalized: Dictionary={}
    for i in range(fields.size()):
        var k: String=fields[i]
        if not packet.has(k):return deny_l("REQUEST_FIELDS")
        if not int_l(packet[k],int(maxes[i])):return deny_l("REQUEST_RANGE")
        normalized[k]=int(packet[k]);wire.append({"type":"UCHAR" if int(maxes[i])==255 else "UINT","field":k,"value":int(packet[k])})
    var form: int=int(normalized["m_form_idx"])
    # Explicitly scoped to ordinary formations; expedition/form transformations not certified.
    if form not in [0,1,2]:return deny_l("FORM_SCOPE")
    var row: Dictionary={};var scene: int=-1;var idx: int=-1
    if mode=="PVC":
        scene=int(normalized["m_scene_id"]);idx=int(normalized["m_fight_idx"]);row=scene_l(scene,idx)
        if row.is_empty():return deny_l("SCENE_CONFIG")
    if mode=="PVP" and int(normalized["m_target_player_id"])==0:return deny_l("TARGET_ID")
    var members: Array=_bridge.call("members_k1",form)
    var st: Dictionary=_head["state"];var full: Array=[]
    for m in members:
        for card in st["cards"]:
            if int(card["m_card_inst_id"])==int(m["instance_id"]):full.append(card.duplicate(true));break
    if full.size()!=members.size():return deny_l("INSTANCE_COVERAGE")
    var c: Dictionary=conditions_l(members,scene,idx);var result: String=source_gate_l(mode,row,c)
    return {"ok":true,"scope":"T8L_PRIVATE_READONLY_REQUEST_PREFLIGHT","mode":mode,"generation":int(_head["generation"]),"token":_head["token"],"packet":normalized,"wire":wire,"request_code":int(route["request_code"]),"response_code":int(route["response_code"]),"dest":int(route["dest"]),"members":members,"card_records":full,"scene":row,"conditions":c,"source_ready":result=="SOURCE_READY","reason":result,"held":["SCENE_UI_UNLOCK_AND_PROGRESSION" if mode=="PVC" else "CAMP_TARGET_OWNERSHIP","ENEMY_LINEUP","ATTRIBUTE_INPUT","TRUSTED_BATTLE_ID"],"admitted":false,"trusted_identity":false,"published":false,"settlement_authorized":false,"real_transport":false,"event_intents":[]}
func unchanged_l() -> bool:
    return scope_l() and _bridge!=null and _bridge.call("unchanged_k1")
