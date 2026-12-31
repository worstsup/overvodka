LinkLuaModifier("modifier_ronaldo_w", "heroes/ronaldo/ronaldo_w", LUA_MODIFIER_MOTION_HORIZONTAL)
LinkLuaModifier("modifier_ronaldo_w_fooled", "heroes/ronaldo/ronaldo_w", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ronaldo_w_trail", "heroes/ronaldo/ronaldo_w", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ronaldo_w_slow", "heroes/ronaldo/ronaldo_w", LUA_MODIFIER_MOTION_NONE)

local DUST = "particles/units/heroes/hero_marci/marci_rebound_bounce_impact.vpcf"
local TRAIL = "particles/heroes/ronaldo/ronaldo_slide.vpcf"

ronaldo_w = class({})

function ronaldo_w:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/ronaldo_sounds.vsndevts", context)
    PrecacheResource("particle", DUST, context)
    PrecacheResource("particle", TRAIL, context)
    PrecacheResource("particle", "particles/generic_gameplay/generic_disarm.vpcf", context)
end

function ronaldo_w:GetCastRange()
    -- the server lets him slide to any point, he just stops at the end of the way
    if IsClient() then return self:GetSpecialValueFor("distance") end
    return 0
end

function ronaldo_w:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local direction = self:GetCursorPosition() - caster:GetAbsOrigin()
    direction.z = 0
    local distance = math.min(direction:Length2D(), self:GetSpecialValueFor("distance"))
    if distance < 1 then direction = caster:GetForwardVector() end
    direction.z = 0
    direction = direction:Normalized()
    caster:SetForwardVector(direction)
    caster:FaceTowards(caster:GetAbsOrigin() + direction * 100)
    caster:EmitSound("ronaldo_slide")
    ProjectileManager:ProjectileDodge(caster)
    distance = math.max(distance, 200)
    caster:AddNewModifier(caster, self, "modifier_ronaldo_w", {
        duration = distance / self:GetSpecialValueFor("speed") + 0.1,
        distance = distance,
        x = direction.x,
        y = direction.y,
    })
end

-- he slides on his knees through the enemies and nobody can hit him
modifier_ronaldo_w = class({})

function modifier_ronaldo_w:IsHidden() return true end
function modifier_ronaldo_w:IsPurgable() return false end

function modifier_ronaldo_w:OnCreated(kv)
    if not IsServer() then return end
    local ability = self:GetAbility()
    self.direction = Vector(kv.x, kv.y, 0)
    self.speed = ability:GetSpecialValueFor("speed")
    self.radius = ability:GetSpecialValueFor("radius")
    self.passed = {}
    self.distance = kv.distance
    self.moved = 0
    local parent = self:GetParent()
    local start = parent:GetAbsOrigin()
    self.trail = CreateModifierThinker(parent, ability, "modifier_ronaldo_w_trail", {
        duration = self.distance / self.speed + ability:GetSpecialValueFor("trail_duration"),
    }, start, parent:GetTeamNumber(), false)
    if not self:ApplyHorizontalMotionController() then self:Destroy() end
end

