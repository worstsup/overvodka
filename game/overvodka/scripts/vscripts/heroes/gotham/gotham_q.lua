require("heroes/gotham/gotham_brilliant")

LinkLuaModifier("modifier_gotham_q_rook", "heroes/gotham/gotham_q", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_gotham_q_taunt", "heroes/gotham/gotham_q", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_stunned_lua", "modifiers/generic/modifier_generic_stunned_lua", LUA_MODIFIER_MOTION_NONE)

local THROW = "particles/heroes/gotham/gotham_rook.vpcf"
local EXPLOSION = "particles/units/heroes/hero_marci/marci_unleash_pulse.vpcf"
local WAVE = "particles/units/heroes/hero_earthshaker/earthshaker_aftershock.vpcf"
local TAUNT = "particles/units/heroes/hero_axe/axe_beserkers_call.vpcf"
local CREEP_PART = 4 -- a hero takes as much health from the rook as four creeps

gotham_q = class({})

function gotham_q:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/gotham_sounds.vsndevts", context)
    PrecacheResource("model", "models/gotham/rook.vmdl", context)
    for _, name in pairs({ THROW, EXPLOSION, WAVE, TAUNT }) do
        PrecacheResource("particle", name, context)
    end
end

function gotham_q:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function gotham_q:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local origin, point = caster:GetAbsOrigin(), GetGroundPosition(self:GetCursorPosition(), caster)
    local way = point - origin
    way.z = 0
    local distance = math.max(way:Length2D(), 50)
    local direction = way:Length2D() > 1 and way:Normalized() or caster:GetForwardVector()
    caster:EmitSound("gotham_rook")
    -- a brilliant move counts from the throw, so remember it for this rook
    local multiplier = GothamTakeBrilliant(caster)
    ProjectileManager:CreateLinearProjectile({
        Ability = self,
        Source = caster,
        EffectName = THROW,
        vSpawnOrigin = origin,
        vVelocity = direction * self:GetSpecialValueFor("speed"),
        fDistance = distance,
        fStartRadius = 0,
        fEndRadius = 0,
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_NONE,
        iUnitTargetType = DOTA_UNIT_TARGET_NONE,
        ExtraData = { multiplier = multiplier, x = origin.x + direction.x * distance, y = origin.y + direction.y * distance },
    })
end

function gotham_q:OnProjectileHit_ExtraData(target, location, data)
    if not IsServer() or target then return end
    self:Place(GetGroundPosition(Vector(data.x, data.y, 0), nil), data.multiplier)
    return true
end

function gotham_q:Place(point, multiplier)
    local caster = self:GetCaster()
    local rook = CreateUnitByName("npc_gotham_rook", point, false, caster, caster, caster:GetTeamNumber())
    if not rook then return end
    local radius = self:GetSpecialValueFor("radius")
    rook:SetOwner(caster)
    rook.multiplier = multiplier
    rook:AddNewModifier(caster, self, "modifier_gotham_q_rook", { duration = self:GetSpecialValueFor("life_time") })
    ResolveNPCPositions(point, 128)
    rook:EmitSound("gotham_rook_hit")
    local particle = ParticleManager:CreateParticle(WAVE, PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, point)
    ParticleManager:SetParticleControl(particle, 1, Vector(radius, radius, radius))
    ParticleManager:ReleaseParticleIndex(particle)
    for _, enemy in pairs(self:Enemies(point, radius)) do
        enemy:AddNewModifier(caster, self, "modifier_gotham_q_taunt", {
            duration = self:GetSpecialValueFor("taunt_duration") * (1 - enemy:GetStatusResistance()),
            rook = rook:entindex(),
        })
    end
end

