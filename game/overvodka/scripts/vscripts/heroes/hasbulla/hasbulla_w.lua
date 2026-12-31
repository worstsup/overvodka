LinkLuaModifier("modifier_hasbulla_w_dash", "heroes/hasbulla/hasbulla_w", LUA_MODIFIER_MOTION_HORIZONTAL)
LinkLuaModifier("modifier_hasbulla_w_pound", "heroes/hasbulla/hasbulla_w", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_hasbulla_w_down", "heroes/hasbulla/hasbulla_w", LUA_MODIFIER_MOTION_NONE)

local TRAIL = "particles/units/heroes/hero_marci/marci_rebound_bounce_impact.vpcf"
local HIT = "particles/units/heroes/hero_marci/marci_unleash_attack.vpcf"

hasbulla_w = class({})

function hasbulla_w:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/hasbulla_sounds.vsndevts", context)
    PrecacheResource("particle", TRAIL, context)
    PrecacheResource("particle", HIT, context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_marci.vsndevts", context)
end

function hasbulla_w:GetCastRange()
    -- the server lets him dash at any point, he just stops at the end of the way
    if IsClient() then return self:GetSpecialValueFor("distance") end
    return 0
end

function hasbulla_w:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    caster:EmitSound("hasbulla_w")
    local direction = self:GetCursorPosition() - caster:GetAbsOrigin()
    direction.z = 0
    local distance = math.min(direction:Length2D(), self:GetSpecialValueFor("distance"))
    if distance < 1 then direction = caster:GetForwardVector() end
    direction = direction:Normalized()
    caster:SetForwardVector(direction)
    caster:EmitSound("Hero_Marci.Grapple.Cast")
    caster:AddNewModifier(caster, self, "modifier_hasbulla_w_dash", {
        duration = math.max(distance, 150) / self:GetSpecialValueFor("speed"),
        x = direction.x,
        y = direction.y,
    })
end

function hasbulla_w:Takedown(target)
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("down_duration") * (1 - target:GetStatusResistance())
    caster:EmitSound("Hero_Marci.Grapple.Impact")
    -- the chest will lie as far from the feet as it is high now, and Hasbulla sits just before it
    local chest = target:GetAttachmentOrigin(target:ScriptLookupAttachment("attach_hitloc")).z - target:GetAbsOrigin().z
    local seat = math.max(40, math.min(chest - 35, 110))
    -- he falls on his back the way Hasbulla was running, so turn him to face Hasbulla first
    local fall = caster:GetForwardVector()
    fall.z = 0
    fall = fall:Normalized()
    target:AddNewModifier(caster, self, "modifier_hasbulla_w_down", { duration = duration, yaw = VectorToAngles(-fall).y })
    caster:AddNewModifier(caster, self, "modifier_hasbulla_w_pound", { duration = duration, target = target:entindex(), x = fall.x, y = fall.y, seat = seat })
    ApplyDamage({
        victim = target,
        attacker = caster,
        damage = self:GetSpecialValueFor("damage"),
        damage_type = self:GetAbilityDamageType(),
        ability = self,
    })
end

modifier_hasbulla_w_dash = class({})

function modifier_hasbulla_w_dash:IsHidden() return true end
function modifier_hasbulla_w_dash:IsPurgable() return false end

function modifier_hasbulla_w_dash:OnCreated(kv)
    if not IsServer() then return end
    local ability = self:GetAbility()
    self.direction = Vector(kv.x, kv.y, 0)
    self.speed = ability:GetSpecialValueFor("speed")
    self.radius = ability:GetSpecialValueFor("radius")
    if not self:ApplyHorizontalMotionController() then self:Destroy() end
end

function modifier_hasbulla_w_dash:UpdateHorizontalMotion(parent, dt)
    if parent:IsRooted() or parent:IsStunned() then
        self:Destroy()
        return
    end
    local point = parent:GetAbsOrigin() + self.direction * self.speed * dt
    if not GridNav:IsTraversable(point) and not GridNav:IsNearbyTree(point, 60, true) then
        self:Destroy()
        return
    end
    GridNav:DestroyTreesAroundPoint(point, 100, false)
    parent:SetAbsOrigin(GetGroundPosition(point, parent))

    -- a hero in reach goes down first, a creep only when there is no hero
    local enemies = FindUnitsInRadius(parent:GetTeamNumber(), point, nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_CLOSEST, false)
    local target = nil
    for _, enemy in pairs(enemies) do
        if enemy:IsHero() then
            target = enemy
            break
        end
    end
    if target then
        self.target = target
        self:Destroy()
    else
        self.creep = enemies[1] or self.creep
    end
end

function modifier_hasbulla_w_dash:OnHorizontalMotionInterrupted()
    self:Destroy()
end

function modifier_hasbulla_w_dash:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    parent:RemoveHorizontalMotionController(self)
    FindClearSpaceForUnit(parent, parent:GetAbsOrigin(), true)
    local dust = ParticleManager:CreateParticle(TRAIL, PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(dust, 0, parent:GetAbsOrigin())
    ParticleManager:SetParticleControl(dust, 1, parent:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(dust)
    if not ability or ability:IsNull() or not parent:IsAlive() or parent:IsStunned() then return end
    local target = self.target
    -- he ran past a creep: it only counts if it is still within reach at the end
    if not target and self.creep and not self.creep:IsNull() and self.creep:IsAlive() and (self.creep:GetAbsOrigin() - parent:GetAbsOrigin()):Length2D() <= self.radius + 100 then
        target = self.creep
    end
    if target and not target:IsNull() and target:IsAlive() then ability:Takedown(target) end
end

function modifier_hasbulla_w_dash:DeclareFunctions()
    return { MODIFIER_PROPERTY_OVERRIDE_ANIMATION }
end

function modifier_hasbulla_w_dash:GetOverrideAnimation()
    return ACT_DOTA_CAST_ABILITY_2
end

function modifier_hasbulla_w_dash:CheckState()
    return {
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

-- he sits on the enemy and punches
modifier_hasbulla_w_pound = class({})

function modifier_hasbulla_w_pound:IsHidden() return true end
function modifier_hasbulla_w_pound:IsPurgable() return false end

function modifier_hasbulla_w_pound:OnCreated(kv)
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    self.target = EntIndexToHScript(kv.target)
    self.hits = ability:GetSpecialValueFor("hits")
    -- the feet of the enemy stay in place and his head is further along the fall, so Hasbulla sits over the belly
    local fall = Vector(kv.x, kv.y, 0)
    self.feet = self.target:GetAbsOrigin()
    parent:SetAbsOrigin(GetGroundPosition(self.feet + fall * kv.seat, parent))
    parent:SetForwardVector(fall)
    parent:FaceTowards(parent:GetAbsOrigin() + fall * 100)
    self:StartIntervalThink(math.max(self:GetDuration() / (self.hits + 0.5), 0.1))
end

function modifier_hasbulla_w_pound:OnIntervalThink()
    local parent = self:GetParent()
    local ability = self:GetAbility()
    local target = self.target
    if not ability or not target or target:IsNull() or not target:IsAlive() or parent:IsStunned() or parent:IsHexed() or not target:HasModifier("modifier_hasbulla_w_down") then
        self:Destroy()
        return
    end
    self.hits = self.hits - 1
    local particle = ParticleManager:CreateParticle(HIT, PATTACH_ABSORIGIN_FOLLOW, target)
    ParticleManager:SetParticleControlEnt(particle, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(particle, 1, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetAbsOrigin(), true)
    ParticleManager:ReleaseParticleIndex(particle)
    parent:EmitSound("Hero_Marci.Flurry.Attack")
    ApplyDamage({
        victim = target,
        attacker = parent,
        damage = ability:GetSpecialValueFor("hit_damage") + parent:GetAverageTrueAttackDamage(nil) * ability:GetSpecialValueFor("attack_damage") / 100,
        damage_type = DAMAGE_TYPE_PHYSICAL,
        ability = ability,
    })
    if self.hits <= 0 then self:Destroy() end
end

function modifier_hasbulla_w_pound:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent:IsAlive() then return end
    -- the enemy may lie against a wall, so do not let Hasbulla get up behind it
    local point = parent:GetAbsOrigin()
    if self.feet and not GridNav:CanFindPath(self.feet, point) then point = self.feet end
    FindClearSpaceForUnit(parent, point, true)
end

function modifier_hasbulla_w_pound:DeclareFunctions()
    return { MODIFIER_PROPERTY_OVERRIDE_ANIMATION }
end

function modifier_hasbulla_w_pound:GetOverrideAnimation()
    return ACT_DOTA_CAST_ABILITY_2_END
end

function modifier_hasbulla_w_pound:CheckState()
    return {
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

-- the enemy lies on the ground
modifier_hasbulla_w_down = class({})

function modifier_hasbulla_w_down:IsHidden() return false end
function modifier_hasbulla_w_down:IsDebuff() return true end
function modifier_hasbulla_w_down:IsStunDebuff() return true end
function modifier_hasbulla_w_down:IsPurgable() return false end
function modifier_hasbulla_w_down:IsPurgeException() return true end
function modifier_hasbulla_w_down:GetEffectName() return "particles/generic_gameplay/generic_stunned.vpcf" end
function modifier_hasbulla_w_down:GetEffectAttachType() return PATTACH_OVERHEAD_FOLLOW end

-- not every hero model has a falling animation, so the model itself is put on its back
function modifier_hasbulla_w_down:OnCreated(kv)
    if not IsServer() then return end
    self.yaw = kv.yaw or self:GetParent():GetAnglesAsVector().y
    self:OnIntervalThink()
    self:StartIntervalThink(FrameTime())
end

function modifier_hasbulla_w_down:OnIntervalThink()
    self:GetParent():SetAngles(-90, self.yaw, 0)
end

function modifier_hasbulla_w_down:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    if parent and not parent:IsNull() then parent:SetAngles(0, self.yaw, 0) end
end

function modifier_hasbulla_w_down:DeclareFunctions()
    return { MODIFIER_PROPERTY_OVERRIDE_ANIMATION }
end

function modifier_hasbulla_w_down:GetOverrideAnimation()
    return ACT_DOTA_FLAIL
end

function modifier_hasbulla_w_down:CheckState()
    return { [MODIFIER_STATE_STUNNED] = true }
end
