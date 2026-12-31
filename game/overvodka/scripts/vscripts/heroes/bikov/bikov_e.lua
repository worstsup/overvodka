LinkLuaModifier( "modifier_bikov_e_orb_effect", "heroes/bikov/bikov_e", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_bikov_e_evo", "heroes/bikov/bikov_e", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_bikov_e_fu", "heroes/bikov/bikov_e", LUA_MODIFIER_MOTION_NONE )

bikov_e = class({})

function bikov_e:Precache(ctx)
    PrecacheResource("soundfile", "soundevents/heroes/bikov_sounds.vsndevts", ctx)
    PrecacheResource("particle", "particles/heroes/bikov/bikov_e_projectile.vpcf", ctx)
	PrecacheResource("particle", "particles/econ/items/void_spirit/void_spirit_immortal_2021/void_spirit_immortal_2021_astral_step_dmg_burst.vpcf", ctx)
end

function bikov_e:GetIntrinsicModifierName()
	return "modifier_bikov_e_orb_effect"
end

function bikov_e:GetCastRange(vLocation, hTarget)
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return 0 end
    local base  = caster:Script_GetAttackRange()
    local bonus = self:GetSpecialValueFor("bonus_range") or 0
    if IsClient() then
        return base + bonus
    end
    if self:GetAutoCastState() then
        return base
    end
    return base + bonus
end

function bikov_e:GetProjectileName()
	return "particles/heroes/bikov/bikov_e_projectile.vpcf"
end

function bikov_e:OnOrbFire( params )
    if not IsServer() then return end
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return end
    local choice = RandomInt(1, 2)
    self.random = choice
    if params and params.record then
        self._orb_choice = self._orb_choice or {}
        self._orb_choice[params.record] = choice
    end
    local sound_cast = (choice == 1) and "bikov_e_evo" or "bikov_e_fu"
	EmitSoundOn( sound_cast, caster )
end

function bikov_e:OnOrbImpact(params)
    if not IsServer() then return end
    if params.target and not params.target.IsBuilding then return end -- an item on the ground
    if not params then return end

    local caster = self:GetCaster()
    local target = params.target
    if not caster or caster:IsNull() or not target or target:IsNull() or not target:IsAlive() then return end

    local choice = nil
    if self._orb_choice and params.record then
        choice = self._orb_choice[params.record]
        self._orb_choice[params.record] = nil
    end
    if not choice then
        choice = self.random or RandomInt(1, 2)
    end

    local duration = self:GetSpecialValueFor("duration")
    local mod = (choice == 1) and "modifier_bikov_e_evo" or "modifier_bikov_e_fu"
    if duration > 0 then
        target:AddNewModifier(caster, self, mod, { duration = duration })
    end

    local target_pos = target:GetAbsOrigin()
    local attack_part = caster:GetAverageTrueAttackDamage(target)

    local p = ParticleManager:CreateParticle(
        "particles/econ/items/void_spirit/void_spirit_immortal_2021/void_spirit_immortal_2021_astral_step_dmg_burst.vpcf",
        PATTACH_ABSORIGIN_FOLLOW, target
    )
    ParticleManager:SetParticleControlEnt(p, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target_pos, true)
    ParticleManager:ReleaseParticleIndex(p)

    local int_val = caster.GetIntellect and caster:GetIntellect(false) or 0
    local ability_damage = self:GetSpecialValueFor("damage")
        + self:GetSpecialValueFor("int_damage") * int_val * 0.01

    ApplyDamage({
        victim      = target,
        attacker    = caster,
        damage      = ability_damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability     = self,
    })

    if self:GetSpecialValueFor("bounce_enabled") <= 0 then return end

    local search_radius = self:GetSpecialValueFor("search_radius")
    if search_radius <= 0 then return end

    local total_first_hit = ability_damage + math.max(0, attack_part)
    local bounce_pct      = self:GetSpecialValueFor("bounce_pct")
    local bounce_damage   = math.max(0, math.floor(total_first_hit * bounce_pct * 0.01))

    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        target_pos,
        nil,
        search_radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_CLOSEST,
        false
    )
    local second = nil
    for _,e in ipairs(enemies) do
        if e and not e:IsNull() and e ~= target and e:IsAlive() then
            second = e
            break
        end
    end
    if not second then return end

    local proj_speed = caster.GetProjectileSpeed and caster:GetProjectileSpeed() or 900
    if proj_speed <= 0 then proj_speed = 900 end

    local proj_source = (target and not target:IsNull()) and target or caster

    ProjectileManager:CreateTrackingProjectile({
        Target = second,
        Source = proj_source,
        Ability = self,
        EffectName = self:GetProjectileName(),
        iMoveSpeed = proj_speed,
        bDodgeable = true,
        bVisibleToEnemies = true,
        bProvidesVision = false,
        iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1,
        ExtraData = {
            bikov_bounce = 1,
            damage = bounce_damage,
        }
    })
