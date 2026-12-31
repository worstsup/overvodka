LinkLuaModifier("modifier_azazin_e", "heroes/azazin/azazin_e", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_azazin_e_caster", "heroes/azazin/azazin_e", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_azazin_e_enemy", "heroes/azazin/azazin_e", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_azazin_e_debuff", "heroes/azazin/azazin_e", LUA_MODIFIER_MOTION_NONE)

azazin_e = class({})

function azazin_e:Precache(context)
    PrecacheResource("particle", "particles/heroes/azazin/azazin_e_stack_counter.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_monkey_king/monkey_king_quad_tap_start.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_monkey_king/monkey_king_quad_tap_overhead.vpcf", context)
    PrecacheResource("particle", "particles/generic_gameplay/generic_lifesteal.vpcf", context)
    PrecacheResource("particle", "particles/heroes/azazin/azazin_e_debuff.vpcf", context)
    PrecacheResource("particle", "particles/heroes/azazin/azazin_e_impact.vpcf", context)
    PrecacheResource("soundfile", "soundevents/heroes/azazin_sounds.vsndevts", context)
end

function azazin_e:GetIntrinsicModifierName() 
    return "modifier_azazin_e"
end

modifier_azazin_e = class({})

function modifier_azazin_e:IsHidden() 
    return true
end
function modifier_azazin_e:IsPurgable() 
    return false 
end

function modifier_azazin_e:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_azazin_e:OnCreated()
    if not IsServer() then return end
    self.sound_index = 0
end

function modifier_azazin_e:OnAttackLanded(params)
    if not IsServer() then return end
    if params.target and not params.target.IsBuilding then return end -- an item on the ground
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end
    if params.attacker ~= parent then return end
    local target = params.target
    if not target or target:IsNull() or not target:IsAlive() then return end
    if target:IsWard() or target:IsBuilding() or target:IsOther() then return end
    if target:GetTeamNumber() == parent:GetTeamNumber() then return end
    if params.no_attack_cooldown then return end
    if parent:PassivesDisabled() then return end
    if parent:IsIllusion() then return end

    local ability = self:GetAbility()
    if not ability or ability:IsNull() or ability:GetLevel() <= 0 then return end

    local required_hits = ability:GetSpecialValueFor("required_hits")
    if GetMapName() == "overvodka_5x5" then
        required_hits = required_hits + ability:GetSpecialValueFor("required_hits_dota")
    end
    if required_hits <= 0 then required_hits = 1 end

    local counter_duration = ability:GetSpecialValueFor("counter_duration")
    if GetMapName() == "overvodka_5x5" then
        counter_duration = ability:GetSpecialValueFor("counter_duration_dota")
    end
    local effect_duration = ability:GetSpecialValueFor("effect_duration")
    local stun_duration = ability:GetSpecialValueFor("stun_duration")
    local break_duration = ability:GetSpecialValueFor("break_duration")

    local enemyMod = target:FindModifierByName("modifier_azazin_e_enemy")
    if enemyMod and not enemyMod:IsNull() then
        enemyMod:IncrementStackCount()
        enemyMod:SetDuration(counter_duration, true)
        if enemyMod:GetStackCount() >= required_hits then
            enemyMod:Destroy()
            if parent:HasScepter() then
                parent:AddNewModifier(parent, ability, "modifier_azazin_e_caster", { duration = effect_duration })
            end
            target:AddNewModifier(parent, ability, "modifier_generic_stunned_lua", { duration = stun_duration })
            target:AddNewModifier(parent, ability, "modifier_azazin_e_debuff", { duration = effect_duration })
            if break_duration > 0 then
                target:AddNewModifier(parent, ability, "modifier_break", { duration = break_duration })
            end
            self.sound_index = self.sound_index or 0
            if self.sound_index == 0 then
                EmitSoundOn("azazin_e_1", target)
                self.sound_index = 1
            elseif self.sound_index == 1 then
                EmitSoundOn("azazin_e_2", target)
                self.sound_index = 2
            elseif self.sound_index == 2 then
                EmitSoundOn("azazin_e_3", target)
                self.sound_index = 3
            else
                EmitSoundOn("azazin_e_4", target)
                self.sound_index = 0
            end
            local effect_cast = ParticleManager:CreateParticle("particles/heroes/azazin/azazin_e_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
            ParticleManager:SetParticleControlEnt(
                effect_cast,
                3,
                target,
                PATTACH_POINT_FOLLOW,
                "attach_hitloc",
                Vector(0, 0, 0),
                true
            )
            ParticleManager:ReleaseParticleIndex(effect_cast)
        end
    else
        local newMod = target:AddNewModifier(parent, ability, "modifier_azazin_e_enemy", { duration = counter_duration })
        if newMod and not newMod:IsNull() then
            newMod:SetStackCount(1)
        end
    end
end

modifier_azazin_e_enemy = class({})

function modifier_azazin_e_enemy:IsHidden() 
    return false 
end

function modifier_azazin_e_enemy:IsDebuff() 
    return true 
end

function modifier_azazin_e_enemy:IsPurgable() 
    return false 
end

function modifier_azazin_e_enemy:RemoveOnDeath() 
    return true 
end

function modifier_azazin_e_enemy:OnCreated(kv)
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end
    self:SetStackCount(1)
    self.particle = ParticleManager:CreateParticle("particles/heroes/azazin/azazin_e_stack_counter.vpcf", PATTACH_OVERHEAD_FOLLOW, parent)
    ParticleManager:SetParticleControl(self.particle, 1, Vector(0, self:GetStackCount(), 0))
    self:AddParticle(self.particle, false, false, -1, false, false)
end

function modifier_azazin_e_enemy:OnStackCountChanged(previous_stacks)
    if not IsServer() then return end
    if not self.particle then return end
    ParticleManager:SetParticleControl(self.particle, 1, Vector(0, self:GetStackCount(), 0))
end

function modifier_azazin_e_enemy:OnRefresh(kv)
    if not IsServer() then return end
    self:IncrementStackCount()
end

modifier_azazin_e_caster = class({})

function modifier_azazin_e_caster:IsPurgable() 
    return false 
end

function modifier_azazin_e_caster:OnCreated()
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end
    self.bonus_magic_damage = 0
    self.magic_lifesteal = 0
    self.last_lifesteal_fx = 0
    self:CacheAbilityValues()
    self.particle1 = ParticleManager:CreateParticle("particles/units/heroes/hero_monkey_king/monkey_king_quad_tap_start.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:SetParticleControl(self.particle1, 0, parent:GetAbsOrigin())
    self.particle = ParticleManager:CreateParticle("particles/units/heroes/hero_monkey_king/monkey_king_quad_tap_overhead.vpcf", PATTACH_OVERHEAD_FOLLOW, parent)
    ParticleManager:SetParticleControl(self.particle, 0, parent:GetAbsOrigin())
    self:AddParticle(self.particle1, false, false, -1, false, false)
    self:AddParticle(self.particle, false, false, -1, false, true)
end

function modifier_azazin_e_caster:OnRefresh()
    if not IsServer() then return end
    self:CacheAbilityValues()
end

function modifier_azazin_e_caster:CacheAbilityValues()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return end
    self.bonus_magic_damage = ability:GetSpecialValueFor("bonus_magic_damage")
    self.magic_lifesteal = ability:GetSpecialValueFor("magic_lifesteal")
end

function modifier_azazin_e_caster:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_azazin_e_caster:OnAttackLanded(params)
    if not IsServer() then return end
    if params.target and not params.target.IsBuilding then return end -- an item on the ground
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end
    if params.attacker ~= parent then return end
    local target = params.target
    if not target or target:IsNull() or not target:IsAlive() then return end
    if target:IsBuilding() or target:IsOther() or target:IsWard() then return end
    if target:GetTeamNumber() == parent:GetTeamNumber() then return end

    self:CacheAbilityValues()
    local bonus_magic_damage = self.bonus_magic_damage or 0
    if bonus_magic_damage <= 0 then return end
    local ability = self:GetAbility()
    local valid_ability = (ability and not ability:IsNull()) and ability or nil

    ApplyDamage({
        victim = target,
        attacker = parent,
        damage = bonus_magic_damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = valid_ability,
    })
end

function modifier_azazin_e_caster:OnTakeDamage(params)
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() or not parent:IsAlive() then return end
    if parent ~= params.attacker then return end
    local unit = params.unit
    if not unit or unit:IsNull() or parent == unit then return end
    if unit:IsBuilding() or unit:IsWard() or unit:IsOther() then return end
    if unit:GetTeamNumber() == parent:GetTeamNumber() then return end
    if not params.damage or params.damage <= 0 then return end
    if params.inflictor ~= nil and not parent:IsIllusion() and bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) ~= DOTA_DAMAGE_FLAG_REFLECTION then
        self:CacheAbilityValues()
        local lifesteal_pct = self.magic_lifesteal or 0
        local heal = lifesteal_pct / 100 * params.damage
        if heal <= 0 then return end
        local ability = self:GetAbility()
        local valid_ability = (ability and not ability:IsNull()) and ability or nil
        parent:HealWithParams(heal, valid_ability, false, true, parent, true)
        local now = GameRules:GetGameTime()
        if now - (self.last_lifesteal_fx or 0) >= 0.2 then
            self.last_lifesteal_fx = now
            local effect_cast = ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
            ParticleManager:ReleaseParticleIndex(effect_cast)
        end
    end
end

modifier_azazin_e_debuff = class({})
function modifier_azazin_e_debuff:IsDebuff() return true end
function modifier_azazin_e_debuff:IsPurgable() return true end

function modifier_azazin_e_debuff:OnCreated()
    self.interval = 0.5
    self.tick_damage = 0
    self.damage_type = DAMAGE_TYPE_MAGICAL
    self.magic_reduction = 0
    self:CacheAbilityValues()
    if not IsServer() then return end
    self:StartIntervalThink(self.interval)
end

function modifier_azazin_e_debuff:OnRefresh()
    self:CacheAbilityValues()
end

function modifier_azazin_e_debuff:CacheAbilityValues()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return end
    self.tick_damage = ability:GetSpecialValueFor("tick_damage")
    self.magic_reduction = ability:GetSpecialValueFor("magic_reduction")
    if IsServer() then
        self.damage_type = ability:GetAbilityDamageType()
    end
end

function modifier_azazin_e_debuff:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local caster = self:GetCaster()
    if not parent or parent:IsNull() or not parent:IsAlive() then return end
    if not caster or caster:IsNull() then return end
    self:CacheAbilityValues()
    local ability = self:GetAbility()
    local valid_ability = (ability and not ability:IsNull()) and ability or nil
    local damage = (self.tick_damage or 0) * self.interval
    if damage <= 0 then return end
    ApplyDamage({
        victim = parent,
        attacker = caster,
        damage = damage,
        damage_type = self.damage_type or DAMAGE_TYPE_MAGICAL,
        ability = valid_ability,
    })
end

function modifier_azazin_e_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
    }
end
function modifier_azazin_e_debuff:GetModifierMagicalResistanceBonus()
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        return ability:GetSpecialValueFor("magic_reduction")
    end
    return self.magic_reduction or 0
end
function modifier_azazin_e_debuff:GetEffectName()
    return "particles/heroes/azazin/azazin_e_debuff.vpcf"
end
function modifier_azazin_e_debuff:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end