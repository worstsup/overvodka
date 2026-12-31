azazin_innate = class({})
LinkLuaModifier( "modifier_azazin_innate", "heroes/azazin/azazin_innate", LUA_MODIFIER_MOTION_NONE )

function azazin_innate:Precache( context )
    PrecacheResource( "particle", "particles/econ/items/antimage/antimage_weapon_basher_ti5/am_manaburn_basher_ti_5.vpcf", context )
end

function azazin_innate:GetIntrinsicModifierName()
	return "modifier_azazin_innate"
end

modifier_azazin_innate = class({})

function modifier_azazin_innate:IsHidden() return true end
function modifier_azazin_innate:IsPurgable() return false end

function modifier_azazin_innate:OnCreated( kv )
	self:UpdateValues()
end

function modifier_azazin_innate:OnRefresh( kv )
	self:UpdateValues()
end

function modifier_azazin_innate:UpdateValues()
	local ability = self:GetAbility()
	if not ability or ability:IsNull() then return end
	self.mana_break = ability:GetSpecialValueFor( "mana_per_hit" )
	self.mana_damage_pct = ability:GetSpecialValueFor( "damage_per_burn" )
end

function modifier_azazin_innate:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL,
	}
end

function modifier_azazin_innate:GetModifierProcAttack_BonusDamage_Physical( params )
	if not IsServer() then return end
	if IsServer() and params.target and not params.target.IsBuilding then return end -- an item on the ground
	local parent = self:GetParent()
	if not parent or parent:IsNull() or parent:PassivesDisabled() then return end
	local target = params.target
	if not target or target:IsNull() or not target:IsAlive() then return end
	local ability = self:GetAbility()
	if not ability or ability:IsNull() then return end

	local result = UnitFilter(
		target,
		DOTA_UNIT_TARGET_TEAM_ENEMY,
		DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_CREEP,
		DOTA_UNIT_TARGET_FLAG_MANA_ONLY,
		parent:GetTeamNumber()
	)
	if result == UF_SUCCESS then
		local mana_break = ability:GetSpecialValueFor( "mana_per_hit" )
		local mana_damage_pct = ability:GetSpecialValueFor( "damage_per_burn" )
		local mana_burn = math.min( target:GetMana(), mana_break )
		if mana_burn <= 0 then return end
		target:Script_ReduceMana( mana_burn, ability )
		self:PlayEffects( target )
		return mana_burn * mana_damage_pct
	end
end

function modifier_azazin_innate:PlayEffects( target )
	if not target or target:IsNull() then return end
	local particle_cast = "particles/econ/items/antimage/antimage_weapon_basher_ti5/am_manaburn_basher_ti_5.vpcf"
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_ABSORIGIN, target )
	ParticleManager:ReleaseParticleIndex( effect_cast )
end