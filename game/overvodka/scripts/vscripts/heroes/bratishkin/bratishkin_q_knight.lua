LinkLuaModifier("modifier_bratishkin_q_knight", "heroes/bratishkin/bratishkin_q_knight", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bratishkin_q_knight_upgrade", "heroes/bratishkin/bratishkin_q_knight", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bratishkin_q_base", "heroes/bratishkin/bratishkin_q_knight", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bratishkin_q_base_root", "heroes/bratishkin/bratishkin_q_knight", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bratishkin_q_base_haste", "heroes/bratishkin/bratishkin_q_knight", LUA_MODIFIER_MOTION_NONE)

local function RemoveKnightWeapon(unit)
    if not unit or unit:IsNull() then return end
    local w = unit.weapon
    unit.weapon = nil
    if w and not w:IsNull() then
        if w.AddEffects then w:AddEffects(EF_NODRAW) end
        Timers:CreateTimer(FrameTime(), function()
            if w and not w:IsNull() then UTIL_Remove(w) end
        end)
    end
end

local function SpawnKnightWeapon(unit)
    if not unit or unit:IsNull() then return nil end
    RemoveKnightWeapon(unit)
    local weapon = SpawnEntityFromTableSynchronous("prop_dynamic", {model = "models/items/sven/weapon_ruling_sword.vmdl"})
    if weapon and not weapon:IsNull() then
        weapon:FollowEntityMerge(unit, "attach_sword")
        unit.weapon = weapon
        return weapon
    end
    return nil
end

bratishkin_q_knight = class({})

function bratishkin_q_knight:Precache( context )
    PrecacheResource( "particle", "particles/units/heroes/hero_dragon_knight/dragon_knight_transform_red.vpcf", context )
    PrecacheResource( "particle", "particles/econ/items/dark_willow/dark_willow_chakram_immortal/dark_willow_chakram_immortal_bramble_root.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_sven/sven_spell_great_cleave_crit.vpcf", context )
    PrecacheResource( "model", "models/bratishkin/knight/base.vmdl", context )
	PrecacheResource( "model", "models/items/sven/weapon_ruling_sword.vmdl", context )
    PrecacheResource("soundfile", "soundevents/heroes/bratishkin_sounds.vsndevts", context)
end

function bratishkin_q_knight:GetIntrinsicModifierName()
    return "modifier_bratishkin_q_base"
end

function bratishkin_q_knight:GetManaCost(iLevel)
    local base_cost = self:GetSpecialValueFor("base_manacost")
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then
        return base_cost
    end
    local manacost_from_current_mana = self:GetSpecialValueFor("manacost_from_current_mana")
    return base_cost + (caster:GetMana() / 100 * manacost_from_current_mana)
end

function bratishkin_q_knight:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return end

    if not caster:HasModifier("modifier_bratishkin_q_knight_upgrade") then
        caster:AddNewModifier(caster, self, "modifier_bratishkin_q_knight_upgrade", {})
    end

    local entered_knight = false
    local modifier_bratishkin_q_knight = caster:FindModifierByName("modifier_bratishkin_q_knight")
    if modifier_bratishkin_q_knight and not modifier_bratishkin_q_knight:IsNull() then
        modifier_bratishkin_q_knight:Destroy()
    else
        caster:AddNewModifier(caster, self, "modifier_bratishkin_q_knight", {})
        entered_knight = true
    end

    caster:EmitSound("bratishkin_q_knight")
    self.sound_index = self.sound_index or 0
    if self.sound_index == 0 then
        caster:EmitSound("bratishkin_q_knight_1")
        self.sound_index = 1
    elseif self.sound_index == 1 then
        caster:EmitSound("bratishkin_q_knight_2")
        self.sound_index = 2
    else
        caster:EmitSound("bratishkin_q_knight_3")
        self.sound_index = 0
    end

    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_dragon_knight/dragon_knight_transform_red.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:ReleaseParticleIndex(particle)

    local owner_id = caster:GetPlayerOwnerID()
    local caster_name = caster:GetUnitName()
    local illusions = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        6000,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE,
        FIND_ANY_ORDER,
        false
    )

    for _, unit in pairs(illusions) do
        if unit and not unit:IsNull() and unit:IsAlive() and unit:IsIllusion() and unit:GetPlayerOwnerID() == owner_id and unit:GetUnitName() == caster_name then
            if entered_knight then
                if not unit:HasModifier("modifier_bratishkin_q_knight") then
                    unit:AddNewModifier(caster, self, "modifier_bratishkin_q_knight", {})
                end
                if not unit:HasModifier("modifier_bratishkin_q_knight_upgrade") then
                    unit:AddNewModifier(caster, self, "modifier_bratishkin_q_knight_upgrade", {})
                end
            else
                if unit:HasModifier("modifier_bratishkin_q_knight") then
                    unit:RemoveModifierByName("modifier_bratishkin_q_knight")
                end
            end
        end
    end
end

