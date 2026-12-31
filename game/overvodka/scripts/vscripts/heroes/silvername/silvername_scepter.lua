LinkLuaModifier("modifier_silvername_garr", "heroes/silvername/silvername_scepter", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_silvername_garr_aura_buff", "heroes/silvername/silvername_scepter", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_silvername_scepter_autolevel", "heroes/silvername/silvername_scepter", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_overvodka_creep", "modifiers/modifier_overvodka_creep", LUA_MODIFIER_MOTION_NONE)

silvername_scepter = class({})



function silvername_scepter:GetIntrinsicModifierName()
    return "modifier_silvername_scepter_autolevel"
end

modifier_silvername_scepter_autolevel = class({})

function modifier_silvername_scepter_autolevel:IsHidden()      return true end
function modifier_silvername_scepter_autolevel:IsPurgable()    return false end
function modifier_silvername_scepter_autolevel:RemoveOnDeath() return false end
function modifier_silvername_scepter_autolevel:IsDebuff()      return false end
function modifier_silvername_scepter_autolevel:IsBuff()        return true end

function modifier_silvername_scepter_autolevel:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.5)
    self:OnIntervalThink()
end

function modifier_silvername_scepter_autolevel:OnIntervalThink()
    if not IsServer() then return end

    local parent  = self:GetParent()
    if not parent or parent:IsNull() then
        self:Destroy()
        return
    end

    local ability = self:GetAbility()
    if not ability or ability:IsNull() then
        self:Destroy()
        return
    end

    ability:SyncLevelWithHero()
end


function silvername_scepter:SyncLevelWithHero()
    if not IsServer() then return end

    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return end

    local has_scepter = caster:HasScepter()
    if not has_scepter then
        local changed = (self._last_scepter_state ~= false) or (self:GetLevel() ~= 0)
        if not changed then return end
        self._last_scepter_state = false
        self._last_scepter_level = 0
        if self:GetLevel() ~= 0 then
            self:SetLevel(0)
        end
        self:SetHidden(true)
        self:SetActivated(false)
        self:MarkAbilityButtonDirty()
        return
    end

    local hero_level = caster:GetLevel()
    local new_level = 1

    if hero_level >= 20 then
        new_level = 4
    elseif hero_level >= 15 then
        new_level = 3
    elseif hero_level >= 10 then
        new_level = 2
    else
        new_level = 1
    end

    local changed = (self._last_scepter_state ~= true) or (self:GetLevel() ~= new_level)
    if not changed then return end
    self._last_scepter_state = true
    self._last_scepter_level = new_level

    self:SetHidden(false)
    self:SetActivated(true)
    if self:GetLevel() ~= new_level then
        self:SetLevel(new_level)
    end
    self:MarkAbilityButtonDirty()
end

function silvername_scepter:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return end
    if not caster:HasScepter() then return end
    self:SyncLevelWithHero()

    if self.summoned_garr and IsValidEntity(self.summoned_garr) then
        if self.summoned_garr:IsAlive() then
            self.summoned_garr:ForceKill(false)
        end
        self.summoned_garr = nil
    end

    local spawn_distance = 250
    local spawn_pos = caster:GetAbsOrigin() + caster:GetForwardVector() * spawn_distance

    local team = caster:GetTeamNumber()
    local owner = caster
    local playerID = caster:GetPlayerOwnerID()

    local garr = CreateUnitByName("npc_silvername_garr", spawn_pos, true, owner, owner, team)

    if not garr or garr:IsNull() then
        return
    end

    garr:SetControllableByPlayer(playerID, true)
    garr:SetOwner(owner)

    self.summoned_garr = garr

    self:SetupGarrStats(garr, caster)

    garr:AddNewModifier(caster, self, "modifier_silvername_garr", {})
    garr:AddNewModifier(caster, self, "modifier_kill", {duration = self:GetSpecialValueFor("duration")})
    garr:AddNewModifier(caster, self, "modifier_overvodka_creep", {})
    caster:EmitSound("silvername_scepter")
end

