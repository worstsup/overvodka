LinkLuaModifier("modifier_sasavot_r_new", "heroes/sasavot/sasavot_r_new.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_sasavot_r_new_secondary", "heroes/sasavot/sasavot_r_new.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_sasavot_r_new_secondary_self", "heroes/sasavot/sasavot_r_new.lua", LUA_MODIFIER_MOTION_NONE)
sasavot_r_new = class({})

function sasavot_r_new:Precache(context)
	PrecacheResource("particle", "particles/heroes/sasavot/sasavot_r_new_debuff_overhead.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_demonartist/hero_demonartist_track_shield.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_phantom_assassin/phantom_assassin_crit_impact.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/lifestealer/ls_ti10_immortal/ls_ti10_immortal_infest_radial_burst_blood.vpcf", context)
end



function sasavot_r_new:GetCastRange(location, target)
    local range = self:GetSpecialValueFor("cast_range")
    if GetMapName() == "overvodka_5x5" then
        range = range - range * self:GetSpecialValueFor("dota_range_pct") * 0.01
    end
    return range
end

function sasavot_r_new:OnSpellStart()
    if not IsServer() then return end
    local target = self:GetCursorTarget()
    local caster = self:GetCaster()

    if target:TriggerSpellAbsorb(self) then return end
    local player = caster:GetPlayerOwner()
    if player then EmitSoundOnClient("sasavot_r_new_start", player) end
    if GetMapName() == "overvodka_5x5" then
        self:ApplyMark(target, true)
    else
        self:ApplyMark(target, false)
    end
end

function sasavot_r_new:ApplyMark(target, active)
    local name = active and "modifier_sasavot_r_new_secondary" or "modifier_sasavot_r_new"
    local duration = active and self:GetSpecialValueFor("dur_tooltip") or -1
    local mark = target:FindModifierByNameAndCaster(name, self:GetCaster())
    if IsValid(mark) then
        mark:SetDuration(duration, true)
        mark:ForceRefresh()
    else
        target:AddNewModifier(self:GetCaster(), self, name, {duration = duration})
    end
end

modifier_sasavot_r_new = class({})

function modifier_sasavot_r_new:IsDebuff() return true end
function modifier_sasavot_r_new:IsPurgable() return false end
function modifier_sasavot_r_new:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_sasavot_r_new:IsHidden()
    return true
end
function modifier_sasavot_r_new:OnCreated()
    if not IsServer() then return end

    self.caster = self:GetCaster()
    self.target = self:GetParent()
    self:PlayEffects()
    self:StartIntervalThink(0.2)
end

function modifier_sasavot_r_new:OnIntervalThink()
    if not IsServer() then return end
    if not IsValid(self:GetAbility(), self.caster, self.target) then
        self:Destroy()
        return
    end
    if self.target:IsAlive() and self.caster:IsAlive() then
        AddFOWViewer(self.caster:GetTeamNumber(), self.target:GetAbsOrigin(), 300, 0.25, false)
        local shard = self.target:FindModifierByNameAndCaster("modifier_sasavot_shard", self.caster)
        if IsValid(shard) then
            self:GetAbility():ApplyMark(self.target, true)
            self:Destroy()
        end
    else
        self:Destroy()
    end
end

function modifier_sasavot_r_new:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end

function modifier_sasavot_r_new:OnTakeDamage(params)
    if not IsServer() or not IsValid(self:GetAbility(), self.caster, self.target, params.unit) then return end
    if params.attacker == self.target and params.unit ~= self.caster and params.unit ~= self.target
        and params.unit:GetTeamNumber() ~= self.target:GetTeamNumber() and params.unit:IsRealHero() and params.damage > 0 then
        self:GetAbility():ApplyMark(self.target, true)
        self:Destroy()
    end
end

function modifier_sasavot_r_new:PlayEffects()
    local particle_cast = "particles/heroes/sasavot/sasavot_r_new_debuff_overhead.vpcf"
    local effect_cast = ParticleManager:CreateParticleForTeam( particle_cast, PATTACH_OVERHEAD_FOLLOW, self:GetParent(), self:GetCaster():GetTeamNumber() )

    self:AddParticle(
        effect_cast,
        false,
        false,
        -1,
        false,
        false
    )
end
modifier_sasavot_r_new_secondary_self = class({})

function modifier_sasavot_r_new_secondary_self:OnCreated()
    if not IsServer() then return end
    self.marks = {}
    self.records = {}
end

function modifier_sasavot_r_new_secondary_self:IsHidden()
	return false
end
function modifier_sasavot_r_new_secondary_self:IsPurgable()
	return false
end

function modifier_sasavot_r_new_secondary_self:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
	}
end

function modifier_sasavot_r_new_secondary_self:GetModifierPreAttack_CriticalStrike( params )
	if IsServer() and params.target and not params.target.IsBuilding then return end -- an item on the ground
	if IsServer() and IsValid(params.target, self:GetAbility()) then
		local mark = params.target:FindModifierByNameAndCaster("modifier_sasavot_r_new_secondary", self:GetParent())
		if IsValid(mark) then
			if params.record ~= nil then self.records[params.record] = true end
			return self:GetAbility():GetSpecialValueFor( "damage_bonus" )
		end
	end
end

function modifier_sasavot_r_new_secondary_self:GetModifierProcAttack_Feedback( params )
	if IsServer() then
		if self.records[params.record] then
			self.records[params.record] = nil
			self:PlayEffects( params.target )
		end
	end
end

function modifier_sasavot_r_new_secondary_self:OnAttackRecordDestroy(params)
    if not IsServer() then return end
    self.records[params.record] = nil
end