end


function bikov_e:OnProjectileHit_ExtraData(hTarget, vLoc, extra)
    if not IsServer() then return true end
    if not extra or tonumber(extra.bikov_bounce or 0) ~= 1 then return true end
    if not hTarget or hTarget:IsNull() or not hTarget:IsAlive() then return true end

    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return true end

    local dmg = tonumber(extra.damage or 0) or 0
    if dmg > 0 then
        ApplyDamage({
            victim      = hTarget,
            attacker    = caster,
            damage      = dmg,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability     = self,
        })
    end

    if hTarget and not hTarget:IsNull() then
        local p2 = ParticleManager:CreateParticle(
            "particles/econ/items/void_spirit/void_spirit_immortal_2021/void_spirit_immortal_2021_astral_step_dmg_burst.vpcf",
            PATTACH_ABSORIGIN_FOLLOW, hTarget
        )
        ParticleManager:SetParticleControlEnt(p2, 0, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)
        ParticleManager:ReleaseParticleIndex(p2)
    end

    return true
end



modifier_bikov_e_evo = class({})

function modifier_bikov_e_evo:IsDebuff() return true end
function modifier_bikov_e_evo:IsPurgable() return true end

function modifier_bikov_e_evo:OnCreated()
    local ab = self:GetAbility()
    if ab and not ab:IsNull() then
        self.magic_resist = ab:GetSpecialValueFor("magic_resist")
    end
end

function modifier_bikov_e_evo:OnRefresh()
    self:OnCreated()
end

function modifier_bikov_e_evo:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
    }
end

function modifier_bikov_e_evo:GetModifierMagicalResistanceBonus()
    local ab = self:GetAbility()
    if ab and not ab:IsNull() then
        return ab:GetSpecialValueFor("magic_resist")
    end
    return self.magic_resist or 0
end


modifier_bikov_e_fu = class({})

function modifier_bikov_e_fu:IsDebuff() return true end
function modifier_bikov_e_fu:IsPurgable() return true end

function modifier_bikov_e_fu:OnCreated()
    local ab = self:GetAbility()
    if ab and not ab:IsNull() then
        self.status_resist = ab:GetSpecialValueFor("status_resist")
    end
end

function modifier_bikov_e_fu:OnRefresh()
    self:OnCreated()
end

function modifier_bikov_e_fu:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATUS_RESISTANCE,
    }
end

function modifier_bikov_e_fu:GetModifierStatusResistance()
    local ab = self:GetAbility()
    if ab and not ab:IsNull() then
        return ab:GetSpecialValueFor("status_resist")
    end
    return self.status_resist or 0
end


modifier_bikov_e_orb_effect = class({})

function modifier_bikov_e_orb_effect:IsHidden()
	return true
end

function modifier_bikov_e_orb_effect:IsDebuff()
	return false
end

function modifier_bikov_e_orb_effect:IsPurgable()
	return false
end

function modifier_bikov_e_orb_effect:GetAttributes()
	return MODIFIER_ATTRIBUTE_PERMANENT
end

function modifier_bikov_e_orb_effect:OnCreated( kv )
	self.ability = self:GetAbility()
	self.cast = false
	self.records = {}
end

function modifier_bikov_e_orb_effect:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_EVENT_ON_ATTACK_FAIL,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,

		MODIFIER_EVENT_ON_ORDER,

		MODIFIER_PROPERTY_PROJECTILE_NAME,
        MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
	}

	return funcs
end

function modifier_bikov_e_orb_effect:GetModifierAttackRangeBonus()
    if not IsServer() then return 0 end
    local ab = self.ability
    local parent = self:GetParent()
    if not ab or ab:IsNull() or not parent or parent:IsNull() or parent:IsIllusion() then return 0 end
    if ab:GetAutoCastState() and ab:IsFullyCastable() and not parent:IsSilenced() then
        return ab:GetSpecialValueFor("bonus_range")
    end
    return 0
end

