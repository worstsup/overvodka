require("heroes/skala/model_no_cosmetics")
require("heroes/skala/skala_voice")

LinkLuaModifier("modifier_skala_innate", "heroes/skala/skala_innate", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_skala_innate_icon", "heroes/skala/skala_innate", LUA_MODIFIER_MOTION_NONE)

skala_innate = class({})

function skala_innate:Precache(context)
    PrecacheResource("model", "models/skala/skala_game.vmdl", context)
end

function skala_innate:GetIntrinsicModifierName()
    return "modifier_skala_innate"
end

-- one stack for every enemy hero killed, each stack gives strength for the rest of the game
modifier_skala_innate = class({})

function modifier_skala_innate:IsHidden() return true end
function modifier_skala_innate:IsDebuff() return false end
function modifier_skala_innate:IsPurgable() return false end
function modifier_skala_innate:RemoveOnDeath() return false end

function modifier_skala_innate:OnCreated()
    if IsServer() then HideHeroCosmetics(self:GetParent()) end
end

function modifier_skala_innate:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_DEATH,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
    }
end

function modifier_skala_innate:OnDeath(event)
    if not IsServer() then return end
    local parent = self:GetParent()
    local victim = event.unit
    if event.attacker ~= parent or parent:IsIllusion() then return end
    if not victim:IsRealHero() or victim:IsReincarnating() or victim:GetTeamNumber() == parent:GetTeamNumber() then return end
    self:IncrementStackCount()
    parent:CalculateStatBonus(true)
    -- no ability on purpose: the game draws the picture of Sven on the buffs of an innate
    local icon = parent:FindModifierByName("modifier_skala_innate_icon") or parent:AddNewModifier(parent, nil, "modifier_skala_innate_icon", {})
    if icon then icon:SetStackCount(self:GetStackCount()) end
    SkalaSay(parent, "kill", true)
end

function modifier_skala_innate:GetModifierBonusStats_Strength()
    local ability = self:GetAbility()
    if not ability then return 0 end
    return self:GetStackCount() * ability:GetSpecialValueFor("strength_per_kill")
end

-- only shows the number of kills
modifier_skala_innate_icon = class({})

function modifier_skala_innate_icon:IsHidden() return self:GetStackCount() == 0 end
function modifier_skala_innate_icon:IsDebuff() return false end
function modifier_skala_innate_icon:IsPurgable() return false end
function modifier_skala_innate_icon:RemoveOnDeath() return false end
function modifier_skala_innate_icon:GetTexture() return "skala_innate" end