function modifier_sasavot_r_new_secondary_self:PlayEffects( target )
	local particle_cast = "particles/units/heroes/hero_phantom_assassin/phantom_assassin_crit_impact.vpcf"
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
	ParticleManager:SetParticleControl( effect_cast, 1, target:GetAbsOrigin() )
	ParticleManager:SetParticleControlForward( effect_cast, 1, (self:GetParent():GetAbsOrigin()-target:GetAbsOrigin()):Normalized() )
	ParticleManager:ReleaseParticleIndex( effect_cast )
end

modifier_sasavot_r_new_secondary = class({})

function modifier_sasavot_r_new_secondary:IsDebuff() return true end
function modifier_sasavot_r_new_secondary:IsPurgable() return false end
function modifier_sasavot_r_new_secondary:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_sasavot_r_new_secondary:OnCreated()
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.target = self:GetParent()
    self:ResetMark()
    EmitSoundOn("sasavot_r_tick", self.target)
end

function modifier_sasavot_r_new_secondary:ResetMark()
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    self.damage_needed = self:GetAbility():GetSpecialValueFor("damage_needed")
    self:SetStackCount(self.damage_needed)
    self:StartIntervalThink(0.5)
    self.started_at = GameRules:GetGameTime()
    self.damageDealt = false
    local buff = self.caster:FindModifierByNameAndCaster("modifier_sasavot_r_new_secondary_self", self.caster)
    local duration = math.max(self:GetRemainingTime(), IsValid(buff) and buff:GetRemainingTime() or 0)
    self.attack_buff = self.caster:AddNewModifier(self.caster, self:GetAbility(), "modifier_sasavot_r_new_secondary_self", {duration = duration})
    if IsValid(self.attack_buff) then self.attack_buff.marks[self] = true end
end

function modifier_sasavot_r_new_secondary:OnRefresh()
    if not IsServer() then return end
    self:ResetMark()
end

function modifier_sasavot_r_new_secondary:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_PROPERTY_BONUS_VISION_PERCENTAGE,
        MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE,
    }
end

function modifier_sasavot_r_new_secondary:GetModifierDamageOutgoing_Percentage()
    return self:GetPenalty()
end

function modifier_sasavot_r_new_secondary:GetBonusVisionPercentage( params )
    return self:GetPenalty()
end

function modifier_sasavot_r_new_secondary:GetPenalty()
    local elapsed = math.max(0, self:GetDuration() - self:GetRemainingTime())
    return math.max(-100, -30 * math.floor(elapsed / 4))
end

function modifier_sasavot_r_new_secondary:OnTakeDamage(params)
    if not IsServer() then return end
    if params.attacker == self.target and params.unit == self.caster and params.damage > 0 then
        self.damage_needed = self.damage_needed - params.damage
        if self.damage_needed <= 0 then
            self.damageDealt = true
            self:Destroy()
            return
        end
        self:SetStackCount(self.damage_needed)
    end
end

function modifier_sasavot_r_new_secondary:OnIntervalThink()
    if not IsServer() then return end
    if not IsValid(self:GetAbility(), self.target, self.caster) or not self.target:IsAlive() or not self.caster:IsAlive() then
        self:Destroy()
        return
    end
    if self.damage_needed <= 0 then
        self:Destroy()
        return
    end
    AddFOWViewer(self.caster:GetTeamNumber(), self.target:GetAbsOrigin(), 300 + (GameRules:GetGameTime() - self.started_at) * 15, 0.5, false)
    local distance = (self.target:GetAbsOrigin() - self.caster:GetAbsOrigin()):Length2D()
    if distance > self.radius then
        self:Destroy()
    end
end

function modifier_sasavot_r_new_secondary:OnDestroy()
    if not IsServer() then return end
    if IsValid(self.attack_buff) then
        self.attack_buff.marks[self] = nil
        if not next(self.attack_buff.marks) then self.attack_buff:Destroy() end
    end
    if not IsValid(self.target) then return end
    local otherMark = false
    for _, mark in ipairs(self.target:FindAllModifiersByName("modifier_sasavot_r_new_secondary")) do
        if mark ~= self and IsValid(mark) then otherMark = true; break end
    end
    if not otherMark then StopSoundOn("sasavot_r_tick", self.target) end
    if not IsValid(self:GetAbility(), self.caster) or not self.target:IsAlive() or not self.caster:IsAlive() then return end
    local distance = (self.target:GetAbsOrigin() - self.caster:GetAbsOrigin()):Length2D()
    if self:GetRemainingTime() <= 0 and distance <= self.radius and not self.damageDealt then
        local effect_cast = ParticleManager:CreateParticle( "particles/econ/items/lifestealer/ls_ti10_immortal/ls_ti10_immortal_infest_radial_burst_blood.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.target )
        ParticleManager:SetParticleControl(effect_cast, 0, self.target:GetAbsOrigin())
        ParticleManager:ReleaseParticleIndex( effect_cast )
        self.damage_needed = self.target:GetMaxHealth() * self:GetAbility():GetSpecialValueFor("dmg_pct") * 0.01
        ApplyDamage({victim = self.target, attacker = self.caster, damage = self.damage_needed, damage_type = DAMAGE_TYPE_PURE, damage_flags = DOTA_DAMAGE_FLAG_NO_DAMAGE_MULTIPLIERS, ability = self:GetAbility()})
        EmitGlobalSound("sasavot_r_success")
    end
end
function modifier_sasavot_r_new_secondary:GetEffectName()
    return "particles/units/heroes/hero_demonartist/hero_demonartist_track_shield.vpcf"
end

function modifier_sasavot_r_new_secondary:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end