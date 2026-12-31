require("heroes/skala/skala_voice")

LinkLuaModifier("modifier_skala_q_thinker", "heroes/skala/skala_q", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_skala_q_slow", "heroes/skala/skala_q", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_arc_lua", "modifiers/generic/modifier_generic_arc_lua", LUA_MODIFIER_MOTION_BOTH)

local HERO_MODELS = { ["models/skala/skala.vmdl"] = true, ["models/skala/skala_game.vmdl"] = true }
local GLASSES_MODEL = "models/skala/glasses.vmdl"
local GLASSES_TIME = 2 -- how long the glasses stay on after the stomp
local ROCK_MODEL = "models/skala/rock.vmdl"
local ROCK_DEPTH = 60     -- the rock stays near the surface, so that clients never lose sight of it
local ROCK_MIN_SCALE = 0.05 -- it grows out of the ground from this size
local RISE_TIME = 0.15
local STAY_TIME = 1.3
local SINK_TIME = 0.4

skala_q = class({})

function skala_q:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/skala_sounds.vsndevts", context)
    PrecacheResource("particle", "particles/units/heroes/hero_centaur/centaur_warstomp.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_brewmaster/brewmaster_thunder_clap.vpcf", context)
    PrecacheResource("model", ROCK_MODEL, context)
    PrecacheResource("model", GLASSES_MODEL, context)
end

function skala_q:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

-- the glasses are made once and only shown while he stomps
function skala_q:OnUpgrade()
    if not IsServer() or self.glasses then return end
    local caster = self:GetCaster()
    -- an illusion learns its spells before it is marked as one, so wait a moment and give it no glasses
    Timers:CreateTimer(0.1, function()
        if self:IsNull() or caster:IsNull() or self.glasses or caster:IsIllusion() then return end
        self.glasses = SpawnEntityFromTableSynchronous("prop_dynamic", { model = GLASSES_MODEL, origin = caster:GetAbsOrigin() })
        self.glasses:FollowEntity(caster, true)
        self.glasses:AddEffects(EF_NODRAW)
    end)
end

function skala_q:ShowGlasses(show)
    local glasses = self.glasses
    if not glasses or glasses:IsNull() then return end
    self.glasses_id = (self.glasses_id or 0) + 1 -- a timer from an earlier cast must not hide them now
    if show and HERO_MODELS[self:GetCaster():GetModelName()] then
        glasses:RemoveEffects(EF_NODRAW)
    else
        glasses:AddEffects(EF_NODRAW)
    end
end

function skala_q:OnAbilityPhaseStart()
    if IsServer() then self:ShowGlasses(true) end
    return true
end

function skala_q:OnAbilityPhaseInterrupted()
    if IsServer() then self:ShowGlasses(false) end
end

function skala_q:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()

    self:ShowGlasses(true)
    local id = self.glasses_id
    local hide_at = GameRules:GetGameTime() + GLASSES_TIME
    Timers:CreateTimer(0.1, function()
        if self:IsNull() or self.glasses_id ~= id then return end
        if GameRules:GetGameTime() < hide_at and caster:IsAlive() and HERO_MODELS[caster:GetModelName()] then return 0.1 end
        self:ShowGlasses(false)
    end)

    caster:EmitSound("skala_stomp")
    SkalaSay(caster, "q")
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_centaur/centaur_warstomp.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, caster:GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, Vector(120, 120, 120))
    ParticleManager:ReleaseParticleIndex(particle)

    CreateModifierThinker(caster, self, "modifier_skala_q_thinker", {}, self:GetCursorPosition(), caster:GetTeamNumber(), false)
end

modifier_skala_q_thinker = class({})

function modifier_skala_q_thinker:IsHidden() return true end
function modifier_skala_q_thinker:IsPurgable() return false end

