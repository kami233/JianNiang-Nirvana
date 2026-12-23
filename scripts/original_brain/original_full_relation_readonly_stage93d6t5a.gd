extends RefCounted
# Full catalog projection only; no owner or write path. Source: SCCard.GetRoleIstRelationList.
const Catalog=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const SORT={"hp_max+":0,"att+":1,"def+":2,"hurt+":4,"hurt-":13}
var catalog: RefCounted=Catalog.new()
func numeric_rows(data: Variant) -> Array:
    if not data is Dictionary: return []
    var rows: Array=[]
    for i in range(1,data.size()+1):
        var row: Variant=data.get("$n:"+str(i))
        if not row is Dictionary: return []
        rows.append(row.duplicate(true))
    return rows
func raw(card_id: int) -> Dictionary:
    var cfg: Dictionary=catalog.call("config","CardDesc",card_id)
    if cfg.is_empty(): return {}
    var relations: Array=numeric_rows(cfg.get("relationList"))
    var equipment: Array=numeric_rows(cfg.get("spFabaoList"))
    if relations.size()!=cfg["relationList"].size() or equipment.size()!=cfg["spFabaoList"].size(): return {}
    return {"relations":relations,"equipment":equipment}
func family(card_id: int) -> int:
    return card_id-card_id%1000+card_id%10
func groups(raw_rows: Array) -> Dictionary:
    var out: Dictionary={}
    for row in raw_rows:
        var key: String=str(int(row["group"]))
        if not out.has(key):
            out[key]={"name":row["c_name"],"kind":row["type"],"val":row["val"],"ids":[int(row["card_id"])]}
        elif out[key]["name"]!=row["c_name"]:
            out[key]["ids"].append(int(row["card_id"]))
    return out
func evaluate(grouped: Dictionary,owner: int,forms: Dictionary,form_id: int) -> Dictionary:
    if form_id<0 or form_id>15: return {}
    var pair: int=form_id+8 if form_id<8 else form_id-8
    var members: Array=forms.get(str(form_id),[])+forms.get(str(pair),[])
    var first: bool=false
    var families: Dictionary={}
    for row in members:
        if int(row["inst_id"])==owner: first=true
        families[family(int(row["card_id"]))]=true
    var result: Dictionary={};var sums: Dictionary={"hp_max+":0.0,"att+":0.0,"def+":0.0}
    for key in grouped:
        var row: Dictionary=grouped[key];var second: bool=false
        for cid in row["ids"]:
            if families.has(family(int(cid))): second=true;break
        var enabled: int=1 if first and second else 0
        var kind: String=str(row["kind"])
        if not SORT.has(kind): return {}
        result[key]={"name":row["name"],"kind":kind,"val":row["val"],"first":first,"second":second,"enable":enabled,"sort":5000-int(SORT[kind])+10000*enabled}
        if enabled==1 and sums.has(kind): sums[kind]+=float(row["val"])
    return {"groups":result,"sums":sums}
# Intentionally keep raw equipment records and link strings, no invented power/activation rule.
