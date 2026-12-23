extends RefCounted
# Read-only bridge to established T4/T5/T5C2 readers. Never a damage formula or admission grant.
const Mod=preload("res://scripts/original_brain/original_battle_modifiers_readonly_stage93d6t5c2.gd")
const Decoder=preload("res://scripts/original_brain/original_fight_report_parser_stage93d6t6a.gd")
const INPUT_SHA="ae7c7ceea6ea6dcfbcecb50bae2f04480d9f99bc8f4de5a3a9c965e6a4c3c844"
const CENSUS_SHA="8740cdbb9aa18e63630d55314c8b1d1b603a5788213f9f3792f01f9119190d3f"
const ARCHIVE_SHA="b49a42be0da76f0050484f7489c43724241d769ad58ada66444206f721d3ae73"
var _fixture: Dictionary={}
var _census: Dictionary={}
var _archived: Dictionary={}
func scope_l1() -> bool:
    return OS.get_environment("JN_O13_T8L1_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_STAGE93D6T5C2_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T5B4C_WRITE")=="0" and OS.get_environment("JN_O13_T8F_WRITE")=="0" and OS.get_environment("JN_O9D_CUTPOINT").is_empty()
func deny_l1(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"admitted":false,"combat_authorized":false,"published":false,"settlement_authorized":false,"real_transport":false,"event_intents":[]}
func pinned_l1(key: String,digest: String) -> Dictionary:
    var path: String=OS.get_environment(key)
    if not FileAccess.file_exists(path) or FileAccess.get_sha256(path).to_lower()!=digest:return {}
    var data: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
    return data if data is Dictionary else {}
func open_l1() -> Dictionary:
    _fixture={};_census={};_archived={}
    if not scope_l1():return deny_l1("READ_SCOPE")
    var f: Dictionary=pinned_l1("JN_O13_T8L1_INPUT",INPUT_SHA)
    var c: Dictionary=pinned_l1("JN_O13_T8L1_CENSUS",CENSUS_SHA)
    var a: Dictionary=pinned_l1("JN_O13_T8L1_ARCHIVE",ARCHIVE_SHA)
    if f.get("scope")!="T8L1_PRIVATE_READONLY" or c.get("scene_count")!=62 or c.get("fight_count")!=764 or a.is_empty():return deny_l1("FIXTURE_HASH")
    _fixture=f;_census=c;_archived=a
    return {"ok":true,"scene_count":62,"fight_count":764,"admitted":false}
func ids_l1(rows: Array) -> Array:
    var out: Array=[]
    for row in rows:out.append(row["instance_id"] if row is Dictionary else null)
    return out
func read_l1(account: RefCounted,generation: int,token: String,form: int) -> Dictionary:
    if not scope_l1() or _fixture.is_empty() or account==null:return deny_l1("READ_SCOPE")
    if form!=0:return deny_l1("FORM_SCOPE")
    if generation!=int(_fixture["generation"]) or token!=_fixture["token"]:return deny_l1("ANCHOR")
    var h: Dictionary=account.call("account_view")
    if int(h.get("generation",0))!=generation or h.get("token","")!=token or h.get("real_player_bound",true):return deny_l1("ACCOUNT_HEAD")
    var store: RefCounted=account.get("_store") as RefCounted
    if store==null or not store.call("b4c_anchor_ok") or store.call("b4c_write_scope"):return deny_l1("STORE_SCOPE")
    var mod: RefCounted=Mod.new()
    var input: Dictionary=mod.call("read",account,generation,token)
    if not input.get("ok",false):return deny_l1("EXISTING_READER")
    if not store.call("_same",ids_l1(input["main_slots"]),_fixture["main_ids"]) or not store.call("_same",ids_l1(input["support_slots"]),_fixture["support_ids"]):return deny_l1("FORMATION")
    for key in ["main_slots","support_slots"]:
        for row in input[key]:
            if not row is Dictionary:continue
            var iid: String=str(int(row["instance_id"]))
            if not _fixture["card_records"].has(iid) or not store.call("_same",row["packet"],_fixture["card_records"][iid]):return deny_l1("PACKET")
            if not store.call("_same",row["attributes"],account.call("ui_attributes",int(row["instance_id"]))):return deny_l1("ATTRIBUTE_OWNER")
    var reserve: Array=[]
    for card in h["state"]["cards"]:
        if int(card["m_card_inst_id"])!=901:continue
        for slot in card["m_slots"]:
            var g: Dictionary=mod.call("gear_source",slot["m_fabao"])
            if g.is_empty():return deny_l1("GEAR_SOURCE")
            reserve.append(g)
    if reserve.size()!=3 or not store.call("_same",h,account.call("account_view")):return deny_l1("READBACK")
    # Attributes and scoring terms are kept distinct; reserve gear is not a fighter.
    return {"ok":true,"generation":generation,"token":token,"source_scope":"V286_EXISTING_ACCOUNT_READER","main_slots":input["main_slots"],"support_slots":input["support_slots"],"reserve_gear":reserve,"player_level":input["player_level"],"damage_formula_status":input["damage_formula_status"],"effective_power_status":input["effective_power_status"],"admitted":false,"combat_authorized":false,"published":false,"settlement_authorized":false,"real_transport":false,"event_intents":[]}.duplicate(true)
func scene_l1(scene: int,idx: int) -> Dictionary:
    if not scope_l1() or _census.is_empty():return deny_l1("READ_SCOPE")
    var row: Dictionary=_census["rows"].get(str(scene),{}).get(str(idx),{})
    if row.is_empty():return deny_l1("SCENE_CONFIG")
    return {"ok":true,"metadata":row.duplicate(true),"enemy_lineup_available":false,"report_owner":9002020,"enemy_fighters":[],"admitted":false,"held":_census["held"].duplicate(true)}
func archived_l1() -> Dictionary:
    if not scope_l1() or _archived.is_empty():return deny_l1("READ_SCOPE")
    var d: Dictionary=Decoder.parse_report(str(_archived["raw"]))
    if d.is_empty():return deny_l1("DECODER")
    var enemy: Array=[]
    for f in d["report"]["m_fighters"]:
        if int(f["m_pos"])>=6:enemy.append(f.duplicate(true))
    # Archived opponent sample cannot be assigned to any scene or current battle.
    return {"ok":true,"enemy_fighters":enemy,"scene_bound":false,"request_bound":false,"trusted_identity":false,"admitted":false,"raw_sha256":str(_archived["raw"]).sha256_text()}