function silvername_scepter:SetupGarrStats(garr, caster)
    if not IsServer() then return end
    if not garr or garr:IsNull() then return end
    if not caster or caster:IsNull() then return end

    local hp = self:GetSpecialValueFor("health") or 1100
    local movespeed = self:GetSpecialValueFor("movespeed") or 400
    local bat = self:GetSpecialValueFor("bat") or 1.1
    local range = self:GetSpecialValueFor("range") or 300
    local gold = self:GetSpecialValueFor("gold") or 200
    local xp = self:GetSpecialValueFor("xp") or 200

    garr:SetBaseMaxHealth(hp)
    garr:SetMaxHealth(hp)
    garr:SetHealth(hp)

    local base_min = caster:GetBaseDamageMin()
    local base_max = caster:GetBaseDamageMax()
    garr:SetBaseDamageMin(base_min)
    garr:SetBaseDamageMax(base_max)

    garr:SetBaseMoveSpeed(movespeed)
    garr:SetBaseAttackTime(bat)

    garr:SetAttackCapability(DOTA_UNIT_CAP_RANGED_ATTACK)

    garr:SetMaximumGoldBounty(gold)
    garr:SetMinimumGoldBounty(gold)
    garr:SetDeathXP(xp)
end


modifier_silvername_garr = class({})

function modifier_silvername_garr:IsHidden()      return true end
function modifier_silvername_garr:IsPurgable()    return false end
function modifier_silvername_garr:IsDebuff()      return false end
function modifier_silvername_garr:IsBuff()        return true end
function modifier_silvername_garr:RemoveOnDeath() return true end

function modifier_silvername_garr:CheckState()
    return {
        [MODIFIER_STATE_NO_UNIT_COLLISION]             = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
    }
end

function modifier_silvername_garr:OnCreated()
    self.parent  = self:GetParent()
    self.caster  = self:GetCaster()
    self.ability = self:GetAbility()

    if not IsServer() then return end

    if self.ability and not self.ability:IsNull() then
        self.ability.summoned_garr = self.parent
    end
    if self.parent and not self.parent:IsNull() then
        self.parent._summoned_count = 0
    end
    self:StartIntervalThink(0.3)
    self:OnIntervalThink()
end

function modifier_silvername_garr:OnIntervalThink()
    if not IsServer() then return end
    if not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end
    if not self.ability or self.ability:IsNull() then
        self.parent._summoned_count = 0
        return
    end

    local radius = self.ability:GetSpecialValueFor("aura_radius") or 0
    if radius <= 0 then
        self.parent._summoned_count = 0
        return
    end

    local allies = FindUnitsInRadius(
        self.parent:GetTeamNumber(),
        self.parent:GetAbsOrigin(),
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED,
        FIND_ANY_ORDER,
        false
    )

    local summoned_count = 0
    for _, unit in ipairs(allies) do
        if unit
            and not unit:IsNull()
            and unit:IsAlive()
            and not unit:IsIllusion()
            and not unit:IsBuilding()
            and not unit:IsOther()
            and unit ~= self.parent
        then
            summoned_count = summoned_count + 1
        end
    end

    self.parent._summoned_count = summoned_count
end

function modifier_silvername_garr:OnDestroy()
    if not IsServer() then return end

    if self.ability and not self.ability:IsNull() then
        if self.ability.summoned_garr == self:GetParent() then
            self.ability.summoned_garr = nil
        end
    end
end

function modifier_silvername_garr:IsAura()
    return true
end

function modifier_silvername_garr:GetAuraRadius()
    if not self.ability or self.ability:IsNull() then return 0 end
    return self.ability:GetSpecialValueFor("aura_radius")
end

function modifier_silvername_garr:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_silvername_garr:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_silvername_garr:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED
end

function modifier_silvername_garr:GetModifierAura()
    return "modifier_silvername_garr_aura_buff"
end

function modifier_silvername_garr:IsAuraActiveOnDeath()
    return false
end

