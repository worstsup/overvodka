invincible_e = class({})
LinkLuaModifier( "modifier_invincible_e_buff", "heroes/invincible/invincible_e", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_invincible_e_debuff", "heroes/invincible/invincible_e", LUA_MODIFIER_MOTION_NONE )

local function SetStolenDamage(modifier, kv)
    kv = kv or {}
    modifier.stolen_damage = math.floor((tonumber(kv.stolen_damage) or 0) + 0.5)
    if IsServer() then
        modifier:SetStackCount(modifier.stolen_damage)
    end
end

function invincible_e:GetIntrinsicModifierName()
	return "modifier_generic_orb_effect_lua"
end

function invincible_e:Precache(context)
	PrecacheResource("particle", "particles/invincible_e.vpcf", context)
	PrecacheResource("particle", "particles/heroes/invincible/invincible_e_heal.vpcf", context)
	PrecacheResource("particle", "particles/common/debuffs/rupture/rupture_debuff.vpcf", context)
	PrecacheResource("soundfile", "soundevents/heroes/invincible_sounds.vsndevts", context)
end

function invincible_e:GetAbilityTextureName()
    local caster = self:GetCaster()
    if IsValid(caster) and caster:HasArcana() then
        return "invincible_e_arcana"
    end
    return "invincible_e"
end

function invincible_e:GetCastRange(vLocation, hTarget)
    local caster = self:GetCaster()
    if not IsValid(caster) then return 0 end
    return caster:Script_GetAttackRange()
end

function invincible_e:OnOrbImpact( params )
	if not IsServer() then return end
	if params.target and not params.target.IsBuilding then return end -- an item on the ground
	if not params then return end
	local caster = self:GetCaster()
	local target = params.target
	if not IsValid(caster, target) or not target:IsAlive() then return end
	if target:IsBuilding() or target:IsWard() or target:GetUnitName() == "npc_factory" then return end
	EmitSoundOn("invincible_e", target)
	local damage = self:GetSpecialValueFor("bonus_damage")
	ApplyDamage({victim = target, attacker = caster, damage = damage, damage_type = self:GetAbilityDamageType(), ability = self})
	local dmg = ((params.damage or 0) + damage) * self:GetSpecialValueFor("lifesteal") * 0.01
	if dmg > 0 and IsValid(caster) and caster:IsAlive() then
		caster:HealWithParams(dmg, self, false, true, caster, false)
		SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, caster, dmg, caster:GetPlayerOwner())
		local effect_cast_caster = ParticleManager:CreateParticle( "particles/heroes/invincible/invincible_e_heal.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster )
		ParticleManager:SetParticleControl( effect_cast_caster, 0, caster:GetAbsOrigin() )
		ParticleManager:SetParticleControl( effect_cast_caster, 1, caster:GetAbsOrigin() )
		ParticleManager:ReleaseParticleIndex( effect_cast_caster )
	end
	if IsValid(caster, target) then
		local dir = caster:GetOrigin() - target:GetOrigin()
		if dir:Length2D() < 1e-3 then
			dir = caster:GetForwardVector()
		else
			dir = dir:Normalized()
		end
		local effect_cast = ParticleManager:CreateParticle( "particles/invincible_e.vpcf", PATTACH_ABSORIGIN_FOLLOW, target )
		ParticleManager:SetParticleControlEnt(effect_cast, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetOrigin(), true)
		ParticleManager:SetParticleControlForward( effect_cast, 1, dir )
		ParticleManager:ReleaseParticleIndex( effect_cast )
	end
	local radius = self:GetSpecialValueFor("facet_radius")
	if radius > 0 and dmg > 0 and IsValid(caster) then
		local heal = dmg * self:GetSpecialValueFor("facet_pct") * 0.01
		if heal > 0 then
			local caster_origin = caster:GetAbsOrigin()
			local friends = FindUnitsInRadius(caster:GetTeamNumber(), caster_origin, nil, radius, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, FIND_ANY_ORDER, false)
			for _,unit in pairs(friends) do
				if IsValid(unit) and unit ~= caster and unit:IsAlive() then
					unit:HealWithParams(heal, self, false, true, caster, false)
					SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, unit, heal, unit:GetPlayerOwner())
					local effect_cast_unit = ParticleManager:CreateParticle( "particles/heroes/invincible/invincible_e_heal.vpcf", PATTACH_ABSORIGIN_FOLLOW, unit )
					ParticleManager:SetParticleControl( effect_cast_unit, 0, unit:GetAbsOrigin() )
					ParticleManager:SetParticleControl( effect_cast_unit, 1, unit:GetAbsOrigin() )
					ParticleManager:ReleaseParticleIndex( effect_cast_unit )
				end
			end
		end
	end
	if IsValid(caster, target) and caster:HasShard() and not target:IsDebuffImmune() then
		local shard_duration = self:GetSpecialValueFor("shard_duration")
		if shard_duration > 0 then
			local steal_pct = self:GetSpecialValueFor("pct_damage")
			local target_damage = target:GetAverageTrueAttackDamage(nil) or 0
			local existing_debuff = target:FindModifierByNameAndCaster("modifier_invincible_e_debuff", caster)
			if IsValid(existing_debuff) then
				target_damage = target_damage + existing_debuff:GetStackCount()
			end
			local stolen_damage = math.max(0, target_damage * steal_pct * 0.01)
			if target:IsAlive() then
				target:AddNewModifier( caster, self, "modifier_invincible_e_debuff", { duration = shard_duration, stolen_damage = stolen_damage } )
			end
			if caster:IsAlive() then
				caster:AddNewModifier( caster, self, "modifier_invincible_e_buff", { duration = shard_duration, stolen_damage = stolen_damage } )
			end
		end
	end
end

modifier_invincible_e_debuff = class({})

function modifier_invincible_e_debuff:IsHidden() return false end
function modifier_invincible_e_debuff:IsDebuff() return true end
function modifier_invincible_e_debuff:IsPurgable() return true end

function modifier_invincible_e_debuff:OnCreated(kv)
    SetStolenDamage(self, kv)
    if not IsServer() then return end
    self:StartIntervalThink(0.1)
end

function modifier_invincible_e_debuff:OnRefresh(kv)
    SetStolenDamage(self, kv)
end

function modifier_invincible_e_debuff:OnIntervalThink()
    if not IsServer() then return end
    if not IsValid(self:GetParent(), self:GetCaster()) then return end
    if not self:GetParent():IsAlive() then return end
    AddFOWViewer(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), 150, 0.15, false)
end

function modifier_invincible_e_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
    }
end

function modifier_invincible_e_debuff:GetModifierPreAttack_BonusDamage()
    return -self:GetStackCount()
end

function modifier_invincible_e_debuff:GetEffectName()
    return "particles/common/debuffs/rupture/rupture_debuff.vpcf"
end

function modifier_invincible_e_debuff:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

modifier_invincible_e_buff = class({})

function modifier_invincible_e_buff:IsHidden() return false end
function modifier_invincible_e_buff:IsDebuff() return false end
function modifier_invincible_e_buff:IsPurgable() return true end

function modifier_invincible_e_buff:OnCreated(kv)
    SetStolenDamage(self, kv)
end

function modifier_invincible_e_buff:OnRefresh(kv)
    SetStolenDamage(self, kv)
end

function modifier_invincible_e_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
    }
end

function modifier_invincible_e_buff:GetModifierPreAttack_BonusDamage()
    return self:GetStackCount()
end

function modifier_invincible_e_buff:GetEffectName()
    return "particles/common/debuffs/rupture/rupture_debuff.vpcf"
end

function modifier_invincible_e_buff:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end