zolo_stopapupa = class({})

function zolo_stopapupa:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/zolo_sounds.vsndevts", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_doombringer.vsndevts", context)
    PrecacheResource("particle", "particles/econ/items/abaddon/abaddon_alliance/abaddon_aphotic_shield_alliance_explosion.vpcf", context)
end
LinkLuaModifier( "modifier_zolo_stopapupa", "heroes/zolo/zolo_stopapupa", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_zolo_slow", "heroes/zolo/zolo_stopapupa", LUA_MODIFIER_MOTION_NONE )

function zolo_stopapupa:GetIntrinsicModifierName()
	return "modifier_generic_orb_effect_lua"
end

function zolo_stopapupa:GetCastRange(vLocation, hTarget)
	local caster = self:GetCaster()
	if not caster or caster:IsNull() then
		return self.BaseClass.GetCastRange(self, vLocation, hTarget)
	end
	return caster:Script_GetAttackRange()
end

function zolo_stopapupa:OnOrbImpact( params )
	if not IsServer() then return end
	local caster = self:GetCaster()
	local target = params and params.target
	if target and not target.IsBuilding then return end -- an item on the ground
	if not caster or caster:IsNull() or not target or target:IsNull() then return end
	local duration = self:GetSpecialValueFor( "armor_duration" )
	local bash = self:GetSpecialValueFor( "ministun_duration" )
	local chance = self:GetSpecialValueFor( "chance" )
	local str = caster.GetStrength and caster:GetStrength() or 0
	local damage = self:GetSpecialValueFor( "str_damage" ) * str * 0.01
	local random_chance = RandomInt(1, 100)
	if random_chance < chance then
		caster:ModifyGold(300, false, 0)
		SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD, caster, 300, nil)
	end
	self:PlayEffects(target)
	if damage > 0 then
		ApplyDamage({victim = target, attacker = caster, damage = damage, damage_type = DAMAGE_TYPE_PURE, ability = self})
	end
	if target and not target:IsNull() and target:IsAlive() then
		target:AddNewModifier(
			caster, 
			self, 
			"modifier_zolo_stopapupa", 
			{ duration = duration }
		)
		target:AddNewModifier(
			caster, 
			self, 
			"modifier_dark_willow_debuff_fear", 
			{ duration = bash }
		)
		target:AddNewModifier(
			caster, 
			self, 
			"modifier_zolo_slow", 
			{ duration = bash }
		)
	end
end

function zolo_stopapupa:PlayEffects(target)
	if not target or target:IsNull() then return end
	local caster = self:GetCaster()
	if not caster or caster:IsNull() then return end
	local particle_cast = "particles/econ/items/abaddon/abaddon_alliance/abaddon_aphotic_shield_alliance_explosion.vpcf"
	local Chance = RandomInt(1,5)
	if Chance == 1 then
		EmitSoundOn( "mayas", caster )
	elseif Chance == 2 then
		EmitSoundOn( "stopapupa", caster )
	elseif Chance == 3 then
		EmitSoundOn( "nizkaya", caster )	
	elseif Chance == 4 then
		EmitSoundOn( "raif", caster )
	elseif Chance == 5 then
		EmitSoundOn( "snadom", caster )	
	end
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_ABSORIGIN_FOLLOW, target )
	ParticleManager:ReleaseParticleIndex( effect_cast )
end

modifier_zolo_slow = class({})

function modifier_zolo_slow:IsHidden() return true end
function modifier_zolo_slow:IsDebuff() return true end
function modifier_zolo_slow:IsStunDebuff() return false end
function modifier_zolo_slow:IsPurgable() return true end

function modifier_zolo_slow:OnCreated( kv )
	local ability = self:GetAbility()
	self.slow = (ability and not ability:IsNull()) and ability:GetSpecialValueFor( "slow" ) or 0
end

function modifier_zolo_slow:OnRefresh( kv )
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		self.slow = ability:GetSpecialValueFor( "slow" )
	end
end

function modifier_zolo_slow:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
	}
end

function modifier_zolo_slow:GetModifierMoveSpeedBonus_Percentage()
	return -(self.slow or 0)
end


modifier_zolo_stopapupa = class({})

function modifier_zolo_stopapupa:IsHidden() return false end
function modifier_zolo_stopapupa:IsDebuff() return true end
function modifier_zolo_stopapupa:IsStunDebuff() return false end
function modifier_zolo_stopapupa:IsPurgable() return true end

function modifier_zolo_stopapupa:OnCreated( kv )
	local ability = self:GetAbility()
	self.armor = (ability and not ability:IsNull()) and ability:GetSpecialValueFor( "armor" ) or 0
end

function modifier_zolo_stopapupa:OnRefresh( kv )
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		self.armor = ability:GetSpecialValueFor( "armor" )
	end
end

function modifier_zolo_stopapupa:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
	}
end

function modifier_zolo_stopapupa:GetModifierPhysicalArmorBonus()
	return -(self.armor or 0)
end