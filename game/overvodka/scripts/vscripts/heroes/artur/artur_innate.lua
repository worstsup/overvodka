require("heroes/skala/model_no_cosmetics")
LinkLuaModifier("modifier_artur_innate", "heroes/artur/artur_innate", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_artur_innate_icon", "heroes/artur/artur_innate", LUA_MODIFIER_MOTION_NONE)

artur_innate = class({})

function artur_innate:Precache(context)
    PrecacheResource("model", "models/artur/artur_game.vmdl", context)
    PrecacheResource("soundfile", "soundevents/heroes/artur_sounds.vsndevts", context)
    PrecacheResource("particle", "particles/swag_effect.vpcf", context)
    PrecacheResource("particle", "particles/swag_start.vpcf", context)
    PrecacheResource("particle", "particles/swag_head.vpcf", context)
    PrecacheResource("particle", "particles/swag_shield.vpcf", context)
end

function artur_innate:GetIntrinsicModifierName()
    return "modifier_artur_innate"
end

modifier_artur_innate = class({})

-- the stack count shows how many percent of the item work right now
function modifier_artur_innate:IsHidden() return true end
function modifier_artur_innate:IsDebuff() return false end
function modifier_artur_innate:IsPurgable() return false end
function modifier_artur_innate:RemoveOnDeath() return false end

function modifier_artur_innate:OnCreated()
    if not IsServer() then return end
    HideHeroCosmetics(self:GetParent())
    self:StartIntervalThink(0.25)
end

function modifier_artur_innate:OnIntervalThink()
    local parent = self:GetParent()
    if not parent:IsRealHero() or parent:IsIllusion() or parent:IsTempestDouble() then
        self:StartIntervalThink(-1)
        return
    end
    if not self.given and parent:IsAlive() then
        local item = nil
        for slot = 0, 23 do
            local current = parent:GetItemInSlot(slot)
            if current and current:GetAbilityName() == "item_swag_artur" then
                item = current
                break
            end
        end
        item = item or parent:AddItemByName("item_swag_artur")
        self.given = item ~= nil
        self.item = item
    end
    local level = parent:GetLevel()
    if self.level ~= level then
        self.level = level
        local ability = self:GetAbility()
        local first = ability:GetSpecialValueFor("percent_start")
        local last = ability:GetSpecialValueFor("percent_max")
        local max_level = ability:GetSpecialValueFor("max_level")
        self:SetStackCount(math.floor(first + (last - first) * math.min(level - 1, max_level - 1) / (max_level - 1) + 0.5))
        parent:CalculateStatBonus(true)
        -- no ability on purpose: the game draws the picture of Silencer on the buffs of an innate
        local icon = parent:FindModifierByName("modifier_artur_innate_icon") or parent:AddNewModifier(parent, nil, "modifier_artur_innate_icon", {})
        if icon then icon:SetStackCount(self:GetStackCount()) end
    end
    -- the item itself shows the same number
    if self.item and not self.item:IsNull() and self.item:GetCurrentCharges() ~= self:GetStackCount() then
        self.item:SetCurrentCharges(self:GetStackCount())
    end
end

function modifier_artur_innate:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_DEATH,
    }
end


-- he comments on every hero kill and on his own death
function modifier_artur_innate:OnDeath(params)
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent:IsRealHero() or not params.unit or not params.unit:IsRealHero() then return end
    if params.unit == parent then
        parent:EmitSound("artur_death")
    elseif params.attacker == parent then
        parent:EmitSound("artur_kill")
    end
end

-- only shows the percent
modifier_artur_innate_icon = class({})

function modifier_artur_innate_icon:IsHidden() return self:GetStackCount() == 0 end
function modifier_artur_innate_icon:IsDebuff() return false end
function modifier_artur_innate_icon:IsPurgable() return false end
function modifier_artur_innate_icon:RemoveOnDeath() return false end
function modifier_artur_innate_icon:GetTexture() return "artur_innate" end
