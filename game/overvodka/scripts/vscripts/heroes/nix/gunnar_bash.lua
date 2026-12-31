LinkLuaModifier( "modifier_gunnar_bash", "heroes/nix/gunnar_bash", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_gunnar_bash_armor", "heroes/nix/gunnar_bash", LUA_MODIFIER_MOTION_NONE )

gunnar_bash = class({})

function gunnar_bash:Precache( context )
	PrecacheResource( "soundfile", "soundevents/heroes/nix_sounds.vsndevts", context )
	PrecacheResource( "particle", "particles/econ/items/spirit_breaker/spirit_breaker_weapon_ti8/spirit_breaker_bash_ti8.vpcf", context )
end

function gunnar_bash:Spawn()
	if not IsServer() then return end
end

function gunnar_bash:GetIntrinsicModifierName()
	return "modifier_gunnar_bash"
end


modifier_gunnar_bash = class({})

function modifier_gunnar_bash:IsHidden() return true end
function modifier_gunnar_bash:IsDebuff() return false end
function modifier_gunnar_bash:IsPurgable() return false end

function modifier_gunnar_bash:OnCreated()
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	self.chance = (self.ability and not self.ability:IsNull()) and self.ability:GetSpecialValueFor( "chance_pct" ) or 0
	if IsServer() and not self.pseudoseed then
		self.pseudoseed = RandomInt( 1, 100 )
	end
end

function modifier_gunnar_bash:OnRefresh()
	self:OnCreated()	
end

function modifier_gunnar_bash:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
	}
end

function modifier_gunnar_bash:GetModifierProcAttack_Feedback( params )
	if not IsServer() then return end
	if IsServer() and params.target and not params.target.IsBuilding then return end -- an item on the ground
	if not params or not self.parent or self.parent:IsNull() then return end
	if params.attacker ~= self.parent then return end
	if not self.ability or self.ability:IsNull() then return end
	if self.parent:PassivesDisabled() then return end
	if not self.ability:IsFullyCastable() then return end
	if self.parent:IsIllusion() then return end
	local target = params.target
	if not target or target:IsNull() or not target:IsAlive() then return end
	if target:IsMagicImmune() then return end
	local filter = UnitFilter(
		target,
		DOTA_UNIT_TARGET_TEAM_ENEMY,
		DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
		self.parent:GetTeamNumber()
	)
	if filter~=UF_SUCCESS then return end
	if not RollPseudoRandomPercentage( self.chance or 0, self.pseudoseed or 1, self.parent ) then return end
	self.ability:UseResources( false, false, false, true )
	self:Bash( target )
end

function modifier_gunnar_bash:Bash( target )
	if not target or target:IsNull() or not target:IsAlive() then return end
	if not self.parent or self.parent:IsNull() or not self.ability or self.ability:IsNull() then return end

	local status_resist_mult = math.max( 0, 1 - target:GetStatusResistance() )
	local stun_duration = self.ability:GetSpecialValueFor( "duration" ) * status_resist_mult
	local knockback_duration = self.ability:GetSpecialValueFor( "knockback_duration" )
	local knockback_height = self.ability:GetSpecialValueFor( "knockback_height" )
	local armor_duration = self.ability:GetSpecialValueFor("armor_duration")
	local damage = self.ability:GetSpecialValueFor("damage")

	if knockback_duration > 0 then
		local origin = target:GetAbsOrigin()
		target:AddNewModifier(
			self.parent,
			self.ability,
			"modifier_knockback",
			{
				center_x = origin.x,
				center_y = origin.y,
				center_z = origin.z,
				duration = knockback_duration,
				knockback_duration = knockback_duration,
				knockback_distance = 0,
				knockback_height = knockback_height,
			}
		)
	end
	if stun_duration > 0 and not target:IsNull() and target:IsAlive() then
		target:AddNewModifier( self.parent, self.ability, "modifier_generic_stunned_lua", { duration = stun_duration } )
	end
	if armor_duration > 0 and not target:IsNull() and target:IsAlive() then
		target:AddNewModifier( self.parent, self.ability, "modifier_gunnar_bash_armor", { duration = armor_duration } )
	end
	if target:IsNull() or not target:IsAlive() then return end
	self:PlayEffects( target, target:IsCreep() )
	ApplyDamage( { victim = target, attacker = self.parent, damage = damage, damage_type = DAMAGE_TYPE_MAGICAL, ability = self.ability } )
end

function modifier_gunnar_bash:PlayEffects( target, isCreep )
	if not target or target:IsNull() then return end
	local effect_cast = ParticleManager:CreateParticle( "particles/econ/items/spirit_breaker/spirit_breaker_weapon_ti8/spirit_breaker_bash_ti8.vpcf", PATTACH_POINT_FOLLOW, target )
	ParticleManager:SetParticleControlEnt(effect_cast, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
	ParticleManager:ReleaseParticleIndex( effect_cast )
	EmitSoundOn( "gunnar", target )
end


modifier_gunnar_bash_armor = class({})

function modifier_gunnar_bash_armor:IsHidden() return false end
function modifier_gunnar_bash_armor:IsDebuff() return true end
function modifier_gunnar_bash_armor:IsPurgable() return true end

function modifier_gunnar_bash_armor:OnCreated()
	local ability = self:GetAbility()
	self.armor = (ability and not ability:IsNull()) and ability:GetSpecialValueFor("armor") or 0
end

function modifier_gunnar_bash_armor:OnRefresh()
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		local armor = ability:GetSpecialValueFor("armor")
		if armor > 0 then
			self.armor = armor
		end
	end
end

function modifier_gunnar_bash_armor:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
	}
end

function modifier_gunnar_bash_armor:GetModifierPhysicalArmorBonus()
	return -(self.armor or 0)
end
