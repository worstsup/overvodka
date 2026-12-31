LinkLuaModifier("modifier_eldzhey_e", "heroes/eldzhey/eldzhey_e", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_eldzhey_e_root", "heroes/eldzhey/eldzhey_e", LUA_MODIFIER_MOTION_NONE)

eldzhey_e = class({})

function eldzhey_e:Precache(context)
	PrecacheResource("particle", "particles/units/heroes/hero_windrunner/windrunner_windrun.vpcf", context)
	PrecacheResource("particle", "particles/compendium_2024_teleport_endcap_smoke_new.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/treant_protector/treant_ti10_immortal_head/treant_ti10_immortal_overgrowth_root_beam.vpcf", context)
	PrecacheResource("soundfile", "soundevents/heroes/eldzhey_sounds.vsndevts", context)
end

function eldzhey_e:OnSpellStart()
	if not IsServer() then return end
	local caster = self:GetCaster()
	if not caster or caster:IsNull() then return end
	EmitSoundOn("parit", caster)
	local heal = caster:FindAbilityByName("eldzhey_w")
	if Cooldowns and IsValid(heal) then
		Cooldowns:SetRemaining(heal, heal:GetCooldownTimeRemaining() + self:GetSpecialValueFor("heal_bonus_cooldown"))
	end
	caster:AddNewModifier(caster, self, "modifier_eldzhey_e", {duration = self:GetSpecialValueFor("duration")})
end

modifier_eldzhey_e = class({})

function modifier_eldzhey_e:IsPurgable() return true end
function modifier_eldzhey_e:IsHidden() return false end

function modifier_eldzhey_e:CacheValues()
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		self.bonus_as = ability:GetSpecialValueFor("bonus_as")
		self.movespeed_bonus_pct = ability:GetSpecialValueFor("movespeed_bonus_pct")
		self.bonus_damage = ability:GetSpecialValueFor("bonus_damage")
		self.chance = ability:GetSpecialValueFor("chance")
		self.root_duration = ability:GetSpecialValueFor("root_duration")
	end
end

function modifier_eldzhey_e:OnCreated()
	self:CacheValues()
	if not IsServer() then return end
	local parent = self:GetParent()
	if not parent or parent:IsNull() then return end
	local smoke_particle = ParticleManager:CreateParticle( "particles/compendium_2024_teleport_endcap_smoke_new.vpcf", PATTACH_WORLDORIGIN, nil )
	ParticleManager:SetParticleControl( smoke_particle, 0, parent:GetAbsOrigin() )
	ParticleManager:ReleaseParticleIndex( smoke_particle )
	local run_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_windrunner/windrunner_windrun.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
	self:AddParticle(run_particle, false, false, -1, false, false)
end

function modifier_eldzhey_e:OnRefresh()
	self:CacheValues()
	if not IsServer() then return end
	local parent = self:GetParent()
	if not parent or parent:IsNull() then return end
	local smoke_particle = ParticleManager:CreateParticle( "particles/compendium_2024_teleport_endcap_smoke_new.vpcf", PATTACH_WORLDORIGIN, nil )
	ParticleManager:SetParticleControl( smoke_particle, 0, parent:GetAbsOrigin() )
	ParticleManager:ReleaseParticleIndex( smoke_particle )
end

function modifier_eldzhey_e:OnDestroy()
	if not IsServer() then return end
end

function modifier_eldzhey_e:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
	}
end

function modifier_eldzhey_e:GetModifierAttackSpeedBonus_Constant()
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		return ability:GetSpecialValueFor("bonus_as")
	end
	return self.bonus_as or 0
end

function modifier_eldzhey_e:GetModifierMoveSpeedBonus_Percentage()
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		return ability:GetSpecialValueFor("movespeed_bonus_pct")
	end
	return self.movespeed_bonus_pct or 0
end

function modifier_eldzhey_e:GetModifierPreAttack_BonusDamage()
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		return ability:GetSpecialValueFor("bonus_damage")
	end
	return self.bonus_damage or 0
end

function modifier_eldzhey_e:OnAttackLanded(params)
	if not IsServer() then return end
	if params.target and not params.target.IsBuilding then return end -- an item on the ground
	local parent = self:GetParent()
	if not parent or parent:IsNull() or params.attacker ~= parent then return end
	local target = params.target
	if not target or target:IsNull() or not target:IsAlive() then return end
	if target:IsWard() or target:IsBuilding() then return end
	if parent:PassivesDisabled() or parent:IsIllusion() then return end

	local ability = self:GetAbility()
	local valid_ability = (ability and not ability:IsNull()) and ability or nil
	local chance = valid_ability and valid_ability:GetSpecialValueFor("chance") or (self.chance or 0)
	if chance <= 0 then return end

	if RollPercentage( chance ) then
		local root_duration = valid_ability and valid_ability:GetSpecialValueFor("root_duration") or (self.root_duration or 0)
		if root_duration > 0 then
			target:AddNewModifier(parent, valid_ability, "modifier_eldzhey_e_root", {duration = root_duration})
		end
	end
end

modifier_eldzhey_e_root = class({})

function modifier_eldzhey_e_root:IsDebuff() return true end
function modifier_eldzhey_e_root:IsPurgable() return true end
function modifier_eldzhey_e_root:IsHidden() return false end

function modifier_eldzhey_e_root:OnCreated()
	if not IsServer() then return end
	local parent = self:GetParent()
	if not parent or parent:IsNull() then return end
	local root_particle = ParticleManager:CreateParticle("particles/econ/items/treant_protector/treant_ti10_immortal_head/treant_ti10_immortal_overgrowth_root_beam.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
	ParticleManager:SetParticleControl( root_particle, 0, parent:GetAbsOrigin() )
	self:AddParticle(root_particle, false, false, -1, false, false)
end

function modifier_eldzhey_e_root:CheckState()
    return {
        [MODIFIER_STATE_ROOTED] = true
    }
end