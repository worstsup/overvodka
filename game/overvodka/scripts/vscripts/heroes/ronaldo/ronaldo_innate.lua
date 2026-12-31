require("heroes/skala/model_no_cosmetics")

LinkLuaModifier("modifier_ronaldo_innate", "heroes/ronaldo/ronaldo_innate", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ronaldo_goals", "heroes/ronaldo/ronaldo_innate", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ronaldo_seven", "heroes/ronaldo/ronaldo_innate", LUA_MODIFIER_MOTION_NONE)

local GOLD_BALL = "particles/heroes/ronaldo/ronaldo_ball_gold.vpcf"
local BALL = "particles/heroes/ronaldo/ronaldo_ball.vpcf"
local HIT = "particles/units/heroes/hero_marci/marci_unleash_attack.vpcf"
local CONFETTI = "particles/econ/courier/courier_nian/courier_nian_confetti.vpcf"

ronaldo_innate = class({})

function ronaldo_innate:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/ronaldo_sounds.vsndevts", context)
    PrecacheResource("model", "models/ronaldo/ronaldo_game.vmdl", context)
    PrecacheResource("particle", BALL, context)
    PrecacheResource("particle", GOLD_BALL, context)
    PrecacheResource("particle", HIT, context)
    PrecacheResource("particle", CONFETTI, context)
end

function ronaldo_innate:GetIntrinsicModifierName()
    return "modifier_ronaldo_innate"
end

-- every seventh attack is a critical strike, every killed hero is a goal; the stack count is the number of goals
modifier_ronaldo_innate = class({})

function modifier_ronaldo_innate:IsHidden() return true end
function modifier_ronaldo_innate:IsDebuff() return false end
function modifier_ronaldo_innate:IsPurgable() return false end
function modifier_ronaldo_innate:RemoveOnDeath() return false end

function modifier_ronaldo_innate:OnCreated()
    self.count = 0
    if not IsServer() then return end
    HideHeroCosmetics(self:GetParent())
end

function modifier_ronaldo_innate:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
        MODIFIER_PROPERTY_PROJECTILE_NAME,
        MODIFIER_PROPERTY_TRANSLATE_ATTACK_SOUND,
        MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
        MODIFIER_EVENT_ON_ATTACK,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_EVENT_ON_DEATH,
    }
end

function modifier_ronaldo_innate:Value(name)
    local ability = self:GetAbility()
    if not ability or self:GetParent():PassivesDisabled() then return 0 end
    return ability:GetSpecialValueFor(name)
end

function modifier_ronaldo_innate:GetModifierPreAttack_BonusDamage()
    return self:Value("goal_damage") * self:GetStackCount()
end

function modifier_ronaldo_innate:Ready()
    local every = self:Value("attacks")
    return every > 0 and self.count >= every - 1
end

function modifier_ronaldo_innate:GetModifierPreAttack_CriticalStrike(event)
    if not IsServer() or not self:Ready() then return end
    if not event.target or event.target:IsNull() or not event.target.IsBuilding or event.target:IsBuilding() or event.target:IsOther() then return end
    self.record = event.record
    return self:Value("crit")
end

function modifier_ronaldo_innate:GetModifierProjectileName()
    if IsServer() and self:Ready() then return GOLD_BALL end
end

-- a quicker run once he is fast, so that his feet do not slide over the ground
function modifier_ronaldo_innate:GetActivityTranslationModifiers()
    local speed = self:GetParent():GetIdealSpeed()
    if speed >= 480 then return "ronaldo_run_max" end
    if speed >= 380 then return "ronaldo_run_fast" end
end

function modifier_ronaldo_innate:GetAttackSound()
    return "ronaldo_attack"
end

function modifier_ronaldo_innate:SetCount(count)
    self.count = count
    local parent = self:GetParent()
    -- no ability on purpose: the game draws the picture of the old hero on the buffs of an innate
    local icon = parent:FindModifierByName("modifier_ronaldo_seven") or parent:AddNewModifier(parent, nil, "modifier_ronaldo_seven", {})
    if icon then icon:SetStackCount(count) end
end

function modifier_ronaldo_innate:OnAttack(event)
    if not IsServer() then return end
    local parent = self:GetParent()
    if event.attacker ~= parent or parent:PassivesDisabled() then return end
    if not event.target or event.target:IsNull() or not event.target.IsBuilding or event.target:IsBuilding() or event.target:IsOther() then return end
    if self.record and event.record == self.record then
        parent:EmitSound("ronaldo_kick")
        self:SetCount(0)
    else
        self:SetCount(math.min(self.count + 1, self:Value("attacks") - 1))
    end
end

function modifier_ronaldo_innate:OnAttackLanded(event)
    if not IsServer() or event.attacker ~= self:GetParent() then return end
    if not self.record or event.record ~= self.record then return end
    self.record = nil
    event.target:EmitSound("ronaldo_ball_hit")
    local point = event.target:GetAttachmentOrigin(event.target:ScriptLookupAttachment("attach_hitloc"))
    local particle = ParticleManager:CreateParticle(HIT, PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, point)
    ParticleManager:SetParticleControl(particle, 1, point)
    ParticleManager:ReleaseParticleIndex(particle)
end

function modifier_ronaldo_innate:OnDeath(event)
    if not IsServer() then return end
    local parent = self:GetParent()
    if event.attacker ~= parent or not parent:IsRealHero() then return end
    local unit = event.unit
    if not unit or unit == parent or not unit:IsRealHero() or unit:IsReincarnating() or unit:GetTeamNumber() == parent:GetTeamNumber() then return end
    if parent:PassivesDisabled() then return end
    self:IncrementStackCount()
    local icon = parent:FindModifierByName("modifier_ronaldo_goals") or parent:AddNewModifier(parent, nil, "modifier_ronaldo_goals", {})
    if icon then icon:SetStackCount(self:GetStackCount()) end
    parent:EmitSound("ronaldo_goal")
    local particle = ParticleManager:CreateParticle(CONFETTI, PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:ReleaseParticleIndex(particle)
end

-- only shows how many goals he has scored
modifier_ronaldo_goals = class({})

function modifier_ronaldo_goals:IsHidden() return self:GetStackCount() == 0 end
function modifier_ronaldo_goals:IsDebuff() return false end
function modifier_ronaldo_goals:IsPurgable() return false end
function modifier_ronaldo_goals:RemoveOnDeath() return false end
function modifier_ronaldo_goals:GetTexture() return "ronaldo_innate" end

-- only shows how many attacks he has made on the way to the seventh one
modifier_ronaldo_seven = class({})

function modifier_ronaldo_seven:IsHidden() return self:GetStackCount() == 0 end
function modifier_ronaldo_seven:IsDebuff() return false end
function modifier_ronaldo_seven:IsPurgable() return false end
function modifier_ronaldo_seven:RemoveOnDeath() return false end
function modifier_ronaldo_seven:GetTexture() return "ronaldo_seven" end
