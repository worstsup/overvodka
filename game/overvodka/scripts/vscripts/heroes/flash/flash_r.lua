LinkLuaModifier( "modifier_flash_r_buff", "heroes/flash/flash_r", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_flash_r_thinker", "heroes/flash/flash_r", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_flash_r_debuff", "heroes/flash/flash_r", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_flash_r_after", "heroes/flash/flash_r", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_flash_r_after_cooldown", "heroes/flash/flash_r", LUA_MODIFIER_MOTION_NONE )

flash_r = class({})

function flash_r:GetAbilityTextureName()
    local caster = self:GetCaster()
    if caster and not caster:IsNull() and caster:HasModifier("modifier_overvodka_store_skin_6") then
        return "flash_r_immortal"
    end
    return "flash_r"
end

function flash_r:Precache(context)
	PrecacheResource( "soundfile", "soundevents/heroes/flash_sounds.vsndevts", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_kez/kez_sai_afterimage_buff.vpcf", context )
	PrecacheResource( "particle", "particles/flash_r_speed.vpcf", context)
	PrecacheResource( "particle", "particles/flash_r_start.vpcf", context)
	PrecacheResource( "particle", "particles/units/heroes/hero_phantom_assassin_persona/pa_persona_phantom_blur_active.vpcf", context)
	PrecacheResource( "particle", "particles/pa_persona_phantom_blur_active_new.vpcf", context)
	PrecacheResource( "particle", "particles/units/heroes/hero_phantom_assassin_persona/pa_persona_phantom_blur_active_start.vpcf", context)
	PrecacheResource( "particle", "particles/pa_persona_phantom_blur_active_start_new.vpcf", context)
	PrecacheResource( "particle", "particles/units/heroes/hero_antimage/antimage_manabreak_slow.vpcf", context)
	PrecacheResource( "particle", "particles/antimage_manabreak_slow_new.vpcf", context)
	PrecacheResource( "particle", "particles/units/heroes/hero_zuus/zuus_shard_slow.vpcf", context)
	PrecacheResource( "particle", "particles/zuus_shard_slow_immortal.vpcf", context)
	PrecacheResource( "particle", "particles/flash_r_lightning.vpcf", context)
	PrecacheResource( "particle", "particles/flash_r_start_lightning.vpcf", context)
	PrecacheResource( "particle", "particles/flash_r_lightning_immortal.vpcf", context)
	PrecacheResource( "particle", "particles/flash_r_start_lightning_immortal.vpcf", context)
	PrecacheResource( "particle", "particles/flash_r_speed_immortal.vpcf", context)
	PrecacheResource( "particle", "particles/flash_r_start_immortal.vpcf", context)
	PrecacheResource( "particle", "particles/kez_sai_afterimage_buff_immortal.vpcf", context)
end

function flash_r:GetCooldown( level )
	return self.BaseClass.GetCooldown( self, level )
end

function flash_r:OnAbilityPhaseStart()
	if not IsServer() then return true end
	local caster = self:GetCaster()
	if not caster or caster:IsNull() then return false end
	EmitSoundOn( "flash_r_start", caster )
	if self.p then
		ParticleManager:DestroyParticle(self.p, true)
		ParticleManager:ReleaseParticleIndex(self.p)
		self.p = nil
	end
	local name = "particles/flash_r_lightning.vpcf"
	if caster:HasModifier("modifier_overvodka_store_skin_6") then
		name = "particles/flash_r_lightning_immortal.vpcf"
	end
	self.p = ParticleManager:CreateParticle(name, PATTACH_ABSORIGIN_FOLLOW, caster)
	ParticleManager:SetParticleControlEnt( self.p, 0, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
	ParticleManager:SetParticleControlEnt( self.p, 4, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
	return true
end

function flash_r:OnAbilityPhaseInterrupted()
	if not IsServer() then return end
	local caster = self:GetCaster()
	if caster and not caster:IsNull() then
		StopSoundOn( "flash_r_start", caster )
	end
	if self.p then
		ParticleManager:DestroyParticle(self.p, true)
		ParticleManager:ReleaseParticleIndex(self.p)
		self.p = nil
	end
end

function flash_r:OnSpellStart()
	if not IsServer() then return end
	local caster = self:GetCaster()
	if not caster or caster:IsNull() then return end

	if self.p then
		ParticleManager:DestroyParticle(self.p, true)
		ParticleManager:ReleaseParticleIndex(self.p)
		self.p = nil
	end

	if self.thinker and not self.thinker:IsNull() then
		local old_mod = self.thinker:FindModifierByName("modifier_flash_r_thinker")
		if old_mod and not old_mod:IsNull() then
			old_mod:Destroy()
		end
		self.thinker = nil
	end

	local duration = self:GetSpecialValueFor("duration")
	self.thinker = CreateModifierThinker(
		caster,
		self,
		"modifier_flash_r_thinker",
		{ duration = duration },
		caster:GetAbsOrigin(),
		caster:GetTeamNumber(),
		false
	)
	caster:AddNewModifier(caster, self, "modifier_flash_r_buff", {duration = duration})
	local has_skin = caster:HasModifier("modifier_overvodka_store_skin_6")
	local sound = has_skin and "flash_r_immortal" or "flash_r"
	if not global_sounds_muted then
		EmitGlobalSound( sound )
	end
	StopGlobalSound( "5opka_r" )
	StopGlobalSound( "stray_scepter" )
	StopGlobalSound( "evelone_r_ambient" )
	StopGlobalSound( "golden_rain" )
	local name_start = has_skin and "particles/flash_r_start_immortal.vpcf" or "particles/flash_r_start.vpcf"
	local name_light = has_skin and "particles/flash_r_start_lightning_immortal.vpcf" or "particles/flash_r_start_lightning.vpcf"
	local p = ParticleManager:CreateParticle(name_light, PATTACH_ABSORIGIN_FOLLOW, caster)
	ParticleManager:SetParticleControlEnt( p, 0, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
	ParticleManager:SetParticleControlEnt( p, 4, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
	ParticleManager:ReleaseParticleIndex(p)
	local p2 = ParticleManager:CreateParticle(name_start, PATTACH_ABSORIGIN_FOLLOW, caster)
	ParticleManager:ReleaseParticleIndex(p2)
end

modifier_flash_r_buff = class({})

function modifier_flash_r_buff:IsHidden() return false end
function modifier_flash_r_buff:IsDebuff() return false end
function modifier_flash_r_buff:IsPurgable() return false end

function modifier_flash_r_buff:OnCreated()
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		self.speed_mult = ability:GetSpecialValueFor("speed_mult")
		self.after_cooldown = ability:GetSpecialValueFor("after_cooldown")
	else
		self.speed_mult = 1.0
		self.after_cooldown = 0.8
	end
	if not IsServer() then return end
	if ability and not ability:IsNull() and ability.p then
		ParticleManager:DestroyParticle(ability.p, true)
		ParticleManager:ReleaseParticleIndex(ability.p)
		ability.p = nil
	end
	local caster = self:GetCaster()
	local parent = self:GetParent()
	if not caster or caster:IsNull() or not parent or parent:IsNull() then return end
	local name = "particles/flash_r_lightning.vpcf"
	if caster:HasModifier("modifier_overvodka_store_skin_6") then
		name = "particles/flash_r_lightning_immortal.vpcf"
	end
	self.p = ParticleManager:CreateParticle(name, PATTACH_ABSORIGIN_FOLLOW, caster)
	ParticleManager:SetParticleControlEnt(self.p, 0, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
	ParticleManager:SetParticleControlEnt(self.p, 4, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
	self:AddParticle(self.p, false, false, -1, false, false)
	if parent.GetHeroID then
		GameRules:BeginTemporaryNight(self:GetDuration(), parent:GetHeroID())
	end
	self:PlayEffects()
end

function modifier_flash_r_buff:OnRefresh()
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		self.speed_mult = ability:GetSpecialValueFor("speed_mult")
		self.after_cooldown = ability:GetSpecialValueFor("after_cooldown")
	end
	if not IsServer() then return end
	if ability and not ability:IsNull() and ability.p then
		ParticleManager:DestroyParticle(ability.p, true)
		ParticleManager:ReleaseParticleIndex(ability.p)
		ability.p = nil
	end
	local parent = self:GetParent()
	if parent and not parent:IsNull() and parent.GetHeroID then
		GameRules:BeginTemporaryNight(self:GetDuration(), parent:GetHeroID())
	end
end

function modifier_flash_r_buff:OnDestroy()
	if not IsServer() then return end
	local caster = self:GetCaster()
	if not caster or caster:IsNull() then return end
	local name = "particles/flash_r_start_lightning.vpcf"
	if caster:HasModifier("modifier_overvodka_store_skin_6") then
		name = "particles/flash_r_start_lightning_immortal.vpcf"
	end
	local p = ParticleManager:CreateParticle(name, PATTACH_ABSORIGIN_FOLLOW, caster)
	ParticleManager:SetParticleControlEnt( p, 0, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
	ParticleManager:SetParticleControlEnt( p, 4, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
	ParticleManager:ReleaseParticleIndex(p)
end

function modifier_flash_r_buff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

function modifier_flash_r_buff:GetModifierMoveSpeedBonus_Percentage()
	local ability = self:GetAbility()
	local speed_mult = (ability and not ability:IsNull()) and ability:GetSpecialValueFor("speed_mult") or (self.speed_mult or 1.0)
	return (speed_mult - 1.0) * 100
end

function modifier_flash_r_buff:OnAttackLanded(params)
	if not IsServer() then return end
	if params.target and not params.target.IsBuilding then return end -- an item on the ground
	local parent = self:GetParent()
	if not parent or parent:IsNull() or params.attacker ~= parent then return end
	if not params.target or params.target:IsNull() or not params.target:IsAlive() then return end
	if params.target:IsAttackImmune() then return end
	if parent:HasModifier("modifier_flash_r_after_cooldown") then return end
	local ability = self:GetAbility()
	if not ability or ability:IsNull() then return end
	self:SpawnAfterimage(params.target)
	local cd = ability:GetSpecialValueFor("after_cooldown")
	parent:AddNewModifier(parent, ability, "modifier_flash_r_after_cooldown", {duration = cd})
end

function modifier_flash_r_buff:SpawnAfterimage(target)
	if not IsServer() then return end
	if not target or target:IsNull() or not target:IsAlive() then return end
	local parent = self:GetParent()
	local ability = self:GetAbility()
	if not parent or parent:IsNull() or not ability or ability:IsNull() then return end

	local spawn_pos = parent:GetAbsOrigin() + RandomVector(20)
	local after = CreateUnitByName(parent:GetUnitName(), spawn_pos, false, parent, parent, parent:GetTeamNumber())
	if not after or after:IsNull() then return end
	local player_id = parent:GetPlayerOwnerID()
	if player_id and player_id >= 0 then
		after:SetControllableByPlayer(player_id, false)
	end
	after:SetOwner(parent)
	after:RemoveGesture(ACT_DOTA_SPAWN)
	after:SetModel("models/development/invisiblebox.vmdl")
	local model_name = parent:GetModelName()
	Timers:CreateTimer(FrameTime(), function()
		if after and not after:IsNull() and after:IsAlive() then
			after:SetModel(model_name)
		end
	end)
	after:AddNewModifier(parent, ability, "modifier_flash_r_after", {duration = 1.5, target = target:entindex()})
	after:AddNewModifier(parent, ability, "modifier_kill", {duration = 1.65})
	if after.SetRenderColor then
		after:SetRenderColor(80, 255, 255)
	end

	ExecuteOrderFromTable({
		UnitIndex = after:entindex(),
		OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
		TargetIndex = target:entindex(),
		Queue = false
	})
end

function modifier_flash_r_buff:PlayEffects()
	local caster = self:GetCaster()
	local parent = self:GetParent()
	if not caster or caster:IsNull() or not parent or parent:IsNull() then return end
	local has_skin = caster:HasModifier("modifier_overvodka_store_skin_6")
	local name = has_skin and "particles/flash_r_speed_immortal.vpcf" or "particles/flash_r_speed.vpcf"
	local effect_cast = ParticleManager:CreateParticle( name, PATTACH_ABSORIGIN_FOLLOW, parent )
	ParticleManager:SetParticleControlEnt(
		effect_cast,
		0,
		parent,
		PATTACH_ABSORIGIN_FOLLOW,
		"attach_hitloc",
		Vector(0,0,0),
		true
	)
	self:AddParticle(effect_cast, false, false, -1, false, false)
	local name_2 = has_skin and "particles/kez_sai_afterimage_buff_immortal.vpcf" or "particles/units/heroes/hero_kez/kez_sai_afterimage_buff.vpcf"
	local effect_cast_2 = ParticleManager:CreateParticle( name_2, PATTACH_ABSORIGIN_FOLLOW, parent )
	self:AddParticle(effect_cast_2, false, false, -1, false, false)
end

modifier_flash_r_after = class({})

function modifier_flash_r_after:IsHidden() return true end
function modifier_flash_r_after:IsPurgable() return false end

function modifier_flash_r_after:OnCreated(kv)
	if not IsServer() then return end
	local ability = self:GetAbility()
	local caster = self:GetCaster()
	if not ability or ability:IsNull() or not caster or caster:IsNull() then
		self:Destroy()
		return
	end
	EmitSoundOn("flash_r_after", caster)
	self.damage = caster:GetAverageTrueAttackDamage(nil) * ability:GetSpecialValueFor("illusion_damage") * 0.01
	self.speed = caster:GetMoveSpeedModifier(caster:GetBaseMoveSpeed(), true)
	if kv and kv.target then
		self.target = EntIndexToHScript(tonumber(kv.target))
	end
	if not self.target or self.target:IsNull() or not self.target:IsAlive() then
		self:Destroy()
		return
	end
	self:StartIntervalThink(0.1)
end

function modifier_flash_r_after:OnIntervalThink()
	if not IsServer() then return end
	local ability = self:GetAbility()
	if not ability or ability:IsNull() then
		self:Destroy()
		return
	end
	local caster = self:GetCaster()
	if not caster or caster:IsNull() then
		self:Destroy()
		return
	end
	if not self.target or self.target:IsNull() then
		self:Destroy()
		return
	end
	if self.target:IsAttackImmune() or not self.target:IsAlive() then
		self:Destroy()
		return
	end
end

function modifier_flash_r_after:CheckState()
	return {
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_UNSELECTABLE]      = true,
		[MODIFIER_STATE_INVULNERABLE]      = true,
		[MODIFIER_STATE_NO_HEALTH_BAR]     = true,
		[MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
	}
end

function modifier_flash_r_after:DeclareFunctions()
	return { 
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE,
	}
end

function modifier_flash_r_after:OnAttackLanded(params)
	if not IsServer() then return end
	if params.attacker ~= self:GetParent() then return end
	if not self._destroy_timer then
		local mod = self
		self._destroy_timer = Timers:CreateTimer(0.3, function()
			if mod and not mod:IsNull() then
				mod._destroy_timer = nil
				mod:Destroy()
			end
		end)
	end
end

function modifier_flash_r_after:GetModifierPreAttack_BonusDamage()
	return self.damage or 0
end

function modifier_flash_r_after:GetModifierMoveSpeed_Absolute()
	return self.speed or 0
end

function modifier_flash_r_after:GetEffectName()
	local caster = self:GetCaster()
	if caster and not caster:IsNull() and caster:HasModifier("modifier_overvodka_store_skin_6") then
		return "particles/pa_persona_phantom_blur_active_new.vpcf"
	end
	return "particles/units/heroes/hero_phantom_assassin_persona/pa_persona_phantom_blur_active.vpcf"
end

function modifier_flash_r_after:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_flash_r_after:OnDestroy()
	if not IsServer() then return end
	self:StartIntervalThink(-1)
	if self._destroy_timer then
		Timers:RemoveTimer(self._destroy_timer)
		self._destroy_timer = nil
	end
	local parent = self:GetParent()
	if parent and not parent:IsNull() then
		local pos = parent:GetAbsOrigin()
		local caster = self:GetCaster()
		local name = "particles/units/heroes/hero_phantom_assassin_persona/pa_persona_phantom_blur_active_start.vpcf"
		if caster and not caster:IsNull() and caster:HasModifier("modifier_overvodka_store_skin_6") then
			name = "particles/pa_persona_phantom_blur_active_start_new.vpcf"
		end
		local effect_cast = ParticleManager:CreateParticle(name, PATTACH_WORLDORIGIN, nil)
		ParticleManager:SetParticleControl(effect_cast, 0, pos)
		ParticleManager:SetParticleControl(effect_cast, 3, pos)
		ParticleManager:ReleaseParticleIndex(effect_cast)
		parent:AddNoDraw()
		parent:Stop()
		Timers:CreateTimer(FrameTime(), function()
			if parent and not parent:IsNull() then
				UTIL_Remove(parent)
			end
		end)
	end
end

modifier_flash_r_debuff = class({})

function modifier_flash_r_debuff:IsHidden() return false end
function modifier_flash_r_debuff:IsDebuff() return true end
function modifier_flash_r_debuff:IsPurgable() return false end

function modifier_flash_r_debuff:OnCreated()
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		self.max_speed = ability:GetSpecialValueFor("max_speed")
	end
	if not IsServer() then return end
	if not ability or ability:IsNull() then
		self:Destroy()
		return
	end
	local parent = self:GetParent()
	if not parent or parent:IsNull() then return end
	local caster = self:GetCaster()
	local name = "particles/units/heroes/hero_antimage/antimage_manabreak_slow.vpcf"
	if caster and not caster:IsNull() and caster:HasModifier("modifier_overvodka_store_skin_6") then
		name = "particles/antimage_manabreak_slow_new.vpcf"
	end
	local pos = parent:GetAbsOrigin()
	local p = ParticleManager:CreateParticle(name, PATTACH_ABSORIGIN_FOLLOW, parent)
	ParticleManager:SetParticleControl(p, 0, pos)
	ParticleManager:SetParticleControl(p, 1, pos)
	ParticleManager:ReleaseParticleIndex(p)
end

function modifier_flash_r_debuff:GetEffectName()
	local caster = self:GetCaster()
	if caster and not caster:IsNull() and caster:HasModifier("modifier_overvodka_store_skin_6") then
		return "particles/zuus_shard_slow_immortal.vpcf"
	end
	return "particles/units/heroes/hero_zuus/zuus_shard_slow.vpcf"
end

function modifier_flash_r_debuff:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_flash_r_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_LIMIT
	}
end

function modifier_flash_r_debuff:GetModifierMoveSpeed_Limit()
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		return ability:GetSpecialValueFor("max_speed")
	end
	return self.max_speed or 550
end

modifier_flash_r_thinker = class({})

function modifier_flash_r_thinker:OnCreated()
	if not IsServer() then return end
	self:StartIntervalThink(0.2)
end

function modifier_flash_r_thinker:OnIntervalThink()
	if not IsServer() then return end
	local ability = self:GetAbility()
	if not ability or ability:IsNull() then
		self:Destroy()
		return
	end
end

function modifier_flash_r_thinker:OnDestroy()
	if not IsServer() then return end
	self:StartIntervalThink(-1)
	local parent = self:GetParent()
	if parent and not parent:IsNull() then
		parent:AddNoDraw()
		Timers:CreateTimer(FrameTime(), function()
			if parent and not parent:IsNull() then
				UTIL_Remove(parent)
			end
		end)
	end
end

function modifier_flash_r_thinker:IsAura() return true end
function modifier_flash_r_thinker:GetModifierAura() return "modifier_flash_r_debuff" end
function modifier_flash_r_thinker:GetAuraRadius() return 30000 end
function modifier_flash_r_thinker:GetAuraDuration() return 0.01 end
function modifier_flash_r_thinker:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_flash_r_thinker:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end

modifier_flash_r_after_cooldown = class({})

function modifier_flash_r_after_cooldown:IsHidden() return true end
function modifier_flash_r_after_cooldown:IsPurgable() return false end