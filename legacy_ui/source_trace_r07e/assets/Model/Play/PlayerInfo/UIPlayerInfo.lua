require "Model.Config.Levels"
module("Model.Play.PlayerInfo.UIPlayerInfo", MOInherit(Model.Base.UIBase))

function OnActivate(self)
	local scheduler = CCDirector:sharedDirector():getScheduler()
	self.m_timerEntry = scheduler:scheduleScriptFunc(function(dt) self:UpdateTimer(dt) end, 1, false)
	self.m_handlerEventBaseInfoChanged = GBaseInfo:AddListener("Event_BaseInfo_Changed",function(args) self.m_leftTime = nil Update(self,args) end)
 
	
	
	self.m_handlerEvent1 = GBaseInfo:AddListener("Event_BugEnergy_Changed",function () self.RefEnregyBuyTimes(self)	end)

	self.m_handlerEventNameChanged = GBaseInfo:AddListener("Event_Name_Changed",function () self:Update() end)
	
	Update(self)
	
	--self.idChangeCamp:setTouchEnabled(false)
	--self.idChangeCamp:setEnabled(false)

	--self:OnInitData()
end

function OnDeactivate(self)
	local scheduler = CCDirector:sharedDirector():getScheduler()
	scheduler:unscheduleScriptEntry(self.m_timerEntry)
	GBaseInfo:RemoveListener("Event_BaseInfo_Changed",self.m_handlerEventBaseInfoChanged)
	
	GBaseInfo:RemoveListener("Event_BugEnergy_Changed",self.m_handlerEvent1)
	GBaseInfo:RemoveListener("Event_Name_Changed",self.m_handlerEventNameChanged)

	--self:OnExitData()
end

function OnInitData(self)
	local scheduler = CCDirector:sharedDirector():getScheduler()
	self.m_timerEntry = scheduler:scheduleScriptFunc(function(dt) self:UpdateTimer(dt) end, 1, false)
	--self.m_timerEntry1 = scheduler:scheduleScriptFunc(function(dt) self:UpdateTimerScreenCover(dt) end, 0.5, false)
	--self.m_timerEntry1 = scheduler:scheduleScriptFunc(function(dt) self:UpdateTimerScreenCover(dt) end, 0.01, false)
	self.m_handlerEventBaseInfoChanged = GBaseInfo:AddListener("Event_BaseInfo_Changed",function(args) self.m_leftTime = nil Update(self,args) end)
	
	self.m_handlerEvent1 = GBaseInfo:AddListener("Event_BugEnergy_Changed",function () self.RefEnregyBuyTimes(self)	end)

	self.m_handlerEventNameChanged = GBaseInfo:AddListener("Event_Name_Changed",function () self:Update() end)
	
	Update(self)
end

function OnExitData(self)
	local scheduler = CCDirector:sharedDirector():getScheduler()
	scheduler:unscheduleScriptEntry(self.m_timerEntry)
	--scheduler:unscheduleScriptEntry(self.m_timerEntry1)
	GBaseInfo:RemoveListener("Event_BaseInfo_Changed",self.m_handlerEventBaseInfoChanged)
	
	GBaseInfo:RemoveListener("Event_BugEnergy_Changed",self.m_handlerEvent1)
	GBaseInfo:RemoveListener("Event_Name_Changed",self.m_handlerEventNameChanged)
end

function UpdateTimer(self,dt)
	if not self.m_leftTime then
		return
	end
	self:ClockEffect()

	self.idServerTime:setString(os.date("%Y/%m/%d      %H:%M:%S"))
	
	if GBaseInfo:GetEnergy() >= 100 then		
		--self.idTimeText:setString("00:00:00")
		self.idTimeText:setString("00:00")
		self.idAllResText:setString("00:00:00")
		self.m_leftTime = 6*60
		return
	end
	self.m_leftTime = self.m_leftTime - dt
	if self.m_leftTime<0 then
		self.m_leftTime = 6*60
		--self.idEnergy:SetValue(GBaseInfo:GetEnergy())
		-- GBaseInfo:AddEnergy(1,true)
	end
	self.idTimeText:setString(FormatTimeForEnergy(self.m_leftTime))
	local currEnery = (100 - GBaseInfo:GetEnergy()-1)
	local lefttime = currEnery*360 + self.m_leftTime
	self.idAllResText:setString(FormatTime(lefttime))

	-- -- LiuLiang add
	-- local energy = GBaseInfo:GetEnergy()
	-- self.idEnergy:setString(""..energy.."/".. 100)
	-- self.idEnergyProgress:setPercentage(energy*100/100)

	self:UpdateEnergy()
	
	
	
	
