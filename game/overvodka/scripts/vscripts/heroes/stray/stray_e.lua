LinkLuaModifier("modifier_stray_e", "heroes/stray/stray_e", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_stray_e_damage_buff", "heroes/stray/stray_e", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_stray_e_damage_debuff", "heroes/stray/stray_e", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_stray_e_damage_buff_stack", "heroes/stray/stray_e", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_stray_e_damage_debuff_stack", "heroes/stray/stray_e", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_stray_e_attack_speed_buff", "heroes/stray/stray_e", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_stray_e_attack_speed_debuff", "heroes/stray/stray_e", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_stray_e_attack_speed_buff_stack", "heroes/stray/stray_e", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_stray_e_attack_speed_debuff_stack", "heroes/stray/stray_e", LUA_MODIFIER_MOTION_NONE)

stray_e = class({})

function stray_e:Precache(context)
    PrecacheResource("particle", "particles/econ/items/slark/slark_ti6_blade/slark_ti6_blade_essence_shift_gold.vpcf", context)
end

function stray_e:GetIntrinsicModifierName()
    return "modifier_stray_e"
end

modifier_stray_e = class ({})

function modifier_stray_e:IsHidden()
    return true
end

function modifier_stray_e:IsPurgable()
    return false
end

function modifier_stray_e:DeclareFunctions()
    return {MODIFIER_EVENT_ON_ATTACK_LANDED}
end

function modifier_stray_e:OnAttackLanded(params)
    if not IsServer() then return end
    if params.target and not params.target.IsBuilding then return end -- an item on the ground
    local parent = self:GetParent()
    local ability = self:GetAbility()
    if not IsValid(parent, ability) then return end
    if params.attacker ~= parent then return end
    if parent:IsIllusion() and not parent:HasModifier("modifier_stray_scepter") then return end
    if parent:PassivesDisabled() then return end
    local target = params.target
    if not IsValid(target) or not target:IsAlive() then return end
    if target:IsWard() or target:IsBuilding() or not target:IsRealHero() then return end

    local source_ability = ability
    local original_hero = nil
    if parent:IsIllusion() then
        original_hero = parent:GetOwner()
        if IsValid(original_hero) and original_hero.FindAbilityByName then
            local owner_ability = original_hero:FindAbilityByName("stray_e")
            if IsValid(owner_ability) then
                source_ability = owner_ability
            end
        end
    end

    local duration = source_ability:GetSpecialValueFor("duration")
    local damage_steal = source_ability:GetSpecialValueFor("damage_steal")
    local as_steal = source_ability:GetSpecialValueFor("as_steal")
    local debuff_duration = duration * (1 - target:GetStatusResistance())

    local effect_cast = ParticleManager:CreateParticle( "particles/econ/items/slark/slark_ti6_blade/slark_ti6_blade_essence_shift_gold.vpcf", PATTACH_ABSORIGIN_FOLLOW, target )
    ParticleManager:SetParticleControl( effect_cast, 1, parent:GetAbsOrigin() + Vector( 0, 0, 64 ) )
    ParticleManager:ReleaseParticleIndex( effect_cast )

    local function apply_stack(unit, caster_unit, controller_name, stack_name, dur, amount)
        if not IsValid(unit) or not unit:IsAlive() or amount <= 0 then return end
        unit:AddNewModifier(caster_unit, source_ability, controller_name, { duration = dur })
        unit:AddNewModifier(caster_unit, source_ability, stack_name, { duration = dur, amount = amount })
    end

    apply_stack(parent, parent, "modifier_stray_e_damage_buff", "modifier_stray_e_damage_buff_stack", duration, damage_steal)
    if IsValid(original_hero) and original_hero:IsAlive() and original_hero.AddNewModifier then
        apply_stack(original_hero, original_hero, "modifier_stray_e_damage_buff", "modifier_stray_e_damage_buff_stack", duration, damage_steal)
    end
    apply_stack(target, IsValid(original_hero) and original_hero or parent, "modifier_stray_e_damage_debuff", "modifier_stray_e_damage_debuff_stack", debuff_duration, damage_steal)

    if as_steal > 0 then
        apply_stack(parent, parent, "modifier_stray_e_attack_speed_buff", "modifier_stray_e_attack_speed_buff_stack", duration, as_steal)
        if IsValid(original_hero) and original_hero:IsAlive() and original_hero.AddNewModifier then
            apply_stack(original_hero, original_hero, "modifier_stray_e_attack_speed_buff", "modifier_stray_e_attack_speed_buff_stack", duration, as_steal)
        end
        apply_stack(target, IsValid(original_hero) and original_hero or parent, "modifier_stray_e_attack_speed_debuff", "modifier_stray_e_attack_speed_debuff_stack", debuff_duration, as_steal)
    end
end

local function AdjustStrayEStack(unit, controller_name, delta)
    if not IsValid(unit) or delta == 0 then return end
    local ctrl = unit:FindModifierByName(controller_name)
    if IsValid(ctrl) then
        local next_val = math.max(0, ctrl:GetStackCount() + delta)
        ctrl:SetStackCount(next_val)
    end
end

