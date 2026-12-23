extends "res://scripts/original_brain/a11o8e_make_item_smoke.gd"
# Test-only source witnesses generated from original Recipes/Fabaos/Items.
# Each case gets its own isolated journal. No player/UI/network attachment.
const GAReplay=preload("res://scripts/original_brain/original_equipment_resource_replay_stage87b.gd")
const GA_CASES=[
    {"rid":1221111001,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{421000001:5,421000002:5,421000003:5,421000004:5,421111001:1},"material_cfg":0,"material_count":0,"material_level":0,"money":5000,"target":221111001,"upgrade":false}},
    {"rid":1221111101,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{},"material_cfg":221111001,"material_count":2,"material_level":20,"money":5000,"target":221111101,"upgrade":true}},
    {"rid":1221112001,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{421000001:5,421000002:5,421000003:5,421000004:5,421112001:1},"material_cfg":0,"material_count":0,"material_level":0,"money":5000,"target":221112001,"upgrade":false}},
    {"rid":1221112101,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{},"material_cfg":221112001,"material_count":2,"material_level":20,"money":5000,"target":221112101,"upgrade":true}},
    {"rid":1221121001,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{421000001:5,421000002:5,421000003:5,421000004:5,421121001:1},"material_cfg":0,"material_count":0,"material_level":0,"money":5000,"target":221121001,"upgrade":false}},
    {"rid":1221121101,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{},"material_cfg":221121001,"material_count":2,"material_level":20,"money":5000,"target":221121101,"upgrade":true}},
    {"rid":1221122001,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{421000001:5,421000002:5,421000003:5,421000004:5,421122001:1},"material_cfg":0,"material_count":0,"material_level":0,"money":5000,"target":221122001,"upgrade":false}},
    {"rid":1221122101,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{},"material_cfg":221122001,"material_count":2,"material_level":20,"money":5000,"target":221122101,"upgrade":true}},
    {"rid":1221131001,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{421000001:5,421000002:5,421000003:5,421000004:5,421131001:1},"material_cfg":0,"material_count":0,"material_level":0,"money":5000,"target":221131001,"upgrade":false}},
    {"rid":1221131101,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{},"material_cfg":221131001,"material_count":2,"material_level":20,"money":5000,"target":221131101,"upgrade":true}},
    {"rid":1221132001,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{421000001:5,421000002:5,421000003:5,421000004:5,421132001:1},"material_cfg":0,"material_count":0,"material_level":0,"money":5000,"target":221132001,"upgrade":false}},
    {"rid":1221132101,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{},"material_cfg":221132001,"material_count":2,"material_level":20,"money":5000,"target":221132101,"upgrade":true}},
    {"rid":1221141001,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{421000001:5,421000002:5,421000003:5,421000004:5,421141001:1},"material_cfg":0,"material_count":0,"material_level":0,"money":5000,"target":221141001,"upgrade":false}},
    {"rid":1221141101,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{},"material_cfg":221141001,"material_count":2,"material_level":20,"money":5000,"target":221141101,"upgrade":true}},
    {"rid":1221142001,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{421000001:5,421000002:5,421000003:5,421000004:5,421142001:1},"material_cfg":0,"material_count":0,"material_level":0,"money":5000,"target":221142001,"upgrade":false}},
    {"rid":1221142101,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{},"material_cfg":221142001,"material_count":2,"material_level":20,"money":5000,"target":221142101,"upgrade":true}},
    {"rid":1221161001,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{421000001:5,421000002:5,421000003:5,421000004:5,421161001:1},"material_cfg":0,"material_count":0,"material_level":0,"money":5000,"target":221161001,"upgrade":false}},
    {"rid":1221161101,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{},"material_cfg":221161001,"material_count":2,"material_level":20,"money":5000,"target":221161101,"upgrade":true}},
    {"rid":1221162001,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{421000001:5,421000002:5,421000003:5,421000004:5,421162001:1},"material_cfg":0,"material_count":0,"material_level":0,"money":5000,"target":221162001,"upgrade":false}},
    {"rid":1221162101,"color":"green","cap":20,"props":[151,31,51],"spec":{"items":{},"material_cfg":221162001,"material_count":2,"material_level":20,"money":5000,"target":221162101,"upgrade":true}},
    {"rid":1231111001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431111001:1},"material_cfg":221111101,"material_count":1,"material_level":20,"money":10000,"target":231111001,"upgrade":false}},
    {"rid":1231111101,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231111001,"material_count":2,"material_level":40,"money":10000,"target":231111101,"upgrade":true}},
    {"rid":1231111201,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231111101,"material_count":2,"material_level":40,"money":10000,"target":231111201,"upgrade":true}},
    {"rid":1231112001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431112001:1},"material_cfg":221112101,"material_count":1,"material_level":20,"money":10000,"target":231112001,"upgrade":false}},
    {"rid":1231112101,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231112001,"material_count":2,"material_level":40,"money":10000,"target":231112101,"upgrade":true}},
    {"rid":1231112201,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231112101,"material_count":2,"material_level":40,"money":10000,"target":231112201,"upgrade":true}},
    {"rid":1231121001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431121001:1},"material_cfg":221121101,"material_count":1,"material_level":20,"money":10000,"target":231121001,"upgrade":false}},
    {"rid":1231121101,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231121001,"material_count":2,"material_level":40,"money":10000,"target":231121101,"upgrade":true}},
    {"rid":1231121201,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231121101,"material_count":2,"material_level":40,"money":10000,"target":231121201,"upgrade":true}},
    {"rid":1231122001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431122001:1},"material_cfg":221122101,"material_count":1,"material_level":20,"money":10000,"target":231122001,"upgrade":false}},
    {"rid":1231122101,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231122001,"material_count":2,"material_level":40,"money":10000,"target":231122101,"upgrade":true}},
    {"rid":1231122201,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231122101,"material_count":2,"material_level":40,"money":10000,"target":231122201,"upgrade":true}},
    {"rid":1231131001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431131001:1},"material_cfg":221131101,"material_count":1,"material_level":20,"money":10000,"target":231131001,"upgrade":false}},
    {"rid":1231131101,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231131001,"material_count":2,"material_level":40,"money":10000,"target":231131101,"upgrade":true}},
    {"rid":1231131201,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231131101,"material_count":2,"material_level":40,"money":10000,"target":231131201,"upgrade":true}},
    {"rid":1231132001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431132001:1},"material_cfg":221132101,"material_count":1,"material_level":20,"money":10000,"target":231132001,"upgrade":false}},
    {"rid":1231132101,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231132001,"material_count":2,"material_level":40,"money":10000,"target":231132101,"upgrade":true}},
    {"rid":1231132201,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231132101,"material_count":2,"material_level":40,"money":10000,"target":231132201,"upgrade":true}},
    {"rid":1231141001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431141001:1},"material_cfg":221141101,"material_count":1,"material_level":20,"money":10000,"target":231141001,"upgrade":false}},
    {"rid":1231141101,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231141001,"material_count":2,"material_level":40,"money":10000,"target":231141101,"upgrade":true}},
    {"rid":1231141201,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231141101,"material_count":2,"material_level":40,"money":10000,"target":231141201,"upgrade":true}},
    {"rid":1231142001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431142001:1},"material_cfg":221142101,"material_count":1,"material_level":20,"money":10000,"target":231142001,"upgrade":false}},
    {"rid":1231142101,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231142001,"material_count":2,"material_level":40,"money":10000,"target":231142101,"upgrade":true}},
    {"rid":1231142201,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231142101,"material_count":2,"material_level":40,"money":10000,"target":231142201,"upgrade":true}},
    {"rid":1231161001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431161001:1},"material_cfg":221161101,"material_count":1,"material_level":20,"money":10000,"target":231161001,"upgrade":false}},
    {"rid":1231161101,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231161001,"material_count":2,"material_level":40,"money":10000,"target":231161101,"upgrade":true}},
    {"rid":1231161201,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231161101,"material_count":2,"material_level":40,"money":10000,"target":231161201,"upgrade":true}},
    {"rid":1231162001,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{431000001:5,431000002:5,431000003:5,431162001:1},"material_cfg":221162101,"material_count":1,"material_level":20,"money":10000,"target":231162001,"upgrade":false}},
    {"rid":1231162101,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231162001,"material_count":2,"material_level":40,"money":10000,"target":231162101,"upgrade":true}},
    {"rid":1231162201,"color":"blue","cap":40,"props":[152,32,52],"spec":{"items":{},"material_cfg":231162101,"material_count":2,"material_level":40,"money":10000,"target":231162201,"upgrade":true}},
    {"rid":1241111001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441111001:1},"material_cfg":231111201,"material_count":1,"material_level":40,"money":20000,"target":241111001,"upgrade":false}},
    {"rid":1241111101,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241111001,"material_count":2,"material_level":70,"money":20000,"target":241111101,"upgrade":true}},
    {"rid":1241111201,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241111101,"material_count":2,"material_level":70,"money":20000,"target":241111201,"upgrade":true}},
    {"rid":1241111301,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241111201,"material_count":2,"material_level":70,"money":20000,"target":241111301,"upgrade":true}},
    {"rid":1241112001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441112001:1},"material_cfg":231112201,"material_count":1,"material_level":40,"money":20000,"target":241112001,"upgrade":false}},
    {"rid":1241112101,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241112001,"material_count":2,"material_level":70,"money":20000,"target":241112101,"upgrade":true}},
    {"rid":1241112201,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241112101,"material_count":2,"material_level":70,"money":20000,"target":241112201,"upgrade":true}},
    {"rid":1241112301,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241112201,"material_count":2,"material_level":70,"money":20000,"target":241112301,"upgrade":true}},
    {"rid":1241121001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441121001:1},"material_cfg":231121201,"material_count":1,"material_level":40,"money":20000,"target":241121001,"upgrade":false}},
    {"rid":1241121101,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241121001,"material_count":2,"material_level":70,"money":20000,"target":241121101,"upgrade":true}},
    {"rid":1241121201,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241121101,"material_count":2,"material_level":70,"money":20000,"target":241121201,"upgrade":true}},
    {"rid":1241121301,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241121201,"material_count":2,"material_level":70,"money":20000,"target":241121301,"upgrade":true}},
    {"rid":1241122001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441122001:1},"material_cfg":231122201,"material_count":1,"material_level":40,"money":20000,"target":241122001,"upgrade":false}},
    {"rid":1241122101,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241122001,"material_count":2,"material_level":70,"money":20000,"target":241122101,"upgrade":true}},
    {"rid":1241122201,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241122101,"material_count":2,"material_level":70,"money":20000,"target":241122201,"upgrade":true}},
    {"rid":1241122301,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241122201,"material_count":2,"material_level":70,"money":20000,"target":241122301,"upgrade":true}},
    {"rid":1241131001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441131001:1},"material_cfg":231131201,"material_count":1,"material_level":40,"money":20000,"target":241131001,"upgrade":false}},
    {"rid":1241131101,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241131001,"material_count":2,"material_level":70,"money":20000,"target":241131101,"upgrade":true}},
    {"rid":1241131201,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241131101,"material_count":2,"material_level":70,"money":20000,"target":241131201,"upgrade":true}},
    {"rid":1241131301,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241131201,"material_count":2,"material_level":70,"money":20000,"target":241131301,"upgrade":true}},
    {"rid":1241132001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441132001:1},"material_cfg":231132201,"material_count":1,"material_level":40,"money":20000,"target":241132001,"upgrade":false}},
    {"rid":1241132101,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241132001,"material_count":2,"material_level":70,"money":20000,"target":241132101,"upgrade":true}},
    {"rid":1241132201,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241132101,"material_count":2,"material_level":70,"money":20000,"target":241132201,"upgrade":true}},
    {"rid":1241132301,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241132201,"material_count":2,"material_level":70,"money":20000,"target":241132301,"upgrade":true}},
    {"rid":1241141001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441141001:1},"material_cfg":231141201,"material_count":1,"material_level":40,"money":20000,"target":241141001,"upgrade":false}},
    {"rid":1241141101,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241141001,"material_count":2,"material_level":70,"money":20000,"target":241141101,"upgrade":true}},
    {"rid":1241141201,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241141101,"material_count":2,"material_level":70,"money":20000,"target":241141201,"upgrade":true}},
    {"rid":1241141301,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241141201,"material_count":2,"material_level":70,"money":20000,"target":241141301,"upgrade":true}},
    {"rid":1241142001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441142001:1},"material_cfg":231142201,"material_count":1,"material_level":40,"money":20000,"target":241142001,"upgrade":false}},
    {"rid":1241142101,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241142001,"material_count":2,"material_level":70,"money":20000,"target":241142101,"upgrade":true}},
    {"rid":1241142201,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241142101,"material_count":2,"material_level":70,"money":20000,"target":241142201,"upgrade":true}},
    {"rid":1241142301,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241142201,"material_count":2,"material_level":70,"money":20000,"target":241142301,"upgrade":true}},
    {"rid":1241161001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441161001:1},"material_cfg":231161201,"material_count":1,"material_level":40,"money":20000,"target":241161001,"upgrade":false}},
    {"rid":1241161101,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241161001,"material_count":2,"material_level":70,"money":20000,"target":241161101,"upgrade":true}},
    {"rid":1241161201,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241161101,"material_count":2,"material_level":70,"money":20000,"target":241161201,"upgrade":true}},
    {"rid":1241161301,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241161201,"material_count":2,"material_level":70,"money":20000,"target":241161301,"upgrade":true}},
    {"rid":1241162001,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{441000001:10,441000002:10,441000003:10,441162001:1},"material_cfg":231162201,"material_count":1,"material_level":40,"money":20000,"target":241162001,"upgrade":false}},
    {"rid":1241162101,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241162001,"material_count":2,"material_level":70,"money":20000,"target":241162101,"upgrade":true}},
    {"rid":1241162201,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241162101,"material_count":2,"material_level":70,"money":20000,"target":241162201,"upgrade":true}},
    {"rid":1241162301,"color":"purple","cap":70,"props":[153,33,53],"spec":{"items":{},"material_cfg":241162201,"material_count":2,"material_level":70,"money":20000,"target":241162301,"upgrade":true}},
    {"rid":1251111001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451111001:1},"material_cfg":241111301,"material_count":1,"material_level":70,"money":40000,"target":251111001,"upgrade":false}},
    {"rid":1251111101,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251111001,"material_count":2,"material_level":99,"money":40000,"target":251111101,"upgrade":true}},
    {"rid":1251111201,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251111101,"material_count":2,"material_level":99,"money":40000,"target":251111201,"upgrade":true}},
    {"rid":1251111301,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251111201,"material_count":2,"material_level":99,"money":40000,"target":251111301,"upgrade":true}},
    {"rid":1251111401,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251111301,"material_count":2,"material_level":99,"money":40000,"target":251111401,"upgrade":true}},
    {"rid":1251112001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451112001:1},"material_cfg":241112301,"material_count":1,"material_level":70,"money":40000,"target":251112001,"upgrade":false}},
    {"rid":1251112101,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251112001,"material_count":2,"material_level":99,"money":40000,"target":251112101,"upgrade":true}},
    {"rid":1251112201,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251112101,"material_count":2,"material_level":99,"money":40000,"target":251112201,"upgrade":true}},
    {"rid":1251112301,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251112201,"material_count":2,"material_level":99,"money":40000,"target":251112301,"upgrade":true}},
    {"rid":1251112401,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251112301,"material_count":2,"material_level":99,"money":40000,"target":251112401,"upgrade":true}},
    {"rid":1251121001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451121001:1},"material_cfg":241121301,"material_count":1,"material_level":70,"money":40000,"target":251121001,"upgrade":false}},
    {"rid":1251121101,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251121001,"material_count":2,"material_level":99,"money":40000,"target":251121101,"upgrade":true}},
    {"rid":1251121201,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251121101,"material_count":2,"material_level":99,"money":40000,"target":251121201,"upgrade":true}},
    {"rid":1251121301,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251121201,"material_count":2,"material_level":99,"money":40000,"target":251121301,"upgrade":true}},
    {"rid":1251121401,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251121301,"material_count":2,"material_level":99,"money":40000,"target":251121401,"upgrade":true}},
    {"rid":1251122001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451122001:1},"material_cfg":241122301,"material_count":1,"material_level":70,"money":40000,"target":251122001,"upgrade":false}},
    {"rid":1251122101,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251122001,"material_count":2,"material_level":99,"money":40000,"target":251122101,"upgrade":true}},
    {"rid":1251122201,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251122101,"material_count":2,"material_level":99,"money":40000,"target":251122201,"upgrade":true}},
    {"rid":1251122301,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251122201,"material_count":2,"material_level":99,"money":40000,"target":251122301,"upgrade":true}},
    {"rid":1251122401,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251122301,"material_count":2,"material_level":99,"money":40000,"target":251122401,"upgrade":true}},
    {"rid":1251131001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451131001:1},"material_cfg":241131301,"material_count":1,"material_level":70,"money":40000,"target":251131001,"upgrade":false}},
    {"rid":1251131101,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251131001,"material_count":2,"material_level":99,"money":40000,"target":251131101,"upgrade":true}},
    {"rid":1251131201,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251131101,"material_count":2,"material_level":99,"money":40000,"target":251131201,"upgrade":true}},
    {"rid":1251131301,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251131201,"material_count":2,"material_level":99,"money":40000,"target":251131301,"upgrade":true}},
    {"rid":1251131401,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251131301,"material_count":2,"material_level":99,"money":40000,"target":251131401,"upgrade":true}},
    {"rid":1251132001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451132001:1},"material_cfg":241132301,"material_count":1,"material_level":70,"money":40000,"target":251132001,"upgrade":false}},
    {"rid":1251132101,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251132001,"material_count":2,"material_level":99,"money":40000,"target":251132101,"upgrade":true}},
    {"rid":1251132201,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251132101,"material_count":2,"material_level":99,"money":40000,"target":251132201,"upgrade":true}},
    {"rid":1251132301,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251132201,"material_count":2,"material_level":99,"money":40000,"target":251132301,"upgrade":true}},
    {"rid":1251132401,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251132301,"material_count":2,"material_level":99,"money":40000,"target":251132401,"upgrade":true}},
    {"rid":1251141001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451141001:1},"material_cfg":241141301,"material_count":1,"material_level":70,"money":40000,"target":251141001,"upgrade":false}},
    {"rid":1251141101,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251141001,"material_count":2,"material_level":99,"money":40000,"target":251141101,"upgrade":true}},
    {"rid":1251141201,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251141101,"material_count":2,"material_level":99,"money":40000,"target":251141201,"upgrade":true}},
    {"rid":1251141301,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251141201,"material_count":2,"material_level":99,"money":40000,"target":251141301,"upgrade":true}},
    {"rid":1251141401,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251141301,"material_count":2,"material_level":99,"money":40000,"target":251141401,"upgrade":true}},
    {"rid":1251142001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451142001:1},"material_cfg":241142301,"material_count":1,"material_level":70,"money":40000,"target":251142001,"upgrade":false}},
    {"rid":1251142101,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251142001,"material_count":2,"material_level":99,"money":40000,"target":251142101,"upgrade":true}},
    {"rid":1251142201,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251142101,"material_count":2,"material_level":99,"money":40000,"target":251142201,"upgrade":true}},
    {"rid":1251142301,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251142201,"material_count":2,"material_level":99,"money":40000,"target":251142301,"upgrade":true}},
    {"rid":1251142401,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251142301,"material_count":2,"material_level":99,"money":40000,"target":251142401,"upgrade":true}},
    {"rid":1251161001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451161001:1},"material_cfg":241161301,"material_count":1,"material_level":70,"money":40000,"target":251161001,"upgrade":false}},
    {"rid":1251161101,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251161001,"material_count":2,"material_level":99,"money":40000,"target":251161101,"upgrade":true}},
    {"rid":1251161201,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251161101,"material_count":2,"material_level":99,"money":40000,"target":251161201,"upgrade":true}},
    {"rid":1251161301,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251161201,"material_count":2,"material_level":99,"money":40000,"target":251161301,"upgrade":true}},
    {"rid":1251161401,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251161301,"material_count":2,"material_level":99,"money":40000,"target":251161401,"upgrade":true}},
    {"rid":1251162001,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{451000001:20,451000002:20,451000003:20,451162001:1},"material_cfg":241162301,"material_count":1,"material_level":70,"money":40000,"target":251162001,"upgrade":false}},
    {"rid":1251162101,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251162001,"material_count":2,"material_level":99,"money":40000,"target":251162101,"upgrade":true}},
    {"rid":1251162201,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251162101,"material_count":2,"material_level":99,"money":40000,"target":251162201,"upgrade":true}},
    {"rid":1251162301,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251162201,"material_count":2,"material_level":99,"money":40000,"target":251162301,"upgrade":true}},
    {"rid":1251162401,"color":"orange","cap":99,"props":[154,34,54],"spec":{"items":{},"material_cfg":251162301,"material_count":2,"material_level":99,"money":40000,"target":251162401,"upgrade":true}}
]
var ga_failed: bool=false
func _initialize() -> void:
    call_deferred("_run")
