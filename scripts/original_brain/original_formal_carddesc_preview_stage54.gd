extends RefCounted
# Source: Cards/p5796370.lua, CardDesc/p15650200.lua, UICardDesc(false),
# SCCard.GetExternBuffListWithForm and GPlayHelper.GetHpAttandDefNum.
# Only Ninghai virtual preview with no equipped instance/form/guild bonus.
# No GCard activation, no fake owned instance, no HP mutation.
func resolve_preview(card_id: int, level: int) -> Dictionary:
    if card_id != 156502004 or level < 1 or level > 60:
        return {"ok":false,"reason":"OUTSIDE_CERTIFIED_VIRTUAL_CONFIG"}
    # Only talent break +0.13; it is not hp_max+, att+ or def+.
    # No m_card_inst_id => no compose or activated relation; no support form.
    # Guild is an explicit baseline, not a claim about the player's guild.
    return {"ok":true,"card_id":card_id,"level":level,"hp":570+level*27,"att":288+level*13,"def":142+level*8,"mode":"SOURCE_VIRTUAL_PREVIEW","owned_instance":false,"guild_status":"BASELINE_ZERO_NOT_LIVE","master_blocked":14}
