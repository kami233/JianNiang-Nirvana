extends RefCounted
# Source UI calculation only. A9R/A9S contracts are protected by the installer.
const UI_CONTRACT="res://legacy_ui/original_brain/A11K_DEVELOP_UI_CONTRACT.json"
const ATTR_CONTRACT="res://legacy_ui/original_brain/A9R_ENCHANT_ATTRIBUTE_SOURCE_CONTRACT.json"
const TX_CONTRACT="res://legacy_ui/original_brain/A9S_ENCHANT_TRANSACTION_SOURCE_CONTRACT.json"
var ui: Dictionary={}
var attr: Dictionary={}
var tx: Dictionary={}
func _read(path: String) -> Dictionary:
    var d: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
    return d if d is Dictionary else {}
func load_source() -> bool:
    ui=_read(UI_CONTRACT); attr=_read(ATTR_CONTRACT); tx=_read(TX_CONTRACT)
    return ui.get("stage")=="A11K" and attr.get("stage")=="A9R" and tx.get("stage")=="A9S" and attr.get("props",{}).size()==275 and attr.get("levels",{}).size()==6 and tx.get("materials",{}).size()==4
func weight(fb: Dictionary,loc: Dictionary,filter: Variant) -> float:
    var w: float=float({"orange":200,"purple":150,"blue":100,"green":50,"white":5}.get(fb.get("color"),0))
    w+=500.0 if loc.get("where")=="EQUIPPED" else 180.0
    if filter is String and fb.get("element_type")==filter: w+=10000.0
    return w+float(fb["m_level"])*0.01+float(fb["m_fabao_id"])*0.000001
func _uint(v: Variant) -> bool:
    return (typeof(v)==TYPE_INT or typeof(v)==TYPE_FLOAT) and float(v)>=0 and float(v)==floor(float(v)) and float(v)<=1000000000000.0
func required_exp(level: int) -> int:
    if level<0: return -1
    return int(tx.get("exp_require",{}).get(str(level+1),100000000000))
func preview_exp(level: int, exp: int, gain: int) -> Dictionary:
    if tx.is_empty() or level<0 or level>6 or exp<0 or gain<0 or exp>=required_exp(level): return {}
    # Literal Levels.GetFabaoEnchantLevelAfterGetExp loop: stops at 100,
    # while UI BeginEnchant separately blocks actual requests at level 6.
    var left: int=gain
    while level<100 and left>=required_exp(level)-exp:
        left-=required_exp(level)-exp
        exp=0; level+=1
        if left==0: break
    return {"level":level,"exp":exp+left,"required":required_exp(level),"max_visible":level==6}
func property(pid: int,level: int) -> Dictionary:
    if level<0 or level>6: return {}
    if pid==0: return {"text":"0","kind":"","value":0,"percent":false,"color":"while"}
    var p: Dictionary=attr.get("props",{}).get(str(pid),{})
    if p.is_empty(): return {}
    var val: float=float(p["val"])
    var percent: bool=val<1.0
    var col: String="gray" if level==0 else str(p["color"])
    if level>0: val*=float(attr["levels"][str(level)]["factor"])
    if percent: val=(val*10000.0)/100.0
    var kind: String=str(p["type"])
    var caption: String=str(ui.get("source_buff_text",{}).get(kind,""))
    if caption.is_empty(): return {}
    return {"text":caption+str(val)+("%" if percent else ""),"kind":kind,"value":val,"percent":percent,"color":col}
func auto_select(level: int,exp: int,owned: Dictionary) -> Dictionary:
    if level<0 or level>=6 or exp<0 or exp>=required_exp(level): return {}
    var need: int=required_exp(level)-exp
    var selected: Dictionary={}
    # Auto loop in source still includes hidden 7014; do not remove it.
    for key in ["7011","7012","7013","7014"]:
        var count: Variant=owned.get(key,0)
        if not _uint(count): return {}
        var take: int=0
        if need>0:
            var unit: int=int(tx["materials"][key])
            take=mini(int(count),int(ceil(float(need)/float(unit))))
            need-=take*unit
        selected[key]=take
    return selected
func _fail(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"gameplay_authorized":false,"master_blocked":14}
func project(fb: Dictionary,selected: Dictionary,owned: Dictionary,money: int,gold: int,locked: Array) -> Dictionary:
    if ui.is_empty() and not load_source(): return _fail("SOURCE_CONTRACT_INVALID")
    if fb.get("element_type","") in ["xb","yb","tb"]: return _fail("ASSISTANT_EXCLUDED")
    for key in ["m_fabao_inst_id","m_enchant_level","m_enchant_exp","m_enchant_prop_id1","m_enchant_prop_id2","m_enchant_prop_id3"]:
        if not _uint(fb.get(key)): return _fail("INSTANCE_FIELD_UNQUALIFIED:"+key)
    if int(fb["m_fabao_inst_id"])<=0: return _fail("INSTANCE_INVALID")
    var level: int=int(fb["m_enchant_level"])
    var exp: int=int(fb["m_enchant_exp"])
    if level>6 or exp>=required_exp(level): return _fail("INSTANCE_EXP_INVALID")
    if locked.size()>2 or (level==0 and not locked.is_empty()): return _fail("LOCK_INVALID")
    var lock_seen: Array=[]
    for idx in locked:
        if not _uint(idx) or int(idx)>2 or lock_seen.has(int(idx)): return _fail("LOCK_INVALID")
        lock_seen.append(int(idx))
    var gain: int=0
    for key in selected:
        if not tx["materials"].has(key) or not _uint(selected[key]) or not owned.has(key) or not _uint(owned[key]) or int(selected[key])>int(owned[key]): return _fail("MATERIAL_SELECTION_INVALID")
        gain+=int(selected[key])*int(tx["materials"][key])
    var next: Dictionary=preview_exp(level,exp,gain)
    if next.is_empty(): return _fail("PREVIEW_INVALID")
    var props: Array=[]
    var orange_warning: bool=false
    for idx in range(3):
        var pid: int=int(fb["m_enchant_prop_id"+str(idx+1)])
        var p: Dictionary=property(pid,level)
        if p.is_empty(): return _fail("UNKNOWN_PROP")
        props.append(p)
        if attr["props"].get(str(pid),{}).get("color","")=="orange" and not lock_seen.has(idx): orange_warning=true
    var cost: int=int(tx["reset_gold"][locked.size()])
    return {"ok":true,"instance_id":int(fb["m_fabao_inst_id"]),"level":level,"exp":exp,"preview":next,"props":props,"resource_cost":gain,"adjust_gold_cost":cost,"money_enough":null if money<0 else money>=gain,"gold_enough":null if gold<0 else gold>=cost,"reset_enabled_by_level":level>0,"orange_confirmation":orange_warning,"visible_materials":[7011,7012,7013],"hidden_auto_material":7014,"gameplay_authorized":false,"master_blocked":14}
