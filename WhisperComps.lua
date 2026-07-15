BINDING_HEADER_WC = "WhisperComps";

-- Create a frame globally, one time, that is used to send queries to the server. The frame can't be deleted so it must be reused.
CLIENTTOSERVER = CreateFrame("Frame",nil,UIParent)

-- Create a frame for receiving responses from the server.
SERVERTOCLIENT = CreateFrame("Frame",nil,UIParent) -- create a frame that will listen for events
SERVERTOCLIENT:RegisterEvent("CHAT_MSG_ADDON") -- register what events do you want the frame to listen for - in our case we want to listen to messages from the server

-- args for ClientRequest()
-- Syntax:  GRINFO:(ALL/SELF):(FULL/NAMES), PLINFO:(SPELLS/COOLDOWNS):(BOT NAME)
-- example: GRINFO:ALL:FULL -> returns all the names of the bots in your group along with extra info about their race, class, role and owner name 
-- example: GRINFO:ALL:NAMES -> return all the names of the bots in your group
-- example: GRINFO:SELF:FULL -> the SELF condition makes it so that it only provides info about your own companions
-- example: PLINFO:SPELLS:Anna -> returns information about the bot's "Anna" known spells
-- example: PLINFO:COOLDOWNS:Anna -> returns information about the bot's "Anna" cooldowns

function ClientRequest(arg)
    -- It's necessary to call an OnUpdate function from a frame in order to SendAddonMessages to the server
    CLIENTTOSERVER:SetScript("OnUpdate", function()
	
        -- Send the message request to the server
        SendAddonMessage("nexus", arg, "BATTLEGROUND")
        
        -- Clear the OnUpdate script after it finishes because the job's done and we don't want to spam the server
        CLIENTTOSERVER:SetScript("OnUpdate", nil)
		
    end)
end

