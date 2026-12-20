local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

local CONFIG_FOLDER = "ForsakenToolkit"
local CONFIG_PATH = CONFIG_FOLDER .. "/config.json"

local VALID_CLONE_MODES = {
    ["Direct Ram"] = true,
    ["In Front"] = true,
    ["Between Us"] = true,
    ["Strafe Block"] = true,
    ["Follow Me"] = true,
}

local VALID_IGNORE_LABELS = {
    Shedletsky = true,
    Guest = true,
    ["Jane Doe"] = true,
    ["Two Time"] = true,
    Chance = true,
}

local envGlobals = getfenv() :: any
local fnWriteFile = envGlobals.writefile
local fnReadFile = envGlobals.readfile
local fnIsFile = envGlobals.isfile
local fnIsFolder = envGlobals.isfolder
local fnMakeFolder = envGlobals.makefolder
local hasFilePersistence = type(fnWriteFile) == "function"
    and type(fnReadFile) == "function"
    and type(fnIsFile) == "function"

local function sanitizeIgnoreList(rawList)
    local out = {}
    if type(rawList) ~= "table" then
        return out
    end
    local seen = {}
    for _, item in ipairs(rawList) do
        local label = if type(item) == "table" then item.Title else item
        if type(label) == "string" and VALID_IGNORE_LABELS[label] and not seen[label] then
            seen[label] = true
            table.insert(out, label)
        end
    end
    return out
end

local function isValidKeybindName(name)
    if type(name) ~= "string" or name == "" then
        return false
    end
    local ok, keyCode = pcall(function()
        return Enum.KeyCode[name]
    end)
    return ok and typeof(keyCode) == "EnumItem"
end

local function readSavedConfigFromDisk()
    if not hasFilePersistence then
        return nil
    end
    local okExists, exists = pcall(fnIsFile, CONFIG_PATH)
    if not okExists or not exists then
        return nil
    end
    local okRead, raw = pcall(fnReadFile, CONFIG_PATH)
    if not okRead or type(raw) ~= "string" or raw == "" then
        return nil
    end
    local okDecode, decoded = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if okDecode and type(decoded) == "table" then
        return decoded
    end
    return nil
end

local genv = getgenv()
local loadedFromDisk = false
local Settings = genv.__ForsakenToolkitSettings
if type(Settings) ~= "table" then
    local character = LocalPlayer.Character
    Settings = {
        AntiBlock = true,
        AntiBlockRange = 14,
        KillerAutoParry = true,
        KillerAutoParryRange = 18,
        KillerAutoParryIgnore = {},
        LegacyTwoTime = character ~= nil and character:FindFirstChild("__LocalLegacyTwoTime") ~= nil,
        CloneSandbag = true,
        CloneSandbagMode = "Direct Ram",
        CloneSandbagLead = 2,
        GUIKeybind = "P",
    }

    local saved = readSavedConfigFromDisk()
    if saved then
        loadedFromDisk = true
        if type(saved.AntiBlock) == "boolean" then
            Settings.AntiBlock = saved.AntiBlock
        end
        if tonumber(saved.AntiBlockRange) ~= nil then
            Settings.AntiBlockRange = math.clamp(tonumber(saved.AntiBlockRange) :: number, 6, 20)
        end
        if type(saved.KillerAutoParry) == "boolean" then
            Settings.KillerAutoParry = saved.KillerAutoParry
        end
        if tonumber(saved.KillerAutoParryRange) ~= nil then
            Settings.KillerAutoParryRange = math.clamp(tonumber(saved.KillerAutoParryRange) :: number, 8, 35)
        end
        if type(saved.KillerAutoParryIgnore) == "table" then
            Settings.KillerAutoParryIgnore = sanitizeIgnoreList(saved.KillerAutoParryIgnore)
        end
        if type(saved.LegacyTwoTime) == "boolean" then
            Settings.LegacyTwoTime = saved.LegacyTwoTime
        end
        if type(saved.CloneSandbag) == "boolean" then
            Settings.CloneSandbag = saved.CloneSandbag
        end
        if type(saved.CloneSandbagMode) == "string" and VALID_CLONE_MODES[saved.CloneSandbagMode] then
            Settings.CloneSandbagMode = saved.CloneSandbagMode
        end
        if tonumber(saved.CloneSandbagLead) ~= nil then
            Settings.CloneSandbagLead = math.clamp(tonumber(saved.CloneSandbagLead) :: number, 0, 8)
        end
        if isValidKeybindName(saved.GUIKeybind) then
            Settings.GUIKeybind = saved.GUIKeybind
        end
    end

    genv.__ForsakenToolkitSettings = Settings
end
Settings.AntiBlockRange = math.clamp(tonumber(Settings.AntiBlockRange) or 14, 6, 20)
Settings.GUIKeybind = if isValidKeybindName(Settings.GUIKeybind) then Settings.GUIKeybind else "P"
if Settings.KillerAutoParry == nil then
    Settings.KillerAutoParry = true
end
Settings.KillerAutoParryRange = math.clamp(tonumber(Settings.KillerAutoParryRange) or 18, 8, 35)
Settings.KillerAutoParryIgnore = sanitizeIgnoreList(Settings.KillerAutoParryIgnore)
if Settings.CloneSandbag == nil then
    Settings.CloneSandbag = true
end
Settings.CloneSandbagMode = if type(Settings.CloneSandbagMode) == "string" and VALID_CLONE_MODES[Settings.CloneSandbagMode]
    then Settings.CloneSandbagMode
    else "Direct Ram"
Settings.CloneSandbagLead = math.clamp(tonumber(Settings.CloneSandbagLead) or 2, 0, 8)
Settings.ServerPushAssist = nil
Settings.GuestChargeAim = nil
Settings.VeeBumperAssist = nil
Settings.PushBlock = nil
Settings.AutoParry = nil
Settings.AutoParryPunch = nil
Settings.AutoParryRange = nil

local lastSavedConfigJson = nil

local function buildConfigSnapshot()
    return {
        AntiBlock = Settings.AntiBlock == true,
        AntiBlockRange = math.clamp(tonumber(Settings.AntiBlockRange) or 14, 6, 20),
        KillerAutoParry = Settings.KillerAutoParry == true,
        KillerAutoParryRange = math.clamp(tonumber(Settings.KillerAutoParryRange) or 18, 8, 35),
        KillerAutoParryIgnore = sanitizeIgnoreList(Settings.KillerAutoParryIgnore),
        LegacyTwoTime = Settings.LegacyTwoTime == true,
        CloneSandbag = Settings.CloneSandbag == true,
        CloneSandbagMode = Settings.CloneSandbagMode,
        CloneSandbagLead = math.clamp(tonumber(Settings.CloneSandbagLead) or 2, 0, 8),
        GUIKeybind = Settings.GUIKeybind,
    }
end

local function saveSettingsToDisk(forceWrite)
    if not hasFilePersistence then
        return false
    end
    local okEncode, encoded = pcall(function()
        return HttpService:JSONEncode(buildConfigSnapshot())
    end)
    if not okEncode or type(encoded) ~= "string" then
        return false
    end
    if not forceWrite and encoded == lastSavedConfigJson then
        return true
    end
    if type(fnIsFolder) == "function" and type(fnMakeFolder) == "function" then
        local okCheck, exists = pcall(fnIsFolder, CONFIG_FOLDER)
        if not okCheck or not exists then
            pcall(fnMakeFolder, CONFIG_FOLDER)
        end
    end
    local okWrite = pcall(fnWriteFile, CONFIG_PATH, encoded)
    if okWrite then
        lastSavedConfigJson = encoded
        return true
    end
    return false
end

local function formatConfigGuideText(keyName)
    if hasFilePersistence then
        return keyName .. " shows or hides this window. Auto-save & auto-load active (" .. CONFIG_PATH .. ")."
    end
    return keyName .. " shows or hides this window. Session-only persistence (executor file APIs unavailable)."
end

saveSettingsToDisk(not loadedFromDisk)

genv.__ForsakenToolkitGeneration = (tonumber(genv.__ForsakenToolkitGeneration) or 0) + 1
local executionGeneration = genv.__ForsakenToolkitGeneration

local stateGlobal = (getfenv() :: any).STATE
local ToolkitState
if type(stateGlobal) == "table" then
    ToolkitState = stateGlobal
else
    if type(genv.__ForsakenToolkitCleanup) == "function" then
        pcall(genv.__ForsakenToolkitCleanup)
    end

    local alive = true
    local cleanups = {}
    local connections = {}
    local overrides = {}

    local function standaloneCleanup()
        alive = false
        for _, fn in ipairs(cleanups) do
            pcall(fn)
        end
        for _, conn in ipairs(connections) do
            pcall(function()
                conn:Disconnect()
            end)
        end
        for _, entry in ipairs(overrides) do
            pcall(function()
                entry.Target[entry.Key] = entry.Original
            end)
        end
        table.clear(cleanups)
        table.clear(connections)
        table.clear(overrides)
    end

    genv.__ForsakenToolkitCleanup = standaloneCleanup
    ToolkitState = {
        override = function(target, key, fn)
            table.insert(overrides, {
                Target = target,
                Key = key,
                Original = target[key],
            })
            target[key] = fn
        end,
        connect = function(signal, fn)
            local conn = signal:Connect(fn)
            table.insert(connections, conn)
            return conn
        end,
        alive = function()
            return alive
        end,
        onCleanup = function(fn)
            table.insert(cleanups, fn)
        end,
    }
end

local getIdentity = (getfenv() :: any).getthreadidentity
local setIdentity = (getfenv() :: any).setthreadidentity

local function runElevated(fn, ...)
    local prev = if type(getIdentity) == "function" then getIdentity() else nil
    if type(setIdentity) == "function" then
        setIdentity(8)
    end
    local ok, result = pcall(fn, ...)
    if prev ~= nil and type(setIdentity) == "function" then
        setIdentity(prev)
    end
    return ok, result
end

local function safeRequire(moduleScript)
    local prev = if type(getIdentity) == "function" then getIdentity() else nil
    local ok, result = pcall(require, moduleScript)
    if prev ~= nil and type(setIdentity) == "function" then
        setIdentity(prev)
    end
    return ok, result
end

local currentGUIKeybind = Settings.GUIKeybind
local initialToggleKey = Enum.KeyCode.RightControl
pcall(function()
    initialToggleKey = Enum.KeyCode[currentGUIKeybind] or initialToggleKey
end)

local Window = WindUI:CreateWindow({
    Title = "Forsaken Toolkit",
    Icon = "shield",
    Author = "Killers • Sandbagging • Skins • Config",
    Size = UDim2.fromOffset(650, 440),
    MinSize = Vector2.new(560, 350),
    Theme = "Dark",
    SideBarWidth = 180,
    ToggleKey = initialToggleKey,
    IgnoreAlerts = true,
})

local KillersTab = Window:Tab({
    Title = "Killers",
    Icon = "swords",
})

local SandbagTab = Window:Tab({
    Title = "Sandbagging",
    Icon = "users",
})

local SkinsTab = Window:Tab({
    Title = "Skins",
    Icon = "user-round",
})

local ConfigTab = Window:Tab({
    Title = "Config",
    Icon = "settings",
})

local AntiBlockToggle = KillersTab:Toggle({
    Title = "Anti Block",
    Desc = "Cancels your M1 before it is sent when a nearby Guest is blocking.",
    Icon = "shield-ban",
    Value = Settings.AntiBlock,
    Callback = function(value)
        Settings.AntiBlock = value
        saveSettingsToDisk(false)
    end,
})