function gotham_q:Enemies(point, radius)
    return FindUnitsInRadius(self:GetCaster():GetTeamNumber(), point, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
end

function gotham_q:Explode(point, multiplier)
    local caster = self:GetCaster()
    local radius = self:GetSpecialValueFor("radius")
    local stun = self:GetSpecialValueFor("stun_duration")
    EmitSoundOnLocationWithCaster(point, "gotham_rook_break", caster)
    local particle = ParticleManager:CreateParticle(EXPLOSION, PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, point)
    ParticleManager:SetParticleControl(particle, 1, Vector(radius, radius, radius))
    ParticleManager:ReleaseParticleIndex(particle)
    for _, enemy in pairs(self:Enemies(point, radius)) do
        if stun > 0 then
            enemy:AddNewModifier(caster, self, "modifier_generic_stunned_lua", { duration = stun * (1 - enemy:GetStatusResistance()) })
        end
        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage = self:GetSpecialValueFor("damage") * multiplier,
            damage_type = self:GetAbilityDamageType(),
            ability = self,
        })
        if multiplier > 1 then GothamBrilliantKill(caster, enemy) end
    end
end

-- the rook: only attacks hurt it, and it blows up when it is broken
modifier_gotham_q_rook = class({})

function modifier_gotham_q_rook:IsHidden() return true end
function modifier_gotham_q_rook:IsPurgable() return false end

function modifier_gotham_q_rook:OnCreated()
    self.health = (self:GetAbility() and self:GetAbility():GetSpecialValueFor("hits") or 3) * CREEP_PART
    if not IsServer() then return end
    local parent = self:GetParent()
    parent:SetBaseMaxHealth(self.health)
    parent:SetMaxHealth(self.health)
    parent:SetHealth(self.health)
end

function modifier_gotham_q_rook:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_MAGICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PURE,
        MODIFIER_PROPERTY_HEALTHBAR_PIPS,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_gotham_q_rook:GetAbsoluteNoDamagePhysical() return 1 end
function modifier_gotham_q_rook:GetAbsoluteNoDamageMagical() return 1 end
function modifier_gotham_q_rook:GetAbsoluteNoDamagePure() return 1 end
function modifier_gotham_q_rook:GetModifierHealthBarPips() return self.health / CREEP_PART end

function modifier_gotham_q_rook:CheckState()
    return {
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_MAGIC_IMMUNE] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
    }
end

function modifier_gotham_q_rook:OnAttackLanded(event)
    if not IsServer() or event.target ~= self:GetParent() or self.broken then return end
    local parent = self:GetParent()
    local left = parent:GetHealth() - (event.attacker:IsHero() and CREEP_PART or 1)
    if left > 0 then
        parent:SetHealth(left)
        parent:EmitSound("gotham_piece_hit")
        return
    end
    self.broken = true
    self:Destroy()
end

function modifier_gotham_q_rook:OnDestroy()
    if not IsServer() then return end
    local parent, ability = self:GetParent(), self:GetAbility()
    if parent:IsNull() then return end
    local point = parent:GetAbsOrigin()
    parent:AddNoDraw()
    parent:ForceKill(false)
    -- nobody took the rook: it just falls apart
    if not ability or ability:IsNull() then return end
    if self.broken then
        ability:Explode(point, parent.multiplier or 1)
    else
        EmitSoundOnLocationWithCaster(point, "gotham_rook_hit", ability:GetCaster())
    end
end

-- nobody can refuse a free rook
modifier_gotham_q_taunt = class({})

function modifier_gotham_q_taunt:IsHidden() return false end
function modifier_gotham_q_taunt:IsDebuff() return true end
function modifier_gotham_q_taunt:IsPurgable() return false end
function modifier_gotham_q_taunt:GetStatusEffectName() return "particles/status_fx/status_effect_beserkers_call.vpcf" end

function modifier_gotham_q_taunt:OnCreated(data)
    if not IsServer() then return end
    self.rook = EntIndexToHScript(data.rook)
    self:Force()
    self:StartIntervalThink(0.1)
end

function modifier_gotham_q_taunt:OnRefresh(data)
    self:OnCreated(data)
end

function modifier_gotham_q_taunt:Force()
    local parent = self:GetParent()
    parent:SetForceAttackTarget(self.rook)
    parent:MoveToTargetToAttack(self.rook)
end

function modifier_gotham_q_taunt:OnIntervalThink()
    if not self.rook or self.rook:IsNull() or not self.rook:IsAlive() then self:Destroy() end
end

function modifier_gotham_q_taunt:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent:IsNull() then parent:SetForceAttackTarget(nil) end
end

function modifier_gotham_q_taunt:CheckState()
    return { [MODIFIER_STATE_COMMAND_RESTRICTED] = true }
end
