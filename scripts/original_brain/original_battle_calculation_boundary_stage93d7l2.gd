extends RefCounted
# Original client state arithmetic and explicitly separate local experimental attack policy.
# Not a server formula, report issuer, or settlement authority.
const POLICY="LOCAL_BASIC_ATTACK_TRIAL_V1"
const ATTR_SHA="767d14afd14dec02efb51a9f3b00735d85bf18e6c663d1aca26506bd819836a2"
const SOURCE_SHA="9eac21fc5dcf270b1670c39079485e2c34a4a1d787250c41cfa3c98b7a8923ee"
const LOCAL_SHA="9c8f8c1db42bf8c7faa4641f8ecd359a4510d8c041382fe97930b4337c6e59b2"
func scope_l2() -> bool:
    return OS.get_environment("JN_O13_T8L2_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T5B4C_WRITE")=="0" and OS.get_environment("JN_O13_T8F_WRITE")=="0" and OS.get_environment("JN_O9D_CUTPOINT").is_empty()
func deny_l2(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"combat_authorized":false,"settlement_authorized":false,"published":false}
func pinned_l2(key: String, digest: String) -> Variant:
    if not scope_l2():return null
    var path: String=OS.get_environment(key)
    if not FileAccess.file_exists(path) or FileAccess.get_sha256(path).to_lower()!=digest:return null
    return JSON.parse_string(FileAccess.get_file_as_string(path))
func inputs_l2() -> Dictionary:
    var a: Variant=pinned_l2("JN_O13_T8L2_ATTR",ATTR_SHA)
    var s: Variant=pinned_l2("JN_O13_T8L2_SOURCE",SOURCE_SHA)
    var l: Variant=pinned_l2("JN_O13_T8L2_LOCAL",LOCAL_SHA)
    if not a is Dictionary or not s is Dictionary or not l is Array:return deny_l2("PINNED_INPUT")
    return {"ok":true,"attributes":a["attributes"],"source":s,"local":l}
func whole_l2(v: Variant, lo: int, hi: int) -> bool:
    return (v is int or v is float) and is_finite(float(v)) and float(v)==floor(float(v)) and float(v)>=lo and float(v)<=hi
func hp_l2(row: Dictionary) -> Dictionary:
    if not scope_l2():return deny_l2("READ_SCOPE")
    for k in ["hp","max_hp","original_max"]:
        if not whole_l2(row.get(k),0,4294967295):return deny_l2("HP_INPUT")
    for k in ["delta_hp","delta_max"]:
        if not whole_l2(row.get(k),-4294967295,4294967295):return deny_l2("HP_INPUT")
    var hp: int=int(row["hp"]);var mx: int=int(row["max_hp"]);var orig: int=int(row["original_max"])
    if hp>mx or mx>orig:return deny_l2("HP_ORDER")
    hp=clampi(hp+int(row["delta_hp"]),0,mx)
    mx=clampi(mx+int(row["delta_max"]),0,orig)
    hp=mini(hp,mx)
    return {"ok":true,"hp":hp,"max_hp":mx}
func race_l2(a: Variant,b: Variant) -> Variant:
    if not scope_l2() or not a is String or not b is String:return null
    var cycle: Dictionary={"x":"y","y":"r","r":"x"}
    if cycle.has(a) and cycle[a]==b:return 1
    if cycle.has(b) and cycle[b]==a:return -1
    return null
func attack_l2(row: Dictionary,policy: String) -> Dictionary:
    if not scope_l2():return deny_l2("READ_SCOPE")
    if policy!=POLICY:return deny_l2("POLICY_NOT_APPROVED")
    for k in ["att","def","hp"]:
        if not whole_l2(row.get(k),0,4294967295):return deny_l2("ATTACK_INPUT")
    if not row.get("hit") is bool or not row.get("critical") is bool:return deny_l2("OUTCOME_INPUT")
    if not row["hit"] and row["critical"]:return deny_l2("OUTCOME_CONFLICT")
    var raw: int=0;var hp: int=int(row["hp"])
    if row["hit"] and hp>0 and int(row["att"])>0:
        raw=maxi(1,int(row["att"])-int(row["def"]))*(2 if row["critical"] else 1)
    var applied: int=mini(raw,hp)
    return {"ok":true,"raw_damage":raw,"applied_damage":applied,"hp_after":hp-applied,"policy":POLICY,"original_server_formula":false,"combat_authorized":false,"settlement_authorized":false,"published":false,"modifier_application":"HELD","probability_model":"EXPLICIT_TEST_OUTCOMES_ONLY"}
