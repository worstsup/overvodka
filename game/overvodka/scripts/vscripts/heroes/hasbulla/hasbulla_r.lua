LinkLuaModifier("modifier_hasbulla_r", "heroes/hasbulla/hasbulla_r", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_hasbulla_r_pushed", "heroes/hasbulla/hasbulla_r", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_arc_lua", "modifiers/generic/modifier_generic_arc_lua", LUA_MODIFIER_MOTION_BOTH)

local BELT_MODEL = "models/hasbulla/belt.vmdl"
local HERO_MODELS = { ["models/hasbulla/hasbulla.vmdl"] = true, ["models/hasbulla/hasbulla_game.vmdl"] = true }
local AURA = "particles/units/heroes/hero_marci/marci_unleash_buff.vpcf"
local PUSH = "particles/units/heroes/hero_marci/marci_bodyguard_attack_target_hit.vpcf"

hasbulla_r = class({})

function hasbulla_r:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/hasbulla_sounds.vsndevts", context)
    PrecacheResource("model", BELT_MODEL, context)
    PrecacheResource("particle", AURA, context)
    PrecacheResource("particle", PUSH, context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_marci.vsndevts", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_tusk.vsndevts", context)
end

-- the belt is made once and only shown while he is the champion
function hasbulla_r:OnUpgrade()
    if not IsServer() or self.belt then return end
    local caster = self:GetCaster()
    -- an illusion learns its spells before it is marked as one, so wait a moment and give it no belt
    Timers:CreateTimer(0.1, function()
        if self:IsNull() or caster:IsNull() or self.belt or caster:IsIllusion() then return end
        self.belt = SpawnEntityFromTableSynchronous("prop_dynamic", { model = BELT_MODEL, origin = caster:GetAbsOrigin() })
        self.belt:FollowEntity(caster, true)
        if not caster:HasModifier("modifier_hasbulla_r") then self.belt:AddEffects(EF_NODRAW) end
    end)
end

function hasbulla_r:ShowBelt(show)
    local belt = self.belt
    if not belt or belt:IsNull() then return end
    if show and HERO_MODELS[self:GetCaster():GetModelName()] then
        belt:RemoveEffects(EF_NODRAW)
    else
        belt:AddEffects(EF_NODRAW)
    end
end

function hasbulla_r:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    caster:EmitSound("hasbulla_r")
    caster:EmitSound("Hero_Marci.Unleash.Charged")
    caster:Purge(false, true, false, false, false)
    caster:AddNewModifier(caster, self, "modifier_hasbulla_r", { duration = self:GetSpecialValueFor("duration") })
end

modifier_hasbulla_r = class({})

function modifier_hasbulla_r:IsHidden() return false end
function modifier_hasbulla_r:IsDebuff() return false end
function modifier_hasbulla_r:IsPurgable() return false end

function modifier_hasbulla_r:OnCreated()
    self:OnRefresh()
    if not IsServer() then return end
    local parent = self:GetParent()
    local particle = ParticleManager:CreateParticle(AURA, PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:SetParticleControlEnt(particle, 1, parent, PATTACH_POINT_FOLLOW, "attach_attack1", parent:GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(particle, 2, parent, PATTACH_POINT_FOLLOW, "attach_attack2", parent:GetAbsOrigin(), true)
    self:AddParticle(particle, false, false, -1, false, false)
    self:OnIntervalThink()
    self:StartIntervalThink(0.1)
end

function modifier_hasbulla_r:OnRefresh()
    local ability = self:GetAbility()
    if not ability then return end
    self.damage = ability:GetSpecialValueFor("bonus_damage")
    self.move = ability:GetSpecialValueFor("move_speed")
    self.attack = ability:GetSpecialValueFor("attack_speed")
end

-- a hex or another model hides the belt
function modifier_hasbulla_r:OnIntervalThink()
    local ability = self:GetAbility()
    if ability and ability.ShowBelt then ability:ShowBelt(self:GetParent():IsAlive()) end
end

function modifier_hasbulla_r:OnDestroy()
    if not IsServer() then return end
    local ability = self:GetAbility()
    if ability and not ability:IsNull() and ability.ShowBelt then ability:ShowBelt(false) end
end

function modifier_hasbulla_r:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_hasbulla_r:GetModifierPreAttack_BonusDamage() return self.damage or 0 end
function modifier_hasbulla_r:GetModifierMoveSpeedBonus_Percentage() return self.move or 0 end
function modifier_hasbulla_r:GetModifierAttackSpeedBonus_Constant() return self.attack or 0 end

function modifier_hasbulla_r:OnAttackLanded(event)
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    local enemy = event.target
    if event.attacker ~= parent or not ability or not enemy or enemy:IsNull() or not enemy:IsAlive() then return end
    if not enemy.IsBuilding or enemy:IsBuilding() or enemy:IsOther() or enemy:IsMagicImmune() or enemy:GetTeamNumber() == parent:GetTeamNumber() then return end
    -- the same enemy is not pushed by every single punch
    if enemy:HasModifier("modifier_hasbulla_r_pushed") then return end
    enemy:AddNewModifier(parent, ability, "modifier_hasbulla_r_pushed", { duration = ability:GetSpecialValueFor("push_cooldown") })

    local direction = enemy:GetAbsOrigin() - parent:GetAbsOrigin()
    direction.z = 0
    direction = direction:Length2D() > 1 and direction:Normalized() or parent:GetForwardVector()
    enemy:AddNewModifier(parent, ability, "modifier_generic_arc_lua", {
        dir_x = direction.x,
        dir_y = direction.y,
        distance = ability:GetSpecialValueFor("push_distance"),
        duration = 0.3,
        height = 40,
        fix_end = false,
        isStun = true,
        activity = ACT_DOTA_FLAIL,
    })
    enemy:EmitSound("Hero_Tusk.WalrusPunch.Target")
    local particle = ParticleManager:CreateParticle(PUSH, PATTACH_ABSORIGIN_FOLLOW, enemy)
    ParticleManager:SetParticleControlEnt(particle, 0, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", enemy:GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(particle, 1, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", enemy:GetAbsOrigin(), true)
    ParticleManager:ReleaseParticleIndex(particle)
    ApplyDamage({
        victim = enemy,
        attacker = parent,
        damage = ability:GetSpecialValueFor("push_damage"),
        damage_type = ability:GetAbilityDamageType(),
        ability = ability,
    })
end

modifier_hasbulla_r_pushed = class({})

function modifier_hasbulla_r_pushed:IsHidden() return true end
function modifier_hasbulla_r_pushed:IsDebuff() return true end
function modifier_hasbulla_r_pushed:IsPurgable() return false end
