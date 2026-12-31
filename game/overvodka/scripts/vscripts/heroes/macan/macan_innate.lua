macan_innate = class({})

LinkLuaModifier( "modifier_macan_innate", "heroes/macan/macan_innate", LUA_MODIFIER_MOTION_NONE )

function macan_innate:Precache( context )
	PrecacheResource( "particle", "particles/heroes/macan/macan_innate_impact.vpcf", context )
end

function macan_innate:GetIntrinsicModifierName()
	return "modifier_macan_innate"
end

macan_innate.music_heroes = {
	npc_dota_hero_invoker = true,
	npc_dota_hero_ogre_magi = true,
	npc_dota_hero_terrorblade = true,
	npc_dota_hero_ursa = true,
	npc_dota_hero_rattletrap = true,
	npc_dota_hero_kunkka = true,
	npc_dota_hero_necrolyte = true,
	npc_dota_hero_antimage = true,
	npc_dota_hero_weaver = true,
	npc_dota_hero_omniknight = true,
	npc_dota_hero_ringmaster = true,
	npc_dota_hero_slardar = true,
}


modifier_macan_innate = class({})

function modifier_macan_innate:IsHidden() return true end
function modifier_macan_innate:IsPurgable() return false end

function modifier_macan_innate:OnCreated( kv )
	local ability = self:GetAbility()
	self.crit_bonus = (ability and not ability:IsNull()) and ability:GetSpecialValueFor( "crit_bonus" ) or 140
end

function modifier_macan_innate:OnRefresh( kv )
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		self.crit_bonus = ability:GetSpecialValueFor( "crit_bonus" )
	end
end

function modifier_macan_innate:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
	}
end

function modifier_macan_innate:GetModifierPreAttack_CriticalStrike( params )
	if not IsServer() then return end
	if IsServer() and params.target and not params.target.IsBuilding then return end -- an item on the ground
	local parent = self:GetParent()
	if not parent or parent:IsNull() or parent:PassivesDisabled() then return end
	local target = params.target
	if not target or target:IsNull() then return end
	if target:GetTeamNumber() == parent:GetTeamNumber() then return end

	if macan_innate.music_heroes[target:GetUnitName()] then
		self.record = params.record
		return self.crit_bonus
	end
end

function modifier_macan_innate:GetModifierProcAttack_Feedback( params )
	if not IsServer() then return end
	if IsServer() and params.target and not params.target.IsBuilding then return end -- an item on the ground
	if self.record and params.record == self.record then
		self.record = nil
		if params.target and not params.target:IsNull() then
			self:PlayEffects( params.target )
		end
	end
end

function modifier_macan_innate:PlayEffects( target )
	local parent = self:GetParent()
	if not parent or parent:IsNull() or not target or target:IsNull() then return end

	local particle_cast = "particles/heroes/macan/macan_innate_impact.vpcf"
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_ABSORIGIN_FOLLOW, target )
	ParticleManager:SetParticleControlEnt(
		effect_cast,
		0,
		target,
		PATTACH_POINT_FOLLOW,
		"attach_hitloc",
		target:GetAbsOrigin(),
		true
	)
	local dir = parent:GetAbsOrigin() - target:GetAbsOrigin()
	dir.z = 0
	if dir:Length2D() < 0.01 then
		dir = -parent:GetForwardVector()
	else
		dir = dir:Normalized()
	end
	ParticleManager:SetParticleControlForward( effect_cast, 1, dir )
	ParticleManager:ReleaseParticleIndex( effect_cast )
end