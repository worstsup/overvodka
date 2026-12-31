LinkLuaModifier( "modifier_flash_w_orb_effect", "heroes/flash/flash_w", LUA_MODIFIER_MOTION_NONE )

flash_w = class({})

function flash_w:GetAbilityTextureName()
    local caster = self:GetCaster()
    if caster and not caster:IsNull() and caster:HasModifier("modifier_overvodka_store_skin_6") then
        return "flash_w_immortal"
    end
    return "flash_w"
end

function flash_w:GetCastRange(vLocation, hTarget)
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return 0 end
    return caster:Script_GetAttackRange()
end

function flash_w:Precache(context)
	PrecacheResource("soundfile", "soundevents/heroes/flash_sounds.vsndevts", context)
	PrecacheResource("particle", "particles/econ/items/storm_spirit/strom_spirit_ti8/gold_storm_spirit_ti8_overload_active_h.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/maelstorm_ti7.vpcf", context)
	PrecacheResource("particle", "particles/heroes/flash/skins/blackflash/flash_w_lightning.vpcf", context)
	PrecacheResource("particle", "particles/heroes/flash/skins/blackflash/flash_w_overload_impact.vpcf", context)
end

function flash_w:GetIntrinsicModifierName()
    return "modifier_flash_w_orb_effect"
end

function flash_w:OnOrbImpact( params )
	if not IsServer() then return end
	if params.target and not params.target.IsBuilding then return end -- an item on the ground
	if not params or not params.target or params.target:IsNull() then return end
	local caster = self:GetCaster()
	if not caster or caster:IsNull() then return end
	local target = params.target
	local has_skin = caster:HasModifier("modifier_overvodka_store_skin_6")

	EmitSoundOn("flash_w_"..RandomInt(1,2), target)
	local name = has_skin
		and "particles/heroes/flash/skins/blackflash/flash_w_lightning.vpcf"
		or "particles/econ/events/ti7/maelstorm_ti7.vpcf"
	local p = ParticleManager:CreateParticle(name, PATTACH_ABSORIGIN_FOLLOW, caster)
	ParticleManager:SetParticleControlEnt( p, 0, caster, PATTACH_POINT_FOLLOW, "attach_attack1", Vector(0,0,0), true )
	ParticleManager:SetParticleControlEnt( p, 1, target, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
	ParticleManager:ReleaseParticleIndex(p)

	local name2 = has_skin
		and "particles/heroes/flash/skins/blackflash/flash_w_overload_impact.vpcf"
		or "particles/econ/items/storm_spirit/strom_spirit_ti8/gold_storm_spirit_ti8_overload_active_h.vpcf"
	local p2 = ParticleManager:CreateParticle(name2, PATTACH_ABSORIGIN_FOLLOW, target)
	ParticleManager:ReleaseParticleIndex(p2)

	local damage_type = self:GetAbilityDamageType()
	ApplyDamage({victim = target, attacker = caster, damage = self:GetSpecialValueFor("damage"), damage_type = damage_type, ability = self})

	if caster and not caster:IsNull() and caster:HasScepter() and target and not target:IsNull() and target:IsAlive() then
        local totalDist = 0
		local mod = caster:FindModifierByName("modifier_flash_w_orb_effect")
		if not mod or mod:IsNull() or not mod.posHistory or #mod.posHistory < 2 then return end
        for i = 2, #mod.posHistory do
            totalDist = totalDist + (mod.posHistory[i].pos - mod.posHistory[i-1].pos):Length2D()
        end
        local extraDmg = totalDist * self:GetSpecialValueFor("damage_pct") * 0.01

        local caster_pos = caster:GetAbsOrigin()
        local knockback = {
            knockback_duration = 0.4,
            duration       = 0.4,
            knockback_distance = self:GetSpecialValueFor("knockback_distance"),
            knockback_height   = 100,
            center_x       = caster_pos.x,
            center_y       = caster_pos.y,
            center_z       = caster_pos.z
        }
		if target:HasModifier("modifier_knockback") then
			target:RemoveModifierByName("modifier_knockback")
		end
        target:AddNewModifier(caster, self, "modifier_knockback", knockback)
        local stun_duration = self:GetSpecialValueFor("stun_duration")
        if stun_duration > 0 then
		    target:AddNewModifier(caster, self, "modifier_generic_stunned_lua", {duration = stun_duration})
        end
        ApplyDamage({victim = target, attacker = caster, damage = extraDmg, damage_type = damage_type, ability = self})
    end
end

modifier_flash_w_orb_effect = class({})

function modifier_flash_w_orb_effect:IsHidden()
	return true
end

function modifier_flash_w_orb_effect:IsDebuff()
	return false
end

function modifier_flash_w_orb_effect:IsPurgable()
	return false
end

function modifier_flash_w_orb_effect:GetAttributes()
	return MODIFIER_ATTRIBUTE_PERMANENT
end

function modifier_flash_w_orb_effect:OnCreated( kv )
	self.ability = self:GetAbility()
	self.cast = false
	self.records = {}
	self.posHistory = {}
	if IsServer() then
		local parent = self:GetParent()
		if parent and not parent:IsNull() and not parent:IsIllusion() then
			self:StartIntervalThink(0.1)
		end
	end
end

function modifier_flash_w_orb_effect:OnRefresh( kv )
	self.ability = self:GetAbility()
end

function modifier_flash_w_orb_effect:OnDestroy( kv )
	if IsServer() then
		self:StartIntervalThink(-1)
	end
end

function modifier_flash_w_orb_effect:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    if not parent or parent:IsNull() or parent:IsIllusion() or not ability or ability:IsNull() then
        self:StartIntervalThink(-1)
        return
    end
    if not parent:HasScepter() or not parent:IsAlive() then
        if #self.posHistory > 0 then
            self.posHistory = {}
        end
        return
    end
    local time_window = ability:GetSpecialValueFor("time_damage")
    if time_window <= 0 then
        if #self.posHistory > 0 then
            self.posHistory = {}
        end
        return
    end
    local now = GameRules:GetGameTime()
    table.insert(self.posHistory, { pos = parent:GetAbsOrigin(), t = now })
    while #self.posHistory > 0 and now - self.posHistory[1].t > time_window do
        table.remove(self.posHistory, 1)
    end
end

function modifier_flash_w_orb_effect:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_EVENT_ON_ATTACK_FAIL,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,

		MODIFIER_EVENT_ON_ORDER,

		MODIFIER_PROPERTY_PROJECTILE_NAME,
	}

	return funcs
