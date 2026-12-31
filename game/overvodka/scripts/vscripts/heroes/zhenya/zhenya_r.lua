zhenya_r = class({})

LinkLuaModifier( "modifier_zhenya_r_caster", "heroes/zhenya/zhenya_r",LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_zhenya_r_target", "heroes/zhenya/zhenya_r",LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_zhenya_r_start", "heroes/zhenya/zhenya_r",LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_silence_item", "heroes/zhenya/zhenya_r",LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_zhenya_r_burger", "heroes/zhenya/zhenya_r",LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_zhenya_r_burger_spawn", "heroes/zhenya/zhenya_r",LUA_MODIFIER_MOTION_NONE )

function zhenya_r:Precache(context)
    PrecacheResource("particle", "particles/heroes/zhenya/zhenya_r_counter.vpcf", context)
    PrecacheResource("particle", "particles/pudge/pudgerage.vpcf", context)
    PrecacheResource("particle", "particles/heroes/zhenya/zhenya_r_cast.vpcf", context)
    PrecacheResource("particle", "particles/heroes/zhenya/zhenya_r_consume.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_ringmaster/ringmaster_hex_poof.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_ringmaster/ringmaster_hex_poof_end.vpcf", context)
    PrecacheResource("model", "models/krabsburger/krabsburger.vmdl", context)
end

function zhenya_r:GetCastRange(location, target)
    if IsClient() and self:GetCaster():HasScepter() then
        return self:GetSpecialValueFor("scepter_hex_radius")
    end
    return 0
end

function zhenya_r:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if caster:HasScepter() then
        local enemies = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil,
            self:GetSpecialValueFor("scepter_hex_radius"), DOTA_UNIT_TARGET_TEAM_ENEMY,
            DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
        for _, enemy in ipairs(enemies) do
            if IsValid(enemy) and enemy:IsAlive() and not enemy:IsDebuffImmune() then
                enemy:AddNewModifier(caster, self, "modifier_zhenya_r_burger", {
                    duration = self:GetSpecialValueFor("scepter_hex_duration") * (1 - enemy:GetStatusResistance())
                })
            end
        end
    end
    local particle = ParticleManager:CreateParticle("particles/heroes/zhenya/zhenya_r_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControl(particle, 0, self:GetCaster():GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(particle)
    self:GetCaster():EmitSound("zhenya_r")
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_zhenya_r_start", { duration = self:GetSpecialValueFor("start_time") })
end

modifier_zhenya_r_burger = class({})

function modifier_zhenya_r_burger:IsDebuff() return true end
function modifier_zhenya_r_burger:IsPurgable() return false end
function modifier_zhenya_r_burger:IsPurgeException() return true end
function modifier_zhenya_r_burger:GetPriority() return MODIFIER_PRIORITY_HIGH end

function modifier_zhenya_r_burger:OnCreated()
    self.movespeed = self:GetAbility():GetSpecialValueFor("scepter_hex_movespeed")
    if not IsServer() then return end
    self.original_scale = self:GetParent():GetModelScale()
    for _, modifier in ipairs(self:GetParent():FindAllModifiersByName("modifier_zhenya_r_burger")) do
        if modifier ~= self and modifier.original_scale then
            self.original_scale = modifier.original_scale
            break
        end
    end
    self:GetParent():SetModelScale(2)
    self:OnRefresh()
end

function modifier_zhenya_r_burger:OnRefresh()
    if not IsServer() then return end
    local parent = self:GetParent()
    if IsValid(self.spawn_modifier) then self.spawn_modifier:Destroy() end
    self.spawn_modifier = parent:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_zhenya_r_burger_spawn", {
        duration = 22 / 30
    })
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_ringmaster/ringmaster_hex_poof.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:ReleaseParticleIndex(particle)
end

function modifier_zhenya_r_burger:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    if IsValid(self.spawn_modifier) then self.spawn_modifier:Destroy() end
    for _, modifier in ipairs(parent:FindAllModifiersByName("modifier_zhenya_r_burger")) do
        if modifier ~= self then return end
    end
    local p = ParticleManager:CreateParticle("particles/units/heroes/hero_ringmaster/ringmaster_hex_poof_end.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:SetParticleControl(p, 1, Vector(110, 110, 110))
    ParticleManager:ReleaseParticleIndex(p)
    parent:SetModelScale(self.original_scale)
end

function modifier_zhenya_r_burger:CheckState()
    return {
        [MODIFIER_STATE_HEXED] = true,
        [MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_MUTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
    }
end

function modifier_zhenya_r_burger:DeclareFunctions()
    return { MODIFIER_PROPERTY_MODEL_CHANGE, MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE }
end

function modifier_zhenya_r_burger:GetModifierModelChange()
    return "models/krabsburger/krabsburger.vmdl"
end

function modifier_zhenya_r_burger:GetModifierMoveSpeed_Absolute()
    return self.movespeed
end

modifier_zhenya_r_burger_spawn = class({})

function modifier_zhenya_r_burger_spawn:IsHidden() return true end
function modifier_zhenya_r_burger_spawn:IsPurgable() return false end
function modifier_zhenya_r_burger_spawn:GetPriority() return MODIFIER_PRIORITY_HIGH end

function modifier_zhenya_r_burger_spawn:DeclareFunctions()
    return { MODIFIER_PROPERTY_OVERRIDE_ANIMATION, MODIFIER_PROPERTY_OVERRIDE_ANIMATION_RATE }
end

function modifier_zhenya_r_burger_spawn:GetOverrideAnimation()
    return ACT_DOTA_SPAWN
end

function modifier_zhenya_r_burger_spawn:GetOverrideAnimationRate()
    return 1
end

modifier_zhenya_r_start = class ({})

function modifier_zhenya_r_start:IsPurgable()
    return false
end

function modifier_zhenya_r_start:IsBuff()
    return true
end

function modifier_zhenya_r_start:IsHidden()
    return true
end

function modifier_zhenya_r_start:GetAttributes()
    return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE
end

function modifier_zhenya_r_start:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true
    }
end

function modifier_zhenya_r_start:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
	}
	return funcs
