LinkLuaModifier("modifier_stray_q_asu", "heroes/stray/stray_q", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_stray_q_nemec", "heroes/stray/stray_q", LUA_MODIFIER_MOTION_NONE)

stray_q = class({})

function stray_q:Precache(context)
    PrecacheResource("particle", "particles/econ/items/naga/naga_ti8_immortal_tail/naga_ti8_immortal_riptide.vpcf", context)
    PrecacheResource("particle", "particles/heroes/stray/stray_q_2_impact.vpcf", context)
    PrecacheResource("particle", "particles/econ/items/windrunner/windranger_arcana/windranger_arcana_debut_ambient_v2.vpcf", context)
    PrecacheResource("particle", "particles/heroes/stray/stray_q_3_shield.vpcf", context)
    PrecacheResource("particle", "particles/econ/items/centaur/centaur_2022_immortal/centaur_2022_immortal_stampede_cast_crimson.vpcf", context)
    PrecacheResource("soundfile", "soundevents/heroes/stray_sounds.vsndevts", context)
end

function stray_q:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

function stray_q:OnSpellStart()
    if not IsServer() then return end
    local duration = self:GetSpecialValueFor("duration")
    local gold = self:GetSpecialValueFor("gold_per_donate")
    if gold > 0 then
        self:GetCaster():ModifyGold(gold, false, 0)
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD, self:GetCaster(), gold, nil)
    end
    local random_chance = RandomInt(1,3)
    if random_chance == 1 then
        local image_count = self:GetSpecialValueFor("illusion_count")
        local image_out_dmg = self:GetSpecialValueFor("outgoing_damage")
        local incoming_damage = self:GetSpecialValueFor("incoming_damage")
        local vRandomSpawnPos = {
            Vector(108, 0, 0), Vector(108, 108, 0), Vector(108, -108, 0), Vector(0, 108, 0),
            Vector(-108, 0, 0), Vector(-108, 108, 0), Vector(-108, -108, 0), Vector(0, -108, 0),
        }
        local caster = self:GetCaster()
        local illusions = OvervodkaCreateIllusions(
            caster, caster,
            {
                outgoing_damage = image_out_dmg,
                incoming_damage = incoming_damage,
                duration = duration,
            },
            image_count, 108, false, true
        )
        for i, illusion in ipairs(illusions or {}) do
            if IsValid(illusion) then
                local offset = vRandomSpawnPos[((i - 1) % #vRandomSpawnPos) + 1]
                local pos = caster:GetAbsOrigin() + offset
                FindClearSpaceForUnit(illusion, pos, true)
                local particle_2 = ParticleManager:CreateParticle("particles/econ/items/naga/naga_ti8_immortal_tail/naga_ti8_immortal_riptide.vpcf", PATTACH_ABSORIGIN, illusion)
                ParticleManager:ReleaseParticleIndex(particle_2)
            end
        end
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invisible", {duration = duration})
        self:GetCaster():Stop()
        self:GetCaster():EmitSound("stray_q_1")
    elseif random_chance == 2 then
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_stray_q_asu", {duration = duration})
        self:GetCaster():EmitSound("stray_q_2")
        local effect_cast = ParticleManager:CreateParticle("particles/econ/items/centaur/centaur_2022_immortal/centaur_2022_immortal_stampede_cast_crimson.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
        ParticleManager:SetParticleControl( effect_cast, 0, self:GetCaster():GetAbsOrigin())
        ParticleManager:ReleaseParticleIndex( effect_cast )
    elseif random_chance == 3 then
        local modifier_stray_q_nemec = self:GetCaster():FindModifierByName("modifier_stray_q_nemec")
        if modifier_stray_q_nemec then
            modifier_stray_q_nemec:Destroy()
        end
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_stray_q_nemec", {duration = duration})
        self:GetCaster():EmitSound("stray_q_3")
    end
end

modifier_stray_q_asu = class({})

function modifier_stray_q_asu:IsPurgable() return true end
function modifier_stray_q_asu:IsHidden() return false end

function modifier_stray_q_asu:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_EVASION_CONSTANT 
    }
end

function modifier_stray_q_asu:OnAttackLanded( params )
    if not IsServer() then return end
    if params.target and not params.target.IsBuilding then return end -- an item on the ground
    local parent = self:GetParent()
    local ability = self:GetAbility()
    local target = params.target
    if not IsValid(parent, ability, target) then return end
    if params.attacker ~= parent then return end
    if target:IsWard() or target:IsBuilding() or not target:IsAlive() or target:IsDebuffImmune() then return end
    if target:GetTeamNumber() == parent:GetTeamNumber() then return end
    local duration = ability:GetSpecialValueFor("bashduration")
    local chance = ability:GetSpecialValueFor("bashchance")
    if RollPercentage(chance) then 
        target:AddNewModifier(parent, ability, "modifier_generic_stunned_lua", {duration = duration})
        local effect_cast = ParticleManager:CreateParticle("particles/heroes/stray/stray_q_2_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
            ParticleManager:SetParticleControlEnt(
                effect_cast,
                1,
                target,
                PATTACH_POINT_FOLLOW,
                "attach_hitloc",
                Vector(0,0,0),
                true
            )
        ParticleManager:ReleaseParticleIndex( effect_cast )
    end
end

function modifier_stray_q_asu:GetModifierEvasion_Constant()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return 0 end
    return ability:GetSpecialValueFor( "evasion" )
end

function modifier_stray_q_asu:GetEffectName()
    return "particles/econ/items/windrunner/windranger_arcana/windranger_arcana_debut_ambient_v2.vpcf"
end

function modifier_stray_q_asu:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

modifier_stray_q_nemec = class({})

function modifier_stray_q_nemec:IsPurgable() return true end

function modifier_stray_q_nemec:OnCreated()
    local ability = self:GetAbility()
    local parent = self:GetParent()
    self.shield_from_hp = (ability and not ability:IsNull()) and ability:GetSpecialValueFor("shield_from_hp") or 0
    self.max_shield = (parent and not parent:IsNull()) and (parent:GetHealth() / 100 * self.shield_from_hp) or 0
    if not IsServer() then return end
    if not IsValid(parent) then return end
    self.effect_cast = ParticleManager:CreateParticle("particles/heroes/stray/stray_q_3_shield.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:SetParticleControlEnt(self.effect_cast, 0, parent, PATTACH_POINT_FOLLOW, "attach_origin", parent:GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(self.effect_cast, 1, parent, PATTACH_POINT_FOLLOW, "attach_origin", parent:GetAbsOrigin(), true)
	self:AddParticle(self.effect_cast, false, false, -1, false, true)
    self:SetStackCount(self.max_shield)
end

function modifier_stray_q_nemec:OnRefresh()
    local ability = self:GetAbility()
    local parent = self:GetParent()
    self.shield_from_hp = (ability and not ability:IsNull()) and ability:GetSpecialValueFor("shield_from_hp") or 0
    self.max_shield = (parent and not parent:IsNull()) and (parent:GetHealth() / 100 * self.shield_from_hp) or 0
    if not IsServer() then return end
    self:SetStackCount(self.max_shield)
end

function modifier_stray_q_nemec:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
    }
end

function modifier_stray_q_nemec:GetModifierIncomingDamageConstant( params )
    if IsClient() then 
        if params.report_max then 
            return self.max_shield or 0
        else 
            return self:GetStackCount()
        end 
    end
    if params.damage_flags and bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) == DOTA_DAMAGE_FLAG_HPLOSS then
        return 0
    end
    local block = self:GetStackCount()
    if params.damage >= block then
        self:Destroy()
        return -block
    else
        self:SetStackCount(block - params.damage)
        return -params.damage
    end
end

function modifier_stray_q_nemec:GetModifierConstantHealthRegen()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return 0 end
    return ability:GetSpecialValueFor("hpregen")
end