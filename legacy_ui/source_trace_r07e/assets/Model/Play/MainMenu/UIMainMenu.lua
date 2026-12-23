require "Model.Config.ChristmasActivity"

module("Model.Play.MainMenu.UIMainMenu", MOInherit(Model.Base.UIBase))

function OnActivate(self)  
	local DidScrollFunc = function ()
			if self:getContentOffset().x<-640 then
				self:SetDeaccelerateScrollingEnabled(false)
				self:SetDeaccelerateScrollingEnabled(true)
				self:setContentOffset(CCPointMake(-640,self:getContentOffset().y))
			elseif self:getContentOffset().x>0 then
				self:SetDeaccelerateScrollingEnabled(false)
				self:SetDeaccelerateScrollingEnabled(true)
				self:setContentOffset(CCPointMake(0,self:getContentOffset().y))
			end
	end
	
	local delegate = CCLuaScrollViewDelegate(DidScrollFunc,function () end)
	self:setDelegate(delegate)
	self.m_scrollviewDelegate = delegate
	

	do
		CCATimeLineManager:SharedManager():PlayTimeLine("Model/Play/Effect/TLUILianchongEx",self.idLianXuChongZhi);
	end

	--[[self.TLCloud1 = CCATimeLineManager:SharedManager():CreateTimeLine("Model/Play/Effect/TLCloud1");
	self.TLCloud1:SetBinderObject(self.idCloud1)
	self.TLCloud1:Play()
	self.TLCloud2 = CCATimeLineManager:SharedManager():CreateTimeLine("Model/Play/Effect/TLCloud2");
	self.TLCloud2:SetBinderObject(self.idCloud2)
	self.TLCloud2:Play()
--]]
--	
--	
	-- local nodeZhujiemian = CCNode:create();
	-- self.m_nodeZhujiemian = nodeZhujiemian
	-- nodeZhujiemian:setPosition(Application.SCREEN_DESIGN_WIDTH/2,Application.SCREEN_DESIGN_HEIGHT/2);
	-- self:addChild(nodeZhujiemian);
	-- self.TLZhujiemian = CCATimeLineManager:SharedManager():PlayTimeLine("Model/Play/Effect/TLZhujiemianEx",nodeZhujiemian);
	-- self.TLZhujiemian:RemoveOnFinish(false);
	
	local scheduler = CCDirector:sharedDirector():getScheduler()
	self.m_timerEntry = scheduler:scheduleScriptFunc(function(dt) self:UpdateTimer(dt) end, 1, false)

	self.idShouChongPay:SetNum(-1,true,self.idShouChong1,true)
	
	--self.idRewardNum:SetNum(-1,true,self.idLevelReward)
	
	self.isFristHuoDondNum = true
end
function OnDeactivate(self)
	--self.TLCloud1:Stop(true)
	--self.TLCloud2:Stop(true)
	
	-- self.TLZhujiemian:Stop(true)
	
	local scheduler = CCDirector:sharedDirector():getScheduler()
	scheduler:unscheduleScriptEntry(self.m_timerEntry)
end

function FormatTime(self,time)
	local time = math.floor(time)
	local hour = math.floor(time/3600)
	local min = math.floor((time- hour*3600)/60) 
	local second = time - hour*3600 - min*60
	return string.format("%02d:%02d",min,second)
end
function FormatTime2(self,time)
	local time = math.floor(time)
	local hour = math.floor(time/3600)
	local min = math.floor((time- hour*3600)/60) 
	local second = time - hour*3600 - min*60
	return string.format("%02d:%02d:%02d",hour,min,second)
end
function UpdateTimer(self,dt)
	--do return end
	if GBaseInfo:GetTimedShopLeftTime()>0 then
--		self.idTimedShopLeftTime:setString(self:FormatTime(GBaseInfo:GetTimedShopLeftTime()))
	else
		if GBaseInfo:GetVipLevel() >= GBaseInfo:GetTimedShopVipLevel() then			
--			self.idTimedShopLeftTime:setString("")	
		else
--			self.idTimedShopLeftTime:setString("")	
		end
	end
	if GBaseInfo:GetJuBaoPenSecondsLeft()>0 then		
		--self.idJuBaoPenLeftTime:setString(self:FormatTime2(GBaseInfo:GetJuBaoPenSecondsLeft()))
	else
		--self.idJuBaoPenLeftTime:setString("")		
	end
	local detail = GActive:GetActiveDetail(5)
	if detail and detail.lefttime>0 then
--		self.idChargeGiftLeftTime:setString(self:FormatTime2(detail.lefttime))
	else
--		self.idChargeGiftLeftTime:setString("")		
	end
	local lefttime = GBaseInfo:GetRankingChargeLeftTime()
	if lefttime>0 then
