sahur_w = class({})
LinkLuaModifier("modifier_sahur_w", "heroes/sahur/sahur_w", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_sahur_w_stun", "heroes/sahur/sahur_w", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_sahur_w_silence", "heroes/sahur/sahur_w", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_sahur_w_disarm", "heroes/sahur/sahur_w", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_sahur_w_mute", "heroes/sahur/sahur_w", LUA_MODIFIER_MOTION_NONE)

function sahur_w:GetIntrinsicModifierName()
    return "modifier_sahur_w"
end

function sahur_w:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/sahur_sounds.vsndevts", context)
    PrecacheResource("particle", "particles/units/heroes/hero_phantom_assassin/phantom_assassin_crit_impact.vpcf", context)
    PrecacheResource("particle", "particles/heroes/sahur/sahur_w_impact.vpcf", context)
    PrecacheResource("particle", "particles/econ/items/drow/drow_arcana/drow_arcana_silenced_v2.vpcf", context)
    PrecacheResource("particle", "particles/econ/items/invoker/invoker_ti6/invoker_deafening_blast_disarm_ti6_debuff.vpcf", context)
    PrecacheResource("particle", "particles/items4_fx/nullifier_mute.vpcf", context)
    PrecacheResource("particle", "particles/generic_gameplay/generic_bashed.vpcf", context)
end

modifier_sahur_w = class({})

function modifier_sahur_w:IsHidden() return true end
function modifier_sahur_w:IsPurgable() return false end
function modifier_sahur_w:IsDebuff() return false end

function modifier_sahur_w:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_sahur_w:OnAttackLanded(params)
    if not IsServer() then return end
    if params.target and not params.target.IsBuilding then return end -- an item on the ground
    if not params then return end
    local parent = self:GetParent()
    local attacker = params.attacker
    local target = params.target
    local ability = self:GetAbility()

    if not parent or parent:IsNull() or not attacker or attacker:IsNull() or attacker ~= parent then return end
    if not ability or ability:IsNull() or ability:GetLevel() <= 0 or parent:PassivesDisabled() then return end
    if parent:IsIllusion() and not parent:HasShard() then return end
    if not target or target:IsNull() then return end
    if target:GetTeamNumber() == parent:GetTeamNumber() then return end
    if not target:IsAlive() or target:IsMagicImmune() or target:IsDebuffImmune() or target:IsInvulnerable() or target:IsOutOfGame() then return end
    if target:IsBuilding() or target:IsOther() then return end

    local chance = ability:GetSpecialValueFor("chance")
    if chance <= 0 or not RollPercentage(chance) then return end
    if parent:HasShard() and not parent:IsIllusion() then
        local illusion_duration = ability:GetSpecialValueFor("illusion_duration")
        if illusion_duration > 0 then
            local illusions = OvervodkaCreateIllusions(
                parent,
                parent,
                {
                    outgoing_damage = ability:GetSpecialValueFor("illusion_damage_outgoing") - 100,
                    incoming_damage = ability:GetSpecialValueFor("illusion_damage_incoming") - 100,
                    duration = illusion_duration,
                },
                1,
                50,
                false,
                true
            )
            local illusion = illusions and illusions[1]
            if illusion and not illusion:IsNull() and target and not target:IsNull() and target:IsAlive() then
                local target_pos = target:GetAbsOrigin()
                illusion:SetAbsOrigin(target_pos)
                FindClearSpaceForUnit(illusion, target_pos, true)
                illusion:SetOwner(parent)
                local order = {
                    UnitIndex = illusion:entindex(),
                    OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
                    TargetIndex = target:entindex(),
                }
                ExecuteOrderFromTable( order )
            end
        end
    end

    local chosen_modifier
    local chosen_duration
    local random_int = RandomInt(1, 4)
    if random_int == 1 then
        chosen_modifier = "modifier_sahur_w_stun"
        chosen_duration = ability:GetSpecialValueFor("stun_duration")
    elseif random_int == 2 then
        chosen_modifier = "modifier_sahur_w_silence"
        chosen_duration = ability:GetSpecialValueFor("silence_duration")
    elseif random_int == 3 then
        chosen_modifier = "modifier_sahur_w_disarm"
        chosen_duration = ability:GetSpecialValueFor("disarm_duration")
    else
        chosen_modifier = "modifier_sahur_w_mute"
        chosen_duration = ability:GetSpecialValueFor("mute_duration")
    end

    if chosen_modifier and chosen_duration and chosen_duration > 0 and target and not target:IsNull() and target:IsAlive() then
        local actual_duration = chosen_duration * (1 - target:GetStatusResistance())
        if actual_duration > 0 then
            target:AddNewModifier(parent, ability, chosen_modifier, { duration = actual_duration })
        end
        EmitSoundOn("chto", parent)
        local target_origin = target:GetAbsOrigin()
        local particle = ParticleManager:CreateParticle("particles/heroes/sahur/sahur_w_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
        ParticleManager:SetParticleControl(particle, 0, target_origin)
        ParticleManager:SetParticleControl(particle, 1, Vector(50, 0, 0))
        ParticleManager:SetParticleControl(particle, 3, target_origin)
        ParticleManager:ReleaseParticleIndex(particle)
    end
end


modifier_sahur_w_stun = class({})
function modifier_sahur_w_stun:IsHidden() return false end
function modifier_sahur_w_stun:IsPurgable() return true end
function modifier_sahur_w_stun:IsDebuff() return true end

function modifier_sahur_w_stun:GetEffectName()
    return "particles/generic_gameplay/generic_bashed.vpcf"
end
function modifier_sahur_w_stun:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end

function modifier_sahur_w_stun:CheckState()
    return {[MODIFIER_STATE_STUNNED] = true}
end

modifier_sahur_w_silence = class({})
function modifier_sahur_w_silence:IsHidden() return false end
function modifier_sahur_w_silence:IsPurgable() return true end
function modifier_sahur_w_silence:IsDebuff() return true end
function modifier_sahur_w_silence:CheckState()
    return {[MODIFIER_STATE_SILENCED] = true}
end

function modifier_sahur_w_silence:GetEffectName()
    return "particles/econ/items/drow/drow_arcana/drow_arcana_silenced_v2.vpcf"
end
function modifier_sahur_w_silence:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end

modifier_sahur_w_disarm = class({})
function modifier_sahur_w_disarm:IsHidden() return false end
function modifier_sahur_w_disarm:IsPurgable() return true end
function modifier_sahur_w_disarm:IsDebuff() return true end
function modifier_sahur_w_disarm:CheckState()
    return {[MODIFIER_STATE_DISARMED] = true}
end

function modifier_sahur_w_disarm:GetEffectName()
    return "particles/econ/items/invoker/invoker_ti6/invoker_deafening_blast_disarm_ti6_debuff.vpcf"
end
function modifier_sahur_w_disarm:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end

modifier_sahur_w_mute = class({})
function modifier_sahur_w_mute:IsHidden() return false end
function modifier_sahur_w_mute:IsPurgable() return true end
function modifier_sahur_w_mute:IsDebuff() return true end
function modifier_sahur_w_mute:CheckState()
    return {[MODIFIER_STATE_MUTED] = true}
end
function modifier_sahur_w_mute:GetEffectName()
    return "particles/items4_fx/nullifier_mute.vpcf"
end
function modifier_sahur_w_mute:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end