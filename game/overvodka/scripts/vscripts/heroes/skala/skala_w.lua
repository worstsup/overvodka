require("heroes/skala/skala_voice")

LinkLuaModifier("modifier_generic_arc_lua", "modifiers/generic/modifier_generic_arc_lua", LUA_MODIFIER_MOTION_BOTH)
LinkLuaModifier("modifier_generic_stunned_lua", "modifiers/generic/modifier_generic_stunned_lua", LUA_MODIFIER_MOTION_NONE)

skala_w = class({})

function skala_w:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/skala_sounds.vsndevts", context)
    PrecacheResource("particle", "particles/units/heroes/hero_brewmaster/brewmaster_thunder_clap.vpcf", context)
end

function skala_w:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function skala_w:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    local origin = caster:GetAbsOrigin()
    local vector = point - origin
    vector.z = 0
    local distance = vector:Length2D()
    local direction = distance > 1 and vector:Normalized() or caster:GetForwardVector()

    caster:EmitSound("skala_jump")
    SkalaSay(caster, "w")
    ProjectileManager:ProjectileDodge(caster)
    caster:SetForwardVector(direction)

    local arc = caster:AddNewModifier(caster, self, "modifier_generic_arc_lua", {
        dir_x = direction.x,
        dir_y = direction.y,
        distance = distance,
        duration = self:GetSpecialValueFor("leap_duration"),
        height = self:GetSpecialValueFor("leap_height"),
        fix_end = false,
        isStun = true,
        isForward = true,
        activity = ACT_DOTA_CAST_ABILITY_2,
    })
    if not arc or arc:IsNull() then return end
    arc:SetEndCallback(function()
        if self:IsNull() or caster:IsNull() then return end
        FindClearSpaceForUnit(caster, caster:GetAbsOrigin(), true)
        if caster:IsAlive() then
            caster:StartGesture(ACT_DOTA_CAST_ABILITY_2_END)
            self:Land(caster:GetAbsOrigin())
        end
    end)
end

function skala_w:Land(point)
    local caster = self:GetCaster()
    local radius = self:GetSpecialValueFor("radius")
    local damage = self:GetSpecialValueFor("damage") + caster:GetStrength() * self:GetSpecialValueFor("strength_damage") / 100

    EmitSoundOnLocationWithCaster(point, "skala_elbow", caster)
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_brewmaster/brewmaster_thunder_clap.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, point)
    ParticleManager:SetParticleControl(particle, 1, Vector(radius, radius, radius))
    ParticleManager:ReleaseParticleIndex(particle)
    ScreenShake(point, 10, 100, 0.4, 1200, 0, true)
    GridNav:DestroyTreesAroundPoint(point, radius, false)

    local enemies = FindUnitsInRadius(caster:GetTeamNumber(), point, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, enemy in pairs(enemies) do
        enemy:AddNewModifier(caster, self, "modifier_generic_stunned_lua", { duration = self:GetSpecialValueFor("stun_duration") })
        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage = damage,
            damage_type = self:GetAbilityDamageType(),
            ability = self,
        })
    end
end
