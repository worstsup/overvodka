LinkLuaModifier("modifier_bratishkin_r_dota_debuff", "heroes/bratishkin/bratishkin_r_dota", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bratishkin_r_dota_shard", "heroes/bratishkin/bratishkin_r_dota", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bratishkin_r_dota_buff", "heroes/bratishkin/bratishkin_r_dota", LUA_MODIFIER_MOTION_NONE)

local sound_index = 0

bratishkin_r_dota = class({})

function bratishkin_r_dota:Precache(context)
    PrecacheResource("particle", "particles/heroes/bratishkin/bratishkin_r_stack_impact.vpcf", context)
    PrecacheResource("soundfile", "soundevents/heroes/bratishkin_sounds.vsndevts", context)
end

function bratishkin_r_dota:GetIntrinsicModifierName()
    return "modifier_bratishkin_r_dota_shard"
end

function bratishkin_r_dota:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    if not caster or caster:IsNull() or not target or target:IsNull() then return end
    if target:TriggerSpellAbsorb(self) then return end

    if not caster:HasModifier("modifier_bratishkin_r_dota_buff") then
        caster:AddNewModifier(caster, self, "modifier_bratishkin_r_dota_buff", {duration = -1})
    end
    if not target:IsHero() then return end
    local modifier = target:FindModifierByNameAndCaster("modifier_bratishkin_r_dota_debuff", caster)
    local is_new = false
    if not modifier then
        modifier = target:AddNewModifier(
            caster,
            self,
            "modifier_bratishkin_r_dota_debuff",
            {duration = -1}
        )
        is_new = true
    end
    if modifier and not modifier:IsNull() then
        if is_new then
            modifier:SetStackCount(1)
        else
            modifier:IncrementStackCount()
        end
        modifier:ForceRefresh()
    end
end

modifier_bratishkin_r_dota_buff = class({})
function modifier_bratishkin_r_dota_buff:IsHidden() return true end
function modifier_bratishkin_r_dota_buff:IsPurgable() return false end
function modifier_bratishkin_r_dota_buff:RemoveOnDeath() return false end
function modifier_bratishkin_r_dota_buff:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT end

function modifier_bratishkin_r_dota_buff:OnCreated()
    if not IsServer() then return end
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        self.bonus_dmg_pct = ability:GetSpecialValueFor("bonus_dmg_pct")
    end
end

function modifier_bratishkin_r_dota_buff:OnRefresh()
    self:OnCreated()
end

function modifier_bratishkin_r_dota_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK
    }
end

function modifier_bratishkin_r_dota_buff:GetModifierPreAttack_CriticalStrike( params )
	if not IsServer() then return end
	if IsServer() and params.target and not params.target.IsBuilding then return end -- an item on the ground
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end
    if not params or not params.target or params.target:IsNull() then return end

    local modifier = params.target:FindModifierByNameAndCaster("modifier_bratishkin_r_dota_debuff", parent)
    if modifier and not modifier:IsNull() and modifier:GetStackCount() > 0 then
        self.record = params.record
        local ability = self:GetAbility()
        local bonus_dmg_pct = (ability and not ability:IsNull()) and ability:GetSpecialValueFor("bonus_dmg_pct") or self.bonus_dmg_pct or 0
        return modifier:GetStackCount() * bonus_dmg_pct + 100
    end
end

function modifier_bratishkin_r_dota_buff:GetModifierProcAttack_Feedback( params )
	if IsServer() then
		if self.record then
			self.record = nil
		end
	end
end

modifier_bratishkin_r_dota_debuff = class({})

function modifier_bratishkin_r_dota_debuff:IsHidden() return false end
function modifier_bratishkin_r_dota_debuff:IsDebuff() return true end
function modifier_bratishkin_r_dota_debuff:IsPurgable() return false end
function modifier_bratishkin_r_dota_debuff:RemoveOnDeath() return false end
function modifier_bratishkin_r_dota_debuff:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT end

function modifier_bratishkin_r_dota_debuff:OnCreated()
    if not IsServer() then return end
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        self.bonus_dmg_pct = ability:GetSpecialValueFor("bonus_dmg_pct")
    end
    self:SetHasCustomTransmitterData(true)
