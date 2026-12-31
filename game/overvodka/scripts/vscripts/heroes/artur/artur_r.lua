LinkLuaModifier("modifier_artur_r_rage", "heroes/artur/artur_r", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_artur_r_silence", "heroes/artur/artur_r", LUA_MODIFIER_MOTION_NONE)

artur_r = class({})

local ASK = "particles/heroes/artur/artur_ask.vpcf"
local NAME = "particles/heroes/artur/artur_name.vpcf"
local AREA = "particles/units/heroes/hero_silencer/silencer_curse_aoe.vpcf"
local RAGE = "particles/units/heroes/hero_bloodseeker/bloodseeker_bloodrage.vpcf"
local ANSWERS = 5

function artur_r:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/artur_sounds.vsndevts", context)
    for _, name in pairs({ ASK, NAME, AREA, RAGE, "particles/generic_gameplay/generic_silenced.vpcf" }) do
        PrecacheResource("particle", name, context)
    end
    for i = 1, ANSWERS do
        PrecacheResource("particle", "particles/heroes/artur/artur_answer_" .. i .. ".vpcf", context)
    end
end

-- the test is for everyone around him, so there is nothing to aim
function artur_r:GetCastRange(location, target)
    return self:GetSpecialValueFor("radius")
end

local function Overhead(name, unit)
    local particle = ParticleManager:CreateParticle(name, PATTACH_OVERHEAD_FOLLOW, unit)
    ParticleManager:ReleaseParticleIndex(particle)
end

function artur_r:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local point = caster:GetAbsOrigin()
    local radius = self:GetSpecialValueFor("radius")

    caster:EmitSound("artur_ask")
    Overhead(ASK, caster)
    local area = ParticleManager:CreateParticle(AREA, PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:SetParticleControl(area, 0, point)
    ParticleManager:SetParticleControl(area, 1, Vector(radius, radius, radius))
    ParticleManager:ReleaseParticleIndex(area)

    -- everyone who heard the question has to answer, running away does not help
    local asked = FindUnitsInRadius(caster:GetTeamNumber(), point, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_ANY_ORDER, false)
    Timers:CreateTimer(self:GetSpecialValueFor("answer_delay"), function()
        if self:IsNull() or caster:IsNull() or not caster:IsAlive() then return end
        self:CheckAnswers(asked)
    end)
end

function artur_r:CheckAnswers(asked)
    local caster = self:GetCaster()
    local heroes, others = 0, 0
    local answer = RandomInt(0, ANSWERS - 1)
    local silence = self:GetSpecialValueFor("silence_duration")
    local damage = self:GetSpecialValueFor("wrong_damage")
    for _, enemy in pairs(asked) do
        if not enemy:IsNull() and enemy:IsAlive() then
            if enemy:IsRealHero() then
                heroes = heroes + 1
            else
                others = others + 1
            end
            if enemy:IsHero() or others <= 3 then
                Overhead("particles/heroes/artur/artur_answer_" .. (answer % ANSWERS + 1) .. ".vpcf", enemy)
                answer = answer + 1
                enemy:EmitSound("artur_wrong")
            end
            -- a wrong answer hurts, with the scepter it also silences
            if not enemy:IsMagicImmune() then
                if silence > 0 then enemy:AddNewModifier(caster, self, "modifier_artur_r_silence", { duration = silence * (1 - enemy:GetStatusResistance()) }) end
                ApplyDamage({
                    victim = enemy,
                    attacker = caster,
                    damage = damage,
                    damage_type = DAMAGE_TYPE_MAGICAL,
                    ability = self,
                })
            end
        end
    end
    if heroes + others == 0 then return end

    caster:StartGesture(ACT_DOTA_CAST_ABILITY_4_END)
    caster:EmitSound("artur_name")
    Overhead(NAME, caster)
    local rage = caster:AddNewModifier(caster, self, "modifier_artur_r_rage", { duration = self:GetSpecialValueFor("duration") })
    if rage then rage:SetStackCount(math.max(heroes, 1)) end
end

modifier_artur_r_rage = class({})

function modifier_artur_r_rage:IsHidden() return false end
function modifier_artur_r_rage:IsDebuff() return false end
function modifier_artur_r_rage:IsPurgable() return false end

function modifier_artur_r_rage:OnCreated()
    self:OnRefresh()
    if not IsServer() then return end
    local parent = self:GetParent()
    local particle = ParticleManager:CreateParticle(RAGE, PATTACH_POINT_FOLLOW, parent)
    ParticleManager:SetParticleControlEnt(particle, 0, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
    self:AddParticle(particle, false, false, -1, false, false)
    -- the music comes in after he has said his name
    self:StartIntervalThink(1.2)
end

function modifier_artur_r_rage:OnIntervalThink()
    self:StartIntervalThink(-1)
    self:GetParent():EmitSound("artur_music")
end

function modifier_artur_r_rage:OnDestroy()
    if not IsServer() then return end
    self:GetParent():StopSound("artur_music")
end

function modifier_artur_r_rage:OnRefresh()
    local ability = self:GetAbility()
    if not ability then return end
    self.damage = ability:GetSpecialValueFor("bonus_damage")
    self.damage_hero = ability:GetSpecialValueFor("bonus_damage_per_hero")
    self.move = ability:GetSpecialValueFor("move_speed")
    self.move_hero = ability:GetSpecialValueFor("move_speed_per_hero")
    self.attack = ability:GetSpecialValueFor("attack_speed")
    self.attack_hero = ability:GetSpecialValueFor("attack_speed_per_hero")
end

function modifier_artur_r_rage:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
    }
end

-- one stack is the first wrong answer, every other hero adds on top
function modifier_artur_r_rage:Extra()
    return math.max(self:GetStackCount() - 1, 0)
end

function modifier_artur_r_rage:GetModifierPreAttack_BonusDamage()
    return (self.damage or 0) + (self.damage_hero or 0) * self:Extra()
end

function modifier_artur_r_rage:GetModifierMoveSpeedBonus_Percentage()
    return (self.move or 0) + (self.move_hero or 0) * self:Extra()
end

function modifier_artur_r_rage:GetModifierAttackSpeedBonus_Constant()
    return (self.attack or 0) + (self.attack_hero or 0) * self:Extra()
end

modifier_artur_r_silence = class({})

function modifier_artur_r_silence:IsHidden() return false end
function modifier_artur_r_silence:IsDebuff() return true end
function modifier_artur_r_silence:IsPurgable() return true end
function modifier_artur_r_silence:GetEffectName() return "particles/generic_gameplay/generic_silenced.vpcf" end
function modifier_artur_r_silence:GetEffectAttachType() return PATTACH_OVERHEAD_FOLLOW end

function modifier_artur_r_silence:CheckState()
    return { [MODIFIER_STATE_SILENCED] = true }
end