function modifier_silvername_garr:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_silvername_garr:OnAttackLanded(params)
    if not IsServer() then return end
    if params.target and not params.target.IsBuilding then return end -- an item on the ground

    local parent  = self:GetParent()
    local ability = self:GetAbility()

    if not ability or ability:IsNull() then return end
    if params.attacker ~= parent then return end

    local target = params.target
    if not target or target:IsNull() or not target:IsAlive() then return end
    if target:GetTeamNumber() == parent:GetTeamNumber() then return end
    if target:IsBuilding() or target:IsOther() or target:IsWard() then return end

    if target:IsMagicImmune() or target:IsDebuffImmune() or target:IsInvulnerable() then
        return
    end

    local pull_distance = ability:GetSpecialValueFor("pull_distance")
    if pull_distance <= 0 then return end

    local parent_pos = parent:GetAbsOrigin()
    local target_pos = target:GetAbsOrigin()

    local center = target_pos * 2 - parent_pos

    local knockback = {
        knockback_duration = 0.25,
        duration           = 0.25,
        knockback_distance = pull_distance,
        knockback_height   = 0,
        center_x = center.x,
        center_y = center.y,
        center_z = center.z,
    }

    target:RemoveModifierByName("modifier_knockback")
    target:AddNewModifier(parent, ability, "modifier_knockback", knockback)
end

modifier_silvername_garr_aura_buff = class({})

function modifier_silvername_garr_aura_buff:IsHidden()   return false end
function modifier_silvername_garr_aura_buff:IsPurgable() return false end
function modifier_silvername_garr_aura_buff:IsDebuff()   return false end
function modifier_silvername_garr_aura_buff:IsBuff()     return true end

function modifier_silvername_garr_aura_buff:OnCreated()
    self.parent  = self:GetParent()
    self.caster  = self:GetCaster()
    self.ability = self:GetAbility()
    self._last_summoned_count = -1

    if IsServer() then
        if self.parent and not self.parent:IsNull() and not self.parent:IsHero() then
            self.base_max_health = self.parent:GetMaxHealth()
        end
        self:StartIntervalThink(0.3)
        self:OnIntervalThink()
    end
end

function modifier_silvername_garr_aura_buff:OnIntervalThink()
    if not IsServer() then return end
    if not self.ability or self.ability:IsNull() then return end

    local parent = self.parent
    if not parent or parent:IsNull() or not parent:IsAlive() then return end

    local garr = self.ability.summoned_garr
    local summoned_count = 0
    if garr and not garr:IsNull() and garr:IsAlive() then
        summoned_count = garr._summoned_count or 0
    end

    if summoned_count == self._last_summoned_count then
        return
    end
    self._last_summoned_count = summoned_count

    self:SetStackCount(summoned_count)

    if parent:IsHero() then
        parent:CalculateStatBonus(true)
        return
    end

    local hp_per_summon = self.ability:GetSpecialValueFor("hp_per_summon") or 0
    local bonus_hp      = hp_per_summon * summoned_count

    local old_max = parent:GetMaxHealth()
    local old_hp  = parent:GetHealth()
    local hp_pct  = (old_max > 0) and (old_hp / old_max) or 1

    local base_max = self.base_max_health or old_max
    if base_max <= 0 then base_max = old_max end
    if base_max <= 0 then return end

    local new_max = math.max(1, base_max + bonus_hp)
    parent:SetMaxHealth(new_max)

    if hp_pct > 0 then
        local new_hp = math.max(1, math.min(new_max, math.floor(new_max * hp_pct + 0.5)))
        parent:SetHealth(new_hp)
    end
end

function modifier_silvername_garr_aura_buff:OnDestroy()
    if not IsServer() then return end

    local parent = self.parent
    if not parent or parent:IsNull() or not parent:IsAlive() then return end

    if parent:IsHero() then
        parent:CalculateStatBonus(true)
        return
    end

    if self.base_max_health and self.base_max_health > 0 then
        local old_max = parent:GetMaxHealth()
        local old_hp  = parent:GetHealth()
        local hp_pct  = (old_max > 0) and (old_hp / old_max) or 1

        local new_max = self.base_max_health
        parent:SetMaxHealth(new_max)

        if hp_pct > 0 then
            local new_hp = math.max(1, math.min(new_max, math.floor(new_max * hp_pct + 0.5)))
            parent:SetHealth(new_hp)
        end
    end
end

function modifier_silvername_garr_aura_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_BONUS,
    }
end

function modifier_silvername_garr_aura_buff:GetModifierHealthBonus()
    if not self.ability or self.ability:IsNull() then return 0 end
    return self.ability:GetSpecialValueFor("hp_per_summon") * self:GetStackCount()
end