end

function modifier_zhenya_r_start:GetOverrideAnimation()
	return ACT_DOTA_CAST_ABILITY_6
end

function modifier_zhenya_r_start:OnDestroy()
    if not IsServer() then return end
    self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_zhenya_r_caster", { duration = self:GetAbility():GetSpecialValueFor("duration")} )
    self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_silence_item", { duration = self:GetAbility():GetSpecialValueFor("duration")} )
end

function zhenya_r:DealDamage(caster, target, tick)
    if not IsServer() then return end
    self.base_damage = self:GetSpecialValueFor("base_damage")
    if self:GetCaster():HasTalent("special_bonus_unique_zhenya_6") then
        self.base_damage = self.base_damage + self:GetCaster():GetAverageTrueAttackDamage(nil) * 0.5
    end
    self.strength_damage = self:GetSpecialValueFor("strength_damage") / 100
    self.strength_damage =  self.strength_damage * caster:GetStrength()
    self.damage = (self.base_damage + self.strength_damage) * tick
    local damageTable = { victim = target, attacker = caster, damage = self.damage, damage_type = DAMAGE_TYPE_MAGICAL, damage_flags = DOTA_DAMAGE_FLAG_NONE, ability = self}
    ApplyDamage(damageTable)
    local heal = self:GetSpecialValueFor("heal_pct") * self.damage / 100
    caster:HealWithParams( heal, self, false, true, caster, false )
    SendOverheadEventMessage(caster, 10, caster, heal, nil)
end

modifier_zhenya_r_caster = class({})

function modifier_zhenya_r_caster:IsHidden()
    return false
end

function modifier_zhenya_r_caster:IsPurgable()
    return false
end

function modifier_zhenya_r_caster:OnCreated()
    if not IsServer() then return end
    self:GetAbility():SetActivated(false)
    self.eat_bool = true
    self.fly = false
    if self:GetAbility():GetSpecialValueFor("fly") == 1 then
        self.fly = true
    end
    self.model_scale = 20
    self.stack_particle = ParticleManager:CreateParticle("particles/heroes/zhenya/zhenya_r_counter.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl( self.stack_particle, 1, Vector(0, 0, 0))
    self:AddParticle( self.stack_particle, false, false, -1, false, false)
    self.victims = 0
    self.spit_angle = RandomFloat(0, 2 * math.pi)
end

function modifier_zhenya_r_caster:OnDestroy()
    if not IsServer() then return end
    self:GetAbility():SetActivated(true)
    self:GetCaster():SetRenderColor(255, 255, 255)
    local caster_pos = self:GetCaster():GetAbsOrigin()
    self.victims = nil
    EmitSoundOn("zhenya_r_end", self:GetCaster())
    ParticleManager:DestroyParticle(self.stack_particle, true)
end

function modifier_zhenya_r_caster:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_EVENT_ON_ATTACK_START,
        MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_MODEL_SCALE,
    }
    return funcs
end

function modifier_zhenya_r_caster:GetModifierModelScale()
    return self.model_scale
end

function modifier_zhenya_r_caster:CheckState()
    return {
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = self.fly,
    }
end

function modifier_zhenya_r_caster:GetModifierMoveSpeedBonus_Percentage()
    return self:GetAbility():GetSpecialValueFor("bonus_ms")
end

function modifier_zhenya_r_caster:GetActivityTranslationModifiers()
    return "haste"
end

