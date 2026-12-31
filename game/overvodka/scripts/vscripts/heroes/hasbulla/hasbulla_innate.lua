require("heroes/skala/model_no_cosmetics")

LinkLuaModifier("modifier_hasbulla_innate", "heroes/hasbulla/hasbulla_innate", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_hasbulla_innate_icon", "heroes/hasbulla/hasbulla_innate", LUA_MODIFIER_MOTION_NONE)

hasbulla_innate = class({})

function hasbulla_innate:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/hasbulla_sounds.vsndevts", context)
    PrecacheResource("model", "models/hasbulla/hasbulla_game.vmdl", context)
end

function hasbulla_innate:GetIntrinsicModifierName()
    return "modifier_hasbulla_innate"
end

-- the less health he has, the faster he moves and hits; the stack count is the missing health in percent
modifier_hasbulla_innate = class({})

function modifier_hasbulla_innate:IsHidden() return true end
function modifier_hasbulla_innate:IsDebuff() return false end
function modifier_hasbulla_innate:IsPurgable() return false end
function modifier_hasbulla_innate:RemoveOnDeath() return false end

function modifier_hasbulla_innate:OnCreated()
    if not IsServer() then return end
    HideHeroCosmetics(self:GetParent())
    self:StartIntervalThink(0.1)
end

function modifier_hasbulla_innate:OnIntervalThink()
    local parent = self:GetParent()
    local missing = parent:IsAlive() and math.floor(100 - parent:GetHealthPercent() + 0.5) or 0
    if missing == self:GetStackCount() then return end
    self:SetStackCount(missing)
    -- no ability on purpose: the game draws the picture of Marci on the buffs of an innate
    local icon = parent:FindModifierByName("modifier_hasbulla_innate_icon") or parent:AddNewModifier(parent, nil, "modifier_hasbulla_innate_icon", {})
    if icon then icon:SetStackCount(math.floor(self:Bonus("move_speed") + 0.5)) end
end

function modifier_hasbulla_innate:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_EVENT_ON_DEATH,
        MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
    }
end

-- a quicker run once he is fast, so that his feet do not slide over the ground
function modifier_hasbulla_innate:GetActivityTranslationModifiers()
    if self:GetParent():GetIdealSpeed() >= 400 then return "hasbulla_fast" end
end

-- he comments on every hero kill and on his own death
function modifier_hasbulla_innate:OnDeath(event)
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent:IsRealHero() or not event.unit or not event.unit:IsRealHero() then return end
    if event.unit == parent then
        parent:EmitSound("hasbulla_death")
    elseif event.attacker == parent then
        parent:EmitSound("hasbulla_kill")
    end
end

function modifier_hasbulla_innate:Bonus(name)
    local ability = self:GetAbility()
    if not ability or self:GetParent():PassivesDisabled() then return 0 end
    return ability:GetSpecialValueFor(name) * self:GetStackCount() / 100
end

function modifier_hasbulla_innate:GetModifierMoveSpeedBonus_Percentage()
    return self:Bonus("move_speed")
end

function modifier_hasbulla_innate:GetModifierAttackSpeedBonus_Constant()
    return self:Bonus("attack_speed")
end

-- only shows the movement speed he gets right now
modifier_hasbulla_innate_icon = class({})

function modifier_hasbulla_innate_icon:IsHidden() return self:GetStackCount() == 0 end
function modifier_hasbulla_innate_icon:IsDebuff() return false end
function modifier_hasbulla_innate_icon:IsPurgable() return false end
function modifier_hasbulla_innate_icon:RemoveOnDeath() return false end
function modifier_hasbulla_innate_icon:GetTexture() return "hasbulla_innate" end
