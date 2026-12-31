LinkLuaModifier("modifier_overvodka_creep", "modifiers/modifier_overvodka_creep", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_drake_q_facet", "heroes/shkolnik/shkolnik_peremena", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_drake_q_facet_debuff", "heroes/shkolnik/shkolnik_peremena", LUA_MODIFIER_MOTION_NONE)

shkolnik_peremena = class({})

function shkolnik_peremena:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

function shkolnik_peremena:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function shkolnik_peremena:Precache( context )
    PrecacheResource("soundfile", "soundevents/heroes/shkolnik_sounds.vsndevts", context)
    PrecacheResource( "model", "models/drake/shkolnik/shkolnik.vmdl", context )
    PrecacheResource( "particle", "particles/heroes/shkolnik/shkolnik_peremena_spawn.vpcf", context )
end

function shkolnik_peremena:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return end
    local level = math.max(1, math.min(4, self:GetLevel()))
    local count = self:GetSpecialValueFor("schoolboys_number")
    if caster:HasTalent("special_bonus_unique_shkolnik_7") then level = 6 end
    local duration = self:GetSpecialValueFor("schoolboys_duration")
    if not duration or duration <= 0 then duration = 15 end
    local has_armor_facet = self:GetSpecialValueFor("armor_decrease_duration") > 0
    local has_phased_talent = caster:HasTalent("special_bonus_unique_shkolnik_3")
    local playerID = caster.GetPlayerOwnerID and caster:GetPlayerOwnerID() or (caster.GetPlayerID and caster:GetPlayerID() or -1)
    local team = caster:GetTeamNumber()
    caster:EmitSound("peremena")
    for i = 1, count do
        local schoolboy = CreateUnitByName("npc_schoolboy_"..level, caster:GetAbsOrigin() + RandomVector(300), true, caster, nil, team)
        if schoolboy and not schoolboy:IsNull() then
            schoolboy:SetOwner(caster)
            if playerID and playerID >= 0 then
                schoolboy:SetControllableByPlayer(playerID, true)
            end
            FindClearSpaceForUnit(schoolboy, schoolboy:GetAbsOrigin(), true)
            local p = ParticleManager:CreateParticle("particles/heroes/shkolnik/shkolnik_peremena_spawn.vpcf", PATTACH_ABSORIGIN_FOLLOW, schoolboy)
            ParticleManager:SetParticleControl(p, 0, schoolboy:GetAbsOrigin())
            ParticleManager:ReleaseParticleIndex(p)
            schoolboy:AddNewModifier(caster, self, "modifier_kill", {duration = duration})
            schoolboy:AddNewModifier(caster, self, "modifier_overvodka_creep", {})
            if has_armor_facet then
                schoolboy:AddNewModifier(caster, self, "modifier_drake_q_facet", {})
            end
            if has_phased_talent then
                schoolboy:AddNewModifier(caster, self, "modifier_phased", {})
            end
        end
    end
end

modifier_drake_q_facet = class({})

function modifier_drake_q_facet:IsHidden() return true end
function modifier_drake_q_facet:IsPurgable() return false end

function modifier_drake_q_facet:OnCreated()
    if not IsServer() then return end
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        self.armor_decrease_duration = ability:GetSpecialValueFor("armor_decrease_duration")
        self.max_stacks = ability:GetSpecialValueFor("armor_decrease_max") * 2
    else
        self.armor_decrease_duration = 0
        self.max_stacks = 0
    end
end

function modifier_drake_q_facet:OnRefresh()
    self:OnCreated()
end

function modifier_drake_q_facet:DeclareFunctions()
    return { MODIFIER_EVENT_ON_ATTACK_LANDED }
end

function modifier_drake_q_facet:OnAttackLanded(params)
    if not IsServer() then return end
    if params.target and not params.target.IsBuilding then return end -- an item on the ground
    if not params then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() or params.attacker ~= parent then return end
    local target = params.target
    if not target or target:IsNull() or not target:IsAlive() then return end
    if target:IsBuilding() then return end

    local ability = self:GetAbility()
    if ability and ability:IsNull() then ability = nil end
    local base_duration = self.armor_decrease_duration or 0
    local max_stacks = self.max_stacks or 0
    if ability then
        base_duration = ability:GetSpecialValueFor("armor_decrease_duration")
        max_stacks = ability:GetSpecialValueFor("armor_decrease_max") * 2
    end
    if base_duration <= 0 then return end

    local duration = base_duration * (1 - target:GetStatusResistance())
    if duration <= 0 then return end

    local debuff = target:FindModifierByName("modifier_drake_q_facet_debuff")
    if debuff and not debuff:IsNull() then
        debuff.max_stacks = max_stacks
        debuff:ForceRefresh()
        debuff:SetDuration(duration, true)
    else
        target:AddNewModifier(parent, ability, "modifier_drake_q_facet_debuff", {duration = duration, max_stacks = max_stacks})
    end
end

modifier_drake_q_facet_debuff = class({})

function modifier_drake_q_facet_debuff:IsHidden() return false end
function modifier_drake_q_facet_debuff:IsPurgable() return true end
function modifier_drake_q_facet_debuff:IsDebuff() return true end

function modifier_drake_q_facet_debuff:OnCreated(kv)
    if not IsServer() then return end
    local ability = self:GetAbility()
    if kv and kv.max_stacks then
        self.max_stacks = kv.max_stacks
    elseif ability and not ability:IsNull() then
        self.max_stacks = ability:GetSpecialValueFor("armor_decrease_max") * 2
    else
        self.max_stacks = 10
    end
    self:SetStackCount(1)
end

function modifier_drake_q_facet_debuff:OnRefresh(kv)
    if not IsServer() then return end
    local ability = self:GetAbility()
    if kv and kv.max_stacks then
        self.max_stacks = kv.max_stacks
    elseif ability and not ability:IsNull() then
        self.max_stacks = ability:GetSpecialValueFor("armor_decrease_max") * 2
    end
    if self:GetStackCount() < (self.max_stacks or 10) then
        self:IncrementStackCount()
    end
end

function modifier_drake_q_facet_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_drake_q_facet_debuff:GetModifierPhysicalArmorBonus()
    return -self:GetStackCount() / 2
end