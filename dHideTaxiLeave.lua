-------------------------------------------------------------------------------
--  dHideTaxiLeave
--  On a flight-master flight Blizzard shows its leave button
--  (MainMenuBarVehicleLeaveButton) next to the early exit button of
--  EllesmereUI's Flight Timer, and both request the same early landing. This
--  makes Blizzard's one invisible and unclickable for as long as Flight
--  Timer's button is on screen.
--
--  Alpha and mouse, not Hide: the button's visibility is Edit Mode's, and a
--  Hide from an addon does not reliably stay. Off the taxi everything is
--  given back, so Blizzard drives the button as before.
--
--  Fails safe: the button goes only while Flight Timer's early exit button is
--  positively seen. Flight Timer off, its Early Exit Button off, its bar lost
--  after a reload mid-flight, or EllesmereUI internals renamed: the button
--  stays, so there is always a way to land early.
--
--  Settings: /dhtl or the addon compartment, a page of the settings window
--  Danpiel's addons share (/daddons).
--
--  Diagnostics: every change of state goes to dHideTaxiLeaveDB.log (written
--  on /reload or logout); /dhtl dump prints and logs what the addon sees and
--  the frames under the mouse.
-------------------------------------------------------------------------------
local ADDON, ns = ...
local VERSION = C_AddOns.GetAddOnMetadata(ADDON, "Version") or "?"

local leave = MainMenuBarVehicleLeaveButton

-------------------------------------------------------------------------------
--  Log: this session's lines; dHideTaxiLeaveDB.prev keeps the last session's.
-------------------------------------------------------------------------------
local log = {}
local LOG_MAX = 300

