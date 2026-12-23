extends RefCounted
# Source client preview only. SSFabaoEnhance is never instantiated/sent.
const CAPS: Dictionary={"green":20,"blue":40,"purple":70,"orange":99}
const ORACLE="res://legacy_ui/original_brain/A11G_FABAODESC_ORACLE.json"
const ELEMENTS: Dictionary={"jp":"舰炮","fj":"飞机","gr":"干扰弹","yl":"鱼雷","hd":"护盾","dd":"导弹"}
const SKILLS: Dictionary={"attack":"伤害","disable_attack":"定身","disable_fabao":"禁咒","inhale_fighter":"摄魂","recruit":"治疗","break":"破甲","shield":"护盾","stun":"定身","silence":"沉默","inhale_fabao":"收宝"}
static var _oracle: Dictionary={}
func cost(level: int) -> int:
    if level<1 or level>99: return -1
    return int(floor((float(level)*level*level*(1.0+(float(level)-40.0)/90.0)+80.0)/4.0))
func gate(color: String,level: int,player_level: int,money: int) -> String:
    if level<1 or not CAPS.has(color): return "QUALITY_OR_LEVEL_UNQUALIFIED"
    if level>=int(CAPS[color]): return "QUALITY_CAP"
    if player_level<1: return "PLAYER_LEVEL_UNQUALIFIED"
    if level>=player_level*2: return "PLAYER_DOUBLE_CAP"
    if money<0: return "MONEY_UNQUALIFIED"
    if money<cost(level): return "MONEY_INSUFFICIENT"
    return "CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED"
func project(row: Dictionary,player_level: int,money: int) -> Dictionary:
    var fb: Dictionary=row.get("fabao",{})
    var cfg: Dictionary=row.get("config",{})
    var fid: int=int(fb.get("m_fabao_id",0))
    var iid: int=int(fb.get("m_fabao_inst_id",row.get("instance_id",0)))
    var level: int=int(fb.get("m_level",0))
    var color: String=str(cfg.get("color",""))
    var elem: String=str(fb.get("element_type",""))
    if iid<=0 or fid<=0 or level<1 or not CAPS.has(color) or not ELEMENTS.has(elem) or not cfg.has("power_grow") or not fb.has("power"):
        return {"ok":false,"reason":"SOURCE_FIELDS_UNQUALIFIED"}
    if _oracle.is_empty():
        var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(ORACLE))
        if raw is Dictionary and raw.get("rows",{}).size()==1816: _oracle=raw
    var info: Dictionary=_oracle.get("rows",{}).get(str(fid),{}).duplicate(true)
    if info.is_empty(): return {"ok":false,"reason":"SOURCE_DETAIL_CAPTURE_UNAVAILABLE"}
    var power: int=int(floor(float(fb["power"])))
    var next_power: int=int(floor(float(fb["power"])+float(cfg["power_grow"])))
    var loc: Dictionary=row.get("location",{})
    if loc.get("where","") not in ["BAG","EQUIPPED"]: return {"ok":false,"reason":"SOURCE_OWNER_UNQUALIFIED"}
    var host: int=int(loc.get("card",0)) if loc.get("where")=="EQUIPPED" else 0
    if (loc.get("where")=="EQUIPPED" and host<=0) or (fb.has("m_host") and maxi(0,int(fb["m_host"]))!=host):
        return {"ok":false,"reason":"SOURCE_OWNER_MISMATCH"}
    return {"ok":true,"instance_id":iid,"fabao_id":fid,"level":level,"color":color,"power":power,"next_power":next_power,"power_delta":next_power-power,"cost":cost(level),"gate":gate(color,level,player_level,money),"money":money,"player_level":player_level,"cap":CAPS[color],"skill":SKILLS.get(str(fb.get("skill","")),""),"element":ELEMENTS[elem],"info":info,"host":host,"gameplay_authorized":false,"master_blocked":14}
func request(projection: Dictionary,auto: bool) -> Dictionary:
    if not projection.get("ok",false) or projection.get("gate")!="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED": return {}
    var host: int=int(projection["host"])
    # SC packet fields. Cost is local intent only; SS wire excludes cost.
    return {"m_from_card":host>0,"m_card_inst_id":host if host>0 else 0,"m_fabao_inst_id":int(projection["instance_id"]),"m_cost":int(projection["cost"]),"m_IsAuto":auto,"wire_code":1058,"wire_destination":122,"sent":false,"gameplay_authorized":false}
