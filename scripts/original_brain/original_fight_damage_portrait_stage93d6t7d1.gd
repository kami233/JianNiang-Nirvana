extends "res://scripts/original_brain/original_fight_hp_float_stage93d6t7d.gd"
# Original UIFighter:SetDisplayFrameById uses m_poState-1. HP does not change this field.
func configure(report: Dictionary,config: Dictionary,visuals: Dictionary,fight_type: String) -> bool:
    if OS.get_environment("JN_O13_T7D1_EXPLICIT_TEST")!="1" or not visuals.has("Cards") or not report.has("m_fighters"): return false
    for fighter in report["m_fighters"]:
        if int(fighter.get("m_type",0))!=1: return false
        var state: Variant=fighter.get("m_poState")
        if not (state is int or state is float) or float(state) not in [1.0,2.0,3.0]: return false
        var cfg: Dictionary=visuals["Cards"].get(str(int(fighter.get("m_card_id",0))),{})
        if cfg.is_empty(): return false
        var path: String="Res/Cards/fight/"+str(cfg["c_icon"])+"_"+str(int(state)-1)+".png"
        # E1 visual fixtures: only the selected source-verified profession-2 card,
        # pristine portrait, explicit test environment, and no write authority.
        if path not in PORTRAIT_D1 and not (OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1"):
            var card_id: String=str(int(fighter.get("m_card_id",0)))
            if not _local_portrait_e1h3(card_id, cfg, int(state), int(fighter.get("m_pos",-1))):
                print("93D7L7E1H3_PORTRAIT_REJECT identity=",card_id," path=",path)
                return false
        if not ResourceLoader.exists(RES+path.trim_prefix("Res/")):
            print("93D7L7E1H3_PORTRAIT_REJECT resource=",path)
            return false
    return super.configure(report,config,visuals,fight_type)
func _local_portrait_e1h3(card_id: String,cfg: Dictionary,state: int,pos: int) -> bool:
    return OS.get_environment("JN_O13_T8L7E1_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8K4_WRITE")=="0" and OS.get_environment("JN_O13_T8F_WRITE")=="0" and OS.get_environment("JN_O13_T8L7E1_CARD")==card_id and card_id in ["122201001","132201001","142201001","152201001","152202002"] and state==1 and pos==0 and int(cfg.get("c_profession",-1))==2 and str(cfg.get("c_icon",""))==card_id
func damage_report_d1() -> Dictionary:
    var v: Dictionary=view_report()
    var out: Dictionary={"rows":{},"settlement_authorized":false,"dynamic_hp_transition_certified":false,"dapo_animation_certified":false,"missing":v["missing"]}
    for row in _runtime()["fighter"]["fighters"]:
        var d: Dictionary=row["data"];var key: String=str(int(d["m_pos"]));var head: TextureRect=(_cells[key] as Control).get_node("idHeadImage") as TextureRect
        out["rows"][key]={"state":int(d["m_poState"]),"hp":int(d["m_hp"]),"max_hp":int(d["m_hp_max"]),"portrait":v["rows"][key]["portrait"],"loaded":v["rows"][key]["portrait_loaded"],"scale":v["rows"][key]["portrait_scale"],"size":[head.size.x,head.size.y],"visible":v["rows"][key]["visible"]}
    return out
const PORTRAIT_D1=["Res/Cards/fight/124401002_0.png","Res/Cards/fight/128201001_0.png","Res/Cards/fight/128301001_0.png","Res/Cards/fight/134401001_0.png","Res/Cards/fight/134401002_0.png","Res/Cards/fight/134401003_0.png","Res/Cards/fight/134401004_0.png","Res/Cards/fight/134401005_0.png","Res/Cards/fight/136501001_0.png","Res/Cards/fight/136501002_0.png","Res/Cards/fight/136501003_0.png","Res/Cards/fight/141101001_0.png","Res/Cards/fight/141101003_0.png","Res/Cards/fight/141102001_0.png","Res/Cards/fight/146501005_0.png","Res/Cards/fight/146502001_0.png","Res/Cards/fight/151101006_0.png","Res/Cards/fight/151101006_1.png","Res/Cards/fight/151102002_0.png","Res/Cards/fight/151102002_1.png","Res/Cards/fight/151102003_0.png","Res/Cards/fight/151102003_1.png","Res/Cards/fight/151102003_2.png","Res/Cards/fight/151102005_0.png","Res/Cards/fight/151102005_1.png","Res/Cards/fight/154401001_0.png","Res/Cards/fight/154401001_1.png","Res/Cards/fight/154401002_0.png","Res/Cards/fight/154401002_1.png","Res/Cards/fight/155102002_0.png","Res/Cards/fight/155102002_1.png","Res/Cards/fight/158301001_0.png"]
