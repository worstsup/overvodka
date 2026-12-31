LinkLuaModifier("modifier_hasbulla_q", "heroes/hasbulla/hasbulla_q", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_hasbulla_q_combo", "heroes/hasbulla/hasbulla_q", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_hasbulla_q_slow", "heroes/hasbulla/hasbulla_q", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_stunned_lua", "modifiers/generic/modifier_generic_stunned_lua", LUA_MODIFIER_MOTION_NONE)

local HANDS = "particles/units/heroes/hero_marci/marci_unleash_buff.vpcf"
local HIT = "particles/units/heroes/hero_marci/marci_unleash_attack.vpcf"
local PULSE = "particles/units/heroes/hero_marci/marci_unleash_pulse.vpcf"
local WINDUP = 0.1 -- the arm needs this long to reach the enemy

hasbulla_q = class({})

function hasbulla_q:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/hasbulla_sounds.vsndevts", context)
    PrecacheResource("particle", HANDS, context)
    PrecacheResource("particle", HIT, context)
    PrecacheResource("particle", PULSE, context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_marci.vsndevts", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_tusk.vsndevts", context)
end

function hasbulla_q:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    caster:EmitSound("hasbulla_q")
    caster:RemoveModifierByName("modifier_hasbulla_q")
    caster:AddNewModifier(caster, self, "modifier_hasbulla_q", { duration = self:GetSpecialValueFor("duration") })
end

-- one punch of the combo: a real attack with some damage on top
function hasbulla_q:Punch(target)
    local caster = self:GetCaster()
    local particle = ParticleManager:CreateParticle(HIT, PATTACH_ABSORIGIN_FOLLOW, target)
    ParticleManager:SetParticleControlEnt(particle, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(particle, 1, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetAbsOrigin(), true)
    ParticleManager:ReleaseParticleIndex(particle)
    caster:PerformAttack(target, true, true, true, false, false, false, true)
    if target:IsNull() or not target:IsAlive() or target:IsMagicImmune() then return end
    ApplyDamage({
        victim = target,
        attacker = caster,
        damage = self:GetSpecialValueFor("damage"),
        damage_type = self:GetAbilityDamageType(),
        ability = self,
    })
end

-- the second punch sends a wave out from the enemy
function hasbulla_q:Pulse(target, origin)
    local caster = self:GetCaster()
    local radius = self:GetSpecialValueFor("radius")
    local particle = ParticleManager:CreateParticle(PULSE, PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, origin)
    ParticleManager:SetParticleControl(particle, 1, Vector(radius, radius, radius))
    ParticleManager:ReleaseParticleIndex(particle)
    EmitSoundOnLocationWithCaster(origin, "Hero_Marci.Unleash.Pulse", caster)
    local enemies = FindUnitsInRadius(caster:GetTeamNumber(), origin, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, enemy in pairs(enemies) do
        if enemy == target then
            enemy:AddNewModifier(caster, self, "modifier_generic_stunned_lua", { duration = self:GetSpecialValueFor("stun_duration") * (1 - enemy:GetStatusResistance()) })
        else
            enemy:AddNewModifier(caster, self, "modifier_hasbulla_q_slow", { duration = self:GetSpecialValueFor("slow_duration") * (1 - enemy:GetStatusResistance()) })
        end
        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage = self:GetSpecialValueFor("pulse_damage"),
            damage_type = self:GetAbilityDamageType(),
            ability = self,
        })
    end
end

-- his fists burn until he reaches somebody; the stack count is the number of combos left
modifier_hasbulla_q = class({})

function modifier_hasbulla_q:IsHidden() return false end
function modifier_hasbulla_q:IsDebuff() return false end
function modifier_hasbulla_q:IsPurgable() return false end

function modifier_hasbulla_q:OnCreated()
    if not IsServer() then return end
    local parent = self:GetParent()
    self:SetStackCount(self:GetAbility():GetSpecialValueFor("combos"))
    local particle = ParticleManager:CreateParticle(HANDS, PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:SetParticleControlEnt(particle, 1, parent, PATTACH_POINT_FOLLOW, "attach_attack1", parent:GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(particle, 2, parent, PATTACH_POINT_FOLLOW, "attach_attack2", parent:GetAbsOrigin(), true)
    self:AddParticle(particle, false, false, -1, false, false)
    self.next_combo = 0
    self:StartIntervalThink(FrameTime())
end

-- the combo does not wait for the attack cooldown: it starts as soon as the enemy he attacks is in reach
function modifier_hasbulla_q:OnIntervalThink()
    local parent = self:GetParent()
    local ability = self:GetAbility()
    if not ability then
        self:Destroy()
        return
    end
    if GameRules:GetGameTime() < self.next_combo or not parent:IsAlive() then return end
    if parent:IsStunned() or parent:IsHexed() or parent:IsDisarmed() or parent:IsCommandRestricted() then return end
    local target = parent:GetAttackTarget() or parent:GetAggroTarget()
    if not target or target:IsNull() or not target:IsAlive() or not target.IsHero or not (target:IsHero() or target:IsCreep()) then return end
    if target:GetTeamNumber() == parent:GetTeamNumber() or target:IsInvulnerable() or target:IsAttackImmune() or not parent:CanEntityBeSeenByMyTeam(target) then return end
    local reach = parent:Script_GetAttackRange() + parent:GetHullRadius() + target:GetHullRadius()
    if (target:GetAbsOrigin() - parent:GetAbsOrigin()):Length2D() > reach then return end

    parent:AddNewModifier(parent, ability, "modifier_hasbulla_q_combo", { target = target:entindex() })
    self:DecrementStackCount()
    if self:GetStackCount() <= 0 then
        self:Destroy()
    else
        self.next_combo = GameRules:GetGameTime() + 0.8
        self:SetDuration(ability:GetSpecialValueFor("duration"), true)
    end
end

-- left, right
modifier_hasbulla_q_combo = class({})

function modifier_hasbulla_q_combo:IsHidden() return true end
function modifier_hasbulla_q_combo:IsPurgable() return false end

function modifier_hasbulla_q_combo:OnCreated(kv)
    if not IsServer() then return end
    self.target = EntIndexToHScript(kv.target)
    self.count = 0
    self:Face()
    self:GetParent():StartGesture(ACT_DOTA_OVERRIDE_ABILITY_1)
    self:StartIntervalThink(WINDUP)
end

function modifier_hasbulla_q_combo:Face()
    local parent = self:GetParent()
    local direction = self.target:GetAbsOrigin() - parent:GetAbsOrigin()
    direction.z = 0
    if direction:Length2D() < 1 then return end
    parent:SetForwardVector(direction:Normalized())
    parent:FaceTowards(self.target:GetAbsOrigin())
end

function modifier_hasbulla_q_combo:OnIntervalThink()
    local parent = self:GetParent()
    local ability = self:GetAbility()
    local target = self.target
    if not ability or not parent:IsAlive() or parent:IsStunned() or parent:IsHexed() or not target or target:IsNull() then
        self:Destroy()
        return
    end
    -- the first punch may already have killed him, the second one still sends the wave
    local origin = target:GetAbsOrigin()
    local alive = target:IsAlive() and not target:IsInvulnerable()
    self.count = self.count + 1
    if self.count == 1 then
        if alive then
            parent:EmitSound("Hero_Marci.Flurry.Attack")
            ability:Punch(target)
        end
        if target:IsNull() then
            self:Destroy()
            return
        end
        self:Face()
        parent:RemoveGesture(ACT_DOTA_OVERRIDE_ABILITY_1)
        parent:StartGesture(ACT_DOTA_OVERRIDE_ABILITY_2)
        self:StartIntervalThink(ability:GetSpecialValueFor("interval"))
        return
    end
    parent:EmitSound("Hero_Tusk.WalrusPunch.Target")
    if alive then ability:Punch(target) end
    ability:Pulse(target, origin)
    self:Destroy()
end

function modifier_hasbulla_q_combo:CheckState()
    return {
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
    }
end

modifier_hasbulla_q_slow = class({})

function modifier_hasbulla_q_slow:IsHidden() return false end
function modifier_hasbulla_q_slow:IsDebuff() return true end
function modifier_hasbulla_q_slow:IsPurgable() return true end

function modifier_hasbulla_q_slow:OnCreated()
    local ability = self:GetAbility()
    if ability then self.slow = ability:GetSpecialValueFor("slow") end
end

function modifier_hasbulla_q_slow:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end

function modifier_hasbulla_q_slow:GetModifierMoveSpeedBonus_Percentage()
    return -(self.slow or 0)
end
