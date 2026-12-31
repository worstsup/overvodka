require("heroes/skala/skala_voice")

LinkLuaModifier("modifier_skala_scepter", "heroes/skala/skala_scepter", LUA_MODIFIER_MOTION_NONE)

local ROCK_MODEL = "models/skala/rock.vmdl"

skala_scepter = class({})

function skala_scepter:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/skala_sounds.vsndevts", context)
    PrecacheResource("model", ROCK_MODEL, context)
end

function skala_scepter:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    caster:Stop()
    SkalaSay(caster, "d")
    caster:AddNewModifier(caster, self, "modifier_skala_scepter", { duration = self:GetSpecialValueFor("duration") })
end

modifier_skala_scepter = class({})

function modifier_skala_scepter:IsHidden() return false end
function modifier_skala_scepter:IsDebuff() return false end
function modifier_skala_scepter:IsPurgable() return false end

function modifier_skala_scepter:OnCreated()
    local ability = self:GetAbility()
    if not ability then return end
    -- heal_pct is the whole amount, spread over the time he is stone
    self.heal_per_second = ability:GetSpecialValueFor("heal_pct") / ability:GetSpecialValueFor("duration")
end

function modifier_skala_scepter:OnRefresh()
    self:OnCreated()
end

function modifier_skala_scepter:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true,
    }
end

function modifier_skala_scepter:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE,
        MODIFIER_PROPERTY_MODEL_CHANGE,
        MODIFIER_PROPERTY_MODEL_SCALE,
    }
end

function modifier_skala_scepter:GetModifierHealthRegenPercentage() return self.heal_per_second end
-- the same rock that comes out of the ground on Q
function modifier_skala_scepter:GetModifierModelChange() return ROCK_MODEL end
function modifier_skala_scepter:GetModifierModelScale() return -30 end
