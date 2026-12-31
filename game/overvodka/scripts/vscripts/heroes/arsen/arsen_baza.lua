arsen_baza = class({})

function arsen_baza:Precache(context)
	PrecacheResource("soundfile", "soundevents/heroes/arsen_sounds.vsndevts", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_doombringer.vsndevts", context)
	PrecacheResource("particle", "particles/units/heroes/hero_doom_bringer/doom_infernal_blade.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_doom_bringer/doom_infernal_blade_impact.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_doom_bringer/doom_infernal_blade_debuff.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/vengeful/vengeful_arcana/vengeful_arcana_nether_swap_v3_explosion.vpcf", context)
end


LinkLuaModifier( "modifier_arsen_baza", "heroes/arsen/modifier_arsen_baza", LUA_MODIFIER_MOTION_NONE )

function arsen_baza:GetIntrinsicModifierName()
	return "modifier_generic_orb_effect_lua"
end

function arsen_baza:GetCastRange(vLocation, hTarget)
	local caster = self:GetCaster()
	if not caster or caster:IsNull() then return 0 end
	return caster:Script_GetAttackRange()
end

function arsen_baza:OnOrbImpact( params )
	if not IsServer() then return end
	local caster = self:GetCaster()
	local target = params and params.target
	if target and not target.IsBuilding then return end -- an item on the ground
	if not caster or caster:IsNull() or not target or target:IsNull() or not target:IsAlive() then return end
	if target:IsBuilding() or target:IsOther() or target:IsMagicImmune() then return end

	local duration = self:GetSpecialValueFor( "burn_duration" )
	local bash = self:GetSpecialValueFor( "ministun_duration" )
	local break_duration = self:GetSpecialValueFor( "break_duration" )
	if duration > 0 then
		target:AddNewModifier(caster, self, "modifier_arsen_baza", { duration = duration })
	end
	if bash > 0 and not target:IsNull() and target:IsAlive() then
		target:AddNewModifier(caster, self, "modifier_generic_stunned_lua", { duration = bash })
	end
	if break_duration > 0 and not target:IsNull() and target:IsAlive() then
		target:AddNewModifier(caster, self, "modifier_silver_edge_debuff", { duration = break_duration })
	end
end