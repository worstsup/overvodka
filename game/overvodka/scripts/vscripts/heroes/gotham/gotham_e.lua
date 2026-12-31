require("heroes/gotham/gotham_brilliant")

local MARK = "particles/heroes/gotham/gotham_brilliant.vpcf"
local POP = "particles/heroes/gotham/gotham_brilliant_pop.vpcf"

gotham_e = class({})

function gotham_e:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/gotham_sounds.vsndevts", context)
    PrecacheResource("particle", MARK, context)
    PrecacheResource("particle", POP, context)
end

function gotham_e:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    caster:EmitSound("gotham_brilliant")
    caster:AddNewModifier(caster, self, "modifier_gotham_e", { duration = self:GetSpecialValueFor("duration") })
end

-- the next attack or skill hits twice as hard
modifier_gotham_e = class({})

function modifier_gotham_e:IsHidden() return false end
function modifier_gotham_e:IsDebuff() return false end
function modifier_gotham_e:IsPurgable() return true end
function modifier_gotham_e:GetEffectName() return MARK end
function modifier_gotham_e:GetEffectAttachType() return PATTACH_OVERHEAD_FOLLOW end

function modifier_gotham_e:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
        MODIFIER_EVENT_ON_ATTACK,
        MODIFIER_EVENT_ON_DEATH,
        MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
    }
end

function modifier_gotham_e:GetModifierPreAttack_CriticalStrike(event)
    if not IsServer() or self.record then return end
    if not event.target or event.target:IsNull() or not event.target.IsBuilding or event.target:IsBuilding() or event.target:IsOther() then return end
    self.crit = event.record
    return self:GetAbility() and self:GetAbility():GetSpecialValueFor("multiplier") or nil
end

-- the piece is in the air: this attack has taken the "!!"
function modifier_gotham_e:OnAttack(event)
    if not IsServer() or event.attacker ~= self:GetParent() or self.record then return end
    if not self.crit or event.record ~= self.crit then return end
    self.record = event.record
    self.target = event.target
    self:SetDuration(5, true)
end

function modifier_gotham_e:OnDeath(event)
    if not IsServer() or not self.record or event.unit ~= self.target then return end
    if event.attacker ~= self:GetParent() or event.inflictor then return end
    GothamBrilliantKill(self:GetParent(), event.unit)
end

function modifier_gotham_e:OnAttackRecordDestroy(event)
    if IsServer() and self.record and event.record == self.record then self:Destroy() end
end
