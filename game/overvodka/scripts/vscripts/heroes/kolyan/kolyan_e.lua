kolyan_e = class({})
LinkLuaModifier( "modifier_kolyan_e", "heroes/kolyan/kolyan_e", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_kolyan_e_debuff", "heroes/kolyan/kolyan_e", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_kolyan_e_stack", "heroes/kolyan/kolyan_e", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_kolyan_e_abilities", "heroes/kolyan/kolyan_e", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_kolyan_e_root", "heroes/kolyan/kolyan_e", LUA_MODIFIER_MOTION_NONE )

function kolyan_e:GetIntrinsicModifierName()
	return "modifier_kolyan_e"
end

function kolyan_e:Precache(context)
	PrecacheResource("particle", "particles/econ/items/slark/slark_ti6_blade/slark_ti6_blade_essence_shift_gold.vpcf", context)
	PrecacheResource("particle", "particles/heroes/kolyan/kolyan_e_root_debuff.vpcf", context)
	PrecacheResource("soundfile", "soundevents/heroes/kolyan_sounds.vsndevts", context)
end

modifier_kolyan_e = class({})

function modifier_kolyan_e:IsHidden() return (self:GetStackCount() == 0) end
function modifier_kolyan_e:IsDebuff() return false end
function modifier_kolyan_e:IsPurgable() return false end

function modifier_kolyan_e:UpdateValues()
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		self.all_gain = ability:GetSpecialValueFor( "all_gain" )
		self.duration = ability:GetSpecialValueFor( "duration" )
	else
		self.all_gain = self.all_gain or 0
		self.duration = self.duration or 0
	end
end

function modifier_kolyan_e:OnCreated( kv )
	self:UpdateValues()
end

function modifier_kolyan_e:OnRefresh( kv )
	self:UpdateValues()
end

function modifier_kolyan_e:OnDestroy( kv )
end

function modifier_kolyan_e:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
	}
	return funcs
end

function modifier_kolyan_e:GetModifierProcAttack_Feedback( params )
	if not IsServer() then return end
	if IsServer() and params.target and not params.target.IsBuilding then return end -- an item on the ground
	local parent = self:GetParent()
	local ability = self:GetAbility()
	if not parent or parent:IsNull() or not ability or ability:IsNull() then return end
	if parent:PassivesDisabled() or parent:IsIllusion() then return end
	local target = params.target
	if not target or target:IsNull() then return end
	if target:GetTeamNumber() == parent:GetTeamNumber() then return end
	if (not target:IsHero()) or target:IsIllusion() then
		return
	end
	self:UpdateValues()
	target:AddNewModifier(parent, ability, "modifier_kolyan_e_debuff", { stack_duration = self.duration })
    local random_chance = RandomInt(1, 100)
    if random_chance <= ability:GetSpecialValueFor("swap_chance") and not target:HasModifier("modifier_kolyan_e_abilities") then
        local sr_mult = math.max(0, 1 - target:GetStatusResistance())
        local swap_dur = ability:GetSpecialValueFor("swap_duration") * sr_mult
        local root_dur = ability:GetSpecialValueFor("root_duration") * sr_mult
        if swap_dur > 0 then
            target:AddNewModifier(parent, ability, "modifier_kolyan_e_abilities", { duration = swap_dur })
        end
        if root_dur > 0 then
            target:AddNewModifier(parent, ability, "modifier_kolyan_e_root", { duration = root_dur })
        end
        EmitSoundOn("kolyan_e_"..RandomInt(1,2), parent)
    end
	self:AddStack( self.duration )
	self:PlayEffects( target )
end

function modifier_kolyan_e:GetModifierBonusStats_Strength()
    return self:GetStackCount() * (self.all_gain or 0)
end

function modifier_kolyan_e:GetModifierBonusStats_Agility()
	return self:GetStackCount() * (self.all_gain or 0)
end

function modifier_kolyan_e:GetModifierBonusStats_Intellect()
    return self:GetStackCount() * (self.all_gain or 0)
end

