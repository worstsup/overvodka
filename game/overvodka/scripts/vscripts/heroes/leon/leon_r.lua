LinkLuaModifier( "modifier_leon_r", "heroes/leon/leon_r", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_leon_r_cd_reduce", "heroes/leon/leon_r", LUA_MODIFIER_MOTION_NONE)

leon_r = class({})

function leon_r:GetIntrinsicModifierName()
    return "modifier_leon_r_cd_reduce"
end

function leon_r:Precache(context)
    PrecacheResource( "soundfile", "soundevents/heroes/leon_sounds.vsndevts", context )
    PrecacheResource( "particle", "particles/heroes/leon/leon_r_start.vpcf", context )
    PrecacheResource( "particle", "particles/heroes/leon/leon_r_invisible_embers.vpcf", context )
    PrecacheResource( "particle", "particles/heroes/leon/leon_r_ready.vpcf", context )
    PrecacheResource( "particle", "particles/heroes/leon/leon_r_cast.vpcf", context )
end

function leon_r:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return end
    caster:EmitSound("Leon.Invis."..RandomInt(1,4))
    caster:AddNewModifier( caster, self, "modifier_leon_r", { duration = self:GetSpecialValueFor("duration") } )
end

modifier_leon_r_cd_reduce = class({})

function modifier_leon_r_cd_reduce:IsHidden() return true end
function modifier_leon_r_cd_reduce:IsPurgable() return false end
function modifier_leon_r_cd_reduce:RemoveOnDeath() return false end

function modifier_leon_r_cd_reduce:OnCreated()
    if not IsServer() then return end
    self._fx = nil
    self.was_on_cooldown = false
    self:StartIntervalThink(0.2)
    self:_UpdateReadyFx()
end

function modifier_leon_r_cd_reduce:OnDestroy()
    if not IsServer() then return end
    self:_DestroyReadyFx()
end

function modifier_leon_r_cd_reduce:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    if not parent or parent:IsNull() or not ability or ability:IsNull() then
        self:_DestroyReadyFx()
        self:Destroy()
        return
    end
    self:_UpdateReadyFx()
    local is_ready = ability:GetLevel() > 0 and ability:IsCooldownReady()
    if self.was_on_cooldown and is_ready and not parent:IsIllusion() then
        self.was_on_cooldown = false
        parent:EmitSound("Leon.Invis.Ready")
    elseif not self.was_on_cooldown and not is_ready then
        self.was_on_cooldown = true
    end
end

function modifier_leon_r_cd_reduce:_UpdateReadyFx()
    local parent = self:GetParent()
    local ability = self:GetAbility()
    if not parent or parent:IsNull() or not ability or ability:IsNull() then
        self:_DestroyReadyFx()
        return
    end

    local should_show = parent:IsAlive() and ability:GetLevel() > 0 and ability:IsCooldownReady()

    if should_show then
        if not self._fx then
            self._fx = ParticleManager:CreateParticle(
                "particles/heroes/leon/leon_r_ready.vpcf",
                PATTACH_ABSORIGIN_FOLLOW,
                parent
            )
            ParticleManager:SetParticleControl(self._fx, 0, parent:GetAbsOrigin())
        end
    else
        self:_DestroyReadyFx()
    end
end

function modifier_leon_r_cd_reduce:_DestroyReadyFx()
    if not self._fx then return end
    ParticleManager:DestroyParticle(self._fx, false)
    ParticleManager:ReleaseParticleIndex(self._fx)
    self._fx = nil
end

function modifier_leon_r_cd_reduce:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_leon_r_cd_reduce:OnAttackLanded(params)
    if not IsServer() then return end
    if params.target and not params.target.IsBuilding then return end -- an item on the ground
    if not params then return end

    local parent = self:GetParent()
    if not parent or parent:IsNull() or parent:IsIllusion() then return end
    if params.attacker ~= parent then return end

    local target = params.target
    if not target or target:IsNull() then return end
    if not target:IsRealHero() then return end

    if target:GetTeamNumber() == parent:GetTeamNumber() then return end

    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return end

    local minus = ability:GetSpecialValueFor("minus_cd") or 0
    if minus <= 0 then return end

    Cooldowns:ReduceRemaining(ability, minus)
end


modifier_leon_r = class({})

function modifier_leon_r:IsPurgable() return true end
function modifier_leon_r:RemoveOnDeath() return true end

function modifier_leon_r:OnCreated()
    local ab = self:GetAbility()
    if ab and not ab:IsNull() then
        self.bonus_ms = ab:GetSpecialValueFor("bonus_ms")
    end
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end

    if parent:HasTalent("special_bonus_unique_leon_7") then
        parent:Purge( false, true, false, false, false )
    end
    local pos = parent:GetAbsOrigin()
    local p = ParticleManager:CreateParticle( "particles/heroes/leon/leon_r_start.vpcf", PATTACH_WORLDORIGIN, nil )
    ParticleManager:SetParticleControl( p, 0, pos )
    ParticleManager:ReleaseParticleIndex( p )
    local effect_cast = ParticleManager:CreateParticle("particles/heroes/leon/leon_r_invisible_embers.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:SetParticleControl(effect_cast, 0, pos)
    ParticleManager:SetParticleControl(effect_cast, 1, pos)
    ParticleManager:SetParticleControl(effect_cast, 2, pos)
    self:AddParticle(effect_cast, false, false, -1, false, false)
    local p2 = ParticleManager:CreateParticle("particles/heroes/leon/leon_r_cast.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(p2, 0, pos)
    ParticleManager:ReleaseParticleIndex(p2)
end

function modifier_leon_r:OnRefresh()
    local ab = self:GetAbility()
    if ab and not ab:IsNull() then
        self.bonus_ms = ab:GetSpecialValueFor("bonus_ms")
    end
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end

    if parent:HasTalent("special_bonus_unique_leon_7") then
        parent:Purge( false, true, false, false, false )
    end
    local pos = parent:GetAbsOrigin()
    local p = ParticleManager:CreateParticle( "particles/heroes/leon/leon_r_start.vpcf", PATTACH_WORLDORIGIN, nil )
    ParticleManager:SetParticleControl( p, 0, pos )
    ParticleManager:ReleaseParticleIndex( p )
    local p2 = ParticleManager:CreateParticle("particles/heroes/leon/leon_r_cast.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(p2, 0, pos)
    ParticleManager:ReleaseParticleIndex(p2)
end

function modifier_leon_r:CheckState()
    return {
        [MODIFIER_STATE_INVISIBLE] = true,
    }
end

function modifier_leon_r:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK,
        MODIFIER_EVENT_ON_ABILITY_EXECUTED,
        MODIFIER_PROPERTY_INVISIBILITY_LEVEL,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
    }
end

function modifier_leon_r:OnAbilityExecuted( params )
    if not IsServer() or not params then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end
    if params.unit ~= parent then return end
    if params.ability and not params.ability:IsNull() and params.ability == self:GetAbility() then return end
    if parent:HasScepter() then return end
    self:Destroy()
end

function modifier_leon_r:OnAttack( params )
    if not IsServer() or not params then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end
    if params.attacker ~= parent then return end
    if parent:HasScepter() then return end
    self:Destroy()
end

function modifier_leon_r:GetModifierInvisibilityLevel()
    return 1
end

function modifier_leon_r:GetModifierMoveSpeedBonus_Percentage()
    local ab = self:GetAbility()
    if ab and not ab:IsNull() then
        return ab:GetSpecialValueFor("bonus_ms")
    end
    return self.bonus_ms or 0
end