func ga_need(ok: bool,tag: String,details: Variant=null) -> bool:
    if not ok:
        ga_failed=true
        print("A11O8GA_WITNESS "+JSON.stringify({"stage":tag,"detail":details}))
        push_error("A11O8GA_CHECK_FAIL "+tag)
        quit(2)
    return ok
func ga_stock(snap: Dictionary) -> Dictionary:
    var out: Dictionary={}
    for item in snap["m_other_item_set"]["m_items"]:
        out[int(item["m_item_id"])]=int(item["m_quantity"])
    return out
func ga_gear(iid: int,cfg: int,lv: int) -> Dictionary:
    # Fixture material uses source default properties, not a guessed quality.
    var cat: RefCounted=CatalogScript.new()
    var info: Dictionary=cat.call("config","Fabaos",cfg)
    var g: Dictionary={"m_fabao_inst_id":iid,"m_fabao_id":cfg,"m_level":lv,"m_enchant_level":0,"m_enchant_exp":0}
    for i in range(1,4):
        var prop: String="enchant_prop_id"+str(i)
        g["m_"+prop]=int(info.get(prop,-1))
    return g
func ga_begin(gate: RefCounted,r: Dictionary,p: Dictionary,tx: String) -> Dictionary:
    return gate.call("begin",tx,1059,122,p,int(r["generation"]),str(r["token"]),60000)