function modifier_skala_q_thinker:OnCreated()
    if not IsServer() then return end
    local ability = self:GetAbility()
    self.point = GetGroundPosition(self:GetParent():GetAbsOrigin(), nil)
    self.radius = ability:GetSpecialValueFor("radius")
    self.damage = ability:GetSpecialValueFor("damage")
    self.air_time = ability:GetSpecialValueFor("air_time")
    self.air_height = ability:GetSpecialValueFor("air_height")
    self.slow_duration = ability:GetSpecialValueFor("slow_duration")

    -- the rock is made in advance and only shown later: a prop made at the last moment is often not drawn in time
    self.rock = SpawnEntityFromTableSynchronous("prop_dynamic", { model = ROCK_MODEL, origin = self.point })
    self.rock:SetAbsOrigin(self.point)
    self.rock:SetAngles(0, RandomInt(0, 359), 0)
    self.rock:SetModelScale(ROCK_MIN_SCALE)
    self.rock:AddEffects(EF_NODRAW)

    self:StartIntervalThink(ability:GetSpecialValueFor("delay"))
end

function modifier_skala_q_thinker:OnDestroy()
    if not IsServer() then return end
    if self.rock and not self.rock:IsNull() then
        UTIL_Remove(self.rock)
    end
end

function modifier_skala_q_thinker:OnIntervalThink()
    if not self.erupted_at then
        self:Erupt()
        self:StartIntervalThink(0.03)
        return
    end

    local time = GameRules:GetGameTime() - self.erupted_at
    if time >= RISE_TIME + STAY_TIME + SINK_TIME then
        self:Destroy()
        return
    end
    local hidden = 0
    if time < RISE_TIME then
        hidden = 1 - time / RISE_TIME
    elseif time > RISE_TIME + STAY_TIME then
        hidden = (time - RISE_TIME - STAY_TIME) / SINK_TIME
    end
    self:PlaceRock(hidden)
end

function modifier_skala_q_thinker:PlaceRock(hidden)
    self.rock:SetAbsOrigin(self.point - Vector(0, 0, ROCK_DEPTH * hidden))
    self.rock:SetModelScale(math.max(ROCK_MIN_SCALE, 1 - hidden))
end

function modifier_skala_q_thinker:Erupt()
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    self.erupted_at = GameRules:GetGameTime()

    self.rock:RemoveEffects(EF_NODRAW)

    EmitSoundOnLocationWithCaster(self.point, "skala_rock", caster)
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_brewmaster/brewmaster_thunder_clap.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, self.point)
    ParticleManager:SetParticleControl(particle, 1, Vector(self.radius, self.radius, self.radius))
    ParticleManager:ReleaseParticleIndex(particle)
    GridNav:DestroyTreesAroundPoint(self.point, self.radius, false)

    if not caster or caster:IsNull() or not ability or ability:IsNull() then return end
    local enemies = FindUnitsInRadius(caster:GetTeamNumber(), self.point, nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, enemy in pairs(enemies) do
        local resist = 1 - enemy:GetStatusResistance()
        enemy:AddNewModifier(caster, ability, "modifier_generic_arc_lua", {
            duration = self.air_time * resist,
            height = self.air_height,
            isStun = true,
            activity = ACT_DOTA_FLAIL,
        })
        enemy:AddNewModifier(caster, ability, "modifier_skala_q_slow", { duration = (self.air_time + self.slow_duration) * resist })
        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage = self.damage,
            damage_type = ability:GetAbilityDamageType(),
            ability = ability,
        })
    end
end

modifier_skala_q_slow = class({})

function modifier_skala_q_slow:IsHidden() return false end
function modifier_skala_q_slow:IsDebuff() return true end
function modifier_skala_q_slow:IsPurgable() return true end

function modifier_skala_q_slow:OnCreated()
    local ability = self:GetAbility()
    if not ability then return end
    self.slow = ability:GetSpecialValueFor("slow")
end

function modifier_skala_q_slow:OnRefresh()
    self:OnCreated()
end

function modifier_skala_q_slow:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end

function modifier_skala_q_slow:GetModifierMoveSpeedBonus_Percentage()
    return -(self.slow or 0)
end