function modifier_ronaldo_w:UpdateHorizontalMotion(parent, dt)
    if parent:IsRooted() or parent:IsStunned() then
        self:Destroy()
        return
    end
    -- fast at first, then the ground slows him down
    local step = self.speed * (1.35 - 0.7 * self.moved / self.distance) * dt
    step = math.min(step, self.distance - self.moved)
    self.moved = self.moved + step
    local point = parent:GetAbsOrigin() + self.direction * step
    if not GridNav:IsTraversable(point) and not GridNav:IsNearbyTree(point, 60, true) then
        self:Destroy()
        return
    end
    GridNav:DestroyTreesAroundPoint(point, 100, false)
    parent:SetAbsOrigin(GetGroundPosition(point, parent))
    local trail = self.trail and not self.trail:IsNull() and self.trail:FindModifierByName("modifier_ronaldo_w_trail")
    if trail then trail:Reach(point) end
    local ability = self:GetAbility()
    if not ability then return end
    local enemies = FindUnitsInRadius(parent:GetTeamNumber(), point, nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, enemy in pairs(enemies) do
        local index = enemy:entindex()
        if not self.passed[index] then
            self.passed[index] = true
            enemy:EmitSound("ronaldo_fooled")
            enemy:AddNewModifier(parent, ability, "modifier_ronaldo_w_fooled", { duration = ability:GetSpecialValueFor("fooled_duration") * (1 - enemy:GetStatusResistance()) })
            ApplyDamage({
                victim = enemy,
                attacker = parent,
                damage = ability:GetSpecialValueFor("damage"),
                damage_type = ability:GetAbilityDamageType(),
                ability = ability,
            })
        end
    end
    if self.moved >= self.distance - 1 then self:Destroy() end
end

function modifier_ronaldo_w:OnHorizontalMotionInterrupted()
    self:Destroy()
end

function modifier_ronaldo_w:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    parent:RemoveHorizontalMotionController(self)
    parent:RemoveGesture(ACT_DOTA_CAST_ABILITY_2)
    if not parent:IsAlive() then return end
    FindClearSpaceForUnit(parent, parent:GetAbsOrigin(), true)
    local dust = ParticleManager:CreateParticle(DUST, PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(dust, 0, parent:GetAbsOrigin())
    ParticleManager:SetParticleControl(dust, 1, parent:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(dust)
end

function modifier_ronaldo_w:DeclareFunctions()
    return { MODIFIER_PROPERTY_OVERRIDE_ANIMATION }
end

function modifier_ronaldo_w:GetOverrideAnimation()
    return ACT_DOTA_CAST_ABILITY_2
end

function modifier_ronaldo_w:CheckState()
    return {
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_ATTACK_IMMUNE] = true,
    }
end

-- an enemy he slid through can not attack
modifier_ronaldo_w_fooled = class({})

function modifier_ronaldo_w_fooled:IsHidden() return false end
function modifier_ronaldo_w_fooled:IsDebuff() return true end
function modifier_ronaldo_w_fooled:IsPurgable() return true end
function modifier_ronaldo_w_fooled:GetEffectName() return "particles/generic_gameplay/generic_disarm.vpcf" end
function modifier_ronaldo_w_fooled:GetEffectAttachType() return PATTACH_OVERHEAD_FOLLOW end

function modifier_ronaldo_w_fooled:CheckState()
    return { [MODIFIER_STATE_DISARMED] = true }
end

-- the fire he leaves on the ground: it burns enemies and slows them
modifier_ronaldo_w_trail = class({})

function modifier_ronaldo_w_trail:IsHidden() return true end
function modifier_ronaldo_w_trail:IsPurgable() return false end

function modifier_ronaldo_w_trail:OnCreated()
    if not IsServer() then return end
    self.finish = self:GetParent():GetAbsOrigin()
    self.fire = ParticleManager:CreateParticle(TRAIL, PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(self.fire, 0, self.finish)
    ParticleManager:SetParticleControl(self.fire, 1, self.finish)
    self:AddParticle(self.fire, false, false, -1, false, false)
    self.burned = 0
    self:StartIntervalThink(0.1)
end

-- the fire grows behind him while he slides
function modifier_ronaldo_w_trail:Reach(point)
    self.finish = GetGroundPosition(point, nil)
    ParticleManager:SetParticleControl(self.fire, 1, self.finish)
end

function modifier_ronaldo_w_trail:OnIntervalThink()
    local parent = self:GetParent()
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() or not caster or caster:IsNull() then
        self:Destroy()
        return
    end
    local enemies = FindUnitsInLine(caster:GetTeamNumber(), parent:GetAbsOrigin(), self.finish, nil, ability:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE)
    -- damage comes twice a second, the slow is checked more often
    self.burned = self.burned + 1
    local burns = self.burned % 5 == 0
    for _, enemy in pairs(enemies) do
        enemy:AddNewModifier(caster, ability, "modifier_ronaldo_w_slow", { duration = 0.3 })
        if burns then
            ApplyDamage({
                victim = enemy,
                attacker = caster,
                damage = ability:GetSpecialValueFor("burn_damage") * 0.5,
                damage_type = ability:GetAbilityDamageType(),
                ability = ability,
            })
        end
    end
end

function modifier_ronaldo_w_trail:OnDestroy()
    if IsServer() then UTIL_Remove(self:GetParent()) end
end

modifier_ronaldo_w_slow = class({})

function modifier_ronaldo_w_slow:IsHidden() return false end
function modifier_ronaldo_w_slow:IsDebuff() return true end
function modifier_ronaldo_w_slow:IsPurgable() return true end

function modifier_ronaldo_w_slow:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end

function modifier_ronaldo_w_slow:GetModifierMoveSpeedBonus_Percentage()
    local ability = self:GetAbility()
    return ability and -ability:GetSpecialValueFor("slow") or 0
end
