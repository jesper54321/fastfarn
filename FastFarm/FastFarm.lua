-- Create a hidden frame to act as our independent timer clock
local timerFrame = CreateFrame("Frame")
timerFrame:Hide()

local timeElapsed = 0

-- =========================================================================
-- CUSTOM MODIFIER CONFIGURATION
-- Adjust this value to add more or less safety padding on top of your ping.
-- (0.15 = 150 milliseconds of extra processing time)
-- =========================================================================
local TIME_MODIFIER = 0.00 


-- Function to dynamically calculate delay: Base (Latency) + Modifier
local function GetDynamicDelay()
    local _, _, latency = GetNetStats()
    
    -- Convert latency to seconds (e.g., 60ms -> 0.06s) and add your modifier
    local calculatedDelay = (latency / 1000) + TIME_MODIFIER
    
    -- Absolute safety guard: Never let it drop below 0.1 seconds 
    -- just in case network stats report an artificially low number.
    if calculatedDelay < 0.1 then
        return 0.1
    else
        return calculatedDelay
    end
end

local DELAY_TIME = 0.2 -- Stand-in value, will be overwritten on click

timerFrame:SetScript("OnUpdate", function(self, elapsed)
    timeElapsed = timeElapsed + elapsed
    
    if timeElapsed >= DELAY_TIME then
        -- Force the window to refresh and look at the new reset state
        LFDQueueFrame_Update()
        
        -- Check if anything is selected
        if not LFDQueueFrame.type then
            print("|cffff0000FastFarm Error:|r You do not have a dungeon selection checked in your Dungeon Finder window!")
        else
            if LFDQueueFrameFindGroupButton:IsEnabled() then
                LFDQueueFrameFindGroupButton:Click()
            end
        end
        
        HideUIPanel(LFDParentFrame)
        self:Hide()
    end
end)

-- Register the clean /fastfarm slash command
SLASH_FASTFARM1 = "/fastfarm"
SlashCmdList["FASTFARM"] = function(msg) -- Modified: Added 'msg' parameter
    if MiniMapLFGFrame:IsShown() then
        LFGTeleport(true)
    else
        if msg:lower() == "reset" then ResetInstances() end -- Modified: Only reset if no arguments are passed
        ShowUIPanel(LFDParentFrame)
        
        -- Lock in the customized delay for this specific click
        DELAY_TIME = GetDynamicDelay()
        
        timeElapsed = 0
        timerFrame:Show()
    end
end