modifier_bratishkin_q_knight = class({})
function modifier_bratishkin_q_knight:IsHidden() return false end
function modifier_bratishkin_q_knight:IsPurgable() return false end
function modifier_bratishkin_q_knight:IsPurgeException() return false end
function modifier_bratishkin_q_knight:RemoveOnDeath() return false end

function modifier_bratishkin_q_knight:OnCreated()
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end

    self.abilities_list =
    {
        {"bratishkin_q_knight", "bratishkin_q_base"}
    }
    self.model = parent:GetModelName()
    if self.model == "models/bratishkin/knight/base.vmdl" and parent:GetUnitName() == "npc_dota_hero_slark" then
        self.model = "models/bratishkin/bratishkin.vmdl"
    end
    parent:SetModel("models/bratishkin/knight/base.vmdl")
    parent:SetOriginalModel("models/bratishkin/knight/base.vmdl")
    if parent:GetUnitName() == "npc_dota_hero_rubick" then
        parent:SetModelScale(1.5)
        parent:SetAttackCapability(DOTA_UNIT_CAP_MELEE_ATTACK)
    end
    self.weapon = SpawnKnightWeapon(parent)
    parent:SetPrimaryAttribute(DOTA_ATTRIBUTE_STRENGTH)
    if not parent:IsIllusion() then
        for _, info in pairs(self.abilities_list) do
            if parent:HasAbility(info[1]) and parent:HasAbility(info[2]) then
                parent:SwapAbilities(info[1], info[2], false, true)
            end
        end
        local ab_base = parent:FindAbilityByName("bratishkin_q_base")
        if ab_base and not ab_base:IsNull() then
            ab_base:UseResources(false, false, false, true)
        end
        self:StartIntervalThink(0.5)
    end
end

function modifier_bratishkin_q_knight:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    if not parent or parent:IsNull() or not caster or caster:IsNull() or not ability or ability:IsNull() then return end

    local owner_id = caster:GetPlayerOwnerID()
    local caster_name = caster:GetUnitName()
    local illusions = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        6000,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE,
        FIND_ANY_ORDER,
        false
    )

    for _, unit in pairs(illusions) do
        if unit and not unit:IsNull() and unit:IsAlive() and unit:IsIllusion() and unit:GetPlayerOwnerID() == owner_id and unit:GetUnitName() == caster_name then
            if not unit:HasModifier("modifier_bratishkin_q_knight") then
                unit:AddNewModifier(caster, ability, "modifier_bratishkin_q_knight", {})
            end
            if not unit:HasModifier("modifier_bratishkin_q_knight_upgrade") then
                unit:AddNewModifier(caster, ability, "modifier_bratishkin_q_knight_upgrade", {})
            end
        end
    end
end

