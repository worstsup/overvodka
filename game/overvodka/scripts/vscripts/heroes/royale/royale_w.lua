LinkLuaModifier("modifier_royale_w_melee", "heroes/royale/royale_w", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_royale_w_ranged", "heroes/royale/royale_w", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_facet_royale_goblin", "heroes/royale/royale_w", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_overvodka_creep", "modifiers/modifier_overvodka_creep", LUA_MODIFIER_MOTION_NONE)

royale_w = class({})

function royale_w:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/royale_sounds.vsndevts", context)
    PrecacheResource("particle", "particles/royale_die.vpcf", context)
    PrecacheResource("model", "models/royale/goblins/melee/g_sword.vmdl", context)
    PrecacheResource("model", "models/royale/goblins/ranged/spear.vmdl", context)
    PrecacheResource("model", "models/royale/goblins/ranged/bochka.vmdl", context)
    PrecacheUnitByNameSync("npc_goblin_melee", context)
    PrecacheUnitByNameSync("npc_goblin_ranged", context)
end

function royale_w:OnAbilityPhaseStart()
    self:GetCaster():EmitSound("Royale.Cast")
    return true
end

function royale_w:OnAbilityPhaseInterrupted()
    self:GetCaster():StopSound("Royale.Cast")
end

function royale_w:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local spawnPoint = self:GetCursorPosition()

    local duration   = self:GetSpecialValueFor("duration")
    local melee_dmg  = self:GetSpecialValueFor("melee_dmg")
    local melee_hp   = self:GetSpecialValueFor("melee_hp")
    local ranged_dmg = self:GetSpecialValueFor("ranged_dmg")
    local ranged_hp  = self:GetSpecialValueFor("ranged_hp")
    local gold       = self:GetSpecialValueFor("gold")
    local xp         = self:GetSpecialValueFor("xp")
    local spacing    = 150
    local forwardDist = 150
    local gold_steal = self:GetSpecialValueFor("gold_steal")

    local delta = spawnPoint - caster:GetAbsOrigin()
    delta.z = 0
    local dir
    if delta:Length2D() > 1 then
        dir = delta:Normalized()
    else
        dir = caster:GetForwardVector()
        dir.z = 0
        dir = dir:Length2D() > 0.01 and dir:Normalized() or Vector(1, 0, 0)
    end
    local perp = Vector(-dir.y, dir.x, 0)
    local pid = caster:GetPlayerOwnerID()

    local sideOffset = spacing * 0.5
    for i = 1, 3 do
        local lateral = (i - 2) * spacing
        local isSide = (i ~= 2)
        local zOffsetM = isSide and (-sideOffset) or 0
        local posF = spawnPoint + dir * forwardDist + perp * lateral + dir * zOffsetM
        
        local melee = CreateUnitByName("npc_goblin_melee", posF, true, caster, caster, caster:GetTeamNumber())
        if IsValid(melee) then
            melee:SetOwner(caster)
            if pid and pid >= 0 then melee:SetControllableByPlayer(pid, true) end
            melee:SetForwardVector(dir)
            melee:AddNewModifier(caster, self, "modifier_kill", {duration = duration})
            melee:AddNewModifier(caster, self, "modifier_royale_w_melee", {})
            melee:AddNewModifier(caster, self, "modifier_overvodka_creep", {})
            melee:SetBaseMaxHealth(melee_hp)
            melee:SetMaxHealth(melee_hp)
            melee:SetHealth(melee_hp)
            melee:SetBaseDamageMin(melee_dmg)
            melee:SetBaseDamageMax(melee_dmg)
            melee:SetMinimumGoldBounty(gold)
            melee:SetMaximumGoldBounty(gold)
            melee:SetDeathXP(xp)
            melee:AddNewModifier(caster, self, "modifier_phased", {duration = 0.1})
            if gold_steal > 0 then
                melee:AddNewModifier(caster, self, "modifier_facet_royale_goblin", {})
            end
        end

        local zOffsetR = isSide and sideOffset or 0
        local posB = spawnPoint - dir * forwardDist + perp * lateral + dir * zOffsetR
        local ranged = CreateUnitByName("npc_goblin_ranged", posB, true, caster, caster, caster:GetTeamNumber())
        if IsValid(ranged) then
            ranged:SetOwner(caster)
            if pid and pid >= 0 then ranged:SetControllableByPlayer(pid, true) end
            ranged:SetForwardVector(dir)
            ranged:AddNewModifier(caster, self, "modifier_kill", {duration = duration})
            ranged:AddNewModifier(caster, self, "modifier_royale_w_ranged", {})
            ranged:AddNewModifier(caster, self, "modifier_overvodka_creep", {})
            ranged:SetBaseMaxHealth(ranged_hp)
            ranged:SetMaxHealth(ranged_hp)
            ranged:SetHealth(ranged_hp)
            ranged:SetBaseDamageMin(ranged_dmg)
            ranged:SetBaseDamageMax(ranged_dmg)
            ranged:SetMinimumGoldBounty(gold)
            ranged:SetMaximumGoldBounty(gold)
            ranged:SetDeathXP(xp)
            ranged:AddNewModifier(caster, self, "modifier_phased", {duration = 0.1})
            if gold_steal > 0 then
                ranged:AddNewModifier(caster, self, "modifier_facet_royale_goblin", {})
            end
        end
    end

    EmitSoundOnLocationWithCaster(spawnPoint, "GoblinGang.Deploy", caster)
end

modifier_royale_w_melee = class({})
function modifier_royale_w_melee:IsHidden() return true end
function modifier_royale_w_melee:IsPurgable() return false end

function modifier_royale_w_melee:DeclareFunctions()
    return { MODIFIER_EVENT_ON_ATTACK }
end

function modifier_royale_w_melee:OnCreated()
    if not IsServer() then return end
    local parent = self:GetParent()
    if not IsValid(parent) then return end
    self.weapon = SpawnEntityFromTableSynchronous("prop_dynamic", {model = "models/royale/goblins/melee/g_sword.vmdl"})
    if IsValid(self.weapon) then
        self.weapon:FollowEntityMerge(parent, "attach_attack1")
    end
end

function modifier_royale_w_melee:OnAttack(params)
    if not IsServer() then return end
    if params.attacker == self:GetParent() then
        params.attacker:EmitSound("GoblinGang.Melee.Attack")
    end
end

function modifier_royale_w_melee:OnDestroy()
    if not IsServer() then return end
    if IsValid(self.weapon) then
        UTIL_Remove(self.weapon)
        self.weapon = nil
    end
    local parent = self:GetParent()
    if not IsValid(parent) then return end
    parent:EmitSound("Royale.Death")
    local p = ParticleManager:CreateParticle("particles/royale_die.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(p, 1, parent:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(p)
    parent:AddNoDraw()
end

modifier_royale_w_ranged = class({})
function modifier_royale_w_ranged:IsHidden() return true end
function modifier_royale_w_ranged:IsPurgable() return false end

function modifier_royale_w_ranged:DeclareFunctions()
    return { MODIFIER_EVENT_ON_ATTACK }
end

function modifier_royale_w_ranged:OnCreated()
    if not IsServer() then return end
    local parent = self:GetParent()
    if not IsValid(parent) then return end
    self.bochka = SpawnEntityFromTableSynchronous("prop_dynamic", {model = "models/royale/goblins/ranged/bochka.vmdl"})
    if IsValid(self.bochka) then
        self.bochka:FollowEntityMerge(parent, "attach_bochka")
    end
    self.spear = SpawnEntityFromTableSynchronous("prop_dynamic", {model = "models/royale/goblins/ranged/spear.vmdl"})
    if IsValid(self.spear) then
        self.spear:FollowEntityMerge(parent, "attach_attack1")
    end
end


function modifier_royale_w_ranged:OnAttack(params)
    if not IsServer() then return end
    if params.attacker == self:GetParent() then
        params.attacker:EmitSound("GoblinGang.Ranged.Attack")
    end
end

function modifier_royale_w_ranged:OnDestroy()
    if not IsServer() then return end
    if IsValid(self.bochka) then
        UTIL_Remove(self.bochka)
        self.bochka = nil
    end
    if IsValid(self.spear) then
        UTIL_Remove(self.spear)
        self.spear = nil
    end
    local parent = self:GetParent()
    if not IsValid(parent) then return end
    parent:EmitSound("Royale.Death")
    local p = ParticleManager:CreateParticle("particles/royale_die.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(p, 1, parent:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(p)
    parent:AddNoDraw()
end

modifier_facet_royale_goblin = class({})
function modifier_facet_royale_goblin:IsHidden() return true end
function modifier_facet_royale_goblin:IsPurgable() return false end

function modifier_facet_royale_goblin:OnCreated()
    if not IsServer() then return end
    local ability = self:GetAbility()
    self.gold_steal = IsValid(ability) and ability:GetSpecialValueFor("gold_steal") or 0
end

function modifier_facet_royale_goblin:DeclareFunctions()
    return { MODIFIER_EVENT_ON_ATTACK_LANDED }
end

function modifier_facet_royale_goblin:OnAttackLanded(params)
    if not IsServer() then return end
    if params.target and not params.target.IsBuilding then return end -- an item on the ground
    local parent = self:GetParent()
    local target = params.target
    local caster = self:GetCaster()
    if params.attacker ~= parent or not IsValid(parent, target, caster) then return end
    if not target:IsRealHero() or parent:GetTeamNumber() == target:GetTeamNumber() then return end

    local ability = self:GetAbility()
    local gold_steal = IsValid(ability) and ability:GetSpecialValueFor("gold_steal") or (self.gold_steal or 0)
    if gold_steal <= 0 then return end
    local enemyID = target:GetPlayerOwnerID()
    if enemyID and PlayerResource:IsValidPlayerID(enemyID) then
        PlayerResource:SpendGold(enemyID, gold_steal, 4)
        caster:ModifyGold(gold_steal, false, 0)
    end
end