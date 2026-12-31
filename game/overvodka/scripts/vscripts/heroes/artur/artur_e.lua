LinkLuaModifier("modifier_generic_stunned_lua", "modifiers/generic/modifier_generic_stunned_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_artur_e_slow", "heroes/artur/artur_e", LUA_MODIFIER_MOTION_NONE)

artur_e = class({})

local BOOK = "particles/heroes/artur/artur_e_book.vpcf"
local BIG_BOOK = "particles/heroes/artur/artur_e_book_big.vpcf"

function artur_e:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/artur_sounds.vsndevts", context)
    PrecacheResource("model", "models/artur/book.vmdl", context)
    PrecacheResource("particle", BOOK, context)
    PrecacheResource("particle", BIG_BOOK, context)
    PrecacheResource("particle", "particles/generic_gameplay/dust_impact.vpcf", context)
end

-- while he aims, an arrow shows where the books will fly
function artur_e:Spawn()
    if not IsClient() then return end
    CustomIndicator:RegisterLinear(self, {
        range = function(ability)
            return ability:GetSpecialValueFor("distance") + ability:GetCaster():GetCastRangeBonus()
        end,
        radius = "width",
    })
end

-- the client shows how far the books fly, the server lets him throw them from any place
function artur_e:GetCastRange(location, target)
    if IsServer() then return 25000 end
    return self:GetSpecialValueFor("distance")
end

function artur_e:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local vector = self:GetCursorPosition() - caster:GetAbsOrigin()
    vector.z = 0
    local direction = vector:Length2D() > 1 and vector:Normalized() or caster:GetForwardVector()
    direction.z = 0
    direction = direction:Normalized()
    caster:EmitSound("artur_book_voice")

    -- every wave of one cast flies the same way, even if he walks or turns
    local left = self:GetSpecialValueFor("waves")
    Timers:CreateTimer(0, function()
        if self:IsNull() or caster:IsNull() or not caster:IsAlive() then return end
        if caster:IsStunned() or caster:IsHexed() or caster:IsSilenced() then return end
        self:ThrowWave(direction)
        left = left - 1
        if left > 0 then return self:GetSpecialValueFor("interval") end
    end)
end

-- three books at once like a fan: one in the center and one on each side
function artur_e:ThrowWave(direction)
    local caster = self:GetCaster()
    caster:StartGesture(ACT_DOTA_CAST_ABILITY_3_END)
    caster:EmitSound("artur_book")
    self.waves = self.waves or {}
    self.wave_id = (self.wave_id or 0) + 1
    local id = self.wave_id
    self.waves[id] = {}
    for i = -1, 1 do
        self:Throw(RotatePosition(Vector(0, 0, 0), QAngle(0, i * self:GetSpecialValueFor("angle"), 0), direction), i == 0, id)
    end
    local flight = (self:GetSpecialValueFor("distance") + caster:GetCastRangeBonus()) / self:GetSpecialValueFor("speed")
    Timers:CreateTimer(flight + 1, function()
        if not self:IsNull() then self.waves[id] = nil end
    end)
end

-- books fly through everybody, the center one is the big one: double damage and a stun
function artur_e:Throw(direction, center, id)
    local caster = self:GetCaster()
    local width = self:GetSpecialValueFor("width") * (center and 1.5 or 1)
    ProjectileManager:CreateLinearProjectile({
        Ability = self,
        Source = caster,
        EffectName = center and BIG_BOOK or BOOK,
        vSpawnOrigin = caster:GetAbsOrigin(),
        vVelocity = direction * self:GetSpecialValueFor("speed"),
        fDistance = self:GetSpecialValueFor("distance") + caster:GetCastRangeBonus(),
        fStartRadius = width,
        fEndRadius = width,
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
        iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
        bProvidesVision = false,
        ExtraData = { center = center and 1 or 0, id = id },
    })
end

-- one enemy takes at most the damage of the center book from a wave, even if all three books hit him at close range
function artur_e:OnProjectileHit_ExtraData(target, location, data)
    if not IsServer() or not target or target:IsNull() then return false end
    local hits = self.waves and self.waves[data.id] or {}
    local center = data.center == 1
    local index = target:entindex()
    local taken = hits[index] or 0
    local power = (center and 2 or 1) - taken
    if power <= 0 then return false end
    hits[index] = taken + power

    local caster = self:GetCaster()
    target:EmitSound("artur_book_hit")
    local particle = ParticleManager:CreateParticle("particles/generic_gameplay/dust_impact.vpcf", PATTACH_ABSORIGIN, target)
    ParticleManager:ReleaseParticleIndex(particle)
    target:AddNewModifier(caster, self, "modifier_artur_e_slow", {
        duration = self:GetSpecialValueFor("slow_duration") * (1 - target:GetStatusResistance()),
    })
    if center then
        target:AddNewModifier(caster, self, "modifier_generic_stunned_lua", { duration = self:GetSpecialValueFor("stun_duration") })
    end
    local damage = self:GetSpecialValueFor("damage") + caster:GetIntellect(false) * self:GetSpecialValueFor("int_damage") / 100
    ApplyDamage({
        victim = target,
        attacker = caster,
        damage = damage * power,
        damage_type = self:GetAbilityDamageType(),
        ability = self,
    })
    return false
end

modifier_artur_e_slow = class({})

function modifier_artur_e_slow:IsHidden() return false end
function modifier_artur_e_slow:IsDebuff() return true end
function modifier_artur_e_slow:IsPurgable() return true end

function modifier_artur_e_slow:OnCreated()
    local ability = self:GetAbility()
    self.slow = ability and -ability:GetSpecialValueFor("slow") or 0
end

function modifier_artur_e_slow:OnRefresh()
    self:OnCreated()
end

function modifier_artur_e_slow:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end

function modifier_artur_e_slow:GetModifierMoveSpeedBonus_Percentage()
    return self.slow
end