function modifier_zhenya_r_caster:OnAttackStart( params )
    if not IsServer() then return end
    if params.target and not params.target.IsBuilding then return end -- an item on the ground
    if params.target == nil then return end
    if params.attacker ~= self:GetParent() then return end
    if params.target:IsDebuffImmune() or params.target:IsInvulnerable() or params.target:IsMagicImmune() then return end
    if params.attacker:IsIllusion() then return end
    if params.target:IsWard() then return end
    if params.target:HasModifier("modifier_zhenya_r_caster") then return end
    if params.target:GetTeamNumber() == self:GetParent():GetTeamNumber() then return end
    if not params.target:IsHero() then return end
    
    self:GetCaster():RemoveGesture(ACT_DOTA_ATTACK)
    local duration = self:GetRemainingTime()
    self.model_scale = self.model_scale + 20
    local particle = ParticleManager:CreateParticle("particles/heroes/zhenya/zhenya_r_consume.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, params.target:GetAbsOrigin())
    ParticleManager:SetParticleControl( particle, 1, self:GetParent():GetOrigin() + Vector( 0, 0, 64 ) )
    ParticleManager:ReleaseParticleIndex(particle)
    params.target:AddNewModifier( self:GetCaster(), self:GetAbility(), "modifier_zhenya_r_target", {
        duration = duration,
        spit_angle = self.spit_angle
    } )
    self.spit_angle = self.spit_angle + math.pi * (3 - math.sqrt(5))

    self:ChecKTargets(1)
    self:GetCaster():Stop()
end

function modifier_zhenya_r_caster:ChecKTargets(new)
    if self.stack_particle then
        ParticleManager:DestroyParticle(self.stack_particle, true)
    end
    self.stack_particle = ParticleManager:CreateParticle("particles/heroes/zhenya/zhenya_r_counter.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())            
    self.victims = self.victims + new
    self:GetCaster():SetModifierStackCount("modifier_zhenya_r_caster", self:GetAbility(), self.victims)
    ParticleManager:SetParticleControl( self.stack_particle, 1, Vector(0, self.victims, 0))
    self:AddParticle( self.stack_particle, false, false, -1, false, true )
end

modifier_silence_item = class({})

function modifier_silence_item:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.1)
end

function modifier_silence_item:OnIntervalThink()
    if not IsServer() then return end
    if self:GetParent():HasModifier("modifier_teleporting") then
        self:GetParent():Stop()
    end
end

function modifier_silence_item:IsPurgable()
    return false
end

function modifier_silence_item:IsHidden()
    return true
end

modifier_zhenya_r_target = class({})

function modifier_zhenya_r_target:IsPurgable()
    return false
end

function modifier_zhenya_r_target:OnCreated( kv )
    if not IsServer() then return end
    local angle = tonumber(kv.spit_angle) or RandomFloat(0, 2 * math.pi)
    self.spit_direction = Vector(math.cos(angle), math.sin(angle), 0)
    self:GetParent():AddEffects( EF_NODRAW )
    self:GetParent():AddNoDraw()
    self.particle = ParticleManager:CreateParticleForPlayer("particles/pudge/pudgerage.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent(), self:GetParent():GetPlayerOwner())
    self:AddParticle( self.particle, false, false, -1, false, true )

    local tick = 6
    self.max = tick
    self.count = 0
    self.standard_tick_interval = self:GetDuration() / tick
    self.tick_interval = 0 

    self:StartIntervalThink(FrameTime())      
end

function modifier_zhenya_r_target:OnIntervalThink()
    if not IsServer() then return end
    if self:GetCaster():IsNull() then self:Destroy() return end
    if not self:GetCaster():IsAlive() then self:Destroy() return end
    self:GetParent():SetAbsOrigin(self:GetCaster():GetAbsOrigin())
    if self.count >= self.max then return end
    self.tick_interval = self.tick_interval + FrameTime()
    if self.tick_interval >= self.standard_tick_interval then
        self.tick_interval = 0
        self.count = self.count + 1
        self:GetAbility():DealDamage(self:GetCaster(), self:GetParent(), self.standard_tick_interval)
    end
end

function modifier_zhenya_r_target:OnDestroy( kv )
    if not IsServer() then return end
    FindClearSpaceForUnit(self:GetParent(), self:GetCaster():GetAbsOrigin(), true)
    self:GetParent():RemoveEffects( EF_NODRAW )
    self:GetParent():RemoveNoDraw()
    local bump_point = self:GetParent():GetAbsOrigin() - self.spit_direction
    local knockbackProperties =
    {
        center_x = bump_point.x,
        center_y = bump_point.y,
        center_z = bump_point.z,
        duration = 0.5,
        knockback_duration = 0.5,
        knockback_distance = 400,
        knockback_height = 350
    }
    self:GetParent():RemoveModifierByName("modifier_knockback")
    self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_knockback", knockbackProperties)
    local modifier_zhenya_r_caster = self:GetCaster():FindModifierByName("modifier_zhenya_r_caster")
    if modifier_zhenya_r_caster then
        modifier_zhenya_r_caster:ChecKTargets(-1)
    end
end

function modifier_zhenya_r_target:CheckState()
    local state = 
    {
        [MODIFIER_STATE_OUT_OF_GAME] = true,
        [MODIFIER_STATE_FROZEN] = true,
        [MODIFIER_STATE_NIGHTMARED] = true,
        [MODIFIER_STATE_HEXED] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_MAGIC_IMMUNE] = true,
        [MODIFIER_STATE_ATTACK_IMMUNE] = true, 
    }
    return state
end

function modifier_zhenya_r_target:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_AVOID_DAMAGE
    }
    return funcs
end

function modifier_zhenya_r_target:GetModifierAvoidDamage(params)
    if params.attacker ~= self:GetCaster() then
        return 1
    end
    return 0
end