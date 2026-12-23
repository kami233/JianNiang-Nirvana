extends SceneTree
const T6AReportParser = preload("res://scripts/original_brain/original_fight_report_parser_stage93d6t6a.gd")
var checks: int = 0
func _initialize() -> void:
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
        push_error("93D6T6A_CHECK_FAIL "+tag)
        quit(2)
        return false
    checks += 1
    print("93D6T6A_CHECK_PASS "+tag)
    return true
func _run() -> void:
    var cases: Variant = JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T6A_CASES")))
    if not ck(cases is Array and cases.size()==46,"CASESET"): return
    for c in cases:
        var got: Dictionary = T6AReportParser.parse_report(str(c.raw))
        if not same(got,c.expected):
            print("93D6T6A_DIFF "+str(c.tag)+" GOT="+JSON.stringify(got)+" EXPECTED="+JSON.stringify(c.expected))
        if not ck(same(got,c.expected),str(c.tag)): return
    if not ck(T6AReportParser.decode_num("Z")==61 and T6AReportParser.decode_num("10")==62 and T6AReportParser.decode_num("-10")==-62,"BASE62"): return
    if not ck(T6AReportParser.decode_num("71",10)==71 and T6AReportParser.decode_num("71")==435,"RADIX_SPLIT"): return
    if not ck(T6AReportParser.decode_num("ZZZZZZZZZZZZ")==null and T6AReportParser.decode_num("-")==null,"NUMBER_FENCE"): return
    for raw in ["", "x", "1,0,1.0#0#0|2#0#3@z,1.2.3", "1,0,1.0#0#0|a#0#0.2.3", "1,0,1.0#0#0.2.3.4#0,a", "1,0,1.0#0#0.2.3!", "1,0,1.0#0#0.z.3"]:
        if not ck(T6AReportParser.parse_report(raw).is_empty(),"MALFORMED_"+str(checks)): return
    var hp_cases: Variant = JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T6AH_HP_CASES")))
    if not hp_cases is Array or hp_cases.size() != 4:
        push_error("93D6T6A_CHECK_FAIL HP_CASESET")
        quit(2)
        return
    for c in hp_cases:
        var got: Dictionary = T6AReportParser.parse_report(str(c.raw))
        if not same(got,c.expected):
            print("93D6T6A_DIFF "+str(c.tag)+" GOT="+JSON.stringify(got)+" EXPECTED="+JSON.stringify(c.expected))
        if not ck(same(got,c.expected),str(c.tag)): return
    print("93D6T6AH_HP_CASES cases="+str(hp_cases.size()))
    print("93D6T6A_PASS checks="+str(checks)+" cases="+str(cases.size()))
    quit(0)