end

function modifier_flash_w_orb_effect:OnAttack( params )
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

function modifier_flash_w_orb_effect:GetModifierProcAttack_Feedback( params )
	if not IsServer() then return end
	if self.records[params.record] then
		if self.ability and not self.ability:IsNull() and self.ability.OnOrbImpact then
			self.ability:OnOrbImpact( params )
		end
	end
end

function modifier_flash_w_orb_effect:OnAttackFail( params )
	if not IsServer() then return end
	if self.records[params.record] then
		self.records[params.record] = nil
		local parent = self:GetParent()
		if not parent or parent:IsNull() or not parent:IsAlive() then return end
		if not params.target or params.target:IsNull() or not params.target:IsAlive() then return end
		parent:PerformAttack(params.target, true, true, true, true, false, false, true)
		if self.ability and not self.ability:IsNull() and self.ability.OnOrbImpact then
			if params.target and not params.target:IsNull() and params.target:IsAlive() then
				self.ability:OnOrbImpact( params )
			end
		end
	end
end

function modifier_flash_w_orb_effect:OnAttackRecordDestroy( params )
	if not IsServer() then return end
	self.records[params.record] = nil
end

function modifier_flash_w_orb_effect:OnOrder( params )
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

function modifier_flash_w_orb_effect:GetModifierProjectileName()
	if not self.ability or self.ability:IsNull() or not self.ability.GetProjectileName then return end
	if not IsServer() then return end
	local caster = self:GetCaster()
	if not caster or caster:IsNull() then return end

	if self:ShouldLaunch( caster:GetAggroTarget() ) then
		return self.ability:GetProjectileName()
	end
end

function modifier_flash_w_orb_effect:ShouldLaunch( target )
	if not target or target:IsNull() or not self.ability or self.ability:IsNull() then
		return false
	end
	local caster = self:GetCaster()
	local parent = self:GetParent()
	if not caster or caster:IsNull() or not parent or parent:IsNull() then
		return false
	end

	if self.ability:GetAutoCastState() then
		if self.ability.CastFilterResultTarget ~= CDOTA_Ability_Lua.CastFilterResultTarget then
			if self.ability:CastFilterResultTarget( target ) == UF_SUCCESS then
				self.cast = true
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
				self.cast = true
			end
		end
	end

	if self.cast and self.ability:IsFullyCastable() and (not parent:IsSilenced()) then
		return true
	end

	return false
end

function modifier_flash_w_orb_effect:FlagExist(a,b)
	local p,c,d=1,0,b
	while a>0 and b>0 do
		local ra,rb=a%2,b%2
		if ra+rb>1 then c=c+p end
		a,b,p=(a-ra)/2,(b-rb)/2,p*2
	end
	return c==d
end