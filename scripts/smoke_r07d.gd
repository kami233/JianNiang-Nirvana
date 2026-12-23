extends SceneTree

var required: Array = ["UIPlay/MainMenu/ding.png", "UIPlay/MainMenu/btn_add_normal.png", "UIPlay/MainMenu/btn_add_select.png", "UIPlay/MainMenu/jingyan.png", "UIPlay/MainMenu/tili.png", "Cards/head/0.png", "UIPlay/MainMenu/di2.png", "UIPlay/MainMenu/btn-jianji-nor.png", "UIPlay/MainMenu/btn_jianji_select.png", "UIPlay/MainMenu/btn-zhuangbei-nor.png", "UIPlay/MainMenu/btn_zhuangbei_select.png", "UIPlay/MainMenu/btn_zhushou_normal.png", "UIPlay/MainMenu/btn_zhushou_select.png", "UIPlay/MainMenu/btn_peiyang_normal.png", "UIPlay/MainMenu/btn_peiyang_select.png", "UIPlay/MainMenu/btn_gonggao_nor.png", "UIPlay/MainMenu/btn_gonggao_sel.png", "UIPlay/MainMenu/btn-gongneng2-nor.png", "UIPlay/MainMenu/btn-gongneng-nor.png", "UIPlay/MainMenu/btn_gongneng_select.png", "UIPlay/MainMenu/icon_gnzs_1.png", "UIPlay/MainMenu/icon_gnzs_2.png", "UIPlay/MainMenu/icon_gnzs_3.png", "UIPlay/MainMenu/zuobian.png", "UIPlay/MainMenu/btn-fenjie-nor.png", "UIPlay/MainMenu/btn_fenjie_select.png", "UIPlay/MainMenu/btn_beibao_normal.png", "UIPlay/MainMenu/btn_beibao_select.png", "UIPlay/MainMenu/btn_rw_normal.png", "UIPlay/MainMenu/btn_rw_select.png", "UIPlay/MainMenu/btn_jl_normal.png", "UIPlay/MainMenu/btn_jl_select.png", "UIPlay/MainMenu/btn_friend_normal.png", "UIPlay/MainMenu/btn_friend_select.png", "UIPlay/MainMenu/btn-tujian-nor.png", "UIPlay/MainMenu/btn_tujian_select.png", "UIPlay/MainMenu/btn_gl_normal.png", "UIPlay/MainMenu/btn_gl_select.png", "UIPlay/PlayerInfo/xinxidiban.png", "UIPlay/PlayerInfo/exp_bar.png", "UIPlay/PlayerInfo/energy_bar.png", "UIPlay/PlayerInfo/time_operate.png", "UIPlay/PlayerInfo/btn_ok_normal.png", "UIPlay/PlayerInfo/btn_ok_disable.png", "UIPlay/btn-2-nor.png", "UIPlay/btn-2-sel.png"]

func _initialize() -> void:
    for path_value in required:
        var p: String = "res://legacy_res/" + str(path_value)
        if not ResourceLoader.exists(p):
            push_error("R0.7D_SMOKE_FAIL: missing " + str(path_value))
            quit(21)
            return

    if not FileAccess.file_exists("res://legacy_ui/hardware_blueprint_r07d.json"):
        push_error("R0.7D_SMOKE_FAIL: hardware blueprint missing")
        quit(22)
        return

    print("R0.7D_SMOKE_PASS")
    print("required_assets=", required.size())
    quit(0)
