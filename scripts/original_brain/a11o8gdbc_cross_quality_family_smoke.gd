extends "res://scripts/original_brain/a11o8gb_ordinary_recipe_family_smoke.gd"
const GDBC_CASES=[
    {"element":"jp","rid":1231111001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431111001:1},"material_cfg":221111101,"material_count":1,"material_level":20,"money":10000,"target":231111001,"upgrade":false}},
    {"element":"jp","rid":1231112001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431112001:1},"material_cfg":221112101,"material_count":1,"material_level":20,"money":10000,"target":231112001,"upgrade":false}},
    {"element":"jp","rid":1231121001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431121001:1},"material_cfg":221121101,"material_count":1,"material_level":20,"money":10000,"target":231121001,"upgrade":false}},
    {"element":"jp","rid":1231122001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431122001:1},"material_cfg":221122101,"material_count":1,"material_level":20,"money":10000,"target":231122001,"upgrade":false}},
    {"element":"jp","rid":1231131001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431131001:1},"material_cfg":221131101,"material_count":1,"material_level":20,"money":10000,"target":231131001,"upgrade":false}},
    {"element":"jp","rid":1231132001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431132001:1},"material_cfg":221132101,"material_count":1,"material_level":20,"money":10000,"target":231132001,"upgrade":false}},
    {"element":"jp","rid":1231141001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431141001:1},"material_cfg":221141101,"material_count":1,"material_level":20,"money":10000,"target":231141001,"upgrade":false}},
    {"element":"jp","rid":1231142001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431142001:1},"material_cfg":221142101,"material_count":1,"material_level":20,"money":10000,"target":231142001,"upgrade":false}},
    {"element":"jp","rid":1231161001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431161001:1},"material_cfg":221161101,"material_count":1,"material_level":20,"money":10000,"target":231161001,"upgrade":false}},
    {"element":"jp","rid":1231162001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431162001:1},"material_cfg":221162101,"material_count":1,"material_level":20,"money":10000,"target":231162001,"upgrade":false}},
    {"element":"jp","rid":1241111001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441111001:1},"material_cfg":231111201,"material_count":1,"material_level":40,"money":20000,"target":241111001,"upgrade":false}},
    {"element":"jp","rid":1241112001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441112001:1},"material_cfg":231112201,"material_count":1,"material_level":40,"money":20000,"target":241112001,"upgrade":false}},
    {"element":"jp","rid":1241121001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441121001:1},"material_cfg":231121201,"material_count":1,"material_level":40,"money":20000,"target":241121001,"upgrade":false}},
    {"element":"jp","rid":1241122001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441122001:1},"material_cfg":231122201,"material_count":1,"material_level":40,"money":20000,"target":241122001,"upgrade":false}},
    {"element":"jp","rid":1241131001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441131001:1},"material_cfg":231131201,"material_count":1,"material_level":40,"money":20000,"target":241131001,"upgrade":false}},
    {"element":"jp","rid":1241132001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441132001:1},"material_cfg":231132201,"material_count":1,"material_level":40,"money":20000,"target":241132001,"upgrade":false}},
    {"element":"jp","rid":1241141001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441141001:1},"material_cfg":231141201,"material_count":1,"material_level":40,"money":20000,"target":241141001,"upgrade":false}},
    {"element":"jp","rid":1241142001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441142001:1},"material_cfg":231142201,"material_count":1,"material_level":40,"money":20000,"target":241142001,"upgrade":false}},
    {"element":"jp","rid":1241161001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441161001:1},"material_cfg":231161201,"material_count":1,"material_level":40,"money":20000,"target":241161001,"upgrade":false}},
    {"element":"jp","rid":1241162001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441162001:1},"material_cfg":231162201,"material_count":1,"material_level":40,"money":20000,"target":241162001,"upgrade":false}},
    {"element":"jp","rid":1251111001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451111001:1},"material_cfg":241111301,"material_count":1,"material_level":70,"money":40000,"target":251111001,"upgrade":false}},
    {"element":"jp","rid":1251112001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451112001:1},"material_cfg":241112301,"material_count":1,"material_level":70,"money":40000,"target":251112001,"upgrade":false}},
    {"element":"jp","rid":1251121001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451121001:1},"material_cfg":241121301,"material_count":1,"material_level":70,"money":40000,"target":251121001,"upgrade":false}},
    {"element":"jp","rid":1251122001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451122001:1},"material_cfg":241122301,"material_count":1,"material_level":70,"money":40000,"target":251122001,"upgrade":false}},
    {"element":"jp","rid":1251131001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451131001:1},"material_cfg":241131301,"material_count":1,"material_level":70,"money":40000,"target":251131001,"upgrade":false}},
    {"element":"jp","rid":1251132001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451132001:1},"material_cfg":241132301,"material_count":1,"material_level":70,"money":40000,"target":251132001,"upgrade":false}},
    {"element":"jp","rid":1251141001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451141001:1},"material_cfg":241141301,"material_count":1,"material_level":70,"money":40000,"target":251141001,"upgrade":false}},
    {"element":"jp","rid":1251142001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451142001:1},"material_cfg":241142301,"material_count":1,"material_level":70,"money":40000,"target":251142001,"upgrade":false}},
    {"element":"jp","rid":1251161001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451161001:1},"material_cfg":241161301,"material_count":1,"material_level":70,"money":40000,"target":251161001,"upgrade":false}},
    {"element":"jp","rid":1251162001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451162001:1},"material_cfg":241162301,"material_count":1,"material_level":70,"money":40000,"target":251162001,"upgrade":false}},
    {"rid":1232211001,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232211001,"money":10000,"items":{432211001:1,431000001:5,431000002:5,431000003:5},"material_cfg":222211101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1232212001,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232212001,"money":10000,"items":{432212001:1,431000001:5,431000002:5,431000003:5},"material_cfg":222212101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1232241001,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232241001,"money":10000,"items":{432241001:1,431000001:5,431000002:5,431000003:5},"material_cfg":222241101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1232242001,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232242001,"money":10000,"items":{432242001:1,431000001:5,431000002:5,431000003:5},"material_cfg":222242101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1232251001,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232251001,"money":10000,"items":{432251001:1,431000001:5,431000002:5,431000003:5},"material_cfg":222251101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1232252001,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232252001,"money":10000,"items":{432252001:1,431000001:5,431000002:5,431000003:5},"material_cfg":222252101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233311001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233311001,"money":10000,"items":{433311001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223311101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233312001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233312001,"money":10000,"items":{433312001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223312101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233331001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233331001,"money":10000,"items":{433331001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223331101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233332001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233332001,"money":10000,"items":{433332001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223332101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233341001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233341001,"money":10000,"items":{433341001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223341101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233342001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233342001,"money":10000,"items":{433342001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223342101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233351001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233351001,"money":10000,"items":{433351001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223351101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233352001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233352001,"money":10000,"items":{433352001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223352101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233361001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233361001,"money":10000,"items":{433361001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223361101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233362001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233362001,"money":10000,"items":{433362001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223362101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1234411001,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234411001,"money":10000,"items":{434411001:1,431000001:5,431000002:5,431000003:5},"material_cfg":224411101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1234412001,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234412001,"money":10000,"items":{434412001:1,431000001:5,431000002:5,431000003:5},"material_cfg":224412101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1234441001,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234441001,"money":10000,"items":{434441001:1,431000001:5,431000002:5,431000003:5},"material_cfg":224441101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1234442001,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234442001,"money":10000,"items":{434442001:1,431000001:5,431000002:5,431000003:5},"material_cfg":224442101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1234461001,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234461001,"money":10000,"items":{434461001:1,431000001:5,431000002:5,431000003:5},"material_cfg":224461101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1234462001,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234462001,"money":10000,"items":{434462001:1,431000001:5,431000002:5,431000003:5},"material_cfg":224462101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1235141001,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235141001,"money":10000,"items":{435141001:1,431000001:5,431000002:5,431000003:5},"material_cfg":225141101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1235142001,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235142001,"money":10000,"items":{435142001:1,431000001:5,431000002:5,431000003:5},"material_cfg":225142101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1235151001,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235151001,"money":10000,"items":{435151001:1,431000001:5,431000002:5,431000003:5},"material_cfg":225151101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1235152001,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235152001,"money":10000,"items":{435152001:1,431000001:5,431000002:5,431000003:5},"material_cfg":225152101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1235161001,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235161001,"money":10000,"items":{435161001:1,431000001:5,431000002:5,431000003:5},"material_cfg":225161101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1235161002,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235161002,"money":10000,"items":{435161002:1,431000001:5,431000002:5,431000003:5},"material_cfg":225161102,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1235162001,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235162001,"money":10000,"items":{435162001:1,431000001:5,431000002:5,431000003:5},"material_cfg":225162101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1235162002,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235162002,"money":10000,"items":{435162002:1,431000001:5,431000002:5,431000003:5},"material_cfg":225162102,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1236511001,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236511001,"money":10000,"items":{436511001:1,431000001:5,431000002:5,431000003:5},"material_cfg":226511101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1236512001,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236512001,"money":10000,"items":{436512001:1,431000001:5,431000002:5,431000003:5},"material_cfg":226512101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1236541001,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236541001,"money":10000,"items":{436541001:1,431000001:5,431000002:5,431000003:5},"material_cfg":226541101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1236542001,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236542001,"money":10000,"items":{436542001:1,431000001:5,431000002:5,431000003:5},"material_cfg":226542101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1236551001,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236551001,"money":10000,"items":{436551001:1,431000001:5,431000002:5,431000003:5},"material_cfg":226551101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1236552001,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236552001,"money":10000,"items":{436552001:1,431000001:5,431000002:5,431000003:5},"material_cfg":226552101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1236561002,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236561002,"money":10000,"items":{436561002:1,431000001:5,431000002:5,431000003:5},"material_cfg":226561102,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1236562002,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236562002,"money":10000,"items":{436562002:1,431000001:5,431000002:5,431000003:5},"material_cfg":226562102,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1242211001,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242211001,"money":20000,"items":{442211001:1,441000001:10,441000002:10,441000003:10},"material_cfg":232211201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1242212001,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242212001,"money":20000,"items":{442212001:1,441000001:10,441000002:10,441000003:10},"material_cfg":232212201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1242241001,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242241001,"money":20000,"items":{442241001:1,441000001:10,441000002:10,441000003:10},"material_cfg":232241201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1242242001,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242242001,"money":20000,"items":{442242001:1,441000001:10,441000002:10,441000003:10},"material_cfg":232242201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1242251001,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242251001,"money":20000,"items":{442251001:1,441000001:10,441000002:10,441000003:10},"material_cfg":232251201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1242252001,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242252001,"money":20000,"items":{442252001:1,441000001:10,441000002:10,441000003:10},"material_cfg":232252201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243311001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243311001,"money":20000,"items":{443311001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233311201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243312001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243312001,"money":20000,"items":{443312001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233312201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243331001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243331001,"money":20000,"items":{443331001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233331201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243332001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243332001,"money":20000,"items":{443332001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233332201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243341001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243341001,"money":20000,"items":{443341001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233341201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243342001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243342001,"money":20000,"items":{443342001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233342201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243351001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243351001,"money":20000,"items":{443351001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233351201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243352001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243352001,"money":20000,"items":{443352001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233352201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243361001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243361001,"money":20000,"items":{443361001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233361201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243362001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243362001,"money":20000,"items":{443362001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233362201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1244411001,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244411001,"money":20000,"items":{444411001:1,441000001:10,441000002:10,441000003:10},"material_cfg":234411201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1244412001,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244412001,"money":20000,"items":{444412001:1,441000001:10,441000002:10,441000003:10},"material_cfg":234412201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1244441001,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244441001,"money":20000,"items":{444441001:1,441000001:10,441000002:10,441000003:10},"material_cfg":234441201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1244442001,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244442001,"money":20000,"items":{444442001:1,441000001:10,441000002:10,441000003:10},"material_cfg":234442201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1244461001,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244461001,"money":20000,"items":{444461001:1,441000001:10,441000002:10,441000003:10},"material_cfg":234461201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1244462001,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244462001,"money":20000,"items":{444462001:1,441000001:10,441000002:10,441000003:10},"material_cfg":234462201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1245141001,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245141001,"money":20000,"items":{445141001:1,441000001:10,441000002:10,441000003:10},"material_cfg":235141201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1245142001,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245142001,"money":20000,"items":{445142001:1,441000001:10,441000002:10,441000003:10},"material_cfg":235142201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1245151001,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245151001,"money":20000,"items":{445151001:1,441000001:10,441000002:10,441000003:10},"material_cfg":235151201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1245152001,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245152001,"money":20000,"items":{445152001:1,441000001:10,441000002:10,441000003:10},"material_cfg":235152201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1245161001,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245161001,"money":20000,"items":{445161001:1,441000001:10,441000002:10,441000003:10},"material_cfg":235161201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1245161002,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245161002,"money":20000,"items":{445161002:1,441000001:10,441000002:10,441000003:10},"material_cfg":235161202,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1245162001,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245162001,"money":20000,"items":{445162001:1,441000001:10,441000002:10,441000003:10},"material_cfg":235162201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1245162002,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245162002,"money":20000,"items":{445162002:1,441000001:10,441000002:10,441000003:10},"material_cfg":235162202,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1246511001,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246511001,"money":20000,"items":{446511001:1,441000001:10,441000002:10,441000003:10},"material_cfg":236511201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1246512001,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246512001,"money":20000,"items":{446512001:1,441000001:10,441000002:10,441000003:10},"material_cfg":236512201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1246541001,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246541001,"money":20000,"items":{446541001:1,441000001:10,441000002:10,441000003:10},"material_cfg":236541201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1246542001,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246542001,"money":20000,"items":{446542001:1,441000001:10,441000002:10,441000003:10},"material_cfg":236542201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1246551001,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246551001,"money":20000,"items":{446551001:1,441000001:10,441000002:10,441000003:10},"material_cfg":236551201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1246552001,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246552001,"money":20000,"items":{446552001:1,441000001:10,441000002:10,441000003:10},"material_cfg":236552201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1246561002,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246561002,"money":20000,"items":{446561002:1,441000001:10,441000002:10,441000003:10},"material_cfg":236561202,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1246562002,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246562002,"money":20000,"items":{446562002:1,441000001:10,441000002:10,441000003:10},"material_cfg":236562202,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1252211001,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252211001,"money":40000,"items":{452211001:1,451000001:20,451000002:20,451000003:20},"material_cfg":242211301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1252212001,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252212001,"money":40000,"items":{452212001:1,451000001:20,451000002:20,451000003:20},"material_cfg":242212301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1252241001,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252241001,"money":40000,"items":{452241001:1,451000001:20,451000002:20,451000003:20},"material_cfg":242241301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1252242001,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252242001,"money":40000,"items":{452242001:1,451000001:20,451000002:20,451000003:20},"material_cfg":242242301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1252251001,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252251001,"money":40000,"items":{452251001:1,451000001:20,451000002:20,451000003:20},"material_cfg":242251301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1252252001,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252252001,"money":40000,"items":{452252001:1,451000001:20,451000002:20,451000003:20},"material_cfg":242252301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253311001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253311001,"money":40000,"items":{453311001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243311301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253312001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253312001,"money":40000,"items":{453312001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243312301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253331001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253331001,"money":40000,"items":{453331001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243331301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253332001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253332001,"money":40000,"items":{453332001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243332301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253341001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253341001,"money":40000,"items":{453341001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243341301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253342001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253342001,"money":40000,"items":{453342001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243342301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253351001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253351001,"money":40000,"items":{453351001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243351301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253352001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253352001,"money":40000,"items":{453352001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243352301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253361001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253361001,"money":40000,"items":{453361001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243361301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253362001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253362001,"money":40000,"items":{453362001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243362301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1254411001,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254411001,"money":40000,"items":{454411001:1,451000001:20,451000002:20,451000003:20},"material_cfg":244411301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1254412001,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254412001,"money":40000,"items":{454412001:1,451000001:20,451000002:20,451000003:20},"material_cfg":244412301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1254441001,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254441001,"money":40000,"items":{454441001:1,451000001:20,451000002:20,451000003:20},"material_cfg":244441301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1254442001,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254442001,"money":40000,"items":{454442001:1,451000001:20,451000002:20,451000003:20},"material_cfg":244442301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1254461001,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254461001,"money":40000,"items":{454461001:1,451000001:20,451000002:20,451000003:20},"material_cfg":244461301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1254462001,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254462001,"money":40000,"items":{454462001:1,451000001:20,451000002:20,451000003:20},"material_cfg":244462301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1255141001,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255141001,"money":40000,"items":{455141001:1,451000001:20,451000002:20,451000003:20},"material_cfg":245141301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1255142001,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255142001,"money":40000,"items":{455142001:1,451000001:20,451000002:20,451000003:20},"material_cfg":245142301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1255151001,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255151001,"money":40000,"items":{455151001:1,451000001:20,451000002:20,451000003:20},"material_cfg":245151301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1255152001,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255152001,"money":40000,"items":{455152001:1,451000001:20,451000002:20,451000003:20},"material_cfg":245152301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1255161001,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255161001,"money":40000,"items":{455161001:1,451000001:20,451000002:20,451000003:20},"material_cfg":245161301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1255161002,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255161002,"money":40000,"items":{455161002:1,451000001:20,451000002:20,451000003:20},"material_cfg":245161302,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1255162001,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255162001,"money":40000,"items":{455162001:1,451000001:20,451000002:20,451000003:20},"material_cfg":245162301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1255162002,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255162002,"money":40000,"items":{455162002:1,451000001:20,451000002:20,451000003:20},"material_cfg":245162302,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1256511001,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256511001,"money":40000,"items":{456511001:1,451000001:20,451000002:20,451000003:20},"material_cfg":246511301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1256512001,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256512001,"money":40000,"items":{456512001:1,451000001:20,451000002:20,451000003:20},"material_cfg":246512301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1256541001,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256541001,"money":40000,"items":{456541001:1,451000001:20,451000002:20,451000003:20},"material_cfg":246541301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1256542001,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256542001,"money":40000,"items":{456542001:1,451000001:20,451000002:20,451000003:20},"material_cfg":246542301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1256551001,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256551001,"money":40000,"items":{456551001:1,451000001:20,451000002:20,451000003:20},"material_cfg":246551301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1256552001,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256552001,"money":40000,"items":{456552001:1,451000001:20,451000002:20,451000003:20},"material_cfg":246552301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1256561002,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256561002,"money":40000,"items":{456561002:1,451000001:20,451000002:20,451000003:20},"material_cfg":246561302,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1256562002,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256562002,"money":40000,"items":{456562002:1,451000001:20,451000002:20,451000003:20},"material_cfg":246562302,"material_level":70,"material_count":1,"upgrade":false}}
]
func gdbc_case(row: Dictionary,equipped: bool) -> bool:
    var rid: int=int(row["rid"])
    var mode: String="EQUIPPED" if equipped else "BAG"
    var tag: String=mode+" "+str(rid)
    var spec: Dictionary=row["spec"]
    var target: int=int(spec["target"])
    var cap: int=int(row["cap"])
    print("A11O8GDBC_CASE_BEGIN "+tag)
    var cat: RefCounted=CatalogScript.new()
    var cfg: Dictionary=cat.call("config","Fabaos",target)
    var props: Array=[]
    for i in range(1,4): props.append(int(cfg.get("enchant_prop_id"+str(i),-1)))
    if not gb_need(not cfg.is_empty() and cfg.get("element_type")==row["element"] and cfg.get("color")==row["color"] and int(cfg.get("lvlimit",0))==cap and props==row["props"],tag+" SOURCE_TARGET",cfg): return false
    var genesis: Dictionary=fixture()
    var snap: Dictionary=genesis["snapshot"]
    snap["m_money"]=int(spec["money"])+12345
    snap["m_card_set"]["m_cards"][0]["m_level"]=50
    var gun: bool=row["element"]=="jp"
    var dest: Dictionary={"card_id":156502004,"slot":2} if gun else GB_SLOTS[row["element"]]
    var target_slot: int=int(dest["slot"])
    var host_id: int=1 if gun else 3
    var card_index: int=0 if gun else 2
    if equipped:
        var card_cfg: Dictionary=cat.call("config","Cards",int(dest["card_id"]))
        var desc: Dictionary=cat.call("config","CardDesc",int(dest["card_id"]))
        var rule: Dictionary=desc.get("slotList",{}).get("$n:"+str(target_slot+1),{})
        if not gb_need(not card_cfg.is_empty() and int(card_cfg.get("level_max",0))>=50 and rule.get("type")==row["element"] and int(rule.get("level_req",999))<=50,tag+" SLOT_SOURCE",rule): return false
        if not gun: snap["m_card_set"]["m_cards"].append({"m_card_id":int(dest["card_id"]),"m_card_inst_id":host_id,"m_level":50,"m_NowHp":9,"m_slots":[]})
    var ids: Array=[]
    for i in range(int(spec["material_count"])):
        var iid: int=301+i
        var g: Dictionary=gb_gear(iid,int(spec["material_cfg"]),int(spec["material_level"]))
        if equipped and i==int(spec["material_count"])-1:
            snap["m_card_set"]["m_cards"][card_index]["m_slots"].append({"m_slot_idx":target_slot,"m_fabao":g})
        else:
            snap["m_fabao_set"]["m_fabaos"].append(g)
        ids.append(iid)
    for item in spec["items"]:
        snap["m_other_item_set"]["m_items"].append({"m_item_id":int(item),"m_quantity":int(spec["items"][item])+1})
    var expected_stock: Dictionary=gb_stock(snap)
    for item in spec["items"]:
        expected_stock[int(item)]-=int(spec["items"][item])
    if equipped: expected_stock[7011]+=1
    var p: Dictionary=make_packet(rid,ids,target_slot if equipped else 200,host_id if equipped else 0)
    # Independently compare the compiled table against the test-side witnesses.
    var plan: Dictionary=GBReplay.new().call("_make_plan",snap,p)
    if not gb_need(plan.get("ok",false) and int(plan.get("target",0))==target and int(plan.get("money",0))==int(spec["money"]) and plan.get("spend",{})==spec["items"] and plan.get("ids",[])==ids,tag+" PLAN",plan): return false
    var poor: Dictionary=snap.duplicate(true)
    poor["m_money"]=int(spec["money"])-1
    var blocked: Dictionary=GBReplay.new().call("_make_plan",poor,p)
    if not gb_need(not blocked.get("ok",true) and blocked.get("reason")=="MAKE_MONEY_INSUFFICIENT",tag+" MONEY",blocked): return false
    if not spec["items"].is_empty():
        var short_stock: Dictionary=snap.duplicate(true)
        var first_item: int=int(spec["items"].keys()[0])
        for it in short_stock["m_other_item_set"]["m_items"]:
            if int(it["m_item_id"])==first_item: it["m_quantity"]=int(spec["items"][first_item])-1
        var bad_stock: Dictionary=GBReplay.new().call("_make_plan",short_stock,p)
        if not gb_need(not bad_stock.get("ok",true) and bad_stock.get("reason")=="MAKE_ITEM_STOCK",tag+" STOCK",bad_stock): return false
    if not ids.is_empty():
        var low: Dictionary=snap.duplicate(true)
        # Single primary is equipped, not in bag.
        for sl in low["m_card_set"]["m_cards"][card_index]["m_slots"]:
            if int(sl["m_fabao"]["m_fabao_inst_id"])==int(ids[0]): sl["m_fabao"]["m_level"]=int(spec["material_level"])-1
        var bad_level: Dictionary=GBReplay.new().call("_make_plan",low,p)
        if not gb_need(not bad_level.get("ok",true) and bad_level.get("reason")=="MAKE_MATERIAL_CONFIG_OR_LEVEL",tag+" LEVEL",bad_level): return false
    for wrong in [make_packet(rid,ids),make_packet(rid,ids,target_slot,99),make_packet(rid,ids,(target_slot+1)%3,host_id),make_packet(rid,[],target_slot,host_id)]:
        if not gb_need(not GBReplay.new().call("_make_plan",snap,wrong).get("ok",true),tag+" INVALID_DEST_OR_MATERIAL",wrong): return false
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var path: String=temp.replace("\\","/").path_join("JN_A11O7B_O8GDBC_%d_%s_%d_%d"%[OS.get_process_id(),mode,rid,Time.get_ticks_usec()])
    var j: RefCounted=WriterScript.new()
    if not gb_need(DirAccess.make_dir_absolute(path)==OK and put(path.path_join("ISOLATED_ONLY.txt"),"A11O7B_TEST_ONLY") and j.call("attach",path),tag+" ROOT",path): return false
    publications.clear()
    j.connect("committed",Callable(self,"_on_publish"))
    var r: Dictionary=j.call("commit",genesis,0,"")
    if not gb_need(r.get("ok",false) and r.get("generation")==1 and publications.size()==1 and _events().is_empty(),tag+" GENESIS",r.get("reason","")): return false
    var gate: RefCounted=MakeGateScript.new()
    if not gb_need(gate.call("open_session",j),tag+" SESSION",path): return false
    var code: int=9002021 if equipped else 9002006
    var returns: Array=[{"m_type":2,"m_item_id":7011,"m_item_inst_id":0,"m_level":1}] if equipped else []
    var t: Dictionary=gb_begin(gate,r,p,"o8gdbc:bad")
    if not gb_need(packet_is(t,1059,p,1),tag+" BAD_PENDING",t): return false
    var invalid_gain: Dictionary=make_gain(target,401,cap+1)
    var bad_body: Dictionary=make_long(invalid_gain,target_slot,host_id,returns) if equipped else invalid_gain
    var denied: Dictionary=make_answer(gate,t,code,bad_body)
    if not gb_need(not denied.get("ok",true) and not gate.call("has_pending") and stable(j,r,1),tag+" BAD_CAP_ATOMIC",denied): return false
    t=gb_begin(gate,r,p,"o8gdbc:short")
    if not gb_need(packet_is(t,1059,p,1),tag+" SHORT_PENDING",t): return false
    var short_ack: Dictionary=make_answer(gate,t,9002006,make_gain(target,401,cap))
    if not gb_need(not short_ack.get("ok",true) and not gate.call("has_pending") and stable(j,r,1),tag+" SHORT_ACK_ATOMIC",short_ack): return false
    t=gb_begin(gate,r,p,"o8gdbc:valid")
    if not gb_need(packet_is(t,1059,p,1) and stable(j,r,1),tag+" PENDING",t): return false
    var gain: Dictionary=make_gain(target,401,cap)
    var body: Dictionary=make_long(gain,target_slot,host_id,returns) if equipped else gain
    var after: Dictionary=make_answer(gate,t,code,body)
    if not gb_need(after.get("ok",false) and after.get("generation")==2 and after.get("published",false) and not gate.call("has_pending") and not after.get("gameplay_authorized",true) and after.get("master_blocked")==14,tag+" COMMIT",after.get("reason","")): return false
    var created: Dictionary=make_row(after,401)
    var gnew: Dictionary=created.get("fabao",{})
    var loc: Dictionary=created.get("location",{})
    var state: bool=int(gnew.get("m_fabao_id",0))==target and int(gnew.get("m_level",0))==cap and int(gnew.get("m_enchant_level",-1))==0 and int(gnew.get("m_enchant_exp",-1))==0 and loc.get("where")==mode
    for i in range(1,4): state=state and int(gnew.get("m_enchant_prop_id"+str(i),-1))==int(row["props"][i-1])
    if equipped: state=state and int(loc.get("card",0))==host_id and int(loc.get("slot",-1))==target_slot
    for iid in ids: state=state and make_row(after,int(iid)).is_empty()
    for iid in [101,102,103,104,105]: state=state and not make_row(after,iid).is_empty() and make_row(after,iid)==make_row(r,iid)
    var final: Dictionary=after["projection"]["snapshot"]
    state=state and int(after["projection"]["equipment_count"])==6 and int(final["m_money"])==12345 and int(final["m_gold"])==17 and gb_stock(final)==expected_stock and int(final["m_card_set"]["m_cards"][0]["m_NowHp"])==7
    if equipped: state=state and int(final["m_card_set"]["m_cards"][card_index]["m_NowHp"])==(7 if gun else 9)
    if not gb_need(state,tag+" STATE",{"created":created,"stock":gb_stock(final),"expected_stock":expected_stock,"money":final["m_money"],"equipment_count":after["projection"]["equipment_count"]}): return false
    var expected: Array=[_event_row("Event_CardList_Changed",null)]
    if equipped: expected.append(_event_row("Event_Card_Changed",host_id))
    expected.append(_event_row("Event_FabaoList_Changed",null))
    for item in spec["items"]: expected.append(_event_row("Event_ItemList_Changed",null))
    expected.append(_event_row("Event_FabaoList_Changed",401))
    if equipped: expected.append_array([_event_row("Event_FabaoList_Changed",401),_event_row("Event_Card_Changed",host_id)])
    expected.append(_event_row("Event_Money_Changed",null))
    if equipped: expected.append(_event_row("Event_ItemList_Changed",null))
    if not gb_need(publications.size()==2 and _events()==expected and publications.back()["generation"]==2 and publications.back()["token"]==after["token"],tag+" EVENTS",{"actual":_events(),"expected":expected}): return false
    var dup: Dictionary=make_answer(gate,t,code,body)
    var reopen: RefCounted=WriterScript.new()
    var fresh: RefCounted=MakeGateScript.new()
    if not gb_need(not dup.get("ok",true) and stable(j,after,2) and reopen.call("attach",path) and reopen.call("load_latest")==after and fresh.call("open_session",reopen),tag+" REOPEN",path): return false
    var already: Dictionary=gb_begin(fresh,after,p,"o8gdbc:valid")
    if not gb_need(not already.get("ok",true) and already.get("reason")=="REQUEST_ID_ALREADY_COMMITTED" and not fresh.call("has_pending") and gate.call("close_session") and fresh.call("close_session") and stable(j,after,2),tag+" DUPLICATE_FENCE",already): return false
    fresh=null;reopen=null;gate=null;j=null
    var files: PackedStringArray=DirAccess.get_files_at(path)
    var exact_files: Array=["ISOLATED_ONLY.txt","commit_000001.json","commit_000002.json"]
    if not gb_need(files.size()==3 and DirAccess.get_directories_at(path).is_empty(),tag+" CLEANUP_FILESET",files): return false
    for f in files:
        if not gb_need(exact_files.has(f) and DirAccess.remove_absolute(path.path_join(f))==OK,tag+" CLEANUP_FILE",f): return false
    if not gb_need(DirAccess.remove_absolute(path)==OK,tag+" CLEANUP_DIR",path): return false
    print("A11O8GDBC_CASE_PASS "+tag)
    return true
func _run() -> void:
    var args: PackedStringArray=OS.get_cmdline_user_args()
    if not gb_need(args.size()==1 and args[0].begins_with("--o8gdbc-element="),"BATCH_ARG",args): return
    var element: String=args[0].trim_prefix("--o8gdbc-element=")
    if not gb_need(element in ["jp","yl","fj","dd","hd","gr"],"ELEMENT_RANGE",element): return
    var count: int=0
    for row in GDBC_CASES:
        if row["element"]!=element: continue
        if not gdbc_case(row,true): return
        count+=1
        await process_frame
    print("A11O8GDBC_FAMILY_PASS element=%s equipped=%d master_blocked=14"%[element,count]);quit(0)