end

function UpdateTimerScreenCover(self,dt)
	self.srceencoverbg:setVisible(true)
end



function FormatTime(time)
	local time = math.floor(time)
	local hour = math.floor(time/60/60)
	local min = math.floor(time/60)
	local minite = min - hour * 60
	local second = time - min*60
	return string.format("%02d:%02d:%02d",hour,minite,second)
end

function FormatTimeForEnergy(time)
	local time = math.floor(time)
	local hour = math.floor(time/60/60)
	local min = math.floor(time/60)
	local minite = min - hour * 60
	local second = time - min*60
	return string.format("%02d:%02d",minite,second)
end

function Update(self)
	self.idName:setString(GBaseInfo:GetMasterName());

	-- 设置公会名字
	local sociatyTmpInfo = GSociatyInfo:GetSociatyInfoList()
	if sociatyTmpInfo then
		local sociatyInfo =  sociatyTmpInfo.m_Info
		if sociatyInfo then
			self.idSociatyName:setString(sociatyInfo.m_name)
			self.idSociatyName:setColor(ccc3(0xFF,0xFF,0xFF))
		else
			self.idSociatyName:setString("无")
			self.idSociatyName:setColor(ccc3(0x53,0x91,0x88))
		end
	else
		self.idSociatyName:setString("无")
	end

	-- 设置头像
	local icon_itemId = GBaseInfo:GetIcon()
	--self.idMasterHead:setDisplayFrameWithFile("Res/PlayerHead/head-"..icon..".png")
	--self.idMasterHead:setDisplayFrameWithFile("Res/PlayerHead/head-"..icon..".png")
	local icon_id = GIconList:GetIconIdFromItemId(icon_itemId)
	self.idMasterHead:setDisplayFrameWithFile("Res/Cards/head/head-"..icon_id..".png")
	

	-- LiuLiang pass
	-------------------------------------------------------------
	-- local camp = GBaseInfo:GetCamp()
	-- if camp == 0 then
	-- 	self.idCamp:setString("商")
	-- else
	-- 	self.idCamp:setString("周")
	-- end
	-- self.idWei:setString(GBaseInfo:GetPrestige())	
	-------------------------------------------------------------
	
	-- 设置 经验条
	local curlevelexp = Model.Config.Levels.GetMasterLevelExp(GBaseInfo:GetLevel())
	local exp = GBaseInfo:GetExp()
	--self.idExpText:setString(""..exp.."/"..curlevelexp.." ("..(math.floor(exp/curlevelexp*100)).."%)")
	self.idExp:setString(exp.."/"..curlevelexp)
	self.idExpProgress:setPercentage(exp*100/curlevelexp)

	self:UpdateEnergy()

	-- 设置玩家等级
	self.idLv:setString("Lv. "..GBaseInfo:GetLevel())


	-- LiuLiang pass
	--------------------------------------------------------------------------------------
	-- local curlevelexp = Model.Config.Levels.GetMasterLevelExp(GBaseInfo:GetLevel())
	
	-- local percentage = self.idExpProgress:getPercentage()
	-- if exp*100/curlevelexp > percentage then
	-- 	self.idExpProgress:stopAllActions()
	-- 	local action = CCProgressFromTo:create(0.5,percentage,exp*100/curlevelexp)
	-- 	self.idExpProgress:runAction(action)
	-- else	
	-- 	self.idExpProgress:stopAllActions()
	-- 	local action = CCProgressFromTo:create(0.5,1,exp*100/curlevelexp)
	-- 	self.idExpProgress:runAction(action)
	-- 	self.idExpProgress:setPercentage(exp*100/curlevelexp);	
	-- end
	
	--self.idExpProgressText:setString("经验:");	
	--------------------------------------------------------------------------------------
	
	--self.idLv:SetType("lv")
	--self.idExp:SetType("exp")
	self.idPriesthood:SetType("priesthood")	
	self.idExploit:SetType("exploit")
	--self.idGold:SetType("gold")
	--self.idMoney:SetType("money")
	--self.idEnergy:SetType("ti")
	
	--self.idLv:SetValue(GBaseInfo:GetLevel())
	--self.idExp:SetValue(GBaseInfo:GetExp())
	self.idPriesthood:SetValue(GBaseInfo:GetPriesthood())	
	self.idExploit:SetValue(GBaseInfo:GetExploit())
	self.idGold:SetValue(GBaseInfo:GetGold())
	self.idMoney:SetValue(GBaseInfo:GetMoney())
	--self.idEnergy:SetValue(GBaseInfo:GetEnergy())
	
	if not self.m_leftTime then
		local ui = CCModelManager:SharedManager():GetRootModel():FindModelComponent("/Play/HeadInfo","UI"):GetRootNode()
		self.m_leftTime = ui.m_leftTime
		if GBaseInfo:GetEnergy()>=100 then --当前燃料值
			--self.idTimeText:setString("00:00:00")
			self.idTimeText:setString("00:00")
			self.idAllResText:setString("00:00:00")
		else
			--self.idTimeText:setString(FormatTime(self.m_leftTime))
			self.idTimeText:setString(FormatTimeForEnergy(self.m_leftTime))
			local currEnery = (100 - GBaseInfo:GetEnergy()-1)
			local lefttime = currEnery*360 + self.m_leftTime
			self.idAllResText:setString(FormatTime(lefttime))
		end
	end	
	
	self.idServerTime:setString(os.date("%Y/%m/%d      %H:%M:%S"))
	
	--全部恢复时间
	--self.idAllResText:setString("00:00:00")
	
	--已购买次数
	--self.idBuyTimeText:setString(GBaseInfo:GetEnergyBuyTimes().."/"..GBaseInfo:GetEnergyBuyMaxTimes())
	
