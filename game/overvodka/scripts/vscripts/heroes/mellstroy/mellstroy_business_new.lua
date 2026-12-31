mellstroy_business_new = class({})

function mellstroy_business_new:Precache(context)
	PrecacheResource("particle", "particles/units/heroes/hero_bounty_hunter/bounty_hunter_jinda_slow.vpcf", context)
	PrecacheResource("soundfile", "soundevents/heroes/mellstroy_sounds.vsndevts", context)
end


LinkLuaModifier( "modifier_mellstroy_business_new", "heroes/mellstroy/modifier_mellstroy_business_new", LUA_MODIFIER_MOTION_NONE )

function mellstroy_business_new:GetIntrinsicModifierName()
	return "modifier_generic_orb_effect_lua"
end

function mellstroy_business_new:GetAbilityTextureName()
    local caster = self:GetCaster()
    if caster and not caster:IsNull() and caster.HasMellstroyArcanaSkin and caster:HasMellstroyArcanaSkin() then
        return "biznes_arcana"
    end
    return "biznes"
end

function mellstroy_business_new:GetCastRange(vLocation, hTarget)
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return 0 end
    return caster:Script_GetAttackRange()
end

function mellstroy_business_new:OnOrbImpact( params )
	if not IsServer() then return end
	if params.target and not params.target.IsBuilding then return end -- an item on the ground
	local caster = self:GetCaster()
	if not caster or caster:IsNull() or caster:PassivesDisabled() then return end
	if not params or not params.target or params.target:IsNull() or not params.target:IsAlive() then return end
	local duration = self:GetSpecialValueFor( "duration" )
	local gold_cost = self:GetSpecialValueFor( "gold_cost" )
	local percent = self:GetSpecialValueFor( "percent" )
	local player_id = caster:GetPlayerOwnerID()
	if not player_id or player_id < 0 or not PlayerResource:IsValidPlayerID(player_id) then
		self:EndCooldown()
		return
	end
	local gold = PlayerResource:GetGold(player_id) or 0
	local damage = gold_cost + percent * 0.01 * gold
	if gold < damage then
		self:EndCooldown()
		return
	end
	PlayerResource:SpendGold(player_id, damage, 4)
	local sound_cast = "biznes"
	EmitSoundOn( sound_cast, caster )
	if caster:HasScepter() then
		damage = damage * 1.5
	end
	ApplyDamage({attacker = caster, victim = params.target, ability = self, damage = damage, damage_type = DAMAGE_TYPE_PURE})
	if params.target and not params.target:IsNull() and params.target:IsAlive() then
		params.target:AddNewModifier(
			caster,
			self,
			"modifier_mellstroy_business_new",
			{ duration = duration }
		)
	end
end