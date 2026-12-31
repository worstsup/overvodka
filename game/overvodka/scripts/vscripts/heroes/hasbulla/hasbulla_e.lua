LinkLuaModifier("modifier_hasbulla_e", "heroes/hasbulla/hasbulla_e", LUA_MODIFIER_MOTION_NONE)

local HIT = "particles/units/heroes/hero_marci/marci_unleash_attack.vpcf"

hasbulla_e = class({})

function hasbulla_e:Precache(context)
    PrecacheResource("particle", HIT, context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_marci.vsndevts", context)
end

function hasbulla_e:GetIntrinsicModifierName()
    return "modifier_hasbulla_e"
end

-- he sometimes dodges an attack and answers at once
modifier_hasbulla_e = class({})

function modifier_hasbulla_e:IsHidden() return true end
function modifier_hasbulla_e:IsDebuff() return false end
function modifier_hasbulla_e:IsPurgable() return false end

function modifier_hasbulla_e:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_EVASION_CONSTANT,
        MODIFIER_EVENT_ON_ATTACK_FAIL,
    }
end

function modifier_hasbulla_e:GetModifierEvasion_Constant()
    local ability = self:GetAbility()
    if not ability or self:GetParent():PassivesDisabled() then return 0 end
    return ability:GetSpecialValueFor("evasion")
end

function modifier_hasbulla_e:OnAttackFail(event)
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    local enemy = event.attacker
    if event.target ~= parent or not ability or not enemy or enemy:IsNull() then return end
    if parent:IsIllusion() or not parent:IsAlive() or parent:PassivesDisabled() or parent:IsStunned() or parent:IsHexed() then return end
    if not enemy:IsAlive() or enemy:GetTeamNumber() == parent:GetTeamNumber() or enemy:IsBuilding() or enemy:IsOther() then return end
    if enemy:IsAttackImmune() or enemy:IsInvulnerable() then return end
    if (enemy:GetAbsOrigin() - parent:GetAbsOrigin()):Length2D() > ability:GetSpecialValueFor("range") then return end
    local now = GameRules:GetGameTime()
    if self.ready_at and now < self.ready_at then return end
    self.ready_at = now + ability:GetSpecialValueFor("counter_cooldown")

    -- the punch in the middle of another skill would break its animation
    if not parent:HasModifier("modifier_hasbulla_q_combo") and not parent:HasModifier("modifier_hasbulla_w_pound") then
        parent:StartGesture(ACT_DOTA_OVERRIDE_ABILITY_2)
    end
    parent:EmitSound("Hero_Marci.Flurry.Attack")
    local particle = ParticleManager:CreateParticle(HIT, PATTACH_ABSORIGIN_FOLLOW, enemy)
    ParticleManager:SetParticleControlEnt(particle, 0, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", enemy:GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(particle, 1, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", enemy:GetAbsOrigin(), true)
    ParticleManager:ReleaseParticleIndex(particle)
    ApplyDamage({
        victim = enemy,
        attacker = parent,
        damage = parent:GetAverageTrueAttackDamage(nil) * ability:GetSpecialValueFor("counter_damage") / 100,
        damage_type = DAMAGE_TYPE_PHYSICAL,
        ability = ability,
    })
end
