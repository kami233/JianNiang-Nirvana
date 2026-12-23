extends "res://scripts/original_brain/original_battle_skill_report_identity_stage93d7l7.gd"
# Separate pinned synthetic expansion; parent projector is unchanged.
const EXP_CASE_SHA="77ad103fde2f3d045bd10916b889c9ec2fd415f69fb01f6c7188f9871bb0c52f"
const EXP_SOURCE_SHA="4b8ab8094ce54a35f16bd1251df5a425707acd14b761d0b45a21ecb4537fe9bf"
func scope_l7() -> bool:
    return OS.get_environment("JN_O13_T8L7B_EXPLICIT_TEST")=="1" and super.scope_l7()
func cases_l7() -> Variant:
    if not scope_l7():return null
    return Calc.new().pinned_l2("JN_O13_T8L7B_CASES",EXP_CASE_SHA)
func source_l7() -> Variant:
    if not scope_l7():return null
    return Calc.new().pinned_l2("JN_O13_T8L7B_SOURCE",EXP_SOURCE_SHA)
