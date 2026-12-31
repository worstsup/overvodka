LinkLuaModifier("modifier_ronaldo_r_shot", "heroes/ronaldo/ronaldo_r", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_stunned_lua", "modifiers/generic/modifier_generic_stunned_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_knockback_lua", "modifiers/generic/modifier_generic_knockback_lua", LUA_MODIFIER_MOTION_BOTH)

local BALL = "particles/heroes/ronaldo/ronaldo_free_kick.vpcf"
local BALL_MODEL = "models/ronaldo/ball.vmdl"
local EXPLOSION = "particles/units/heroes/hero_marci/marci_unleash_pulse.vpcf"
local WAVE = "particles/units/heroes/hero_earthshaker/earthshaker_aftershock.vpcf"
local HIT_TIME = 0.36 -- his foot reaches the ball at this moment of the animation

ronaldo_r = class({})

function ronaldo_r:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/ronaldo_sounds.vsndevts", context)
    PrecacheResource("model", BALL_MODEL, context)
    PrecacheResource("particle", BALL, context)
    PrecacheResource("particle", EXPLOSION, context)
    PrecacheResource("particle", WAVE, context)
end

-- while he aims, a line shows where the ball will fly
function ronaldo_r:Spawn()
    if not IsClient() then return end
    CustomIndicator:RegisterLinear(self, { range = 3000, radius = "width" })
end

function ronaldo_r:GetCastRange()
    return 25000
end

function ronaldo_r:GetChannelTime()
    return self:GetSpecialValueFor("channel_time")
end

function ronaldo_r:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local direction = self:GetCursorPosition() - caster:GetAbsOrigin()
    direction.z = 0
    if direction:Length2D() < 1 then
        direction = caster:GetForwardVector()
        direction.z = 0
    end
    self.direction = direction:Normalized()
    caster:SetForwardVector(self.direction)
    caster:FaceTowards(caster:GetAbsOrigin() + self.direction * 100)
    caster:EmitSound("ronaldo_whistle")
    self:RemoveBall()
    -- the ball lies in front of him while he gets ready
    local point = GetGroundPosition(caster:GetAbsOrigin() + self.direction * 70, caster) + Vector(0, 0, 14)
    self.ball = SpawnEntityFromTableSynchronous("prop_dynamic", { model = BALL_MODEL, origin = point })
end

function ronaldo_r:RemoveBall()
    if self.ball and not self.ball:IsNull() then UTIL_Remove(self.ball) end
    self.ball = nil
end

function ronaldo_r:OnChannelFinish(interrupted)
    if not IsServer() then return end
    if interrupted then
        self:RemoveBall()
        return
    end
    local caster = self:GetCaster()
    caster:AddNewModifier(caster, self, "modifier_ronaldo_r_shot", { duration = HIT_TIME })
end

function ronaldo_r:Shoot()
    local caster = self:GetCaster()
    local width = self:GetSpecialValueFor("width")
    caster:EmitSound("ronaldo_shot")
    self.shots = self.shots or {}
    self.shot_id = (self.shot_id or 0) + 1
    self.shots[self.shot_id] = {}
    local distance = 20000
    local speed = self:GetSpecialValueFor("speed")
    local id = self.shot_id
    ProjectileManager:CreateLinearProjectile({
        Ability = self,
        Source = caster,
        EffectName = BALL,
        vSpawnOrigin = caster:GetAbsOrigin() + self.direction * 70,
        vVelocity = self.direction * speed,
        fDistance = distance,
        fStartRadius = width,
        fEndRadius = width,
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
        iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
        bProvidesVision = true,
        iVisionRadius = 400,
        iVisionTeamNumber = caster:GetTeamNumber(),
        ExtraData = { id = id },
    })
    Timers:CreateTimer(distance / speed + 1, function()
        if not self:IsNull() then self.shots[id] = nil end
    end)
end

-- creeps do not stop the ball, the first hero does
function ronaldo_r:OnProjectileHit_ExtraData(target, location, data)
    if not IsServer() or not target or target:IsNull() then return end
    local hit = self.shots and self.shots[data.id]
    if not hit then return end
    if not target:IsHero() then
        self:Damage(target, hit, self:GetSpecialValueFor("creep_damage") / 100)
        return false
    end
    local caster = self:GetCaster()
    local origin = target:GetAbsOrigin()
    local radius = self:GetSpecialValueFor("radius")
    EmitSoundOnLocationWithCaster(origin, "ronaldo_goal_hit", caster)
    local particle = ParticleManager:CreateParticle(EXPLOSION, PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, origin)
    ParticleManager:SetParticleControl(particle, 1, Vector(radius, radius, radius))
    ParticleManager:ReleaseParticleIndex(particle)
    local wave = ParticleManager:CreateParticle(WAVE, PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(wave, 0, origin)
    ParticleManager:SetParticleControl(wave, 1, Vector(radius, radius, radius))
    ParticleManager:ReleaseParticleIndex(wave)
    AddFOWViewer(caster:GetTeamNumber(), origin, 500, 2, false)
    local flight = self.direction
    local enemies = FindUnitsInRadius(caster:GetTeamNumber(), origin, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, enemy in pairs(enemies) do
        if not hit[enemy:entindex()] then
            enemy:AddNewModifier(caster, self, "modifier_generic_stunned_lua", { duration = self:GetSpecialValueFor("stun_duration") * (1 - enemy:GetStatusResistance()) })
            enemy:AddNewModifier(caster, self, "modifier_generic_knockback_lua", {
                duration = 0.4,
                distance = self:GetSpecialValueFor("push_distance"),
                height = 80,
                direction_x = flight.x,
                direction_y = flight.y,
            })
            self:Damage(enemy, hit, 1)
        end
    end
    return self:GetSpecialValueFor("pierce") == 0
end

function ronaldo_r:Damage(target, hit, part)
    if hit[target:entindex()] then return end
    hit[target:entindex()] = true
    ApplyDamage({
        victim = target,
        attacker = self:GetCaster(),
        damage = self:GetSpecialValueFor("damage") * part,
        damage_type = self:GetAbilityDamageType(),
        ability = self,
    })
end

-- the run-up: the ball flies when his foot reaches it
modifier_ronaldo_r_shot = class({})

function modifier_ronaldo_r_shot:IsHidden() return true end
function modifier_ronaldo_r_shot:IsPurgable() return false end

function modifier_ronaldo_r_shot:OnCreated()
    if not IsServer() then return end
    self:GetParent():StartGesture(ACT_DOTA_CAST_ABILITY_4)
end

function modifier_ronaldo_r_shot:OnDestroy()
    if not IsServer() then return end
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return end
    ability:RemoveBall()
    local parent = self:GetParent()
    if parent:IsAlive() and not parent:IsStunned() and not parent:IsHexed() then ability:Shoot() end
end

function modifier_ronaldo_r_shot:CheckState()
    return {
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
    }
end
