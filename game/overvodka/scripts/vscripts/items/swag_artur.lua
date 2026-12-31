LinkLuaModifier( "modifier_item_swag_artur_active", "items/swag_artur", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_swag_artur_invis", "items/swag_artur", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_swag_artur", "items/swag_artur", LUA_MODIFIER_MOTION_NONE )
-- the owner's innate decides how much of the item works: 10% at level 1, 150% at level 35
local SWAG_SCALED = {
    active_movement_speed = true,
    duration = true,
    bonus_magical_armor = true,
    barrier_block = true,
    bonus_armor = true,
    bonus_all_stats = true,
    self_movement_speed = true,
    bonus_mana = true,
    bonus_health = true,
    target_attack_speed = true,
    target_armor = true,
}

local function SwagPercent(ability)
    local owner = ability and not ability:IsNull() and ability:GetCaster()
    if not owner or owner:IsNull() then return 10 end
    local stacks = owner:GetModifierStackCount("modifier_artur_innate", owner)
    if stacks and stacks > 0 then return stacks end
    return math.floor(10 + 140 * math.min(owner:GetLevel() - 1, 34) / 34 + 0.5)
end

local function SwagBase(ability, name, level)
    return ability:GetLevelSpecialValueNoOverride(name, level or math.max(ability:GetLevel() - 1, 0))
end

local function SwagValue(ability, name)
    if not ability or ability:IsNull() then return 0 end
    local base = SwagBase(ability, name)
    if not SWAG_SCALED[name] then return base end
    return base * SwagPercent(ability) / 100
end

item_swag_artur = class({})

-- the picture gets better together with the item
function item_swag_artur:GetAbilityTextureName()
    local percent = SwagPercent(self)
    if percent >= 100 then return "swag_artur_3" end
    if percent >= 50 then return "swag_artur_2" end
    return "swag_artur_1"
end

function item_swag_artur:GetIntrinsicModifierName()
    return "modifier_item_swag_artur"
end

