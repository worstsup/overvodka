LinkLuaModifier("modifier_item_cheaters_glasses", "items/cheaters_glasses", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_cheaters_glasses_active", "items/cheaters_glasses", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_cheaters_glasses_debuff", "items/cheaters_glasses", LUA_MODIFIER_MOTION_NONE)

item_cheaters_glasses = class({})

function item_cheaters_glasses:GetIntrinsicModifierName()
    return "modifier_item_cheaters_glasses"
end

function item_cheaters_glasses:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    caster:AddNewModifier(caster, self, "modifier_item_cheaters_glasses_active", {duration = self:GetSpecialValueFor("invis_duration")})
    EmitSoundOn("cheaters_glasses", caster)
    local p = ParticleManager:CreateParticle("particles/generic_hero_status/status_invisibility_start.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:ReleaseParticleIndex(p)
    local p = ParticleManager:CreateParticle("particles/units/heroes/hero_bounty_hunter/bounty_hunter_windwalk.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(p, 0, caster:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(p)
end

modifier_item_cheaters_glasses_active = class({})

function modifier_item_cheaters_glasses_active:IsHidden() return self:GetStackCount() == 1 end
function modifier_item_cheaters_glasses_active:IsPurgable() return false end

function modifier_item_cheaters_glasses_active:OnCreated()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.attack_record = nil
    self.attack_consumed = false
    self:SetStackCount(0)
    self:OnRefresh()
end

function modifier_item_cheaters_glasses_active:OnRefresh()
    if not self.ability then return end
    self.movespeed = self.ability:GetSpecialValueFor("bonus_movement_speed")
    self.damage = self.ability:GetSpecialValueFor("invis_damage")
    self.debuff_duration = self.ability:GetSpecialValueFor("debuff_duration")
end

function modifier_item_cheaters_glasses_active:CheckState()
    if self:GetStackCount() == 1 then return {} end

	return {
		[MODIFIER_STATE_INVISIBLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
	}
end

function modifier_item_cheaters_glasses_active:DeclareFunctions()
    return {
		MODIFIER_EVENT_ON_ATTACK,
        MODIFIER_EVENT_ON_ATTACK_FAIL,
        MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
		MODIFIER_EVENT_ON_ABILITY_EXECUTED,
        MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL,
		MODIFIER_PROPERTY_INVISIBILITY_LEVEL,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
	}
end

function modifier_item_cheaters_glasses_active:OnAbilityExecuted(params)
	if not IsServer() then return end
	if params.unit~=self.parent then return end
    if self:GetStackCount() == 1 then return end
	self:Destroy()
end

function modifier_item_cheaters_glasses_active:OnAttack(params)
	if not IsServer() then return end
    if params.attacker~=self.parent then return end
    if self:GetStackCount() == 1 then return end
    if not IsValid(self.ability, params.target) then return end
    if not params.record or params.record == -1 then
        self:Destroy()
        return
    end

    self:SetStackCount(1)
    self.attack_record = params.record
    self:SetDuration(-1, true)
end

function modifier_item_cheaters_glasses_active:GetModifierInvisibilityLevel()
    if self:GetStackCount() == 1 then return 0 end
    return 1
end

function modifier_item_cheaters_glasses_active:GetModifierMoveSpeedBonus_Percentage()
    if self:GetStackCount() == 1 then return 0 end
    return self.movespeed
end

function modifier_item_cheaters_glasses_active:GetModifierProcAttack_BonusDamage_Physical(params)
    if not IsServer() then return end
    if IsServer() and params.target and not params.target.IsBuilding then return end -- an item on the ground
    if self.attack_consumed then return 0 end
    if params.attacker ~= self.parent then return end
    if params.record ~= self.attack_record then return end
    if not IsValid(self.parent, self.ability, params.target) then return 0 end
    if params.target:IsBuilding() or params.target:IsOther() or params.target:IsWard() then return 0 end

    self.attack_consumed = true
    EmitSoundOn("DOTA_Item.SilverEdge.Target", params.target)
    params.target:AddNewModifier(self.parent, self.ability, "modifier_item_cheaters_glasses_debuff", {duration = self.debuff_duration})

    return self.damage
end

function modifier_item_cheaters_glasses_active:OnAttackFail(params)
    if not IsServer() then return end
    if params.attacker ~= self.parent then return end
    if params.record ~= self.attack_record then return end

    self:Destroy()
end

function modifier_item_cheaters_glasses_active:OnAttackRecordDestroy(params)
    if not IsServer() then return end
    if params.record ~= self.attack_record then return end

    self:Destroy()
end


modifier_item_cheaters_glasses_debuff = class({})

function modifier_item_cheaters_glasses_debuff:IsHidden() return false end
function modifier_item_cheaters_glasses_debuff:IsDebuff() return true end
function modifier_item_cheaters_glasses_debuff:IsPurgable() return true end

function modifier_item_cheaters_glasses_debuff:CheckState()
    return {
        [MODIFIER_STATE_PASSIVES_DISABLED] = true,
        [MODIFIER_STATE_PROVIDES_VISION] = true,
    }
end

function modifier_item_cheaters_glasses_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PROVIDES_FOW_POSITION,
    }
end

function modifier_item_cheaters_glasses_debuff:GetModifierProvidesFOWVision()
    return 1
end

function modifier_item_cheaters_glasses_debuff:OnCreated()
    self.parent = self:GetParent()
    self.caster = self:GetCaster()
    self.ability = self:GetAbility()
    if not IsServer() then return end
    self:StartIntervalThink(0.1)
    self.p = ParticleManager:CreateParticle("particles/items3_fx/silver_edge.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
    self:AddParticle(self.p, false, false, -1, false, false)
end

function modifier_item_cheaters_glasses_debuff:OnIntervalThink()
    if not IsServer() then return end
    if not IsValid(self.parent, self.caster, self.ability) or not self.parent:IsAlive() then
        self:Destroy()
        return
    end

    AddFOWViewer(self.caster:GetTeamNumber(), self.parent:GetAbsOrigin(), 150, 0.15, false)
    self.parent:AddNewModifier(self.caster, self.ability, "modifier_truesight", {duration = 0.15})
end


modifier_item_cheaters_glasses = class({})

function modifier_item_cheaters_glasses:IsHidden() return true end
function modifier_item_cheaters_glasses:IsPurgable() return false end
function modifier_item_cheaters_glasses:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_cheaters_glasses:OnCreated()
    self.ability = self:GetAbility()
    self.parent = self:GetParent()
    self:OnRefresh()
    if not IsServer() then return end
    self.crosshair_particles = {}
    self:StartIntervalThink(0.1)
end

function modifier_item_cheaters_glasses:OnRefresh()
    if not self.ability then return end
    self.damage = self.ability:GetSpecialValueFor("bonus_damage")
    self.attack_speed = self.ability:GetSpecialValueFor("bonus_attack_speed")
    self.radius = self.ability:GetSpecialValueFor("true_sight_radius")
end

function modifier_item_cheaters_glasses:DestroyCrosshairParticle(enemy)
    if not self.crosshair_particles or not self.crosshair_particles[enemy] then return end

    ParticleManager:DestroyParticle(self.crosshair_particles[enemy], false)
    ParticleManager:ReleaseParticleIndex(self.crosshair_particles[enemy])
    self.crosshair_particles[enemy] = nil
end

function modifier_item_cheaters_glasses:DestroyAllCrosshairParticles()
    if not self.crosshair_particles then return end

    for enemy,_ in pairs(self.crosshair_particles) do
        self:DestroyCrosshairParticle(enemy)
    end
end

function modifier_item_cheaters_glasses:OnIntervalThink()
    if not IsServer() then return end
    if not IsValid(self.ability, self.parent) then
        self:DestroyAllCrosshairParticles()
        self:Destroy()
        return
    end
    if self.parent:IsIllusion() then return end

    local active_crosshairs = {}
    local enemies = FindUnitsInRadius(self.parent:GetTeamNumber(), self.parent:GetAbsOrigin(), nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_ANY_ORDER, false)
    for _,enemy in pairs(enemies) do
        local was_invisible = enemy:IsInvisible()
        enemy:AddNewModifier(self.parent, self.ability, "modifier_truesight", {duration = 0.15})
        if was_invisible then
            active_crosshairs[enemy] = true
            if not self.crosshair_particles[enemy] then
                self.crosshair_particles[enemy] = ParticleManager:CreateParticleForTeam("particles/items/cheaters_glasses.vpcf", PATTACH_ABSORIGIN_FOLLOW, enemy, self.parent:GetTeamNumber())
                ParticleManager:SetParticleControlEnt(self.crosshair_particles[enemy], 0, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", enemy:GetAbsOrigin(), true)
            end
        end
    end

    for enemy,_ in pairs(self.crosshair_particles) do
        if not active_crosshairs[enemy] then
            self:DestroyCrosshairParticle(enemy)
        end
    end
end

function modifier_item_cheaters_glasses:OnDestroy()
    if not IsServer() then return end
    self:DestroyAllCrosshairParticles()
end

function modifier_item_cheaters_glasses:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
    }
end

function modifier_item_cheaters_glasses:GetModifierPreAttack_BonusDamage()
    if not self.ability then return end
    return self.damage
end

function modifier_item_cheaters_glasses:GetModifierAttackSpeedBonus_Constant()
    if not self.ability then return end
    return self.attack_speed
end