modifier_stray_e_damage_buff = class({})
function modifier_stray_e_damage_buff:IsPurgable() return false end
function modifier_stray_e_damage_buff:IsHidden() return self:GetStackCount() == 0 end
function modifier_stray_e_damage_buff:DeclareFunctions()
    return { MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE }
end
function modifier_stray_e_damage_buff:GetModifierPreAttack_BonusDamage()
    return self:GetStackCount()
end

modifier_stray_e_damage_debuff = class({})
function modifier_stray_e_damage_debuff:IsPurgable() return false end
function modifier_stray_e_damage_debuff:IsHidden() return self:GetStackCount() == 0 end
function modifier_stray_e_damage_debuff:DeclareFunctions()
    return { MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE }
end
function modifier_stray_e_damage_debuff:GetModifierPreAttack_BonusDamage()
    return self:GetStackCount() * -1
end

modifier_stray_e_damage_buff_stack = class({})
function modifier_stray_e_damage_buff_stack:IsHidden() return true end
function modifier_stray_e_damage_buff_stack:IsPurgable() return false end
function modifier_stray_e_damage_buff_stack:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_stray_e_damage_buff_stack:OnCreated(kv)
    if not IsServer() then return end
    local ability = self:GetAbility()
    self.amount = tonumber(kv and kv.amount) or (IsValid(ability) and ability:GetSpecialValueFor("damage_steal") or 0)
    AdjustStrayEStack(self:GetParent(), "modifier_stray_e_damage_buff", self.amount)
end
function modifier_stray_e_damage_buff_stack:OnDestroy()
    if not IsServer() then return end
    AdjustStrayEStack(self:GetParent(), "modifier_stray_e_damage_buff", -(self.amount or 0))
end

modifier_stray_e_damage_debuff_stack = class({})
function modifier_stray_e_damage_debuff_stack:IsHidden() return true end
function modifier_stray_e_damage_debuff_stack:IsPurgable() return false end
function modifier_stray_e_damage_debuff_stack:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_stray_e_damage_debuff_stack:OnCreated(kv)
    if not IsServer() then return end
    local ability = self:GetAbility()
    self.amount = tonumber(kv and kv.amount) or (IsValid(ability) and ability:GetSpecialValueFor("damage_steal") or 0)
    AdjustStrayEStack(self:GetParent(), "modifier_stray_e_damage_debuff", self.amount)
end
function modifier_stray_e_damage_debuff_stack:OnDestroy()
    if not IsServer() then return end
    AdjustStrayEStack(self:GetParent(), "modifier_stray_e_damage_debuff", -(self.amount or 0))
end

modifier_stray_e_attack_speed_buff = class({})
function modifier_stray_e_attack_speed_buff:IsPurgable() return false end
function modifier_stray_e_attack_speed_buff:IsHidden() return self:GetStackCount() == 0 end
function modifier_stray_e_attack_speed_buff:DeclareFunctions()
    return { MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT }
end
function modifier_stray_e_attack_speed_buff:GetModifierAttackSpeedBonus_Constant()
    return self:GetStackCount()
end

modifier_stray_e_attack_speed_debuff = class({})
function modifier_stray_e_attack_speed_debuff:IsPurgable() return false end
function modifier_stray_e_attack_speed_debuff:IsHidden() return self:GetStackCount() == 0 end
function modifier_stray_e_attack_speed_debuff:DeclareFunctions()
    return { MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT }
end
function modifier_stray_e_attack_speed_debuff:GetModifierAttackSpeedBonus_Constant()
    return self:GetStackCount() * -1
end

modifier_stray_e_attack_speed_buff_stack = class({})
function modifier_stray_e_attack_speed_buff_stack:IsHidden() return true end
function modifier_stray_e_attack_speed_buff_stack:IsPurgable() return false end
function modifier_stray_e_attack_speed_buff_stack:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_stray_e_attack_speed_buff_stack:OnCreated(kv)
    if not IsServer() then return end
    local ability = self:GetAbility()
    self.amount = tonumber(kv and kv.amount) or (IsValid(ability) and ability:GetSpecialValueFor("as_steal") or 0)
    AdjustStrayEStack(self:GetParent(), "modifier_stray_e_attack_speed_buff", self.amount)
end
function modifier_stray_e_attack_speed_buff_stack:OnDestroy()
    if not IsServer() then return end
    AdjustStrayEStack(self:GetParent(), "modifier_stray_e_attack_speed_buff", -(self.amount or 0))
end

modifier_stray_e_attack_speed_debuff_stack = class({})
function modifier_stray_e_attack_speed_debuff_stack:IsHidden() return true end
function modifier_stray_e_attack_speed_debuff_stack:IsPurgable() return false end
function modifier_stray_e_attack_speed_debuff_stack:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_stray_e_attack_speed_debuff_stack:OnCreated(kv)
    if not IsServer() then return end
    local ability = self:GetAbility()
    self.amount = tonumber(kv and kv.amount) or (IsValid(ability) and ability:GetSpecialValueFor("as_steal") or 0)
    AdjustStrayEStack(self:GetParent(), "modifier_stray_e_attack_speed_debuff", self.amount)
end
function modifier_stray_e_attack_speed_debuff_stack:OnDestroy()
    if not IsServer() then return end
    AdjustStrayEStack(self:GetParent(), "modifier_stray_e_attack_speed_debuff", -(self.amount or 0))
end
