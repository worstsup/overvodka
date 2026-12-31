ebanko_w = class({})
LinkLuaModifier( "modifier_ebanko_w", "heroes/ebanko/ebanko_w", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ebanko_w_slow", "heroes/ebanko/ebanko_w", LUA_MODIFIER_MOTION_NONE )

function ebanko_w:GetIntrinsicModifierName()
	return "modifier_ebanko_w"
end

function ebanko_w:Precache( context )
	PrecacheResource( "soundfile", "soundevents/heroes/ebanko_sounds.vsndevts", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_tusk/tusk_walruspunch_tgt.vpcf", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_tusk/tusk_walruspunch_start.vpcf", context )
end

function ebanko_w:OnSpellStart()
	if not IsServer() then return end
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	if not caster or caster:IsNull() or not target or target:IsNull() or not target:IsAlive() then return end
	if target:TriggerSpellAbsorb( self ) then
		return
	end
	local duration = self:GetSpecialValueFor( "dur" )
	local slow_duration = self:GetSpecialValueFor( "slow_duration" )
	local damage = self:GetSpecialValueFor( "damage" )
	local stack = self:GetSpecialValueFor("stack")
	local kills = caster.GetKills and caster:GetKills() or 0
	damage = damage + kills * stack
	local damageTable = {
		victim = target,
		attacker = caster,
		damage = damage,
		damage_type = self:GetAbilityDamageType(),
		ability = self, 
	}
	if not target:IsDebuffImmune() and not target:IsMagicImmune() then
		local knockback = target:AddNewModifier(
			caster,
			self,
			"modifier_knockback",
			{
				center_x = 0,
				center_y = 0,
				center_z = 0,
				duration = duration,
				knockback_duration = duration,
				knockback_distance = 0,
				knockback_height = 300
			}
		)
		target:AddNewModifier(caster, self, "modifier_generic_stunned_lua", { duration = duration })
		target:AddNewModifier(caster, self, "modifier_ebanko_w_slow", { duration = slow_duration * (1 - target:GetStatusResistance()) })
	end
	self:PlayEffects( target )
	ApplyDamage( damageTable )

end

function ebanko_w:PlayEffects( target )
	if not target or target:IsNull() then return end
	local particle_cast = "particles/units/heroes/hero_tusk/tusk_walruspunch_start.vpcf"
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_ABSORIGIN_FOLLOW, target )
	ParticleManager:ReleaseParticleIndex( effect_cast )
	EmitSoundOn( "fof", target )
	EmitSoundOn( "ya_tebya", target )
end

modifier_ebanko_w_slow = class({})

function modifier_ebanko_w_slow:IsHidden()
	return false
end
function modifier_ebanko_w_slow:IsDebuff()
	return true
end
function modifier_ebanko_w_slow:IsPurgable()
	return true
end
function modifier_ebanko_w_slow:OnCreated()
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		self.slow = ability:GetSpecialValueFor("slow")
	else
		self.slow = self.slow or 0
	end
end
function modifier_ebanko_w_slow:OnRefresh()
	self:OnCreated()
end
function modifier_ebanko_w_slow:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
	return funcs
end
function modifier_ebanko_w_slow:GetModifierMoveSpeedBonus_Percentage()
	return -(self.slow or 0)
end

function modifier_ebanko_w_slow:GetEffectName()
	return "particles/units/heroes/hero_tusk/tusk_walruspunch_tgt.vpcf"
end

function modifier_ebanko_w_slow:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

modifier_ebanko_w = class({})
function modifier_ebanko_w:IsHidden()
	return true
end

function modifier_ebanko_w:IsDebuff()
	return false
end

function modifier_ebanko_w:IsPurgable()
	return false
end

function modifier_ebanko_w:OnCreated( kv )
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	if not IsServer() then return end
	if not self.pseudoseed then
		self.pseudoseed = RandomInt( 1, 100 )
	end
	self.chance = (self.ability and not self.ability:IsNull()) and self.ability:GetSpecialValueFor( "chance" ) or 0
end

function modifier_ebanko_w:OnRefresh( kv )
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	if not IsServer() then return end
	self.chance = (self.ability and not self.ability:IsNull()) and self.ability:GetSpecialValueFor( "chance" ) or 0
end

function modifier_ebanko_w:OnRemoved()
end

function modifier_ebanko_w:OnDestroy()
end

function modifier_ebanko_w:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
	}
	return funcs
end

function modifier_ebanko_w:GetModifierProcAttack_Feedback( params )
	if not IsServer() then return end
	if IsServer() and params.target and not params.target.IsBuilding then return end -- an item on the ground
	if not params or not params.target or params.target:IsNull() then return end
	local parent = self:GetParent()
	local ability = self:GetAbility()
	if not parent or parent:IsNull() or not ability or ability:IsNull() or ability:GetLevel() <= 0 then return end
	if parent:PassivesDisabled() then return end
	if parent:IsIllusion() then return end
	local chance = ability:GetSpecialValueFor( "chance" )
	if chance <= 0 then return end
	local filter = UnitFilter(
		params.target,
		DOTA_UNIT_TARGET_TEAM_ENEMY,
		DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
		parent:GetTeamNumber()
	)
	if filter~=UF_SUCCESS then return end
	if not RollPseudoRandomPercentage( chance, self.pseudoseed, parent ) then return end
	self:Bash( params.target)
end

function modifier_ebanko_w:Bash(target)
	if not target or target:IsNull() or not target:IsAlive() then return end
	local parent = self:GetParent()
	local ability = self:GetAbility()
	if not parent or parent:IsNull() or not ability or ability:IsNull() then return end
	if target:TriggerSpellAbsorb( ability ) then
		return
	end
	local damage = ability:GetSpecialValueFor( "damage" )
	local duration = ability:GetSpecialValueFor( "dur" )
	local slow_duration = ability:GetSpecialValueFor( "slow_duration" )
	local stack = ability:GetSpecialValueFor( "stack" )
	local kills = parent.GetKills and parent:GetKills() or 0
	local dmg = damage + kills * stack
	local damageTable = {
		victim = target,
		attacker = parent,
		damage = dmg,
		damage_type = ability:GetAbilityDamageType(),
		ability = ability, 
	}
	if not target:IsDebuffImmune() and not target:IsMagicImmune() then
		local knockback = target:AddNewModifier(
			parent,
			ability,
			"modifier_knockback",
			{
				center_x = 0,
				center_y = 0,
				center_z = 0,
				duration = duration,
				knockback_duration = duration,
				knockback_distance = 0,
				knockback_height = 300
			}
		)
		target:AddNewModifier(parent, ability, "modifier_generic_stunned_lua", { duration = duration })
		target:AddNewModifier(parent, ability, "modifier_ebanko_w_slow", { duration = slow_duration * (1 - target:GetStatusResistance()) })
	end
	self:PlayEffects( target )
	ApplyDamage( damageTable )
end

function modifier_ebanko_w:PlayEffects( target )
	if not target or target:IsNull() then return end
	local particle_cast = "particles/units/heroes/hero_tusk/tusk_walruspunch_start.vpcf"
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_ABSORIGIN_FOLLOW, target )
	ParticleManager:ReleaseParticleIndex( effect_cast )
	EmitSoundOn( "fof", target )
	EmitSoundOn( "ya_tebya", target )
end