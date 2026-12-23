extends SceneTree
const FightResultProjectionScript=preload("res://scripts/original_brain/original_fight_result_stage93d6t7d3.gd")
const TYPES=["PVC","PVP","PVE","JingJi","Plunder","SociatyFight","Expedition","Limited","Repair","GUIDE_FIGHT_1","GUIDE_FIGHT_2"]
const SCHEMAS={
    1: ["m_type","m_exp","m_level_up","m_money","m_star"],
    2: ["m_type"],
    3: ["m_type","m_reputation"],
    4: ["m_type","m_reputation"],
    5: ["m_type","m_exploit","m_box_type"],
    6: ["m_type","m_exploit"],
    7: ["m_type","m_hurt","m_total_hurt","m_rank","m_money","m_gold"],
    8: ["m_type","m_hurt","m_total_hurt","m_rank","m_money","m_gold"],
    9: ["m_type","m_exploit"],
    10: ["m_type","m_exploit"],
    11: ["m_type","m_gold","m_money","m_yuanzhengbi"],
    12: ["m_type"]
}
const WIN_TYPES=[1,3,5,7,9,11]
const PVP_COST_TYPES=[5,6]
const PVE_COST_TYPES=[7,8]
const SCALAR_FIELDS=["m_exp","m_money","m_gold","m_yuanzhengbi","m_exploit","m_reputation","m_total_hurt","m_rank","m_hurt"]
var checks:int=0
var obj:Variant=null

func fail(tag:String) -> void:
    if obj!=null and is_instance_valid(obj):
        obj.free()
        obj=null
    push_error("93D7L7E2D4_CHECK_FAIL "+tag)
    quit(2)

func ck(ok:bool,tag:String) -> bool:
    if not ok:
        fail(tag)
        return false
    checks+=1
    print("93D7L7E2D4_CHECK_PASS "+tag)
    return true

func _initialize() -> void:
    if OS.get_environment("JN_O13_T8L7E2D4_EXPLICIT_TEST")!="1":
        fail("EXPLICIT_GATE")
        return
    call_deferred("_run")

func value_for(field:String,typ:int) -> Variant:
    match field:
        "m_exp": return 1000+typ
        "m_level_up": return typ%2
        "m_money": return 2000+typ
        "m_star": return typ%4
        "m_reputation": return 3000+typ
        "m_exploit": return 4000+typ
        "m_box_type": return 2
        "m_hurt": return 5000+typ
        "m_total_hurt": return 6000+typ
        "m_rank": return 10+typ
        "m_gold": return 7000+typ
        "m_yuanzhengbi": return 8000+typ
    return 0

func result_fixture(typ:int) -> Dictionary:
    var r:Dictionary={"m_type":typ}
    for field in SCHEMAS[typ]:
        if field!="m_type":
            r[field]=value_for(field,typ)
    return r

func drop_fixture() -> Array:
    return [
        {"m_type":1,"m_item_type":1,"m_item_id":1001,"m_item_level":1,"m_item_inst_id":9001,"m_quantity":1},
        {"m_type":4,"m_item_type":2,"m_item_id":2001,"m_item_level":1,"m_item_inst_id":9002,"m_quantity":2},
        {"m_type":6,"m_item_type":1,"m_item_id":3001,"m_item_level":1,"m_item_inst_id":9003,"m_quantity":3,"m_hit":1},
        {"m_type":8,"m_item_type":1,"m_item_id":4001,"m_item_level":1,"m_item_inst_id":9004,"m_quantity":4},
        {"m_type":3}
    ]

func project(report:Dictionary,kind:String) -> Dictionary:
    var out:Variant=obj.call("project_result_d3",report,kind)
    if not out is Dictionary:
        return {}
    return out