end

function RefEnregyBuyTimes(self)
	--self.idBuyTimeText:setString(GBaseInfo:GetEnergyBuyTimes().."/"..GBaseInfo:GetEnergyBuyMaxTimes())
end

-- LiuLIang pass

-- function idPay_OnTouch(self,eventType)
-- 	if eventType == CCTOUCHENDED then
-- 		local ui = GPlay:AddUI("Pay")
-- 		--Brocast:ShowMessage("封测版本暂时不开放充值！","red");
-- 		self.m_script:RemoveSelf()
-- 	end
-- end

function idButtonsLayer1_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		local ui = GPlay:AddUI("Pay")
		self:BeginAnimation()
	end
end

function idButtonsLayer2_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		if GBaseInfo:GetEnergy() >= 255 then
			Brocast:ShowMessage("燃料已达上限，无法购买","red")
			return 
		end
		
		if GBaseInfo:GetEnergyBuyTimes() >= GBaseInfo:GetEnergyBuyMaxTimes() then
			ShowGoldNotEnough("#FFFFFF今日已购买燃料次数"..GBaseInfo:GetEnergyBuyTimes().."次！         购买燃料次数不足，提高VIP等级可获得更多次数")
			return 
		end
		
		
		local n = GBaseInfo:GetEnergyBuyLeftTimes()
		local okfunc = function ()   GPlay:OpenItemShopList("energy") end
		OkCancelDlg:Show("#FFFFFF你可花费#00FF00"..GBaseInfo:GetBuyEnergyCost().."钻石#FFFFFF购买一管燃料。今天还可购买#00FF00"..n.."次。",okfunc,nil,0,"购买")
	end
end

function idButtonsLayer3_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		local ui = GPlay:AddUI("Active")
		if ui then
			ui:ShowActive("招财")
			self:BeginAnimation()
			
		end	
	end
end


function idBuy_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		
		if GBaseInfo:GetEnergy() >= 255 then
			Brocast:ShowMessage("燃料已达上限，无法购买","red")
			return 
		end
		
		if GBaseInfo:GetEnergyBuyTimes() >= GBaseInfo:GetEnergyBuyMaxTimes() then
			ShowGoldNotEnough("#FFFFFF今日已购买燃料次数"..GBaseInfo:GetEnergyBuyTimes().."次！         购买燃料次数不足，提高VIP等级可获得更多次数")
			return 
		end
		
		
		local n = GBaseInfo:GetEnergyBuyLeftTimes()
		local okfunc = function ()   GPlay:OpenItemShopList("energy") end
		OkCancelDlg:Show("#FFFFFF你可花费#00FF00"..GBaseInfo:GetBuyEnergyCost().."钻石#FFFFFF购买一管燃料。今天还可购买#00FF00"..n.."次。",okfunc,nil,0,"购买")
	end