function modifier_kolyan_e:AddStack( duration )
	if not IsServer() then return end
	local parent = self:GetParent()
	local ability = self:GetAbility()
	if not parent or parent:IsNull() then return end
	local stack_duration = self.duration or tonumber(duration) or 0
	if stack_duration <= 0 then return end
	local mod = parent:AddNewModifier(
		parent,
		ability,
		"modifier_kolyan_e_stack",
		{
			duration = stack_duration,
		}
	)
	if mod and not mod:IsNull() then
		mod.modifier = self
		self:IncrementStackCount()
	end
end

function modifier_kolyan_e:RemoveStack()
	if self:GetStackCount() > 0 then
		self:DecrementStackCount()
	end
end

function modifier_kolyan_e:PlayEffects( target )
	local parent = self:GetParent()
	if not parent or parent:IsNull() or not target or target:IsNull() then return end
	local particle_cast = "particles/econ/items/slark/slark_ti6_blade/slark_ti6_blade_essence_shift_gold.vpcf"
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_ABSORIGIN_FOLLOW, target )
	ParticleManager:SetParticleControl( effect_cast, 1, parent:GetOrigin() + Vector( 0, 0, 64 ) )
	ParticleManager:ReleaseParticleIndex( effect_cast )
end

modifier_kolyan_e_debuff = class({})

function modifier_kolyan_e_debuff:IsHidden() return false end
function modifier_kolyan_e_debuff:IsDebuff() return true end
function modifier_kolyan_e_debuff:IsPurgable() return false end

function modifier_kolyan_e_debuff:UpdateValues( kv )
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		self.int_loss = ability:GetSpecialValueFor( "int_loss" )
	else
		self.int_loss = self.int_loss or 0
	end
	if kv and kv.stack_duration then
		self.duration = tonumber(kv.stack_duration) or 0
	elseif ability and not ability:IsNull() then
		self.duration = ability:GetSpecialValueFor( "duration" )
	else
		self.duration = self.duration or 0
	end
end

function modifier_kolyan_e_debuff:OnCreated( kv )
	self:UpdateValues( kv )

	if IsServer() then
		self:AddStack( self.duration )
		if self:GetStackCount() <= 0 then
			self:Destroy()
		end
	end
end

function modifier_kolyan_e_debuff:OnRefresh( kv )
	self:UpdateValues( kv )

	if IsServer() then
		self:AddStack( self.duration )
	end
end

function modifier_kolyan_e_debuff:OnDestroy( kv )
end

function modifier_kolyan_e_debuff:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
	}
	return funcs
end

function modifier_kolyan_e_debuff:GetModifierBonusStats_Intellect()
	return self:GetStackCount() * -(self.int_loss or 0)
end

function modifier_kolyan_e_debuff:AddStack( duration )
	if not IsServer() then return end
	local parent = self:GetParent()
	local ability = self:GetAbility()
	if not parent or parent:IsNull() then return end
	local stack_duration = tonumber(duration) or self.duration or 0
	if stack_duration <= 0 then return end
	local mod = parent:AddNewModifier(
		parent,
		ability,
		"modifier_kolyan_e_stack",
		{
			duration = stack_duration,
		}
	)
	if mod and not mod:IsNull() then
		mod.modifier = self
		self:IncrementStackCount()
	end
end

function modifier_kolyan_e_debuff:RemoveStack()
	if self:GetStackCount() > 0 then
		self:DecrementStackCount()
	end

	if self:GetStackCount() <= 0 then
		self:Destroy()
	end
end

modifier_kolyan_e_stack = class({})

function modifier_kolyan_e_stack:IsHidden() return true end
function modifier_kolyan_e_stack:IsPurgable() return false end
function modifier_kolyan_e_stack:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_kolyan_e_stack:OnCreated( kv )
end

function modifier_kolyan_e_stack:OnRemoved()
	if IsServer() then
		if self.modifier and not self.modifier:IsNull() then
			self.modifier:RemoveStack()
		end
	end
end

