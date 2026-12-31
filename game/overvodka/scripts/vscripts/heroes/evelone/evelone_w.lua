LinkLuaModifier( "modifier_evelone_w_smoke", "heroes/evelone/evelone_w", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_evelone_w_smoke_buff", "heroes/evelone/evelone_w", LUA_MODIFIER_MOTION_NONE )

evelone_w = class({})

function evelone_w:Precache(context)
    PrecacheResource("particle", "particles/heroes/evelone/evelone_w_zone.vpcf", context)
    PrecacheResource("particle", "particles/heroes/evelone/evelone_w_zone_night.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_phantom_assassin_persona/pa_persona_crit_impact.vpcf", context)
    PrecacheResource("soundfile", "soundevents/heroes/evelone_sounds.vsndevts", context)
end

function evelone_w:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

function evelone_w:GetCastRange(location, target)
    return self.BaseClass.GetCastRange(self, location, target)
end

function evelone_w:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function evelone_w:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function evelone_w:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return end
    local point = self:GetCursorPosition()
    local duration = self:GetSpecialValueFor("duration")
    if not duration or duration <= 0 then return end
    CreateModifierThinker(caster, self, "modifier_evelone_w_smoke", {duration = duration, target_point_x = point.x, target_point_y = point.y}, point, caster:GetTeamNumber(), false)
    caster:EmitSound("evelone_w")
end

modifier_evelone_w_smoke = class({})

function modifier_evelone_w_smoke:IsPurgable() return false end
function modifier_evelone_w_smoke:IsHidden() return true end
function modifier_evelone_w_smoke:IsAura() return true end

function modifier_evelone_w_smoke:OnCreated()
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        self.radius = ability:GetSpecialValueFor("radius")
    else
        self.radius = 0
    end
    if not IsServer() then return end
    local parent = self:GetParent()
    local caster = self:GetCaster()
    if not parent or parent:IsNull() then return end
    local particle_name = "particles/heroes/evelone/evelone_w_zone.vpcf"
    if caster and not caster:IsNull() and caster:HasModifier("modifier_evelone_r") then
        particle_name = "particles/heroes/evelone/evelone_w_zone_night.vpcf"
    end
    local particle = ParticleManager:CreateParticle(particle_name, PATTACH_WORLDORIGIN, parent)
    ParticleManager:SetParticleControl(particle, 0, parent:GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, Vector(self.radius, self.radius, self.radius))
    self:AddParticle(particle, false, false, -1, false, false)
end

function modifier_evelone_w_smoke:OnRefresh()
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        self.radius = ability:GetSpecialValueFor("radius")
    end
end

function modifier_evelone_w_smoke:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_BOTH
end

function modifier_evelone_w_smoke:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_evelone_w_smoke:GetModifierAura()
    return "modifier_evelone_w_smoke_buff"
end

function modifier_evelone_w_smoke:GetAuraRadius()
    return self.radius or 0
end

modifier_evelone_w_smoke_buff = class({})

function modifier_evelone_w_smoke_buff:IsDebuff()
    local parent = self:GetParent()
    local caster = self:GetCaster()
    if not parent or parent:IsNull() or not caster or caster:IsNull() then return false end
    return parent:GetTeamNumber() ~= caster:GetTeamNumber()
end

function modifier_evelone_w_smoke_buff:IsPurgable() return false end

function modifier_evelone_w_smoke_buff:OnCreated()
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        self.miss_chance = ability:GetSpecialValueFor("miss_chance")
        self.crit_chance = ability:GetSpecialValueFor("crit_chance")
        self.crit_bonus = ability:GetSpecialValueFor("crit_bonus")
    else
        self.miss_chance = 0
        self.crit_chance = 0
        self.crit_bonus = 0
    end
    if IsServer() then
        self.records = self.records or {}
    end
end

function modifier_evelone_w_smoke_buff:OnRefresh()
    self:OnCreated()
end

function modifier_evelone_w_smoke_buff:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
        MODIFIER_PROPERTY_MISS_PERCENTAGE,
        MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
        MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
    }
    return funcs
end

function modifier_evelone_w_smoke_buff:GetModifierMiss_Percentage()
    if IsServer() then
        local parent = self:GetParent()
        local caster = self:GetCaster()
        if not parent or parent:IsNull() or not caster or caster:IsNull() then return end
        if parent:GetTeamNumber() == caster:GetTeamNumber() then return end
        local ability = self:GetAbility()
        if ability and not ability:IsNull() then
            return ability:GetSpecialValueFor("miss_chance")
        end
        return self.miss_chance or 0
    end
end

function modifier_evelone_w_smoke_buff:GetModifierPreAttack_CriticalStrike(params)
    if IsServer() and params.target and not params.target.IsBuilding then return end -- an item on the ground
    if IsServer() then
        if not params or not params.target or params.target:IsNull() then return end
        local parent = self:GetParent()
        local caster = self:GetCaster()
        if not parent or parent:IsNull() or not caster or caster:IsNull() then return end
        if parent:GetTeamNumber() ~= caster:GetTeamNumber() then return end
        if not parent:IsHero() then return end
        if not params.target:HasModifier("modifier_evelone_w_smoke_buff") then return end
        local ability = self:GetAbility()
        local crit_chance = (ability and not ability:IsNull()) and ability:GetSpecialValueFor("crit_chance") or (self.crit_chance or 0)
        local crit_bonus = (ability and not ability:IsNull()) and ability:GetSpecialValueFor("crit_bonus") or (self.crit_bonus or 0)
        if self:RollChance(crit_chance) then
            self.records = self.records or {}
            self.records[params.record] = true
            return crit_bonus
        end
    end
end

function modifier_evelone_w_smoke_buff:GetModifierProcAttack_Feedback( params )
	if IsServer() and params.target and not params.target.IsBuilding then return end -- an item on the ground
	if IsServer() then
		if not params or not self.records or not self.records[params.record] then return end
		self.records[params.record] = nil
		if params.target and not params.target:IsNull() then
			self:PlayEffects( params.target )
		end
	end
end

function modifier_evelone_w_smoke_buff:OnAttackRecordDestroy( params )
	if not IsServer() then return end
	if params and self.records and params.record then
		self.records[params.record] = nil
	end
end

function modifier_evelone_w_smoke_buff:PlayEffects( target )
	local parent = self:GetParent()
	if not parent or parent:IsNull() or not target or target:IsNull() then return end
	local particle_cast = "particles/units/heroes/hero_phantom_assassin_persona/pa_persona_crit_impact.vpcf"
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_ABSORIGIN_FOLLOW, target )
	ParticleManager:SetParticleControlEnt(
		effect_cast,
		0,
		target,
		PATTACH_POINT_FOLLOW,
		"attach_hitloc",
		target:GetOrigin(),
		true
	)
	local dir = parent:GetOrigin() - target:GetOrigin()
	if dir:Length2D() > 0.001 then
		dir = dir:Normalized()
	else
		dir = parent:GetForwardVector()
	end
	ParticleManager:SetParticleControlForward( effect_cast, 1, dir )
	ParticleManager:ReleaseParticleIndex( effect_cast )
    target:EmitSound("evelone_w_hit")
end

function modifier_evelone_w_smoke_buff:RollChance( chance )
	local rand = math.random()
	if rand < chance / 100 then
		return true
	end
	return false
end