modifier_golovach_r_fury = class({})

function modifier_golovach_r_fury:IsHidden()
	return false
end
function modifier_golovach_r_fury:IsDebuff()
	return false
end
function modifier_golovach_r_fury:IsPurgable()
	return false
end

function modifier_golovach_r_fury:OnCreated( kv )
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	if not self.ability or self.ability:IsNull() then
		self.bonus_as = 0
		if IsServer() then
			self:Destroy()
		end
		return
	end
	self.bonus_as = self.ability:GetSpecialValueFor( "flurry_bonus_attack_speed" )
	self.recovery = self.ability:GetSpecialValueFor( "time_between_flurries" )
	self.charges = self.ability:GetSpecialValueFor( "charges_per_flurry" )
	self.timer = self.ability:GetSpecialValueFor( "max_time_window_per_hit" )
	self.radius = self.ability:GetSpecialValueFor( "pulse_radius" )
	self.damage = self.ability:GetSpecialValueFor( "pulse_damage" )
	self.duration = self.ability:GetSpecialValueFor( "pulse_debuff_duration" )
	self.pulse_as_slow = -self.ability:GetSpecialValueFor( "pulse_attack_slow_pct" )
	self.pulse_ms_slow = -self.ability:GetSpecialValueFor( "pulse_move_slow_pct" )
	if not IsServer() then return end
	if not self.parent or self.parent:IsNull() then
		self:Destroy()
		return
	end
	self.counter = self.charges
	self:SetStackCount( self.counter )
	self.success = 0
	self.animation = self.parent:AddNewModifier(
		self.parent,
		self.ability,
		"modifier_golovach_r_animation",
		{}
	)
	self:PlayEffects1()
	self:PlayEffects2( self.parent, self.counter )
end

function modifier_golovach_r_fury:OnRefresh( kv )
end

function modifier_golovach_r_fury:OnRemoved()
end

function modifier_golovach_r_fury:OnDestroy()
	if not IsServer() then return end
	if self.animation and not self.animation:IsNull() then
		self.animation:Destroy()
	end
	if not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end
	local main = self.parent:FindModifierByNameAndCaster( "modifier_golovach_r", self.parent )
	if not main or main:IsNull() then return end
	if self.forced then return end
	if not self.ability or self.ability:IsNull() then return end
	self.parent:AddNewModifier(
		self.parent,
		self.ability,
		"modifier_golovach_r_recovery",
		{
			duration = self.recovery,
			success = self.success,
		}
	)
end

function modifier_golovach_r_fury:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_IGNORE_ATTACKSPEED_LIMIT,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
	}
	return funcs
end

function modifier_golovach_r_fury:GetModifierAttackSpeed_Limit()
	return 1
end

function modifier_golovach_r_fury:GetModifierProcAttack_Feedback( params )
	if not IsServer() then return end
	if IsServer() and params.target and not params.target.IsBuilding then return end -- an item on the ground
	if not params or not params.target or params.target:IsNull() then return end
	if not self.parent or self.parent:IsNull() then return end
	self:StartIntervalThink( self.timer )
	self.counter = (self.counter or 1) - 1
	self:SetStackCount( self.counter )
	self:EditEffects2( self.counter )
	self:PlayEffects3( self.parent, params.target )
	if self.counter <= 0 then
		self.success = 1
		self:Pulse( params.target:GetOrigin() )
		if not self:IsNull() then
			self:Destroy()
		end
	end
end

function modifier_golovach_r_fury:GetModifierAttackSpeedBonus_Constant()
	return self.bonus_as or 0
end

function modifier_golovach_r_fury:GetActivityTranslationModifiers()
	if self:GetStackCount()==1 then
		return "flurry_pulse_attack"
	end

	if self:GetStackCount()%2==0 then
		return "flurry_attack_b"
	end

	return "flurry_attack_a"
end

function modifier_golovach_r_fury:OnIntervalThink()
	if not IsServer() then return end
	self:Destroy()
end