modifier_kolyan_e_abilities = class({})
function modifier_kolyan_e_abilities:IsHidden() return false end
function modifier_kolyan_e_abilities:IsPurgable() return false end

function modifier_kolyan_e_abilities:OnCreated( kv )
    local ability = self:GetAbility()
    self.slow = (ability and not ability:IsNull()) and ability:GetSpecialValueFor("slow") or 0
    if IsServer() then
        self.swapped = false
        local target = self:GetParent()
        if not target or target:IsNull() then return end
        local possible_values = {0, 1, 2, 5}
        local valid_slots = {}
        for _, idx in ipairs(possible_values) do
            local ab = target:GetAbilityByIndex(idx)
            if ab and not ab:IsNull() and not ab:IsHidden() and ab:GetAbilityName() ~= "generic_hidden" then
                valid_slots[#valid_slots + 1] = idx
            end
        end
        if #valid_slots < 2 then return end

        local pick1 = RandomInt(1, #valid_slots)
        self.abil1 = valid_slots[pick1]
        table.remove(valid_slots, pick1)
        local pick2 = RandomInt(1, #valid_slots)
        self.abil2 = valid_slots[pick2]

        local target_ability_1 = target:GetAbilityByIndex(self.abil1)
        local target_ability_2 = target:GetAbilityByIndex(self.abil2)
        if not target_ability_1 or target_ability_1:IsNull() or not target_ability_2 or target_ability_2:IsNull() then
            return
        end
        self.abil1_name = target_ability_1:GetAbilityName()
        self.abil2_name = target_ability_2:GetAbilityName()
        if self.abil1_name == self.abil2_name then return end

        target:SwapAbilities(
            self.abil1_name,
            self.abil2_name,
            true, true
        )
        self.swapped = true
    end
end

function modifier_kolyan_e_abilities:OnRefresh( kv )
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        self.slow = ability:GetSpecialValueFor("slow")
    end
end

function modifier_kolyan_e_abilities:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
    }
end

function modifier_kolyan_e_abilities:GetModifierMoveSpeedBonus_Percentage()
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        return ability:GetSpecialValueFor("slow")
    end
    return self.slow or 0
end

function modifier_kolyan_e_abilities:OnDestroy()
    if IsServer() then
        if not self.swapped then return end
        self.swapped = false
        local target = self:GetParent()
        if not target or target:IsNull() then return end

        local ab1 = self.abil1_name and target:FindAbilityByName(self.abil1_name) or nil
        local ab2 = self.abil2_name and target:FindAbilityByName(self.abil2_name) or nil
        if ab1 and not ab1:IsNull() and ab2 and not ab2:IsNull() then
            target:SwapAbilities(
                self.abil1_name,
                self.abil2_name,
                not ab1:IsHidden(),
                not ab2:IsHidden()
            )
            return
        end

        if self.abil1 and self.abil2 then
            local target_ability_1 = target:GetAbilityByIndex(self.abil1)
            local target_ability_2 = target:GetAbilityByIndex(self.abil2)
            if target_ability_1 and not target_ability_1:IsNull() and target_ability_2 and not target_ability_2:IsNull() then
                local name1 = target_ability_1:GetAbilityName()
                local name2 = target_ability_2:GetAbilityName()
                if name1 ~= name2 and name1 ~= "generic_hidden" and name2 ~= "generic_hidden" then
                    target:SwapAbilities(
                        name1,
                        name2,
                        not target_ability_1:IsHidden(),
                        not target_ability_2:IsHidden()
                    )
                end
            end
        end
    end
end

modifier_kolyan_e_root = class({})

function modifier_kolyan_e_root:IsHidden() return false end
function modifier_kolyan_e_root:IsDebuff() return true end
function modifier_kolyan_e_root:IsPurgable() return true end

function modifier_kolyan_e_root:CheckState()
	return {
		[MODIFIER_STATE_ROOTED] = true,
	}
end

function modifier_kolyan_e_root:GetEffectName()
	return "particles/heroes/kolyan/kolyan_e_root_debuff.vpcf"
end

function modifier_kolyan_e_root:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end