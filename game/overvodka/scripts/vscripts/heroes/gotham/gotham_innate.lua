require("heroes/skala/model_no_cosmetics")

LinkLuaModifier("modifier_gotham_innate", "heroes/gotham/gotham_innate", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_gotham_elo", "heroes/gotham/gotham_innate", LUA_MODIFIER_MOTION_NONE)

local PIECES = { [0] = "pawn", "knight", "bishop", "rook", "queen" }
local RATINGS = { 1200, 1600, 2000, 2500 } -- from this rating on he throws the next piece

local function Rank(elo)
    local rank = 0
    for i, rating in ipairs(RATINGS) do
        if elo >= rating then rank = i end
    end
    return rank
end

gotham_innate = class({})

function gotham_innate:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/gotham_sounds.vsndevts", context)
    PrecacheResource("model", "models/gotham/gotham_game.vmdl", context)
    for rank = 0, 4 do
        PrecacheResource("particle", "particles/heroes/gotham/gotham_attack_" .. PIECES[rank] .. ".vpcf", context)
        if rank > 0 then PrecacheResource("particle", "particles/heroes/gotham/gotham_promote_" .. PIECES[rank] .. ".vpcf", context) end
    end
end

function gotham_innate:GetIntrinsicModifierName()
    return "modifier_gotham_innate"
end

-- the rating grows with kills and assists and falls with deaths; the stack count is the rating
modifier_gotham_innate = class({})

function modifier_gotham_innate:IsHidden() return true end
function modifier_gotham_innate:IsDebuff() return false end
function modifier_gotham_innate:IsPurgable() return false end
function modifier_gotham_innate:RemoveOnDeath() return false end

function modifier_gotham_innate:OnCreated()
    if not IsServer() then return end
    HideHeroCosmetics(self:GetParent())
    self:StartIntervalThink(0.5)
end

function modifier_gotham_innate:OnIntervalThink()
    local parent, ability = self:GetParent(), self:GetAbility()
    if not ability then return end
    local player = parent:GetPlayerOwnerID()
    if player < 0 then return end
    local elo = ability:GetSpecialValueFor("start")
        + PlayerResource:GetKills(player) * ability:GetSpecialValueFor("kill")
        + PlayerResource:GetAssists(player) * ability:GetSpecialValueFor("assist")
        - PlayerResource:GetDeaths(player) * ability:GetSpecialValueFor("death")
    elo = math.max(100, math.min(3000, elo))
    -- no ability on purpose: the game draws the picture of the old hero on the buffs of an innate
    local icon = parent:FindModifierByName("modifier_gotham_elo") or parent:AddNewModifier(parent, nil, "modifier_gotham_elo", {})
    if icon then icon:SetStackCount(elo) end
    local before = self:GetStackCount()
    if elo == before then return end
    self:SetStackCount(elo)
    local rank = Rank(elo)
    if before == 0 or rank <= Rank(before) or not parent:IsRealHero() then return end
    parent:EmitSound("gotham_promote")
    local particle = ParticleManager:CreateParticle("particles/heroes/gotham/gotham_promote_" .. PIECES[rank] .. ".vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    Timers:CreateTimer(3, function()
        ParticleManager:DestroyParticle(particle, false)
        ParticleManager:ReleaseParticleIndex(particle)
    end)
end

function modifier_gotham_innate:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PROJECTILE_NAME,
        MODIFIER_PROPERTY_TRANSLATE_ATTACK_SOUND,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_EVENT_ON_DEATH,
    }
end

function modifier_gotham_innate:Bonus(name)
    local ability = self:GetAbility()
    if not ability or self:GetParent():PassivesDisabled() then return 0 end
    return math.floor(self:GetStackCount() / 100) * ability:GetSpecialValueFor(name)
end

function modifier_gotham_innate:GetModifierPreAttack_BonusDamage()
    return self:Bonus("damage")
end

function modifier_gotham_innate:GetModifierMoveSpeedBonus_Constant()
    return self:Bonus("move_speed")
end

function modifier_gotham_innate:GetModifierProjectileName()
    return "particles/heroes/gotham/gotham_attack_" .. PIECES[Rank(self:GetStackCount())] .. ".vpcf"
end

function modifier_gotham_innate:GetAttackSound()
    return "gotham_attack"
end

function modifier_gotham_innate:OnAttackLanded(event)
    if not IsServer() or event.attacker ~= self:GetParent() then return end
    if event.target and not event.target:IsNull() then event.target:EmitSound("gotham_piece_hit") end
end

function modifier_gotham_innate:OnDeath(event)
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent:IsRealHero() or not event.unit or event.unit:IsNull() or not event.unit:IsRealHero() then return end
    if event.unit == parent then
        parent:EmitSound("gotham_death")
    elseif event.attacker == parent and event.unit:GetTeamNumber() ~= parent:GetTeamNumber() then
        parent:EmitSound("gotham_kill")
    end
end

-- only shows his rating and the piece he throws
modifier_gotham_elo = class({})

function modifier_gotham_elo:IsHidden() return false end
function modifier_gotham_elo:IsDebuff() return false end
function modifier_gotham_elo:IsPurgable() return false end
function modifier_gotham_elo:RemoveOnDeath() return false end
function modifier_gotham_elo:GetTexture() return "gotham_" .. PIECES[Rank(self:GetStackCount())] end
