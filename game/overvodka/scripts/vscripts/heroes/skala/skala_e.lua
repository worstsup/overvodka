LinkLuaModifier("modifier_skala_e", "heroes/skala/skala_e", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_stunned_lua", "modifiers/generic/modifier_generic_stunned_lua", LUA_MODIFIER_MOTION_NONE)

skala_e = class({})

function skala_e:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/skala_sounds.vsndevts", context)
    PrecacheResource("particle", "particles/heroes/skala/skala_e_brow.vpcf", context)
end

function skala_e:GetIntrinsicModifierName()
    return "modifier_skala_e"
end

modifier_skala_e = class({})

function modifier_skala_e:IsHidden() return true end
function modifier_skala_e:IsPurgable() return false end

function modifier_skala_e:DeclareFunctions()
    return { MODIFIER_EVENT_ON_ATTACK_LANDED }
end

function modifier_skala_e:OnAttackLanded(params)
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    local target = params.target
    if params.attacker ~= parent or not ability or ability:IsNull() or not ability:IsCooldownReady() then return end
    if parent:IsIllusion() or parent:PassivesDisabled() then return end
    if not target or target:IsNull() or not target.IsBuilding or not target:IsAlive() then return end
    if target:GetTeamNumber() == parent:GetTeamNumber() or target:IsBuilding() or target:IsOther() then return end

    ability:UseResources(false, false, false, true)

    parent:EmitSound("skala_brow")
    parent:StartGesture(ACT_DOTA_CAST_ABILITY_3)
    local particle = ParticleManager:CreateParticle("particles/heroes/skala/skala_e_brow.vpcf", PATTACH_OVERHEAD_FOLLOW, parent)
    ParticleManager:ReleaseParticleIndex(particle)

    if not target:IsDebuffImmune() then
        target:AddNewModifier(parent, ability, "modifier_generic_stunned_lua", { duration = ability:GetSpecialValueFor("stun_duration") })
    end
    ApplyDamage({
        victim = target,
        attacker = parent,
        damage = ability:GetSpecialValueFor("damage"),
        damage_type = ability:GetAbilityDamageType(),
        ability = ability,
    })
end
