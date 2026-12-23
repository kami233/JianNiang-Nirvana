extends SceneTree
const T6BDecoder = preload("res://scripts/original_brain/original_fight_report_parser_stage93d6t6a.gd")
const T6BRuntime = preload("res://scripts/original_brain/original_fight_normalization_stage93d6t6b.gd")
var checks: int = 0
func _initialize() -> void:
    create_timer(60.0,true,false,true).timeout.connect(func(): quit(3))
    call_deferred("_run")
func same(a: Variant,b: Variant) -> bool:
    if a is Dictionary and b is Dictionary:
        if a.size() != b.size(): return false
        for k in a:
            if not b.has(k) or not same(a[k],b[k]): return false
        return true
    if a is Array and b is Array:
        if a.size() != b.size(): return false
        for i in range(a.size()):
            if not same(a[i],b[i]): return false
        return true
    if (a is int or a is float) and (b is int or b is float): return float(a) == float(b)
    return typeof(a) == typeof(b) and a == b
func ck(ok: bool, tag: String) -> bool:
    if not ok:
        push_error("93D6T6B_CHECK_FAIL "+tag)
        quit(2)
        return false
    checks += 1
    print("93D6T6B_CHECK_PASS "+tag)
    return true
func _run() -> void:
    var cases: Variant = JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T6B_CASES")))
    var transitions: Variant = JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T6B_TRANSITIONS")))
    if not ck(cases is Array and cases.size()==63 and transitions is Array and transitions.size()==3,"CASESET"): return
    var reports: Dictionary = {}
    for c in cases:
        var source: Dictionary = c["report"].duplicate(true)
        if c.has("raw"):
            var decoded: Dictionary = T6BDecoder.parse_report(str(c["raw"]))
            if not same(decoded.get("report",{}),source):
                push_error("93D6T6B_CHECK_FAIL DECODER_DRIFT "+str(c["tag"]));quit(2);return
            source = decoded["report"]
        var original: Dictionary = source.duplicate(true)
        var runtime: RefCounted = T6BRuntime.new()
        var ok: bool = runtime.call("prepare",source)
        var got: Dictionary = {"norm":runtime.call("normalized_report"),"init":runtime.call("snapshot")}
        if not ok or not same(got,c["expected"]) or not same(source,original):
            print("93D6T6B_DIFF "+str(c["tag"])+" GOT="+JSON.stringify(got)+" EXPECTED="+JSON.stringify(c["expected"]))
        if not ck(ok and same(got,c["expected"]) and same(source,original),"NORM_"+str(c["tag"])): return
        reports[str(c["tag"])]=source
    for seq in transitions:
        var runtime: RefCounted = T6BRuntime.new()
        var source: Dictionary=reports[str(seq["case"])]
        if not runtime.call("prepare",source):
            push_error("93D6T6B_CHECK_FAIL TRANSITION_PREPARE");quit(2);return
        var fighter: RefCounted = runtime.call("fighter_at",int(seq["pos"])) as RefCounted
        if fighter==null:
            push_error("93D6T6B_CHECK_FAIL FIGHTER_POSITION");quit(2);return
        var other_pos: int = 6 if int(seq["pos"])==0 else 0
        var other: RefCounted = runtime.call("fighter_at",other_pos) as RefCounted
        var other_before: Dictionary=other.call("snapshot")
        var index: int=0
        for op in seq["ops"]:
            var ok: bool=true
            match str(op["kind"]):
                "hp": ok=fighter.call("change_hp",int(op["value"]))
                "max": ok=fighter.call("change_max_hp",int(op["value"]))
                "finish": ok=fighter.call("finish_fabao_action")
                "round": pass
                _: ok=false
            var snap: Dictionary=fighter.call("snapshot")
            var fid: Variant=fighter.call("current_fabao_id")
            var left: Variant=fighter.call("left_round",int(op["round"]))
            if fid!=null: snap["current_fabao"]=fid
            if left!=null: snap["left_round"]=left
            var expected: Variant=seq["expected"][index]
            if not same(snap,expected): print("93D6T6B_DIFF "+str(seq["tag"])+" "+str(index)+" GOT="+JSON.stringify(snap)+" EXPECTED="+JSON.stringify(expected))
            if not ck(ok and same(snap,expected) and same(other.call("snapshot"),other_before),str(seq["tag"])+"_"+str(index+1)): return
            index+=1
    var runtime: RefCounted=T6BRuntime.new()
    var clean: Dictionary=reports["REVERSE_QUEUE"]
    if not ck(runtime.call("prepare",clean) and runtime.call("fighter_at",0)!=null and runtime.call("fighter_at",6)!=null and runtime.call("fighter_at",1)==null,"POSITION_LOOKUP"): return
    var before: Dictionary=runtime.call("snapshot")
    var invalid: Dictionary=clean.duplicate(true);invalid["m_fighters"].append(invalid["m_fighters"][0].duplicate(true))
    if not ck(not runtime.call("prepare",invalid) and same(runtime.call("snapshot"),before),"DUPLICATE_POSITION_FENCE"): return
    invalid=clean.duplicate(true);invalid["m_fighters"][0].erase("m_hp_max")
    if not ck(not runtime.call("prepare",invalid) and same(runtime.call("snapshot"),before),"MISSING_HP_FENCE"): return
    invalid=clean.duplicate(true);invalid["m_fighters"][0]["m_pos"]=12
    if not ck(not runtime.call("prepare",invalid) and same(runtime.call("snapshot"),before),"INVALID_POSITION_FENCE"): return
    var detached: Dictionary=runtime.call("normalized_report");detached["m_fighters"].clear()
    var detached_state: Dictionary=runtime.call("snapshot");detached_state["fighters"][0]["data"]["m_hp"]=999
    if not ck(not runtime.call("normalized_report")["m_fighters"].is_empty() and same(runtime.call("snapshot"),before),"DETACHED_SNAPSHOTS"): return
    var fighter: RefCounted=runtime.call("fighter_at",0) as RefCounted
    if not ck(not fighter.call("change_hp",9007199254740992) and same(runtime.call("snapshot"),before),"NUMERIC_FENCE"): return
    if not ck(runtime.call("prepare",reports["HP_ABSENT"]) and runtime.call("fighter_at",0)!=fighter and runtime.call("fighter_at",0).call("current_fabao_id")==null,"REPREPARE_RESETS_QUEUE"): return
    runtime.call("clear")
    if not ck(runtime.call("fighter_at",0)==null and runtime.call("normalized_report").is_empty() and runtime.call("snapshot")=={"fighters":[],"result_positions":[]},"CLEAR"): return
    print("93D6T6B_PASS checks="+str(checks)+" cases=63 transitions=22")
    quit(0)