func _run() -> void:
    obj=FightResultProjectionScript.new()
    if not ck(obj!=null,"INSTANCE_CREATED"):return
    if not ck(obj is Node and not obj.is_inside_tree(),"DETACHED_INSTANCE"):return

    var cells:int=0
    for kind in TYPES:
        for typ in range(1,13):
            var result:Dictionary=result_fixture(typ)
            var report:Dictionary={"m_result":result,"m_drops":[]}
            var out:Dictionary=project(report,kind)
            if not ck(not out.is_empty(),"CELL_"+kind+"_"+str(typ)):return
            if not ck(str(out.get("m_fightType",""))==kind,"LABEL_"+kind+"_"+str(typ)):return
            if not ck(bool(out.get("m_attacker_win",false))==(typ in WIN_TYPES),"WIN_"+kind+"_"+str(typ)):return
            if not ck(bool(out.get("m_consume_cell_pvp_times",false))==(typ in PVP_COST_TYPES),"PVP_FLAG_"+kind+"_"+str(typ)):return
            if not ck(bool(out.get("m_consume_cell_pve_times",false))==(typ in PVE_COST_TYPES),"PVE_FLAG_"+kind+"_"+str(typ)):return
            if not ck(int(out.get("m_star",-1))==int(result.get("m_star",0)),"STAR_"+kind+"_"+str(typ)):return
            for field in SCALAR_FIELDS:
                if not ck(out.get(field,null)==result.get(field,0),"SCALAR_"+kind+"_"+str(typ)+"_"+field):return
            cells+=1

    var drops:Array=drop_fixture()
    var pvc:Dictionary=project({"m_result":{"m_type":1,"m_exp":0,"m_level_up":0,"m_money":1,"m_star":3},"m_drops":drops},"PVC")
    var pve:Dictionary=project({"m_result":{"m_type":7,"m_hurt":1,"m_total_hurt":2,"m_rank":3,"m_money":4,"m_gold":5},"m_drops":drops},"PVE")
    if not ck(int(pvc["m_drop_items"]["m_normaldrops"][0]["m_item_id"])==1001 and int(pvc["m_drop_items"]["m_extradrops"][0]["m_item_id"])==2001,"PVC_DROP_ORDER"):return
    if not ck(int(pve["m_drop_items"]["m_normaldrops"][0]["m_item_id"])==2001 and int(pve["m_drop_items"]["m_extradrops"][0]["m_item_id"])==1001,"PVE_DROP_SWAP"):return
    if not ck(int(pvc["m_drop_items"]["m_boxes"][0]["m_hit"])==1,"BOX_HIT_PRESERVED"):return
    if not ck(pvc["m_drop_items"]["m_sociatydrops"].size()==1,"SOCIATY_BUCKET_PRESERVED"):return

    var negatives:Array=[
        {"name":"TYPE_0","report":{"m_result":{"m_type":0},"m_drops":[]}},
        {"name":"TYPE_13","report":{"m_result":{"m_type":13},"m_drops":[]}},
        {"name":"STAR_NEGATIVE","report":{"m_result":{"m_type":1,"m_star":-1},"m_drops":[]}},
        {"name":"STAR_4","report":{"m_result":{"m_type":1,"m_star":4},"m_drops":[]}},
        {"name":"DROP_TYPE_10","report":{"m_result":{"m_type":1,"m_star":0},"m_drops":[{"m_type":10}]}}
    ]
    for row in negatives:
        if not ck(project(row["report"],"PVC").is_empty(),"NEGATIVE_"+row["name"]):return

    var hp_bad:Dictionary={
        "m_result":{"m_type":1,"m_star":0},
        "m_drops":[],
        "m_fighters_hp":[],
        "m_fighters":[{"m_pos":0,"m_card_id":1,"m_hp_max":0}]
    }
    if not ck(project(hp_bad,"PVC").is_empty(),"NEGATIVE_HP_MAX_ZERO"):return

    var detached:bool=obj is Node and not obj.is_inside_tree()
    obj.free();obj=null
    print("93D7L7E2D4_GODOT_PASS cells="+str(cells)+" negatives=6 pve_swap=true pvc_order=true detached="+str(detached).to_lower()+" checks="+str(checks))
    quit(0)
