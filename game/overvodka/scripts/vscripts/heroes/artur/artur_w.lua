LinkLuaModifier("modifier_artur_w", "heroes/artur/artur_w", LUA_MODIFIER_MOTION_HORIZONTAL)

artur_w = class({})

function artur_w:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/artur_sounds.vsndevts", context)
    PrecacheResource("model", "models/artur/taxi.vmdl", context)
    PrecacheResource("particle", "particles/units/heroes/hero_spirit_breaker/spirit_breaker_charge.vpcf", context)
end

-- the client shows how far the taxi goes, the server lets him start the drive from any place
function artur_w:GetCastRange(location, target)
    if IsServer() then return 25000 end
    return self:GetSpecialValueFor("distance")
end

function artur_w:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local vector = self:GetCursorPosition() - caster:GetAbsOrigin()
    vector.z = 0
    local direction = vector:Length2D() > 1 and vector:Normalized() or caster:GetForwardVector()
    direction.z = 0
    local max_distance = self:GetSpecialValueFor("distance") + caster:GetCastRangeBonus()
    local distance = math.max(math.min(vector:Length2D(), max_distance), 200)

    caster:EmitSound("artur_taxi")
    caster:EmitSound("artur_taxi_voice")
    -- the car of the event catches him in the taxi too, everything else can be dodged
    if not caster:HasModifier("modifier_overvodka_car_grab_warning") then
        ProjectileManager:ProjectileDodge(caster)
    end
    caster:SetForwardVector(direction)
    caster:AddNewModifier(caster, self, "modifier_artur_w", {
        x = direction.x,
        y = direction.y,
        distance = distance,
        duration = distance / self:GetSpecialValueFor("speed") + 0.1,
    })
end

modifier_artur_w = class({})

function modifier_artur_w:IsHidden() return true end
function modifier_artur_w:IsPurgable() return false end

function modifier_artur_w:OnCreated(kv)
    if not IsServer() then return end
    local ability = self:GetAbility()
    self.direction = Vector(kv.x, kv.y, 0)
    self.left = kv.distance
    self.speed = ability:GetSpecialValueFor("speed")
    self.radius = ability:GetSpecialValueFor("radius")
    self.damage = ability:GetSpecialValueFor("damage")
    self.push = ability:GetSpecialValueFor("push_distance")
    self.stun = ability:GetSpecialValueFor("stun_duration")
    self.hit = {}
    local parent = self:GetParent()
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_spirit_breaker/spirit_breaker_charge.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    self:AddParticle(particle, false, false, -1, false, false)
    if not self:ApplyHorizontalMotionController() then self:Destroy() end
end

function modifier_artur_w:UpdateHorizontalMotion(parent, dt)
    local step = math.min(self.speed * dt, self.left)
    self.left = self.left - step
    local position = GetGroundPosition(parent:GetAbsOrigin() + self.direction * step, parent)
    parent:SetAbsOrigin(position)
    GridNav:DestroyTreesAroundPoint(position, self.radius, false)

    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        local enemies = FindUnitsInRadius(parent:GetTeamNumber(), position, nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
        for _, enemy in pairs(enemies) do
            local index = enemy:entindex()
            if not self.hit[index] then
                self.hit[index] = true
                self:Hit(enemy, position, ability)
            end
        end
    end
    if self.left <= 0 then self:Destroy() end
end

-- the car throws the enemy to the side it hit him on
function modifier_artur_w:Hit(enemy, position, ability)
    local parent = self:GetParent()
    local offset = enemy:GetAbsOrigin() - position
    local side = self.direction.x * offset.y - self.direction.y * offset.x
    local normal = Vector(-self.direction.y, self.direction.x, 0) * (side >= 0 and 1 or -1)
    local center = enemy:GetAbsOrigin() - normal * 100
    local duration = self.stun * (1 - enemy:GetStatusResistance())
    enemy:EmitSound("artur_taxi_hit")
    enemy:RemoveModifierByName("modifier_knockback")
    enemy:AddNewModifier(parent, ability, "modifier_knockback", {
        should_stun = 1,
        duration = duration,
        knockback_duration = math.min(duration, 0.4),
        knockback_distance = self.push,
        knockback_height = 120,
        center_x = center.x,
        center_y = center.y,
        center_z = center.z,
    })
    ApplyDamage({
        victim = enemy,
        attacker = parent,
        damage = self.damage,
        damage_type = ability:GetAbilityDamageType(),
        ability = ability,
    })
end

function modifier_artur_w:OnHorizontalMotionInterrupted()
    self:Destroy()
end

function modifier_artur_w:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    parent:RemoveHorizontalMotionController(self)
    FindClearSpaceForUnit(parent, parent:GetAbsOrigin(), true)
end

function modifier_artur_w:CheckState()
    return {
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
    }
end

function modifier_artur_w:DeclareFunctions()
    return { MODIFIER_PROPERTY_MODEL_CHANGE }
end

function modifier_artur_w:GetModifierModelChange()
    return "models/artur/taxi.vmdl"
end