function SERVERTOCLIENT:OnEvent()
	-- print("SMSG:" .. arg1 .. " arg2:" .. arg2 .. " CHANNEL:" .. arg3 .. " SENDER:" .. arg4)
	-- print(arg1)

	-- We are only interested in capturing messages from the server on the addon channel, which is invisible to the players
	if event ~= "CHAT_MSG_ADDON" then
		return
	end
	
	-- Check if the message starts with [nexus]
	local startPos, endPos = string.find(arg1, "%[nexus%]")

	-- If no [nexus] tag is found, or the channel is different than the server one, or the sender is not this player, then do nothing
	if startPos == nil or arg3 ~= "UNKNOWN" or arg4 ~= UnitName("player") then
		return
	end

	-- Extract the part of the instruction after the [nexus] tag
	-- This instruction is the same as the one you've sent in ClientRequest(arg), like for example: GRINFO:ALL:FULL
	-- The server is sending back for which instruction it gives the answer, so you know how to process the answer
	local serverResponse = string.sub(arg1, endPos + 2) -- +2 to skip the space after [nexus]
	
	--only do our stuff when the Server sends the a response we can process so we don't clash with other addons using this Interface
	if string.find(arg1,"GRINFO:SELF:FULL") then

		-- End the function prematurely if the server doesn't return any companion information
		if serverResponse == "GRINFO:SELF:FULL" then
			DEFAULT_CHAT_FRAME:AddMessage("You are not controlling any companions.", 1.0, 1.0, 0.0)
			
			-- Reset flags for the next button click
			IsAllButtonClicked = false
			IsTankButtonClicked = false
			IsHealButtonClicked = false
			IsMDPSButtonClicked = false
			IsRDPSButtonClicked = false
			IsDruidButtonClicked = false
			IsHunterButtonClicked = false
			IsMageButtonClicked = false
			IsPaladinButtonClicked = false
			IsPriestButtonClicked = false
			IsRogueButtonClicked = false
			IsShamanButtonClicked = false
			IsWarlockButtonClicked = false
			IsWarriorButtonClicked = false
			IsHumanButtonClicked = false
			IsDwarfButtonClicked = false
			IsGnomeButtonClicked = false
			IsNightelfButtonClicked = false
			IsOrcButtonClicked = false
			IsTrollButtonClicked = false
			IsTaurenButtonClicked = false
			IsUndeadButtonClicked = false
			return
		end


		local companionInfo = string.sub(serverResponse, string.find(serverResponse, " ") + 1)

		-- Lists of companions
		local allCompanions = {}
		-- Roles
		local tankCompanions = {}
		local healerCompanions = {}
		local mdpsCompanions = {}
		local rdpsCompanions = {}
		-- Classes
		local druidCompanions = {}
		local hunterCompanions = {}
		local mageCompanions = {}
		local paladinCompanions = {}
		local priestCompanions = {}
		local rogueCompanions = {}
		local shamanCompanions = {}
		local warlockCompanions = {}
		local warriorCompanions = {}
		-- Races
		local humanCompanions = {}
		local dwarfCompanions = {}
		local gnomeCompanions = {}
		local nightelfCompanions = {}
		local orcCompanions = {}
		local trollCompanions = {}
		local taurenCompanions = {}
		local undeadCompanions = {}
		


		-- Split companionInfo by space to extract companion details
		local nameStart = 1
		local nameEnd = string.find(companionInfo, " ", nameStart)

		while nameEnd do
			local nameBlock = string.sub(companionInfo, nameStart, nameEnd - 1)
			table.insert(allCompanions, nameBlock)
			nameStart = nameEnd + 1
			nameEnd = string.find(companionInfo, " ", nameStart)
		end

		-- Insert the last block of companion info (if there is no space at the end)
		if nameStart <= string.len(companionInfo) then
			local lastBlock = string.sub(companionInfo, nameStart)
			table.insert(allCompanions, lastBlock)
		end

		-- Now parse the companions into their respective fields: name, race, class, role, and owner
		for _, companion in ipairs(allCompanions) do
			-- DEFAULT_CHAT_FRAME:AddMessage("Companion Raw Data: " .. companion, 1.0, 1.0, 0.0) -- Output the raw companion data
			local companionData = {}
			local partStart = 1
			local partEnd = string.find(companion, ":")
			while partEnd do
				table.insert(companionData, string.sub(companion, partStart, partEnd - 1))
				partStart = partEnd + 1
				partEnd = string.find(companion, ":", partStart)
			end

			-- Add the last part (owner name) if there is no colon at the end
			if partStart <= string.len(companion) then
				table.insert(companionData, string.sub(companion, partStart))
			end

			-- Now we have companionData[1] = name, [2] = race, [3] = class, [4] = role, [5] = owner
			local companionName = companionData[1]			
			local companionRace = companionData[2]
			local companionClass = companionData[3]
			local companionRole = companionData[4]
			

			-- Store companions based on their role
			if companionRole == "Tank" then
				table.insert(tankCompanions, companionName)
			elseif companionRole == "Healer" then
				table.insert(healerCompanions, companionName)
			elseif companionRole == "MDPS" then
				table.insert(mdpsCompanions, companionName)
			elseif companionRole == "RDPS" then
				table.insert(rdpsCompanions, companionName)
			end

			-- Store companions based on their role
			if companionClass == "Druid" then
				table.insert(druidCompanions, companionName)
			elseif companionClass == "Hunter" then
				table.insert(hunterCompanions, companionName)
			elseif companionClass == "Mage" then
				table.insert(mageCompanions, companionName)
			elseif companionClass == "Paladin" then
				table.insert(paladinCompanions, companionName)
			elseif companionClass == "Priest" then
				table.insert(priestCompanions, companionName)
			elseif companionClass == "Rogue" then
				table.insert(rogueCompanions, companionName)
			elseif companionClass == "Shaman" then
				table.insert(shamanCompanions, companionName)
			elseif companionClass == "Warlock" then
				table.insert(warlockCompanions, companionName)
			elseif companionClass == "Warrior" then
				table.insert(warriorCompanions, companionName)
			end
			
			-- Store companions based on their race
			if companionRace == "Human" then
				table.insert(humanCompanions, companionName)
			elseif companionRace == "Dwarf" then
				table.insert(dwarfCompanions, companionName)
			elseif companionRace == "Gnome" then
				table.insert(gnomeCompanions, companionName)
			elseif companionRace == "Nightelf" then
				table.insert(nightelfCompanions, companionName)
			elseif companionRace == "Orc" then
				table.insert(orcCompanions, companionName)
			elseif companionRace == "Troll" then
				table.insert(trollCompanions, companionName)
			elseif companionRace == "Tauren" then
				table.insert(taurenCompanions, companionName)
			elseif companionRace == "Undead" then
				table.insert(undeadCompanions, companionName)	
			end
			
		end

		local messageToSend = WhisperCommandsEditBox:GetText()

		-- Handle whispering based on the button clicked
		if IsAllButtonClicked then
			-- Whisper to all companions
		
			for _, companionName in ipairs(tankCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end
			for _, companionName in ipairs(healerCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end
			for _, companionName in ipairs(mdpsCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName) 
			end
			for _, companionName in ipairs(rdpsCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)     
			end

						-- Roles
		elseif IsTankButtonClicked then
			local tankList = table.concat(tankCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these tanks: " .. tankList, 1.0, 1.0, 0.0)  
			for _, companionName in ipairs(tankCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end

		elseif IsHealButtonClicked then
			local healerList = table.concat(healerCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these healers: " .. healerList, 1.0, 1.0, 0.0)  
			for _, companionName in ipairs(healerCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end

		elseif IsMDPSButtonClicked then
			local mdpsList = table.concat(mdpsCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these MDPS: " .. mdpsList, 1.0, 1.0, 0.0)  
			for _, companionName in ipairs(mdpsCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end

		elseif IsRDPSButtonClicked then
			local rdpsList = table.concat(rdpsCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these RDPS: " .. rdpsList, 1.0, 1.0, 0.0)  
			for _, companionName in ipairs(rdpsCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end

		-- Classes
		elseif IsDruidButtonClicked then
			local druidList = table.concat(druidCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these druids: " .. druidList, 1.0, 1.0, 0.0)
			for _, companionName in ipairs(druidCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end
		
		elseif IsHunterButtonClicked then
			local hunterList = table.concat(hunterCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these hunters: " .. hunterList, 1.0, 1.0, 0.0)
			for _, companionName in ipairs(hunterCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end
		
		elseif IsMageButtonClicked then
			local mageList = table.concat(mageCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these mages: " .. mageList, 1.0, 1.0, 0.0)
			for _, companionName in ipairs(mageCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end
		
		elseif IsPaladinButtonClicked then
			local paladinList = table.concat(paladinCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these paladins: " .. paladinList, 1.0, 1.0, 0.0)
			for _, companionName in ipairs(paladinCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end
		
		elseif IsPriestButtonClicked then
			local priestList = table.concat(priestCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these priests: " .. priestList, 1.0, 1.0, 0.0)
			for _, companionName in ipairs(priestCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end
		
		elseif IsRogueButtonClicked then
			local rogueList = table.concat(rogueCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these rogues: " .. rogueList, 1.0, 1.0, 0.0)
			for _, companionName in ipairs(rogueCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end
		
		elseif IsShamanButtonClicked then
			local shamanList = table.concat(shamanCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these shamans: " .. shamanList, 1.0, 1.0, 0.0)
			for _, companionName in ipairs(shamanCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end
		
		elseif IsWarlockButtonClicked then
			local warlockList = table.concat(warlockCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these warlocks: " .. warlockList, 1.0, 1.0, 0.0)
			for _, companionName in ipairs(warlockCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end
		
		elseif IsWarriorButtonClicked then
			local warriorList = table.concat(warriorCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these warriors: " .. warriorList, 1.0, 1.0, 0.0)
			for _, companionName in ipairs(warriorCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end
			
		-- Races
		elseif IsHumanButtonClicked then
			local humanList = table.concat(humanCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these humans: " .. humanList, 1.0, 1.0, 0.0)
			for _, companionName in ipairs(humanCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end
		
		elseif IsDwarfButtonClicked then
			local dwarfList = table.concat(dwarfCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these dwarves: " .. dwarfList, 1.0, 1.0, 0.0)
			for _, companionName in ipairs(dwarfCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end

		elseif IsGnomeButtonClicked then
			local gnomeList = table.concat(gnomeCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these gnomes: " .. gnomeList, 1.0, 1.0, 0.0)
			for _, companionName in ipairs(gnomeCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end
			
		elseif IsNightelfButtonClicked then
			local nightelfList = table.concat(nightelfCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these nightelves: " .. nightelfList, 1.0, 1.0, 0.0)
			for _, companionName in ipairs(nightelfCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end
			
		elseif IsOrcButtonClicked then
			local orcList = table.concat(orcCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these orcs: " .. orcList, 1.0, 1.0, 0.0)
			for _, companionName in ipairs(orcCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end
		
		elseif IsTrollButtonClicked then
			local trollList = table.concat(trollCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these trolls: " .. trollList, 1.0, 1.0, 0.0)
			for _, companionName in ipairs(trollCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end
		
		elseif IsTaurenButtonClicked then
			local taurenList = table.concat(taurenCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these taurens: " .. taurenList, 1.0, 1.0, 0.0)
			for _, companionName in ipairs(taurenCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end
		
		elseif IsUndeadButtonClicked then
			local undeadList = table.concat(undeadCompanions, ", ")
			DEFAULT_CHAT_FRAME:AddMessage("Whispering these undeads: " .. undeadList, 1.0, 1.0, 0.0)
			for _, companionName in ipairs(undeadCompanions) do
				SendChatMessage(messageToSend, "WHISPER", nil, companionName)
			end


		
		end
		
		-- Reset flags for the next button click
		IsAllButtonClicked = false
		-- Roles
		IsTankButtonClicked = false
		IsHealButtonClicked = false
		IsMDPSButtonClicked = false
		IsRDPSButtonClicked = false
		-- Classes
		IsDruidButtonClicked = false
		IsHunterButtonClicked = false
		IsMageButtonClicked = false
		IsPaladinButtonClicked = false
		IsPriestButtonClicked = false
		IsRogueButtonClicked = false
		IsShamanButtonClicked = false
		IsWarlockButtonClicked = false
		IsWarriorButtonClicked = false
		-- Races
		IsHumanButtonClicked = false
		IsDwarfButtonClicked = false
		IsGnomeButtonClicked = false
		IsNightelfButtonClicked = false
		IsOrcButtonClicked = false
		IsTrollButtonClicked = false
		IsTaurenButtonClicked = false
		IsUndeadButtonClicked = false
	end
end

 -- Attach the OnEvent() function to the frame that will execute when the event is triggered. This needs to be done after you've defined the OnEvent() function.
SERVERTOCLIENT:SetScript("OnEvent", SERVERTOCLIENT.OnEvent)

---------------------------- START OF BASIC FRAME STUFF -------------------------------------------

-- Define the OnLoad function for the frame
function WhisperCompsFrame_OnLoad(self)
    self:RegisterForDrag("LeftButton")

    SlashCmdList["WhisperComps"] = ToggleWhisperCompsFrame
    SLASH_WhisperComps1 = "/wc"

    DEFAULT_CHAT_FRAME:AddMessage("Type /wc to hide/show the WhisperComps frame, or click the engineering icon on the minimap.")
    
    -- Frame is hidden/shown on startup
    self:Hide()
end

function SavedMessagesFrame_OnLoad(self)
    self:RegisterForDrag("LeftButton")
    self:Hide()  -- Starts hidden on load
end

function CloseWhisperFrame()
	WhisperCompsFrame:Hide();
end



function WhisperCompsFrame_OnDragStart(self)
    self:StartMoving()
end

function WhisperCompsFrame_OnDragStop(self)
    self:StopMovingOrSizing()
end

function SavedMessagesFrame_OnDragStart(self)
    self:StartMoving()
end

function SavedMessagesFrame_OnDragStop(self)
    self:StopMovingOrSizing()
end

function ToggleWhisperCompsFrame()
    local frame = WhisperCompsFrame
    
    if frame then
        if frame:IsVisible() then
            frame:Hide()
        else
            frame:Show()
        end
    end
end

local function OnLoad(self)
    local AllButton = _G["WhisperCommandsFrameAllButton"]
    AllButton:SetScript("OnClick", function()
        SendMessageToAllCompanions()
    end)
end

SAVED_MESSAGES = SAVED_MESSAGES or {}

function ShowSavedMessages()
    Message1Button:SetText(SAVED_MESSAGES[1] or "-")
    Message2Button:SetText(SAVED_MESSAGES[2] or "-")
    Message3Button:SetText(SAVED_MESSAGES[3] or "-")
    Message4Button:SetText(SAVED_MESSAGES[4] or "-")
    Message5Button:SetText(SAVED_MESSAGES[5] or "-")
    Message6Button:SetText(SAVED_MESSAGES[6] or "-")
    Message7Button:SetText(SAVED_MESSAGES[7] or "-")
    Message8Button:SetText(SAVED_MESSAGES[8] or "-")
    Message9Button:SetText(SAVED_MESSAGES[9] or "-")
    Message10Button:SetText(SAVED_MESSAGES[10] or "-")
end

function SaveMessage()
    local newMessage = WhisperCommandsEditBox:GetText()
    if newMessage == "" then
        DEFAULT_CHAT_FRAME:AddMessage("Can't save empty messages.", 1.0, 1.0, 0.0)
    elseif SAVED_MESSAGES[10] ~= nil then
        DEFAULT_CHAT_FRAME:AddMessage("Can't save more than ten messages." , 1.0, 1.0, 0.0)
    else
        table.insert(SAVED_MESSAGES, newMessage)
    end

    ShowSavedMessages()  -- Update displayed messages
end

function SaveDropdownMessage()
    local newMessage = WhisperCommandsEditBox:GetText()
    if newMessage == "" then
        DEFAULT_CHAT_FRAME:AddMessage("Can't save empty messages.", 1.0, 1.0, 0.0)
    elseif table.getn(DROPDOWN_MESSAGES) >= 32 then
        DEFAULT_CHAT_FRAME:AddMessage("Can't save more than 32 messages.", 1.0, 1.0, 0.0)
    else
        table.insert(DROPDOWN_MESSAGES, newMessage)
        DEFAULT_CHAT_FRAME:AddMessage("Message saved to dropdown menu.", 1.0, 1.0, 0.0)
    end
end

function DeleteDropdownMessage()
    if not WhisperCommandsEditBox then
        DEFAULT_CHAT_FRAME:AddMessage("Error: Edit box not found!")
        return
    end

    local messageToDelete = WhisperCommandsEditBox:GetText()

    for i, msg in ipairs(DROPDOWN_MESSAGES) do
        if msg == messageToDelete then
            table.remove(DROPDOWN_MESSAGES, i)  -- Remove the matching message
            DEFAULT_CHAT_FRAME:AddMessage("Deleted message: " .. messageToDelete, 1.0, 1.0, 0.0)  -- Debugging
            ToggleDropdown()  -- Refresh the dropdown menu
            return
        end
    end

    DEFAULT_CHAT_FRAME:AddMessage("Error: Message not found in dropdown.", 1.0, 1.0, 0.0)
end

    

function DeleteMessage(index)
    -- Check if the message exists at the given index
    if SAVED_MESSAGES[index] then
        table.remove(SAVED_MESSAGES, index)  -- Remove the message
        ShowSavedMessages()  -- Update the displayed messages
        DEFAULT_CHAT_FRAME:AddMessage("Message deleted." , 1.0, 1.0, 0.0)
    else
        DEFAULT_CHAT_FRAME:AddMessage("No message to delete." , 1.0, 1.0, 0.0)
    end
end

function ToggleSavedMessagesFrame()
    local frame = SavedMessagesFrame
    if frame then
        if frame:IsVisible() then
            frame:Hide()
        else
            frame:Show()
            ShowSavedMessages()  -- Update messages when showing
        end
    end
end

function CloseMessagesFrame()
	SavedMessagesFrame:Hide();
end


function AllButtonClick()
    -- Send the server request for all companion info (SELF, FULL)
    ClientRequest("GRINFO:SELF:FULL")
    IsAllButtonClicked = true
end

function TargetButtonClick()
    -- 
    local messageToSend = WhisperCommandsEditBox:GetText()
    if GetUnitName("PLAYERTARGET") ~= nil then
        SendChatMessage(messageToSend, "WHISPER", nil, GetUnitName("PLAYERTARGET"))
    else
        DEFAULT_CHAT_FRAME:AddMessage("You don't have a target." , 1.0, 1.0, 0.0)
    end
end


-- Functions for Role Buttons
function RdpsButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsRDPSButtonClicked = true
end

function MdpsButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsMDPSButtonClicked = true
end

function TankButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsTankButtonClicked = true
end

function HealButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsHealButtonClicked = true
end

-- Functions for Class Buttons

function DruidButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsDruidButtonClicked = true
end

function HunterButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsHunterButtonClicked = true
end

function MageButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsMageButtonClicked = true
end

function PaladinButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsPaladinButtonClicked = true
end

function PriestButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsPriestButtonClicked = true
end

function RogueButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsRogueButtonClicked = true
end

function ShamanButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsShamanButtonClicked = true
end

function WarlockButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsWarlockButtonClicked = true
end

function WarriorButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsWarriorButtonClicked = true
end

-- Functions for Race Buttons

function HumanButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsHumanButtonClicked = true
end

function DwarfButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsDwarfButtonClicked = true
end

function GnomeButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsGnomeButtonClicked = true
end

function NightelfButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsNightelfButtonClicked = true
end

function OrcButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsOrcButtonClicked = true
end

function TrollButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsTrollButtonClicked = true
end

function TaurenButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsTaurenButtonClicked = true
end

function UndeadButtonClick()
    ClientRequest("GRINFO:SELF:FULL")
    IsUndeadButtonClicked = true
end

CompanionMessageDropdown = CreateFrame("Frame", "CompanionMessageDropdown", UIParent, "UIDropDownMenuTemplate")


function ToggleDropdown()
    UIDropDownMenu_Initialize(CompanionMessageDropdown, WhisperCommands_DropdownInit)
    ToggleDropDownMenu(1, nil, CompanionMessageDropdown, DropdownButton, 0, 0)
end

function WhisperCommands_DropdownInit()
    if DROPDOWN_MESSAGES == nil then
        DROPDOWN_MESSAGES = {}
    end
    for i, msg in ipairs(DROPDOWN_MESSAGES) do
        local info = {}  -- Create a new table each loop
        info.text = msg
        info.checked = false
        info.notCheckable = true
        info.keepShownOnClick = false
        info.arg1 = msg  -- Ensure arg1 is correctly assigned
        info.func = WhisperCommands_Dropdown_OnClick  -- Use a separate function
        UIDropDownMenu_AddButton(info)
    end
end

function WhisperCommands_Dropdown_OnClick()
    local selectedValue = this.value  -- Use this.value instead of arg1
    
    if WhisperCommandsEditBox then
        if type(selectedValue) == "string" then
            WhisperCommandsEditBox:SetText(selectedValue)
        else
            DEFAULT_CHAT_FRAME:AddMessage("Error: selectedValue is not a string!")
        end
    else
        DEFAULT_CHAT_FRAME:AddMessage("Error: WhisperCommandsEditBox is nil!")
    end
end

