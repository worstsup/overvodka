LinkLuaModifier("modifier_royale_megaknight", "heroes/royale/royale_r", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_royale_megaknight_jump", "heroes/royale/royale_r", LUA_MODIFIER_MOTION_BOTH)
LinkLuaModifier("modifier_overvodka_creep", "modifiers/modifier_overvodka_creep", LUA_MODIFIER_MOTION_NONE)

royale_r = class({})

function royale_r:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/royale_sounds.vsndevts", context)
    PrecacheResource("particle", "particles/megaknight_attack.vpcf", context)
    PrecacheResource("particle", "particles/royale_die.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_sandking/sandking_epicenter.vpcf", context)
    PrecacheUnitByNameSync("npc_megaknight", context)
end

function royale_r:GetAOERadius()
	return self:GetSpecialValueFor( "spawn_radius" )
end

function royale_r:OnAbilityPhaseStart()
    self:GetCaster():EmitSound("Royale.Cast")
    return true
end

function royale_r:OnAbilityPhaseInterrupted()
    self:GetCaster():StopSound("Royale.Cast")
end

function royale_r:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    local duration = self:GetSpecialValueFor("duration")
    local base_damage = self:GetSpecialValueFor("base_dmg")
    local base_hp = self:GetSpecialValueFor("base_hp")
    local gold = self:GetSpecialValueFor("gold")
    local xp = self:GetSpecialValueFor("xp")
    local sound = "MegaKnight.Deploy"
    if caster:HasTalent("special_bonus_unique_royale_7") then
        sound = "MegaKnight.Deploy.Evo"
    end
    local mega = CreateUnitByName("npc_megaknight", point, true, caster, nil, caster:GetTeamNumber())
    if not mega or mega:IsNull() then return end
    mega:SetOwner(caster)
    mega:AddNewModifier(caster, self, "modifier_kill", {duration = duration})
    mega:SetBaseMaxHealth(base_hp)
    mega:SetMaxHealth(base_hp)
    mega:SetHealth(base_hp)
    mega:SetBaseDamageMin(base_damage)
    mega:SetBaseDamageMax(base_damage)
    mega:SetMinimumGoldBounty(gold)
    mega:SetMaximumGoldBounty(gold)
    mega:SetDeathXP(xp)
    mega:AddNewModifier(caster, self, "modifier_royale_megaknight", {})
    mega:AddNewModifier(caster, self, "modifier_overvodka_creep", {})
    EmitSoundOnLocationWithCaster(point, sound, caster)
end


modifier_royale_megaknight = class({})

function modifier_royale_megaknight:IsHidden() return true end
function modifier_royale_megaknight:IsPurgable() return false end

function modifier_royale_megaknight:OnCreated(kv)
    if not IsServer() then return end
    local parent  = self:GetParent()
    local caster  = self:GetCaster()
    local ability = self:GetAbility()
    if not IsValid(parent, caster, ability) then
        self:Destroy()
        return
    end
    self.preparing = false
    self._timers = {}
    local spawnRadius = ability:GetSpecialValueFor("spawn_radius")
    local spawnDamage = ability:GetSpecialValueFor("spawn_dmg")
    local parent_origin = parent:GetAbsOrigin()
    local units = FindUnitsInRadius(parent:GetTeamNumber(), parent_origin, nil, spawnRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, 0, 0, false)
    local damage_table = {
        attacker = caster,
        damage = spawnDamage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = ability,
    }
    local knockback_kv = {
        center_x = parent_origin.x,
        center_y = parent_origin.y,
        center_z = parent_origin.z,
        duration = 0.4,
        knockback_duration = 0.4,
        knockback_distance = spawnRadius,
        knockback_height = 200,
    }
    for _,unit in pairs(units) do
        if IsValid(unit) and unit:IsAlive() then
            damage_table.victim = unit
            ApplyDamage(damage_table)
            if IsValid(unit) and unit:IsAlive() then
                unit:AddNewModifier(caster, ability, "modifier_knockback", knockback_kv)
            end
        end
    end
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_sandking/sandking_epicenter.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:SetParticleControl(particle, 0, parent_origin)
    ParticleManager:SetParticleControl(particle, 1, Vector(spawnRadius, spawnRadius, 1))
    ParticleManager:ReleaseParticleIndex(particle)
    self._timers.start = Timers:CreateTimer(0.5, function()
        if self and not self:IsNull() then
            self:StartIntervalThink(0.25)
        end
    end)
end

function modifier_royale_megaknight:OnIntervalThink()
    if not IsServer() then return end
    if self.preparing then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    local caster = self:GetCaster()
    if not IsValid(parent, ability) then
        self:Destroy()
        return
    end
    if not parent:IsAlive() or parent:IsStunned() or parent:IsHexed() or parent:IsSilenced() or parent:HasModifier("modifier_royale_megaknight_jump") then return end
    local jumpMin = ability:GetSpecialValueFor("jump_min_range")
    local jumpMax = ability:GetSpecialValueFor("jump_max_range")
    local prepareTime = math.max(ability:GetSpecialValueFor("jump_prepare_time"), 0.05)
    local enemies = FindUnitsInRadius(parent:GetTeamNumber(), parent:GetAbsOrigin(), nil,
                       jumpMax, DOTA_UNIT_TARGET_TEAM_ENEMY,
                       DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO,
                       DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, FIND_CLOSEST, false)
    if #enemies > 0 then
        local sortedEnemies = SortUnits_HeroesFirst(enemies)
        for _,unit in pairs(sortedEnemies) do
            if IsValid(unit) and unit:IsAlive() and not unit:IsInvulnerable() then
                local dist = (unit:GetAbsOrigin() - parent:GetAbsOrigin()):Length2D()
                if dist >= jumpMin then
                    local hasEvo = IsValid(caster) and caster:HasTalent("special_bonus_unique_royale_7")
                    if not hasEvo then
                        EmitSoundOn("MegaKnight.Jump.Prepare", parent)
                    end
                    self.preparing = true
                    local snapshotPos = unit:GetAbsOrigin()
                    parent:Stop()
                    parent:FaceTowards(snapshotPos)
                    self._timers.anim = Timers:CreateTimer(0.25, function()
                        if not self or self:IsNull() or not IsValid(parent) or not parent:IsAlive() then return end
                        parent:StartGesture(ACT_DOTA_CAST_ABILITY_1)
                        local c = self:GetCaster()
                        if IsValid(c) and c:HasTalent("special_bonus_unique_royale_7") then
                            EmitSoundOn("MegaKnight.Jump.Evo", parent)
                        end
                    end)
                    self._timers.jump = Timers:CreateTimer(prepareTime, function()
                        if not self or self:IsNull() then return end
                        self.preparing = false
                        local ab = self:GetAbility()
                        if not IsValid(parent, ab) or not parent:IsAlive() then return end
                        if parent:IsStunned() or parent:IsHexed() or parent:IsSilenced() then return end
                        local targetPos = snapshotPos
                        if IsValid(unit) and unit:IsAlive() and not unit:IsInvulnerable() then
                            local livePos = unit:GetAbsOrigin()
                            if (livePos - parent:GetAbsOrigin()):Length2D() <= jumpMax + 400 then
                                targetPos = livePos
                            end
                        end
                        local kv = {
                            target_x = targetPos.x,
                            target_y = targetPos.y,
                            target_z = targetPos.z,
                        }
                        parent:AddNewModifier(parent, ab, "modifier_royale_megaknight_jump", kv)
                    end)
                    return
                else
                    if not unit:IsAttackImmune() then
                        parent:MoveToTargetToAttack(unit)
                        return
                    end
                end
            end
        end
    elseif IsValid(caster) and caster:IsAlive() then
        local owner_pos = caster:GetAbsOrigin()
        local mega_pos = parent:GetAbsOrigin()
        local distance = ( owner_pos - mega_pos ):Length2D()
        local owner_dir = caster:GetForwardVector()
        local dir = owner_dir * RandomInt( 110, 140 )
        if distance > 350 then
            local right = RotatePosition( Vector( 0, 0, 0 ), QAngle( 0, RandomInt( 150, 300 ) * -1, 0 ), dir ) + owner_pos
            local left = RotatePosition( Vector( 0, 0, 0 ), QAngle( 0, RandomInt( 150, 300 ), 0 ), dir ) + owner_pos
            if ( mega_pos - right ):Length2D() > ( mega_pos - left ):Length2D() then
                parent:MoveToPosition( left )
            else
                parent:MoveToPosition( right )
            end
        elseif distance < 100 then
            local away = mega_pos - owner_pos
            away.z = 0
            local away_dir = away:Length2D() > 1 and away:Normalized() or owner_dir
            parent:MoveToPosition( owner_pos + away_dir * RandomInt( 110, 230 ) )
        end
    end
end

function modifier_royale_megaknight:OnDestroy()
    if not IsServer() then return end
    if self._timers then
        for _, t in pairs(self._timers) do
            Timers:RemoveTimer(t)
        end
        self._timers = nil
    end
    local parent = self:GetParent()
    if not IsValid(parent) then return end
    parent:EmitSound("Royale.Death")
    local p = ParticleManager:CreateParticle("particles/royale_die.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(p, 1, parent:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(p)
    parent:AddNoDraw()
end

function modifier_royale_megaknight:DeclareFunctions()
    return { MODIFIER_EVENT_ON_ATTACK_LANDED, MODIFIER_EVENT_ON_DEATH, MODIFIER_PROPERTY_TRANSLATE_ATTACK_SOUND }
end

function modifier_royale_megaknight:OnAttackLanded(params)
    if not IsServer() then return end
    if params.target and not params.target.IsBuilding then return end -- an item on the ground
    local parent = self:GetParent()
    local target = params.target
    local ability = self:GetAbility()
    local caster = self:GetCaster()
    if params.attacker ~= parent or not IsValid(parent, target, ability) then return end
    local splashRadius = ability:GetSpecialValueFor("attack_splash_radius")
    local splashDmg = parent:GetAverageTrueAttackDamage(nil)
    local evoKnockDist = ability:GetSpecialValueFor("evo_knockback_distance")
    if evoKnockDist > 0 and target:IsAlive() and not target:IsBuilding() and not target:IsOther() and target:GetTeamNumber() ~= parent:GetTeamNumber() then
        local delta = target:GetAbsOrigin() - parent:GetAbsOrigin()
        delta.z = 0
        local dir = delta:Length2D() > 1 and delta:Normalized() or parent:GetForwardVector()
        target:AddNewModifier(IsValid(caster) and caster or parent, ability, "modifier_generic_knockback_lua", {
            duration = 0.4,
            distance = evoKnockDist,
            height = 250,
            direction_x = dir.x, direction_y = dir.y,
        })
    end
    local targetPos = target:GetAbsOrigin()
    local p = ParticleManager:CreateParticle( "particles/megaknight_attack.vpcf", PATTACH_WORLDORIGIN, nil )
    ParticleManager:SetParticleControl(p, 0, targetPos)
    ParticleManager:SetParticleControl(p, 1, targetPos)
    ParticleManager:ReleaseParticleIndex(p)
    for _,unit in pairs(FindUnitsInRadius(parent:GetTeamNumber(), targetPos, nil,
                       splashRadius, DOTA_UNIT_TARGET_TEAM_ENEMY,
                       DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO,
                       DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)) do
        if unit ~= target and IsValid(unit) and unit:IsAlive() then
            ApplyDamage({victim=unit, attacker=parent, damage=splashDmg, damage_type=DAMAGE_TYPE_PHYSICAL, ability=ability})
        end
    end
end

function modifier_royale_megaknight:OnDeath(params)
    if not IsServer() then return end
    local parent = self:GetParent()
    if params.attacker ~= parent then return end
    local victim = params.unit
    local ability = self:GetAbility()
    local caster = self:GetCaster()
    if not IsValid(parent, victim, ability, caster) then return end
    local cdr = ability:GetSpecialValueFor("facet_cd_reduction")
    if cdr <= 0 then return end
    if victim:IsRealHero() and parent:GetTeamNumber() ~= victim:GetTeamNumber() then
        local r_ability = caster:FindAbilityByName("royale_r")
        if IsValid(r_ability) then
            Cooldowns:ReduceRemaining(r_ability, cdr)
        end
    end
end

function modifier_royale_megaknight:GetAttackSound()
	return "MegaKnight.Attack"
end

modifier_royale_megaknight_jump = class({})
function modifier_royale_megaknight_jump:IsHidden() return true end
function modifier_royale_megaknight_jump:IsPurgable() return false end

function modifier_royale_megaknight_jump:OnCreated(kv)
    if not IsServer() then return end
    local parent = self:GetParent()
    self.ability = self:GetAbility()
    self.caster = self:GetCaster()
    if not IsValid(parent, self.ability, self.caster) then
        self:Destroy()
        return
    end

    self.startPos = parent:GetAbsOrigin()
    self.endPos = Vector(kv.target_x or self.startPos.x, kv.target_y or self.startPos.y, kv.target_z or self.startPos.z)
    self.duration = math.max(self.ability:GetSpecialValueFor("jump_duration"), 0.05)
    self.height = self.ability:GetSpecialValueFor("jump_height")

    local delta = self.endPos - self.startPos
    delta.z = 0
    self.distance = delta:Length2D()
    if self.distance > 1 then
        self.direction = delta:Normalized()
    else
        self.direction = parent:GetForwardVector()
        self.direction.z = 0
        self.direction = self.direction:Length2D() > 0.01 and self.direction:Normalized() or Vector(1, 0, 0)
    end
    self.speedH = self.distance / self.duration
    self.elapsed = 0
    self.landed = false
    self.motion_h = false
    self.motion_v = false

    local owner = self.caster:GetOwner()
    if not IsValid(owner) or not owner:HasTalent("special_bonus_unique_royale_7") then
        EmitSoundOn("MegaKnight.Jump.Cast", parent)
    end

    if not self:ApplyHorizontalMotionController() then
        self:Destroy()
        return
    end
    self.motion_h = true
    if not self:ApplyVerticalMotionController() then
        self:Destroy()
        return
    end
    self.motion_v = true
end

function modifier_royale_megaknight_jump:UpdateHorizontalMotion(parent, dt)
    if not IsServer() then return end
    if not IsValid(parent) or not parent:IsAlive() then
        self:Destroy()
        return
    end
    self.elapsed = self.elapsed + dt
    local progress = math.min(self.elapsed / self.duration, 1)
    local newXY = self.startPos + self.direction * (self.distance * progress)
    local currentZ = parent:GetAbsOrigin().z
    parent:SetAbsOrigin(Vector(newXY.x, newXY.y, currentZ))

    if progress >= 1 then
        self.landed = true
        self:Destroy()
    end
end

function modifier_royale_megaknight_jump:UpdateVerticalMotion(parent, dt)
    if not IsServer() then return end
    if not IsValid(parent) or not parent:IsAlive() then
        self:Destroy()
        return
    end
    local progress = math.min(self.elapsed / self.duration, 1)
    local baseZ = self.startPos.z + (self.endPos.z - self.startPos.z) * progress
    local arc = 4 * self.height * progress * (1 - progress)
    local pos = parent:GetAbsOrigin()
    parent:SetAbsOrigin(Vector(pos.x, pos.y, baseZ + arc))
end

function modifier_royale_megaknight_jump:OnHorizontalMotionInterrupted()
    if IsServer() then
        self:Destroy()
    end
end

function modifier_royale_megaknight_jump:OnVerticalMotionInterrupted()
    if IsServer() then
        self:Destroy()
    end
end

function modifier_royale_megaknight_jump:OnDestroy()
    if not IsServer() then return end
    if self._destroyed then return end
    self._destroyed = true
    local parent = self:GetParent()
    if IsValid(parent) then
        if self.motion_h then
            parent:RemoveHorizontalMotionController(self)
        end
        if self.motion_v then
            parent:RemoveVerticalMotionController(self)
        end
        if parent:IsAlive() then
            FindClearSpaceForUnit(parent, parent:GetAbsOrigin(), true)
            if self.landed then
                self:FinishJump(parent)
            end
        end
    end
end

function modifier_royale_megaknight_jump:FinishJump(parent)
    if not IsValid(parent, self.ability, self.caster) then return end
    parent:RemoveGesture(ACT_DOTA_CAST_ABILITY_1)
    EmitSoundOn("MegaKnight.Jump.Land", parent)
    local jumpRadius = self.ability:GetSpecialValueFor("spawn_radius")
    local jumpDmg = self.ability:GetSpecialValueFor("spawn_dmg")
    local parent_origin = parent:GetAbsOrigin()
    local enemies = FindUnitsInRadius(parent:GetTeamNumber(), parent_origin, nil,
                       jumpRadius, DOTA_UNIT_TARGET_TEAM_ENEMY,
                       DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO,
                       DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    local damage_table = {
        attacker = self.caster,
        damage = jumpDmg,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self.ability,
    }
    local knockback_kv = {
        center_x = parent_origin.x,
        center_y = parent_origin.y,
        center_z = parent_origin.z,
        duration = 0.4,
        knockback_duration = 0.4,
        knockback_distance = jumpRadius,
        knockback_height = 200,
    }
    for _,unit in pairs(enemies) do
        if IsValid(unit) and unit:IsAlive() then
            damage_table.victim = unit
            ApplyDamage(damage_table)
            if IsValid(unit) and unit:IsAlive() then
                unit:AddNewModifier(self.caster, self.ability, "modifier_knockback", knockback_kv)
            end
        end
    end
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_sandking/sandking_epicenter.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:SetParticleControl(particle, 0, parent_origin)
    ParticleManager:SetParticleControl(particle, 1, Vector(jumpRadius, jumpRadius, 1))
    ParticleManager:ReleaseParticleIndex(particle)
end
