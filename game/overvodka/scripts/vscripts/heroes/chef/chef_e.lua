LinkLuaModifier("modifier_chef_e", "heroes/chef/chef_e", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_chef_e_blood", "heroes/chef/chef_e", LUA_MODIFIER_MOTION_NONE)

chef_e = class({})

function chef_e:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/chef_sounds.vsndevts", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_bounty_hunter.vsndevts", context)
    PrecacheResource("particle", "particles/heroes/chef/chef_e_ambient.vpcf", context)
    PrecacheResource("particle", "particles/econ/items/juggernaut/jugg_arcana/juggernaut_arcana_counter_slash.vpcf", context)
    PrecacheResource("particle", "particles/common/debuffs/rupture/rupture_debuff.vpcf", context)
    PrecacheResource("model", "models/heroes/dragon_knight_persona/dk_persona_weapon_full.vmdl", context)
end

function chef_e:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return end
    local reflect_duration = self:GetSpecialValueFor("reflect_duration")
    caster:AddNewModifier(caster, self, "modifier_chef_e", { duration = reflect_duration })
    EmitSoundOn("chef_e", caster)
end

modifier_chef_e = class({})

function modifier_chef_e:IsPurgable() return false end
function modifier_chef_e:IsHidden() return false end
function modifier_chef_e:IsDebuff() return false end

function modifier_chef_e:OnCreated()
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        self.attack_range = ability:GetSpecialValueFor("attack_range")
    end
    self.attack_range = self.attack_range or 180
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end
    self.carapaced_units = {}
    self.prev_attack_capability = parent:GetAttackCapability()
    parent:SetAttackCapability(DOTA_UNIT_CAP_MELEE_ATTACK)
    self.stun_duration = (ability and not ability:IsNull()) and ability:GetSpecialValueFor("stun_duration") or 0
    self.knife = SpawnEntityFromTableSynchronous("prop_dynamic", {
        model = "models/heroes/dragon_knight_persona/dk_persona_weapon_full.vmdl"
    })
    if self.knife and not self.knife:IsNull() then
        self.knife:FollowEntity(parent, true)
        self.knife:SetParent(parent, "attach_weapon1")
        self.knife:SetLocalOrigin(Vector(1, -1, 0))
        self.knife:SetLocalAngles(0, 0, 0)
    end
end

function modifier_chef_e:OnRefresh()
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        self.attack_range = ability:GetSpecialValueFor("attack_range")
    end
    if not IsServer() then return end
    self.carapaced_units = {}
    if ability and not ability:IsNull() then
        self.stun_duration = ability:GetSpecialValueFor("stun_duration")
    end
end

function modifier_chef_e:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    if parent and not parent:IsNull() then
        parent:SetAttackCapability(self.prev_attack_capability or DOTA_UNIT_CAP_RANGED_ATTACK)
    end
    local knife = self.knife
    self.knife = nil
    if knife and not knife:IsNull() then
        if knife.AddNoDraw then
            knife:AddNoDraw()
        elseif knife.AddEffects then
            knife:AddEffects(EF_NODRAW)
        end
        Timers:CreateTimer(FrameTime(), function()
            if knife and not knife:IsNull() then
                UTIL_Remove(knife)
            end
        end)
    end
end

function modifier_chef_e:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_MAX_ATTACK_RANGE,
        MODIFIER_PROPERTY_TRANSLATE_ATTACK_SOUND
    }
end

function modifier_chef_e:OnAttackLanded(event)
    if not IsServer() then return end
    if event.target and not event.target.IsBuilding then return end -- an item on the ground
    local parent = self:GetParent()
    local target = event.target
    local attacker = event.attacker
    if not parent or parent:IsNull() or not target or target:IsNull() or attacker ~= parent then return end
    if not target:IsAlive() or target:IsBuilding() or target:IsWard() or target:IsOther() or target:IsDebuffImmune() then return end
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return end
    if target:GetTeamNumber() ~= parent:GetTeamNumber() then
        local blood_duration = ability:GetSpecialValueFor("blood_duration")
        if blood_duration > 0 then
            target:AddNewModifier(parent, ability, "modifier_chef_e_blood", { duration = blood_duration })
        end
    end