function modifier_bratishkin_q_knight:DeclareFunctions()
    local funcs = {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_BASE_ATTACK_TIME_CONSTANT,
        MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
    return funcs
end

function modifier_bratishkin_q_knight:GetModifierPreAttack_BonusDamage()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return 0 end
    return ability:GetSpecialValueFor("bonus_damage_knight")
end

function modifier_bratishkin_q_knight:GetModifierPhysicalArmorBonus()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return 0 end
    return ability:GetSpecialValueFor("bonus_armor_knight")
end

function modifier_bratishkin_q_knight:OnAttackLanded(keys)
    if not IsServer() then return end
    if keys.target and not keys.target.IsBuilding then return end -- an item on the ground
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end
    if keys.attacker ~= parent then return end
    if not keys.target or keys.target:IsNull() then return end

    EmitSoundOn("bratishkin_knight_attack", keys.target)
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return end
    local cleave = ability:GetSpecialValueFor("cleave")
    if cleave > 0 and not parent:PassivesDisabled() then
        self.cleave_radius = ability:GetSpecialValueFor("cleave_radius")
        local cleave_damage = (keys.damage or 0) * cleave * 0.01
        if cleave_damage > 0 then
            DoCleaveAttack(parent, keys.target, ability, cleave_damage, self.cleave_radius, self.cleave_radius, self.cleave_radius, "particles/units/heroes/hero_sven/sven_spell_great_cleave_crit.vpcf")
        end
    end
end

function modifier_bratishkin_q_knight:GetModifierBaseAttackTimeConstant()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return nil end
    return ability:GetSpecialValueFor("bat_knight")
end

function modifier_bratishkin_q_knight:GetModifierAttackRangeBonus()
    local parent = self:GetParent()
    if parent and not parent:IsNull() and parent:GetUnitName() == "npc_dota_hero_rubick" then
        return -250
    end
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return 0 end
    return ability:GetSpecialValueFor("bonus_range_knight")
end

function modifier_bratishkin_q_knight:GetModifierMoveSpeedBonus_Percentage()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return 0 end
    return ability:GetSpecialValueFor("slow_knight")
end

function modifier_bratishkin_q_knight:OnDestroy()
    if not IsServer() then return end
    local w = self.weapon
    self.weapon = nil
    if w and not w:IsNull() then
        if w.AddEffects then w:AddEffects(EF_NODRAW) end
        Timers:CreateTimer(FrameTime(), function()
            if w and not w:IsNull() then UTIL_Remove(w) end
        end)
    end

    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end

    RemoveKnightWeapon(parent)
    if self.model and self.model ~= "" then
        parent:SetModel(self.model)
        parent:SetOriginalModel(self.model)
    end
    if parent:GetUnitName() == "npc_dota_hero_rubick" then
        parent:SetPrimaryAttribute(DOTA_ATTRIBUTE_ALL)
        parent:SetModelScale(0.75)
        parent:SetAttackCapability(DOTA_UNIT_CAP_RANGED_ATTACK)
    else
        parent:SetPrimaryAttribute(DOTA_ATTRIBUTE_AGILITY)
    end
    if not parent:IsIllusion() and self.abilities_list then
        for _, info in pairs(self.abilities_list) do
            if parent:HasAbility(info[1]) and parent:HasAbility(info[2]) then
                parent:SwapAbilities(info[2], info[1], false, true)
            end
        end
        local ab_knight = parent:FindAbilityByName("bratishkin_q_knight")
        if ab_knight and not ab_knight:IsNull() then
            ab_knight:UseResources(false, false, false, true)
        end
    end
end

modifier_bratishkin_q_knight_upgrade = class({})
function modifier_bratishkin_q_knight_upgrade:IsHidden() return true end
function modifier_bratishkin_q_knight_upgrade:IsPurgable() return false end
function modifier_bratishkin_q_knight_upgrade:IsPurgeException() return false end
function modifier_bratishkin_q_knight_upgrade:RemoveOnDeath() return false end

modifier_bratishkin_q_base = class({})
function modifier_bratishkin_q_base:IsHidden() return true end
function modifier_bratishkin_q_base:IsPurgable() return false end
function modifier_bratishkin_q_base:IsPurgeException() return false end
function modifier_bratishkin_q_base:RemoveOnDeath() return false end

function modifier_bratishkin_q_base:OnCreated()
    if not IsServer() then return end
    self.critProc = false
end

function modifier_bratishkin_q_base:DeclareFunctions()
    local funcs = {
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
    return funcs
end

function modifier_bratishkin_q_base:OnAttackLanded(params)
    if not IsServer() then return end
    if params.target and not params.target.IsBuilding then return end -- an item on the ground
    local parent = self:GetParent()
    local ability = self:GetAbility()
    if not parent or parent:IsNull() or not ability or ability:IsNull() then return end
    if ability:GetLevel() <= 0 then return end
    if params.attacker ~= parent then return end
    if parent:PassivesDisabled() or parent:IsIllusion() or parent:HasModifier("modifier_bratishkin_q_knight") then return end
    if not params.target or params.target:IsNull() or not params.target:IsAlive() then return end
	if params.target:IsWard() then return end
    if params.target:IsBuilding() then return end

    local chance = ability:GetSpecialValueFor("minibash_chance")
    if chance > 0 and RollPercentage(chance) then
		self.critProc = true
	else
		self.critProc = false
	end
	if self.critProc then
		local duration = ability:GetSpecialValueFor("root_duration")
        params.target:AddNewModifier(parent, ability, "modifier_bratishkin_q_base_root", {duration = duration})
        if ability:GetSpecialValueFor("double_attack") > 0 then
            parent:AddNewModifier(parent, ability, "modifier_bratishkin_q_base_haste", {duration = 2})
            parent:AttackNoEarlierThan(0, 100)
        end
    end
end

modifier_bratishkin_q_base_root = class({})
function modifier_bratishkin_q_base_root:IsHidden() return false end
function modifier_bratishkin_q_base_root:IsPurgable() return true end
function modifier_bratishkin_q_base_root:GetTexture()
    return "bratishkin_q_base"
end
function modifier_bratishkin_q_base_root:CheckState()
    local state = {
        [MODIFIER_STATE_ROOTED] = true
    }
    return state
end

function modifier_bratishkin_q_base_root:GetEffectName()
    return "particles/econ/items/dark_willow/dark_willow_chakram_immortal/dark_willow_chakram_immortal_bramble_root.vpcf"
end

function modifier_bratishkin_q_base_root:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

modifier_bratishkin_q_base_haste = class({})

function modifier_bratishkin_q_base_haste:IsHidden()
    return true
end

function modifier_bratishkin_q_base_haste:IsPurgable() return false end

function modifier_bratishkin_q_base_haste:DeclareFunctions()
    local decFuns =
        {
            MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
            MODIFIER_EVENT_ON_ATTACK
        }
    return decFuns
end

function modifier_bratishkin_q_base_haste:GetModifierAttackSpeedBonus_Constant()
    if IsClient() then return 0 end
    return 1000
end

function modifier_bratishkin_q_base_haste:OnAttack(params)
    if not IsServer() then return end
    if params.attacker == self:GetParent() then
        self:Destroy()
    end
end