function item_swag_artur:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    local delay = SwagValue(self, "initial_fade_delay")
    local duration = SwagValue(self, "duration")
    Timers:CreateTimer(delay, function()
        if self:IsNull() or target:IsNull() or not target:IsAlive() then return end
        target:AddNewModifier(caster, self, "modifier_item_swag_artur_active", {duration = duration})
    end)
    local effect_cast = ParticleManager:CreateParticle("particles/swag_effect.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
    ParticleManager:SetParticleControl(effect_cast, 0, target:GetAbsOrigin())
    ParticleManager:SetParticleControl(effect_cast, 1, target:GetAbsOrigin())
    ParticleManager:SetParticleControl(effect_cast, 2, target:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(effect_cast)
    self.effect_cast = ParticleManager:CreateParticle( "particles/swag_start.vpcf", PATTACH_WORLDORIGIN, self:GetCaster() )
    ParticleManager:SetParticleControl( self.effect_cast, 0, target:GetAbsOrigin() )
    ParticleManager:ReleaseParticleIndex( self.effect_cast )
    EmitSoundOn("Item.GlimmerCape.Activate", target)
    EmitSoundOn("swag", target)
end

modifier_item_swag_artur = class({})

function modifier_item_swag_artur:IsHidden() return true end
function modifier_item_swag_artur:IsPurgable() return false end
function modifier_item_swag_artur:IsPurgeException() return false end
function modifier_item_swag_artur:GetAttributes()  return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_swag_artur:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL,
        MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL_VALUE,
    }
end

-- these two only keep the numbers in the item's tooltip true
function modifier_item_swag_artur:GetModifierOverrideAbilitySpecial(params)
    if not params or not params.ability or params.ability ~= self:GetAbility() then return 0 end
    return SWAG_SCALED[params.ability_special_value] and 1 or 0
end

function modifier_item_swag_artur:GetModifierOverrideAbilitySpecialValue(params)
    if not params or not params.ability or params.ability ~= self:GetAbility() then return end
    if not SWAG_SCALED[params.ability_special_value] then return end
    local value = SwagBase(params.ability, params.ability_special_value, params.ability_special_level) * SwagPercent(params.ability) / 100
    return math.floor(value * 10 + 0.5) / 10
end

function modifier_item_swag_artur:GetModifierMagicalResistanceBonus()
    return SwagValue(self:GetAbility(), "bonus_magical_armor")
end

function modifier_item_swag_artur:GetModifierPhysicalArmorBonus()
    return SwagValue(self:GetAbility(), "bonus_armor")
end

function modifier_item_swag_artur:GetModifierBonusStats_Strength()
    return SwagValue(self:GetAbility(), "bonus_all_stats")
end

function modifier_item_swag_artur:GetModifierBonusStats_Agility()
    return SwagValue(self:GetAbility(), "bonus_all_stats")
end

function modifier_item_swag_artur:GetModifierBonusStats_Intellect()
    return SwagValue(self:GetAbility(), "bonus_all_stats")
end

function modifier_item_swag_artur:GetModifierManaBonus()
    return SwagValue(self:GetAbility(), "bonus_mana")
end

function modifier_item_swag_artur:GetModifierHealthBonus()
    return SwagValue(self:GetAbility(), "bonus_health")
end

function modifier_item_swag_artur:GetModifierMoveSpeedBonus_Constant()
    return SwagValue(self:GetAbility(), "self_movement_speed")
end

modifier_item_swag_artur_active = class({})

function modifier_item_swag_artur_active:IsHidden() return false end
function modifier_item_swag_artur_active:IsPurgable() return true  end

function modifier_item_swag_artur_active:OnCreated()
    if not IsServer() then return end
    self.barrier_max = math.max(1, math.floor(SwagValue(self:GetAbility(), "barrier_block")))
    self.barrier_block = self.barrier_max
    self:SetHasCustomTransmitterData( true )
    self:SendBuffRefreshToClients()
    self.sec_delay = SwagValue(self:GetAbility(), "secondary_fade_delay")
    local parent = self:GetParent()
    parent:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_swag_artur_invis", {duration = self:GetDuration()})
    local particle = ParticleManager:CreateParticle("particles/swag_head.vpcf", PATTACH_OVERHEAD_FOLLOW, parent)
    ParticleManager:SetParticleControl(particle, 0, parent:GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, parent:GetAbsOrigin())
    self:AddParticle(particle, false, false, -1, false, false)
    self.shield = ParticleManager:CreateParticle("particles/swag_shield.vpcf", PATTACH_POINT_FOLLOW, parent)
    ParticleManager:SetParticleControlEnt(self.shield, 0, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
    ParticleManager:SetParticleControl(self.shield, 1, Vector(150, 150, 0))
    ParticleManager:SetParticleControl(self.shield, 4, parent:GetAbsOrigin())
    self:AddParticle(self.shield, false, false, -1, false, false)
end

function modifier_item_swag_artur_active:AddCustomTransmitterData()
    self._txData = self._txData or {}
    self._txData.barrier_max   = self.barrier_max or 0
    self._txData.barrier_block = self.barrier_block or 0
    return self._txData
end

function modifier_item_swag_artur_active:HandleCustomTransmitterData( data )
    self.barrier_max = data.barrier_max
    self.barrier_block = data.barrier_block
end

function modifier_item_swag_artur_active:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_swag_artur_active:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT,
        MODIFIER_EVENT_ON_ATTACK,
        MODIFIER_EVENT_ON_ABILITY_EXECUTED,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
    }
end

function modifier_item_swag_artur_active:GetModifierIncomingDamageConstant(params)
    if IsClient() then
		if params.report_max then
			return self.barrier_max
		else
			return self.barrier_block
		end
	end
    if params.damage >= self.barrier_block then
		self:Destroy()
        return self.barrier_block * (-1)
	else
		self.barrier_block = self.barrier_block - params.damage
        self:SendBuffRefreshToClients()
		return params.damage * (-1)
	end
end

function modifier_item_swag_artur_active:GetModifierMoveSpeedBonus_Percentage()
    return SwagValue(self:GetAbility(), "active_movement_speed")
end

function modifier_item_swag_artur_active:GetModifierAttackSpeedBonus_Constant()
    return SwagValue(self:GetAbility(), "target_attack_speed")
end

function modifier_item_swag_artur_active:GetModifierPhysicalArmorBonus()
    return SwagValue(self:GetAbility(), "target_armor")
end

function modifier_item_swag_artur_active:OnAttack(params)
	if not IsServer() then return end
	if params.attacker ~= self:GetParent() then return end
	self:BreakInvis()
end

function modifier_item_swag_artur_active:OnAbilityExecuted(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    self:BreakInvis()
end

function modifier_item_swag_artur_active:BreakInvis()
    if not self:GetParent():HasModifier("modifier_item_swag_artur_invis") then return end
    self:GetParent():RemoveModifierByName("modifier_item_swag_artur_invis")
    Timers:CreateTimer(self.sec_delay, function()
        if self:IsNull() or not self:GetAbility() then return end
        self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_swag_artur_invis", {duration = self:GetRemainingTime()})
    end)
end

modifier_item_swag_artur_invis = class({})
function modifier_item_swag_artur_invis:IsHidden() return false end
function modifier_item_swag_artur_invis:IsPurgable() return true end
function modifier_item_swag_artur_invis:CheckState()
    return {[MODIFIER_STATE_INVISIBLE] = true}
end
function modifier_item_swag_artur_invis:DeclareFunctions()
    return {MODIFIER_PROPERTY_INVISIBILITY_LEVEL}
end
function modifier_item_swag_artur_invis:GetModifierInvisibilityLevel()
    return 1
end