KillersTab:Slider({
    Title = "Anti Block Range",
    Desc = "Maximum Guest distance in studs. The Guest must also be in front of you.",
    Value = {
        Min = 6,
        Max = 20,
        Default = Settings.AntiBlockRange,
    },
    Step = 1,
    Callback = function(value)
        Settings.AntiBlockRange = value
        saveSettingsToDisk(false)
    end,
})

local KillerAutoParryToggle = KillersTab:Toggle({
    Title = "Killer Auto Parry (Raging Pace / 404)",
    Desc = "Uses RagingPace (Slasher) or 404Error (JohnDoe) on nearby survivor stun animations or sounds.",
    Icon = "shield-alert",
    Value = Settings.KillerAutoParry,
    Callback = function(value)
        Settings.KillerAutoParry = value
        saveSettingsToDisk(false)
    end,
})

KillersTab:Slider({
    Title = "Killer Auto Parry Range",
    Desc = "Detection distance (studs) for melee stuns (Chance gun checks up to 75 studs with line of sight).",
    Value = {
        Min = 8,
        Max = 35,
        Default = Settings.KillerAutoParryRange,
    },
    Step = 1,
    Callback = function(value)
        Settings.KillerAutoParryRange = value
        saveSettingsToDisk(false)
    end,
})

KillersTab:Dropdown({
    Title = "Ignore Survivors (Auto Parry)",
    Desc = "Selected survivors will NOT trigger Killer Auto Parry.",
    Values = { "Shedletsky", "Guest", "Jane Doe", "Two Time", "Chance" },
    Value = sanitizeIgnoreList(Settings.KillerAutoParryIgnore),
    Multi = true,
    AllowNone = true,
    Callback = function(selected)
        if type(selected) == "table" then
            Settings.KillerAutoParryIgnore = sanitizeIgnoreList(selected)
            saveSettingsToDisk(false)
        end
    end,
})

local CloneSandbagToggle = SandbagTab:Toggle({
    Title = "007n7 Clone Sandbag (Server-Sided)",
    Desc = "Drives your 26-speed [Cursor] Clone into the killer or traces your moves in Follow Me mode. Switch Inject to [Cursor] manually.",
    Icon = "users",
    Value = Settings.CloneSandbag,
    Callback = function(value)
        Settings.CloneSandbag = value
        saveSettingsToDisk(false)
    end,
})

SandbagTab:Dropdown({
    Title = "Clone Sandbag Mode",
    Desc = "How your 007n7 [Cursor] Clone steers.",
    Values = { "Direct Ram", "In Front", "Between Us", "Strafe Block", "Follow Me" },
    Value = Settings.CloneSandbagMode,
    Multi = false,
    AllowNone = false,
    Callback = function(value)
        if type(value) == "string" then
            Settings.CloneSandbagMode = value
            saveSettingsToDisk(false)
        end
    end,
})

SandbagTab:Slider({
    Title = "Clone Lead Distance",
    Desc = "Lead distance ahead of the killer, or prediction horizon in Follow Me mode.",
    Value = {
        Min = 0,
        Max = 8,
        Default = Settings.CloneSandbagLead,
    },
    Step = 1,
    Callback = function(value)
        Settings.CloneSandbagLead = value
        saveSettingsToDisk(false)
    end,
})

local LegacyToggle = SkinsTab:Toggle({
    Title = "Legacy Two Time",
    Desc = "Plain old Legacy Two Time appearance with no milestone accessories and the original animations.",
    Icon = "user-round",
    Value = Settings.LegacyTwoTime,
    Callback = function(value)
        Settings.LegacyTwoTime = value
        saveSettingsToDisk(false)
    end,
})

local GUIKeybindElement = ConfigTab:Keybind({
    Title = "GUI Toggle Keybind",
    Desc = "Choose a keyboard key that shows or hides this window. It applies as soon as the key is selected.",
    Value = currentGUIKeybind,
    Callback = function() end,
})

local InstructionsParagraph = ConfigTab:Paragraph({
    Title = "Menu & Auto-Save",
    Desc = formatConfigGuideText(currentGUIKeybind),
})

ConfigTab:Paragraph({
    Title = "Scope",
    Desc = "Killers: Anti Block + Killer Auto Parry (Guest only triggers on Parry Punch, Jane Doe only triggers when you have Resonance). Sandbagging: server-sided 007n7 [Cursor] Clone. Skins: client-only Legacy Two Time.",
})

KillersTab:Select()

local PlayersFolder = workspace:WaitForChild("Players")
local KillersFolder = PlayersFolder:WaitForChild("Killers")
local SurvivorsFolder = PlayersFolder:WaitForChild("Survivors")

local function isKiller()
    local character = LocalPlayer.Character
    return character ~= nil and character.Parent == KillersFolder
end

local m1NameCache = {}

local function staticM1Name(characterName)
    if characterName == "c00lkidd"
        or characterName == "c00lkiddMasked"
        or characterName == "c00lkiddOVERHAUL"
        or characterName == "!c00lkiddOVERHAUL" then
        return "Tag"
    elseif characterName == "Noli" or characterName == "NoliMasked" then
        return "Stab"
    elseif characterName == "Sixer" or characterName == "SixerMasked" then
        return "Carving Slash"
    elseif characterName == "!Cat" then
        return "Bite"
    elseif characterName == "!Fog" then
        return "Vanish"
    elseif characterName == "!Horse" then
        return "WalkspeedOverride"
    end

    return "Slash"
end

local function getM1Name(resolveFromConfig)
    local character = LocalPlayer.Character
    if not character then
        return "Slash"
    end

    local cached = m1NameCache[character.Name]
    if cached or not resolveFromConfig then
        return cached or staticM1Name(character.Name)
    end

    local abilityName = staticM1Name(character.Name)
    local assets = ReplicatedStorage:FindFirstChild("Assets")
    local killers = assets and assets:FindFirstChild("Killers")
    local actor = killers and killers:FindFirstChild(character.Name)
    local behavior = actor and actor:FindFirstChild("Behavior")
    if behavior then
        local ok, data = safeRequire(behavior)
        if ok and type(data) == "table" and type(data.Abilities) == "table" then
            for name, ability in pairs(data.Abilities) do
                if type(ability) == "table" and ability.KeybindType == "MainAbility" then
                    abilityName = name
                    break
                end
            end
        end
    end

    m1NameCache[character.Name] = abilityName
    return abilityName
end

local lastBlockNotification = 0
local blockedAttacks = 0

local guestBlockAnimIds = {}

local function addBlockAnimIds(value)
    if type(value) == "string" then
        local numericId = string.match(value, "%d+")
        if numericId then
            guestBlockAnimIds[numericId] = true
        end
    elseif type(value) == "table" then
        for _, nested in pairs(value) do
            addBlockAnimIds(nested)
        end
    end
end

do
    local assets = ReplicatedStorage:FindFirstChild("Assets")
    local survivorsAssets = assets and assets:FindFirstChild("Survivors")
    local guestFolder = survivorsAssets and survivorsAssets:FindFirstChild("Guest1337")
    local guestConfig = guestFolder and guestFolder:FindFirstChild("Config")
    if guestConfig and guestConfig:IsA("ModuleScript") then
        local ok, data = pcall(require, guestConfig)
        if ok and type(data) == "table" and type(data.Animations) == "table" then
            addBlockAnimIds(data.Animations.Block)
        end
    end

    local skinsRoot = assets and assets:FindFirstChild("Skins")
    local survivorSkins = skinsRoot and skinsRoot:FindFirstChild("Survivors")
    local guestSkins = survivorSkins and survivorSkins:FindFirstChild("Guest1337")
    if guestSkins then
        for _, skin in ipairs(guestSkins:GetChildren()) do
            local skinConfig = skin:FindFirstChild("Config")
            if skinConfig and skinConfig:IsA("ModuleScript") then
                local ok, data = pcall(require, skinConfig)
                if ok and type(data) == "table" and type(data.Animations) == "table" then
                    addBlockAnimIds(data.Animations.Block)
                end
            end
        end
    end
end

local function isSurvivorBlocking(survivor)
    if survivor:GetAttribute("isblocking") == true then
        return true
    end

    local humanoid = survivor:FindFirstChildOfClass("Humanoid")
    if not humanoid then
        return false
    end

    local animator = humanoid:FindFirstChildOfClass("Animator")
    local ok, tracks = pcall(function()
        if animator then
            return animator:GetPlayingAnimationTracks()
        end
        return humanoid:GetPlayingAnimationTracks()
    end)
    if not ok or type(tracks) ~= "table" then
        return false
    end

    local isGuest = survivor.Name == "Guest1337"
    for _, track in ipairs(tracks) do
        if track.IsPlaying and track.Animation then
            local numericId = string.match(tostring(track.Animation.AnimationId), "%d+")
            if numericId and guestBlockAnimIds[numericId] then
                return true
            end
            if isGuest and string.find(string.lower(track.Animation.Name), "block", 1, true) then
                return true
            end
        end
    end

    return false
end

local function shouldBlockM1()
    if not Settings.AntiBlock or not isKiller() then
        return false
    end

    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then
        return false
    end

    local rootLook = root.CFrame.LookVector
    local flatRootLook = Vector3.new(rootLook.X, 0, rootLook.Z)
    local camera = workspace.CurrentCamera
    local cameraLook = camera and camera.CFrame.LookVector
    local flatCameraLook = cameraLook and Vector3.new(cameraLook.X, 0, cameraLook.Z)

    for _, survivor in ipairs(SurvivorsFolder:GetChildren()) do
        if isSurvivorBlocking(survivor) then
            local targetRoot = survivor:FindFirstChild("HumanoidRootPart")
            if targetRoot then
                local offset = targetRoot.Position - root.Position
                local flatOffset = Vector3.new(offset.X, 0, offset.Z)

                if math.abs(offset.Y) <= 7 then
                    if flatOffset.Magnitude <= 0.05 then
                        return true
                    elseif flatOffset.Magnitude <= Settings.AntiBlockRange then
                        local direction = flatOffset.Unit
                        local inFront = flatRootLook.Magnitude > 0.05
                            and flatRootLook.Unit:Dot(direction) > 0.4
                        if not inFront and flatCameraLook and flatCameraLook.Magnitude > 0.05 then
                            inFront = flatCameraLook.Unit:Dot(direction) > 0.4
                        end

                        if inFront then
                            return true
                        end
                    end
                end
            end
        end
    end

    return false
end

local NetworkModule = ReplicatedStorage:WaitForChild("Modules")
    :WaitForChild("Network")
    :WaitForChild("Network")
local Network = (require :: any)(NetworkModule)
local originalFireServerConnection = Network.FireServerConnection

-- The current Network layer compresses its arguments before FireServer, so
-- intercept one layer earlier, while the route and ability name are readable.
ToolkitState.override(Network, "FireServerConnection", function(self, route, connectionType, ...)
    local abilityName = select(1, ...)

    if route == "UseActorAbility"
        and connectionType == "REMOTE_EVENT"
        and abilityName == getM1Name(true)
        and shouldBlockM1() then
        blockedAttacks += 1

        local now = os.clock()
        if now - lastBlockNotification >= 1.5 then
            lastBlockNotification = now
            runElevated(function()
                WindUI:Notify({
                    Title = "Anti Block",
                    Content = "Cancelled an M1 aimed at a blocking Guest.",
                    Duration = 2,
                    Icon = "shield-ban",
                })
            end)
        end

        return
    end

    return originalFireServerConnection(self, route, connectionType, ...)
end)

-- Legacy Two Time: detach the original appearance and weld exactly one of the
-- game's legacy models to the existing animated body. Only the local player's
-- rig is changed; the Humanoid, Animator, tracks, and abilities stay intact.
local legacyState = {
    Character = nil,
    Appearance = nil,
    Life = nil,
    HiddenModels = {},
    HiddenParts = {},
    WeldPairs = {},
    LifeConnection = nil,
}

