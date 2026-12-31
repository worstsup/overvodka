require("heroes/gotham/gotham_brilliant")

LinkLuaModifier("modifier_gotham_w", "heroes/gotham/gotham_w", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_stunned_lua", "modifiers/generic/modifier_generic_stunned_lua", LUA_MODIFIER_MOTION_NONE)

local MARK = "particles/heroes/gotham/gotham_blunder.vpcf"
local POP = "particles/heroes/gotham/gotham_blunder_pop.vpcf"
local HIT = "particles/units/heroes/hero_marci/marci_unleash_attack.vpcf"

gotham_w = class({})

function gotham_w:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/gotham_sounds.vsndevts", context)
    for _, name in pairs({ MARK, POP, HIT }) do
        PrecacheResource("particle", name, context)
    end
end

function gotham_w:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    if not target or target:IsNull() or target:TriggerSpellAbsorb(self) then return end
    target:EmitSound("gotham_mark")
    target:AddNewModifier(caster, self, "modifier_gotham_w", { duration = self:GetSpecialValueFor("duration") })
end

function gotham_w:Punish(target)
    local caster = self:GetCaster()
    local multiplier = GothamTakeBrilliant(caster)
    target:EmitSound("gotham_blunder")
    local pop = ParticleManager:CreateParticle(POP, PATTACH_OVERHEAD_FOLLOW, target)
    ParticleManager:ReleaseParticleIndex(pop)
    local center = target:GetAttachmentOrigin(target:ScriptLookupAttachment("attach_hitloc"))
    local hit = ParticleManager:CreateParticle(HIT, PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(hit, 0, center)
    ParticleManager:SetParticleControl(hit, 1, center)
    ParticleManager:ReleaseParticleIndex(hit)
    target:AddNewModifier(caster, self, "modifier_generic_stunned_lua", { duration = self:GetSpecialValueFor("stun_duration") * (1 - target:GetStatusResistance()) })
    ApplyDamage({
        victim = target,
        attacker = caster,
        damage = self:GetSpecialValueFor("damage") * multiplier,
        damage_type = self:GetAbilityDamageType(),
        ability = self,
    })
    if multiplier > 1 then GothamBrilliantKill(caster, target) end
end

-- the next skill of the marked enemy is a blunder
modifier_gotham_w = class({})

function modifier_gotham_w:IsHidden() return false end
function modifier_gotham_w:IsDebuff() return true end
function modifier_gotham_w:IsPurgable() return true end
function modifier_gotham_w:GetEffectName() return MARK end
function modifier_gotham_w:GetEffectAttachType() return PATTACH_OVERHEAD_FOLLOW end

function modifier_gotham_w:DeclareFunctions()
    return { MODIFIER_EVENT_ON_ABILITY_EXECUTED }
end

function modifier_gotham_w:OnAbilityExecuted(event)
    if not IsServer() or event.unit ~= self:GetParent() then return end
    local used, ability = event.ability, self:GetAbility()
    if not used or used:IsNull() or used:IsItem() or used:IsToggle() then return end
    if not ability or ability:IsNull() then return end
    local parent = self:GetParent()
    self:Destroy()
    -- the next frame: his skill has started by then, so a stun does not eat it
    Timers:CreateTimer(0.03, function()
        if ability:IsNull() or parent:IsNull() or not parent:IsAlive() then return end
        if parent:IsInvulnerable() or parent:IsMagicImmune() then return end
        ability:Punish(parent)
    end)
end