end
 
function idChangeCamp_OnTouch(self,eventType)	
	if eventType == CCTOUCHENDED then
		ShowChangeNickname();
		--do return end
		--[[if GBaseInfo:GetGold() < 100 then
			OkCancelDlg:Show("#FFFFFF修改昵称，钻石不足",nil,nil,1)
			return
		end--]]
--[[		local okfunc = function () end --self.m_script:ChangeCamp() end
		local camp = GBaseInfo:GetCamp()
		if camp == 0 then
			OkCancelDlg:Show("#FFFFFF更改昵称11钻石！",okfunc)
		else
			OkCancelDlg:Show("#FFFFFF更改昵称22钻石！",okfunc)
		end--]]
	end
end

function idChangeHead_OnTouch(self,eventType)	
	if eventType == CCTOUCHENDED then
		print("更换头像")

		local uicomp = CCModelManager:SharedManager():GetRootModel():FindModelComponent("/Play/ChangeHeadIcon","UI")
		local ui
		if not uicomp then
			ui = GPlay:AddUI("ChangeHeadIcon")
		else
			ui = uicomp:GetRootNode()
		end
	end
end

function UpdateEnergy(self)
	-- LiuLiang add
	local energy = GBaseInfo:GetEnergy()
	-- 燃料 具体数值 无须显示
	--self.idEnergy:setString(""..energy.."/".. 100)
	self.idEnergyProgress:setPercentage(energy*100/100)
end

function idOk_OnTouch(self,eventType)	
	if eventType == CCTOUCHENDED then
		local tmpModel = GPlay:GetModel():GetComponent("PlayerInfo_begin")
		if tmpModel then
			local itemModel = tmpModel:GetRootNode()
			itemModel:OnExitData()
			itemModel:removeFromParent()

			GPlay:GetModel():RemoveComponent("PlayerInfo_begin")
		end

		---------------------------------------------------------------

		local tl=CCATimeLineManager:SharedManager():PlayTimeLine("Model/Play/Effect/TLWanjiaxinxi_A_jiemian_shouhui");
		if not tl then
			return ;
		end

		local obj = tl:GetBinderObject();

		local btnMenu = GPlay:FindModelComponent("/Play/BottomMenu","Script");
		if btnMenu then
			local btnMenuUI = btnMenu.m_ui;
			btnMenuUI.idScreencoverbg:setVisible(false)
			btnMenuUI:addChild(obj);
		end

		local dlgComponent = CCMUIComponent:create("Model/Play/PlayerInfo/UIPlayerInfo")
		dlgComponent:SetName("PlayerInfo_end");
		GPlay:GetModel():AddComponent(dlgComponent);
		dlgComponent:GetRootNode():setPositionX(0)
		dlgComponent:GetRootNode():setPositionY(440)
		dlgComponent:GetRootNode():OnInitData()

		local frameSize = CCDirector:sharedDirector():getVisibleSize()

		obj.idAutoClippingNode_0:setPositionX(frameSize.width/2)
		obj.idAutoClippingNode_0:setPositionY(frameSize.height)

		obj.idWanjiaxinxi_A_jiemian:addChild(dlgComponent:GetRootNode())

		--------------------------------------------------------------------------

		self:StartCoroutine("CloseAnimation", "CloseAnimation")
	end
end

function CloseAnimation(self)

	coroutine.yield(WaitForSeconds(0.5))

	local tmpModel = GPlay:GetModel():GetComponent("PlayerInfo_end")
	if tmpModel then
		local itemModel = tmpModel:GetRootNode()
		itemModel:OnExitData()
		itemModel:removeFromParent()

		GPlay:GetModel():RemoveComponent("PlayerInfo_end")
	end
end