local function Log(msg)
    log[#log + 1] = date("%H:%M:%S") .. " " .. msg
    if #log > LOG_MAX then table.remove(log, 1) end
end

-- A frame's name for the log, safe on forbidden and anonymous frames.
local function Name(f)
    if f == nil then return "nil" end
    local ok, n = pcall(function()
        return f.GetDebugName and f:GetDebugName() or f:GetName()
    end)
    return ok and n or "?"
end

-------------------------------------------------------------------------------
--  Flight Timer
-------------------------------------------------------------------------------
-- Is Flight Timer's early exit button shown, and if not, why. The bar is
-- reached through its Unlock Mode element; getFrame builds the bar when
-- Flight Timer is on, which it has done already on any flight it tracks.
-- Called only on a taxi.
local function FlightTimerExit()
    local elems = EllesmereUI and EllesmereUI._unlockRegisteredElements
    local elem = type(elems) == "table" and elems.EUI_FlightTimer
    if type(elem) ~= "table" or type(elem.getFrame) ~= "function" then return false, "no-element" end
    local ok, bar = pcall(elem.getFrame)
    if not ok then return false, "getFrame-error" end
    if type(bar) ~= "table" or type(bar.IsShown) ~= "function" then return false, "no-bar" end
    if not bar:IsShown() then return false, "bar-hidden" end
    local exit = bar.exit
    if type(exit) ~= "table" or type(exit.IsShown) ~= "function" then return false, "no-exit" end
    if not exit:IsShown() then return false, "exit-hidden" end
    return true, "exit-shown"
end

-------------------------------------------------------------------------------
--  Hiding
-------------------------------------------------------------------------------
local dimmed = false   -- this addon set the alpha to 0 and owes it back
local savedAlpha = 1
local mouseOff = false -- this addon turned the mouse off and owes it back
local lastState

local function Update(why)
    if not leave then return end
    local onTaxi = UnitOnTaxi("player") and true or false
    local exitShown, ft = false, "-"
    if onTaxi then exitShown, ft = FlightTimerExit() end
    -- Alpha is free in combat; EnableMouse on this protected button is not,
    -- and waits for PLAYER_REGEN_ENABLED.
    local combat = InCombatLockdown()
    if onTaxi and exitShown and not (dHideTaxiLeaveDB and dHideTaxiLeaveDB.disabled) then
        if not dimmed then
            dimmed, savedAlpha = true, leave:GetAlpha()
        end
        if leave:GetAlpha() > 0 then leave:SetAlpha(0) end
        if not combat and leave:IsMouseEnabled() then
            leave:EnableMouse(false)
            mouseOff = true
        end
    else
        if dimmed then
            dimmed = false
            leave:SetAlpha(savedAlpha > 0 and savedAlpha or 1)
        end
        if mouseOff and not combat then
            leave:EnableMouse(true)
            mouseOff = false
        end
    end
    local state = ("taxi=%s ft=%s shown=%s alpha=%.2f mouse=%s combat=%s"):format(
        tostring(onTaxi), ft, tostring(leave:IsShown()), leave:GetAlpha(),
        tostring(leave:IsMouseEnabled()), tostring(combat))
    if state ~= lastState then
        lastState = state
        Log((why or "?") .. ": " .. state)
    end
end

-- Checks twice a second while on a taxi: Flight Timer's bar can appear after
-- Blizzard's button, its settings can change mid-flight, and Blizzard may
-- set the alpha back.
local ticker
local watchUntil = 0 -- keep checking until then even off the taxi (takeoff grace)

local function Tick()
    Update("tick")
    if not UnitOnTaxi("player") and GetTime() > watchUntil and ticker then
        ticker:Cancel()
        ticker = nil
    end
end

-- grace: seconds to keep checking before the taxi state is trusted;
-- UnitOnTaxi turns true only a moment after takeoff.
local function Watch(grace, why)
    watchUntil = math.max(watchUntil, GetTime() + (grace or 0))
    Update(why)
    if not ticker then ticker = C_Timer.NewTicker(0.5, Tick) end
end

if leave then
    leave:HookScript("OnShow", function() Watch(5, "OnShow") end)
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_CONTROL_LOST")
events:RegisterEvent("PLAYER_CONTROL_GAINED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON then return end
        local old = dHideTaxiLeaveDB
        dHideTaxiLeaveDB = { version = VERSION, log = log,
            disabled = type(old) == "table" and old.disabled or false,
            prev = type(old) == "table" and old.log or nil }
        local _, build = GetBuildInfo()
        Log(("loaded v%s, client build %s, button %s"):format(VERSION, tostring(build), Name(leave)))
        return
    end
    Watch(event == "PLAYER_CONTROL_LOST" and 5 or 0, event)
end)

-------------------------------------------------------------------------------
--  /dhtl dump: what the addon sees, in chat and in the log
-------------------------------------------------------------------------------
SLASH_DHIDETAXILEAVE1 = "/dhtl"
local function Dump()
    local function Say(s)
        print("|cFF33BBFFdHideTaxiLeave|r " .. s)
        Log("dump: " .. s)
    end
    Update("slash")
    Say("v" .. VERSION .. " " .. (lastState or "no state yet"))
    if leave then
        local p, rel, rp, x, y = leave:GetPoint(1)
        Say(("button %s parent=%s visible=%s at %s %s %s %.0f %.0f"):format(
            Name(leave), Name(leave:GetParent()), tostring(leave:IsVisible()),
            tostring(p), Name(rel), tostring(rp), x or 0, y or 0))
    else
        Say("MainMenuBarVehicleLeaveButton does not exist")
    end
    if UnitOnTaxi("player") then
        local _, ft = FlightTimerExit()
        Say("flight timer: " .. ft)
    end
    -- Hover the button you see while pressing Enter on /dhtl.
    local names = {}
    for _, f in ipairs(GetMouseFoci() or {}) do names[#names + 1] = Name(f) end
    Say("under mouse: " .. (#names > 0 and table.concat(names, ", ") or "-"))
    local found = {}
    local f = EnumerateFrames()
    while f and #found < 20 do
        local ok, n, vis = pcall(function() return f:GetName(), f:IsVisible() end)
        if ok and n and vis and (n:find("Leave") or n:find("Exit") or n:find("Taxi") or n:find("Land")) then
            found[#found + 1] = n
        end
        f = EnumerateFrames(f)
    end
    Say("visible leave/exit/taxi frames: " .. (#found > 0 and table.concat(found, ", ") or "-"))
end

local UI = ns.DanpielUI
local T = UI.Text
local function SettingsPage(host)
    local db = dHideTaxiLeaveDB
    UI:Rows(host, {
        { title = T("Hide duplicate exit", "Скрывать дубликат кнопки выхода",
            "Doppelten Ausstiegsknopf ausblenden", "Masquer le bouton de sortie en double"), on = not db.disabled, run = function()
            db.disabled = not db.disabled
            Watch(0, "settings")
            SettingsPage(host)
        end },
    }, T("Only hides the game button when Flight Timer shows its own exit.",
        "Кнопка игры скрывается только в полёте, когда у Flight Timer видна своя кнопка выхода.",
        "Blendet den Knopf des Spiels nur aus, wenn Flight Timer seinen eigenen zeigt.",
        "Ne masque le bouton du jeu que lorsque Flight Timer affiche le sien."))
end
UI:Register(ADDON, T("Flight paths", "Полёты", "Flugrouten", "Trajets aériens"), SettingsPage, { subtitle = "v" .. VERSION })

-- /dhtl and the addon compartment: the settings; /dhtl dump: what the addon sees.
local function Open()
    UI:Menu(ADDON)
end
SlashCmdList.DHIDETAXILEAVE = function(msg)
    if (msg or ""):lower():match("^%s*dump") then
        Dump()
    else
        Open()
    end
end
dHideTaxiLeave_OnAddonCompartmentClick = Open
