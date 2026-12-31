modifier_golovach_r = class({})

function modifier_golovach_r:IsHidden() return false end
function modifier_golovach_r:IsDebuff() return false end
function modifier_golovach_r:IsPurgable() return false end

function modifier_golovach_r:OnCreated()
	self.parent = self:GetParent()
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		self.bonus_ms = ability:GetSpecialValueFor( "bonus_movespeed" )
		self.cleave_percent = ability:GetSpecialValueFor( "cleave_percent" )
		self.cleave_radius = ability:GetSpecialValueFor( "cleave_radius" )
	else
		self.bonus_ms = 0
		self.cleave_percent = 0
		self.cleave_radius = 0
	end
	if not IsServer() then return end
	if not self.parent or self.parent:IsNull() then return end
	self.parent:Purge( false, true, false, false, false )
	if ability and not ability:IsNull() then
		self.parent:AddNewModifier( self.parent, ability, "modifier_golovach_r_fury", {} )
	end
	self:PlayEffects()
end

function modifier_golovach_r:OnRefresh()
	self.parent = self:GetParent()
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		self.bonus_ms = ability:GetSpecialValueFor( "bonus_movespeed" )
		self.cleave_percent = ability:GetSpecialValueFor( "cleave_percent" )
		self.cleave_radius = ability:GetSpecialValueFor( "cleave_radius" )
	end
	if not IsServer() then return end
	if not self.parent or self.parent:IsNull() then return end
	self.parent:Purge( false, true, false, false, false )
	if ability and not ability:IsNull() then
		local fury = self.parent:FindModifierByNameAndCaster( "modifier_golovach_r_fury", self.parent )
		local recovery = self.parent:FindModifierByNameAndCaster( "modifier_golovach_r_recovery", self.parent )
		if not fury and not recovery then
			self.parent:AddNewModifier( self.parent, ability, "modifier_golovach_r_fury", {} )
		end
	end
	self:PlayEffects()
end

function modifier_golovach_r:OnDestroy()
	if not IsServer() then return end
	local parent = self.parent or self:GetParent()
	if not parent or parent:IsNull() then return end
	local fury = parent:FindModifierByNameAndCaster( "modifier_golovach_r_fury", parent )
	if fury and not fury:IsNull() then
		fury:ForceDestroy()
	end

	local recovery = parent:FindModifierByNameAndCaster( "modifier_golovach_r_recovery", parent )
	if recovery and not recovery:IsNull() then
		recovery:ForceDestroy()
	end
end

function modifier_golovach_r:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
	}
end

function modifier_golovach_r:OnAttackLanded(params)
	if not IsServer() then return end
	if params.target and not params.target.IsBuilding then return end -- an item on the ground
	if not params or not params.attacker or params.attacker:IsNull() or not params.target or params.target:IsNull() then return end
	local parent = self:GetParent()
	if not parent or parent:IsNull() or params.attacker ~= parent then return end
	if params.target:IsBuilding() or params.target:IsOther() or params.target:GetTeamNumber() == parent:GetTeamNumber() then return end
	local ability = self:GetAbility()
	local cleave_damage = self.cleave_percent or 0
	local cleave_radius = self.cleave_radius or 0
	if ability and not ability:IsNull() then
		cleave_damage = ability:GetSpecialValueFor("cleave_percent")
		cleave_radius = ability:GetSpecialValueFor("cleave_radius")
	else
		ability = nil
	end
	if not params.attacker:IsRangedAttacker() and cleave_damage > 0 and cleave_radius > 0 and params.damage and params.damage > 0 then
		local cleaveDamage = ( cleave_damage * params.damage ) / 100.0
		DoCleaveAttack( parent, params.target, ability, cleaveDamage, cleave_radius, cleave_radius, cleave_radius, "particles/econ/items/sven/sven_ti7_sword/sven_ti7_sword_spell_great_cleave_gods_strength.vpcf" )
	end
end

function modifier_golovach_r:GetModifierMoveSpeedBonus_Percentage()
	return self.bonus_ms or 0
end

function modifier_golovach_r:PlayEffects()
	local parent = self:GetParent()
	if not parent or parent:IsNull() then return end
	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_marci/marci_unleash_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent )
	ParticleManager:ReleaseParticleIndex( effect_cast )
	EmitSoundOn( "golovach_r", parent )
end