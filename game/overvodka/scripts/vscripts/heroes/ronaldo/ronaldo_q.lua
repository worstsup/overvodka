LinkLuaModifier("modifier_ronaldo_q_slow", "heroes/ronaldo/ronaldo_q", LUA_MODIFIER_MOTION_NONE)

local BALL = "particles/heroes/ronaldo/ronaldo_ball.vpcf"
local HIT = "particles/units/heroes/hero_marci/marci_unleash_attack.vpcf"

ronaldo_q = class({})

function ronaldo_q:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/ronaldo_sounds.vsndevts", context)
    PrecacheResource("particle", BALL, context)
    PrecacheResource("particle", HIT, context)
end

function ronaldo_q:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    caster:EmitSound("ronaldo_kick")
    -- every ball remembers whom it has already hit
    self.balls = self.balls or {}
    self.ball_id = (self.ball_id or 0) + 1
    local id = self.ball_id
    self.balls[id] = { left = self:GetSpecialValueFor("bounces"), hit = {}, first = true }
    self:Kick(caster, self:GetCursorTarget(), id)
end

function ronaldo_q:Kick(source, target, id)
    ProjectileManager:CreateTrackingProjectile({
        Ability = self,
        Source = source,
        Target = target,
        EffectName = BALL,
        iMoveSpeed = self:GetSpecialValueFor("speed"),
        iSourceAttachment = source == self:GetCaster() and DOTA_PROJECTILE_ATTACHMENT_ATTACK_1 or DOTA_PROJECTILE_ATTACHMENT_HITLOCATION,
        bDodgeable = true,
        bVisibleToEnemies = true,
        bProvidesVision = false,
        ExtraData = { id = id },
    })
end

function ronaldo_q:OnProjectileHit_ExtraData(target, location, data)
    if not IsServer() then return end
    local ball = self.balls and self.balls[data.id]
    if not ball then return end
    if not target or target:IsNull() then
        self.balls[data.id] = nil
        return
    end
    local caster = self:GetCaster()
    if ball.first then
        ball.first = false
        if target:TriggerSpellAbsorb(self) then
            self.balls[data.id] = nil
            return
        end
    end
    local origin = target:GetAbsOrigin()
    ball.hit[target:entindex()] = true
    -- the next one is chosen before the damage: this one may not survive it
    local next_target = ball.left > 0 and self:FindNext(target, origin, ball) or nil
    if target:IsAlive() and not target:IsInvulnerable() and not target:IsMagicImmune() then
        EmitSoundOnLocationWithCaster(origin, "ronaldo_ball_hit", caster)
        local particle = ParticleManager:CreateParticle(HIT, PATTACH_WORLDORIGIN, nil)
        local point = target:GetAttachmentOrigin(target:ScriptLookupAttachment("attach_hitloc"))
        ParticleManager:SetParticleControl(particle, 0, point)
        ParticleManager:SetParticleControl(particle, 1, point)
        ParticleManager:ReleaseParticleIndex(particle)
        target:AddNewModifier(caster, self, "modifier_ronaldo_q_slow", { duration = self:GetSpecialValueFor("slow_duration") * (1 - target:GetStatusResistance()) })
        ApplyDamage({
            victim = target,
            attacker = caster,
            damage = self:GetSpecialValueFor("damage") + caster:GetAverageTrueAttackDamage(nil) * self:GetSpecialValueFor("attack_damage") / 100,
            damage_type = self:GetAbilityDamageType(),
            ability = self,
        })
    end
    if next_target and not next_target:IsNull() and next_target:IsAlive() and not target:IsNull() then
        ball.left = ball.left - 1
        self:Kick(target, next_target, data.id)
    else
        self.balls[data.id] = nil
    end
end

-- first somebody the ball has not touched yet, after that anybody but the last one
function ronaldo_q:FindNext(target, origin, ball)
    local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), origin, nil, self:GetSpecialValueFor("bounce_radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_CLOSEST, false)
    local again = nil
    for _, enemy in pairs(enemies) do
        if enemy ~= target then
            if not ball.hit[enemy:entindex()] then return enemy end
            again = again or enemy
        end
    end
    return again
end

modifier_ronaldo_q_slow = class({})

function modifier_ronaldo_q_slow:IsHidden() return false end
function modifier_ronaldo_q_slow:IsDebuff() return true end
function modifier_ronaldo_q_slow:IsPurgable() return true end

function modifier_ronaldo_q_slow:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end

function modifier_ronaldo_q_slow:GetModifierMoveSpeedBonus_Percentage()
    local ability = self:GetAbility()
    return ability and -ability:GetSpecialValueFor("slow") or 0
end