end

function modifier_bratishkin_r_dota_debuff:OnRefresh()
    if not IsServer() then return end
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        self.bonus_dmg_pct = ability:GetSpecialValueFor("bonus_dmg_pct")
        self:SendBuffRefreshToClients()
    end
end

function modifier_bratishkin_r_dota_debuff:AddCustomTransmitterData()
    return {
        bonus_dmg_pct = self.bonus_dmg_pct or 0,
    }
end

function modifier_bratishkin_r_dota_debuff:HandleCustomTransmitterData(data)
    self.bonus_dmg_pct = data.bonus_dmg_pct or 0
end

function modifier_bratishkin_r_dota_debuff:OnStackCountChanged(previous_stacks)
    if not IsServer() then return end
    if self:GetStackCount() <= (previous_stacks or 0) then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end

    local effect = ParticleManager:CreateParticle("particles/heroes/bratishkin/bratishkin_r_stack_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:ReleaseParticleIndex(effect)

    if sound_index == 0 then
        EmitSoundOn("bratishkin_r_1", parent)
        sound_index = 1
    elseif sound_index == 1 then
        EmitSoundOn("bratishkin_r_2", parent)
        sound_index = 2
    else
        EmitSoundOn("bratishkin_r_3", parent)
        sound_index = 0
    end
end

function modifier_bratishkin_r_dota_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOOLTIP,
    }
end

function modifier_bratishkin_r_dota_debuff:OnTooltip()
    local ability = self:GetAbility()
    local bonus_dmg_pct = (ability and not ability:IsNull()) and ability:GetSpecialValueFor("bonus_dmg_pct") or (self.bonus_dmg_pct or 0)
    return self:GetStackCount() * bonus_dmg_pct
end

function modifier_bratishkin_r_dota_debuff:GetTexture()
    return "bratishkin_r"
end


modifier_bratishkin_r_dota_shard = class({})

function modifier_bratishkin_r_dota_shard:IsHidden() return true end
function modifier_bratishkin_r_dota_shard:IsPurgable() return false end
function modifier_bratishkin_r_dota_shard:RemoveOnDeath() return false end

function modifier_bratishkin_r_dota_shard:DeclareFunctions()
    return { MODIFIER_EVENT_ON_ATTACK_LANDED }
end

function modifier_bratishkin_r_dota_shard:OnAttackLanded(params)
    if not IsServer() then return end
    if params.target and not params.target.IsBuilding then return end -- an item on the ground
    local parent = self:GetParent()
    local ability = self:GetAbility()
    if not parent or parent:IsNull() or not ability or ability:IsNull() then return end
    if ability:GetLevel() <= 0 or ability:IsHidden() then return end
    if params.attacker ~= parent then return end
    if parent:IsIllusion() then return end
    if not params.target or params.target:IsNull() or not params.target:IsAlive() then return end
    if not params.target:IsHero() or params.target:GetTeamNumber() == parent:GetTeamNumber() then return end
    if not parent:HasShard() then return end

    local attacks_needed = ability:GetSpecialValueFor("attacks_needed")
    if not attacks_needed or attacks_needed <= 0 then return end

    self.attack_count = (self.attack_count or 0) + 1
    if self.attack_count >= attacks_needed then
        self.attack_count = self.attack_count - attacks_needed
        local caster = parent
        local target = params.target
        if not caster:HasModifier("modifier_bratishkin_r_dota_buff") then
            caster:AddNewModifier(caster, ability, "modifier_bratishkin_r_dota_buff", {duration = -1})
        end
        local modifier = target:FindModifierByNameAndCaster("modifier_bratishkin_r_dota_debuff", caster)
        local is_new = false
        if not modifier then
            modifier = target:AddNewModifier(caster, ability, "modifier_bratishkin_r_dota_debuff", { duration = -1 })
            is_new = true
        end
        if modifier and not modifier:IsNull() then
            if is_new then
                modifier:SetStackCount(1)
            else
                modifier:IncrementStackCount()
            end
            modifier:ForceRefresh()
        end
    end
end
