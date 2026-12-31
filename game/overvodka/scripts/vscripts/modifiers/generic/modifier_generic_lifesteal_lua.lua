modifier_generic_lifesteal_lua = class({})

function modifier_generic_lifesteal_lua:IsHidden() return false end
function modifier_generic_lifesteal_lua:IsDebuff() return false end
function modifier_generic_lifesteal_lua:IsPurgable() return true end
 function modifier_generic_lifesteal_lua:ShouldUseOverheadOffset() return true end
 
function modifier_generic_lifesteal_lua:OnCreated()
	self.caster = self:GetCaster()
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	self.lifesteal_pct = (self.ability and not self.ability:IsNull()) and self.ability:GetSpecialValueFor( "lifesteal_pct" ) or 0
	self.lifesteal = self.lifesteal_pct / 100
	if not IsServer() then return end
	self:PlayEffects1()
end

function modifier_generic_lifesteal_lua:OnRefresh()
	self.caster = self:GetCaster()
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	if self.ability and not self.ability:IsNull() then
		self.lifesteal_pct = self.ability:GetSpecialValueFor( "lifesteal_pct" )
		self.lifesteal = self.lifesteal_pct / 100
	end
end

function modifier_generic_lifesteal_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_PROPERTY_TOOLTIP,
	}
end

function modifier_generic_lifesteal_lua:GetModifierProcAttack_Feedback( params )
	if not IsServer() then return end
	if IsServer() and params.target and not params.target.IsBuilding then return end -- an item on the ground
	if not params or not params.target or params.target:IsNull() then return end
	if not self.parent or self.parent:IsNull() then return end
	if params.target:GetTeamNumber()==self.parent:GetTeamNumber() then return end
	if params.target:IsBuilding() or params.target:IsOther() then return end
	self.attack_record = params.record
end

function modifier_generic_lifesteal_lua:OnTakeDamage( params )
	if not IsServer() then return end
	if not params or self.attack_record ~= params.record then return end
	if not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end
	if not params.unit or params.unit:IsNull() then return end
	local heal = (params.damage or 0) * (self.lifesteal or 0)
	if heal <= 0 then return end
	if params.unit:IsCreep() then
		heal = heal * 0.6
	end
	local ability = (self.ability and not self.ability:IsNull()) and self.ability or nil
	self.parent:HealWithParams(heal, ability, true, true, self.parent, false)
	self:PlayEffects2()
end

function modifier_generic_lifesteal_lua:OnTooltip()
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		return ability:GetSpecialValueFor( "lifesteal_pct" )
	end
	return self.lifesteal_pct or 0
end

function modifier_generic_lifesteal_lua:GetStatusEffectName()
	return "particles/status_fx/status_effect_marci_sidekick.vpcf"
end

function modifier_generic_lifesteal_lua:StatusEffectPriority()
	return MODIFIER_PRIORITY_NORMAL
end

function modifier_generic_lifesteal_lua:PlayEffects2()
	local particle_cast = "particles/generic_gameplay/generic_lifesteal.vpcf"
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_ABSORIGIN_FOLLOW, self.parent )
	ParticleManager:ReleaseParticleIndex( effect_cast )
end

function modifier_generic_lifesteal_lua:PlayEffects1()
	local particle_cast = "particles/units/heroes/hero_marci/marci_sidekick_self_buff.vpcf"
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_OVERHEAD_FOLLOW, self.parent )
	ParticleManager:SetParticleControl( effect_cast, 1, self.parent:GetOrigin() )
	self:AddParticle(effect_cast, false, false, 1, false, true)
end