function modifier_golovach_r_fury:Pulse( center )
	if not self.parent or self.parent:IsNull() then return end
	local ability = (self.ability and not self.ability:IsNull()) and self.ability or nil
	local enemies = FindUnitsInRadius(
		self.parent:GetTeamNumber(),
		center,
		nil,
		self.radius,
		DOTA_UNIT_TARGET_TEAM_ENEMY,
		DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		0,
		0,
		false
	)
	local damageTable = {
		attacker = self.parent,
		damage = self.damage,
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = ability,
	}

	for _, enemy in pairs(enemies) do
		if enemy and not enemy:IsNull() and enemy:IsAlive() then
			damageTable.victim = enemy
			ApplyDamage(damageTable)
			if self:IsNull() or not self.parent or self.parent:IsNull() then
				break
			end
			if enemy and not enemy:IsNull() and enemy:IsAlive() then
				local direction = enemy:GetOrigin() - self.parent:GetOrigin()
				direction.z = 0
				if direction:Length2D() > 0.001 then
					direction = direction:Normalized()
				else
					direction = Vector(1, 0, 0)
				end
				enemy:AddNewModifier(
					self.parent,
					ability,
					"modifier_golovach_r_debuff",
					{
						duration = self.duration * (1 - enemy:GetStatusResistance()),
						as_slow = self.pulse_as_slow,
						ms_slow = self.pulse_ms_slow,
					}
				)
				enemy:AddNewModifier(
					self.parent,
					ability,
					"modifier_generic_arc_lua",
					{
						dir_x = direction.x,
						dir_y = direction.y,
						duration = 0.3,
						distance = 0,
						height = 100,
						activity = ACT_DOTA_FLAIL,
					}
				)
			end
		end
	end
	if not self:IsNull() and self.parent and not self.parent:IsNull() then
		self:PlayEffects4( center, self.radius )
	end
end

function modifier_golovach_r_fury:ForceDestroy()
	self.forced = true
	self:Destroy()
end

function modifier_golovach_r_fury:ShouldUseOverheadOffset()
	return true
end

function modifier_golovach_r_fury:PlayEffects1()
	local parent = self:GetParent()
	if not parent or parent:IsNull() then return end
	local particle_cast = "particles/units/heroes/hero_marci/marci_unleash_buff.vpcf"
	local sound_cast = "Hero_Marci.Unleash.Charged"
	local sound_cast2 = "Hero_Marci.Unleash.Charged.2D"
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_POINT_FOLLOW, parent )
	ParticleManager:SetParticleControlEnt(
		effect_cast,
		1,
		parent,
		PATTACH_POINT_FOLLOW,
		"eye_l",
		Vector(0,0,0),
		true
	)
	ParticleManager:SetParticleControlEnt(
		effect_cast,
		2,
		parent,
		PATTACH_POINT_FOLLOW,
		"eye_r",
		Vector(0,0,0),
		true
	)
	ParticleManager:SetParticleControlEnt(
		effect_cast,
		3,
		parent,
		PATTACH_POINT_FOLLOW,
		"attach_attack1",
		Vector(0,0,0),
		true
	)
	ParticleManager:SetParticleControlEnt(
		effect_cast,
		4,
		parent,
		PATTACH_POINT_FOLLOW,
		"attach_attack2",
		Vector(0,0,0),
		true
	)
	ParticleManager:SetParticleControlEnt(
		effect_cast,
		5,
		parent,
		PATTACH_POINT_FOLLOW,
		"attach_attack1",
		Vector(0,0,0),
		true
	)
	ParticleManager:SetParticleControlEnt(
		effect_cast,
		6,
		parent,
		PATTACH_POINT_FOLLOW,
		"attach_attack2",
		Vector(0,0,0),
		true
	)
	self:AddParticle(
		effect_cast,
		false,
		false,
		-1,
		false,
		false
	)
	EmitSoundOn( sound_cast, parent )
	local player = parent:GetPlayerOwner()
	if player and not player:IsNull() then
		EmitSoundOnClient( sound_cast2, player )
	end
end

function modifier_golovach_r_fury:PlayEffects2( caster, counter )
	if not caster or caster:IsNull() then return end
	local particle_cast = "particles/common/counters/unleash_stack.vpcf"
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_OVERHEAD_FOLLOW, caster )
	ParticleManager:SetParticleControl( effect_cast, 1, Vector( 0, counter, 0 ) )
	self:AddParticle(
		effect_cast,
		false,
		false,
		1,
		false,
		true
	)
	self.effect_cast = effect_cast
end

function modifier_golovach_r_fury:EditEffects2( counter )
	if self.effect_cast then
		ParticleManager:SetParticleControl( self.effect_cast, 1, Vector( 0, counter, 0 ) )
	end
end

function modifier_golovach_r_fury:PlayEffects3( caster, target )
	if not caster or caster:IsNull() or not target or target:IsNull() then return end
	local particle_cast = "particles/units/heroes/hero_marci/marci_unleash_attack.vpcf"
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_ABSORIGIN_FOLLOW, caster )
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

function modifier_golovach_r_fury:PlayEffects4( point, radius )
	local parent = self:GetParent()
	if not parent or parent:IsNull() then return end
	local particle_cast = "particles/units/heroes/hero_marci/marci_unleash_pulse.vpcf"
	local sound_cast = "golovach_r_hit"
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_WORLDORIGIN, nil )
	ParticleManager:SetParticleControl( effect_cast, 0, point )
	ParticleManager:SetParticleControl( effect_cast, 1, Vector(radius,radius,radius) )
	ParticleManager:ReleaseParticleIndex( effect_cast )
	EmitSoundOnLocationWithCaster( point, sound_cast, parent )
end
