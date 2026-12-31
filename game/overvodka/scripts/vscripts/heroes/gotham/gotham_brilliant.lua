-- the "!!" of the E ability doubles one skill; the skills ask for it here
LinkLuaModifier("modifier_gotham_e", "heroes/gotham/gotham_e", LUA_MODIFIER_MOTION_NONE)

-- uses the "!!" up and returns how many times bigger the damage is
function GothamTakeBrilliant(caster)
    local modifier = caster:FindModifierByName("modifier_gotham_e")
    if not modifier or modifier.record then return 1 end
    local ability = modifier:GetAbility()
    local multiplier = ability and ability:GetSpecialValueFor("multiplier") / 100 or 1
    modifier:Destroy()
    return multiplier
end

-- a brilliant move that kills a hero gives the skills back
function GothamBrilliantKill(caster, target)
    if not target or target:IsNull() or not target:IsRealHero() or target:IsAlive() then return end
    for _, name in pairs({ "gotham_q", "gotham_w", "gotham_e" }) do
        local ability = caster:FindAbilityByName(name)
        if ability then ability:EndCooldown() end
    end
    caster:EmitSound("gotham_brilliant")
    local particle = ParticleManager:CreateParticle("particles/heroes/gotham/gotham_brilliant_pop.vpcf", PATTACH_OVERHEAD_FOLLOW, caster)
    ParticleManager:ReleaseParticleIndex(particle)
end