function modifier_bikov_e_orb_effect:OnAttack( params )
	if not IsServer() then return end
	if params.attacker ~= self:GetParent() then return end
	if params.no_attack_cooldown then return end
	if not self.ability or self.ability:IsNull() then return end
	if self:ShouldLaunch( params.target ) then
		self.ability:UseResources( true, true, false, true )
		self.records[params.record] = true
		if self.ability.OnOrbFire then self.ability:OnOrbFire( params ) end
	end

	self.cast = false
end
function modifier_bikov_e_orb_effect:GetModifierProcAttack_Feedback( params )
	if not IsServer() then return end
	if self.records[params.record] then
		if self.ability and not self.ability:IsNull() and self.ability.OnOrbImpact then
			self.ability:OnOrbImpact( params )
		end
	end
end
function modifier_bikov_e_orb_effect:OnAttackFail( params )
	if not IsServer() then return end
	if self.records[params.record] then
		if self.ability and not self.ability:IsNull() and self.ability.OnOrbFail then
			self.ability:OnOrbFail( params )
		end
	end
end
function modifier_bikov_e_orb_effect:OnAttackRecordDestroy( params )
	if not IsServer() then return end
	self.records[params.record] = nil
	if self.ability and not self.ability:IsNull() and self.ability._orb_choice then
		self.ability._orb_choice[params.record] = nil
	end
end

function modifier_bikov_e_orb_effect:OnOrder( params )
	if not IsServer() then return end
	if params.unit ~= self:GetParent() then return end

	if params.ability then
		if params.ability == self:GetAbility() then
			self.cast = true
			return
		end
		local pass = false
		local behavior = params.ability:GetBehaviorInt()
		if self:FlagExist( behavior, DOTA_ABILITY_BEHAVIOR_DONT_CANCEL_CHANNEL ) or 
			self:FlagExist( behavior, DOTA_ABILITY_BEHAVIOR_DONT_CANCEL_MOVEMENT ) or
			self:FlagExist( behavior, DOTA_ABILITY_BEHAVIOR_IGNORE_CHANNEL )
		then
			pass = true
		end

		if self.cast and (not pass) then
			self.cast = false
		end
	else
		if self.cast then
			if params.order_type == DOTA_UNIT_ORDER_MOVE_TO_POSITION or
				params.order_type == DOTA_UNIT_ORDER_MOVE_TO_TARGET or
				params.order_type == DOTA_UNIT_ORDER_ATTACK_MOVE or
				params.order_type == DOTA_UNIT_ORDER_ATTACK_TARGET or
				params.order_type == DOTA_UNIT_ORDER_STOP or
				params.order_type == DOTA_UNIT_ORDER_HOLD_POSITION
			then
				self.cast = false
			end
		end
	end
end

function modifier_bikov_e_orb_effect:GetModifierProjectileName()
	if not IsServer() then return end
	if not self.ability or self.ability:IsNull() or not self.ability.GetProjectileName then return end
	local caster = self:GetCaster()
	if not caster or caster:IsNull() then return end

	if self:ShouldLaunch( caster:GetAggroTarget() ) then
		return self.ability:GetProjectileName()
	end
end

function modifier_bikov_e_orb_effect:ShouldLaunch( target )
	if not target or target:IsNull() or not self.ability or self.ability:IsNull() then
		return false
	end
	local caster = self:GetCaster()
	local parent = self:GetParent()
	if not caster or caster:IsNull() or not parent or parent:IsNull() or parent:IsIllusion() then
		return false
	end

	local launch = self.cast
	if (not launch) and self.ability:GetAutoCastState() then
		if self.ability.CastFilterResultTarget ~= CDOTA_Ability_Lua.CastFilterResultTarget then
			if self.ability:CastFilterResultTarget( target ) == UF_SUCCESS then
				launch = true
			end
		else
			local nResult = UnitFilter(
				target,
				self.ability:GetAbilityTargetTeam(),
				self.ability:GetAbilityTargetType(),
				self.ability:GetAbilityTargetFlags(),
				caster:GetTeamNumber()
			)
			if nResult == UF_SUCCESS then
				launch = true
			end
		end
	end

	if launch and self.ability:IsFullyCastable() and (not parent:IsSilenced()) then
		return true
	end

	return false
end

function modifier_bikov_e_orb_effect:FlagExist(a,b)
	local p,c,d=1,0,b
	while a>0 and b>0 do
		local ra,rb=a%2,b%2
		if ra+rb>1 then c=c+p end
		a,b,p=(a-ra)/2,(b-rb)/2,p*2
	end
	return c==d
end