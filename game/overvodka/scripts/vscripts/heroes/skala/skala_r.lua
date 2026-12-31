LinkLuaModifier("modifier_generic_arc_lua", "modifiers/generic/modifier_generic_arc_lua", LUA_MODIFIER_MOTION_BOTH)
LinkLuaModifier("modifier_skala_r_ring", "heroes/skala/skala_r", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_skala_r_buff", "heroes/skala/skala_r", LUA_MODIFIER_MOTION_NONE)

local TICK = 0.05
local ROPE_WIDTH = 40       -- how close to the ropes a unit gets before it is thrown back
local COLLAPSE_TIME = 1.75 -- length of the collapse animation
local TELEPORT_DISTANCE = 3000 -- further out than this means the unit used a real teleport
local TELEPORT_START = "particles/items_fx/blink_dagger_start.vpcf"
local TELEPORT_END = "particles/items_fx/blink_dagger_end.vpcf"

skala_r = class({})

function skala_r:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/skala_sounds.vsndevts", context)
    PrecacheResource("model", "models/skala/ring.vmdl", context)
    PrecacheResource("particle", TELEPORT_START, context)
    PrecacheResource("particle", TELEPORT_END, context)
end

function skala_r:GetAOERadius()
    return self:GetSpecialValueFor("half_size")
end

function skala_r:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local point = GetGroundPosition(self:GetCursorPosition(), caster)
    local duration = self:GetSpecialValueFor("duration")
    local half_size = self:GetSpecialValueFor("half_size")

    GridNav:DestroyTreesAroundPoint(point, half_size * 1.42, false)
    AddFOWViewer(caster:GetTeamNumber(), point, half_size * 1.42, duration, false)

    -- the ring needs its owner inside, so he is moved to the middle before it appears
    self:Teleport(caster, point)
    -- on a cliff or in a wall he is put next to the point, and the ring has to follow him or it breaks at once
    local landed = caster:GetAbsOrigin()
    if (landed - point):Length2D() > half_size * 0.5 then
        point = GetGroundPosition(landed, caster)
        GridNav:DestroyTreesAroundPoint(point, half_size * 1.42, false)
        AddFOWViewer(caster:GetTeamNumber(), point, half_size * 1.42, duration, false)
    end
    CreateModifierThinker(caster, self, "modifier_skala_r_ring", { duration = duration }, point, caster:GetTeamNumber(), false)
end

function skala_r:Teleport(caster, point)
    local start = ParticleManager:CreateParticle(TELEPORT_START, PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(start, 0, caster:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(start)

    ProjectileManager:ProjectileDodge(caster)
    FindClearSpaceForUnit(caster, point, true)

    local finish = ParticleManager:CreateParticle(TELEPORT_END, PATTACH_ABSORIGIN, caster)
    ParticleManager:ReleaseParticleIndex(finish)
end

-- the ring itself
modifier_skala_r_ring = class({})

function modifier_skala_r_ring:IsHidden() return true end
function modifier_skala_r_ring:IsPurgable() return false end

function modifier_skala_r_ring:OnCreated()
    if not IsServer() then return end
    local ability = self:GetAbility()
    self.caster = self:GetCaster()
    self.origin = self:GetParent():GetAbsOrigin()
    self.half_size = ability:GetSpecialValueFor("half_size")
    self.rope_damage = ability:GetSpecialValueFor("rope_damage")
    self.rope_push = ability:GetSpecialValueFor("rope_push")
    self.damage_type = ability:GetAbilityDamageType()
    self.trapped = {}

    -- everyone standing inside when the ring appears is trapped, even right at the ropes
    for _, enemy in pairs(self:FindEnemies()) do
        if self:DistanceFromCenter(enemy) < self.half_size then
            self.trapped[enemy:entindex()] = enemy
        end
    end

    self.prop = SpawnEntityFromTableSynchronous("prop_dynamic", { model = "models/skala/ring.vmdl" })
    self.prop:SetAbsOrigin(GetGroundPosition(self.origin, nil))

    self:StartIntervalThink(TICK)
    self:OnIntervalThink()
end

function modifier_skala_r_ring:OnDestroy()
    if not IsServer() then return end
    self:Collapse()
    if self.caster and not self.caster:IsNull() then
        self.caster:RemoveModifierByName("modifier_skala_r_buff")
    end
end

-- the ring falls apart and sinks into the ground
function modifier_skala_r_ring:Collapse()
    local prop = self.prop
    if not prop or prop:IsNull() then return end
    self.prop = nil
    DoEntFireByInstanceHandle(prop, "SetAnimation", "ring_collapse", 0, nil, nil)
    Timers:CreateTimer(COLLAPSE_TIME, function()
        if not prop:IsNull() then UTIL_Remove(prop) end
    end)
end

-- the ring is square, so the distance is measured along the sides
function modifier_skala_r_ring:DistanceFromCenter(unit)
    local offset = unit:GetAbsOrigin() - self.origin
    return math.max(math.abs(offset.x), math.abs(offset.y))
end

function modifier_skala_r_ring:FindEnemies()
    local found = FindUnitsInRadius(self.caster:GetTeamNumber(), self.origin, nil, self.half_size * 1.42, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_ANY_ORDER, false)
    local enemies = {}
    for _, enemy in pairs(found) do
        -- Roshan must not be thrown around by the ropes
        if enemy:GetUnitName() ~= "npc_dota_roshan" then table.insert(enemies, enemy) end
    end
    return enemies
end

function modifier_skala_r_ring:OnIntervalThink()
    local caster = self.caster
    local ability = self:GetAbility()
    if not caster or caster:IsNull() or not ability or ability:IsNull() then
        self:Destroy()
        return
    end

    -- the ring is gone as soon as its owner dies or steps out of it
    if not caster:IsAlive() or self:DistanceFromCenter(caster) > self.half_size then
        self:Destroy()
        return
    end

    if not caster:HasModifier("modifier_skala_r_buff") then
        caster:AddNewModifier(caster, ability, "modifier_skala_r_buff", {})
    end

    for _, enemy in pairs(self:FindEnemies()) do
        if self:DistanceFromCenter(enemy) < self.half_size - ROPE_WIDTH * 1.5 then
            self.trapped[enemy:entindex()] = enemy
        end
    end

    for index, enemy in pairs(self.trapped) do
        if enemy:IsNull() or not enemy:IsAlive() then
            self.trapped[index] = nil
        elseif not enemy:IsInvulnerable() and not enemy:IsOutOfGame() then -- those are left alone until it ends
            local distance = self:DistanceFromCenter(enemy)
            if distance > TELEPORT_DISTANCE then
                self.trapped[index] = nil
            elseif distance > self.half_size then
                self:BringBack(enemy)
                self:HitRopes(enemy)
            elseif distance >= self.half_size - ROPE_WIDTH and not enemy:HasModifier("modifier_generic_arc_lua") then
                self:HitRopes(enemy)
            end
        end
    end
end

-- whatever carried the enemy over the ropes (blink, leap, push), he ends up at the ropes again
function modifier_skala_r_ring:BringBack(enemy)
    local limit = self.half_size - ROPE_WIDTH
    local offset = enemy:GetAbsOrigin() - self.origin
    local point = self.origin + Vector(math.max(-limit, math.min(limit, offset.x)), math.max(-limit, math.min(limit, offset.y)), 0)
    enemy:InterruptMotionControllers(false)
    enemy:RemoveModifierByName("modifier_generic_arc_lua")
    enemy:SetAbsOrigin(GetGroundPosition(point, enemy))
end

function modifier_skala_r_ring:HitRopes(enemy)
    local ability = self:GetAbility()
    local direction = self.origin - enemy:GetAbsOrigin()
    direction.z = 0
    direction = direction:Normalized()

    local arc = enemy:AddNewModifier(self.caster, ability, "modifier_generic_arc_lua", {
        dir_x = direction.x,
        dir_y = direction.y,
        distance = self.rope_push,
        duration = 0.35,
        height = 60,
        fix_end = false,
        isStun = true,
    })
    if arc and not arc:IsNull() then
        arc:SetEndCallback(function()
            if not enemy:IsNull() then
                FindClearSpaceForUnit(enemy, enemy:GetAbsOrigin(), true)
            end
        end)
    end

    ApplyDamage({
        victim = enemy,
        attacker = self.caster,
        damage = self.rope_damage,
        damage_type = self.damage_type,
        ability = ability,
    })
end

-- what the hero gets while he stands in his ring
modifier_skala_r_buff = class({})

function modifier_skala_r_buff:IsHidden() return false end
function modifier_skala_r_buff:IsDebuff() return false end
function modifier_skala_r_buff:IsPurgable() return false end

function modifier_skala_r_buff:OnCreated()
    local ability = self:GetAbility()
    if not ability then return end
    self.attack_speed = ability:GetSpecialValueFor("attack_speed")
    self.bonus_damage = ability:GetSpecialValueFor("bonus_damage")
    self.armor = ability:GetSpecialValueFor("armor")
    self.health_regen = ability:GetSpecialValueFor("health_regen")
end

function modifier_skala_r_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE,
    }
end

function modifier_skala_r_buff:GetModifierAttackSpeedBonus_Constant() return self.attack_speed end
function modifier_skala_r_buff:GetModifierPreAttack_BonusDamage() return self.bonus_damage end
function modifier_skala_r_buff:GetModifierPhysicalArmorBonus() return self.armor end
function modifier_skala_r_buff:GetModifierHealthRegenPercentage() return self.health_regen end
