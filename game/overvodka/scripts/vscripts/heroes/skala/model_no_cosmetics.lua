-- The cosmetics of the original hero are drawn by the client of every other player and the server can not remove them.
-- A client draws them while the hero has the same model as when this client saw him for the first time.
-- So everybody sees the hero with his normal model for a moment, and after that he gets a copy of the same model.
local MODELS = {
    ["models/skala/skala.vmdl"] = "models/skala/skala_game.vmdl",
    ["models/artur/artur.vmdl"] = "models/artur/artur_game.vmdl",
    ["models/hasbulla/hasbulla.vmdl"] = "models/hasbulla/hasbulla_game.vmdl",
    ["models/ronaldo/ronaldo.vmdl"] = "models/ronaldo/ronaldo_game.vmdl",
    ["models/gotham/gotham.vmdl"] = "models/gotham/gotham_game.vmdl",
}

local GAME_MODELS = {
    npc_dota_hero_sven = "models/skala/skala_game.vmdl",
    npc_dota_hero_silencer = "models/artur/artur_game.vmdl",
    npc_dota_hero_marci = "models/hasbulla/hasbulla_game.vmdl",
    npc_dota_hero_windrunner = "models/ronaldo/ronaldo_game.vmdl",
    npc_dota_hero_dark_seer = "models/gotham/gotham_game.vmdl",
}

LinkLuaModifier("modifier_model_no_cosmetics", "heroes/skala/model_no_cosmetics", LUA_MODIFIER_MOTION_NONE)

modifier_model_no_cosmetics = class({})

function modifier_model_no_cosmetics:IsHidden() return true end
function modifier_model_no_cosmetics:IsDebuff() return false end
function modifier_model_no_cosmetics:IsPurgable() return false end
function modifier_model_no_cosmetics:RemoveOnDeath() return false end
function modifier_model_no_cosmetics:GetPriority() return MODIFIER_PRIORITY_LOW end

function modifier_model_no_cosmetics:DeclareFunctions() return { MODIFIER_PROPERTY_MODEL_CHANGE } end
-- every client asks this on its own, so the answer can not depend on data that only the server has
function modifier_model_no_cosmetics:GetModifierModelChange()
    return GAME_MODELS[self:GetParent():GetUnitName()]
end

-- events.lua swaps the model for an instant after the pick and remembers its name, so wait until that is over
function HideHeroCosmetics(unit)
    local calm = 0
    Timers:CreateTimer(0.25, function()
        if not unit or unit:IsNull() or unit:HasModifier("modifier_model_no_cosmetics") then return end
        calm = MODELS[unit:GetModelName()] and calm + 1 or 0
        if calm < 6 or GameRules:State_Get() <= DOTA_GAMERULES_STATE_HERO_SELECTION then return 0.25 end
        if unit:IsRealHero() then
            if not unit:IsAlive() then return 0.25 end
            if calm < 10 then
                for team = DOTA_TEAM_GOODGUYS, DOTA_TEAM_CUSTOM_8 do
                    if team ~= DOTA_TEAM_NEUTRALS and team ~= DOTA_TEAM_NOTEAM then
                        AddFOWViewer(team, unit:GetAbsOrigin(), 100, 0.4, false)
                    end
                end
                return 0.25
            end
        end
        unit:AddNewModifier(unit, nil, "modifier_model_no_cosmetics", {})
    end)
end
