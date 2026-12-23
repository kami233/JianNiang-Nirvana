extends RefCounted
# Original SCCard.GetCapByInstId and SCFabao.GetCapByInstId, explicitly main form 0 only.
# T4 verifies live index ownership, account generation/token and three-dimensional attributes.
const InputReader=preload("res://scripts/original_brain/original_battle_input_readonly_stage93d6t4.gd")
const Fill=preload("res://scripts/original_brain/original_full_catalog_fill_stage56.gd")
const Catalog=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const PROP_TYPES={1:"shield",2:"hurt-",3:"fabao_hurt-",4:"defense",5:"guard",6:"defadd",22:"hurt+",23:"fabao_hurt+",24:"break",25:"stun",26:"silence",27:"atkadd",28:"critical_hurt+",29:"fabao_critical_hurt+",31:"fixed_hurt-",32:"fixed_fabao_hurt-",33:"fixed_fabao_power+"}
const KEYS=[1,2,3,4,5,6,7,11,21,22,23,24,25,26,27,28,29,31,32,33]
func read(account: RefCounted,gen: int,token: String,iid: int) -> Dictionary:
    if OS.get_environment("JN_O13_STAGE93D6T5_EXPLICIT_TEST")!="1": return {}
    var input: Dictionary=InputReader.read(account,gen,token,0)
    if input.is_empty(): return {}
    var row: Dictionary={}
    for entry in input["main_slots"]:
        if entry is Dictionary and int(entry["instance_id"])==iid: row=entry
    if row.is_empty(): return {}
    return calculate(row,gen,token,iid,0)

# The original numeric formula is shared with the native page. No authorization implied by this pure helper.
func calculate(row: Dictionary,gen: int,token: String,iid: int,form_id: int) -> Dictionary:
    if not row.get("attributes",{}).get("ok",false) or not row.get("packet",{}).get("m_slots",null) is Array: return {}
    var contract: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A9R_ENCHANT_ATTRIBUTE_SOURCE_CONTRACT.json"))
    if not contract is Dictionary or contract.get("props",{}).size()!=275 or contract.get("levels",{}).size()!=6: return {}
    var totals: Dictionary={}
    for key in KEYS: totals[key]=0.0
    var filler: RefCounted=Fill.new()
    var catalog: RefCounted=Catalog.new()
    var gear_rows: Array=[]
    for slot in row["packet"]["m_slots"]:
        var gear: Dictionary=slot["m_fabao"].duplicate(true)
        if catalog.call("config","Fabaos",int(gear["m_fabao_id"])).is_empty(): return {}
        filler.call("fill_fabao",gear)
        var lv: int=int(gear["m_enchant_level"])
        if lv<0 or (lv!=0 and not contract["levels"].has(str(lv))): return {}
        var factor: float=0.0 if lv==0 else float(contract["levels"][str(lv)]["factor"])
        var values: Dictionary={}
        for key in KEYS: values[key]=0.0
        for key in PROP_TYPES:
            for i in range(1,4):
                var pid: int=int(gear.get("m_enchant_prop_id"+str(i),0))
                if pid==0: continue
                var prop: Dictionary=contract["props"].get(str(pid),{})
                if prop.is_empty(): return {}
                if prop["type"]==PROP_TYPES[key]:
                    values[key]=float(prop["val"])*factor
                    break # source chooses first matching property, NOT sum or display percentages
        values[11]=float(gear["power"])
        if gear["element_type"]=="hd": values[7]=float(gear["rate"])
        elif gear["element_type"] in ["jp","fj","yl","dd","gr"]: values[21]=float(gear["rate"])
        for key in KEYS: totals[key]+=values[key]
        gear_rows.append({"instance_id":int(gear["m_fabao_inst_id"]),"values":values})
    var attr: Dictionary=row["attributes"]
    var left: float=float(attr["hp"])+float(attr["def"])+totals[31]+totals[32]
    for key in range(1,8): left*=1.0+totals[key]
    var right: float=float(attr["att"])+totals[11]+totals[33]
    for key in range(21,30): right*=1.0+totals[key]
    var cap: float=pow(left*right,1.0/2.5)
    if not is_finite(cap) or cap<0.0: return {}
    return {"ok":true,"generation":gen,"token":token,"instance_id":iid,"form_id":form_id,"cap":int(floor(cap)),"attributes":attr.duplicate(true),"gear":gear_rows,"totals":totals,"read_only":true,"combat_authorized":false}