func ga_case(row: Dictionary,equipped: bool) -> bool:
    var rid: int=int(row["rid"])
    var mode: String="EQUIPPED" if equipped else "BAG"
    var tag: String=mode+" "+str(rid)
    var spec: Dictionary=row["spec"]
    var target: int=int(spec["target"])
    var cap: int=int(row["cap"])
    print("A11O8GA_CASE_BEGIN "+tag)
    var cat: RefCounted=CatalogScript.new()
    var cfg: Dictionary=cat.call("config","Fabaos",target)
    var props: Array=[]
    for i in range(1,4): props.append(int(cfg.get("enchant_prop_id"+str(i),-1)))
    if not ga_need(not cfg.is_empty() and cfg.get("element_type")=="jp" and cfg.get("color")==row["color"] and int(cfg.get("lvlimit",0))==cap and props==row["props"],tag+" SOURCE_TARGET",cfg): return false
    var genesis: Dictionary=fixture()
    var snap: Dictionary=genesis["snapshot"]
    snap["m_money"]=int(spec["money"])+12345
    snap["m_card_set"]["m_cards"][0]["m_level"]=50
    var ids: Array=[]
    for i in range(int(spec["material_count"])):
        var iid: int=301+i
        var g: Dictionary=ga_gear(iid,int(spec["material_cfg"]),int(spec["material_level"]))
        if equipped and i==int(spec["material_count"])-1:
            snap["m_card_set"]["m_cards"][0]["m_slots"].append({"m_slot_idx":2,"m_fabao":g})
        else:
            snap["m_fabao_set"]["m_fabaos"].append(g)
        ids.append(iid)
    for item in spec["items"]:
        snap["m_other_item_set"]["m_items"].append({"m_item_id":int(item),"m_quantity":int(spec["items"][item])+1})
    var expected_stock: Dictionary=ga_stock(snap)
    for item in spec["items"]:
        expected_stock[int(item)]-=int(spec["items"][item])
    if equipped: expected_stock[7011]+=1
    var p: Dictionary=make_packet(rid,ids,2 if equipped else 200,1 if equipped else 0)
    # Independently compare the compiled table against the test-side witnesses.
    var plan: Dictionary=GAReplay.new().call("_make_plan",snap,p)
    if not ga_need(plan.get("ok",false) and int(plan.get("target",0))==target and int(plan.get("money",0))==int(spec["money"]) and plan.get("spend",{})==spec["items"] and plan.get("ids",[])==ids,tag+" PLAN",plan): return false
    var poor: Dictionary=snap.duplicate(true)
    poor["m_money"]=int(spec["money"])-1
    var blocked: Dictionary=GAReplay.new().call("_make_plan",poor,p)
    if not ga_need(not blocked.get("ok",true) and blocked.get("reason")=="MAKE_MONEY_INSUFFICIENT",tag+" MONEY",blocked): return false
    if not spec["items"].is_empty():
        var short_stock: Dictionary=snap.duplicate(true)
        var first_item: int=int(spec["items"].keys()[0])
        for it in short_stock["m_other_item_set"]["m_items"]:
            if int(it["m_item_id"])==first_item: it["m_quantity"]=int(spec["items"][first_item])-1
        var bad_stock: Dictionary=GAReplay.new().call("_make_plan",short_stock,p)
        if not ga_need(not bad_stock.get("ok",true) and bad_stock.get("reason")=="MAKE_ITEM_STOCK",tag+" STOCK",bad_stock): return false
    if not ids.is_empty():
        var low: Dictionary=snap.duplicate(true)
        # First material is in the bag for all authorized equipped cases.
        for item in low["m_fabao_set"]["m_fabaos"]:
            if int(item["m_fabao_inst_id"])==int(ids[0]): item["m_level"]=int(spec["material_level"])-1
        var bad_level: Dictionary=GAReplay.new().call("_make_plan",low,p)
        if not ga_need(not bad_level.get("ok",true) and bad_level.get("reason")=="MAKE_MATERIAL_CONFIG_OR_LEVEL",tag+" LEVEL",bad_level): return false
    if ids.size()==2:
        var dupe: Dictionary=make_packet(rid,[ids[0],ids[0]],2 if equipped else 200,1 if equipped else 0)
        var bad_id: Dictionary=GAReplay.new().call("_make_plan",snap,dupe)
        if not ga_need(not bad_id.get("ok",true) and bad_id.get("reason")=="MAKE_MATERIAL_ID",tag+" DUPLICATE_MATERIAL",bad_id): return false
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var path: String=temp.replace("\\","/").path_join("JN_A11O7B_O8GA_%d_%s_%d_%d"%[OS.get_process_id(),mode,rid,Time.get_ticks_usec()])
    var j: RefCounted=WriterScript.new()
    if not ga_need(DirAccess.make_dir_absolute(path)==OK and put(path.path_join("ISOLATED_ONLY.txt"),"A11O7B_TEST_ONLY") and j.call("attach",path),tag+" ROOT",path): return false
    publications.clear()
    j.connect("committed",Callable(self,"_on_publish"))
    var r: Dictionary=j.call("commit",genesis,0,"")
    if not ga_need(r.get("ok",false) and r.get("generation")==1 and publications.size()==1 and _events().is_empty(),tag+" GENESIS",r.get("reason","")): return false
    var gate: RefCounted=MakeGateScript.new()
    if not ga_need(gate.call("open_session",j),tag+" SESSION",path): return false
    var code: int=9002021 if equipped else 9002006
    var returns: Array=[{"m_type":2,"m_item_id":7011,"m_item_inst_id":0,"m_level":1}] if equipped else []
    var t: Dictionary=ga_begin(gate,r,p,"o8ga:bad")
    if not ga_need(packet_is(t,1059,p,1),tag+" BAD_PENDING",t): return false
    var invalid_gain: Dictionary=make_gain(target,401,cap+1)
    var bad_body: Dictionary=make_long(invalid_gain,2,1,returns) if equipped else invalid_gain
    var denied: Dictionary=make_answer(gate,t,code,bad_body)
    if not ga_need(not denied.get("ok",true) and not gate.call("has_pending") and stable(j,r,1),tag+" BAD_CAP_ATOMIC",denied): return false
    t=ga_begin(gate,r,p,"o8ga:valid")
    if not ga_need(packet_is(t,1059,p,1) and stable(j,r,1),tag+" PENDING",t): return false
    var gain: Dictionary=make_gain(target,401,cap)
    var body: Dictionary=make_long(gain,2,1,returns) if equipped else gain
    var after: Dictionary=make_answer(gate,t,code,body)
    if not ga_need(after.get("ok",false) and after.get("generation")==2 and after.get("published",false) and not gate.call("has_pending") and not after.get("gameplay_authorized",true) and after.get("master_blocked")==14,tag+" COMMIT",after.get("reason","")): return false
    var created: Dictionary=make_row(after,401)
    var gnew: Dictionary=created.get("fabao",{})
    var loc: Dictionary=created.get("location",{})
    var state: bool=int(gnew.get("m_fabao_id",0))==target and int(gnew.get("m_level",0))==cap and int(gnew.get("m_enchant_level",-1))==0 and int(gnew.get("m_enchant_exp",-1))==0 and loc.get("where")==mode
    for i in range(1,4): state=state and int(gnew.get("m_enchant_prop_id"+str(i),-1))==int(row["props"][i-1])
    if equipped: state=state and int(loc.get("card",0))==1 and int(loc.get("slot",-1))==2
    for iid in ids: state=state and make_row(after,int(iid)).is_empty()
    for iid in [101,102,103,104,105]: state=state and not make_row(after,iid).is_empty() and make_row(after,iid)==make_row(r,iid)
    var final: Dictionary=after["projection"]["snapshot"]
    state=state and int(after["projection"]["equipment_count"])==6 and int(final["m_money"])==12345 and int(final["m_gold"])==17 and ga_stock(final)==expected_stock and int(final["m_card_set"]["m_cards"][0]["m_NowHp"])==7
    if not ga_need(state,tag+" STATE",{"created":created,"stock":ga_stock(final),"expected_stock":expected_stock,"money":final["m_money"],"equipment_count":after["projection"]["equipment_count"]}): return false
    var expected: Array=[_event_row("Event_CardList_Changed",null)]
    if equipped: expected.append(_event_row("Event_Card_Changed",1))
    expected.append(_event_row("Event_FabaoList_Changed",null))
    for item in spec["items"]: expected.append(_event_row("Event_ItemList_Changed",null))
    expected.append(_event_row("Event_FabaoList_Changed",401))
    if equipped: expected.append_array([_event_row("Event_FabaoList_Changed",401),_event_row("Event_Card_Changed",1)])
    expected.append(_event_row("Event_Money_Changed",null))
    if equipped: expected.append(_event_row("Event_ItemList_Changed",null))
    if not ga_need(publications.size()==2 and _events()==expected and publications.back()["generation"]==2 and publications.back()["token"]==after["token"],tag+" EVENTS",{"actual":_events(),"expected":expected}): return false
    var dup: Dictionary=make_answer(gate,t,code,body)
    var reopen: RefCounted=WriterScript.new()
    var fresh: RefCounted=MakeGateScript.new()
    if not ga_need(not dup.get("ok",true) and stable(j,after,2) and reopen.call("attach",path) and reopen.call("load_latest")==after and fresh.call("open_session",reopen),tag+" REOPEN",path): return false
    var already: Dictionary=ga_begin(fresh,after,p,"o8ga:valid")
    if not ga_need(not already.get("ok",true) and already.get("reason")=="REQUEST_ID_ALREADY_COMMITTED" and not fresh.call("has_pending") and gate.call("close_session") and fresh.call("close_session") and stable(j,after,2),tag+" DUPLICATE_FENCE",already): return false
    fresh=null;reopen=null;gate=null;j=null
    var files: PackedStringArray=DirAccess.get_files_at(path)
    var exact_files: Array=["ISOLATED_ONLY.txt","commit_000001.json","commit_000002.json"]
    if not ga_need(files.size()==3 and DirAccess.get_directories_at(path).is_empty(),tag+" CLEANUP_FILESET",files): return false
    for f in files:
        if not ga_need(exact_files.has(f) and DirAccess.remove_absolute(path.path_join(f))==OK,tag+" CLEANUP_FILE",f): return false
    if not ga_need(DirAccess.remove_absolute(path)==OK,tag+" CLEANUP_DIR",path): return false
    print("A11O8GA_CASE_PASS "+tag)
    return true
func _run() -> void:
    var args: PackedStringArray=OS.get_cmdline_user_args()
    if not ga_need(args.size()==1 and args[0].begins_with("--o8ga-color="),"COLOR_ARG",args): return
    var color: String=args[0].trim_prefix("--o8ga-color=")
    if not ga_need(color in ["green","blue","purple","orange"],"COLOR_RANGE",color): return
    var bag_n: int=0
    var equip_n: int=0
    for row in GA_CASES:
        if row["color"]!=color: continue
        if not ga_case(row,false): return
        bag_n+=1
        await process_frame
        if row["spec"]["upgrade"]:
            if not ga_case(row,true): return
            equip_n+=1
            await process_frame
    print("A11O8GA_FAMILY_SMOKE_PASS color=%s bag=%d equipped=%d master_blocked=14"%[color,bag_n,equip_n])
    quit(0)
