LinkLuaModifier("modifier_chara_ultimate", "heroes/chara/chara_ultimate", LUA_MODIFIER_MOTION_NONE)

chara_ultimate = class({})

function chara_ultimate:Precache(ctx)
    PrecacheResource("soundfile", "soundevents/heroes/chara_sounds.vsndevts", ctx)
    PrecacheResource("particle", "particles/quadrobe_buff.vpcf", ctx)
    PrecacheResource("particle", "particles/heroes/chara/chara_ultimate_status.vpcf", ctx)
    PrecacheResource("particle", "particles/econ/items/drow/drow_arcana/drow_arcana_lifesteal.vpcf", ctx)
    PrecacheResource("particle", "particles/heroes/chara/chara_ultimate_cast.vpcf", ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_life_stealer/life_stealer_infest_cast.vpcf", ctx)
end

function chara_ultimate:OnAbilityPhaseStart()
    if not IsServer() then return true end
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return false end
    self.random = RandomInt(1,2)
    EmitSoundOn("chara_r_cast_"..self.random, caster)
    return true
end

function chara_ultimate:OnAbilityPhaseInterrupted()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if self.random and caster and not caster:IsNull() then
        StopSoundOn("chara_r_cast_"..self.random, caster)
    end
end

function chara_ultimate:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return end
    self.random = self.random or RandomInt(1, 2)
    caster:AddNewModifier(caster, self, "modifier_chara_ultimate", {
        duration = self:GetSpecialValueFor("duration"),
        sound_id = self.random,
    })
    local p = ParticleManager:CreateParticle("particles/heroes/chara/chara_ultimate_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:SetParticleControl(p, 0, caster:GetAbsOrigin())
    ParticleManager:SetParticleControl(p, 1, caster:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(p)
end

modifier_chara_ultimate = class({})

function modifier_chara_ultimate:IsHidden() return false end
function modifier_chara_ultimate:IsPurgable() return false end

function modifier_chara_ultimate:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_BASE_ATTACK_TIME_CONSTANT,
        MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_EVENT_ON_TAKEDAMAGE,
    }
end

function modifier_chara_ultimate:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end
    local p = ParticleManager:CreateParticle("particles/units/heroes/hero_life_stealer/life_stealer_infest_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:SetParticleControlEnt(p, 0, parent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(p, 1, parent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
    ParticleManager:ReleaseParticleIndex(p)
    if self.sound_name then
        StopSoundOn(self.sound_name, parent)
        self.sound_name = nil
    end
end

function modifier_chara_ultimate:GetModifierBaseAttackTimeConstant()
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        return ability:GetSpecialValueFor("bat")
    end
    return self.bat
end

function modifier_chara_ultimate:OnCreated(kv)
	self.caster = self:GetCaster()
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	if self.ability and not self.ability:IsNull() then
		self.lifesteal = self.ability:GetSpecialValueFor("lifesteal_pct") / 100
		self.bat = self.ability:GetSpecialValueFor("bat")
	else
		self.lifesteal = self.lifesteal or 0
	end
	if not IsServer() then return end
	if self.parent and not self.parent:IsNull() then
		if self.sound_name then
			StopSoundOn(self.sound_name, self.parent)
			self.sound_name = nil
		end
		local sid = tonumber(kv and kv.sound_id) or RandomInt(1, 2)
		if not global_sounds_muted then
			self.sound_name = "chara_r_"..sid
			EmitSoundOn(self.sound_name, self.parent)
		end
	end
end

function modifier_chara_ultimate:OnRefresh(kv)
	self:OnCreated(kv)
end

function modifier_chara_ultimate:GetModifierProcAttack_Feedback( params )
	if not IsServer() then return end
	if IsServer() and params.target and not params.target.IsBuilding then return end -- an item on the ground
	if not self.parent or self.parent:IsNull() then return end
	if not params or params.attacker ~= self.parent then return end
	local target = params.target
	if not target or target:IsNull() then return end
	if target:GetTeamNumber()==self.parent:GetTeamNumber() then return end
	if target:IsBuilding() or target:IsOther() then return end
	self.attack_record = params.record
end

function modifier_chara_ultimate:OnTakeDamage( params )
	if not IsServer() then return end
	if not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end
	if not params or params.attacker ~= self.parent then return end
	if not self.attack_record or self.attack_record ~= params.record then return end
	self.attack_record = nil
	if not params.damage or params.damage <= 0 then return end
	local heal = params.damage * (self.lifesteal or 0)
	if heal <= 0 then return end
	local ability = (self.ability and not self.ability:IsNull()) and self.ability or nil
	self.parent:HealWithParams(heal, ability, true, true, self.parent, false)
	self:PlayEffects2()
end

function modifier_chara_ultimate:ShouldUseOverheadOffset()
	return true
end

function modifier_chara_ultimate:GetStatusEffectName()
	return "particles/heroes/chara/chara_ultimate_status.vpcf"
end

function modifier_chara_ultimate:StatusEffectPriority()
	return MODIFIER_PRIORITY_NORMAL
end

function modifier_chara_ultimate:PlayEffects2()
	if not self.parent or self.parent:IsNull() then return end
	local particle_cast = "particles/econ/items/drow/drow_arcana/drow_arcana_lifesteal.vpcf"
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_ABSORIGIN_FOLLOW, self.parent )
	ParticleManager:ReleaseParticleIndex( effect_cast )
end

function modifier_chara_ultimate:GetEffectName()
    return "particles/quadrobe_buff.vpcf"
end

function modifier_chara_ultimate:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end