local function removeLegacyClones(character)
    if not character then
        return
    end
    for _, child in ipairs(character:GetChildren()) do
        if child.Name == "__LocalLegacyTwoTime" then
            child:Destroy()
        end
    end
end

local function restoreLegacyAppearance()
    if legacyState.LifeConnection then
        legacyState.LifeConnection:Disconnect()
        legacyState.LifeConnection = nil
    end
    if legacyState.Appearance then
        legacyState.Appearance:Destroy()
    end
    removeLegacyClones(legacyState.Character)
    removeLegacyClones(LocalPlayer.Character)

    for _, entry in ipairs(legacyState.HiddenModels) do
        if entry.Model then
            pcall(function()
                entry.Model.Parent = entry.Parent
            end)
        end
    end

    for instance, oldTransparency in pairs(legacyState.HiddenParts) do
        if instance.Parent then
            instance.Transparency = oldTransparency
        end
    end

    legacyState.Character = nil
    legacyState.Appearance = nil
    legacyState.Life = nil
    table.clear(legacyState.HiddenModels)
    table.clear(legacyState.HiddenParts)
    table.clear(legacyState.WeldPairs)
end

local function applyLegacyAppearance(character, life)
    restoreLegacyAppearance()

    local legacyConfig = ReplicatedStorage.Assets.Skins.Survivors.TwoTime.LegacyMS25TwoTime.Config
    local template = legacyConfig:FindFirstChild("Life" .. tostring(life))
    if not template or not template:IsA("Model") then
        return false
    end

    for _, child in ipairs(character:GetChildren()) do
        local isLifeModel = child.Name == "Life1" or child.Name == "Life2"
        local isClothingOrAccessory = child:IsA("Accessory")
            or child:IsA("Shirt")
            or child:IsA("Pants")
            or child:IsA("ShirtGraphic")
            or child:IsA("CharacterMesh")
        if child:IsA("BasePart")
            and child.Name ~= "Expression"
            and child.Name ~= "CollisionHitbox"
            and child.Name ~= "QueryHitbox"
            and child.Name ~= "VisibilityDetector"
            and child.Name ~= "NoclipDetector" then
            legacyState.HiddenParts[child] = child.Transparency
            child.Transparency = 1

            for _, descendant in ipairs(child:GetDescendants()) do
                if descendant:IsA("Decal") and descendant.Name ~= "Expression" then
                    legacyState.HiddenParts[descendant] = descendant.Transparency
                    descendant.Transparency = 1
                end
            end
        elseif (child:IsA("Model") and isLifeModel) or isClothingOrAccessory then
            table.insert(legacyState.HiddenModels, {
                Model = child,
                Parent = child.Parent,
            })
            child.Parent = nil
        end
    end

    local appearance = template:Clone()
    appearance.Name = "__LocalLegacyTwoTime"

    -- Legacy Milestone I uses the plain old body but adds a right-arm bandage
    -- and a second-life halo. Remove only those milestone additions; keep the
    -- original tail, wings, gloves, hair, and Spawn emblem.
    for _, descendant in ipairs(appearance:GetDescendants()) do
        if descendant:IsA("BasePart")
            and (descendant.Name == "RightBandages" or descendant.Name == "halo") then
            descendant:Destroy()
        end
    end

    for _, descendant in ipairs(appearance:GetDescendants()) do
        if descendant:IsA("WeldConstraint")
            and (not descendant.Part0 or not descendant.Part0.Parent or not descendant.Part1 or not descendant.Part1.Parent) then
            descendant:Destroy()
        elseif descendant:IsA("BasePart") then
            descendant.CollisionGroup = "Survivors"
            descendant.CanCollide = false
            descendant.CanTouch = false
            descendant.CanQuery = false
            descendant.Massless = true
            descendant.LocalTransparencyModifier = 0
        end
    end

    for _, part in ipairs(appearance:GetChildren()) do
        local bodyPart = character:FindFirstChild(part.Name)
        if part:IsA("BasePart") and bodyPart and bodyPart:IsA("BasePart") then
            part.Anchored = false
            part.CanCollide = false
            part.CFrame = bodyPart.CFrame
            part.LocalTransparencyModifier = bodyPart.LocalTransparencyModifier

            local weld = Instance.new("WeldConstraint")
            weld.Name = "__LocalLegacyWeld"
            weld.Part0 = bodyPart
            weld.Part1 = part
            weld.Parent = part

            table.insert(legacyState.WeldPairs, {
                BodyPart = bodyPart,
                ClonePart = part,
            })
        end
    end

    appearance.Parent = character
    legacyState.Character = character
    legacyState.Appearance = appearance
    legacyState.Life = life
    return true
end

local function enforceLegacyHiddenState()
    for _, entry in ipairs(legacyState.HiddenModels) do
        if entry.Model and entry.Model.Parent ~= nil then
            entry.Model.Parent = nil
        end
    end
    for instance in pairs(legacyState.HiddenParts) do
        if instance.Parent and instance.Transparency ~= 1 then
            instance.Transparency = 1
        end
    end
    for _, pair in ipairs(legacyState.WeldPairs) do
        if pair.BodyPart.Parent and pair.ClonePart.Parent then
            pair.ClonePart.LocalTransparencyModifier = pair.BodyPart.LocalTransparencyModifier
        end
    end
end

local function updateLegacyAppearance()
    local character = LocalPlayer.Character
    local valid = Settings.LegacyTwoTime
        and character ~= nil
        and character.Name == "TwoTime"
        and character.Parent == SurvivorsFolder

    if not valid then
        restoreLegacyAppearance()
        return
    end

    local life = character:GetAttribute("IsSecondLife") == true and 2 or 1
    local originalReplaced = character:FindFirstChild("Life1") or character:FindFirstChild("Life2")
    if legacyState.Character == character
        and legacyState.Life == life
        and legacyState.Appearance
        and legacyState.Appearance.Parent == character
        and not originalReplaced then
        enforceLegacyHiddenState()
        return
    end

    if applyLegacyAppearance(character, life) then
        legacyState.LifeConnection = character:GetAttributeChangedSignal("IsSecondLife"):Connect(function()
            task.defer(updateLegacyAppearance)
        end)
    end
end

-- Also remove duplicates left by older versions when this file is reloaded.
restoreLegacyAppearance()

-- Server-sided 007n7 Clone Sandbag:
-- Forsaken's Killerweight creates NoCollisionConstraints only for real players in
-- workspace.Players.Survivors, NOT for 007n7 Clones in workspace.Map.Ingame.
-- Clones spawn server-owned with CanCollide=true in CollisionGroup="Survivors"
-- (which collides with "Killers"), so steering a [Cursor] Clone into the killer's
-- path physically blocks them on the killer's screen and server.
local cloneSandbagPolls = 0
local lastCloneSandbagPoll = 0
local lastCloneTargetKiller = nil
local clonePathState = {
    Clone = nil,
    Waypoints = {},
    Index = 1,
    Computing = false,
    LastComputeTime = 0,
    LastGoal = nil,
    TurnSign = 1,
    LastTurnTime = 0,
    InFrontSide = 1,
    InFrontCutIn = false,
    Mode = "Idle",
}

local function resetClonePathState(cloneModel)
    clonePathState.Clone = cloneModel
    clonePathState.Waypoints = {}
    clonePathState.Index = 1
    clonePathState.Computing = false
    clonePathState.LastComputeTime = 0
    clonePathState.LastGoal = nil
    clonePathState.TurnSign = 1
    clonePathState.LastTurnTime = 0
    clonePathState.InFrontSide = 1
    clonePathState.InFrontCutIn = false
    clonePathState.Mode = "Idle"
end

local function createCloneRayParams(cloneModel)
    local ignore = {}
    if KillersFolder then
        table.insert(ignore, KillersFolder)
    end
    if SurvivorsFolder then
        table.insert(ignore, SurvivorsFolder)
    end
    if cloneModel then
        table.insert(ignore, cloneModel)
    end
    if LocalPlayer.Character then
        table.insert(ignore, LocalPlayer.Character)
    end
    local ragdolls = workspace:FindFirstChild("Ragdolls")
    if ragdolls then
        table.insert(ignore, ragdolls)
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = ignore
    params.RespectCanCollide = true
    params.CollisionGroup = "Survivors"
    return params
end

local function hasClearClonePath(fromPos, toPos, cloneModel)
    local flatDelta = Vector3.new(toPos.X - fromPos.X, 0, toPos.Z - fromPos.Z)
    if flatDelta.Magnitude <= 1.5 then
        return true
    end
    if math.abs(toPos.Y - fromPos.Y) > 6 then
        return false
    end

    local params = createCloneRayParams(cloneModel)
    local originHigh = Vector3.new(fromPos.X, fromPos.Y + 0.5, fromPos.Z)
    local destHigh = Vector3.new(toPos.X, toPos.Y + 0.5, toPos.Z)
    local deltaHigh = destHigh - originHigh

    if workspace:Raycast(originHigh, deltaHigh, params) ~= nil then
        return false
    end

    -- Low ray catches balcony railings, fences, and furniture below HumanoidRootPart.Y
    local originLow = Vector3.new(fromPos.X, fromPos.Y - 2.2, fromPos.Z)
    local destLow = Vector3.new(toPos.X, toPos.Y - 2.2, toPos.Z)
    local deltaLow = destLow - originLow
    if workspace:Raycast(originLow, deltaLow, params) ~= nil then
        return false
    end

    local side = flatDelta.Unit:Cross(Vector3.yAxis) * 0.95
    local leftHit = workspace:Raycast(originHigh + side, deltaHigh, params)
    if leftHit and leftHit.Distance > 0.1 then
        return false
    end

    local rightHit = workspace:Raycast(originHigh - side, deltaHigh, params)
    if rightHit and rightHit.Distance > 0.1 then
        return false
    end

    local leftLowHit = workspace:Raycast(originLow + side, deltaLow, params)
    if leftLowHit and leftLowHit.Distance > 0.1 then
        return false
    end

    local rightLowHit = workspace:Raycast(originLow - side, deltaLow, params)
    if rightLowHit and rightLowHit.Distance > 0.1 then
        return false
    end

    return true
end

local function clampToWall(fromPos, targetPos, cloneModel, minDistFromBase)
    local origin = Vector3.new(fromPos.X, fromPos.Y + 0.5, fromPos.Z)
    local flatDelta = Vector3.new(targetPos.X - fromPos.X, 0, targetPos.Z - fromPos.Z)
    if flatDelta.Magnitude <= 0.25 then
        return targetPos
    end

    local params = createCloneRayParams(cloneModel)
    local hit = workspace:Raycast(origin, flatDelta, params)
    if hit then
        local safeDist = math.max(minDistFromBase or 4, hit.Distance - 1.2)
        local safePos = fromPos + flatDelta.Unit * safeDist
        return Vector3.new(safePos.X, targetPos.Y, safePos.Z)
    end
    return targetPos
end

local function projectCarrotTarget(fromPos, waypointPos, minCarrotDist)
    local flatDelta = Vector3.new(waypointPos.X - fromPos.X, 0, waypointPos.Z - fromPos.Z)
    local dist = flatDelta.Magnitude
    local targetDist = math.max(minCarrotDist or 22, dist)
    if dist > 0.1 then
        local projected = fromPos + flatDelta.Unit * targetDist
        return Vector3.new(projected.X, waypointPos.Y, projected.Z)
    end
    return waypointPos
end

