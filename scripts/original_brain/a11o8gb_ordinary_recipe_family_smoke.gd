extends "res://scripts/original_brain/a11o8e_make_item_smoke.gd"
# Test-only source witnesses generated from original Recipes/Fabaos/Items.
# Each case gets its own isolated journal. No player/UI/network attachment.
const GBReplay=preload("res://scripts/original_brain/original_equipment_resource_replay_stage87b.gd")
const GB_CASES=[
    {"rid":1222211001,"element":"hd","color":"green","cap":20,"props":[151,91,61],"spec":{"target":222211001,"money":5000,"items":{422211001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1222211101,"element":"hd","color":"green","cap":20,"props":[151,91,61],"spec":{"target":222211101,"money":5000,"items":{},"material_cfg":222211001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1222212001,"element":"hd","color":"green","cap":20,"props":[151,91,61],"spec":{"target":222212001,"money":5000,"items":{422212001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1222212101,"element":"hd","color":"green","cap":20,"props":[151,91,61],"spec":{"target":222212101,"money":5000,"items":{},"material_cfg":222212001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1222241001,"element":"hd","color":"green","cap":20,"props":[151,91,61],"spec":{"target":222241001,"money":5000,"items":{422241001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1222241101,"element":"hd","color":"green","cap":20,"props":[151,91,61],"spec":{"target":222241101,"money":5000,"items":{},"material_cfg":222241001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1222242001,"element":"hd","color":"green","cap":20,"props":[151,91,61],"spec":{"target":222242001,"money":5000,"items":{422242001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1222242101,"element":"hd","color":"green","cap":20,"props":[151,91,61],"spec":{"target":222242101,"money":5000,"items":{},"material_cfg":222242001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1222251001,"element":"hd","color":"green","cap":20,"props":[151,91,61],"spec":{"target":222251001,"money":5000,"items":{422251001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1222251101,"element":"hd","color":"green","cap":20,"props":[151,91,61],"spec":{"target":222251101,"money":5000,"items":{},"material_cfg":222251001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1222252001,"element":"hd","color":"green","cap":20,"props":[151,91,61],"spec":{"target":222252001,"money":5000,"items":{422252001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1222252101,"element":"hd","color":"green","cap":20,"props":[151,91,61],"spec":{"target":222252101,"money":5000,"items":{},"material_cfg":222252001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1223311001,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223311001,"money":5000,"items":{423311001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1223311101,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223311101,"money":5000,"items":{},"material_cfg":223311001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1223312001,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223312001,"money":5000,"items":{423312001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1223312101,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223312101,"money":5000,"items":{},"material_cfg":223312001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1223331001,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223331001,"money":5000,"items":{423331001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1223331101,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223331101,"money":5000,"items":{},"material_cfg":223331001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1223332001,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223332001,"money":5000,"items":{423332001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1223332101,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223332101,"money":5000,"items":{},"material_cfg":223332001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1223341001,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223341001,"money":5000,"items":{423341001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1223341101,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223341101,"money":5000,"items":{},"material_cfg":223341001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1223342001,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223342001,"money":5000,"items":{423342001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1223342101,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223342101,"money":5000,"items":{},"material_cfg":223342001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1223351001,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223351001,"money":5000,"items":{423351001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1223351101,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223351101,"money":5000,"items":{},"material_cfg":223351001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1223352001,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223352001,"money":5000,"items":{423352001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1223352101,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223352101,"money":5000,"items":{},"material_cfg":223352001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1223361001,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223361001,"money":5000,"items":{423361001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1223361101,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223361101,"money":5000,"items":{},"material_cfg":223361001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1223362001,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223362001,"money":5000,"items":{423362001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1223362101,"element":"yl","color":"green","cap":20,"props":[11,51,181],"spec":{"target":223362101,"money":5000,"items":{},"material_cfg":223362001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1224411001,"element":"gr","color":"green","cap":20,"props":[81,91,191],"spec":{"target":224411001,"money":5000,"items":{424411001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1224411101,"element":"gr","color":"green","cap":20,"props":[81,91,191],"spec":{"target":224411101,"money":5000,"items":{},"material_cfg":224411001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1224412001,"element":"gr","color":"green","cap":20,"props":[81,91,191],"spec":{"target":224412001,"money":5000,"items":{424412001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1224412101,"element":"gr","color":"green","cap":20,"props":[81,91,191],"spec":{"target":224412101,"money":5000,"items":{},"material_cfg":224412001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1224441001,"element":"gr","color":"green","cap":20,"props":[81,91,191],"spec":{"target":224441001,"money":5000,"items":{424441001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1224441101,"element":"gr","color":"green","cap":20,"props":[81,91,191],"spec":{"target":224441101,"money":5000,"items":{},"material_cfg":224441001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1224442001,"element":"gr","color":"green","cap":20,"props":[81,91,191],"spec":{"target":224442001,"money":5000,"items":{424442001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1224442101,"element":"gr","color":"green","cap":20,"props":[81,91,191],"spec":{"target":224442101,"money":5000,"items":{},"material_cfg":224442001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1224461001,"element":"gr","color":"green","cap":20,"props":[81,91,191],"spec":{"target":224461001,"money":5000,"items":{424461001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1224461101,"element":"gr","color":"green","cap":20,"props":[81,91,191],"spec":{"target":224461101,"money":5000,"items":{},"material_cfg":224461001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1224462001,"element":"gr","color":"green","cap":20,"props":[81,91,191],"spec":{"target":224462001,"money":5000,"items":{424462001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1224462101,"element":"gr","color":"green","cap":20,"props":[81,91,191],"spec":{"target":224462101,"money":5000,"items":{},"material_cfg":224462001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1225141001,"element":"fj","color":"green","cap":20,"props":[41,81,61],"spec":{"target":225141001,"money":5000,"items":{425141001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1225141101,"element":"fj","color":"green","cap":20,"props":[41,81,61],"spec":{"target":225141101,"money":5000,"items":{},"material_cfg":225141001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1225142001,"element":"fj","color":"green","cap":20,"props":[41,81,61],"spec":{"target":225142001,"money":5000,"items":{425142001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1225142101,"element":"fj","color":"green","cap":20,"props":[41,81,61],"spec":{"target":225142101,"money":5000,"items":{},"material_cfg":225142001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1225151001,"element":"fj","color":"green","cap":20,"props":[41,81,61],"spec":{"target":225151001,"money":5000,"items":{425151001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1225151101,"element":"fj","color":"green","cap":20,"props":[41,81,61],"spec":{"target":225151101,"money":5000,"items":{},"material_cfg":225151001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1225152001,"element":"fj","color":"green","cap":20,"props":[41,81,61],"spec":{"target":225152001,"money":5000,"items":{425152001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1225152101,"element":"fj","color":"green","cap":20,"props":[41,81,61],"spec":{"target":225152101,"money":5000,"items":{},"material_cfg":225152001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1225161001,"element":"fj","color":"green","cap":20,"props":[41,81,61],"spec":{"target":225161001,"money":5000,"items":{425161001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1225161002,"element":"fj","color":"green","cap":20,"props":[41,81,61],"spec":{"target":225161002,"money":5000,"items":{425161002:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1225161101,"element":"fj","color":"green","cap":20,"props":[41,81,61],"spec":{"target":225161101,"money":5000,"items":{},"material_cfg":225161001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1225161102,"element":"fj","color":"green","cap":20,"props":[41,81,61],"spec":{"target":225161102,"money":5000,"items":{},"material_cfg":225161002,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1225162001,"element":"fj","color":"green","cap":20,"props":[41,81,61],"spec":{"target":225162001,"money":5000,"items":{425162001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1225162002,"element":"fj","color":"green","cap":20,"props":[41,81,61],"spec":{"target":225162002,"money":5000,"items":{425162002:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1225162101,"element":"fj","color":"green","cap":20,"props":[41,81,61],"spec":{"target":225162101,"money":5000,"items":{},"material_cfg":225162001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1225162102,"element":"fj","color":"green","cap":20,"props":[41,81,61],"spec":{"target":225162102,"money":5000,"items":{},"material_cfg":225162002,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1226511001,"element":"dd","color":"green","cap":20,"props":[51,61,71],"spec":{"target":226511001,"money":5000,"items":{426511001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1226511101,"element":"dd","color":"green","cap":20,"props":[51,61,71],"spec":{"target":226511101,"money":5000,"items":{},"material_cfg":226511001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1226512001,"element":"dd","color":"green","cap":20,"props":[51,61,71],"spec":{"target":226512001,"money":5000,"items":{426512001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1226512101,"element":"dd","color":"green","cap":20,"props":[51,61,71],"spec":{"target":226512101,"money":5000,"items":{},"material_cfg":226512001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1226541001,"element":"dd","color":"green","cap":20,"props":[51,61,71],"spec":{"target":226541001,"money":5000,"items":{426541001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1226541101,"element":"dd","color":"green","cap":20,"props":[51,61,71],"spec":{"target":226541101,"money":5000,"items":{},"material_cfg":226541001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1226542001,"element":"dd","color":"green","cap":20,"props":[51,61,71],"spec":{"target":226542001,"money":5000,"items":{426542001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1226542101,"element":"dd","color":"green","cap":20,"props":[51,61,71],"spec":{"target":226542101,"money":5000,"items":{},"material_cfg":226542001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1226551001,"element":"dd","color":"green","cap":20,"props":[51,61,71],"spec":{"target":226551001,"money":5000,"items":{426551001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1226551101,"element":"dd","color":"green","cap":20,"props":[51,61,71],"spec":{"target":226551101,"money":5000,"items":{},"material_cfg":226551001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1226552001,"element":"dd","color":"green","cap":20,"props":[51,61,71],"spec":{"target":226552001,"money":5000,"items":{426552001:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1226552101,"element":"dd","color":"green","cap":20,"props":[51,61,71],"spec":{"target":226552101,"money":5000,"items":{},"material_cfg":226552001,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1226561002,"element":"dd","color":"green","cap":20,"props":[51,61,71],"spec":{"target":226561002,"money":5000,"items":{426561002:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1226561102,"element":"dd","color":"green","cap":20,"props":[51,61,71],"spec":{"target":226561102,"money":5000,"items":{},"material_cfg":226561002,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1226562002,"element":"dd","color":"green","cap":20,"props":[51,61,71],"spec":{"target":226562002,"money":5000,"items":{426562002:1,421000001:5,421000002:5,421000003:5,421000004:5},"material_cfg":0,"material_level":0,"material_count":0,"upgrade":false}},
    {"rid":1226562102,"element":"dd","color":"green","cap":20,"props":[51,61,71],"spec":{"target":226562102,"money":5000,"items":{},"material_cfg":226562002,"material_level":20,"material_count":2,"upgrade":true}},
    {"rid":1232211001,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232211001,"money":10000,"items":{432211001:1,431000001:5,431000002:5,431000003:5},"material_cfg":222211101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1232211101,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232211101,"money":10000,"items":{},"material_cfg":232211001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1232211201,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232211201,"money":10000,"items":{},"material_cfg":232211101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1232212001,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232212001,"money":10000,"items":{432212001:1,431000001:5,431000002:5,431000003:5},"material_cfg":222212101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1232212101,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232212101,"money":10000,"items":{},"material_cfg":232212001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1232212201,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232212201,"money":10000,"items":{},"material_cfg":232212101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1232241001,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232241001,"money":10000,"items":{432241001:1,431000001:5,431000002:5,431000003:5},"material_cfg":222241101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1232241101,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232241101,"money":10000,"items":{},"material_cfg":232241001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1232241201,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232241201,"money":10000,"items":{},"material_cfg":232241101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1232242001,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232242001,"money":10000,"items":{432242001:1,431000001:5,431000002:5,431000003:5},"material_cfg":222242101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1232242101,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232242101,"money":10000,"items":{},"material_cfg":232242001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1232242201,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232242201,"money":10000,"items":{},"material_cfg":232242101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1232251001,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232251001,"money":10000,"items":{432251001:1,431000001:5,431000002:5,431000003:5},"material_cfg":222251101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1232251101,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232251101,"money":10000,"items":{},"material_cfg":232251001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1232251201,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232251201,"money":10000,"items":{},"material_cfg":232251101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1232252001,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232252001,"money":10000,"items":{432252001:1,431000001:5,431000002:5,431000003:5},"material_cfg":222252101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1232252101,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232252101,"money":10000,"items":{},"material_cfg":232252001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1232252201,"element":"hd","color":"blue","cap":40,"props":[152,92,62],"spec":{"target":232252201,"money":10000,"items":{},"material_cfg":232252101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233311001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233311001,"money":10000,"items":{433311001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223311101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233311101,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233311101,"money":10000,"items":{},"material_cfg":233311001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233311201,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233311201,"money":10000,"items":{},"material_cfg":233311101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233312001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233312001,"money":10000,"items":{433312001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223312101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233312101,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233312101,"money":10000,"items":{},"material_cfg":233312001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233312201,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233312201,"money":10000,"items":{},"material_cfg":233312101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233331001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233331001,"money":10000,"items":{433331001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223331101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233331101,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233331101,"money":10000,"items":{},"material_cfg":233331001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233331201,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233331201,"money":10000,"items":{},"material_cfg":233331101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233332001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233332001,"money":10000,"items":{433332001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223332101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233332101,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233332101,"money":10000,"items":{},"material_cfg":233332001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233332201,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233332201,"money":10000,"items":{},"material_cfg":233332101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233341001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233341001,"money":10000,"items":{433341001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223341101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233341101,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233341101,"money":10000,"items":{},"material_cfg":233341001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233341201,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233341201,"money":10000,"items":{},"material_cfg":233341101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233342001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233342001,"money":10000,"items":{433342001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223342101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233342101,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233342101,"money":10000,"items":{},"material_cfg":233342001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233342201,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233342201,"money":10000,"items":{},"material_cfg":233342101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233351001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233351001,"money":10000,"items":{433351001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223351101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233351101,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233351101,"money":10000,"items":{},"material_cfg":233351001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233351201,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233351201,"money":10000,"items":{},"material_cfg":233351101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233352001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233352001,"money":10000,"items":{433352001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223352101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233352101,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233352101,"money":10000,"items":{},"material_cfg":233352001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233352201,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233352201,"money":10000,"items":{},"material_cfg":233352101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233361001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233361001,"money":10000,"items":{433361001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223361101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233361101,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233361101,"money":10000,"items":{},"material_cfg":233361001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233361201,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233361201,"money":10000,"items":{},"material_cfg":233361101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233362001,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233362001,"money":10000,"items":{433362001:1,431000001:5,431000002:5,431000003:5},"material_cfg":223362101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1233362101,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233362101,"money":10000,"items":{},"material_cfg":233362001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1233362201,"element":"yl","color":"blue","cap":40,"props":[12,52,182],"spec":{"target":233362201,"money":10000,"items":{},"material_cfg":233362101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1234411001,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234411001,"money":10000,"items":{434411001:1,431000001:5,431000002:5,431000003:5},"material_cfg":224411101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1234411101,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234411101,"money":10000,"items":{},"material_cfg":234411001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1234411201,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234411201,"money":10000,"items":{},"material_cfg":234411101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1234412001,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234412001,"money":10000,"items":{434412001:1,431000001:5,431000002:5,431000003:5},"material_cfg":224412101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1234412101,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234412101,"money":10000,"items":{},"material_cfg":234412001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1234412201,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234412201,"money":10000,"items":{},"material_cfg":234412101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1234441001,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234441001,"money":10000,"items":{434441001:1,431000001:5,431000002:5,431000003:5},"material_cfg":224441101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1234441101,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234441101,"money":10000,"items":{},"material_cfg":234441001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1234441201,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234441201,"money":10000,"items":{},"material_cfg":234441101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1234442001,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234442001,"money":10000,"items":{434442001:1,431000001:5,431000002:5,431000003:5},"material_cfg":224442101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1234442101,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234442101,"money":10000,"items":{},"material_cfg":234442001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1234442201,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234442201,"money":10000,"items":{},"material_cfg":234442101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1234461001,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234461001,"money":10000,"items":{434461001:1,431000001:5,431000002:5,431000003:5},"material_cfg":224461101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1234461101,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234461101,"money":10000,"items":{},"material_cfg":234461001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1234461201,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234461201,"money":10000,"items":{},"material_cfg":234461101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1234462001,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234462001,"money":10000,"items":{434462001:1,431000001:5,431000002:5,431000003:5},"material_cfg":224462101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1234462101,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234462101,"money":10000,"items":{},"material_cfg":234462001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1234462201,"element":"gr","color":"blue","cap":40,"props":[82,92,192],"spec":{"target":234462201,"money":10000,"items":{},"material_cfg":234462101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1235141001,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235141001,"money":10000,"items":{435141001:1,431000001:5,431000002:5,431000003:5},"material_cfg":225141101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1235141101,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235141101,"money":10000,"items":{},"material_cfg":235141001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1235141201,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235141201,"money":10000,"items":{},"material_cfg":235141101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1235142001,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235142001,"money":10000,"items":{435142001:1,431000001:5,431000002:5,431000003:5},"material_cfg":225142101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1235142101,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235142101,"money":10000,"items":{},"material_cfg":235142001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1235142201,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235142201,"money":10000,"items":{},"material_cfg":235142101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1235151001,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235151001,"money":10000,"items":{435151001:1,431000001:5,431000002:5,431000003:5},"material_cfg":225151101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1235151101,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235151101,"money":10000,"items":{},"material_cfg":235151001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1235151201,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235151201,"money":10000,"items":{},"material_cfg":235151101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1235152001,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235152001,"money":10000,"items":{435152001:1,431000001:5,431000002:5,431000003:5},"material_cfg":225152101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1235152101,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235152101,"money":10000,"items":{},"material_cfg":235152001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1235152201,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235152201,"money":10000,"items":{},"material_cfg":235152101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1235161001,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235161001,"money":10000,"items":{435161001:1,431000001:5,431000002:5,431000003:5},"material_cfg":225161101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1235161002,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235161002,"money":10000,"items":{435161002:1,431000001:5,431000002:5,431000003:5},"material_cfg":225161102,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1235161101,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235161101,"money":10000,"items":{},"material_cfg":235161001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1235161102,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235161102,"money":10000,"items":{},"material_cfg":235161002,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1235161201,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235161201,"money":10000,"items":{},"material_cfg":235161101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1235161202,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235161202,"money":10000,"items":{},"material_cfg":235161102,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1235162001,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235162001,"money":10000,"items":{435162001:1,431000001:5,431000002:5,431000003:5},"material_cfg":225162101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1235162002,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235162002,"money":10000,"items":{435162002:1,431000001:5,431000002:5,431000003:5},"material_cfg":225162102,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1235162101,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235162101,"money":10000,"items":{},"material_cfg":235162001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1235162102,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235162102,"money":10000,"items":{},"material_cfg":235162002,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1235162201,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235162201,"money":10000,"items":{},"material_cfg":235162101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1235162202,"element":"fj","color":"blue","cap":40,"props":[42,82,62],"spec":{"target":235162202,"money":10000,"items":{},"material_cfg":235162102,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1236511001,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236511001,"money":10000,"items":{436511001:1,431000001:5,431000002:5,431000003:5},"material_cfg":226511101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1236511101,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236511101,"money":10000,"items":{},"material_cfg":236511001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1236511201,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236511201,"money":10000,"items":{},"material_cfg":236511101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1236512001,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236512001,"money":10000,"items":{436512001:1,431000001:5,431000002:5,431000003:5},"material_cfg":226512101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1236512101,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236512101,"money":10000,"items":{},"material_cfg":236512001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1236512201,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236512201,"money":10000,"items":{},"material_cfg":236512101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1236541001,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236541001,"money":10000,"items":{436541001:1,431000001:5,431000002:5,431000003:5},"material_cfg":226541101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1236541101,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236541101,"money":10000,"items":{},"material_cfg":236541001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1236541201,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236541201,"money":10000,"items":{},"material_cfg":236541101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1236542001,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236542001,"money":10000,"items":{436542001:1,431000001:5,431000002:5,431000003:5},"material_cfg":226542101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1236542101,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236542101,"money":10000,"items":{},"material_cfg":236542001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1236542201,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236542201,"money":10000,"items":{},"material_cfg":236542101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1236551001,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236551001,"money":10000,"items":{436551001:1,431000001:5,431000002:5,431000003:5},"material_cfg":226551101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1236551101,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236551101,"money":10000,"items":{},"material_cfg":236551001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1236551201,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236551201,"money":10000,"items":{},"material_cfg":236551101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1236552001,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236552001,"money":10000,"items":{436552001:1,431000001:5,431000002:5,431000003:5},"material_cfg":226552101,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1236552101,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236552101,"money":10000,"items":{},"material_cfg":236552001,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1236552201,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236552201,"money":10000,"items":{},"material_cfg":236552101,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1236561002,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236561002,"money":10000,"items":{436561002:1,431000001:5,431000002:5,431000003:5},"material_cfg":226561102,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1236561102,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236561102,"money":10000,"items":{},"material_cfg":236561002,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1236561202,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236561202,"money":10000,"items":{},"material_cfg":236561102,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1236562002,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236562002,"money":10000,"items":{436562002:1,431000001:5,431000002:5,431000003:5},"material_cfg":226562102,"material_level":20,"material_count":1,"upgrade":false}},
    {"rid":1236562102,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236562102,"money":10000,"items":{},"material_cfg":236562002,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1236562202,"element":"dd","color":"blue","cap":40,"props":[52,62,72],"spec":{"target":236562202,"money":10000,"items":{},"material_cfg":236562102,"material_level":40,"material_count":2,"upgrade":true}},
    {"rid":1242211001,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242211001,"money":20000,"items":{442211001:1,441000001:10,441000002:10,441000003:10},"material_cfg":232211201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1242211101,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242211101,"money":20000,"items":{},"material_cfg":242211001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1242211201,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242211201,"money":20000,"items":{},"material_cfg":242211101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1242211301,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242211301,"money":20000,"items":{},"material_cfg":242211201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1242212001,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242212001,"money":20000,"items":{442212001:1,441000001:10,441000002:10,441000003:10},"material_cfg":232212201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1242212101,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242212101,"money":20000,"items":{},"material_cfg":242212001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1242212201,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242212201,"money":20000,"items":{},"material_cfg":242212101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1242212301,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242212301,"money":20000,"items":{},"material_cfg":242212201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1242241001,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242241001,"money":20000,"items":{442241001:1,441000001:10,441000002:10,441000003:10},"material_cfg":232241201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1242241101,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242241101,"money":20000,"items":{},"material_cfg":242241001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1242241201,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242241201,"money":20000,"items":{},"material_cfg":242241101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1242241301,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242241301,"money":20000,"items":{},"material_cfg":242241201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1242242001,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242242001,"money":20000,"items":{442242001:1,441000001:10,441000002:10,441000003:10},"material_cfg":232242201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1242242101,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242242101,"money":20000,"items":{},"material_cfg":242242001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1242242201,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242242201,"money":20000,"items":{},"material_cfg":242242101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1242242301,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242242301,"money":20000,"items":{},"material_cfg":242242201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1242251001,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242251001,"money":20000,"items":{442251001:1,441000001:10,441000002:10,441000003:10},"material_cfg":232251201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1242251101,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242251101,"money":20000,"items":{},"material_cfg":242251001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1242251201,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242251201,"money":20000,"items":{},"material_cfg":242251101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1242251301,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242251301,"money":20000,"items":{},"material_cfg":242251201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1242252001,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242252001,"money":20000,"items":{442252001:1,441000001:10,441000002:10,441000003:10},"material_cfg":232252201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1242252101,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242252101,"money":20000,"items":{},"material_cfg":242252001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1242252201,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242252201,"money":20000,"items":{},"material_cfg":242252101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1242252301,"element":"hd","color":"purple","cap":70,"props":[153,93,63],"spec":{"target":242252301,"money":20000,"items":{},"material_cfg":242252201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243311001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243311001,"money":20000,"items":{443311001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233311201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243311101,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243311101,"money":20000,"items":{},"material_cfg":243311001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243311201,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243311201,"money":20000,"items":{},"material_cfg":243311101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243311301,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243311301,"money":20000,"items":{},"material_cfg":243311201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243312001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243312001,"money":20000,"items":{443312001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233312201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243312101,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243312101,"money":20000,"items":{},"material_cfg":243312001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243312201,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243312201,"money":20000,"items":{},"material_cfg":243312101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243312301,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243312301,"money":20000,"items":{},"material_cfg":243312201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243331001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243331001,"money":20000,"items":{443331001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233331201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243331101,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243331101,"money":20000,"items":{},"material_cfg":243331001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243331201,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243331201,"money":20000,"items":{},"material_cfg":243331101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243331301,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243331301,"money":20000,"items":{},"material_cfg":243331201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243332001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243332001,"money":20000,"items":{443332001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233332201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243332101,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243332101,"money":20000,"items":{},"material_cfg":243332001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243332201,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243332201,"money":20000,"items":{},"material_cfg":243332101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243332301,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243332301,"money":20000,"items":{},"material_cfg":243332201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243341001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243341001,"money":20000,"items":{443341001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233341201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243341101,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243341101,"money":20000,"items":{},"material_cfg":243341001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243341201,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243341201,"money":20000,"items":{},"material_cfg":243341101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243341301,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243341301,"money":20000,"items":{},"material_cfg":243341201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243342001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243342001,"money":20000,"items":{443342001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233342201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243342101,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243342101,"money":20000,"items":{},"material_cfg":243342001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243342201,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243342201,"money":20000,"items":{},"material_cfg":243342101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243342301,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243342301,"money":20000,"items":{},"material_cfg":243342201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243351001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243351001,"money":20000,"items":{443351001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233351201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243351101,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243351101,"money":20000,"items":{},"material_cfg":243351001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243351201,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243351201,"money":20000,"items":{},"material_cfg":243351101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243351301,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243351301,"money":20000,"items":{},"material_cfg":243351201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243352001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243352001,"money":20000,"items":{443352001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233352201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243352101,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243352101,"money":20000,"items":{},"material_cfg":243352001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243352201,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243352201,"money":20000,"items":{},"material_cfg":243352101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243352301,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243352301,"money":20000,"items":{},"material_cfg":243352201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243361001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243361001,"money":20000,"items":{443361001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233361201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243361101,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243361101,"money":20000,"items":{},"material_cfg":243361001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243361201,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243361201,"money":20000,"items":{},"material_cfg":243361101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243361301,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243361301,"money":20000,"items":{},"material_cfg":243361201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243362001,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243362001,"money":20000,"items":{443362001:1,441000001:10,441000002:10,441000003:10},"material_cfg":233362201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1243362101,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243362101,"money":20000,"items":{},"material_cfg":243362001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243362201,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243362201,"money":20000,"items":{},"material_cfg":243362101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1243362301,"element":"yl","color":"purple","cap":70,"props":[13,53,183],"spec":{"target":243362301,"money":20000,"items":{},"material_cfg":243362201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1244411001,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244411001,"money":20000,"items":{444411001:1,441000001:10,441000002:10,441000003:10},"material_cfg":234411201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1244411101,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244411101,"money":20000,"items":{},"material_cfg":244411001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1244411201,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244411201,"money":20000,"items":{},"material_cfg":244411101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1244411301,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244411301,"money":20000,"items":{},"material_cfg":244411201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1244412001,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244412001,"money":20000,"items":{444412001:1,441000001:10,441000002:10,441000003:10},"material_cfg":234412201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1244412101,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244412101,"money":20000,"items":{},"material_cfg":244412001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1244412201,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244412201,"money":20000,"items":{},"material_cfg":244412101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1244412301,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244412301,"money":20000,"items":{},"material_cfg":244412201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1244441001,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244441001,"money":20000,"items":{444441001:1,441000001:10,441000002:10,441000003:10},"material_cfg":234441201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1244441101,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244441101,"money":20000,"items":{},"material_cfg":244441001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1244441201,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244441201,"money":20000,"items":{},"material_cfg":244441101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1244441301,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244441301,"money":20000,"items":{},"material_cfg":244441201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1244442001,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244442001,"money":20000,"items":{444442001:1,441000001:10,441000002:10,441000003:10},"material_cfg":234442201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1244442101,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244442101,"money":20000,"items":{},"material_cfg":244442001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1244442201,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244442201,"money":20000,"items":{},"material_cfg":244442101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1244442301,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244442301,"money":20000,"items":{},"material_cfg":244442201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1244461001,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244461001,"money":20000,"items":{444461001:1,441000001:10,441000002:10,441000003:10},"material_cfg":234461201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1244461101,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244461101,"money":20000,"items":{},"material_cfg":244461001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1244461201,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244461201,"money":20000,"items":{},"material_cfg":244461101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1244461301,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244461301,"money":20000,"items":{},"material_cfg":244461201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1244462001,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244462001,"money":20000,"items":{444462001:1,441000001:10,441000002:10,441000003:10},"material_cfg":234462201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1244462101,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244462101,"money":20000,"items":{},"material_cfg":244462001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1244462201,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244462201,"money":20000,"items":{},"material_cfg":244462101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1244462301,"element":"gr","color":"purple","cap":70,"props":[83,93,193],"spec":{"target":244462301,"money":20000,"items":{},"material_cfg":244462201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245141001,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245141001,"money":20000,"items":{445141001:1,441000001:10,441000002:10,441000003:10},"material_cfg":235141201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1245141101,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245141101,"money":20000,"items":{},"material_cfg":245141001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245141201,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245141201,"money":20000,"items":{},"material_cfg":245141101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245141301,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245141301,"money":20000,"items":{},"material_cfg":245141201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245142001,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245142001,"money":20000,"items":{445142001:1,441000001:10,441000002:10,441000003:10},"material_cfg":235142201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1245142101,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245142101,"money":20000,"items":{},"material_cfg":245142001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245142201,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245142201,"money":20000,"items":{},"material_cfg":245142101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245142301,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245142301,"money":20000,"items":{},"material_cfg":245142201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245151001,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245151001,"money":20000,"items":{445151001:1,441000001:10,441000002:10,441000003:10},"material_cfg":235151201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1245151101,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245151101,"money":20000,"items":{},"material_cfg":245151001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245151201,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245151201,"money":20000,"items":{},"material_cfg":245151101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245151301,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245151301,"money":20000,"items":{},"material_cfg":245151201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245152001,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245152001,"money":20000,"items":{445152001:1,441000001:10,441000002:10,441000003:10},"material_cfg":235152201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1245152101,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245152101,"money":20000,"items":{},"material_cfg":245152001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245152201,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245152201,"money":20000,"items":{},"material_cfg":245152101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245152301,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245152301,"money":20000,"items":{},"material_cfg":245152201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245161001,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245161001,"money":20000,"items":{445161001:1,441000001:10,441000002:10,441000003:10},"material_cfg":235161201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1245161002,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245161002,"money":20000,"items":{445161002:1,441000001:10,441000002:10,441000003:10},"material_cfg":235161202,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1245161101,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245161101,"money":20000,"items":{},"material_cfg":245161001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245161102,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245161102,"money":20000,"items":{},"material_cfg":245161002,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245161201,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245161201,"money":20000,"items":{},"material_cfg":245161101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245161202,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245161202,"money":20000,"items":{},"material_cfg":245161102,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245161301,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245161301,"money":20000,"items":{},"material_cfg":245161201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245161302,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245161302,"money":20000,"items":{},"material_cfg":245161202,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245162001,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245162001,"money":20000,"items":{445162001:1,441000001:10,441000002:10,441000003:10},"material_cfg":235162201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1245162002,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245162002,"money":20000,"items":{445162002:1,441000001:10,441000002:10,441000003:10},"material_cfg":235162202,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1245162101,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245162101,"money":20000,"items":{},"material_cfg":245162001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245162102,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245162102,"money":20000,"items":{},"material_cfg":245162002,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245162201,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245162201,"money":20000,"items":{},"material_cfg":245162101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245162202,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245162202,"money":20000,"items":{},"material_cfg":245162102,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245162301,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245162301,"money":20000,"items":{},"material_cfg":245162201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1245162302,"element":"fj","color":"purple","cap":70,"props":[43,83,63],"spec":{"target":245162302,"money":20000,"items":{},"material_cfg":245162202,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246511001,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246511001,"money":20000,"items":{446511001:1,441000001:10,441000002:10,441000003:10},"material_cfg":236511201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1246511101,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246511101,"money":20000,"items":{},"material_cfg":246511001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246511201,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246511201,"money":20000,"items":{},"material_cfg":246511101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246511301,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246511301,"money":20000,"items":{},"material_cfg":246511201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246512001,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246512001,"money":20000,"items":{446512001:1,441000001:10,441000002:10,441000003:10},"material_cfg":236512201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1246512101,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246512101,"money":20000,"items":{},"material_cfg":246512001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246512201,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246512201,"money":20000,"items":{},"material_cfg":246512101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246512301,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246512301,"money":20000,"items":{},"material_cfg":246512201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246541001,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246541001,"money":20000,"items":{446541001:1,441000001:10,441000002:10,441000003:10},"material_cfg":236541201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1246541101,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246541101,"money":20000,"items":{},"material_cfg":246541001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246541201,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246541201,"money":20000,"items":{},"material_cfg":246541101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246541301,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246541301,"money":20000,"items":{},"material_cfg":246541201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246542001,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246542001,"money":20000,"items":{446542001:1,441000001:10,441000002:10,441000003:10},"material_cfg":236542201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1246542101,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246542101,"money":20000,"items":{},"material_cfg":246542001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246542201,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246542201,"money":20000,"items":{},"material_cfg":246542101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246542301,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246542301,"money":20000,"items":{},"material_cfg":246542201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246551001,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246551001,"money":20000,"items":{446551001:1,441000001:10,441000002:10,441000003:10},"material_cfg":236551201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1246551101,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246551101,"money":20000,"items":{},"material_cfg":246551001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246551201,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246551201,"money":20000,"items":{},"material_cfg":246551101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246551301,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246551301,"money":20000,"items":{},"material_cfg":246551201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246552001,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246552001,"money":20000,"items":{446552001:1,441000001:10,441000002:10,441000003:10},"material_cfg":236552201,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1246552101,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246552101,"money":20000,"items":{},"material_cfg":246552001,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246552201,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246552201,"money":20000,"items":{},"material_cfg":246552101,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246552301,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246552301,"money":20000,"items":{},"material_cfg":246552201,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246561002,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246561002,"money":20000,"items":{446561002:1,441000001:10,441000002:10,441000003:10},"material_cfg":236561202,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1246561102,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246561102,"money":20000,"items":{},"material_cfg":246561002,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246561202,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246561202,"money":20000,"items":{},"material_cfg":246561102,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246561302,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246561302,"money":20000,"items":{},"material_cfg":246561202,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246562002,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246562002,"money":20000,"items":{446562002:1,441000001:10,441000002:10,441000003:10},"material_cfg":236562202,"material_level":40,"material_count":1,"upgrade":false}},
    {"rid":1246562102,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246562102,"money":20000,"items":{},"material_cfg":246562002,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246562202,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246562202,"money":20000,"items":{},"material_cfg":246562102,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1246562302,"element":"dd","color":"purple","cap":70,"props":[53,63,73],"spec":{"target":246562302,"money":20000,"items":{},"material_cfg":246562202,"material_level":70,"material_count":2,"upgrade":true}},
    {"rid":1252211001,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252211001,"money":40000,"items":{452211001:1,451000001:20,451000002:20,451000003:20},"material_cfg":242211301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1252211101,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252211101,"money":40000,"items":{},"material_cfg":252211001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252211201,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252211201,"money":40000,"items":{},"material_cfg":252211101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252211301,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252211301,"money":40000,"items":{},"material_cfg":252211201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252211401,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252211401,"money":40000,"items":{},"material_cfg":252211301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252212001,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252212001,"money":40000,"items":{452212001:1,451000001:20,451000002:20,451000003:20},"material_cfg":242212301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1252212101,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252212101,"money":40000,"items":{},"material_cfg":252212001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252212201,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252212201,"money":40000,"items":{},"material_cfg":252212101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252212301,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252212301,"money":40000,"items":{},"material_cfg":252212201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252212401,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252212401,"money":40000,"items":{},"material_cfg":252212301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252241001,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252241001,"money":40000,"items":{452241001:1,451000001:20,451000002:20,451000003:20},"material_cfg":242241301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1252241101,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252241101,"money":40000,"items":{},"material_cfg":252241001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252241201,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252241201,"money":40000,"items":{},"material_cfg":252241101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252241301,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252241301,"money":40000,"items":{},"material_cfg":252241201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252241401,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252241401,"money":40000,"items":{},"material_cfg":252241301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252242001,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252242001,"money":40000,"items":{452242001:1,451000001:20,451000002:20,451000003:20},"material_cfg":242242301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1252242101,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252242101,"money":40000,"items":{},"material_cfg":252242001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252242201,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252242201,"money":40000,"items":{},"material_cfg":252242101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252242301,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252242301,"money":40000,"items":{},"material_cfg":252242201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252242401,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252242401,"money":40000,"items":{},"material_cfg":252242301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252251001,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252251001,"money":40000,"items":{452251001:1,451000001:20,451000002:20,451000003:20},"material_cfg":242251301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1252251101,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252251101,"money":40000,"items":{},"material_cfg":252251001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252251201,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252251201,"money":40000,"items":{},"material_cfg":252251101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252251301,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252251301,"money":40000,"items":{},"material_cfg":252251201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252251401,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252251401,"money":40000,"items":{},"material_cfg":252251301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252252001,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252252001,"money":40000,"items":{452252001:1,451000001:20,451000002:20,451000003:20},"material_cfg":242252301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1252252101,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252252101,"money":40000,"items":{},"material_cfg":252252001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252252201,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252252201,"money":40000,"items":{},"material_cfg":252252101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252252301,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252252301,"money":40000,"items":{},"material_cfg":252252201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1252252401,"element":"hd","color":"orange","cap":99,"props":[154,94,64],"spec":{"target":252252401,"money":40000,"items":{},"material_cfg":252252301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253311001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253311001,"money":40000,"items":{453311001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243311301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253311101,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253311101,"money":40000,"items":{},"material_cfg":253311001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253311201,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253311201,"money":40000,"items":{},"material_cfg":253311101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253311301,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253311301,"money":40000,"items":{},"material_cfg":253311201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253311401,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253311401,"money":40000,"items":{},"material_cfg":253311301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253312001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253312001,"money":40000,"items":{453312001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243312301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253312101,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253312101,"money":40000,"items":{},"material_cfg":253312001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253312201,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253312201,"money":40000,"items":{},"material_cfg":253312101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253312301,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253312301,"money":40000,"items":{},"material_cfg":253312201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253312401,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253312401,"money":40000,"items":{},"material_cfg":253312301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253331001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253331001,"money":40000,"items":{453331001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243331301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253331101,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253331101,"money":40000,"items":{},"material_cfg":253331001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253331201,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253331201,"money":40000,"items":{},"material_cfg":253331101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253331301,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253331301,"money":40000,"items":{},"material_cfg":253331201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253331401,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253331401,"money":40000,"items":{},"material_cfg":253331301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253332001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253332001,"money":40000,"items":{453332001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243332301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253332101,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253332101,"money":40000,"items":{},"material_cfg":253332001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253332201,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253332201,"money":40000,"items":{},"material_cfg":253332101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253332301,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253332301,"money":40000,"items":{},"material_cfg":253332201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253332401,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253332401,"money":40000,"items":{},"material_cfg":253332301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253341001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253341001,"money":40000,"items":{453341001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243341301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253341101,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253341101,"money":40000,"items":{},"material_cfg":253341001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253341201,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253341201,"money":40000,"items":{},"material_cfg":253341101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253341301,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253341301,"money":40000,"items":{},"material_cfg":253341201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253341401,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253341401,"money":40000,"items":{},"material_cfg":253341301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253342001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253342001,"money":40000,"items":{453342001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243342301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253342101,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253342101,"money":40000,"items":{},"material_cfg":253342001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253342201,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253342201,"money":40000,"items":{},"material_cfg":253342101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253342301,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253342301,"money":40000,"items":{},"material_cfg":253342201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253342401,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253342401,"money":40000,"items":{},"material_cfg":253342301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253351001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253351001,"money":40000,"items":{453351001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243351301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253351101,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253351101,"money":40000,"items":{},"material_cfg":253351001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253351201,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253351201,"money":40000,"items":{},"material_cfg":253351101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253351301,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253351301,"money":40000,"items":{},"material_cfg":253351201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253351401,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253351401,"money":40000,"items":{},"material_cfg":253351301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253352001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253352001,"money":40000,"items":{453352001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243352301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253352101,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253352101,"money":40000,"items":{},"material_cfg":253352001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253352201,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253352201,"money":40000,"items":{},"material_cfg":253352101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253352301,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253352301,"money":40000,"items":{},"material_cfg":253352201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253352401,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253352401,"money":40000,"items":{},"material_cfg":253352301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253361001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253361001,"money":40000,"items":{453361001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243361301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253361101,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253361101,"money":40000,"items":{},"material_cfg":253361001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253361201,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253361201,"money":40000,"items":{},"material_cfg":253361101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253361301,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253361301,"money":40000,"items":{},"material_cfg":253361201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253361401,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253361401,"money":40000,"items":{},"material_cfg":253361301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253362001,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253362001,"money":40000,"items":{453362001:1,451000001:20,451000002:20,451000003:20},"material_cfg":243362301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1253362101,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253362101,"money":40000,"items":{},"material_cfg":253362001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253362201,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253362201,"money":40000,"items":{},"material_cfg":253362101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253362301,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253362301,"money":40000,"items":{},"material_cfg":253362201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1253362401,"element":"yl","color":"orange","cap":99,"props":[14,54,184],"spec":{"target":253362401,"money":40000,"items":{},"material_cfg":253362301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254411001,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254411001,"money":40000,"items":{454411001:1,451000001:20,451000002:20,451000003:20},"material_cfg":244411301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1254411101,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254411101,"money":40000,"items":{},"material_cfg":254411001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254411201,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254411201,"money":40000,"items":{},"material_cfg":254411101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254411301,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254411301,"money":40000,"items":{},"material_cfg":254411201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254411401,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254411401,"money":40000,"items":{},"material_cfg":254411301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254412001,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254412001,"money":40000,"items":{454412001:1,451000001:20,451000002:20,451000003:20},"material_cfg":244412301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1254412101,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254412101,"money":40000,"items":{},"material_cfg":254412001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254412201,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254412201,"money":40000,"items":{},"material_cfg":254412101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254412301,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254412301,"money":40000,"items":{},"material_cfg":254412201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254412401,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254412401,"money":40000,"items":{},"material_cfg":254412301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254441001,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254441001,"money":40000,"items":{454441001:1,451000001:20,451000002:20,451000003:20},"material_cfg":244441301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1254441101,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254441101,"money":40000,"items":{},"material_cfg":254441001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254441201,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254441201,"money":40000,"items":{},"material_cfg":254441101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254441301,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254441301,"money":40000,"items":{},"material_cfg":254441201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254441401,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254441401,"money":40000,"items":{},"material_cfg":254441301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254442001,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254442001,"money":40000,"items":{454442001:1,451000001:20,451000002:20,451000003:20},"material_cfg":244442301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1254442101,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254442101,"money":40000,"items":{},"material_cfg":254442001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254442201,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254442201,"money":40000,"items":{},"material_cfg":254442101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254442301,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254442301,"money":40000,"items":{},"material_cfg":254442201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254442401,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254442401,"money":40000,"items":{},"material_cfg":254442301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254461001,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254461001,"money":40000,"items":{454461001:1,451000001:20,451000002:20,451000003:20},"material_cfg":244461301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1254461101,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254461101,"money":40000,"items":{},"material_cfg":254461001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254461201,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254461201,"money":40000,"items":{},"material_cfg":254461101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254461301,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254461301,"money":40000,"items":{},"material_cfg":254461201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254461401,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254461401,"money":40000,"items":{},"material_cfg":254461301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254462001,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254462001,"money":40000,"items":{454462001:1,451000001:20,451000002:20,451000003:20},"material_cfg":244462301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1254462101,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254462101,"money":40000,"items":{},"material_cfg":254462001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254462201,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254462201,"money":40000,"items":{},"material_cfg":254462101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254462301,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254462301,"money":40000,"items":{},"material_cfg":254462201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1254462401,"element":"gr","color":"orange","cap":99,"props":[84,94,194],"spec":{"target":254462401,"money":40000,"items":{},"material_cfg":254462301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255141001,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255141001,"money":40000,"items":{455141001:1,451000001:20,451000002:20,451000003:20},"material_cfg":245141301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1255141101,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255141101,"money":40000,"items":{},"material_cfg":255141001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255141201,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255141201,"money":40000,"items":{},"material_cfg":255141101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255141301,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255141301,"money":40000,"items":{},"material_cfg":255141201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255141401,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255141401,"money":40000,"items":{},"material_cfg":255141301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255142001,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255142001,"money":40000,"items":{455142001:1,451000001:20,451000002:20,451000003:20},"material_cfg":245142301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1255142101,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255142101,"money":40000,"items":{},"material_cfg":255142001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255142201,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255142201,"money":40000,"items":{},"material_cfg":255142101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255142301,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255142301,"money":40000,"items":{},"material_cfg":255142201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255142401,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255142401,"money":40000,"items":{},"material_cfg":255142301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255151001,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255151001,"money":40000,"items":{455151001:1,451000001:20,451000002:20,451000003:20},"material_cfg":245151301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1255151101,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255151101,"money":40000,"items":{},"material_cfg":255151001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255151201,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255151201,"money":40000,"items":{},"material_cfg":255151101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255151301,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255151301,"money":40000,"items":{},"material_cfg":255151201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255151401,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255151401,"money":40000,"items":{},"material_cfg":255151301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255152001,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255152001,"money":40000,"items":{455152001:1,451000001:20,451000002:20,451000003:20},"material_cfg":245152301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1255152101,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255152101,"money":40000,"items":{},"material_cfg":255152001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255152201,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255152201,"money":40000,"items":{},"material_cfg":255152101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255152301,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255152301,"money":40000,"items":{},"material_cfg":255152201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255152401,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255152401,"money":40000,"items":{},"material_cfg":255152301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255161001,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255161001,"money":40000,"items":{455161001:1,451000001:20,451000002:20,451000003:20},"material_cfg":245161301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1255161002,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255161002,"money":40000,"items":{455161002:1,451000001:20,451000002:20,451000003:20},"material_cfg":245161302,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1255161101,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255161101,"money":40000,"items":{},"material_cfg":255161001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255161102,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255161102,"money":40000,"items":{},"material_cfg":255161002,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255161201,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255161201,"money":40000,"items":{},"material_cfg":255161101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255161202,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255161202,"money":40000,"items":{},"material_cfg":255161102,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255161301,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255161301,"money":40000,"items":{},"material_cfg":255161201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255161302,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255161302,"money":40000,"items":{},"material_cfg":255161202,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255161401,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255161401,"money":40000,"items":{},"material_cfg":255161301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255161402,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255161402,"money":40000,"items":{},"material_cfg":255161302,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255162001,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255162001,"money":40000,"items":{455162001:1,451000001:20,451000002:20,451000003:20},"material_cfg":245162301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1255162002,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255162002,"money":40000,"items":{455162002:1,451000001:20,451000002:20,451000003:20},"material_cfg":245162302,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1255162101,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255162101,"money":40000,"items":{},"material_cfg":255162001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255162102,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255162102,"money":40000,"items":{},"material_cfg":255162002,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255162201,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255162201,"money":40000,"items":{},"material_cfg":255162101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255162202,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255162202,"money":40000,"items":{},"material_cfg":255162102,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255162301,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255162301,"money":40000,"items":{},"material_cfg":255162201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255162302,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255162302,"money":40000,"items":{},"material_cfg":255162202,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255162401,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255162401,"money":40000,"items":{},"material_cfg":255162301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1255162402,"element":"fj","color":"orange","cap":99,"props":[44,84,64],"spec":{"target":255162402,"money":40000,"items":{},"material_cfg":255162302,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256511001,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256511001,"money":40000,"items":{456511001:1,451000001:20,451000002:20,451000003:20},"material_cfg":246511301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1256511101,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256511101,"money":40000,"items":{},"material_cfg":256511001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256511201,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256511201,"money":40000,"items":{},"material_cfg":256511101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256511301,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256511301,"money":40000,"items":{},"material_cfg":256511201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256511401,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256511401,"money":40000,"items":{},"material_cfg":256511301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256512001,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256512001,"money":40000,"items":{456512001:1,451000001:20,451000002:20,451000003:20},"material_cfg":246512301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1256512101,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256512101,"money":40000,"items":{},"material_cfg":256512001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256512201,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256512201,"money":40000,"items":{},"material_cfg":256512101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256512301,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256512301,"money":40000,"items":{},"material_cfg":256512201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256512401,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256512401,"money":40000,"items":{},"material_cfg":256512301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256541001,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256541001,"money":40000,"items":{456541001:1,451000001:20,451000002:20,451000003:20},"material_cfg":246541301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1256541101,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256541101,"money":40000,"items":{},"material_cfg":256541001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256541201,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256541201,"money":40000,"items":{},"material_cfg":256541101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256541301,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256541301,"money":40000,"items":{},"material_cfg":256541201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256541401,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256541401,"money":40000,"items":{},"material_cfg":256541301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256542001,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256542001,"money":40000,"items":{456542001:1,451000001:20,451000002:20,451000003:20},"material_cfg":246542301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1256542101,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256542101,"money":40000,"items":{},"material_cfg":256542001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256542201,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256542201,"money":40000,"items":{},"material_cfg":256542101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256542301,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256542301,"money":40000,"items":{},"material_cfg":256542201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256542401,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256542401,"money":40000,"items":{},"material_cfg":256542301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256551001,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256551001,"money":40000,"items":{456551001:1,451000001:20,451000002:20,451000003:20},"material_cfg":246551301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1256551101,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256551101,"money":40000,"items":{},"material_cfg":256551001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256551201,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256551201,"money":40000,"items":{},"material_cfg":256551101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256551301,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256551301,"money":40000,"items":{},"material_cfg":256551201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256551401,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256551401,"money":40000,"items":{},"material_cfg":256551301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256552001,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256552001,"money":40000,"items":{456552001:1,451000001:20,451000002:20,451000003:20},"material_cfg":246552301,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1256552101,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256552101,"money":40000,"items":{},"material_cfg":256552001,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256552201,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256552201,"money":40000,"items":{},"material_cfg":256552101,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256552301,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256552301,"money":40000,"items":{},"material_cfg":256552201,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256552401,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256552401,"money":40000,"items":{},"material_cfg":256552301,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256561002,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256561002,"money":40000,"items":{456561002:1,451000001:20,451000002:20,451000003:20},"material_cfg":246561302,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1256561102,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256561102,"money":40000,"items":{},"material_cfg":256561002,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256561202,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256561202,"money":40000,"items":{},"material_cfg":256561102,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256561302,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256561302,"money":40000,"items":{},"material_cfg":256561202,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256561402,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256561402,"money":40000,"items":{},"material_cfg":256561302,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256562002,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256562002,"money":40000,"items":{456562002:1,451000001:20,451000002:20,451000003:20},"material_cfg":246562302,"material_level":70,"material_count":1,"upgrade":false}},
    {"rid":1256562102,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256562102,"money":40000,"items":{},"material_cfg":256562002,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256562202,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256562202,"money":40000,"items":{},"material_cfg":256562102,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256562302,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256562302,"money":40000,"items":{},"material_cfg":256562202,"material_level":99,"material_count":2,"upgrade":true}},
    {"rid":1256562402,"element":"dd","color":"orange","cap":99,"props":[54,64,74],"spec":{"target":256562402,"money":40000,"items":{},"material_cfg":256562302,"material_level":99,"material_count":2,"upgrade":true}}
]
const GB_SLOTS={"yl":{"card_id":131101001,"name":"科罗拉多号","slot":1,"level":50,"rule":{"level_req":10,"round":5,"type":"yl"},"level_max":60},"fj":{"card_id":135102001,"name":"凤翔号","slot":0,"level":50,"rule":{"level_req":1,"round":4,"type":"fj"},"level_max":60},"dd":{"card_id":131101001,"name":"科罗拉多号","slot":3,"level":50,"rule":{"level_req":45,"round":7,"type":"dd"},"level_max":60},"hd":{"card_id":132201101,"name":"法国·布干维尔号+1","slot":0,"level":50,"rule":{"level_req":1,"round":4,"type":"hd"},"level_max":65},"gr":{"card_id":134401101,"name":"格里德利号+1","slot":0,"level":50,"rule":{"level_req":1,"round":4,"type":"gr"},"level_max":65}}
var gb_failed: bool=false
func _initialize() -> void:
    call_deferred("_run")
func gb_need(ok: bool,tag: String,details: Variant=null) -> bool:
    if not ok:
        gb_failed=true
        print("A11O8GB_WITNESS "+JSON.stringify({"stage":tag,"detail":details}))
        push_error("A11O8GB_CHECK_FAIL "+tag)
        quit(2)
    return ok
func gb_stock(snap: Dictionary) -> Dictionary:
    var out: Dictionary={}
    for item in snap["m_other_item_set"]["m_items"]:
        out[int(item["m_item_id"])]=int(item["m_quantity"])
    return out
func gb_gear(iid: int,cfg: int,lv: int) -> Dictionary:
    # Fixture material uses source default properties, not a guessed quality.
    var cat: RefCounted=CatalogScript.new()
    var info: Dictionary=cat.call("config","Fabaos",cfg)
    var g: Dictionary={"m_fabao_inst_id":iid,"m_fabao_id":cfg,"m_level":lv,"m_enchant_level":0,"m_enchant_exp":0}
    for i in range(1,4):
        var prop: String="enchant_prop_id"+str(i)
        g["m_"+prop]=int(info.get(prop,-1))
    return g
func gb_begin(gate: RefCounted,r: Dictionary,p: Dictionary,tx: String) -> Dictionary:
    return gate.call("begin",tx,1059,122,p,int(r["generation"]),str(r["token"]),60000)
func gb_case(row: Dictionary,equipped: bool) -> bool:
    var rid: int=int(row["rid"])
    var mode: String="EQUIPPED" if equipped else "BAG"
    var tag: String=mode+" "+str(rid)
    var spec: Dictionary=row["spec"]
    var target: int=int(spec["target"])
    var cap: int=int(row["cap"])
    print("A11O8GB_CASE_BEGIN "+tag)
    var cat: RefCounted=CatalogScript.new()
    var cfg: Dictionary=cat.call("config","Fabaos",target)
    var props: Array=[]
    for i in range(1,4): props.append(int(cfg.get("enchant_prop_id"+str(i),-1)))
    if not gb_need(not cfg.is_empty() and cfg.get("element_type")==row["element"] and cfg.get("color")==row["color"] and int(cfg.get("lvlimit",0))==cap and props==row["props"],tag+" SOURCE_TARGET",cfg): return false
    var genesis: Dictionary=fixture()
    var snap: Dictionary=genesis["snapshot"]
    snap["m_money"]=int(spec["money"])+12345
    snap["m_card_set"]["m_cards"][0]["m_level"]=50
    var dest: Dictionary=GB_SLOTS[row["element"]]
    var target_slot: int=int(dest["slot"])
    var host_id: int=3
    if equipped:
        var card_cfg: Dictionary=cat.call("config","Cards",int(dest["card_id"]))
        var desc: Dictionary=cat.call("config","CardDesc",int(dest["card_id"]))
        var rule: Dictionary=desc.get("slotList",{}).get("$n:"+str(target_slot+1),{})
        if not gb_need(not card_cfg.is_empty() and int(card_cfg.get("level_max",0))>=50 and rule.get("type")==row["element"] and int(rule.get("level_req",999))<=50,tag+" SLOT_SOURCE",rule): return false
        snap["m_card_set"]["m_cards"].append({"m_card_id":int(dest["card_id"]),"m_card_inst_id":host_id,"m_level":50,"m_NowHp":9,"m_slots":[]})
    var ids: Array=[]
    for i in range(int(spec["material_count"])):
        var iid: int=301+i
        var g: Dictionary=gb_gear(iid,int(spec["material_cfg"]),int(spec["material_level"]))
        if equipped and i==int(spec["material_count"])-1:
            snap["m_card_set"]["m_cards"][2]["m_slots"].append({"m_slot_idx":target_slot,"m_fabao":g})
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
        # First material is in the bag for all authorized equipped cases.
        for item in low["m_fabao_set"]["m_fabaos"]:
            if int(item["m_fabao_inst_id"])==int(ids[0]): item["m_level"]=int(spec["material_level"])-1
        var bad_level: Dictionary=GBReplay.new().call("_make_plan",low,p)
        if not gb_need(not bad_level.get("ok",true) and bad_level.get("reason")=="MAKE_MATERIAL_CONFIG_OR_LEVEL",tag+" LEVEL",bad_level): return false
    if ids.size()==2:
        var dupe: Dictionary=make_packet(rid,[ids[0],ids[0]],target_slot if equipped else 200,host_id if equipped else 0)
        var bad_id: Dictionary=GBReplay.new().call("_make_plan",snap,dupe)
        if not gb_need(not bad_id.get("ok",true) and bad_id.get("reason")=="MAKE_MATERIAL_ID",tag+" DUPLICATE_MATERIAL",bad_id): return false
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var path: String=temp.replace("\\","/").path_join("JN_A11O7B_O8GB_%d_%s_%d_%d"%[OS.get_process_id(),mode,rid,Time.get_ticks_usec()])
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
    var t: Dictionary=gb_begin(gate,r,p,"o8gb:bad")
    if not gb_need(packet_is(t,1059,p,1),tag+" BAD_PENDING",t): return false
    var invalid_gain: Dictionary=make_gain(target,401,cap+1)
    var bad_body: Dictionary=make_long(invalid_gain,target_slot,host_id,returns) if equipped else invalid_gain
    var denied: Dictionary=make_answer(gate,t,code,bad_body)
    if not gb_need(not denied.get("ok",true) and not gate.call("has_pending") and stable(j,r,1),tag+" BAD_CAP_ATOMIC",denied): return false
    t=gb_begin(gate,r,p,"o8gb:valid")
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
    if equipped: state=state and int(final["m_card_set"]["m_cards"][2]["m_NowHp"])==9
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
    var already: Dictionary=gb_begin(fresh,after,p,"o8gb:valid")
    if not gb_need(not already.get("ok",true) and already.get("reason")=="REQUEST_ID_ALREADY_COMMITTED" and not fresh.call("has_pending") and gate.call("close_session") and fresh.call("close_session") and stable(j,after,2),tag+" DUPLICATE_FENCE",already): return false
    fresh=null;reopen=null;gate=null;j=null
    var files: PackedStringArray=DirAccess.get_files_at(path)
    var exact_files: Array=["ISOLATED_ONLY.txt","commit_000001.json","commit_000002.json"]
    if not gb_need(files.size()==3 and DirAccess.get_directories_at(path).is_empty(),tag+" CLEANUP_FILESET",files): return false
    for f in files:
        if not gb_need(exact_files.has(f) and DirAccess.remove_absolute(path.path_join(f))==OK,tag+" CLEANUP_FILE",f): return false
    if not gb_need(DirAccess.remove_absolute(path)==OK,tag+" CLEANUP_DIR",path): return false
    print("A11O8GB_CASE_PASS "+tag)
    return true
func _run() -> void:
    var args: PackedStringArray=OS.get_cmdline_user_args()
    if not gb_need(args.size()==2 and args[0].begins_with("--o8gb-element=") and args[1].begins_with("--o8gb-color="),"BATCH_ARG",args): return
    var element: String=args[0].trim_prefix("--o8gb-element=")
    var color: String=args[1].trim_prefix("--o8gb-color=")
    if not gb_need(GB_SLOTS.has(element),"ELEMENT_RANGE",element): return
    if not gb_need(color in ["green","blue","purple","orange"],"COLOR_RANGE",color): return
    var bag_n: int=0
    var equip_n: int=0
    for row in GB_CASES:
        if row["color"]!=color or row["element"]!=element: continue
        if not gb_case(row,false): return
        bag_n+=1
        await process_frame
        if row["spec"]["upgrade"]:
            if not gb_case(row,true): return
            equip_n+=1
            await process_frame
    print("A11O8GB_FAMILY_SMOKE_PASS element=%s color=%s bag=%d equipped=%d master_blocked=14"%[element,color,bag_n,equip_n])
    quit(0)
