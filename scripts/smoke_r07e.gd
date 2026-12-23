extends SceneTree

var required: Array = ["UIPlay/MainMenu/btn-chongzhi-nor.png", "UIPlay/MainMenu/btn-chongzhi-select.png", "UIPlay/MainMenu/btn-gonghui-nor.png", "UIPlay/MainMenu/btn-gonghui-sel.png", "UIPlay/PlayerInfo/am.png", "UIPlay/PlayerInfo/pm.png", "UIFont/shijian40hao.fnt", "UIFont/shijian40hao_0.png", "UIFont/20haohan.fnt", "UIFont/20haohan_0.png", "UIFont/30haohan.fnt", "UIFont/30haohan_0.png", "UIFont/35haohan.fnt", "UIFont/35haohan_0.png", "UIPlay/k-scale.png", "UIPlay/beijing-mid.png", "UIPlay/beijing-title.png", "UIDec/zs_diaojia.png", "UIPlay/btn-back.png", "UICellBack/cellBack_Style2_nor.png", "UICellBack/cellBack_sel_hui.png", "UIPlay/CardList/page.png", "UIPlay/FormMain/FormMain_diao.png", "UIPlay/tab-nor.png", "UIPlay/tab-sel.png", "UIPlay/Sociaty/rank_normal.png", "UIPlay/Sociaty/rank_hover.png", "UIPlay/Market/shouchongBg.png", "UIPlay/MainMenu/btn-checkin-nor.png", "UIPlay/MainMenu/btn-checkin-select.png", "UIPlay/MainMenu/btn-mail-nor.png", "UIPlay/MainMenu/btn-mail-select.png", "UIPlay/MainMenu/btn-huodong-nor.png", "UIPlay/MainMenu/btn-huodong-select.png", "UIPlay/MainMenu/btn-levelReward-nor.png", "UIPlay/MainMenu/btn-levelReward-sel.png", "UIPlay/PlayerInfo/xinxidiban.png", "UIPlay/PlayerInfo/time_operate.png", "UIPlay/PlayerInfo/btn_ok_normal.png", "UIPlay/PlayerInfo/btn_ok_disable.png", "UIPlay/btn-2-nor.png", "UIPlay/btn-2-sel.png", "Cards/head/0.png"]

func _initialize() -> void:
    for p0 in required:
        var p: String = "res://legacy_res/" + str(p0)
        if not ResourceLoader.exists(p):
            push_error("R0.7E_SMOKE_FAIL: missing " + str(p0))
            quit(31)
            return

    for fpath in [
        "res://legacy_res/UIFont/shijian40hao.fnt",
        "res://legacy_res/UIFont/20haohan.fnt",
        "res://legacy_res/UIFont/30haohan.fnt",
        "res://legacy_res/UIFont/35haohan.fnt"
    ]:
        var font_res = load(fpath)
        if font_res == null:
            push_error("R0.7E_SMOKE_FAIL: font load " + fpath)
            quit(32)
            return

    if not FileAccess.file_exists("res://legacy_ui/native_layer2_blueprint.json"):
        push_error("R0.7E_SMOKE_FAIL: blueprint missing")
        quit(33)
        return

    print("R0.7E_SMOKE_PASS")
    print("required_assets=", required.size())
    print("native_fonts=4")
    quit(0)
