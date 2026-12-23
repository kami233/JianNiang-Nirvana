extends "res://scripts/original_brain/a11o8e_make_item_smoke.gd"
const GCAReplay=preload("res://scripts/original_brain/original_equipment_resource_replay_stage87b.gd")
const GCACatalog=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const GCA_CASES=[
    {"rid":1237100101,"element":"xb","color":"blue","cap":1,"props":[201,0,0],"spec":{"target":237100101,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100001,"level":1,"count":5}],"primary_cfg":237100001,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237100102,"element":"xb","color":"blue","cap":1,"props":[301,0,0],"spec":{"target":237100102,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100002,"level":1,"count":5}],"primary_cfg":237100002,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237100201,"element":"xb","color":"blue","cap":1,"props":[202,0,0],"spec":{"target":237100201,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100101,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":237100101,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237100202,"element":"xb","color":"blue","cap":1,"props":[302,0,0],"spec":{"target":237100202,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100102,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":237100102,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237100301,"element":"xb","color":"blue","cap":1,"props":[203,0,0],"spec":{"target":237100301,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100201,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":237100201,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237100302,"element":"xb","color":"blue","cap":1,"props":[303,0,0],"spec":{"target":237100302,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100202,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":237100202,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237100401,"element":"xb","color":"blue","cap":1,"props":[204,0,0],"spec":{"target":237100401,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100301,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":237100301,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237100402,"element":"xb","color":"blue","cap":1,"props":[304,0,0],"spec":{"target":237100402,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100302,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":237100302,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237100501,"element":"xb","color":"blue","cap":1,"props":[205,0,0],"spec":{"target":237100501,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100401,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":237100401,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237100502,"element":"xb","color":"blue","cap":1,"props":[305,0,0],"spec":{"target":237100502,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100402,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":237100402,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237100601,"element":"xb","color":"blue","cap":1,"props":[206,0,0],"spec":{"target":237100601,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100501,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":237100501,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237100602,"element":"xb","color":"blue","cap":1,"props":[306,0,0],"spec":{"target":237100602,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100502,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":237100502,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237100701,"element":"xb","color":"blue","cap":1,"props":[207,0,0],"spec":{"target":237100701,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100601,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":237100601,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237100702,"element":"xb","color":"blue","cap":1,"props":[307,0,0],"spec":{"target":237100702,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100602,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":237100602,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237100801,"element":"xb","color":"blue","cap":1,"props":[208,0,0],"spec":{"target":237100801,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100701,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":237100701,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237100802,"element":"xb","color":"blue","cap":1,"props":[308,0,0],"spec":{"target":237100802,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100702,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":237100702,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237100901,"element":"xb","color":"blue","cap":1,"props":[209,0,0],"spec":{"target":237100901,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100801,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":237100801,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237100902,"element":"xb","color":"blue","cap":1,"props":[309,0,0],"spec":{"target":237100902,"element":"xb","money":0,"items":{},"materials":[{"cfg":237100802,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":237100802,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237200101,"element":"yb","color":"blue","cap":1,"props":[401,0,0],"spec":{"target":237200101,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200001,"level":1,"count":5}],"primary_cfg":237200001,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237200102,"element":"yb","color":"blue","cap":1,"props":[501,0,0],"spec":{"target":237200102,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200002,"level":1,"count":5}],"primary_cfg":237200002,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237200201,"element":"yb","color":"blue","cap":1,"props":[402,0,0],"spec":{"target":237200201,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200101,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":237200101,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237200202,"element":"yb","color":"blue","cap":1,"props":[502,0,0],"spec":{"target":237200202,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200102,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":237200102,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237200301,"element":"yb","color":"blue","cap":1,"props":[403,0,0],"spec":{"target":237200301,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200201,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":237200201,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237200302,"element":"yb","color":"blue","cap":1,"props":[503,0,0],"spec":{"target":237200302,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200202,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":237200202,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237200401,"element":"yb","color":"blue","cap":1,"props":[404,0,0],"spec":{"target":237200401,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200301,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":237200301,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237200402,"element":"yb","color":"blue","cap":1,"props":[504,0,0],"spec":{"target":237200402,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200302,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":237200302,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237200501,"element":"yb","color":"blue","cap":1,"props":[405,0,0],"spec":{"target":237200501,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200401,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":237200401,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237200502,"element":"yb","color":"blue","cap":1,"props":[505,0,0],"spec":{"target":237200502,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200402,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":237200402,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237200601,"element":"yb","color":"blue","cap":1,"props":[406,0,0],"spec":{"target":237200601,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200501,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":237200501,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237200602,"element":"yb","color":"blue","cap":1,"props":[506,0,0],"spec":{"target":237200602,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200502,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":237200502,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237200701,"element":"yb","color":"blue","cap":1,"props":[407,0,0],"spec":{"target":237200701,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200601,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":237200601,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237200702,"element":"yb","color":"blue","cap":1,"props":[507,0,0],"spec":{"target":237200702,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200602,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":237200602,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237200801,"element":"yb","color":"blue","cap":1,"props":[408,0,0],"spec":{"target":237200801,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200701,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":237200701,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237200802,"element":"yb","color":"blue","cap":1,"props":[508,0,0],"spec":{"target":237200802,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200702,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":237200702,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237200901,"element":"yb","color":"blue","cap":1,"props":[409,0,0],"spec":{"target":237200901,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200801,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":237200801,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237200902,"element":"yb","color":"blue","cap":1,"props":[509,0,0],"spec":{"target":237200902,"element":"yb","money":0,"items":{},"materials":[{"cfg":237200802,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":237200802,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237300101,"element":"tb","color":"blue","cap":1,"props":[601,0,0],"spec":{"target":237300101,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300001,"level":1,"count":5}],"primary_cfg":237300001,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237300102,"element":"tb","color":"blue","cap":1,"props":[701,0,0],"spec":{"target":237300102,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300002,"level":1,"count":5}],"primary_cfg":237300002,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237300201,"element":"tb","color":"blue","cap":1,"props":[602,0,0],"spec":{"target":237300201,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300101,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":237300101,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237300202,"element":"tb","color":"blue","cap":1,"props":[702,0,0],"spec":{"target":237300202,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300102,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":237300102,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237300301,"element":"tb","color":"blue","cap":1,"props":[603,0,0],"spec":{"target":237300301,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300201,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":237300201,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237300302,"element":"tb","color":"blue","cap":1,"props":[703,0,0],"spec":{"target":237300302,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300202,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":237300202,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237300401,"element":"tb","color":"blue","cap":1,"props":[604,0,0],"spec":{"target":237300401,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300301,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":237300301,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237300402,"element":"tb","color":"blue","cap":1,"props":[704,0,0],"spec":{"target":237300402,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300302,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":237300302,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237300501,"element":"tb","color":"blue","cap":1,"props":[605,0,0],"spec":{"target":237300501,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300401,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":237300401,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237300502,"element":"tb","color":"blue","cap":1,"props":[705,0,0],"spec":{"target":237300502,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300402,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":237300402,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237300601,"element":"tb","color":"blue","cap":1,"props":[606,0,0],"spec":{"target":237300601,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300501,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":237300501,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237300602,"element":"tb","color":"blue","cap":1,"props":[706,0,0],"spec":{"target":237300602,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300502,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":237300502,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237300701,"element":"tb","color":"blue","cap":1,"props":[607,0,0],"spec":{"target":237300701,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300601,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":237300601,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237300702,"element":"tb","color":"blue","cap":1,"props":[707,0,0],"spec":{"target":237300702,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300602,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":237300602,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237300801,"element":"tb","color":"blue","cap":1,"props":[608,0,0],"spec":{"target":237300801,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300701,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":237300701,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237300802,"element":"tb","color":"blue","cap":1,"props":[708,0,0],"spec":{"target":237300802,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300702,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":237300702,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237300901,"element":"tb","color":"blue","cap":1,"props":[609,0,0],"spec":{"target":237300901,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300801,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":237300801,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1237300902,"element":"tb","color":"blue","cap":1,"props":[709,0,0],"spec":{"target":237300902,"element":"tb","money":0,"items":{},"materials":[{"cfg":237300802,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":237300802,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247100001,"element":"xb","color":"purple","cap":1,"props":[210,0,0],"spec":{"target":247100001,"element":"xb","money":0,"items":{441000005:2},"materials":[{"cfg":237100901,"level":1,"count":1}],"primary_cfg":237100901,"primary_level":1,"material_count":1,"upgrade":true}},
    {"rid":1247100002,"element":"xb","color":"purple","cap":1,"props":[310,0,0],"spec":{"target":247100002,"element":"xb","money":0,"items":{441000005:2},"materials":[{"cfg":237100902,"level":1,"count":1}],"primary_cfg":237100902,"primary_level":1,"material_count":1,"upgrade":true}},
    {"rid":1247100101,"element":"xb","color":"purple","cap":1,"props":[211,0,0],"spec":{"target":247100101,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100001,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":247100001,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247100102,"element":"xb","color":"purple","cap":1,"props":[311,0,0],"spec":{"target":247100102,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100002,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":247100002,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247100201,"element":"xb","color":"purple","cap":1,"props":[212,0,0],"spec":{"target":247100201,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100101,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":247100101,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247100202,"element":"xb","color":"purple","cap":1,"props":[312,0,0],"spec":{"target":247100202,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100102,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":247100102,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247100301,"element":"xb","color":"purple","cap":1,"props":[213,0,0],"spec":{"target":247100301,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100201,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":247100201,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247100302,"element":"xb","color":"purple","cap":1,"props":[313,0,0],"spec":{"target":247100302,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100202,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":247100202,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247100401,"element":"xb","color":"purple","cap":1,"props":[214,0,0],"spec":{"target":247100401,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100301,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":247100301,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247100402,"element":"xb","color":"purple","cap":1,"props":[314,0,0],"spec":{"target":247100402,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100302,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":247100302,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247100501,"element":"xb","color":"purple","cap":1,"props":[215,0,0],"spec":{"target":247100501,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100401,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":247100401,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247100502,"element":"xb","color":"purple","cap":1,"props":[315,0,0],"spec":{"target":247100502,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100402,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":247100402,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247100601,"element":"xb","color":"purple","cap":1,"props":[216,0,0],"spec":{"target":247100601,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100501,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":247100501,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247100602,"element":"xb","color":"purple","cap":1,"props":[316,0,0],"spec":{"target":247100602,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100502,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":247100502,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247100701,"element":"xb","color":"purple","cap":1,"props":[217,0,0],"spec":{"target":247100701,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100601,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":247100601,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247100702,"element":"xb","color":"purple","cap":1,"props":[317,0,0],"spec":{"target":247100702,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100602,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":247100602,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247100801,"element":"xb","color":"purple","cap":1,"props":[218,0,0],"spec":{"target":247100801,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100701,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":247100701,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247100802,"element":"xb","color":"purple","cap":1,"props":[318,0,0],"spec":{"target":247100802,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100702,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":247100702,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247100901,"element":"xb","color":"purple","cap":1,"props":[219,0,0],"spec":{"target":247100901,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100801,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":247100801,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247100902,"element":"xb","color":"purple","cap":1,"props":[319,0,0],"spec":{"target":247100902,"element":"xb","money":0,"items":{},"materials":[{"cfg":247100802,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":247100802,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247200001,"element":"yb","color":"purple","cap":1,"props":[410,0,0],"spec":{"target":247200001,"element":"yb","money":0,"items":{441000005:2},"materials":[{"cfg":237200901,"level":1,"count":1}],"primary_cfg":237200901,"primary_level":1,"material_count":1,"upgrade":true}},
    {"rid":1247200002,"element":"yb","color":"purple","cap":1,"props":[510,0,0],"spec":{"target":247200002,"element":"yb","money":0,"items":{441000005:2},"materials":[{"cfg":237200902,"level":1,"count":1}],"primary_cfg":237200902,"primary_level":1,"material_count":1,"upgrade":true}},
    {"rid":1247200101,"element":"yb","color":"purple","cap":1,"props":[411,0,0],"spec":{"target":247200101,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200001,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":247200001,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247200102,"element":"yb","color":"purple","cap":1,"props":[511,0,0],"spec":{"target":247200102,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200002,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":247200002,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247200201,"element":"yb","color":"purple","cap":1,"props":[412,0,0],"spec":{"target":247200201,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200101,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":247200101,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247200202,"element":"yb","color":"purple","cap":1,"props":[512,0,0],"spec":{"target":247200202,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200102,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":247200102,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247200301,"element":"yb","color":"purple","cap":1,"props":[413,0,0],"spec":{"target":247200301,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200201,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":247200201,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247200302,"element":"yb","color":"purple","cap":1,"props":[513,0,0],"spec":{"target":247200302,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200202,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":247200202,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247200401,"element":"yb","color":"purple","cap":1,"props":[414,0,0],"spec":{"target":247200401,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200301,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":247200301,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247200402,"element":"yb","color":"purple","cap":1,"props":[514,0,0],"spec":{"target":247200402,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200302,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":247200302,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247200501,"element":"yb","color":"purple","cap":1,"props":[415,0,0],"spec":{"target":247200501,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200401,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":247200401,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247200502,"element":"yb","color":"purple","cap":1,"props":[515,0,0],"spec":{"target":247200502,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200402,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":247200402,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247200601,"element":"yb","color":"purple","cap":1,"props":[416,0,0],"spec":{"target":247200601,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200501,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":247200501,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247200602,"element":"yb","color":"purple","cap":1,"props":[516,0,0],"spec":{"target":247200602,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200502,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":247200502,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247200701,"element":"yb","color":"purple","cap":1,"props":[417,0,0],"spec":{"target":247200701,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200601,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":247200601,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247200702,"element":"yb","color":"purple","cap":1,"props":[517,0,0],"spec":{"target":247200702,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200602,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":247200602,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247200801,"element":"yb","color":"purple","cap":1,"props":[418,0,0],"spec":{"target":247200801,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200701,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":247200701,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247200802,"element":"yb","color":"purple","cap":1,"props":[518,0,0],"spec":{"target":247200802,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200702,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":247200702,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247200901,"element":"yb","color":"purple","cap":1,"props":[419,0,0],"spec":{"target":247200901,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200801,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":247200801,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247200902,"element":"yb","color":"purple","cap":1,"props":[519,0,0],"spec":{"target":247200902,"element":"yb","money":0,"items":{},"materials":[{"cfg":247200802,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":247200802,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247300001,"element":"tb","color":"purple","cap":1,"props":[610,0,0],"spec":{"target":247300001,"element":"tb","money":0,"items":{441000005:2},"materials":[{"cfg":237300901,"level":1,"count":1}],"primary_cfg":237300901,"primary_level":1,"material_count":1,"upgrade":true}},
    {"rid":1247300002,"element":"tb","color":"purple","cap":1,"props":[710,0,0],"spec":{"target":247300002,"element":"tb","money":0,"items":{441000005:2},"materials":[{"cfg":237300902,"level":1,"count":1}],"primary_cfg":237300902,"primary_level":1,"material_count":1,"upgrade":true}},
    {"rid":1247300101,"element":"tb","color":"purple","cap":1,"props":[611,0,0],"spec":{"target":247300101,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300001,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":247300001,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247300102,"element":"tb","color":"purple","cap":1,"props":[711,0,0],"spec":{"target":247300102,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300002,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":247300002,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247300201,"element":"tb","color":"purple","cap":1,"props":[612,0,0],"spec":{"target":247300201,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300101,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":247300101,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247300202,"element":"tb","color":"purple","cap":1,"props":[712,0,0],"spec":{"target":247300202,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300102,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":247300102,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247300301,"element":"tb","color":"purple","cap":1,"props":[613,0,0],"spec":{"target":247300301,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300201,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":247300201,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247300302,"element":"tb","color":"purple","cap":1,"props":[713,0,0],"spec":{"target":247300302,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300202,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":247300202,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247300401,"element":"tb","color":"purple","cap":1,"props":[614,0,0],"spec":{"target":247300401,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300301,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":247300301,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247300402,"element":"tb","color":"purple","cap":1,"props":[714,0,0],"spec":{"target":247300402,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300302,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":247300302,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247300501,"element":"tb","color":"purple","cap":1,"props":[615,0,0],"spec":{"target":247300501,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300401,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":247300401,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247300502,"element":"tb","color":"purple","cap":1,"props":[715,0,0],"spec":{"target":247300502,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300402,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":247300402,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247300601,"element":"tb","color":"purple","cap":1,"props":[616,0,0],"spec":{"target":247300601,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300501,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":247300501,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247300602,"element":"tb","color":"purple","cap":1,"props":[716,0,0],"spec":{"target":247300602,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300502,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":247300502,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247300701,"element":"tb","color":"purple","cap":1,"props":[617,0,0],"spec":{"target":247300701,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300601,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":247300601,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247300702,"element":"tb","color":"purple","cap":1,"props":[717,0,0],"spec":{"target":247300702,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300602,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":247300602,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247300801,"element":"tb","color":"purple","cap":1,"props":[618,0,0],"spec":{"target":247300801,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300701,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":247300701,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247300802,"element":"tb","color":"purple","cap":1,"props":[718,0,0],"spec":{"target":247300802,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300702,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":247300702,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247300901,"element":"tb","color":"purple","cap":1,"props":[619,0,0],"spec":{"target":247300901,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300801,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":247300801,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1247300902,"element":"tb","color":"purple","cap":1,"props":[719,0,0],"spec":{"target":247300902,"element":"tb","money":0,"items":{},"materials":[{"cfg":247300802,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":247300802,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257100001,"element":"xb","color":"orange","cap":1,"props":[220,0,0],"spec":{"target":257100001,"element":"xb","money":0,"items":{441000005:2},"materials":[{"cfg":247100901,"level":1,"count":1}],"primary_cfg":247100901,"primary_level":1,"material_count":1,"upgrade":true}},
    {"rid":1257100002,"element":"xb","color":"orange","cap":1,"props":[320,0,0],"spec":{"target":257100002,"element":"xb","money":0,"items":{441000005:2},"materials":[{"cfg":247100902,"level":1,"count":1}],"primary_cfg":247100902,"primary_level":1,"material_count":1,"upgrade":true}},
    {"rid":1257100101,"element":"xb","color":"orange","cap":1,"props":[221,0,0],"spec":{"target":257100101,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100001,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":257100001,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257100102,"element":"xb","color":"orange","cap":1,"props":[321,0,0],"spec":{"target":257100102,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100002,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":257100002,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257100201,"element":"xb","color":"orange","cap":1,"props":[222,0,0],"spec":{"target":257100201,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100101,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":257100101,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257100202,"element":"xb","color":"orange","cap":1,"props":[322,0,0],"spec":{"target":257100202,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100102,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":257100102,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257100301,"element":"xb","color":"orange","cap":1,"props":[223,0,0],"spec":{"target":257100301,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100201,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":257100201,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257100302,"element":"xb","color":"orange","cap":1,"props":[323,0,0],"spec":{"target":257100302,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100202,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":257100202,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257100401,"element":"xb","color":"orange","cap":1,"props":[224,0,0],"spec":{"target":257100401,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100301,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":257100301,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257100402,"element":"xb","color":"orange","cap":1,"props":[324,0,0],"spec":{"target":257100402,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100302,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":257100302,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257100501,"element":"xb","color":"orange","cap":1,"props":[225,0,0],"spec":{"target":257100501,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100401,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":257100401,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257100502,"element":"xb","color":"orange","cap":1,"props":[325,0,0],"spec":{"target":257100502,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100402,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":257100402,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257100601,"element":"xb","color":"orange","cap":1,"props":[226,0,0],"spec":{"target":257100601,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100501,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":257100501,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257100602,"element":"xb","color":"orange","cap":1,"props":[326,0,0],"spec":{"target":257100602,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100502,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":257100502,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257100701,"element":"xb","color":"orange","cap":1,"props":[227,0,0],"spec":{"target":257100701,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100601,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":257100601,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257100702,"element":"xb","color":"orange","cap":1,"props":[327,0,0],"spec":{"target":257100702,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100602,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":257100602,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257100801,"element":"xb","color":"orange","cap":1,"props":[228,0,0],"spec":{"target":257100801,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100701,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":257100701,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257100802,"element":"xb","color":"orange","cap":1,"props":[328,0,0],"spec":{"target":257100802,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100702,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":257100702,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257100901,"element":"xb","color":"orange","cap":1,"props":[229,0,0],"spec":{"target":257100901,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100801,"level":1,"count":1},{"cfg":237100001,"level":1,"count":4}],"primary_cfg":257100801,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257100902,"element":"xb","color":"orange","cap":1,"props":[329,0,0],"spec":{"target":257100902,"element":"xb","money":0,"items":{},"materials":[{"cfg":257100802,"level":1,"count":1},{"cfg":237100002,"level":1,"count":4}],"primary_cfg":257100802,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257200001,"element":"yb","color":"orange","cap":1,"props":[420,0,0],"spec":{"target":257200001,"element":"yb","money":0,"items":{441000005:2},"materials":[{"cfg":247200901,"level":1,"count":1}],"primary_cfg":247200901,"primary_level":1,"material_count":1,"upgrade":true}},
    {"rid":1257200002,"element":"yb","color":"orange","cap":1,"props":[520,0,0],"spec":{"target":257200002,"element":"yb","money":0,"items":{441000005:2},"materials":[{"cfg":247200902,"level":1,"count":1}],"primary_cfg":247200902,"primary_level":1,"material_count":1,"upgrade":true}},
    {"rid":1257200101,"element":"yb","color":"orange","cap":1,"props":[421,0,0],"spec":{"target":257200101,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200001,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":257200001,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257200102,"element":"yb","color":"orange","cap":1,"props":[521,0,0],"spec":{"target":257200102,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200002,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":257200002,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257200201,"element":"yb","color":"orange","cap":1,"props":[422,0,0],"spec":{"target":257200201,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200101,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":257200101,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257200202,"element":"yb","color":"orange","cap":1,"props":[522,0,0],"spec":{"target":257200202,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200102,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":257200102,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257200301,"element":"yb","color":"orange","cap":1,"props":[423,0,0],"spec":{"target":257200301,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200201,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":257200201,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257200302,"element":"yb","color":"orange","cap":1,"props":[523,0,0],"spec":{"target":257200302,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200202,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":257200202,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257200401,"element":"yb","color":"orange","cap":1,"props":[424,0,0],"spec":{"target":257200401,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200301,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":257200301,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257200402,"element":"yb","color":"orange","cap":1,"props":[524,0,0],"spec":{"target":257200402,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200302,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":257200302,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257200501,"element":"yb","color":"orange","cap":1,"props":[425,0,0],"spec":{"target":257200501,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200401,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":257200401,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257200502,"element":"yb","color":"orange","cap":1,"props":[525,0,0],"spec":{"target":257200502,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200402,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":257200402,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257200601,"element":"yb","color":"orange","cap":1,"props":[426,0,0],"spec":{"target":257200601,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200501,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":257200501,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257200602,"element":"yb","color":"orange","cap":1,"props":[526,0,0],"spec":{"target":257200602,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200502,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":257200502,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257200701,"element":"yb","color":"orange","cap":1,"props":[427,0,0],"spec":{"target":257200701,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200601,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":257200601,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257200702,"element":"yb","color":"orange","cap":1,"props":[527,0,0],"spec":{"target":257200702,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200602,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":257200602,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257200801,"element":"yb","color":"orange","cap":1,"props":[428,0,0],"spec":{"target":257200801,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200701,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":257200701,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257200802,"element":"yb","color":"orange","cap":1,"props":[528,0,0],"spec":{"target":257200802,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200702,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":257200702,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257200901,"element":"yb","color":"orange","cap":1,"props":[429,0,0],"spec":{"target":257200901,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200801,"level":1,"count":1},{"cfg":237200001,"level":1,"count":4}],"primary_cfg":257200801,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257200902,"element":"yb","color":"orange","cap":1,"props":[529,0,0],"spec":{"target":257200902,"element":"yb","money":0,"items":{},"materials":[{"cfg":257200802,"level":1,"count":1},{"cfg":237200002,"level":1,"count":4}],"primary_cfg":257200802,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257300001,"element":"tb","color":"orange","cap":1,"props":[620,0,0],"spec":{"target":257300001,"element":"tb","money":0,"items":{441000005:2},"materials":[{"cfg":247300901,"level":1,"count":1}],"primary_cfg":247300901,"primary_level":1,"material_count":1,"upgrade":true}},
    {"rid":1257300002,"element":"tb","color":"orange","cap":1,"props":[720,0,0],"spec":{"target":257300002,"element":"tb","money":0,"items":{441000005:2},"materials":[{"cfg":247300902,"level":1,"count":1}],"primary_cfg":247300902,"primary_level":1,"material_count":1,"upgrade":true}},
    {"rid":1257300101,"element":"tb","color":"orange","cap":1,"props":[621,0,0],"spec":{"target":257300101,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300001,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":257300001,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257300102,"element":"tb","color":"orange","cap":1,"props":[721,0,0],"spec":{"target":257300102,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300002,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":257300002,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257300201,"element":"tb","color":"orange","cap":1,"props":[622,0,0],"spec":{"target":257300201,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300101,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":257300101,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257300202,"element":"tb","color":"orange","cap":1,"props":[722,0,0],"spec":{"target":257300202,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300102,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":257300102,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257300301,"element":"tb","color":"orange","cap":1,"props":[623,0,0],"spec":{"target":257300301,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300201,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":257300201,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257300302,"element":"tb","color":"orange","cap":1,"props":[723,0,0],"spec":{"target":257300302,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300202,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":257300202,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257300401,"element":"tb","color":"orange","cap":1,"props":[624,0,0],"spec":{"target":257300401,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300301,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":257300301,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257300402,"element":"tb","color":"orange","cap":1,"props":[724,0,0],"spec":{"target":257300402,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300302,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":257300302,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257300501,"element":"tb","color":"orange","cap":1,"props":[625,0,0],"spec":{"target":257300501,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300401,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":257300401,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257300502,"element":"tb","color":"orange","cap":1,"props":[725,0,0],"spec":{"target":257300502,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300402,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":257300402,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257300601,"element":"tb","color":"orange","cap":1,"props":[626,0,0],"spec":{"target":257300601,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300501,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":257300501,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257300602,"element":"tb","color":"orange","cap":1,"props":[726,0,0],"spec":{"target":257300602,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300502,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":257300502,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257300701,"element":"tb","color":"orange","cap":1,"props":[627,0,0],"spec":{"target":257300701,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300601,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":257300601,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257300702,"element":"tb","color":"orange","cap":1,"props":[727,0,0],"spec":{"target":257300702,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300602,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":257300602,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257300801,"element":"tb","color":"orange","cap":1,"props":[628,0,0],"spec":{"target":257300801,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300701,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":257300701,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257300802,"element":"tb","color":"orange","cap":1,"props":[728,0,0],"spec":{"target":257300802,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300702,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":257300702,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257300901,"element":"tb","color":"orange","cap":1,"props":[629,0,0],"spec":{"target":257300901,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300801,"level":1,"count":1},{"cfg":237300001,"level":1,"count":4}],"primary_cfg":257300801,"primary_level":1,"material_count":5,"upgrade":true}},
    {"rid":1257300902,"element":"tb","color":"orange","cap":1,"props":[729,0,0],"spec":{"target":257300902,"element":"tb","money":0,"items":{},"materials":[{"cfg":257300802,"level":1,"count":1},{"cfg":237300002,"level":1,"count":4}],"primary_cfg":257300802,"primary_level":1,"material_count":5,"upgrade":true}}
]
const GCA_SLOTS={"xb":{"card_id":141101001,"name":"科罗拉多号","level_max":60,"slot":3,"round":7,"level_req":13},"yb":{"card_id":141101001,"name":"科罗拉多号","level_max":60,"slot":4,"round":8,"level_req":13},"tb":{"card_id":141101001,"name":"科罗拉多号","level_max":60,"slot":5,"round":9,"level_req":13}}
const GCA_CREATE_ONLY_IDS=[1237100001,1237100002,1237200001,1237200002,1237300001,1237300002]
const GCA_UNMAPPED_IDS=[1227000001,1227000002,1227000003,1227000004,1227000005,1227000006]
var gca_failed: bool=false
var gca_seq: int=0

func _initialize() -> void:
    create_timer(900.0).timeout.connect(func(): push_error("A11O8GCA_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")

func gca_need(ok: bool,tag: String,details: Variant=null) -> bool:
    if not ok:
        gca_failed=true
        print("A11O8GCA_WITNESS "+JSON.stringify({"stage":tag,"detail":details}))
        push_error("A11O8GCA_CHECK_FAIL "+tag)
        quit(2)
        return false
    return true

func gca_gear(iid: int,cfg: int,lv: int) -> Dictionary:
    var cat: RefCounted=GCACatalog.new()
    var info: Dictionary=cat.call("config","Fabaos",cfg)
    var g: Dictionary={"m_fabao_inst_id":iid,"m_fabao_id":cfg,"m_level":lv,"m_enchant_level":0,"m_enchant_exp":0}
    for i in range(1,4):
        var prop: String="enchant_prop_id"+str(i)
        g["m_"+prop]=int(info.get(prop,-1))
    return g

func gca_card(element: String,inst_id: int) -> Dictionary:
    var s: Dictionary=GCA_SLOTS[element]
    return {"m_card_id":int(s["card_id"]),"m_card_inst_id":inst_id,"m_level":13,"m_NowHp":9,"m_slots":[]}

func gca_add_item(snap: Dictionary,item_id: int,quantity: int) -> void:
    for row in snap["m_other_item_set"]["m_items"]:
        if int(row["m_item_id"])==item_id:
            row["m_quantity"]=int(row["m_quantity"])+quantity
            return
    snap["m_other_item_set"]["m_items"].append({"m_item_id":item_id,"m_quantity":quantity})

func gca_build(row: Dictionary,mode: String) -> Dictionary:
    var genesis: Dictionary=fixture()
    var snap: Dictionary=genesis["snapshot"]
    snap["m_money"]=12345
    var spec: Dictionary=row["spec"]
    var element: String=str(row["element"])
    var slot: int=int(GCA_SLOTS[element]["slot"])
    var ids: Array=[]
    var secondary_ids: Array=[]
    gca_seq+=1
    var next_iid: int=300000+gca_seq*100
    for material in spec["materials"]:
        var cfg: int=int(material["cfg"])
        var count: int=int(material["count"])
        if cfg==int(spec["primary_cfg"]):
            count-=1
        for n in range(count):
            var iid: int=next_iid
            next_iid+=1
            var gear: Dictionary=gca_gear(iid,cfg,int(material["level"]))
            snap["m_fabao_set"]["m_fabaos"].append(gear)
            ids.append(iid)
            secondary_ids.append(iid)
    var primary_id: int=next_iid
    var primary: Dictionary=gca_gear(primary_id,int(spec["primary_cfg"]),int(spec["primary_level"]))
    ids.append(primary_id)
    var primary_host: int=0
    if mode in ["PRIMARY_EQUIPPED","BOTH_EQUIPPED"]:
        primary_host=900001
        var card: Dictionary=gca_card(element,primary_host)
        card["m_slots"].append({"m_slot_idx":slot,"m_fabao":primary})
        snap["m_card_set"]["m_cards"].append(card)
    else:
        snap["m_fabao_set"]["m_fabaos"].append(primary)
    var secondary_host: int=0
    if mode in ["SECONDARY_EQUIPPED","BOTH_EQUIPPED"]:
        if secondary_ids.is_empty():
            return {}
        secondary_host=900002
        var secondary_id: int=int(secondary_ids[0])
        var moved: Dictionary={}
        for i in range(snap["m_fabao_set"]["m_fabaos"].size()-1,-1,-1):
            if int(snap["m_fabao_set"]["m_fabaos"][i]["m_fabao_inst_id"])==secondary_id:
                moved=snap["m_fabao_set"]["m_fabaos"][i]
                snap["m_fabao_set"]["m_fabaos"].remove_at(i)
                break
        if moved.is_empty():
            return {}
        var secondary_card: Dictionary=gca_card(element,secondary_host)
        secondary_card["m_slots"].append({"m_slot_idx":slot,"m_fabao":moved})
        snap["m_card_set"]["m_cards"].append(secondary_card)
    for item in spec["items"]:
        gca_add_item(snap,int(item),int(spec["items"][item])+3)
    var host: int=primary_host
    var destination_slot: int=slot if primary_host>0 else 200
    var packet: Dictionary=make_packet(int(row["rid"]),ids,destination_slot,host)
    return {"genesis":genesis,"snapshot":snap,"packet":packet,"ids":ids,"primary_id":primary_id,
            "secondary_ids":secondary_ids,"primary_host":primary_host,"secondary_host":secondary_host,
            "slot":slot,"mode":mode}

func gca_location(snap: Dictionary,iid: int) -> Dictionary:
    var found: Array=[]
    for gear in snap["m_fabao_set"]["m_fabaos"]:
        if int(gear["m_fabao_inst_id"])==iid:
            found.append({"host":0,"slot":200,"gear":gear})
    for card in snap["m_card_set"]["m_cards"]:
        for slot_row in card["m_slots"]:
            if int(slot_row["m_fabao"]["m_fabao_inst_id"])==iid:
                found.append({"host":int(card["m_card_inst_id"]),"slot":int(slot_row["m_slot_idx"]),"gear":slot_row["m_fabao"]})
    if found.size()!=1:
        return {}
    return found[0]

func gca_stock(snap: Dictionary,item_id: int) -> int:
    for row in snap["m_other_item_set"]["m_items"]:
        if int(row["m_item_id"])==item_id:
            return int(row["m_quantity"])
    return 0

func gca_case(row: Dictionary,mode: String) -> bool:
    var rid: int=int(row["rid"])
    var tag: String=mode+" "+str(rid)
    print("A11O8GCA_CASE_BEGIN "+tag)
    var built: Dictionary=gca_build(row,mode)
    if not gca_need(not built.is_empty(),tag+" FIXTURE_BUILD",row): return false
    var snap: Dictionary=built["snapshot"]
    var packet: Dictionary=built["packet"]
    var replay: RefCounted=GCAReplay.new()
    var plan: Dictionary=replay.call("_make_plan",snap,packet)
    if not gca_need(plan.get("ok",false) and bool(plan.get("assistant",false)) and int(plan.get("target",0))==int(row["spec"]["target"]) and plan.get("ids",[])==built["ids"],tag+" PLAN",plan): return false
    var code: int=9002006
    var body: Dictionary=make_gain(int(row["spec"]["target"]),9900000+gca_seq,1)
    if mode!="BAG":
        code=9002021
        body=make_long(body,int(packet["m_equipFabao_SlotIdx"]),int(packet["m_fabao_to_card_inst_id"]),[])
    var op: Dictionary={"packet":packet,"response_code":code,"result":body}
    # Exercise the same numeric normalization path as journal.commit(), for
    # every recipe/mode, before the direct primitive mutates its own snapshot.
    var candidate: Dictionary=built["genesis"].duplicate(true)
    var full_op: Dictionary=op.duplicate(true)
    full_op["seq"]=1
    full_op["tx_id"]="gcaab:%d"%gca_seq
    full_op["request_code"]=1059
    full_op["dest"]=122
    candidate["responses"].append(full_op)
    var wire: Variant=JSON.parse_string(JSON.stringify(candidate,"",true,true))
    if not gca_need(wire is Dictionary,tag+" JSON_PARSE",wire): return false
    var wire_packet: Dictionary=wire["responses"][0]["packet"]
    # Explicit FLOAT variants exercise the contract even if a future parser
    # chooses INT for whole numbers. Never alter the original candidate.
    var float_packet: Dictionary=wire_packet.duplicate(true)
    var float_ids: Array=[]
    for iid in wire_packet["m_fabao_inst_id"]: float_ids.append(float(iid))
    float_packet["m_fabao_inst_id"]=float_ids
    var float_plan: Dictionary=replay.call("_make_plan",wire["snapshot"],float_packet)
    var ints_ok: bool=float_plan.get("ok",false) and float_plan.get("ids",[]).size()==built["ids"].size()
    if ints_ok:
        for i in range(built["ids"].size()):
            ints_ok=ints_ok and typeof(float_plan["ids"][i])==TYPE_INT and float_plan["ids"][i]==built["ids"][i] and typeof(float_packet["m_fabao_inst_id"][i])==TYPE_FLOAT
    if not gca_need(ints_ok,tag+" JSON_INTEGER_PLAN",{"plan":float_plan,"input":float_ids}): return false
    var bad_packet: Dictionary=float_packet.duplicate(true)
    bad_packet["m_fabao_inst_id"][0]=float(float_ids[0])+0.5
    var bad_plan: Dictionary=replay.call("_make_plan",wire["snapshot"],bad_packet)
    if not gca_need(not bad_plan.get("ok",true),tag+" FRACTIONAL_ID_REJECTED",bad_plan): return false
    var roundtrip: Dictionary=replay.call("replay",wire)
    if not gca_need(roundtrip.get("ok",false) and int(roundtrip.get("response_count",-1))==1,tag+" JSON_FULL_REPLAY",{"reason":roundtrip.get("reason",""),"packet":wire_packet}): return false
    var applied: Dictionary=replay.call("_make_resource",snap,op)
    if not gca_need(applied.get("ok",false),tag+" RESOURCE",applied): return false
    var new_id: int=int(body["m_gain_item"]["m_item_inst_id"]) if code==9002021 else int(body["m_item_inst_id"])
    var checked_states: Array=[snap,roundtrip["snapshot"]]
    for checked_index in range(checked_states.size()):
        var checked_snap: Dictionary=checked_states[checked_index]
        var created: Dictionary=gca_location(checked_snap,new_id)
        var expected_host: int=int(built["primary_host"])
        var expected_slot: int=int(built["slot"]) if expected_host>0 else 200
        var state: bool=not created.is_empty() and int(created["gear"]["m_fabao_id"])==int(row["spec"]["target"]) and int(created["gear"]["m_level"])==1 and int(created["host"])==expected_host and int(created["slot"])==expected_slot
        if not created.is_empty():
            for prop_index in range(3):
                state=state and int(created["gear"].get("m_enchant_prop_id"+str(prop_index+1),-1))==int(row["props"][prop_index])
            state=state and int(created["gear"].get("m_enchant_level",-1))==0 and int(created["gear"].get("m_enchant_exp",-1))==0
        state=state and int(checked_snap["m_money"])==12345
        for iid in built["ids"]:
            state=state and gca_location(checked_snap,int(iid)).is_empty()
        for item in row["spec"]["items"]:
            state=state and gca_stock(checked_snap,int(item))==3
        if int(built["secondary_host"])>0:
            var sec_card: Dictionary={}
            for card in checked_snap["m_card_set"]["m_cards"]:
                if int(card["m_card_inst_id"])==int(built["secondary_host"]): sec_card=card
            state=state and not sec_card.is_empty() and sec_card["m_slots"].is_empty()
        if not gca_need(state,tag+" ATOMIC_STATE "+str(checked_index),{"created":created,"stock":checked_snap["m_other_item_set"]["m_items"]}): return false
    print("A11O8GCAAB_JSON_PASS "+tag)
    print("A11O8GCA_CASE_PASS "+tag)
    return true

func gca_negative_cases(row: Dictionary) -> bool:
    var rid: int=int(row["rid"])
    var built: Dictionary=gca_build(row,"BAG")
    if not gca_need(not built.is_empty(),"NEGATIVE_FIXTURE",rid): return false
    var snap: Dictionary=built["snapshot"]
    var ids: Array=built["ids"].duplicate()
    var packet: Dictionary=built["packet"].duplicate(true)
    var replay: RefCounted=GCAReplay.new()
    if ids.size()>1:
        var duplicate_ids: Array=ids.duplicate()
        duplicate_ids[0]=duplicate_ids[1]
        var dup_packet: Dictionary=make_packet(rid,duplicate_ids,200,0)
        var dup: Dictionary=replay.call("_make_plan",snap,dup_packet)
        if not gca_need(not dup.get("ok",true) and dup.get("reason")=="MAKE_MATERIAL_ID","DUPLICATE_ID",dup): return false
    if ids.size()>1 and int(row["spec"]["materials"].size())>1:
        var reordered: Array=ids.duplicate()
        var tmp: Variant=reordered[0]
        reordered[0]=reordered[reordered.size()-1]
        reordered[reordered.size()-1]=tmp
        var reorder_plan: Dictionary=replay.call("_make_plan",snap,make_packet(rid,reordered,200,0))
        if not gca_need(not reorder_plan.get("ok",true) and reorder_plan.get("reason")=="MAKE_PRIMARY_CONFIG","PRIMARY_MUST_BE_LAST",reorder_plan): return false
    var missing: Array=ids.duplicate()
    missing.remove_at(0)
    var missing_plan: Dictionary=replay.call("_make_plan",snap,make_packet(rid,missing,200,0))
    if not gca_need(not missing_plan.get("ok",true) and missing_plan.get("reason")=="MAKE_MATERIAL_COUNT","MISSING_MATERIAL",missing_plan): return false
    # Unknown assistant returns remain fenced until server-side semantics are source-certified.
    var before: Dictionary=snap.duplicate(true)
    var gain: Dictionary=make_gain(int(row["spec"]["target"]),9910000+gca_seq,1)
    var long_body: Dictionary=make_long(gain,200,0,[{"m_type":2,"m_item_id":7011,"m_item_inst_id":1,"m_level":1}])
    var denied: Dictionary=replay.call("_make_resource",snap,{"packet":packet,"response_code":9002021,"result":long_body})
    if not gca_need(not denied.get("ok",true) and denied.get("reason")=="MAKE_ASSISTANT_RETURN_UNCERTIFIED" and snap==before,"RETURN_FENCE",denied): return false
    # The six mapped base-craft recipes have no Assistant predecessor edge;
    # the six green prototypes have no RecipesMap entry. Both stay fenced.
    for unknown_id in GCA_CREATE_ONLY_IDS+GCA_UNMAPPED_IDS:
        var unknown_packet: Dictionary=make_packet(int(unknown_id),[],200,0)
        var unknown: Dictionary=replay.call("_make_plan",snap,unknown_packet)
        if not gca_need(not unknown.get("ok",true) and unknown.get("reason")=="MAKE_RECIPE_NOT_CERTIFIED","UNROUTED_RECIPE_FENCE",{"id":unknown_id,"result":unknown}): return false
    # The primary's source slot and owner are part of the wire contract.
    var equipped: Dictionary=gca_build(row,"PRIMARY_EQUIPPED")
    var ep: Dictionary=equipped["packet"]
    var wrong_slot: Dictionary=make_packet(rid,equipped["ids"],int(equipped["slot"])-1,int(equipped["primary_host"]))
    var bad_slot: Dictionary=replay.call("_make_plan",equipped["snapshot"],wrong_slot)
    if not gca_need(not bad_slot.get("ok",true) and bad_slot.get("reason")=="MAKE_DESTINATION","PRIMARY_SLOT_FENCE",bad_slot): return false
    var wrong_owner: Dictionary=make_packet(rid,equipped["ids"],int(equipped["slot"]),int(equipped["primary_host"])+1)
    var bad_owner: Dictionary=replay.call("_make_plan",equipped["snapshot"],wrong_owner)
    if not gca_need(not bad_owner.get("ok",true) and bad_owner.get("reason")=="MAKE_PRIMARY_OWNER","PRIMARY_OWNER_FENCE",bad_owner): return false
    print("A11O8GCA_NEGATIVE_PASS recipe=%d"%rid)
    return true

func gca_item_stock_negative(row: Dictionary) -> bool:
    var built: Dictionary=gca_build(row,"BAG")
    if not gca_need(not built.is_empty(),"ITEM_STOCK_FIXTURE",row["rid"]): return false
    var snap: Dictionary=built["snapshot"]
    for item in row["spec"]["items"]:
        var iid: int=int(item)
        var required: int=int(row["spec"]["items"][item])
        for stock_row in snap["m_other_item_set"]["m_items"]:
            if int(stock_row["m_item_id"])==iid:
                stock_row["m_quantity"]=required-1
        var plan: Dictionary=GCAReplay.new().call("_make_plan",snap,built["packet"])
        if not gca_need(not plan.get("ok",true) and plan.get("reason")=="MAKE_ITEM_STOCK","ITEM_STOCK_FENCE",{"rid":row["rid"],"item":iid,"plan":plan}): return false
    print("A11O8GCA_ITEM_STOCK_PASS recipe=%d"%int(row["rid"]))
    return true

func gca_gate_case(row: Dictionary,mode: String) -> bool:
    var built: Dictionary=gca_build(row,mode)
    if not gca_need(not built.is_empty(),"GATE_FIXTURE",{"rid":row["rid"],"mode":mode}): return false
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var path: String=temp.replace("\\","/").path_join("JN_A11O7B_O8GCAAB_%d_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec(),gca_seq])
    var writer: RefCounted=WriterScript.new()
    # Check the actual inherited O7B fence before writing any test file.
    var path_ok: bool=path.is_absolute_path() and path.get_file().begins_with("JN_A11O7B_") and not DirAccess.dir_exists_absolute(path) and not FileAccess.file_exists(path)
    var project: String=ProjectSettings.globalize_path("res://").replace("\\","/").trim_suffix("/")
    var user_root: String=ProjectSettings.globalize_path("user://").replace("\\","/").trim_suffix("/")
    var canonical_path: String=path.simplify_path().to_lower()
    for denied in [project,project.get_base_dir().path_join("_SAVE"),user_root]:
        var denied_path: String=str(denied).simplify_path().to_lower()
        path_ok=path_ok and canonical_path!=denied_path and not canonical_path.begins_with(denied_path+"/")
    if not gca_need(path_ok and writer.call("_root_prefix")=="JN_A11O7B_" and writer.call("_root_fence")=="A11O7B_TEST_ONLY","GATE_ROOT_CONTRACT",path): return false
    var mkdir_rc: int=DirAccess.make_dir_absolute(path)
    if not gca_need(mkdir_rc==OK,"GATE_ROOT_MKDIR",{"path":path,"code":mkdir_rc}): return false
    var marker_path: String=path.path_join("ISOLATED_ONLY.txt")
    if not gca_need(put(marker_path,"A11O8GCA_TEST_ONLY"),"GATE_ROOT_NEGATIVE_MARKER_WRITE",marker_path): return false
    var rejected: bool=not writer.call("attach",path)
    if not gca_need(rejected and not writer.call("load_latest").get("ok",false),"GATE_ROOT_BAD_MARKER_REJECTED",path): return false
    if not gca_need(put(marker_path,"A11O7B_TEST_ONLY") and FileAccess.get_file_as_string(marker_path)=="A11O7B_TEST_ONLY","GATE_ROOT_MARKER",marker_path): return false
    if not gca_need(writer.call("attach",path) and not writer.call("attach",path) and writer.call("load_latest").get("generation",-1)==0,"GATE_ROOT_ATTACH",path): return false
    print("A11O8GCAA_GATE_PASS ROOT "+mode+" "+str(row["rid"]))
    publications.clear()
    writer.connect("committed",Callable(self,"_on_publish"))
    var genesis: Dictionary=built["genesis"]
    var first: Dictionary=writer.call("commit",genesis,0,"")
    if not gca_need(first.get("ok",false) and first.get("generation")==1 and publications.size()==1 and _events().is_empty(),"GATE_GENESIS",first): return false
    var gate: RefCounted=MakeGateScript.new()
    if not gca_need(gate.call("open_session",writer),"GATE_SESSION",path): return false
    var current: Dictionary=writer.call("load_latest")
    var packet: Dictionary=built["packet"]
    var ticket: Dictionary=make_begin(gate,current,packet)
    if not gca_need(packet_is(ticket,1059,packet,1) and stable(writer,first,1),"GATE_PENDING",ticket): return false
    var code: int=9002006
    var gain: Dictionary=make_gain(int(row["spec"]["target"]),9920000+gca_seq,1)
    var body: Dictionary=gain
    if mode!="BAG":
        code=9002021
        body=make_long(gain,int(packet["m_equipFabao_SlotIdx"]),int(packet["m_fabao_to_card_inst_id"]),[])
    var after: Dictionary=make_answer(gate,ticket,code,body)
    if not after.get("ok",false):
        var diagnostic: Dictionary={"receipt":after,"path":path,"journal_unchanged":stable(writer,first,1),"publications":publications.size(),"packet":packet}
        if not gca_need(false,"GATE_COMMIT",diagnostic): return false
    if not gca_need(after.get("generation")==2 and after.get("published",false) and not after.get("gameplay_authorized",true) and after.get("master_blocked")==14,"GATE_COMMIT",after): return false
    var final: Dictionary=after.get("projection",{}).get("snapshot",{})
    var new_id: int=int(gain["m_item_inst_id"])
    var new_loc: Dictionary=gca_location(final,new_id)
    var ok: bool=false
    if not new_loc.is_empty():
        if int(built["primary_host"])>0:
            ok=int(new_loc["gear"]["m_fabao_id"])==int(row["spec"]["target"]) and int(new_loc["host"])==int(built["primary_host"]) and int(new_loc["slot"])==int(built["slot"])
        else:
            ok=int(new_loc["gear"]["m_fabao_id"])==int(row["spec"]["target"]) and int(new_loc["host"])==0 and int(new_loc["slot"])==200
    for iid in built["ids"]:
        ok=ok and gca_location(final,int(iid)).is_empty()
    for item in row["spec"]["items"]:
        ok=ok and gca_stock(final,int(item))==3
    if int(built["secondary_host"])>0:
        var sec_card: Dictionary={}
        for card in final["m_card_set"]["m_cards"]:
            if int(card["m_card_inst_id"])==int(built["secondary_host"]): sec_card=card
        ok=ok and not sec_card.is_empty() and sec_card["m_slots"].is_empty()
    if not gca_need(ok,"GATE_FINAL_STATE",{"created":new_loc,"secondary_host":built["secondary_host"]}): return false
    # The expected event sequence is calculated independently from the fixture
    # arrangement, not copied from the publisher or its recipe lookup.
    var expected_events: Array=[_event_row("Event_CardList_Changed",null)]
    if int(built["secondary_host"])>0:
        expected_events.append(_event_row("Event_Card_Changed",int(built["secondary_host"])))
    if int(built["primary_host"])>0:
        expected_events.append(_event_row("Event_Card_Changed",int(built["primary_host"])))
    expected_events.append(_event_row("Event_FabaoList_Changed",null))
    for item_id in row["spec"]["items"]:
        expected_events.append(_event_row("Event_ItemList_Changed",null))
    expected_events.append(_event_row("Event_FabaoList_Changed",new_id))
    if int(built["primary_host"])>0:
        expected_events.append(_event_row("Event_FabaoList_Changed",new_id))
        expected_events.append(_event_row("Event_Card_Changed",int(built["primary_host"])))
    expected_events.append(_event_row("Event_Money_Changed",null))
    var event_ok: bool=publications.size()==2 and _events()==expected_events and publications.back()["generation"]==2 and publications.back()["token"]==after["token"]
    if not gca_need(event_ok and not gate.call("has_pending"),"GATE_EVENT_SEQUENCE",{"actual":publications,"expected":expected_events,"rid":row["rid"]}): return false
    print("A11O8GCAA_GATE_PASS EVENTS "+mode+" "+str(row["rid"]))
    # Every durable witness must also reject duplicate acknowledgments and
    # preserve the entire journal after reopening in a fresh session.
    var dup: Dictionary=make_answer(gate,ticket,code,body)
    var reopen: RefCounted=WriterScript.new()
    var fresh: RefCounted=MakeGateScript.new()
    if not gca_need(not dup.get("ok",true) and stable(writer,after,2) and reopen.call("attach",path) and reopen.call("load_latest")==after and fresh.call("open_session",reopen),"GATE_REOPEN",{"path":path,"duplicate":dup}): return false
    var already: Dictionary=fresh.call("begin",str(ticket["tx_id"]),1059,122,packet,int(after["generation"]),str(after["token"]))
    if not gca_need(not already.get("ok",true) and already.get("reason")=="REQUEST_ID_ALREADY_COMMITTED" and not fresh.call("has_pending") and gate.call("close_session") and fresh.call("close_session") and stable(writer,after,2),"GATE_DURABLE_DUPLICATE",already): return false
    print("A11O8GCAA_GATE_PASS REOPEN "+mode+" "+str(row["rid"]))
    fresh=null
    reopen=null
    gate=null
    writer=null
    var files: PackedStringArray=DirAccess.get_files_at(path)
    var exact_files: Array=["ISOLATED_ONLY.txt","commit_000001.json","commit_000002.json"]
    if not gca_need(files.size()==3 and DirAccess.get_directories_at(path).is_empty(),"GATE_CLEANUP_FILESET",files): return false
    for f in files:
        if not gca_need(exact_files.has(f) and DirAccess.remove_absolute(path.path_join(f))==OK,"GATE_CLEANUP_FILE",f): return false
    if not gca_need(DirAccess.remove_absolute(path)==OK,"GATE_CLEANUP",path): return false
    print("A11O8GCAA_GATE_PASS CLEANUP "+mode+" "+str(row["rid"]))
    return true

func _run() -> void:
    var args: PackedStringArray=OS.get_cmdline_user_args()
    if not gca_need(args.size()==2 and args[0].begins_with("--o8gca-element=") and args[1].begins_with("--o8gca-color="),"BATCH_ARGS",args): return
    var element: String=args[0].trim_prefix("--o8gca-element=")
    var color: String=args[1].trim_prefix("--o8gca-color=")
    if not element in ["xb","yb","tb"] or not color in ["blue","purple","orange"]:
        gca_need(false,"BATCH_RANGE",{"element":element,"color":color}); return
    var cases: Array=[]
    for row in GCA_CASES:
        if row["element"]==element and row["color"]==color:
            cases.append(row)
    if not gca_need(not cases.is_empty(),"BATCH_EMPTY",{"element":element,"color":color}): return
    var bag_count: int=0
    var primary_count: int=0
    var secondary_count: int=0
    var both_count: int=0
    var gate_count: int=0
    for index in range(cases.size()):
        var row: Dictionary=cases[index]
        if not gca_case(row,"BAG"): return
        bag_count+=1
        await process_frame
        if not gca_case(row,"PRIMARY_EQUIPPED"): return
        primary_count+=1
        await process_frame
        var spec: Dictionary=row["spec"]
        var has_secondary: bool=int(spec["material_count"])>1
        if has_secondary:
            if not gca_case(row,"SECONDARY_EQUIPPED"): return
            secondary_count+=1
            await process_frame
            if both_count==0:
                if not gca_case(row,"BOTH_EQUIPPED"): return
                both_count+=1
                await process_frame
        if index==0:
            var negative_row: Dictionary=row
            for candidate in cases:
                if int(candidate["spec"]["material_count"])>1:
                    negative_row=candidate
                    break
            if not gca_negative_cases(negative_row): return
            var item_tested: bool=false
            for candidate in cases:
                if not candidate["spec"]["items"].is_empty():
                    if not gca_item_stock_negative(candidate): return
                    item_tested=true
                    break
            if not item_tested:
                print("A11O8GCA_ITEM_STOCK_PASS none_for_family")
        # One durable request/response commit per element/color family.
        # Prefer the hardest source-valid arrangement: primary and secondary
        # materials equipped on separate cards at their source-defined slot.
        if index==0:
            var gate_row: Dictionary=row
            for candidate in cases:
                if int(candidate["spec"]["material_count"])>1:
                    gate_row=candidate
                    break
            var gate_mode: String="BOTH_EQUIPPED" if int(gate_row["spec"]["material_count"])>1 else "PRIMARY_EQUIPPED"
            if not gca_gate_case(gate_row,gate_mode): return
            gate_count+=1
            for candidate in cases:
                if not candidate["spec"]["items"].is_empty():
                    if not gca_gate_case(candidate,"PRIMARY_EQUIPPED"): return
                    gate_count+=1
                    break
    print("A11O8GCA_ASSISTANT_SMOKE_PASS element=%s color=%s recipes=%d bag=%d primary_equipped=%d secondary_equipped=%d both_equipped=%d gate=%d master_blocked=14"%[element,color,cases.size(),bag_count,primary_count,secondary_count,both_count,gate_count])
    quit(0)
