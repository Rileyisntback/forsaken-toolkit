local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local ObsidianRepo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library = loadstring(game:HttpGet(ObsidianRepo .. "Library.lua"))()
local Options = Library.Options
local Toggles = Library.Toggles

local CONFIG_FOLDER = "ForsakenToolkit"
local CONFIG_PATH = CONFIG_FOLDER .. "/config.json"

local IGNORE_SURVIVOR_OPTIONS = { "Shedletsky", "Guest", "Jane Doe", "Two Time", "Chance" }
local VALID_IGNORE_LABELS = {
    Shedletsky = true,
    Guest = true,
    ["Jane Doe"] = true,
    ["Two Time"] = true,
    Chance = true,
}

local STATUS_EFFECT_DEFS = {
    -- Buffs
    { Key = "Speed",         Short = "Spd",    Full = "Speed",         Color = { R = 85,  G = 230, B = 255 }, Order = 1  },
    { Key = "Resistance",    Short = "Res",    Full = "Resistance",    Color = { R = 115, G = 185, B = 255 }, Order = 2  },
    { Key = "Strength",      Short = "Str",    Full = "Strength",      Color = { R = 255, G = 175, B = 70  }, Order = 3  },
    { Key = "Haste",         Short = "Haste",  Full = "Haste",         Color = { R = 140, G = 255, B = 110 }, Order = 4  },
    { Key = "Regeneration",  Short = "Regen",  Full = "Regeneration",  Color = { R = 95,  G = 245, B = 140 }, Order = 5  },
    { Key = "Slateskin",     Short = "Slate",  Full = "Slateskin",     Color = { R = 205, G = 215, B = 230 }, Order = 6  },
    { Key = "Purified",      Short = "Pure",   Full = "Purified",      Color = { R = 255, G = 245, B = 180 }, Order = 7  },
    { Key = "Undetectable",  Short = "Undet",  Full = "Undetectable",  Color = { R = 190, G = 165, B = 255 }, Order = 8  },
    { Key = "Invisibility",  Short = "Invis",  Full = "Invisibility",  Color = { R = 185, G = 200, B = 255 }, Order = 9  },
    -- Debuffs
    { Key = "Stunned",       Short = "Stun",   Full = "Stunned",       Color = { R = 255, G = 85,  B = 95  }, Order = 10 },
    { Key = "Helpless",      Short = "Help",   Full = "Helpless",      Color = { R = 255, G = 95,  B = 110 }, Order = 11 },
    { Key = "Slowness",      Short = "Slow",   Full = "Slowness",      Color = { R = 255, G = 210, B = 80  }, Order = 12 },
    { Key = "Weakness",      Short = "Weak",   Full = "Weakness",      Color = { R = 255, G = 115, B = 155 }, Order = 13 },
    { Key = "Vulnerable",    Short = "Vuln",   Full = "Vulnerable",    Color = { R = 255, G = 95,  B = 175 }, Order = 14 },
    { Key = "Resonance",     Short = "Reson",  Full = "Resonance",     Color = { R = 220, G = 115, B = 255 }, Order = 15 },
    { Key = "Burning",       Short = "Burn",   Full = "Burning",       Color = { R = 255, G = 130, B = 50  }, Order = 16 },
    { Key = "Bleeding",      Short = "Bleed",  Full = "Bleeding",      Color = { R = 245, G = 65,  B = 85  }, Order = 17 },
    { Key = "Hemmorhage",    Short = "Hemo",   Full = "Hemorrhage",    Color = { R = 235, G = 50,  B = 75  }, Order = 18 },
    { Key = "Poisoned",      Short = "Pois",   Full = "Poisoned",      Color = { R = 150, G = 235, B = 70  }, Order = 19 },
    { Key = "Corrupted",     Short = "Corr",   Full = "Corrupted",     Color = { R = 205, G = 95,  B = 255 }, Order = 20 },
    { Key = "Subspaced",     Short = "Subsp",  Full = "Subspaced",     Color = { R = 235, G = 100, B = 255 }, Order = 21 },
    { Key = "Creatures",     Short = "Bats",   Full = "Creatures",     Color = { R = 255, G = 100, B = 130 }, Order = 22 },
    { Key = "Glitched",      Short = "Glitch", Full = "Glitched",      Color = { R = 130, G = 255, B = 185 }, Order = 23 },
    { Key = "Atropa",        Short = "Atropa", Full = "Atropa",        Color = { R = 215, G = 75,  B = 255 }, Order = 24 },
    { Key = "Frozen",        Short = "Froze",  Full = "Frozen",        Color = { R = 130, G = 225, B = 255 }, Order = 25 },
    { Key = "Oblivious",     Short = "Obliv",  Full = "Oblivious",     Color = { R = 215, G = 185, B = 255 }, Order = 26 },
    { Key = "Blindness",     Short = "Blind",  Full = "Blindness",     Color = { R = 180, G = 180, B = 200 }, Order = 27 },
    { Key = "Hallucination", Short = "Halluc", Full = "Hallucination", Color = { R = 200, G = 120, B = 255 }, Order = 28 },
    { Key = "Confusion",     Short = "Conf",   Full = "Confusion",     Color = { R = 240, G = 175, B = 110 }, Order = 29 },
    { Key = "Exhausted",     Short = "Exh",    Full = "Exhausted",     Color = { R = 230, G = 195, B = 125 }, Order = 30 },
    { Key = "Nausea",        Short = "Naus",   Full = "Nausea",        Color = { R = 165, G = 225, B = 110 }, Order = 31 },
}

local STATUS_EFFECT_BY_KEY = {}
local STATUS_EFFECT_DISPLAY_OPTIONS = {}
local STATUS_DISPLAY_TO_KEY = {}
for _, def in ipairs(STATUS_EFFECT_DEFS) do
    STATUS_EFFECT_BY_KEY[def.Key] = def
    table.insert(STATUS_EFFECT_DISPLAY_OPTIONS, def.Full)
    STATUS_DISPLAY_TO_KEY[def.Full] = def.Key
    STATUS_DISPLAY_TO_KEY[def.Key] = def.Key
end

local function makeDefaultVisibleEffects()
    local map = {}
    for _, def in ipairs(STATUS_EFFECT_DEFS) do
        map[def.Key] = true
    end
    return map
end

local function sanitizeVisibleEffects(raw)
    if type(raw) ~= "table" then
        return makeDefaultVisibleEffects()
    end
    local out = {}
    for _, def in ipairs(STATUS_EFFECT_DEFS) do
        local v = raw[def.Key]
        if v == nil then
            v = raw[def.Full]
        end
        out[def.Key] = (v == true)
    end
    return out
end

local GASHING_WOUND_TARGET_OPTIONS = { "Two Time", "Guest", "Veeronica" }
local DEFAULT_GASHING_WOUND_PROFILES = {
    ["Two Time"] = {
        Enabled = true,
        StandingRange = 12,
        CrouchRange = 31,
        WalkMoveSpeed = 13,
        RunMoveSpeed = 15,
        MinMoveDistance = 20,
        MaxMoveDistance = 4,
        TurnSpeed = 80,
    },
    Guest = {
        Enabled = true,
        MinChargeRange = 18,
        ChargeRange = 45,
        ParryPunch = true,
        PunchRange = 11,
        PunchAntiKnockback = true,
        PunchKnockbackKeep = 85,
        TurnSpeed = 80,
    },
    Veeronica = {
        Enabled = true,
        MinBumpRange = 6,
        BumpRange = 10,
        AntiBump = true,
        KnockbackKeep = 0,
        TeleportToTarget = false,
        TurnSpeed = 86,
    },
}

local function cloneDefaultGashingWoundProfile(name)
    local def = DEFAULT_GASHING_WOUND_PROFILES[name]
    local out = {
        Enabled = if def then def.Enabled == true else true,
        TurnSpeed = if def then def.TurnSpeed else 80,
    }
    if name == "Two Time" then
        out.StandingRange = if def then def.StandingRange else 12
        out.CrouchRange = if def then def.CrouchRange else 31
        out.WalkMoveSpeed = if def and def.WalkMoveSpeed ~= nil then def.WalkMoveSpeed else 13
        out.RunMoveSpeed = if def and def.RunMoveSpeed ~= nil then def.RunMoveSpeed else 15
        out.MinMoveDistance = if def and def.MinMoveDistance ~= nil then def.MinMoveDistance else 20
        out.MaxMoveDistance = if def and def.MaxMoveDistance ~= nil then def.MaxMoveDistance else 4
    elseif name == "Guest" then
        out.MinChargeRange = if def then def.MinChargeRange else 18
        out.ChargeRange = if def then def.ChargeRange else 45
        out.ParryPunch = if def and def.ParryPunch ~= nil then def.ParryPunch == true else true
        out.PunchRange = if def and def.PunchRange ~= nil then def.PunchRange else 11
        out.PunchAntiKnockback = if def and def.PunchAntiKnockback ~= nil then def.PunchAntiKnockback ~= false else true
        out.PunchKnockbackKeep = if def and def.PunchKnockbackKeep ~= nil then def.PunchKnockbackKeep else 85
    elseif name == "Veeronica" then
        out.MinBumpRange = if def and def.MinBumpRange ~= nil then def.MinBumpRange else 6
        out.BumpRange = if def then def.BumpRange else 10
        out.AntiBump = if def then def.AntiBump ~= false else true
        out.KnockbackKeep = if def then def.KnockbackKeep else 0
        out.TeleportToTarget = if def then def.TeleportToTarget == true else false
    end
    return out
end

local function sanitizeGashingWoundProfiles(rawProfiles, legacyFlat)
    local out = {}
    for _, name in ipairs(GASHING_WOUND_TARGET_OPTIONS) do
        local prof = cloneDefaultGashingWoundProfile(name)
        local src = if type(rawProfiles) == "table" and type(rawProfiles[name]) == "table"
            then rawProfiles[name]
            else nil
        if src then
            if type(src.Enabled) == "boolean" then
                prof.Enabled = src.Enabled
            end
            if tonumber(src.TurnSpeed) ~= nil then
                prof.TurnSpeed = math.clamp(math.round(tonumber(src.TurnSpeed) :: number), 1, 100)
            end
            if name == "Two Time" then
                if tonumber(src.StandingRange) ~= nil then
                    prof.StandingRange = math.clamp(math.round(tonumber(src.StandingRange) :: number), 4, 30)
                end
                if tonumber(src.CrouchRange) ~= nil then
                    prof.CrouchRange = math.clamp(math.round(tonumber(src.CrouchRange) :: number), 10, 35)
                end
                if tonumber(src.WalkMoveSpeed) ~= nil then
                    prof.WalkMoveSpeed = math.clamp(math.round(tonumber(src.WalkMoveSpeed) :: number), 0, 20)
                end
                if tonumber(src.RunMoveSpeed) ~= nil then
                    prof.RunMoveSpeed = math.clamp(math.round(tonumber(src.RunMoveSpeed) :: number), 0, 35)
                end
                if tonumber(src.MinMoveDistance) ~= nil then
                    prof.MinMoveDistance = math.clamp(math.round(tonumber(src.MinMoveDistance) :: number), 0, 30)
                end
                if tonumber(src.MaxMoveDistance) ~= nil then
                    prof.MaxMoveDistance = math.clamp(math.round(tonumber(src.MaxMoveDistance) :: number), 0, 20)
                end
            elseif name == "Guest" then
                if tonumber(src.MinChargeRange) ~= nil then
                    prof.MinChargeRange = math.clamp(math.round(tonumber(src.MinChargeRange) :: number), 0, 30)
                end
                if tonumber(src.ChargeRange) ~= nil then
                    prof.ChargeRange = math.clamp(math.round(tonumber(src.ChargeRange) :: number), 6, 45)
                end
                if type(src.ParryPunch) == "boolean" then
                    prof.ParryPunch = src.ParryPunch
                end
                if tonumber(src.PunchRange) ~= nil then
                    prof.PunchRange = math.clamp(math.round(tonumber(src.PunchRange) :: number), 6, 30)
                end
                if type(src.PunchAntiKnockback) == "boolean" then
                    prof.PunchAntiKnockback = src.PunchAntiKnockback
                end
                if tonumber(src.PunchKnockbackKeep) ~= nil then
                    prof.PunchKnockbackKeep = math.clamp(math.round(tonumber(src.PunchKnockbackKeep) :: number), 0, 100)
                end
            elseif name == "Veeronica" then
                if tonumber(src.MinBumpRange) ~= nil then
                    prof.MinBumpRange = math.clamp(math.round(tonumber(src.MinBumpRange) :: number), 0, 20)
                end
                if tonumber(src.BumpRange) ~= nil then
                    prof.BumpRange = math.clamp(math.round(tonumber(src.BumpRange) :: number), 6, 35)
                end
                if type(src.AntiBump) == "boolean" then
                    prof.AntiBump = src.AntiBump
                end
                if tonumber(src.KnockbackKeep) ~= nil then
                    prof.KnockbackKeep = math.clamp(math.round(tonumber(src.KnockbackKeep) :: number), 0, 100)
                end
                if type(src.TeleportToTarget) == "boolean" then
                    prof.TeleportToTarget = src.TeleportToTarget
                end
            end
        elseif name == "Two Time" and type(legacyFlat) == "table" then
            if tonumber(legacyFlat.GashingWoundRange) ~= nil then
                prof.StandingRange = math.clamp(math.round(tonumber(legacyFlat.GashingWoundRange) :: number), 4, 30)
            end
            if tonumber(legacyFlat.GashingWoundCrouchRange) ~= nil then
                prof.CrouchRange = math.clamp(math.round(tonumber(legacyFlat.GashingWoundCrouchRange) :: number), 10, 35)
            end
            if tonumber(legacyFlat.GashingWoundTurnSpeed) ~= nil then
                prof.TurnSpeed = math.clamp(math.round(tonumber(legacyFlat.GashingWoundTurnSpeed) :: number), 1, 100)
            end
        end
        out[name] = prof
    end
    return out
end

local SURVIVOR_PARRY_OPTIONS = { "Jane Doe", "Shedletsky", "Chance", "Guest" }
local DEFAULT_SURVIVOR_PARRY_PROFILES = {
    ["Jane Doe"] = {
        Enabled = true,
        MaxDistance = 27,
        AutoFace = true,
        TurnSpeed = 80,
        RequireResonance = false,
    },
    Shedletsky = {
        Enabled = true,
        MaxDistance = 22,
        AutoFace = true,
        TurnSpeed = 80,
    },
    Chance = {
        Enabled = true,
        MaxDistance = 90,
        AutoFace = true,
        TurnSpeed = 60,
        MinCharges = 1,
    },
    Guest = {
        Enabled = true,
        MaxDistance = 20,
        AutoFace = true,
        TurnSpeed = 60,
        UsePunch = true,
        UseChargeFallback = true,
        ChargeMaxDistance = 22,
        ChargeShiftLockDuration = 0.80,
    },
}

local function cloneDefaultSurvivorProfile(name)
    local def = DEFAULT_SURVIVOR_PARRY_PROFILES[name]
    local out = {
        Enabled = if def then def.Enabled == true else true,
        MaxDistance = if def then def.MaxDistance else 22,
        AutoFace = if def then def.AutoFace == true else true,
        TurnSpeed = if def then def.TurnSpeed else 70,
    }
    if name == "Jane Doe" then
        out.RequireResonance = if def then def.RequireResonance == true else false
    elseif name == "Chance" then
        out.MinCharges = if def then def.MinCharges else 1
    elseif name == "Guest" then
        out.UsePunch = if def and def.UsePunch ~= nil then def.UsePunch ~= false else true
        out.UseChargeFallback = if def and def.UseChargeFallback ~= nil then def.UseChargeFallback ~= false else true
        out.ChargeMaxDistance = if def and def.ChargeMaxDistance ~= nil then def.ChargeMaxDistance else 22
        out.ChargeShiftLockDuration = if def and def.ChargeShiftLockDuration ~= nil then def.ChargeShiftLockDuration else 0.80
    end
    return out
end

local function sanitizeSurvivorParryProfiles(rawProfiles, legacyFlat)
    local out = {}
    for _, name in ipairs(SURVIVOR_PARRY_OPTIONS) do
        local prof = cloneDefaultSurvivorProfile(name)
        local src = if type(rawProfiles) == "table" and type(rawProfiles[name]) == "table"
            then rawProfiles[name]
            else nil
        if src then
            if type(src.Enabled) == "boolean" then
                prof.Enabled = src.Enabled
            end
            if tonumber(src.MaxDistance) ~= nil then
                local maxCap = if name == "Chance" then 90 else 40
                prof.MaxDistance = math.clamp(math.round(tonumber(src.MaxDistance) :: number), 10, maxCap)
            end
            if type(src.AutoFace) == "boolean" then
                prof.AutoFace = src.AutoFace
            end
            if tonumber(src.TurnSpeed) ~= nil then
                prof.TurnSpeed = math.clamp(math.round(tonumber(src.TurnSpeed) :: number), 1, 100)
            end
            if name == "Jane Doe" and type(src.RequireResonance) == "boolean" then
                prof.RequireResonance = src.RequireResonance
            elseif name == "Chance" and tonumber(src.MinCharges) ~= nil then
                prof.MinCharges = math.clamp(math.round(tonumber(src.MinCharges) :: number), 1, 3)
            elseif name == "Guest" then
                if type(src.UsePunch) == "boolean" then
                    prof.UsePunch = src.UsePunch
                end
                if type(src.UseChargeFallback) == "boolean" then
                    prof.UseChargeFallback = src.UseChargeFallback
                end
                if tonumber(src.ChargeMaxDistance) ~= nil then
                    prof.ChargeMaxDistance = math.clamp(math.round(tonumber(src.ChargeMaxDistance) :: number), 10, 50)
                end
                if tonumber(src.ChargeShiftLockDuration) ~= nil then
                    prof.ChargeShiftLockDuration = math.clamp(math.round((tonumber(src.ChargeShiftLockDuration) :: number) * 100) / 100, 0.10, 1.75)
                end
            end
        elseif name == "Jane Doe" and type(legacyFlat) == "table" then
            if type(legacyFlat.EntanglementParry) == "boolean" then
                prof.Enabled = legacyFlat.EntanglementParry
            end
            if tonumber(legacyFlat.EntanglementParryRange) ~= nil then
                prof.MaxDistance = math.clamp(math.round(tonumber(legacyFlat.EntanglementParryRange) :: number), 10, 40)
            end
            if type(legacyFlat.EntanglementAutoFace) == "boolean" then
                prof.AutoFace = legacyFlat.EntanglementAutoFace
            end
            if tonumber(legacyFlat.EntanglementTurnSpeed) ~= nil then
                prof.TurnSpeed = math.clamp(math.round(tonumber(legacyFlat.EntanglementTurnSpeed) :: number), 1, 100)
            end
            if type(legacyFlat.EntanglementRequireResonance) == "boolean" then
                prof.RequireResonance = legacyFlat.EntanglementRequireResonance
            end
        end
        out[name] = prof
    end
    return out
end

local noliParry = {}
do
    noliParry.OPTIONS = { "Jane Doe", "Shedletsky", "Guest" }
    noliParry.SPECS = {
        JaneDoe = {
            ProfileKey = "Jane Doe",
            Ability = "Axe",
            Windup = 0.75,
            HitReach = 8.5,
            Label = "Jane Doe (Hatchet)",
            IsJaneDoe = true,
            IsGuest = false,
        },
        JaneDoeMasked = {
            ProfileKey = "Jane Doe",
            Ability = "Axe",
            Windup = 0.75,
            HitReach = 8.5,
            Label = "Jane Doe (Hatchet)",
            IsJaneDoe = true,
            IsGuest = false,
        },
        Shedletsky = {
            ProfileKey = "Shedletsky",
            Ability = "Slash",
            Windup = 0.55,
            HitReach = 7.5,
            Label = "Shedletsky (Slash)",
            IsJaneDoe = false,
            IsGuest = false,
        },
        ShedletskyMasked = {
            ProfileKey = "Shedletsky",
            Ability = "Slash",
            Windup = 0.55,
            HitReach = 7.5,
            Label = "Shedletsky (Slash)",
            IsJaneDoe = false,
            IsGuest = false,
        },
        Guest1337 = {
            ProfileKey = "Guest",
            Ability = "Punch",
            Windup = 0.60,
            HitReach = 7.5,
            Label = "Guest 1337 (Punch)",
            IsJaneDoe = false,
            IsGuest = true,
        },
        Guest1337Masked = {
            ProfileKey = "Guest",
            Ability = "Punch",
            Windup = 0.60,
            HitReach = 7.5,
            Label = "Guest 1337 (Punch)",
            IsJaneDoe = false,
            IsGuest = true,
        },
    }
    noliParry.DEFAULTS = {
        ["Jane Doe"] = {
            Enabled = true,
            MinDistance = 55,
            MaxDistance = 125,
            TriggerTTC = 1.10,
            AutoFace = true,
            TurnSpeed = 80,
            RequireResonance = false,
            NoResCloseRange = 10,
            NoResTriggerTTC = 0.20,
            WallPopOut = true,
            AntiKnockback = true,
            KnockbackKeep = 61,
            TimingRevision = 6,
        },
        Shedletsky = {
            Enabled = true,
            MinDistance = 30,
            MaxDistance = 125,
            TriggerTTC = 0.67,
            AutoFace = true,
            TurnSpeed = 80,
            RequireResonance = false,
            WallPopOut = true,
            AntiKnockback = true,
            KnockbackKeep = 50,
            TimingRevision = 9,
        },
        Guest = {
            Enabled = true,
            MinDistance = 15,
            MaxDistance = 45,
            TriggerTTC = 0.05,
            CloseRange = 8,
            AutoFace = true,
            TurnSpeed = 85,
            RequireResonance = false,
            WallPopOut = true,
            AntiKnockback = true,
            KnockbackKeep = 50,
            TimingRevision = 2,
        },
    }

    function noliParry.isActorCooldownActive(actor, abilityName)
        if type(actor) ~= "table" or type(actor.Cooldowns) ~= "table" then
            return false
        end
        local cd = actor.Cooldowns[abilityName]
        if cd == nil or cd == false then
            return false
        end
        if type(cd) == "table" then
            local tp = tonumber(cd.TimePast)
            local dur = tonumber(cd.Duration)
            if tp ~= nil and dur ~= nil then
                return tp < dur
            end
        end
        return true
    end

    function noliParry.cloneDefaultProfile(name)
        local def = noliParry.DEFAULTS[name]
        return {
            Enabled = if def then def.Enabled == true else true,
            MinDistance = if def then def.MinDistance else 42,
            MaxDistance = if def then def.MaxDistance else 105,
            TriggerTTC = if def then def.TriggerTTC else 1.06,
            AutoFace = if def then def.AutoFace == true else true,
            TurnSpeed = if def then def.TurnSpeed else 85,
            RequireResonance = if def then def.RequireResonance == true else false,
            NoResCloseRange = if def and def.NoResCloseRange ~= nil then def.NoResCloseRange else 20,
            NoResTriggerTTC = if def and def.NoResTriggerTTC ~= nil then def.NoResTriggerTTC else 0.35,
            CloseRange = if def and def.CloseRange ~= nil then def.CloseRange else 16,
            WallPopOut = if def and def.WallPopOut ~= nil then def.WallPopOut == true else true,
            AntiKnockback = if def and def.AntiKnockback ~= nil then def.AntiKnockback == true else true,
            KnockbackKeep = if def and def.KnockbackKeep ~= nil then def.KnockbackKeep else 50,
            TimingRevision = if def and def.TimingRevision then def.TimingRevision else 5,
        }
    end

    function noliParry.sanitizeProfiles(raw)
        local out = {}
        local rawTbl = if type(raw) == "table" then raw else nil
        for _, name in ipairs(noliParry.OPTIONS) do
            local prof = noliParry.cloneDefaultProfile(name)
            local targetRev = prof.TimingRevision
            local src = if rawTbl and type(rawTbl[name]) == "table" then rawTbl[name] else nil
            if src then
                local rev = tonumber(src.TimingRevision) or 1
                if type(src.Enabled) == "boolean" then
                    prof.Enabled = src.Enabled
                end
                if rev >= 2 and tonumber(src.MinDistance) ~= nil then
                    prof.MinDistance = math.clamp(math.round(tonumber(src.MinDistance) :: number), 15, 70)
                end
                if rev >= targetRev then
                    if tonumber(src.MaxDistance) ~= nil then
                        prof.MaxDistance = math.clamp(math.round(tonumber(src.MaxDistance) :: number), 40, 125)
                    end
                    if tonumber(src.TriggerTTC) ~= nil then
                        local rawTtc = math.clamp(tonumber(src.TriggerTTC) :: number, 0.05, 1.60)
                        prof.TriggerTTC = math.round(rawTtc * 100) / 100
                    end
                elseif rev >= 2 and tonumber(src.MaxDistance) ~= nil then
                    prof.MaxDistance = math.clamp(math.max(math.round(tonumber(src.MaxDistance) :: number), prof.MaxDistance), 40, 125)
                end
                if prof.MaxDistance <= prof.MinDistance + 4 then
                    prof.MaxDistance = math.clamp(prof.MinDistance + 10, 40, 125)
                end
                if type(src.AutoFace) == "boolean" then
                    prof.AutoFace = src.AutoFace
                end
                if tonumber(src.TurnSpeed) ~= nil then
                    prof.TurnSpeed = math.clamp(math.round(tonumber(src.TurnSpeed) :: number), 1, 100)
                end
                if name == "Jane Doe" then
                    if type(src.RequireResonance) == "boolean" then
                        prof.RequireResonance = src.RequireResonance
                    end
                    if tonumber(src.NoResCloseRange) ~= nil then
                        prof.NoResCloseRange = math.clamp(math.round(tonumber(src.NoResCloseRange) :: number), 8, 45)
                    end
                    if tonumber(src.NoResTriggerTTC) ~= nil then
                        local rawNoResTtc = math.clamp(tonumber(src.NoResTriggerTTC) :: number, 0.05, 1.20)
                        prof.NoResTriggerTTC = math.round(rawNoResTtc * 100) / 100
                    end
                end
                if name == "Guest" and tonumber(src.CloseRange) ~= nil then
                    prof.CloseRange = math.clamp(math.round(tonumber(src.CloseRange) :: number), 8, 45)
                end
                if type(src.WallPopOut) == "boolean" then
                    prof.WallPopOut = src.WallPopOut
                end
                if type(src.AntiKnockback) == "boolean" then
                    prof.AntiKnockback = src.AntiKnockback
                end
                if tonumber(src.KnockbackKeep) ~= nil then
                    prof.KnockbackKeep = math.clamp(math.round(tonumber(src.KnockbackKeep) :: number), 0, 100)
                end
                prof.TimingRevision = targetRev
            end
            out[name] = prof
        end
        return out
    end
end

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
    for k, v in pairs(rawList) do
        local label = nil
        if type(k) == "number" then
            label = if type(v) == "table" then v.Title else v
        elseif type(k) == "string" and v == true then
            label = k
        end
        if type(label) == "string" and VALID_IGNORE_LABELS[label] and not seen[label] then
            seen[label] = true
            table.insert(out, label)
        end
    end
    table.sort(out)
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

local gwHud = {
    Update = function() end,
    Destroy = function() end,
}

function gwHud.isValidKeyPicker(value)
    if type(value) ~= "string" or value == "" then
        return false
    end
    if value == "None" or value == "MB1" or value == "MB2" or value == "MB3" then
        return true
    end
    return isValidKeybindName(value)
end

function gwHud.sanitizePos(pos)
    if type(pos) ~= "table" then
        return nil
    end
    local xScale = tonumber(pos.XScale)
    local xOffset = tonumber(pos.XOffset)
    local yScale = tonumber(pos.YScale)
    local yOffset = tonumber(pos.YOffset)
    if not xScale or not xOffset or not yScale or not yOffset then
        return nil
    end
    return {
        XScale = math.clamp(xScale, 0, 1),
        XOffset = math.round(xOffset),
        YScale = math.clamp(yScale, 0, 1),
        YOffset = math.round(yOffset),
    }
end

function gwHud.sanitizeColor(val, defRgb)
    local d = defRgb or { R = 255, G = 224, B = 90 }
    if typeof(val) == "Color3" then
        return {
            R = math.clamp(math.round(val.R * 255), 0, 255),
            G = math.clamp(math.round(val.G * 255), 0, 255),
            B = math.clamp(math.round(val.B * 255), 0, 255),
        }
    end
    if type(val) == "table" then
        local r = tonumber(val.R)
        local g = tonumber(val.G)
        local b = tonumber(val.B)
        if r and g and b then
            return {
                R = math.clamp(math.round(r), 0, 255),
                G = math.clamp(math.round(g), 0, 255),
                B = math.clamp(math.round(b), 0, 255),
            }
        end
    end
    return { R = d.R, G = d.G, B = d.B }
end

function gwHud.colorToColor3(val, defRgb)
    local c = gwHud.sanitizeColor(val, defRgb)
    return Color3.fromRGB(c.R, c.G, c.B)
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
        GashingWoundParry = true,
        SelectedGashingWoundTarget = "Two Time",
        GashingWoundProfiles = sanitizeGashingWoundProfiles(nil, nil),
        GashingWoundKeybind = "None",
        GashingWoundHudPos = nil,
        SurvivorParryEnabled = true,
        SelectedParrySurvivor = "Jane Doe",
        SurvivorParryProfiles = sanitizeSurvivorParryProfiles(nil, nil),
        SurvivorParryKeybind = "None",
        SurvivorParryHudPos = nil,
        NoliParryEnabled = true,
        SelectedNoliParrySurvivor = "Jane Doe",
        NoliParryProfiles = noliParry.sanitizeProfiles(nil),
        NoliParryKeybind = "None",
        NoliParryHudPos = nil,
        GuestReverseChargeKeybind = "None",
        GuestReverseChargeTurnSpeed = 80,
        GuestReverseChargeFlipDelay = 0.05,
        StunImmunityHudEnabled = true,
        StunImmunityShowInLobby = false,
        StunImmunityHideWhenKiller = false,
        StunImmunityHudScale = 87,
        StunImmunityHudPos = nil,
        BloxyColaWarningEnabled = true,
        BloxyColaWarningScale = 107,
        BloxyColaDistanceScaling = 150,
        BloxyColaCloseShrink = 61,
        BloxyColaCloseShrinkRange = 66,
        BloxyColaHeightOffset = -1.0,
        BloxyColaMaxDistance = 103,
        AbilityEspEnabled = true,
        AbilityEspShowSurvivors = true,
        AbilityEspShowKillers = true,
        AbilityEspCooldownOnly = true,
        AbilityEspShowTimer = true,
        AbilityEspShowName = true,
        AbilityEspHideSelf = true,
        AbilityEspIconSize = 94,
        AbilityEspDistanceScaling = 85,
        AbilityEspCloseShrink = 64,
        AbilityEspCloseShrinkRange = 120,
        AbilityEspHeightOffset = 2.3,
        AbilityEspMaxDistance = 150,
        AbilityEspTimerSize = 42,
        AbilityEspTimerColor = { R = 255, G = 224, B = 90 },
        AbilityEspNameSize = 46,
        AbilityEspNameColor = { R = 115, G = 235, B = 255 },
        StatusEspEnabled = true,
        StatusEspShowSurvivors = true,
        StatusEspShowKillers = true,
        StatusEspHideSelf = true,
        StatusEspVisibleEffects = makeDefaultVisibleEffects(),
        StatusEspTextSize = 16,
        StatusEspShowTimer = true,
        StatusEspTimerSize = 15,
        StatusEspShowBar = true,
        StatusEspDistanceScaling = 13,
        StatusEspCloseShrink = 21,
        StatusEspCloseShrinkRange = 151,
        StatusEspStackGap = 0,
        StatusEspHeightOffset = 7.1,
        StatusEspMaxDistance = 87,
        LegacyTwoTime = character ~= nil and character:FindFirstChild("__LocalLegacyTwoTime") ~= nil,
        GUIKeybind = "RightControl",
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
        if type(saved.GashingWoundParry) == "boolean" then
            Settings.GashingWoundParry = saved.GashingWoundParry
        end
        if type(saved.SelectedGashingWoundTarget) == "string" and DEFAULT_GASHING_WOUND_PROFILES[saved.SelectedGashingWoundTarget] then
            Settings.SelectedGashingWoundTarget = saved.SelectedGashingWoundTarget
        end
        Settings.GashingWoundProfiles = sanitizeGashingWoundProfiles(saved.GashingWoundProfiles, saved)
        if gwHud.isValidKeyPicker(saved.GashingWoundKeybind) then
            Settings.GashingWoundKeybind = saved.GashingWoundKeybind
        end
        local savedHudPos = gwHud.sanitizePos(saved.GashingWoundHudPos)
        if savedHudPos then
            Settings.GashingWoundHudPos = savedHudPos
        end
        if type(saved.SurvivorParryEnabled) == "boolean" then
            Settings.SurvivorParryEnabled = saved.SurvivorParryEnabled
        elseif type(saved.EntanglementParry) == "boolean" then
            Settings.SurvivorParryEnabled = saved.EntanglementParry
        end
        if type(saved.SelectedParrySurvivor) == "string" and DEFAULT_SURVIVOR_PARRY_PROFILES[saved.SelectedParrySurvivor] then
            Settings.SelectedParrySurvivor = saved.SelectedParrySurvivor
        end
        Settings.SurvivorParryProfiles = sanitizeSurvivorParryProfiles(saved.SurvivorParryProfiles, saved)
        if gwHud.isValidKeyPicker(saved.SurvivorParryKeybind) then
            Settings.SurvivorParryKeybind = saved.SurvivorParryKeybind
        end
        local saved1xHudPos = gwHud.sanitizePos(saved.SurvivorParryHudPos)
        if saved1xHudPos then
            Settings.SurvivorParryHudPos = saved1xHudPos
        end
        if type(saved.NoliParryEnabled) == "boolean" then
            Settings.NoliParryEnabled = saved.NoliParryEnabled
        end
        if type(saved.SelectedNoliParrySurvivor) == "string" and noliParry.DEFAULTS[saved.SelectedNoliParrySurvivor] then
            Settings.SelectedNoliParrySurvivor = saved.SelectedNoliParrySurvivor
        end
        Settings.NoliParryProfiles = noliParry.sanitizeProfiles(saved.NoliParryProfiles)
        if gwHud.isValidKeyPicker(saved.NoliParryKeybind) then
            Settings.NoliParryKeybind = saved.NoliParryKeybind
        end
        local savedNoliHudPos = gwHud.sanitizePos(saved.NoliParryHudPos)
        if savedNoliHudPos then
            Settings.NoliParryHudPos = savedNoliHudPos
        end
        if gwHud.isValidKeyPicker(saved.GuestReverseChargeKeybind) then
            Settings.GuestReverseChargeKeybind = saved.GuestReverseChargeKeybind
        end
        if tonumber(saved.GuestReverseChargeTurnSpeed) ~= nil then
            Settings.GuestReverseChargeTurnSpeed = math.clamp(math.round(tonumber(saved.GuestReverseChargeTurnSpeed) :: number), 1, 100)
        end
        if tonumber(saved.GuestReverseChargeFlipDelay) ~= nil then
            Settings.GuestReverseChargeFlipDelay = math.clamp(math.round((tonumber(saved.GuestReverseChargeFlipDelay) :: number) * 100) / 100, 0, 0.35)
        end
        if type(saved.StunImmunityHudEnabled) == "boolean" then
            Settings.StunImmunityHudEnabled = saved.StunImmunityHudEnabled
        end
        if type(saved.StunImmunityShowInLobby) == "boolean" then
            Settings.StunImmunityShowInLobby = saved.StunImmunityShowInLobby
        end
        if type(saved.StunImmunityHideWhenKiller) == "boolean" then
            Settings.StunImmunityHideWhenKiller = saved.StunImmunityHideWhenKiller
        end
        if tonumber(saved.StunImmunityHudScale) ~= nil then
            Settings.StunImmunityHudScale = math.clamp(math.round(tonumber(saved.StunImmunityHudScale) :: number), 50, 150)
        end
        local savedStunHudPos = gwHud.sanitizePos(saved.StunImmunityHudPos)
        if savedStunHudPos then
            Settings.StunImmunityHudPos = savedStunHudPos
        end
        if type(saved.BloxyColaWarningEnabled) == "boolean" then
            Settings.BloxyColaWarningEnabled = saved.BloxyColaWarningEnabled
        end
        if tonumber(saved.BloxyColaWarningScale) ~= nil then
            Settings.BloxyColaWarningScale = math.clamp(math.round(tonumber(saved.BloxyColaWarningScale) :: number), 40, 150)
        elseif type(saved.BloxyColaCompactWarning) == "boolean" and saved.BloxyColaCompactWarning then
            Settings.BloxyColaWarningScale = 70
        end
        if tonumber(saved.BloxyColaHeightOffset) ~= nil then
            Settings.BloxyColaHeightOffset = math.clamp(math.round((tonumber(saved.BloxyColaHeightOffset) :: number) * 10) / 10, -1, 10)
        end
        if tonumber(saved.BloxyColaMaxDistance) ~= nil then
            Settings.BloxyColaMaxDistance = math.clamp(math.round(tonumber(saved.BloxyColaMaxDistance) :: number), 25, 300)
        end
        if type(saved.AbilityEspEnabled) == "boolean" then
            Settings.AbilityEspEnabled = saved.AbilityEspEnabled
        end
        if type(saved.AbilityEspShowSurvivors) == "boolean" then
            Settings.AbilityEspShowSurvivors = saved.AbilityEspShowSurvivors
        end
        if type(saved.AbilityEspShowKillers) == "boolean" then
            Settings.AbilityEspShowKillers = saved.AbilityEspShowKillers
        end
        if type(saved.AbilityEspCooldownOnly) == "boolean" then
            Settings.AbilityEspCooldownOnly = saved.AbilityEspCooldownOnly
        end
        if type(saved.AbilityEspShowTimer) == "boolean" then
            Settings.AbilityEspShowTimer = saved.AbilityEspShowTimer
        end
        if type(saved.AbilityEspShowName) == "boolean" then
            Settings.AbilityEspShowName = saved.AbilityEspShowName
        end
        if type(saved.AbilityEspHideSelf) == "boolean" then
            Settings.AbilityEspHideSelf = saved.AbilityEspHideSelf
        end
        if tonumber(saved.AbilityEspIconSize) ~= nil then
            local rawIconSize = math.round(tonumber(saved.AbilityEspIconSize) :: number)
            Settings.AbilityEspIconSize = if rawIconSize > 120 then 56 else math.clamp(rawIconSize, 24, 120)
        end
        if tonumber(saved.AbilityEspHeightOffset) ~= nil then
            Settings.AbilityEspHeightOffset = math.clamp(math.round((tonumber(saved.AbilityEspHeightOffset) :: number) * 10) / 10, -1, 10)
        end
        if tonumber(saved.AbilityEspMaxDistance) ~= nil then
            Settings.AbilityEspMaxDistance = math.clamp(math.round(tonumber(saved.AbilityEspMaxDistance) :: number), 25, 300)
        end
        if tonumber(saved.AbilityEspTimerSize) ~= nil then
            Settings.AbilityEspTimerSize = math.clamp(math.round(tonumber(saved.AbilityEspTimerSize) :: number), 0, 72)
        end
        if saved.AbilityEspTimerColor ~= nil then
            Settings.AbilityEspTimerColor = gwHud.sanitizeColor(saved.AbilityEspTimerColor, { R = 255, G = 224, B = 90 })
        end
        if tonumber(saved.AbilityEspNameSize) ~= nil then
            Settings.AbilityEspNameSize = math.clamp(math.round(tonumber(saved.AbilityEspNameSize) :: number), 0, 72)
        end
        if saved.AbilityEspNameColor ~= nil then
            Settings.AbilityEspNameColor = gwHud.sanitizeColor(saved.AbilityEspNameColor, { R = 115, G = 235, B = 255 })
        end
        if type(saved.StatusEspEnabled) == "boolean" then
            Settings.StatusEspEnabled = saved.StatusEspEnabled
        end
        if tonumber(saved.BloxyColaDistanceScaling) ~= nil then
            Settings.BloxyColaDistanceScaling = math.clamp(math.round(tonumber(saved.BloxyColaDistanceScaling) :: number), 0, 150)
        elseif tonumber(saved.EspDistanceScaling) ~= nil then
            Settings.BloxyColaDistanceScaling = math.clamp(math.round(tonumber(saved.EspDistanceScaling) :: number), 0, 150)
        end
        if tonumber(saved.BloxyColaCloseShrink) ~= nil then
            Settings.BloxyColaCloseShrink = math.clamp(math.round(tonumber(saved.BloxyColaCloseShrink) :: number), 0, 200)
        end
        if tonumber(saved.BloxyColaCloseShrinkRange) ~= nil then
            Settings.BloxyColaCloseShrinkRange = math.clamp(math.round(tonumber(saved.BloxyColaCloseShrinkRange) :: number), 10, 300)
        end
        if tonumber(saved.AbilityEspDistanceScaling) ~= nil then
            Settings.AbilityEspDistanceScaling = math.clamp(math.round(tonumber(saved.AbilityEspDistanceScaling) :: number), 0, 150)
        elseif tonumber(saved.EspDistanceScaling) ~= nil then
            Settings.AbilityEspDistanceScaling = math.clamp(math.round(tonumber(saved.EspDistanceScaling) :: number), 0, 150)
        end
        if tonumber(saved.AbilityEspCloseShrink) ~= nil then
            Settings.AbilityEspCloseShrink = math.clamp(math.round(tonumber(saved.AbilityEspCloseShrink) :: number), 0, 200)
        end
        if tonumber(saved.AbilityEspCloseShrinkRange) ~= nil then
            Settings.AbilityEspCloseShrinkRange = math.clamp(math.round(tonumber(saved.AbilityEspCloseShrinkRange) :: number), 10, 300)
        end
        if tonumber(saved.StatusEspDistanceScaling) ~= nil then
            Settings.StatusEspDistanceScaling = math.clamp(math.round(tonumber(saved.StatusEspDistanceScaling) :: number), 0, 150)
        elseif tonumber(saved.EspDistanceScaling) ~= nil then
            Settings.StatusEspDistanceScaling = math.clamp(math.round(tonumber(saved.EspDistanceScaling) :: number), 0, 150)
        end
        if tonumber(saved.StatusEspCloseShrink) ~= nil then
            Settings.StatusEspCloseShrink = math.clamp(math.round(tonumber(saved.StatusEspCloseShrink) :: number), 0, 200)
        end
        if tonumber(saved.StatusEspCloseShrinkRange) ~= nil then
            Settings.StatusEspCloseShrinkRange = math.clamp(math.round(tonumber(saved.StatusEspCloseShrinkRange) :: number), 10, 300)
        end
        if type(saved.StatusEspShowSurvivors) == "boolean" then
            Settings.StatusEspShowSurvivors = saved.StatusEspShowSurvivors
        end
        if type(saved.StatusEspShowKillers) == "boolean" then
            Settings.StatusEspShowKillers = saved.StatusEspShowKillers
        end
        if type(saved.StatusEspHideSelf) == "boolean" then
            Settings.StatusEspHideSelf = saved.StatusEspHideSelf
        end
        if type(saved.StatusEspVisibleEffects) == "table" then
            Settings.StatusEspVisibleEffects = sanitizeVisibleEffects(saved.StatusEspVisibleEffects)
        end
        if tonumber(saved.StatusEspTextSize) ~= nil then
            Settings.StatusEspTextSize = math.clamp(math.round(tonumber(saved.StatusEspTextSize) :: number), 0, 72)
        end
        if type(saved.StatusEspShowTimer) == "boolean" then
            Settings.StatusEspShowTimer = saved.StatusEspShowTimer
        end
        if tonumber(saved.StatusEspTimerSize) ~= nil then
            Settings.StatusEspTimerSize = math.clamp(math.round(tonumber(saved.StatusEspTimerSize) :: number), 0, 72)
        end
        if type(saved.StatusEspShowBar) == "boolean" then
            Settings.StatusEspShowBar = saved.StatusEspShowBar
        end
        if tonumber(saved.StatusEspStackGap) ~= nil then
            Settings.StatusEspStackGap = math.clamp(math.round(tonumber(saved.StatusEspStackGap) :: number), 0, 40)
        end
        if tonumber(saved.StatusEspHeightOffset) ~= nil then
            Settings.StatusEspHeightOffset = math.clamp(math.round((tonumber(saved.StatusEspHeightOffset) :: number) * 10) / 10, -1, 12)
        end
        if tonumber(saved.StatusEspMaxDistance) ~= nil then
            Settings.StatusEspMaxDistance = math.clamp(math.round(tonumber(saved.StatusEspMaxDistance) :: number), 25, 300)
        end
        if type(saved.LegacyTwoTime) == "boolean" then
            Settings.LegacyTwoTime = saved.LegacyTwoTime
        end
        if isValidKeybindName(saved.GUIKeybind) then
            Settings.GUIKeybind = saved.GUIKeybind
        end
    end

    genv.__ForsakenToolkitSettings = Settings
end
Settings.AntiBlockRange = math.clamp(tonumber(Settings.AntiBlockRange) or 14, 6, 20)
Settings.GUIKeybind = if isValidKeybindName(Settings.GUIKeybind) then Settings.GUIKeybind else "RightControl"
if Settings.KillerAutoParry == nil then
    Settings.KillerAutoParry = true
end
Settings.KillerAutoParryRange = math.clamp(tonumber(Settings.KillerAutoParryRange) or 18, 8, 35)
Settings.KillerAutoParryIgnore = sanitizeIgnoreList(Settings.KillerAutoParryIgnore)
if Settings.GashingWoundParry == nil then
    Settings.GashingWoundParry = true
end
if type(Settings.SelectedGashingWoundTarget) ~= "string" or not DEFAULT_GASHING_WOUND_PROFILES[Settings.SelectedGashingWoundTarget] then
    Settings.SelectedGashingWoundTarget = "Two Time"
end
Settings.GashingWoundProfiles = sanitizeGashingWoundProfiles(Settings.GashingWoundProfiles, Settings)
if not gwHud.isValidKeyPicker(Settings.GashingWoundKeybind) then
    Settings.GashingWoundKeybind = "None"
end
Settings.GashingWoundHudPos = gwHud.sanitizePos(Settings.GashingWoundHudPos)
Settings.GashingWoundRange = nil
Settings.GashingWoundCrouchRange = nil
Settings.GashingWoundTurnSpeed = nil
if Settings.SurvivorParryEnabled == nil then
    Settings.SurvivorParryEnabled = if type(Settings.EntanglementParry) == "boolean" then Settings.EntanglementParry else true
end
if type(Settings.SelectedParrySurvivor) ~= "string" or not DEFAULT_SURVIVOR_PARRY_PROFILES[Settings.SelectedParrySurvivor] then
    Settings.SelectedParrySurvivor = "Jane Doe"
end
Settings.SurvivorParryProfiles = sanitizeSurvivorParryProfiles(Settings.SurvivorParryProfiles, Settings)
if not gwHud.isValidKeyPicker(Settings.SurvivorParryKeybind) then
    Settings.SurvivorParryKeybind = "None"
end
Settings.SurvivorParryHudPos = gwHud.sanitizePos(Settings.SurvivorParryHudPos)
if type(Settings.NoliParryEnabled) ~= "boolean" then
    Settings.NoliParryEnabled = true
end
if type(Settings.SelectedNoliParrySurvivor) ~= "string" or not noliParry.DEFAULTS[Settings.SelectedNoliParrySurvivor] then
    Settings.SelectedNoliParrySurvivor = "Jane Doe"
end
Settings.NoliParryProfiles = noliParry.sanitizeProfiles(Settings.NoliParryProfiles)
if not gwHud.isValidKeyPicker(Settings.NoliParryKeybind) then
    Settings.NoliParryKeybind = "None"
end
Settings.NoliParryHudPos = gwHud.sanitizePos(Settings.NoliParryHudPos)
if not gwHud.isValidKeyPicker(Settings.GuestReverseChargeKeybind) then
    Settings.GuestReverseChargeKeybind = "None"
end
Settings.GuestReverseChargeTurnSpeed = math.clamp(math.round(tonumber(Settings.GuestReverseChargeTurnSpeed) or 80), 1, 100)
Settings.GuestReverseChargeFlipDelay = math.clamp(math.round((tonumber(Settings.GuestReverseChargeFlipDelay) or 0.05) * 100) / 100, 0, 0.35)
if type(Settings.StunImmunityHudEnabled) ~= "boolean" then
    Settings.StunImmunityHudEnabled = true
end
if type(Settings.StunImmunityShowInLobby) ~= "boolean" then
    Settings.StunImmunityShowInLobby = false
end
if type(Settings.StunImmunityHideWhenKiller) ~= "boolean" then
    Settings.StunImmunityHideWhenKiller = false
end
Settings.StunImmunityHudScale = math.clamp(math.round(tonumber(Settings.StunImmunityHudScale) or 87), 50, 150)
Settings.StunImmunityHudPos = gwHud.sanitizePos(Settings.StunImmunityHudPos)
if type(Settings.BloxyColaWarningEnabled) ~= "boolean" then
    Settings.BloxyColaWarningEnabled = true
end
Settings.BloxyColaWarningScale = math.clamp(math.round(tonumber(Settings.BloxyColaWarningScale) or 107), 40, 150)
Settings.BloxyColaHeightOffset = math.clamp(math.round((tonumber(Settings.BloxyColaHeightOffset) or -1.0) * 10) / 10, -1, 10)
Settings.BloxyColaCompactWarning = nil
Settings.BloxyColaMaxDistance = math.clamp(math.round(tonumber(Settings.BloxyColaMaxDistance) or 103), 25, 300)
if type(Settings.AbilityEspEnabled) ~= "boolean" then
    Settings.AbilityEspEnabled = true
end
if type(Settings.AbilityEspShowSurvivors) ~= "boolean" then
    Settings.AbilityEspShowSurvivors = true
end
if type(Settings.AbilityEspShowKillers) ~= "boolean" then
    Settings.AbilityEspShowKillers = true
end
if type(Settings.AbilityEspCooldownOnly) ~= "boolean" then
    Settings.AbilityEspCooldownOnly = true
end
if type(Settings.AbilityEspShowTimer) ~= "boolean" then
    Settings.AbilityEspShowTimer = true
end
if type(Settings.AbilityEspShowName) ~= "boolean" then
    Settings.AbilityEspShowName = true
end
if type(Settings.AbilityEspHideSelf) ~= "boolean" then
    Settings.AbilityEspHideSelf = true
end
Settings.AbilityEspIconSize = if (tonumber(Settings.AbilityEspIconSize) or 94) > 120
    then 94
    else math.clamp(math.round(tonumber(Settings.AbilityEspIconSize) or 94), 24, 120)
Settings.AbilityEspHeightOffset = math.clamp(math.round((tonumber(Settings.AbilityEspHeightOffset) or 2.3) * 10) / 10, -1, 10)
Settings.AbilityEspMaxDistance = math.clamp(math.round(tonumber(Settings.AbilityEspMaxDistance) or 150), 25, 300)
Settings.AbilityEspTimerSize = math.clamp(math.round(tonumber(Settings.AbilityEspTimerSize) or 42), 0, 72)
Settings.AbilityEspTimerColor = gwHud.sanitizeColor(Settings.AbilityEspTimerColor, { R = 255, G = 224, B = 90 })
Settings.AbilityEspNameSize = math.clamp(math.round(tonumber(Settings.AbilityEspNameSize) or 46), 0, 72)
Settings.AbilityEspNameColor = gwHud.sanitizeColor(Settings.AbilityEspNameColor, { R = 115, G = 235, B = 255 })
if type(Settings.StatusEspEnabled) ~= "boolean" then
    Settings.StatusEspEnabled = true
end
if type(Settings.StatusEspShowSurvivors) ~= "boolean" then
    Settings.StatusEspShowSurvivors = true
end
if type(Settings.StatusEspShowKillers) ~= "boolean" then
    Settings.StatusEspShowKillers = true
end
if type(Settings.StatusEspHideSelf) ~= "boolean" then
    Settings.StatusEspHideSelf = true
end
Settings.BloxyColaDistanceScaling = math.clamp(math.round(tonumber(Settings.BloxyColaDistanceScaling) or 150), 0, 150)
Settings.BloxyColaCloseShrink = math.clamp(math.round(tonumber(Settings.BloxyColaCloseShrink) or 61), 0, 200)
Settings.BloxyColaCloseShrinkRange = math.clamp(math.round(tonumber(Settings.BloxyColaCloseShrinkRange) or 66), 10, 300)
Settings.AbilityEspDistanceScaling = math.clamp(math.round(tonumber(Settings.AbilityEspDistanceScaling) or 85), 0, 150)
Settings.AbilityEspCloseShrink = math.clamp(math.round(tonumber(Settings.AbilityEspCloseShrink) or 64), 0, 200)
Settings.AbilityEspCloseShrinkRange = math.clamp(math.round(tonumber(Settings.AbilityEspCloseShrinkRange) or 120), 10, 300)
Settings.StatusEspDistanceScaling = math.clamp(math.round(tonumber(Settings.StatusEspDistanceScaling) or 13), 0, 150)
Settings.StatusEspCloseShrink = math.clamp(math.round(tonumber(Settings.StatusEspCloseShrink) or 21), 0, 200)
Settings.StatusEspCloseShrinkRange = math.clamp(math.round(tonumber(Settings.StatusEspCloseShrinkRange) or 151), 10, 300)
Settings.EspDistanceScaling = nil
Settings.StatusEspVisibleEffects = sanitizeVisibleEffects(Settings.StatusEspVisibleEffects)
Settings.StatusEspTextSize = math.clamp(math.round(tonumber(Settings.StatusEspTextSize) or 16), 0, 72)
if type(Settings.StatusEspShowTimer) ~= "boolean" then
    Settings.StatusEspShowTimer = true
end
Settings.StatusEspTimerSize = math.clamp(math.round(tonumber(Settings.StatusEspTimerSize) or 15), 0, 72)
if type(Settings.StatusEspShowBar) ~= "boolean" then
    Settings.StatusEspShowBar = true
end
Settings.StatusEspStackGap = math.clamp(math.round(tonumber(Settings.StatusEspStackGap) or 0), 0, 40)
Settings.StatusEspHeightOffset = math.clamp(math.round((tonumber(Settings.StatusEspHeightOffset) or 7.1) * 10) / 10, -1, 12)
Settings.StatusEspMaxDistance = math.clamp(math.round(tonumber(Settings.StatusEspMaxDistance) or 87), 25, 300)
Settings.StatusEspNameStyle = nil
Settings.StatusEspUseCustomNameColor = nil
Settings.StatusEspCustomNameColor = nil
Settings.StatusEspTimerColor = nil
Settings.StatusEspUseCustomBarColor = nil
Settings.StatusEspCustomBarColor = nil
Settings.StatusEspUseCustomBorderColor = nil
Settings.StatusEspCustomBorderColor = nil
Settings.StatusEspBorderThickness = nil
Settings.StatusEspBgColor = nil
Settings.StatusEspBgOpacity = nil
Settings.StatusEspCornerRadius = nil
Settings.StatusEspCustomNames = nil
Settings.StatusEspCustomColors = nil
Settings.AbilityEspShadeOpacity = nil
Settings.GuestReverseChargeHudPos = nil
Settings.GuestReverseChargeEnabled = nil
Settings.GuestReverseChargeUseMB4 = nil
Settings.GuestReverseChargeRange = nil
Settings.GuestReverseChargeFlipDist = nil
Settings.CloneSandbag = nil
Settings.CloneSandbagMode = nil
Settings.CloneSandbagLead = nil
Settings.ServerPushAssist = nil
Settings.GuestChargeAim = nil
Settings.VeeBumperAssist = nil
Settings.PushBlock = nil
Settings.AutoParry = nil
Settings.AutoParryPunch = nil
Settings.AutoParryRange = nil
Settings.EntanglementParry = nil
Settings.EntanglementParryRange = nil
Settings.EntanglementRequireResonance = nil
Settings.EntanglementAutoFace = nil
Settings.EntanglementTurnSpeed = nil

local lastSavedConfigJson = nil

local function buildConfigSnapshot()
    return {
        AntiBlock = Settings.AntiBlock == true,
        AntiBlockRange = math.clamp(tonumber(Settings.AntiBlockRange) or 14, 6, 20),
        KillerAutoParry = Settings.KillerAutoParry == true,
        KillerAutoParryRange = math.clamp(tonumber(Settings.KillerAutoParryRange) or 18, 8, 35),
        KillerAutoParryIgnore = sanitizeIgnoreList(Settings.KillerAutoParryIgnore),
        GashingWoundParry = Settings.GashingWoundParry == true,
        SelectedGashingWoundTarget = Settings.SelectedGashingWoundTarget,
        GashingWoundProfiles = sanitizeGashingWoundProfiles(Settings.GashingWoundProfiles, nil),
        GashingWoundKeybind = if gwHud.isValidKeyPicker(Settings.GashingWoundKeybind) then Settings.GashingWoundKeybind else "None",
        GashingWoundHudPos = gwHud.sanitizePos(Settings.GashingWoundHudPos),
        SurvivorParryEnabled = Settings.SurvivorParryEnabled == true,
        SelectedParrySurvivor = Settings.SelectedParrySurvivor,
        SurvivorParryProfiles = sanitizeSurvivorParryProfiles(Settings.SurvivorParryProfiles, nil),
        SurvivorParryKeybind = if gwHud.isValidKeyPicker(Settings.SurvivorParryKeybind) then Settings.SurvivorParryKeybind else "None",
        SurvivorParryHudPos = gwHud.sanitizePos(Settings.SurvivorParryHudPos),
        NoliParryEnabled = Settings.NoliParryEnabled == true,
        SelectedNoliParrySurvivor = Settings.SelectedNoliParrySurvivor,
        NoliParryProfiles = noliParry.sanitizeProfiles(Settings.NoliParryProfiles),
        NoliParryKeybind = if gwHud.isValidKeyPicker(Settings.NoliParryKeybind) then Settings.NoliParryKeybind else "None",
        NoliParryHudPos = gwHud.sanitizePos(Settings.NoliParryHudPos),
        GuestReverseChargeKeybind = if gwHud.isValidKeyPicker(Settings.GuestReverseChargeKeybind) then Settings.GuestReverseChargeKeybind else "None",
        GuestReverseChargeTurnSpeed = math.clamp(math.round(tonumber(Settings.GuestReverseChargeTurnSpeed) or 80), 1, 100),
        GuestReverseChargeFlipDelay = math.clamp(math.round((tonumber(Settings.GuestReverseChargeFlipDelay) or 0.05) * 100) / 100, 0, 0.35),
        StunImmunityHudEnabled = Settings.StunImmunityHudEnabled == true,
        StunImmunityShowInLobby = Settings.StunImmunityShowInLobby == true,
        StunImmunityHideWhenKiller = Settings.StunImmunityHideWhenKiller == true,
        StunImmunityHudScale = math.clamp(math.round(tonumber(Settings.StunImmunityHudScale) or 87), 50, 150),
        StunImmunityHudPos = gwHud.sanitizePos(Settings.StunImmunityHudPos),
        BloxyColaWarningEnabled = Settings.BloxyColaWarningEnabled == true,
        BloxyColaWarningScale = math.clamp(math.round(tonumber(Settings.BloxyColaWarningScale) or 107), 40, 150),
        BloxyColaDistanceScaling = math.clamp(math.round(tonumber(Settings.BloxyColaDistanceScaling) or 150), 0, 150),
        BloxyColaCloseShrink = math.clamp(math.round(tonumber(Settings.BloxyColaCloseShrink) or 61), 0, 200),
        BloxyColaCloseShrinkRange = math.clamp(math.round(tonumber(Settings.BloxyColaCloseShrinkRange) or 66), 10, 300),
        BloxyColaHeightOffset = math.clamp(math.round((tonumber(Settings.BloxyColaHeightOffset) or -1.0) * 10) / 10, -1, 10),
        BloxyColaMaxDistance = math.clamp(math.round(tonumber(Settings.BloxyColaMaxDistance) or 103), 25, 300),
        AbilityEspEnabled = Settings.AbilityEspEnabled == true,
        AbilityEspShowSurvivors = Settings.AbilityEspShowSurvivors == true,
        AbilityEspShowKillers = Settings.AbilityEspShowKillers == true,
        AbilityEspCooldownOnly = Settings.AbilityEspCooldownOnly == true,
        AbilityEspShowTimer = Settings.AbilityEspShowTimer == true,
        AbilityEspShowName = Settings.AbilityEspShowName == true,
        AbilityEspHideSelf = Settings.AbilityEspHideSelf == true,
        AbilityEspIconSize = math.clamp(math.round(tonumber(Settings.AbilityEspIconSize) or 94), 24, 120),
        AbilityEspDistanceScaling = math.clamp(math.round(tonumber(Settings.AbilityEspDistanceScaling) or 85), 0, 150),
        AbilityEspCloseShrink = math.clamp(math.round(tonumber(Settings.AbilityEspCloseShrink) or 64), 0, 200),
        AbilityEspCloseShrinkRange = math.clamp(math.round(tonumber(Settings.AbilityEspCloseShrinkRange) or 120), 10, 300),
        AbilityEspHeightOffset = math.clamp(math.round((tonumber(Settings.AbilityEspHeightOffset) or 2.3) * 10) / 10, -1, 10),
        AbilityEspMaxDistance = math.clamp(math.round(tonumber(Settings.AbilityEspMaxDistance) or 150), 25, 300),
        AbilityEspTimerSize = math.clamp(math.round(tonumber(Settings.AbilityEspTimerSize) or 42), 0, 72),
        AbilityEspTimerColor = gwHud.sanitizeColor(Settings.AbilityEspTimerColor, { R = 255, G = 224, B = 90 }),
        AbilityEspNameSize = math.clamp(math.round(tonumber(Settings.AbilityEspNameSize) or 46), 0, 72),
        AbilityEspNameColor = gwHud.sanitizeColor(Settings.AbilityEspNameColor, { R = 115, G = 235, B = 255 }),
        StatusEspEnabled = Settings.StatusEspEnabled == true,
        StatusEspShowSurvivors = Settings.StatusEspShowSurvivors == true,
        StatusEspShowKillers = Settings.StatusEspShowKillers == true,
        StatusEspHideSelf = Settings.StatusEspHideSelf == true,
        StatusEspVisibleEffects = sanitizeVisibleEffects(Settings.StatusEspVisibleEffects),
        StatusEspTextSize = math.clamp(math.round(tonumber(Settings.StatusEspTextSize) or 16), 0, 72),
        StatusEspShowTimer = Settings.StatusEspShowTimer ~= false,
        StatusEspTimerSize = math.clamp(math.round(tonumber(Settings.StatusEspTimerSize) or 15), 0, 72),
        StatusEspShowBar = Settings.StatusEspShowBar ~= false,
        StatusEspDistanceScaling = math.clamp(math.round(tonumber(Settings.StatusEspDistanceScaling) or 13), 0, 150),
        StatusEspCloseShrink = math.clamp(math.round(tonumber(Settings.StatusEspCloseShrink) or 21), 0, 200),
        StatusEspCloseShrinkRange = math.clamp(math.round(tonumber(Settings.StatusEspCloseShrinkRange) or 151), 10, 300),
        StatusEspStackGap = math.clamp(math.round(tonumber(Settings.StatusEspStackGap) or 0), 0, 40),
        StatusEspHeightOffset = math.clamp(math.round((tonumber(Settings.StatusEspHeightOffset) or 7.1) * 10) / 10, -1, 12),
        StatusEspMaxDistance = math.clamp(math.round(tonumber(Settings.StatusEspMaxDistance) or 87), 25, 300),
        LegacyTwoTime = Settings.LegacyTwoTime == true,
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
        espStack = {},
    }
end

local function getEspStudsPerPixel(cam, worldPos)
    if not cam then
        return 0.02
    end
    local cf = cam.CFrame
    local depth = (worldPos - cf.Position):Dot(cf.LookVector)
    if depth < 1.5 then
        depth = math.max(1.5, (worldPos - cf.Position).Magnitude)
    end
    local vpH = math.max(1, cam.ViewportSize.Y)
    local fovRad = math.rad(math.clamp(cam.FieldOfView, 10, 140))
    return (2 * depth * math.tan(fovRad * 0.5)) / vpH
end

local function getEspWorldScale(cam, worldPos, farPct, closePct, closeRangeStuds)
    if not cam then
        return 1.0
    end
    local farVal = math.clamp(tonumber(farPct) or 100, 0, 150)
    local closeVal = math.clamp(tonumber(closePct) or 0, 0, 200)
    local closeRange = math.clamp(tonumber(closeRangeStuds) or 45, 10, 300)
    if farVal <= 0 and closeVal <= 0 then
        return 1.0
    end
    local cf = cam.CFrame
    local depth = (worldPos - cf.Position):Dot(cf.LookVector)
    if depth < 1.5 then
        depth = math.max(1.5, (worldPos - cf.Position).Magnitude)
    end
    local farStrength = farVal / 100
    local baseScale = math.clamp((28 / math.max(depth, 8)) ^ farStrength, 0.14, 2.2)
    -- Outside Close Shrink Range (or Close Shrink = 0%): use Distance Scaling curve directly
    if closeVal <= 0 or depth >= closeRange then
        return baseScale
    end
    -- Inside Close Shrink Range: seamlessly shrinks more as you walk closer to the player (never jumps or grows past baseScale!)
    local t = math.clamp((closeRange - depth) / closeRange, 0, 1)
    local shrinkTarget = math.min(baseScale, 1.0) * (1.0 - t * 0.78)
    local c = closeVal / 100
    return math.clamp(baseScale * ((shrinkTarget / baseScale) ^ c), 0.10, 2.2)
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

-- Shared turn-lock helper compatible with Forsaken's Util:GiveStackableAttribute and co-running scripts (e.g. Nergsaken).
-- Uses reference-counted stackable keys instead of raw boolean SetAttribute / save-restore so concurrent scripts
-- never corrupt DisableShiftLockMovement, AutoRotate, MouseBehavior, or CameraType.
ToolkitState.turnLock = (function()
    local activeLocks = {}
    local utilMod, utilLoaded = nil, false
    local slMod, slLoaded = nil, false
    local repairToken = 0

    local CUTSCENE_ANIM_IDS = {
        ["101736016625776"] = true, -- Slasher GashingWound grab (killer)
        ["109845134167647"] = true, -- Slasher GashingWound grab (victim)
        ["129546372182752"] = true, -- Slasher Execution (killer)
        ["71908227364423"] = true,  -- Slasher Execution (victim)
        ["73797519945529"] = true,  -- Slasher Intro
        ["83786820541907"] = true,  -- Slasher Victory
    }

    local function getUtil()
        if not utilLoaded then
            utilLoaded = true
            local mods = ReplicatedStorage:FindFirstChild("Modules")
            local utils = mods and mods:FindFirstChild("Utilities")
            local u = utils and utils:FindFirstChild("Util")
            if u and u:IsA("ModuleScript") then
                local ok, mod = safeRequire(u)
                if ok and type(mod) == "table" then
                    utilMod = mod
                end
            end
        end
        return utilMod
    end

    local function getSmoothShiftLock()
        if not slLoaded then
            slLoaded = true
            local sys = ReplicatedStorage:FindFirstChild("Systems")
            local pl = sys and sys:FindFirstChild("Player")
            local gm = pl and pl:FindFirstChild("Game")
            local sl = gm and gm:FindFirstChild("SmoothShiftLock")
            if sl and sl:IsA("ModuleScript") then
                local ok, mod = safeRequire(sl)
                if ok and type(mod) == "table" then
                    slMod = mod
                end
            end
        end
        return slMod
    end

    local function hasUtilStackEntry(character, attrName)
        local u = getUtil()
        if not u or not character or type(debug) ~= "table" or type(debug.getupvalues) ~= "function" then
            return false
        end
        local ok, ups = pcall(debug.getupvalues, u.GiveStackableAttribute)
        if not ok or type(ups) ~= "table" then
            return false
        end
        for _, v in pairs(ups) do
            if type(v) == "table" and v ~= u then
                local perChar = v[character]
                local perAttr = type(perChar) == "table" and perChar[attrName] or nil
                if type(perAttr) == "table" and next(perAttr) ~= nil then
                    return true
                end
            end
        end
        return false
    end

    local function isInCutsceneOrGrab(character)
        local hum = character and character:FindFirstChildOfClass("Humanoid")
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        if not animator then
            return false
        end
        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
            if track.IsPlaying and track.Animation then
                local rawId = tostring(track.Animation.AnimationId or "")
                local numId = string.match(rawId, "(%d+)")
                if numId and CUTSCENE_ANIM_IDS[numId] then
                    return true
                end
                local name = string.lower(tostring(track.Animation.Name or track.Name or ""))
                if string.find(name, "execution", 1, true)
                    or string.find(name, "intro", 1, true)
                    or string.find(name, "victory", 1, true)
                    or (string.find(name, "gashingwound", 1, true) and not string.find(name, "start", 1, true)) then
                    return true
                end
            end
        end
        return false
    end

    local function repairIfStuck(character)
        if next(activeLocks) ~= nil then
            return
        end
        local ch = character or LocalPlayer.Character
        if not ch or not ch.Parent then
            return
        end
        local parentName = ch.Parent.Name
        if parentName ~= "Killers" and parentName ~= "Survivors" then
            return
        end
        local hum = ch:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then
            return
        end
        if isInCutsceneOrGrab(ch) or ch:GetAttribute("Ragdolling") == true then
            return
        end

        local sl = getSmoothShiftLock()
        local dslm = ch:GetAttribute("DisableShiftLockMovement")
        if dslm ~= nil and ch:GetAttribute("Frozen") == nil and ch:GetAttribute("Stunned") ~= true then
            if typeof(dslm) == "boolean" or not hasUtilStackEntry(ch, "DisableShiftLockMovement") then
                pcall(function()
                    ch:SetAttribute("DisableShiftLockMovement", nil)
                end)
            end
        end

        local slEnabled = type(sl) == "table" and sl.Enabled == true
        local expectedAutoRotate = not slEnabled
        if hum.AutoRotate ~= expectedAutoRotate then
            pcall(function()
                hum.AutoRotate = expectedAutoRotate
            end)
        end

        if LocalPlayer:GetAttribute("MatchState") == "Playing" and LocalPlayer:GetAttribute("IntroSequenceComplete") ~= false then
            local cam = workspace.CurrentCamera
            if cam and ch:GetAttribute("DisableShiftLock") ~= true then
                if cam.CameraType == Enum.CameraType.Scriptable then
                    pcall(function()
                        cam.CameraType = Enum.CameraType.Custom
                    end)
                end
                if cam.CameraSubject ~= hum then
                    pcall(function()
                        cam.CameraSubject = hum
                    end)
                end
            end
            pcall(function()
                local uis = game:GetService("UserInputService")
                if not slEnabled and uis.MouseBehavior == Enum.MouseBehavior.LockCenter then
                    uis.MouseBehavior = Enum.MouseBehavior.Default
                elseif slEnabled and type(sl._updateMouseState) == "function" then
                    sl:_updateMouseState()
                end
            end)
        end
    end

    local api = {}

    function api.apply(lockKey, character, myHum)
        if not lockKey then
            return
        end
        local now = os.clock()
        local entry = activeLocks[lockKey]
        if entry and entry.Char and entry.Char ~= character then
            local u = getUtil()
            if u and type(u.RemoveStackableAttribute) == "function" then
                pcall(function()
                    u:RemoveStackableAttribute(entry.Char, "DisableShiftLockMovement", lockKey)
                end)
            end
            entry = nil
        end

        if myHum and myHum.Parent then
            pcall(function()
                myHum.AutoRotate = false
            end)
        end

        local needRefresh = (entry == nil) or (now - (entry.LastAttrRefresh or 0)) >= 0.35
        if character and character.Parent and needRefresh then
            local u = getUtil()
            if u and type(u.GiveStackableAttribute) == "function" then
                if character:GetAttribute("DisableShiftLockMovement") == true and not hasUtilStackEntry(character, "DisableShiftLockMovement") then
                    pcall(function()
                        character:SetAttribute("DisableShiftLockMovement", nil)
                    end)
                end
                pcall(function()
                    u:GiveStackableAttribute(character, "DisableShiftLockMovement", lockKey, 1.0)
                end)
            elseif character:GetAttribute("DisableShiftLockMovement") == nil then
                pcall(function()
                    character:SetAttribute("DisableShiftLockMovement", true)
                end)
            end
        end

        activeLocks[lockKey] = {
            Char = character,
            Hum = myHum,
            LastAttrRefresh = if needRefresh then now else (entry and entry.LastAttrRefresh or now),
        }
    end

    function api.release(lockKey)
        local entry = activeLocks[lockKey]
        activeLocks[lockKey] = nil
        if entry and entry.Char and entry.Char.Parent then
            local u = getUtil()
            if u and type(u.RemoveStackableAttribute) == "function" then
                pcall(function()
                    u:RemoveStackableAttribute(entry.Char, "DisableShiftLockMovement", lockKey)
                end)
            elseif entry.Char:GetAttribute("DisableShiftLockMovement") == true then
                pcall(function()
                    entry.Char:SetAttribute("DisableShiftLockMovement", nil)
                end)
            end
        end

        if next(activeLocks) == nil then
            local ch = (entry and entry.Char and entry.Char.Parent) and entry.Char or LocalPlayer.Character
            local hum = (entry and entry.Hum and entry.Hum.Parent) and entry.Hum or (ch and ch:FindFirstChildOfClass("Humanoid"))
            local sl = getSmoothShiftLock()
            if hum and hum.Parent then
                local slEnabled = type(sl) == "table" and sl.Enabled == true
                pcall(function()
                    hum.AutoRotate = not slEnabled
                end)
            end
            repairToken += 1
            local tok = repairToken
            local myGen = executionGeneration
            for _, delaySec in ipairs({ 0.25, 0.75 }) do
                task.delay(delaySec, function()
                    if genv.__ForsakenToolkitGeneration ~= myGen or repairToken ~= tok then
                        return
                    end
                    repairIfStuck(ch)
                end)
            end
        end
    end

    function api.releaseAll()
        local keys = {}
        for k in pairs(activeLocks) do
            table.insert(keys, k)
        end
        for _, k in ipairs(keys) do
            api.release(k)
        end
    end

    api.repairIfStuck = repairIfStuck

    ToolkitState.onCleanup(function()
        api.releaseAll()
    end)

    task.defer(function()
        if genv.__ForsakenToolkitGeneration == executionGeneration then
            repairIfStuck(LocalPlayer.Character)
        end
    end)

    return api
end)()

local currentGUIKeybind = Settings.GUIKeybind
local initialToggleKey = Enum.KeyCode.RightControl
pcall(function()
    initialToggleKey = Enum.KeyCode[currentGUIKeybind] or initialToggleKey
end)

Library.ForceCheckbox = false
Library.ShowToggleFrameInKeybinds = true

local Window = Library:CreateWindow({
    Title = "Forsaken Toolkit",
    Footer = "Killers • Survivors • Skins • Config",
    NotifySide = "Right",
    ShowCustomCursor = false,
    Center = true,
    AutoShow = true,
    Resizable = true,
    ToggleKeybind = initialToggleKey,
})

local function notify(title, description, duration)
    runElevated(function()
        if not Library.Unloaded then
            Library:Notify({
                Title = title,
                Description = description,
                Time = duration or 2.2,
            })
        end
    end)
end

local function setElementVisible(element, visible)
    if not element then
        return
    end
    runElevated(function()
        if type(element.SetVisible) == "function" then
            element:SetVisible(visible)
        end
    end)
end

local Tabs = {
    Killers = Window:AddTab("Killers", "swords"),
    Survivors = Window:AddTab("Survivors", "shield"),
    Visuals = Window:AddTab("Visuals", "eye"),
    Skins = Window:AddTab("Skins", "user"),
    Recommendations = Window:AddTab("Recommendations", "star"),
    Config = Window:AddTab("Config", "settings"),
}

-- Killers Tab: Left = Anti Block, Right = Killer Auto Parry
local AntiBlockGroup = Tabs.Killers:AddLeftGroupbox("Anti Block", "shield-ban")

AntiBlockGroup:AddToggle("AntiBlockToggle", {
    Text = "Anti Block",
    Tooltip = "Cancels your M1 before it is sent when a nearby Guest is blocking.",
    Default = Settings.AntiBlock,
    Callback = function(value)
        Settings.AntiBlock = value
        saveSettingsToDisk(false)
    end,
})

AntiBlockGroup:AddSlider("AntiBlockRangeSlider", {
    Text = "Anti Block Range",
    Tooltip = "Maximum Guest distance in studs. The Guest must also be in front of you.",
    Default = Settings.AntiBlockRange,
    Min = 6,
    Max = 20,
    Rounding = 0,
    Suffix = " studs",
    Callback = function(value)
        Settings.AntiBlockRange = math.clamp(math.round(value), 6, 20)
        saveSettingsToDisk(false)
    end,
})

local GashingWoundGroup = Tabs.Killers:AddLeftGroupbox("Slasher Gashing Wound Parry", "swords")

do
    local gwParryToggle = GashingWoundGroup:AddToggle("GashingWoundParryToggle", {
        Text = "Master Enable",
        Tooltip = "Master toggle for Slasher Gashing Wound parries. Click the bind chip to set a keybind.",
        Default = Settings.GashingWoundParry,
        Callback = function(value)
            Settings.GashingWoundParry = value
            gwHud.Update()
            saveSettingsToDisk(false)
        end,
    })

    gwParryToggle:AddKeyPicker("GashingWoundKeybind", {
        Default = Settings.GashingWoundKeybind,
        SyncToggleState = true,
        Mode = "Toggle",
        NoUI = true,
        Text = "Gashing Wound Parry",
        ChangedCallback = function(newKey)
            local keyStr = "None"
            if Options and Options.GashingWoundKeybind and gwHud.isValidKeyPicker(Options.GashingWoundKeybind.Value) then
                keyStr = Options.GashingWoundKeybind.Value
            elseif typeof(newKey) == "EnumItem" then
                if newKey.EnumType == Enum.KeyCode then
                    keyStr = newKey.Name
                elseif newKey == Enum.UserInputType.MouseButton1 then
                    keyStr = "MB1"
                elseif newKey == Enum.UserInputType.MouseButton2 then
                    keyStr = "MB2"
                elseif newKey == Enum.UserInputType.MouseButton3 then
                    keyStr = "MB3"
                end
            end
            Settings.GashingWoundKeybind = keyStr
            gwHud.Update()
            saveSettingsToDisk(false)
        end,
    })

    -- Sync Obsidian KeyPicker.Toggled with the loaded toggle state on startup
    gwParryToggle:SetValue(Settings.GashingWoundParry == true)
end

local isSyncingGWEditor = false
local function getEditingGWProfile()
    local name = Settings.SelectedGashingWoundTarget
    if type(Settings.GashingWoundProfiles[name]) ~= "table" then
        Settings.GashingWoundProfiles[name] = cloneDefaultGashingWoundProfile(name)
    end
    return Settings.GashingWoundProfiles[name], name
end

local gwUi = {}

local function syncGWEditorControls()
    local prof, name = getEditingGWProfile()
    local isTwoTime = name == "Two Time"
    local isGuest = name == "Guest"
    local isVeeronica = name == "Veeronica"
    isSyncingGWEditor = true
    runElevated(function()
        if gwUi.EditorLabel then
            gwUi.EditorLabel:SetText("Editing: " .. name)
        end
        if gwUi.TargetEnableToggle then
            gwUi.TargetEnableToggle:SetValue(prof.Enabled == true)
        end
        if gwUi.StandRangeSlider then
            if isTwoTime then
                gwUi.StandRangeSlider:SetValue(math.clamp(tonumber(prof.StandingRange) or 12, 4, 30))
            end
            setElementVisible(gwUi.StandRangeSlider, isTwoTime)
        end
        if gwUi.CrouchRangeSlider then
            if isTwoTime then
                gwUi.CrouchRangeSlider:SetValue(math.clamp(tonumber(prof.CrouchRange) or 28, 10, 35))
            end
            setElementVisible(gwUi.CrouchRangeSlider, isTwoTime)
        end
        if gwUi.TwoTimeWalkSpeedSlider then
            if isTwoTime then
                gwUi.TwoTimeWalkSpeedSlider:SetValue(math.clamp((tonumber(prof.WalkMoveSpeed) or 9), 0, 20))
            end
            setElementVisible(gwUi.TwoTimeWalkSpeedSlider, isTwoTime)
        end
        if gwUi.TwoTimeRunSpeedSlider then
            if isTwoTime then
                gwUi.TwoTimeRunSpeedSlider:SetValue(math.clamp((tonumber(prof.RunMoveSpeed) or 28), 0, 35))
            end
            setElementVisible(gwUi.TwoTimeRunSpeedSlider, isTwoTime)
        end
        if gwUi.TwoTimeMinMoveDistSlider then
            if isTwoTime then
                gwUi.TwoTimeMinMoveDistSlider:SetValue(math.clamp((tonumber(prof.MinMoveDistance) or 6), 0, 30))
            end
            setElementVisible(gwUi.TwoTimeMinMoveDistSlider, isTwoTime)
        end
        if gwUi.TwoTimeMaxMoveDistSlider then
            if isTwoTime then
                gwUi.TwoTimeMaxMoveDistSlider:SetValue(math.clamp((tonumber(prof.MaxMoveDistance) or 8), 0, 20))
            end
            setElementVisible(gwUi.TwoTimeMaxMoveDistSlider, isTwoTime)
        end
        if gwUi.GuestMinChargeRangeSlider then
            if isGuest then
                gwUi.GuestMinChargeRangeSlider:SetValue(math.clamp(tonumber(prof.MinChargeRange) or 18, 0, 30))
            end
            setElementVisible(gwUi.GuestMinChargeRangeSlider, isGuest)
        end
        if gwUi.GuestChargeRangeSlider then
            if isGuest then
                gwUi.GuestChargeRangeSlider:SetValue(math.clamp(tonumber(prof.ChargeRange) or 24, 6, 45))
            end
            setElementVisible(gwUi.GuestChargeRangeSlider, isGuest)
        end
        if gwUi.GuestParryPunchToggle then
            if isGuest then
                gwUi.GuestParryPunchToggle:SetValue(prof.ParryPunch ~= false)
            end
            setElementVisible(gwUi.GuestParryPunchToggle, isGuest)
        end
        if gwUi.GuestPunchRangeSlider then
            if isGuest then
                gwUi.GuestPunchRangeSlider:SetValue(math.clamp(tonumber(prof.PunchRange) or 16, 6, 30))
            end
            setElementVisible(gwUi.GuestPunchRangeSlider, isGuest)
        end
        if gwUi.GuestPunchAntiKBToggle then
            if isGuest then
                gwUi.GuestPunchAntiKBToggle:SetValue(prof.PunchAntiKnockback ~= false)
            end
            setElementVisible(gwUi.GuestPunchAntiKBToggle, isGuest)
        end
        if gwUi.GuestPunchKBKeepSlider then
            if isGuest then
                gwUi.GuestPunchKBKeepSlider:SetValue(math.clamp(tonumber(prof.PunchKnockbackKeep) or 27, 0, 100))
            end
            setElementVisible(gwUi.GuestPunchKBKeepSlider, isGuest)
        end
        if gwUi.VeeMinBumpRangeSlider then
            if isVeeronica then
                gwUi.VeeMinBumpRangeSlider:SetValue(math.clamp(tonumber(prof.MinBumpRange) or 5, 0, 20))
            end
            setElementVisible(gwUi.VeeMinBumpRangeSlider, isVeeronica)
        end
        if gwUi.VeeBumpRangeSlider then
            if isVeeronica then
                gwUi.VeeBumpRangeSlider:SetValue(math.clamp(tonumber(prof.BumpRange) or 10, 6, 35))
            end
            setElementVisible(gwUi.VeeBumpRangeSlider, isVeeronica)
        end
        if gwUi.VeeAntiBumpToggle then
            if isVeeronica then
                gwUi.VeeAntiBumpToggle:SetValue(prof.AntiBump ~= false)
            end
            setElementVisible(gwUi.VeeAntiBumpToggle, isVeeronica)
        end
        if gwUi.VeeKBKeepSlider then
            if isVeeronica then
                gwUi.VeeKBKeepSlider:SetValue(math.clamp(tonumber(prof.KnockbackKeep) or 27, 0, 100))
            end
            setElementVisible(gwUi.VeeKBKeepSlider, isVeeronica)
        end
        if gwUi.VeeTeleportToggle then
            if isVeeronica then
                gwUi.VeeTeleportToggle:SetValue(prof.TeleportToTarget == true)
            end
            setElementVisible(gwUi.VeeTeleportToggle, isVeeronica)
        end
        if gwUi.TurnSpeedSlider then
            gwUi.TurnSpeedSlider:SetValue(math.clamp(tonumber(prof.TurnSpeed) or 80, 1, 100))
        end
    end)
    isSyncingGWEditor = false
end

GashingWoundGroup:AddDropdown("EditGashingWoundTargetDropdown", {
    Values = GASHING_WOUND_TARGET_OPTIONS,
    Default = Settings.SelectedGashingWoundTarget,
    Multi = false,
    Text = "Edit Target",
    Tooltip = "Select a survivor target to enable or customize its Gashing Wound parry.",
    Callback = function(selected)
        if type(selected) == "string" and DEFAULT_GASHING_WOUND_PROFILES[selected] then
            Settings.SelectedGashingWoundTarget = selected
            syncGWEditorControls()
            saveSettingsToDisk(false)
        end
    end,
})

GashingWoundGroup:AddDivider()

do
    local initialGWProf, initialGWName = getEditingGWProfile()
    gwUi.EditorLabel = GashingWoundGroup:AddLabel("Editing: " .. initialGWName)

    gwUi.TargetEnableToggle = GashingWoundGroup:AddToggle("GashingWoundTargetEnabled", {
        Text = "Enable Parry for Target",
        Tooltip = "Enable or disable Gashing Wound parry for the selected survivor.",
        Default = initialGWProf.Enabled == true,
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof = getEditingGWProfile()
            prof.Enabled = value
            saveSettingsToDisk(false)
        end,
    })

    gwUi.StandRangeSlider = GashingWoundGroup:AddSlider("GashingWoundRangeSlider", {
        Text = "Standing Stab Range",
        Tooltip = "Maximum distance for normal standing Two Time backstabs.",
        Default = math.clamp(tonumber(initialGWProf.StandingRange) or 12, 4, 30),
        Min = 4,
        Max = 30,
        Rounding = 0,
        Suffix = " studs",
        Visible = initialGWName == "Two Time",
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof, name = getEditingGWProfile()
            if name == "Two Time" then
                prof.StandingRange = math.clamp(math.round(value), 4, 30)
                saveSettingsToDisk(false)
            end
        end,
    })

    gwUi.CrouchRangeSlider = GashingWoundGroup:AddSlider("GashingWoundCrouchRangeSlider", {
        Text = "Crouch Stab Range",
        Tooltip = "Reaction distance for Two Time crouch-stabs (crouch lunge travels up to ~29 studs at 110 speed).",
        Default = math.clamp(tonumber(initialGWProf.CrouchRange) or 28, 10, 35),
        Min = 10,
        Max = 35,
        Rounding = 0,
        Suffix = " studs",
        Visible = initialGWName == "Two Time",
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof, name = getEditingGWProfile()
            if name == "Two Time" then
                prof.CrouchRange = math.clamp(math.round(value), 10, 35)
                saveSettingsToDisk(false)
            end
        end,
    })

    gwUi.TwoTimeWalkSpeedSlider = GashingWoundGroup:AddSlider("GashingWoundTwoTimeWalkSpeedSlider", {
        Text = "Walk Speed",
        Tooltip = "Forward movement speed toward Two Time when Slasher activates Gashing Wound while walking (0 disables).",
        Default = math.clamp(tonumber(initialGWProf.WalkMoveSpeed) or 9, 0, 20),
        Min = 0,
        Max = 20,
        Rounding = 0,
        Suffix = " sp",
        Visible = initialGWName == "Two Time",
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof, name = getEditingGWProfile()
            if name == "Two Time" then
                prof.WalkMoveSpeed = math.clamp(math.round(value), 0, 20)
                saveSettingsToDisk(false)
            end
        end,
    })

    gwUi.TwoTimeRunSpeedSlider = GashingWoundGroup:AddSlider("GashingWoundTwoTimeRunSpeedSlider", {
        Text = "Run Speed",
        Tooltip = "Forward movement speed toward Two Time when Slasher activates Gashing Wound while sprinting (0 disables).",
        Default = math.clamp(tonumber(initialGWProf.RunMoveSpeed) or 28, 0, 35),
        Min = 0,
        Max = 35,
        Rounding = 0,
        Suffix = " sp",
        Visible = initialGWName == "Two Time",
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof, name = getEditingGWProfile()
            if name == "Two Time" then
                prof.RunMoveSpeed = math.clamp(math.round(value), 0, 35)
                saveSettingsToDisk(false)
            end
        end,
    })

    gwUi.TwoTimeMinMoveDistSlider = GashingWoundGroup:AddSlider("GashingWoundTwoTimeMinMoveDistSlider", {
        Text = "Min Move Distance",
        Tooltip = "Do not move Slasher when Two Time starts within this distance (stationary Gashing Wound reaches ~6.2 studs; raise higher if Two Time lunges in from afar).",
        Default = math.clamp(tonumber(initialGWProf.MinMoveDistance) or 6, 0, 30),
        Min = 0,
        Max = 30,
        Rounding = 0,
        Suffix = " studs",
        Visible = initialGWName == "Two Time",
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof, name = getEditingGWProfile()
            if name == "Two Time" then
                prof.MinMoveDistance = math.clamp(math.round(value), 0, 30)
                saveSettingsToDisk(false)
            end
        end,
    })

    gwUi.TwoTimeMaxMoveDistSlider = GashingWoundGroup:AddSlider("GashingWoundTwoTimeMaxMoveDistSlider", {
        Text = "Max Move Distance",
        Tooltip = "Maximum distance Slasher will move toward Two Time during Gashing Wound startup (0 disables movement).",
        Default = math.clamp(tonumber(initialGWProf.MaxMoveDistance) or 8, 0, 20),
        Min = 0,
        Max = 20,
        Rounding = 0,
        Suffix = " studs",
        Visible = initialGWName == "Two Time",
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof, name = getEditingGWProfile()
            if name == "Two Time" then
                prof.MaxMoveDistance = math.clamp(math.round(value), 0, 20)
                saveSettingsToDisk(false)
            end
        end,
    })

    gwUi.GuestMinChargeRangeSlider = GashingWoundGroup:AddSlider("GashingWoundGuestMinChargeRangeSlider", {
        Text = "Min Charge Distance",
        Tooltip = "Skip Gashing Wound if Guest starts charging closer than this distance (too close to beat Charge push).",
        Default = math.clamp(tonumber(initialGWProf.MinChargeRange) or 18, 0, 30),
        Min = 0,
        Max = 30,
        Rounding = 0,
        Suffix = " studs",
        Visible = initialGWName == "Guest",
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof, name = getEditingGWProfile()
            if name == "Guest" then
                prof.MinChargeRange = math.clamp(math.round(value), 0, 30)
                saveSettingsToDisk(false)
            end
        end,
    })

    gwUi.GuestChargeRangeSlider = GashingWoundGroup:AddSlider("GashingWoundGuestChargeRangeSlider", {
        Text = "Max Charge Distance (360°)",
        Tooltip = "Triggers Gashing Wound from any direction when Guest charges between Min and Max distance.",
        Default = math.clamp(tonumber(initialGWProf.ChargeRange) or 24, 6, 45),
        Min = 6,
        Max = 45,
        Rounding = 0,
        Suffix = " studs",
        Visible = initialGWName == "Guest",
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof, name = getEditingGWProfile()
            if name == "Guest" then
                prof.ChargeRange = math.clamp(math.round(value), 6, 45)
                saveSettingsToDisk(false)
            end
        end,
    })

    gwUi.GuestParryPunchToggle = GashingWoundGroup:AddToggle("GashingWoundGuestParryPunchToggle", {
        Text = "Parry Guest Punch",
        Tooltip = "Turns toward Guest 1337 and fires Gashing Wound when he starts a Punch or Parry Punch within Punch Parry Range.",
        Default = initialGWProf.ParryPunch ~= false,
        Visible = initialGWName == "Guest",
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof, name = getEditingGWProfile()
            if name == "Guest" then
                prof.ParryPunch = value
                saveSettingsToDisk(false)
            end
        end,
    })

    gwUi.GuestPunchRangeSlider = GashingWoundGroup:AddSlider("GashingWoundGuestPunchRangeSlider", {
        Text = "Punch Parry Range",
        Tooltip = "Maximum distance to Gashing Wound a Guest 1337 winding up a Punch or Parry Punch.",
        Default = math.clamp(tonumber(initialGWProf.PunchRange) or 16, 6, 30),
        Min = 6,
        Max = 30,
        Rounding = 0,
        Suffix = " studs",
        Visible = initialGWName == "Guest",
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof, name = getEditingGWProfile()
            if name == "Guest" then
                prof.PunchRange = math.clamp(math.round(value), 6, 30)
                saveSettingsToDisk(false)
            end
        end,
    })

    gwUi.GuestPunchAntiKBToggle = GashingWoundGroup:AddToggle("GashingWoundGuestPunchAntiKBToggle", {
        Text = "Subtle Knockback Reduction",
        Tooltip = "Scales Guest 1337 Punch / Parry Punch knockback using Knockback Kept (%) so a corner punch cannot push Slasher out of Gashing Wound range (works even if Gashing Wound Parry is OFF).",
        Default = initialGWProf.PunchAntiKnockback ~= false,
        Visible = initialGWName == "Guest",
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof, name = getEditingGWProfile()
            if name == "Guest" then
                prof.PunchAntiKnockback = value
                saveSettingsToDisk(false)
            end
        end,
    })

    gwUi.GuestPunchKBKeepSlider = GashingWoundGroup:AddSlider("GashingWoundGuestPunchKBKeepSlider", {
        Text = "Knockback Kept",
        Tooltip = "How much Guest Punch knockback Slasher still takes when Subtle Knockback Reduction is ON (0% = none, 27% = default subtle slide, 100% = full).",
        Default = math.clamp(tonumber(initialGWProf.PunchKnockbackKeep) or 27, 0, 100),
        Min = 0,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
        Visible = initialGWName == "Guest",
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof, name = getEditingGWProfile()
            if name == "Guest" then
                prof.PunchKnockbackKeep = math.clamp(math.round(value), 0, 100)
                saveSettingsToDisk(false)
            end
        end,
    })

    gwUi.VeeMinBumpRangeSlider = GashingWoundGroup:AddSlider("GashingWoundVeeMinBumpRangeSlider", {
        Text = "Min Bump / Phase Distance",
        Tooltip = "Skip Gashing Wound if Veeronica is closer than this distance (prevents whiffing when chasing her from behind as she starts Skate).",
        Default = math.clamp(tonumber(initialGWProf.MinBumpRange) or 5, 0, 20),
        Min = 0,
        Max = 20,
        Rounding = 0,
        Suffix = " studs",
        Visible = initialGWName == "Veeronica",
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof, name = getEditingGWProfile()
            if name == "Veeronica" then
                prof.MinBumpRange = math.clamp(math.round(value), 0, 20)
                saveSettingsToDisk(false)
            end
        end,
    })

    gwUi.VeeBumpRangeSlider = GashingWoundGroup:AddSlider("GashingWoundVeeBumpRangeSlider", {
        Text = "Bump / Phase Range",
        Tooltip = "Maximum distance to Gashing Wound a skating Veeronica coming in to bump or phase you.",
        Default = math.clamp(tonumber(initialGWProf.BumpRange) or 10, 6, 35),
        Min = 6,
        Max = 35,
        Rounding = 0,
        Suffix = " studs",
        Visible = initialGWName == "Veeronica",
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof, name = getEditingGWProfile()
            if name == "Veeronica" then
                prof.BumpRange = math.clamp(math.round(value), 6, 35)
                saveSettingsToDisk(false)
            end
        end,
    })

    gwUi.VeeAntiBumpToggle = GashingWoundGroup:AddToggle("GashingWoundVeeAntiBumpToggle", {
        Text = "Subtle Knockback Reduction",
        Tooltip = "Scales Veeronica Bumper knockback using Knockback Kept (%) during Gashing Wound so you still visibly slide back without getting launched out of grab range.",
        Default = initialGWProf.AntiBump ~= false,
        Visible = initialGWName == "Veeronica",
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof, name = getEditingGWProfile()
            if name == "Veeronica" then
                prof.AntiBump = value
                saveSettingsToDisk(false)
            end
        end,
    })

    gwUi.VeeKBKeepSlider = GashingWoundGroup:AddSlider("GashingWoundVeeKBKeepSlider", {
        Text = "Knockback Kept",
        Tooltip = "How much Bumper knockback you still take when Subtle Knockback Reduction is ON (0% = none, 27% = default subtle slide, 100% = full).",
        Default = math.clamp(tonumber(initialGWProf.KnockbackKeep) or 27, 0, 100),
        Min = 0,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
        Visible = initialGWName == "Veeronica",
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof, name = getEditingGWProfile()
            if name == "Veeronica" then
                prof.KnockbackKeep = math.clamp(math.round(value), 0, 100)
                saveSettingsToDisk(false)
            end
        end,
    })

    gwUi.VeeTeleportToggle = GashingWoundGroup:AddToggle("GashingWoundVeeTeleportToggle", {
        Text = "Teleport to Veeronica",
        Tooltip = "Moves Slasher close (~3 studs) into Gashing Wound range if Veeronica bumps or phases past you.",
        Default = initialGWProf.TeleportToTarget == true,
        Visible = initialGWName == "Veeronica",
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof, name = getEditingGWProfile()
            if name == "Veeronica" then
                prof.TeleportToTarget = value
                saveSettingsToDisk(false)
            end
        end,
    })

    gwUi.TurnSpeedSlider = GashingWoundGroup:AddSlider("GashingWoundTurnSpeedSlider", {
        Text = "Turn Speed",
        Tooltip = "1 = slow, 40 = normal Forsaken turn speed, 100 = instant snap.",
        Default = math.clamp(tonumber(initialGWProf.TurnSpeed) or 80, 1, 100),
        Min = 1,
        Max = 100,
        Rounding = 0,
        Callback = function(value)
            if isSyncingGWEditor then
                return
            end
            local prof = getEditingGWProfile()
            prof.TurnSpeed = math.clamp(math.round(value), 1, 100)
            saveSettingsToDisk(false)
        end,
    })
end

local KillerParryGroup = Tabs.Killers:AddRightGroupbox("Killer Auto Parry", "shield-alert")

KillerParryGroup:AddToggle("KillerAutoParryToggle", {
    Text = "Auto Parry (Raging Pace / 404)",
    Tooltip = "Uses RagingPace (Slasher) or 404Error (JohnDoe) on nearby survivor stuns.",
    Default = Settings.KillerAutoParry,
    Callback = function(value)
        Settings.KillerAutoParry = value
        saveSettingsToDisk(false)
    end,
})

KillerParryGroup:AddSlider("KillerAutoParryRangeSlider", {
    Text = "Auto Parry Range",
    Tooltip = "Detection distance for melee stuns (Chance gun checks up to 75 studs with LOS).",
    Default = Settings.KillerAutoParryRange,
    Min = 8,
    Max = 35,
    Rounding = 0,
    Suffix = " studs",
    Callback = function(value)
        Settings.KillerAutoParryRange = math.clamp(math.round(value), 8, 35)
        saveSettingsToDisk(false)
    end,
})

local isInitializingIgnoreDropdown = true
KillerParryGroup:AddDropdown("KillerIgnoreDropdown", {
    Values = IGNORE_SURVIVOR_OPTIONS,
    Multi = true,
    Text = "Ignore Survivors",
    Tooltip = "Selected survivors will NOT trigger Killer Auto Parry.",
    Callback = function(selected)
        if isInitializingIgnoreDropdown then
            return
        end
        if type(selected) == "table" then
            Settings.KillerAutoParryIgnore = sanitizeIgnoreList(selected)
            saveSettingsToDisk(false)
        end
    end,
})
do
    local initialIgnoreMap = {}
    for _, name in ipairs(sanitizeIgnoreList(Settings.KillerAutoParryIgnore)) do
        initialIgnoreMap[name] = true
    end
    Options.KillerIgnoreDropdown:SetValue(initialIgnoreMap)
    isInitializingIgnoreDropdown = false
end

-- Survivors Tab: Left = 1x1x1x1 Parry Editor
local SurvivorParryGroup = Tabs.Survivors:AddLeftGroupbox("1x1x1x1 Parry", "shield")

do
    local survivorParryToggle = SurvivorParryGroup:AddToggle("SurvivorParryMaster", {
        Text = "Master Enable",
        Tooltip = "Master toggle for all 1x1x1x1 Entanglement parries. Click the bind chip to set a keybind.",
        Default = Settings.SurvivorParryEnabled,
        Callback = function(value)
            Settings.SurvivorParryEnabled = value
            if noliParry.updateHuds then
                noliParry.updateHuds()
            end
            saveSettingsToDisk(false)
        end,
    })

    survivorParryToggle:AddKeyPicker("SurvivorParryKeybind", {
        Default = Settings.SurvivorParryKeybind,
        SyncToggleState = true,
        Mode = "Toggle",
        NoUI = true,
        Text = "1x1x1x1 Parry",
        ChangedCallback = function(newKey)
            local keyStr = "None"
            if Options and Options.SurvivorParryKeybind and gwHud.isValidKeyPicker(Options.SurvivorParryKeybind.Value) then
                keyStr = Options.SurvivorParryKeybind.Value
            elseif typeof(newKey) == "EnumItem" then
                if newKey.EnumType == Enum.KeyCode then
                    keyStr = newKey.Name
                elseif newKey == Enum.UserInputType.MouseButton1 then
                    keyStr = "MB1"
                elseif newKey == Enum.UserInputType.MouseButton2 then
                    keyStr = "MB2"
                elseif newKey == Enum.UserInputType.MouseButton3 then
                    keyStr = "MB3"
                end
            end
            Settings.SurvivorParryKeybind = keyStr
            if noliParry.updateHuds then
                noliParry.updateHuds()
            end
            saveSettingsToDisk(false)
        end,
    })

    survivorParryToggle:SetValue(Settings.SurvivorParryEnabled == true)
end

local isSyncingSurvivorEditor = false
local function getEditingSurvivorProfile()
    local name = Settings.SelectedParrySurvivor
    if type(Settings.SurvivorParryProfiles[name]) ~= "table" then
        Settings.SurvivorParryProfiles[name] = cloneDefaultSurvivorProfile(name)
    end
    return Settings.SurvivorParryProfiles[name], name
end

local SurvivorEditorLabel
local SurvivorProfileEnableToggle
local SurvivorMaxDistSlider
local SurvivorAutoFaceToggle
local SurvivorTurnSpeedSlider
local JaneResonanceToggle
local ChanceMinChargesSlider
local ChanceRangeNoteLabel

local function syncSurvivorEditorControls()
    local prof, name = getEditingSurvivorProfile()
    local isJane = name == "Jane Doe"
    local isChance = name == "Chance"
    local isGuest = name == "Guest"
    isSyncingSurvivorEditor = true
    runElevated(function()
        if SurvivorEditorLabel then
            SurvivorEditorLabel:SetText("Editing: " .. name)
        end
        if SurvivorProfileEnableToggle then
            SurvivorProfileEnableToggle:SetValue(prof.Enabled == true)
        end
        if SurvivorMaxDistSlider then
            if not isChance then
                SurvivorMaxDistSlider:SetValue(math.clamp(tonumber(prof.MaxDistance) or 22, 10, 40))
            end
            setElementVisible(SurvivorMaxDistSlider, not isChance)
        end
        if ChanceRangeNoteLabel then
            setElementVisible(ChanceRangeNoteLabel, isChance)
        end
        if SurvivorAutoFaceToggle then
            SurvivorAutoFaceToggle:SetValue(prof.AutoFace == true)
        end
        if SurvivorTurnSpeedSlider then
            SurvivorTurnSpeedSlider:SetValue(math.clamp(tonumber(prof.TurnSpeed) or 40, 1, 100))
        end
        if JaneResonanceToggle then
            JaneResonanceToggle:SetValue(prof.RequireResonance == true)
            setElementVisible(JaneResonanceToggle, isJane)
        end
        if ChanceMinChargesSlider then
            ChanceMinChargesSlider:SetValue(math.clamp(tonumber(prof.MinCharges) or 1, 1, 3))
            setElementVisible(ChanceMinChargesSlider, isChance)
        end
        if Toggles and Toggles.GuestUsePunch then
            if isGuest then
                Toggles.GuestUsePunch:SetValue(prof.UsePunch ~= false)
            end
            setElementVisible(Toggles.GuestUsePunch, isGuest)
        end
        if Toggles and Toggles.GuestChargeFallback then
            if isGuest then
                Toggles.GuestChargeFallback:SetValue(prof.UseChargeFallback ~= false)
            end
            setElementVisible(Toggles.GuestChargeFallback, isGuest)
        end
        if Options and Options.GuestChargeMaxDistance then
            if isGuest then
                Options.GuestChargeMaxDistance:SetValue(math.clamp(tonumber(prof.ChargeMaxDistance) or 30, 10, 50))
            end
            setElementVisible(Options.GuestChargeMaxDistance, isGuest)
        end
        if Options and Options.GuestChargeShiftLock then
            if isGuest then
                Options.GuestChargeShiftLock:SetValue(math.clamp(tonumber(prof.ChargeShiftLockDuration) or 0.75, 0.10, 1.75))
            end
            setElementVisible(Options.GuestChargeShiftLock, isGuest)
        end
    end)
    isSyncingSurvivorEditor = false
end

SurvivorParryGroup:AddDropdown("EditSurvivorDropdown", {
    Values = SURVIVOR_PARRY_OPTIONS,
    Default = Settings.SelectedParrySurvivor,
    Multi = false,
    Text = "Edit Survivor",
    Tooltip = "Select a survivor to enable or customize its counter settings.",
    Callback = function(selected)
        if type(selected) == "string" and DEFAULT_SURVIVOR_PARRY_PROFILES[selected] then
            Settings.SelectedParrySurvivor = selected
            syncSurvivorEditorControls()
            saveSettingsToDisk(false)
        end
    end,
})

SurvivorParryGroup:AddDivider()

local initialEditProfile, initialEditName = getEditingSurvivorProfile()

SurvivorEditorLabel = SurvivorParryGroup:AddLabel("Editing: " .. initialEditName)

SurvivorProfileEnableToggle = SurvivorParryGroup:AddToggle("SurvivorProfileEnabled", {
    Text = "Enable Counter for Survivor",
    Tooltip = "Enable or disable automatic Entanglement countering for the selected survivor.",
    Default = initialEditProfile.Enabled == true,
    Callback = function(value)
        if isSyncingSurvivorEditor then
            return
        end
        local prof = getEditingSurvivorProfile()
        prof.Enabled = value
        if noliParry.updateHuds then
            noliParry.updateHuds()
        end
        saveSettingsToDisk(false)
    end,
})

SurvivorMaxDistSlider = SurvivorParryGroup:AddSlider("SurvivorMaxDistance", {
    Text = "Entanglement Max Distance",
    Tooltip = "Only counter when 1x1x1x1 is within this distance (melee survivors).",
    Default = math.clamp(tonumber(initialEditProfile.MaxDistance) or 22, 10, 40),
    Min = 10,
    Max = 40,
    Rounding = 0,
    Suffix = " studs",
    Visible = initialEditName ~= "Chance",
    Callback = function(value)
        if isSyncingSurvivorEditor then
            return
        end
        local prof, name = getEditingSurvivorProfile()
        if name ~= "Chance" then
            prof.MaxDistance = math.clamp(math.round(value), 10, 40)
            saveSettingsToDisk(false)
        end
    end,
})

ChanceRangeNoteLabel = SurvivorParryGroup:AddLabel(
    "Chance shoots across full 90-stud gun range (distance unrestricted) and tracks 1x1x1x1 through the 0.90s AimGun windup.",
    true
)
setElementVisible(ChanceRangeNoteLabel, initialEditName == "Chance")

SurvivorAutoFaceToggle = SurvivorParryGroup:AddToggle("SurvivorAutoFace", {
    Text = "Auto Face / Track Killer",
    Tooltip = "Tracks 1x1x1x1 horizontally during ability windup so your swing or shot stays locked on.",
    Default = initialEditProfile.AutoFace == true,
    Callback = function(value)
        if isSyncingSurvivorEditor then
            return
        end
        local prof = getEditingSurvivorProfile()
        prof.AutoFace = value
        saveSettingsToDisk(false)
    end,
})

SurvivorTurnSpeedSlider = SurvivorParryGroup:AddSlider("SurvivorTurnSpeed", {
    Text = "Turn Speed",
    Tooltip = "1 = slow, 40 = normal Forsaken turn speed, 100 = instant snap.",
    Default = math.clamp(tonumber(initialEditProfile.TurnSpeed) or 40, 1, 100),
    Min = 1,
    Max = 100,
    Rounding = 0,
    Callback = function(value)
        if isSyncingSurvivorEditor then
            return
        end
        local prof = getEditingSurvivorProfile()
        prof.TurnSpeed = math.clamp(math.round(value), 1, 100)
        saveSettingsToDisk(false)
    end,
})

JaneResonanceToggle = SurvivorParryGroup:AddToggle("JaneRequireResonance", {
    Text = "Require Resonance (Jane Doe)",
    Tooltip = "Off: counters even without Resonance (Helpless + Slowness II stops Slash). On: only counters when 1x1x1x1 has Resonance.",
    Default = initialEditProfile.RequireResonance == true,
    Visible = initialEditName == "Jane Doe",
    Callback = function(value)
        if isSyncingSurvivorEditor then
            return
        end
        local prof, name = getEditingSurvivorProfile()
        if name == "Jane Doe" then
            prof.RequireResonance = value
            saveSettingsToDisk(false)
        end
    end,
})

ChanceMinChargesSlider = SurvivorParryGroup:AddSlider("ChanceMinCharges", {
    Text = "Min Gun Charges (Chance)",
    Tooltip = "Minimum Coin Flip charges required before Chance fires One Shot.",
    Default = math.clamp(tonumber(initialEditProfile.MinCharges) or 1, 1, 3),
    Min = 1,
    Max = 3,
    Rounding = 0,
    Visible = initialEditName == "Chance",
    Callback = function(value)
        if isSyncingSurvivorEditor then
            return
        end
        local prof, name = getEditingSurvivorProfile()
        if name == "Chance" then
            prof.MinCharges = math.clamp(math.round(value), 1, 3)
            saveSettingsToDisk(false)
        end
    end,
})

SurvivorParryGroup:AddToggle("GuestUsePunch", {
    Text = "Use Punch (Guest)",
    Tooltip = "Uses Punch to stun 1x1x1x1 on Entanglement when a Punch charge is ready (no keybind).",
    Default = initialEditProfile.UsePunch ~= false,
    Visible = initialEditName == "Guest",
    Callback = function(value)
        if isSyncingSurvivorEditor then
            return
        end
        local prof, name = getEditingSurvivorProfile()
        if name == "Guest" then
            prof.UsePunch = value
            if noliParry.updateHuds then
                noliParry.updateHuds()
            end
            saveSettingsToDisk(false)
        end
    end,
})

SurvivorParryGroup:AddToggle("GuestChargeFallback", {
    Text = "Use Charge Fallback (Guest)",
    Tooltip = "Uses Charge to knock 1x1x1x1 away when Punch is on cooldown, has no charge, or Use Punch is OFF (no keybind).",
    Default = initialEditProfile.UseChargeFallback ~= false,
    Visible = initialEditName == "Guest",
    Callback = function(value)
        if isSyncingSurvivorEditor then
            return
        end
        local prof, name = getEditingSurvivorProfile()
        if name == "Guest" then
            prof.UseChargeFallback = value
            if noliParry.updateHuds then
                noliParry.updateHuds()
            end
            saveSettingsToDisk(false)
        end
    end,
})

SurvivorParryGroup:AddSlider("GuestChargeMaxDistance", {
    Text = "Charge Max Distance (Guest)",
    Tooltip = "Independent maximum distance for Guest Charge fallback when Punch is on cooldown (separate from Punch Max Distance).",
    Default = math.clamp(tonumber(initialEditProfile.ChargeMaxDistance) or 30, 10, 50),
    Min = 10,
    Max = 50,
    Rounding = 0,
    Suffix = " studs",
    Visible = initialEditName == "Guest",
    Callback = function(value)
        if isSyncingSurvivorEditor then
            return
        end
        local prof, name = getEditingSurvivorProfile()
        if name == "Guest" then
            prof.ChargeMaxDistance = math.clamp(math.round(value), 10, 50)
            saveSettingsToDisk(false)
        end
    end,
})

SurvivorParryGroup:AddSlider("GuestChargeShiftLock", {
    Text = "Charge Shiftlock Hold (Guest)",
    Tooltip = "Max time Shiftlock stays paused while Guest Charges into 1x1x1x1 (still unlocks immediately after Charge hits/ends).",
    Default = math.clamp(tonumber(initialEditProfile.ChargeShiftLockDuration) or 0.75, 0.10, 1.75),
    Min = 0.10,
    Max = 1.75,
    Rounding = 2,
    Suffix = "s",
    Visible = initialEditName == "Guest",
    Callback = function(value)
        if isSyncingSurvivorEditor then
            return
        end
        local prof, name = getEditingSurvivorProfile()
        if name == "Guest" then
            prof.ChargeShiftLockDuration = math.clamp(math.round(value * 100) / 100, 0.10, 1.75)
            saveSettingsToDisk(false)
        end
    end,
})

;(function()
    local ReverseChargeGroup = Tabs.Survivors:AddLeftGroupbox("Guest Reverse Charge", "repeat")

    ReverseChargeGroup:AddLabel("Reverse Charge Keybind"):AddKeyPicker("GuestReverseChargeKeybind", {
        Default = Settings.GuestReverseChargeKeybind,
        SyncToggleState = false,
        Mode = "Toggle",
        NoUI = true,
        Text = "Guest Reverse Charge",
        Callback = function()
            if genv.__ForsakenToolkitGeneration ~= executionGeneration then
                return
            end
            if type(noliParry.triggerReverseCharge) == "function" then
                noliParry.triggerReverseCharge()
            end
        end,
        ChangedCallback = function(newKey)
            local keyStr = "None"
            if Options and Options.GuestReverseChargeKeybind and gwHud.isValidKeyPicker(Options.GuestReverseChargeKeybind.Value) then
                keyStr = Options.GuestReverseChargeKeybind.Value
            elseif typeof(newKey) == "EnumItem" then
                if newKey.EnumType == Enum.KeyCode then
                    keyStr = newKey.Name
                elseif newKey == Enum.UserInputType.MouseButton1 then
                    keyStr = "MB1"
                elseif newKey == Enum.UserInputType.MouseButton2 then
                    keyStr = "MB2"
                elseif newKey == Enum.UserInputType.MouseButton3 then
                    keyStr = "MB3"
                end
            elseif type(newKey) == "string" and gwHud.isValidKeyPicker(newKey) then
                keyStr = newKey
            end
            Settings.GuestReverseChargeKeybind = keyStr
            if noliParry.updateHuds then
                noliParry.updateHuds()
            end
            saveSettingsToDisk(false)
        end,
    })

    ReverseChargeGroup:AddSlider("GuestReverseChargeTurnSpeed", {
        Text = "Turn Speed",
        Tooltip = "How fast Guest spins 180° for the Reverse Charge (1 = slow, 40 = normal Forsaken turn speed, 85 = smooth quick flick, 100 = instant).",
        Default = math.clamp(math.round(tonumber(Settings.GuestReverseChargeTurnSpeed) or 85), 1, 100),
        Min = 1,
        Max = 100,
        Rounding = 0,
        Callback = function(value)
            Settings.GuestReverseChargeTurnSpeed = math.clamp(math.round(value), 1, 100)
            saveSettingsToDisk(false)
        end,
    })

    ReverseChargeGroup:AddSlider("GuestReverseChargeFlipDelay", {
        Text = "Flip Delay",
        Tooltip = "Seconds to charge forward before smoothly turning 180° (0.00s = instant start of turn for point-blank, 0.06s = default short forward lunge then flip).",
        Default = math.clamp(math.round((tonumber(Settings.GuestReverseChargeFlipDelay) or 0.06) * 100) / 100, 0, 0.35),
        Min = 0,
        Max = 0.35,
        Rounding = 2,
        Suffix = "s",
        Callback = function(value)
            Settings.GuestReverseChargeFlipDelay = math.clamp(math.round(value * 100) / 100, 0, 0.35)
            saveSettingsToDisk(false)
        end,
    })
end)()

;(function()
    local NoliParryGroup = Tabs.Survivors:AddRightGroupbox("Noli Void Rush Parry", "zap")

    local noliParryToggle = NoliParryGroup:AddToggle("NoliParryMaster", {
        Text = "Master Enable",
        Tooltip = "Master toggle for Noli Void Rush survivor parries. Click the bind chip to set a keybind.",
        Default = Settings.NoliParryEnabled,
        Callback = function(value)
            Settings.NoliParryEnabled = value
            if noliParry.updateHuds then
                noliParry.updateHuds()
            end
            saveSettingsToDisk(false)
        end,
    })

    noliParryToggle:AddKeyPicker("NoliParryKeybind", {
        Default = Settings.NoliParryKeybind,
        SyncToggleState = true,
        Mode = "Toggle",
        NoUI = true,
        Text = "Noli Void Rush Parry",
        ChangedCallback = function(newKey)
            local keyStr = "None"
            if Options and Options.NoliParryKeybind and gwHud.isValidKeyPicker(Options.NoliParryKeybind.Value) then
                keyStr = Options.NoliParryKeybind.Value
            elseif typeof(newKey) == "EnumItem" then
                if newKey.EnumType == Enum.KeyCode then
                    keyStr = newKey.Name
                elseif newKey == Enum.UserInputType.MouseButton1 then
                    keyStr = "MB1"
                elseif newKey == Enum.UserInputType.MouseButton2 then
                    keyStr = "MB2"
                elseif newKey == Enum.UserInputType.MouseButton3 then
                    keyStr = "MB3"
                end
            end
            Settings.NoliParryKeybind = keyStr
            if noliParry.updateHuds then
                noliParry.updateHuds()
            end
            saveSettingsToDisk(false)
        end,
    })

    noliParryToggle:SetValue(Settings.NoliParryEnabled == true)

    local isSyncingNoliEditor = false
    local function getEditingNoliProfile()
        local name = Settings.SelectedNoliParrySurvivor
        if type(Settings.NoliParryProfiles[name]) ~= "table" then
            Settings.NoliParryProfiles[name] = noliParry.cloneDefaultProfile(name)
        end
        return Settings.NoliParryProfiles[name], name
    end

    local editorLabel
    local profileEnableToggle
    local minDistSlider
    local maxDistSlider
    local triggerTtcSlider
    local autoFaceToggle
    local turnSpeedSlider
    local resonanceToggle
    local noResCloseSlider
    local noResTriggerTtcSlider
    local guestCloseRangeSlider
    local wallPopOutToggle
    local shedAntiKBToggle
    local shedKBKeepSlider

    function noliParry.syncEditorControls()
        local prof, name = getEditingNoliProfile()
        local isJane = name == "Jane Doe"
        local isGuest = name == "Guest"
        local showLongRange = not isGuest
        isSyncingNoliEditor = true
        runElevated(function()
            if editorLabel then
                editorLabel:SetText("Editing: " .. name)
            end
            if profileEnableToggle then
                profileEnableToggle:SetValue(prof.Enabled == true)
            end
            if minDistSlider then
                minDistSlider:SetValue(math.clamp(tonumber(prof.MinDistance) or 42, 15, 70))
                setElementVisible(minDistSlider, showLongRange)
            end
            if maxDistSlider then
                maxDistSlider:SetValue(math.clamp(tonumber(prof.MaxDistance) or 105, 40, 125))
                setElementVisible(maxDistSlider, showLongRange)
            end
            if triggerTtcSlider then
                triggerTtcSlider:SetValue(math.clamp(tonumber(prof.TriggerTTC) or 0.35, 0.05, 1.60))
                setElementVisible(triggerTtcSlider, true)
            end
            if guestCloseRangeSlider then
                guestCloseRangeSlider:SetValue(math.clamp(tonumber(prof.CloseRange) or 16, 8, 45))
                setElementVisible(guestCloseRangeSlider, isGuest)
            end
            if autoFaceToggle then
                autoFaceToggle:SetValue(prof.AutoFace == true)
            end
            if turnSpeedSlider then
                turnSpeedSlider:SetValue(math.clamp(tonumber(prof.TurnSpeed) or 85, 1, 100))
            end
            if resonanceToggle then
                resonanceToggle:SetValue(prof.RequireResonance == true)
                setElementVisible(resonanceToggle, isJane)
            end
            if noResCloseSlider then
                noResCloseSlider:SetValue(math.clamp(tonumber(prof.NoResCloseRange) or 20, 8, 45))
                setElementVisible(noResCloseSlider, isJane)
            end
            if noResTriggerTtcSlider then
                noResTriggerTtcSlider:SetValue(math.clamp(tonumber(prof.NoResTriggerTTC) or 0.35, 0.05, 1.20))
                setElementVisible(noResTriggerTtcSlider, isJane)
            end
            if wallPopOutToggle then
                wallPopOutToggle:SetValue(prof.WallPopOut ~= false)
                setElementVisible(wallPopOutToggle, true)
            end
            if shedAntiKBToggle then
                shedAntiKBToggle:SetValue(prof.AntiKnockback ~= false)
                setElementVisible(shedAntiKBToggle, true)
            end
            if shedKBKeepSlider then
                shedKBKeepSlider:SetValue(math.clamp(tonumber(prof.KnockbackKeep) or 50, 0, 100))
                setElementVisible(shedKBKeepSlider, true)
            end
        end)
        isSyncingNoliEditor = false
    end

    NoliParryGroup:AddDropdown("EditNoliSurvivorDropdown", {
        Values = noliParry.OPTIONS,
        Default = Settings.SelectedNoliParrySurvivor,
        Multi = false,
        Text = "Edit Survivor",
        Tooltip = "Select a survivor to enable or customize its Noli Void Rush parry settings.",
        Callback = function(selected)
            if type(selected) == "string" and noliParry.DEFAULTS[selected] then
                Settings.SelectedNoliParrySurvivor = selected
                noliParry.syncEditorControls()
                saveSettingsToDisk(false)
            end
        end,
    })

    local initialProf, initialName = getEditingNoliProfile()
    editorLabel = NoliParryGroup:AddLabel("Editing: " .. initialName, false)

    profileEnableToggle = NoliParryGroup:AddToggle("NoliProfileEnabled", {
        Text = "Enable for Selected Survivor",
        Tooltip = "Enables or disables Noli Void Rush parry for the selected survivor.",
        Default = initialProf.Enabled == true,
        Callback = function(value)
            if isSyncingNoliEditor then
                return
            end
            local prof = getEditingNoliProfile()
            prof.Enabled = value
            saveSettingsToDisk(false)
        end,
    })

    minDistSlider = NoliParryGroup:AddSlider("NoliMinDistance", {
        Text = "Min Distance (Studs)",
        Tooltip = "Ignore Void Rush if Noli is closer than this distance so you do not get grabbed mid-windup.",
        Default = initialProf.MinDistance or 42,
        Min = 15,
        Max = 70,
        Rounding = 0,
        Visible = initialName ~= "Guest",
        Callback = function(value)
            if isSyncingNoliEditor then
                return
            end
            local prof = getEditingNoliProfile()
            prof.MinDistance = math.clamp(math.round(value), 15, 70)
            if (tonumber(prof.MaxDistance) or 105) <= prof.MinDistance + 4 then
                prof.MaxDistance = math.clamp(prof.MinDistance + 10, 40, 125)
                if maxDistSlider then
                    isSyncingNoliEditor = true
                    runElevated(function()
                        maxDistSlider:SetValue(prof.MaxDistance)
                    end)
                    isSyncingNoliEditor = false
                end
            end
            saveSettingsToDisk(false)
        end,
    })

    maxDistSlider = NoliParryGroup:AddSlider("NoliMaxDistance", {
        Text = "Max Distance (Studs)",
        Tooltip = "Maximum distance to track and parry an incoming Noli Void Rush.",
        Default = initialProf.MaxDistance or 105,
        Min = 40,
        Max = 125,
        Rounding = 0,
        Visible = initialName ~= "Guest",
        Callback = function(value)
            if isSyncingNoliEditor then
                return
            end
            local prof = getEditingNoliProfile()
            prof.MaxDistance = math.clamp(math.round(value), math.max(40, (tonumber(prof.MinDistance) or 42) + 5), 125)
            saveSettingsToDisk(false)
        end,
    })

    triggerTtcSlider = NoliParryGroup:AddSlider("NoliTriggerTTC", {
        Text = "Trigger Timing (TTC s)",
        Tooltip = "Base timing before auto-ping lead (Jane Doe Resonance ~1.10s, Shedletsky ~0.67s, Guest ~0.35s). Higher = fires earlier; lower = fires later.",
        Default = math.clamp(tonumber(initialProf.TriggerTTC) or 1.06, 0.05, 1.60),
        Min = 0.05,
        Max = 1.60,
        Rounding = 2,
        Visible = true,
        Callback = function(value)
            if isSyncingNoliEditor then
                return
            end
            local prof = getEditingNoliProfile()
            prof.TriggerTTC = math.round(math.clamp(value, 0.05, 1.60) * 100) / 100
            saveSettingsToDisk(false)
        end,
    })

    guestCloseRangeSlider = NoliParryGroup:AddSlider("NoliGuestCloseRange", {
        Text = "Punch Close Range (Studs)",
        Tooltip = "How close Noli must be during Void Rush to punch him for 2s Helpless (only active when you are the only alive Guest and have no Hallucination).",
        Default = math.clamp(tonumber(initialProf.CloseRange) or 16, 8, 45),
        Min = 8,
        Max = 45,
        Rounding = 0,
        Visible = initialName == "Guest",
        Callback = function(value)
            if isSyncingNoliEditor then
                return
            end
            local prof, name = getEditingNoliProfile()
            if name == "Guest" then
                prof.CloseRange = math.clamp(math.round(value), 8, 45)
                saveSettingsToDisk(false)
            end
        end,
    })

    autoFaceToggle = NoliParryGroup:AddToggle("NoliAutoFace", {
        Text = "Auto Face Noli",
        Tooltip = "Automatically turns and tracks Noli horizontally during Hatchet windup & swing.",
        Default = initialProf.AutoFace == true,
        Callback = function(value)
            if isSyncingNoliEditor then
                return
            end
            local prof = getEditingNoliProfile()
            prof.AutoFace = value
            saveSettingsToDisk(false)
        end,
    })

    turnSpeedSlider = NoliParryGroup:AddSlider("NoliTurnSpeed", {
        Text = "Turn Speed",
        Tooltip = "1 = very slow turn, 40 = normal Forsaken turn speed, 85 = fast Void Rush tracking, 100 = instant snap.",
        Default = initialProf.TurnSpeed or 85,
        Min = 1,
        Max = 100,
        Rounding = 0,
        Callback = function(value)
            if isSyncingNoliEditor then
                return
            end
            local prof = getEditingNoliProfile()
            prof.TurnSpeed = math.clamp(math.round(value), 1, 100)
            saveSettingsToDisk(false)
        end,
    })

    resonanceToggle = NoliParryGroup:AddToggle("NoliJaneRequireResonance", {
        Text = "Require Resonance (Jane Doe)",
        Tooltip = "Off: with Resonance, stuns Noli before Void Rush hits; without Resonance (and without Hallucination), triggers close Helpless within No-Resonance Close Range or instantly on Void Rush #1 hit. On: only counters when Resonance is active.",
        Default = initialProf.RequireResonance == true,
        Visible = initialName == "Jane Doe",
        Callback = function(value)
            if isSyncingNoliEditor then
                return
            end
            local prof, name = getEditingNoliProfile()
            if name == "Jane Doe" then
                prof.RequireResonance = value
                saveSettingsToDisk(false)
            end
        end,
    })

    noResCloseSlider = NoliParryGroup:AddSlider("NoliJaneNoResCloseRange", {
        Text = "No-Resonance Close Range (Studs)",
        Tooltip = "When Noli has NO Resonance and Jane Doe has NO Hallucination, swings Hatchet to apply Helpless once Noli gets within this distance (ignores Min Distance).",
        Default = math.clamp(tonumber(initialProf.NoResCloseRange) or 20, 8, 45),
        Min = 8,
        Max = 45,
        Rounding = 0,
        Visible = initialName == "Jane Doe",
        Callback = function(value)
            if isSyncingNoliEditor then
                return
            end
            local prof, name = getEditingNoliProfile()
            if name == "Jane Doe" then
                prof.NoResCloseRange = math.clamp(math.round(value), 8, 45)
                saveSettingsToDisk(false)
            end
        end,
    })

    noResTriggerTtcSlider = NoliParryGroup:AddSlider("NoliJaneNoResTriggerTTC", {
        Text = "No-Resonance Trigger Timing (TTC s)",
        Tooltip = "Timing (before auto-ping lead) for Jane Doe's No-Resonance close Helpless swing inside No-Resonance Close Range. Higher = fires earlier; lower = fires later.",
        Default = math.clamp(tonumber(initialProf.NoResTriggerTTC) or 0.35, 0.05, 1.20),
        Min = 0.05,
        Max = 1.20,
        Rounding = 2,
        Visible = initialName == "Jane Doe",
        Callback = function(value)
            if isSyncingNoliEditor then
                return
            end
            local prof, name = getEditingNoliProfile()
            if name == "Jane Doe" then
                prof.NoResTriggerTTC = math.round(math.clamp(value, 0.05, 1.20) * 100) / 100
                saveSettingsToDisk(false)
            end
        end,
    })

    wallPopOutToggle = NoliParryGroup:AddToggle("NoliJaneWallPopOut", {
        Text = "Wall Pop-Out Parry",
        Tooltip = "ON: detects and parries when Noli appears from behind a wall/corner (bypasses Min Distance). OFF: skips behind-wall Void Rushes so you can dodge manually while still parrying open-field rushes.",
        Default = initialProf.WallPopOut ~= false,
        Visible = true,
        Callback = function(value)
            if isSyncingNoliEditor then
                return
            end
            local prof = getEditingNoliProfile()
            prof.WallPopOut = value
            saveSettingsToDisk(false)
        end,
    })

    shedAntiKBToggle = NoliParryGroup:AddToggle("NoliShedAntiKnockback", {
        Text = "Subtle Knockback Reduction",
        Tooltip = "Scales Noli Void Rush knockback using Knockback Kept (%) for the selected survivor (works even when Noli Void Rush Parry is OFF).",
        Default = initialProf.AntiKnockback ~= false,
        Visible = true,
        Callback = function(value)
            if isSyncingNoliEditor then
                return
            end
            local prof = getEditingNoliProfile()
            prof.AntiKnockback = value
            saveSettingsToDisk(false)
        end,
    })

    shedKBKeepSlider = NoliParryGroup:AddSlider("NoliShedKBKeep", {
        Text = "Knockback Kept",
        Tooltip = "How much Void Rush knockback you still take when Subtle Knockback Reduction is ON (0% = none, 50% = half, 100% = full).",
        Default = math.clamp(tonumber(initialProf.KnockbackKeep) or 50, 0, 100),
        Min = 0,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
        Visible = true,
        Callback = function(value)
            if isSyncingNoliEditor then
                return
            end
            local prof = getEditingNoliProfile()
            prof.KnockbackKeep = math.clamp(math.round(value), 0, 100)
            saveSettingsToDisk(false)
        end,
    })
end)()

-- Visuals Tab: Left = Survivor Warnings + Stun Immunity HUD, Right = Ability Cooldown ESP
;(function()
    local WarningGroup = Tabs.Visuals:AddLeftGroupbox("Survivor Warnings", "alert-triangle")

    WarningGroup:AddToggle("BloxyColaWarningToggle", {
        Text = "Bloxy Cola Overhead Warning",
        Tooltip = "Shows a warning above a survivor's head whenever they drink a Bloxy Cola item or Noob uses their Bloxy Cola ability.",
        Default = Settings.BloxyColaWarningEnabled ~= false,
        Callback = function(value)
            Settings.BloxyColaWarningEnabled = value == true
            if type(ToolkitState.colaWarning) == "table" and type(ToolkitState.colaWarning.updateAll) == "function" then
                ToolkitState.colaWarning.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    WarningGroup:AddSlider("BloxyColaWarningScaleSlider", {
        Text = "Warning Size",
        Tooltip = "Resizes the Bloxy Cola overhead warning (lower = smaller, 100% = default). Still shrinks cleanly at long range.",
        Default = math.clamp(math.round(tonumber(Settings.BloxyColaWarningScale) or 100), 40, 150),
        Min = 40,
        Max = 150,
        Rounding = 0,
        Suffix = "%",
        Callback = function(value)
            Settings.BloxyColaWarningScale = math.clamp(math.round(value), 40, 150)
            if type(ToolkitState.colaWarning) == "table" and type(ToolkitState.colaWarning.updateAll) == "function" then
                ToolkitState.colaWarning.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    WarningGroup:AddSlider("BloxyColaDistanceScalingSlider", {
        Text = "Distance Scaling",
        Tooltip = "Controls how much the Bloxy Cola warning shrinks when far away (0% = constant size, 100% = full 3D perspective, 150% = stronger).",
        Default = math.clamp(math.round(tonumber(Settings.BloxyColaDistanceScaling) or 100), 0, 150),
        Min = 0,
        Max = 150,
        Rounding = 0,
        Suffix = "%",
        Callback = function(value)
            Settings.BloxyColaDistanceScaling = math.clamp(math.round(value), 0, 150)
            if type(ToolkitState.colaWarning) == "table" and type(ToolkitState.colaWarning.updateAll) == "function" then
                ToolkitState.colaWarning.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    WarningGroup:AddSlider("BloxyColaCloseShrinkSlider", {
        Text = "Close Shrink",
        Tooltip = "Shrinks the Bloxy Cola warning when you walk within Close Shrink Range (0% = off, up to 200%).",
        Default = math.clamp(math.round(tonumber(Settings.BloxyColaCloseShrink) or 0), 0, 200),
        Min = 0,
        Max = 200,
        Rounding = 0,
        Suffix = "%",
        Callback = function(value)
            Settings.BloxyColaCloseShrink = math.clamp(math.round(value), 0, 200)
            if type(ToolkitState.colaWarning) == "table" and type(ToolkitState.colaWarning.updateAll) == "function" then
                ToolkitState.colaWarning.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    WarningGroup:AddSlider("BloxyColaCloseShrinkRangeSlider", {
        Text = "Close Shrink Range",
        Tooltip = "Distance in studs where Close Shrink starts shrinking the Bloxy Cola warning as you walk closer.",
        Default = math.clamp(math.round(tonumber(Settings.BloxyColaCloseShrinkRange) or 45), 10, 300),
        Min = 10,
        Max = 300,
        Rounding = 0,
        Suffix = " studs",
        Callback = function(value)
            Settings.BloxyColaCloseShrinkRange = math.clamp(math.round(value), 10, 300)
            if type(ToolkitState.colaWarning) == "table" and type(ToolkitState.colaWarning.updateAll) == "function" then
                ToolkitState.colaWarning.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    WarningGroup:AddSlider("BloxyColaHeightSlider", {
        Text = "Warning Height",
        Tooltip = "Moves the Bloxy Cola warning up or down above the survivor's head (increase to clear other ESP).",
        Default = math.clamp(math.round((tonumber(Settings.BloxyColaHeightOffset) or 3.0) * 10) / 10, -1, 10),
        Min = -1,
        Max = 10,
        Rounding = 1,
        Suffix = " studs",
        Callback = function(value)
            Settings.BloxyColaHeightOffset = math.clamp(math.round(value * 10) / 10, -1, 10)
            if type(ToolkitState.colaWarning) == "table" and type(ToolkitState.colaWarning.updateAll) == "function" then
                ToolkitState.colaWarning.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    WarningGroup:AddSlider("BloxyColaMaxDistanceSlider", {
        Text = "Max Warning Distance",
        Tooltip = "Hides the Bloxy Cola overhead warning when you are farther than this many studs away.",
        Default = math.clamp(math.round(tonumber(Settings.BloxyColaMaxDistance) or 150), 25, 300),
        Min = 25,
        Max = 300,
        Rounding = 0,
        Suffix = " studs",
        Callback = function(value)
            Settings.BloxyColaMaxDistance = math.clamp(math.round(value), 25, 300)
            if type(ToolkitState.colaWarning) == "table" and type(ToolkitState.colaWarning.updateAll) == "function" then
                ToolkitState.colaWarning.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })
end)()

;(function()
    local StunImmunityGroup = Tabs.Visuals:AddLeftGroupbox("Killer Stun Immunity HUD", "clock")

    StunImmunityGroup:AddToggle("StunImmunityHudToggle", {
        Text = "Show Stun Immunity Popup",
        Tooltip = "Shows a draggable top popup with the live killer stun immunity countdown (6s base + 3s per alive Sentinel).",
        Default = Settings.StunImmunityHudEnabled ~= false,
        Callback = function(value)
            Settings.StunImmunityHudEnabled = value == true
            if type(ToolkitState.stunImmunityHud) == "table" and type(ToolkitState.stunImmunityHud.update) == "function" then
                ToolkitState.stunImmunityHud.update()
            end
            saveSettingsToDisk(false)
        end,
    })

    StunImmunityGroup:AddToggle("StunImmunityLobbyToggle", {
        Text = "Show in Lobby",
        Tooltip = "ON: keeps tracking/showing stun immunity while you are in the Lobby / Spectating. OFF: only shows during a match.",
        Default = Settings.StunImmunityShowInLobby == true,
        Callback = function(value)
            Settings.StunImmunityShowInLobby = value == true
            if type(ToolkitState.stunImmunityHud) == "table" and type(ToolkitState.stunImmunityHud.update) == "function" then
                ToolkitState.stunImmunityHud.update()
            end
            saveSettingsToDisk(false)
        end,
    })

    StunImmunityGroup:AddToggle("StunImmunityHideKillerToggle", {
        Text = "Hide When Killer",
        Tooltip = "Hides the Stun Immunity popup when you are playing as the Killer.",
        Default = Settings.StunImmunityHideWhenKiller == true,
        Callback = function(value)
            Settings.StunImmunityHideWhenKiller = value == true
            if type(ToolkitState.stunImmunityHud) == "table" and type(ToolkitState.stunImmunityHud.update) == "function" then
                ToolkitState.stunImmunityHud.update()
            end
            saveSettingsToDisk(false)
        end,
    })

    StunImmunityGroup:AddSlider("StunImmunityScaleSlider", {
        Text = "Popup Size",
        Tooltip = "Resizes the on-screen Stun Immunity popup (50% = compact, 100% = default, 150% = large).",
        Default = math.clamp(math.round(tonumber(Settings.StunImmunityHudScale) or 100), 50, 150),
        Min = 50,
        Max = 150,
        Rounding = 0,
        Suffix = "%",
        Callback = function(value)
            Settings.StunImmunityHudScale = math.clamp(math.round(value), 50, 150)
            if type(ToolkitState.stunImmunityHud) == "table" and type(ToolkitState.stunImmunityHud.applyScale) == "function" then
                ToolkitState.stunImmunityHud.applyScale()
            end
            saveSettingsToDisk(false)
        end,
    })

    StunImmunityGroup:AddToggle("StunImmunityPreviewToggle", {
        Text = "Preview / Drag Popup",
        Tooltip = "Shows a sample popup at the top of your screen so you can drag and position it anytime.",
        Default = false,
        Callback = function(value)
            if type(ToolkitState.stunImmunityHud) == "table" and type(ToolkitState.stunImmunityHud.setPreview) == "function" then
                ToolkitState.stunImmunityHud.setPreview(value == true)
            end
        end,
    })

    StunImmunityGroup:AddButton({
        Text = "Reset Popup Position",
        Tooltip = "Moves the Stun Immunity popup back to the top-center of your screen.",
        Func = function()
            Settings.StunImmunityHudPos = nil
            if type(ToolkitState.stunImmunityHud) == "table" and type(ToolkitState.stunImmunityHud.resetPos) == "function" then
                ToolkitState.stunImmunityHud.resetPos()
            end
            saveSettingsToDisk(false)
            notify("Stun Immunity HUD", "Popup position reset to top-center.", 1.8)
        end,
    })
end)()

;(function()
    local StatusEspGroup = Tabs.Visuals:AddLeftGroupbox("Status Effects ESP", "sparkles")

    local function refreshStatusEspUi()
        if type(ToolkitState.statusEsp) == "table" and type(ToolkitState.statusEsp.updateAll) == "function" then
            ToolkitState.statusEsp.updateAll()
        end
    end

    StatusEspGroup:AddToggle("StatusEspEnabledToggle", {
        Text = "Enable Status Effects ESP",
        Tooltip = "Shows active status effects with their exact level (e.g. Spd 2, Res 1, Slow 3) cleanly stacked above abilities.",
        Default = Settings.StatusEspEnabled ~= false,
        Callback = function(value)
            Settings.StatusEspEnabled = value == true
            refreshStatusEspUi()
            saveSettingsToDisk(false)
        end,
    })

    StatusEspGroup:AddToggle("StatusEspShowSurvivorsToggle", {
        Text = "Show Survivors",
        Tooltip = "Shows overhead status effect tags above Survivors.",
        Default = Settings.StatusEspShowSurvivors ~= false,
        Callback = function(value)
            Settings.StatusEspShowSurvivors = value == true
            refreshStatusEspUi()
            saveSettingsToDisk(false)
        end,
    })

    StatusEspGroup:AddToggle("StatusEspShowKillersToggle", {
        Text = "Show Killers",
        Tooltip = "Shows overhead status effect tags above Killers.",
        Default = Settings.StatusEspShowKillers ~= false,
        Callback = function(value)
            Settings.StatusEspShowKillers = value == true
            refreshStatusEspUi()
            saveSettingsToDisk(false)
        end,
    })

    StatusEspGroup:AddToggle("StatusEspHideSelfToggle", {
        Text = "Hide Self",
        Tooltip = "Hides overhead Status Effects ESP above your own character.",
        Default = Settings.StatusEspHideSelf ~= false,
        Callback = function(value)
            Settings.StatusEspHideSelf = value == true
            refreshStatusEspUi()
            saveSettingsToDisk(false)
        end,
    })

    local isSyncingVisibleDropdown = true
    StatusEspGroup:AddDropdown("StatusEspVisibleDropdown", {
        Values = STATUS_EFFECT_DISPLAY_OPTIONS,
        Multi = true,
        Searchable = true,
        Text = "Visible Effects",
        Tooltip = "Choose which status effects are visible overhead. Unchecked effects are hidden.",
        Callback = function(selected)
            if isSyncingVisibleDropdown then
                return
            end
            if type(selected) == "table" then
                local nextMap = {}
                for _, def in ipairs(STATUS_EFFECT_DEFS) do
                    nextMap[def.Key] = (selected[def.Full] == true)
                end
                Settings.StatusEspVisibleEffects = nextMap
                refreshStatusEspUi()
                saveSettingsToDisk(false)
            end
        end,
    })
    do
        local initVis = {}
        local visMap = sanitizeVisibleEffects(Settings.StatusEspVisibleEffects)
        for _, def in ipairs(STATUS_EFFECT_DEFS) do
            if visMap[def.Key] then
                initVis[def.Full] = true
            end
        end
        Options.StatusEspVisibleDropdown:SetValue(initVis)
        isSyncingVisibleDropdown = false
    end

    StatusEspGroup:AddButton({
        Text = "Show All Effects",
        Tooltip = "Re-enables every status effect in the Visible Effects dropdown.",
        Func = function()
            Settings.StatusEspVisibleEffects = makeDefaultVisibleEffects()
            isSyncingVisibleDropdown = true
            local allMap = {}
            for _, def in ipairs(STATUS_EFFECT_DEFS) do
                allMap[def.Full] = true
            end
            if Options.StatusEspVisibleDropdown then
                Options.StatusEspVisibleDropdown:SetValue(allMap)
            end
            isSyncingVisibleDropdown = false
            refreshStatusEspUi()
            saveSettingsToDisk(false)
            notify("Status Effects ESP", "All status effects are now visible.", 1.8)
        end,
    })

    StatusEspGroup:AddSlider("StatusEspTextSizeSlider", {
        Text = "Name Text Size",
        Tooltip = "Sets the font size of status effect names (0 hides the name text so only timer/bar shows).",
        Default = math.clamp(math.round(tonumber(Settings.StatusEspTextSize) or 14), 0, 72),
        Min = 0,
        Max = 72,
        Rounding = 0,
        Suffix = " px",
        Callback = function(value)
            Settings.StatusEspTextSize = math.clamp(math.round(value), 0, 72)
            refreshStatusEspUi()
            saveSettingsToDisk(false)
        end,
    })

    StatusEspGroup:AddToggle("StatusEspShowTimerToggle", {
        Text = "Show Side Timer",
        Tooltip = "Shows the millisecond countdown number (e.g. 3.45s) on the right side of each status tag.",
        Default = Settings.StatusEspShowTimer ~= false,
        Callback = function(value)
            Settings.StatusEspShowTimer = value == true
            refreshStatusEspUi()
            saveSettingsToDisk(false)
        end,
    })

    StatusEspGroup:AddSlider("StatusEspTimerSizeSlider", {
        Text = "Timer Text Size",
        Tooltip = "Sets the font size of the side millisecond timer (0 hides the side timer).",
        Default = math.clamp(math.round(tonumber(Settings.StatusEspTimerSize) or 13), 0, 72),
        Min = 0,
        Max = 72,
        Rounding = 0,
        Suffix = " px",
        Callback = function(value)
            Settings.StatusEspTimerSize = math.clamp(math.round(value), 0, 72)
            refreshStatusEspUi()
            saveSettingsToDisk(false)
        end,
    })

    StatusEspGroup:AddToggle("StatusEspShowBarToggle", {
        Text = "Show Progress Bar",
        Tooltip = "Shows the shrinking timer bar line along the bottom of each status tag.",
        Default = Settings.StatusEspShowBar ~= false,
        Callback = function(value)
            Settings.StatusEspShowBar = value == true
            refreshStatusEspUi()
            saveSettingsToDisk(false)
        end,
    })

    StatusEspGroup:AddSlider("StatusEspDistanceScalingSlider", {
        Text = "Distance Scaling",
        Tooltip = "Controls how much Status Effect tags shrink when far away (0% = constant size, 100% = full 3D perspective, 150% = stronger).",
        Default = math.clamp(math.round(tonumber(Settings.StatusEspDistanceScaling) or 100), 0, 150),
        Min = 0,
        Max = 150,
        Rounding = 0,
        Suffix = "%",
        Callback = function(value)
            Settings.StatusEspDistanceScaling = math.clamp(math.round(value), 0, 150)
            refreshStatusEspUi()
            saveSettingsToDisk(false)
        end,
    })

    StatusEspGroup:AddSlider("StatusEspCloseShrinkSlider", {
        Text = "Close Shrink",
        Tooltip = "Shrinks Status Effect tags when you walk within Close Shrink Range (0% = off, up to 200%).",
        Default = math.clamp(math.round(tonumber(Settings.StatusEspCloseShrink) or 0), 0, 200),
        Min = 0,
        Max = 200,
        Rounding = 0,
        Suffix = "%",
        Callback = function(value)
            Settings.StatusEspCloseShrink = math.clamp(math.round(value), 0, 200)
            refreshStatusEspUi()
            saveSettingsToDisk(false)
        end,
    })

    StatusEspGroup:AddSlider("StatusEspCloseShrinkRangeSlider", {
        Text = "Close Shrink Range",
        Tooltip = "Distance in studs where Close Shrink starts shrinking Status Effect tags as you walk closer.",
        Default = math.clamp(math.round(tonumber(Settings.StatusEspCloseShrinkRange) or 45), 10, 300),
        Min = 10,
        Max = 300,
        Rounding = 0,
        Suffix = " studs",
        Callback = function(value)
            Settings.StatusEspCloseShrinkRange = math.clamp(math.round(value), 10, 300)
            refreshStatusEspUi()
            saveSettingsToDisk(false)
        end,
    })

    StatusEspGroup:AddSlider("StatusEspStackGapSlider", {
        Text = "Stack Gap Above Abilities",
        Tooltip = "Exact screen-pixel gap between Ability Cooldown icons and Status Effect tags (stays constant at all distances with no clipping).",
        Default = math.clamp(math.round(tonumber(Settings.StatusEspStackGap) or 8), 0, 40),
        Min = 0,
        Max = 40,
        Rounding = 0,
        Suffix = " px",
        Callback = function(value)
            Settings.StatusEspStackGap = math.clamp(math.round(value), 0, 40)
            refreshStatusEspUi()
            saveSettingsToDisk(false)
        end,
    })

    StatusEspGroup:AddSlider("StatusEspMaxDistSlider", {
        Text = "Max Distance",
        Tooltip = "Hides Status Effects ESP when you are farther than this many studs away.",
        Default = math.clamp(math.round(tonumber(Settings.StatusEspMaxDistance) or 180), 25, 300),
        Min = 25,
        Max = 300,
        Rounding = 0,
        Suffix = " studs",
        Callback = function(value)
            Settings.StatusEspMaxDistance = math.clamp(math.round(value), 25, 300)
            refreshStatusEspUi()
            saveSettingsToDisk(false)
        end,
    })
end)()

;(function()
    local AbilityEspGroup = Tabs.Visuals:AddRightGroupbox("Ability Cooldown ESP", "eye")

    AbilityEspGroup:AddToggle("AbilityEspEnabledToggle", {
        Text = "Enable Ability ESP",
        Tooltip = "Shows survivor and killer ability icons and live cooldown timers above their heads.",
        Default = Settings.AbilityEspEnabled ~= false,
        Callback = function(value)
            Settings.AbilityEspEnabled = value == true
            if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.updateAll) == "function" then
                ToolkitState.abilityEsp.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    AbilityEspGroup:AddToggle("AbilityEspShowSurvivorsToggle", {
        Text = "Show Survivors",
        Tooltip = "Tracks and displays ability cooldowns above all playable Survivors.",
        Default = Settings.AbilityEspShowSurvivors ~= false,
        Callback = function(value)
            Settings.AbilityEspShowSurvivors = value == true
            if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.updateAll) == "function" then
                ToolkitState.abilityEsp.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    AbilityEspGroup:AddToggle("AbilityEspShowKillersToggle", {
        Text = "Show Killers",
        Tooltip = "Tracks and displays ability cooldowns above all playable Killers.",
        Default = Settings.AbilityEspShowKillers ~= false,
        Callback = function(value)
            Settings.AbilityEspShowKillers = value == true
            if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.updateAll) == "function" then
                ToolkitState.abilityEsp.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    AbilityEspGroup:AddToggle("AbilityEspCooldownOnlyToggle", {
        Text = "Cooldowns Only",
        Tooltip = "ON: only shows abilities currently on cooldown. OFF: also shows ready abilities.",
        Default = Settings.AbilityEspCooldownOnly ~= false,
        Callback = function(value)
            Settings.AbilityEspCooldownOnly = value == true
            if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.updateAll) == "function" then
                ToolkitState.abilityEsp.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    AbilityEspGroup:AddToggle("AbilityEspShowTimerToggle", {
        Text = "Show Cooldown Timer",
        Tooltip = "Displays remaining cooldown seconds over each ability icon.",
        Default = Settings.AbilityEspShowTimer ~= false,
        Callback = function(value)
            Settings.AbilityEspShowTimer = value == true
            if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.updateAll) == "function" then
                ToolkitState.abilityEsp.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    AbilityEspGroup:AddToggle("AbilityEspShowNameToggle", {
        Text = "Show Ability Name",
        Tooltip = "Displays the ability name at the top of each icon.",
        Default = Settings.AbilityEspShowName ~= false,
        Callback = function(value)
            Settings.AbilityEspShowName = value == true
            if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.updateAll) == "function" then
                ToolkitState.abilityEsp.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    AbilityEspGroup:AddToggle("AbilityEspHideSelfToggle", {
        Text = "Hide Self",
        Tooltip = "Hides Ability ESP above your own character.",
        Default = Settings.AbilityEspHideSelf ~= false,
        Callback = function(value)
            Settings.AbilityEspHideSelf = value == true
            if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.updateAll) == "function" then
                ToolkitState.abilityEsp.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    AbilityEspGroup:AddSlider("AbilityEspIconSizeSlider", {
        Text = "Icon Size",
        Tooltip = "Sets the base pixel size of each ability icon at mid range.",
        Default = math.clamp(math.round(tonumber(Settings.AbilityEspIconSize) or 52), 24, 120),
        Min = 24,
        Max = 120,
        Rounding = 0,
        Suffix = " px",
        Callback = function(value)
            Settings.AbilityEspIconSize = math.clamp(math.round(value), 24, 120)
            if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.updateAll) == "function" then
                ToolkitState.abilityEsp.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    AbilityEspGroup:AddSlider("AbilityEspDistanceScalingSlider", {
        Text = "Distance Scaling",
        Tooltip = "Controls how much Ability Cooldown icons shrink when far away (0% = constant size, 100% = full 3D perspective, 150% = stronger).",
        Default = math.clamp(math.round(tonumber(Settings.AbilityEspDistanceScaling) or 100), 0, 150),
        Min = 0,
        Max = 150,
        Rounding = 0,
        Suffix = "%",
        Callback = function(value)
            Settings.AbilityEspDistanceScaling = math.clamp(math.round(value), 0, 150)
            if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.updateAll) == "function" then
                ToolkitState.abilityEsp.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    AbilityEspGroup:AddSlider("AbilityEspCloseShrinkSlider", {
        Text = "Close Shrink",
        Tooltip = "Shrinks Ability Cooldown icons when you walk within Close Shrink Range (0% = off, up to 200%).",
        Default = math.clamp(math.round(tonumber(Settings.AbilityEspCloseShrink) or 0), 0, 200),
        Min = 0,
        Max = 200,
        Rounding = 0,
        Suffix = "%",
        Callback = function(value)
            Settings.AbilityEspCloseShrink = math.clamp(math.round(value), 0, 200)
            if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.updateAll) == "function" then
                ToolkitState.abilityEsp.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    AbilityEspGroup:AddSlider("AbilityEspCloseShrinkRangeSlider", {
        Text = "Close Shrink Range",
        Tooltip = "Distance in studs where Close Shrink starts shrinking Ability Cooldown icons as you walk closer.",
        Default = math.clamp(math.round(tonumber(Settings.AbilityEspCloseShrinkRange) or 45), 10, 300),
        Min = 10,
        Max = 300,
        Rounding = 0,
        Suffix = " studs",
        Callback = function(value)
            Settings.AbilityEspCloseShrinkRange = math.clamp(math.round(value), 10, 300)
            if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.updateAll) == "function" then
                ToolkitState.abilityEsp.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    AbilityEspGroup:AddSlider("AbilityEspHeightSlider", {
        Text = "Height Offset",
        Tooltip = "Moves the overhead ESP anchor (Ability icons + stacked Status tags) up or down above players.",
        Default = math.clamp(math.round((tonumber(Settings.AbilityEspHeightOffset) or 3.8) * 10) / 10, -1, 10),
        Min = -1,
        Max = 10,
        Rounding = 1,
        Suffix = " studs",
        Callback = function(value)
            Settings.AbilityEspHeightOffset = math.clamp(math.round(value * 10) / 10, -1, 10)
            if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.updateAll) == "function" then
                ToolkitState.abilityEsp.updateAll()
            end
            if type(ToolkitState.statusEsp) == "table" and type(ToolkitState.statusEsp.updateAll) == "function" then
                ToolkitState.statusEsp.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    AbilityEspGroup:AddSlider("AbilityEspMaxDistSlider", {
        Text = "Max Distance",
        Tooltip = "Hides Ability ESP when you are farther than this many studs away.",
        Default = math.clamp(math.round(tonumber(Settings.AbilityEspMaxDistance) or 180), 25, 300),
        Min = 25,
        Max = 300,
        Rounding = 0,
        Suffix = " studs",
        Callback = function(value)
            Settings.AbilityEspMaxDistance = math.clamp(math.round(value), 25, 300)
            if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.updateAll) == "function" then
                ToolkitState.abilityEsp.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    AbilityEspGroup:AddSlider("AbilityEspTimerSizeSlider", {
        Text = "Timer Text Size",
        Tooltip = "Sets the font size of the cooldown timer text at the bottom of each ability icon (0 hides timer text).",
        Default = math.clamp(math.round(tonumber(Settings.AbilityEspTimerSize) or 18), 0, 72),
        Min = 0,
        Max = 72,
        Rounding = 0,
        Suffix = " px",
        Callback = function(value)
            Settings.AbilityEspTimerSize = math.clamp(math.round(value), 0, 72)
            if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.updateAll) == "function" then
                ToolkitState.abilityEsp.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    AbilityEspGroup:AddLabel("Timer Text Color"):AddColorPicker("AbilityEspTimerColor", {
        Default = gwHud.colorToColor3(Settings.AbilityEspTimerColor, { R = 255, G = 224, B = 90 }),
        Title = "Timer Text Color",
        Callback = function(value)
            Settings.AbilityEspTimerColor = gwHud.sanitizeColor(value, { R = 255, G = 224, B = 90 })
            if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.updateAll) == "function" then
                ToolkitState.abilityEsp.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    AbilityEspGroup:AddSlider("AbilityEspNameSizeSlider", {
        Text = "Ability Name Size",
        Tooltip = "Sets the font size of the ability name at the top of each icon (0 hides the name text).",
        Default = math.clamp(math.round(tonumber(Settings.AbilityEspNameSize) or 16), 0, 72),
        Min = 0,
        Max = 72,
        Rounding = 0,
        Suffix = " px",
        Callback = function(value)
            Settings.AbilityEspNameSize = math.clamp(math.round(value), 0, 72)
            if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.updateAll) == "function" then
                ToolkitState.abilityEsp.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })

    AbilityEspGroup:AddLabel("Ability Name Color"):AddColorPicker("AbilityEspNameColor", {
        Default = gwHud.colorToColor3(Settings.AbilityEspNameColor, { R = 115, G = 235, B = 255 }),
        Title = "Ability Name Color",
        Callback = function(value)
            Settings.AbilityEspNameColor = gwHud.sanitizeColor(value, { R = 115, G = 235, B = 255 })
            if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.updateAll) == "function" then
                ToolkitState.abilityEsp.updateAll()
            end
            saveSettingsToDisk(false)
        end,
    })
end)()

-- Skins Tab
local SkinsGroup = Tabs.Skins:AddLeftGroupbox("Local Skins", "user")

SkinsGroup:AddToggle("LegacyTwoTimeToggle", {
    Text = "Legacy Two Time",
    Tooltip = "Plain old Legacy Two Time appearance with no milestone accessories and original animations.",
    Default = Settings.LegacyTwoTime,
    Callback = function(value)
        Settings.LegacyTwoTime = value
        saveSettingsToDisk(false)
    end,
})

-- Recommendations Tab
;(function()
    local RecLeftGroup = Tabs.Recommendations:AddLeftGroupbox("Recommended Killer Settings", "swords")
    RecLeftGroup:AddLabel(
        "Killer Auto Parry (404 Error / Raging Pace):\n"
            .. "• Auto Parry Range: 18 studs\n\n"
            .. "Gashing Wound Parry — Guest:\n"
            .. "• Min Charge Distance: 18 studs\n"
            .. "• Max Charge Distance: 45 studs\n"
            .. "• Parry Guest Punch: ON (11 studs)\n"
            .. "• Subtle Knockback Reduction: ON (85% Kept)\n"
            .. "• Turn Speed: 80\n\n"
            .. "Gashing Wound Parry — Two Time:\n"
            .. "• Standing Stab Range: 12 studs\n"
            .. "• Crouch Stab Range: 31 studs\n"
            .. "• Walk Speed: 13 sp, Run Speed: 15 sp\n"
            .. "• Min Move Distance: 20 studs, Max Move Distance: 4 studs\n"
            .. "• Turn Speed: 80\n\n"
            .. "Gashing Wound Parry — Veeronica:\n"
            .. "• Min Bump / Phase Distance: 6 studs\n"
            .. "• Bump / Phase Range: 10 studs\n"
            .. "• Subtle Knockback Reduction: ON (0% Kept)\n"
            .. "• Teleport to Veeronica: OFF\n"
            .. "• Turn Speed: 86\n\n"
            .. "Visuals (Ability ESP / Status ESP / Cola / Stun HUD):\n"
            .. "• Stun Immunity Popup Size: 87%\n"
            .. "• Bloxy Cola Warning: Size 107%, Dist Scale 150%, Close Shrink 61% (66 studs), Height -1.0, Max Dist 103\n"
            .. "• Ability Cooldown ESP: Icon 94 px, Dist Scale 85%, Close Shrink 64% (120 studs), Height 2.3, Max Dist 150\n"
            .. "• Ability ESP Text: Name 46 px, Timer 42 px (Survivors + Killers ON)\n"
            .. "• Status Effects ESP: Name 16 px, Timer 15 px, Dist Scale 13%, Close Shrink 21% (151 studs), Gap 0 px, Max Dist 87",
        true
    )

    local RecRightGroup = Tabs.Recommendations:AddRightGroupbox("Recommended 1x1x1x1 Parry", "shield")
    RecRightGroup:AddLabel(
        "Shedletsky:\n"
            .. "• Entanglement Max Distance: 22 studs\n"
            .. "• Turn Speed: 80\n\n"
            .. "Guest 1337 (1x1x1x1):\n"
            .. "• Use Punch: ON (20 studs)\n"
            .. "• Use Charge Fallback: ON (22 studs, Shiftlock Hold: 0.80s)\n"
            .. "• Turn Speed: 60\n\n"
            .. "Guest 1337 (Reverse Charge):\n"
            .. "• Turn Speed: 80, Flip Delay: 0.05s\n\n"
            .. "Jane Doe (1x1x1x1):\n"
            .. "• Entanglement Max Distance: 27 studs\n"
            .. "• Turn Speed: 80\n\n"
            .. "Jane Doe (Noli Void Rush):\n"
            .. "• Min Distance: 55 studs, Max Distance: 125 studs\n"
            .. "• Trigger Timing (TTC): 1.10s (ping added auto), Turn Speed: 80\n"
            .. "• No-Resonance Close Range: 10 studs, No-Resonance TTC: 0.20s\n"
            .. "• Subtle Knockback Reduction: ON (61% Kept)\n\n"
            .. "Shedletsky (Noli Void Rush):\n"
            .. "• Min Distance: 30 studs, Max Distance: 125 studs\n"
            .. "• Trigger Timing (TTC): 0.67s (ping added auto), Turn Speed: 80\n"
            .. "• Subtle Knockback Reduction: ON (50% Kept)\n\n"
            .. "Guest 1337 (Noli Void Rush):\n"
            .. "• Punch Close Range: 8 studs, Trigger Timing (TTC): 0.05s, Turn Speed: 85\n"
            .. "• Subtle Knockback Reduction: ON (50% Kept)\n"
            .. "• Auto-disables when another Guest is alive (nerfed Helpless)\n\n"
            .. "These values are already loaded as the default settings for first-time users.",
        true
    )

    RecRightGroup:AddDivider()
    RecRightGroup:AddButton({
        Text = "Apply Recommended Settings",
        Tooltip = "Applies all recommended ranges and turn speeds and saves them to your config.",
        Func = function()
            Settings.KillerAutoParryRange = 18
            Settings.GashingWoundProfiles["Two Time"].StandingRange = 12
            Settings.GashingWoundProfiles["Two Time"].CrouchRange = 31
            Settings.GashingWoundProfiles["Two Time"].WalkMoveSpeed = 13
            Settings.GashingWoundProfiles["Two Time"].RunMoveSpeed = 15
            Settings.GashingWoundProfiles["Two Time"].MinMoveDistance = 20
            Settings.GashingWoundProfiles["Two Time"].MaxMoveDistance = 4
            Settings.GashingWoundProfiles["Two Time"].TurnSpeed = 80
            Settings.GashingWoundProfiles.Guest.MinChargeRange = 18
            Settings.GashingWoundProfiles.Guest.ChargeRange = 45
            Settings.GashingWoundProfiles.Guest.ParryPunch = true
            Settings.GashingWoundProfiles.Guest.PunchRange = 11
            Settings.GashingWoundProfiles.Guest.PunchAntiKnockback = true
            Settings.GashingWoundProfiles.Guest.PunchKnockbackKeep = 85
            Settings.GashingWoundProfiles.Guest.TurnSpeed = 80
            Settings.GashingWoundProfiles.Veeronica.MinBumpRange = 6
            Settings.GashingWoundProfiles.Veeronica.BumpRange = 10
            Settings.GashingWoundProfiles.Veeronica.AntiBump = true
            Settings.GashingWoundProfiles.Veeronica.KnockbackKeep = 0
            Settings.GashingWoundProfiles.Veeronica.TeleportToTarget = false
            Settings.GashingWoundProfiles.Veeronica.TurnSpeed = 86
            Settings.SurvivorParryProfiles.Shedletsky.MaxDistance = 22
            Settings.SurvivorParryProfiles.Shedletsky.TurnSpeed = 80
            Settings.SurvivorParryProfiles.Guest.MaxDistance = 20
            Settings.SurvivorParryProfiles.Guest.UsePunch = true
            Settings.SurvivorParryProfiles.Guest.UseChargeFallback = true
            Settings.SurvivorParryProfiles.Guest.ChargeMaxDistance = 22
            Settings.SurvivorParryProfiles.Guest.ChargeShiftLockDuration = 0.80
            Settings.SurvivorParryProfiles.Guest.TurnSpeed = 60
            Settings.SurvivorParryProfiles["Jane Doe"].MaxDistance = 27
            Settings.SurvivorParryProfiles["Jane Doe"].TurnSpeed = 80
            Settings.GuestReverseChargeTurnSpeed = 80
            Settings.GuestReverseChargeFlipDelay = 0.05
            Settings.NoliParryProfiles["Jane Doe"].MinDistance = 55
            Settings.NoliParryProfiles["Jane Doe"].MaxDistance = 125
            Settings.NoliParryProfiles["Jane Doe"].TriggerTTC = 1.10
            Settings.NoliParryProfiles["Jane Doe"].TurnSpeed = 80
            Settings.NoliParryProfiles["Jane Doe"].RequireResonance = false
            Settings.NoliParryProfiles["Jane Doe"].NoResCloseRange = 10
            Settings.NoliParryProfiles["Jane Doe"].NoResTriggerTTC = 0.20
            Settings.NoliParryProfiles["Jane Doe"].AntiKnockback = true
            Settings.NoliParryProfiles["Jane Doe"].KnockbackKeep = 61
            Settings.NoliParryProfiles["Jane Doe"].TimingRevision = 6
            Settings.NoliParryProfiles.Shedletsky.MinDistance = 30
            Settings.NoliParryProfiles.Shedletsky.MaxDistance = 125
            Settings.NoliParryProfiles.Shedletsky.TriggerTTC = 0.67
            Settings.NoliParryProfiles.Shedletsky.TurnSpeed = 80
            Settings.NoliParryProfiles.Shedletsky.AntiKnockback = true
            Settings.NoliParryProfiles.Shedletsky.KnockbackKeep = 50
            Settings.NoliParryProfiles.Shedletsky.TimingRevision = 9
            Settings.NoliParryProfiles.Guest.CloseRange = 8
            Settings.NoliParryProfiles.Guest.TriggerTTC = 0.05
            Settings.NoliParryProfiles.Guest.TurnSpeed = 85
            Settings.NoliParryProfiles.Guest.WallPopOut = true
            Settings.NoliParryProfiles.Guest.AntiKnockback = true
            Settings.NoliParryProfiles.Guest.KnockbackKeep = 50
            Settings.NoliParryProfiles.Guest.TimingRevision = 2
            Settings.StunImmunityHudEnabled = true
            Settings.StunImmunityShowInLobby = false
            Settings.StunImmunityHideWhenKiller = false
            Settings.StunImmunityHudScale = 87
            Settings.BloxyColaWarningEnabled = true
            Settings.BloxyColaWarningScale = 107
            Settings.BloxyColaDistanceScaling = 150
            Settings.BloxyColaCloseShrink = 61
            Settings.BloxyColaCloseShrinkRange = 66
            Settings.BloxyColaHeightOffset = -1.0
            Settings.BloxyColaMaxDistance = 103
            Settings.AbilityEspEnabled = true
            Settings.AbilityEspShowSurvivors = true
            Settings.AbilityEspShowKillers = true
            Settings.AbilityEspCooldownOnly = true
            Settings.AbilityEspShowTimer = true
            Settings.AbilityEspShowName = true
            Settings.AbilityEspHideSelf = true
            Settings.AbilityEspIconSize = 94
            Settings.AbilityEspDistanceScaling = 85
            Settings.AbilityEspCloseShrink = 64
            Settings.AbilityEspCloseShrinkRange = 120
            Settings.AbilityEspHeightOffset = 2.3
            Settings.AbilityEspMaxDistance = 150
            Settings.AbilityEspTimerSize = 42
            Settings.AbilityEspNameSize = 46
            Settings.StatusEspEnabled = true
            Settings.StatusEspShowSurvivors = true
            Settings.StatusEspShowKillers = true
            Settings.StatusEspHideSelf = true
            Settings.StatusEspVisibleEffects = makeDefaultVisibleEffects()
            Settings.StatusEspTextSize = 16
            Settings.StatusEspShowTimer = true
            Settings.StatusEspTimerSize = 15
            Settings.StatusEspShowBar = true
            Settings.StatusEspDistanceScaling = 13
            Settings.StatusEspCloseShrink = 21
            Settings.StatusEspCloseShrinkRange = 151
            Settings.StatusEspStackGap = 0
            Settings.StatusEspHeightOffset = 7.1
            Settings.StatusEspMaxDistance = 87

            runElevated(function()
                if Options.KillerAutoParryRangeSlider then
                    Options.KillerAutoParryRangeSlider:SetValue(18)
                end
                if Options.GuestReverseChargeTurnSpeed then
                    Options.GuestReverseChargeTurnSpeed:SetValue(80)
                end
                if Options.GuestReverseChargeFlipDelay then
                    Options.GuestReverseChargeFlipDelay:SetValue(0.05)
                end
                if Options.StunImmunityScaleSlider then
                    Options.StunImmunityScaleSlider:SetValue(87)
                end
                if Options.BloxyColaWarningScaleSlider then
                    Options.BloxyColaWarningScaleSlider:SetValue(107)
                end
                if Options.BloxyColaDistanceScalingSlider then
                    Options.BloxyColaDistanceScalingSlider:SetValue(150)
                end
                if Options.BloxyColaCloseShrinkSlider then
                    Options.BloxyColaCloseShrinkSlider:SetValue(61)
                end
                if Options.BloxyColaCloseShrinkRangeSlider then
                    Options.BloxyColaCloseShrinkRangeSlider:SetValue(66)
                end
                if Options.BloxyColaHeightSlider then
                    Options.BloxyColaHeightSlider:SetValue(-1.0)
                end
                if Options.BloxyColaMaxDistanceSlider then
                    Options.BloxyColaMaxDistanceSlider:SetValue(103)
                end
                if Options.AbilityEspIconSizeSlider then
                    Options.AbilityEspIconSizeSlider:SetValue(94)
                end
                if Options.AbilityEspDistanceScalingSlider then
                    Options.AbilityEspDistanceScalingSlider:SetValue(85)
                end
                if Options.AbilityEspCloseShrinkSlider then
                    Options.AbilityEspCloseShrinkSlider:SetValue(64)
                end
                if Options.AbilityEspCloseShrinkRangeSlider then
                    Options.AbilityEspCloseShrinkRangeSlider:SetValue(120)
                end
                if Options.AbilityEspHeightSlider then
                    Options.AbilityEspHeightSlider:SetValue(2.3)
                end
                if Options.AbilityEspMaxDistSlider then
                    Options.AbilityEspMaxDistSlider:SetValue(150)
                end
                if Options.AbilityEspTimerSizeSlider then
                    Options.AbilityEspTimerSizeSlider:SetValue(42)
                end
                if Options.AbilityEspNameSizeSlider then
                    Options.AbilityEspNameSizeSlider:SetValue(46)
                end
                if Options.StatusEspTextSizeSlider then
                    Options.StatusEspTextSizeSlider:SetValue(16)
                end
                if Toggles.StatusEspShowTimerToggle then
                    Toggles.StatusEspShowTimerToggle:SetValue(true)
                end
                if Options.StatusEspTimerSizeSlider then
                    Options.StatusEspTimerSizeSlider:SetValue(15)
                end
                if Toggles.StatusEspShowBarToggle then
                    Toggles.StatusEspShowBarToggle:SetValue(true)
                end
                if Options.StatusEspDistanceScalingSlider then
                    Options.StatusEspDistanceScalingSlider:SetValue(13)
                end
                if Options.StatusEspCloseShrinkSlider then
                    Options.StatusEspCloseShrinkSlider:SetValue(21)
                end
                if Options.StatusEspCloseShrinkRangeSlider then
                    Options.StatusEspCloseShrinkRangeSlider:SetValue(151)
                end
                if Options.StatusEspStackGapSlider then
                    Options.StatusEspStackGapSlider:SetValue(0)
                end
                if Options.StatusEspMaxDistSlider then
                    Options.StatusEspMaxDistSlider:SetValue(87)
                end
            end)
            if type(ToolkitState.stunImmunityHud) == "table" and type(ToolkitState.stunImmunityHud.applyScale) == "function" then
                ToolkitState.stunImmunityHud.applyScale()
            end
            if type(ToolkitState.colaWarning) == "table" and type(ToolkitState.colaWarning.updateAll) == "function" then
                ToolkitState.colaWarning.updateAll()
            end
            if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.updateAll) == "function" then
                ToolkitState.abilityEsp.updateAll()
            end
            if type(ToolkitState.statusEsp) == "table" and type(ToolkitState.statusEsp.updateAll) == "function" then
                ToolkitState.statusEsp.updateAll()
            end
        syncGWEditorControls()
        syncSurvivorEditorControls()
        if noliParry.syncEditorControls then
            noliParry.syncEditorControls()
        end
        saveSettingsToDisk(true)
        notify("Recommendations", "Applied all recommended settings and saved config.", 2.4)
    end,
    })
end)()

-- Config Tab
local ConfigLeftGroup = Tabs.Config:AddLeftGroupbox("Menu & Keybind", "wrench")

local InstructionsLabel

ConfigLeftGroup:AddLabel("Menu toggle key"):AddKeyPicker("MenuKeybind", {
    Default = currentGUIKeybind,
    NoUI = true,
    Text = "Menu toggle key",
    ChangedCallback = function(newKey)
        local keyName = if typeof(newKey) == "EnumItem" and newKey.EnumType == Enum.KeyCode
            then newKey.Name
            elseif type(newKey) == "string" and isValidKeybindName(newKey) then newKey
            else nil
        if keyName and keyName ~= currentGUIKeybind then
            currentGUIKeybind = keyName
            Settings.GUIKeybind = keyName
            saveSettingsToDisk(false)
            runElevated(function()
                if InstructionsLabel then
                    InstructionsLabel:SetText(formatConfigGuideText(keyName))
                end
            end)
            notify("GUI Keybind", "Menu toggle key set to " .. keyName, 2.2)
        end
    end,
})

Library.ToggleKeybind = Options.MenuKeybind

ConfigLeftGroup:AddButton({
    Text = "Save Config Now",
    Func = function()
        local ok = saveSettingsToDisk(true)
        notify(
            "Config",
            if ok then ("Saved to " .. CONFIG_PATH) else "File persistence unavailable in this executor.",
            2.2
        )
    end,
})

ConfigLeftGroup:AddButton({
    Text = "Unload Toolkit",
    DoubleClick = true,
    Tooltip = "Click twice to unload the menu.",
    Func = function()
        Library:Unload()
    end,
})

ConfigLeftGroup:AddDivider()
InstructionsLabel = ConfigLeftGroup:AddLabel(formatConfigGuideText(currentGUIKeybind), true)

local ConfigRightGroup = Tabs.Config:AddRightGroupbox("Toolkit Overview", "info")
ConfigRightGroup:AddLabel(
    "Killers: Anti Block + Slasher Gashing Wound Parry (Two Time backstab, Guest 1337 360° Charge) + Killer Auto Parry (Guest Parry Punch, Jane Doe with Resonance).\n\nSurvivors: Per-survivor 1x1x1x1 Parry (Jane Doe, Shedletsky, Chance).\n\nSkins: Client-only Legacy Two Time.",
    true
)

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
            notify("Anti Block", "Cancelled an M1 aimed at a blocking Guest.", 2)
        end

        return
    end

    if route == "UseActorAbility"
        and connectionType == "REMOTE_EVENT"
        and (abilityName == "Slash" or abilityName == "Axe" or abilityName == "Punch")
        and noliParry.triggerManualSlashKnockback then
        noliParry.triggerManualSlashKnockback(abilityName)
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
        notify("Killer Auto Parry", "Used " .. abilityName .. " vs " .. sourceLabel, 1.8)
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

local tryGashingWoundFromSound = nil
local tryGashingWoundOnTwoTime = nil

local function checkKillerParrySound(sound)
    if (not Settings.KillerAutoParry and not Settings.GashingWoundParry) or genv.__ForsakenToolkitGeneration ~= executionGeneration then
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

    -- Priority: Slasher Gashing Wound parry & Guest punch tracking (independent of KillerAutoParry/Ignore)
    if type(tryGashingWoundFromSound) == "function" then
        local gwFired, gwDeferred = tryGashingWoundFromSound(sound, sourceSurvivor, soundId)
        if gwFired or gwDeferred then
            return
        end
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

    local baseRange = math.clamp(tonumber(Settings.KillerAutoParryRange) or 17, 8, 35)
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

    local baseRange = math.clamp(tonumber(Settings.KillerAutoParryRange) or 17, 8, 35)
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
                                        if matchesAnim then
                                            if entryFamily == "TwoTime"
                                                and Settings.GashingWoundParry
                                                and type(tryGashingWoundOnTwoTime) == "function" then
                                                local gwFired, gwDeferred = tryGashingWoundOnTwoTime(survivor, track, "backstab anim")
                                                if gwFired or gwDeferred then
                                                    fired = true
                                                    break
                                                end
                                            end
                                            if tryFireKillerParry(character, abilityName, track, survivor.Name .. " (anim)") then
                                                fired = true
                                                break
                                            end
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
                                if matchesSound and sFamily and isConditionSatisfiedForFamily(sFamily, survivor) then
                                    if sFamily == "TwoTime"
                                        and Settings.GashingWoundParry
                                        and type(tryGashingWoundOnTwoTime) == "function" then
                                        local gwFired, gwDeferred = tryGashingWoundOnTwoTime(survivor, desc, "backstab sound")
                                        if gwFired or gwDeferred then
                                            fired = true
                                            break
                                        end
                                    end
                                    if tryFireKillerParry(character, abilityName, desc, survivor.Name .. " (sound)") then
                                        fired = true
                                        break
                                    end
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

-- Survivor Auto Counter: counters close-range 1x1x1x1 Entanglement by firing
-- Jane Doe's Hatchet (Axe) right before Entanglement lands (before its 5s
-- Helpless locks abilities), so the 0.75s Axe windup finishes right after
-- Entanglement pulls you in and before 1x1x1x1 can Slash you.
local ActorsModuleScript = ReplicatedStorage:FindFirstChild("Modules")
    and ReplicatedStorage.Modules:FindFirstChild("Gameplay")
    and ReplicatedStorage.Modules.Gameplay:FindFirstChild("Actors")
local ActorsModule = nil
if ActorsModuleScript and ActorsModuleScript:IsA("ModuleScript") then
    local ok, mod = safeRequire(ActorsModuleScript)
    if ok and type(mod) == "table" then
        ActorsModule = mod
    end
end

local ProjectileReplicationScript = ReplicatedStorage:FindFirstChild("Systems")
    and ReplicatedStorage.Systems:FindFirstChild("Player")
    and ReplicatedStorage.Systems.Player:FindFirstChild("Game")
    and ReplicatedStorage.Systems.Player.Game:FindFirstChild("ProjectileReplication")
local ProjectileReplicationModule = nil
if ProjectileReplicationScript and ProjectileReplicationScript:IsA("ModuleScript") then
    local ok, mod = safeRequire(ProjectileReplicationScript)
    if ok and type(mod) == "table" then
        ProjectileReplicationModule = mod
    end
end

local SURVIVOR_ENTANGLEMENT_COUNTERS = {
    JaneDoe = {
        ProfileKey = "Jane Doe",
        Ability = "Axe",
        Windup = 0.75,
        PreFireTime = 0.52,
        Label = "Jane Doe (Hatchet)",
        IsJaneDoe = true,
        IsChance = false,
        IgnoreDistance = false,
    },
    JaneDoeMasked = {
        ProfileKey = "Jane Doe",
        Ability = "Axe",
        Windup = 0.75,
        PreFireTime = 0.52,
        Label = "Jane Doe (Hatchet)",
        IsJaneDoe = true,
        IsChance = false,
        IgnoreDistance = false,
    },
    Shedletsky = {
        ProfileKey = "Shedletsky",
        Ability = "Slash",
        Windup = 0.55,
        PreFireTime = 0.48,
        Label = "Shedletsky (Slash)",
        IsJaneDoe = false,
        IsChance = false,
        IgnoreDistance = false,
    },
    ShedletskyMasked = {
        ProfileKey = "Shedletsky",
        Ability = "Slash",
        Windup = 0.55,
        PreFireTime = 0.48,
        Label = "Shedletsky (Slash)",
        IsJaneDoe = false,
        IsChance = false,
        IgnoreDistance = false,
    },
    Chance = {
        ProfileKey = "Chance",
        Ability = "Shoot",
        Windup = 0.9,
        PreFireTime = 0.54,
        Label = "Chance (One Shot)",
        IsJaneDoe = false,
        IsChance = true,
        IgnoreDistance = true,
    },
    ChanceMasked = {
        ProfileKey = "Chance",
        Ability = "Shoot",
        Windup = 0.9,
        PreFireTime = 0.54,
        Label = "Chance (One Shot)",
        IsJaneDoe = false,
        IsChance = true,
        IgnoreDistance = true,
    },
    Guest1337 = {
        ProfileKey = "Guest",
        Ability = "Punch",
        Windup = 0.6,
        PreFireTime = 0.48,
        Label = "Guest 1337 (Punch)",
        IsJaneDoe = false,
        IsChance = false,
        IsGuest = true,
        IgnoreDistance = false,
    },
    Guest1337Masked = {
        ProfileKey = "Guest",
        Ability = "Punch",
        Windup = 0.6,
        PreFireTime = 0.48,
        Label = "Guest 1337 (Punch)",
        IsJaneDoe = false,
        IsChance = false,
        IsGuest = true,
        IgnoreDistance = false,
    },
}

local CHANCE_AIM_ANIM_ID = "133491532453922"
local CHANCE_END_ANIM_IDS = {
    ["90499469533503"] = true,  -- GunFire
    ["82516682306810"] = true,  -- GunFail
    ["118647044497447"] = true, -- GunExplode
}

local DEFAULT_1X_ENTANGLEMENT_ANIM_ID = "133272604443790"
local DEFAULT_1X_ENTANGLEMENT_ACTIVATE_SOUND_ID = "105934041806374"

local entanglementParryState = {
    LastCounterTime = 0,
    LastNotification = 0,
    CountersFired = 0,
    LastTriggerReason = nil,
    TriggeredSignals = {},
    SoundStartedAt = {},
    FaceKiller = nil,
    FaceStartedAt = 0,
    FaceUntil = 0,
    FaceTurnSpeed = 40,
    FaceIsChance = false,
    FaceAbility = nil,
    ChargeSeenActive = false,
    ChargeEndedAt = 0,
    SavedAutoRotateHumanoid = nil,
    SavedAutoRotateValue = nil,
    SavedShiftLockCharacter = nil,
    SavedDisableShiftLockValue = nil,
    SavedRotationType = nil,
    LastPrune = 0,
}

local function restoreAutoRotate()
    entanglementParryState.SavedAutoRotateHumanoid = nil
    entanglementParryState.SavedAutoRotateValue = nil
    entanglementParryState.SavedShiftLockCharacter = nil
    entanglementParryState.SavedDisableShiftLockValue = nil
    entanglementParryState.SavedRotationType = nil
    ToolkitState.turnLock.release("FT_1x")
end

function entanglementParryState.applyTurnLock(character, myHum)
    ToolkitState.turnLock.apply("FT_1x", character, myHum)
end

local function resetEntanglementParryState()
    table.clear(entanglementParryState.TriggeredSignals)
    table.clear(entanglementParryState.SoundStartedAt)
    entanglementParryState.FaceKiller = nil
    entanglementParryState.FaceStartedAt = 0
    entanglementParryState.FaceUntil = 0
    entanglementParryState.FaceIsChance = false
    entanglementParryState.FaceAbility = nil
    entanglementParryState.ChargeSeenActive = false
    entanglementParryState.ChargeEndedAt = 0
    restoreAutoRotate()
end

local function is1x1x1x1Model(model)
    return model ~= nil and type(model.Name) == "string" and string.find(model.Name, "1x1x1x1", 1, true) ~= nil
end

local function getActorForCharacter(charModel)
    if type(ActorsModule) ~= "table" or type(ActorsModule.CurrentActors) ~= "table" or not charModel then
        return nil
    end
    local player = Players:GetPlayerFromCharacter(charModel)
    if player and ActorsModule.CurrentActors[player] then
        return ActorsModule.CurrentActors[player]
    end
    return ActorsModule.CurrentActors[charModel]
end

function entanglementParryState.isGuestStillCharging(character, myHum)
    if not character then
        return false
    end
    local speedMults = character:FindFirstChild("SpeedMultipliers")
    if speedMults and speedMults:FindFirstChild("Guest1337Charge") then
        return true
    end
    local myActor = getActorForCharacter(character)
    if type(myActor) == "table" then
        local anims = myActor.Animations
        local chargeTrack = type(anims) == "table" and anims.Charge or nil
        if typeof(chargeTrack) == "Instance" and chargeTrack:IsA("AnimationTrack") and chargeTrack.IsPlaying then
            return true
        end
    end
    local animator = myHum and myHum:FindFirstChildOfClass("Animator")
    if animator then
        local cfgChargeId = nil
        if type(myActor) == "table" and type(myActor.Config) == "table" and type(myActor.Config.Animations) == "table" then
            local raw = myActor.Config.Animations.Charge
            if type(raw) == "string" then
                cfgChargeId = normalizeAssetId(raw)
            end
        end
        for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
            if tr.IsPlaying then
                local anim = tr.Animation
                local animId = anim and normalizeAssetId(anim.AnimationId) or nil
                if animId == "106014898528300" or (cfgChargeId and animId == cfgChargeId) then
                    return true
                end
                local nm = (anim and anim.Name ~= "" and anim.Name) or tr.Name
                if type(nm) == "string" and string.find(string.lower(nm), "charge", 1, true) then
                    return true
                end
            end
        end
    end
    return false
end

local function get1xEntanglementSignatures(killerModel)
    local animIds = { [DEFAULT_1X_ENTANGLEMENT_ANIM_ID] = true }
    local activateSoundIds = { [DEFAULT_1X_ENTANGLEMENT_ACTIVATE_SOUND_ID] = true }
    local swordsName = "Swords"

    local actor = getActorForCharacter(killerModel)
    if type(actor) == "table" and type(actor.Config) == "table" then
        local anims = actor.Config.Animations
        if type(anims) == "table" and type(anims.Entanglement) == "string" then
            local norm = normalizeAssetId(anims.Entanglement)
            if norm then
                animIds[norm] = true
            end
        end
        local sounds = actor.Config.Sounds
        if type(sounds) == "table" and sounds.EntanglementActivate ~= nil then
            if type(sounds.EntanglementActivate) == "string" then
                local norm = normalizeAssetId(sounds.EntanglementActivate)
                if norm then
                    activateSoundIds[norm] = true
                end
            elseif type(sounds.EntanglementActivate) == "table" and type(sounds.EntanglementActivate.SoundId) == "string" then
                local norm = normalizeAssetId(sounds.EntanglementActivate.SoundId)
                if norm then
                    activateSoundIds[norm] = true
                end
            end
        end
        local instances = actor.Config.Instances
        if type(instances) == "table" and typeof(instances.SwordsTemplate) == "Instance" then
            swordsName = instances.SwordsTemplate.Name
        end
    end

    return animIds, activateSoundIds, swordsName
end

local function doesKillerHaveResonance(killerModel)
    if killerModel and isTruthyStackableAttr(killerModel:GetAttribute("Resonance")) then
        return true
    end

    if type(StatusesModule) == "table" and killerModel then
        local killerPlayer = Players:GetPlayerFromCharacter(killerModel)
        local current = StatusesModule.CurrentStatuses
        if type(current) == "table" then
            if killerPlayer and type(current[killerPlayer]) == "table" and current[killerPlayer].Resonance ~= nil then
                return true
            end
            if type(current[killerModel]) == "table" and current[killerModel].Resonance ~= nil then
                return true
            end
        end
        local ok, hasStatus = pcall(function()
            if killerPlayer and StatusesModule:PlayerHasStatus(killerPlayer, "Resonance") ~= nil then
                return true
            end
            if StatusesModule:PlayerHasStatus(killerModel, "Resonance") ~= nil then
                return true
            end
            return false
        end)
        if ok and hasStatus then
            return true
        end
    end

    -- Jane Doe's Hatchet button displays "Lv. X" in Charges whenever Resonance is active.
    local axeBtn = getAbilityButton("Axe")
    local charges = axeBtn and axeBtn:FindFirstChild("Charges")
    if charges and charges:IsA("TextLabel") and charges.Text ~= "" then
        return true
    end

    local myActor = getActorForCharacter(LocalPlayer.Character)
    local axeAbility = myActor and myActor.Behavior and myActor.Behavior.Abilities and myActor.Behavior.Abilities.Axe
    if type(axeAbility) == "table" and (tonumber(axeAbility.ChargeDuration) or 0) > 0 then
        return true
    end

    return false
end

local function getSurvivorEntanglementCounterSpec()
    local character = LocalPlayer.Character
    if not character or character.Parent ~= SurvivorsFolder then
        return nil, nil, nil
    end
    local spec = SURVIVOR_ENTANGLEMENT_COUNTERS[character.Name]
    if not spec then
        return nil, nil, nil
    end
    local profile = Settings.SurvivorParryProfiles[spec.ProfileKey]
    if type(profile) ~= "table" then
        profile = cloneDefaultSurvivorProfile(spec.ProfileKey)
        Settings.SurvivorParryProfiles[spec.ProfileKey] = profile
    end
    return character, spec, profile
end

local function getChanceGunCharges(character)
    local myActor = getActorForCharacter(character)
    if type(myActor) == "table" then
        local shootAb = myActor.Behavior and myActor.Behavior.Abilities and myActor.Behavior.Abilities.Shoot
        if type(shootAb) == "table" and tonumber(shootAb.CurrentCharges) ~= nil then
            return tonumber(shootAb.CurrentCharges) :: number
        end
    end
    local shootBtn = getAbilityButton("Shoot")
    local chargesLabel = shootBtn and shootBtn:FindFirstChild("Charges")
    if chargesLabel and chargesLabel:IsA("TextLabel") then
        local parsed = tonumber(string.match(chargesLabel.Text or "", "%d+"))
        if parsed ~= nil then
            return parsed
        end
    end
    return 0
end

local function isChanceAnimState(character)
    local hum = character and character:FindFirstChildOfClass("Humanoid")
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if not animator then
        return false, false
    end

    local aimIds = { [CHANCE_AIM_ANIM_ID] = true }
    local endIds = {}
    for id in pairs(CHANCE_END_ANIM_IDS) do
        endIds[id] = true
    end
    local myActor = getActorForCharacter(character)
    local anims = myActor and myActor.Config and myActor.Config.Animations
    if type(anims) == "table" then
        local aimNorm = normalizeAssetId(anims.AimGun)
        if aimNorm then
            aimIds[aimNorm] = true
        end
        for _, key in ipairs({ "GunFire", "GunFail", "GunExplode" }) do
            local endNorm = normalizeAssetId(anims[key])
            if endNorm then
                endIds[endNorm] = true
            end
        end
    end

    local isAiming = false
    local hasEnded = false
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        if track.IsPlaying then
            local anim = track.Animation
            local animId = anim and normalizeAssetId(anim.AnimationId) or nil
            local name = (anim and anim.Name ~= "" and anim.Name) or track.Name
            if (animId and endIds[animId]) or name == "GunFire" or name == "GunFail" or name == "GunExplode" then
                if track.TimePosition >= 0.04 then
                    hasEnded = true
                end
            elseif (animId and aimIds[animId]) or name == "AimGun" then
                isAiming = true
            end
        end
    end
    return isAiming, hasEnded
end

function entanglementParryState.resolveReadyAbility(character, spec, profile, killerModel, dist)
    if not Settings.SurvivorParryEnabled or not profile or profile.Enabled ~= true then
        return nil, nil
    end
    if (os.clock() - entanglementParryState.LastCounterTime) < 1.2 then
        return nil, nil
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        return nil, nil
    end
    if character:GetAttribute("Ragdolling") == true
        or character:GetAttribute("IsRagdolled") == true
        or character:GetAttribute("AbilitiesDisabled") == true then
        return nil, nil
    end
    if type(StatusesModule) == "table" then
        local current = StatusesModule.CurrentStatuses
        if type(current) == "table" and type(current[LocalPlayer]) == "table" then
            if current[LocalPlayer].Helpless ~= nil or current[LocalPlayer].Stunned ~= nil then
                return nil, nil
            end
        end
    end

    local myActor = getActorForCharacter(character)

    local function isSingleAbilityReady(abilityName, requirePositiveCharges)
        if type(myActor) == "table" then
            if type(myActor.DisabledAbilities) == "table" and myActor.DisabledAbilities[abilityName] then
                return false
            end
            if noliParry.isActorCooldownActive(myActor, abilityName) then
                return false
            end
            local ab = myActor.Behavior and myActor.Behavior.Abilities and myActor.Behavior.Abilities[abilityName]
            if type(ab) == "table" and ab.Disabled == true then
                return false
            end
        end

        local abilityBtn = getAbilityButton(abilityName)
        if not isAbilityOffCooldown(abilityBtn) then
            return false
        end
        if requirePositiveCharges and abilityBtn then
            local chargesLbl = abilityBtn:FindFirstChild("Charges")
            if chargesLbl and chargesLbl:IsA("TextLabel") then
                local chargesNum = tonumber(chargesLbl.Text)
                if chargesNum ~= nil and chargesNum <= 0 then
                    return false
                end
            end
        end
        return true
    end

    if spec.IsGuest then
        local wantPunch = profile.UsePunch ~= false
        local wantCharge = profile.UseChargeFallback ~= false
        if wantPunch and isSingleAbilityReady("Punch", true) then
            local punchMax = math.clamp(tonumber(profile.MaxDistance) or 22, 10, 40)
            if type(dist) == "number" and dist > punchMax then
                return nil, nil
            end
            return "Punch", spec.Windup or 0.6
        end
        if wantCharge and isSingleAbilityReady("Charge", false) then
            local chargeMax = math.clamp(tonumber(profile.ChargeMaxDistance) or 30, 10, 50)
            if type(dist) == "number" and dist > chargeMax then
                return nil, nil
            end
            local chargeDur = (type(myActor) == "table" and type(myActor.Config) == "table" and tonumber(myActor.Config.ChargingDuration)) or 1.2
            return "Charge", chargeDur
        end
        return nil, nil
    end

    if type(myActor) == "table" and spec.IsJaneDoe and type(myActor.State) == "table" and myActor.State.IsCrystalEquipped == true then
        return nil, nil
    end
    if not isSingleAbilityReady(spec.Ability, false) then
        return nil, nil
    end
    if spec.IsJaneDoe and profile.RequireResonance == true and not doesKillerHaveResonance(killerModel) then
        return nil, nil
    end
    if spec.IsChance then
        local minCharges = math.clamp(tonumber(profile.MinCharges) or 1, 1, 3)
        if getChanceGunCharges(character) < minCharges then
            return nil, nil
        end
    end

    return spec.Ability, spec.Windup
end

local function isSurvivorCounterReady(character, spec, profile, killerModel, dist)
    local chosenAbility = entanglementParryState.resolveReadyAbility(character, spec, profile, killerModel, dist)
    return chosenAbility ~= nil
end

local function hasProjectileClearPath(fromPos, toPos, ignoreInstance)
    local delta = toPos - fromPos
    if delta.Magnitude <= 0.15 then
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
    if typeof(ignoreInstance) == "Instance" then
        table.insert(filter, ignoreInstance)
    end
    params.FilterDescendantsInstances = filter
    params.RespectCanCollide = true
    params.CollisionGroup = "Killers"
    params.IgnoreWater = true

    if workspace:Raycast(fromPos, delta, params) ~= nil then
        return false
    end
    if workspace:Raycast(toPos, -delta, params) ~= nil then
        return false
    end
    return true
end

-- Strict direct-hit aim check during late Entanglement windup:
-- requires survivor to be lined up in front of 1x1x1x1 within the actual
-- Swords (3.0) + CollisionHitbox (2.5) direct-hit corridor (~2.65 studs lateral)
-- with clear unobstructed path, so sideways/behind/wide misses never trigger.
local function isDirectEntanglementWindupHit(killerRoot, myRoot)
    local kPos = killerRoot.Position
    local myPos = myRoot.Position
    local flatDist = Vector3.new(myPos.X - kPos.X, 0, myPos.Z - kPos.Z).Magnitude
    local myVel = myRoot.AssemblyLinearVelocity
    local flatLead = Vector3.new(myVel.X, 0, myVel.Z) * 0.08
    if flatLead.Magnitude > 2.0 then
        flatLead = flatLead.Unit * 2.0
    end
    local predMy = myPos + flatLead

    if math.abs(predMy.Y - kPos.Y) > 3.5 then
        return false
    end

    local kLook = Vector3.new(killerRoot.CFrame.LookVector.X, 0, killerRoot.CFrame.LookVector.Z)
    if kLook.Magnitude < 0.05 then
        return false
    end
    local kDir = kLook.Unit

    local flatDelta = Vector3.new(predMy.X - kPos.X, 0, predMy.Z - kPos.Z)
    local fwd = flatDelta:Dot(kDir)
    if flatDist <= 4.0 then
        if fwd < -0.35 then
            return false
        end
    elseif fwd <= 0.2 then
        return false
    end

    local lat = (flatDelta - kDir * math.max(0, fwd)).Magnitude
    if lat > 2.65 then
        return false
    end

    return hasProjectileClearPath(
        Vector3.new(kPos.X, kPos.Y + 0.35, kPos.Z),
        Vector3.new(predMy.X, predMy.Y + 0.35, predMy.Z),
        nil
    )
end

local function faceKillerHorizontally(myRoot, killerRoot, dt, turnSpeedOverride, useTrackingLead, targetVelOverride, targetPosOverride)
    if not myRoot or not killerRoot or not myRoot.Parent or not killerRoot.Parent then
        return
    end
    local myPos = myRoot.Position
    local kPos = if typeof(targetPosOverride) == "Vector3" then targetPosOverride else killerRoot.Position
    if useTrackingLead then
        local kVel = if typeof(targetVelOverride) == "Vector3" then targetVelOverride else killerRoot.AssemblyLinearVelocity
        local flatLead = Vector3.new(kVel.X, 0, kVel.Z) * 0.055
        if flatLead.Magnitude > 2.2 then
            flatLead = flatLead.Unit * 2.2
        end
        kPos = kPos + flatLead
    end
    local targetPos = Vector3.new(kPos.X, myPos.Y, kPos.Z)
    local flatTgt = targetPos - myPos
    if flatTgt.Magnitude <= 0.35 then
        return
    end

    local turnSpeed = math.clamp(tonumber(turnSpeedOverride) or entanglementParryState.FaceTurnSpeed or 40, 1, 100)
    local curLook = myRoot.CFrame.LookVector
    local flatCur = Vector3.new(curLook.X, 0, curLook.Z)
    if turnSpeed >= 100 or flatCur.Magnitude <= 0.01 then
        myRoot.CFrame = CFrame.lookAt(myPos, targetPos)
        return
    end

    -- 1 = ~0.75 rad/s (slow), 40 = ~12.25 rad/s (normal Forsaken turn speed), 99 = ~55.75 rad/s, 100 = instant
    local t = (turnSpeed - 1) / 98
    local radPerSec = 0.75 + 55 * (t ^ 1.7)
    local maxStep = radPerSec * math.clamp(dt or 0.016, 0, 0.1)

    local curDir = flatCur.Unit
    local tgtDir = flatTgt.Unit
    local curYaw = math.atan2(-curDir.X, -curDir.Z)
    local tgtYaw = math.atan2(-tgtDir.X, -tgtDir.Z)
    local diff = (tgtYaw - curYaw + math.pi) % (2 * math.pi) - math.pi

    if math.abs(diff) <= maxStep then
        myRoot.CFrame = CFrame.lookAt(myPos, targetPos)
    else
        local newYaw = curYaw + math.clamp(diff, -maxStep, maxStep)
        myRoot.CFrame = CFrame.new(myPos) * CFrame.Angles(0, newYaw, 0)
    end
end

local function tryFireEntanglementCounter(character, spec, profile, killerModel, triggerSignal, reasonLabel)
    local now = os.clock()
    local prev = entanglementParryState.TriggeredSignals[triggerSignal]
    if prev and (now - prev) < 1.5 then
        return false
    end
    local dist = nil
    local myRootCheck = character:FindFirstChild("HumanoidRootPart")
    local killerRootCheck = killerModel and killerModel:FindFirstChild("HumanoidRootPart")
    if myRootCheck and killerRootCheck and myRootCheck:IsA("BasePart") and killerRootCheck:IsA("BasePart") then
        dist = (killerRootCheck.Position - myRootCheck.Position).Magnitude
    end
    local chosenAbility, chosenWindup = entanglementParryState.resolveReadyAbility(character, spec, profile, killerModel, dist)
    if not chosenAbility then
        return false
    end

    entanglementParryState.TriggeredSignals[triggerSignal] = now
    entanglementParryState.LastCounterTime = now
    entanglementParryState.LastTriggerReason = reasonLabel

    if profile.AutoFace == true and killerModel then
        local turnSpeed = math.clamp(tonumber(profile.TurnSpeed) or 40, 1, 100)
        local myHum = character:FindFirstChildOfClass("Humanoid")
        entanglementParryState.applyTurnLock(character, myHum)
        entanglementParryState.FaceTurnSpeed = turnSpeed
        entanglementParryState.FaceIsChance = spec.IsChance == true
        entanglementParryState.FaceAbility = chosenAbility
        entanglementParryState.ChargeSeenActive = false
        entanglementParryState.ChargeEndedAt = 0
        entanglementParryState.FaceStartedAt = now
        local myRoot = character:FindFirstChild("HumanoidRootPart")
        local killerRoot = killerModel:FindFirstChild("HumanoidRootPart")
        if myRoot and killerRoot and myRoot:IsA("BasePart") and killerRoot:IsA("BasePart") then
            faceKillerHorizontally(myRoot, killerRoot, 0.016, turnSpeed, spec.IsChance == true or chosenAbility == "Charge")
            if chosenAbility == "Charge" and myHum then
                local flatToK = Vector3.new(killerRoot.Position.X - myRoot.Position.X, 0, killerRoot.Position.Z - myRoot.Position.Z)
                if flatToK.Magnitude > 0.2 then
                    pcall(function()
                        myHum:Move(flatToK.Unit, false)
                    end)
                end
            end
        end
        entanglementParryState.FaceKiller = killerModel
        if chosenAbility == "Charge" then
            local chargeLockSec = math.clamp(tonumber(profile.ChargeShiftLockDuration) or 0.75, 0.10, 1.75)
            entanglementParryState.FaceUntil = now + chargeLockSec
        else
            entanglementParryState.FaceUntil = now + (chosenWindup or spec.Windup or 0.6) + (if spec.IsChance then 0.35 else 0.25)
        end
    end

    -- Synchronous dispatch so UseActorAbility reaches server before Entanglement applies Helpless
    pcall(originalFireServerConnection, Network, "UseActorAbility", "REMOTE_EVENT", chosenAbility)

    local sentAt = now
    task.delay(0.18, function()
        if genv.__ForsakenToolkitGeneration ~= executionGeneration then
            return
        end
        local myActor = getActorForCharacter(character)
        local didEnterCooldown = noliParry.isActorCooldownActive(myActor, chosenAbility)
            or not isAbilityOffCooldown(getAbilityButton(chosenAbility))
        local wasHelplessBlocked = (character:GetAttribute("AbilitiesDisabled") == true) and not didEnterCooldown

        if wasHelplessBlocked then
            if entanglementParryState.FaceKiller == killerModel then
                entanglementParryState.FaceKiller = nil
                entanglementParryState.FaceIsChance = false
                entanglementParryState.FaceAbility = nil
                restoreAutoRotate()
            end
            if (sentAt - entanglementParryState.LastNotification) >= 1.5 then
                entanglementParryState.LastNotification = sentAt
                notify("Entanglement Counter", chosenAbility .. " blocked by Helpless (" .. reasonLabel .. ")", 1.8)
            end
            return
        end

        entanglementParryState.CountersFired += 1
        if (sentAt - entanglementParryState.LastNotification) >= 1.5 then
            entanglementParryState.LastNotification = sentAt
            notify("Entanglement Counter", "Used " .. chosenAbility .. " (" .. spec.ProfileKey .. ") vs 1x1x1x1 (" .. reasonLabel .. ")", 1.8)
        end
    end)

    return true
end

local function checkIncomingEntanglementProjectiles(character, spec, profile, myRoot, killerModel, dist, swordsName)
    if type(ProjectileReplicationModule) ~= "table" or type(ProjectileReplicationModule.Projectiles) ~= "table" then
        return false
    end

    local myPos = myRoot.Position
    local myVel = myRoot.AssemblyLinearVelocity
    local flatMyVel = Vector3.new(myVel.X, 0, myVel.Z)
    local maxTca = if spec.IgnoreDistance then 0.55 else 0.35

    for uuid, proj in pairs(ProjectileReplicationModule.Projectiles) do
        if type(proj) == "table" and proj.Running ~= false and typeof(proj.Model) == "Instance" and proj.Model.Parent ~= nil then
            local vel = proj.InitialVelocity or proj.CurrentVelocity
            local speed = if typeof(vel) == "Vector3" then vel.Magnitude else 0
            local gravity = math.abs(tonumber(proj.Gravity) or 0)
            local isEntanglementProj = proj.Model.Name == swordsName
                or (speed >= 135 and speed <= 165 and gravity < 1)

            if isEntanglementProj and typeof(vel) == "Vector3" and speed >= 50 then
                local okPivot, pivot = pcall(function()
                    return proj.Model:GetPivot()
                end)
                if okPivot and typeof(pivot) == "CFrame" then
                    local pPos = pivot.Position
                    local flatPVel = Vector3.new(vel.X, 0, vel.Z)
                    if flatPVel.Magnitude > 1 then
                        local flatPDir = flatPVel.Unit
                        local flatRel = Vector3.new(myPos.X - pPos.X, 0, myPos.Z - pPos.Z)
                        local along = flatRel:Dot(flatPDir)

                        -- Only consider projectiles still approaching (or currently overlapping) us
                        if along >= -1.5 and along <= (dist + 6) then
                            local vRel = flatPVel - flatMyVel
                            local vRelSq = vRel:Dot(vRel)
                            local tca = if vRelSq > 1
                                then math.clamp(flatRel:Dot(vRel) / vRelSq, 0, maxTca)
                                else 0

                            local predProj = pPos + vel * tca
                            local predMy = myPos + flatMyVel * tca
                            local horizErr = Vector3.new(predMy.X - predProj.X, 0, predMy.Z - predProj.Z).Magnitude
                            local vertErr = math.abs(predMy.Y - predProj.Y)

                            -- Exact direct-hit check: Swords half-width (1.5) + CollisionHitbox half-width (1.25) = 2.75 studs
                            if horizErr <= 2.9 and vertErr <= 3.25 and hasProjectileClearPath(pPos, predProj, proj.Model) then
                                local sigKey = "proj:" .. tostring(uuid)
                                if tryFireEntanglementCounter(character, spec, profile, killerModel, sigKey, "direct projectile") then
                                    return true
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    return false
end

local function checkEntanglementWindupAnim(character, spec, profile, myRoot, killer, killerRoot, dist, animIds)
    -- At <= 28 studs, waiting for CreateProjectile arrives too late to beat Helpless
    -- because Swords fly at 150 studs/s (< 186ms flight time). Fire near the end
    -- of the 0.75s windup while 1x1x1x1 is directly lined up on us.
    if dist > 28 then
        return false
    end

    local preFireTime = tonumber(spec.PreFireTime) or 0.50
    local kHumanoid = killer:FindFirstChildOfClass("Humanoid")
    local kAnimator = kHumanoid and kHumanoid:FindFirstChildOfClass("Animator")
    if not kAnimator then
        return false
    end

    for _, track in ipairs(kAnimator:GetPlayingAnimationTracks()) do
        if track.IsPlaying then
            local anim = track.Animation
            local animId = anim and normalizeAssetId(anim.AnimationId) or nil
            local trackName = (anim and anim.Name ~= "" and anim.Name) or track.Name
            local isEntAnim = (animId ~= nil and animIds[animId] == true)
                or trackName == "Entanglement"
            if isEntAnim
                and track.TimePosition >= preFireTime
                and track.TimePosition <= 0.78
                and isDirectEntanglementWindupHit(killerRoot, myRoot) then
                if tryFireEntanglementCounter(character, spec, profile, killer, track, "direct windup") then
                    return true
                end
            end
        end
    end

    return false
end

local function scanEntanglementProjectilesFast()
    if not Settings.SurvivorParryEnabled then
        return
    end
    local character, spec, profile = getSurvivorEntanglementCounterSpec()
    if not character or not spec or not profile or profile.Enabled ~= true then
        return
    end
    local myRoot = character:FindFirstChild("HumanoidRootPart")
    if not myRoot or not myRoot:IsA("BasePart") then
        return
    end

    local maxRange = if spec.IgnoreDistance
        then 90
        elseif spec.IsGuest then math.max(
            if profile.UsePunch ~= false then math.clamp(tonumber(profile.MaxDistance) or 22, 10, 40) else 0,
            if profile.UseChargeFallback ~= false then math.clamp(tonumber(profile.ChargeMaxDistance) or 30, 10, 50) else 0
        )
        else math.clamp(tonumber(profile.MaxDistance) or 22, 10, 40)
    if maxRange <= 0 then
        return
    end
    local maxVert = if spec.IgnoreDistance then 25 else 10
    for _, killer in ipairs(KillersFolder:GetChildren()) do
        if is1x1x1x1Model(killer) then
            local killerRoot = killer:FindFirstChild("HumanoidRootPart")
            if killerRoot and killerRoot:IsA("BasePart") then
                local dist = (killerRoot.Position - myRoot.Position).Magnitude
                if dist <= maxRange
                    and math.abs(killerRoot.Position.Y - myRoot.Position.Y) <= maxVert
                    and isSurvivorCounterReady(character, spec, profile, killer, dist) then
                    local animIds, _, swordsName = get1xEntanglementSignatures(killer)
                    if checkIncomingEntanglementProjectiles(character, spec, profile, myRoot, killer, dist, swordsName) then
                        break
                    end
                    if checkEntanglementWindupAnim(character, spec, profile, myRoot, killer, killerRoot, dist, animIds) then
                        break
                    end
                end
            end
        end
    end
end

ToolkitState.connect(RunService.RenderStepped, function(dt)
    if genv.__ForsakenToolkitGeneration ~= executionGeneration then
        return
    end

    scanEntanglementProjectilesFast()

    if entanglementParryState.FaceKiller == nil then
        return
    end

    local now = os.clock()
    local character, spec, profile = getSurvivorEntanglementCounterSpec()
    local killer = entanglementParryState.FaceKiller
    if not character or not spec or not profile or profile.AutoFace ~= true or not killer or killer.Parent ~= KillersFolder then
        entanglementParryState.FaceKiller = nil
        entanglementParryState.FaceIsChance = false
        entanglementParryState.FaceAbility = nil
        restoreAutoRotate()
        return
    end

    -- For Chance, keep tracking locked onto 1x1x1x1 through the full 0.90s AimGun windup
    -- until GunFire / GunFail / GunExplode actually triggers (capped at 1.8s).
    if entanglementParryState.FaceIsChance then
        local isAiming, hasEnded = isChanceAnimState(character)
        if hasEnded then
            entanglementParryState.FaceKiller = nil
            entanglementParryState.FaceIsChance = false
            entanglementParryState.FaceAbility = nil
            restoreAutoRotate()
            return
        elseif isAiming and (now - entanglementParryState.FaceStartedAt) <= 1.8 and now > (entanglementParryState.FaceUntil - 0.15) then
            entanglementParryState.FaceUntil = math.min(entanglementParryState.FaceStartedAt + 1.8, now + 0.25)
        end
    end

    if now > entanglementParryState.FaceUntil then
        entanglementParryState.FaceKiller = nil
        entanglementParryState.FaceIsChance = false
        entanglementParryState.FaceAbility = nil
        restoreAutoRotate()
        return
    end

    local myHum = character:FindFirstChildOfClass("Humanoid")
    local myRoot = character:FindFirstChild("HumanoidRootPart")
    local killerRoot = killer:FindFirstChild("HumanoidRootPart")
    if not myHum or myHum.Health <= 0 or not myRoot or not killerRoot then
        entanglementParryState.FaceKiller = nil
        entanglementParryState.FaceIsChance = false
        entanglementParryState.FaceAbility = nil
        restoreAutoRotate()
        return
    end

    local inChargeGrace = false
    if entanglementParryState.FaceAbility == "Charge" then
        local stillCharging = entanglementParryState.isGuestStillCharging(character, myHum)
        if stillCharging then
            entanglementParryState.ChargeSeenActive = true
            entanglementParryState.ChargeEndedAt = 0
        elseif entanglementParryState.ChargeSeenActive or (now - entanglementParryState.FaceStartedAt) >= 0.55 then
            if entanglementParryState.ChargeEndedAt == 0 then
                entanglementParryState.ChargeEndedAt = now
            end
            if (now - entanglementParryState.ChargeEndedAt) >= 0.04 then
                entanglementParryState.FaceKiller = nil
                entanglementParryState.FaceIsChance = false
                entanglementParryState.FaceAbility = nil
                entanglementParryState.ChargeSeenActive = false
                entanglementParryState.ChargeEndedAt = 0
                restoreAutoRotate()
                return
            end
            inChargeGrace = true
        end
    end

    entanglementParryState.applyTurnLock(character, myHum)
    faceKillerHorizontally(myRoot, killerRoot, dt, profile.TurnSpeed, entanglementParryState.FaceIsChance or entanglementParryState.FaceAbility == "Charge")

    if entanglementParryState.FaceAbility == "Charge" and not inChargeGrace then
        local kVel = killerRoot.AssemblyLinearVelocity
        local flatLead = Vector3.new(kVel.X, 0, kVel.Z) * 0.055
        if flatLead.Magnitude > 2.2 then
            flatLead = flatLead.Unit * 2.2
        end
        local aimPos = killerRoot.Position + flatLead
        local flatToK = Vector3.new(aimPos.X - myRoot.Position.X, 0, aimPos.Z - myRoot.Position.Z)
        if flatToK.Magnitude > 0.25 then
            pcall(function()
                myHum:Move(flatToK.Unit, false)
            end)
        end
    end
end)

ToolkitState.connect(RunService.Heartbeat, function()
    if genv.__ForsakenToolkitGeneration ~= executionGeneration then
        return
    end
    if not Settings.SurvivorParryEnabled then
        return
    end

    local character, spec, profile = getSurvivorEntanglementCounterSpec()
    if not character or not spec or not profile or profile.Enabled ~= true then
        return
    end
    local myRoot = character:FindFirstChild("HumanoidRootPart")
    if not myRoot or not myRoot:IsA("BasePart") then
        return
    end

    local now = os.clock()
    if (now - entanglementParryState.LastPrune) >= 2.0 then
        entanglementParryState.LastPrune = now
        for sig, ts in pairs(entanglementParryState.TriggeredSignals) do
            if (now - ts) > 2.0 then
                entanglementParryState.TriggeredSignals[sig] = nil
            end
        end
        for snd, ts in pairs(entanglementParryState.SoundStartedAt) do
            if (now - ts) > 2.0 or typeof(snd) ~= "Instance" or snd.Parent == nil then
                entanglementParryState.SoundStartedAt[snd] = nil
            end
        end
    end

    local maxRange = if spec.IgnoreDistance
        then 90
        elseif spec.IsGuest then math.max(
            if profile.UsePunch ~= false then math.clamp(tonumber(profile.MaxDistance) or 22, 10, 40) else 0,
            if profile.UseChargeFallback ~= false then math.clamp(tonumber(profile.ChargeMaxDistance) or 30, 10, 50) else 0
        )
        else math.clamp(tonumber(profile.MaxDistance) or 22, 10, 40)
    if maxRange <= 0 then
        return
    end
    local maxVert = if spec.IgnoreDistance then 25 else 10
    local preFireTime = tonumber(spec.PreFireTime) or 0.50

    for _, killer in ipairs(KillersFolder:GetChildren()) do
        if is1x1x1x1Model(killer) then
            local killerRoot = killer:FindFirstChild("HumanoidRootPart")
            if killerRoot and killerRoot:IsA("BasePart") then
                local dist = (killerRoot.Position - myRoot.Position).Magnitude
                if dist <= maxRange
                    and math.abs(killerRoot.Position.Y - myRoot.Position.Y) <= maxVert
                    and isSurvivorCounterReady(character, spec, profile, killer, dist) then
                    local animIds, activateSoundIds, swordsName = get1xEntanglementSignatures(killer)

                    -- Path 1: Exact launched Swords projectile trajectory + path wall check.
                    if checkIncomingEntanglementProjectiles(character, spec, profile, myRoot, killer, dist, swordsName) then
                        break
                    end

                    -- Path 2: Close/mid-range (<= 28 studs) late windup before Helpless applies.
                    if dist <= 28 then
                        if checkEntanglementWindupAnim(character, spec, profile, myRoot, killer, killerRoot, dist, animIds) then
                            break
                        end

                        local fired = false
                        for _, desc in ipairs(killer:GetDescendants()) do
                            if desc:IsA("Sound") and desc.IsPlaying then
                                local sId = normalizeAssetId(desc.SoundId)
                                local isEntSound = (sId ~= nil and activateSoundIds[sId] == true)
                                    or desc.Name == "EntanglementActivate"
                                if isEntSound then
                                    local startedAt = entanglementParryState.SoundStartedAt[desc]
                                    if not startedAt then
                                        startedAt = now - desc.TimePosition
                                        entanglementParryState.SoundStartedAt[desc] = startedAt
                                    end
                                    local elapsed = now - startedAt
                                    if elapsed >= preFireTime
                                        and elapsed <= 0.78
                                        and isDirectEntanglementWindupHit(killerRoot, myRoot) then
                                        if tryFireEntanglementCounter(character, spec, profile, killer, desc, "direct windup sound") then
                                            fired = true
                                            break
                                        end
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
    end
end)

;(function()
    local state = {
        CountersFired = 0,
        LastCounterTime = 0,
        LastTriggerReason = "none",
        LastSkipReason = "none",
        LastNotification = 0,
        TriggeredKillers = setmetatable({}, { __mode = "k" }),
        FaceKiller = nil,
        FaceUntil = 0,
        FaceTurnSpeed = 85,
        SavedAutoRotateHumanoid = nil,
        SavedAutoRotateValue = true,
        SavedShiftLockCharacter = nil,
        SavedDisableShiftLockValue = nil,
        SavedRotationType = nil,
        Kinematics = setmetatable({}, { __mode = "k" }),
        DashStartedAt = setmetatable({}, { __mode = "k" }),
        LastDashingAt = setmetatable({}, { __mode = "k" }),
        LastOccludedAt = setmetatable({}, { __mode = "k" }),
        DashWasBehindWall = setmetatable({}, { __mode = "k" }),
        AimLockedSince = setmetatable({}, { __mode = "k" }),
        LastTimesHitChar = nil,
        LastTimesHit = 0,
        AnimCacheLoaded = false,
        DashAnimIds = {},
    }
    noliParry.State = state
    genv.__FT_NoliState = state

    function noliParry.isNoliModel(killerModel)
        if not killerModel then
            return false
        end
        return string.find(string.lower(killerModel.Name), "noli", 1, true) ~= nil
    end

    function noliParry.isGuestModel(survivorModel)
        if not survivorModel then
            return false
        end
        return string.find(string.lower(survivorModel.Name), "guest", 1, true) ~= nil
    end

    function noliParry.hasAnotherAliveGuest(myCharacter)
        if not SurvivorsFolder then
            return false
        end
        for _, other in ipairs(SurvivorsFolder:GetChildren()) do
            if other ~= myCharacter and noliParry.isGuestModel(other) then
                local hum = other:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    return true
                end
            end
        end
        return false
    end

    local function collectDashAnimTable(tbl, outSet)
        if type(tbl) ~= "table" then
            return
        end
        for key, val in pairs(tbl) do
            if type(val) == "string" then
                if key == "StartDashInit" or key == "LoopDashInit" or key == "StartDashCombo" or key == "LoopDashCombo" then
                    local id = normalizeAssetId(val)
                    if id then
                        outSet[id] = true
                    end
                end
            elseif type(val) == "table" then
                collectDashAnimTable(val, outSet)
            end
        end
    end

    local function ensureDashAnimCache()
        if state.AnimCacheLoaded then
            return state.DashAnimIds
        end
        state.AnimCacheLoaded = true
        local assets = ReplicatedStorage:FindFirstChild("Assets")
        local killersFolder = assets and assets:FindFirstChild("Killers")
        if killersFolder then
            for _, kAsset in ipairs(killersFolder:GetChildren()) do
                if noliParry.isNoliModel(kAsset) then
                    local cfg = kAsset:FindFirstChild("Config")
                    if cfg and cfg:IsA("ModuleScript") then
                        local ok, mod = pcall(require, cfg)
                        if ok and type(mod) == "table" and type(mod.Animations) == "table" then
                            collectDashAnimTable(mod.Animations.VoidRush, state.DashAnimIds)
                        end
                    end
                end
            end
        end
        local skinsRoot = assets and assets:FindFirstChild("Skins")
        local killerSkins = skinsRoot and skinsRoot:FindFirstChild("Killers")
        local noliSkins = killerSkins and killerSkins:FindFirstChild("Noli")
        if noliSkins then
            for _, skinFolder in ipairs(noliSkins:GetChildren()) do
                local cfg = skinFolder:FindFirstChild("Config")
                if cfg and cfg:IsA("ModuleScript") then
                    local ok, mod = pcall(require, cfg)
                    if ok and type(mod) == "table" and type(mod.Animations) == "table" then
                        collectDashAnimTable(mod.Animations.VoidRush, state.DashAnimIds)
                    end
                end
            end
        end
        return state.DashAnimIds
    end

    function noliParry.restoreAutoRotate()
        state.SavedAutoRotateHumanoid = nil
        state.SavedAutoRotateValue = true
        state.SavedShiftLockCharacter = nil
        state.SavedDisableShiftLockValue = nil
        state.SavedRotationType = nil
        ToolkitState.turnLock.release("FT_Noli")
    end

    function noliParry.applyTurnLock(character, myHum)
        ToolkitState.turnLock.apply("FT_Noli", character, myHum)
    end

    function noliParry.resetState()
        state.FaceKiller = nil
        state.FaceUntil = 0
        state.SuppressKBKiller = nil
        state.SuppressKBUntil = 0
        state.ParryStartPos = nil
        state.TriggeredKillers = setmetatable({}, { __mode = "k" })
        state.Kinematics = setmetatable({}, { __mode = "k" })
        state.DashStartedAt = setmetatable({}, { __mode = "k" })
        state.LastDashingAt = setmetatable({}, { __mode = "k" })
        state.LastOccludedAt = setmetatable({}, { __mode = "k" })
        state.DashWasBehindWall = setmetatable({}, { __mode = "k" })
        state.AimLockedSince = setmetatable({}, { __mode = "k" })
        state.LastTimesHitChar = nil
        state.LastTimesHit = 0
        noliParry.restoreAutoRotate()
    end

    function noliParry.getSurvivorSpec()
        local character = LocalPlayer.Character
        if not character or character.Parent ~= SurvivorsFolder then
            return nil, nil, nil
        end
        local spec = noliParry.SPECS[character.Name]
        if not spec then
            return nil, nil, nil
        end
        local profile = Settings.NoliParryProfiles[spec.ProfileKey]
        if type(profile) ~= "table" then
            profile = noliParry.cloneDefaultProfile(spec.ProfileKey)
            Settings.NoliParryProfiles[spec.ProfileKey] = profile
        end
        return character, spec, profile
    end

    function noliParry.hasHallucination(character)
        if character then
            local attr = character:GetAttribute("Hallucination")
            if attr == true or (type(attr) == "number" and attr > 0) then
                return true
            end
        end
        if type(StatusesModule) == "table" then
            local current = StatusesModule.CurrentStatuses
            if type(current) == "table" then
                local lpTable = current[LocalPlayer]
                if type(lpTable) == "table" and lpTable.Hallucination ~= nil then
                    return true
                end
                if character and type(current[character]) == "table" and current[character].Hallucination ~= nil then
                    return true
                end
            end
            local ok, has = pcall(function()
                return StatusesModule:PlayerHasStatus(LocalPlayer, "Hallucination") ~= nil
            end)
            if ok and has then
                return true
            end
        end
        return false
    end

    function noliParry.isReady(character, spec, profile, killerModel)
        if not Settings.NoliParryEnabled or not profile or profile.Enabled ~= true then
            return false
        end
        if (os.clock() - state.LastCounterTime) < 1.2 then
            return false
        end
        if killerModel and isKillerStunImmune(killerModel) then
            return false
        end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then
            return false
        end
        if character:GetAttribute("Ragdolling") == true
            or character:GetAttribute("IsRagdolled") == true
            or character:GetAttribute("AbilitiesDisabled") == true then
            return false
        end
        if type(StatusesModule) == "table" then
            local current = StatusesModule.CurrentStatuses
            if type(current) == "table" and type(current[LocalPlayer]) == "table" then
                if current[LocalPlayer].Helpless ~= nil or current[LocalPlayer].Stunned ~= nil then
                    return false
                end
            end
        end

        local myActor = getActorForCharacter(character)
        if type(myActor) == "table" then
            if spec.IsJaneDoe and type(myActor.State) == "table" and myActor.State.IsCrystalEquipped == true then
                return false
            end
            if spec.IsGuest and type(myActor.DisabledAbilities) == "table" and myActor.DisabledAbilities[spec.Ability] then
                return false
            end
            if noliParry.isActorCooldownActive(myActor, spec.Ability) then
                return false
            end
            local ab = myActor.Behavior and myActor.Behavior.Abilities and myActor.Behavior.Abilities[spec.Ability]
            if type(ab) == "table" and ab.Disabled == true then
                return false
            end
        end

        local abilityBtn = getAbilityButton(spec.Ability)
        if not isAbilityOffCooldown(abilityBtn) then
            return false
        end
        if spec.IsGuest and abilityBtn then
            local chargesLbl = abilityBtn:FindFirstChild("Charges")
            if chargesLbl and chargesLbl:IsA("TextLabel") then
                local chargesNum = tonumber(chargesLbl.Text)
                if chargesNum ~= nil and chargesNum <= 0 then
                    return false
                end
            end
        end

        if spec.IsJaneDoe and profile.RequireResonance == true and not doesKillerHaveResonance(killerModel) then
            return false
        end

        return true
    end

    -- Forsaken ExperimentalReplication sets AssemblyLinearVelocity ~0 on remote characters;
    -- sample QueryHitbox across a ~60ms sliding window so batched packets never spike speed to 89+.
    function noliParry.sampleKillerKinematics(killerModel, now)
        local root = killerModel:FindFirstChild("HumanoidRootPart")
        if not root or not root:IsA("BasePart") then
            return nil, Vector3.zero, nil
        end
        local qh = killerModel:FindFirstChild("QueryHitbox")
        local isRep = CollectionService:HasTag(killerModel, "Replicating")
        local lookPart = if (isRep and qh and qh:IsA("BasePart")) then qh else root
        local pos = lookPart.Position
        local lv = lookPart.CFrame.LookVector
        local curYaw = math.atan2(lv.X, lv.Z)

        local entry = state.Kinematics[killerModel]
        if not entry then
            local initVel = root.AssemblyLinearVelocity
            entry = {
                Pos = pos,
                Vel = initVel,
                YawRate = 0,
                LastYaw = curYaw,
                History = { { t = now, pos = pos, yaw = curYaw } },
                LastMovedPos = pos,
                LastMovedAt = now,
            }
            state.Kinematics[killerModel] = entry
            return pos, initVel, lookPart, 0
        end

        entry.Pos = pos
        local hist = entry.History
        local yawStep = math.abs(curYaw - (entry.LastYaw or curYaw))
        if yawStep > math.pi then
            yawStep = math.abs(yawStep - math.pi * 2)
        end
        if (pos - entry.LastMovedPos).Magnitude >= 0.05 or yawStep >= 0.03 then
            entry.LastMovedPos = pos
            entry.LastMovedAt = now
            entry.LastYaw = curYaw
            table.insert(hist, { t = now, pos = pos, yaw = curYaw })
        elseif (now - entry.LastMovedAt) > 0.14 then
            table.clear(hist)
            table.insert(hist, { t = now, pos = pos, yaw = curYaw })
            entry.Vel = root.AssemblyLinearVelocity
            entry.YawRate = 0
            entry.LastYaw = curYaw
        end

        while #hist > 2 and (now - hist[1].t) > 0.075 do
            table.remove(hist, 1)
        end

        local ref = hist[1]
        if ref and (now - ref.t) >= 0.035 then
            local dt = now - ref.t
            local instVel = (pos - ref.pos) / dt
            local maxCap = if noliParry.isNoliModel(killerModel) then 62 else 85
            if instVel.Magnitude > maxCap then
                instVel = instVel.Unit * maxCap
            end
            entry.Vel = entry.Vel:Lerp(instVel, 0.90)
        end

        -- Use the most recent sample >= 20ms old for yaw rate so sharp corner turns register on the first tick.
        local yawRef = nil
        for idx = #hist, 1, -1 do
            if (now - hist[idx].t) >= 0.02 then
                yawRef = hist[idx]
                break
            end
        end
        if not yawRef then
            yawRef = hist[1]
        end
        if yawRef and (now - yawRef.t) >= 0.016 then
            local dtY = now - yawRef.t
            local dYaw = curYaw - (yawRef.yaw or curYaw)
            if dYaw > math.pi then
                dYaw -= math.pi * 2
            elseif dYaw < -math.pi then
                dYaw += math.pi * 2
            end
            local instYawRate = math.clamp(dYaw / dtY, -6.8, 6.8)
            entry.YawRate = (entry.YawRate or 0) * 0.15 + instYawRate * 0.85
        end

        local asmVel = root.AssemblyLinearVelocity
        local vel = if not isRep and asmVel.Magnitude > entry.Vel.Magnitude then asmVel else entry.Vel
        return pos, vel, lookPart, entry.YawRate or 0
    end

    function noliParry.isVoidRushDashing(killerModel, speed)
        if killerModel:GetAttribute("Stunned") == true or isKillerStunImmune(killerModel) then
            return false, nil
        end
        local vrState = killerModel:GetAttribute("VoidRushState")
        if vrState == "Charging" or vrState == "ChargingCancelled" then
            return false, nil
        end
        if vrState == "Dashing" then
            return true, "VoidRushState=Dashing"
        end
        if speed < 28 then
            return false, nil
        end

        local dashIds = ensureDashAnimCache()
        local hum = killerModel:FindFirstChildOfClass("Humanoid")
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        if animator then
            for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                if track.IsPlaying then
                    local anim = track.Animation
                    local animId = anim and normalizeAssetId(anim.AnimationId) or nil
                    if animId and dashIds[animId] == true then
                        return true, "VoidRush dash anim"
                    end
                    local trackName = (anim and anim.Name) or track.Name
                    if type(trackName) == "string"
                        and (string.find(trackName, "DashInit", 1, true) ~= nil
                            or string.find(trackName, "DashCombo", 1, true) ~= nil) then
                        return true, "VoidRush track"
                    end
                end
            end
        end
        return false, nil
    end

    function noliParry.triggerManualSlashKnockback(abilityName)
        local character, spec, profile = noliParry.getSurvivorSpec()
        if not character or not spec or not profile or profile.AntiKnockback == false then
            return
        end
        if abilityName ~= nil and abilityName ~= spec.Ability then
            return
        end
        local myRoot = character:FindFirstChild("HumanoidRootPart")
        local myHum = character:FindFirstChildOfClass("Humanoid")
        if not myRoot or not myRoot:IsA("BasePart") or not myHum or myHum.Health <= 0 then
            return
        end
        if character:GetAttribute("AbilitiesDisabled") == true then
            return
        end
        local myActor = getActorForCharacter(character)
        if type(myActor) == "table" and noliParry.isActorCooldownActive(myActor, spec.Ability) then
            return
        end
        if not isAbilityOffCooldown(getAbilityButton(spec.Ability)) then
            return
        end

        local nearestNoli = nil
        local nearestDist = math.huge
        local myPos = myRoot.Position
        for _, killer in ipairs(KillersFolder:GetChildren()) do
            if noliParry.isNoliModel(killer) then
                local kRoot = killer:FindFirstChild("HumanoidRootPart")
                if kRoot and kRoot:IsA("BasePart") then
                    local dist = (kRoot.Position - myPos).Magnitude
                    if dist < nearestDist then
                        nearestDist = dist
                        nearestNoli = killer
                    end
                end
            end
        end

        if nearestNoli then
            state.ParryStartPos = myPos
            state.SuppressKBKiller = nearestNoli
            state.SuppressKBUntil = os.clock() + (spec.Windup or 0.55) + 0.45
        end
    end

    function noliParry.suppressKnockback(myRoot, killerPos, keepPct, isJaneDoe)
        if not myRoot or not myRoot:IsA("BasePart") then
            return
        end
        local keepScale = math.clamp((tonumber(keepPct) or 50) / 100, 0, 1)
        if keepScale >= 0.99 then
            return
        end
        local maxSlide = if keepScale <= 0.01 then 0 else (1.0 + keepScale * 5.5)
        local maxAwaySpeed = if keepScale <= 0.01 then 0 else (4.0 + keepScale * 36.0)

        local myPos = myRoot.Position
        local awayDir = Vector3.zero
        if typeof(killerPos) == "Vector3" then
            local flatAway = Vector3.new(myPos.X - killerPos.X, 0, myPos.Z - killerPos.Z)
            if flatAway.Magnitude > 0.05 then
                awayDir = flatAway.Unit
            end
        end

        local startPos = state.ParryStartPos
        local slidAway = 0
        if startPos and awayDir.Magnitude > 0.5 then
            slidAway = Vector3.new(myPos.X - startPos.X, 0, myPos.Z - startPos.Z):Dot(awayDir)
        end
        local reachedSlideCap = (keepScale <= 0.01) or (slidAway >= maxSlide)

        for _, child in ipairs(myRoot:GetChildren()) do
            if child:IsA("LinearVelocity") then
                -- Do not damp Jane Doe's own forward Hatchet dash (LineVelocity pointing toward Noli).
                local isOwnForwardDash = false
                if isJaneDoe and awayDir.Magnitude > 0.5 then
                    local okDir, lvDir = pcall(function()
                        if child.VelocityConstraintMode == Enum.VelocityConstraintMode.Line then
                            return child.LineDirection * (if child.LineVelocity < 0 then -1 else 1)
                        elseif child.VelocityConstraintMode == Enum.VelocityConstraintMode.Vector then
                            return child.VectorVelocity
                        end
                        return Vector3.zero
                    end)
                    if okDir and typeof(lvDir) == "Vector3" then
                        local flatLv = Vector3.new(lvDir.X, 0, lvDir.Z)
                        if flatLv.Magnitude > 0.1 and flatLv.Unit:Dot(awayDir) < -0.2 then
                            isOwnForwardDash = true
                        end
                    end
                end
                if not isOwnForwardDash then
                    if reachedSlideCap then
                        pcall(function()
                            child:Destroy()
                        end)
                    elseif child:GetAttribute("__FT_NoliKBDamped") ~= true then
                        child:SetAttribute("__FT_NoliKBDamped", true)
                        pcall(function()
                            if child.VelocityConstraintMode == Enum.VelocityConstraintMode.Line then
                                child.LineVelocity = child.LineVelocity * keepScale
                            elseif child.VelocityConstraintMode == Enum.VelocityConstraintMode.Vector then
                                child.VectorVelocity = child.VectorVelocity * keepScale
                            elseif child.VelocityConstraintMode == Enum.VelocityConstraintMode.Plane then
                                child.PlaneVelocity = child.PlaneVelocity * keepScale
                            end
                        end)
                    end
                end
            elseif child:IsA("BodyVelocity") then
                if reachedSlideCap then
                    pcall(function()
                        child:Destroy()
                    end)
                elseif child:GetAttribute("__FT_NoliKBDamped") ~= true then
                    child:SetAttribute("__FT_NoliKBDamped", true)
                    pcall(function()
                        child.Velocity = child.Velocity * keepScale
                    end)
                end
            elseif child:IsA("BodyForce") or child:IsA("VectorForce") then
                if reachedSlideCap then
                    pcall(function()
                        child:Destroy()
                    end)
                elseif child:GetAttribute("__FT_NoliKBDamped") ~= true then
                    child:SetAttribute("__FT_NoliKBDamped", true)
                    pcall(function()
                        child.Force = child.Force * keepScale
                    end)
                end
            elseif child:IsA("BodyPosition") then
                if reachedSlideCap then
                    pcall(function()
                        child:Destroy()
                    end)
                end
            end
        end

        local vel = myRoot.AssemblyLinearVelocity
        local flatVel = Vector3.new(vel.X, 0, vel.Z)
        local newFlat = flatVel
        local movingAway = true
        if awayDir.Magnitude > 0.5 then
            local awaySpeed = flatVel:Dot(awayDir)
            movingAway = awaySpeed > 0
            if awaySpeed > 0 then
                local targetAway = if reachedSlideCap then 0 else math.min(awaySpeed, maxAwaySpeed)
                if targetAway < awaySpeed then
                    newFlat = flatVel - awayDir * (awaySpeed - targetAway)
                end
            end
        elseif flatVel.Magnitude > maxAwaySpeed then
            newFlat = if reachedSlideCap then Vector3.zero else flatVel.Unit * maxAwaySpeed
        end

        -- Clamp sideways/pass-through knockback without capping Jane Doe's forward Hatchet lunge toward Noli.
        if not isJaneDoe or movingAway then
            local maxAnySpeed = if reachedSlideCap then 14 else math.max(16, maxAwaySpeed)
            if newFlat.Magnitude > maxAnySpeed then
                newFlat = newFlat.Unit * maxAnySpeed
            end
        end

        local maxY = if keepScale <= 0.01 then 2 else (4 + keepScale * 8)
        local newY = if vel.Y > maxY then maxY else vel.Y
        if (newFlat - flatVel).Magnitude > 0.05 or newY ~= vel.Y then
            myRoot.AssemblyLinearVelocity = Vector3.new(newFlat.X, newY, newFlat.Z)
        end
    end

    local function tryFireCounter(character, spec, profile, killerModel, reasonLabel, dist, ttc)
        local now = os.clock()
        local prev = state.TriggeredKillers[killerModel]
        if prev and (now - prev) < 1.8 then
            return false
        end
        if not noliParry.isReady(character, spec, profile, killerModel) then
            return false
        end

        local hadResonance = spec.IsJaneDoe and doesKillerHaveResonance(killerModel)
        state.TriggeredKillers[killerModel] = now
        state.LastCounterTime = now
        local statusTag = if spec.IsGuest then " [Helpless]" elseif not spec.IsJaneDoe then " [Stun]" elseif hadResonance then " [Resonance]" else " [NoResonance]"
        state.LastTriggerReason = reasonLabel .. statusTag

        if profile.AutoFace == true and killerModel then
            local turnSpeed = math.clamp(tonumber(profile.TurnSpeed) or 85, 1, 100)
            local myHum = character:FindFirstChildOfClass("Humanoid")
            noliParry.applyTurnLock(character, myHum)
            state.FaceTurnSpeed = turnSpeed
            local myRoot = character:FindFirstChild("HumanoidRootPart")
            local kPos, kVel, kRoot = noliParry.sampleKillerKinematics(killerModel, now)
            if myRoot and kRoot and myRoot:IsA("BasePart") then
                faceKillerHorizontally(myRoot, kRoot, 0.016, turnSpeed, true, kVel, kPos)
            end
            state.FaceKiller = killerModel
            state.FaceUntil = now + (spec.Windup or 0.75) + 0.35
        end

        if profile.AntiKnockback ~= false and killerModel then
            local myRoot = character:FindFirstChild("HumanoidRootPart")
            if myRoot and myRoot:IsA("BasePart") then
                state.ParryStartPos = myRoot.Position
                state.SuppressKBKiller = killerModel
                state.SuppressKBUntil = now + (spec.Windup or 0.55) + 0.45
            end
        end

        pcall(originalFireServerConnection, Network, "UseActorAbility", "REMOTE_EVENT", spec.Ability)

        local sentAt = now
        task.delay(0.18, function()
            if genv.__ForsakenToolkitGeneration ~= executionGeneration then
                return
            end
            local myActor = getActorForCharacter(character)
            local didEnterCooldown = noliParry.isActorCooldownActive(myActor, spec.Ability)
                or not isAbilityOffCooldown(getAbilityButton(spec.Ability))
            if not didEnterCooldown and character:GetAttribute("AbilitiesDisabled") == true then
                if state.FaceKiller == killerModel then
                    state.FaceKiller = nil
                    noliParry.restoreAutoRotate()
                end
                return
            end

            state.CountersFired += 1
            if (sentAt - state.LastNotification) >= 1.5 then
                state.LastNotification = sentAt
                local resMsg = if spec.IsGuest then "Punch Helpless" elseif not spec.IsJaneDoe then (spec.Ability .. " Stun") elseif hadResonance then "Resonance Stun" else "Helpless"
                notify(
                    "Noli Void Rush Parry",
                    string.format("Used %s vs Noli (%.1fst, TTC %.2fs) [%s]", spec.Ability, dist, ttc, resMsg),
                    2.2
                )
            end
        end)

        return true
    end

    -- Sweeps Noli's physical CollisionHitbox footprint (~2.1x2.2x2.1 at chest/waist height)
    -- so low obstacles like Generators (Main 7x4x5), fences, crates, and pillars that Noli
    -- will crash into during Void Rush are caught instead of shooting a thin ray over them.
    function noliParry.hasClearDashPath(fromPos, toPos, killerModel)
        local fromBody = Vector3.new(fromPos.X, fromPos.Y + 0.35, fromPos.Z)
        local toBody = Vector3.new(toPos.X, toPos.Y + 0.35, toPos.Z)
        local delta = toBody - fromBody
        if delta.Magnitude <= 0.2 then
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
        if typeof(killerModel) == "Instance" then
            table.insert(filter, killerModel)
        end
        params.FilterDescendantsInstances = filter
        params.RespectCanCollide = true
        params.CollisionGroup = "Killers"
        params.IgnoreWater = true

        local ok, hit = pcall(workspace.Blockcast, workspace, CFrame.new(fromBody), Vector3.new(2.1, 2.2, 2.1), delta, params)
        if ok then
            if hit ~= nil then
                -- Ignore walkable floors/ramps/stairs (Normal.Y >= 0.65); treat vertical obstacles (Generators, walls, props) as blocking.
                if hit.Normal.Y < 0.65 then
                    return false
                end
                -- If a ramp/stair was brushed, verify chest-height thin ray is still clear of vertical obstacles.
                local chestHit = workspace:Raycast(fromBody, delta, params)
                if chestHit ~= nil and chestHit.Normal.Y < 0.65 then
                    return false
                end
            end
            return true
        end

        return hasProjectileClearPath(fromBody, toBody, killerModel)
    end

    local function getNetworkLeadSeconds()
        local pingMs = 60
        pcall(function()
            local statsSvc = game:GetService("Stats")
            local net = statsSvc and statsSvc:FindFirstChild("Network")
            local ssi = net and net:FindFirstChild("ServerStatsItem")
            local dp = ssi and ssi:FindFirstChild("Data Ping")
            if dp then
                pingMs = tonumber((dp :: any):GetValue()) or 60
            end
        end)
        return math.clamp((pingMs / 1000) * 1.25, 0.04, 0.25)
    end

    local function scanNoliVoidRushFast()
        if not Settings.NoliParryEnabled then
            return
        end
        local character, spec, profile = noliParry.getSurvivorSpec()
        if not character or not spec or not profile or profile.Enabled ~= true then
            return
        end
        local myRoot = character:FindFirstChild("HumanoidRootPart")
        if not myRoot or not myRoot:IsA("BasePart") then
            return
        end

        local now = os.clock()
        local myPos = myRoot.Position
        local minRange = math.clamp(tonumber(profile.MinDistance) or 42, 15, 70)
        local maxRange = math.clamp(tonumber(profile.MaxDistance) or 105, minRange + 5, 125)
        local targetTtc = math.clamp(tonumber(profile.TriggerTTC) or 1.06, 0.05, 1.60)
        local netLead = getNetworkLeadSeconds()

        local curTimesHit = tonumber(character:GetAttribute("TimesHit")) or 0
        local justGotHit = false
        if state.LastTimesHitChar ~= character then
            state.LastTimesHitChar = character
            state.LastTimesHit = curTimesHit
        elseif curTimesHit > state.LastTimesHit then
            justGotHit = true
            state.LastTimesHit = curTimesHit
        elseif curTimesHit < state.LastTimesHit then
            state.LastTimesHit = curTimesHit
        end

        for _, killer in ipairs(KillersFolder:GetChildren()) do
            if noliParry.isNoliModel(killer) then
                local vrAttr = killer:GetAttribute("VoidRushState")
                if vrAttr == "Dashing" then
                    if not state.DashStartedAt[killer] then
                        state.DashStartedAt[killer] = now
                    end
                    state.LastDashingAt[killer] = now
                else
                    state.DashStartedAt[killer] = nil
                    state.DashWasBehindWall[killer] = nil
                    state.AimLockedSince[killer] = nil
                end

                local kPos, kVel, kRoot, kYawRate = noliParry.sampleKillerKinematics(killer, now)
                if kPos and math.abs(kPos.Y - myPos.Y) <= 10 then
                    local flatDelta = Vector3.new(myPos.X - kPos.X, 0, myPos.Z - kPos.Z)
                    local flatDist = flatDelta.Magnitude
                    local flatVel = Vector3.new(kVel.X, 0, kVel.Z)
                    local speed = flatVel.Magnitude
                    local isDashing, dashReason = noliParry.isVoidRushDashing(killer, speed)
                    if isDashing then
                        state.LastDashingAt[killer] = now
                    end

                    -- Track wall/generator occlusion continuously (even while Noli is Charging or approaching behind cover)
                    -- using Noli's full body footprint so generators/crates/walls are all detected accurately.
                    local directLos = true
                    if flatDist <= (maxRange + 25) then
                        directLos = noliParry.hasClearDashPath(kPos, myPos, killer)
                        if not directLos then
                            state.LastOccludedAt[killer] = now
                        end
                    end
                    if isDashing and (not directLos or (now - (state.LastOccludedAt[killer] or 0)) <= 1.2) then
                        state.DashWasBehindWall[killer] = true
                    end

                    local hasResonance = (not spec.IsJaneDoe) or doesKillerHaveResonance(killer)

                    -- GUEST 1337: Punches Noli at very close range (or on exact Void Rush #1 hit) to apply 2s Helpless.
                    -- Auto-disables if another Guest is alive (nerfs Helpless to ~1s) or if Guest has Hallucination.
                    if spec.IsGuest then
                        state.AimLockedSince[killer] = nil
                        if noliParry.hasAnotherAliveGuest(character) then
                            state.LastSkipReason = "anotherGuestAlive"
                        elseif noliParry.hasHallucination(character) then
                            state.LastSkipReason = "guestHallucinationSkip"
                        else
                            local isWallPopOut = state.DashWasBehindWall[killer] == true or not directLos
                            if isWallPopOut and profile.WallPopOut == false then
                                state.LastSkipReason = string.format("guestWallPopOutOff @ %.1fst", flatDist)
                            else
                                local closeRange = math.clamp(tonumber(profile.CloseRange) or 16, 8, 45)
                                local firedGuest = false
                                if justGotHit then
                                    local recentDashAt = state.LastDashingAt[killer]
                                    local recentAttacker = character:GetAttribute("RecentAttacker")
                                    local killerUser = killer:GetAttribute("Username")
                                    local attackerMatches = (recentAttacker == nil or killerUser == nil or recentAttacker == killerUser)
                                    if recentDashAt and (now - recentDashAt) <= 0.85 and attackerMatches and flatDist <= math.max(24, closeRange + 6) then
                                        if noliParry.hasClearDashPath(kPos, myPos, killer) then
                                            local detailReason = string.format("VoidRush Instant PostHit Punch @ %.1fst", flatDist)
                                            if tryFireCounter(character, spec, profile, killer, detailReason, flatDist, 0) then
                                                firedGuest = true
                                            else
                                                state.LastSkipReason = string.format("guestPostHitNotReady @ %.1fst", flatDist)
                                            end
                                        end
                                    end
                                end

                                if not firedGuest and isDashing and kRoot and flatDist <= closeRange and flatDist >= 2.0 then
                                    local flatDirToMe = flatDelta.Unit
                                    local flatLook = Vector3.new(kRoot.CFrame.LookVector.X, 0, kRoot.CFrame.LookVector.Z)
                                    local lookUnit = if flatLook.Magnitude > 0.05 then flatLook.Unit else nil
                                    local lookDot = if lookUnit then lookUnit:Dot(flatDirToMe) else 0
                                    local moveDir = nil
                                    local closingSpeed = 0
                                    if speed >= 18 then
                                        local velDir = flatVel.Unit
                                        local velDot = velDir:Dot(flatDirToMe)
                                        if vrAttr == "Dashing" and lookUnit and lookDot >= 0.90 and velDot >= -0.05 and velDot < 0.86 then
                                            moveDir = lookUnit
                                            closingSpeed = math.min(speed * lookDot, 62)
                                        else
                                            moveDir = velDir
                                            closingSpeed = math.min(flatVel:Dot(flatDirToMe), 62)
                                        end
                                    elseif vrAttr == "Dashing" and lookUnit and lookDot >= 0.90 then
                                        moveDir = lookUnit
                                        closingSpeed = 24
                                    end
                                    if moveDir then
                                        local moveDot = moveDir:Dot(flatDirToMe)
                                        local along = math.max(0, flatDelta:Dot(moveDir))
                                        local lateralOffset = (flatDelta - moveDir * along).Magnitude
                                        if lookDot >= 0.86
                                            and moveDot >= 0.86
                                            and closingSpeed >= 16
                                            and lateralOffset <= 6.5
                                            and noliParry.hasClearDashPath(kPos, myPos, killer) then
                                            local guestHorizon = math.clamp(tonumber(profile.TriggerTTC) or 0.35, 0.05, 1.60) + netLead
                                            local v0 = math.clamp(closingSpeed, 0, 60)
                                            local tRamp = math.clamp((60 - v0) / 120, 0, guestHorizon)
                                            local predictedTravel = v0 * tRamp + 60 * (tRamp * tRamp) + 60 * (guestHorizon - tRamp)
                                            local remainingDist = math.max(0, flatDist - (spec.HitReach or 7.5))
                                            local effectiveSpeed = math.max(closingSpeed, predictedTravel / guestHorizon)
                                            local ttc = (remainingDist / effectiveSpeed) - netLead
                                            if remainingDist <= predictedTravel then
                                                local detailReason = string.format("VoidRush Close Punch @ %.1fst (v=%.0f, pingLead=%.0fms)", flatDist, v0, netLead * 1000)
                                                if tryFireCounter(character, spec, profile, killer, detailReason, flatDist, math.max(0, ttc)) then
                                                    firedGuest = true
                                                else
                                                    state.LastSkipReason = string.format("guestCloseNotReady @ %.1fst", flatDist)
                                                end
                                            else
                                                state.LastSkipReason = string.format("guestWaitTTC @ %.1fst (rem=%.1f > trav=%.1f)", flatDist, remainingDist, predictedTravel)
                                            end
                                        end
                                    end
                                end

                                if firedGuest then
                                    break
                                end
                            end
                        end
                    -- WITHOUT Resonance (Jane Doe): if Jane Doe has Hallucination, skip completely because
                    -- Noli only needs 1 Void Rush hit to slam and Helpless cannot stop it. Otherwise trigger
                    -- within NoResCloseRange (ignores MinDistance) or on the exact frame Void Rush #1 hits.
                    elseif spec.IsJaneDoe and not hasResonance then
                        state.AimLockedSince[killer] = nil
                        if noliParry.hasHallucination(character) then
                            state.LastSkipReason = "hallucinationNoResonance"
                        elseif profile.RequireResonance ~= true then
                            local noResRange = math.clamp(tonumber(profile.NoResCloseRange) or 20, 8, 45)
                            local firedNoRes = false
                            if justGotHit then
                                local recentDashAt = state.LastDashingAt[killer]
                                local recentAttacker = character:GetAttribute("RecentAttacker")
                                local killerUser = killer:GetAttribute("Username")
                                local attackerMatches = (recentAttacker == nil or killerUser == nil or recentAttacker == killerUser)
                                if recentDashAt and (now - recentDashAt) <= 0.85 and attackerMatches and flatDist <= math.max(26, noResRange + 6) then
                                    if hasProjectileClearPath(
                                        Vector3.new(kPos.X, kPos.Y + 1.8, kPos.Z),
                                        Vector3.new(myPos.X, myPos.Y + 1.8, myPos.Z),
                                        killer
                                    ) then
                                        local detailReason = string.format("VoidRush Instant PostHit Helpless @ %.1fst", flatDist)
                                        if tryFireCounter(character, spec, profile, killer, detailReason, flatDist, 0) then
                                            firedNoRes = true
                                        else
                                            state.LastSkipReason = string.format("postHitNotReady @ %.1fst", flatDist)
                                        end
                                    end
                                end
                            end

                            if not firedNoRes and isDashing and kRoot and flatDist <= noResRange and flatDist >= 2.0 then
                                local flatDirToMe = flatDelta.Unit
                                local flatLook = Vector3.new(kRoot.CFrame.LookVector.X, 0, kRoot.CFrame.LookVector.Z)
                                local lookUnit = if flatLook.Magnitude > 0.05 then flatLook.Unit else nil
                                local lookDot = if lookUnit then lookUnit:Dot(flatDirToMe) else 0
                                local moveDir = nil
                                local closingSpeed = 0
                                if speed >= 18 then
                                    local velDir = flatVel.Unit
                                    local velDot = velDir:Dot(flatDirToMe)
                                    if vrAttr == "Dashing" and lookUnit and lookDot >= 0.90 and velDot >= -0.05 and velDot < 0.86 then
                                        moveDir = lookUnit
                                        closingSpeed = math.min(speed * lookDot, 62)
                                    else
                                        moveDir = velDir
                                        closingSpeed = math.min(flatVel:Dot(flatDirToMe), 62)
                                    end
                                elseif vrAttr == "Dashing" and lookUnit and lookDot >= 0.90 then
                                    moveDir = lookUnit
                                    closingSpeed = 24
                                end
                                if moveDir then
                                    local moveDot = moveDir:Dot(flatDirToMe)
                                    local along = math.max(0, flatDelta:Dot(moveDir))
                                    local lateralOffset = (flatDelta - moveDir * along).Magnitude
                                    if lookDot >= 0.86
                                        and moveDot >= 0.86
                                        and closingSpeed >= 16
                                        and lateralOffset <= 6.5
                                        and noliParry.hasClearDashPath(kPos, myPos, killer) then
                                        local noResHorizon = math.clamp(tonumber(profile.NoResTriggerTTC) or 0.35, 0.05, 1.20) + netLead
                                        local v0 = math.clamp(closingSpeed, 0, 60)
                                        local tRamp = math.clamp((60 - v0) / 120, 0, noResHorizon)
                                        local predictedTravel = v0 * tRamp + 60 * (tRamp * tRamp) + 60 * (noResHorizon - tRamp)
                                        local remainingDist = math.max(0, flatDist - (spec.HitReach or 8.5))
                                        local effectiveSpeed = math.max(closingSpeed, predictedTravel / noResHorizon)
                                        local ttc = (remainingDist / effectiveSpeed) - netLead
                                        if remainingDist <= predictedTravel then
                                            local detailReason = string.format("VoidRush Close Helpless @ %.1fst (v=%.0f, pingLead=%.0fms)", flatDist, v0, netLead * 1000)
                                            if tryFireCounter(character, spec, profile, killer, detailReason, flatDist, math.max(0, ttc)) then
                                                firedNoRes = true
                                            else
                                                state.LastSkipReason = string.format("closeHelplessNotReady @ %.1fst", flatDist)
                                            end
                                        else
                                            state.LastSkipReason = string.format("noResWaitTTC @ %.1fst (rem=%.1f > trav=%.1f)", flatDist, remainingDist, predictedTravel)
                                        end
                                    end
                                end
                            end

                            if firedNoRes then
                                break
                            end
                        end
                    elseif not spec.IsJaneDoe and noliParry.hasHallucination(character) then
                        -- Skip Void Rush counter for Shedletsky while Hallucinated to avoid 1-hit slam trades.
                        state.AimLockedSince[killer] = nil
                        state.LastSkipReason = "shedHallucinationSkip"
                    elseif flatDist <= maxRange and isDashing and kRoot then
                        local wasRecentlyOccluded = (not directLos) or ((now - (state.LastOccludedAt[killer] or 0)) <= 0.65)
                        local isWallPopOut = state.DashWasBehindWall[killer] == true or not directLos
                        if isWallPopOut and profile.WallPopOut == false then
                            state.AimLockedSince[killer] = nil
                            state.LastSkipReason = string.format("wallPopOutOff @ %.1fst", flatDist)
                        else
                        -- In open sight strictly respect MinDistance (e.g. 55 Jane Doe, 30 Shedletsky). When Noli started
                        -- or passed behind a wall during this Void Rush (and Wall Pop-Out Parry is ON), bypass MinDistance.
                        local effectiveMinRange = minRange
                        if isWallPopOut then
                            effectiveMinRange = 4
                        end

                        if flatDist < effectiveMinRange then
                            state.AimLockedSince[killer] = nil
                            state.LastSkipReason = string.format("tooClose @ %.1fst < %.0f", flatDist, effectiveMinRange)
                        else
                        -- WITH Resonance: pre-hit stun parry with strict anti-bait & teammate targeting filters.
                        local flatDirToMe = flatDelta.Unit
                        local flatLook = Vector3.new(kRoot.CFrame.LookVector.X, 0, kRoot.CFrame.LookVector.Z)
                        local lookUnit = if flatLook.Magnitude > 0.05 then flatLook.Unit else nil
                        local lookDot = if lookUnit then lookUnit:Dot(flatDirToMe) else 0

                        -- Multi-step curved-arc simulation: detects Noli actively curving around a wall/pillar/corner
                        -- directly into our hitbox without getting baited when he sweeps past us toward someone else.
                        local isCurvingAtMe = false
                        local curveClosingSpeed = nil
                        local curveArcDist = nil
                        local curveMoveDir = nil
                        local curveOriginPos = nil
                        local curveHasLos = false
                        local yawRate = kYawRate or 0
                        if lookUnit and vrAttr == "Dashing" and speed >= 24 and lookDot >= 0.52 and lookDot < 0.92 and math.abs(yawRate) >= 0.55 then
                            local lookYaw = math.atan2(lookUnit.X, lookUnit.Z)
                            local targetYaw = math.atan2(flatDirToMe.X, flatDirToMe.Z)
                            local err = targetYaw - lookYaw
                            if err > math.pi then
                                err -= math.pi * 2
                            elseif err < -math.pi then
                                err += math.pi * 2
                            end
                            if err * yawRate > 0 then
                                local minCurveDot = if not directLos then 0.52 else 0.78
                                if lookDot >= minCurveDot then
                                    local simPos = kPos
                                    local simYaw = lookYaw
                                    local simSpeed = math.clamp(speed, 24, 60)
                                    local traveled = 0
                                    local dtStep = 0.05
                                    local prevPos = kPos

                                    for _ = 1, 4 do
                                        -- Advance yaw naturally (no forced snapping onto the player) so wide pass-by curves are rejected.
                                        local yawStep = yawRate * dtStep
                                        local midYaw = simYaw + yawStep * 0.5
                                        simYaw += yawStep
                                        local nextSpeed = math.min(60, simSpeed + 120 * dtStep)
                                        local stepDist = ((simSpeed + nextSpeed) * 0.5) * dtStep
                                        simSpeed = nextSpeed
                                        local nextPos = simPos + Vector3.new(math.sin(midYaw), 0, math.cos(midYaw)) * stepDist

                                        -- Abort arc if Noli's body would crash into a wall/generator/pillar on this step.
                                        if not noliParry.hasClearDashPath(prevPos, nextPos, killer) then
                                            break
                                        end

                                        traveled += stepDist
                                        simPos = nextPos
                                        prevPos = nextPos

                                        local postToMe = Vector3.new(myPos.X - simPos.X, 0, myPos.Z - simPos.Z)
                                        local postDist = postToMe.Magnitude
                                        local simHead = Vector3.new(math.sin(simYaw), 0, math.cos(simYaw))
                                        local simDot = if postDist > 0.1 then simHead:Dot(postToMe.Unit) else 1
                                        local simAlong = math.max(0, postToMe:Dot(simHead))
                                        local simLateral = (postToMe - simHead * simAlong).Magnitude
                                        local maxSimLat = math.clamp(postDist * 0.13, 4.5, 8.0)
                                        if simDot >= 0.94 and simLateral <= maxSimLat and noliParry.hasClearDashPath(nextPos, myPos, killer) then
                                            isCurvingAtMe = true
                                            curveHasLos = true
                                            curveArcDist = traveled + postDist
                                            curveMoveDir = simHead
                                            curveOriginPos = simPos
                                            curveClosingSpeed = math.clamp(speed, 24, 60)
                                            break
                                        end
                                    end
                                end
                            end
                        end

                        if lookDot < 0.84 and not isCurvingAtMe then
                            state.AimLockedSince[killer] = nil
                            state.LastSkipReason = string.format("notLooking @ %.1fst (lookDot=%.2f)", flatDist, lookDot)
                        else
                            local moveDir
                            local closingSpeed
                            local isCornerCurve = false
                            if isCurvingAtMe and curveMoveDir then
                                moveDir = curveMoveDir
                                closingSpeed = curveClosingSpeed
                                isCornerCurve = true
                            elseif speed >= 18 then
                                local velDir = flatVel.Unit
                                local velDot = velDir:Dot(flatDirToMe)
                                -- When Noli curves sharply around a wall/pillar at dash speed, velocity history lags
                                -- behind his real-time server LookVector (QueryHitbox). Trust LookVector immediately
                                -- when Noli is locked onto us so corner pops trigger without waiting for velocity flush.
                                local sharpCurve = lookUnit ~= nil and vrAttr == "Dashing" and speed >= 26 and (
                                    (lookDot >= 0.88 and velDot >= 0.50 and velDot < 0.88)
                                    or (lookDot >= 0.92 and velDot >= -0.05 and velDot < 0.50)
                                )
                                if sharpCurve then
                                    moveDir = lookUnit
                                    closingSpeed = math.min(speed * lookDot, 62)
                                    isCornerCurve = true
                                else
                                    moveDir = velDir
                                    closingSpeed = math.min(flatVel:Dot(flatDirToMe), 62)
                                end
                            elseif vrAttr == "Dashing" and lookUnit then
                                moveDir = lookUnit
                                local dashAge = now - (state.DashStartedAt[killer] or now)
                                local rampSpeed = math.clamp(120 * dashAge, 4, 60)
                                closingSpeed = rampSpeed * math.max(0, lookDot)
                            end

                            if moveDir and closingSpeed then
                                -- For curved-arc intercepts, evaluate alignment/lateral/teammates from the simulated corner-exit
                                -- position (curveOriginPos) instead of pre-corner kPos, which is shifted sideways behind the corner.
                                local evalPos = if isCurvingAtMe and curveOriginPos then curveOriginPos else kPos
                                local evalDelta = Vector3.new(myPos.X - evalPos.X, 0, myPos.Z - evalPos.Z)
                                local evalDist = evalDelta.Magnitude
                                local evalDirToMe = if evalDist > 0.05 then evalDelta.Unit else flatDirToMe
                                local moveDot = moveDir:Dot(evalDirToMe)
                                local isEarlyLaunch = vrAttr == "Dashing" and speed < 18
                                local along = math.max(0, evalDelta:Dot(moveDir))
                                local lateralOffset = (evalDelta - moveDir * along).Magnitude
                                local maxLateral = math.clamp(evalDist * 0.14, 5.5, 9.5)

                                if moveDot >= 0.88 and (isEarlyLaunch or closingSpeed >= 14) and lateralOffset <= maxLateral then
                                    if not state.AimLockedSince[killer] then
                                        state.AimLockedSince[killer] = now
                                    end
                                    local lockedFor = now - state.AimLockedSince[killer]
                                    local minLock = if (wasRecentlyOccluded and moveDot >= 0.90) or (isCornerCurve and flatDist <= 45) or (speed >= 35 and lookDot >= 0.91) then 0
                                        elseif isCurvingAtMe and flatDist > 45 then 0.03
                                        elseif isCornerCurve then 0
                                        elseif spec.IsJaneDoe then 0.08
                                        else 0.04
                                    if lockedFor < minLock then
                                        state.LastSkipReason = string.format("confirmAim @ %.1fst (%.0fms)", flatDist, lockedFor * 1000)
                                    else
                                        -- Check if another alive survivor is directly in Noli's path (closer than us, OR
                                        -- farther down Noli's heading with a much tighter line while he passes our flank).
                                        local targetingOther = false
                                        for _, other in ipairs(SurvivorsFolder:GetChildren()) do
                                            if other ~= character then
                                                local oHum = other:FindFirstChildOfClass("Humanoid")
                                                local oRoot = other:FindFirstChild("HumanoidRootPart")
                                                if oHum and oHum.Health > 0 and oRoot and oRoot:IsA("BasePart") then
                                                    local oPos = oRoot.Position
                                                    if math.abs(oPos.Y - kPos.Y) <= 10 then
                                                        local oDelta = Vector3.new(oPos.X - evalPos.X, 0, oPos.Z - evalPos.Z)
                                                        local oAlong = oDelta:Dot(moveDir)
                                                        if oAlong > 1.5 and oAlong < (along - 3.0) then
                                                            local oLat = (oDelta - moveDir * oAlong).Magnitude
                                                            if oLat <= 7.0 and oLat < (lateralOffset + 1.5) then
                                                                targetingOther = true
                                                                break
                                                            end
                                                        elseif oAlong >= (along - 3.0) and oAlong <= (along + 45.0) then
                                                            local oLat = (oDelta - moveDir * oAlong).Magnitude
                                                            if oLat <= 5.0 and lateralOffset >= 4.5 and oLat < (lateralOffset - 2.0) then
                                                                targetingOther = true
                                                                break
                                                            end
                                                        end
                                                    end
                                                end
                                            end
                                        end

                                        local hasLos = curveHasLos or directLos
                                        -- Corner-peek LOS: probes 4, 8, and 12 studs ahead along Noli's heading when he is
                                        -- rounding or dashing straight past a corner, requiring tight aim from the peek point.
                                        local allowStraightCornerPeek = vrAttr == "Dashing" and speed >= 28 and moveDot >= 0.92 and lateralOffset <= 7.0
                                        if not hasLos and (isCornerCurve or allowStraightCornerPeek) and flatDist <= math.min(maxRange, 85) then
                                            local peekDir = if isCornerCurve and lookUnit then lookUnit else moveDir
                                            for _, probeDist in ipairs({ 4.0, 8.0, 12.0 }) do
                                                local probePt = kPos + peekDir * probeDist
                                                local pToMe = Vector3.new(myPos.X - probePt.X, 0, myPos.Z - probePt.Z)
                                                local pDist = pToMe.Magnitude
                                                local pAlong = math.max(0, pToMe:Dot(peekDir))
                                                local pLat = (pToMe - peekDir * pAlong).Magnitude
                                                local pDot = if pDist > 0.1 then peekDir:Dot(pToMe.Unit) else 1
                                                if pDot >= 0.94 and pLat <= 6.5
                                                    and noliParry.hasClearDashPath(kPos, probePt, killer)
                                                    and noliParry.hasClearDashPath(probePt, myPos, killer) then
                                                    hasLos = true
                                                    break
                                                end
                                            end
                                        end

                                        -- Verify Noli's actual forward dash trajectory along moveDir will not crash into
                                        -- a generator, crate, pillar, or wall before reaching our distance plane.
                                        local forwardCrashBlocked = false
                                        if hasLos and not targetingOther then
                                            local dashCheckDist = math.max(0, along - 2.5)
                                            if dashCheckDist > 2.0 then
                                                local dashEndPos = evalPos + moveDir * dashCheckDist
                                                if not noliParry.hasClearDashPath(evalPos, dashEndPos, killer) then
                                                    forwardCrashBlocked = true
                                                end
                                            end
                                        end

                                        if targetingOther then
                                            state.LastSkipReason = string.format("targetingOther @ %.1fst", flatDist)
                                        elseif forwardCrashBlocked then
                                            state.LastSkipReason = string.format("obstacleInDashPath @ %.1fst", flatDist)
                                        elseif hasLos then
                                            -- Account for VoidRush's 120 studs/s^2 ramp up to 60 studs/s plus ping/replication lead.
                                            local effectiveDist = curveArcDist or flatDist
                                            local horizon = targetTtc + netLead
                                            local v0 = math.clamp(closingSpeed, 0, 60)
                                            local tRamp = math.clamp((60 - v0) / 120, 0, horizon)
                                            local predictedTravel = v0 * tRamp + 60 * (tRamp * tRamp) + 60 * (horizon - tRamp)
                                            local remainingDist = math.max(0, effectiveDist - (spec.HitReach or 8.5))
                                            local effectiveSpeed = math.max(closingSpeed, predictedTravel / horizon)
                                            local ttc = (remainingDist / effectiveSpeed) - netLead
                                            -- If Jane Doe has Hallucination and Noli's server time-to-impact (ttc) is shorter than
                                            -- her 0.75s Hatchet windup, swinging cannot beat impact and guarantees a 1-hit slam.
                                            local tooLateForHallucination = spec.IsJaneDoe
                                                and ttc < ((spec.Windup or 0.75) - 0.03)
                                                and noliParry.hasHallucination(character)
                                            if tooLateForHallucination then
                                                state.LastSkipReason = string.format("janeHallucinationTooLate @ %.1fst (ttc=%.2fs)", effectiveDist, ttc)
                                            elseif remainingDist <= predictedTravel then
                                                local detailReason = string.format("%s @ %.1fst (v=%.0f, pingLead=%.0fms)", dashReason or "VoidRush", effectiveDist, v0, netLead * 1000)
                                                if tryFireCounter(character, spec, profile, killer, detailReason, effectiveDist, math.max(0, ttc)) then
                                                    break
                                                else
                                                    state.LastSkipReason = string.format("notReady @ %.1fst", effectiveDist)
                                                end
                                            else
                                                state.LastSkipReason = string.format("waitTTC @ %.1fst (rem=%.1f > trav=%.1f)", effectiveDist, remainingDist, predictedTravel)
                                            end
                                        else
                                            state.LastSkipReason = string.format("losBlocked @ %.1fst", flatDist)
                                        end
                                    end
                                else
                                    state.AimLockedSince[killer] = nil
                                    state.LastSkipReason = string.format("cone @ %.1fst (dot=%.2f, lat=%.1f/%.1f)", flatDist, moveDot, lateralOffset, maxLateral)
                                end
                            else
                                state.AimLockedSince[killer] = nil
                            end
                        end
                        end
                        end
                    end
                end
            end
        end
    end

    -- Intercept Forsaken's client-side "KB" remote directly so Void Rush knockback is scaled/blocked
    -- BEFORE ReplicatedConnections spawns its 8000*mass LinearVelocity (works even when Noli Parry is OFF).
    local utilModule = nil
    pcall(function()
        local mods = ReplicatedStorage:FindFirstChild("Modules")
        local utils = mods and mods:FindFirstChild("Utilities")
        local u = utils and utils:FindFirstChild("Util")
        if u and u:IsA("ModuleScript") then
            utilModule = (require :: any)(u)
        end
    end)

    local kbConnEntry = nil
    pcall(function()
        if type(debug) == "table" and type((debug :: any).getupvalues) == "function" and type(Network.SetConnection) == "function" then
            for _, uv in ipairs((debug :: any).getupvalues(Network.SetConnection)) do
                if type(uv) == "table" and type(uv.KB) == "table" and type(uv.KB.Callback) == "function" then
                    kbConnEntry = uv.KB
                    break
                end
            end
        end
    end)

    if kbConnEntry then
        local origKBCallback = kbConnEntry.Callback
        ToolkitState.override(kbConnEntry, "Callback", function(buf, ...)
            if genv.__ForsakenToolkitGeneration ~= executionGeneration then
                return origKBCallback(buf, ...)
            end

            local character, spec, profile = noliParry.getSurvivorSpec()
            if character and spec and profile and profile.AntiKnockback ~= false then
                local now = os.clock()
                local activeNoli = nil
                for _, k in ipairs(KillersFolder:GetChildren()) do
                    if noliParry.isNoliModel(k) then
                        local vr = k:GetAttribute("VoidRushState")
                        local lastDash = state.LastDashingAt[k] or 0
                        if vr == "Dashing" or (now - lastDash) <= 1.5 then
                            activeNoli = k
                            break
                        end
                    end
                end

                local inSlashWindow = now <= (state.SuppressKBUntil or 0)
                if activeNoli or inSlashWindow then
                    local keepScale = math.clamp((tonumber(profile.KnockbackKeep) or 50) / 100, 0, 1)
                    if keepScale <= 0.01 then
                        return
                    end
                    if keepScale < 0.99
                        and type(utilModule) == "table"
                        and type(utilModule.DeserializeVector) == "function"
                        and type(utilModule.SerializeVector) == "function" then
                        local okD, vec = pcall(utilModule.DeserializeVector, utilModule, buf)
                        if okD and typeof(vec) == "Vector3" then
                            local okS, scaledBuf = pcall(utilModule.SerializeVector, utilModule, vec * keepScale)
                            if okS and scaledBuf ~= nil then
                                return origKBCallback(scaledBuf, ...)
                            end
                        end
                    end
                end
            end

            if type(noliParry.getKillerKBKeepScale) == "function" then
                local okD, vec = false, nil
                if type(utilModule) == "table" and type(utilModule.DeserializeVector) == "function" then
                    okD, vec = pcall(utilModule.DeserializeVector, utilModule, buf)
                end
                local keepScale = noliParry.getKillerKBKeepScale(if okD and typeof(vec) == "Vector3" then vec else nil)
                if keepScale ~= nil then
                    if keepScale <= 0.01 then
                        return
                    end
                    if keepScale < 0.99
                        and okD
                        and typeof(vec) == "Vector3"
                        and type(utilModule) == "table"
                        and type(utilModule.SerializeVector) == "function" then
                        local okS, scaledBuf = pcall(utilModule.SerializeVector, utilModule, vec * keepScale)
                        if okS and scaledBuf ~= nil then
                            return origKBCallback(scaledBuf, ...)
                        end
                    end
                end
            end

            return origKBCallback(buf, ...)
        end)
    end

    ToolkitState.connect(RunService.RenderStepped, function(dt)
        if genv.__ForsakenToolkitGeneration ~= executionGeneration then
            return
        end

        local now = os.clock()
        -- Always track Noli Void Rush state even when auto-parry is OFF so Shedletsky knockback reduction works manually.
        for _, killer in ipairs(KillersFolder:GetChildren()) do
            if noliParry.isNoliModel(killer) and killer:GetAttribute("VoidRushState") == "Dashing" then
                state.LastDashingAt[killer] = now
            end
        end

        scanNoliVoidRushFast()

        local hasFace = state.FaceKiller ~= nil
        local hasKB = state.SuppressKBKiller ~= nil and now <= (state.SuppressKBUntil or 0)
        if not hasFace and not hasKB then
            if state.SuppressKBKiller ~= nil then
                state.SuppressKBKiller = nil
                state.ParryStartPos = nil
            end
            return
        end

        local character, spec, profile = noliParry.getSurvivorSpec()
        if not character or not spec or not profile then
            state.FaceKiller = nil
            state.SuppressKBKiller = nil
            state.SuppressKBUntil = 0
            state.ParryStartPos = nil
            noliParry.restoreAutoRotate()
            return
        end

        local myHum = character:FindFirstChildOfClass("Humanoid")
        local myRoot = character:FindFirstChild("HumanoidRootPart")
        if not myHum or myHum.Health <= 0 or not myRoot then
            state.FaceKiller = nil
            state.SuppressKBKiller = nil
            state.SuppressKBUntil = 0
            state.ParryStartPos = nil
            noliParry.restoreAutoRotate()
            return
        end

        if hasKB then
            local kbKiller = state.SuppressKBKiller
            if profile.AntiKnockback ~= false and kbKiller and kbKiller.Parent == KillersFolder then
                local kPos = noliParry.sampleKillerKinematics(kbKiller, now)
                noliParry.suppressKnockback(myRoot, kPos, profile.KnockbackKeep, spec.IsJaneDoe or spec.IsGuest)
            else
                state.SuppressKBKiller = nil
                state.SuppressKBUntil = 0
                state.ParryStartPos = nil
            end
        end

        if hasFace then
            local killer = state.FaceKiller
            if profile.AutoFace ~= true or not killer or killer.Parent ~= KillersFolder or now > state.FaceUntil then
                state.FaceKiller = nil
                noliParry.restoreAutoRotate()
                return
            end

            local kPos, kVel, kRoot = noliParry.sampleKillerKinematics(killer, now)
            if not kRoot then
                state.FaceKiller = nil
                noliParry.restoreAutoRotate()
                return
            end
            noliParry.applyTurnLock(character, myHum)
            faceKillerHorizontally(myRoot, kRoot, dt, profile.TurnSpeed, true, kVel, kPos)
        end
    end)

    ToolkitState.connect(RunService.Heartbeat, function()
        if genv.__ForsakenToolkitGeneration ~= executionGeneration then
            return
        end
        local now = os.clock()
        local kbKiller = state.SuppressKBKiller
        if not kbKiller or now > (state.SuppressKBUntil or 0) then
            return
        end
        local character, spec, profile = noliParry.getSurvivorSpec()
        if not character or not spec or not profile or profile.AntiKnockback == false or kbKiller.Parent ~= KillersFolder then
            return
        end
        local myRoot = character:FindFirstChild("HumanoidRootPart")
        if myRoot and myRoot:IsA("BasePart") then
            local kPos = noliParry.sampleKillerKinematics(kbKiller, now)
            noliParry.suppressKnockback(myRoot, kPos, profile.KnockbackKeep, spec.IsJaneDoe or spec.IsGuest)
        end
    end)
end)()

-- Guest 1337 Manual Reverse Charge (charges toward nearest killer and flips forward right before impact)
;(function()
    local rc = {
        Active = false,
        TargetKiller = nil,
        StartedAt = 0,
        Until = 0,
        SeenActive = false,
        EndedAt = 0,
        Flipped = false,
        FlipDir = nil,
        LastTrigger = 0,
        SavedAutoRotateHumanoid = nil,
        SavedAutoRotateValue = nil,
        SavedShiftLockCharacter = nil,
        SavedDisableShiftLockValue = nil,
        SavedRotationType = nil,
    }

    local function restoreReverseChargeTurnLock()
        rc.SavedAutoRotateHumanoid = nil
        rc.SavedAutoRotateValue = nil
        rc.SavedShiftLockCharacter = nil
        rc.SavedDisableShiftLockValue = nil
        rc.SavedRotationType = nil
        ToolkitState.turnLock.release("FT_RevCharge")
    end

    local function applyReverseChargeTurnLock(character, myHum)
        ToolkitState.turnLock.apply("FT_RevCharge", character, myHum)
    end

    local function stopReverseCharge()
        rc.Active = false
        rc.TargetKiller = nil
        rc.StartedAt = 0
        rc.Until = 0
        rc.SeenActive = false
        rc.EndedAt = 0
        rc.Flipped = false
        rc.FlipDir = nil
        rc.FallbackMoveDir = nil
        restoreReverseChargeTurnLock()
    end

    local function rotateRootTowardDir(myRoot, targetDir, dt, turnSpeed)
        if not myRoot or not myRoot.Parent or typeof(targetDir) ~= "Vector3" then
            return false
        end
        local flatTgt = Vector3.new(targetDir.X, 0, targetDir.Z)
        if flatTgt.Magnitude <= 0.05 then
            return false
        end
        local myPos = myRoot.Position
        local tgtDir = flatTgt.Unit
        local clampedSpeed = math.clamp(tonumber(turnSpeed) or 80, 1, 100)
        local curLook = myRoot.CFrame.LookVector
        local flatCur = Vector3.new(curLook.X, 0, curLook.Z)
        if clampedSpeed >= 100 or flatCur.Magnitude <= 0.01 then
            myRoot.CFrame = CFrame.lookAt(myPos, myPos + tgtDir)
            return true
        end

        local t = (clampedSpeed - 1) / 98
        local radPerSec = 0.75 + 55 * (t ^ 1.7)
        local maxStep = radPerSec * math.clamp(dt or 0.016, 0, 0.1)

        local curDir = flatCur.Unit
        local curYaw = math.atan2(-curDir.X, -curDir.Z)
        local tgtYaw = math.atan2(-tgtDir.X, -tgtDir.Z)
        local diff = (tgtYaw - curYaw + math.pi) % (2 * math.pi) - math.pi

        if math.abs(diff) <= maxStep then
            myRoot.CFrame = CFrame.lookAt(myPos, myPos + tgtDir)
            return true
        end
        local newYaw = curYaw + math.clamp(diff, -maxStep, maxStep)
        myRoot.CFrame = CFrame.new(myPos) * CFrame.Angles(0, newYaw, 0)
        return math.abs(diff) <= 0.18
    end

    local function computeReverseFlipDir(moveDir)
        local cam = workspace.CurrentCamera
        if cam then
            local camFlat = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
            if camFlat.Magnitude > 0.05 then
                local camUnit = camFlat.Unit
                if camUnit:Dot(moveDir) < 0.15 then
                    return camUnit
                end
            end
        end
        return -moveDir
    end

    function noliParry.resetReverseCharge()
        stopReverseCharge()
    end

    function noliParry.isReverseChargeReady()
        local character = LocalPlayer.Character
        if not character or character.Parent ~= SurvivorsFolder or not noliParry.isGuestModel(character) then
            return false
        end
        local myActor = getActorForCharacter(character)
        if type(myActor) == "table" then
            if type(myActor.DisabledAbilities) == "table" and myActor.DisabledAbilities.Charge then
                return false
            end
            if noliParry.isActorCooldownActive(myActor, "Charge") then
                return false
            end
            local ab = myActor.Behavior and myActor.Behavior.Abilities and myActor.Behavior.Abilities.Charge
            if type(ab) == "table" and ab.Disabled == true then
                return false
            end
        end
        return isAbilityOffCooldown(getAbilityButton("Charge"))
    end

    function noliParry.triggerReverseCharge()
        local now = os.clock()
        if rc.Active or (now - rc.LastTrigger) < 0.6 then
            return false
        end

        local character = LocalPlayer.Character
        if not character or character.Parent ~= SurvivorsFolder or not noliParry.isGuestModel(character) then
            return false
        end
        local myHum = character:FindFirstChildOfClass("Humanoid")
        local myRoot = character:FindFirstChild("HumanoidRootPart")
        if not myHum or myHum.Health <= 0 or not myRoot or not myRoot:IsA("BasePart") then
            return false
        end
        if character:GetAttribute("Ragdolling") == true
            or character:GetAttribute("IsRagdolled") == true
            or character:GetAttribute("AbilitiesDisabled") == true then
            return false
        end
        if type(StatusesModule) == "table" then
            local current = StatusesModule.CurrentStatuses
            if type(current) == "table" and type(current[LocalPlayer]) == "table" then
                if current[LocalPlayer].Helpless ~= nil or current[LocalPlayer].Stunned ~= nil then
                    return false
                end
            end
        end

        local myActor = getActorForCharacter(character)
        if type(myActor) == "table" then
            if type(myActor.DisabledAbilities) == "table" and myActor.DisabledAbilities.Charge then
                return false
            end
            if noliParry.isActorCooldownActive(myActor, "Charge") then
                return false
            end
            local ab = myActor.Behavior and myActor.Behavior.Abilities and myActor.Behavior.Abilities.Charge
            if type(ab) == "table" and ab.Disabled == true then
                return false
            end
        end
        if not isAbilityOffCooldown(getAbilityButton("Charge")) then
            return false
        end

        local myPos = myRoot.Position
        local chargeDir = nil
        local cam = workspace.CurrentCamera
        if cam then
            local camFlat = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
            if camFlat.Magnitude > 0.05 then
                chargeDir = camFlat.Unit
            end
        end
        if not chargeDir then
            local rootFlat = Vector3.new(myRoot.CFrame.LookVector.X, 0, myRoot.CFrame.LookVector.Z)
            chargeDir = if rootFlat.Magnitude > 0.05 then rootFlat.Unit else Vector3.new(0, 0, -1)
        end

        -- Release any active parry turn-lock before taking over Shiftlock
        if entanglementParryState.FaceKiller ~= nil then
            entanglementParryState.FaceKiller = nil
            entanglementParryState.FaceIsChance = false
            entanglementParryState.FaceAbility = nil
            restoreAutoRotate()
        end
        if noliParry.State and noliParry.State.FaceKiller ~= nil then
            noliParry.State.FaceKiller = nil
            noliParry.restoreAutoRotate()
        end

        local flipDelay = math.clamp(tonumber(Settings.GuestReverseChargeFlipDelay) or 0.06, 0, 0.35)
        local turnSpeed = math.clamp(tonumber(Settings.GuestReverseChargeTurnSpeed) or 85, 1, 100)

        rc.Active = true
        rc.TargetKiller = nil
        rc.StartedAt = now
        -- Cap reverse hold so a missed charge hands control back cleanly instead of running backwards
        rc.Until = now + flipDelay + 0.50
        rc.SeenActive = false
        rc.EndedAt = 0
        rc.Flipped = flipDelay <= 0.005
        rc.FallbackMoveDir = chargeDir
        rc.FlipDir = -chargeDir
        rc.LastTrigger = now

        applyReverseChargeTurnLock(character, myHum)

        if rc.Flipped then
            rotateRootTowardDir(myRoot, rc.FlipDir, 0.016, turnSpeed)
        else
            rotateRootTowardDir(myRoot, chargeDir, 0.016, turnSpeed)
        end
        pcall(function()
            myHum:Move(chargeDir, false)
        end)

        pcall(originalFireServerConnection, Network, "UseActorAbility", "REMOTE_EVENT", "Charge")
        return true
    end

    ToolkitState.connect(RunService.RenderStepped, function(dt)
        if genv.__ForsakenToolkitGeneration ~= executionGeneration or not rc.Active then
            return
        end

        local now = os.clock()
        local character = LocalPlayer.Character
        if now > rc.Until
            or not character
            or character.Parent ~= SurvivorsFolder
            or not noliParry.isGuestModel(character) then
            stopReverseCharge()
            return
        end

        local myHum = character:FindFirstChildOfClass("Humanoid")
        local myRoot = character:FindFirstChild("HumanoidRootPart")
        if not myHum or myHum.Health <= 0 or not myRoot then
            stopReverseCharge()
            return
        end

        local inGrace = false
        local stillCharging = entanglementParryState.isGuestStillCharging(character, myHum)
        if stillCharging then
            rc.SeenActive = true
            rc.EndedAt = 0
        elseif rc.SeenActive or (now - rc.StartedAt) >= 0.45 then
            if rc.EndedAt == 0 then
                rc.EndedAt = now
            end
            if (now - rc.EndedAt) >= 0.08 then
                stopReverseCharge()
                return
            end
            inGrace = true
        end

        local chargeDir = rc.FallbackMoveDir
        local flipDelay = math.clamp(tonumber(Settings.GuestReverseChargeFlipDelay) or 0.06, 0, 0.35)
        local turnSpeed = math.clamp(tonumber(Settings.GuestReverseChargeTurnSpeed) or 85, 1, 100)

        if not rc.Flipped and (now - rc.StartedAt) >= flipDelay then
            rc.Flipped = true
            rc.FlipDir = computeReverseFlipDir(chargeDir)
        end

        local handOffToShiftLock = false
        if rc.Flipped then
            local flipDir = rc.FlipDir
            if chargeDir and chargeDir.Magnitude > 0.05 then
                local cam = workspace.CurrentCamera
                if cam then
                    local camFlat = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
                    if camFlat.Magnitude > 0.05 and camFlat.Unit:Dot(chargeDir) < 0.20 then
                        flipDir = camFlat.Unit
                        rc.FlipDir = flipDir
                        local curFlat = Vector3.new(myRoot.CFrame.LookVector.X, 0, myRoot.CFrame.LookVector.Z)
                        if curFlat.Magnitude > 0.05 and curFlat.Unit:Dot(flipDir) >= 0.94 then
                            handOffToShiftLock = true
                        end
                    end
                end
            end
            if handOffToShiftLock then
                restoreReverseChargeTurnLock()
            else
                applyReverseChargeTurnLock(character, myHum)
                if flipDir and flipDir.Magnitude > 0.05 then
                    rotateRootTowardDir(myRoot, flipDir, dt, turnSpeed)
                end
            end
        else
            applyReverseChargeTurnLock(character, myHum)
            if chargeDir and chargeDir.Magnitude > 0.05 then
                rotateRootTowardDir(myRoot, chargeDir, dt, turnSpeed)
            end
        end

        if not inGrace and chargeDir and chargeDir.Magnitude > 0.05 then
            pcall(function()
                myHum:Move(chargeDir, false)
            end)
        end
    end)
end)()

-- Slasher Gashing Wound Parry (Two Time backstab punish):
-- When playing Slasher and a Two Time behind/flanking your back begins a Stab
-- or Crouch Lunge within GashingWoundRange, Slasher turns directly onto the
-- Two Time (converting the backstab into a non-stunning front hit) and fires
-- GashingWound while tracking them through the 0.333s startup lunge.
local SLASHER_VARIANTS = {
    Slasher = true,
    SlasherMasked = true,
    SlasherSwift = true,
    ["!Slasher_FRIDAY"] = true,
    Jason = true,
}

local GASHING_WOUND_GRAB_ANIM_ID = "101736016625776"
local TWO_TIME_CROUCH_LUNGE_ANIM_IDS = {
    ["89448354637442"] = true,  -- LungeStart
    ["115194624791339"] = true, -- LungeLoop
}
local TWO_TIME_CROUCH_STAB_SOUND_IDS = {
    ["101489994047160"] = true, -- CrouchStab
}
local GUEST_CHARGE_ANIM_IDS = {
    ["106014898528300"] = true, -- Guest1337 base Charge
}
local GUEST_CHARGE_SOUND_IDS = {
    ["126814334954192"] = true, -- Guest1337 base ChargingStart
}
local GUEST_CHARGE_HIT_SOUND_IDS = {
    ["99002580763000"] = true,  -- Guest1337 base ChargingHit / ChargingHitWeak
    ["6242625019"] = true,      -- ChargeCooldownActivated
    ["122608370066930"] = true, -- Guest skin ChargingHit
    ["123215129529409"] = true, -- Guest skin ChargingHit
    ["127659872748579"] = true, -- Guest skin ChargingHit
    ["128320899215819"] = true, -- Guest skin ChargingHit
    ["139568471938605"] = true, -- Guest skin ChargingHit
    ["91729596070965"] = true,  -- Guest skin ChargingHit
}

local gashingWoundState = {
    LastParryTime = 0,
    LastNotification = 0,
    ParriesFired = 0,
    LastSourceLabel = nil,
    TriggeredSignals = {},
    FaceTarget = nil,
    FaceUntil = 0,
    FaceTurnSpeed = 100,
    TwoTimeMoveSpeed = nil,
    TwoTimeAllowMove = false,
    TwoTimeLocked = false,
    SprintingModuleLoaded = false,
    SprintingModule = nil,
    ParryStartPos = nil,
    ParryStartTime = 0,
    SavedAutoRotateHumanoid = nil,
    SavedAutoRotateValue = nil,
    SavedShiftLockCharacter = nil,
    SavedDisableShiftLockValue = nil,
    SavedRotationType = nil,
    LastVeeSk8At = {},
    LastGuestPunchAt = {},
    LastRejectedCrouchAt = {},
    PendingTwoTimeCrouch = {},
    GuestChargeState = {},
    GlobalGuestChargeCooldownUntil = 0,
    LastSlasherChar = nil,
    LastSlasherTimesHit = nil,
    GuestPunchKBUntil = 0,
    GuestPunchKBTarget = nil,
    TargetKinematics = {},
    LastPrune = 0,
}

local function restoreGashingWoundAutoRotate()
    gashingWoundState.SavedAutoRotateHumanoid = nil
    gashingWoundState.SavedAutoRotateValue = nil
    gashingWoundState.SavedShiftLockCharacter = nil
    gashingWoundState.SavedDisableShiftLockValue = nil
    gashingWoundState.SavedRotationType = nil
    ToolkitState.turnLock.release("FT_GW")
end

function gashingWoundState.applyTurnLock(character, myHum)
    ToolkitState.turnLock.apply("FT_GW", character, myHum)
end

local function resetGashingWoundState()
    table.clear(gashingWoundState.TriggeredSignals)
    table.clear(gashingWoundState.LastVeeSk8At)
    table.clear(gashingWoundState.LastGuestPunchAt)
    table.clear(gashingWoundState.LastRejectedCrouchAt)
    table.clear(gashingWoundState.PendingTwoTimeCrouch)
    table.clear(gashingWoundState.GuestChargeState)
    table.clear(gashingWoundState.TargetKinematics)
    gashingWoundState.GlobalGuestChargeCooldownUntil = 0
    gashingWoundState.LastSlasherChar = nil
    gashingWoundState.LastSlasherTimesHit = nil
    gashingWoundState.FaceTarget = nil
    gashingWoundState.FaceUntil = 0
    gashingWoundState.TwoTimeMoveSpeed = nil
    gashingWoundState.TwoTimeAllowMove = false
    gashingWoundState.TwoTimeLocked = false
    gashingWoundState.ParryStartPos = nil
    gashingWoundState.ParryStartTime = 0
    gashingWoundState.GuestPunchKBUntil = 0
    gashingWoundState.GuestPunchKBTarget = nil
    restoreGashingWoundAutoRotate()
end

local function isSlasherCharacter(character)
    return character ~= nil
        and character.Parent == KillersFolder
        and SLASHER_VARIANTS[character.Name] == true
end

local function isSlasherGashingWoundReady(character)
    if not isSlasherCharacter(character) then
        return false
    end
    if (os.clock() - gashingWoundState.LastParryTime) < 1.2 then
        return false
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        return false
    end
    if character:GetAttribute("Ragdolling") == true
        or character:GetAttribute("Stunned") == true
        or character:GetAttribute("AbilitiesDisabled") == true then
        return false
    end
    if type(StatusesModule) == "table" then
        local current = StatusesModule.CurrentStatuses
        if type(current) == "table" and type(current[LocalPlayer]) == "table" then
            if current[LocalPlayer].Stunned ~= nil or current[LocalPlayer].Helpless ~= nil then
                return false
            end
        end
    end
    local myActor = getActorForCharacter(character)
    if noliParry.isActorCooldownActive(myActor, "GashingWound") then
        return false
    end
    return isAbilityOffCooldown(getAbilityButton("GashingWound"))
end

local function isPlayingGashingWoundGrab(character)
    local hum = character and character:FindFirstChildOfClass("Humanoid")
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if not animator then
        return false
    end
    local grabIds = { [GASHING_WOUND_GRAB_ANIM_ID] = true }
    local myActor = getActorForCharacter(character)
    local gwAnim = myActor and myActor.Config and myActor.Config.Animations and myActor.Config.Animations.GashingWound
    if type(gwAnim) == "table" and type(gwAnim.KillerRig) == "string" then
        local norm = normalizeAssetId(gwAnim.KillerRig)
        if norm then
            grabIds[norm] = true
        end
    end
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        if track.IsPlaying and track.Animation then
            local norm = normalizeAssetId(track.Animation.AnimationId)
            if norm and grabIds[norm] then
                return true
            end
        end
    end
    return false
end

local function isTwoTimeCrouchStabSignal(twoTimeModel, signalObj, assetId)
    if twoTimeModel and twoTimeModel:GetAttribute("Crouching") == true then
        return true
    end
    if typeof(signalObj) == "Instance" then
        if signalObj:IsA("Sound") then
            if signalObj.Name == "CrouchStab" or (assetId and TWO_TIME_CROUCH_STAB_SOUND_IDS[assetId]) then
                return true
            end
        elseif signalObj:IsA("AnimationTrack") then
            local anim = signalObj.Animation
            local name = (anim and anim.Name ~= "" and anim.Name) or signalObj.Name
            if name == "LungeStart" or name == "LungeLoop" or (assetId and TWO_TIME_CROUCH_LUNGE_ANIM_IDS[assetId]) then
                return true
            end
        end
    end
    local actor = getActorForCharacter(twoTimeModel)
    local cfg = type(actor) == "table" and actor.Config or nil
    if type(cfg) == "table" and assetId then
        if type(cfg.Animations) == "table" then
            if normalizeAssetId(cfg.Animations.LungeStart) == assetId
                or normalizeAssetId(cfg.Animations.LungeLoop) == assetId then
                return true
            end
        end
        if type(cfg.Sounds) == "table" and normalizeAssetId(cfg.Sounds.CrouchStab) == assetId then
            return true
        end
    end
    return false
end

local function getGWProfile(targetName)
    local prof = Settings.GashingWoundProfiles and Settings.GashingWoundProfiles[targetName]
    if type(prof) ~= "table" then
        prof = cloneDefaultGashingWoundProfile(targetName)
        Settings.GashingWoundProfiles[targetName] = prof
    end
    return prof
end

local function isTwoTimeBackstabAttempt(twoTimeModel, myRoot, isCrouchStab, prof)
    if not twoTimeModel or twoTimeModel.Parent ~= SurvivorsFolder or twoTimeModel.Name ~= "TwoTime" then
        return false
    end
    local tRoot = twoTimeModel:FindFirstChild("HumanoidRootPart")
    local tHum = twoTimeModel:FindFirstChildOfClass("Humanoid")
    if not tRoot or not tRoot:IsA("BasePart") or not tHum or tHum.Health <= 0 then
        return false
    end

    local standRange = math.clamp(tonumber(prof.StandingRange) or 12, 4, 30)
    local crouchRange = math.clamp(tonumber(prof.CrouchRange) or 28, 10, 35)
    local maxRange = if isCrouchStab then math.max(standRange, crouchRange) else standRange

    local myPos = myRoot.Position
    local tPos = tRoot.Position
    local dist = (tPos - myPos).Magnitude
    if dist > maxRange or math.abs(tPos.Y - myPos.Y) > 9 then
        return false
    end

    local flatToTwoTime = Vector3.new(tPos.X - myPos.X, 0, tPos.Z - myPos.Z)
    local myLook = Vector3.new(myRoot.CFrame.LookVector.X, 0, myRoot.CFrame.LookVector.Z)
    if flatToTwoTime.Magnitude > 0.1 and myLook.Magnitude > 0.05 then
        local toTwoTimeDir = flatToTwoTime.Unit
        local myLookDir = myLook.Unit
        local tLook = Vector3.new(tRoot.CFrame.LookVector.X, 0, tRoot.CFrame.LookVector.Z)

        if isCrouchStab then
            if dist > 6.5 and tLook.Magnitude > 0.05 then
                local tDir = tLook.Unit
                local toKiller = -toTwoTimeDir
                local aimDot = tDir:Dot(toKiller)
                local minAimDot = if dist > 10 then 0.65 else 0.35
                if aimDot < minAimDot then
                    return false
                end
                local flatToKiller = Vector3.new(myPos.X - tPos.X, 0, myPos.Z - tPos.Z)
                local fwd = flatToKiller:Dot(tDir)
                local lat = (flatToKiller - tDir * math.max(0, fwd)).Magnitude
                local maxLat = if dist > 10 then 4.5 else 6.0
                if lat > maxLat then
                    return false
                end
            end
        else
            local backDot = myLookDir:Dot(toTwoTimeDir)
            if backDot > 0.72 then
                return false
            end
            if dist > 8.5 and tLook.Magnitude > 0.05 then
                if tLook.Unit:Dot(-toTwoTimeDir) < -0.15 then
                    return false
                end
            end
        end
    end

    return hasLineOfSight(tPos, myPos)
end

function gashingWoundState.updateGuestChargeState(guestModel, isChargingNow, myRoot, startedHintTime)
    if not guestModel or guestModel.Parent ~= SurvivorsFolder or guestModel.Name ~= "Guest1337" then
        return nil
    end
    local now = os.clock()
    local rec = gashingWoundState.GuestChargeState[guestModel]
    if isChargingNow then
        if not rec or (now - (rec.LastSeenAt or 0)) > 0.25 then
            local hint = math.clamp(tonumber(startedHintTime) or 0, 0, 0.35)
            local initDist = nil
            if myRoot and myRoot:IsA("BasePart") then
                local gRootInit = guestModel:FindFirstChild("HumanoidRootPart")
                if gRootInit and gRootInit:IsA("BasePart") then
                    initDist = (gRootInit.Position - myRoot.Position).Magnitude
                end
            end
            rec = {
                StartedAt = now - hint,
                LastSeenAt = now,
                LastBlockedAt = 0,
                WasBlocked = false,
                StartedDist = initDist,
                DirHistory = {},
            }
            gashingWoundState.GuestChargeState[guestModel] = rec
        else
            rec.LastSeenAt = now
            if type(rec.DirHistory) ~= "table" then
                rec.DirHistory = {}
            end
            if rec.StartedDist == nil and myRoot and myRoot:IsA("BasePart") then
                local gRootInit = guestModel:FindFirstChild("HumanoidRootPart")
                if gRootInit and gRootInit:IsA("BasePart") then
                    rec.StartedDist = (gRootInit.Position - myRoot.Position).Magnitude
                end
            end
        end

        local gRoot = guestModel:FindFirstChild("HumanoidRootPart")
        local qh = guestModel:HasTag("Replicating") and guestModel:FindFirstChild("QueryHitbox")
        local lookPart = if qh and qh:IsA("BasePart") then qh else gRoot
        if lookPart and lookPart:IsA("BasePart") then
            local lv = lookPart.CFrame.LookVector
            local flatLv = Vector3.new(lv.X, 0, lv.Z)
            if flatLv.Magnitude > 0.05 then
                local hist = rec.DirHistory
                local last = hist[#hist]
                if not last or (now - last.t) >= 0.02 then
                    table.insert(hist, { t = now, dir = flatLv.Unit })
                    while #hist > 2 and (now - hist[1].t) > 0.18 do
                        table.remove(hist, 1)
                    end
                end
            end
        end

        if myRoot and myRoot:IsA("BasePart") then
            local trackedPos = gashingWoundState.sampleTargetKinematics(guestModel)
            local gPos = if typeof(trackedPos) == "Vector3" then trackedPos elseif gRoot and gRoot:IsA("BasePart") then gRoot.Position else nil
            if gPos and not hasLineOfSight(gPos, myRoot.Position) then
                rec.LastBlockedAt = now
                rec.WasBlocked = true
            end
        end
        return rec
    else
        if rec and (now - (rec.LastSeenAt or 0)) > 0.18 then
            gashingWoundState.GuestChargeState[guestModel] = nil
        end
        return gashingWoundState.GuestChargeState[guestModel]
    end
end

function gashingWoundState.markGlobalGuestChargeCooldown(guestModel)
    local dur = 20
    if guestModel then
        local actor = getActorForCharacter(guestModel)
        local cfg = type(actor) == "table" and actor.Config or nil
        if type(cfg) == "table" and tonumber(cfg.KillerChargeResistanceDuration) ~= nil then
            dur = math.clamp(tonumber(cfg.KillerChargeResistanceDuration) :: number, 5, 60)
        end
    end
    local untilT = os.clock() + dur
    if untilT > (gashingWoundState.GlobalGuestChargeCooldownUntil or 0) then
        gashingWoundState.GlobalGuestChargeCooldownUntil = untilT
    end
end

function gashingWoundState.isGuestGlobalChargeCooldownActive(character)
    if os.clock() < (gashingWoundState.GlobalGuestChargeCooldownUntil or 0) then
        return true
    end
    if character and character.Parent then
        local ok, attrs = pcall(function()
            return character:GetAttributes()
        end)
        if ok and type(attrs) == "table" then
            for k, v in pairs(attrs) do
                local low = string.lower(tostring(k))
                if (string.find(low, "chargeresist", 1, true) or string.find(low, "chargecooldown", 1, true))
                    and v ~= nil and v ~= false and v ~= 0 then
                    return true
                end
            end
        end
    end
    return false
end

function gashingWoundState.checkSoundForGlobalGuestChargeHit(sound, sourceSurvivor, soundId)
    if not sound or not sound:IsA("Sound") then
        return
    end
    local character = LocalPlayer.Character
    if not isSlasherCharacter(character) or isPlayingGashingWoundGrab(character) then
        return
    end
    local myRoot = character:FindFirstChild("HumanoidRootPart")
    if not myRoot or not myRoot:IsA("BasePart") then
        return
    end

    local sid = soundId or normalizeAssetId(sound.SoundId)
    local isHitSound = (sid and GUEST_CHARGE_HIT_SOUND_IDS[sid] == true)
        or sound.Name == "ChargingHit"
        or sound.Name == "ChargingHitWeak"
        or sound.Name == "ChargeCooldownActivated"
    if not isHitSound and sourceSurvivor and sourceSurvivor.Name == "Guest1337" then
        local actor = getActorForCharacter(sourceSurvivor)
        local sounds = actor and actor.Config and actor.Config.Sounds
        if type(sounds) == "table" and sid then
            for _, key in ipairs({ "ChargingHit", "ChargingHitWeak", "ChargeCooldownActivated" }) do
                if type(sounds[key]) == "string" and normalizeAssetId(sounds[key]) == sid then
                    isHitSound = true
                    break
                end
            end
        end
    end
    if not isHitSound then
        return
    end

    -- Confirm the hit happened on/next to Slasher (sound inside Slasher, or Guest/part within 16 studs)
    if sound:IsDescendantOf(character) then
        gashingWoundState.markGlobalGuestChargeCooldown(sourceSurvivor)
        return
    end
    local sPos = nil
    if sourceSurvivor and sourceSurvivor.Name == "Guest1337" then
        local gRoot = sourceSurvivor:FindFirstChild("HumanoidRootPart")
        if gRoot and gRoot:IsA("BasePart") then
            sPos = gRoot.Position
        end
    elseif sound.Parent and sound.Parent:IsA("BasePart") then
        sPos = sound.Parent.Position
    end
    if not sPos or (sPos - myRoot.Position).Magnitude <= 16 then
        gashingWoundState.markGlobalGuestChargeCooldown(sourceSurvivor)
    end
end

local function isGuestChargeInRange(guestModel, myRoot, prof)
    if not guestModel or guestModel.Parent ~= SurvivorsFolder or guestModel.Name ~= "Guest1337" then
        return false, nil
    end
    if gashingWoundState.isGuestGlobalChargeCooldownActive(LocalPlayer.Character) then
        return false, nil
    end
    local gRoot = guestModel:FindFirstChild("HumanoidRootPart")
    local gHum = guestModel:FindFirstChildOfClass("Humanoid")
    if not gRoot or not gRoot:IsA("BasePart") or not gHum or gHum.Health <= 0 then
        return false, nil
    end

    local now = os.clock()
    local rec = gashingWoundState.updateGuestChargeState(guestModel, true, myRoot, nil)
    -- Persist corner-charge flag for the whole Charge (up to 1.5s) so a Guest who turns a corner
    -- far away (25..40 studs) and takes >0.45s to close into timing range still counts as a corner charge.
    local isCornerPopOut = rec ~= nil and rec.WasBlocked == true and (rec.LastBlockedAt or 0) > 0 and (now - rec.LastBlockedAt) <= 1.5

    local minRange = math.clamp(tonumber(prof.MinChargeRange) or 18, 0, 30)
    local maxRange = math.clamp(tonumber(prof.ChargeRange) or 24, 6, 45)
    local myPos = myRoot.Position
    local trackedPos, trackedVel = gashingWoundState.sampleTargetKinematics(guestModel)
    local gPos = if typeof(trackedPos) == "Vector3" then trackedPos else gRoot.Position
    local dist = (gPos - myPos).Magnitude

    -- If Guest started charging >= MinChargeRange (far away) or behind a corner, don't drop them
    -- if they dip under MinChargeRange while rounding the corner or straightening out into timing range.
    local startedFarEnough = rec ~= nil and rec.StartedDist ~= nil and rec.StartedDist >= minRange
    local outerMinRange = if isCornerPopOut then math.min(minRange, 3.5) else math.min(minRange, 11)
    if dist < outerMinRange or dist > maxRange or math.abs(gPos.Y - myPos.Y) > 9 then
        return false, nil
    end

    local flatToKiller = Vector3.new(myPos.X - gPos.X, 0, myPos.Z - gPos.Z)
    local flatDist = flatToKiller.Magnitude

    -- Respect Guest's exact Charge duration timer (1.5s @ 34 sp, 2 rad/s turn from Guest1337.Config):
    -- skip if Charge will expire more than 5.5 studs in front of Slasher (outside Gashing Wound's ~6.26-stud hitbox)
    local actor = getActorForCharacter(guestModel)
    local cfg = type(actor) == "table" and actor.Config or nil
    local chargeDuration = (type(cfg) == "table" and tonumber(cfg.ChargingDuration)) or 1.5
    local chargeSpeed = (type(cfg) == "table" and tonumber(cfg.ChargingSpeed)) or 34
    local chargeTurnSpeed = (type(cfg) == "table" and tonumber(cfg.ChargingTurnSpeed)) or 2
    local chargeElapsed = if rec then math.max(0, now - (rec.StartedAt or now)) else 0
    local remainingTime = math.max(0, chargeDuration - chargeElapsed)
    if remainingTime <= 0.05 or (remainingTime < 0.16 and flatDist > 6.0) then
        return false, nil
    end
    local predictedEndDist = flatDist - (remainingTime * chargeSpeed)
    if predictedEndDist > 5.5 then
        return false, nil
    end

    local triggerMode = if isCornerPopOut then "corner" else nil

    if flatDist > 0.5 then
        local toKillerDir = flatToKiller.Unit
        local qh = guestModel:HasTag("Replicating") and guestModel:FindFirstChild("QueryHitbox")
        local lookPart = if qh and qh:IsA("BasePart") then qh else gRoot
        local gLook = Vector3.new(lookPart.CFrame.LookVector.X, 0, lookPart.CFrame.LookVector.Z)
        local gDir = if gLook.Magnitude > 0.05 then gLook.Unit else toKillerDir
        local aimDot = gDir:Dot(toKillerDir)
        local fwd = flatToKiller:Dot(gDir)
        local lat = (flatToKiller - gDir * math.max(0, fwd)).Magnitude

        local flatVel = if typeof(trackedVel) == "Vector3"
            then Vector3.new(trackedVel.X, 0, trackedVel.Z)
            else Vector3.new(gRoot.AssemblyLinearVelocity.X, 0, gRoot.AssemblyLinearVelocity.Z)

        -- Unified impact timing matched to Gashing Wound's 0.36s..0.50s server hitbox burst:
        -- wait until Guest is <= (0.43s + ping) from entering the grab hitbox (~5.0..5.5 studs)
        -- for BOTH straight and curved charges so far charges never trigger Gashing Wound early.
        local ping = math.clamp(tonumber(LocalPlayer:GetNetworkPing()) or 0, 0, 0.25)
        local maxHitTime = math.clamp(0.43 + ping, 0.40, 0.56)
        local maxStraightHitTime = math.max(maxHitTime, math.min(0.54 + ping, math.max(0, minRange - 5.0) / chargeSpeed + 0.04))

        -- 1. Direct in-range / close Gashing Wound grab zone check (<= 10 studs on corner pop-out or if MinChargeRange allows)
        local inGrabRangeOk = false
        if flatDist <= 10 and (isCornerPopOut or dist >= minRange) then
            if aimDot >= 0.45 and lat <= 5.5 then
                inGrabRangeOk = true
            elseif flatVel.Magnitude >= 12 then
                local vDir = flatVel.Unit
                local vFwd = flatToKiller:Dot(vDir)
                local vLat = (flatToKiller - vDir * math.max(0, vFwd)).Magnitude
                if vDir:Dot(toKillerDir) >= 0.45 and vLat <= 5.5 then
                    inGrabRangeOk = true
                end
            end
        end

        -- 2. Straight-charge check (strict corridor + timed to <= maxStraightHitTime so far straight charges wait until right on time)
        local straightOk = false
        if not inGrabRangeOk and (isCornerPopOut or startedFarEnough or dist >= minRange) then
            local effSpeed = math.clamp(
                if flatVel.Magnitude >= 18 then math.max(chargeSpeed, flatVel:Dot(toKillerDir)) else chargeSpeed,
                26,
                44
            )
            local straightHitTime = math.max(0, flatDist - 5.0) / effSpeed
            if straightHitTime <= maxStraightHitTime and aimDot >= 0.72 and lat <= 5.0 then
                straightOk = true
                if flatVel.Magnitude >= 14 then
                    local vDir = flatVel.Unit
                    local vFwd = flatToKiller:Dot(vDir)
                    local vLat = (flatToKiller - vDir * math.max(0, vFwd)).Magnitude
                    if vDir:Dot(toKillerDir) < 0.60 or vLat > 5.5 then
                        straightOk = false
                    end
                end
            end
        end

        -- 3. Timed curving / corner-curve detection:
        -- Simulate Guest's curve only up to maxHitTime (~0.43s + ping) with a 5.2..5.5 stud hitbox target
        -- so curves wait until Guest actually arrives inside Gashing Wound's 0.36s..0.50s burst.
        local curveOk = false
        if not inGrabRangeOk and not straightOk then
            local dotRate = 0
            local yawSpeed = 0
            local hist = rec and rec.DirHistory
            if type(hist) == "table" and #hist >= 1 then
                local ref = hist[1]
                local dtRef = now - ref.t
                if dtRef >= 0.04 then
                    dotRate = (aimDot - ref.dir:Dot(toKillerDir)) / dtRef
                    yawSpeed = math.acos(math.clamp(gDir:Dot(ref.dir), -1, 1)) / dtRef
                end
            end

            local isCurvingIn = (yawSpeed >= 0.35 and dotRate >= 0.20 and aimDot >= 0.30)
            local isCornerCurve = isCornerPopOut and aimDot >= 0.30 and (dotRate >= 0.15 or (aimDot >= 0.55 and lat <= 6.2))
            if isCurvingIn or isCornerCurve then
                local simPos = Vector3.new(gPos.X, 0, gPos.Z)
                local targetFlat = Vector3.new(myPos.X, 0, myPos.Z)
                local simDir = gDir
                local simHorizon = math.min(remainingTime, maxHitTime)
                local stepDt = 0.03
                local simT = 0
                local arcThreshold = if isCornerPopOut then 5.5 else 5.2
                local firstHitTime = nil
                while simT < simHorizon do
                    local h = math.min(stepDt, simHorizon - simT)
                    simT += h
                    local toTgt = targetFlat - simPos
                    if toTgt.Magnitude > 0.1 then
                        local desired = toTgt.Unit
                        local delta = desired - simDir
                        local maxTurn = chargeTurnSpeed * h
                        if delta.Magnitude <= maxTurn then
                            simDir = desired
                        elseif delta.Magnitude > 0.001 then
                            simDir = (simDir + delta.Unit * maxTurn).Unit
                        end
                    end
                    simPos = simPos + simDir * (chargeSpeed * h)
                    if (targetFlat - simPos).Magnitude <= arcThreshold then
                        firstHitTime = simT
                        break
                    end
                end

                if firstHitTime ~= nil and firstHitTime <= maxHitTime then
                    if isCornerPopOut or dist >= minRange or firstHitTime >= 0.30 then
                        curveOk = true
                        if not triggerMode then
                            triggerMode = "curve"
                        end
                    end
                end
            end
        end

        if not inGrabRangeOk and not straightOk and not curveOk then
            return false, nil
        end
    end

    if not hasLineOfSight(gPos, myPos) then
        return false, nil
    end
    return true, triggerMode
end

local function dispatchGashingWoundCounter(character, myRoot, targetModel, triggerSignal, turnSpeed, notifyTitleText)
    local now = os.clock()
    local prev = gashingWoundState.TriggeredSignals[triggerSignal]
    if prev and (now - prev) < 1.5 then
        return false
    end

    gashingWoundState.TriggeredSignals[triggerSignal] = now
    gashingWoundState.LastParryTime = now
    gashingWoundState.ParriesFired += 1
    gashingWoundState.LastSourceLabel = notifyTitleText

    local clampedSpeed = math.clamp(tonumber(turnSpeed) or 100, 1, 100)
    local myHum = character:FindFirstChildOfClass("Humanoid")
    gashingWoundState.applyTurnLock(character, myHum)
    gashingWoundState.ParryStartPos = myRoot.Position
    gashingWoundState.ParryStartTime = now
    gashingWoundState.TwoTimeLocked = false
    if targetModel.Name == "TwoTime" and type(gashingWoundState.getSlasherMoveSpeed) == "function" then
        gashingWoundState.TwoTimeMoveSpeed = gashingWoundState.getSlasherMoveSpeed(character, myRoot)
    else
        gashingWoundState.TwoTimeMoveSpeed = nil
    end

    local tRoot = targetModel:FindFirstChild("HumanoidRootPart")
    if tRoot and tRoot:IsA("BasePart") then
        local tPos, tVel = gashingWoundState.sampleTargetKinematics(targetModel)
        if targetModel.Name == "TwoTime" then
            local ttProf = getGWProfile("Two Time")
            local minMoveDist = math.clamp((ttProf and tonumber(ttProf.MinMoveDistance)) or 6, 0, 30)
            local rawStartDist = Vector3.new(tRoot.Position.X - myRoot.Position.X, 0, tRoot.Position.Z - myRoot.Position.Z).Magnitude
            gashingWoundState.TwoTimeAllowMove = rawStartDist > minMoveDist
        else
            gashingWoundState.TwoTimeAllowMove = false
        end
        if targetModel.Name == "Veeronica" then
            gashingWoundState.trackVeeronicaBumpOrPhase(character, myRoot, tRoot, 0.016, tPos, tVel)
        elseif targetModel.Name == "TwoTime" and type(gashingWoundState.trackTwoTimeStab) == "function" then
            gashingWoundState.trackTwoTimeStab(character, myRoot, tRoot, 0.016, tPos, tVel)
        end
        local initialDist = (tRoot.Position - myRoot.Position).Magnitude
        local frame0Turn = if targetModel.Name == "TwoTime" and initialDist <= 14 then 100 else clampedSpeed
        faceKillerHorizontally(myRoot, tRoot, 0.016, frame0Turn, true, tVel, tPos)
    end
    gashingWoundState.FaceTarget = targetModel
    gashingWoundState.FaceTurnSpeed = clampedSpeed
    gashingWoundState.FaceUntil = now + (if targetModel.Name == "TwoTime" then 0.65 else 0.52)

    -- Dispatch synchronously on frame 0
    pcall(originalFireServerConnection, Network, "UseActorAbility", "REMOTE_EVENT", "GashingWound")

    if (now - gashingWoundState.LastNotification) >= 1.5 then
        gashingWoundState.LastNotification = now
        notify("Gashing Wound Parry", notifyTitleText, 1.8)
    end

    return true
end

tryGashingWoundOnTwoTime = function(twoTimeModel, triggerSignal, reasonLabel, isCrouchStabHint)
    if not Settings.GashingWoundParry then
        return false, false
    end
    local prof = getGWProfile("Two Time")
    if prof.Enabled ~= true then
        return false, false
    end
    local character = LocalPlayer.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not myRoot or not myRoot:IsA("BasePart") or not isSlasherGashingWoundReady(character) then
        return false, false
    end

    local isCrouchStab = isCrouchStabHint == true
        or isTwoTimeCrouchStabSignal(twoTimeModel, triggerSignal, nil)

    local tRoot = twoTimeModel:FindFirstChild("HumanoidRootPart")
    if isCrouchStab then
        local now = os.clock()
        local existingPending = gashingWoundState.PendingTwoTimeCrouch[twoTimeModel]
        if existingPending and now <= existingPending.ExpiresAt then
            return false, true
        end
        -- Ignore crouch-stabs that started outside CrouchRange (prevents mid-lunge entry bait)
        if (now - (gashingWoundState.LastRejectedCrouchAt[twoTimeModel] or 0)) < 1.1 then
            return false, false
        end
        if typeof(triggerSignal) == "Instance" then
            if triggerSignal:IsA("AnimationTrack") then
                local anim = triggerSignal.Animation
                local aId = anim and normalizeAssetId(anim.AnimationId) or nil
                local aName = (anim and anim.Name ~= "" and anim.Name) or triggerSignal.Name
                -- LungeLoop only starts 0.50s after LungeStart (mid-lunge, never the start)
                if aId == "115194624791339" or aName == "LungeLoop" or triggerSignal.TimePosition > 0.18 then
                    return false, false
                end
            elseif triggerSignal:IsA("Sound") and triggerSignal.TimePosition > 0.18 then
                return false, false
            end
        end
        if tRoot and tRoot:IsA("BasePart") then
            local standRange = math.clamp(tonumber(prof.StandingRange) or 12, 4, 30)
            local crouchRange = math.clamp(tonumber(prof.CrouchRange) or 28, 10, 35)
            local maxRange = math.max(standRange, crouchRange)
            if (tRoot.Position - myRoot.Position).Magnitude > maxRange then
                gashingWoundState.LastRejectedCrouchAt[twoTimeModel] = now
                return false, false
            end
        end
    end

    if not isTwoTimeBackstabAttempt(twoTimeModel, myRoot, isCrouchStab, prof) then
        return false, false
    end

    local rawFlatDist = if tRoot and tRoot:IsA("BasePart")
        then Vector3.new(tRoot.Position.X - myRoot.Position.X, 0, tRoot.Position.Z - myRoot.Position.Z).Magnitude
        else nil
    local startDistStuds = if rawFlatDist then math.round(rawFlatDist) else nil

    -- For far crouch-stabs (> 15 studs), Two Time takes ~0.30s windup + ~dist/75s flight time,
    -- whereas Gashing Wound's hitbox burst runs at 0.36s..0.50s. Delay proportionally to flight time
    -- (0s at <=15 studs, ~0.09s at 22 studs, ~0.20s at 30 studs, ~0.26s at 35 studs) so Gashing Wound
    -- lands as Two Time arrives instead of expiring early.
    if isCrouchStab and rawFlatDist and rawFlatDist > 15 then
        local farDelay = math.clamp((rawFlatDist - 15) / 75, 0, 0.28)
        if farDelay > 0.015 then
            local now = os.clock()
            gashingWoundState.PendingTwoTimeCrouch[twoTimeModel] = {
                ReadyAt = now + farDelay,
                ExpiresAt = now + farDelay + 0.18,
                Signal = triggerSignal,
                Reason = reasonLabel,
                StartDist = startDistStuds,
            }
            return false, true
        end
    end

    local distTag = if startDistStuds then (", " .. tostring(startDistStuds) .. " studs") else ""
    local finalLabel = if isCrouchStab
        then ("Two Time (crouch " .. reasonLabel .. distTag .. ")")
        else ("Two Time (" .. reasonLabel .. distTag .. ")")
    return dispatchGashingWoundCounter(character, myRoot, twoTimeModel, triggerSignal, prof.TurnSpeed, finalLabel), false
end

local function tryGashingWoundOnGuestCharge(guestModel, triggerSignal, reasonLabel)
    if not Settings.GashingWoundParry then
        return false
    end
    local prof = getGWProfile("Guest")
    if prof.Enabled ~= true then
        return false
    end
    local character = LocalPlayer.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not myRoot or not myRoot:IsA("BasePart") or not isSlasherGashingWoundReady(character) then
        return false
    end
    local inRange, modeTag = isGuestChargeInRange(guestModel, myRoot, prof)
    if not inRange then
        return false
    end

    local tag = modeTag or reasonLabel
    return dispatchGashingWoundCounter(character, myRoot, guestModel, triggerSignal, prof.TurnSpeed, "Guest Charge (" .. tag .. ")")
end

gashingWoundState.GuestPunchAnimIds = {
    ["87259391926321"] = true, -- Guest1337 base Punch & ParryPunch
}
gashingWoundState.GuestPunchSoundIds = {
    ["609342351"] = true,       -- PunchWindup
    ["116900970230089"] = true, -- Parry
    ["13471740561"] = true,     -- CriticalPunch
    ["133398613783505"] = true, -- Punch
}

function gashingWoundState.isGuestPunchSound(sound, sourceSurvivor, soundId)
    if (soundId and gashingWoundState.GuestPunchSoundIds[soundId])
        or sound.Name == "PunchWindup"
        or sound.Name == "Parry"
        or sound.Name == "CriticalPunch"
        or sound.Name == "Punch" then
        return true
    end
    loadSurvivorStunSignatures("Guest1337")
    local info = soundId and survivorStunSoundIds[soundId] or nil
    if info ~= nil and info.Family == "Guest1337" then
        return true
    end
    if sourceSurvivor and sourceSurvivor.Name == "Guest1337" then
        local actor = getActorForCharacter(sourceSurvivor)
        local soundsTbl = actor and actor.Config and actor.Config.Sounds
        if type(soundsTbl) == "table" and soundId then
            for _, key in ipairs({ "PunchWindup", "Parry", "CriticalPunch", "Punch" }) do
                local val = soundsTbl[key]
                if type(val) == "string" and normalizeAssetId(val) == soundId then
                    return true
                end
            end
        end
    end
    return false
end

function gashingWoundState.isGuestPunchTrack(surv, track, allowLateImpact)
    if not surv or surv.Name ~= "Guest1337" or not track or not track.IsPlaying then
        return false
    end
    if not allowLateImpact and track.TimePosition > 0.45 then
        return false
    end
    local anim = track.Animation
    local animId = anim and normalizeAssetId(anim.AnimationId) or nil
    if animId and gashingWoundState.GuestPunchAnimIds[animId] then
        return true
    end
    loadSurvivorStunSignatures("Guest1337")
    local entry = animId and survivorStunAnimIds[animId] or nil
    if entry ~= nil and entry.Family == "Guest1337" then
        return true
    end
    local actor = getActorForCharacter(surv)
    local animsTbl = actor and actor.Config and actor.Config.Animations
    if type(animsTbl) == "table" and animId then
        for _, key in ipairs({ "Punch", "ParryPunch" }) do
            local val = animsTbl[key]
            if type(val) == "string" and normalizeAssetId(val) == animId then
                return true
            end
        end
    end
    local name = (anim and anim.Name ~= "" and anim.Name) or track.Name
    if type(name) == "string" and string.find(string.lower(name), "punch", 1, true) then
        return true
    end
    return false
end

function gashingWoundState.tryOnGuestPunch(guestModel, triggerSignal, reasonLabel)
    if guestModel and guestModel.Parent == SurvivorsFolder and guestModel.Name == "Guest1337" then
        gashingWoundState.LastGuestPunchAt[guestModel] = os.clock()
    end
    if not Settings.GashingWoundParry then
        return false
    end
    local prof = getGWProfile("Guest")
    if prof.Enabled ~= true or prof.ParryPunch == false then
        return false
    end
    local character = LocalPlayer.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not myRoot or not myRoot:IsA("BasePart") or not isSlasherGashingWoundReady(character) then
        return false
    end
    if not guestModel or guestModel.Parent ~= SurvivorsFolder or guestModel.Name ~= "Guest1337" then
        return false
    end
    local gHum = guestModel:FindFirstChildOfClass("Humanoid")
    local gRoot = guestModel:FindFirstChild("HumanoidRootPart")
    if not gHum or gHum.Health <= 0 or not gRoot or not gRoot:IsA("BasePart") then
        return false
    end

    local myPos = myRoot.Position
    local gPos = gRoot.Position
    if math.abs(gPos.Y - myPos.Y) > 8 then
        return false
    end

    local flatToMe = Vector3.new(myPos.X - gPos.X, 0, myPos.Z - gPos.Z)
    local dist = flatToMe.Magnitude
    local maxRange = math.clamp(tonumber(prof.PunchRange) or 16, 6, 30)
    if dist > maxRange then
        return false
    end

    -- Beyond point-blank (>8 studs), require Guest to be generally facing Slasher so punches aimed away don't bait GW.
    if dist > 8.0 then
        local gLook = Vector3.new(gRoot.CFrame.LookVector.X, 0, gRoot.CFrame.LookVector.Z)
        local lookDot = if gLook.Magnitude > 0.05 then gLook.Unit:Dot(flatToMe.Unit) else 1
        if lookDot < 0.35 then
            return false
        end
    end

    if not hasLineOfSight(gPos, myPos) then
        return false
    end

    local fired = dispatchGashingWoundCounter(character, myRoot, guestModel, triggerSignal, prof.TurnSpeed, "Guest Punch (" .. reasonLabel .. ")")
    if fired and prof.PunchAntiKnockback ~= false then
        gashingWoundState.GuestPunchKBUntil = os.clock() + 0.85
        gashingWoundState.GuestPunchKBTarget = guestModel
    end
    return fired
end

gashingWoundState.VeeSk8AnimsLoaded = false
gashingWoundState.VeeSk8AnimIds = {}

function gashingWoundState.loadVeeronicaSk8Anims()
    if gashingWoundState.VeeSk8AnimsLoaded then
        return
    end
    gashingWoundState.VeeSk8AnimsLoaded = true

    local sk8Keys = {
        Sk8Start = true,
        Sk8Skating = true,
        Sk8Speedup = true,
        Sk8Trick1 = true,
        Sk8Trick2 = true,
        Sk8Trick3 = true,
        Sk8TrickLand = true,
        Sk8LandLight = true,
        Sk8LandMid = true,
        Sk8LandHigh = true,
    }
    local function scanCfg(cfgScript)
        if not cfgScript or not cfgScript:IsA("ModuleScript") then
            return
        end
        local ok, cfg = safeRequire(cfgScript)
        if not ok or type(cfg) ~= "table" or type(cfg.Animations) ~= "table" then
            return
        end
        for k, val in pairs(cfg.Animations) do
            if type(k) == "string" and (sk8Keys[k] or string.find(string.lower(k), "sk8", 1, true)) then
                collectStunAssetIds(val, gashingWoundState.VeeSk8AnimIds, true)
            end
        end
    end

    local assets = ReplicatedStorage:FindFirstChild("Assets")
    local survAssets = assets and assets:FindFirstChild("Survivors")
    local veeFolder = survAssets and survAssets:FindFirstChild("Veeronica")
    if veeFolder then
        scanCfg(veeFolder:FindFirstChild("Config"))
    end
    local skins = assets and assets:FindFirstChild("Skins")
    local survSkins = skins and skins:FindFirstChild("Survivors")
    local veeSkins = survSkins and survSkins:FindFirstChild("Veeronica")
    if veeSkins then
        for _, skin in ipairs(veeSkins:GetChildren()) do
            scanCfg(skin:FindFirstChild("Config"))
        end
    end
end

function gashingWoundState.isVeeronicaSk8Track(track)
    if not track or not track.IsPlaying then
        return false
    end
    gashingWoundState.loadVeeronicaSk8Anims()
    local anim = track.Animation
    local animId = anim and normalizeAssetId(anim.AnimationId) or nil
    if animId and gashingWoundState.VeeSk8AnimIds[animId] then
        return true
    end
    local name = (anim and anim.Name ~= "" and anim.Name) or track.Name
    if type(name) == "string" then
        local lower = string.lower(name)
        if string.find(lower, "sk8", 1, true) or string.find(lower, "skate", 1, true) then
            return true
        end
    end
    return false
end

function gashingWoundState.suppressKnockback(myRoot, targetPos, keepPct)
    if not myRoot or not myRoot:IsA("BasePart") then
        return
    end
    local keepScale = math.clamp((tonumber(keepPct) or 55) / 100, 0, 1)
    if keepScale >= 0.99 then
        return
    end
    local maxSlide = if keepScale <= 0.01 then 0 else (1.0 + keepScale * 5.5)
    local maxAwaySpeed = if keepScale <= 0.01 then 0 else (4.0 + keepScale * 36.0)

    local myPos = myRoot.Position
    local awayDir = Vector3.zero
    if typeof(targetPos) == "Vector3" then
        local flatAway = Vector3.new(myPos.X - targetPos.X, 0, myPos.Z - targetPos.Z)
        if flatAway.Magnitude > 0.05 then
            awayDir = flatAway.Unit
        end
    end

    local startPos = gashingWoundState.ParryStartPos
    local slidAway = 0
    if startPos and awayDir.Magnitude > 0.5 then
        slidAway = Vector3.new(myPos.X - startPos.X, 0, myPos.Z - startPos.Z):Dot(awayDir)
    end
    local reachedSlideCap = (keepScale <= 0.01) or (slidAway >= maxSlide)

    for _, child in ipairs(myRoot:GetChildren()) do
        if child:IsA("LinearVelocity") then
            if reachedSlideCap then
                pcall(function()
                    child:Destroy()
                end)
            elseif child:GetAttribute("__FT_SoftKBDamped") ~= true then
                child:SetAttribute("__FT_SoftKBDamped", true)
                pcall(function()
                    if child.VelocityConstraintMode == Enum.VelocityConstraintMode.Line then
                        child.LineVelocity = child.LineVelocity * keepScale
                    elseif child.VelocityConstraintMode == Enum.VelocityConstraintMode.Vector then
                        child.VectorVelocity = child.VectorVelocity * keepScale
                    elseif child.VelocityConstraintMode == Enum.VelocityConstraintMode.Plane then
                        child.PlaneVelocity = child.PlaneVelocity * keepScale
                    end
                end)
            end
        elseif child:IsA("BodyVelocity") then
            if reachedSlideCap then
                pcall(function()
                    child:Destroy()
                end)
            elseif child:GetAttribute("__FT_SoftKBDamped") ~= true then
                child:SetAttribute("__FT_SoftKBDamped", true)
                pcall(function()
                    child.Velocity = child.Velocity * keepScale
                end)
            end
        elseif child:IsA("BodyForce") or child:IsA("VectorForce") then
            if reachedSlideCap then
                pcall(function()
                    child:Destroy()
                end)
            elseif child:GetAttribute("__FT_SoftKBDamped") ~= true then
                child:SetAttribute("__FT_SoftKBDamped", true)
                pcall(function()
                    child.Force = child.Force * keepScale
                end)
            end
        elseif child:IsA("BodyPosition") then
            if reachedSlideCap then
                pcall(function()
                    child:Destroy()
                end)
            end
        end
    end

    local vel = myRoot.AssemblyLinearVelocity
    local flatVel = Vector3.new(vel.X, 0, vel.Z)
    local newFlat = flatVel
    if awayDir.Magnitude > 0.5 then
        local awaySpeed = flatVel:Dot(awayDir)
        if awaySpeed > 0 then
            local targetAway = if reachedSlideCap then 0 else math.min(awaySpeed, maxAwaySpeed)
            if targetAway < awaySpeed then
                newFlat = flatVel - awayDir * (awaySpeed - targetAway)
            end
        end
    elseif flatVel.Magnitude > maxAwaySpeed then
        newFlat = if reachedSlideCap then Vector3.zero else flatVel.Unit * maxAwaySpeed
    end

    local maxY = if keepScale <= 0.01 then 2 else (4 + keepScale * 8)
    local newY = if vel.Y > maxY then maxY else vel.Y
    if (newFlat - flatVel).Magnitude > 0.05 or newY ~= vel.Y then
        myRoot.AssemblyLinearVelocity = Vector3.new(newFlat.X, newY, newFlat.Z)
    end
end

function gashingWoundState.sampleTargetKinematics(targetModel)
    if not targetModel or targetModel.Parent ~= SurvivorsFolder then
        return nil, Vector3.zero
    end
    local qh = targetModel:HasTag("Replicating") and targetModel:FindFirstChild("QueryHitbox")
    local tRoot = targetModel:FindFirstChild("HumanoidRootPart") or targetModel.PrimaryPart
    local posPart = if qh and qh:IsA("BasePart") then qh else tRoot
    if not posPart or not posPart:IsA("BasePart") then
        return nil, Vector3.zero
    end

    local now = os.clock()
    local pos = posPart.Position
    local rec = gashingWoundState.TargetKinematics[targetModel]
    if not rec then
        rec = {
            P0 = pos,
            T0 = now,
            P1 = pos,
            T1 = now,
            Vel = Vector3.zero,
            Pos = pos,
        }
        gashingWoundState.TargetKinematics[targetModel] = rec
    else
        local elapsed = now - rec.T1
        local stepDist = (pos - rec.P1).Magnitude
        if elapsed > 0.35 or stepDist > 20 then
            rec.P0 = pos
            rec.T0 = now
            rec.P1 = pos
            rec.T1 = now
            rec.Vel = Vector3.zero
        elseif elapsed >= 0.045 and stepDist > 0.01 then
            rec.P0 = rec.P1
            rec.T0 = rec.T1
            rec.P1 = pos
            rec.T1 = now
            local win = math.max(rec.T1 - rec.T0, 0.04)
            local rawVel = (rec.P1 - rec.P0) / win
            if rawVel.Magnitude > 85 then
                rawVel = rawVel.Unit * 85
            end
            rec.Vel = rec.Vel:Lerp(rawVel, 0.65)
        elseif elapsed > 0.16 and stepDist <= 0.01 then
            rec.Vel = Vector3.zero
        end
        rec.Pos = pos
    end

    local vel = rec.Vel
    if vel.Magnitude < 2 and tRoot and tRoot:IsA("BasePart") and tRoot.AssemblyLinearVelocity.Magnitude > vel.Magnitude then
        vel = tRoot.AssemblyLinearVelocity
    end
    return pos, vel
end

function gashingWoundState.getSlasherMoveSpeed(character, myRoot)
    if not gashingWoundState.SprintingModuleLoaded then
        gashingWoundState.SprintingModuleLoaded = true
        pcall(function()
            local sys = ReplicatedStorage:FindFirstChild("Systems")
            local ch = sys and sys:FindFirstChild("Character")
            local gm = ch and ch:FindFirstChild("Game")
            local sp = gm and gm:FindFirstChild("Sprinting")
            if sp and sp:IsA("ModuleScript") then
                gashingWoundState.SprintingModule = (require :: any)(sp)
            end
        end)
    end

    local myActor = getActorForCharacter(character)
    local cfg = type(myActor) == "table" and myActor.Config or nil
    local cfgWalk = math.clamp((type(cfg) == "table" and tonumber(cfg.Speed)) or 9, 6, 16)
    local prof = getGWProfile("Two Time")
    local walkSpeed = math.clamp((prof and tonumber(prof.WalkMoveSpeed)) or 9, 0, 20)
    local sprintSpeed = math.clamp((prof and tonumber(prof.RunMoveSpeed)) or 28, 0, 35)

    local sprinting = gashingWoundState.SprintingModule
    local isRunning = type(sprinting) == "table" and sprinting.IsSprinting == true
    if not isRunning and myRoot and myRoot:IsA("BasePart") then
        local flatSpeed = Vector3.new(myRoot.AssemblyLinearVelocity.X, 0, myRoot.AssemblyLinearVelocity.Z).Magnitude
        if flatSpeed > (cfgWalk + 4) then
            isRunning = true
        end
    end

    return if isRunning then sprintSpeed else walkSpeed
end

function gashingWoundState.isTwoTimeLungeStartPlaying(twoTimeModel)
    local hum = twoTimeModel and twoTimeModel:FindFirstChildOfClass("Humanoid")
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if not animator then
        return false
    end
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        if track.IsPlaying then
            local anim = track.Animation
            local animId = anim and normalizeAssetId(anim.AnimationId) or nil
            local name = (anim and anim.Name ~= "" and anim.Name) or track.Name
            if animId == "89448354637442" or name == "LungeStart" then
                return track.TimePosition < 0.48
            end
        end
    end
    return false
end

function gashingWoundState.trackTwoTimeStab(character, myRoot, tRoot, dt, trackedPos, trackedVel)
    if not character or not myRoot or not tRoot or isPlayingGashingWoundGrab(character) then
        return
    end

    local function stopMotion()
        local myHum = character:FindFirstChildOfClass("Humanoid")
        if myHum then
            pcall(function()
                myHum:Move(Vector3.zero, false)
            end)
        end
        local curVel = myRoot.AssemblyLinearVelocity
        myRoot.AssemblyLinearVelocity = Vector3.new(0, curVel.Y, 0)
    end

    local prof = getGWProfile("Two Time")
    local maxTravel = math.clamp((prof and tonumber(prof.MaxMoveDistance)) or 8, 0, 20)
    local maxTrackDist = math.max(22, math.clamp((prof and tonumber(prof.CrouchRange)) or 28, 10, 35) + 6)
    local moveSpeed = gashingWoundState.TwoTimeMoveSpeed or gashingWoundState.getSlasherMoveSpeed(character, myRoot)
    local elapsed = os.clock() - (gashingWoundState.ParryStartTime or 0)

    if gashingWoundState.TwoTimeAllowMove == false then
        stopMotion()
        return
    end

    local myPos = myRoot.Position
    local startPos = gashingWoundState.ParryStartPos or myPos
    local movedDist = Vector3.new(myPos.X - startPos.X, 0, myPos.Z - startPos.Z).Magnitude
    local remainingBudget = maxTravel - movedDist

    local tPos = if typeof(trackedPos) == "Vector3" then trackedPos else tRoot.Position
    local tVel = if typeof(trackedVel) == "Vector3" then trackedVel else tRoot.AssemblyLinearVelocity
    local rawFlatDist = Vector3.new(tPos.X - myPos.X, 0, tPos.Z - myPos.Z).Magnitude
    local tLead = Vector3.new(tVel.X, 0, tVel.Z) * 0.085
    if tLead.Magnitude > 2.8 then
        tLead = tLead.Unit * 2.8
    end
    local aimPos = tPos + tLead
    local flatDelta = Vector3.new(aimPos.X - myPos.X, 0, aimPos.Z - myPos.Z)
    local flatDist = flatDelta.Magnitude

    local stopGap = 3.8

    -- At >= 0.26s (~100ms before GashingWound's ~0.36s server hitbox burst), finalize placement once
    -- up to MaxMoveDistance if Two Time is still out of stationary grab reach, then freeze motion & aim
    -- so all hitbox ticks stack in one exact spot (verified 0.000 stud spread at 0.26s).
    if elapsed >= 0.26 then
        if not gashingWoundState.TwoTimeLocked then
            gashingWoundState.TwoTimeLocked = true
            if maxTravel > 0.05 and moveSpeed > 0.05 and remainingBudget > 0.05
                and rawFlatDist > 4.2
                and flatDist > 4.2 and flatDist <= maxTrackDist and math.abs(tPos.Y - myPos.Y) <= 7.5 then
                local dir = flatDelta.Unit
                local finalStep = math.min(flatDist - stopGap, remainingBudget)
                if finalStep > 0.05 then
                    local nextPos = Vector3.new(myPos.X + dir.X * finalStep, myPos.Y, myPos.Z + dir.Z * finalStep)
                    local stepUp = Vector3.new(0, 1.0, 0)
                    if hasLineOfSight(myPos + stepUp, nextPos + stepUp) then
                        myRoot.CFrame = CFrame.new(nextPos) * myRoot.CFrame.Rotation
                    end
                end
            end
            faceKillerHorizontally(myRoot, tRoot, 0.016, 100, true, tVel, tPos)
        end
        stopMotion()
        return
    end

    if rawFlatDist <= 4.2 or maxTravel <= 0.05 or moveSpeed <= 0.05 or remainingBudget <= 0.05 then
        stopMotion()
        return
    end

    -- Move at customized walk/run speed capped by MaxMoveDistance from ParryStartPos during windup
    if flatDist > 3.6 and flatDist <= maxTrackDist and math.abs(tPos.Y - myPos.Y) <= 7.5 then
        local dir = flatDelta.Unit
        local stepDist = math.min(flatDist - stopGap, remainingBudget, math.clamp(dt or 0.016, 0.004, 0.05) * moveSpeed)
        if stepDist > 0.02 then
            local myHum = character:FindFirstChildOfClass("Humanoid")
            if myHum then
                pcall(function()
                    myHum:Move(dir, false)
                end)
            end
            local nextPos = Vector3.new(myPos.X + dir.X * stepDist, myPos.Y, myPos.Z + dir.Z * stepDist)
            local stepUp = Vector3.new(0, 1.0, 0)
            if hasLineOfSight(myPos + stepUp, nextPos + stepUp) then
                myRoot.CFrame = CFrame.new(nextPos) * myRoot.CFrame.Rotation
            end
            local curVel = myRoot.AssemblyLinearVelocity
            myRoot.AssemblyLinearVelocity = Vector3.new(dir.X * moveSpeed, curVel.Y, dir.Z * moveSpeed)
        else
            stopMotion()
        end
    else
        stopMotion()
    end
end

function gashingWoundState.trackVeeronicaBumpOrPhase(character, myRoot, tRoot, dt, trackedPos, trackedVel)
    if not character or not myRoot or not tRoot or isPlayingGashingWoundGrab(character) then
        return
    end
    local prof = getGWProfile("Veeronica")
    local myPos = myRoot.Position
    local tPos = if typeof(trackedPos) == "Vector3" then trackedPos else tRoot.Position
    if prof.AntiBump ~= false then
        gashingWoundState.suppressKnockback(myRoot, tPos, prof.KnockbackKeep)
    end
    local tVel = if typeof(trackedVel) == "Vector3" then trackedVel else tRoot.AssemblyLinearVelocity
    local tLead = Vector3.new(tVel.X, 0, tVel.Z) * 0.055
    if tLead.Magnitude > 2.2 then
        tLead = tLead.Unit * 2.2
    end
    local aimPos = tPos + tLead
    local flatDelta = Vector3.new(aimPos.X - myPos.X, 0, aimPos.Z - myPos.Z)
    local flatDist = flatDelta.Magnitude
    if prof.AntiBump == false then
        local myHum = character:FindFirstChildOfClass("Humanoid")
        if myHum and flatDist > 2.0 and flatDist <= 24 then
            pcall(function()
                myHum:Move(flatDelta.Unit, false)
            end)
        end
    end

    if prof.TeleportToTarget ~= true then
        return
    end

    if flatDist > 3.5 and flatDist <= 20 and math.abs(tPos.Y - myPos.Y) <= 5.5 then
        local dir = flatDelta.Unit
        local step = math.min(flatDist - 3.0, math.max(1.8, (dt or 0.016) * 120))
        local nextPos = Vector3.new(myPos.X + dir.X * step, myPos.Y, myPos.Z + dir.Z * step)
        if hasLineOfSight(myPos, nextPos) then
            myRoot.CFrame = CFrame.new(nextPos) * myRoot.CFrame.Rotation
        end
    end
end

function gashingWoundState.isVeeronicaSkating(veeModel, animator)
    if not veeModel or veeModel.Parent ~= SurvivorsFolder or veeModel.Name ~= "Veeronica" then
        return false
    end
    local vRoot = veeModel:FindFirstChild("HumanoidRootPart") or veeModel.PrimaryPart
    if vRoot and vRoot:FindFirstChild("S8VFX") then
        gashingWoundState.LastVeeSk8At[veeModel] = os.clock()
        return true
    end
    local skateboard = veeModel:FindFirstChild("Skateboard")
    if skateboard and skateboard:IsA("BasePart") and skateboard.Transparency < 0.5 then
        gashingWoundState.LastVeeSk8At[veeModel] = os.clock()
        return true
    end
    if not animator then
        local hum = veeModel:FindFirstChildOfClass("Humanoid")
        animator = hum and hum:FindFirstChildOfClass("Animator")
    end
    if animator then
        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
            if gashingWoundState.isVeeronicaSk8Track(track) then
                gashingWoundState.LastVeeSk8At[veeModel] = os.clock()
                return true
            end
        end
    end
    return false
end

function gashingWoundState.isVeeronicaBumpOrPhaseThreat(veeModel, myRoot, prof)
    if not veeModel or veeModel.Parent ~= SurvivorsFolder or veeModel.Name ~= "Veeronica" then
        return false
    end
    local vRoot = veeModel:FindFirstChild("HumanoidRootPart")
    local vHum = veeModel:FindFirstChildOfClass("Humanoid")
    if not vRoot or not vRoot:IsA("BasePart") or not vHum or vHum.Health <= 0 then
        return false
    end

    local trackedPos, trackedVel = gashingWoundState.sampleTargetKinematics(veeModel)
    local minRange = math.clamp(tonumber(prof.MinBumpRange) or 5, 0, 20)
    local baseRange = math.clamp(tonumber(prof.BumpRange) or 10, 6, 35)
    local myPos = myRoot.Position
    local vPos = trackedPos or vRoot.Position
    local dist = (vPos - myPos).Magnitude
    if dist < minRange or dist > baseRange or math.abs(vPos.Y - myPos.Y) > 9 then
        return false
    end

    -- Require Veeronica to be facing Slasher and moving toward Slasher so chasing her from behind never triggers a whiff
    local flatToMe = Vector3.new(myPos.X - vPos.X, 0, myPos.Z - vPos.Z)
    if flatToMe.Magnitude <= 0.05 then
        return false
    end
    local flatDir = flatToMe.Unit
    local lookFlat = Vector3.new(vRoot.CFrame.LookVector.X, 0, vRoot.CFrame.LookVector.Z)
    local lookDot = if lookFlat.Magnitude > 0.01 then lookFlat.Unit:Dot(flatDir) else -1
    if lookDot < 0.50 then
        return false
    end

    local flatTargetVel = Vector3.new(trackedVel.X, 0, trackedVel.Z)
    local targetClosingSpeed = flatTargetVel:Dot(flatDir)
    if targetClosingSpeed < 6 then
        return false
    end

    return hasLineOfSight(vPos, myPos)
end

function gashingWoundState.tryOnVeeronica(veeModel, reasonLabel, animator)
    if not Settings.GashingWoundParry then
        return false
    end
    local prof = getGWProfile("Veeronica")
    if prof.Enabled ~= true then
        return false
    end
    local character = LocalPlayer.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not myRoot or not myRoot:IsA("BasePart") or not isSlasherGashingWoundReady(character) then
        return false
    end
    local skating = gashingWoundState.isVeeronicaSkating(veeModel, animator)
    if not skating then
        local lastSk8 = gashingWoundState.LastVeeSk8At[veeModel]
        local vRoot = veeModel and veeModel:FindFirstChild("HumanoidRootPart")
        local bumpContactGrace = lastSk8 ~= nil
            and (os.clock() - lastSk8) <= 0.15
            and vRoot ~= nil
            and (vRoot.Position - myRoot.Position).Magnitude <= 8.5
        if not bumpContactGrace then
            return false
        end
    end
    if not gashingWoundState.isVeeronicaBumpOrPhaseThreat(veeModel, myRoot, prof) then
        return false
    end

    return dispatchGashingWoundCounter(character, myRoot, veeModel, veeModel, prof.TurnSpeed, "Veeronica (" .. reasonLabel .. ")")
end

local function isGuestChargeSound(sound, sourceSurvivor, soundId)
    if (soundId and GUEST_CHARGE_SOUND_IDS[soundId]) or sound.Name == "ChargingStart" then
        return true
    end
    if sourceSurvivor and sourceSurvivor.Name == "Guest1337" then
        local actor = getActorForCharacter(sourceSurvivor)
        local cs = actor and actor.Config and actor.Config.Sounds and actor.Config.Sounds.ChargingStart
        if type(cs) == "string" and soundId and normalizeAssetId(cs) == soundId then
            return true
        end
    end
    return false
end

local function isGuestChargeTrack(surv, track)
    if not surv or surv.Name ~= "Guest1337" or not track or not track.IsPlaying then
        return false
    end
    local anim = track.Animation
    local animId = anim and normalizeAssetId(anim.AnimationId) or nil
    if animId and GUEST_CHARGE_ANIM_IDS[animId] then
        return true
    end
    local actor = getActorForCharacter(surv)
    local chargeAnim = actor and actor.Config and actor.Config.Animations and actor.Config.Animations.Charge
    if type(chargeAnim) == "string" and animId and normalizeAssetId(chargeAnim) == animId then
        return true
    end
    local name = (anim and anim.Name ~= "" and anim.Name) or track.Name
    if type(name) == "string" and string.find(string.lower(name), "charge", 1, true) then
        return true
    end
    return false
end

function noliParry.getKillerKBKeepScale(kbVec)
    local character = LocalPlayer.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not isSlasherCharacter(character) or not myRoot or not myRoot:IsA("BasePart") or isPlayingGashingWoundGrab(character) then
        return nil
    end
    local prof = getGWProfile("Guest")
    if not prof or prof.PunchAntiKnockback == false then
        return nil
    end

    local now = os.clock()
    local matchedGuest = nil
    if gashingWoundState.FaceTarget
        and gashingWoundState.FaceTarget.Parent == SurvivorsFolder
        and gashingWoundState.FaceTarget.Name == "Guest1337"
        and now <= (gashingWoundState.FaceUntil + 0.5)
        and type(gashingWoundState.LastSourceLabel) == "string"
        and string.find(gashingWoundState.LastSourceLabel, "Punch", 1, true) then
        matchedGuest = gashingWoundState.FaceTarget
    end

    if not matchedGuest then
        local myPos = myRoot.Position
        local flatKB = if typeof(kbVec) == "Vector3" then Vector3.new(kbVec.X, 0, kbVec.Z) else Vector3.zero
        local flatKBMag = flatKB.Magnitude
        local bestDist = math.huge
        for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
            if surv.Name == "Guest1337" then
                local gHum = surv:FindFirstChildOfClass("Humanoid")
                local gRoot = surv:FindFirstChild("HumanoidRootPart")
                if gHum and gHum.Health > 0 and gRoot and gRoot:IsA("BasePart") then
                    local gPos = gRoot.Position
                    local dist = (myPos - gPos).Magnitude
                    if dist <= 22 and math.abs(gPos.Y - myPos.Y) <= 9 then
                        local recentPunch = (now - (gashingWoundState.LastGuestPunchAt[surv] or 0)) <= 1.5
                        local playingPunch = false
                        local playingCharge = false
                        local animator = gHum:FindFirstChildOfClass("Animator")
                        if animator then
                            for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                                if not playingPunch and gashingWoundState.isGuestPunchTrack(surv, tr, true) then
                                    playingPunch = true
                                end
                                if not playingCharge and isGuestChargeTrack(surv, tr) then
                                    playingCharge = true
                                end
                            end
                        end
                        local cornerFallback = false
                        if not recentPunch and not playingPunch and not playingCharge and dist <= 14 then
                            if flatKBMag > 1 then
                                local flatAway = Vector3.new(myPos.X - gPos.X, 0, myPos.Z - gPos.Z)
                                if flatAway.Magnitude > 0.05 and flatKB.Unit:Dot(flatAway.Unit) >= 0.35 then
                                    cornerFallback = true
                                end
                            elseif dist <= 10 then
                                cornerFallback = true
                            end
                        end
                        if (recentPunch or playingPunch or cornerFallback) and dist < bestDist then
                            bestDist = dist
                            matchedGuest = surv
                        end
                    end
                end
            end
        end
    end

    if not matchedGuest then
        return nil
    end

    gashingWoundState.GuestPunchKBUntil = now + 0.55
    gashingWoundState.GuestPunchKBTarget = matchedGuest
    if gashingWoundState.FaceTarget ~= matchedGuest or gashingWoundState.ParryStartPos == nil then
        gashingWoundState.ParryStartPos = myRoot.Position
    end
    return math.clamp((tonumber(prof.PunchKnockbackKeep) or 27) / 100, 0, 1)
end

tryGashingWoundFromSound = function(sound, sourceSurvivor, soundId)
    local character = LocalPlayer.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")

    -- Always track Guest 1337 ChargingHit / ChargeCooldownActivated for the 20s global charge resistance cooldown
    gashingWoundState.checkSoundForGlobalGuestChargeHit(sound, sourceSurvivor, soundId)

    -- Always record Guest 1337 Punch / ParryPunch sounds for Slasher knockback reduction (even behind corners or with GW Parry OFF)
    if isSlasherCharacter(character) and myRoot and myRoot:IsA("BasePart")
        and gashingWoundState.isGuestPunchSound(sound, sourceSurvivor, soundId) then
        if sourceSurvivor and sourceSurvivor.Name == "Guest1337" then
            gashingWoundState.LastGuestPunchAt[sourceSurvivor] = os.clock()
        else
            local soundPos = if sound.Parent and sound.Parent:IsA("BasePart") then sound.Parent.Position else nil
            local bestGuest = nil
            local bestDist = math.huge
            for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
                if surv.Name == "Guest1337" then
                    local sRoot = surv:FindFirstChild("HumanoidRootPart")
                    if sRoot and sRoot:IsA("BasePart") then
                        local dSound = if soundPos then (sRoot.Position - soundPos).Magnitude else 0
                        local dMe = (sRoot.Position - myRoot.Position).Magnitude
                        if (not soundPos or dSound <= 14) and dMe < bestDist then
                            bestDist = dMe
                            bestGuest = surv
                        end
                    end
                end
            end
            if bestGuest then
                gashingWoundState.LastGuestPunchAt[bestGuest] = os.clock()
            end
        end
    end

    if not Settings.GashingWoundParry then
        return false
    end
    if not character or not myRoot or not myRoot:IsA("BasePart") or not isSlasherGashingWoundReady(character) then
        return false
    end

    -- 1. Guest 1337 Charge sound (record Charge start timestamp even behind walls for timer + corner pop-out)
    if isGuestChargeSound(sound, sourceSurvivor, soundId) then
        if sourceSurvivor and sourceSurvivor.Name == "Guest1337" then
            gashingWoundState.updateGuestChargeState(sourceSurvivor, true, myRoot, sound.TimePosition)
            return tryGashingWoundOnGuestCharge(sourceSurvivor, sound, "sound")
        end
        local soundPos = if sound.Parent and sound.Parent:IsA("BasePart") then sound.Parent.Position else nil
        local bestGuest = nil
        local bestDist = math.huge
        for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
            if surv.Name == "Guest1337" then
                local sRoot = surv:FindFirstChild("HumanoidRootPart")
                if sRoot and sRoot:IsA("BasePart") then
                    local dSound = if soundPos then (sRoot.Position - soundPos).Magnitude else 0
                    local dMe = (sRoot.Position - myRoot.Position).Magnitude
                    if (not soundPos or dSound <= 14) and dMe < bestDist then
                        bestDist = dMe
                        bestGuest = surv
                    end
                end
            end
        end
        if bestGuest then
            gashingWoundState.updateGuestChargeState(bestGuest, true, myRoot, sound.TimePosition)
            return tryGashingWoundOnGuestCharge(bestGuest, sound, "sound")
        end
        return false
    end

    -- 1b. Guest 1337 Punch / ParryPunch sound
    if gashingWoundState.isGuestPunchSound(sound, sourceSurvivor, soundId) then
        if sourceSurvivor and sourceSurvivor.Name == "Guest1337" then
            return gashingWoundState.tryOnGuestPunch(sourceSurvivor, sound, "sound")
        end
        local soundPos = if sound.Parent and sound.Parent:IsA("BasePart") then sound.Parent.Position else nil
        local bestGuest = nil
        local bestDist = math.huge
        for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
            if surv.Name == "Guest1337" then
                local sRoot = surv:FindFirstChild("HumanoidRootPart")
                if sRoot and sRoot:IsA("BasePart") then
                    local dSound = if soundPos then (sRoot.Position - soundPos).Magnitude else 0
                    local dMe = (sRoot.Position - myRoot.Position).Magnitude
                    if (not soundPos or dSound <= 14) and dMe < bestDist then
                        bestDist = dMe
                        bestGuest = surv
                    end
                end
            end
        end
        if bestGuest then
            return gashingWoundState.tryOnGuestPunch(bestGuest, sound, "sound")
        end
        return false
    end

    -- 2. Two Time stab / crouch-stab sound
    loadSurvivorStunSignatures("TwoTime")
    local info = soundId and survivorStunSoundIds[soundId] or nil
    local rule = SURVIVOR_STUN_RULES.TwoTime
    local isTwoTimeSound = (info ~= nil and info.Family == "TwoTime")
        or (rule ~= nil and rule.Sounds[sound.Name] == true)
    if not isTwoTimeSound then
        return false
    end

    if sourceSurvivor and sourceSurvivor.Name == "TwoTime" then
        local isCrouch = isTwoTimeCrouchStabSignal(sourceSurvivor, sound, soundId)
        return tryGashingWoundOnTwoTime(sourceSurvivor, sound, "sound", isCrouch)
    end

    local soundPos = if sound.Parent and sound.Parent:IsA("BasePart") then sound.Parent.Position else nil
    local bestTwoTime = nil
    local bestDist = math.huge
    for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
        if surv.Name == "TwoTime" then
            local sRoot = surv:FindFirstChild("HumanoidRootPart")
            if sRoot and sRoot:IsA("BasePart") then
                local dSound = if soundPos then (sRoot.Position - soundPos).Magnitude else 0
                local dMe = (sRoot.Position - myRoot.Position).Magnitude
                if (not soundPos or dSound <= 14) and dMe < bestDist then
                    bestDist = dMe
                    bestTwoTime = surv
                end
            end
        end
    end

    if bestTwoTime then
        local isCrouch = isTwoTimeCrouchStabSignal(bestTwoTime, sound, soundId)
        return tryGashingWoundOnTwoTime(bestTwoTime, sound, "sound", isCrouch)
    end
    return false
end

local function checkTargetTrackForGashingWound(surv, track)
    if not track or not track.IsPlaying then
        return false
    end
    if surv.Name == "Guest1337" and gashingWoundState.isGuestPunchTrack(surv, track, true) then
        gashingWoundState.LastGuestPunchAt[surv] = os.clock()
    end
    if not Settings.GashingWoundParry then
        return false
    end
    if surv.Name == "Guest1337" then
        if isGuestChargeTrack(surv, track) then
            return tryGashingWoundOnGuestCharge(surv, track, "anim")
        end
        if gashingWoundState.isGuestPunchTrack(surv, track) then
            return gashingWoundState.tryOnGuestPunch(surv, track, "anim")
        end
        return false
    end
    if surv.Name == "Veeronica" then
        if gashingWoundState.isVeeronicaSk8Track(track) then
            return gashingWoundState.tryOnVeeronica(surv, "sk8")
        end
        return false
    end
    if surv.Name == "TwoTime" then
        local rule = SURVIVOR_STUN_RULES.TwoTime
        loadSurvivorStunSignatures("TwoTime")
        local anim = track.Animation
        local animId = anim and normalizeAssetId(anim.AnimationId) or nil
        local entry = animId and survivorStunAnimIds[animId] or nil
        local trackName = (anim and anim.Name ~= "" and anim.Name) or track.Name
        local isTwoTimeAnim = (entry ~= nil and entry.Family == "TwoTime")
            or (rule ~= nil and type(trackName) == "string" and rule.Anims[trackName] == true)
        if not isTwoTimeAnim then
            return false
        end
        local isCrouch = isTwoTimeCrouchStabSignal(surv, track, animId)
        if isCrouch and (animId == "115194624791339" or trackName == "LungeLoop") then
            return false
        end
        local maxAnimTime = if isCrouch then 0.18 else 0.45
        if track.TimePosition > maxAnimTime then
            return false
        end
        return tryGashingWoundOnTwoTime(surv, track, "anim", isCrouch)
    end
    return false
end

local function wireGashingWoundTargetAnimator(surv, animator)
    if not surv or (surv.Name ~= "TwoTime" and surv.Name ~= "Guest1337" and surv.Name ~= "Veeronica") or not animator or not animator:IsA("Animator") then
        return
    end
    if animator:GetAttribute("__FT_GWAnimGen") == executionGeneration then
        return
    end
    animator:SetAttribute("__FT_GWAnimGen", executionGeneration)

    -- Zero-delay frame-0 reaction the exact instant LungeStart / Stab / Charge / Sk8 replicates
    ToolkitState.connect(animator.AnimationPlayed, function(track)
        if genv.__ForsakenToolkitGeneration ~= executionGeneration then
            return
        end
        checkTargetTrackForGashingWound(surv, track)
    end)
end

local function hookGashingWoundTargetCharacter(surv)
    if not surv or (surv.Name ~= "TwoTime" and surv.Name ~= "Guest1337" and surv.Name ~= "Veeronica") then
        return
    end
    if surv.Name == "Veeronica" then
        gashingWoundState.loadVeeronicaSk8Anims()
    else
        loadSurvivorStunSignatures(surv.Name)
    end
    local hum = surv:FindFirstChildOfClass("Humanoid")
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if animator then
        wireGashingWoundTargetAnimator(surv, animator)
    end
end

for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
    hookGashingWoundTargetCharacter(surv)
end
ToolkitState.connect(SurvivorsFolder.ChildAdded, hookGashingWoundTargetCharacter)
ToolkitState.connect(SurvivorsFolder.DescendantAdded, function(desc)
    if desc:IsA("Animator") then
        local surv = findParentSurvivorModel(desc)
        if surv and (surv.Name == "TwoTime" or surv.Name == "Guest1337" or surv.Name == "Veeronica") then
            wireGashingWoundTargetAnimator(surv, desc)
        end
    end
end)
ToolkitState.connect(KillersFolder.DescendantAdded, function(desc)
    if desc:IsA("Sound") then
        local function checkHit()
            if genv.__ForsakenToolkitGeneration == executionGeneration and desc.IsPlaying then
                gashingWoundState.checkSoundForGlobalGuestChargeHit(desc, nil, normalizeAssetId(desc.SoundId))
            end
        end
        ToolkitState.connect(desc.Played, checkHit)
        ToolkitState.connect(desc:GetPropertyChangedSignal("IsPlaying"), checkHit)
        if desc.IsPlaying then
            checkHit()
        end
    end
end)

-- Lightweight active-track & skating scan (NO GetDescendants in RenderStepped!)
local function scanTargetsForGashingWound()
    if not Settings.GashingWoundParry then
        return
    end
    local character = LocalPlayer.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not myRoot or not myRoot:IsA("BasePart") or not isSlasherGashingWoundReady(character) then
        return
    end

    -- Fire scheduled far Two Time crouch-stab parries right on time (or immediately if Two Time closes <= 14 studs)
    local now = os.clock()
    for ttModel, pending in pairs(gashingWoundState.PendingTwoTimeCrouch) do
        if not ttModel or ttModel.Parent ~= SurvivorsFolder or now > pending.ExpiresAt then
            gashingWoundState.PendingTwoTimeCrouch[ttModel] = nil
        else
            local tRoot = ttModel:FindFirstChild("HumanoidRootPart")
            if not tRoot or not tRoot:IsA("BasePart") then
                gashingWoundState.PendingTwoTimeCrouch[ttModel] = nil
            else
                local curDist = Vector3.new(tRoot.Position.X - myRoot.Position.X, 0, tRoot.Position.Z - myRoot.Position.Z).Magnitude
                if now >= pending.ReadyAt or curDist <= 14 then
                    gashingWoundState.PendingTwoTimeCrouch[ttModel] = nil
                    local prof = getGWProfile("Two Time")
                    if prof.Enabled == true and isTwoTimeBackstabAttempt(ttModel, myRoot, true, prof) then
                        local distTag = if pending.StartDist then (", " .. tostring(pending.StartDist) .. " studs") else ""
                        local finalLabel = "Two Time (crouch " .. tostring(pending.Reason or "stab") .. distTag .. ")"
                        if dispatchGashingWoundCounter(character, myRoot, ttModel, pending.Signal, prof.TurnSpeed, finalLabel) then
                            return
                        end
                    end
                end
            end
        end
    end

    for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
        if surv.Name == "Veeronica" then
            local hum = surv:FindFirstChildOfClass("Humanoid")
            local animator = hum and hum:FindFirstChildOfClass("Animator")
            if animator then
                wireGashingWoundTargetAnimator(surv, animator)
            end
            if gashingWoundState.tryOnVeeronica(surv, "bump/phase", animator) then
                return
            end
        elseif surv.Name == "TwoTime" or surv.Name == "Guest1337" then
            local hum = surv:FindFirstChildOfClass("Humanoid")
            local animator = hum and hum:FindFirstChildOfClass("Animator")
            if animator then
                wireGashingWoundTargetAnimator(surv, animator)
                for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                    if checkTargetTrackForGashingWound(surv, track) then
                        return
                    end
                end
            end
        end
    end
end

ToolkitState.connect(RunService.RenderStepped, function(dt)
    if genv.__ForsakenToolkitGeneration ~= executionGeneration then
        return
    end

    scanTargetsForGashingWound()

    local now = os.clock()
    local character = LocalPlayer.Character

    if now <= (gashingWoundState.GuestPunchKBUntil or 0) then
        local gProf = getGWProfile("Guest")
        if gProf and gProf.PunchAntiKnockback ~= false and isSlasherCharacter(character) and not isPlayingGashingWoundGrab(character) then
            local myRootKB = character:FindFirstChild("HumanoidRootPart")
            if myRootKB and myRootKB:IsA("BasePart") then
                local gTarget = gashingWoundState.GuestPunchKBTarget
                local gPos = if gTarget and gTarget.Parent == SurvivorsFolder then gashingWoundState.sampleTargetKinematics(gTarget) else nil
                gashingWoundState.suppressKnockback(myRootKB, gPos, gProf.PunchKnockbackKeep)
            end
        end
    end

    if gashingWoundState.FaceTarget == nil then
        return
    end

    local target = gashingWoundState.FaceTarget
    if now > gashingWoundState.FaceUntil
        or not isSlasherCharacter(character)
        or not target
        or target.Parent ~= SurvivorsFolder
        or isPlayingGashingWoundGrab(character) then
        gashingWoundState.FaceTarget = nil
        restoreGashingWoundAutoRotate()
        return
    end

    local myHum = character:FindFirstChildOfClass("Humanoid")
    local myRoot = character:FindFirstChild("HumanoidRootPart")
    local tHum = target:FindFirstChildOfClass("Humanoid")
    local tRoot = target:FindFirstChild("HumanoidRootPart")
    if not myHum or myHum.Health <= 0 or not myRoot or not tHum or tHum.Health <= 0 or not tRoot then
        gashingWoundState.FaceTarget = nil
        restoreGashingWoundAutoRotate()
        return
    end

    gashingWoundState.applyTurnLock(character, myHum)
    local tPos, tVel = gashingWoundState.sampleTargetKinematics(target)
    if target.Name == "Veeronica" then
        gashingWoundState.trackVeeronicaBumpOrPhase(character, myRoot, tRoot, dt, tPos, tVel)
    elseif target.Name == "TwoTime" then
        gashingWoundState.trackTwoTimeStab(character, myRoot, tRoot, dt, tPos, tVel)
        if (os.clock() - (gashingWoundState.ParryStartTime or 0)) < 0.26 then
            faceKillerHorizontally(myRoot, tRoot, dt, gashingWoundState.FaceTurnSpeed, true, tVel, tPos)
        end
        return
    elseif target.Name == "Guest1337"
        and type(gashingWoundState.LastSourceLabel) == "string"
        and string.find(gashingWoundState.LastSourceLabel, "Punch", 1, true) then
        local gProf = getGWProfile("Guest")
        if gProf and gProf.PunchAntiKnockback ~= false then
            gashingWoundState.suppressKnockback(myRoot, tPos, gProf.PunchKnockbackKeep)
        end
    end
    faceKillerHorizontally(myRoot, tRoot, dt, gashingWoundState.FaceTurnSpeed, true, tVel, tPos)
end)

ToolkitState.connect(RunService.Heartbeat, function()
    if genv.__ForsakenToolkitGeneration ~= executionGeneration then
        return
    end
    local now = os.clock()
    local myCharHB = LocalPlayer.Character
    if isSlasherCharacter(myCharHB) then
        if gashingWoundState.LastSlasherChar ~= myCharHB then
            gashingWoundState.LastSlasherChar = myCharHB
            gashingWoundState.LastSlasherTimesHit = tonumber(myCharHB:GetAttribute("TimesHit")) or 0
            gashingWoundState.GlobalGuestChargeCooldownUntil = 0
        else
            local curTimesHit = tonumber(myCharHB:GetAttribute("TimesHit")) or 0
            local prevTimesHit = gashingWoundState.LastSlasherTimesHit or curTimesHit
            if curTimesHit > prevTimesHit then
                gashingWoundState.LastSlasherTimesHit = curTimesHit
                if not isPlayingGashingWoundGrab(myCharHB) then
                    local attackerName = myCharHB:GetAttribute("RecentAttacker")
                    local myRootCheck = myCharHB:FindFirstChild("HumanoidRootPart")
                    for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
                        if surv.Name == "Guest1337" then
                            local rec = gashingWoundState.GuestChargeState[surv]
                            local chargingRecently = rec ~= nil and (now - (rec.LastSeenAt or 0)) <= 0.35
                            local punchedRecently = (now - (gashingWoundState.LastGuestPunchAt[surv] or 0)) <= 0.35
                            if chargingRecently and not punchedRecently then
                                local nameMatches = type(attackerName) == "string" and surv:GetAttribute("Username") == attackerName
                                local gRoot = surv:FindFirstChild("HumanoidRootPart")
                                local closeEnough = myRootCheck and gRoot and (gRoot.Position - myRootCheck.Position).Magnitude <= 14
                                if nameMatches or closeEnough then
                                    gashingWoundState.markGlobalGuestChargeCooldown(surv)
                                    break
                                end
                            end
                        end
                    end
                end
            elseif curTimesHit < prevTimesHit then
                gashingWoundState.LastSlasherTimesHit = curTimesHit
            end
        end
    else
        gashingWoundState.LastSlasherChar = nil
        gashingWoundState.LastSlasherTimesHit = nil
    end

    for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
        if surv.Name == "Veeronica" or surv.Name == "TwoTime" or surv.Name == "Guest1337" then
            gashingWoundState.sampleTargetKinematics(surv)
            if surv.Name == "Guest1337" and isSlasherCharacter(LocalPlayer.Character) then
                local myRootHB = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                local gHum = surv:FindFirstChildOfClass("Humanoid")
                local gAnim = gHum and gHum:FindFirstChildOfClass("Animator")
                local isChargingNow = false
                if gAnim then
                    wireGashingWoundTargetAnimator(surv, gAnim)
                    for _, tr in ipairs(gAnim:GetPlayingAnimationTracks()) do
                        if gashingWoundState.isGuestPunchTrack(surv, tr, true) then
                            gashingWoundState.LastGuestPunchAt[surv] = now
                        end
                        if isGuestChargeTrack(surv, tr) then
                            isChargingNow = true
                        end
                    end
                end
                gashingWoundState.updateGuestChargeState(surv, isChargingNow, myRootHB, nil)
            end
        end
    end
    if (now - gashingWoundState.LastPrune) >= 2.0 then
        gashingWoundState.LastPrune = now
        for sig, ts in pairs(gashingWoundState.TriggeredSignals) do
            if (now - ts) > 2.0 then
                gashingWoundState.TriggeredSignals[sig] = nil
            end
        end
        for model, ts in pairs(gashingWoundState.LastVeeSk8At) do
            if not model or model.Parent ~= SurvivorsFolder or (now - ts) > 2.0 then
                gashingWoundState.LastVeeSk8At[model] = nil
            end
        end
        for model, ts in pairs(gashingWoundState.LastGuestPunchAt) do
            if not model or model.Parent ~= SurvivorsFolder or (now - ts) > 2.0 then
                gashingWoundState.LastGuestPunchAt[model] = nil
            end
        end
        for model, ts in pairs(gashingWoundState.LastRejectedCrouchAt) do
            if not model or model.Parent ~= SurvivorsFolder or (now - ts) > 2.0 then
                gashingWoundState.LastRejectedCrouchAt[model] = nil
            end
        end
        for model, pending in pairs(gashingWoundState.PendingTwoTimeCrouch) do
            if not model or model.Parent ~= SurvivorsFolder or now > pending.ExpiresAt then
                gashingWoundState.PendingTwoTimeCrouch[model] = nil
            end
        end
        for model, rec in pairs(gashingWoundState.GuestChargeState) do
            if not model or model.Parent ~= SurvivorsFolder or (now - (rec.LastSeenAt or 0)) > 2.0 then
                gashingWoundState.GuestChargeState[model] = nil
            end
        end
        for model, _ in pairs(gashingWoundState.TargetKinematics) do
            if not model or model.Parent ~= SurvivorsFolder then
                gashingWoundState.TargetKinematics[model] = nil
            end
        end
    end
    if gashingWoundState.FaceTarget and gashingWoundState.FaceTarget.Name == "Veeronica" and now <= gashingWoundState.FaceUntil then
        local prof = getGWProfile("Veeronica")
        if prof.AntiBump ~= false then
            local character = LocalPlayer.Character
            local myRoot = character and character:FindFirstChild("HumanoidRootPart")
            local tPos = gashingWoundState.sampleTargetKinematics(gashingWoundState.FaceTarget)
            if isSlasherCharacter(character) and myRoot and not isPlayingGashingWoundGrab(character) then
                gashingWoundState.suppressKnockback(myRoot, tPos, prof.KnockbackKeep)
            end
        end
    end
    if now <= (gashingWoundState.GuestPunchKBUntil or 0) then
        local gProf = getGWProfile("Guest")
        if gProf and gProf.PunchAntiKnockback ~= false then
            local character = LocalPlayer.Character
            local myRoot = character and character:FindFirstChild("HumanoidRootPart")
            if isSlasherCharacter(character) and myRoot and not isPlayingGashingWoundGrab(character) then
                local gTarget = gashingWoundState.GuestPunchKBTarget
                local gPos = if gTarget and gTarget.Parent == SurvivorsFolder then gashingWoundState.sampleTargetKinematics(gTarget) else nil
                gashingWoundState.suppressKnockback(myRoot, gPos, gProf.PunchKnockbackKeep)
            end
        end
    end
    scanTargetsForGashingWound()
end)

;(function()
    local UserInputService = game:GetService("UserInputService")

    local function getHudParentContainer()
        local okHui, hui = pcall(function()
            if type(gethui) == "function" then
                return gethui()
            end
            return nil
        end)
        if okHui and hui then
            return hui
        end
        local okCore, coreGui = pcall(function()
            return game:GetService("CoreGui")
        end)
        if okCore and coreGui then
            return coreGui
        end
        return LocalPlayer:FindFirstChildOfClass("PlayerGui")
    end

    local function cleanupStaleHudByName(guiName)
        local okHui, hui = pcall(function()
            if type(gethui) == "function" then
                return gethui()
            end
            return nil
        end)
        local okCore, coreGui = pcall(function()
            return game:GetService("CoreGui")
        end)
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        for _, container in ipairs({ hui, if okCore then coreGui else nil, playerGui }) do
            if container then
                for _, child in ipairs(container:GetChildren()) do
                    if child.Name == guiName then
                        pcall(function()
                            child:Destroy()
                        end)
                    end
                end
            end
        end
    end

    local function createToggleHud(cfg)
        local hud = {}

        function hud.Destroy()
            if hud.Gui then
                pcall(function()
                    hud.Gui:Destroy()
                end)
            end
            hud.Gui = nil
            hud.Button = nil
            hud.Dot = nil
            hud.Stroke = nil
            hud.Label = nil
            hud.KeyBadge = nil
            cleanupStaleHudByName(cfg.GuiName)
        end

        function hud.Update()
            local button = hud.Button
            if not button or not button.Parent then
                return
            end
            button.Visible = cfg.IsVisible() and not Library.Unloaded

            local unavailText = if cfg.GetUnavailableText then cfg.GetUnavailableText() else nil
            local enabled = cfg.IsEnabled()
            local accentColor
            if unavailText then
                accentColor = Color3.fromRGB(230, 168, 60)
            else
                accentColor = if enabled then Color3.fromRGB(66, 214, 128) else Color3.fromRGB(224, 82, 82)
            end
            button.Size = UDim2.fromOffset(if unavailText then 224 else 188, 36)
            if hud.Dot then
                hud.Dot.BackgroundColor3 = accentColor
            end
            if hud.Stroke then
                hud.Stroke.Color = accentColor
            end
            if hud.Label then
                if unavailText then
                    hud.Label.Text = cfg.Prefix .. ": " .. unavailText
                    hud.Label.TextColor3 = Color3.fromRGB(252, 236, 198)
                else
                    hud.Label.Text = if enabled then (cfg.OnText or (cfg.Prefix .. ": ON")) else (cfg.OffText or (cfg.Prefix .. ": OFF"))
                    hud.Label.TextColor3 = if enabled then Color3.fromRGB(238, 250, 242) else Color3.fromRGB(245, 224, 224)
                end
            end
            if hud.KeyBadge then
                local bind = cfg.GetKeybind()
                if type(bind) == "string" and bind ~= "" and bind ~= "None" then
                    hud.KeyBadge.Text = "[" .. bind .. "]"
                    hud.KeyBadge.Visible = true
                else
                    hud.KeyBadge.Text = ""
                    hud.KeyBadge.Visible = false
                end
            end
        end

        hud.Destroy()
        runElevated(function()
            local parent = getHudParentContainer()
            if not parent then
                return
            end

            local screenGui = Instance.new("ScreenGui")
            screenGui.Name = cfg.GuiName
            screenGui.ResetOnSpawn = false
            screenGui.IgnoreGuiInset = true
            screenGui.DisplayOrder = 100
            screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

            local button = Instance.new("TextButton")
            button.Name = "ToggleButton"
            button.Size = UDim2.fromOffset(188, 36)
            local savedPos = gwHud.sanitizePos(cfg.GetPos())
            if savedPos then
                button.Position = UDim2.new(savedPos.XScale, savedPos.XOffset, savedPos.YScale, savedPos.YOffset)
            else
                button.Position = cfg.DefaultPos
            end
            button.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
            button.BackgroundTransparency = 0.08
            button.BorderSizePixel = 0
            button.AutoButtonColor = false
            button.Active = true
            button.Text = ""
            button.Visible = false
            button.Parent = screenGui

            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 8)
            corner.Parent = button

            local stroke = Instance.new("UIStroke")
            stroke.Thickness = 1.5
            stroke.Transparency = 0.15
            stroke.Color = Color3.fromRGB(66, 214, 128)
            stroke.Parent = button

            local dot = Instance.new("Frame")
            dot.Name = "Indicator"
            dot.Size = UDim2.fromOffset(10, 10)
            dot.Position = UDim2.new(0, 12, 0.5, -5)
            dot.BorderSizePixel = 0
            dot.BackgroundColor3 = Color3.fromRGB(66, 214, 128)
            dot.Parent = button

            local dotCorner = Instance.new("UICorner")
            dotCorner.CornerRadius = UDim.new(1, 0)
            dotCorner.Parent = dot

            local label = Instance.new("TextLabel")
            label.Name = "StatusLabel"
            label.Size = UDim2.new(1, -68, 1, 0)
            label.Position = UDim2.new(0, 28, 0, 0)
            label.BackgroundTransparency = 1
            label.Font = Enum.Font.GothamBold
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.TextColor3 = Color3.fromRGB(238, 250, 242)
            label.Text = cfg.Prefix .. ": ON"
            label.Parent = button

            local keyBadge = Instance.new("TextLabel")
            keyBadge.Name = "KeyBadge"
            keyBadge.Size = UDim2.new(0, 44, 1, 0)
            keyBadge.Position = UDim2.new(1, -50, 0, 0)
            keyBadge.BackgroundTransparency = 1
            keyBadge.Font = Enum.Font.GothamMedium
            keyBadge.TextSize = 11
            keyBadge.TextXAlignment = Enum.TextXAlignment.Right
            keyBadge.TextColor3 = Color3.fromRGB(168, 178, 194)
            keyBadge.Text = ""
            keyBadge.Visible = false
            keyBadge.Parent = button

            screenGui.Parent = parent

            hud.Gui = screenGui
            hud.Button = button
            hud.Dot = dot
            hud.Stroke = stroke
            hud.Label = label
            hud.KeyBadge = keyBadge

            local pressing = false
            local dragMoved = false
            local dragStart = Vector2.zero
            local startAbsPos = Vector2.zero

            ToolkitState.connect(button.InputBegan, function(input)
                if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
                    return
                end
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    pressing = true
                    dragMoved = false
                    dragStart = Vector2.new(input.Position.X, input.Position.Y)
                    startAbsPos = button.AbsolutePosition
                end
            end)

            ToolkitState.connect(UserInputService.InputChanged, function(input)
                if not pressing or genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
                    return
                end
                if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
                    return
                end
                local cur = Vector2.new(input.Position.X, input.Position.Y)
                local delta = cur - dragStart
                if not dragMoved and delta.Magnitude >= 6 then
                    dragMoved = true
                end
                if dragMoved then
                    local cam = workspace.CurrentCamera
                    local vp = if cam then cam.ViewportSize else Vector2.new(1920, 1080)
                    local w = math.max(button.AbsoluteSize.X, 1)
                    local h = math.max(button.AbsoluteSize.Y, 1)
                    local nextX = math.clamp(math.round(startAbsPos.X + delta.X), 4, math.max(4, vp.X - w - 4))
                    local nextY = math.clamp(math.round(startAbsPos.Y + delta.Y), 4, math.max(4, vp.Y - h - 4))
                    button.Position = UDim2.fromOffset(nextX, nextY)
                end
            end)

            ToolkitState.connect(UserInputService.InputEnded, function(input)
                if not pressing or genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
                    return
                end
                if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
                    return
                end
                pressing = false
                if dragMoved then
                    dragMoved = false
                    cfg.SetPos({
                        XScale = button.Position.X.Scale,
                        XOffset = button.Position.X.Offset,
                        YScale = button.Position.Y.Scale,
                        YOffset = button.Position.Y.Offset,
                    })
                    saveSettingsToDisk(false)
                else
                    cfg.OnToggle()
                end
            end)
        end)
        hud.Update()
        return hud
    end

    local gwBox = createToggleHud({
        GuiName = "__ForsakenToolkitGWHud",
        Prefix = "GW Parry",
        DefaultPos = UDim2.new(0.5, -94, 0, 68),
        IsVisible = function()
            return isSlasherCharacter(LocalPlayer.Character)
        end,
        IsEnabled = function()
            return Settings.GashingWoundParry == true
        end,
        GetKeybind = function()
            return Settings.GashingWoundKeybind
        end,
        GetPos = function()
            return Settings.GashingWoundHudPos
        end,
        SetPos = function(pos)
            Settings.GashingWoundHudPos = pos
        end,
        OnToggle = function()
            local nextState = not (Settings.GashingWoundParry == true)
            if Toggles and Toggles.GashingWoundParryToggle then
                Toggles.GashingWoundParryToggle:SetValue(nextState)
            else
                Settings.GashingWoundParry = nextState
                gwHud.Update()
                saveSettingsToDisk(false)
            end
        end,
    })

    gwHud.Gui = gwBox.Gui
    gwHud.Button = gwBox.Button
    gwHud.Dot = gwBox.Dot
    gwHud.Stroke = gwBox.Stroke
    gwHud.Label = gwBox.Label
    gwHud.KeyBadge = gwBox.KeyBadge
    gwHud.Update = gwBox.Update
    gwHud.Destroy = gwBox.Destroy

    local function hasActiveKiller(predicate)
        for _, killer in ipairs(KillersFolder:GetChildren()) do
            if predicate(killer) then
                return true
            end
        end
        return false
    end

    local entHud = createToggleHud({
        GuiName = "__ForsakenToolkit1xHud",
        Prefix = "1x Parry",
        DefaultPos = UDim2.new(0.5, -200, 0, 68),
        IsVisible = function()
            return getSurvivorEntanglementCounterSpec() ~= nil and hasActiveKiller(is1x1x1x1Model)
        end,
        IsEnabled = function()
            if Settings.SurvivorParryEnabled ~= true then
                return false
            end
            local _, spec, profile = getSurvivorEntanglementCounterSpec()
            if spec and spec.IsGuest and profile then
                if profile.Enabled ~= true then
                    return false
                end
                return (profile.UsePunch ~= false) or (profile.UseChargeFallback ~= false)
            end
            return true
        end,
        GetKeybind = function()
            return Settings.SurvivorParryKeybind
        end,
        GetPos = function()
            return Settings.SurvivorParryHudPos
        end,
        SetPos = function(pos)
            Settings.SurvivorParryHudPos = pos
        end,
        OnToggle = function()
            local _, spec, profile = getSurvivorEntanglementCounterSpec()
            local currentlyOn = Settings.SurvivorParryEnabled == true
            if currentlyOn and spec and spec.IsGuest and profile then
                if profile.Enabled ~= true or (profile.UsePunch == false and profile.UseChargeFallback == false) then
                    currentlyOn = false
                end
            end
            local nextState = not currentlyOn
            if nextState and spec and spec.IsGuest and profile then
                profile.Enabled = true
                if profile.UsePunch == false and profile.UseChargeFallback == false then
                    profile.UsePunch = true
                    profile.UseChargeFallback = true
                end
                syncSurvivorEditorControls()
            end
            if Toggles and Toggles.SurvivorParryMaster then
                Toggles.SurvivorParryMaster:SetValue(nextState)
            else
                Settings.SurvivorParryEnabled = nextState
            end
            noliParry.updateHuds()
            saveSettingsToDisk(false)
        end,
    })

    local noliHud = createToggleHud({
        GuiName = "__ForsakenToolkitNoliHud",
        Prefix = "Noli Parry",
        DefaultPos = UDim2.new(0.5, 12, 0, 68),
        IsVisible = function()
            return noliParry.getSurvivorSpec() ~= nil and hasActiveKiller(noliParry.isNoliModel)
        end,
        GetUnavailableText = function()
            local char, spec = noliParry.getSurvivorSpec()
            if char and spec and spec.IsGuest and noliParry.hasAnotherAliveGuest(char) then
                return "Not Available"
            end
            return nil
        end,
        IsEnabled = function()
            return Settings.NoliParryEnabled == true
        end,
        GetKeybind = function()
            return Settings.NoliParryKeybind
        end,
        GetPos = function()
            return Settings.NoliParryHudPos
        end,
        SetPos = function(pos)
            Settings.NoliParryHudPos = pos
        end,
        OnToggle = function()
            local nextState = not (Settings.NoliParryEnabled == true)
            if Toggles and Toggles.NoliParryMaster then
                Toggles.NoliParryMaster:SetValue(nextState)
            else
                Settings.NoliParryEnabled = nextState
                noliParry.updateHuds()
                saveSettingsToDisk(false)
            end
        end,
    })

    cleanupStaleHudByName("__ForsakenToolkitRevChargeHud")

    function noliParry.updateHuds()
        entHud.Update()
        noliHud.Update()
    end

    function noliParry.destroyHuds()
        entHud.Destroy()
        noliHud.Destroy()
        cleanupStaleHudByName("__ForsakenToolkitRevChargeHud")
    end
end)()

;(function()
    local UserInputService = game:GetService("UserInputService")
    local DEFAULT_STUN_POS = UDim2.new(0.5, -135, 0, 14)

    local function cleanupStunHudByName(guiName)
        local okHui, hui = pcall(function()
            if type(gethui) == "function" then
                return gethui()
            end
            return nil
        end)
        local okCore, coreGui = pcall(function()
            return game:GetService("CoreGui")
        end)
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        for _, container in ipairs({ if okHui then hui else nil, if okCore then coreGui else nil, playerGui }) do
            if container then
                for _, child in ipairs(container:GetChildren()) do
                    if child.Name == guiName then
                        pcall(function()
                            child:Destroy()
                        end)
                    end
                end
            end
        end
    end

    cleanupStunHudByName("__ForsakenToolkitStunHud")

    local function getStunHudParent()
        local okHui, hui = pcall(function()
            if type(gethui) == "function" then
                return gethui()
            end
            return nil
        end)
        if okHui and hui then
            return hui
        end
        local okCore, coreGui = pcall(function()
            return game:GetService("CoreGui")
        end)
        if okCore and coreGui then
            return coreGui
        end
        return LocalPlayer:FindFirstChildOfClass("PlayerGui")
    end

    local function countLivingSentinels()
        local count = 0
        local seenRigs = {}
        if type(ActorsModule) == "table" and type(ActorsModule.CurrentActors) == "table" then
            for _, actor in pairs(ActorsModule.CurrentActors) do
                if type(actor) == "table" and type(actor.Config) == "table" and actor.Config.Class == "Sentinel" then
                    local rig = actor.Rig
                    if rig then
                        seenRigs[rig] = true
                    end
                    local hum = rig and rig:FindFirstChildOfClass("Humanoid")
                    if (not rig or rig.Parent == SurvivorsFolder) and (not hum or hum.Health > 0) then
                        count += 1
                    end
                end
            end
        end
        for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
            if not seenRigs[surv] then
                local hum = surv:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    local actor = getActorForCharacter(surv)
                    if type(actor) == "table" and type(actor.Config) == "table" and actor.Config.Class == "Sentinel" then
                        count += 1
                    end
                end
            end
        end
        return count
    end

    local function getActiveRealKiller()
        for _, killer in ipairs(KillersFolder:GetChildren()) do
            if killer:IsA("Model")
                and not killer:HasTag("Hallucination")
                and killer:GetAttribute("IsHallucination") ~= true
                and killer:FindFirstChildOfClass("Humanoid") then
                return killer
            end
        end
        return nil
    end

    local parent = getStunHudParent()
    local screenGui, card, uiScale, stroke, iconDot, titleLabel, subLabel, fillBar
    local function getDefaultPosForScale()
        local sc = math.clamp((tonumber(Settings.StunImmunityHudScale) or 100) / 100, 0.5, 1.5)
        return UDim2.new(0.5, -math.round(135 * sc), 0, 14)
    end
    if parent then
        screenGui = Instance.new("ScreenGui")
        screenGui.Name = "__ForsakenToolkitStunHud"
        screenGui.ResetOnSpawn = false
        screenGui.IgnoreGuiInset = true
        screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        screenGui.DisplayOrder = 100001

        local saved = gwHud.sanitizePos(Settings.StunImmunityHudPos)
        card = Instance.new("Frame")
        card.Name = "StunImmunityCard"
        card.Size = UDim2.fromOffset(270, 44)
        card.Position = if saved
            then UDim2.new(saved.XScale, saved.XOffset, saved.YScale, saved.YOffset)
            else getDefaultPosForScale()
        card.BackgroundColor3 = Color3.fromRGB(19, 22, 28)
        card.BackgroundTransparency = 0.1
        card.BorderSizePixel = 0
        card.Active = true
        card.Visible = false
        card.Parent = screenGui

        uiScale = Instance.new("UIScale")
        uiScale.Scale = math.clamp((tonumber(Settings.StunImmunityHudScale) or 100) / 100, 0.5, 1.5)
        uiScale.Parent = card

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 9)
        corner.Parent = card

        stroke = Instance.new("UIStroke")
        stroke.Thickness = 1.6
        stroke.Transparency = 0.1
        stroke.Color = Color3.fromRGB(78, 200, 255)
        stroke.Parent = card

        iconDot = Instance.new("Frame")
        iconDot.Name = "Dot"
        iconDot.Size = UDim2.fromOffset(10, 10)
        iconDot.Position = UDim2.new(0, 12, 0.5, -6)
        iconDot.BorderSizePixel = 0
        iconDot.BackgroundColor3 = Color3.fromRGB(78, 200, 255)
        iconDot.Parent = card

        local dotCorner = Instance.new("UICorner")
        dotCorner.CornerRadius = UDim.new(1, 0)
        dotCorner.Parent = iconDot

        titleLabel = Instance.new("TextLabel")
        titleLabel.Name = "TitleLabel"
        titleLabel.Size = UDim2.new(1, -110, 0, 24)
        titleLabel.Position = UDim2.new(0, 28, 0, 7)
        titleLabel.BackgroundTransparency = 1
        titleLabel.Font = Enum.Font.GothamBold
        titleLabel.TextSize = 14
        titleLabel.TextXAlignment = Enum.TextXAlignment.Left
        titleLabel.TextColor3 = Color3.fromRGB(238, 245, 252)
        titleLabel.Text = "Stun Immunity: 9.0s"
        titleLabel.Parent = card

        subLabel = Instance.new("TextLabel")
        subLabel.Name = "SubLabel"
        subLabel.Size = UDim2.new(0, 90, 0, 24)
        subLabel.Position = UDim2.new(1, -100, 0, 7)
        subLabel.BackgroundTransparency = 1
        subLabel.Font = Enum.Font.GothamMedium
        subLabel.TextSize = 11
        subLabel.TextXAlignment = Enum.TextXAlignment.Right
        subLabel.TextColor3 = Color3.fromRGB(165, 182, 202)
        subLabel.Text = "1 Sentinel"
        subLabel.Parent = card

        local barTrack = Instance.new("Frame")
        barTrack.Name = "BarTrack"
        barTrack.Size = UDim2.new(1, -20, 0, 3)
        barTrack.Position = UDim2.new(0, 10, 1, -8)
        barTrack.BackgroundColor3 = Color3.fromRGB(40, 46, 58)
        barTrack.BackgroundTransparency = 0.2
        barTrack.BorderSizePixel = 0
        barTrack.Parent = card

        local trackCorner = Instance.new("UICorner")
        trackCorner.CornerRadius = UDim.new(1, 0)
        trackCorner.Parent = barTrack

        fillBar = Instance.new("Frame")
        fillBar.Name = "FillBar"
        fillBar.Size = UDim2.new(1, 0, 1, 0)
        fillBar.BackgroundColor3 = Color3.fromRGB(78, 200, 255)
        fillBar.BorderSizePixel = 0
        fillBar.Parent = barTrack

        local fillCorner = Instance.new("UICorner")
        fillCorner.CornerRadius = UDim.new(1, 0)
        fillCorner.Parent = fillBar

        screenGui.Parent = parent

        local dragging = false
        local dragMoved = false
        local dragStart = Vector2.zero
        local startAbsPos = Vector2.zero

        ToolkitState.connect(card.InputBegan, function(input)
            if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
                return
            end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragMoved = false
                dragStart = Vector2.new(input.Position.X, input.Position.Y)
                startAbsPos = card.AbsolutePosition
            end
        end)

        ToolkitState.connect(UserInputService.InputChanged, function(input)
            if not dragging or genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
                return
            end
            if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
                return
            end
            local cur = Vector2.new(input.Position.X, input.Position.Y)
            local delta = cur - dragStart
            if not dragMoved and delta.Magnitude >= 4 then
                dragMoved = true
            end
            if dragMoved then
                local cam = workspace.CurrentCamera
                local vp = if cam then cam.ViewportSize else Vector2.new(1920, 1080)
                local w = math.max(card.AbsoluteSize.X, 1)
                local h = math.max(card.AbsoluteSize.Y, 1)
                local nextX = math.clamp(math.round(startAbsPos.X + delta.X), 4, math.max(4, vp.X - w - 4))
                local nextY = math.clamp(math.round(startAbsPos.Y + delta.Y), 4, math.max(4, vp.Y - h - 4))
                card.Position = UDim2.fromOffset(nextX, nextY)
            end
        end)

        ToolkitState.connect(UserInputService.InputEnded, function(input)
            if not dragging or genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
                return
            end
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
                return
            end
            dragging = false
            if dragMoved then
                dragMoved = false
                Settings.StunImmunityHudPos = {
                    XScale = card.Position.X.Scale,
                    XOffset = card.Position.X.Offset,
                    YScale = card.Position.Y.Scale,
                    YOffset = card.Position.Y.Offset,
                }
                saveSettingsToDisk(false)
            end
        end)
    end

    local previewActive = false
    local tracker = {
        Killer = nil,
        WasStunned = false,
        ImmunityStart = 0,
        ImmuneUntil = 0,
        TotalDuration = 9,
        Sentinels = 1,
    }

    local function resetTracker()
        tracker.Killer = nil
        tracker.WasStunned = false
        tracker.ImmunityStart = 0
        tracker.ImmuneUntil = 0
        tracker.TotalDuration = 9
        tracker.Sentinels = 1
    end

    local function setAccentColor(col)
        if stroke then
            stroke.Color = col
        end
        if iconDot then
            iconDot.BackgroundColor3 = col
        end
        if fillBar then
            fillBar.BackgroundColor3 = col
        end
    end

    local function formatSentinelLabel(n)
        if n == 1 then
            return "1 Sentinel"
        end
        return tostring(n) .. " Sentinels"
    end

    local function updatePopup()
        if not card then
            return
        end
        local enabled = Settings.StunImmunityHudEnabled ~= false
        local now = os.clock()
        local killer = getActiveRealKiller()

        if killer ~= tracker.Killer then
            resetTracker()
            tracker.Killer = killer
        end

        if killer then
            local killerHum = killer:FindFirstChildOfClass("Humanoid")
            if not killerHum or killerHum.Health <= 0 then
                resetTracker()
                killer = nil
            end
        end

        if killer then
            local isStunned = killer:GetAttribute("Stunned") == true
            local hasStunDisabled = isTruthyStackableAttr(killer:GetAttribute("StunnedDisabled"))
            local mapFolder = workspace:FindFirstChild("Map")
            local ingame = mapFolder and mapFolder:FindFirstChild("Ingame")
            local hasVfx = ingame ~= nil and ingame:FindFirstChild(killer.Name .. "StunProtectionVFX") ~= nil

            if isStunned then
                tracker.WasStunned = true
                tracker.Sentinels = countLivingSentinels()
                tracker.TotalDuration = 6 + tracker.Sentinels * 3
                tracker.ImmunityStart = 0
                tracker.ImmuneUntil = 0
            elseif tracker.WasStunned then
                -- Exact moment Stunned:Removed() fires and starts task.delay(6 + Sentinels * 3 + Resonance/2)
                tracker.WasStunned = false
                tracker.Sentinels = countLivingSentinels()
                tracker.TotalDuration = 6 + tracker.Sentinels * 3
                tracker.ImmunityStart = now
                tracker.ImmuneUntil = now + tracker.TotalDuration
            elseif tracker.ImmuneUntil == 0 and hasVfx and hasStunDisabled and killer:GetAttribute("StunnedImmunityHidden") == nil then
                -- Joined / reloaded while StunProtectionVFX was already active
                tracker.Sentinels = countLivingSentinels()
                tracker.TotalDuration = 6 + tracker.Sentinels * 3
                tracker.ImmunityStart = now
                tracker.ImmuneUntil = now + tracker.TotalDuration
            elseif tracker.ImmuneUntil > 0 then
                if (now - tracker.ImmunityStart) >= 0.35 and not hasStunDisabled and not hasVfx then
                    tracker.ImmunityStart = 0
                    tracker.ImmuneUntil = 0
                elseif now > (tracker.ImmuneUntil + 15) then
                    tracker.ImmunityStart = 0
                    tracker.ImmuneUntil = 0
                end
            end
        end

        if not previewActive then
            local myCh = LocalPlayer.Character
            local isMyKiller = myCh ~= nil and myCh.Parent == KillersFolder
            if Settings.StunImmunityHideWhenKiller == true and isMyKiller then
                card.Visible = false
                return
            end
            local inMatchChar = myCh ~= nil and (myCh.Parent == SurvivorsFolder or myCh.Parent == KillersFolder)
            local isInLobby = LocalPlayer:GetAttribute("MatchState") ~= "Playing" and not inMatchChar
            if isInLobby and Settings.StunImmunityShowInLobby ~= true then
                card.Visible = false
                return
            end
            if not enabled then
                card.Visible = false
                return
            end
        end

        if killer and tracker.WasStunned then
            card.Visible = true
            setAccentColor(Color3.fromRGB(255, 188, 66))
            titleLabel.Text = string.format("Stunned · Immune %.1fs", tracker.TotalDuration)
            subLabel.Text = formatSentinelLabel(tracker.Sentinels)
            fillBar.Size = UDim2.new(1, 0, 1, 0)
            return
        end

        if killer and tracker.ImmuneUntil > 0 then
            local rem = tracker.ImmuneUntil - now
            if rem > 0 then
                card.Visible = true
                setAccentColor(Color3.fromRGB(78, 200, 255))
                titleLabel.Text = string.format("Stun Immunity: %.1fs", rem)
                subLabel.Text = formatSentinelLabel(tracker.Sentinels)
                local frac = math.clamp(rem / math.max(tracker.TotalDuration, 0.1), 0, 1)
                fillBar.Size = UDim2.new(frac, 0, 1, 0)
                return
            elseif isTruthyStackableAttr(killer:GetAttribute("StunnedDisabled")) then
                card.Visible = true
                setAccentColor(Color3.fromRGB(255, 188, 66))
                titleLabel.Text = "Stun Immunity: Bonus"
                subLabel.Text = formatSentinelLabel(tracker.Sentinels)
                fillBar.Size = UDim2.new(0.08, 0, 1, 0)
                return
            else
                tracker.ImmunityStart = 0
                tracker.ImmuneUntil = 0
            end
        end

        if previewActive then
            local sCount = countLivingSentinels()
            local previewDur = 6 + sCount * 3
            card.Visible = true
            setAccentColor(Color3.fromRGB(78, 200, 255))
            titleLabel.Text = string.format("Stun Immunity: %.1fs", previewDur)
            subLabel.Text = formatSentinelLabel(sCount) .. " (Drag)"
            fillBar.Size = UDim2.new(0.75, 0, 1, 0)
            return
        end

        card.Visible = false
    end

    ToolkitState.connect(RunService.RenderStepped, function()
        if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
            return
        end
        updatePopup()
    end)

    ToolkitState.stunImmunityHud = {
        update = updatePopup,
        applyScale = function()
            local sc = math.clamp((tonumber(Settings.StunImmunityHudScale) or 100) / 100, 0.5, 1.5)
            if uiScale then
                uiScale.Scale = sc
            end
            if card and Settings.StunImmunityHudPos == nil then
                card.Position = getDefaultPosForScale()
            end
            updatePopup()
        end,
        setPreview = function(val)
            previewActive = val == true
            updatePopup()
        end,
        resetPos = function()
            if card then
                card.Position = getDefaultPosForScale()
            end
        end,
        destroy = function()
            if screenGui then
                pcall(function()
                    screenGui:Destroy()
                end)
                screenGui = nil
                card = nil
                uiScale = nil
            end
            cleanupStunHudByName("__ForsakenToolkitStunHud")
        end,
    }
end)()

-- Bloxy Cola Overhead Warning (detects BloxyCola item & Noob's BloxyCola ability)
;(function()
    local ITEM_COLA_ANIM_IDS = {
        ["102123566838185"] = true, -- BloxyCola Activated
        ["80985800957964"] = true,  -- BloxyCola Activated2
    }
    local ITEM_COLA_SOUND_IDS = {
        ["118885902688670"] = true, -- BloxyCola Drinking
    }
    local EXCLUDED_DRINK_TOOLS = {
        FakeBloxyCola = true,
        DecoyDrink = true,
        Epicsauce = true,
        WitchesBrew = true,
        Bloxiade = true,
        StarbloxLatte = true,
        GigantoPotion = true,
        AmazingShrinkingElixir = true,
        Slateskin = true,
    }
    local NOOB_COLA_ANIM_IDS = {
        ["124033675853489"] = true, -- Noob base Drinking1
        ["113001790502202"] = true, -- MinigameNoob Drinking1
        ["93922799477446"] = true,  -- NewYearsNoob Drinking1
    }
    local NOOB_COLA_SOUND_IDS = {
        ["84344207851772"] = true,  -- Noob BloxyColaWindup
        ["88464995038897"] = true,  -- Noob BloxyColaWindup
        ["82878515473340"] = true,  -- Noob BloxyColaWindup
        ["103618446742514"] = true, -- Noob skin BloxyColaWindup
    }

    local function getWarningParent()
        local okHui, hui = pcall(function()
            if type(gethui) == "function" then
                return gethui()
            end
            return nil
        end)
        if okHui and hui then
            return hui
        end
        local okCore, coreGui = pcall(function()
            return game:GetService("CoreGui")
        end)
        if okCore and coreGui then
            return coreGui
        end
        return LocalPlayer:FindFirstChildOfClass("PlayerGui")
    end

    local function cleanupColaWarnings()
        local okHui, hui = pcall(function()
            if type(gethui) == "function" then
                return gethui()
            end
            return nil
        end)
        local okCore, coreGui = pcall(function()
            return game:GetService("CoreGui")
        end)
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        for _, container in ipairs({ if okHui then hui else nil, if okCore then coreGui else nil, playerGui }) do
            if container then
                for _, child in ipairs(container:GetChildren()) do
                    if child.Name == "__ForsakenToolkitColaWarnings" then
                        pcall(function()
                            child:Destroy()
                        end)
                    end
                end
            end
        end
    end

    cleanupColaWarnings()

    local warnFolder = Instance.new("Folder")
    warnFolder.Name = "__ForsakenToolkitColaWarnings"
    local warnParent = getWarningParent()
    if warnParent then
        warnFolder.Parent = warnParent
    end

    local activeColas = {} -- [survModel] = { Mode = "item"|"noob", StartedAt, DrinkUntil, SpeedUntil, LastHealth, Billboard, Frame, Stroke, Label }

    local function removeBillboard(surv)
        local entry = activeColas[surv]
        if entry then
            if entry.Billboard then
                pcall(function()
                    entry.Billboard:Destroy()
                end)
            end
            activeColas[surv] = nil
        end
    end

    local function ensureBillboard(surv)
        local root = surv:FindFirstChild("HumanoidRootPart") or surv:FindFirstChild("Head")
        if not root or not root:IsA("BasePart") then
            return nil
        end
        local entry = activeColas[surv]
        if not entry then
            return nil
        end
        if entry.Billboard and entry.Billboard.Parent == warnFolder and entry.Billboard.Adornee == root then
            return entry
        end
        if entry.Billboard then
            pcall(function()
                entry.Billboard:Destroy()
            end)
        end

        local bb = Instance.new("BillboardGui")
        bb.Name = "ColaWarn_" .. surv.Name
        bb.Adornee = root
        bb.Size = UDim2.fromOffset(158, 26)
        bb.SizeOffset = Vector2.new(0, 0.5)
        bb.StudsOffsetWorldSpace = Vector3.new(0, 4.6, 0)
        bb.StudsOffset = Vector3.zero
        bb.AlwaysOnTop = true
        bb.MaxDistance = math.clamp(tonumber(Settings.BloxyColaMaxDistance) or 150, 25, 300)
        bb.ResetOnSpawn = false

        local frame = Instance.new("Frame")
        frame.Size = UDim2.fromScale(1, 1)
        frame.BackgroundColor3 = Color3.fromRGB(22, 20, 16)
        frame.BackgroundTransparency = 0.12
        frame.BorderSizePixel = 0
        frame.Parent = bb

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 7)
        corner.Parent = frame

        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 1.6
        stroke.Color = Color3.fromRGB(255, 198, 48)
        stroke.Parent = frame

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -10, 1, 0)
        label.Position = UDim2.new(0, 5, 0, 0)
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.GothamBold
        label.TextScaled = true
        label.TextSize = 12
        label.TextColor3 = Color3.fromRGB(255, 224, 120)
        label.Text = "BLOXY COLA!"
        label.Parent = frame

        local textConstraint = Instance.new("UITextSizeConstraint")
        textConstraint.MinTextSize = 6
        textConstraint.MaxTextSize = 12
        textConstraint.Parent = label

        bb.Parent = warnFolder
        entry.Billboard = bb
        entry.Corner = corner
        entry.Stroke = stroke
        entry.Label = label
        entry.TextConstraint = textConstraint
        return entry
    end

    local function applyBillboardSizing(surv, entry)
        local bb = entry and entry.Billboard
        if not bb then
            return true
        end
        local anchor = bb.Adornee
        if not anchor or not anchor:IsA("BasePart") then
            return false
        end

        local maxDist = math.clamp(tonumber(Settings.BloxyColaMaxDistance) or 150, 25, 300)
        bb.MaxDistance = maxDist

        local myChar = LocalPlayer.Character
        local myRoot = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChild("Head"))
        local cam = workspace.CurrentCamera
        local camPos = if cam then cam.CFrame.Position else nil
        local checkPos = if myRoot and myRoot:IsA("BasePart") then myRoot.Position else camPos
        local checkDist = if checkPos then (checkPos - anchor.Position).Magnitude else 0
        if checkDist > maxDist then
            bb.Enabled = false
            return false
        end
        bb.Enabled = true

        -- True 3D world-locked scaling (never grows when walking far away!) + exact stacking above Status & Ability ESP
        local stack = ToolkitState.espStack and ToolkitState.espStack[surv]
        local baseY = math.clamp(tonumber(Settings.AbilityEspHeightOffset) or 4.0, -1, 10)
        local anchorY = if (stack and (stack.StatusVisible or stack.AbilityVisible)) then (stack.BaseY or baseY) else math.clamp(tonumber(Settings.BloxyColaHeightOffset) or 4.6, -1, 10)
        local anchorPos = anchor.Position + Vector3.new(0, anchorY, 0)
        local distScale = getEspWorldScale(cam, anchorPos, Settings.BloxyColaDistanceScaling, Settings.BloxyColaCloseShrink, Settings.BloxyColaCloseShrinkRange)
        local sizeFactor = math.clamp((tonumber(Settings.BloxyColaWarningScale) or 100) / 100, 0.4, 1.5)
        local effScale = sizeFactor * distScale
        local myPxW = math.max(12, math.round(158 * effScale))
        local myPxH = math.max(8, math.round(26 * effScale))
        bb.Size = UDim2.fromOffset(myPxW, myPxH)
        bb.SizeOffset = Vector2.new(0, 0.5)

        if stack and (stack.StatusVisible or stack.AbilityVisible) then
            local studsPerPx = getEspStudsPerPixel(cam, anchorPos)
            local topPx = if stack.StatusVisible then (stack.StatusTopPx or 0) else (stack.AbilityPxH or 0)
            bb.StudsOffsetWorldSpace = Vector3.new(0, anchorY, 0)
            bb.StudsOffset = Vector3.new(0, (topPx + math.round(6 * distScale)) * studsPerPx, 0)
        else
            bb.StudsOffsetWorldSpace = Vector3.new(0, anchorY, 0)
            bb.StudsOffset = Vector3.zero
        end
        if entry.Corner then
            entry.Corner.CornerRadius = UDim.new(0, math.max(2, math.round(7 * effScale)))
        end
        if entry.Stroke then
            entry.Stroke.Thickness = math.clamp(1.6 * effScale, 0.6, 2.2)
        end
        if entry.TextConstraint then
            entry.TextConstraint.MaxTextSize = math.max(5, math.round(12 * effScale))
        end
        return true
    end

    local function isNoobModel(surv)
        if not surv then
            return false
        end
        if surv.Name == "Noob" then
            return true
        end
        local actor = getActorForCharacter(surv)
        return type(actor) == "table" and actor.ActorName == "Noob"
    end

    local function isHoldingBloxyColaTool(surv)
        for _, child in ipairs(surv:GetChildren()) do
            if child:IsA("Tool") and child.Name == "BloxyCola" then
                return true
            end
        end
        return false
    end

    local function isHoldingExcludedDrink(surv)
        if isHoldingBloxyColaTool(surv) then
            return false
        end
        for _, child in ipairs(surv:GetChildren()) do
            -- Must check IsA("Tool") because Noob's character model always has a body Part named "Slateskin"
            if child:IsA("Tool") and EXCLUDED_DRINK_TOOLS[child.Name] then
                return true
            end
        end
        return false
    end

    local function matchesNoobColaAnim(surv, track)
        if not isNoobModel(surv) or not track or not track.IsPlaying then
            return false
        end
        local anim = track.Animation
        local animId = anim and normalizeAssetId(anim.AnimationId) or nil
        if animId and NOOB_COLA_ANIM_IDS[animId] then
            return true
        end
        local tName = (anim and anim.Name ~= "" and anim.Name) or track.Name
        if tName == "Drinking1" then
            return true
        end
        local actor = getActorForCharacter(surv)
        local d1 = actor and actor.Config and actor.Config.Animations and actor.Config.Animations.Drinking1
        if type(d1) == "string" and animId and normalizeAssetId(d1) == animId then
            return true
        end
        return false
    end

    local function matchesItemColaAnim(surv, track)
        if not track or not track.IsPlaying then
            return false
        end
        local anim = track.Animation
        local animId = anim and normalizeAssetId(anim.AnimationId) or nil
        if not animId or not ITEM_COLA_ANIM_IDS[animId] then
            return false
        end
        if isHoldingExcludedDrink(surv) then
            return false
        end
        -- Trigger if holding BloxyCola directly OR if no excluded drink tool exists on the rig
        return true
    end

    local function matchesNoobColaSound(surv, sound, soundId)
        if not isNoobModel(surv) or not sound or not sound.IsPlaying then
            return false
        end
        if soundId and NOOB_COLA_SOUND_IDS[soundId] then
            return true
        end
        if sound.Name == "BloxyColaWindup" then
            return true
        end
        local actor = getActorForCharacter(surv)
        local w = actor and actor.Config and actor.Config.Sounds and actor.Config.Sounds.BloxyColaWindup
        if type(w) == "string" and soundId and normalizeAssetId(w) == soundId then
            return true
        elseif type(w) == "table" and soundId then
            for _, v in pairs(w) do
                if type(v) == "string" and normalizeAssetId(v) == soundId then
                    return true
                end
            end
        end
        return false
    end

    local function matchesItemColaSound(surv, sound, soundId)
        if not sound or not sound.IsPlaying or not soundId or not ITEM_COLA_SOUND_IDS[soundId] then
            return false
        end
        if isHoldingExcludedDrink(surv) then
            return false
        end
        return true
    end

    local function triggerColaWarning(surv, mode, timeOffset)
        if not surv or surv.Parent ~= SurvivorsFolder or surv == LocalPlayer.Character then
            return
        end
        local hum = surv:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then
            return
        end
        local now = os.clock()
        local offset = math.clamp(tonumber(timeOffset) or 0, 0, 3.5)
        local drinkDur = if mode == "noob" then 2.45 else 4.0
        local speedDur = 10.0

        local existing = activeColas[surv]
        if existing and existing.Mode == mode and (now - existing.StartedAt) < 2.0 then
            return
        end

        activeColas[surv] = {
            Mode = mode,
            StartedAt = now - offset,
            DrinkUntil = (now - offset) + drinkDur,
            SpeedUntil = (now - offset) + drinkDur + speedDur,
            LastHealth = hum.Health,
            Billboard = existing and existing.Billboard or nil,
            Corner = existing and existing.Corner or nil,
            Stroke = existing and existing.Stroke or nil,
            Label = existing and existing.Label or nil,
            TextConstraint = existing and existing.TextConstraint or nil,
        }
        local bbEntry = ensureBillboard(surv)
        if bbEntry then
            applyBillboardSizing(surv, bbEntry)
        end
    end

    local function isSurvivorActivelyDrinking(surv, mode)
        if mode == "item" and isHoldingBloxyColaTool(surv) then
            return true
        end
        local hum = surv:FindFirstChildOfClass("Humanoid")
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        if animator then
            for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                if mode == "noob" and matchesNoobColaAnim(surv, tr) then
                    return true
                elseif mode == "item" and matchesItemColaAnim(surv, tr) then
                    return true
                end
            end
        end
        for _, desc in ipairs(surv:GetDescendants()) do
            if desc:IsA("Sound") and desc.IsPlaying then
                local sid = normalizeAssetId(desc.SoundId)
                if mode == "noob" and matchesNoobColaSound(surv, desc, sid) then
                    return true
                elseif mode == "item" and matchesItemColaSound(surv, desc, sid) then
                    return true
                end
            end
        end
        return false
    end

    local function wireColaSound(sound)
        if not sound or not sound:IsA("Sound") or sound:GetAttribute("__FT_ColaSoundGen") == executionGeneration then
            return
        end
        sound:SetAttribute("__FT_ColaSoundGen", executionGeneration)

        local function onSound()
            if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded or Settings.BloxyColaWarningEnabled == false then
                return
            end
            if not sound.IsPlaying or sound.TimePosition > 3.5 then
                return
            end
            local surv = findParentSurvivorModel(sound)
            if not surv or surv == LocalPlayer.Character then
                return
            end
            local sid = normalizeAssetId(sound.SoundId)
            if matchesNoobColaSound(surv, sound, sid) then
                triggerColaWarning(surv, "noob", sound.TimePosition)
            elseif matchesItemColaSound(surv, sound, sid) then
                triggerColaWarning(surv, "item", sound.TimePosition)
            end
        end

        ToolkitState.connect(sound.Played, onSound)
        ToolkitState.connect(sound:GetPropertyChangedSignal("IsPlaying"), onSound)
        if sound.IsPlaying then
            onSound()
        end
    end

    local function wireColaAnimator(surv, animator)
        if not surv or not animator or not animator:IsA("Animator") then
            return
        end
        if animator:GetAttribute("__FT_ColaAnimGen") == executionGeneration then
            return
        end
        animator:SetAttribute("__FT_ColaAnimGen", executionGeneration)

        local function onTrack(track)
            if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded or Settings.BloxyColaWarningEnabled == false then
                return
            end
            if surv == LocalPlayer.Character then
                return
            end
            if matchesNoobColaAnim(surv, track) then
                triggerColaWarning(surv, "noob", track.TimePosition)
            elseif matchesItemColaAnim(surv, track) then
                triggerColaWarning(surv, "item", track.TimePosition)
            end
        end

        ToolkitState.connect(animator.AnimationPlayed, onTrack)
        for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
            onTrack(tr)
        end
    end

    local function hookSurvivorForCola(surv)
        if not surv or surv == LocalPlayer.Character then
            return
        end
        local hum = surv:FindFirstChildOfClass("Humanoid")
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        if animator then
            wireColaAnimator(surv, animator)
        end
        for _, desc in ipairs(surv:GetDescendants()) do
            if desc:IsA("Sound") then
                wireColaSound(desc)
            end
        end
    end

    for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
        hookSurvivorForCola(surv)
    end
    ToolkitState.connect(SurvivorsFolder.ChildAdded, function(child)
        hookSurvivorForCola(child)
    end)
    ToolkitState.connect(SurvivorsFolder.ChildRemoved, function(child)
        removeBillboard(child)
    end)
    ToolkitState.connect(SurvivorsFolder.DescendantAdded, function(desc)
        if desc:IsA("Animator") then
            local surv = findParentSurvivorModel(desc)
            if surv then
                wireColaAnimator(surv, desc)
            end
        elseif desc:IsA("Sound") then
            wireColaSound(desc)
        end
    end)

    local function updateAllColas()
        local enabled = Settings.BloxyColaWarningEnabled ~= false
        if not enabled then
            for surv in pairs(activeColas) do
                removeBillboard(surv)
            end
            return
        end

        local now = os.clock()
        for surv, entry in pairs(activeColas) do
            if not surv or surv.Parent ~= SurvivorsFolder or surv == LocalPlayer.Character then
                removeBillboard(surv)
            else
                local hum = surv:FindFirstChildOfClass("Humanoid")
                if not hum or hum.Health <= 0 then
                    removeBillboard(surv)
                elseif entry.Mode == "item" and hum.Health < entry.LastHealth and now < (entry.DrinkUntil - 0.15) then
                    -- Taking damage cancels Bloxy Cola item drinking before the Speed buff applies (Noob's ability does not cancel on hit)
                    removeBillboard(surv)
                else
                    entry.LastHealth = math.max(entry.LastHealth, hum.Health)
                    if now < entry.DrinkUntil then
                        -- Only the BloxyCola item can be cancelled mid-drink (NoItems or unequip/stop); Noob's ability finishes unless Noob dies
                        local interrupted = entry.Mode == "item"
                            and (surv:GetAttribute("NoItems") == true
                                or ((now - entry.StartedAt) >= 0.35 and (entry.DrinkUntil - now) > 0.6 and not isSurvivorActivelyDrinking(surv, entry.Mode)))
                        if interrupted then
                            removeBillboard(surv)
                        else
                            local bbEntry = ensureBillboard(surv)
                            if bbEntry and bbEntry.Label and bbEntry.Stroke then
                                if applyBillboardSizing(surv, bbEntry) then
                                    local remDrink = math.max(0, entry.DrinkUntil - now)
                                    local prefix = if entry.Mode == "noob" then "NOOB COLA" else "BLOXY COLA"
                                    bbEntry.Stroke.Color = Color3.fromRGB(255, 198, 48)
                                    bbEntry.Label.TextColor3 = Color3.fromRGB(255, 226, 120)
                                    bbEntry.Label.Text = string.format("%s! %.1fs", prefix, remDrink)
                                end
                            end
                        end
                    elseif now < entry.SpeedUntil then
                        local bbEntry = ensureBillboard(surv)
                        if bbEntry and bbEntry.Label and bbEntry.Stroke then
                            if applyBillboardSizing(surv, bbEntry) then
                                local remSpeed = math.max(0, entry.SpeedUntil - now)
                                bbEntry.Stroke.Color = Color3.fromRGB(85, 230, 140)
                                bbEntry.Label.TextColor3 = Color3.fromRGB(210, 255, 228)
                                bbEntry.Label.Text = string.format("COLA SPEED %.1fs", remSpeed)
                            end
                        end
                    else
                        removeBillboard(surv)
                    end
                end
            end
        end
    end

    local lastScan = 0
    ToolkitState.connect(RunService.RenderStepped, function()
        if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
            return
        end
        local now = os.clock()
        if Settings.BloxyColaWarningEnabled ~= false and (now - lastScan) >= 0.25 then
            lastScan = now
            for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
                if surv ~= LocalPlayer.Character then
                    local hum = surv:FindFirstChildOfClass("Humanoid")
                    local animator = hum and hum:FindFirstChildOfClass("Animator")
                    if animator then
                        wireColaAnimator(surv, animator)
                        if not activeColas[surv] then
                            for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                                if matchesNoobColaAnim(surv, tr) then
                                    triggerColaWarning(surv, "noob", tr.TimePosition)
                                    break
                                elseif matchesItemColaAnim(surv, tr) then
                                    triggerColaWarning(surv, "item", tr.TimePosition)
                                    break
                                end
                            end
                        end
                    end
                    for _, desc in ipairs(surv:GetDescendants()) do
                        if desc:IsA("Sound") then
                            wireColaSound(desc)
                            if not activeColas[surv] and desc.IsPlaying and desc.TimePosition <= 3.5 then
                                local sid = normalizeAssetId(desc.SoundId)
                                if matchesNoobColaSound(surv, desc, sid) then
                                    triggerColaWarning(surv, "noob", desc.TimePosition)
                                    break
                                elseif matchesItemColaSound(surv, desc, sid) then
                                    triggerColaWarning(surv, "item", desc.TimePosition)
                                    break
                                end
                            end
                        end
                    end
                end
            end
        end
        updateAllColas()
    end)

    ToolkitState.colaWarning = {
        updateAll = updateAllColas,
        destroy = function()
            for surv in pairs(activeColas) do
                removeBillboard(surv)
            end
            if warnFolder then
                pcall(function()
                    warnFolder:Destroy()
                end)
            end
            cleanupColaWarnings()
        end,
    }
end)()

-- Ability Cooldown ESP (customizable overhead ability icons + live cooldown timers for all Survivors & Killers)
;(function()
    local CollectionService = game:GetService("CollectionService")

    local ABILITY_CATALOG = {
        -- Survivors (all 13 standard playable survivors + masked variants)
        Noob = {
            { Key = "BloxyCola", Label = "Cola", Order = 1, CooldownKey = "BloxyColaCooldown", Cooldown = 50, Icon = "rbxassetid://133994175153795", AnimKeys = { "Drinking1" }, AnimIds = { "124033675853489", "113001790502202", "93922799477446" }, SoundKeys = { "BloxyColaWindup" }, SoundIds = { "84344207851772", "88464995038897", "82878515473340", "103618446742514" } },
            { Key = "SlateskinPotion", Label = "Slateskin", Order = 2, CooldownKey = "SlateskinPotionCooldown", Cooldown = 44, Icon = "rbxassetid://133354880475554", SoundKeys = { "SlateskinEnd", "SlateskinManualCancel" }, SoundIds = { "75649380602073", "98299529792147", "100161749342866", "76509870750986" } },
            { Key = "Ghostburger", Label = "Burger", Order = 3, CooldownKey = "GhostburgerCooldown", Cooldown = 40, Icon = "rbxassetid://112547374697556", AnimKeys = { "Eating" }, AnimIds = { "121781457295101" }, SoundKeys = { "GhostburgerWindup" }, SoundIds = { "113525575193366" } },
        },
        Shedletsky = {
            { Key = "Slash", Label = "Slash", Order = 1, CooldownKey = "SlashCooldown", Cooldown = 40, Icon = "rbxassetid://85282571177550", AnimKeys = { "Slash" }, AnimIds = { "116618003477002" }, SoundKeys = { "Slash" }, SoundIds = { "12222208" } },
            { Key = "FriedChicken", Label = "Chicken", Order = 2, CooldownKey = "FriedChickenCooldown", Cooldown = 70, Icon = "rbxassetid://87451970500470", AnimKeys = { "EatChicken" }, AnimIds = { "121781457295101" }, SoundKeys = { "EatFriedChicken" }, SoundIds = { "112706821141906" } },
        },
        ShedletskyMasked = {
            { Key = "Slash", Label = "Slash", Order = 1, CooldownKey = "SlashCooldown", Cooldown = 40, Icon = "rbxassetid://85282571177550", AnimKeys = { "Slash" }, AnimIds = { "116618003477002" }, SoundKeys = { "Slash" }, SoundIds = { "12222208" } },
            { Key = "FriedChicken", Label = "Chicken", Order = 2, CooldownKey = "FriedChickenCooldown", Cooldown = 70, Icon = "rbxassetid://87451970500470", AnimKeys = { "EatChicken" }, AnimIds = { "121781457295101" }, SoundKeys = { "EatFriedChicken" }, SoundIds = { "112706821141906" } },
        },
        Guest1337 = {
            { Key = "Block", Label = "Block", Order = 1, CooldownKey = "BlockCooldown", Cooldown = 27, Icon = "rbxassetid://137576632569674", AnimKeys = { "Block" }, AnimIds = { "72722244508749" }, SoundKeys = { "BlockStart" }, SoundIds = { "8028421882" } },
            { Key = "Charge", Label = "Charge", Order = 2, CooldownKey = "ChargeCooldown", Cooldown = 40, Icon = "rbxassetid://73254549946762", AnimKeys = { "Charge" }, AnimIds = { "106014898528300" }, SoundKeys = { "ChargingStart" }, SoundIds = { "126814334954192" } },
            { Key = "Punch", Label = "Punch", Order = 3, CooldownKey = "PunchCooldown", Cooldown = 55, Icon = "rbxassetid://86535502112498", AnimKeys = { "Punch", "ParryPunch" }, AnimIds = { "87259391926321" }, SoundKeys = { "Punch", "Parry", "PunchWindup", "CriticalPunch" }, SoundIds = { "133398613783505", "116900970230089", "609342351", "13471740561" } },
        },
        TwoTime = {
            { Key = "Dagger", Label = "Dagger", Order = 1, CooldownKey = "DaggerCooldown", Cooldown = 30, Icon = "rbxassetid://129077533212750", AnimKeys = { "Stab" }, AnimIds = { "100725497418533" }, SoundKeys = { "Stab", "CrouchStab" }, SoundIds = { "134932463887703", "101489994047160" } },
            { Key = "Crouch", Label = "Crouch", Order = 2, CooldownKey = "CrouchCooldown", Cooldown = 30, MinCooldownKey = "CrouchMinCooldown", MinCooldown = 15, ActiveAttr = "Crouching", Icon = "rbxassetid://77707049887484" },
            { Key = "Pray", Label = "Pray", Order = 3, CooldownKey = "PrayInterruptCooldown", Cooldown = 6, Icon = "rbxassetid://83582849559932", AnimKeys = { "PrayEnd" }, AnimIds = { "128618603028985" }, SoundKeys = { "PrayFinish" }, SoundIds = { "130422202396683" } },
        },
        Chance = {
            { Key = "CoinFlip", Label = "Flip", Order = 1, CooldownKey = "CoinFlipCooldown", Cooldown = 1.75, Icon = "rbxassetid://91225744028483", AnimKeys = { "FlipCoinHeads", "FlipCoinTails" }, AnimIds = { "128455891079960", "88851377209988" }, SoundKeys = { "FlipCoinSFX" }, SoundIds = { "75899331923838" } },
            { Key = "Shoot", Label = "Shoot", Order = 2, CooldownKey = "ShootCooldown", Cooldown = 45, Icon = "rbxassetid://78498256535383", AnimKeys = { "GunFire", "GunFail", "GunExplode" }, AnimIds = { "90499469533503", "82516682306810", "118647044497447" }, SoundKeys = { "GunFireSuccessSFX", "GunWindUpSFX", "GunFailSFX", "GunExplodeSFX" }, SoundIds = { "121120408563206", "139012439429121", "2814355346" } },
            { Key = "Reroll", Label = "Reroll", Order = 3, CooldownKey = "RerollCooldown", Cooldown = 20, Icon = "rbxassetid://80029151869083", SoundKeys = { "StatRerollSFX" }, SoundIds = { "83163547903343" } },
            { Key = "HatFix", Label = "Hat Fix", Order = 4, CooldownKey = "HatFixCooldown", Cooldown = 60, Icon = "rbxassetid://93434599531478", AnimKeys = { "HatFix" }, AnimIds = { "133461474706559" } },
        },
        Elliot = {
            { Key = "ThrowPizza", Label = "Pizza", Order = 1, CooldownKey = "ThrowPizzaCooldown", Cooldown = 30, Icon = "rbxassetid://93578432067529", AnimKeys = { "ThrowPizza" }, AnimIds = { "114155003741146" }, SoundKeys = { "PizzaThrown" }, SoundIds = { "114810361288106" } },
            { Key = "RushHour", Label = "Rush", Order = 2, CooldownKey = "RushHourCooldown", Cooldown = 30, Icon = "rbxassetid://128250550180598", AnimKeys = { "RushStartup" }, AnimIds = { "81632225069352" }, SoundKeys = { "RushHourStart" }, SoundIds = { "84766394210518" } },
        },
        Builderman = {
            { Key = "Sentry", Label = "Sentry", Order = 1, CooldownKey = "SentryDestroyedCooldown", Cooldown = 35, Icon = "rbxassetid://104441527277654", SoundKeys = { "SentryDestroyed" }, SoundIds = { "132848141808467" } },
            { Key = "Dispenser", Label = "Dispenser", Order = 2, CooldownKey = "DispenserDestroyedCooldown", Cooldown = 30, Icon = "rbxassetid://102952736333903", SoundKeys = { "DispenserDestroyed" }, SoundIds = { "81512446503819" } },
        },
        Dusekkar = {
            { Key = "SpawnProtection", Label = "Shield", Order = 1, CooldownKey = "SpawnProtectionCooldown", Cooldown = 48, StartOnAttr = "Protecting", Icon = "rbxassetid://136501603087283", AnimKeys = { "StaffStartup" }, AnimIds = { "92305864294317" }, SoundKeys = { "SpawnProtectionActivate" }, SoundIds = { "88967578065672" } },
            { Key = "PlasmaBeam", Label = "Beam", Order = 2, CooldownKey = "PlasmaBeamCooldown", Cooldown = 24, Icon = "rbxassetid://83030778673034", SoundKeys = { "PlasmaBeamShoot" }, SoundIds = { "91174954264731" } },
            { Key = "Omniscience", Label = "Omni", Order = 3, CooldownKey = "OmniscienceCooldown", Cooldown = 24, Icon = "rbxassetid://113899382879593", AnimKeys = { "Omniscience" }, AnimIds = { "121075988661148" }, SoundKeys = { "OmniscienceWindup" }, SoundIds = { "92972740317087", "98157312451933", "89954435680726" } },
        },
        Taph = {
            { Key = "Tripwire", Label = "Tripwire", Order = 1, CooldownKey = "TripwireCooldown", Cooldown = 25, ActiveAttr = "PlacingTripwire", Icon = "rbxassetid://135707604176757", AnimKeys = { "TripwirePlaceEnd" }, AnimIds = { "122093265676661" }, SoundKeys = { "TripwirePlace" }, SoundIds = { "88350655313290" } },
            { Key = "SubspaceTripmine", Label = "Mine", Order = 2, CooldownKey = "SubspaceTripmineCooldown", Cooldown = 35, Icon = "rbxassetid://89334370123950", AnimKeys = { "ThrowSubspace" }, AnimIds = { "134027914413177" }, SoundKeys = { "SubspaceToss" }, SoundIds = { "132157410727495" } },
        },
        ["007n7"] = {
            { Key = "Clone", Label = "Clone", Order = 1, CooldownKey = "CloneCooldown", Cooldown = 27, Icon = "rbxassetid://83534637834767" },
            { Key = "c00lgui", Label = "c00lgui", Order = 2, CooldownKey = "c00lguiCooldown", Cooldown = 50, Icon = "rbxassetid://89910721511648", AnimKeys = { "c00lguiStart" }, AnimIds = { "123915228705093" }, SoundKeys = { "c00lguiActivated" }, SoundIds = { "88730833027112" } },
        },
        JaneDoe = {
            { Key = "Crystal", Label = "Crystal", Order = 1, Cooldown = 16, Icon = "rbxassetid://105915329809523", AnimKeys = { "CrystalThrow" }, AnimIds = { "139929602101552" }, SoundKeys = { "CrystalFire" }, SoundIds = { "71512439901976" } },
            { Key = "Axe", Label = "Axe", Order = 2, Cooldown = 35, Icon = "rbxassetid://132860556350463", AnimKeys = { "Axe" }, AnimIds = { "111918351126361" }, SoundKeys = { "Swing" }, SoundIds = { "104632327472742" } },
        },
        JaneDoeMasked = {
            { Key = "Crystal", Label = "Crystal", Order = 1, Cooldown = 16, Icon = "rbxassetid://105915329809523", AnimKeys = { "CrystalThrow" }, AnimIds = { "139929602101552" }, SoundKeys = { "CrystalFire" }, SoundIds = { "71512439901976" } },
            { Key = "Axe", Label = "Axe", Order = 2, Cooldown = 35, Icon = "rbxassetid://132860556350463", AnimKeys = { "Axe" }, AnimIds = { "111918351126361" }, SoundKeys = { "Swing" }, SoundIds = { "104632327472742" } },
        },
        Veeronica = {
            { Key = "Vandalism", Label = "Spray", Order = 1, CooldownKey = "VandalismUsedCooldown", Cooldown = 12, Icon = "rbxassetid://99162825735363", SoundKeys = { "SprayCompleted" }, SoundIds = { "123789929735404" } },
            { Key = "Sk8", Label = "Sk8", Order = 2, CooldownKey = "Sk8CD", Cooldown = 5, ActiveAnimId = "84938340845753", Icon = "rbxassetid://113273966501923", SoundKeys = { "Sk8Stop" }, SoundIds = { "101977738852375" } },
            { Key = "ActivateBattery", Label = "Battery", Order = 4, CooldownKey = "ActivateBatteryCooldown", Cooldown = 75, Icon = "rbxassetid://111551796924061", SoundKeys = { "BatteryStart" }, SoundIds = { "131781175822305" } },
        },
        Helperbot = {
            { Key = "Pulse", Label = "Pulse", Order = 1, CooldownKey = "PulseCooldown", Cooldown = 44, Icon = "rbxassetid://127410699461731", AnimKeys = { "Pulse" }, AnimIds = { "75392643019115" }, SoundKeys = { "Pulse", "PulseWindup" }, SoundIds = { "100185762426837", "135197235575211" } },
            { Key = "Inspiration", Label = "Inspire", Order = 2, CooldownKey = "InspirationCooldown", Cooldown = 46, StartOnInspire = true, Icon = "rbxassetid://126611529586683", AnimKeys = { "Inspire" }, AnimIds = { "100477375627208" }, SoundKeys = { "Inspire", "InspireWindup" }, SoundIds = { "130600656919984", "72294388744720" } },
        },

        -- Killers (all 10 standard playable killers + masked/swift variants; M1 basic attacks omitted)
        ["1x1x1x1"] = {
            { Key = "MassInfection", Label = "Infection", Order = 1, CooldownKey = "MassInfectionCooldown", Cooldown = 15, Icon = "rbxassetid://112065267803856", AnimKeys = { "MassInfection" }, AnimIds = { "99050723653468" }, SoundKeys = { "MassInfection" }, SoundIds = { "132331977491979" } },
            { Key = "Entanglement", Label = "Entangle", Order = 2, CooldownKey = "EntanglementCooldown", Cooldown = 15, Icon = "rbxassetid://119069138923680", AnimKeys = { "Entanglement" }, AnimIds = { "133272604443790" }, SoundKeys = { "Entanglement" }, SoundIds = { "105934041806374" } },
            { Key = "UnstableEye", Label = "Eye", Order = 3, CooldownKey = "UnstableEyeCooldown", Cooldown = 25, Icon = "rbxassetid://135373963092918", AnimKeys = { "UnstableEye" }, AnimIds = { "103951585216630" }, SoundKeys = { "UnstableEye" }, SoundIds = { "91495033241141" } },
            { Key = "RejuvenateTheRotten", Label = "Minions", Order = 4, CooldownKey = "RejuvenateTheRottenCooldown", Cooldown = 30, Icon = "rbxassetid://102037518703784", AnimKeys = { "RejuvenateTheRotten" }, AnimIds = { "116996902830888" }, SoundKeys = { "RejuvenateTheRotten" }, SoundIds = { "120877949577353" } },
        },
        ["1x1x1x1Masked"] = {
            { Key = "MassInfection", Label = "Infection", Order = 1, CooldownKey = "MassInfectionCooldown", Cooldown = 15, Icon = "rbxassetid://112065267803856", AnimKeys = { "MassInfection" }, AnimIds = { "99050723653468" }, SoundKeys = { "MassInfection" }, SoundIds = { "132331977491979" } },
            { Key = "Entanglement", Label = "Entangle", Order = 2, CooldownKey = "EntanglementCooldown", Cooldown = 15, Icon = "rbxassetid://119069138923680", AnimKeys = { "Entanglement" }, AnimIds = { "133272604443790" }, SoundKeys = { "Entanglement" }, SoundIds = { "105934041806374" } },
            { Key = "UnstableEye", Label = "Eye", Order = 3, CooldownKey = "UnstableEyeCooldown", Cooldown = 25, Icon = "rbxassetid://135373963092918", AnimKeys = { "UnstableEye" }, AnimIds = { "103951585216630" }, SoundKeys = { "UnstableEye" }, SoundIds = { "91495033241141" } },
            { Key = "RejuvenateTheRotten", Label = "Minions", Order = 4, CooldownKey = "RejuvenateTheRottenCooldown", Cooldown = 30, Icon = "rbxassetid://102037518703784", AnimKeys = { "RejuvenateTheRotten" }, AnimIds = { "116996902830888" }, SoundKeys = { "RejuvenateTheRotten" }, SoundIds = { "120877949577353" } },
        },
        Slasher = {
            { Key = "Behead", Label = "Behead", Order = 1, CooldownKey = "BeheadCooldown", Cooldown = 18, EnragedCooldownKey = "EnragedBeheadCooldown", EnragedCooldown = 12, Icon = "rbxassetid://115283980500353", AnimKeys = { "Behead", "EnragedBehead" }, AnimIds = { "126355327951215" } },
            { Key = "GashingWound", Label = "Gashing", Order = 2, CooldownKey = "GashingWoundCooldown", Cooldown = 32, EnragedCooldownKey = "EnragedGashingWoundCooldown", EnragedCooldown = 24, NoResetWhileActive = true, Icon = "rbxassetid://96900331272883", AnimKeys = { "GashingWoundStart", "GashingWound" }, AnimIds = { "121086746534252", "101736016625776", "109845134167647" }, SoundKeys = { "GashingWoundSwing", "GashingWoundHit", "GashingWoundMiss" }, SoundIds = { "102228729296384", "127648610882555", "84353899757208" } },
            { Key = "RagingPace", Label = "Raging", Order = 3, CooldownKey = "RagingPaceCooldown", Cooldown = 30, SetsEnragedDuration = 14.5, Icon = "rbxassetid://86530225037587", AnimKeys = { "EnragedStart" }, AnimIds = { "85591573377728" }, SoundKeys = { "EnragedStart" }, SoundIds = { "112390922764994" } },
        },
        SlasherMasked = {
            { Key = "Behead", Label = "Behead", Order = 1, CooldownKey = "BeheadCooldown", Cooldown = 18, EnragedCooldownKey = "EnragedBeheadCooldown", EnragedCooldown = 12, Icon = "rbxassetid://115283980500353", AnimKeys = { "Behead", "EnragedBehead" }, AnimIds = { "126355327951215" } },
            { Key = "GashingWound", Label = "Gashing", Order = 2, CooldownKey = "GashingWoundCooldown", Cooldown = 32, EnragedCooldownKey = "EnragedGashingWoundCooldown", EnragedCooldown = 24, NoResetWhileActive = true, Icon = "rbxassetid://96900331272883", AnimKeys = { "GashingWoundStart", "GashingWound" }, AnimIds = { "121086746534252", "101736016625776", "109845134167647" }, SoundKeys = { "GashingWoundSwing", "GashingWoundHit", "GashingWoundMiss" }, SoundIds = { "102228729296384", "127648610882555", "84353899757208" } },
            { Key = "RagingPace", Label = "Raging", Order = 3, CooldownKey = "RagingPaceCooldown", Cooldown = 30, SetsEnragedDuration = 14.5, Icon = "rbxassetid://86530225037587", AnimKeys = { "EnragedStart" }, AnimIds = { "85591573377728" }, SoundKeys = { "EnragedStart" }, SoundIds = { "112390922764994" } },
        },
        SlasherSwift = {
            { Key = "Behead", Label = "Behead", Order = 1, CooldownKey = "BeheadCooldown", Cooldown = 9, EnragedCooldownKey = "EnragedBeheadCooldown", EnragedCooldown = 6, Icon = "rbxassetid://115283980500353", AnimKeys = { "Behead", "EnragedBehead" }, AnimIds = { "126355327951215" } },
            { Key = "GashingWound", Label = "Gashing", Order = 2, CooldownKey = "GashingWoundCooldown", Cooldown = 16, EnragedCooldownKey = "EnragedGashingWoundCooldown", EnragedCooldown = 12, NoResetWhileActive = true, Icon = "rbxassetid://96900331272883", AnimKeys = { "GashingWoundStart", "GashingWound" }, AnimIds = { "121086746534252", "101736016625776", "109845134167647" }, SoundKeys = { "GashingWoundSwing", "GashingWoundHit", "GashingWoundMiss" }, SoundIds = { "102228729296384", "127648610882555", "84353899757208" } },
            { Key = "RagingPace", Label = "Raging", Order = 3, CooldownKey = "RagingPaceCooldown", Cooldown = 15, SetsEnragedDuration = 14.5, Icon = "rbxassetid://86530225037587", AnimKeys = { "EnragedStart" }, AnimIds = { "85591573377728" }, SoundKeys = { "EnragedStart" }, SoundIds = { "112390922764994" } },
        },
        Jason = {
            { Key = "Behead", Label = "Behead", Order = 1, CooldownKey = "BeheadCooldown", Cooldown = 18.5, EnragedCooldownKey = "EnragedBeheadCooldown", EnragedCooldown = 12, Icon = "rbxassetid://83553911625628", AnimKeys = { "Behead", "EnragedBehead" }, AnimIds = { "126355327951215" } },
            { Key = "GashingWound", Label = "Gashing", Order = 2, CooldownKey = "GashingWoundCooldown", Cooldown = 40, EnragedCooldownKey = "EnragedGashingWoundCooldown", EnragedCooldown = 32, NoResetWhileActive = true, Icon = "rbxassetid://132724488499212", AnimKeys = { "GashingWoundStart", "GashingWound" }, AnimIds = { "121086746534252" }, SoundKeys = { "GashingWoundSwing" }, SoundIds = { "102228729296384" } },
            { Key = "RagingPace", Label = "Raging", Order = 3, CooldownKey = "RagingPaceCooldown", Cooldown = 30, SetsEnragedDuration = 14.5, Icon = "rbxassetid://112952508748158", AnimKeys = { "EnragedStart" }, AnimIds = { "85591573377728" }, SoundKeys = { "EnragedStart" }, SoundIds = { "112390922764994" } },
        },
        c00lkidd = {
            { Key = "CorruptNature", Label = "Corrupt", Order = 1, CooldownKey = "CorruptNatureCooldown", Cooldown = 13, Icon = "rbxassetid://81200466982776", AnimKeys = { "CorruptNature" }, AnimIds = { "18885919947" }, SoundKeys = { "CorruptThrow" }, SoundIds = { "86570181006382" } },
            { Key = "WalkspeedOverride", Label = "Walkspeed", Order = 2, CooldownKey = "WalkspeedOverrideCooldown", Cooldown = 20, ActiveAttr = "C00lkiddWSOActive", Icon = "rbxassetid://101955457812737", AnimKeys = { "WalkspeedOverrideHit", "WalkspeedOverrideMiss" }, AnimIds = { "18885937766", "18885940850" }, SoundKeys = { "WalkspeedOverrideHit", "WalkspeedOverrideTimeout" }, SoundIds = { "80919153988550", "105442738366569" } },
            { Key = "PizzaDelivery", Label = "Delivery", Order = 3, CooldownKey = "PizzaDeliveryCooldown", Cooldown = 50, Icon = "rbxassetid://105652328381208", AnimKeys = { "SummonPizzaDelivery" }, AnimIds = { "18885915433" }, SoundKeys = { "PizzaDeliveryPunchGround", "PizzaDeliveryGuySpawned" }, SoundIds = { "128307808203038", "118973549818395" } },
        },
        c00lkiddMasked = {
            { Key = "CorruptNature", Label = "Corrupt", Order = 1, CooldownKey = "CorruptNatureCooldown", Cooldown = 13, Icon = "rbxassetid://81200466982776", AnimKeys = { "CorruptNature" }, AnimIds = { "18885919947" }, SoundKeys = { "CorruptThrow" }, SoundIds = { "86570181006382" } },
            { Key = "WalkspeedOverride", Label = "Walkspeed", Order = 2, CooldownKey = "WalkspeedOverrideCooldown", Cooldown = 20, ActiveAttr = "C00lkiddWSOActive", Icon = "rbxassetid://101955457812737", AnimKeys = { "WalkspeedOverrideHit", "WalkspeedOverrideMiss" }, AnimIds = { "18885937766", "18885940850" }, SoundKeys = { "WalkspeedOverrideHit", "WalkspeedOverrideTimeout" }, SoundIds = { "80919153988550", "105442738366569" } },
            { Key = "PizzaDelivery", Label = "Delivery", Order = 3, CooldownKey = "PizzaDeliveryCooldown", Cooldown = 50, Icon = "rbxassetid://105652328381208", AnimKeys = { "SummonPizzaDelivery" }, AnimIds = { "18885915433" }, SoundKeys = { "PizzaDeliveryPunchGround", "PizzaDeliveryGuySpawned" }, SoundIds = { "128307808203038", "118973549818395" } },
        },
        JohnDoe = {
            { Key = "CorruptEnergy", Label = "Spikes", Order = 1, CooldownKey = "CorruptEnergyCD", Cooldown = 18, Icon = "rbxassetid://83849304758564", AnimKeys = { "CorruptEnergy" }, AnimIds = { "127172483138092" }, SoundKeys = { "CorruptEnergy" }, SoundIds = { "85454287620307" } },
            { Key = "DigitalFootprint", Label = "Footprint", Order = 2, CooldownKey = "DigitalFootprintCooldown", Cooldown = 3, Icon = "rbxassetid://83206360003394", AnimKeys = { "DigitalFootprint" }, AnimIds = { "86758834842420" } },
            { Key = "404Error", Label = "404 Error", Order = 3, CooldownKey = "404ErrorCooldown", Cooldown = 20, Icon = "rbxassetid://131116145215571", SoundKeys = { "404Error", "404ErrorError" }, SoundIds = { "106002371326678", "90307135163105" } },
        },
        Noli = {
            { Key = "VoidRush", Label = "Void Rush", Order = 1, CooldownKey = "VoidRushC00ldown", Cooldown = 20, ActiveAttr = "VoidRushState", ActiveAttrValues = { Charging = true, Dashing = true, Hit = true, Combo = true }, Icon = "rbxassetid://110747688363796", AnimIds = { "139321362207112", "94039555054855" }, SoundKeys = { "VoidRushCancel", "VoidRushMissCancelled", "VoidRushMissCrashed", "VoidRushMissNonChar", "VoidRushMissStunned", "VoidRushMissTimeout" }, SoundIds = { "105484443350662", "77652597584455" } },
            { Key = "Nova", Label = "Nova", Order = 2, CooldownKey = "NovaCooldown", Cooldown = 12, Icon = "rbxassetid://70669903126039", AnimKeys = { "NovaDet" }, AnimIds = { "125504560920616" }, SoundKeys = { "Nova", "NovaShatter", "NovaDefused" }, SoundIds = { "90768093259753", "135436309", "9117341652" } },
            { Key = "Observant", Label = "Observant", Order = 3, CooldownKey = "ObservantC00ldown", Cooldown = 30, CancelCooldown = 15, ActiveAnimId = "104744456957363", EndUsesCancelCooldown = true, Icon = "rbxassetid://86665948552323", AnimKeys = { "ObservantTeleport", "ObservantEnd" }, AnimIds = { "140042539182927" }, SoundKeys = { "ObservantTeleport", "ObservantGeneratorEnd" }, SoundIds = { "5066021887", "106145041472451" } },
        },
        NoliMasked = {
            { Key = "VoidRush", Label = "Void Rush", Order = 1, CooldownKey = "VoidRushC00ldown", Cooldown = 20, ActiveAttr = "VoidRushState", ActiveAttrValues = { Charging = true, Dashing = true, Hit = true, Combo = true }, Icon = "rbxassetid://110747688363796", AnimIds = { "139321362207112", "94039555054855" }, SoundKeys = { "VoidRushCancel", "VoidRushMissCancelled", "VoidRushMissCrashed", "VoidRushMissNonChar", "VoidRushMissStunned", "VoidRushMissTimeout" }, SoundIds = { "105484443350662", "77652597584455" } },
            { Key = "Nova", Label = "Nova", Order = 2, CooldownKey = "NovaCooldown", Cooldown = 12, Icon = "rbxassetid://70669903126039", AnimKeys = { "NovaDet" }, AnimIds = { "125504560920616" }, SoundKeys = { "Nova", "NovaShatter", "NovaDefused" }, SoundIds = { "90768093259753", "135436309", "9117341652" } },
            { Key = "Observant", Label = "Observant", Order = 3, CooldownKey = "ObservantC00ldown", Cooldown = 30, CancelCooldown = 15, ActiveAnimId = "104744456957363", EndUsesCancelCooldown = true, Icon = "rbxassetid://86665948552323", AnimKeys = { "ObservantTeleport", "ObservantEnd" }, AnimIds = { "140042539182927" }, SoundKeys = { "ObservantTeleport", "ObservantGeneratorEnd" }, SoundIds = { "5066021887", "106145041472451" } },
        },
        Azure = {
            { Key = "Sow", Label = "Sow", Order = 1, Cooldown = 10, Icon = "rbxassetid://109787679155717", AnimKeys = { "Sow" }, AnimIds = { "129442283793163" }, SoundKeys = { "Sow", "SowWindup" }, SoundIds = { "140309071002261", "139606598218899" } },
            { Key = "Blossom", Label = "Blossom", Order = 2, Cooldown = 8, Icon = "rbxassetid://117545955019424", AnimKeys = { "Stigmatize" }, AnimIds = { "132652818910880" }, SoundKeys = { "Blossom" }, SoundIds = { "117484512154196" } },
            { Key = "Grab", Label = "Grab", Order = 3, Cooldown = 22, CancelCooldown = 5, Icon = "rbxassetid://115907381502841", AnimKeys = { "GrabThrow", "GrabShootFailed" }, AnimIds = { "79706339461226", "97515610375937" }, SoundKeys = { "GrabThrow", "GrabPullFinished" }, SoundIds = { "114142144212583", "120320392202581" } },
            { Key = "GolemShockwave", Label = "Blooming", Order = 4, Cooldown = 7, Icon = "rbxassetid://104124585268095", AnimKeys = { "GolemShockwave" }, AnimIds = { "112214222301930" }, SoundKeys = { "Shockwave", "ShockwaveWindup" }, SoundIds = { "139316396351592", "120874226102758" } },
            { Key = "GolemFissure", Label = "Unearthing", Order = 5, Cooldown = 16, Icon = "rbxassetid://135461293091840", AnimKeys = { "GolemFissure" }, AnimIds = { "93070990592009" }, SoundKeys = { "FissureStomp", "FissureWindup" }, SoundIds = { "88448737717297", "114322994105086" } },
        },
        Nosferatu = {
            { Key = "Uppercut", Label = "Bloodhook", Order = 1, Cooldown = 24, Icon = "rbxassetid://93747578668234", AnimKeys = { "Uppercut" }, AnimIds = { "79282445348798" }, SoundKeys = { "UppercutWindup" }, SoundIds = { "120038054863702" } },
            { Key = "Spire", Label = "Cataclysm", Order = 2, Cooldown = 22, Icon = "rbxassetid://119327945150704", AnimKeys = { "SpireStart" }, AnimIds = { "72186169160926" }, SoundKeys = { "SpireStart" }, SoundIds = { "83428781642755" } },
            { Key = "Bats", Label = "Feast", Order = 3, Cooldown = 16, Icon = "rbxassetid://122139471274199", SoundKeys = { "BatsBatHit", "BatsBatMiss", "BatsGround" }, SoundIds = { "104388455240670", "105672084180163" } },
            { Key = "Ascent", Label = "Ascension", Order = 4, Cooldown = 32, NoResetWhileActive = true, Icon = "rbxassetid://87426383077507", AnimKeys = { "Ascent", "BatStart" }, AnimIds = { "97279203534534", "118826131543199" }, SoundKeys = { "AscentTransform" }, SoundIds = { "123356727212395" } },
        },
        Sixer = {
            { Key = "DemonicPursuit", Label = "Pursuit", Order = 1, Cooldown = 30, Icon = "rbxassetid://112820220795591", AnimKeys = { "DemonicPursuitLunge", "DemonicPursuitCutscene" }, AnimIds = { "139309647473555", "88567465014619", "127502467840751" }, SoundKeys = { "DemonicPursuitLunge", "DemonicPursuitHit", "DemonicPursuitCutscene" }, SoundIds = { "71834552297085", "110877859670130", "122349424375883" } },
            { Key = "InfernalCry", Label = "Cry", Order = 2, Cooldown = 20, Icon = "rbxassetid://85312426208381", AnimKeys = { "Cry" }, AnimIds = { "121808371053483" }, SoundKeys = { "CryWindup", "CryShockwave" }, SoundIds = { "131659092221462", "132684357236758" } },
            { Key = "BloodHunt", Label = "Blood Rush", Order = 3, Cooldown = 30, WorkspaceActiveAttr = "BloodHuntActive", ResetAllOnActive = true, NoCooldownOnEnd = true, Icon = "rbxassetid://90131718849060", AnimKeys = { "EcholocationActivate" }, AnimIds = { "129890247062796" }, SoundKeys = { "Echolocation" }, SoundIds = { "118238967628320" } },
        },
        SixerMasked = {
            { Key = "DemonicPursuit", Label = "Pursuit", Order = 1, Cooldown = 30, Icon = "rbxassetid://112820220795591", AnimKeys = { "DemonicPursuitLunge", "DemonicPursuitCutscene" }, AnimIds = { "139309647473555", "88567465014619", "127502467840751" }, SoundKeys = { "DemonicPursuitLunge", "DemonicPursuitHit", "DemonicPursuitCutscene" }, SoundIds = { "71834552297085", "110877859670130", "122349424375883" } },
            { Key = "InfernalCry", Label = "Cry", Order = 2, Cooldown = 20, Icon = "rbxassetid://85312426208381", AnimKeys = { "Cry" }, AnimIds = { "121808371053483" }, SoundKeys = { "CryWindup", "CryShockwave" }, SoundIds = { "131659092221462", "132684357236758" } },
            { Key = "BloodHunt", Label = "Blood Rush", Order = 3, Cooldown = 30, WorkspaceActiveAttr = "BloodHuntActive", ResetAllOnActive = true, NoCooldownOnEnd = true, Icon = "rbxassetid://90131718849060", AnimKeys = { "EcholocationActivate" }, AnimIds = { "129890247062796" }, SoundKeys = { "Echolocation" }, SoundIds = { "118238967628320" } },
        },
        Stalker = {
            { Key = "Mutilation", Label = "Mutilate", Order = 1, CooldownKey = "MutilationCooldown", Cooldown = 15, Icon = "rbxassetid://134718299576350", AnimKeys = { "MutilationWindup", "MutilationAction" }, AnimIds = { "122823619449736", "70860577375223" } },
            { Key = "WallGrab", Label = "Wall Grab", Order = 2, Cooldown = 20, CancelCooldown = 5, Icon = "rbxassetid://75187575185301", AnimKeys = { "WallLanded" }, AnimIds = { "97747248903545" } },
            { Key = "Telekinesis", Label = "Telekinesis", Order = 3, Cooldown = 18, Icon = "rbxassetid://104374509882088", SoundIds = { "92307273051031" } },
            { Key = "Nightfall", Label = "Nightfall", Order = 4, CooldownKey = "NightfallCooldown", Cooldown = 50, Icon = "rbxassetid://138235444363169", AnimKeys = { "NightfallScream" }, AnimIds = { "102891508571573" } },
            { Key = "SecondSkin", Label = "2nd Skin", Order = 5, Cooldown = 20, ActiveTimeAttr = "SecondSkinEndsAt", Icon = "rbxassetid://87451970500470" },
        },
    }

    local function getTrackedRole(model)
        if not model or not model:IsA("Model") then
            return nil
        end
        if model.Parent == SurvivorsFolder then
            return "survivor"
        end
        if model.Parent == KillersFolder then
            if model:HasTag("Hallucination") or model:GetAttribute("IsHallucination") == true then
                return nil
            end
            return "killer"
        end
        return nil
    end

    local function findParentTrackedModel(inst)
        local cur = inst
        while cur do
            local role = getTrackedRole(cur)
            if role then
                return cur, role
            end
            cur = cur.Parent
        end
        return nil, nil
    end

    local SUPPORT_SURVIVORS = {
        Builderman = true,
        Dusekkar = true,
        Elliot = true,
        Helperbot = true,
        Taph = true,
    }

    local function isSupportSurvivor(surv)
        local actor = getActorForCharacter(surv)
        if type(actor) == "table" and type(actor.Config) == "table" and type(actor.Config.Class) == "string" then
            return actor.Config.Class == "Support"
        end
        return SUPPORT_SURVIVORS[surv.Name] == true
    end

    local function collectActiveInspireZones()
        local zones = {}
        local seenHelperbots = {}

        local mapFolder = workspace:FindFirstChild("Map")
        if mapFolder then
            for _, child in ipairs(mapFolder:GetChildren()) do
                if child:IsA("BasePart")
                    and not child.Anchored
                    and string.sub(child.Name, 1, 23) == "HelperbotInspireZoneVis"
                then
                    local weld = child:FindFirstChildOfClass("Weld")
                    local part0 = weld and weld.Part0
                    local hbSurv = part0 and findParentSurvivorModel(part0) or nil
                    if hbSurv and not seenHelperbots[hbSurv] then
                        seenHelperbots[hbSurv] = true
                        local actor = getActorForCharacter(hbSurv)
                        local inspCfg = type(actor) == "table" and type(actor.Config) == "table" and actor.Config.Inspiration or nil
                        local radius = tonumber(inspCfg and inspCfg.Radius) or 16
                        local hasteLvl = tonumber(inspCfg and inspCfg.HasteStatus and inspCfg.HasteStatus[1] and inspCfg.HasteStatus[1].Level) or 5
                        local hasteDur = tonumber(inspCfg and inspCfg.HasteStatus and inspCfg.HasteStatus[1] and inspCfg.HasteStatus[1].Duration) or 2
                        table.insert(zones, {
                            Source = hbSurv,
                            Position = part0.Position,
                            Radius = radius,
                            Level = hasteLvl,
                            Duration = hasteDur,
                        })
                    end
                end
            end
        end

        for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
            if not seenHelperbots[surv] then
                local actor = getActorForCharacter(surv)
                local isHelper = surv.Name == "Helperbot" or (type(actor) == "table" and actor.ActorName == "Helperbot")
                if isHelper then
                    local hum = surv:FindFirstChildOfClass("Humanoid")
                    local root = surv:FindFirstChild("HumanoidRootPart") or surv.PrimaryPart
                    if hum and hum.Health > 0 and root and root:IsA("BasePart") then
                        local active = false
                        if type(actor) == "table" and type(actor.State) == "table" and type(actor.State.ActiveZones) == "table" then
                            if next(actor.State.ActiveZones) ~= nil then
                                active = true
                            end
                        end
                        if not active then
                            for _, desc in ipairs(surv:GetDescendants()) do
                                if desc:IsA("Sound") and desc.IsPlaying and normalizeAssetId(desc.SoundId) == "82283824877220" then
                                    active = true
                                    break
                                end
                            end
                        end
                        if active then
                            seenHelperbots[surv] = true
                            local inspCfg = type(actor) == "table" and type(actor.Config) == "table" and actor.Config.Inspiration or nil
                            local radius = tonumber(inspCfg and inspCfg.Radius) or 16
                            local hasteLvl = tonumber(inspCfg and inspCfg.HasteStatus and inspCfg.HasteStatus[1] and inspCfg.HasteStatus[1].Level) or 5
                            local hasteDur = tonumber(inspCfg and inspCfg.HasteStatus and inspCfg.HasteStatus[1] and inspCfg.HasteStatus[1].Duration) or 2
                            table.insert(zones, {
                                Source = surv,
                                Position = root.Position,
                                Radius = radius,
                                Level = hasteLvl,
                                Duration = hasteDur,
                            })
                        end
                    end
                end
            end
        end

        return zones
    end

    local function getEspParent()
        local okHui, hui = pcall(function()
            if type(gethui) == "function" then
                return gethui()
            end
            return nil
        end)
        if okHui and hui then
            return hui
        end
        local okCore, coreGui = pcall(function()
            return game:GetService("CoreGui")
        end)
        if okCore and coreGui then
            return coreGui
        end
        return LocalPlayer:FindFirstChildOfClass("PlayerGui")
    end

    local function cleanupAbilityEsp()
        local okHui, hui = pcall(function()
            if type(gethui) == "function" then
                return gethui()
            end
            return nil
        end)
        local okCore, coreGui = pcall(function()
            return game:GetService("CoreGui")
        end)
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        for _, container in ipairs({ if okHui then hui else nil, if okCore then coreGui else nil, playerGui }) do
            if container then
                for _, child in ipairs(container:GetChildren()) do
                    if child.Name == "__ForsakenToolkitAbilityEsp" then
                        pcall(function()
                            child:Destroy()
                        end)
                    end
                end
            end
        end
    end

    cleanupAbilityEsp()

    local espFolder = Instance.new("Folder")
    espFolder.Name = "__ForsakenToolkitAbilityEsp"
    local espParent = getEspParent()
    if espParent then
        espFolder.Parent = espParent
    end

    local tracked = {} -- [surv] = { Specs, Cooldowns = { [key] = { Until, Duration } }, Billboard, Container, Scale, Slots = { [key] = { Holder, Frame, Stroke, Image, Shade, Timer } } }

    local function collectAssetIds(value, out)
        if type(value) == "string" then
            local id = normalizeAssetId(value)
            if id then
                out[id] = true
            end
        elseif type(value) == "table" then
            for _, v in pairs(value) do
                collectAssetIds(v, out)
            end
        end
    end

    local baseCfgCache = {}
    local skinCfgCache = {}
    local function loadCharacterConfigs(surv, role, actorName)
        local assets = ReplicatedStorage:FindFirstChild("Assets")
        local roleFolderName = if role == "killer" then "Killers" else "Survivors"
        local baseKey = roleFolderName .. ":" .. actorName
        local baseCfg = baseCfgCache[baseKey]
        if baseCfg == nil then
            baseCfg = false
            local charFolder = assets and assets:FindFirstChild(roleFolderName)
            local charObj = charFolder and charFolder:FindFirstChild(actorName)
            local cfgMod = charObj and charObj:FindFirstChild("Config")
            if cfgMod and cfgMod:IsA("ModuleScript") then
                local ok, res = pcall(require, cfgMod)
                if ok and type(res) == "table" then
                    baseCfg = res
                end
            end
            baseCfgCache[baseKey] = baseCfg
        end

        local skinName = surv:GetAttribute("SkinName")
        local skinCfg = false
        if type(skinName) == "string" and skinName ~= "" then
            local skinKey = baseKey .. ":" .. skinName
            skinCfg = skinCfgCache[skinKey]
            if skinCfg == nil then
                skinCfg = false
                local skinsRoot = assets and assets:FindFirstChild("Skins")
                local roleSkins = skinsRoot and skinsRoot:FindFirstChild(roleFolderName)
                local actorSkins = roleSkins and roleSkins:FindFirstChild(actorName)
                local skinObj = actorSkins and actorSkins:FindFirstChild(skinName)
                local cfgMod = skinObj and skinObj:FindFirstChild("Config")
                if cfgMod and cfgMod:IsA("ModuleScript") then
                    local ok, res = pcall(require, cfgMod)
                    if ok and type(res) == "table" then
                        skinCfg = res
                    end
                end
                skinCfgCache[skinKey] = skinCfg
            end
        end

        return (if baseCfg ~= false then baseCfg else nil), (if skinCfg ~= false then skinCfg else nil), skinName
    end

    local function resolveSpecsForSurvivor(surv)
        local actor = getActorForCharacter(surv)
        local role = getTrackedRole(surv)
        local actorName = (type(actor) == "table" and type(actor.ActorName) == "string" and actor.ActorName) or surv.Name
        local baseList = ABILITY_CATALOG[actorName]
        if not baseList then
            return nil
        end

        local actorCfg = type(actor) == "table" and type(actor.Config) == "table" and actor.Config or nil
        local baseCfg, skinCfg, skinName = loadCharacterConfigs(surv, role, actorName)
        local cfgList = {}
        if actorCfg then table.insert(cfgList, actorCfg) end
        if baseCfg and baseCfg ~= actorCfg then table.insert(cfgList, baseCfg) end
        if skinCfg and skinCfg ~= actorCfg then table.insert(cfgList, skinCfg) end
        local primaryCfg = actorCfg or baseCfg
        local behAb = type(actor) == "table" and type(actor.Behavior) == "table" and type(actor.Behavior.Abilities) == "table" and actor.Behavior.Abilities or nil

        -- Collect skin-aware special anim/sound maps for non-catalog events (BlockSuccess, Slash exit, Grab windup/shoot/end, Observant cancel, Execution)
        local specialAnims = { SlashExit = {}, GrabShoot = {}, GrabWindup = {}, ObservantLoop = {}, Execution = {} }
        local specialSounds = { BlockSuccess = {}, GrabShoot = {}, GrabEnd = {}, ObservantOff = {}, BloodOrbCollect = {} }
        for _, c in ipairs(cfgList) do
            if type(c.Animations) == "table" then
                collectAssetIds(c.Animations.Slash, specialAnims.SlashExit)
                collectAssetIds(c.Animations.EnragedSlash, specialAnims.SlashExit)
                collectAssetIds(c.Animations.GrabShoot, specialAnims.GrabShoot)
                collectAssetIds(c.Animations.GrabWindup, specialAnims.GrabWindup)
                collectAssetIds(c.Animations.GrabWindupIdle, specialAnims.GrabWindup)
                collectAssetIds(c.Animations.ObservantLoop, specialAnims.ObservantLoop)
                collectAssetIds(c.Animations.Execution, specialAnims.Execution)
            end
            if type(c.Sounds) == "table" then
                collectAssetIds(c.Sounds.BlockSuccess, specialSounds.BlockSuccess)
                collectAssetIds(c.Sounds.GrabShoot, specialSounds.GrabShoot)
                collectAssetIds(c.Sounds.GrabEnd, specialSounds.GrabEnd)
                collectAssetIds(c.Sounds.ObservantOff, specialSounds.ObservantOff)
                collectAssetIds(c.Sounds.BloodOrbCollect, specialSounds.BloodOrbCollect)
            end
        end

        local resolved = {}
        for _, spec in ipairs(baseList) do
            local abCfg = behAb and behAb[spec.Key] or nil
            local icon = (type(abCfg) == "table" and type(abCfg.Icon) == "string" and abCfg.Icon ~= "" and abCfg.Icon) or spec.Icon
            local behCd = (type(abCfg) == "table" and type(abCfg.Cooldown) == "number" and abCfg.Cooldown > 1.5 and abCfg.Cooldown) or nil
            local cd = (primaryCfg and spec.CooldownKey and tonumber(primaryCfg[spec.CooldownKey])) or behCd or spec.Cooldown
            local animMap = {}
            local soundMap = {}
            local animKeySet = {}
            local soundKeySet = {}

            for _, aid in ipairs(spec.AnimIds or {}) do
                animMap[aid] = true
            end
            for _, sid in ipairs(spec.SoundIds or {}) do
                soundMap[sid] = true
            end
            for _, ak in ipairs(spec.AnimKeys or {}) do
                animKeySet[ak] = true
                for _, c in ipairs(cfgList) do
                    if type(c.Animations) == "table" then
                        collectAssetIds(c.Animations[ak], animMap)
                    end
                end
            end
            for _, sk in ipairs(spec.SoundKeys or {}) do
                soundKeySet[sk] = true
                for _, c in ipairs(cfgList) do
                    if type(c.Sounds) == "table" then
                        collectAssetIds(c.Sounds[sk], soundMap)
                    end
                end
            end

            local minCd = (primaryCfg and spec.MinCooldownKey and tonumber(primaryCfg[spec.MinCooldownKey])) or spec.MinCooldown
            local enragedCd = (primaryCfg and spec.EnragedCooldownKey and tonumber(primaryCfg[spec.EnragedCooldownKey])) or spec.EnragedCooldown

            table.insert(resolved, {
                Key = spec.Key,
                Label = spec.Label or spec.Key,
                Order = spec.Order,
                Cooldown = cd,
                MinCooldown = minCd,
                EnragedCooldown = enragedCd,
                CancelCooldown = spec.CancelCooldown,
                EndUsesCancelCooldown = spec.EndUsesCancelCooldown,
                NoResetWhileActive = spec.NoResetWhileActive,
                ActiveAttr = spec.ActiveAttr,
                ActiveAttrValues = spec.ActiveAttrValues,
                ActiveTimeAttr = spec.ActiveTimeAttr,
                ActiveSpeedMult = spec.ActiveSpeedMult,
                ActiveAnimId = spec.ActiveAnimId,
                ActiveInspire = spec.ActiveInspire,
                StartOnAttr = spec.StartOnAttr,
                StartOnInspire = spec.StartOnInspire,
                SetsEnragedDuration = spec.SetsEnragedDuration,
                WorkspaceActiveAttr = spec.WorkspaceActiveAttr,
                ResetAllOnActive = spec.ResetAllOnActive,
                NoCooldownOnEnd = spec.NoCooldownOnEnd,
                Icon = icon,
                AnimMap = animMap,
                SoundMap = soundMap,
                AnimKeys = animKeySet,
                SoundKeys = soundKeySet,
            })
        end
        return resolved, specialAnims, specialSounds, skinName
    end

    local function removeEspEntry(surv)
        local st = tracked[surv]
        if st then
            if st.Billboard then
                pcall(function()
                    st.Billboard:Destroy()
                end)
            end
            tracked[surv] = nil
        end
    end

    local function ensureEspEntry(surv)
        local role = getTrackedRole(surv)
        if not role then
            return nil
        end
        local st = tracked[surv]
        if not st then
            local specs, specialAnims, specialSounds, skinName = resolveSpecsForSurvivor(surv)
            if not specs then
                return nil
            end
            st = {
                Role = role,
                Specs = specs,
                SpecialAnims = specialAnims,
                SpecialSounds = specialSounds,
                SkinName = skinName,
                Cooldowns = {},
                ActiveStates = {},
                Slots = {},
            }
            tracked[surv] = st
        else
            st.Role = role
            local curSkin = surv:GetAttribute("SkinName")
            if not next(st.Specs) or curSkin ~= st.SkinName then
                local specs, specialAnims, specialSounds, skinName = resolveSpecsForSurvivor(surv)
                if specs then
                    st.Specs = specs
                    st.SpecialAnims = specialAnims
                    st.SpecialSounds = specialSounds
                    st.SkinName = skinName
                end
            end
        end

        local root = surv:FindFirstChild("HumanoidRootPart") or surv:FindFirstChild("Head")
        if not root or not root:IsA("BasePart") then
            return st
        end

        if st.Billboard and st.Billboard.Parent == espFolder and st.Billboard.Adornee == root then
            return st
        end
        if st.Billboard then
            pcall(function()
                st.Billboard:Destroy()
            end)
            st.Billboard = nil
            st.Slots = {}
        end

        local bb = Instance.new("BillboardGui")
        bb.Name = "AbilityEsp_" .. surv.Name
        bb.Adornee = root
        bb.Size = UDim2.fromOffset(300, 72)
        bb.SizeOffset = Vector2.new(0, 0.5)
        bb.StudsOffsetWorldSpace = Vector3.new(0, 4.0, 0)
        bb.StudsOffset = Vector3.zero
        bb.AlwaysOnTop = true
        bb.MaxDistance = math.clamp(tonumber(Settings.AbilityEspMaxDistance) or 180, 25, 300)
        bb.ResetOnSpawn = false
        bb.Enabled = false

        local container = Instance.new("Frame")
        container.Name = "MainContainer"
        container.AnchorPoint = Vector2.new(0.5, 1)
        container.Position = UDim2.fromScale(0.5, 1)
        container.Size = UDim2.fromOffset(300, 72)
        container.BackgroundTransparency = 1
        container.Parent = bb

        local uiScale = Instance.new("UIScale")
        uiScale.Name = "DistanceScale"
        uiScale.Scale = 1
        uiScale.Parent = container

        local layout = Instance.new("UIListLayout")
        layout.FillDirection = Enum.FillDirection.Horizontal
        layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Padding = UDim.new(0, 8)
        layout.Parent = container

        for _, spec in ipairs(st.Specs) do
            local holder = Instance.new("Frame")
            holder.Name = spec.Key
            holder.LayoutOrder = spec.Order
            holder.Size = UDim2.fromOffset(52, 52)
            holder.BackgroundTransparency = 1
            holder.Visible = false
            holder.Parent = container

            local frame = Instance.new("Frame")
            frame.Name = "IconFrame"
            frame.Size = UDim2.fromScale(1, 1)
            frame.BackgroundColor3 = Color3.fromRGB(24, 26, 34)
            frame.BackgroundTransparency = 0.35
            frame.BorderSizePixel = 0
            frame.Parent = holder

            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 10)
            corner.Parent = frame

            local stroke = Instance.new("UIStroke")
            stroke.Name = "IconStroke"
            stroke.Thickness = 1.3
            stroke.Transparency = 0.2
            stroke.Color = Color3.fromRGB(120, 125, 135)
            stroke.Parent = frame

            local img = Instance.new("ImageLabel")
            img.Name = "IconImage"
            img.Position = UDim2.fromOffset(2, 2)
            img.Size = UDim2.new(1, -4, 1, -4)
            img.BackgroundTransparency = 1
            img.ScaleType = Enum.ScaleType.Stretch
            img.Image = spec.Icon
            img.ImageColor3 = Color3.fromRGB(255, 255, 255)
            img.Parent = frame

            local imgCorner = Instance.new("UICorner")
            imgCorner.CornerRadius = UDim.new(0, 9)
            imgCorner.Parent = img

            local nameLabel = Instance.new("TextLabel")
            nameLabel.Name = "NameLabel"
            nameLabel.AnchorPoint = Vector2.new(0.5, 0)
            nameLabel.Position = UDim2.new(0.5, 0, 0, -2)
            nameLabel.Size = UDim2.new(1, 24, 0, 17)
            nameLabel.BackgroundTransparency = 1
            nameLabel.Font = Enum.Font.GothamBold
            nameLabel.TextScaled = false
            nameLabel.TextSize = math.max(1, math.clamp(math.round(tonumber(Settings.AbilityEspNameSize) or 16), 0, 72))
            nameLabel.TextYAlignment = Enum.TextYAlignment.Top
            nameLabel.TextColor3 = gwHud.colorToColor3(Settings.AbilityEspNameColor, { R = 115, G = 235, B = 255 })
            nameLabel.Text = spec.Label or spec.Key
            nameLabel.ZIndex = 3
            nameLabel.Parent = frame

            local nameStroke = Instance.new("UIStroke")
            nameStroke.Thickness = 1.8
            nameStroke.Color = Color3.fromRGB(0, 0, 0)
            nameStroke.Transparency = 0.05
            nameStroke.Parent = nameLabel

            local timer = Instance.new("TextLabel")
            timer.Name = "Timer"
            timer.AnchorPoint = Vector2.new(0.5, 1)
            timer.Position = UDim2.new(0.5, 0, 1, -1)
            timer.Size = UDim2.new(1, 6, 0, 16)
            timer.BackgroundTransparency = 1
            timer.Font = Enum.Font.GothamBold
            timer.TextScaled = false
            timer.TextSize = math.max(1, math.clamp(math.round(tonumber(Settings.AbilityEspTimerSize) or 18), 0, 72))
            timer.TextYAlignment = Enum.TextYAlignment.Bottom
            timer.TextColor3 = gwHud.colorToColor3(Settings.AbilityEspTimerColor, { R = 255, G = 224, B = 90 })
            timer.Text = ""
            timer.ZIndex = 3
            timer.Parent = frame

            local timerStroke = Instance.new("UIStroke")
            timerStroke.Thickness = 1.6
            timerStroke.Color = Color3.fromRGB(0, 0, 0)
            timerStroke.Transparency = 0.05
            timerStroke.Parent = timer

            st.Slots[spec.Key] = {
                Holder = holder,
                Frame = frame,
                Stroke = stroke,
                Image = img,
                NameLabel = nameLabel,
                Timer = timer,
            }
        end

        bb.Parent = espFolder
        st.Billboard = bb
        st.Container = container
        st.Layout = layout
        st.Scale = uiScale
        return st
    end

    local function hasActiveRagingPaceVfx(model)
        if not model then
            return false
        end
        for _, desc in ipairs(model:GetDescendants()) do
            if desc.Name == "RagingPace" then
                if (desc:IsA("ParticleEmitter") or desc:IsA("Beam") or desc:IsA("Light") or desc:IsA("Trail")) and desc.Enabled then
                    return true
                end
            end
        end
        return false
    end

    local function triggerAbilityCooldown(surv, spec, timeOffset, overrideCooldown)
        local st = ensureEspEntry(surv)
        if not st or not spec then
            return
        end
        local now = os.clock()
        local existing = st.Cooldowns[spec.Key]
        if spec.NoResetWhileActive and existing and existing.Remaining > 0.5 then
            return
        end
        local baseCd = tonumber(overrideCooldown) or spec.Cooldown
        if not overrideCooldown and spec.EnragedCooldown and ((st.EnragedUntil and now <= st.EnragedUntil) or st.IsEnraged or hasActiveRagingPaceVfx(surv)) then
            baseCd = spec.EnragedCooldown
            st.EnragedUntil = nil
            st.IsEnraged = false
        end
        if spec.SetsEnragedDuration then
            st.EnragedUntil = now + spec.SetsEnragedDuration
            st.EnragedStartedAt = now
        end
        if spec.Key == "Punch" then
            st.GuestLastPunchAt = now
        elseif spec.Key == "Observant" and not overrideCooldown then
            st.NoliObsTeleportAt = now
        end
        local offset = math.clamp(tonumber(timeOffset) or 0, 0, math.max(baseCd - 0.5, 0))
        if existing and not overrideCooldown and existing.Remaining > (existing.Duration - 1.5) then
            return
        end
        st.Cooldowns[spec.Key] = {
            Duration = baseCd,
            Remaining = math.max(0, baseCd - offset),
            StartedAt = now - offset,
        }
    end

    local function findSpecByKey(st, key)
        if not st or not st.Specs then
            return nil
        end
        for _, spec in ipairs(st.Specs) do
            if spec.Key == key then
                return spec
            end
        end
        return nil
    end

    local function isSixerInBloodHunt(killer, st, now)
        if workspace:GetAttribute("BloodHuntActive") == true then
            return true
        end
        if killer and killer:GetAttribute("BloodHuntActive") == true then
            return true
        end
        local timer = killer and tonumber(killer:GetAttribute("BloodHuntTimer"))
        if timer and timer > 0 then
            return true
        end
        if st and st.LastBloodHuntAt and ((now or os.clock()) - st.LastBloodHuntAt) <= 2.5 then
            return true
        end
        return false
    end

    local function resetAllSixerCooldowns()
        local now = os.clock()
        for killer, st in pairs(tracked) do
            if st.Role == "killer" and killer.Parent == KillersFolder and findSpecByKey(st, "DemonicPursuit") then
                if isSixerInBloodHunt(killer, st, now) then
                    st.Cooldowns = {}
                end
            end
        end
    end

    local function popUnexpiredCredit(list, now, maxAge)
        if not list then
            return false
        end
        while #list > 0 do
            local ts = table.remove(list, 1)
            if (now - ts) <= maxAge then
                return true
            end
        end
        return false
    end

    local function reduceSixerCooldowns(killer, amount, source)
        local st = tracked[killer]
        if not st or not st.Cooldowns then
            return
        end
        local now = os.clock()
        st.OrbSoundCredits = st.OrbSoundCredits or {}
        st.OrbTagCredits = st.OrbTagCredits or {}

        -- Bidirectional token-pairing between BloodOrbCollect sound and <Username>BloodOrb removal:
        -- prevents double-counting (-6s) in EITHER order while keeping simultaneous multi-orb pickups exact (-3s each)
        if source == "sound" then
            if popUnexpiredCredit(st.OrbTagCredits, now, 0.85) then
                return
            end
            table.insert(st.OrbSoundCredits, now)
        elseif source == "orb" then
            if popUnexpiredCredit(st.OrbSoundCredits, now, 0.85) then
                return
            end
            table.insert(st.OrbTagCredits, now)
        end

        local actor = getActorForCharacter(killer)
        local cfgRed = type(actor) == "table" and type(actor.Config) == "table" and tonumber(actor.Config.BloodOrbCooldownReduction)
        local reduction = tonumber(amount) or cfgRed or 3
        for abKey, cd in pairs(st.Cooldowns) do
            cd.Remaining = cd.Remaining - reduction
            if cd.Remaining <= 0 then
                st.Cooldowns[abKey] = nil
            end
        end
    end

    local function isBuildermanCurrentlyConstructing(surv, st)
        if not surv then
            return false
        end
        if st and st.BuildermanConstructingAt and (os.clock() - st.BuildermanConstructingAt) <= 1.8 then
            return true
        end
        local hum = surv:FindFirstChildOfClass("Humanoid")
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        if animator then
            for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                if tr.IsPlaying and tr.Animation then
                    local aid = normalizeAssetId(tr.Animation.AnimationId)
                    if aid == "135478644516351" or aid == "90772467802274" or aid == "114628603927215" then
                        return true
                    end
                end
            end
        end
        return false
    end

    local function isSpecCurrentlyActive(surv, spec)
        if spec.ActiveAttr then
            local v = surv:GetAttribute(spec.ActiveAttr)
            if spec.ActiveAttrValues then
                if v ~= nil and spec.ActiveAttrValues[v] == true then
                    return true
                end
            elseif v ~= nil and v ~= false then
                return true
            end
        end
        if spec.ActiveTimeAttr then
            local v = tonumber(surv:GetAttribute(spec.ActiveTimeAttr))
            if v and v > workspace:GetServerTimeNow() then
                return true
            end
        end
        if spec.ActiveSpeedMult then
            local sm = surv:FindFirstChild("SpeedMultipliers")
            if sm and sm:FindFirstChild(spec.ActiveSpeedMult) then
                return true
            end
        end
        if spec.WorkspaceActiveAttr then
            local v = workspace:GetAttribute(spec.WorkspaceActiveAttr)
            if v ~= nil and v ~= false then
                return true
            end
        end
        return false
    end

    local function checkAnimTrackForEsp(surv, track)
        if not surv or not track or not track.IsPlaying then
            return
        end
        local st = ensureEspEntry(surv)
        if not st then
            return
        end
        local now = os.clock()
        local anim = track.Animation
        local animId = anim and normalizeAssetId(anim.AnimationId) or nil
        local tName = (anim and anim.Name ~= "" and anim.Name) or track.Name

        -- Builderman: remember when constructing so replacing an existing building doesn't fake a Killer-destroy cooldown
        if animId == "135478644516351" or animId == "90772467802274" or animId == "114628603927215"
            or tName == "ConstructStart" or tName == "ConstructLoop" or tName == "PutDown" then
            st.BuildermanConstructingAt = now
        end

        -- Veeronica: remember manual graffiti wipe so self-removal isn't treated as Killer destruction
        if animId == "98708147177657" or tName == "CanWipe" then
            st.VeeronicaWipingAt = now
        end

        -- Sixer: Execution animation during Blood Hunt resets all cooldowns immediately
        local execMap = st.SpecialAnims and st.SpecialAnims.Execution
        if st.Role == "killer" and findSpecByKey(st, "DemonicPursuit")
            and ((animId and execMap and execMap[animId]) or string.find(tName, "Execution", 1, true) ~= nil)
            and isSixerInBloodHunt(surv, st, now) then
            st.Cooldowns = {}
        end

        -- Slasher / Jason: basic M1 Slash exits Raging Pace Enraged state (supports skin overrides)
        local slashExitMap = st.SpecialAnims and st.SpecialAnims.SlashExit
        if (animId == "126830014841198" or (animId and slashExitMap and slashExitMap[animId]) or tName == "Slash" or tName == "EnragedSlash")
            and st.EnragedUntil and now <= st.EnragedUntil
            and (not st.EnragedStartedAt or (now - st.EnragedStartedAt) >= 0.25) then
            st.EnragedUntil = nil
            st.IsEnraged = false
        end

        -- Azure Grab: track windup vs shot so cancelling starts 5s cooldown
        local grabWindupMap = st.SpecialAnims and st.SpecialAnims.GrabWindup
        local grabShootMap = st.SpecialAnims and st.SpecialAnims.GrabShoot
        if animId == "130164726362915" or animId == "106779785928420" or (animId and grabWindupMap and grabWindupMap[animId]) or tName == "GrabWindup" or tName == "GrabWindupIdle" then
            st.AzureGrabAiming = true
        elseif animId == "136579150929627" or (animId and grabShootMap and grabShootMap[animId]) or tName == "GrabShoot" then
            st.AzureGrabShotAt = now
            st.AzureGrabAiming = false
        end

        -- Stalker Wall Grab: WallDrop / CeilingToGround = cancel (5s), WallLanded = full slam (20s)
        if animId == "84489559656698" or animId == "116215454564108" or tName == "WallDrop" or tName == "CeilingToGround" then
            local wgSpec = findSpecByKey(st, "WallGrab")
            if wgSpec then
                triggerAbilityCooldown(surv, wgSpec, track.TimePosition, wgSpec.CancelCooldown or 5)
            end
            return
        end

        for _, spec in ipairs(st.Specs) do
            if (animId and spec.AnimMap[animId]) or (tName ~= "" and spec.AnimKeys[tName]) then
                if not isSpecCurrentlyActive(surv, spec) then
                    triggerAbilityCooldown(surv, spec, track.TimePosition)
                end
                break
            end
        end
    end

    local function checkSoundForEsp(surv, sound)
        if not surv or not sound or not sound:IsA("Sound") or not sound.IsPlaying or sound.TimePosition > 2.5 then
            return
        end
        local st = ensureEspEntry(surv)
        if not st then
            return
        end
        local now = os.clock()
        local sid = normalizeAssetId(sound.SoundId)
        local sName = sound.Name

        -- Guest 1337: successful Basic Attack Block resets Punch cooldown immediately (supports skin overrides)
        local blockSuccessMap = st.SpecialSounds and st.SpecialSounds.BlockSuccess
        if sid == "132298811847315" or (sid and blockSuccessMap and blockSuccessMap[sid]) or sName == "BlockSuccess" then
            if not st.GuestLastPunchAt or (now - st.GuestLastPunchAt) > 0.6 then
                st.Cooldowns["Punch"] = nil
            end
            return
        end

        -- Noli Observant cancel (ObservantOff) = 15s cooldown (teleport = 30s)
        local obsOffMap = st.SpecialSounds and st.SpecialSounds.ObservantOff
        if sid == "9125639499" or (sid and obsOffMap and obsOffMap[sid]) or sName == "ObservantOff" then
            local obsSpec = findSpecByKey(st, "Observant")
            if obsSpec and (not st.NoliObsTeleportAt or (now - st.NoliObsTeleportAt) > 1.5) then
                triggerAbilityCooldown(surv, obsSpec, sound.TimePosition, obsSpec.CancelCooldown or 15)
            end
            return
        end

        -- Sixer: collecting a Blood Orb reduces active cooldowns by 3s (dedupe Played+IsPlaying on same Sound instance)
        local orbSndMap = st.SpecialSounds and st.SpecialSounds.BloodOrbCollect
        if sid == "7837536770" or (sid and orbSndMap and orbSndMap[sid]) or sName == "BloodOrbCollect" then
            local prevAt = tonumber(sound:GetAttribute("__FT_OrbCountedAt"))
            if not prevAt or (now - prevAt) > 0.25 then
                sound:SetAttribute("__FT_OrbCountedAt", now)
                reduceSixerCooldowns(surv, nil, "sound")
            end
            return
        end

        -- Builderman: ignore destroy sounds while Builderman is constructing/replacing his own building
        if (sid == "132848141808467" or sid == "81512446503819" or sName == "SentryDestroyed" or sName == "DispenserDestroyed")
            and isBuildermanCurrentlyConstructing(surv, st) then
            return
        end

        -- Azure Grab: track shot vs GrabEnd (22s if shot, 5s if cancelled)
        local grabShootSnd = st.SpecialSounds and st.SpecialSounds.GrabShoot
        local grabEndSnd = st.SpecialSounds and st.SpecialSounds.GrabEnd
        if sid == "114197340546482" or (sid and grabShootSnd and grabShootSnd[sid]) or sName == "GrabShoot" then
            st.AzureGrabShotAt = now
            st.AzureGrabAiming = false
        elseif sid == "97568182472477" or (sid and grabEndSnd and grabEndSnd[sid]) or sName == "GrabEnd" then
            local grabSpec = findSpecByKey(st, "Grab")
            if grabSpec then
                local wasShot = st.AzureGrabShotAt ~= nil and (now - st.AzureGrabShotAt) <= 10
                st.AzureGrabShotAt = nil
                st.AzureGrabAiming = false
                triggerAbilityCooldown(surv, grabSpec, sound.TimePosition, if wasShot then grabSpec.Cooldown else (grabSpec.CancelCooldown or 5))
            end
            return
        end

        -- Veeronica Vandalism: destroyed Graffiti puts Vandalism on 10s cooldown
        if sid == "75290070142856" or sid == "154146535" or sName == "SprayDestroyed" or sName == "VandalismZoneDestroyed" then
            local vandSpec = findSpecByKey(st, "Vandalism")
            if vandSpec then
                triggerAbilityCooldown(surv, vandSpec, sound.TimePosition, 10)
            end
            return
        end

        for _, spec in ipairs(st.Specs) do
            if (sid and spec.SoundMap[sid]) or spec.SoundKeys[sName] then
                if not isSpecCurrentlyActive(surv, spec) then
                    triggerAbilityCooldown(surv, spec, sound.TimePosition)
                end
                break
            end
        end
    end

    local function wireEspAnimator(surv, animator)
        if not surv or not animator or not animator:IsA("Animator") then
            return
        end
        if animator:GetAttribute("__FT_EspAnimGen") == executionGeneration then
            return
        end
        animator:SetAttribute("__FT_EspAnimGen", executionGeneration)
        ToolkitState.connect(animator.AnimationPlayed, function(track)
            if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded or Settings.AbilityEspEnabled == false then
                return
            end
            checkAnimTrackForEsp(surv, track)
        end)
        for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
            checkAnimTrackForEsp(surv, tr)
        end
    end

    local function wireEspSound(sound)
        if not sound or not sound:IsA("Sound") or sound:GetAttribute("__FT_EspSoundGen") == executionGeneration then
            return
        end
        sound:SetAttribute("__FT_EspSoundGen", executionGeneration)
        local function onSound()
            if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded or Settings.AbilityEspEnabled == false then
                return
            end
            local surv = findParentTrackedModel(sound)
            if surv then
                checkSoundForEsp(surv, sound)
            end
        end
        ToolkitState.connect(sound.Played, onSound)
        ToolkitState.connect(sound:GetPropertyChangedSignal("IsPlaying"), onSound)
        if sound.IsPlaying then
            onSound()
        end
    end

    local function syncNoobSlateskinState(surv)
        local st = tracked[surv]
        if not st then
            return
        end
        local slateSpec = findSpecByKey(st, "SlateskinPotion")
        if not slateSpec then
            return
        end
        local isSlateActive = surv:GetAttribute("FootstepOverride") == "SlateskinFootsteps"
        if not isSlateActive then
            for _, desc in ipairs(surv:GetDescendants()) do
                if desc:IsA("Sound") and desc.IsPlaying and normalizeAssetId(desc.SoundId) == "83151166587315" then
                    isSlateActive = true
                    break
                end
            end
        end
        if isSlateActive then
            st.SlateskinWasActive = true
            st.Cooldowns["SlateskinPotion"] = nil
        elseif st.SlateskinWasActive then
            st.SlateskinWasActive = false
            triggerAbilityCooldown(surv, slateSpec, 0)
        end
    end

    -- Sync state-based abilities (start-triggered: Shield, Inspire; end-triggered: VoidRush, WalkspeedOverride, Crouch, Tripwire, SecondSkin, Sk8, Observant, BloodHunt reset, Azure Grab cancel)
    local function syncActiveStateAbilities(surv, st, now, activeInspireSources)
        if not st or not st.Specs then
            return
        end
        st.ActiveStates = st.ActiveStates or {}
        st.StartStates = st.StartStates or {}

        local hum = surv:FindFirstChildOfClass("Humanoid")
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        local playingAnimIds = nil
        local function getPlayingAnimIds()
            if playingAnimIds then
                return playingAnimIds
            end
            playingAnimIds = {}
            if animator then
                for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                    if tr.IsPlaying and tr.Animation then
                        local aid = normalizeAssetId(tr.Animation.AnimationId)
                        if aid then
                            playingAnimIds[aid] = true
                        end
                    end
                end
            end
            return playingAnimIds
        end

        -- Slasher / Jason: VFX backup for RagingPace (works across all 62+ skins even if EnragedStart anim/sound is custom)
        local rpSpec = findSpecByKey(st, "RagingPace")
        if rpSpec then
            local vfxOn = hasActiveRagingPaceVfx(surv)
            if vfxOn then
                if not st.RagingPaceVfxActive then
                    st.RagingPaceVfxActive = true
                    triggerAbilityCooldown(surv, rpSpec, 0)
                end
                st.IsEnraged = true
                st.EnragedUntil = math.max(st.EnragedUntil or 0, now + 0.6)
            elseif st.RagingPaceVfxActive then
                st.RagingPaceVfxActive = false
                st.IsEnraged = false
            end
        end

        -- Sixer Blood Hunt live state & timer jump detection (+15s on kill resets all cooldowns)
        if st.Role == "killer" and findSpecByKey(st, "DemonicPursuit") then
            local bhTimer = tonumber(surv:GetAttribute("BloodHuntTimer"))
            local bhDur = tonumber(surv:GetAttribute("BloodHuntDuration"))
            local bhNow = workspace:GetAttribute("BloodHuntActive") == true
                or surv:GetAttribute("BloodHuntActive") == true
                or (bhTimer ~= nil and bhTimer > 0)
            if bhNow then
                st.LastBloodHuntAt = now
                if bhTimer and st.LastBloodHuntTimer and (bhTimer - st.LastBloodHuntTimer) > 1.5 then
                    st.Cooldowns = {}
                elseif bhDur and st.LastBloodHuntDur and (bhDur - st.LastBloodHuntDur) > 1.5 then
                    st.Cooldowns = {}
                end
            end
            st.LastBloodHuntTimer = bhTimer
            st.LastBloodHuntDur = bhDur
        end

        -- Sixer Blood Hunt kill detection: if a survivor's health hits 0 during Blood Hunt, reset all Sixer cooldowns
        if st.Role == "survivor" and hum then
            if hum.Health <= 0 then
                if not st.CountedDeadForBloodHunt then
                    st.CountedDeadForBloodHunt = true
                    resetAllSixerCooldowns()
                end
            else
                st.CountedDeadForBloodHunt = false
            end
        end

        -- Azure Grab aim-cancel fallback: if GrabWindup/GrabWindupIdle stops without GrabShoot, start 5s cancel cooldown
        if st.AzureGrabAiming then
            local anims = getPlayingAnimIds()
            local grabWindupMap = st.SpecialAnims and st.SpecialAnims.GrabWindup
            local stillAiming = anims["130164726362915"] or anims["106779785928420"]
            if not stillAiming and grabWindupMap then
                for aid in pairs(grabWindupMap) do
                    if anims[aid] then
                        stillAiming = true
                        break
                    end
                end
            end
            if not stillAiming then
                st.AzureGrabAiming = false
                local wasShot = st.AzureGrabShotAt ~= nil and (now - st.AzureGrabShotAt) <= 1.5
                if not wasShot and not st.Cooldowns["Grab"] then
                    local grabSpec = findSpecByKey(st, "Grab")
                    if grabSpec then
                        triggerAbilityCooldown(surv, grabSpec, 0, grabSpec.CancelCooldown or 5)
                    end
                end
            end
        end

        for _, spec in ipairs(st.Specs) do
            -- Start-triggered state watches (Dusekkar Shield, Helperbot Inspire)
            if spec.StartOnAttr then
                local v = surv:GetAttribute(spec.StartOnAttr)
                local activeNow = (v ~= nil and v ~= false)
                if activeNow and not st.StartStates[spec.Key] then
                    st.StartStates[spec.Key] = true
                    triggerAbilityCooldown(surv, spec, 0)
                elseif not activeNow then
                    st.StartStates[spec.Key] = nil
                end
            end
            if spec.StartOnInspire then
                local activeNow = activeInspireSources ~= nil and activeInspireSources[surv] == true
                if activeNow and not st.StartStates[spec.Key] then
                    st.StartStates[spec.Key] = true
                    triggerAbilityCooldown(surv, spec, 0)
                elseif not activeNow then
                    st.StartStates[spec.Key] = nil
                end
            end

            -- End-triggered / reset state watches
            local hasStateRule = spec.ActiveAttr ~= nil
                or spec.ActiveTimeAttr ~= nil
                or spec.ActiveSpeedMult ~= nil
                or spec.ActiveAnimId ~= nil
                or spec.ActiveInspire == true
                or spec.WorkspaceActiveAttr ~= nil

            if hasStateRule then
                local isActive = isSpecCurrentlyActive(surv, spec)
                if not isActive and spec.ActiveInspire and activeInspireSources and activeInspireSources[surv] then
                    isActive = true
                end
                if not isActive and spec.ActiveAnimId and animator then
                    local anims = getPlayingAnimIds()
                    if anims[spec.ActiveAnimId] then
                        isActive = true
                    elseif spec.Key == "Observant" and st.SpecialAnims and st.SpecialAnims.ObservantLoop then
                        for aid in pairs(st.SpecialAnims.ObservantLoop) do
                            if anims[aid] then
                                isActive = true
                                break
                            end
                        end
                    end
                end

                local startedAt = st.ActiveStates[spec.Key]
                if isActive then
                    if not startedAt then
                        st.ActiveStates[spec.Key] = now
                        if spec.ResetAllOnActive then
                            st.Cooldowns = {}
                        end
                    end
                    st.Cooldowns[spec.Key] = nil
                elseif startedAt then
                    st.ActiveStates[spec.Key] = nil
                    if not spec.NoCooldownOnEnd then
                        if spec.EndUsesCancelCooldown then
                            -- e.g. Noli Observant loop stopped: only apply 15s cancel if he didn't just teleport (30s)
                            if not st.NoliObsTeleportAt or (now - st.NoliObsTeleportAt) > 1.5 then
                                triggerAbilityCooldown(surv, spec, 0, spec.CancelCooldown or spec.Cooldown)
                            end
                        else
                            local overrideCd = nil
                            if spec.MinCooldown then
                                local elapsed = math.max(0, now - startedAt)
                                overrideCd = math.clamp(spec.Cooldown - elapsed, spec.MinCooldown, spec.Cooldown)
                            end
                            triggerAbilityCooldown(surv, spec, 0, overrideCd)
                        end
                    end
                end
            end
        end
    end

    -- Helper: find nearest tracked actor having a given ability key
    local function findNearestTrackedWithAbility(abilityKey, pos, maxDist)
        local bestSurv, bestSpec, bestDist = nil, nil, maxDist or 1000
        for surv, st in pairs(tracked) do
            local spec = findSpecByKey(st, abilityKey)
            if spec then
                local root = surv:FindFirstChild("HumanoidRootPart") or surv:FindFirstChild("Head")
                if not pos or not root or not root:IsA("BasePart") then
                    if not bestSurv then
                        bestSurv, bestSpec = surv, spec
                    end
                else
                    local d = (root.Position - pos).Magnitude
                    if d <= bestDist then
                        bestDist = d
                        bestSurv, bestSpec = surv, spec
                    end
                end
            end
        end
        return bestSurv, bestSpec
    end

    -- World sound watcher for projectile / boulder / graffiti / blood orb / golem sounds played outside character models
    local WORLD_SOUND_RULES = {
        -- Stalker Telekinesis boulder impact / crash (18s cooldown starts on impact)
        ["92307273051031"] = { Ability = "Telekinesis", MaxDist = 300 },
        -- Noli Nova detonation / shatter / defuse
        ["90768093259753"] = { Ability = "Nova", MaxDist = 260 },
        ["135436309"] = { Ability = "Nova", MaxDist = 260 },
        ["9117341652"] = { Ability = "Nova", MaxDist = 260 },
        -- Nosferatu Hunter's Feast (Bats) hit / miss / ground detonate
        ["104388455240670"] = { Ability = "Bats", MaxDist = 260 },
        ["105672084180163"] = { Ability = "Bats", MaxDist = 260 },
        -- Azure Golem abilities (Blooming 7s & Unearthing 16s)
        ["139316396351592"] = { Ability = "GolemShockwave", MaxDist = 220 },
        ["120874226102758"] = { Ability = "GolemShockwave", MaxDist = 220 },
        ["88448737717297"] = { Ability = "GolemFissure", MaxDist = 220 },
        ["114322994105086"] = { Ability = "GolemFissure", MaxDist = 220 },
        -- Veeronica Graffiti destroyed by Killer (10s Vandalism cooldown)
        ["154146535"] = { Ability = "Vandalism", Cooldown = 10, MaxDist = 500 },
        ["75290070142856"] = { Ability = "Vandalism", Cooldown = 10, MaxDist = 500 },
        -- Sixer Blood Orb collected (-3s to active cooldowns)
        ["7837536770"] = { SixerOrb = true, MaxDist = 40 },
    }

    local function getWorldPosition(inst)
        local cur = inst
        while cur and cur ~= workspace do
            if cur:IsA("BasePart") then
                return cur.Position
            elseif cur:IsA("Attachment") then
                return cur.WorldPosition
            elseif cur:IsA("Model") then
                local pp = cur.PrimaryPart or cur:FindFirstChildWhichIsA("BasePart")
                if pp then
                    return pp.Position
                end
            end
            cur = cur.Parent
        end
        return nil
    end

    local function wireWorldEspSound(sound)
        if not sound or not sound:IsA("Sound") then
            return
        end
        local sid = normalizeAssetId(sound.SoundId)
        local rule = sid and WORLD_SOUND_RULES[sid] or nil
        if not rule then
            return
        end
        if findParentTrackedModel(sound) then
            return
        end
        if sound:GetAttribute("__FT_EspWorldSndGen") == executionGeneration then
            return
        end
        sound:SetAttribute("__FT_EspWorldSndGen", executionGeneration)

        local function onWorldSound()
            if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded or Settings.AbilityEspEnabled == false then
                return
            end
            if not sound.IsPlaying or sound.TimePosition > 2.5 then
                return
            end
            local pos = getWorldPosition(sound)
            if rule.SixerOrb then
                local now = os.clock()
                local prevAt = tonumber(sound:GetAttribute("__FT_OrbCountedAt"))
                if not prevAt or (now - prevAt) > 0.25 then
                    sound:SetAttribute("__FT_OrbCountedAt", now)
                    local sixer = findNearestTrackedWithAbility("DemonicPursuit", pos, rule.MaxDist)
                    if sixer then
                        reduceSixerCooldowns(sixer, nil, "sound")
                    end
                end
                return
            end
            local surv, spec = findNearestTrackedWithAbility(rule.Ability, pos, rule.MaxDist)
            if surv and spec and not isSpecCurrentlyActive(surv, spec) then
                triggerAbilityCooldown(surv, spec, sound.TimePosition, rule.Cooldown)
            end
        end

        ToolkitState.connect(sound.Played, onWorldSound)
        ToolkitState.connect(sound:GetPropertyChangedSignal("IsPlaying"), onWorldSound)
        if sound.IsPlaying then
            onWorldSound()
        end
    end

    ToolkitState.connect(workspace.DescendantAdded, function(desc)
        if desc:IsA("Sound") then
            wireWorldEspSound(desc)
        end
    end)

    -- Builderman Sentry/Dispenser: cooldown (35s / 30s) starts ONLY when a finished building is destroyed by the Killer (not while replacing/building a 2nd one)
    local function findBuildermanByOwnerName(ownerName)
        if type(ownerName) ~= "string" or ownerName == "" then
            return nil
        end
        for surv, st in pairs(tracked) do
            if st.Role == "survivor" and (surv.Name == "Builderman" or findSpecByKey(st, "Sentry") ~= nil) then
                if surv:GetAttribute("Username") == ownerName then
                    return surv, st
                end
                local plr = Players:GetPlayerFromCharacter(surv)
                if plr and plr.Name == ownerName then
                    return surv, st
                end
            end
        end
        return nil, nil
    end

    local function hookBuildermanConstruct(construct)
        if not construct or construct:GetAttribute("__FT_EspConstructGen") == executionGeneration then
            return
        end
        construct:SetAttribute("__FT_EspConstructGen", executionGeneration)
        local function checkDestroyed()
            if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
                return
            end
            if construct:GetAttribute("Destroyed") ~= true then
                return
            end
            -- Only constructed buildings destroyed by the Killer start cooldown (ignore mid-build cancel or self-replace)
            if construct:GetAttribute("Constructed") ~= true then
                return
            end
            local ownerName = construct:GetAttribute("OwnerName")
            local surv, st = findBuildermanByOwnerName(ownerName)
            if not surv or not st then
                return
            end
            if isBuildermanCurrentlyConstructing(surv, st) then
                return
            end
            local key = if string.find(construct.Name, "Sentry", 1, true)
                then "Sentry"
                elseif string.find(construct.Name, "Dispenser", 1, true) then "Dispenser"
                else nil
            if key then
                local spec = findSpecByKey(st, key)
                if spec then
                    triggerAbilityCooldown(surv, spec, 0)
                end
            end
        end
        ToolkitState.connect(construct:GetAttributeChangedSignal("Destroyed"), checkDestroyed)
    end

    for _, construct in ipairs(CollectionService:GetTagged("SurvivorConstruct")) do
        hookBuildermanConstruct(construct)
    end
    ToolkitState.connect(CollectionService:GetInstanceAddedSignal("SurvivorConstruct"), function(construct)
        hookBuildermanConstruct(construct)
    end)

    local hookedOwnerTags = {}
    local function getOwnerUsername(model)
        local attr = model:GetAttribute("Username")
        if type(attr) == "string" and attr ~= "" then
            return attr
        end
        local plr = Players:GetPlayerFromCharacter(model)
        return plr and plr.Name or nil
    end

    local function findTrackedByOwner(ownerName, abilityKey)
        for model, st in pairs(tracked) do
            if findSpecByKey(st, abilityKey) and getOwnerUsername(model) == ownerName then
                return model, st
            end
        end
        return nil, nil
    end

    local function hookSurvivorForEsp(surv)
        local role = getTrackedRole(surv)
        if not role then
            return
        end
        local st = ensureEspEntry(surv)
        local ownerName = getOwnerUsername(surv)

        -- Veeronica Graffiti destruction watcher (CollectionService tag "<Username>VeeGraffiti")
        if ownerName and st and findSpecByKey(st, "Vandalism") then
            local tag = ownerName .. "VeeGraffiti"
            if not hookedOwnerTags[tag] then
                hookedOwnerTags[tag] = true
                ToolkitState.connect(CollectionService:GetInstanceRemovedSignal(tag), function()
                    if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
                        return
                    end
                    local curSurv, curSt = findTrackedByOwner(ownerName, "Vandalism")
                    if not curSurv or not curSt or curSurv.Parent ~= SurvivorsFolder then
                        return
                    end
                    local hum = curSurv:FindFirstChildOfClass("Humanoid")
                    if not hum or hum.Health <= 0 then
                        return
                    end
                    -- Skip if Veeronica wiped her own Graffiti
                    if curSt.VeeronicaWipingAt and (os.clock() - curSt.VeeronicaWipingAt) <= 1.8 then
                        return
                    end
                    local vandSpec = findSpecByKey(curSt, "Vandalism")
                    if vandSpec then
                        triggerAbilityCooldown(curSurv, vandSpec, 0, 10)
                    end
                end)
            end
        end

        -- Sixer Blood Orb collection watcher (CollectionService tag "<Username>BloodOrb")
        if ownerName and st and findSpecByKey(st, "DemonicPursuit") then
            local orbTag = ownerName .. "BloodOrb"
            if not hookedOwnerTags[orbTag] then
                hookedOwnerTags[orbTag] = true
                local orbSpawnTimes = setmetatable({}, { __mode = "k" })
                for _, existingOrb in ipairs(CollectionService:GetTagged(orbTag)) do
                    orbSpawnTimes[existingOrb] = os.clock()
                end
                ToolkitState.connect(CollectionService:GetInstanceAddedSignal(orbTag), function(orb)
                    orbSpawnTimes[orb] = os.clock()
                end)
                ToolkitState.connect(CollectionService:GetInstanceRemovedSignal(orbTag), function(orb)
                    local spawnedAt = orbSpawnTimes[orb]
                    orbSpawnTimes[orb] = nil
                    if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
                        return
                    end
                    local curKiller = findTrackedByOwner(ownerName, "DemonicPursuit")
                    if not curKiller or curKiller.Parent ~= KillersFolder then
                        return
                    end
                    -- Ignore natural 90s orb expiration
                    if spawnedAt and (os.clock() - spawnedAt) >= 88 then
                        return
                    end
                    local root = curKiller:FindFirstChild("HumanoidRootPart") or curKiller:FindFirstChild("Head")
                    local orbPos = getWorldPosition(orb)
                    -- BloodOrbAttractRange is 25 studs (on Survivor clients orbs delocalize so they vanish up to ~30 studs from Sixer)
                    if root and root:IsA("BasePart") and (not orbPos or (root.Position - orbPos).Magnitude <= 34) then
                        reduceSixerCooldowns(curKiller, nil, "orb")
                    end
                end)
            end
        end

        if role == "survivor" then
            if surv:GetAttribute("__FT_EspSlateAttrGen") ~= executionGeneration then
                surv:SetAttribute("__FT_EspSlateAttrGen", executionGeneration)
                ToolkitState.connect(surv:GetAttributeChangedSignal("FootstepOverride"), function()
                    if genv.__ForsakenToolkitGeneration == executionGeneration and not Library.Unloaded then
                        syncNoobSlateskinState(surv)
                    end
                end)
                -- Guest 1337 successful Basic Attack Block grants +10 Overheal and resets Punch cooldown to 0
                if st and findSpecByKey(st, "Punch") then
                    st.LastOverheal = tonumber(surv:GetAttribute("Overheal")) or 0
                    ToolkitState.connect(surv:GetAttributeChangedSignal("Overheal"), function()
                        if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
                            return
                        end
                        local curSt = tracked[surv]
                        if not curSt then
                            return
                        end
                        local nextOh = tonumber(surv:GetAttribute("Overheal")) or 0
                        if nextOh > (curSt.LastOverheal or 0) and (not curSt.GuestLastPunchAt or (os.clock() - curSt.GuestLastPunchAt) > 1.0) then
                            curSt.Cooldowns["Punch"] = nil
                        end
                        curSt.LastOverheal = nextOh
                    end)
                end
            end
            syncNoobSlateskinState(surv)
        end
        local hum = surv:FindFirstChildOfClass("Humanoid")
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        if animator then
            wireEspAnimator(surv, animator)
        end
        for _, desc in ipairs(surv:GetDescendants()) do
            if desc:IsA("Sound") then
                wireEspSound(desc)
            end
        end
    end

    for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
        hookSurvivorForEsp(surv)
    end
    for _, killer in ipairs(KillersFolder:GetChildren()) do
        hookSurvivorForEsp(killer)
    end
    ToolkitState.connect(SurvivorsFolder.ChildAdded, function(child)
        hookSurvivorForEsp(child)
    end)
    ToolkitState.connect(SurvivorsFolder.ChildRemoved, function(child)
        resetAllSixerCooldowns()
        removeEspEntry(child)
    end)
    ToolkitState.connect(SurvivorsFolder.DescendantAdded, function(desc)
        if desc:IsA("Animator") then
            local surv = findParentTrackedModel(desc)
            if surv then
                wireEspAnimator(surv, desc)
            end
        elseif desc:IsA("Sound") then
            wireEspSound(desc)
        end
    end)
    ToolkitState.connect(KillersFolder.ChildAdded, function(child)
        hookSurvivorForEsp(child)
    end)
    ToolkitState.connect(KillersFolder.ChildRemoved, function(child)
        removeEspEntry(child)
    end)
    ToolkitState.connect(KillersFolder.DescendantAdded, function(desc)
        if desc:IsA("Animator") then
            local killer = findParentTrackedModel(desc)
            if killer then
                wireEspAnimator(killer, desc)
            end
        elseif desc:IsA("Sound") then
            wireEspSound(desc)
        end
    end)

    local lastTickTime = os.clock()
    local function updateAllEsp(stepTime)
        local now = os.clock()
        local dt = if stepTime then math.clamp(now - lastTickTime, 0, 0.25) else 0
        if stepTime then
            lastTickTime = now
        end

        -- Always advance active cooldowns, sync end-triggered ability states, and apply Helperbot Inspire Haste (Survivors only)
        if dt > 0 then
            local inspireZones = collectActiveInspireZones()
            local activeInspireSources = {}
            for _, zone in ipairs(inspireZones) do
                if zone.Source then
                    activeInspireSources[zone.Source] = true
                end
            end
            for surv, st in pairs(tracked) do
                local role = getTrackedRole(surv)
                if not role then
                    removeEspEntry(surv)
                else
                    st.Role = role
                    syncActiveStateAbilities(surv, st, now, activeInspireSources)
                    if role == "survivor" then
                        syncNoobSlateskinState(surv)
                    end
                    local hasHaste = false
                    local hasteSpeed = 1.0
                    if role == "survivor" then
                        local hum = surv:FindFirstChildOfClass("Humanoid")
                        local root = surv:FindFirstChild("HumanoidRootPart") or surv:FindFirstChild("Head")
                        if hum and hum.Health > 0 and root and root:IsA("BasePart") then
                            for _, zone in ipairs(inspireZones) do
                                if surv ~= zone.Source and (root.Position - zone.Position).Magnitude <= zone.Radius then
                                    local prevActive = st.HasteUntil ~= nil and now < st.HasteUntil
                                    st.HasteUntil = now + zone.Duration
                                    st.HasteLevel = if prevActive then math.max(st.HasteLevel or 5, zone.Level) else zone.Level
                                end
                            end
                        end

                        hasHaste = st.HasteUntil ~= nil and now < st.HasteUntil
                        if not hasHaste then
                            st.HasteUntil = nil
                            st.HasteLevel = nil
                        end
                        local classMult = if isSupportSurvivor(surv) then 0.5 else 1.0
                        hasteSpeed = if hasHaste then (1 + 0.1 * (st.HasteLevel or 5) * classMult) else 1.0
                    else
                        st.HasteUntil = nil
                        st.HasteLevel = nil
                    end

                    for abKey, cd in pairs(st.Cooldowns) do
                        local speedMult = if (hasHaste and abKey ~= "Inspiration") then hasteSpeed else 1.0
                        cd.Remaining = cd.Remaining - dt * speedMult
                        if cd.Remaining <= 0 then
                            st.Cooldowns[abKey] = nil
                        end
                    end
                end
            end
        end

        local enabled = Settings.AbilityEspEnabled ~= false
        if not enabled then
            for surv, st in pairs(tracked) do
                if st.Billboard then
                    st.Billboard.Enabled = false
                end
                if ToolkitState.espStack and ToolkitState.espStack[surv] then
                    ToolkitState.espStack[surv].AbilityVisible = false
                    ToolkitState.espStack[surv].AbilityPxH = 0
                end
            end
            return
        end

        local showSurvivors = Settings.AbilityEspShowSurvivors ~= false
        local showKillers = Settings.AbilityEspShowKillers ~= false
        local cooldownOnly = Settings.AbilityEspCooldownOnly ~= false
        local showTimer = Settings.AbilityEspShowTimer ~= false
        local showName = Settings.AbilityEspShowName ~= false
        local hideSelf = Settings.AbilityEspHideSelf ~= false
        local iconSize = math.clamp(math.round(tonumber(Settings.AbilityEspIconSize) or 52), 24, 120)
        local heightOffset = math.clamp(tonumber(Settings.AbilityEspHeightOffset) or 3.8, -1, 10)
        local maxDist = math.clamp(math.round(tonumber(Settings.AbilityEspMaxDistance) or 180), 25, 300)
        local timerSize = math.clamp(math.round(tonumber(Settings.AbilityEspTimerSize) or 18), 0, 72)
        local timerColor = gwHud.colorToColor3(Settings.AbilityEspTimerColor, { R = 255, G = 224, B = 90 })
        local nameSize = math.clamp(math.round(tonumber(Settings.AbilityEspNameSize) or 16), 0, 72)
        local nameColor = gwHud.colorToColor3(Settings.AbilityEspNameColor, { R = 115, G = 235, B = 255 })

        local myChar = LocalPlayer.Character
        local myRoot = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChild("Head"))
        local cam = workspace.CurrentCamera
        local camPos = if cam then cam.CFrame.Position else nil

        for surv, st in pairs(tracked) do
            local role = getTrackedRole(surv)
            if not role then
                if ToolkitState.espStack then
                    ToolkitState.espStack[surv] = nil
                end
                removeEspEntry(surv)
            else
                local stackEntry = ToolkitState.espStack[surv]
                if not stackEntry then
                    stackEntry = {}
                    ToolkitState.espStack[surv] = stackEntry
                end
                local roleVisible = if role == "killer" then showKillers else showSurvivors
                local hum = surv:FindFirstChildOfClass("Humanoid")
                local bb = st.Billboard
                local root = bb and bb.Adornee
                if not roleVisible or not hum or hum.Health <= 0 or (hideSelf and surv == myChar) or not root or not root:IsA("BasePart") then
                    if bb then
                        bb.Enabled = false
                    end
                    stackEntry.AbilityVisible = false
                    stackEntry.AbilityPxH = 0
                    stackEntry.BaseY = heightOffset
                else
                    local checkPos = if myRoot and myRoot:IsA("BasePart") then myRoot.Position else camPos
                    local checkDist = if checkPos then (checkPos - root.Position).Magnitude else 0
                    if checkDist > maxDist then
                        bb.Enabled = false
                        stackEntry.AbilityVisible = false
                        stackEntry.AbilityPxH = 0
                        stackEntry.BaseY = heightOffset
                    else
                        local hasHaste = role == "survivor" and st.HasteUntil ~= nil and now < st.HasteUntil
                        local readyStrokeColor = if role == "killer" then Color3.fromRGB(255, 95, 110) else Color3.fromRGB(85, 230, 140)
                        local visCount = 0
                        for _, spec in ipairs(st.Specs) do
                            local slot = st.Slots[spec.Key]
                            if slot then
                                slot.Holder.Size = UDim2.fromOffset(iconSize, iconSize)
                                if slot.NameLabel then
                                    slot.NameLabel.Visible = showName and nameSize > 0
                                    slot.NameLabel.TextSize = math.max(1, nameSize)
                                    slot.NameLabel.TextColor3 = nameColor
                                    slot.NameLabel.Size = UDim2.new(1, math.max(10, nameSize), 0, math.max(1, nameSize) + 6)
                                end
                                slot.Timer.TextSize = math.max(1, timerSize)
                                slot.Timer.TextColor3 = if (hasHaste and spec.Key ~= "Inspiration")
                                    then Color3.fromRGB(90, 255, 130)
                                    else timerColor
                                slot.Timer.Size = UDim2.new(1, math.max(6, math.floor(timerSize * 0.6)), 0, math.max(1, timerSize) + 6)

                                local cd = st.Cooldowns[spec.Key]
                                local rem = if cd then cd.Remaining else 0
                                if rem > 0 then
                                    visCount += 1
                                    slot.Holder.Visible = true
                                    slot.Image.ImageColor3 = Color3.fromRGB(215, 215, 215)
                                    slot.Stroke.Color = if (hasHaste and spec.Key ~= "Inspiration")
                                        then Color3.fromRGB(90, 255, 130)
                                        else Color3.fromRGB(120, 125, 135)
                                    slot.Timer.Visible = showTimer and timerSize > 0
                                    if showTimer and timerSize > 0 then
                                        slot.Timer.Text = string.format("%.1f", rem)
                                    end
                                else
                                    st.Cooldowns[spec.Key] = nil
                                    if cooldownOnly then
                                        slot.Holder.Visible = false
                                    else
                                        visCount += 1
                                        slot.Holder.Visible = true
                                        slot.Image.ImageColor3 = Color3.fromRGB(255, 255, 255)
                                        slot.Stroke.Color = readyStrokeColor
                                        slot.Timer.Visible = false
                                    end
                                end
                            end
                        end

                        -- True 3D world-locked perspective scaling so icons NEVER grow when walking far away and NEVER clip with Status/Cola!
                        local anyVisible = visCount > 0
                        local iconGap = 8
                        local abilityPxW = math.max(iconSize + 16, visCount * iconSize + math.max(0, visCount - 1) * iconGap + 16)
                        local abilityPxH = math.max(iconSize, timerSize + nameSize) + 8
                        local anchorPos = root.Position + Vector3.new(0, heightOffset, 0)
                        local distScale = getEspWorldScale(cam, anchorPos, Settings.AbilityEspDistanceScaling, Settings.AbilityEspCloseShrink, Settings.AbilityEspCloseShrinkRange)
                        local scaledW = math.max(12, math.ceil(abilityPxW * distScale))
                        local scaledH = math.max(12, math.ceil(abilityPxH * distScale))
                        bb.MaxDistance = maxDist
                        bb.SizeOffset = Vector2.new(0, 0.5)
                        bb.StudsOffsetWorldSpace = Vector3.new(0, heightOffset, 0)
                        bb.StudsOffset = Vector3.zero
                        bb.Size = UDim2.fromOffset(scaledW, scaledH)
                        if st.Container then
                            st.Container.Size = UDim2.fromOffset(abilityPxW, abilityPxH)
                        end
                        if st.Layout then
                            st.Layout.Padding = UDim.new(0, iconGap)
                        end
                        if st.Scale then
                            st.Scale.Scale = distScale
                        end
                        bb.Enabled = anyVisible
                        stackEntry.AbilityVisible = anyVisible
                        stackEntry.AbilityPxH = if anyVisible then scaledH else 0
                        stackEntry.BaseY = heightOffset
                    end
                end
            end
        end
    end

    local lastScan = 0
    ToolkitState.connect(RunService.RenderStepped, function()
        if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
            return
        end
        local now = os.clock()
        if Settings.AbilityEspEnabled ~= false and (now - lastScan) >= 0.25 then
            lastScan = now
            for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
                hookSurvivorForEsp(surv)
            end
            for _, killer in ipairs(KillersFolder:GetChildren()) do
                hookSurvivorForEsp(killer)
            end
        end
        updateAllEsp(true)
    end)

    ToolkitState.abilityEsp = {
        updateAll = updateAllEsp,
        destroy = function()
            for surv in pairs(tracked) do
                removeEspEntry(surv)
            end
            if espFolder then
                pcall(function()
                    espFolder:Destroy()
                end)
            end
            cleanupAbilityEsp()
        end,
    }
end)()

-- Overhead Status Effects ESP (warns above Ability Cooldown ESP with exact status names & level numbers)
;(function()
    local STATUS_STYLES = {}
    for _, def in ipairs(STATUS_EFFECT_DEFS) do
        STATUS_STYLES[def.Key] = {
            Label = def.Short,
            FullLabel = def.Full,
            Color = Color3.fromRGB(def.Color.R, def.Color.G, def.Color.B),
            Order = def.Order,
        }
    end

    local INVIS_LEVELS = { 0.25, 0.5, 0.75, 0.85, 0.99, 1.0 }
    local function invisTransparencyToLevel(val)
        local bestLvl, bestDiff = 1, 999
        for lvl, t in ipairs(INVIS_LEVELS) do
            local d = math.abs(val - t)
            if d < bestDiff then
                bestDiff = d
                bestLvl = lvl
            end
        end
        return bestLvl
    end

    local function getStatusEspParent()
        local okHui, hui = pcall(function()
            if type(gethui) == "function" then
                return gethui()
            end
            return nil
        end)
        if okHui and hui then
            return hui
        end
        local okCore, coreGui = pcall(function()
            return game:GetService("CoreGui")
        end)
        if okCore and coreGui then
            return coreGui
        end
        return LocalPlayer:FindFirstChildOfClass("PlayerGui")
    end

    local function cleanupStatusEsp()
        local okHui, hui = pcall(function()
            if type(gethui) == "function" then
                return gethui()
            end
            return nil
        end)
        local okCore, coreGui = pcall(function()
            return game:GetService("CoreGui")
        end)
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        for _, container in ipairs({ if okHui then hui else nil, if okCore then coreGui else nil, playerGui }) do
            if container then
                for _, child in ipairs(container:GetChildren()) do
                    if child.Name == "__ForsakenToolkitStatusEsp" then
                        pcall(function()
                            child:Destroy()
                        end)
                    end
                end
            end
        end
    end

    cleanupStatusEsp()

    local statusFolder = Instance.new("Folder")
    statusFolder.Name = "__ForsakenToolkitStatusEsp"
    local statusParent = getStatusEspParent()
    if statusParent then
        statusFolder.Parent = statusParent
    end

    local function getTrackedStatusRole(model)
        if not model or not model:IsA("Model") then
            return nil
        end
        if model.Parent == SurvivorsFolder then
            return "survivor"
        end
        if model.Parent == KillersFolder then
            if model:HasTag("Hallucination") or model:GetAttribute("IsHallucination") == true then
                return nil
            end
            return "killer"
        end
        return nil
    end

    local function isMultiplierActive(nv)
        if not nv or not nv:IsA("NumberValue") then
            return false
        end
        local dur = tonumber(nv:GetAttribute("Duration"))
        if dur ~= nil then
            if dur <= 0 then
                return false
            end
            if dur < 1000000 then
                local t = tonumber(nv:GetAttribute("Tick"))
                if t and workspace:GetServerTimeNow() > (t + dur + 0.35) then
                    return false
                end
            end
        end
        return true
    end

    local function collectInspirePositions()
        local zones = {}
        local mapFolder = workspace:FindFirstChild("Map")
        if mapFolder then
            for _, child in ipairs(mapFolder:GetChildren()) do
                if child:IsA("BasePart")
                    and not child.Anchored
                    and string.sub(child.Name, 1, 23) == "HelperbotInspireZoneVis"
                then
                    local weld = child:FindFirstChildOfClass("Weld")
                    local part0 = weld and weld.Part0
                    local hbSurv = part0 and findParentSurvivorModel(part0) or nil
                    if hbSurv and part0 then
                        table.insert(zones, { Source = hbSurv, Position = part0.Position, Radius = 16 })
                    end
                end
            end
        end
        return zones
    end

    local TextService = game:GetService("TextService")
    local STATUS_DEFAULT_DURATIONS = {
        Speed = 4.0,
        Slowness = 4.0,
        Resistance = 5.0,
        Vulnerable = 15.0,
        Strength = 5.0,
        Weakness = 6.0,
        Haste = 2.0,
        Regeneration = 5.0,
        Slateskin = 6.0,
        Purified = 3.0,
        Undetectable = 7.0,
        Invisibility = 7.0,
        Stunned = 3.5,
        Helpless = 5.0,
        Resonance = 30.0,
        Burning = 8.0,
        Bleeding = 5.0,
        Hemmorhage = 100.0,
        Poisoned = 5.0,
        Corrupted = 3.0,
        Subspaced = 6.0,
        Creatures = 10.0,
        Glitched = 5.0,
        Atropa = 20.0,
        Frozen = 5.0,
        Oblivious = 10.0,
        Blindness = 4.0,
        Hallucination = 15.0,
        Exhausted = 4.0,
    }

    local CORRUPT_FX_NAMES = {
        Binary = true,
        ["Breaking Apart Lightning1"] = true,
        ["Chromatic Smoke 1"] = true,
        ["Grey Galaxy Smoke"] = true,
        MoreWhiteStars4x4 = true,
        Number = true,
        SquaresFlipbook = true,
        circleboomV3 = true,
    }

    local HALLUCINATION_COLORS = {
        [1] = Color3.fromRGB(122, 105, 255),
        [2] = Color3.fromRGB(76, 21, 195),
        [3] = Color3.fromRGB(37, 0, 93),
    }

    local function colorDist(c1, c2)
        local dr = c1.R - c2.R
        local dg = c1.G - c2.G
        local db = c1.B - c2.B
        return math.sqrt(dr * dr + dg * dg + db * db)
    end

    local function matchHallucinationAuraLevel(col)
        if typeof(col) ~= "Color3" then
            return nil
        end
        local bestLvl, bestD = nil, 0.12
        for lvl, target in ipairs(HALLUCINATION_COLORS) do
            local d = colorDist(col, target)
            if d < bestD then
                bestD = d
                bestLvl = lvl
            end
        end
        return bestLvl
    end

    local function isPoisonGreenColor(col)
        if typeof(col) ~= "Color3" then
            return false
        end
        local h, s, v = col:ToHSV()
        return math.abs(h - 0.225) <= 0.015 and s >= 0.30 and v >= 0.12
    end

    local function countLivingSurvivors()
        local n = 0
        for _, s in ipairs(SurvivorsFolder:GetChildren()) do
            local h = s:FindFirstChildOfClass("Humanoid")
            if h and h.Health > 0 then
                n += 1
            end
        end
        return n
    end

    local function countLivingSurvivorsByActor(actorTarget)
        local n = 0
        for _, s in ipairs(SurvivorsFolder:GetChildren()) do
            local h = s:FindFirstChildOfClass("Humanoid")
            if h and h.Health > 0 and ((s:GetAttribute("ActorName") or s.Name) == actorTarget) then
                n += 1
            end
        end
        return n
    end

    local SENTINEL_ACTORS = {
        Shedletsky = true, ShedletskyMasked = true,
        Guest1337 = true,
        Chance = true,
        TwoTime = true,
        JaneDoe = true, JaneDoeMasked = true,
    }
    local function countLivingSentinels()
        local n = 0
        for _, s in ipairs(SurvivorsFolder:GetChildren()) do
            local h = s:FindFirstChildOfClass("Humanoid")
            if h and h.Health > 0 and SENTINEL_ACTORS[s:GetAttribute("ActorName") or s.Name] then
                n += 1
            end
        end
        return n
    end

    local function getTaphMultiPenalty()
        local taphs = countLivingSurvivorsByActor("Taph")
        if taphs <= 1 then
            return 1.0
        end
        return 0.5 * (0.8 ^ (taphs - 2))
    end

    local trackedStatus = {} -- [model] = { Billboard, Container, Scale, Layout, Pills = {}, ... }

    local function getHelperbotPulseDuration(helperModel)
        local now = os.clock()
        local bestDur = 5.0
        local function checkHb(m)
            local st = m and trackedStatus[m] or nil
            if not st then
                return
            end
            if st.LastReleasedPulseDur and st.LastReleasedPulseUntil and now < st.LastReleasedPulseUntil then
                bestDur = math.max(bestDur, st.LastReleasedPulseDur)
            end
            local lvl = math.clamp(st.PulseLevel or 1, 1, 3)
            bestDur = math.max(bestDur, 4.0 + lvl)
        end
        if helperModel then
            checkHb(helperModel)
        else
            for _, s in ipairs(SurvivorsFolder:GetChildren()) do
                if (s:GetAttribute("ActorName") or s.Name) == "Helperbot" then
                    checkHb(s)
                end
            end
        end
        -- Official Helperbot.Config.SonicPulse: Level 1 = 5s, Level 2 = 6s, Level 3 = 7s
        return bestDur
    end

    local function bumpHelperbotPulseCharge(hbModel, now)
        if not hbModel then
            return
        end
        local hbSt = trackedStatus[hbModel]
        if not hbSt then
            return
        end
        now = now or os.clock()
        if hbSt.LastPulseChargeAt and (now - hbSt.LastPulseChargeAt) < 1.2 then
            return
        end
        hbSt.LastPulseChargeAt = now
        hbSt.PulseLevel = math.clamp((hbSt.PulseLevel or 1) + 1, 1, 3)
    end

    local function markHelperbotPulseReleased(hbModel, now)
        if not hbModel then
            return
        end
        local hbSt = trackedStatus[hbModel]
        if not hbSt then
            return
        end
        now = now or os.clock()
        if hbSt.LastPulseReleaseAt and (now - hbSt.LastPulseReleaseAt) < 1.2 then
            return
        end
        hbSt.LastPulseReleaseAt = now
        local releasedDur = 4.0 + math.clamp(hbSt.PulseLevel or 1, 1, 3)
        hbSt.LastReleasedPulseDur = releasedDur
        hbSt.LastReleasedPulseUntil = now + 2.5
        hbSt.PulseResetAt = now + 2.2
    end

    local function getActiveKillerName()
        for _, k in ipairs(KillersFolder:GetChildren()) do
            if not k:HasTag("Hallucination") and k:GetAttribute("IsHallucination") ~= true then
                return k:GetAttribute("ActorName") or k.Name, k
            end
        end
        return nil, nil
    end

    local KILLER_BASE_SPEEDS = {
        ["1x1x1x1"] = { Walk = 8.5, Sprint = 27.25 },
        ["1x1x1x1Masked"] = { Walk = 8.5, Sprint = 27.25 },
        Azure = { Walk = 9.25, Sprint = 27.25 },
        JohnDoe = { Walk = 9.0, Sprint = 27.5 },
        Noli = { Walk = 8.0, Sprint = 27.5 },
        NoliMasked = { Walk = 8.0, Sprint = 27.5 },
        Nosferatu = { Walk = 7.5, Sprint = 27.5 },
        Sixer = { Walk = 9.0, Sprint = 27.5 },
        SixerMasked = { Walk = 9.0, Sprint = 27.5 },
        Slasher = { Walk = 9.0, Sprint = 28.0 },
        SlasherMasked = { Walk = 9.0, Sprint = 28.0 },
        SlasherSwift = { Walk = 9.0, Sprint = 29.0 },
        Jason = { Walk = 9.0, Sprint = 28.0 },
        Stalker = { Walk = 8.25, Sprint = 28.0 },
        c00lkidd = { Walk = 8.0, Sprint = 27.75 },
        c00lkiddMasked = { Walk = 7.75, Sprint = 28.0 },
    }

    local locomotionProfileCache = {}

    local function addIdsRecursive(set, val)
        if type(val) == "string" then
            local id = normalizeAssetId(val)
            if id then
                set[id] = true
            end
        elseif type(val) == "table" then
            for _, v in pairs(val) do
                addIdsRecursive(set, v)
            end
        end
    end

    local function mergeProfileConfig(profile, cfg)
        if type(cfg) ~= "table" then
            return
        end
        if tonumber(cfg.Speed) and tonumber(cfg.Speed) > 0 then
            profile.Walk = tonumber(cfg.Speed)
        end
        if tonumber(cfg.SprintSpeed) and tonumber(cfg.SprintSpeed) > 0 then
            profile.Sprint = tonumber(cfg.SprintSpeed)
        end
        local anims = cfg.Animations
        if type(anims) == "table" then
            addIdsRecursive(profile.RunIds, anims.Run)
            addIdsRecursive(profile.RunIds, anims.InjuredRun)
            addIdsRecursive(profile.RunIds, anims.PickRun)
            addIdsRecursive(profile.RunIds, anims.TripwireRun)
            addIdsRecursive(profile.WalkIds, anims.Walk)
            addIdsRecursive(profile.WalkIds, anims.InjuredWalk)
            addIdsRecursive(profile.WalkIds, anims.PickWalk)
            addIdsRecursive(profile.WalkIds, anims.TripwireWalk)
            addIdsRecursive(profile.IdleIds, anims.Idle)
            addIdsRecursive(profile.IdleIds, anims.InjuredIdle)
            addIdsRecursive(profile.IdleIds, anims.PickIdle)
            addIdsRecursive(profile.StunIds, anims.Stunned)
            addIdsRecursive(profile.RushAnimIds, anims.RushStartup)
            addIdsRecursive(profile.NoobColaAnimIds, anims.Drinking1)
            addIdsRecursive(profile.SlasherBeheadAnimIds, anims.Behead)
            addIdsRecursive(profile.SlasherBeheadAnimIds, anims.EnragedBehead)
            addIdsRecursive(profile.SlasherGashAnimIds, anims.GashingWound)
            addIdsRecursive(profile.SlasherGashAnimIds, anims.GashingWoundStart)
        end
        local snds = cfg.Sounds
        if type(snds) == "table" then
            addIdsRecursive(profile.RushSoundIds, snds.RushHourStart)
            addIdsRecursive(profile.PizzaEatenIds, snds.PizzaEaten)
            addIdsRecursive(profile.NoobColaSoundIds, snds.BloxyColaWindup)
            addIdsRecursive(profile.SlateskinEndIds, snds.SlateskinEnd)
            addIdsRecursive(profile.SlateskinCancelIds, snds.SlateskinManualCancel)
            addIdsRecursive(profile.BlockSuccessIds, snds.BlockSuccess)
            addIdsRecursive(profile.ChargeTimeoutIds, snds.ChargingTimeout)
            addIdsRecursive(profile.UnstableEyeIds, snds.UnstableEyeActivate)
            addIdsRecursive(profile.UnstableEyeIds, snds.UnstableEyeMode)
            addIdsRecursive(profile.EntangleHitIds, snds.EntanglementHit)
            addIdsRecursive(profile.MassInfIds, snds.MassInfectionActivate)
            addIdsRecursive(profile.MassInfIds, snds.MassInfectionProjectile)
            addIdsRecursive(profile.OneXHitIds, snds.Hit)
            addIdsRecursive(profile.StunEndedIds, snds.StunEnded)
            addIdsRecursive(profile.PuddleStepIds, snds.PuddleStepped)
            addIdsRecursive(profile.CorruptEnergyIds, snds.CorruptEnergy)
            addIdsRecursive(profile.CorruptEnergyIds, snds.CorruptEnergySummon)
            addIdsRecursive(profile.AscentMissIds, snds.AscentBiteMiss)
            addIdsRecursive(profile.AscentExitIds, snds.AscentDetransform)
            addIdsRecursive(profile.CryHitIds, snds.CryHit)
            addIdsRecursive(profile.PursuitHitIds, snds.DemonicPursuitHit)
            addIdsRecursive(profile.PursuitHitIds, snds.DemonicPursuitCutscene)
            addIdsRecursive(profile.ChompIds, snds.Chomp)
            addIdsRecursive(profile.CorruptHitIds, snds.CorruptHit)
            addIdsRecursive(profile.WsoHitIds, snds.WalkspeedOverrideHit)
            addIdsRecursive(profile.WsoMissIds, snds.WalkspeedOverrideTimeout)
            addIdsRecursive(profile.WsoMissIds, snds.WalkspeedOverrideCollide)
            addIdsRecursive(profile.PizzaMinionHitIds, snds.PizzaDeliveryMinionHit)
            addIdsRecursive(profile.PulsePosIds, snds.PulseHitPositive)
            addIdsRecursive(profile.ObservantChanIds, snds.ObservantTeleportChannel)
            addIdsRecursive(profile.ObservantTpIds, snds.Teleport)
            addIdsRecursive(profile.VoidRushHitIds, snds.VoidRushWeakHit1)
            addIdsRecursive(profile.VoidRushHitIds, snds.VoidRushWeakHit2)
            addIdsRecursive(profile.VoidRushHitIds, snds.VoidRushWeakHit3)
            addIdsRecursive(profile.VoidRushHitIds, snds.VoidRushWeakHit4)
            addIdsRecursive(profile.VoidRushHitIds, snds.VoidRushWeakHit5)
            addIdsRecursive(profile.VoidRushSlamIds, snds.VoidRushCutscene)
            addIdsRecursive(profile.NoliM1HitIds, snds.Hit)
            addIdsRecursive(profile.NovaHitIds, snds.Explosion)
            addIdsRecursive(profile.NovaHitIds, snds.NovaInject)
            addIdsRecursive(profile.SlasherHitIds, snds.Hit)
            -- Note: Slasher.Sounds.Behead (112809109188560) is identical to Slasher.Sounds.Swing, so Behead is tracked via Behead AnimationIds instead!
            addIdsRecursive(profile.SlasherGashIds, snds.GashingWoundHit)
            addIdsRecursive(profile.SlasherEnrageIds, snds.EnragedStart)
            addIdsRecursive(profile.TwoTimeRespawnIds, snds.Respawn)
            addIdsRecursive(profile.HelperbotPulseIds, snds.Pulse)
            addIdsRecursive(profile.HelperbotInspireDoneIds, snds.InspireBarDone)
        end
    end

    local function getLocomotionProfile(model, role, hum)
        local actorName = model:GetAttribute("ActorName") or model.Name
        local skinName = tostring(model:GetAttribute("SkinName") or "")
        local cacheKey = role .. "|" .. tostring(actorName) .. "|" .. skinName
        local cached = locomotionProfileCache[cacheKey]
        if cached then
            local baseAttr = hum and tonumber(hum:GetAttribute("BaseSpeed"))
            if baseAttr and baseAttr > 0 and baseAttr ~= cached.Walk then
                return baseAttr, cached.Sprint, cached
            end
            return cached.Walk, cached.Sprint, cached
        end

        local walkBase, sprintBase = 12.0, 26.0
        if role == "killer" then
            local k = KILLER_BASE_SPEEDS[actorName] or KILLER_BASE_SPEEDS[model.Name]
            if k then
                walkBase, sprintBase = k.Walk, k.Sprint
            else
                walkBase, sprintBase = 9.0, 27.5
            end
        end

        local profile = {
            Walk = walkBase,
            Sprint = sprintBase,
            RunIds = { ["136252471123500"] = true, ["115946474977409"] = true },
            WalkIds = { ["108018357044094"] = true, ["132377038617766"] = true },
            IdleIds = { ["83745199070305"] = true, ["134624270247120"] = true },
            StunIds = {},
            RushAnimIds = { ["81632225069352"] = true },
            NoobColaAnimIds = { ["124033675853489"] = true },
            SlasherBeheadAnimIds = { ["126355327951215"] = true },
            SlasherGashAnimIds = { ["121086746534252"] = true, ["101736016625776"] = true },
            RushSoundIds = { ["84766394210518"] = true },
            PizzaEatenIds = { ["18196908747"] = true },
            NoobColaSoundIds = { ["84344207851772"] = true, ["88464995038897"] = true, ["82878515473340"] = true, ["103618446742514"] = true },
            SlateskinEndIds = { ["75649380602073"] = true },
            SlateskinCancelIds = { ["98299529792147"] = true, ["100161749342866"] = true, ["76509870750986"] = true },
            BlockSuccessIds = { ["132298811847315"] = true },
            ChargeTimeoutIds = { ["127506392754179"] = true },
            UnstableEyeIds = { ["91495033241141"] = true, ["134037097890097"] = true },
            EntangleHitIds = { ["129108619555351"] = true },
            MassInfIds = { ["132331977491979"] = true, ["77100821793542"] = true },
            OneXHitIds = { ["100321250424257"] = true },
            StunEndedIds = { ["127453218558340"] = true },
            PuddleStepIds = {
                ["71022815159385"] = true, ["130947223480047"] = true,
                ["100270933047659"] = true, ["117792027114817"] = true, ["119779162248488"] = true,
                ["133859255428383"] = true, ["73908810748154"] = true,
            },
            CorruptEnergyIds = {
                ["85454287620307"] = true, ["123269875109105"] = true,
                ["108312478396518"] = true, ["96198271828971"] = true,
            },
            AscentMissIds = { ["92764078909748"] = true },
            AscentExitIds = { ["117349805936188"] = true },
            CryHitIds = { ["118681146051975"] = true },
            PursuitHitIds = { ["110877859670130"] = true, ["122349424375883"] = true },
            ChompIds = { ["119583605486352"] = true },
            CorruptHitIds = { ["111104117703814"] = true },
            WsoHitIds = { ["80919153988550"] = true },
            WsoMissIds = { ["105442738366569"] = true, ["86451559088289"] = true },
            PizzaMinionHitIds = { ["103736328206432"] = true },
            PulsePosIds = { ["124629910282687"] = true },
            ObservantChanIds = { ["125253972523701"] = true },
            ObservantTpIds = { ["5066021887"] = true },
            VoidRushHitIds = { ["83893550495660"] = true },
            VoidRushSlamIds = { ["103260933771149"] = true },
            NoliM1HitIds = { ["136406635725343"] = true },
            NovaHitIds = { ["99558901806521"] = true, ["114767134633867"] = true },
            SlasherHitIds = { ["101633163910404"] = true },
            SlasherGashIds = { ["127648610882555"] = true },
            SlasherEnrageIds = { ["112390922764994"] = true },
            TwoTimeRespawnIds = { ["126570938457254"] = true },
            HelperbotPulseIds = { ["100185762426837"] = true },
            HelperbotInspireDoneIds = { ["111055614415234"] = true },
        }

        local assets = ReplicatedStorage:FindFirstChild("Assets")
        if assets then
            local groupName = if role == "killer" then "Killers" else "Survivors"
            local groupFolder = assets:FindFirstChild(groupName)
            local actorFolder = groupFolder and (groupFolder:FindFirstChild(actorName) or groupFolder:FindFirstChild(model.Name))
            local baseCfgMod = actorFolder and actorFolder:FindFirstChild("Config")
            if baseCfgMod and baseCfgMod:IsA("ModuleScript") then
                local ok, cfg = pcall(require, baseCfgMod)
                if ok then
                    mergeProfileConfig(profile, cfg)
                end
            end

            if skinName ~= "" then
                local skinsRoot = assets:FindFirstChild("Skins")
                local skinsGroup = skinsRoot and skinsRoot:FindFirstChild(groupName)
                local actorSkins = skinsGroup and (skinsGroup:FindFirstChild(actorName) or skinsGroup:FindFirstChild(model.Name))
                local skinFolder = actorSkins and actorSkins:FindFirstChild(skinName)
                local skinCfgMod = skinFolder and skinFolder:FindFirstChild("Config")
                if skinCfgMod and skinCfgMod:IsA("ModuleScript") then
                    local ok, cfg = pcall(require, skinCfgMod)
                    if ok then
                        mergeProfileConfig(profile, cfg)
                    end
                end
            end
        end

        locomotionProfileCache[cacheKey] = profile
        local baseAttr = hum and tonumber(hum:GetAttribute("BaseSpeed"))
        if baseAttr and baseAttr > 0 then
            return baseAttr, profile.Sprint, profile
        end
        return profile.Walk, profile.Sprint, profile
    end

    local NEGATIVE_STATUS_KEYS = {
        Stunned = true, Helpless = true, Slowness = true, Weakness = true, Vulnerable = true,
        Resonance = true, Burning = true, Bleeding = true, Hemmorhage = true, Poisoned = true,
        Corrupted = true, Subspaced = true, Creatures = true, Glitched = true, Atropa = true, Frozen = true,
        Oblivious = true, Blindness = true, Hallucination = true, Confusion = true, Exhausted = true, Nausea = true,
    }

    local function getEffectiveDuration(model, statusKey, baseDuration)
        if not baseDuration or baseDuration == math.huge then
            return baseDuration
        end
        local dur = baseDuration
        if NEGATIVE_STATUS_KEYS[statusKey] then
            local mult = tonumber(model:GetAttribute("DebuffDurationMultiplier"))
            if mult and mult > 0 then
                dur *= mult
            else
                local actorName = model:GetAttribute("ActorName") or model.Name
                if actorName == "Sixer" or actorName == "SixerMasked" then
                    -- Hellforged Will: 25% reduction normally (0.75), 50% during Blood Hunt (0.50)
                    dur *= (if workspace:GetAttribute("BloodHuntActive") == true then 0.50 else 0.75)
                elseif actorName == "Golem" or string.find(tostring(actorName), "Golem", 1, true) then
                    dur *= 0.50
                end
            end
        end
        return math.max(0.25, dur)
    end

    local function addInferredStatus(model, statusKey, level, duration, customStart, stackMax, forceLevel)
        local st = trackedStatus[model]
        if not st then
            return
        end
        st.Inferred = st.Inferred or {}
        local now = os.clock()
        local cur = st.Inferred[statusKey]
        local lvl = math.max(1, math.round(tonumber(level) or 1))
        local dur = getEffectiveDuration(model, statusKey, math.max(0.3, tonumber(duration) or 2))
        if not forceLevel then
            if stackMax and cur and now < cur.Until then
                lvl = math.clamp(cur.Level + lvl, 1, stackMax)
            elseif cur and now < cur.Until and cur.Level > lvl then
                lvl = cur.Level
            end
        end
        local startAt = customStart or now
        local untilTime = startAt + dur
        st.Inferred[statusKey] = { Level = lvl, StartAt = startAt, Duration = dur, Until = untilTime }
    end

    local function setTimerOverride(model, statusKey, duration, customStart)
        local st = trackedStatus[model]
        if not st then
            return
        end
        st.ActiveTimers = st.ActiveTimers or {}
        local now = os.clock()
        local startAt = customStart or now
        local dur = getEffectiveDuration(model, statusKey, duration)
        st.ActiveTimers[statusKey] = { StartAt = startAt, Duration = dur, Level = (st.ActiveTimers[statusKey] and st.ActiveTimers[statusKey].Level) or 1, Exact = true }
    end

    local function clearHallucination(model, now)
        local st = trackedStatus[model]
        if not st then
            return
        end
        now = now or os.clock()
        if st.Inferred then
            st.Inferred.Hallucination = nil
        end
        if st.ActiveTimers then
            st.ActiveTimers.Hallucination = nil
        end
        st.HallucClearedUntil = now + 0.9
    end

    local function applyVoidRushHallucination(model, now)
        local st = trackedStatus[model]
        if not st then
            return
        end
        now = now or os.clock()
        -- Dedupe within 1.2s so VoidRushWeakHit sound + VoidRushState attribute never double-stack Hit #1 to 3!
        if st.LastVoidRushHallucAt and (now - st.LastVoidRushHallucAt) < 1.2 then
            return
        end
        st.LastVoidRushHallucAt = now
        st.HallucClearedUntil = nil
        local cur = st.Inferred and st.Inferred.Hallucination
        if cur and now < cur.Until then
            -- Already hallucinating -> stacks up (+1 up to 3)
            addInferredStatus(model, "Hallucination", math.clamp(cur.Level + 1, 2, 3), 20.0, now, nil, true)
        else
            -- First Void Rush hit -> Hallucination 2 (20s)
            addInferredStatus(model, "Hallucination", 2, 20.0, now, nil, true)
        end
    end

    local function refreshHemorrhageTimer(model, now)
        local st = trackedStatus[model]
        if not st then
            return
        end
        now = now or os.clock()
        local dur = getEffectiveDuration(model, "Hemmorhage", 100.0)
        st.HemoDuration = dur
        st.HemoUntil = now + dur
        if not st.HemoStackLevel then
            st.HemoStackLevel = 1
            st.HemoAppliedAt = now
        end
    end

    local function bumpHemorrhageStack(model, dedupeKey, dedupeSec)
        local st = trackedStatus[model]
        if not st then
            return
        end
        local now = os.clock()
        -- Always refresh 100s Hemorrhage duration on Demonic Pursuit hit
        refreshHemorrhageTimer(model, now)
        st.HemoPursuitHit = true
        -- NEVER stack 1 -> 2 on the initial Hemorrhage application hit! Wait until Survivor already had Hemorrhage >= 2.0s.
        if model:GetAttribute("HemmorhageProgress") == nil then
            return
        end
        if st.HemoAppliedAt and (now - st.HemoAppliedAt) < 2.0 then
            st.HemoStackLevel = math.max(st.HemoStackLevel or 1, 1)
            return
        end
        if dedupeKey then
            st.HemoDedupe = st.HemoDedupe or {}
            if st.HemoDedupe[dedupeKey] and (now - st.HemoDedupe[dedupeKey]) < (dedupeSec or 1.5) then
                return
            end
            st.HemoDedupe[dedupeKey] = now
        end
        st.HemoStackLevel = math.clamp((st.HemoStackLevel or 1) + 1, 1, 3)
    end

    local function bumpPoisonStack(model, addLevels, duration, setExactLevel)
        local st = trackedStatus[model]
        if not st then
            return
        end
        local now = os.clock()
        -- Dedupe Sound + HealthChanged for the exact same hit (fixes 1x1x1x1 Slash giving Poison 2 instead of Poison 1!)
        if not setExactLevel and st.LastPoisonBumpAt and (now - st.LastPoisonBumpAt) < 0.55 then
            return
        end
        st.LastPoisonBumpAt = now
        local dur = getEffectiveDuration(model, "Poisoned", duration or 5.0)
        if setExactLevel then
            local cur = (st.PoisonStackUntil and now < st.PoisonStackUntil and st.PoisonStackLevel) or 0
            st.PoisonStackLevel = math.clamp(math.max(cur, setExactLevel), 1, 5)
        else
            local cur = (st.PoisonStackUntil and now < st.PoisonStackUntil and st.PoisonStackLevel) or 0
            st.PoisonStackLevel = math.clamp(cur + (addLevels or 1), 1, 5)
        end
        st.PoisonStackDur = dur
        st.PoisonStackUntil = now + dur
        setTimerOverride(model, "Poisoned", dur, now)
    end

    local function bumpGlitchedStack(model, addLevels, duration, dedupeSec)
        local st = trackedStatus[model]
        if not st then
            return
        end
        local now = os.clock()
        if st.LastGlitchBumpAt and (now - st.LastGlitchBumpAt) < (dedupeSec or 0.50) then
            return
        end
        st.LastGlitchBumpAt = now
        addInferredStatus(model, "Glitched", addLevels or 1, duration or 5.0, now, 5)
    end

    local function applySlasherSlashBleed(targetModel, kSt, now)
        local tSt = targetModel and trackedStatus[targetModel] or nil
        if not tSt then
            return
        end
        now = now or os.clock()
        local recentBehead = kSt and kSt.LastSlasherBeheadAt and (now - kSt.LastSlasherBeheadAt) < 1.15
        local recentGash = kSt and kSt.LastSlasherGashAt and (now - kSt.LastSlasherGashAt) < 3.5
        if recentBehead or recentGash or targetModel:GetAttribute("AbilitiesDisabled") == true then
            return
        end
        -- Dedupe Slasher Hit sound + HealthChanged within 0.45s so one Slash never double-stacks
        if tSt.LastSlasherBleedAt and (now - tSt.LastSlasherBleedAt) < 0.45 then
            return
        end
        tSt.LastSlasherBleedAt = now
        -- Snapshot pre-bump Bleeding so if Behead's AbilitiesDisabled replicates 1 frame later we cleanly revert
        local prevEntry = tSt.Inferred and tSt.Inferred.Bleeding
        if prevEntry and now < prevEntry.Until then
            tSt.PrevBleedBeforeBump = {
                At = now,
                Entry = { Level = prevEntry.Level, StartAt = prevEntry.StartAt, Duration = prevEntry.Duration, Until = prevEntry.Until },
            }
        else
            tSt.PrevBleedBeforeBump = { At = now, Entry = nil }
        end
        tSt.TickBleed = nil
        addInferredStatus(targetModel, "Bleeding", 1, 5.0, now, 5)
    end

    local function applyObservantHallucinationFromPos(tpPos)
        if not tpPos then
            return
        end
        local now = os.clock()
        -- Exact Noli.Config.ObservantStatusThresholds = { 20, 60, 100, inf }, Key3 = Key2 - 1, Duration = 15s
        for _, s in ipairs(SurvivorsFolder:GetChildren()) do
            local sr = s:FindFirstChild("HumanoidRootPart")
            if sr and sr:IsA("BasePart") then
                local d = (sr.Position - tpPos).Magnitude
                local lvl = 0
                if d >= 100 then
                    lvl = 3
                elseif d >= 60 then
                    lvl = 2
                elseif d >= 20 then
                    lvl = 1
                end
                if lvl > 0 then
                    local sSt = trackedStatus[s]
                    if sSt then
                        sSt.HallucClearedUntil = nil
                    end
                    addInferredStatus(s, "Hallucination", lvl, 15.0, now)
                end
            end
        end
    end

    local function findNearestStatusModel(folder, pos, maxDist, excludeModel)
        local best, bestD = nil, maxDist or 20
        for _, ch in ipairs(folder:GetChildren()) do
            if ch ~= excludeModel and getTrackedStatusRole(ch) then
                local root = ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Head")
                if root and root:IsA("BasePart") then
                    local d = (root.Position - pos).Magnitude
                    if d <= bestD then
                        bestD = d
                        best = ch
                    end
                end
            end
        end
        return best
    end

    local function startPendingCola(model, isItemCola, elapsedOffset)
        local st = trackedStatus[model]
        if not st then
            return
        end
        local now = os.clock()
        local offset = math.max(0, tonumber(elapsedOffset) or 0)
        if st.PendingSpeed and st.PendingSpeed.IsItem == isItemCola and (now - (st.PendingSpeed.CreatedAt or 0)) < 2.2 then
            return
        end
        if isItemCola then
            -- Item Bloxy Cola: 4.0s drink -> Speed 2 (10s), or Speed 1 (10s) in LMS; cancels if hit or unequipped
            st.PendingSpeed = {
                IsItem = true,
                CancelOnHit = true,
                CreatedAt = now - offset,
                StartsAt = now + math.max(0, 4.0 - offset),
                Duration = 10.0,
            }
        else
            -- Noob Bloxy Cola ability: ~2.1s drink -> Speed 1 (7s); snaps immediately when velocity jumps!
            st.PendingSpeed = {
                IsItem = false,
                CancelOnHit = false,
                CreatedAt = now - offset,
                StartsAt = now + math.max(0, 2.25 - offset),
                Level = 1,
                Duration = 7.0,
            }
        end
    end

    local function startElliotRushHourWindow(model)
        local st = trackedStatus[model]
        if not st then
            return
        end
        local now = os.clock()
        -- Strict guard: NEVER re-trigger mid-Rush Hour (prevents RushLoop from stretching 4s into 8s+!)
        if st.RushHour and now < (st.RushHour.Until + 1.0) then
            return
        end
        -- Official Elliot spec: empowered only when Killer is within 85 studs; unempowered does NOT consume charges or apply Exhausted
        local root = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
        local empowered = root and root:IsA("BasePart") and (findNearestStatusModel(KillersFolder, root.Position, 85, model) ~= nil)
        local charges = if empowered then math.clamp(st.ElliotCharges or 1, 1, 3) else 1
        st.RushHour = { StartAt = now, Duration = 4.0, Until = now + 4.0, ChargeLevel = charges, MeasuredLevel = nil, Empowered = empowered == true }
        if empowered then
            st.ElliotCharges = 1
        end
    end

    local function onStatusSoundTriggered(model, sound)
        if not model or not sound or not sound:IsA("Sound") then
            return
        end
        if not sound.IsPlaying and sound.TimePosition <= 0 and sound.Volume <= 0.01 then
            return
        end
        if sound.TimePosition > 2.5 then
            return
        end
        local now = os.clock()
        local lastFired = tonumber(sound:GetAttribute("__FT_StatusSndFiredAt"))
        if lastFired and (now - lastFired) < 0.35 then
            return
        end

        local role = getTrackedStatusRole(model)
        if not role then
            return
        end
        local hum = model:FindFirstChildOfClass("Humanoid")
        local _, _, profile = getLocomotionProfile(model, role, hum)
        local actorName = model:GetAttribute("ActorName") or model.Name
        local sid = normalizeAssetId(sound.SoundId)
        local sName = sound.Name
        local root = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
        local pos = root and root:IsA("BasePart") and root.Position or nil
        local matched = true

        -- Elliot Rush Hour -> 4.0s window; 1 charge = Spd 1, 2 charges = Spd 2, 3 charges = Spd 3 (refined by velocity)
        if (sid and profile.RushSoundIds[sid]) or sName == "RushHourStart" then
            startElliotRushHourWindow(model)
        -- Elliot Pizza Eaten -> stacks Elliot's Rush Hour charge (+1 up to 3)
        elseif sid == "18196908747" or sName == "PizzaEaten" then
            for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
                if (surv:GetAttribute("ActorName") or surv.Name) == "Elliot" then
                    local eSt = trackedStatus[surv]
                    if eSt then
                        eSt.ElliotCharges = math.clamp((eSt.ElliotCharges or 1) + 1, 1, 3)
                    end
                end
            end
        -- Item Bloxy Cola drink sound (118885902688670 on Head) -> 4s drink -> Speed 2 (10s) / Speed 1 LMS
        elseif sid == "118885902688670" then
            startPendingCola(model, true, sound.TimePosition)
        -- Noob Bloxy Cola ability windup -> Speed 1 (7s)
        elseif (sid and profile.NoobColaSoundIds[sid]) or sName == "BloxyColaWindup" then
            startPendingCola(model, false, sound.TimePosition)
        -- Noob Slateskin End -> Speed 2 (2.5s); Manual Cancel -> Speed 1 (2.5s)
        elseif (sid and profile.SlateskinEndIds[sid]) or sName == "SlateskinEnd" then
            addInferredStatus(model, "Speed", 2, 2.5)
        elseif (sid and profile.SlateskinCancelIds[sid]) or sName == "SlateskinManualCancel" then
            addInferredStatus(model, "Speed", 1, 2.5)
        -- Guest 1337 Block Success -> Speed 1 (2s) on Guest + Slowness 3 (1s) on Killer
        elseif (sid and profile.BlockSuccessIds[sid]) or sName == "BlockSuccess" then
            addInferredStatus(model, "Speed", 1, 2.0)
            if pos then
                local k = findNearestStatusModel(KillersFolder, pos, 16, model)
                if k then
                    addInferredStatus(k, "Slowness", 3, 1.0)
                end
            end
        -- Guest 1337 Charge Timeout -> Slowness 2 (4s)
        elseif (sid and profile.ChargeTimeoutIds[sid]) or sName == "ChargingTimeout" then
            addInferredStatus(model, "Slowness", 2, 4.0)
        -- 1x1x1x1 Unstable Eye -> Official spec: Speed 2 for 1.0s + Blindness 2 for 7.0s!
        elseif (sid and profile.UnstableEyeIds[sid]) or sName == "UnstableEyeActivate" or sName == "UnstableEyeMode" then
            addInferredStatus(model, "Speed", 2, 1.0)
            addInferredStatus(model, "Blindness", 2, 7.0)
        -- 1x1x1x1 Mass Infection cast -> mark timestamp so close-range 20-dmg hit gives Poisoned 5 (3s)
        elseif (sid and profile.MassInfIds[sid]) or sName == "MassInfectionActivate" then
            local st = trackedStatus[model]
            if st then st.LastMassInfAt = now end
        -- 1x1x1x1 Entanglement Hit -> Speed 2 (3s) on 1x1x1x1 + Helpless 1 (5s) & Glitched 1 (5s) on Survivor
        elseif (sid and profile.EntangleHitIds[sid]) or sName == "EntanglementHit" then
            if role == "survivor" then
                setTimerOverride(model, "Helpless", 5.0, now)
                bumpGlitchedStack(model, 1, 5.0, 0.45)
                local kName, kModel = getActiveKillerName()
                if kModel and (kName == "1x1x1x1" or kName == "1x1x1x1Masked") then
                    addInferredStatus(kModel, "Speed", 2, 3.0)
                end
            elseif pos then
                addInferredStatus(model, "Speed", 2, 3.0)
                local s = findNearestStatusModel(SurvivorsFolder, pos, 90, model)
                if s then
                    setTimerOverride(s, "Helpless", 5.0, now)
                    bumpGlitchedStack(s, 1, 5.0, 0.45)
                end
            end
        -- 1x1x1x1 Slash Hit -> Poisoned stacks +1 (5s) + Glitched stacks +1 (5s, deduped!)
        elseif (actorName == "1x1x1x1" or actorName == "1x1x1x1Masked") and ((sid and profile.OneXHitIds[sid]) or sName == "Hit") then
            if pos then
                local s = findNearestStatusModel(SurvivorsFolder, pos, 16, model)
                if s then
                    bumpPoisonStack(s, 1, 5.0)
                    bumpGlitchedStack(s, 1, 5.0, 0.50)
                end
            end
        -- John Doe Digital Footprint stepped on -> Slowness 2 (10s) + Corrupted 1 (10s) on Survivor, Speed 1 (10s) on John Doe
        elseif (sid and profile.PuddleStepIds[sid]) or sName == "PuddleStepped" then
            if role == "survivor" then
                local sSt = trackedStatus[model]
                if sSt then sSt.FootprintCorruptUntil = now + 10.0 end
                addInferredStatus(model, "Slowness", 2, 10.0)
                setTimerOverride(model, "Corrupted", 10.0, now)
            end
            local kName, kModel = getActiveKillerName()
            if kModel and kName == "JohnDoe" then
                addInferredStatus(kModel, "Speed", 1, 10.0)
            end
        -- John Doe Corrupt Energy cast -> mark spike window (15s) so any Spike hit gives John Doe Speed 1 (6s)
        elseif (actorName == "JohnDoe") and ((sid and profile.CorruptEnergyIds[sid]) or sName == "CorruptEnergy" or sName == "CorruptEnergySummon") then
            local st = trackedStatus[model]
            if st then st.LastCorruptEnergyAt = now end
        -- John Doe Unstoppable StunEnded -> Speed 1 for (3 + living Sentinels) seconds!
        elseif (sid and profile.StunEndedIds[sid]) or sName == "StunEnded" then
            addInferredStatus(model, "Speed", 1, 3.0 + countLivingSentinels())
        -- Slasher Raging Pace start -> suppress velocity Speed while Enraged (EnragedSpeed=19 walk)
        elseif (actorName == "Slasher" or actorName == "Jason" or actorName == "SlasherMasked") and ((sid and profile.SlasherEnrageIds[sid]) or sName == "EnragedStart") then
            local st = trackedStatus[model]
            if st then
                st.SuppressVelSpeedUntil = now + 14.0
                st.VelSpeed = nil
            end
        -- Slasher Behead (ONLY match explicit "Behead" sound name if not the shared Swing ID 112809109188560; primary detection is Behead anim in updateKillerGlobalTrackers!)
        elseif (actorName == "Slasher" or actorName == "Jason" or actorName == "SlasherMasked") and sName == "Behead" and sid ~= "112809109188560" then
            local st = trackedStatus[model]
            if st then st.LastSlasherBeheadAt = now end
            addInferredStatus(model, "Slowness", 1, 2.0)
            if pos then
                local s = findNearestStatusModel(SurvivorsFolder, pos, 18, model)
                if s then
                    setTimerOverride(s, "Helpless", 8.0, now)
                end
            end
        -- Slasher Gashing Wound Hit -> marks Gashing timestamp so NO Bleeding is falsely applied!
        elseif (actorName == "Slasher" or actorName == "Jason" or actorName == "SlasherMasked") and ((sid and profile.SlasherGashIds[sid]) or sName == "GashingWoundHit") then
            local st = trackedStatus[model]
            if st then st.LastSlasherGashAt = now end
        -- Slasher normal Slash Hit -> Bleeding 1..5 stackable (5.0s) ONLY when NOT Behead and NOT Gashing Wound!
        elseif (actorName == "Slasher" or actorName == "Jason" or actorName == "SlasherMasked") and ((sid and profile.SlasherHitIds[sid]) or sName == "Hit") then
            local st = trackedStatus[model]
            if pos then
                local s = findNearestStatusModel(SurvivorsFolder, pos, 16, model)
                if s then
                    applySlasherSlashBleed(s, st, now)
                end
            end
        -- Two Time Second Life Respawn -> Speed 2 (6s) + Vulnerable 5 (12s)
        elseif actorName == "TwoTime" and ((sid and profile.TwoTimeRespawnIds[sid]) or sName == "Respawn") then
            addInferredStatus(model, "Speed", 2, 6.0, now)
            setTimerOverride(model, "Vulnerable", 12.0, now)
        -- Nosferatu Ascension Dive Miss -> Slowness 3 + Helpless 1 (3s); Manual Exit -> Slowness 3 + Helpless 1 (4s)
        elseif (sid and profile.AscentMissIds[sid]) or sName == "AscentBiteMiss" then
            addInferredStatus(model, "Slowness", 3, 3.0)
            setTimerOverride(model, "Helpless", 3.0, now)
        elseif (sid and profile.AscentExitIds[sid]) or sName == "AscentDetransform" then
            addInferredStatus(model, "Slowness", 3, 4.0)
            setTimerOverride(model, "Helpless", 4.0, now)
        -- Sixer Demonic Pursuit Hit / Cutscene -> Hemorrhage stacks ONLY if Survivor already had Hemorrhage (1st hit stays 1!)
        elseif (actorName == "Sixer" or actorName == "SixerMasked") and ((sid and profile.PursuitHitIds[sid]) or sName == "DemonicPursuitHit" or sName == "DemonicPursuitCutscene") then
            if pos then
                local s = findNearestStatusModel(SurvivorsFolder, pos, 22, model)
                if s then
                    bumpHemorrhageStack(s, "Pursuit", 2.0)
                end
            end
        -- Sixer Infernal Cry Hit -> Official spec: Blindness 2 (4s / 6s BloodHunt) on Survivor + Speed 1 (2s) & Strength 1 (6s) on Sixer in BloodHunt
        elseif (sid and profile.CryHitIds[sid]) or sName == "CryHit" then
            local bh = workspace:GetAttribute("BloodHuntActive") == true
            local blindDur = if bh then 6.0 else 4.0
            if model.Parent == SurvivorsFolder then
                addInferredStatus(model, "Blindness", 2, blindDur)
            elseif pos then
                local s = findNearestStatusModel(SurvivorsFolder, pos, 75, model)
                if s then
                    addInferredStatus(s, "Blindness", 2, blindDur)
                end
                if bh then
                    addInferredStatus(model, "Speed", 1, 2.0)
                    addInferredStatus(model, "Strength", 1, 6.0)
                end
            end
        -- c00lkidd Corrupt Nature Hit -> Slowness 1 (4s)
        elseif (sid and profile.CorruptHitIds[sid]) or sName == "CorruptHit" then
            if model.Parent == SurvivorsFolder then
                addInferredStatus(model, "Slowness", 1, 4.0)
            elseif pos then
                local s = findNearestStatusModel(SurvivorsFolder, pos, 22, model)
                if s then
                    addInferredStatus(s, "Slowness", 1, 4.0)
                end
            end
        -- c00lkidd Walkspeed Override Hit -> Burning 1 (8s); Miss/Collide -> Slowness 1 (3s) + Helpless 1 (3s)
        elseif (sid and profile.WsoHitIds[sid]) or sName == "WalkspeedOverrideHit" then
            if pos then
                local s = findNearestStatusModel(SurvivorsFolder, pos, 18, model)
                if s then
                    setTimerOverride(s, "Burning", 8.0, now)
                end
            end
        elseif (sid and profile.WsoMissIds[sid]) or sName == "WalkspeedOverrideTimeout" or sName == "WalkspeedOverrideCollide" then
            addInferredStatus(model, "Slowness", 1, 3.0)
            setTimerOverride(model, "Helpless", 3.0, now)
        -- c00lkidd Pizza Delivery Minion Hit -> Burning 3 (3s) + Slowness 1 (3s)
        elseif (sid and profile.PizzaMinionHitIds[sid]) or sName == "PizzaDeliveryMinionHit" then
            if model.Parent == SurvivorsFolder then
                addInferredStatus(model, "Slowness", 1, 3.0)
                addInferredStatus(model, "Burning", 3, 3.0)
            elseif pos then
                local s = findNearestStatusModel(SurvivorsFolder, pos, 14, model)
                if s then
                    addInferredStatus(s, "Slowness", 1, 3.0)
                    addInferredStatus(s, "Burning", 3, 3.0)
                end
            end
        -- Helperbot Pulse release / positive hit -> Regen 1 for exact Pulse level duration (Lv1=5s, Lv2=6s, Lv3=7s)!
        elseif (sid and profile.HelperbotPulseIds[sid]) or sid == "100185762426837" or sName == "Pulse" then
            if actorName == "Helperbot" then
                markHelperbotPulseReleased(model, now)
            end
        elseif (sid and profile.HelperbotInspireDoneIds[sid]) or sid == "111055614415234" or sName == "InspireBarDone" then
            if actorName == "Helperbot" then
                bumpHelperbotPulseCharge(model, now)
            else
                for _, hb in ipairs(SurvivorsFolder:GetChildren()) do
                    if (hb:GetAttribute("ActorName") or hb.Name) == "Helperbot" then
                        bumpHelperbotPulseCharge(hb, now)
                    end
                end
            end
        elseif (sid and profile.PulsePosIds[sid]) or sName == "PulseHitPositive" then
            if model.Parent == SurvivorsFolder and (model:GetAttribute("ActorName") or model.Name) ~= "Veeronica" then
                local dur = getHelperbotPulseDuration()
                local st = trackedStatus[model]
                if st then st.TickRegen = nil end
                addInferredStatus(model, "Regeneration", 1, dur, now)
            end
        -- Noli Observant Teleport -> exact ObservantStatusThresholds Hallucination 1/2/3 (15s)
        elseif (actorName == "Noli" or actorName == "NoliMasked") and ((sid and profile.ObservantTpIds[sid]) or sName == "Teleport") then
            if pos then
                applyObservantHallucinationFromPos(pos)
            end
        elseif (actorName == "Noli" or actorName == "NoliMasked") and ((sid and profile.ObservantChanIds[sid]) or sName == "ObservantTeleportChannel") then
            local st = trackedStatus[model]
            if st then
                st.PendingObservantAt = now + 1.48
            end
        -- Noli Void Rush Slam (Cutscene) OR Noli M1 (Stab Hit) -> Hallucination ENDS INSTANTLY!
        elseif (actorName == "Noli" or actorName == "NoliMasked") and ((sid and profile.VoidRushSlamIds[sid]) or sName == "VoidRushCutscene" or (sid and profile.NoliM1HitIds[sid]) or sName == "Hit") then
            if pos then
                local s = findNearestStatusModel(SurvivorsFolder, pos, 20, model)
                if s then
                    clearHallucination(s, now)
                end
            end
        -- Noli Void Rush Weak Hit -> Hallucination 2 (20s) on first hit, then stacks to 3 on repeat hit
        elseif (actorName == "Noli" or actorName == "NoliMasked") and ((sid and profile.VoidRushHitIds[sid]) or string.sub(sName, 1, 15) == "VoidRushWeakHit") then
            if pos then
                local s = findNearestStatusModel(SurvivorsFolder, pos, 20, model)
                if s then
                    applyVoidRushHallucination(s, now)
                end
            end
        else
            matched = false
        end

        if matched then
            sound:SetAttribute("__FT_StatusSndFiredAt", now)
        end
    end

    local function checkTripwireTriggerAttr(model, attrName)
        if string.sub(attrName, 1, 19) ~= "TripwireTriggerTime" then
            return
        end
        local ts = tonumber(model:GetAttribute(attrName))
        if not ts then
            return
        end
        local st = trackedStatus[model]
        if not st then
            return
        end
        st.SeenTripwireTimes = st.SeenTripwireTimes or {}
        if st.SeenTripwireTimes[attrName] == ts then
            return
        end
        st.SeenTripwireTimes[attrName] = ts
        local serverNow = workspace:GetServerTimeNow()
        local age = serverNow - ts
        if age < -5 or age > 4.2 then
            local altAge = os.time() - ts
            if altAge >= -2 and altAge <= 4.2 then
                age = math.max(0, altAge)
            else
                return
            end
        end
        local elapsed = math.max(0, age)
        local tripDur = 4.0 * getTaphMultiPenalty()
        if elapsed < tripDur then
            addInferredStatus(model, "Slowness", 2, tripDur, os.clock() - elapsed)
        end
    end

    -- World-level Sound Watcher (catches CorruptHit, PizzaEaten, CryHit, SentryShoot, PulseHitPositive, etc. parented to workspace/projectiles!)
    local SENTRY_SHOOT_IDS = {
        ["137901710960210"] = true, ["123493026071120"] = true, ["122905010704192"] = true,
        ["129710089400477"] = true, ["137224384595390"] = true, ["109839501511359"] = true,
    }
    local function getWorldSoundPos(snd)
        local par = snd.Parent
        if par then
            if par:IsA("Attachment") then
                return par.WorldPosition
            elseif par:IsA("BasePart") then
                return par.Position
            elseif par:IsA("Model") then
                local pp = par.PrimaryPart or par:FindFirstChildWhichIsA("BasePart")
                if pp then return pp.Position end
            end
        end
        return nil
    end
    local function handleWorldSound(snd)
        if not snd or not snd:IsA("Sound") then
            return
        end
        if snd:IsDescendantOf(SurvivorsFolder) or snd:IsDescendantOf(KillersFolder) then
            return
        end
        local now = os.clock()
        if tonumber(snd:GetAttribute("__FT_WorldSndDone")) then
            return
        end
        local sid = normalizeAssetId(snd.SoundId)
        local sName = snd.Name
        local pos = getWorldSoundPos(snd)
        local matched = true

        -- c00lkidd Corrupt Nature hit -> Slowness 1 (4s)
        if sid == "111104117703814" or sName == "CorruptHit" then
            local target = if pos then findNearestStatusModel(SurvivorsFolder, pos, 28) else nil
            if target then
                addInferredStatus(target, "Slowness", 1, 4.0)
            end
        -- Elliot Pizza Eaten -> stack Elliot Rush Hour charge (+1 up to 3)
        elseif sid == "18196908747" or sName == "PizzaEaten" then
            for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
                if (surv:GetAttribute("ActorName") or surv.Name) == "Elliot" and trackedStatus[surv] then
                    trackedStatus[surv].ElliotCharges = math.clamp((trackedStatus[surv].ElliotCharges or 1) + 1, 1, 3)
                end
            end
        -- Helperbot Pulse release / charge done / hit (world-parented sounds!)
        elseif sid == "100185762426837" or sName == "Pulse" then
            local hb = if pos then findNearestStatusModel(SurvivorsFolder, pos, 20) else nil
            if hb and (hb:GetAttribute("ActorName") or hb.Name) == "Helperbot" then
                markHelperbotPulseReleased(hb, now)
            else
                for _, s in ipairs(SurvivorsFolder:GetChildren()) do
                    if (s:GetAttribute("ActorName") or s.Name) == "Helperbot" then
                        markHelperbotPulseReleased(s, now)
                    end
                end
            end
        elseif sid == "111055614415234" or sName == "InspireBarDone" then
            for _, s in ipairs(SurvivorsFolder:GetChildren()) do
                if (s:GetAttribute("ActorName") or s.Name) == "Helperbot" then
                    bumpHelperbotPulseCharge(s, now)
                end
            end
        elseif sid == "124629910282687" or sName == "PulseHitPositive" then
            local target = if pos then findNearestStatusModel(SurvivorsFolder, pos, 25) else nil
            if target and (target:GetAttribute("ActorName") or target.Name) ~= "Veeronica" then
                local st = trackedStatus[target]
                if st then st.TickRegen = nil end
                addInferredStatus(target, "Regeneration", 1, getHelperbotPulseDuration(), now)
            end
        -- Sixer Infernal Cry hit (parented to workspace!) -> Blindness 2 (4s / 6s) + BloodHunt Sixer buffs
        elseif sid == "118681146051975" or sName == "CryHit" then
            local bh = workspace:GetAttribute("BloodHuntActive") == true
            local kName, kModel = getActiveKillerName()
            if bh and kModel and (kName == "Sixer" or kName == "SixerMasked") then
                addInferredStatus(kModel, "Speed", 1, 2.0)
                addInferredStatus(kModel, "Strength", 1, 6.0)
            end
            if pos then
                local s = findNearestStatusModel(SurvivorsFolder, pos, 30)
                if s then
                    addInferredStatus(s, "Blindness", 2, if bh then 6.0 else 4.0)
                end
            end
        -- 1x1x1x1 Entanglement Hit -> Speed 2 (3s) on 1x1x1x1 + Helpless 1 (5s) & Glitched 1 (5s) on Survivor
        elseif sid == "129108619555351" or sName == "EntanglementHit" then
            local kName, kModel = getActiveKillerName()
            if kModel and (kName == "1x1x1x1" or kName == "1x1x1x1Masked") then
                addInferredStatus(kModel, "Speed", 2, 3.0)
            end
            if pos then
                local s = findNearestStatusModel(SurvivorsFolder, pos, 25)
                if s then
                    setTimerOverride(s, "Helpless", 5.0, now)
                    bumpGlitchedStack(s, 1, 5.0, 0.45)
                end
            end
        -- John Doe Digital Footprint stepped sound (base + all John Doe skin overrides)
        elseif sid == "71022815159385" or sid == "130947223480047"
            or sid == "100270933047659" or sid == "117792027114817" or sid == "119779162248488"
            or sid == "133859255428383" or sid == "73908810748154"
            or sName == "PuddleStepped"
        then
            local kName, kModel = getActiveKillerName()
            if kModel and kName == "JohnDoe" then
                addInferredStatus(kModel, "Speed", 1, 10.0)
            end
            if pos then
                local s = findNearestStatusModel(SurvivorsFolder, pos, 20)
                if s then
                    if trackedStatus[s] then trackedStatus[s].FootprintCorruptUntil = now + 10.0 end
                    addInferredStatus(s, "Slowness", 2, 10.0)
                    setTimerOverride(s, "Corrupted", 10.0, now)
                end
            end
        -- John Doe Corrupt Energy spike summon sound in workspace -> mark spike window (15s)
        elseif sid == "123269875109105" or sid == "108312478396518" or sid == "96198271828971" or sName == "CorruptEnergySummon" then
            local kName, kModel = getActiveKillerName()
            if kModel and kName == "JohnDoe" and trackedStatus[kModel] then
                trackedStatus[kModel].LastCorruptEnergyAt = now
            end
        -- c00lkidd Pizza Delivery Minion Hit -> Burning 3 (3s) + Slowness 1 (3s)
        elseif sid == "103736328206432" or sName == "PizzaDeliveryMinionHit" then
            if pos then
                local s = findNearestStatusModel(SurvivorsFolder, pos, 18)
                if s then
                    addInferredStatus(s, "Slowness", 1, 3.0)
                    addInferredStatus(s, "Burning", 3, 3.0)
                end
            end
        -- Builderman Sentry Shoot -> Slowness 2 (1s) on Killer (or Slowness 1 if >1 Builderman alive)
        elseif sid and SENTRY_SHOOT_IDS[sid] then
            if pos then
                local k = findNearestStatusModel(KillersFolder, pos, 68)
                if k then
                    local lvl = if countLivingSurvivorsByActor("Builderman") > 1 then 1 else 2
                    addInferredStatus(k, "Slowness", lvl, 1.0)
                end
            end
        else
            matched = false
        end

        if matched then
            snd:SetAttribute("__FT_WorldSndDone", now)
        end
    end

    ToolkitState.connect(workspace.DescendantAdded, function(d)
        if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
            return
        end
        if d:IsA("Sound") then
            handleWorldSound(d)
        end
    end)

    -- SoundService watcher: catches client-parented PuddleStepped (JohnDoe) AND InspireBarDone / Pulse (Helperbot)!
    local SoundServiceRef = game:GetService("SoundService")
    ToolkitState.connect(SoundServiceRef.ChildAdded, function(d)
        if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
            return
        end
        if d:IsA("Sound") then
            local now = os.clock()
            local sid = normalizeAssetId(d.SoundId)
            if sid == "71022815159385" or sid == "130947223480047"
                or sid == "100270933047659" or sid == "117792027114817" or sid == "119779162248488"
                or sid == "133859255428383" or sid == "73908810748154"
                or d.Name == "PuddleStepped"
            then
                local kName, kModel = getActiveKillerName()
                if kModel and kName == "JohnDoe" then
                    addInferredStatus(kModel, "Speed", 1, 10.0)
                end
            elseif sid == "111055614415234" or d.Name == "InspireBarDone" then
                for _, s in ipairs(SurvivorsFolder:GetChildren()) do
                    if (s:GetAttribute("ActorName") or s.Name) == "Helperbot" then
                        bumpHelperbotPulseCharge(s, now)
                    end
                end
            elseif sid == "100185762426837" or d.Name == "Pulse" then
                for _, s in ipairs(SurvivorsFolder:GetChildren()) do
                    if (s:GetAttribute("ActorName") or s.Name) == "Helperbot" then
                        markHelperbotPulseReleased(s, now)
                    end
                end
            end
        end
    end)

    local function wireStatusModelEvents(model)
        if not model or model:GetAttribute("__FT_StatusHookGen") == executionGeneration then
            return
        end
        model:SetAttribute("__FT_StatusHookGen", executionGeneration)

        local function hookSnd(snd)
            if not snd:IsA("Sound") or snd:GetAttribute("__FT_StatusSndGen") == executionGeneration then
                return
            end
            snd:SetAttribute("__FT_StatusSndGen", executionGeneration)
            local function check()
                if genv.__ForsakenToolkitGeneration == executionGeneration and not Library.Unloaded then
                    onStatusSoundTriggered(model, snd)
                end
            end
            ToolkitState.connect(snd.Played, check)
            ToolkitState.connect(snd:GetPropertyChangedSignal("IsPlaying"), check)
            check()
        end

        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("Sound") then
                hookSnd(d)
            end
        end
        ToolkitState.connect(model.DescendantAdded, function(d)
            if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
                return
            end
            if d:IsA("Sound") then
                hookSnd(d)
                local sfxStatus = string.match(d.Name, "^(.+)StatusSFX$")
                if sfxStatus and STATUS_STYLES[sfxStatus] then
                    local st = trackedStatus[model]
                    if st and (not st.ActiveTimers or not st.ActiveTimers[sfxStatus] or not st.ActiveTimers[sfxStatus].Exact) then
                        setTimerOverride(model, sfxStatus, STATUS_DEFAULT_DURATIONS[sfxStatus] or 8.0, os.clock())
                    end
                end
            elseif d:IsA("ParticleEmitter") and CORRUPT_FX_NAMES[d.Name] then
                -- Start/refresh Corrupted timer immediately on particle spawn (3s Trail default; 10s if Footprint)
                local st = trackedStatus[model]
                if st then
                    local now = os.clock()
                    local isFp = st.FootprintCorruptUntil and now < st.FootprintCorruptUntil
                    local curC = st.ActiveTimers and st.ActiveTimers.Corrupted
                    if not curC or (not isFp and (now - curC.StartAt) > 0.55) then
                        setTimerOverride(model, "Corrupted", if isFp then 10.0 else 3.0, now)
                    end
                end
            end
        end)

        -- Watch TripwireTriggerTime*, VoidRushState, AbilitiesDisabled (Helpless), Stunned, HemmorhageProgress
        for attrName in pairs(model:GetAttributes()) do
            checkTripwireTriggerAttr(model, attrName)
        end
        ToolkitState.connect(model.AttributeChanged, function(attrName)
            if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
                return
            end
            checkTripwireTriggerAttr(model, attrName)
            local st = trackedStatus[model]
            local now = os.clock()
            if attrName == "VoidRushState" then
                local vr = model:GetAttribute("VoidRushState")
                if vr == "Hit" or vr == "Combo" then
                    local root = model:FindFirstChild("HumanoidRootPart")
                    if root and root:IsA("BasePart") then
                        local hitSurv = findNearestStatusModel(SurvivorsFolder, root.Position, 18, model)
                        if hitSurv then
                            applyVoidRushHallucination(hitSurv, now)
                        end
                    end
                end
            elseif attrName == "Stunned" then
                if st and st.ActiveTimers then
                    if model:GetAttribute("Stunned") == true then
                        local dur = if model.Name == "JohnDoe" then 2.175 else 3.5
                        setTimerOverride(model, "Stunned", dur, now)
                    else
                        st.ActiveTimers.Stunned = nil
                    end
                end
            elseif attrName == "AbilitiesDisabled" then
                if st then
                    if model:GetAttribute("AbilitiesDisabled") == true then
                        -- If Behead's AbilitiesDisabled replicated 1 frame after a 25-dmg Slasher hit, cleanly revert the pre-bump Bleeding state!
                        if st.PrevBleedBeforeBump and (now - st.PrevBleedBeforeBump.At) < 0.65 then
                            local kName = getActiveKillerName()
                            if kName == "Slasher" or kName == "Jason" or kName == "SlasherMasked" then
                                st.Inferred = st.Inferred or {}
                                st.Inferred.Bleeding = st.PrevBleedBeforeBump.Entry
                                st.PrevBleedBeforeBump = nil
                            end
                        end
                        if not st.ActiveTimers or not st.ActiveTimers.Helpless or not st.ActiveTimers.Helpless.Exact then
                            local role = getTrackedStatusRole(model)
                            local dur = 3.0
                            if role == "survivor" then
                                local kName = getActiveKillerName()
                                if kName == "Slasher" or kName == "Jason" or kName == "SlasherMasked" then
                                    dur = 8.0
                                elseif kName == "1x1x1x1" or kName == "1x1x1x1Masked" then
                                    dur = 5.0
                                elseif kName == "Stalker" then
                                    dur = 10.0
                                else
                                    dur = 5.0
                                end
                            elseif role == "killer" then
                                dur = 3.0 * getTaphMultiPenalty()
                            end
                            setTimerOverride(model, "Helpless", dur, now)
                        end
                    elseif st.ActiveTimers then
                        st.ActiveTimers.Helpless = nil
                    end
                end
            elseif attrName == "HemmorhageProgress" then
                if st then
                    if model:GetAttribute("HemmorhageProgress") == nil then
                        st.HemoStackLevel = nil
                        st.HemoMeasuredLevel = nil
                        st.HemoAppliedAt = nil
                        st.HemoUntil = nil
                        st.HemoDuration = nil
                        st.HemoPursuitHit = nil
                        st.LastHardDmgAt = nil
                        st.HardDmgSamples = nil
                    else
                        if not st.HemoStackLevel then
                            st.HemoStackLevel = 1
                            st.HemoAppliedAt = now
                        end
                        if not st.HemoUntil then
                            refreshHemorrhageTimer(model, now)
                        end
                    end
                end
            end
        end)

        -- Two Time: Uncrouch within 30 studs -> Speed 2 (1s); Second Life (MaxHealth 80 -> 50) -> Speed 2 (6s) + Vulnerable 5 (12s)
        if model.Name == "TwoTime" or (model:GetAttribute("ActorName") == "TwoTime") then
            ToolkitState.connect(model:GetAttributeChangedSignal("Crouching"), function()
                if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
                    return
                end
                local st = trackedStatus[model]
                if not st then
                    return
                end
                local crouching = model:GetAttribute("Crouching") == true
                if crouching then
                    st.WasCrouching = true
                elseif st.WasCrouching then
                    st.WasCrouching = false
                    local root = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
                    if root and root:IsA("BasePart") and findNearestStatusModel(KillersFolder, root.Position, 30, model) then
                        addInferredStatus(model, "Speed", 2, 1.0)
                    end
                end
            end)
            local ttHum = model:FindFirstChildOfClass("Humanoid")
            if ttHum then
                local prevMaxHp = ttHum.MaxHealth
                ToolkitState.connect(ttHum:GetPropertyChangedSignal("MaxHealth"), function()
                    if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
                        return
                    end
                    local newMax = ttHum.MaxHealth
                    if prevMaxHp >= 70 and newMax <= 55 and newMax > 0 then
                        local now = os.clock()
                        local st = trackedStatus[model]
                        if st then
                            st.Inferred = {}
                            st.TickBleed = nil
                            st.TickRegen = nil
                        end
                        addInferredStatus(model, "Speed", 2, 6.0, now)
                        setTimerOverride(model, "Vulnerable", 12.0, now)
                    end
                    prevMaxHp = newMax
                end)
            end
        end

        local hum = model:FindFirstChildOfClass("Humanoid")
        if hum then
            -- Measure Hemorrhage Level (1-3) from 3 consecutive consistent HardDamage tick intervals ONLY after Demonic Pursuit (Eviscerate cannot stack!)
            -- Hemmorhage.luau L754: interval = 0.8 / (0.5 + Level / 2) => Lv1=0.800s, Lv2=0.533s, Lv3=0.400s
            local prevHardDmg = tonumber(hum:GetAttribute("HardDamage")) or 0
            ToolkitState.connect(hum:GetAttributeChangedSignal("HardDamage"), function()
                if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
                    return
                end
                local st = trackedStatus[model]
                if not st then
                    return
                end
                local curHd = tonumber(hum:GetAttribute("HardDamage")) or 0
                local delta = curHd - prevHardDmg
                prevHardDmg = curHd
                if delta >= 0.8 and delta <= 1.2 and model:GetAttribute("HemmorhageProgress") ~= nil then
                    local now = os.clock()
                    if st.LastHardDmgAt and st.HemoPursuitHit == true then
                        local dt = now - st.LastHardDmgAt
                        if dt >= 0.25 and dt <= 1.10 then
                            st.HardDmgSamples = st.HardDmgSamples or {}
                            table.insert(st.HardDmgSamples, dt)
                            if #st.HardDmgSamples > 3 then
                                table.remove(st.HardDmgSamples, 1)
                            end
                            if #st.HardDmgSamples == 3 then
                                local avgDt = (st.HardDmgSamples[1] + st.HardDmgSamples[2] + st.HardDmgSamples[3]) / 3
                                local estLvl = if avgDt <= 0.45 then 3 elseif avgDt <= 0.62 then 2 else 1
                                st.HemoMeasuredLevel = estLvl
                                st.HemoStackLevel = math.max(st.HemoStackLevel or 1, estLvl)
                            end
                        end
                    end
                    st.LastHardDmgAt = now
                end
            end)
        end

        if hum then
            local prevHp = hum.Health
            ToolkitState.connect(hum.HealthChanged, function(newHp)
                if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
                    return
                end
                local st = trackedStatus[model]
                if not st then
                    prevHp = newHp
                    return
                end
                local now = os.clock()
                local dh = newHp - prevHp
                prevHp = newHp
                local isLocal = (model == LocalPlayer.Character)
                if newHp <= 0 then
                    st.PendingSpeed = nil
                    st.TickRegen = nil
                    st.TickBleed = nil
                    -- Official Slasher Behead spec: Behead does NOT slow Slasher down if it kills a Survivor!
                    local kName, kModel = getActiveKillerName()
                    if kModel and (kName == "Slasher" or kName == "Jason" or kName == "SlasherMasked") then
                        local kSt = trackedStatus[kModel]
                        if kSt and kSt.LastSlasherBeheadAt and (now - kSt.LastSlasherBeheadAt) < 1.25 and kSt.Inferred then
                            kSt.Inferred.Slowness = nil
                        end
                    end
                    return
                end

                local role = getTrackedStatusRole(model)
                -- Damage taken
                if dh < -0.5 then
                    local dmg = -dh
                    if not isLocal then
                        -- Cancel Item Bloxy Cola if hit during drink
                        if st.PendingSpeed and st.PendingSpeed.CancelOnHit then
                            st.PendingSpeed = nil
                        end
                        -- Suppress Survivor on-hit speed boost AND brief knockback/hit-deceleration fake Slowness!
                        if role == "survivor" and dmg >= 4.5 then
                            st.SuppressVelSpeedUntil = now + 2.25
                            st.SuppressVelSlowUntil = now + 0.90
                            st.VelSpeed = nil
                            st.VelSlow = nil
                            st.SpeedSamples = {}
                            st.PosHistory = {}
                        end
                    end

                    -- Killer-specific ability hit detection on ALL Survivors (including LocalPlayer so Killer gets Speed/Slowness buffs when hitting YOU!)
                    if role == "survivor" and dmg >= 4.4 then
                        local kName, kModel = getActiveKillerName()
                        local kSt = kModel and trackedStatus[kModel] or nil
                        local root = model:FindFirstChild("HumanoidRootPart")
                        local kRoot = kModel and kModel:FindFirstChild("HumanoidRootPart")
                        local dist = (root and kRoot) and (root.Position - kRoot.Position).Magnitude or 999
                        if kName == "Sixer" or kName == "SixerMasked" then
                            if dist <= 22 and dmg >= 9.0 and dmg <= 11.0 then
                                -- Eviscerate: gives Hemorrhage 1 (100s) ONLY — does NOT stack! Only Demonic Pursuit stacks Hemorrhage.
                                if not isLocal then
                                    refreshHemorrhageTimer(model, now)
                                end
                                if kModel then
                                    addInferredStatus(kModel, "Slowness", 1, 1.25)
                                end
                            end
                        elseif kName == "Noli" or kName == "NoliMasked" then
                            if not isLocal and dist <= 22 and dmg >= 23.0 and dmg <= 45.0 then
                                clearHallucination(model, now)
                            end
                        elseif kName == "1x1x1x1" or kName == "1x1x1x1Masked" then
                            local recentMassInf = kSt and kSt.LastMassInfAt and (now - kSt.LastMassInfAt) < 3.2
                            if recentMassInf and dist <= 16 and dmg >= 19.0 and dmg <= 22.0 then
                                if not isLocal then
                                    bumpPoisonStack(model, 0, 3.0, 5)
                                    bumpGlitchedStack(model, 2, 6.0, 0.45)
                                end
                            elseif recentMassInf and (dmg >= 14.0 and dmg <= 36.0) then
                                if not isLocal then
                                    bumpPoisonStack(model, 1, 4.0)
                                    bumpGlitchedStack(model, 1, 5.0, 0.45)
                                end
                                if kModel then
                                    addInferredStatus(kModel, "Speed", 2, 1.5)
                                end
                            elseif not isLocal and dist <= 18 and dmg >= 12.0 and dmg <= 28.0 then
                                bumpPoisonStack(model, 1, 5.0)
                                bumpGlitchedStack(model, 1, 5.0, 0.50)
                            end
                        elseif kName == "Slasher" or kName == "Jason" or kName == "SlasherMasked" then
                            if not isLocal and dist <= 18 and dmg >= 9.0 and dmg <= 32.0 then
                                applySlasherSlashBleed(model, kSt, now)
                            end
                        elseif kName == "c00lkidd" or kName == "c00lkiddMasked" then
                            if not isLocal and dmg >= 14.0 and dmg <= 16.0 then
                                addInferredStatus(model, "Slowness", 1, 4.0)
                            end
                        elseif kName == "JohnDoe" then
                            -- Corrupt Energy spike hit deals 8 base dmg (4.8 with Jane Shatterpoint, 6.4 with Res, up to 13 with Weak) -> Speed 1 (6s) on John Doe!
                            local spikesActive = kSt and kSt.LastCorruptEnergyAt and (now - kSt.LastCorruptEnergyAt) <= 15.5
                            if kModel and ((dmg >= 7.0 and dmg <= 9.0) or (spikesActive and dmg >= 4.4 and dmg <= 13.5)) then
                                addInferredStatus(kModel, "Speed", 1, 6.0)
                            end
                        elseif kName == "Stalker" then
                            if not isLocal and dist <= 18 then
                                if dmg >= 23.0 and dmg <= 27.0 then
                                    setTimerOverride(model, "Helpless", 10.0, now)
                                elseif dmg >= 9.0 and dmg <= 11.0 then
                                    setTimerOverride(model, "Helpless", 6.0, now)
                                end
                            end
                        end
                        if not isLocal and (model:GetAttribute("ActorName") or model.Name) == "Veeronica" and dmg >= 4.5 and dmg <= 5.5 and dist > 16 then
                            addInferredStatus(model, "Slowness", 4, 2.5)
                        end
                    end

                    -- DoT tick analysis (Poisoned 1-5 vs Bleeding 1-5, non-local only)
                    if not isLocal and dmg >= 1.7 and dmg <= 4.3 then
                        if st.LastKnownPoisoned == true then
                            local prevP = st.LastPoisonTick
                            if prevP and (now - prevP.Time) >= 0.60 and (now - prevP.Time) <= 1.20 then
                                local dt = now - prevP.Time
                                local pLvl = if dmg >= 3.75 then 5
                                    elseif dmg >= 3.25 then 4
                                    elseif dmg >= 2.60 then 3
                                    elseif dt <= 0.955 then 2
                                    else 1
                                st.PoisonMeasuredLevel = pLvl
                            end
                            st.LastPoisonTick = { Time = now, Dmg = dmg }
                        elseif newHp >= 9.8 and st.LastKnownOtherDot ~= true then
                            local prev = st.LastBleedTick
                            if prev and (now - prev.Time) >= 0.45 and (now - prev.Time) <= 1.25 then
                                local dt = now - prev.Time
                                local lvl = if dmg >= 3.7 then 5
                                    elseif dmg >= 3.1 then 4
                                    elseif dmg >= 2.55 then 3
                                    elseif dt <= 0.94 then 2
                                    else 1
                                local kName = getActiveKillerName()
                                local estDur = if (kName == "Slasher" or kName == "Jason" or kName == "SlasherMasked") then 5.0 else 10.0
                                -- Tick #1 occurs 1 tick AFTER status started, so true start is (prev.Time - dt), eliminating 1.0s lateness!
                                local startAt = (st.TickBleed and now < st.TickBleed.Until and st.TickBleed.StartAt) or (prev.Time - dt)
                                st.TickBleed = { Level = lvl, StartAt = startAt, Duration = estDur, Until = now + 1.35 }
                            end
                            st.LastBleedTick = { Time = now, Dmg = dmg }
                        end
                    end
                -- Healing received -> Regeneration exact table: 3 / 3.5 / 4 / 4.5 / 5.25 HP (non-local only)
                elseif not isLocal and dh > 0.5 then
                    if dh >= 1.8 and dh <= 6.2 then
                        local prev = st.LastHealTick
                        if prev and (now - prev.Time) >= 0.45 and (now - prev.Time) <= 1.30 then
                            local dt = now - prev.Time
                            local lvl = if dh >= 4.85 then 5
                                elseif dh >= 4.25 then 4
                                elseif dh >= 3.75 then 3
                                elseif dh >= 3.25 then 2
                                else 1
                            local startAt = (st.TickRegen and now < st.TickRegen.Until and st.TickRegen.StartAt) or (prev.Time - dt)
                            local resFolder = model:FindFirstChild("ResistanceMultipliers")
                            local hasRes = resFolder and resFolder:FindFirstChild("ResistanceStatus") ~= nil
                            local estRegenDur = if (hasRes and countLivingSurvivorsByActor("Helperbot") >= 1 and lvl == 1) then getHelperbotPulseDuration() else 10.0
                            st.TickRegen = { Level = lvl, StartAt = startAt, Duration = estRegenDur, Until = now + 1.35 }
                        end
                        st.LastHealTick = { Time = now, Heal = dh }
                    end
                end
            end)
        end
    end

    -- Universal Map Hazard Engine: reads exact workspace.Map.Ingame.Map.Config.Hazards + OBB check (works on CanQuery=false parts!)
    local cachedHazardMap = nil
    local cachedHazards = {} -- { { Parts = {BasePart...}, Effects = { { Name, Level, Duration, ApplicableTo }... } } }

    local function refreshMapHazardCache()
        local ingame = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Ingame")
        local mapModel = ingame and ingame:FindFirstChild("Map")
        if mapModel == cachedHazardMap then
            return
        end
        cachedHazardMap = mapModel
        cachedHazards = {}
        if not mapModel then
            return
        end
        local cfgMod = mapModel:FindFirstChild("Config")
        if cfgMod and cfgMod:IsA("ModuleScript") then
            local ok, cfg = pcall(require, cfgMod)
            if ok and type(cfg) == "table" and type(cfg.Hazards) == "table" then
                for folderName, hData in pairs(cfg.Hazards) do
                    local folder = mapModel:FindFirstChild(folderName)
                    if folder and type(hData) == "table" and type(hData.StatusEffects) == "table" then
                        local parts = {}
                        for _, d in ipairs(folder:GetDescendants()) do
                            if d:IsA("BasePart") then
                                table.insert(parts, d)
                            end
                        end
                        if folder:IsA("BasePart") then
                            table.insert(parts, folder)
                        end
                        if #parts > 0 then
                            table.insert(cachedHazards, { Parts = parts, Effects = hData.StatusEffects })
                        end
                    end
                end
            end
        end
    end

    local function pointInPartOBB(part, worldPos, padXZ, padBelow, padAbove)
        if not part or not part.Parent then
            return false
        end
        local rel = part.CFrame:PointToObjectSpace(worldPos)
        local half = part.Size * 0.5
        return math.abs(rel.X) <= (half.X + (padXZ or 1.0))
            and math.abs(rel.Z) <= (half.Z + (padXZ or 1.0))
            and rel.Y >= -(half.Y + (padBelow or 1.5))
            and rel.Y <= (half.Y + (padAbove or 3.5))
    end

    local function checkMapHazardZone(model, role, st, now, root, hum)
        if not root or not root:IsA("BasePart") then
            return
        end
        refreshMapHazardCache()
        local footPos = root.Position - Vector3.new(0, 2.5, 0)
        local roleUpper = if role == "killer" then "KILLER" else "SURVIVOR"

        -- 1. Exact Map.Config.Hazards (Ultimate Assassin Grounds SlownessParts, Beachhouse Water, Poison Water, etc.)
        for _, hz in ipairs(cachedHazards) do
            local inside = false
            for _, part in ipairs(hz.Parts) do
                if pointInPartOBB(part, footPos, 1.0, 2.0, 3.8) then
                    inside = true
                    break
                end
            end
            if inside then
                for _, eff in ipairs(hz.Effects) do
                    local app = eff.ApplicableTo
                    if not app or app == "ALL" or string.upper(tostring(app)) == roleUpper then
                        local eName = eff.Name
                        local eLvl = tonumber(eff.Level) or 1
                        local eDur = tonumber(eff.Duration) or 2.0
                        if eName and STATUS_STYLES[eName] then
                            addInferredStatus(model, eName, eLvl, eDur, now, nil, true)
                        end
                    end
                end
            end
        end

        -- 2. John Doe Digital Footprints (workspace.Map.Ingame.<PlayerName>Shadows parts via OBB, works on CanQuery=false!)
        if role == "survivor" then
            local ingame = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Ingame")
            if ingame then
                for _, ch in ipairs(ingame:GetChildren()) do
                    if string.sub(ch.Name, -7) == "Shadows" then
                        for _, part in ipairs(ch:GetDescendants()) do
                            if part:IsA("BasePart") and pointInPartOBB(part, footPos, 0.8, 1.8, 3.2) then
                                st.FootprintCorruptUntil = now + 10.0
                                addInferredStatus(model, "Slowness", 2, 10.0, now)
                                setTimerOverride(model, "Corrupted", 10.0, now)
                                local kName, kModel = getActiveKillerName()
                                if kModel and kName == "JohnDoe" then
                                    addInferredStatus(kModel, "Speed", 1, 10.0, now)
                                end
                                return
                            end
                        end
                    end
                end
            end
        end
    end

    -- Runs for ALL Killers even when hideSelf == true (so playing AS Noli or Slasher still tracks Observant & Behead/GashingWound anims!)
    local function updateKillerGlobalTrackers(model, st, now)
        local root = model:FindFirstChild("HumanoidRootPart")
        if not root or not root:IsA("BasePart") then
            return
        end
        local actorName = model:GetAttribute("ActorName") or model.Name
        if actorName == "Noli" or actorName == "NoliMasked" then
            if st.PendingObservantAt and now >= st.PendingObservantAt then
                st.PendingObservantAt = nil
                if model:GetAttribute("Stunned") ~= true then
                    applyObservantHallucinationFromPos(root.Position)
                end
            elseif st.LastNoliPos and (root.Position - st.LastNoliPos).Magnitude >= 35 then
                st.PendingObservantAt = nil
                applyObservantHallucinationFromPos(root.Position)
            end
            st.LastNoliPos = root.Position
        elseif actorName == "Slasher" or actorName == "Jason" or actorName == "SlasherMasked" then
            -- Distinguish Behead & GashingWound from normal Slash via exact AnimationIds (Slash & Behead share Swing SoundId 112809109188560!)
            local hum = model:FindFirstChildOfClass("Humanoid")
            local animator = hum and hum:FindFirstChildOfClass("Animator")
            if animator then
                local _, _, profile = getLocomotionProfile(model, "killer", hum)
                for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                    if tr.IsPlaying and tr.WeightCurrent > 0.05 then
                        local animId = tr.Animation and normalizeAssetId(tr.Animation.AnimationId) or nil
                        if animId then
                            if profile.SlasherBeheadAnimIds[animId] then
                                st.LastSlasherBeheadAt = now
                                if not st.LastBeheadSlowAt or (now - st.LastBeheadSlowAt) > 1.8 then
                                    st.LastBeheadSlowAt = now
                                    addInferredStatus(model, "Slowness", 1, 2.0, now)
                                end
                            elseif profile.SlasherGashAnimIds[animId] then
                                st.LastSlasherGashAt = now
                            end
                        end
                    end
                end
            end
        end
    end

    -- Runs for ALL Survivors including LocalPlayer even when hideSelf == true (so Inspire 4s Pulse Level 1/2/3 charging & John Doe footprints ALWAYS track!)
    local function updateSurvivorGlobalTrackers(model, st, now, inspireZones)
        local actorName = model:GetAttribute("ActorName") or model.Name
        if actorName == "Helperbot" then
            if st.PulseResetAt and now >= st.PulseResetAt then
                st.PulseResetAt = nil
                st.PulseLevel = 1
            end
            local hasOwnZone = false
            for _, z in ipairs(inspireZones) do
                if z.Source == model then
                    hasOwnZone = true
                    break
                end
            end
            if not hasOwnZone then
                st.InspireContributed = nil
            end
        end

        local root = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
        if root and root:IsA("BasePart") then
            local dtInsp = if st.LastInspireTick then math.min(0.25, now - st.LastInspireTick) else 0
            st.LastInspireTick = now
            local inAnyInspire = false
            for _, z in ipairs(inspireZones) do
                if model ~= z.Source and (root.Position - z.Position).Magnitude <= z.Radius then
                    inAnyInspire = true
                    st.HasteUntil = now + 2.0
                    local hbSt = trackedStatus[z.Source]
                    if hbSt then
                        hbSt.InspireContributed = hbSt.InspireContributed or {}
                        if not hbSt.InspireContributed[model] then
                            st.InspireChargeSec = (st.InspireChargeSec or 0) + dtInsp
                            if st.InspireChargeSec >= 3.85 then
                                hbSt.InspireContributed[model] = true
                                st.InspireChargeSec = 0
                                bumpHelperbotPulseCharge(z.Source, now)
                            end
                        end
                    end
                    break
                end
            end
            if not inAnyInspire and st.InspireChargeSec and st.InspireChargeSec > 0 then
                st.InspireChargeSec = math.max(0, st.InspireChargeSec - dtInsp * 0.7)
            end
        end
    end

    -- Detect live Speed / Slowness on other players via steady horizontal movement speed vs exact base Walk/Sprint speed
    local function updateVelocitySpeedInference(model, role, st, now)
        if model == LocalPlayer.Character then
            return
        end
        local hum = model:FindFirstChildOfClass("Humanoid")
        local root = model:FindFirstChild("HumanoidRootPart")
        if not hum or hum.Health <= 0 or not root or not root:IsA("BasePart") then
            st.SpeedSamples = {}
            return
        end

        -- Map hazards (Ultimate Assassin Grounds SlownessParts, Beachhouse Water, Poison Water, John Doe Digital Footprints)
        checkMapHazardZone(model, role, st, now, root, hum)

        -- Pending delayed speed buff (Item Bloxy Cola: 4s -> Speed 2 10s / Speed 1 LMS; Noob Bloxy Cola: ~2.25s -> Speed 1 7s)
        if st.PendingSpeed then
            if st.PendingSpeed.IsItem and not model:FindFirstChild("BloxyCola") and (now - st.PendingSpeed.CreatedAt) > 0.4 and now < (st.PendingSpeed.StartsAt - 0.35) then
                st.PendingSpeed = nil
            elseif now >= st.PendingSpeed.StartsAt then
                local lvl = st.PendingSpeed.Level
                if st.PendingSpeed.IsItem then
                    lvl = if countLivingSurvivors() <= 1 then 1 else 2
                end
                addInferredStatus(model, "Speed", lvl, st.PendingSpeed.Duration, now)
                if not st.PendingSpeed.IsItem then
                    -- Official Noob Bloxy Cola spec: removes any pre-existing Slowness upon consumption
                    if st.Inferred then st.Inferred.Slowness = nil end
                    st.VelSlow = nil
                end
                st.PendingSpeed = nil
            end
        end

        local walkBase, sprintBase, profile = getLocomotionProfile(model, role, hum)

        -- Scan playing animation tracks for Rush Hour startup, Bloxy Cola, Stunned, and Walk/Run locomotion
        local animator = hum:FindFirstChildOfClass("Animator")
        local runWeight, walkWeight = 0, 0
        local playingStunAnim = false
        if animator then
            for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                if tr.IsPlaying and tr.WeightCurrent > 0.05 then
                    local animId = tr.Animation and normalizeAssetId(tr.Animation.AnimationId) or nil
                    local nm = string.lower((tr.Animation and tr.Animation.Name ~= "" and tr.Animation.Name) or tr.Name or "")
                    if animId and profile.RushAnimIds[animId] then
                        startElliotRushHourWindow(model)
                    end
                    if animId == "102123566838185" or animId == "80985800957964" then
                        startPendingCola(model, true, tr.TimePosition)
                    elseif animId and profile.NoobColaAnimIds[animId] then
                        startPendingCola(model, false, tr.TimePosition)
                    end
                    if animId and profile.StunIds[animId] then
                        playingStunAnim = true
                    end
                    if (animId and profile.RunIds[animId])
                        or string.find(nm, "run", 1, true)
                        or string.find(nm, "sprint", 1, true)
                    then
                        runWeight = math.max(runWeight, tr.WeightCurrent)
                    elseif (animId and profile.WalkIds[animId]) or string.find(nm, "walk", 1, true) then
                        walkWeight = math.max(walkWeight, tr.WeightCurrent)
                    end
                end
            end
        end
        st.PlayingStunAnim = playingStunAnim

        -- Skip velocity check during stuns, dashes, jumps, crouching, or non-locomotion movement overrides
        local humState = hum:GetState()
        if humState == Enum.HumanoidStateType.Freefall
            or humState == Enum.HumanoidStateType.Jumping
            or humState == Enum.HumanoidStateType.Physics
            or humState == Enum.HumanoidStateType.Seated
            or model:GetAttribute("Stunned") == true
            or playingStunAnim
            or model:GetAttribute("Crouching") == true
            or model:GetAttribute("C00lkiddWSOActive") == true
            or model:GetAttribute("Skating") == true
            or model:GetAttribute("IsSkating") == true
            or model:GetAttribute("Charging") == true then
            st.SpeedSamples = {}
            st.PosHistory = {}
            st.VelSpeed = nil
            st.VelSlow = nil
            return
        end
        local vr = model:GetAttribute("VoidRushState")
        if vr == "Charging" or vr == "Dashing" or vr == "Hit" or vr == "Combo" then
            st.SpeedSamples = {}
            st.PosHistory = {}
            st.VelSpeed = nil
            st.VelSlow = nil
            return
        end

        -- Check SpeedMultipliers for non-status ability slowdowns (drinking, windups, casting, blocking) and exact DirectionalMovement
        local speedMultFolder = model:FindFirstChild("SpeedMultipliers")
        local replicatedDirMult = nil
        if speedMultFolder then
            for _, nv in ipairs(speedMultFolder:GetChildren()) do
                if nv:IsA("NumberValue") then
                    local nm = nv.Name
                    if nm == "DirectionalMovement" then
                        if nv.Value > 0.5 and nv.Value <= 1.05 then
                            replicatedDirMult = nv.Value
                        end
                    elseif nm ~= "Sprinting" and nm ~= "Sprint" and nm ~= "SpeedStatus" and nm ~= "SlownessStatus" and nm ~= "SlowedStatus" then
                        if isMultiplierActive(nv) and (nv.Value < 0.96 or nv.Value > 1.04) then
                            st.SpeedSamples = {}
                            st.PosHistory = {}
                            st.VelSpeed = nil
                            st.VelSlow = nil
                            return
                        end
                    end
                end
            end
        end

        -- Strict gait classification: NEVER trigger Speed/Slowness while blending between Walk <-> Sprint <-> Stop!
        local gait = "transition"
        if runWeight >= 0.65 and walkWeight <= 0.15 then
            gait = "run"
        elseif walkWeight >= 0.65 and runWeight <= 0.15 then
            gait = "walk"
        end
        if gait ~= st.LastGait or gait == "transition" then
            if gait ~= st.LastGait then
                st.LastGait = gait
                st.GaitStableAt = now + 0.48
            end
            st.SpeedSamples = {}
            st.PosHistory = {}
            st.LastMoveDir = nil
            if gait == "transition" then
                st.VelSpeed = nil
                st.VelSlow = nil
                return
            end
        end

        local curPos = root.Position
        local vel = root.AssemblyLinearVelocity
        local horizVel = Vector3.new(vel.X, 0, vel.Z)
        local rawVelSpeed = horizVel.Magnitude
        if rawVelSpeed < 2.5 then
            st.SpeedSamples = {}
            st.PosHistory = {}
            st.LastMoveDir = nil
            st.VelSpeed = nil
            st.VelSlow = nil
            return
        end

        -- Tight 0.14s displacement window (prevents stale pre-slowdown sprint speeds leaking into Walk!)
        st.PosHistory = st.PosHistory or {}
        table.insert(st.PosHistory, { t = now, p = curPos })
        while #st.PosHistory > 2 and (now - st.PosHistory[1].t) > 0.15 do
            table.remove(st.PosHistory, 1)
        end

        if #st.PosHistory < 2 then
            return
        end
        local oldest = st.PosHistory[1]
        local dtDisp = now - oldest.t
        if dtDisp < 0.08 then
            return
        end
        local dispVec = Vector3.new(curPos.X - oldest.p.X, 0, curPos.Z - oldest.p.Z)
        local dispSpeed = dispVec.Magnitude / dtDisp
        if dispSpeed < 2.5 then
            st.SpeedSamples = {}
            st.VelSpeed = nil
            st.VelSlow = nil
            return
        end

        -- Wait until gait transition has settled completely
        if st.GaitStableAt and now < st.GaitStableAt then
            st.SpeedSamples = {}
            return
        end

        -- Reject active acceleration, deceleration, wall sliding, or sharp cornering (dispSpeed must agree with rawVelSpeed!)
        if math.abs(dispSpeed - rawVelSpeed) > 1.8 then
            st.SpeedSamples = {}
            return
        end

        local moveDir = if dispVec.Magnitude > 0.15 then dispVec.Unit elseif horizVel.Magnitude > 0.15 then horizVel.Unit else Vector3.zero
        if st.LastMoveDir and moveDir.Magnitude > 0.1 and st.LastMoveDir:Dot(moveDir) < 0.92 then
            st.LastMoveDir = moveDir
            st.SpeedSamples = {}
            return
        end
        st.LastMoveDir = moveDir

        -- Require 8 consecutive flat speed samples (~0.24s sustained steady velocity) with no drift
        local speed = (dispSpeed + rawVelSpeed) * 0.5
        st.SpeedSamples = st.SpeedSamples or {}
        table.insert(st.SpeedSamples, speed)
        if #st.SpeedSamples > 8 then
            table.remove(st.SpeedSamples, 1)
        end
        if #st.SpeedSamples < 8 then
            return
        end
        local minS, maxS, sumS = st.SpeedSamples[1], st.SpeedSamples[1], 0
        for _, sVal in ipairs(st.SpeedSamples) do
            if sVal < minS then minS = sVal end
            if sVal > maxS then maxS = sVal end
            sumS += sVal
        end
        if (maxS - minS) > 1.15 or math.abs(st.SpeedSamples[#st.SpeedSamples] - st.SpeedSamples[1]) > 0.85 then
            return
        end
        local avgSpeed = sumS / #st.SpeedSamples

        -- Account for exact DirectionalMovement (0.925x when strafing/backpedaling)
        local lookFlat = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
        local forwardDot = if (lookFlat.Magnitude > 0.05 and moveDir.Magnitude > 0.05) then moveDir:Dot(lookFlat.Unit) else 1
        local dirMult = replicatedDirMult or (if forwardDot >= 0.72 then 1.0 else 0.925)

        -- CRITICAL GUARD: if avgSpeed matches normal Walk OR normal Sprint (with strafe margin), NEVER report fake Speed/Slowness!
        local normWalkMin, normWalkMax = walkBase * 0.925 * 0.92, walkBase * 1.08
        local normSprintMin, normSprintMax = sprintBase * 0.925 * 0.92, sprintBase * 1.08
        if (avgSpeed >= normWalkMin and avgSpeed <= normWalkMax)
            or (avgSpeed >= normSprintMin and avgSpeed <= normSprintMax)
        then
            st.VelSpeed = nil
            st.VelSlow = nil
            return
        end

        local baseSpeed = if gait == "run" then sprintBase else walkBase
        local ratio = avgSpeed / baseSpeed
        if ratio > 2.15 or ratio < 0.15 then
            return
        end
        local effectiveRatio = ratio / dirMult

        -- Speed detection (effectiveRatio >= 1.085; Speed 1 = 1.10)
        if effectiveRatio >= 1.085 then
            -- Extra guard: if Walk anim is still lingering right near Sprint speed, ignore!
            if gait == "walk" and avgSpeed >= (sprintBase * 0.82) then
                return
            end
            local lvl = math.clamp(math.round((effectiveRatio - 1) * 10), 1, 10)
            -- Snap pending Noob/Item Bloxy Cola timer RIGHT ON THE EXACT FRAME the server speed boost kicks in!
            if st.PendingSpeed and now >= (st.PendingSpeed.StartsAt - 1.4) then
                local colaLvl = st.PendingSpeed.Level
                if st.PendingSpeed.IsItem then
                    colaLvl = if countLivingSurvivors() <= 1 then 1 else 2
                end
                addInferredStatus(model, "Speed", colaLvl, st.PendingSpeed.Duration, now)
                if not st.PendingSpeed.IsItem then
                    if st.Inferred then st.Inferred.Slowness = nil end
                    st.VelSlow = nil
                end
                st.PendingSpeed = nil
            end
            if st.RushHour and now < st.RushHour.Until then
                st.RushHour.MeasuredLevel = math.clamp(lvl, 1, 3)
            end
            if st.SuppressVelSpeedUntil and now < st.SuppressVelSpeedUntil then
                st.VelSpeed = nil
            else
                st.VelSpeed = { Level = lvl, Until = now + 0.30 }
                st.VelSlow = nil
            end
        -- Slowness detection (effectiveRatio <= 0.905; Slowness 1 = 0.90), suppressed briefly after damage!
        elseif effectiveRatio <= 0.905 then
            -- Extra guard: if Run anim is lingering right near Walk speed, ignore!
            if gait == "run" and avgSpeed <= (walkBase * 1.25) then
                return
            end
            if st.SuppressVelSlowUntil and now < st.SuppressVelSlowUntil then
                st.VelSlow = nil
            else
                local lvl = math.clamp(math.round((1 - effectiveRatio) * 10), 1, 9)
                st.VelSlow = { Level = lvl, Until = now + 0.30 }
                st.VelSpeed = nil
            end
        end
    end

    local function removeStatusEntry(model)
        local st = trackedStatus[model]
        if st then
            if st.Billboard then
                pcall(function()
                    st.Billboard:Destroy()
                end)
            end
            trackedStatus[model] = nil
        end
        if ToolkitState.espStack and ToolkitState.espStack[model] then
            ToolkitState.espStack[model].StatusVisible = false
            ToolkitState.espStack[model].StatusTopPx = 0
        end
    end

    local function ensureStatusEntry(model)
        local role = getTrackedStatusRole(model)
        if not role then
            return nil
        end
        local root = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
        if not root or not root:IsA("BasePart") then
            return nil
        end
        local st = trackedStatus[model]
        if st and st.Billboard and st.Billboard.Parent == statusFolder and st.Billboard.Adornee == root then
            return st
        end
        if st and st.Billboard then
            pcall(function()
                st.Billboard:Destroy()
            end)
        end

        local bb = Instance.new("BillboardGui")
        bb.Name = "StatusEsp_" .. model.Name
        bb.Adornee = root
        bb.Size = UDim2.fromOffset(220, 36)
        bb.SizeOffset = Vector2.new(0, 0.5)
        bb.StudsOffsetWorldSpace = Vector3.new(0, 4.0, 0)
        bb.StudsOffset = Vector3.zero
        bb.AlwaysOnTop = true
        bb.MaxDistance = math.clamp(tonumber(Settings.StatusEspMaxDistance) or 180, 25, 300)
        bb.ResetOnSpawn = false
        bb.Enabled = false

        local container = Instance.new("Frame")
        container.Name = "StatusContainer"
        container.AnchorPoint = Vector2.new(0.5, 1)
        container.Position = UDim2.fromScale(0.5, 1)
        container.Size = UDim2.fromOffset(220, 36)
        container.BackgroundTransparency = 1
        container.Parent = bb

        local uiScale = Instance.new("UIScale")
        uiScale.Name = "DistanceScale"
        uiScale.Scale = 1
        uiScale.Parent = container

        local torsoPart = model:FindFirstChild("Torso") or model:FindFirstChild("UpperTorso")
        local headPart = model:FindFirstChild("Head")
        local naturalPoisonGreen = (torsoPart and torsoPart:IsA("BasePart") and isPoisonGreenColor(torsoPart.Color))
            and (headPart and headPart:IsA("BasePart") and isPoisonGreenColor(headPart.Color))

        bb.Parent = statusFolder
        st = {
            Billboard = bb,
            Container = container,
            Scale = uiScale,
            Pills = {},
            HasteUntil = st and st.HasteUntil or nil,
            Inferred = st and st.Inferred or {},
            ActiveTimers = st and st.ActiveTimers or {},
            SpeedSamples = {},
            NaturalPoisonGreen = naturalPoisonGreen == true,
            LastPxH = 0,
        }
        trackedStatus[model] = st
        wireStatusModelEvents(model)
        return st
    end

    local function getOrCreatePill(st, index)
        local pill = st.Pills[index]
        if pill then
            return pill
        end
        local frame = Instance.new("Frame")
        frame.Name = "Pill_" .. tostring(index)
        frame.AutomaticSize = Enum.AutomaticSize.None
        frame.Size = UDim2.fromOffset(100, 27)
        frame.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
        frame.BackgroundTransparency = 0.2
        frame.BorderSizePixel = 0
        frame.Visible = false
        frame.Parent = st.Container

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 7)
        corner.Parent = frame

        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 1.4
        stroke.Transparency = 0.1
        stroke.Color = Color3.fromRGB(255, 255, 255)
        stroke.Parent = frame

        local label = Instance.new("TextLabel")
        label.Name = "StatusText"
        label.Position = UDim2.fromOffset(7, 1)
        label.Size = UDim2.new(0, 56, 1, -6)
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.GothamBold
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextYAlignment = Enum.TextYAlignment.Center
        label.TextScaled = false
        label.TextSize = 14
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.Text = ""
        label.Parent = frame

        local textStroke = Instance.new("UIStroke")
        textStroke.Thickness = 1.4
        textStroke.Color = Color3.fromRGB(0, 0, 0)
        textStroke.Transparency = 0.08
        textStroke.Parent = label

        -- Side millisecond countdown timer (e.g. "3.45s" or "∞")
        local timerLabel = Instance.new("TextLabel")
        timerLabel.Name = "TimerText"
        timerLabel.AnchorPoint = Vector2.new(1, 0)
        timerLabel.Position = UDim2.new(1, -7, 0, 1)
        timerLabel.Size = UDim2.new(0, 44, 1, -6)
        timerLabel.BackgroundTransparency = 1
        timerLabel.Font = Enum.Font.Code
        timerLabel.TextXAlignment = Enum.TextXAlignment.Right
        timerLabel.TextYAlignment = Enum.TextYAlignment.Center
        timerLabel.TextScaled = false
        timerLabel.TextSize = 13
        timerLabel.TextColor3 = Color3.fromRGB(235, 240, 250)
        timerLabel.Text = ""
        timerLabel.Parent = frame

        local timerTextStroke = Instance.new("UIStroke")
        timerTextStroke.Thickness = 1.3
        timerTextStroke.Color = Color3.fromRGB(0, 0, 0)
        timerTextStroke.Transparency = 0.12
        timerTextStroke.Parent = timerLabel

        -- Bottom countdown progress bar line (shrinks smoothly from 100% -> 0%)
        local timerTrack = Instance.new("Frame")
        timerTrack.Name = "TimerTrack"
        timerTrack.AnchorPoint = Vector2.new(0, 1)
        timerTrack.Position = UDim2.new(0, 4, 1, -2)
        timerTrack.Size = UDim2.new(1, -8, 0, 3)
        timerTrack.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        timerTrack.BackgroundTransparency = 0.45
        timerTrack.BorderSizePixel = 0
        timerTrack.ClipsDescendants = true
        timerTrack.Parent = frame

        local trackCorner = Instance.new("UICorner")
        trackCorner.CornerRadius = UDim.new(1, 0)
        trackCorner.Parent = timerTrack

        local timerFill = Instance.new("Frame")
        timerFill.Name = "TimerFill"
        timerFill.AnchorPoint = Vector2.new(0, 0)
        timerFill.Position = UDim2.fromScale(0, 0)
        timerFill.Size = UDim2.fromScale(1, 1)
        timerFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        timerFill.BackgroundTransparency = 0
        timerFill.BorderSizePixel = 0
        timerFill.Parent = timerTrack

        local fillCorner = Instance.new("UICorner")
        fillCorner.CornerRadius = UDim.new(1, 0)
        fillCorner.Parent = timerFill

        pill = { Frame = frame, Corner = corner, Stroke = stroke, Label = label, TimerLabel = timerLabel, TimerTrack = timerTrack, TimerFill = timerFill }
        st.Pills[index] = pill
        return pill
    end

    local function getMultiplierTimerInfo(nv)
        local dur = tonumber(nv:GetAttribute("Duration"))
        local t = tonumber(nv:GetAttribute("Tick"))
        if dur and dur > 0 and dur < 1000000 and t then
            local rem = math.max(0, (t + dur) - workspace:GetServerTimeNow())
            return rem, dur
        end
        return nil, nil
    end

    local function collectActiveStatusesForModel(model, role, st, now, inspireZones)
        local found = {} -- [statusKey] = level (number, >= 1)
        local exactTimers = {} -- [statusKey] = { Rem = number|math.huge, Dur = number }

        local function setExactTimer(k, rem, dur)
            if rem ~= nil then
                exactTimers[k] = { Rem = rem, Dur = dur or math.max(rem, 0.1) }
            end
        end

        -- 1. If this is the LocalPlayer, StatusesModule.CurrentStatuses has exact server levels & timers
        if model == LocalPlayer.Character and type(StatusesModule) == "table" and type(StatusesModule.CurrentStatuses) == "table" then
            local lpMap = StatusesModule.CurrentStatuses[LocalPlayer] or StatusesModule.CurrentStatuses[model]
            if type(lpMap) == "table" then
                for sName, entry in pairs(lpMap) do
                    if type(entry) == "table" then
                        local lvl = math.max(1, math.round(tonumber(entry.Level) or 1))
                        found[sName] = lvl
                        local req = tonumber(entry.TimeRequired) or tonumber(entry.Duration)
                        local rem = tonumber(entry.TimeRemaining)
                        if req and req >= 1000000 then
                            setExactTimer(sName, math.huge, math.huge)
                        elseif req and req > 0 and rem then
                            setExactTimer(sName, math.max(0, rem), req)
                        end
                    end
                end
            end
        end

        -- 2. Replicated SpeedCapMultipliers & SpeedMultipliers (Speed / Slowness / Slateskin / Stunned)
        local speedCap = model:FindFirstChild("SpeedCapMultipliers")
        local speedMult = model:FindFirstChild("SpeedMultipliers")
        local speedNv = (speedCap and speedCap:FindFirstChild("SpeedStatus")) or (speedMult and speedMult:FindFirstChild("SpeedStatus"))
        if speedNv and isMultiplierActive(speedNv) and speedNv.Value >= 1.05 then
            found.Speed = math.max(found.Speed or 0, math.clamp(math.round((speedNv.Value - 1) * 10), 1, 10))
            local r, d = getMultiplierTimerInfo(speedNv)
            if r then setExactTimer("Speed", r, d) end
        end
        local slowNv = (speedCap and speedCap:FindFirstChild("SlownessStatus")) or (speedMult and speedMult:FindFirstChild("SlowedStatus"))
        if slowNv and isMultiplierActive(slowNv) and slowNv.Value <= 0.95 and slowNv.Value >= 0 then
            found.Slowness = math.max(found.Slowness or 0, math.clamp(math.round((1 - slowNv.Value) * 10), 1, 10))
            local r, d = getMultiplierTimerInfo(slowNv)
            if r then setExactTimer("Slowness", r, d) end
        end

        -- 3. Replicated ResistanceMultipliers (Resistance / Vulnerable / Purified / Creatures)
        local resFolder = model:FindFirstChild("ResistanceMultipliers")
        local pulseResRem, pulseResDur = nil, nil
        if resFolder then
            local resNv = resFolder:FindFirstChild("ResistanceStatus")
            if resNv and isMultiplierActive(resNv) and resNv.Value >= 10 then
                local rLvl = math.clamp(math.round(resNv.Value / 20), 1, 10)
                found.Resistance = math.max(found.Resistance or 0, rLvl)
                local r, d = getMultiplierTimerInfo(resNv)
                if r then
                    setExactTimer("Resistance", r, d)
                    -- Sync Helperbot Pulse Regen to exact server Pulse level (Lv1=5s, Lv2=6s, Lv3=7s), accounting for multi-Helperbot Resistance penalty!
                    local hbCount = countLivingSurvivorsByActor("Helperbot")
                    if role == "survivor" and rLvl == 1 and d and d >= 2.8 and d <= 7.2 and hbCount >= 1 then
                        local regenDur
                        if hbCount == 1 then
                            regenDur = d
                        elseif d > 3.05 then
                            regenDur = math.clamp(math.round(d + 1.5 * (hbCount - 1)), 5, 7)
                        else
                            regenDur = getHelperbotPulseDuration()
                        end
                        local tStart = tonumber(resNv:GetAttribute("Tick"))
                        local regenRem = if tStart then math.max(0, (tStart + regenDur) - workspace:GetServerTimeNow()) else (r + (regenDur - d))
                        pulseResRem, pulseResDur = regenRem, regenDur
                    end
                end
            end
            local vulNv = resFolder:FindFirstChild("VulnerableStatus")
            if vulNv and isMultiplierActive(vulNv) and vulNv.Value <= -10 then
                found.Vulnerable = math.max(found.Vulnerable or 0, math.clamp(math.round(math.abs(vulNv.Value) / 20), 1, 10))
                local r, d = getMultiplierTimerInfo(vulNv)
                if r then setExactTimer("Vulnerable", r, d) end
            end
            local purNv = resFolder:FindFirstChild("PurifiedStatus")
            if purNv and isMultiplierActive(purNv) and purNv.Value >= 10 then
                found.Purified = found.Purified or 1
                local r, d = getMultiplierTimerInfo(purNv)
                if r then setExactTimer("Purified", r, d) end
            end
            local batsNv = resFolder:FindFirstChild("TheBats")
            if batsNv and isMultiplierActive(batsNv) and batsNv.Value <= -10 then
                found.Creatures = found.Creatures or 1
                local r, d = getMultiplierTimerInfo(batsNv)
                if r then setExactTimer("Creatures", r, d) end
            end
        end

        -- 4. Replicated Character Attributes (Weakness, Strength, Helpless, Stunned, Undetectable, Invisibility, Oblivious, Glitched, Slateskin, Hemmorhage)
        local weakNerf = tonumber(model:GetAttribute("WeaknessNerf"))
        if weakNerf and weakNerf >= 5 then
            found.Weakness = math.max(found.Weakness or 0, math.clamp(math.round(weakNerf / 10), 1, 10))
        end
        local strBuff = tonumber(model:GetAttribute("StrengthBuff"))
        if strBuff and strBuff >= 10 then
            found.Strength = math.max(found.Strength or 0, math.clamp(math.round(strBuff / 20), 1, 10))
        end
        if model:GetAttribute("AbilitiesDisabled") == true then
            found.Helpless = found.Helpless or 1
        end
        local hum = model:FindFirstChildOfClass("Humanoid")
        if model:GetAttribute("Stunned") == true
            or (hum and hum:GetAttribute("Stunned") == true)
            or (speedMult and speedMult:FindFirstChild("Stunned") ~= nil)
            or st.PlayingStunAnim == true
        then
            found.Stunned = found.Stunned or 1
        end
        if model:GetAttribute("Undetectable") == true then
            found.Undetectable = found.Undetectable or 1
        end
        if model:GetAttribute("MuteChaseThemes") == true then
            found.Oblivious = found.Oblivious or 1
        end
        if model:GetAttribute("Glitching") == true then
            found.Glitched = found.Glitched or 1
        end
        local invisT = tonumber(model:GetAttribute("InvisibilityTransparency"))
        if invisT and invisT >= 0.15 then
            found.Invisibility = math.max(found.Invisibility or 0, invisTransparencyToLevel(invisT))
        end
        if model:GetAttribute("FootstepOverride") == "SlateskinFootsteps"
            or (speedMult and speedMult:FindFirstChild("SlateskinStatus") ~= nil) then
            found.Slateskin = found.Slateskin or 3
        end
        local resAttr = tonumber(model:GetAttribute("Resonance"))
        if resAttr and resAttr >= 1 then
            found.Resonance = math.max(found.Resonance or 0, math.clamp(math.round(resAttr), 1, 3))
        end
        local atropaAttr = tonumber(model:GetAttribute("Atropa"))
        if atropaAttr and atropaAttr >= 1 then
            found.Atropa = math.max(found.Atropa or 0, math.clamp(math.round(atropaAttr), 1, 6))
        end
        -- Hemmorhage: server sets HemmorhageProgress (0..100) + HemmorhagePrompt; Sixer.Config.HemorrhageDuration = 100s; ONLY Demonic Pursuit stacks 1..3!
        local pp = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
        if model:GetAttribute("HemmorhageProgress") ~= nil or (pp and pp:FindFirstChild("HemmorhagePrompt") ~= nil) then
            local hLvl = math.clamp(math.max(if st.HemoPursuitHit then (st.HemoMeasuredLevel or 1) else 1, st.HemoStackLevel or 1), 1, 3)
            found.Hemmorhage = math.max(found.Hemmorhage or 0, hLvl)
            if not st.HemoUntil then
                refreshHemorrhageTimer(model, now)
            end
            setExactTimer("Hemmorhage", math.max(0, st.HemoUntil - now), st.HemoDuration or 100.0)
        else
            st.HemoStackLevel = nil
            st.HemoMeasuredLevel = nil
            st.HemoUntil = nil
            st.HemoDuration = nil
            st.HemoPursuitHit = nil
        end

        -- 5. Helperbot Inspire Haste timer display (charge tracking runs globally for all Survivors in updateSurvivorGlobalTrackers!)
        if role == "survivor" then
            if st.HasteUntil and now < st.HasteUntil then
                found.Haste = found.Haste or 5
                setExactTimer("Haste", math.max(0, st.HasteUntil - now), 2.0)
            else
                st.HasteUntil = nil
            end
        end

        -- 6. Replicated VFX / Particles / StatusSFX / Highlights
        local torsoPart = model:FindFirstChild("Torso") or model:FindFirstChild("UpperTorso")
        local headPart = model:FindFirstChild("Head")
        local resHasNumber1, resHasSmoke, resHasGlow = false, false, false

        if pp then
            for _, ch in ipairs(pp:GetChildren()) do
                if ch.Name == "FireParticles" then
                    local bats = ch:FindFirstChild("Bats")
                    local fire = ch:FindFirstChild("fire")
                    if bats and bats:IsA("ParticleEmitter") and bats.Enabled then
                        found.Creatures = found.Creatures or 1
                    elseif fire and fire:IsA("ParticleEmitter") and fire.Enabled then
                        found.Burning = found.Burning or 1
                    end
                elseif ch.Name == "Glow" and ch:IsA("ParticleEmitter") and ch.Enabled and role == "killer" then
                    resHasGlow = true
                elseif ch:IsA("Sound") and ch.Volume > 0.18 then
                    local sfxStatus = string.match(ch.Name, "^(.+)StatusSFX$")
                    if sfxStatus and STATUS_STYLES[sfxStatus] and not found[sfxStatus] then
                        found[sfxStatus] = 1
                    end
                end
            end
        end

        for _, part in ipairs({ pp, torsoPart, headPart }) do
            if part and part:IsA("BasePart") then
                for _, ch in ipairs(part:GetChildren()) do
                    if ch:IsA("ParticleEmitter") and ch.Enabled then
                        local cn = ch.Name
                        if CORRUPT_FX_NAMES[cn] then
                            -- John Doe Trail gives Corrupted 2 (3s); Digital Footprint gives Corrupted 1 (10s)
                            local isFp = st.FootprintCorruptUntil and now < st.FootprintCorruptUntil
                            found.Corrupted = math.max(found.Corrupted or 0, if isFp then 1 else 2)
                        elseif cn == "Number1" then
                            resHasNumber1 = true
                        elseif cn == "Smokeback" then
                            resHasSmoke = true
                        end
                    end
                end
            end
        end
        if resHasGlow then
            found.Resonance = math.max(found.Resonance or 0, 3)
        elseif resHasNumber1 and resHasSmoke then
            found.Resonance = math.max(found.Resonance or 0, 2)
        elseif resHasNumber1 then
            found.Resonance = math.max(found.Resonance or 0, 1)
        end

        if not found.Poisoned and not st.NaturalPoisonGreen
            and torsoPart and torsoPart:IsA("BasePart") and headPart and headPart:IsA("BasePart")
            and isPoisonGreenColor(torsoPart.Color) and isPoisonGreenColor(headPart.Color)
        then
            found.Poisoned = 1
        end

        -- Upgrade Poisoned level using tracked 1x1x1x1 stacks & live DoT tick measurement (1..5)
        if found.Poisoned then
            local pStack = (st.PoisonStackUntil and now < st.PoisonStackUntil and st.PoisonStackLevel) or 1
            local pMeas = st.PoisonMeasuredLevel or 1
            found.Poisoned = math.clamp(math.max(found.Poisoned, pStack, pMeas), 1, 5)
            if st.PoisonStackUntil and now < st.PoisonStackUntil then
                setExactTimer("Poisoned", math.max(0, st.PoisonStackUntil - now), st.PoisonStackDur or 5.0)
            end
        else
            st.PoisonStackLevel = nil
            st.PoisonStackUntil = nil
            st.PoisonStackDur = nil
            st.PoisonMeasuredLevel = nil
        end

        for _, ch in ipairs(model:GetChildren()) do
            if ch:IsA("Highlight") then
                if ch:GetAttribute("SubspaceOutline") == true then
                    found.Subspaced = found.Subspaced or 1
                elseif ch.Name == "PlayerAura" and role == "survivor" and not (st.HallucClearedUntil and now < st.HallucClearedUntil) then
                    local hLvl = matchHallucinationAuraLevel(ch.FillColor) or matchHallucinationAuraLevel(ch.OutlineColor)
                    if hLvl then
                        found.Hallucination = math.max(found.Hallucination or 0, hLvl)
                    end
                end
            elseif ch.Name == "IceBlock" then
                found.Frozen = found.Frozen or 1
            end
        end

        st.LastKnownPoisoned = (found.Poisoned ~= nil)
        st.LastKnownOtherDot = (found.Burning ~= nil or found.Poisoned ~= nil or found.Corrupted ~= nil or found.Creatures ~= nil)

        -- 7. Elliot Rush Hour window (exact 4.0s timer + charge-tracked & velocity-refined Speed 1/2/3 + post-buff Exhausted 1/2/3 for 4s)
        if st.RushHour then
            local rLvl = st.RushHour.MeasuredLevel or st.RushHour.ChargeLevel or 1
            if now < st.RushHour.Until then
                found.Speed = math.max(found.Speed or 0, rLvl)
                setExactTimer("Speed", math.max(0, st.RushHour.Until - now), st.RushHour.Duration)
            else
                if st.RushHour.Empowered then
                    addInferredStatus(model, "Exhausted", rLvl, 4.0, st.RushHour.Until)
                end
                st.RushHour = nil
            end
        end

        -- 8. Event-inferred, Map Hazard, and Live Velocity statuses (evaluated BEFORE health-tick fallbacks so exact hit/ability timers win!)
        if st.Inferred then
            for sKey, entry in pairs(st.Inferred) do
                if now < entry.Until then
                    found[sKey] = math.max(found[sKey] or 0, entry.Level)
                    if not exactTimers[sKey] and entry.Duration and entry.Duration > 0 then
                        setExactTimer(sKey, math.max(0, entry.Until - now), entry.Duration)
                    end
                else
                    st.Inferred[sKey] = nil
                end
            end
        end
        -- Sync Helperbot Pulse Regeneration directly to server-exact ResistanceStatus Pulse level (Lv1=5s, Lv2=6s, Lv3=7s; excludes Veeronica)
        if pulseResRem and (model:GetAttribute("ActorName") or model.Name) ~= "Veeronica" then
            found.Regeneration = math.max(found.Regeneration or 0, 1)
            setExactTimer("Regeneration", pulseResRem, pulseResDur)
        end

        -- 9. Health-tick detected Regeneration & Bleeding (fallback only when no exact inferred/server timer exists)
        if st.TickRegen then
            if now < st.TickRegen.Until then
                found.Regeneration = math.max(found.Regeneration or 0, st.TickRegen.Level)
                if not exactTimers.Regeneration then
                    setExactTimer("Regeneration", math.max(0, st.TickRegen.Duration - (now - st.TickRegen.StartAt)), st.TickRegen.Duration)
                end
            else
                st.TickRegen = nil
            end
        end
        if st.TickBleed then
            if now < st.TickBleed.Until and not st.LastKnownOtherDot then
                found.Bleeding = math.max(found.Bleeding or 0, st.TickBleed.Level)
                if not exactTimers.Bleeding then
                    setExactTimer("Bleeding", math.max(0, st.TickBleed.Duration - (now - st.TickBleed.StartAt)), st.TickBleed.Duration)
                end
            else
                st.TickBleed = nil
            end
        end
        if st.HazardSlow then
            if now < st.HazardSlow.Until then
                found.Slowness = math.max(found.Slowness or 0, st.HazardSlow.Level)
            else
                st.HazardSlow = nil
            end
        end
        if st.VelSpeed then
            if now < st.VelSpeed.Until then
                -- If an inferred Speed exists, let velocity refine its level when higher (e.g., Unstable Eye / Bloxy Cola)
                found.Speed = math.max(found.Speed or 0, st.VelSpeed.Level)
            else
                st.VelSpeed = nil
            end
        end
        if st.VelSlow then
            if now < st.VelSlow.Until then
                found.Slowness = math.max(found.Slowness or 0, st.VelSlow.Level)
            else
                st.VelSlow = nil
            end
        end

        -- 10. Build timers & sorted output list (with millisecond side timer + bottom progress bar)
        st.ActiveTimers = st.ActiveTimers or {}
        for key in pairs(st.ActiveTimers) do
            if not found[key] then
                st.ActiveTimers[key] = nil
            end
        end

        local list = {}
        for key, lvl in pairs(found) do
            local prog = 1
            local timerText = ""
            local et = exactTimers[key]
            if et then
                if et.Rem == math.huge then
                    prog = 1
                    timerText = "∞"
                else
                    prog = math.clamp(et.Rem / math.max(et.Dur, 0.01), 0, 1)
                    timerText = string.format("%.2fs", et.Rem)
                end
            else
                -- Continuous/velocity-only Slowness/Speed (e.g. standing in water or live velocity without fixed timer)
                local isContinuousVel = (key == "Speed" and st.VelSpeed and (not st.Inferred or not st.Inferred.Speed) and not st.RushHour)
                    or (key == "Slowness" and (st.VelSlow or st.HazardSlow) and (not st.Inferred or not st.Inferred.Slowness))
                if isContinuousVel then
                    prog = 1
                    timerText = ""
                else
                    local t = st.ActiveTimers[key]
                    local actorName = model:GetAttribute("ActorName") or model.Name
                    local defaultDur = STATUS_DEFAULT_DURATIONS[key] or 8.0
                    if key == "Stunned" and actorName == "JohnDoe" then
                        defaultDur = 2.175
                    elseif key == "Helpless" then
                        if role == "survivor" then
                            local kName = getActiveKillerName()
                            if kName == "Slasher" or kName == "Jason" or kName == "SlasherMasked" then
                                defaultDur = 8.0
                            elseif kName == "1x1x1x1" or kName == "1x1x1x1Masked" then
                                defaultDur = 5.0
                            elseif kName == "Stalker" then
                                defaultDur = 10.0
                            end
                        else
                            defaultDur = 3.0 * getTaphMultiPenalty()
                        end
                    elseif key == "Invisibility" or key == "Undetectable" then
                        if actorName == "007n7" then
                            defaultDur = 5.0
                        elseif actorName == "Noob" then
                            defaultDur = 7.0
                        elseif actorName == "Nosferatu" then
                            defaultDur = 10.0
                        elseif actorName == "TwoTime" then
                            defaultDur = 15.0
                        end
                    elseif key == "Weakness" then
                        if lvl == 3 then
                            defaultDur = 3.0
                        elseif lvl == 5 then
                            defaultDur = 6.0 * getTaphMultiPenalty()
                        end
                    elseif key == "Subspaced" then
                        defaultDur = 6.0 * getTaphMultiPenalty()
                    elseif key == "Vulnerable" then
                        if actorName == "TwoTime" then
                            defaultDur = 12.0
                        else
                            defaultDur = 15.0
                        end
                    elseif key == "Resistance" then
                        if actorName == "Guest1337" then
                            defaultDur = if lvl >= 5 then 1.0 elseif lvl == 3 then 0.5 else 3.0
                        elseif actorName == "Shedletsky" or actorName == "ShedletskyMasked" then
                            defaultDur = 0.55
                        elseif actorName == "TwoTime" and lvl == 1 then
                            defaultDur = 0.7
                        elseif actorName == "Veeronica" and lvl == 2 then
                            defaultDur = 3.0
                        elseif lvl >= 2 then
                            defaultDur = 6.0
                        elseif role == "survivor" and lvl == 1 and countLivingSurvivorsByActor("Helperbot") >= 1 then
                            local hbC = countLivingSurvivorsByActor("Helperbot")
                            defaultDur = math.max(3.0, getHelperbotPulseDuration() - 1.5 * (hbC - 1))
                        end
                    end
                    defaultDur = getEffectiveDuration(model, key, defaultDur)
                    if not t or (not t.Exact and lvl > (t.Level or 0)) then
                        t = { StartAt = now, Duration = defaultDur, Level = lvl }
                        st.ActiveTimers[key] = t
                    elseif t and lvl > (t.Level or 0) then
                        t.Level = lvl
                    end
                    if t.Duration == math.huge then
                        prog = 1
                        timerText = "∞"
                    else
                        local rem = math.max(0, t.Duration - (now - t.StartAt))
                        prog = math.clamp(rem / math.max(t.Duration, 0.01), 0, 1)
                        -- If server-replicated status is still active past estimated duration, show "+" instead of a stuck 0.00s
                        timerText = if rem > 0.01 then string.format("%.2fs", rem) else "..."
                    end
                end
            end

            local visibleMap = Settings.StatusEspVisibleEffects
            if type(visibleMap) ~= "table" or visibleMap[key] ~= false then
                local style = STATUS_STYLES[key]
                local label = if style then style.Label else key
                local color = if style then style.Color else Color3.fromRGB(235, 235, 245)
                local order = if style then style.Order else 99
                table.insert(list, {
                    Key = key,
                    Text = label .. " " .. tostring(lvl),
                    TimerText = timerText,
                    Color = color,
                    Order = order,
                    Progress = prog,
                })
            end
        end
        table.sort(list, function(a, b)
            if a.Order ~= b.Order then
                return a.Order < b.Order
            end
            return a.Key < b.Key
        end)
        return list
    end

    local function syncStatusEspPositions()
        local cam = workspace.CurrentCamera
        local baseYDefault = math.clamp(tonumber(Settings.AbilityEspHeightOffset) or 4.0, -1, 10)
        local stackGapPx = math.clamp(math.round(tonumber(Settings.StatusEspStackGap) or 8), 0, 40)
        for model, st in pairs(trackedStatus) do
            local bb = st.Billboard
            local root = bb and bb.Adornee
            local stackEntry = ToolkitState.espStack and ToolkitState.espStack[model]
            if bb and bb.Enabled and root and root:IsA("BasePart") then
                local baseY = (stackEntry and stackEntry.BaseY) or baseYDefault
                local anchorPos = root.Position + Vector3.new(0, baseY, 0)
                local studsPerPx = getEspStudsPerPixel(cam, anchorPos)
                local distScale = getEspWorldScale(cam, anchorPos, Settings.StatusEspDistanceScaling, Settings.StatusEspCloseShrink, Settings.StatusEspCloseShrinkRange)
                local scaledW = math.max(12, math.ceil((st.UnscaledW or 60) * distScale))
                local scaledH = math.max(8, math.ceil((st.UnscaledH or 24) * distScale))
                local scaledGap = math.round(stackGapPx * distScale)
                local bottomPx = if (stackEntry and stackEntry.AbilityVisible) then ((stackEntry.AbilityPxH or 0) + scaledGap) else 0
                bb.Size = UDim2.fromOffset(scaledW, scaledH)
                if st.Scale then
                    st.Scale.Scale = distScale
                end
                bb.StudsOffsetWorldSpace = Vector3.new(0, baseY, 0)
                bb.StudsOffset = Vector3.new(0, bottomPx * studsPerPx, 0)
                if not stackEntry then
                    stackEntry = {}
                    ToolkitState.espStack[model] = stackEntry
                end
                stackEntry.BaseY = baseY
                stackEntry.StatusVisible = true
                stackEntry.StatusTopPx = bottomPx + scaledH
            elseif stackEntry then
                stackEntry.StatusVisible = false
                stackEntry.StatusTopPx = 0
            end
        end
    end

    local function updateAllStatusEsp()
        local enabled = Settings.StatusEspEnabled ~= false
        if not enabled then
            for model, st in pairs(trackedStatus) do
                if st.Billboard then
                    st.Billboard.Enabled = false
                end
                if ToolkitState.espStack and ToolkitState.espStack[model] then
                    ToolkitState.espStack[model].StatusVisible = false
                    ToolkitState.espStack[model].StatusTopPx = 0
                end
            end
            return
        end

        local now = os.clock()
        local showSurvivors = Settings.StatusEspShowSurvivors ~= false
        local showKillers = Settings.StatusEspShowKillers ~= false
        local hideSelf = Settings.StatusEspHideSelf ~= false
        local textSize = math.clamp(math.round(tonumber(Settings.StatusEspTextSize) or 14), 0, 72)
        local timerTextSize = math.clamp(math.round(tonumber(Settings.StatusEspTimerSize) or 13), 0, 72)
        local showTimer = Settings.StatusEspShowTimer ~= false
        local showBar = Settings.StatusEspShowBar ~= false
        local maxDist = math.clamp(math.round(tonumber(Settings.StatusEspMaxDistance) or 180), 25, 300)

        local myChar = LocalPlayer.Character
        local myRoot = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChild("Head"))
        local cam = workspace.CurrentCamera
        local camPos = if cam then cam.CFrame.Position else nil
        local inspireZones = collectInspirePositions()

        local activeSet = {}
        for _, surv in ipairs(SurvivorsFolder:GetChildren()) do
            if getTrackedStatusRole(surv) then
                activeSet[surv] = "survivor"
                ensureStatusEntry(surv)
            end
        end
        for _, killer in ipairs(KillersFolder:GetChildren()) do
            if getTrackedStatusRole(killer) then
                activeSet[killer] = "killer"
                ensureStatusEntry(killer)
            end
        end

        for model, st in pairs(trackedStatus) do
            local role = activeSet[model]
            if not role then
                removeStatusEntry(model)
            else
                -- Always run Killer global trackers (Noli Observant, Slasher Behead/Gashing anims) AND Survivor global trackers (Helperbot Inspire 4s Pulse Lv1/2/3 charging + LocalPlayer Digital Footprint OBB) even when hideSelf == true!
                if role == "killer" then
                    updateKillerGlobalTrackers(model, st, now)
                elseif role == "survivor" then
                    updateSurvivorGlobalTrackers(model, st, now, inspireZones)
                    if model == myChar then
                        local lr = model:FindFirstChild("HumanoidRootPart")
                        if lr and lr:IsA("BasePart") then
                            checkMapHazardZone(model, role, st, now, lr, model:FindFirstChildOfClass("Humanoid"))
                        end
                    end
                end
                local roleVisible = if role == "killer" then showKillers else showSurvivors
                local hum = model:FindFirstChildOfClass("Humanoid")
                local bb = st.Billboard
                local root = bb and bb.Adornee
                if not roleVisible or not hum or hum.Health <= 0 or (hideSelf and model == myChar) or not root or not root:IsA("BasePart") then
                    if bb then
                        bb.Enabled = false
                    end
                    st.LastPxH = 0
                else
                    local checkPos = if myRoot and myRoot:IsA("BasePart") then myRoot.Position else camPos
                    local checkDist = if checkPos then (checkPos - root.Position).Magnitude else 0
                    if checkDist > maxDist then
                        bb.Enabled = false
                        st.LastPxH = 0
                    else
                        updateVelocitySpeedInference(model, role, st, now)
                        local statuses = collectActiveStatusesForModel(model, role, st, now, inspireZones)
                        if #statuses == 0 then
                            bb.Enabled = false
                            st.LastPxH = 0
                        else
                            -- Centered multi-row layout (max 4 pills/row, zero clipping!) + supports Name/Timer Text Size = 0..72 cleanly
                            local showNameText = textSize > 0
                            local showTimerText = showTimer and timerTextSize > 0
                            local contentH = if showNameText
                                then math.max(textSize, if showTimerText then timerTextSize else textSize)
                                elseif showTimerText then timerTextSize
                                else 0
                            local pillHeight = if contentH > 0
                                then (contentH + (if showBar then 13 else 9))
                                else (if showBar then 10 else 8)
                            local hGap, vGap = 5, 4
                            local padX, padY = 6, 4
                            local maxPerRow = 4
                            local rows = {}
                            local measured = {}

                            for idx, item in ipairs(statuses) do
                                local nameW = 0
                                if showNameText then
                                    local nameBounds = TextService:GetTextSize(item.Text, textSize, Enum.Font.GothamBold, Vector2.new(900, 200))
                                    nameW = math.ceil(nameBounds.X) + 2
                                end
                                local hasTimer = showTimerText and item.TimerText ~= ""
                                local timerW = 0
                                if hasTimer then
                                    local tBounds = TextService:GetTextSize(item.TimerText, timerTextSize, Enum.Font.Code, Vector2.new(300, 200))
                                    timerW = math.ceil(tBounds.X) + 2
                                end
                                local gap = if (showNameText and hasTimer) then 6 else 0
                                local minW = if (showNameText or hasTimer) then 38 else 34
                                local pillWidth = math.max(minW, 14 + nameW + gap + timerW)
                                measured[idx] = {
                                    Item = item,
                                    Width = pillWidth,
                                    NameW = nameW,
                                    TimerW = timerW,
                                    HasTimer = hasTimer,
                                }
                                local rowIdx = math.floor((idx - 1) / maxPerRow) + 1
                                rows[rowIdx] = rows[rowIdx] or { Indices = {}, Width = 0 }
                                local row = rows[rowIdx]
                                table.insert(row.Indices, idx)
                                row.Width += pillWidth + (if #row.Indices > 1 then hGap else 0)
                            end

                            local maxRowW = 0
                            for _, row in ipairs(rows) do
                                if row.Width > maxRowW then
                                    maxRowW = row.Width
                                end
                            end
                            local numRows = #rows
                            local totalW = maxRowW + padX * 2
                            local totalH = numRows * pillHeight + math.max(0, numRows - 1) * vGap + padY * 2
                            local textBottomInset = if showBar then -6 else -2

                            for rIdx, row in ipairs(rows) do
                                -- Row 1 sits at the bottom (closest to Ability icons), Row 2+ stack cleanly upward
                                local yTop = totalH - padY - rIdx * pillHeight - (rIdx - 1) * vGap
                                local curX = math.floor((totalW - row.Width) * 0.5)
                                for _, idx in ipairs(row.Indices) do
                                    local m = measured[idx]
                                    local item = m.Item
                                    local pill = getOrCreatePill(st, idx)

                                    pill.Frame.Position = UDim2.fromOffset(curX, yTop)
                                    pill.Frame.Size = UDim2.fromOffset(m.Width, pillHeight)
                                    pill.Frame.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
                                    pill.Frame.BackgroundTransparency = 0.2
                                    if pill.Corner then
                                        pill.Corner.CornerRadius = UDim.new(0, 7)
                                    end
                                    pill.Stroke.Enabled = true
                                    pill.Stroke.Thickness = 1.4
                                    pill.Stroke.Color = item.Color

                                    if showNameText then
                                        pill.Label.Visible = true
                                        pill.Label.TextSize = textSize
                                        pill.Label.TextColor3 = item.Color
                                        pill.Label.Text = item.Text
                                        if m.HasTimer then
                                            pill.Label.TextXAlignment = Enum.TextXAlignment.Left
                                            pill.Label.Position = UDim2.fromOffset(7, 1)
                                            pill.Label.Size = UDim2.new(0, m.NameW, 1, textBottomInset)
                                            pill.TimerLabel.Visible = true
                                            pill.TimerLabel.TextXAlignment = Enum.TextXAlignment.Right
                                            pill.TimerLabel.TextSize = timerTextSize
                                            pill.TimerLabel.TextColor3 = Color3.fromRGB(235, 240, 250)
                                            pill.TimerLabel.Text = item.TimerText
                                            pill.TimerLabel.AnchorPoint = Vector2.new(1, 0)
                                            pill.TimerLabel.Position = UDim2.new(1, -7, 0, 1)
                                            pill.TimerLabel.Size = UDim2.new(0, m.TimerW, 1, textBottomInset)
                                        else
                                            pill.Label.TextXAlignment = Enum.TextXAlignment.Center
                                            pill.Label.Position = UDim2.fromOffset(0, 1)
                                            pill.Label.Size = UDim2.new(1, 0, 1, textBottomInset)
                                            pill.TimerLabel.Visible = false
                                        end
                                    else
                                        pill.Label.Visible = false
                                        if m.HasTimer then
                                            pill.TimerLabel.Visible = true
                                            pill.TimerLabel.TextXAlignment = Enum.TextXAlignment.Center
                                            pill.TimerLabel.TextSize = timerTextSize
                                            pill.TimerLabel.TextColor3 = Color3.fromRGB(235, 240, 250)
                                            pill.TimerLabel.Text = item.TimerText
                                            pill.TimerLabel.AnchorPoint = Vector2.new(0, 0)
                                            pill.TimerLabel.Position = UDim2.fromOffset(0, 1)
                                            pill.TimerLabel.Size = UDim2.new(1, 0, 1, textBottomInset)
                                        else
                                            pill.TimerLabel.Visible = false
                                        end
                                    end
                                    if pill.TimerTrack then
                                        pill.TimerTrack.Visible = showBar
                                    end
                                    if pill.TimerFill then
                                        pill.TimerFill.BackgroundColor3 = item.Color
                                        pill.TimerFill.Size = UDim2.fromScale(math.clamp(item.Progress or 1, 0, 1), 1)
                                    end
                                    pill.Frame.Visible = true
                                    curX += m.Width + hGap
                                end
                            end
                            for idx = #statuses + 1, #st.Pills do
                                st.Pills[idx].Frame.Visible = false
                            end

                            bb.MaxDistance = maxDist
                            bb.SizeOffset = Vector2.new(0, 0.5)
                            st.Container.Size = UDim2.fromOffset(totalW, totalH)
                            st.UnscaledW = totalW
                            st.UnscaledH = totalH
                            st.LastPxH = totalH
                            bb.Enabled = true
                        end
                    end
                end
            end
        end
        syncStatusEspPositions()
    end

    local lastStatusTick = 0
    ToolkitState.connect(RunService.RenderStepped, function()
        if genv.__ForsakenToolkitGeneration ~= executionGeneration or Library.Unloaded then
            return
        end
        local now = os.clock()
        if (now - lastStatusTick) >= 0.03 then
            lastStatusTick = now
            updateAllStatusEsp()
        else
            -- Lock exact pixel-stacked height every single RenderStepped frame so Ability/Status/Cola never clip or jitter while moving!
            syncStatusEspPositions()
        end
    end)

    ToolkitState.connect(SurvivorsFolder.ChildRemoved, function(child)
        removeStatusEntry(child)
    end)
    ToolkitState.connect(KillersFolder.ChildRemoved, function(child)
        removeStatusEntry(child)
    end)

    ToolkitState.statusEsp = {
        updateAll = updateAllStatusEsp,
        destroy = function()
            for model in pairs(trackedStatus) do
                removeStatusEntry(model)
            end
            if statusFolder then
                pcall(function()
                    statusFolder:Destroy()
                end)
            end
            cleanupStatusEsp()
        end,
    }
end)()

ToolkitState.connect(KillersFolder.ChildAdded, function()
    gwHud.Update()
    noliParry.updateHuds()
end)

ToolkitState.connect(KillersFolder.ChildRemoved, function()
    gwHud.Update()
    noliParry.updateHuds()
end)

ToolkitState.connect(SurvivorsFolder.ChildAdded, function()
    noliParry.updateHuds()
end)

ToolkitState.connect(SurvivorsFolder.ChildRemoved, function()
    noliParry.updateHuds()
end)

ToolkitState.connect(LocalPlayer.CharacterAdded, function()
    resetKillerParryState()
    resetGashingWoundState()
    resetEntanglementParryState()
    if noliParry.resetReverseCharge then
        noliParry.resetReverseCharge()
    end
    restoreLegacyAppearance()
    gwHud.Update()
    noliParry.updateHuds()
end)

task.spawn(function()
    while ToolkitState.alive() and genv.__ForsakenToolkitGeneration == executionGeneration and not Library.Unloaded do
        updateLegacyAppearance()
        gwHud.Update()
        noliParry.updateHuds()

        genv.__ForsakenToolkitStats = {
            BlockedAttacks = blockedAttacks,
            KillerAutoParriesFired = killerParryState.ParriesFired,
            LastKillerParrySource = killerParryState.LastSourceLabel,
            GashingWoundParriesFired = gashingWoundState.ParriesFired,
            LastGashingWoundSource = gashingWoundState.LastSourceLabel,
            EntanglementCountersFired = entanglementParryState.CountersFired,
            LastEntanglementTrigger = entanglementParryState.LastTriggerReason,
            NoliVoidRushCountersFired = noliParry.State.CountersFired,
            LastNoliVoidRushTrigger = noliParry.State.LastTriggerReason,
            LastNoliVoidRushSkip = noliParry.State.LastSkipReason,
        }

        task.wait(0.5)
    end
end)

Library:OnUnload(function()
    resetKillerParryState()
    resetGashingWoundState()
    resetEntanglementParryState()
    noliParry.resetState()
    if noliParry.resetReverseCharge then
        noliParry.resetReverseCharge()
    end
    restoreLegacyAppearance()
    gwHud.Destroy()
    noliParry.destroyHuds()
    if type(ToolkitState.stunImmunityHud) == "table" and type(ToolkitState.stunImmunityHud.destroy) == "function" then
        ToolkitState.stunImmunityHud.destroy()
    end
    if type(ToolkitState.colaWarning) == "table" and type(ToolkitState.colaWarning.destroy) == "function" then
        ToolkitState.colaWarning.destroy()
    end
    if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.destroy) == "function" then
        ToolkitState.abilityEsp.destroy()
    end
    if type(ToolkitState.statusEsp) == "table" and type(ToolkitState.statusEsp.destroy) == "function" then
        ToolkitState.statusEsp.destroy()
    end
end)

ToolkitState.onCleanup(function()
    resetKillerParryState()
    resetGashingWoundState()
    resetEntanglementParryState()
    noliParry.resetState()
    if noliParry.resetReverseCharge then
        noliParry.resetReverseCharge()
    end
    restoreLegacyAppearance()
    gwHud.Destroy()
    noliParry.destroyHuds()
    if type(ToolkitState.stunImmunityHud) == "table" and type(ToolkitState.stunImmunityHud.destroy) == "function" then
        ToolkitState.stunImmunityHud.destroy()
    end
    if type(ToolkitState.colaWarning) == "table" and type(ToolkitState.colaWarning.destroy) == "function" then
        ToolkitState.colaWarning.destroy()
    end
    if type(ToolkitState.abilityEsp) == "table" and type(ToolkitState.abilityEsp.destroy) == "function" then
        ToolkitState.abilityEsp.destroy()
    end
    if type(ToolkitState.statusEsp) == "table" and type(ToolkitState.statusEsp.destroy) == "function" then
        ToolkitState.statusEsp.destroy()
    end
    runElevated(function()
        if not Library.Unloaded then
            Library:Unload()
        end
    end)
end)

notify(
    "Forsaken Toolkit",
    (if loadedFromDisk then "Auto-loaded saved config. " else "Loaded. ")
        .. "Press "
        .. currentGUIKeybind
        .. " to show or hide the menu.",
    4
)