--		self.idChargeRankingLeftTime:setString(self:FormatTime2(lefttime))
	else
--		self.idChargeRankingLeftTime:setString("")		
	end
	
	if self.isFristHuoDondNum then
		local m_ativeNum = self.m_script:UpdateActiveState(self)
		self.idHuoDongNum:SetNum(m_ativeNum,true,self.idJuBaoPen)
		self.isFristHuoDondNum = false
	end
	
end	
function idMenuFabao_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		GPlay:CloseAllWin()
		local ui = GPlay:AddUI("FabaoTabs")
		ui:ShowDesc(1)
	end
end
function idMenuXianTu_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		GPlay:CloseAllWin()
		local ui = GPlay:AddUI("CardTabs")
		ui:ShowDesc(1)
	end
end
function idDecompose_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		if GBaseInfo:GetLevel() >= LEVEL_DECOMPOSE_LIMIT then
			GPlay:CloseAllWin()
			local ui = GPlay:AddUI("SoulPiece")
		else
			Brocast:ShowMessage(LEVEL_DECOMPOSE_LIMIT.."级开启","red")
		end
	end
end

function idBaoGuo_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		GPlay:CloseAllWin()
		GPlay:AddUI("ItemList")		
		self.m_script:ItemNotice(true)
	end
end
function idChargeRanking_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then		
		if GBaseInfo:GetRankingChargeLeftTime()<= 0 then
			Brocast:ShowMessage("活动已结束","red")
			return
		end
		GPlay:AddUI("RankingChargeList")
	end
end

function idLevelReward_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then		
		self:NewClick(self.idLevelReward)
		local ui = GPlay:AddUI("Active")
		ui:ShowActive("等级礼包")
	end
end

--[[function idRenWu_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		self:NewClick(self.idRenWu)
		GPlay:CloseAllWin()
		GPlay:AddUI("Task")
	end
end--]]
function idVip_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		GPlay:CloseAllWin()
		GPlay:AddUI("Vip")
	end
end
--[[function idLevelUp_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		self:NewClick(self.idLevelUp)
		GPlay:CloseAllWin()
		GPlay:AddUI("LevelTask")
	end
end--]]
function idTuJian_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		GPlay:CloseAllWin()
		GPlay:AddUI("Lib")
	end
end
function idSelectForm_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		GPlay:CloseAllWin()
		local ui = GPlay:AddUI("FormTabs")
		ui:ShowDesc(1)
	end
end
function idMail_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		self:NewClick(self.idMail)
		GPlay:CloseAllWin()
		GPlay:AddUI("MailList")
	end
end
function idLib_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		GPlay:CloseAllWin()
		GPlay:AddUI("Lib")
	end
end
function idShenZhi_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		if GBaseInfo:GetLevel()<LEVEL_EXPLOIT_LIMIT then
			Brocast:ShowMessage(LEVEL_EXPLOIT_LIMIT.."级开启","red")
			return
		end
		GPlay:CloseAllWin()
		GPlay:AddUI("Exploit")
	end
--	GPlay:AddUI("War")
end
function idChange_OnTouch(self,eventType)	
	if eventType == CCTOUCHENDED then
		GPlay:CloseAllWin()
		GPlay:AddUI("ChipList")
	end
end
--[[function idGongLue_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		self:NewClick(self.idGongLue)
		GPlay:CloseAllWin()
		GPlay:AddUI("Option")
	end
end--]]
function idChenkIn_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		self:NewClick(self.idChenkIn)
		GPlay:CloseAllWin()
		GPlay:AddUI("SignIn")
	end
end
function idFriend_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		self:NewClick(self.idFriend)
		local ui = GPlay:AddUI("FriendTabs")
		ui:ShowDesc(1)
	end
end


--[[function idYouQian_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		self:NewClick(self.idYouQian)
		local ui = GPlay:AddUI("Active")
		ui:ShowActive("金银岛")
	end
end--]]
--[[function idYouTao_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		self:NewClick(self.idYouTao)
		local ui = GPlay:AddUI("Active")
		ui:ShowActive("蟠桃会")
	end
end--]]
--[[function idZhaoXian_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		self:NewClick(self.idZhaoXian)
		local ui = GPlay:AddUI("GetChips")
	end
end--]]
function idShouChong_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		self:NewClick(self.idShouChong)
		--local ui = GPlay:AddUI("Pay")
		
		--GPlay:CloseAllWin()
		GPlay:AddUI("Market")
	end
end

function idShouChong1_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		self:NewClick(self.idShouChong1)
		GPlay:AddUI("Pay")
	end
end


--[[function idXunBao_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		self:NewClick(self.idXunBao)
		local ui = GPlay:AddUI("Active")
		ui:ShowActive("寻宝")
	end
end--]]
--[[function idDailyTask_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		self:NewClick(self.idDailyTask)
		GPlay:AddUI("DailyTask")
	end
end--]]

