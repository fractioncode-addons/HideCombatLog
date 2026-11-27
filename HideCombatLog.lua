-- HideCombatLog: permanently hides the Combat Log chat tab (ChatFrame2).
-- Combat events still fire, so damage meters keep working.

local ADDON = ...

local function IsHidden()
    return not HideCombatLogDB or HideCombatLogDB.hidden ~= false
end

local function HideLog()
    local frame, tab = ChatFrame2, ChatFrame2Tab
    if not frame or not tab then return end

    -- Switch to General if the combat log tab is selected
    if GENERAL_CHAT_DOCK and FCFDock_GetSelectedWindow
        and FCFDock_GetSelectedWindow(GENERAL_CHAT_DOCK) == frame then
        FCFDock_SelectWindow(GENERAL_CHAT_DOCK, ChatFrame1)
    end

    -- Take it out of the dock and mark the window as closed in saved chat settings
    if frame.isDocked and FCF_UnDockFrame then FCF_UnDockFrame(frame) end
    if SetChatWindowShown then SetChatWindowShown(2, false) end

    frame:Hide()
    tab:Hide()

    if GENERAL_CHAT_DOCK and FCFDock_UpdateTabs then
        FCFDock_UpdateTabs(GENERAL_CHAT_DOCK, true)
    end
end

local function ShowLog()
    local frame, tab = ChatFrame2, ChatFrame2Tab
    if not frame or not tab then return end
    if SetChatWindowShown then SetChatWindowShown(2, true) end
    if not frame.isDocked and FCF_DockFrame then FCF_DockFrame(frame, 2) end
    tab:Show()
    if GENERAL_CHAT_DOCK and FCFDock_UpdateTabs then
        FCFDock_UpdateTabs(GENERAL_CHAT_DOCK, true)
    end
end

-- On login/zoning only enforce hiding; never touch the window when the user
-- has chosen to show it (so a floating combat log isn't force-redocked).
local function Enforce()
    if IsHidden() then HideLog() end
end

local function Apply()
    if IsHidden() then HideLog() else ShowLog() end
end

-- Whenever Blizzard tries to show the tab or window again, hide it straight away
local function HookShow()
    if not ChatFrame2 or ChatFrame2.hclHooked then return end
    hooksecurefunc(ChatFrame2Tab, "Show", function(self)
        if IsHidden() then self:Hide() end
    end)
    hooksecurefunc(ChatFrame2, "Show", function(self)
        if IsHidden() then self:Hide() end
    end)
    ChatFrame2.hclHooked = true
end

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == ADDON then
            HideCombatLogDB = HideCombatLogDB or { hidden = true }
        elseif arg1 == "Blizzard_CombatLog" then
            Enforce() -- combat log UI loads on demand and can re-add the tab
        end
    elseif event == "PLAYER_LOGIN" then
        HookShow()
        Enforce()
    elseif event == "PLAYER_ENTERING_WORLD" then
        Enforce()
        if C_Timer and C_Timer.After then
            C_Timer.After(1, Enforce) -- catch anything Blizzard re-lays out late
        end
    end
end)

SLASH_HIDECOMBATLOG1 = "/hidecombatlog"
SLASH_HIDECOMBATLOG2 = "/hcl"
SlashCmdList.HIDECOMBATLOG = function(msg)
    HideCombatLogDB = HideCombatLogDB or { hidden = true }
    msg = (msg or ""):lower():match("^%s*(.-)%s*$")
    if msg == "show" then
        HideCombatLogDB.hidden = false
    elseif msg == "hide" then
        HideCombatLogDB.hidden = true
    else
        HideCombatLogDB.hidden = not IsHidden()
    end
    Apply()
    DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99HideCombatLog|r: Combat Log "
        .. (IsHidden() and "hidden." or "shown."))
end