end

function modifier_chef_e:GetModifierMaxAttackRange()
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        return ability:GetSpecialValueFor("attack_range")
    end
    return self.attack_range or 180
end

function modifier_chef_e:GetAttackSound()
    return "Hero_BountyHunter.Attack"
end

function modifier_chef_e:GetEffectName()
    return "particles/heroes/chef/chef_e_ambient.vpcf"
end

function modifier_chef_e:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_chef_e:OnTakeDamage(event)
    if not IsServer() then return end
    local parent = self:GetParent()
    local attacker = event.attacker
    if not parent or parent:IsNull() or not attacker or attacker:IsNull() then return end
    if event.unit ~= parent or not event.damage or event.damage <= 0 then return end
    if event.damage_flags and bit.band(event.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) ~= 0 then
        return
    end
    if attacker:GetTeamNumber() ~= parent:GetTeamNumber() and not attacker:IsBuilding() and not attacker:IsOther() and attacker:IsAlive() then
        local ability = self:GetAbility()
        if ability and ability:IsNull() then ability = nil end
        self.carapaced_units = self.carapaced_units or {}
        if not self.carapaced_units[attacker:entindex()] and (self.stun_duration or 0) > 0 then
            attacker:AddNewModifier(parent, ability, "modifier_generic_stunned_lua", { duration = self.stun_duration })
            self.carapaced_units[attacker:entindex()] = true
        end
        ApplyDamage({
            victim = attacker,
            attacker = parent,
            damage = event.damage,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = ability,
            damage_flags = DOTA_DAMAGE_FLAG_REFLECTION
        })
        if attacker and not attacker:IsNull() then
            local particle = ParticleManager:CreateParticle("particles/econ/items/juggernaut/jugg_arcana/juggernaut_arcana_counter_slash.vpcf", PATTACH_ABSORIGIN_FOLLOW, attacker)
            ParticleManager:SetParticleControlEnt(particle, 1, attacker, PATTACH_POINT_FOLLOW, "attach_hitloc", attacker:GetAbsOrigin(), true)
            ParticleManager:SetParticleControlEnt(particle, 3, attacker, PATTACH_POINT_FOLLOW, "attach_hitloc", attacker:GetAbsOrigin(), true)
            ParticleManager:ReleaseParticleIndex(particle)
        end
    end
end

modifier_chef_e_blood = class({})
function modifier_chef_e_blood:IsPurgable() return true end
function modifier_chef_e_blood:IsHidden() return false end
function modifier_chef_e_blood:IsDebuff() return true end

function modifier_chef_e_blood:OnCreated()
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        self.blood_damage = ability:GetSpecialValueFor("blood_damage")
    end
    self.blood_damage = self.blood_damage or 0
    if not IsServer() then return end
    if self.blood_damage <= 0 then
        self:Destroy()
        return
    end
    self.interval = 0.5
    self:StartIntervalThink(self.interval)
    self:OnIntervalThink()
end

function modifier_chef_e_blood:OnRefresh()
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        self.blood_damage = ability:GetSpecialValueFor("blood_damage")
    end
end

function modifier_chef_e_blood:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local caster = self:GetCaster()
    if not parent or parent:IsNull() or not parent:IsAlive() then
        self:Destroy()
        return
    end
    if not caster or caster:IsNull() then
        self:Destroy()
        return
    end
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        self.blood_damage = ability:GetSpecialValueFor("blood_damage")
    else
        ability = nil
    end
    local damage = self.blood_damage or 0
    if damage <= 0 then return end
    local dmg = damage * parent:GetMaxHealth() / 100 * self.interval
    ApplyDamage({
        victim = parent,
        attacker = caster,
        damage = dmg,
        damage_type = DAMAGE_TYPE_PURE,
        ability = ability,
    })
end

function modifier_chef_e_blood:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOOLTIP
    }
end

function modifier_chef_e_blood:OnTooltip()
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        return ability:GetSpecialValueFor("blood_damage")
    end
    return self.blood_damage or 0
end

function modifier_chef_e_blood:GetEffectName()
    return "particles/common/debuffs/rupture/rupture_debuff.vpcf"
end

function modifier_chef_e_blood:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end