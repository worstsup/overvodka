LinkLuaModifier("modifier_artur_q_charm", "heroes/artur/artur_q", LUA_MODIFIER_MOTION_NONE)

artur_q = class({})

local WAVE = "particles/units/heroes/hero_queenofpain/queen_scream_of_pain_owner.vpcf"
-- artur_word_N is written with the words of the sound artur_q_N
local WORD = "particles/heroes/artur/artur_word_%d.vpcf"
local PHRASES = 6

function artur_q:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/artur_sounds.vsndevts", context)
    PrecacheResource("particle", WAVE, context)
    PrecacheResource("particle", "particles/heroes/frisk/frisk_q_alt_charm.vpcf", context)
    for i = 1, PHRASES do
        PrecacheResource("particle", string.format(WORD, i), context)
    end
end

-- a shout around him, nothing to aim
function artur_q:GetCastRange(location, target)
    return self:GetSpecialValueFor("radius")
end

function artur_q:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local radius = self:GetSpecialValueFor("radius")
    -- never the same phrase twice in a row
    local phrase = RandomInt(1, self.phrase and PHRASES - 1 or PHRASES)
    if self.phrase and phrase >= self.phrase then phrase = phrase + 1 end
    self.phrase = phrase
    caster:EmitSound("artur_q_" .. phrase)
    local word = ParticleManager:CreateParticle(string.format(WORD, phrase), PATTACH_OVERHEAD_FOLLOW, caster)
    ParticleManager:ReleaseParticleIndex(word)
    local wave = ParticleManager:CreateParticle(WAVE, PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:ReleaseParticleIndex(wave)

    local enemies = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, enemy in pairs(enemies) do
        self:Charm(enemy)
    end
end

function artur_q:Charm(target)
    local caster = self:GetCaster()
    target:AddNewModifier(caster, self, "modifier_artur_q_charm", {
        duration = self:GetSpecialValueFor("charm_duration") * (1 - target:GetStatusResistance()),
    })
    ApplyDamage({
        victim = target,
        attacker = caster,
        damage = self:GetSpecialValueFor("damage"),
        damage_type = self:GetAbilityDamageType(),
        ability = self,
    })
end

modifier_artur_q_charm = class({})

function modifier_artur_q_charm:IsHidden() return false end
function modifier_artur_q_charm:IsDebuff() return true end
function modifier_artur_q_charm:IsPurgable() return true end
function modifier_artur_q_charm:GetEffectName() return "particles/heroes/frisk/frisk_q_alt_charm.vpcf" end
function modifier_artur_q_charm:GetEffectAttachType() return PATTACH_ABSORIGIN_FOLLOW end

function modifier_artur_q_charm:OnCreated()
    if not IsServer() then return end
    self:OnIntervalThink()
    self:StartIntervalThink(0.1)
end

function modifier_artur_q_charm:OnIntervalThink()
    local caster = self:GetCaster()
    if not caster or caster:IsNull() or not caster:IsAlive() then
        self:Destroy()
        return
    end
    self:GetParent():MoveToNPC(caster)
end

function modifier_artur_q_charm:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    if parent and not parent:IsNull() and parent:IsAlive() then parent:Stop() end
end

function modifier_artur_q_charm:CheckState()
    return {
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_MUTED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end