--[[function idDuiHuan_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		self:NewClick(self.idDuiHuan)
		local ui = GPlay:AddUI("Active")
		ui:ShowActive("招财")
	end
end--]]

--[[function idTimedShop_OnTouch(self,eventType)
	if eventType == CCTOUCHENDED then
		self:NewClick(self.idTimedShop)
		if GBaseInfo:GetTimedShopLeftTime()>0 then
			GPlay:AddUI("TimedShop")
		else
			if GBaseInfo:GetVipLevel()>=GBaseInfo:GetTimedShopVipLevel() then
				if GBaseInfo:GetGold()<GBaseInfo:GetCallTimedShopCost() then
					ShowGoldNotEnough("钻石不足，是否前往充值？")
					return
				end
				OkCancelDlg:Show("#FFFFFF花费#00FF00"..GBaseInfo:GetCallTimedShopCost().."钻石#FFFFFF召唤神秘商店#00FF00一小时？",function() GMaster:CallTimedShop() end)
			else
				return
			end
		end
	end
end--]]


function idLianXuChongZhi_OnTouch(self,eventType)	
	if eventType == CCTOUCHENDED then

		local nowTime = os.time();
		print("当前时间"..nowTime);
		local endTime = GetTimeByDate(GActive.m_continue_charge_end_time);
		print("剩余时间"..endTime);

		local shengTime = endTime - nowTime;

		if shengTime <= 0 then
			Model.Play.MainMenu.SCMainMenu.s_instance:UpdateMainBtnList()
		else
			GActive:SendGetContinueChargeInfo(function () GPlay:AddUI("LianXuChongZhi"); end);
		end

		

		
	end
end

function idJuBaoPen_OnTouch(self,eventType)	
	if eventType == CCTOUCHENDED then
		self:NewClick(self.idJuBaoPen)
		--if GBaseInfo:GetJuBaoPenSecondsLeft()>0 then
			local ui = GPlay:AddUI("Active")
			ui:ShowActive("领燃料")
		--else
		--	self.idJuBaoPen:setVisible(false)
		--end
	end
end
function idChargeGift_OnTouch(self,eventType)	
	if eventType == CCTOUCHENDED then
		local detail = GActive:GetActiveDetail(5)
		if detail and detail.lefttime>0 then
			local ui = GPlay:AddUI("Active")
			ui:ShowActive("累积充值")
		else
			self.idChargeGift:setVisible(false)
		end
	end
end	

--[[function idGetEnergy_OnTouch(self,eventType)	
	if eventType == CCTOUCHENDED then
		self:NewClick(self.idGetEnergy)
		if GBaseInfo:GetEnergyTaken() == 0 then
			local ui = GPlay:AddUI("Active")
			ui:ShowActive("领燃料")
		else
			self.idGetEnergy:setVisible(false)
		end
	end
end--]]

function NewClick(self,btn)
	local node = btn:getChildByTag(GLOBAL_INT_VALUE_2)
	if node then
		Guide:Hide()
		btn:removeChildByTag(GLOBAL_INT_VALUE_2,true)
	end
end

function idLanguage_OnTouch(self)
	print("语音切换")
	ShowDownloadSound("DownSound")
end

function idSociaty_OnTouch(self, eventType)
	if eventType == CCTOUCHENDED then
		GPlay:CloseAllWin()
		print("公会")
		
		local tmpList = GSociatyInfo:GetSociatyInfoList()
		if tmpList == nil or next(tmpList) == nil then
			print("该玩家没有工会")
			GPlay:CloseAllWin()
			local ui = GPlay:AddUI("Sociaty")
		 	if ui then
		 		ui:ShowDesc(1)
		 	end
		else
			print("该玩家有工会")
			GPlay:CloseAllWin()
			local ui = GPlay:AddUI("SociatyManage")
		 	if ui then
		 		ui:ShowDesc(1)
		 	end
		end
	end
end
function idChristmas_OnTouch(self, eventType)
	if eventType == CCTOUCHENDED then
		GPlay:CloseAllWin()
		--	print(GBaseInfo.m_christmas_begin_time)
		--  print(GBaseInfo.m_christmas_end_time)
		local servertime = GBaseInfo:GetServerOsTime()
		-- print("现在的时间:"..servertime)

		local endTime = GetTimeByDate(GBaseInfo.m_christmas_end_time)
		-- print("结束时间"..endTime)

		local shengTime = endTime - servertime;
		-- print("剩余Time:--->>"..shengTime)

		if shengTime <= 0 then
			Model.Play.MainMenu.SCMainMenu.s_instance:UpdateMainBtnList()
		else
			GPlay:AddUI("ChristmasActivity");
			-- print("跳转到圣诞节活动页面")
		end
	end
end