local function computeLocalGridPath(startPos, goalPos, cloneModel)
    local params = createCloneRayParams(cloneModel)
    local function getFloorY(pos)
        local h = workspace:Raycast(pos + Vector3.new(0, 2, 0), Vector3.new(0, -10, 0), params)
        return h and h.Position.Y or nil
    end

    local startFloorY = getFloorY(startPos) or (startPos.Y - 3)
    local goalFloorY = getFloorY(goalPos) or (goalPos.Y - 3)

    local STEP = 4
    local MAX_NODES = 420
    local nodes = {}
    local visited = {}
    local frontier = {}

    local function keyOf(gx, gz)
        return gx .. "," .. gz
    end

    local function tryStep(xA, yA, zA, nx, nz)
        local floorB = workspace:Raycast(Vector3.new(nx, yA + 3.5, nz), Vector3.new(0, -9, 0), params)
        if not floorB then
            return nil
        end
        local yB = floorB.Position.Y
        local dy = yB - yA
        if dy > 3.2 or dy < -4.2 then
            return nil
        end

        local yLow = math.max(yA, yB) + 0.9
        local yHigh = math.max(yA, yB) + 2.6
        local dHoriz = Vector3.new(nx - xA, 0, nz - zA)
        if workspace:Raycast(Vector3.new(xA, yLow, zA), dHoriz, params) then
            return nil
        end
        if workspace:Raycast(Vector3.new(xA, yHigh, zA), dHoriz, params) then
            return nil
        end

        local side = dHoriz.Unit:Cross(Vector3.yAxis) * 0.9
        local hL = workspace:Raycast(Vector3.new(xA, yLow, zA) + side, dHoriz, params)
        if hL and hL.Distance > 0.1 then
            return nil
        end
        local hR = workspace:Raycast(Vector3.new(xA, yLow, zA) - side, dHoriz, params)
        if hR and hR.Distance > 0.1 then
            return nil
        end

        return yB
    end

    local function pushNode(gx, gz, x, y, z, gCost, parentIdx)
        local k = keyOf(gx, gz)
        if visited[k] then
            return
        end
        visited[k] = true
        local dXZ = math.sqrt((goalPos.X - x) ^ 2 + (goalPos.Z - z) ^ 2)
        local dY = math.abs(goalFloorY - y)
        local score = gCost + dXZ * 0.8 + dY * 4.5
        table.insert(nodes, {
            gx = gx,
            gz = gz,
            x = x,
            y = y,
            z = z,
            g = gCost,
            parent = parentIdx,
            dY = dY,
            dXZ = dXZ,
        })
        table.insert(frontier, { idx = #nodes, score = score })
    end

    pushNode(0, 0, startPos.X, startFloorY, startPos.Z, 0, nil)

    local bestIdx = 1
    local bestGoalScore = math.huge
    local dirs = {
        { 1, 0, 1 },
        { -1, 0, 1 },
        { 0, 1, 1 },
        { 0, -1, 1 },
        { 1, 1, 1.414 },
        { 1, -1, 1.414 },
        { -1, 1, 1.414 },
        { -1, -1, 1.414 },
    }

    while #frontier > 0 and #nodes < MAX_NODES do
        local minPos = 1
        local minVal = frontier[1].score
        for i = 2, #frontier do
            if frontier[i].score < minVal then
                minVal = frontier[i].score
                minPos = i
            end
        end

        local cur = table.remove(frontier, minPos)
        local n = nodes[cur.idx]
        if cur.idx ~= 1 then
            local goalScore = n.dY * 5 + n.dXZ
            if goalScore < bestGoalScore then
                bestGoalScore = goalScore
                bestIdx = cur.idx
            end
        end
        if n.dXZ <= 5 and n.dY <= 4 then
            bestIdx = cur.idx
            break
        end

        for _, d in ipairs(dirs) do
            local ngx, ngz = n.gx + d[1], n.gz + d[2]
            if not visited[keyOf(ngx, ngz)] then
                local nx = startPos.X + ngx * STEP
                local nz = startPos.Z + ngz * STEP
                local ny = tryStep(n.x, n.y, n.z, nx, nz)
                if ny then
                    pushNode(ngx, ngz, nx, ny, nz, n.g + d[3] * STEP, cur.idx)
                end
            end
        end
    end

    if bestIdx == 1 then
        return {}
    end

    local waypoints = {}
    local curIdx = bestIdx
    while curIdx do
        local nd = nodes[curIdx]
        table.insert(waypoints, 1, { Position = Vector3.new(nd.x, nd.y + 3, nd.z) })
        curIdx = nd.parent
    end
    return waypoints
end

local function requestClonePathUpdate(cloneModel, startPos, goalPos)
    if clonePathState.Computing then
        return
    end

    local now = os.clock()
    local goalMoved = not clonePathState.LastGoal or (goalPos - clonePathState.LastGoal).Magnitude > 6
    local nearEnd = #clonePathState.Waypoints > 0 and clonePathState.Index >= math.max(2, #clonePathState.Waypoints - 2)
    local cooldown = if #clonePathState.Waypoints == 0 or nearEnd or goalMoved then 0.15 else 0.3
    if (now - clonePathState.LastComputeTime) < cooldown then
        return
    end

    clonePathState.Computing = true
    clonePathState.LastComputeTime = now
    clonePathState.LastGoal = goalPos

    task.spawn(function()
        local ok, path = pcall(function()
            local p = PathfindingService:CreatePath({
                AgentRadius = 1.6,
                AgentHeight = 5,
                AgentCanJump = false,
                WaypointSpacing = 10,
            })
            p:ComputeAsync(startPos, goalPos)
            return p
        end)

        local resolvedWaypoints = nil
        if ok and path and (path.Status == Enum.PathStatus.Success or path.Status == Enum.PathStatus.ClosestNoPath) then
            local waypoints = path:GetWaypoints()
            local snappedToRoof = #waypoints >= 1 and math.abs(waypoints[1].Position.Y - startPos.Y) > 10
            if #waypoints >= 2 and not snappedToRoof then
                resolvedWaypoints = waypoints
            end
        end

        if not resolvedWaypoints then
            local gridWaypoints = computeLocalGridPath(startPos, goalPos, cloneModel)
            if #gridWaypoints >= 2 then
                resolvedWaypoints = gridWaypoints
            end
        end

        if clonePathState.Clone == cloneModel then
            if resolvedWaypoints then
                local cloneRoot = cloneModel and cloneModel:FindFirstChild("HumanoidRootPart")
                local livePos = cloneRoot and cloneRoot.Position or startPos
                local startIdx = #resolvedWaypoints
                for i = 2, #resolvedWaypoints do
                    local wp = resolvedWaypoints[i].Position
                    local d = Vector3.new(wp.X - livePos.X, 0, wp.Z - livePos.Z).Magnitude
                    if d > 5.5 then
                        startIdx = i
                        break
                    end
                end
                clonePathState.Waypoints = resolvedWaypoints
                clonePathState.Index = startIdx
            else
                clonePathState.Waypoints = {}
                clonePathState.Index = 1
            end
        end
        clonePathState.Computing = false
    end)
end

local function computeWallSlideTarget(clonePos, goalPos, cloneModel)
    local flatDelta = Vector3.new(goalPos.X - clonePos.X, 0, goalPos.Z - clonePos.Z)
    if flatDelta.Magnitude <= 1.5 then
        return goalPos
    end

    local dir = flatDelta.Unit
    local params = createCloneRayParams(cloneModel)
    local originHigh = Vector3.new(clonePos.X, clonePos.Y + 0.5, clonePos.Z)
    local originLow = Vector3.new(clonePos.X, clonePos.Y - 2.2, clonePos.Z)
    local probeDist = math.min(12, math.max(5, flatDelta.Magnitude * 0.7))

    local signOrder = if clonePathState.TurnSign >= 0 then { 1, -1 } else { -1, 1 }
    local bestPos = nil
    local bestScore = math.huge
    local chosenSign = clonePathState.TurnSign

    for _, deg in ipairs({ 35, 70, 105, 145 }) do
        for _, sign in ipairs(signOrder) do
            local rad = math.rad(deg * sign)
            local cosA = math.cos(rad)
            local sinA = math.sin(rad)
            local rotDir = Vector3.new(
                dir.X * cosA - dir.Z * sinA,
                0,
                dir.X * sinA + dir.Z * cosA
            )
            local hitHigh = workspace:Raycast(originHigh, rotDir * probeDist, params)
            local hitLow = workspace:Raycast(originLow, rotDir * probeDist, params)
            if not hitHigh and not hitLow then
                local candidate = Vector3.new(
                    clonePos.X + rotDir.X * probeDist,
                    clonePos.Y,
                    clonePos.Z + rotDir.Z * probeDist
                )
                local distToGoal = Vector3.new(goalPos.X - candidate.X, 0, goalPos.Z - candidate.Z).Magnitude
                local score = distToGoal + (if sign ~= clonePathState.TurnSign and (os.clock() - clonePathState.LastTurnTime) < 0.8 then 3 else 0)
                if score < bestScore then
                    bestScore = score
                    bestPos = candidate
                    chosenSign = sign
                end
            end
        end
    end

    if bestPos then
        if chosenSign ~= clonePathState.TurnSign then
            clonePathState.TurnSign = chosenSign
            clonePathState.LastTurnTime = os.clock()
        end
        return bestPos
    end

    return goalPos
end

local function getPathfindTarget(clonePos, goalPos, cloneModel)
    requestClonePathUpdate(cloneModel, clonePos, goalPos)

    local waypoints = clonePathState.Waypoints
    local idx = clonePathState.Index
    while idx < #waypoints do
        local wpPos = waypoints[idx].Position
        local flatDist = Vector3.new(wpPos.X - clonePos.X, 0, wpPos.Z - clonePos.Z).Magnitude
        if flatDist <= 5.5 then
            idx += 1
        else
            break
        end
    end

    local lookAhead = idx
    local maxCheck = math.min(#waypoints, idx + 3)
    for k = idx + 1, maxCheck do
        if hasClearClonePath(clonePos, waypoints[k].Position, cloneModel) then
            lookAhead = k
        else
            break
        end
    end
    clonePathState.Index = lookAhead

    if lookAhead <= #waypoints then
        return projectCarrotTarget(clonePos, waypoints[lookAhead].Position, 22)
    end
    return projectCarrotTarget(clonePos, computeWallSlideTarget(clonePos, goalPos, cloneModel), 22)
end

local function findActive007n7Clone()
    local map = workspace:FindFirstChild("Map")
    local ingame = map and map:FindFirstChild("Ingame")
    if not ingame then
        return nil
    end

    for _, inst in ipairs(CollectionService:GetTagged("SimulateSurvivor")) do
        if inst:IsA("Model") and inst:IsDescendantOf(ingame) then
            local hum = inst:FindFirstChildOfClass("Humanoid")
            local root = inst:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and root then
                return inst
            end
        end
    end

    local byName = ingame:FindFirstChild("007n7")
    if byName and byName:IsA("Model") then
        local hum = byName:FindFirstChildOfClass("Humanoid")
        local root = byName:FindFirstChild("HumanoidRootPart")
        if hum and hum.Health > 0 and root then
            return byName
        end
    end

    return nil
end

local function get007n7InjectMode()
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local gameplay = modules and modules:FindFirstChild("Gameplay")
    local actorsScript = gameplay and gameplay:FindFirstChild("Actors")
    if actorsScript and actorsScript:IsA("ModuleScript") then
        local ok, actors = safeRequire(actorsScript)
        if ok and type(actors) == "table" and type(actors.CurrentActors) == "table" then
            local actor = actors.CurrentActors[LocalPlayer]
            local flavor = actor
                and actor.Behavior
                and actor.Behavior.Abilities
                and actor.Behavior.Abilities.Inject
                and actor.Behavior.Abilities.Inject.FlavorText
            if type(flavor) == "string" then
                return flavor
            end
        end
    end

    local assets = ReplicatedStorage:FindFirstChild("Assets")
    local survivorsAssets = assets and assets:FindFirstChild("Survivors")
    local n7 = survivorsAssets and survivorsAssets:FindFirstChild("007n7")
    local beh = n7 and n7:FindFirstChild("Behavior")
    if beh and beh:IsA("ModuleScript") then
        local ok, data = safeRequire(beh)
        if ok
            and type(data) == "table"
            and type(data.Abilities) == "table"
            and type(data.Abilities.Inject) == "table"
            and type(data.Abilities.Inject.FlavorText) == "string" then
            return data.Abilities.Inject.FlavorText
        end
    end
    return nil
end

local function ramThrough(fromPos, throughPos, overshoot, fallbackDir)
    local flatDelta = Vector3.new(throughPos.X - fromPos.X, 0, throughPos.Z - fromPos.Z)
    if flatDelta.Magnitude > 0.1 then
        return throughPos + flatDelta.Unit * overshoot
    end
    return throughPos + fallbackDir * overshoot
end

local followTraceState = {
    Trail = {},
    PrevVel = Vector3.zero,
    PrevTime = 0,
    Accel = Vector3.zero,
}

local function resetFollowTrace()
    table.clear(followTraceState.Trail)
    followTraceState.PrevVel = Vector3.zero
    followTraceState.PrevTime = 0
    followTraceState.Accel = Vector3.zero
end

local function updateFollowTrace()
    if not Settings.CloneSandbag or Settings.CloneSandbagMode ~= "Follow Me" then
        if #followTraceState.Trail > 0 then
            resetFollowTrace()
        end
        return
    end

    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or character.Name ~= "007n7" or character.Parent ~= SurvivorsFolder or not root then
        if #followTraceState.Trail > 0 then
            resetFollowTrace()
        end
        return
    end

    local now = os.clock()
    local vel = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z)
    if followTraceState.PrevTime > 0 then
        local dt = now - followTraceState.PrevTime
        if dt >= 0.015 and dt <= 0.25 then
            local rawAccel = (vel - followTraceState.PrevVel) / dt
            if rawAccel.Magnitude > 55 then
                rawAccel = rawAccel.Unit * 55
            end
            followTraceState.Accel = followTraceState.Accel:Lerp(rawAccel, 0.35)
        elseif dt > 0.25 then
            followTraceState.Accel = Vector3.zero
        end
    end
    followTraceState.PrevVel = vel
    followTraceState.PrevTime = now

    local pos = root.Position
    local trail = followTraceState.Trail
    local last = trail[#trail]
    if not last or (Vector3.new(pos.X - last.Pos.X, 0, pos.Z - last.Pos.Z).Magnitude >= 2.0) then
        table.insert(trail, { Pos = pos, Time = now })
        if #trail > 28 then
            table.remove(trail, 1)
        end
    end

    while #trail > 0 and (now - trail[1].Time) > 6.0 do
        table.remove(trail, 1)
    end
end

ToolkitState.connect(RunService.Heartbeat, updateFollowTrace)

local function computeFollowMePosition(cloneModel, clonePos)
    local character = LocalPlayer.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
    local myHum = character and character:FindFirstChildOfClass("Humanoid")
    if not myRoot then
        resetClonePathState(cloneModel)
        return nil, nil
    end

    if clonePathState.Clone ~= cloneModel then
        resetClonePathState(cloneModel)
    end

    local myPos = myRoot.Position
    if not hasClearClonePath(clonePos, myPos, cloneModel) then
        clonePathState.Mode = "Pathfinding"
        -- Prefer tracing the newest visible breadcrumb on your trail so corners match your path
        local trail = followTraceState.Trail
        for i = #trail, 1, -1 do
            local crumb = trail[i].Pos
            local distToCrumb = Vector3.new(crumb.X - clonePos.X, 0, crumb.Z - clonePos.Z).Magnitude
            if distToCrumb > 2.5 and hasClearClonePath(clonePos, crumb, cloneModel) then
                return clampToWall(clonePos, projectCarrotTarget(clonePos, crumb, 14), cloneModel, 2.5), "You"
            end
        end
        return getPathfindTarget(clonePos, myPos, cloneModel), "You"
    end

    clonePathState.Mode = "Direct"
    if #clonePathState.Waypoints > 0 then
        clonePathState.Waypoints = {}
        clonePathState.Index = 1
        clonePathState.LastGoal = nil
    end

    local rawVel = Vector3.new(myRoot.AssemblyLinearVelocity.X, 0, myRoot.AssemblyLinearVelocity.Z)
    local moveDir = if myHum then Vector3.new(myHum.MoveDirection.X, 0, myHum.MoveDirection.Z) else Vector3.zero
    local blendVel
    if moveDir.Magnitude > 0.1 then
        local speed = math.max(rawVel.Magnitude, myHum and myHum.WalkSpeed or 16)
        local intentVel = moveDir.Unit * speed
        blendVel = rawVel * 0.45 + intentVel * 0.55
    else
        blendVel = rawVel
    end

    if blendVel.Magnitude <= 1.2 then
        return Vector3.new(myPos.X, myPos.Y, myPos.Z), "You"
    end

    local lead = tonumber(Settings.CloneSandbagLead) or 2
    local horizon = 0.25 + math.clamp(lead, 0, 8) * 0.04
    local predictedPos = myPos
        + blendVel * horizon
        + followTraceState.Accel * (0.5 * horizon * horizon)
    predictedPos = clampToWall(myPos, predictedPos, cloneModel, 0.5)

    local toPred = Vector3.new(predictedPos.X - clonePos.X, 0, predictedPos.Z - clonePos.Z)
    local distFromPlayer = Vector3.new(myPos.X - clonePos.X, 0, myPos.Z - clonePos.Z).Magnitude
    local finalTarget = predictedPos
    if distFromPlayer > 3.5 and blendVel.Magnitude > 4 and toPred:Dot(blendVel) > 0 then
        finalTarget = projectCarrotTarget(clonePos, predictedPos, 18)
        finalTarget = clampToWall(myPos, finalTarget, cloneModel, 1.5)
    end

    return Vector3.new(finalTarget.X, myPos.Y, finalTarget.Z), "You"
end

local function computeCloneSandbagPosition(cloneModel)
    local cloneRoot = cloneModel and cloneModel:FindFirstChild("HumanoidRootPart")
    local refPos = cloneRoot and cloneRoot.Position
    if not refPos then
        local char = LocalPlayer.Character
        local charRoot = char and char:FindFirstChild("HumanoidRootPart")
        refPos = charRoot and charRoot.Position or Vector3.zero
    end
    local clonePos = refPos

    local mode = Settings.CloneSandbagMode or "Direct Ram"
    if mode == "Follow Me" then
        return computeFollowMePosition(cloneModel, clonePos)
    end

    local nearestKiller = nil
    local nearestRoot = nil
    local nearestDist = math.huge
    for _, killer in ipairs(KillersFolder:GetChildren()) do
        local kRoot = killer:FindFirstChild("HumanoidRootPart")
        if kRoot then
            local d = (kRoot.Position - refPos).Magnitude
            if d < nearestDist then
                nearestDist = d
                nearestKiller = killer
                nearestRoot = kRoot
            end
        end
    end

    if not nearestRoot then
        resetClonePathState(cloneModel)
        return nil, nil
    end

    if clonePathState.Clone ~= cloneModel then
        resetClonePathState(cloneModel)
    end

    local basePos = nearestRoot.Position
    if not hasClearClonePath(clonePos, basePos, cloneModel) then
        clonePathState.Mode = "Pathfinding"
        return getPathfindTarget(clonePos, basePos, cloneModel), nearestKiller.Name
    end

    clonePathState.Mode = "Direct"
    if #clonePathState.Waypoints > 0 then
        clonePathState.Waypoints = {}
        clonePathState.Index = 1
        clonePathState.LastGoal = nil
    end

    local vel = nearestRoot.AssemblyLinearVelocity
    local flatVel = Vector3.new(vel.X, 0, vel.Z)
    local look = nearestRoot.CFrame.LookVector
    local flatLook = Vector3.new(look.X, 0, look.Z)
    local faceDir = if flatLook.Magnitude > 0.05
        then flatLook.Unit
        elseif flatVel.Magnitude > 1.5 then flatVel.Unit
        else Vector3.new(0, 0, -1)
    local moveDir = if flatVel.Magnitude > 1.5
        then flatVel.Unit
        else faceDir

    local lead = tonumber(Settings.CloneSandbagLead) or 2
    local targetPos

    local function computeInFront()
        -- Use the killer's true facing direction (never let collision-bounce velocity
        -- flip frontDir behind the killer's back).
        local frontDir = faceDir
        if flatVel.Magnitude > 1.5 and flatVel.Unit:Dot(faceDir) > 0.45 then
            frontDir = (faceDir * 0.6 + flatVel.Unit * 0.4).Unit
        end
        local forwardSpeed = math.max(0, flatVel:Dot(frontDir))
        local forwardVel = frontDir * forwardSpeed

        local rightDir = frontDir:Cross(Vector3.yAxis)
        if rightDir.Magnitude > 0.05 then
            rightDir = rightDir.Unit
        else
            rightDir = Vector3.new(1, 0, 0)
        end

        local rel = Vector3.new(clonePos.X - basePos.X, 0, clonePos.Z - basePos.Z)
        local fwd = rel:Dot(frontDir)
        local lat = rel:Dot(rightDir)
        local overtakeFwd = math.max(4.5, lead + 2.5)

        if fwd < 1.2 then
            clonePathState.InFrontCutIn = false
        elseif fwd >= overtakeFwd or (fwd >= 2.2 and math.abs(lat) <= 1.5) then
            clonePathState.InFrontCutIn = true
        end

        if not clonePathState.InFrontCutIn then
            if math.abs(lat) > 1.5 then
                clonePathState.InFrontSide = if lat >= 0 then 1 else -1
            end

            local side = clonePathState.InFrontSide
            local rayParams = createCloneRayParams(cloneModel)
            local rayOrigin = Vector3.new(basePos.X, basePos.Y + 0.5, basePos.Z)
            local preferredHit = workspace:Raycast(rayOrigin, rightDir * (side * 6.2), rayParams)
            if preferredHit then
                local altHit = workspace:Raycast(rayOrigin, rightDir * (-side * 6.2), rayParams)
                if not altHit or altHit.Distance > preferredHit.Distance then
                    side = -side
                    clonePathState.InFrontSide = side
                end
            end

            -- Step out sideways around the killer's hip before sprinting forward
            -- so a Clone behind them never pushes their back.
            if math.abs(lat) < 3.0 then
                local stepOutTarget = basePos
                    + frontDir * math.max(fwd + 2.0, 0.5)
                    + rightDir * (side * 6.5)
                return projectCarrotTarget(clonePos, stepOutTarget, 14)
            end

            local flankTarget = basePos
                + forwardVel * 0.3
                + frontDir * (overtakeFwd + 4.0)
                + rightDir * (side * 5.2)

            return projectCarrotTarget(clonePos, flankTarget, 16)
        end

        -- Already ahead of the killer: sweep cleanly across center first,
        -- then drive straight into their face hitbox to push head-on.
        if math.abs(lat) > 1.3 then
            local latSign = if lat >= 0 then 1 else -1
            local cutInDist = math.max(2.8, lead + 0.8)
            return basePos + forwardVel * 0.25 + frontDir * cutInDist - rightDir * (latSign * 0.8)
        end

        local pushOffset = math.max(0, lead - 2)
        return basePos + forwardVel * 0.15 + frontDir * pushOffset
    end

    if mode == "Direct Ram" then
        local aimPos = basePos + flatVel * 0.15
        targetPos = ramThrough(clonePos, aimPos, 16, -moveDir)
    elseif mode == "Between Us" then
        local bestSurvRoot = nil
        local bestSurvDist = math.huge
        for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
            local sRoot = surv:FindFirstChild("HumanoidRootPart")
            local sHum = surv:FindFirstChildOfClass("Humanoid")
            if sRoot and sHum and sHum.Health > 0 then
                local dist = (sRoot.Position - basePos).Magnitude
                if dist < bestSurvDist then
                    bestSurvDist = dist
                    bestSurvRoot = sRoot
                end
            end
        end

        if bestSurvRoot then
            local toSurv = bestSurvRoot.Position - basePos
            local flatToSurv = Vector3.new(toSurv.X, 0, toSurv.Z)
            if flatToSurv.Magnitude > 0.2 then
                local survDir = flatToSurv.Unit
                local blockPoint = basePos + survDir * math.min(flatToSurv.Magnitude * 0.45, math.max(1.5, lead))
                local flatToBlock = Vector3.new(blockPoint.X - clonePos.X, 0, blockPoint.Z - clonePos.Z)
                if flatToBlock.Magnitude <= 3.0 then
                    targetPos = ramThrough(clonePos, basePos, 6, -survDir)
                else
                    targetPos = ramThrough(clonePos, blockPoint, 2, survDir)
                end
            else
                targetPos = ramThrough(clonePos, basePos, 6, -moveDir)
            end
        else
            targetPos = computeInFront()
        end
    elseif mode == "Strafe Block" then
        local right = nearestRoot.CFrame.RightVector
        local flatRight = Vector3.new(right.X, 0, right.Z)
        local side = if flatRight.Magnitude > 0.05
            then flatRight.Unit * (math.sin(os.clock() * 7) * 2.5)
            else Vector3.zero
        local aimPoint = basePos + flatVel * 0.2 + moveDir * math.max(1, lead) + side
        targetPos = ramThrough(clonePos, aimPoint, 4, moveDir)
    else
        -- "In Front"
        targetPos = computeInFront()
    end

    local clampMinDist = if mode == "In Front" then 1.8 else 6
    targetPos = clampToWall(basePos, targetPos, cloneModel, clampMinDist)
    return Vector3.new(targetPos.X, basePos.Y, targetPos.Z), nearestKiller.Name
end

local MousePosModuleScript = ReplicatedStorage:WaitForChild("Systems")
    :WaitForChild("Player")
    :WaitForChild("Miscellaneous")
    :WaitForChild("GetPlayerMousePosition")
local MousePosModule = (require :: any)(MousePosModuleScript)
local originalGetMousePos = MousePosModule.GetMousePos

ToolkitState.override(MousePosModule, "GetMousePos", function(self, ...)
    if Settings.CloneSandbag then
        local character = LocalPlayer.Character
        if character
            and character.Name == "007n7"
            and character.Parent == SurvivorsFolder then
            local cloneModel = findActive007n7Clone()
            if cloneModel then
                local targetPos, killerName = computeCloneSandbagPosition(cloneModel)
                if targetPos then
                    cloneSandbagPolls += 1
                    lastCloneSandbagPoll = os.clock()
                    lastCloneTargetKiller = killerName
                    return targetPos
                end
            end
        end
    end

    return originalGetMousePos(self, ...)
end)

local function normalizeAssetId(value)
    if type(value) ~= "string" then
        return nil
    end
    return string.match(value, "%d+")
end

local function getAbilityButton(abilityName)
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    local mainUI = playerGui and playerGui:FindFirstChild("MainUI")
    local container = mainUI and mainUI:FindFirstChild("AbilityContainer")
    return container and container:FindFirstChild(abilityName) or nil
end

local function isAbilityOffCooldown(button)
    if not button then
        return true
    end
    local cdLabel = button:FindFirstChild("CooldownTime")
    if cdLabel and cdLabel:IsA("TextLabel") and cdLabel.Text ~= "" then
        return false
    end
    return true
end

local function hasLineOfSight(fromPos, toPos)
    local delta = toPos - fromPos
    if delta.Magnitude <= 0.1 then
        return true
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local filter = { KillersFolder, SurvivorsFolder }
    local ragdolls = workspace:FindFirstChild("Ragdolls")
    if ragdolls then
        table.insert(filter, ragdolls)
    end
    if workspace.CurrentCamera then
        table.insert(filter, workspace.CurrentCamera)
    end
    if LocalPlayer.Character then
        table.insert(filter, LocalPlayer.Character)
    end
    params.FilterDescendantsInstances = filter
    params.RespectCanCollide = true
    params.CollisionGroup = "Killers"
    params.IgnoreWater = true

    -- Check both torso (+0.5) and waist (-0.5) heights in BOTH directions so thin
    -- 0.2-stud map walls block even when a character is pressed flush against a wall,
    -- while CollisionGroup="Killers" ignores invisible KillerOnly pass-through barriers.
    for _, yOffset in ipairs({ 0.5, -0.5 }) do
        local pA = Vector3.new(fromPos.X, fromPos.Y + yOffset, fromPos.Z)
        local pB = Vector3.new(toPos.X, toPos.Y + yOffset, toPos.Z)
        if workspace:Raycast(pA, pB - pA, params) ~= nil then
            return false
        end
        if workspace:Raycast(pB, pA - pB, params) ~= nil then
            return false
        end
    end

    return true
end

-- Killer Auto Parry: detects survivor stun animations AND sounds (Shedletsky,
-- Guest1337 Parry, TwoTime, Chance, JaneDoe with Resonance across all skins)
-- and casts RagingPace on Slasher variants or 404Error on JohnDoe variants.
local StatusesModuleScript = ReplicatedStorage:FindFirstChild("Modules")
    and ReplicatedStorage.Modules:FindFirstChild("Gameplay")
    and ReplicatedStorage.Modules.Gameplay:FindFirstChild("Statuses")
local StatusesModule = nil
if StatusesModuleScript and StatusesModuleScript:IsA("ModuleScript") then
    local ok, mod = safeRequire(StatusesModuleScript)
    if ok and type(mod) == "table" then
        StatusesModule = mod
    end
end

local KILLER_PARRY_ABILITY = {
    Slasher = "RagingPace",
    SlasherMasked = "RagingPace",
    SlasherSwift = "RagingPace",
    ["!Slasher_FRIDAY"] = "RagingPace",
    Jason = "RagingPace",
    JohnDoe = "404Error",
    ["!JohnDoe_MARCH"] = "404Error",
}

local KILLER_PARRY_IGNORE_FAMILY = {
    Shedletsky = "Shedletsky",
    Guest = "Guest1337",
    ["Jane Doe"] = "JaneDoe",
    ["Two Time"] = "TwoTime",
    Chance = "Chance",
}

local SURVIVOR_STUN_RULES = {
    Shedletsky = {
        Family = "Shedletsky",
        Anims = { Slash = true },
        Sounds = { Unsheath = true, Slash = true },
        MaxAnimTime = 0.55,
        Ranged = false,
        RequiresResonance = false,
        RequiresParryWindow = false,
    },
    ShedletskyMasked = {
        Family = "Shedletsky",
        Anims = { Slash = true },
        Sounds = { Unsheath = true, Slash = true },
        MaxAnimTime = 0.55,
        Ranged = false,
        RequiresResonance = false,
        RequiresParryWindow = false,
    },
    Guest1337 = {
        Family = "Guest1337",
        Anims = { Punch = true, ParryPunch = true },
        Sounds = { Parry = true },
        MaxAnimTime = 0.45,
        Ranged = false,
        RequiresResonance = false,
        RequiresParryWindow = true,
    },
    TwoTime = {
        Family = "TwoTime",
        Anims = { Stab = true, LungeStart = true, LungeLoop = true },
        Sounds = { Stab = true, CrouchStab = true },
        MaxAnimTime = 0.5,
        Ranged = false,
        RequiresResonance = false,
        RequiresParryWindow = false,
    },
    Chance = {
        Family = "Chance",
        Anims = { AimGun = true, GunFire = true },
        Sounds = { GunWindUpSFX = true, GunFireSuccessSFX = true },
        MaxAnimTime = 0.85,
        Ranged = true,
        RequiresResonance = false,
        RequiresParryWindow = false,
    },
    JaneDoe = {
        Family = "JaneDoe",
        Anims = { Axe = true },
        Sounds = { Draw = true, Swing = true },
        MaxAnimTime = 0.8,
        Ranged = false,
        RequiresResonance = true,
        RequiresParryWindow = false,
    },
    JaneDoeMasked = {
        Family = "JaneDoe",
        Anims = { Axe = true },
        Sounds = { Draw = true, Swing = true },
        MaxAnimTime = 0.8,
        Ranged = false,
        RequiresResonance = true,
        RequiresParryWindow = false,
    },
}

local loadedSurvivorStunSignatures = {}
local survivorStunAnimIds = {}
local survivorStunSoundIds = {}
local guestBlockSuccessSoundIds = {}

local killerParryState = {
    LastParryTime = 0,
    LastNotification = 0,
    ParriesFired = 0,
    LastSourceLabel = nil,
    TriggeredSignals = {},
    LastPrune = 0,
    GuestBlockSuccessAt = {},
}

local function resetKillerParryState()
    table.clear(killerParryState.TriggeredSignals)
    table.clear(killerParryState.GuestBlockSuccessAt)
end

local function collectStunAssetIds(value, outMap, entry)
    if type(value) == "string" then
        local norm = normalizeAssetId(value)
        if norm then
            outMap[norm] = entry
        end
    elseif type(value) == "table" then
        for _, v in pairs(value) do
            if type(v) == "string" or type(v) == "table" then
                collectStunAssetIds(v, outMap, entry)
            end
        end
    end
end

local function scanSurvivorConfigForStuns(configScript, rule)
    if not configScript or not configScript:IsA("ModuleScript") then
        return
    end

    local ok, cfg = safeRequire(configScript)
    if not ok or type(cfg) ~= "table" then
        return
    end

    local entry = {
        Family = rule.Family,
        Ranged = rule.Ranged,
        MaxAnimTime = rule.MaxAnimTime,
        RequiresResonance = rule.RequiresResonance,
        RequiresParryWindow = rule.RequiresParryWindow,
    }

    if type(cfg.Animations) == "table" then
        for key, value in pairs(cfg.Animations) do
            if type(key) == "string" and rule.Anims[key] then
                collectStunAssetIds(value, survivorStunAnimIds, entry)
            end
        end
    end

    if type(cfg.Sounds) == "table" then
        for key, value in pairs(cfg.Sounds) do
            if type(key) == "string" and rule.Sounds[key] then
                collectStunAssetIds(value, survivorStunSoundIds, entry)
            end
        end
        if rule.Family == "Guest1337" and cfg.Sounds.BlockSuccess ~= nil then
            collectStunAssetIds(cfg.Sounds.BlockSuccess, guestBlockSuccessSoundIds, true)
        end
    end
end

local function loadSurvivorStunSignatures(survivorName)
    if type(survivorName) ~= "string" or loadedSurvivorStunSignatures[survivorName] then
        return
    end
    loadedSurvivorStunSignatures[survivorName] = true

    local rule = SURVIVOR_STUN_RULES[survivorName]
    if not rule then
        return
    end

    local assets = ReplicatedStorage:FindFirstChild("Assets")
    if not assets then
        return
    end

    local survAssets = assets:FindFirstChild("Survivors")
    local baseFolder = survAssets and survAssets:FindFirstChild(survivorName)
    if baseFolder then
        scanSurvivorConfigForStuns(baseFolder:FindFirstChild("Config"), rule)
    end

    local skins = assets:FindFirstChild("Skins")
    local survSkins = skins and skins:FindFirstChild("Survivors")
    local skinFolder = survSkins and survSkins:FindFirstChild(survivorName)
    if skinFolder then
        for _, skin in ipairs(skinFolder:GetChildren()) do
            scanSurvivorConfigForStuns(skin:FindFirstChild("Config"), rule)
        end
    end
end

local function isSurvivorFamilyIgnored(family)
    local ignoreList = Settings.KillerAutoParryIgnore
    if type(ignoreList) ~= "table" then
        return false
    end
    for _, item in ipairs(ignoreList) do
        local label = if type(item) == "table" then item.Title else item
        if KILLER_PARRY_IGNORE_FAMILY[label] == family then
            return true
        end
    end
    return false
end

local function isTruthyStackableAttr(val)
    return val == true or (type(val) == "number" and val > 0)
end

local function hasKillerResonance()
    local character = LocalPlayer.Character
    if character and isTruthyStackableAttr(character:GetAttribute("Resonance")) then
        return true
    end
    if type(StatusesModule) == "table" then
        local current = StatusesModule.CurrentStatuses
        if type(current) == "table" then
            if type(current[LocalPlayer]) == "table" and current[LocalPlayer].Resonance ~= nil then
                return true
            end
            if character and type(current[character]) == "table" and current[character].Resonance ~= nil then
                return true
            end
        end
        local ok, hasStatus = pcall(function()
            if StatusesModule:PlayerHasStatus(LocalPlayer, "Resonance") ~= nil then
                return true
            end
            if character ~= nil and StatusesModule:PlayerHasStatus(character, "Resonance") ~= nil then
                return true
            end
            return false
        end)
        if ok and hasStatus then
            return true
        end
    end

    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    local tempUI = playerGui and playerGui:FindFirstChild("TemporaryUI")
    local statusEffects = tempUI and tempUI:FindFirstChild("StatusEffects")
    return statusEffects ~= nil and statusEffects:FindFirstChild("Resonance") ~= nil
end

local function isKillerStunImmune(character)
    if not character then
        return false
    end
    if isTruthyStackableAttr(character:GetAttribute("StunnedDisabled"))
        or isTruthyStackableAttr(character:GetAttribute("Invincible"))
        or isTruthyStackableAttr(character:GetAttribute("Stunned")) then
        return true
    end
    if type(StatusesModule) == "table" then
        local current = StatusesModule.CurrentStatuses
        if type(current) == "table" and type(current[LocalPlayer]) == "table" and current[LocalPlayer].Stunned ~= nil then
            return true
        end
    end
    local map = workspace:FindFirstChild("Map")
    local ingame = map and map:FindFirstChild("Ingame")
    if ingame and ingame:FindFirstChild(character.Name .. "StunProtectionVFX") ~= nil then
        return true
    end
    return false
end

local function isGuestInParryWindow(guestModel)
    if guestModel then
        local ts = killerParryState.GuestBlockSuccessAt[guestModel]
        return ts ~= nil and (os.clock() - ts) <= 1.45
    end

    local now = os.clock()
    for _, ts in pairs(killerParryState.GuestBlockSuccessAt) do
        if (now - ts) <= 1.45 then
            return true
        end
    end
    return false
end

local function isConditionSatisfiedForFamily(family, survivorModel)
    if isSurvivorFamilyIgnored(family) then
        return false
    end
    if family == "JaneDoe" and not hasKillerResonance() then
        return false
    end
    if family == "Guest1337" and not isGuestInParryWindow(survivorModel) then
        return false
    end
    return true
end

local function getKillerParryAbility()
    if not isKiller() then
        return nil
    end
    local character = LocalPlayer.Character
    return character and KILLER_PARRY_ABILITY[character.Name] or nil
end

local function isKillerParryReady(character, abilityName)
    if (os.clock() - killerParryState.LastParryTime) < 1.2 then
        return false
    end
    if isKillerStunImmune(character) or character:GetAttribute("Ragdolling") == true then
        return false
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        return false
    end
    if abilityName == "RagingPace" then
        local speedMultipliers = character:FindFirstChild("SpeedMultipliers")
        if speedMultipliers and speedMultipliers:FindFirstChild("ENRAGED") then
            return false
        end
    end
    return isAbilityOffCooldown(getAbilityButton(abilityName))
end

local function isSurvivorStunThreat(survivorRoot, myRoot, dist, isRanged)
    if not isRanged then
        return true
    end
    if dist <= 16 then
        return true
    end
    local flatToMe = Vector3.new(myRoot.Position.X - survivorRoot.Position.X, 0, myRoot.Position.Z - survivorRoot.Position.Z)
    local sLook = Vector3.new(survivorRoot.CFrame.LookVector.X, 0, survivorRoot.CFrame.LookVector.Z)
    if flatToMe.Magnitude < 0.05 or sLook.Magnitude < 0.05 then
        return true
    end
    return sLook.Unit:Dot(flatToMe.Unit) > 0.15
end

local function tryFireKillerParry(character, abilityName, triggerSignal, sourceLabel)
    local now = os.clock()
    local prev = killerParryState.TriggeredSignals[triggerSignal]
    if prev and (now - prev) < 1.2 then
        return false
    end
    if not isKillerParryReady(character, abilityName) then
        return false
    end

    killerParryState.TriggeredSignals[triggerSignal] = now
    killerParryState.LastParryTime = now
    killerParryState.ParriesFired += 1
    killerParryState.LastSourceLabel = sourceLabel

    task.spawn(pcall, originalFireServerConnection, Network, "UseActorAbility", "REMOTE_EVENT", abilityName)

    if (now - killerParryState.LastNotification) >= 1.5 then
        killerParryState.LastNotification = now
        runElevated(function()
            WindUI:Notify({
                Title = "Killer Auto Parry",
                Content = "Used " .. abilityName .. " vs " .. sourceLabel,
                Duration = 1.8,
                Icon = "shield-alert",
            })
        end)
    end

    return true
end

local function findParentSurvivorModel(inst)
    local p = inst.Parent
    while p and p ~= SurvivorsFolder do
        if p.Parent == SurvivorsFolder then
            return p
        end
        p = p.Parent
    end
    return nil
end

local function checkKillerParrySound(sound)
    if not Settings.KillerAutoParry or genv.__ForsakenToolkitGeneration ~= executionGeneration then
        return
    end
    if not sound or not sound:IsA("Sound") or not sound.IsPlaying then
        return
    end
    if sound.TimePosition > 0.35 then
        return
    end

    local sourceSurvivor = findParentSurvivorModel(sound)
    if sourceSurvivor then
        loadSurvivorStunSignatures(sourceSurvivor.Name)
    end

    local soundId = normalizeAssetId(sound.SoundId)
    if (soundId and guestBlockSuccessSoundIds[soundId])
        or (sourceSurvivor ~= nil and sourceSurvivor.Name == "Guest1337" and sound.Name == "BlockSuccess") then
        if sourceSurvivor then
            killerParryState.GuestBlockSuccessAt[sourceSurvivor] = os.clock()
        end
        return
    end

    local abilityName = getKillerParryAbility()
    if not abilityName then
        return
    end
    local character = LocalPlayer.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not myRoot or not isKillerParryReady(character, abilityName) then
        return
    end

    local info = soundId and survivorStunSoundIds[soundId] or nil
    if sourceSurvivor and not info then
        local rule = SURVIVOR_STUN_RULES[sourceSurvivor.Name]
        if rule and rule.Sounds[sound.Name] then
            info = { Family = rule.Family, Ranged = rule.Ranged }
        end
    end

    if not info or not isConditionSatisfiedForFamily(info.Family, sourceSurvivor) then
        return
    end

    local baseRange = math.clamp(tonumber(Settings.KillerAutoParryRange) or 18, 8, 35)
    local maxRange = if info.Ranged then math.max(baseRange, 75) else baseRange
    local maxVert = if info.Ranged then 25 else 10

    local sourcePos = nil
    local resolvedSurvivor = sourceSurvivor
    if sourceSurvivor then
        local sRoot = sourceSurvivor:FindFirstChild("HumanoidRootPart")
        if not sRoot or not sRoot:IsA("BasePart") then
            return
        end
        local dist = (sRoot.Position - myRoot.Position).Magnitude
        if dist > maxRange or math.abs(sRoot.Position.Y - myRoot.Position.Y) > maxVert then
            return
        end
        if not isSurvivorStunThreat(sRoot, myRoot, dist, info.Ranged) then
            return
        end
        sourcePos = sRoot.Position
    else
        -- Always resolve back to an actual survivor's HumanoidRootPart so a positional
        -- sound part clipping near a 0.2-stud wall can never bypass wall line-of-sight.
        local soundPos = if sound.Parent and sound.Parent:IsA("BasePart") then sound.Parent.Position else nil
        local bestScore = math.huge
        for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
            loadSurvivorStunSignatures(surv.Name)
            local rule = SURVIVOR_STUN_RULES[surv.Name]
            if rule and rule.Family == info.Family and isConditionSatisfiedForFamily(info.Family, surv) then
                local sRoot = surv:FindFirstChild("HumanoidRootPart")
                if sRoot and sRoot:IsA("BasePart") then
                    local distToKiller = (sRoot.Position - myRoot.Position).Magnitude
                    local distToSound = if soundPos then (sRoot.Position - soundPos).Magnitude else 0
                    if distToKiller <= maxRange
                        and math.abs(sRoot.Position.Y - myRoot.Position.Y) <= maxVert
                        and (not soundPos or distToSound <= 14)
                        and isSurvivorStunThreat(sRoot, myRoot, distToKiller, info.Ranged)
                        and hasLineOfSight(sRoot.Position, myRoot.Position) then
                        local score = if soundPos then distToSound else distToKiller
                        if score < bestScore then
                            bestScore = score
                            sourcePos = sRoot.Position
                            resolvedSurvivor = surv
                        end
                    end
                end
            end
        end
        if not sourcePos then
            return
        end
    end

    if not hasLineOfSight(sourcePos, myRoot.Position) then
        return
    end

    tryFireKillerParry(character, abilityName, sound, (resolvedSurvivor and resolvedSurvivor.Name or info.Family) .. " (sound)")
end

local function wireKillerParrySound(inst)
    if not inst or not inst:IsA("Sound") or inst:GetAttribute("__FT_StunSoundGen") == executionGeneration then
        return
    end
    inst:SetAttribute("__FT_StunSoundGen", executionGeneration)

    ToolkitState.connect(inst.Played, function()
        checkKillerParrySound(inst)
    end)
    ToolkitState.connect(inst:GetPropertyChangedSignal("IsPlaying"), function()
        if inst.IsPlaying then
            checkKillerParrySound(inst)
        end
    end)
    if inst.IsPlaying then
        checkKillerParrySound(inst)
    end
end

local function preloadActiveSurvivors()
    for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
        loadSurvivorStunSignatures(surv.Name)
    end
end

preloadActiveSurvivors()
ToolkitState.connect(SurvivorsFolder.ChildAdded, function(child)
    loadSurvivorStunSignatures(child.Name)
end)
ToolkitState.connect(SurvivorsFolder.ChildRemoved, function(child)
    killerParryState.GuestBlockSuccessAt[child] = nil
end)

for _, desc in ipairs(SurvivorsFolder:GetDescendants()) do
    if desc:IsA("Sound") then
        wireKillerParrySound(desc)
    end
end
ToolkitState.connect(SurvivorsFolder.DescendantAdded, wireKillerParrySound)

local workspaceSoundsFolder = workspace:FindFirstChild("Sounds")
if workspaceSoundsFolder then
    for _, desc in ipairs(workspaceSoundsFolder:GetDescendants()) do
        if desc:IsA("Sound") then
            wireKillerParrySound(desc)
        end
    end
    ToolkitState.connect(workspaceSoundsFolder.DescendantAdded, wireKillerParrySound)
end

ToolkitState.connect(RunService.Heartbeat, function()
    if genv.__ForsakenToolkitGeneration ~= executionGeneration then
        return
    end
    if not Settings.KillerAutoParry then
        return
    end

    local abilityName = getKillerParryAbility()
    if not abilityName then
        return
    end
    local character = LocalPlayer.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not myRoot or not isKillerParryReady(character, abilityName) then
        return
    end

    local now = os.clock()
    if (now - killerParryState.LastPrune) >= 2.0 then
        killerParryState.LastPrune = now
        for sig, ts in pairs(killerParryState.TriggeredSignals) do
            if (now - ts) > 1.5 then
                killerParryState.TriggeredSignals[sig] = nil
            end
        end
        for guest, ts in pairs(killerParryState.GuestBlockSuccessAt) do
            if (now - ts) > 2.0 or guest.Parent ~= SurvivorsFolder then
                killerParryState.GuestBlockSuccessAt[guest] = nil
            end
        end
    end

    local baseRange = math.clamp(tonumber(Settings.KillerAutoParryRange) or 18, 8, 35)
    for _, survivor in ipairs(SurvivorsFolder:GetChildren()) do
        loadSurvivorStunSignatures(survivor.Name)
        local rule = SURVIVOR_STUN_RULES[survivor.Name]
        local sRoot = survivor:FindFirstChild("HumanoidRootPart")
        if sRoot and sRoot:IsA("BasePart") and (not rule or not isSurvivorFamilyIgnored(rule.Family)) then
            local canParry = not rule or isConditionSatisfiedForFamily(rule.Family, survivor)
            if canParry then
                local isRanged = rule and rule.Ranged or false
                local maxRange = if isRanged then math.max(baseRange, 75) else baseRange
                local maxVert = if isRanged then 25 else 10
                local dist = (sRoot.Position - myRoot.Position).Magnitude

                if dist <= maxRange
                    and math.abs(sRoot.Position.Y - myRoot.Position.Y) <= maxVert
                    and isSurvivorStunThreat(sRoot, myRoot, dist, isRanged)
                    and hasLineOfSight(sRoot.Position, myRoot.Position) then
                    local fired = false
                    local humanoid = survivor:FindFirstChildOfClass("Humanoid")
                    local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
                    if animator then
                        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                            if track.IsPlaying then
                                local anim = track.Animation
                                local animId = anim and normalizeAssetId(anim.AnimationId) or nil
                                local entry = animId and survivorStunAnimIds[animId] or nil
                                local entryFamily = (entry and entry.Family) or (rule and rule.Family)
                                if entryFamily and isConditionSatisfiedForFamily(entryFamily, survivor) then
                                    local trackName = (anim and anim.Name ~= "" and anim.Name) or track.Name
                                    local maxAnimTime = (entry and entry.MaxAnimTime) or (rule and rule.MaxAnimTime) or 0.55

                                    if track.TimePosition <= maxAnimTime then
                                        local matchesAnim = entry ~= nil
                                            or (rule ~= nil and type(trackName) == "string" and rule.Anims[trackName] == true)
                                        if matchesAnim and tryFireKillerParry(character, abilityName, track, survivor.Name .. " (anim)") then
                                            fired = true
                                            break
                                        end
                                    end
                                end
                            end
                        end
                    end

                    if fired then
                        break
                    end

                    for _, desc in ipairs(survivor:GetDescendants()) do
                        if desc:IsA("Sound") and desc.IsPlaying and desc.TimePosition <= 0.35 then
                            local soundId = normalizeAssetId(desc.SoundId)
                            if (soundId and guestBlockSuccessSoundIds[soundId])
                                or (survivor.Name == "Guest1337" and desc.Name == "BlockSuccess") then
                                killerParryState.GuestBlockSuccessAt[survivor] = now
                            else
                                local sInfo = soundId and survivorStunSoundIds[soundId] or nil
                                local sFamily = (sInfo and sInfo.Family) or (rule and rule.Family)
                                local matchesSound = sInfo ~= nil
                                    or (rule ~= nil and rule.Sounds[desc.Name] == true)
                                if matchesSound
                                    and sFamily
                                    and isConditionSatisfiedForFamily(sFamily, survivor)
                                    and tryFireKillerParry(character, abilityName, desc, survivor.Name .. " (sound)") then
                                    fired = true
                                    break
                                end
                            end
                        end
                    end

                    if fired then
                        break
                    end
                end
            end
        end
    end
end)

local function setDescription(element, key, text)
    if element[key] ~= text then
        local ok = runElevated(function()
            element:SetDesc(text)
        end)
        if ok then
            element[key] = text
        end
    end
end

local function updateGUIKeybind()
    local selectedKey = GUIKeybindElement.Value
    if type(selectedKey) ~= "string" or selectedKey == currentGUIKeybind then
        return
    end

    local ok, keyCode = pcall(function()
        return Enum.KeyCode[selectedKey]
    end)
    if not ok or typeof(keyCode) ~= "EnumItem" then
        return
    end

    currentGUIKeybind = selectedKey
    Settings.GUIKeybind = selectedKey
    saveSettingsToDisk(false)
    runElevated(function()
        Window:SetToggleKey(keyCode)
        InstructionsParagraph:SetDesc(formatConfigGuideText(selectedKey))
    end)
end

ToolkitState.connect(LocalPlayer.CharacterAdded, function()
    resetFollowTrace()
    resetKillerParryState()
    restoreLegacyAppearance()
end)

task.spawn(function()
    while ToolkitState.alive() and genv.__ForsakenToolkitGeneration == executionGeneration do
        updateLegacyAppearance()
        updateGUIKeybind()

        local antiText
        if not Settings.AntiBlock then
            antiText = "Disabled. Your M1 abilities are sent normally."
        elseif isKiller() then
            getM1Name(true)
            antiText = string.format(
                "Active as %s. Blocks M1s toward a blocking Guest within %d studs. Cancelled: %d.",
                LocalPlayer.Character.Name,
                Settings.AntiBlockRange,
                blockedAttacks
            )
        else
            antiText = "Waiting for a killer round."
        end
        setDescription(AntiBlockToggle, "__description", antiText)

        local killerParryText
        if not Settings.KillerAutoParry then
            killerParryText = "Disabled. Survivor stuns will hit normally."
        elseif isKiller() then
            local parryAbility = getKillerParryAbility()
            if parryAbility then
                local immuneNote = if isKillerStunImmune(LocalPlayer.Character) then ", stun immune" else ""
                local resNote = if hasKillerResonance() then ", Resonance" else ""
                killerParryText = string.format(
                    "Active as %s -> %s (range %d%s%s). Parried: %d.",
                    LocalPlayer.Character.Name,
                    parryAbility,
                    Settings.KillerAutoParryRange,
                    immuneNote,
                    resNote,
                    killerParryState.ParriesFired
                )
            else
                killerParryText = string.format(
                    "Active as %s, which has no RagingPace / 404Error stun-parry ability.",
                    LocalPlayer.Character.Name
                )
            end
        else
            killerParryText = string.format(
                "Waiting for Slasher or JohnDoe killer round (anim + sound detection). Parried: %d.",
                killerParryState.ParriesFired
            )
        end
        setDescription(KillerAutoParryToggle, "__description", killerParryText)

        local legacyText
        if not Settings.LegacyTwoTime then
            legacyText = "Disabled. Your normal equipped skin is visible."
        elseif LocalPlayer.Character
            and LocalPlayer.Character.Name == "TwoTime"
            and LocalPlayer.Character.Parent == SurvivorsFolder then
            local life = LocalPlayer.Character:GetAttribute("IsSecondLife") == true and 2 or 1
            legacyText = "Active locally as plain Legacy Two Time (Life " .. life .. ", no milestone accessories). Original animations retained."
        else
            legacyText = "Waiting for you to become Two Time."
        end
        setDescription(LegacyToggle, "__description", legacyText)

        local cloneSandbagText
        if not Settings.CloneSandbag then
            cloneSandbagText = "Disabled. Your 007n7 Clone follows normal controls."
        elseif LocalPlayer.Character
            and LocalPlayer.Character.Name == "007n7"
            and LocalPlayer.Character.Parent == SurvivorsFolder then
            local rawInjectMode = get007n7InjectMode()
            local injectMode = rawInjectMode or "[Unknown]"
            local activeClone = findActive007n7Clone()
            if activeClone then
                if os.clock() - lastCloneSandbagPoll < 1.5 then
                    if clonePathState.Mode == "Pathfinding" then
                        local navDetail = if #clonePathState.Waypoints > 0
                            then string.format("wp %d/%d", math.min(clonePathState.Index, #clonePathState.Waypoints), #clonePathState.Waypoints)
                            else "trail/wall-slide"
                        cloneSandbagText = string.format(
                            "Active! Pathfinding around walls -> %s (%s). Polls: %d.",
                            lastCloneTargetKiller or "target",
                            navDetail,
                            cloneSandbagPolls
                        )
                    elseif Settings.CloneSandbagMode == "Follow Me" then
                        cloneSandbagText = string.format(
                            "Active! Tracing & predicting your moves. Polls: %d.",
                            cloneSandbagPolls
                        )
                    else
                        cloneSandbagText = string.format(
                            "Active! Steering (%s) into %s. Polls: %d.",
                            Settings.CloneSandbagMode,
                            lastCloneTargetKiller or "killer",
                            cloneSandbagPolls
                        )
                    end
                else
                    cloneSandbagText = "Clone is alive, but Inject is "
                        .. injectMode
                        .. " — switch Inject to [Cursor] manually to steer it!"
                end
            elseif injectMode == "[Cursor]" then
                resetClonePathState(nil)
                cloneSandbagText = "Ready as 007n7 (Inject: [Cursor]). Spawn a Clone in " .. Settings.CloneSandbagMode .. " mode."
            else
                resetClonePathState(nil)
                cloneSandbagText = "Ready as 007n7 (Inject: "
                    .. injectMode
                    .. "). Press Inject manually until it shows [Cursor], then spawn a Clone."
            end
        else
            resetClonePathState(nil)
            cloneSandbagText = "Waiting for a 007n7 survivor round. Uses server-sided Clone collision (not ignored by Killerweight)."
        end
        setDescription(CloneSandbagToggle, "__description", cloneSandbagText)

        genv.__ForsakenToolkitStats = {
            BlockedAttacks = blockedAttacks,
            KillerAutoParriesFired = killerParryState.ParriesFired,
            LastKillerParrySource = killerParryState.LastSourceLabel,
            CloneSandbagPolls = cloneSandbagPolls,
            LastCloneTargetKiller = lastCloneTargetKiller,
            CloneNavMode = clonePathState.Mode,
            InjectMode = get007n7InjectMode(),
        }

        task.wait(0.4)
    end
end)

ToolkitState.onCleanup(function()
    resetClonePathState(nil)
    resetKillerParryState()
    restoreLegacyAppearance()
    runElevated(function()
        Window:Destroy()
    end)
end)

WindUI:Notify({
    Title = "Forsaken Toolkit",
    Content = (if loadedFromDisk then "Auto-loaded saved config. " else "Loaded. ")
        .. "Press "
        .. currentGUIKeybind
        .. " to show or hide the menu.",
    Duration = 4,
    Icon = "check",
})