function BeginAnimation(self)
	local tmpModel = GPlay:GetModel():GetComponent("PlayerInfo_begin")
		if tmpModel then
			local itemModel = tmpModel:GetRootNode()
			itemModel:OnExitData()
			itemModel:removeFromParent()

			GPlay:GetModel():RemoveComponent("PlayerInfo_begin")
		end

		---------------------------------------------------------------

		local tl=CCATimeLineManager:SharedManager():PlayTimeLine("Model/Play/Effect/TLWanjiaxinxi_A_jiemian_shouhui");
		if not tl then
			return ;
		end

		local obj = tl:GetBinderObject();

		local btnMenu = GPlay:FindModelComponent("/Play/BottomMenu","Script");
		if btnMenu then
			local btnMenuUI = btnMenu.m_ui;
			btnMenuUI:addChild(obj);
		end

		local dlgComponent = CCMUIComponent:create("Model/Play/PlayerInfo/UIPlayerInfo")
		dlgComponent:SetName("PlayerInfo_end");
		GPlay:GetModel():AddComponent(dlgComponent);
		dlgComponent:GetRootNode():setPositionX(0)
		dlgComponent:GetRootNode():setPositionY(440)
		dlgComponent:GetRootNode():OnInitData()

		obj.idWanjiaxinxi_A_jiemian:addChild(dlgComponent:GetRootNode())

		--------------------------------------------------------------------------

		self:StartCoroutine("CloseAnimation", "CloseAnimation")
end

function ClockEffect(self)

	local infoTimeSec = os.date("%S")
	local infoTimeMin = os.date("%M")
	local infoTimeHour = os.date("%H")
	local infoTimeAmOrPm = os.date("%p")

	----------------------------------
	if self.m_pre_hour == "0" then
		self.m_pre_hour = tostring(infoTimeHour)
	end

	if self.m_pre_min == "0" then
		self.m_pre_min = tostring(infoTimeMin)
	end
	----------------------------------
	if self.m_pre_hour ~= tostring(infoTimeHour) then
		self.m_pre_hour = tostring(infoTimeHour)
		self:ShowHour(infoTimeHour, infoTimeAmOrPm)
	end

	if self.m_pre_min ~= tostring(infoTimeMin) then
		self.m_pre_min = tostring(infoTimeMin)
		self:ShowTime(infoTimeMin, 2)
	end

	self:ShowTime(infoTimeSec, 3)
end

function ShowTime(self, str, nType)
	-- 现在此函数 应经不允许 nType 传入 1，若要显示hour，需使用ShowHour
	-- nType: 1->hour 2->min 3->sec
	local tl = nil
	if nType == 3 then
		tl = CCATimeLineManager:SharedManager():PlayTimeLine("Model/Play/Effect/TLWanjiaxinxi_A_shijian02");
	else
		tl = CCATimeLineManager:SharedManager():PlayTimeLine("Model/Play/Effect/TLWanjiaxinxi_A_shijian02_loop");
	end

	local obj_1 = tl:GetBinderObject();
	if obj_1 then

		if nType == 1 then
			self.idContioner_hour:addChild(obj_1)
		elseif nType == 2 then
			self.idContioner_min:addChild(obj_1)
		elseif nType == 3 then 
			self.idContioner_sec:addChild(obj_1)
		end

		if nType == 3 then
			if not self.m_preSec then
				self.m_preSec = "00"
			end

			local tmpfdGL_1 = CCLabelBMFont:create(self.m_preSec,"Res/UIFont/shijian40hao.fnt")
			tmpfdGL_1:setPosition(0, -4)
			obj_1.idWanjiaxinxi_A_shijian_zi01:addChild(tmpfdGL_1)
			----------------------------------------------------------
			local tmpfdGL_2 = CCLabelBMFont:create(self.m_preSec,"Res/UIFont/shijian40hao.fnt")
			tmpfdGL_2:setPosition(0, -4)
			obj_1.idWanjiaxinxi_A_shijian_zi02:addChild(tmpfdGL_2)
			----------------------------------------------------------

			self.m_preSec = str

		elseif nType == 2 then
			if not self.m_preMin then
				self.m_preMin = "00"
			end

			local tmpfdGL_1 = CCLabelBMFont:create(self.m_preMin,"Res/UIFont/shijian40hao.fnt")
			tmpfdGL_1:setPosition(0, -4)
			obj_1.idWanjiaxinxi_A_shijian_zi01:addChild(tmpfdGL_1)
			----------------------------------------------------------
			local tmpfdGL_2 = CCLabelBMFont:create(self.m_preMin,"Res/UIFont/shijian40hao.fnt")
			tmpfdGL_2:setPosition(0, -4)
			obj_1.idWanjiaxinxi_A_shijian_zi02:addChild(tmpfdGL_2)
			----------------------------------------------------------

			self.m_preMin = str
		end

		local tmpfdGL_3 = CCLabelBMFont:create(str,"Res/UIFont/shijian40hao.fnt")
		tmpfdGL_3:setPosition(0, -4)
		obj_1.idWanjiaxinxi_A_shijian_zi03:addChild(tmpfdGL_3)
		----------------------------------------------------------
		local tmpfdGL_4 = CCLabelBMFont:create(str,"Res/UIFont/shijian40hao.fnt")
		tmpfdGL_4:setPosition(0, -4)
		obj_1.idWanjiaxinxi_A_shijian_zi04:addChild(tmpfdGL_4)

	end
