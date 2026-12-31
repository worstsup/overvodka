LinkLuaModifier("modifier_ronaldo_e", "heroes/ronaldo/ronaldo_e", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_stunned_lua", "modifiers/generic/modifier_generic_stunned_lua", LUA_MODIFIER_MOTION_NONE)

local WAVE = "particles/units/heroes/hero_earthshaker/earthshaker_aftershock.vpcf"
local AIR_TIME = 0.52 -- his feet touch the ground at this moment of the animation
local POSE_TIME = 0.35 -- and this long he stands with his arms out

ronaldo_e = class({})

function ronaldo_e:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/ronaldo_sounds.vsndevts", context)
    PrecacheResource("particle", WAVE, context)
end

function ronaldo_e:GetCastRange()
    return self:GetSpecialValueFor("radius")
end

function ronaldo_e:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    caster:EmitSound("ronaldo_jump")
    caster:AddNewModifier(caster, self, "modifier_ronaldo_e", { duration = AIR_TIME + POSE_TIME })
end

function ronaldo_e:Land()
    local caster = self:GetCaster()
    local origin = caster:GetAbsOrigin()
    local radius = self:GetSpecialValueFor("radius")
    caster:EmitSound("ronaldo_siu")
    local particle = ParticleManager:CreateParticle(WAVE, PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, origin)
    ParticleManager:SetParticleControl(particle, 1, Vector(radius, radius, radius))
    ParticleManager:ReleaseParticleIndex(particle)
    GridNav:DestroyTreesAroundPoint(origin, radius, false)
    local enemies = FindUnitsInRadius(caster:GetTeamNumber(), origin, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, enemy in pairs(enemies) do
        enemy:AddNewModifier(caster, self, "modifier_generic_stunned_lua", { duration = self:GetSpecialValueFor("stun_duration") * (1 - enemy:GetStatusResistance()) })
        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage = self:GetSpecialValueFor("damage"),
            damage_type = self:GetAbilityDamageType(),
            ability = self,
        })
    end
end

modifier_ronaldo_e = class({})

function modifier_ronaldo_e:IsHidden() return true end
function modifier_ronaldo_e:IsPurgable() return false end

function modifier_ronaldo_e:OnCreated()
    if not IsServer() then return end
    self:GetParent():StartGesture(ACT_DOTA_CAST_ABILITY_3)
    self:StartIntervalThink(FrameTime())
end

function modifier_ronaldo_e:OnIntervalThink()
    local parent = self:GetParent()
    local ability = self:GetAbility()
    if not ability or not parent:IsAlive() or parent:IsStunned() or parent:IsHexed() then
        parent:RemoveGesture(ACT_DOTA_CAST_ABILITY_3)
        self:Destroy()
        return
    end
    if self:GetElapsedTime() < AIR_TIME then return end
    self:StartIntervalThink(-1)
    ability:Land()
end

function modifier_ronaldo_e:CheckState()
    return {
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
    }
end