end

function ShowHour(self, strTime, strAmOrPm)
	-- 添加特效
	local tl_1=CCATimeLineManager:SharedManager():PlayTimeLine("Model/Play/Effect/TLWanjiaxinxi_A_shijian01_loop");
	if not tl_1 then
		return ;
	end

	local bIsAm = false
	if strAmOrPm == "AM" then
		bIsAm = true
	else 
		bIsAm = false

		local tmpTime = strTime
		local tmp_1 = tonumber(tonumber(strTime) - 12)
		local tmp_2 = string.format("%02d", tmp_1)
		strTime = tmp_2
		print("--- 转换后的 ---"..tmp_2)

	end

	local obj_1 = tl_1:GetBinderObject();
	if obj_1 then
		self.idContioner_hour:addChild(obj_1)

		if not self.m_preHour then
			self.m_preHour = "00"
		end

		local tmpfdGL_1 = CCLabelBMFont:create(self.m_preHour,"Res/UIFont/shijian40hao.fnt")
		tmpfdGL_1:setPosition(0, -4)
		local tmpfdGL_2 = CCLabelBMFont:create(self.m_preHour,"Res/UIFont/shijian40hao.fnt")
		tmpfdGL_2:setPosition(0, -4)
		local tmpfdGL_3 = CCLabelBMFont:create(strTime,"Res/UIFont/shijian40hao.fnt")
		tmpfdGL_3:setPosition(0, -4)
		local tmpfdGL_4 = CCLabelBMFont:create(strTime,"Res/UIFont/shijian40hao.fnt")
		tmpfdGL_4:setPosition(0, -4)

		self.m_preHour = strTime

		if bIsAm then

			obj_1.idWanjiaxinxi_A_shijian_AM01:setDisplayFrameWithFile("Res/UIPlay/PlayerInfo/am.png")
			obj_1.idWanjiaxinxi_A_shijian_AM02:setDisplayFrameWithFile("Res/UIPlay/PlayerInfo/am.png")

			obj_1.idWanjiaxinxi_A_shijian_AM01:setVisible(true)
			obj_1.idWanjiaxinxi_A_shijian_AM02:setVisible(true)
			obj_1.idWanjiaxinxi_A_shijian_PM01:setVisible(false)
			obj_1.idWanjiaxinxi_A_shijian_PM02:setVisible(false)
		else

			obj_1.idWanjiaxinxi_A_shijian_PM01:setDisplayFrameWithFile("Res/UIPlay/PlayerInfo/pm.png")
			obj_1.idWanjiaxinxi_A_shijian_PM02:setDisplayFrameWithFile("Res/UIPlay/PlayerInfo/pm.png")

			obj_1.idWanjiaxinxi_A_shijian_AM01:setVisible(false)
			obj_1.idWanjiaxinxi_A_shijian_AM02:setVisible(false)
			obj_1.idWanjiaxinxi_A_shijian_PM01:setVisible(true)
			obj_1.idWanjiaxinxi_A_shijian_PM02:setVisible(true)
		end

		obj_1.idWanjiaxinxi_A_shijian_zi01:addChild(tmpfdGL_1)
		obj_1.idWanjiaxinxi_A_shijian_zi02:addChild(tmpfdGL_2)
		obj_1.idWanjiaxinxi_A_shijian_zi03:addChild(tmpfdGL_3)
		obj_1.idWanjiaxinxi_A_shijian_zi04:addChild(tmpfdGL_4)

	end
end