OvervodkaCar = OvervodkaCar or class({})

OvervodkaCar.UNIT_NAME = "npc_overvodka_car"
OvervodkaCar.DEBUG = false

function OvervodkaCar:dprint(msg)
    if self.DEBUG then
        print("[OvervodkaCar] " .. tostring(msg))
    end
end

local FIRST_SPAWN_DELAY = 60
local RESPAWN_DELAY     = 30
local CENTER            = Vector(0, 0, 0)
local ORBIT_RADIUS      = 3050
local SPEED             = 1000
local ACCEL_TIME        = 3.0
local GRAB_RADIUS       = 900
local GRAB_WINDUP       = 0.5
local HOOK_SPEED        = 1800
local HAND_PULL_SPEED   = 2200
local HAND_PULL_STOP    = 120
local WARNING_SOUND_CD  = 1.0
local TURN_RATE         = 45
local EXPLODE_DIST      = 300
local SCATTER_MIN       = 250
local SCATTER_MAX       = 600
local SCATTER_HEIGHT    = 250
local SCATTER_DURATION  = 0.45
local EXPLOSION_DMG_PCT = 20
local CAR_TEAM          = DOTA_TEAM_NEUTRALS
local REVEAL_RADIUS     = 500

local REVEAL_TEAMS = {
    DOTA_TEAM_GOODGUYS, DOTA_TEAM_BADGUYS,
    DOTA_TEAM_CUSTOM_1, DOTA_TEAM_CUSTOM_2, DOTA_TEAM_CUSTOM_3, DOTA_TEAM_CUSTOM_4,
    DOTA_TEAM_CUSTOM_5, DOTA_TEAM_CUSTOM_6, DOTA_TEAM_CUSTOM_7, DOTA_TEAM_CUSTOM_8,
}

local WARN_PARTICLE     = "particles/heroes/epstein/shared/epstein_grab_warning.vpcf"
local EXPLODE_PARTICLE  = "particles/events/crownfall/survivors/abilities/techies/techies_explosion_land_mine_explode.vpcf"
local TRAIL_PARTICLE    = "particles/units/tck/tck_trail.vpcf"

function OvervodkaCar:Init()
    if not IsServer() then return end

    if not self._cmd_registered then
        self._cmd_registered = true
        Convars:RegisterCommand("overvodka_car_spawn", function()
            OvervodkaCar:dprint("convar overvodka_car_spawn -> SpawnCar()")
            OvervodkaCar:SpawnCar()
        end, "Spawn the overvodka car immediately", FCVAR_CHEAT)
    end

    if self.initialized then return end

    if GetMapName() == "overvodka_5x5" then return end

    local state = GameRules:State_Get()
    if state ~= DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then
        Timers:CreateTimer(0.5, function()
            OvervodkaCar:Init()
        end)
        return
    end

    self.initialized = true
    self.activeCar = nil

    Timers:CreateTimer(FIRST_SPAWN_DELAY, function()
        OvervodkaCar:SpawnCar()
    end)
end

function OvervodkaCar:SpawnCar()
    if not IsServer() then return end
    if GetMapName() == "overvodka_5x5" then return end
    if not overvodka_events then return end

    local angle = RandomFloat(0, 2 * math.pi)
    local pos = CENTER + Vector(math.cos(angle), math.sin(angle), 0) * ORBIT_RADIUS
    pos = GetGroundPosition(pos, nil)

    local car = CreateUnitByName(self.UNIT_NAME, pos, false, nil, nil, CAR_TEAM)
    if not car or car:IsNull() then
        print("[OvervodkaCar] Failed to spawn " .. self.UNIT_NAME)
        Timers:CreateTimer(RESPAWN_DELAY, function()
            OvervodkaCar:SpawnCar()
        end)
        return
    end

    self.activeCar = car

    local hook = car:FindAbilityByName("overvodka_car_hook")
    if hook then hook:SetLevel(1) end

    car:AddNewModifier(car, nil, "modifier_overvodka_car_invuln", {})
    car:AddNewModifier(car, nil, "modifier_overvodka_car_drive", {})
    EmitSoundOn("tck_loop", car)
    self:dprint(string.format("SpawnCar ent=%d pos=%s team=%d hook=%s",
        car:entindex(), tostring(pos), car:GetTeamNumber(), tostring(hook ~= nil)))
end

function OvervodkaCar:OnCarExploded()
    if not IsServer() then return end
    self.activeCar = nil
    Timers:CreateTimer(RESPAWN_DELAY, function()
        OvervodkaCar:SpawnCar()
    end)
end

modifier_overvodka_car_invuln = class({})

function modifier_overvodka_car_invuln:IsHidden() return true end
function modifier_overvodka_car_invuln:IsPurgable() return false end
function modifier_overvodka_car_invuln:RemoveOnDeath() return false end

function modifier_overvodka_car_invuln:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE]  = true,
        [MODIFIER_STATE_MAGIC_IMMUNE]  = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

modifier_overvodka_car_drive = class({})

function modifier_overvodka_car_drive:IsHidden() return true end
function modifier_overvodka_car_drive:IsPurgable() return false end
function modifier_overvodka_car_drive:RemoveOnDeath() return false end

function modifier_overvodka_car_drive:GetMotionPriority()
    return DOTA_MOTION_CONTROLLER_PRIORITY_ULTRA
end

function modifier_overvodka_car_drive:OnCreated(kv)
    self.car = self:GetParent()
    if not IsServer() then return end

    local radial = self.car:GetAbsOrigin() - CENTER
    radial.z = 0
    if radial:Length2D() < 1 then radial = Vector(1, 0, 0) end
    self.theta = math.atan2(radial.y, radial.x)
    self.orbit_sign = (RandomInt(0, 1) == 1) and 1 or -1

    self.phase = "orbit"       -- "orbit" -> "drive_center"
    self.captured = {}         -- entindex -> true
    self.has_captured = false
    self._exploded = false

    self.current_angle = self:GetTangentYaw()
    self.car:SetLocalAngles(0, self.current_angle, 0)
    self._last_update_t = GameRules:GetGameTime()

    local trail = ParticleManager:CreateParticle(TRAIL_PARTICLE, PATTACH_ABSORIGIN_FOLLOW, self.car)
    self:AddParticle(trail, false, false, -1, false, false)

    self._motion_active = false
    self._update_count = 0
    self._think_count = 0
    self._interrupt_count = 0
    self._reapply_count = 0

    OvervodkaCar:dprint(string.format(
        "drive:OnCreated ent=%d alive=%s rooted=%s stunned=%s pos=%s",
        self.car:entindex(),
        tostring(self.car:IsAlive()),
        tostring(self.car:IsRooted()),
        tostring(self.car:IsStunned()),
        tostring(self.car:GetAbsOrigin())
    ))
    self._motion_attempts = 0
    self:TryApplyMotion("OnCreated")

    self:StartIntervalThink(FrameTime())
end

function modifier_overvodka_car_drive:TryApplyMotion(where)
    if self._motion_active or self._exploded then return end
    local ok = self:ApplyHorizontalMotionController()
    OvervodkaCar:dprint(string.format("ApplyHorizontalMotionController [%s] -> %s", tostring(where), tostring(ok)))
    if ok then
        self._motion_active = true
    end
end

function modifier_overvodka_car_drive:OnIntervalThink()
    if not IsServer() then return end
    local car = self:GetParent()
    if not IsValid(car) then return end

    self._think_count = (self._think_count or 0) + 1

    local hmc = car:IsCurrentlyHorizontalMotionControlled()
    if not self._exploded and not hmc then
        local ok = self:ApplyHorizontalMotionController()
        self._reapply_count = (self._reapply_count or 0) + 1
        if self._reapply_count <= 5 or self._reapply_count % 60 == 0 then
            OvervodkaCar:dprint(string.format("reapply #%d (hmc was false) -> %s", self._reapply_count, tostring(ok)))
        end
        if ok then self._motion_active = true end
    end

    if self._think_count % 60 == 1 then
        OvervodkaCar:dprint(string.format(
            "think#%d hmc=%s updates=%d reapply=%d interrupts=%d phase=%s pos=%s",
            self._think_count, tostring(hmc), self._update_count or 0,
            self._reapply_count or 0, self._interrupt_count or 0,
            tostring(self.phase), tostring(car:GetAbsOrigin())
        ))
    end

    if self._think_count % 5 == 1 then
        local pos = car:GetAbsOrigin()
        for _, team in ipairs(REVEAL_TEAMS) do
            AddFOWViewer(team, pos, REVEAL_RADIUS, 0.2, false)
        end
    end
end

function modifier_overvodka_car_drive:GetTangentYaw()
    local tx = -math.sin(self.theta) * self.orbit_sign
    local ty =  math.cos(self.theta) * self.orbit_sign
    return math.deg(math.atan2(ty, tx))
end

function modifier_overvodka_car_drive:UpdateHorizontalMotion(me, dt)
    if not IsServer() then return end
    if self._exploded then return end
    if not IsValid(me) then
        self:Destroy()
        return
    end

    self._update_count = (self._update_count or 0) + 1
    if self._update_count == 1 then
        OvervodkaCar:dprint("UpdateHorizontalMotion: FIRST CALL — контроллер тикает")
    end

    local elapsed = self:GetElapsedTime()
    local speed = SPEED * math.min(elapsed / ACCEL_TIME, 1.0)

    local now = GameRules:GetGameTime()
    local rdt = now - (self._last_update_t or now)
    self._last_update_t = now
    if rdt <= 0 then rdt = dt end
    if rdt > 0.2 then rdt = 0.2 end

    local cur = me:GetOrigin()

    if self.phase == "orbit" then
        local omega = (speed / ORBIT_RADIUS) * self.orbit_sign
        self.theta = self.theta + omega * rdt
        local pos = CENTER + Vector(math.cos(self.theta), math.sin(self.theta), 0) * ORBIT_RADIUS
        self.current_angle = self:GetTangentYaw()
        me:SetOrigin(Vector(pos.x, pos.y, cur.z))
        me:SetLocalAngles(0, self.current_angle, 0)
    else
        local to_center = CENTER - cur
        to_center.z = 0
        if to_center:Length2D() > 1 then
            self.target_angle = VectorToAngles(to_center:Normalized()).y
            self:TurnLogic(rdt)
        end

        local rad = math.rad(self.current_angle)
        local fwd = Vector(math.cos(rad), math.sin(rad), 0)
        local nextpos = cur + fwd * speed * rdt
        me:SetOrigin(Vector(nextpos.x, nextpos.y, cur.z))

        if (CENTER - nextpos):Length2D() <= EXPLODE_DIST then
            self:Explode()
            return
        end
    end

    if elapsed >= ACCEL_TIME then
        self:TryGrab()
    end
end

function modifier_overvodka_car_drive:TurnLogic(dt)
    local angle_diff = AngleDiff(self.current_angle, self.target_angle)
    local turn_speed = TURN_RATE * dt
    if math.abs(angle_diff) <= turn_speed then
        self.current_angle = self.target_angle
    else
        local sign = (angle_diff < 0) and 1 or -1
        self.current_angle = self.current_angle + sign * turn_speed
    end
    self.car:SetLocalAngles(0, self.current_angle, 0)
end

function modifier_overvodka_car_drive:TryGrab()
    local units = FindUnitsInRadius(
        self.car:GetTeamNumber(),
        self.car:GetAbsOrigin(), nil,
        GRAB_RADIUS,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
        FIND_ANY_ORDER, false
    )

    for _, unit in pairs(units) do
        if IsValid(unit) and unit:IsAlive() and not unit:IsOutOfGame()
            and not unit:IsCourier() and not unit:IsBuilding() and not unit:IsOther()
            and not unit:HasModifier("modifier_overvodka_car_grab_warning")
            and not unit:HasModifier("modifier_overvodka_car_hand_pull")
            and not unit:HasModifier("modifier_overvodka_car_captured")
        then
            OvervodkaCar:dprint("TryGrab: warning -> " .. unit:GetUnitName())
            unit:AddNewModifier(self.car, nil, "modifier_overvodka_car_grab_warning", {
                car_entindex = self.car:entindex(),
            })
        end
    end
end

function modifier_overvodka_car_drive:Explode()
    if self._exploded then return end
    self._exploded = true

    local car = self.car
    if not IsValid(car) then return end
    local center_pos = car:GetAbsOrigin()
    StopSoundOn("tck_loop", car)
    StopSoundOn("ezda", car)

    local list = {}
    for eidx, _ in pairs(self.captured or {}) do
        list[#list + 1] = eidx
    end
    self.captured = {}

    local p = ParticleManager:CreateParticle(EXPLODE_PARTICLE, PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(p, 0, center_pos)
    ParticleManager:SetParticleControl(p, 1, Vector(0, 0, 600))
    ParticleManager:ReleaseParticleIndex(p)
    EmitSoundOnLocationWithCaster(center_pos, "Hero_Techies.RemoteMine.Detonate", car)
    EmitSoundOnLocationWithCaster(center_pos, "razgrom", car)

    local damageMultiplier = ChaosOrb and ChaosOrb.IsEffectActive and ChaosOrb:IsEffectActive("last_ride") and 4 or 1
    for _, eidx in ipairs(list) do
        local hero = EntIndexToHScript(eidx)
        if IsValid(hero) then
            hero:RemoveModifierByName("modifier_overvodka_car_captured")

            if hero:IsAlive() then
                local dmg = hero:GetMaxHealth() * EXPLOSION_DMG_PCT * damageMultiplier * 0.01
                ApplyDamage({
                    victim = hero,
                    attacker = car,
                    ability = nil,
                    damage = dmg,
                    damage_type = DAMAGE_TYPE_MAGICAL,
                })
            end

            if IsValid(hero) and hero:IsAlive() and not hero:IsOutOfGame() then
                hero:SetAbsOrigin(center_pos)

                local dir = RandomVector(1)
                dir.z = 0
                dir = dir:Normalized()

                local dist = RandomInt(SCATTER_MIN, SCATTER_MAX)
                local mod = hero:AddNewModifier(car, nil, "modifier_generic_arc_lua", {
                    duration = SCATTER_DURATION,
                    distance = dist,
                    height = SCATTER_HEIGHT,
                    dir_x = dir.x,
                    dir_y = dir.y,
                    fix_end = 1,
                    fix_duration = 1,
                    fix_height = 1,
                    isStun = 1,
                    isRestricted = 0,
                    isForward = 0,
                    activity = ACT_DOTA_FLAIL,
                })

                if mod and not mod:IsNull() then
                    mod:SetEndCallback(function(interrupted)
                        local u = EntIndexToHScript(eidx)
                        if IsValid(u) and u:IsAlive() and not u:IsOutOfGame() then
                            FindClearSpaceForUnit(u, u:GetAbsOrigin(), true)
                        end
                    end)
                else
                    FindClearSpaceForUnit(hero, hero:GetAbsOrigin(), true)
                end
            end
        end
    end

    local car_eidx = car:entindex()
    Timers:CreateTimer(FrameTime(), function()
        local c = EntIndexToHScript(car_eidx)
        if IsValid(c) then
            UTIL_Remove(c)
        end
    end)

    if OvervodkaCar then
        OvervodkaCar:OnCarExploded()
    end
end

function modifier_overvodka_car_drive:OnHorizontalMotionInterrupted()
    if not IsServer() then return end
    self._interrupt_count = (self._interrupt_count or 0) + 1
    if self._interrupt_count <= 8 then
        OvervodkaCar:dprint("OnHorizontalMotionInterrupted #" .. self._interrupt_count)
    end
end

function modifier_overvodka_car_drive:OnDestroy()
    if not IsServer() then return end
    OvervodkaCar:dprint("drive:OnDestroy (updates=" .. tostring(self._update_count or 0) .. ")")
    if self.captured then
        local list = {}
        for eidx, _ in pairs(self.captured) do
            list[#list + 1] = eidx
        end
        self.captured = {}
        for _, eidx in ipairs(list) do
            local hero = EntIndexToHScript(eidx)
            if IsValid(hero) then
                hero:RemoveModifierByName("modifier_overvodka_car_captured")
            end
        end
    end
end

--------------------------------------------------------------------------------
-- modifier_overvodka_car_grab_warning — окно 0.5с перед захватом
--------------------------------------------------------------------------------
modifier_overvodka_car_grab_warning = class({})

function modifier_overvodka_car_grab_warning:IsHidden() return false end
function modifier_overvodka_car_grab_warning:IsDebuff() return true end
function modifier_overvodka_car_grab_warning:IsPurgable() return false end

function modifier_overvodka_car_grab_warning:OnCreated(kv)
    if not IsServer() then return end

    self.car = kv and kv.car_entindex and EntIndexToHScript(tonumber(kv.car_entindex)) or nil
    self.time = 0
    self.fired = false

    local p = ParticleManager:CreateParticle(WARN_PARTICLE, PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    self:AddParticle(p, false, false, -1, false, false)

    if IsValid(self.car) then
        local drive = self.car:FindModifierByName("modifier_overvodka_car_drive")
        local now = GameRules:GetGameTime()
        if drive and (not drive._warn_sound_next or now >= drive._warn_sound_next) then
            drive._warn_sound_next = now + WARNING_SOUND_CD
            EmitSoundOn("tck_warning", self.car)
        end
    end

    self:StartIntervalThink(FrameTime())
end

function modifier_overvodka_car_grab_warning:OnIntervalThink()
    if not IsServer() then return end

    local hero = self:GetParent()
    if not IsValid(hero) or not hero:IsAlive() or hero:IsOutOfGame() then
        self:Destroy()
        return
    end
    if not IsValid(self.car) then
        self:Destroy()
        return
    end
    -- хук уже подключился (тянет или уже внутри) — предупреждение больше не нужно
    if hero:HasModifier("modifier_overvodka_car_captured")
        or hero:HasModifier("modifier_overvodka_car_hand_pull")
    then
        self:Destroy()
        return
    end

    if not self.fired then
        if self:GetElapsedTime() >= GRAB_WINDUP then
            self.fired = true
            self:FireHook(hero, self.car)
        end
    elseif self:GetElapsedTime() >= GRAB_WINDUP + 3.0 then
        self:Destroy()
    end
end

function modifier_overvodka_car_grab_warning:FireHook(hero, car)
    if not IsValid(hero) or not IsValid(car) then return end

    OvervodkaCar:dprint("FireHook -> " .. hero:GetUnitName())
    car:EmitSound("Item.Harpoon.Cast")

    local hook = car:FindAbilityByName("overvodka_car_hook")
    local info = {
        Target = hero,
        Source = car,
        Ability = hook,
        EffectName = "particles/heroes/epstein/shared/epstein_grab_projectile.vpcf",
        iMoveSpeed = HOOK_SPEED,
        bDodgeable = true,
        bVisibleToEnemies = true,
        bProvidesVision = false,
        ExtraData = { car_entindex = car:entindex() },
    }

    if hook then
        ProjectileManager:CreateTrackingProjectile(info)
    else
        OvervodkaCar:dprint("FireHook: overvodka_car_hook ability NOT found -> direct pull")
        hero:AddNewModifier(car, nil, "modifier_overvodka_car_hand_pull", {
            car_entindex = car:entindex(),
        })
    end
end


overvodka_car_hook = class({})

function overvodka_car_hook:OnProjectileHit_ExtraData(target, location, extraData)
    if not IsServer() then return true end
    if not IsValid(target) or not target:IsAlive() then return true end

    local car = extraData and extraData.car_entindex
        and EntIndexToHScript(tonumber(extraData.car_entindex)) or nil
    if not IsValid(car) then return true end

    if target:HasModifier("modifier_overvodka_car_hand_pull")
        or target:HasModifier("modifier_overvodka_car_captured")
    then
        return true
    end

    -- a hero who drives a taxi can not be pulled, so the hook stops the taxi first
    target:RemoveModifierByName("modifier_artur_w")
    target:EmitSound("Item.Harpoon.Target")
    target:AddNewModifier(car, self, "modifier_overvodka_car_hand_pull", {
        car_entindex = car:entindex(),
    })
    return true
end

modifier_overvodka_car_hand_pull = class({})

function modifier_overvodka_car_hand_pull:IsHidden() return true end
function modifier_overvodka_car_hand_pull:IsPurgable() return false end
function modifier_overvodka_car_hand_pull:RemoveOnDeath() return true end

function modifier_overvodka_car_hand_pull:OnCreated(kv)
    if not IsServer() then return end

    self.car = kv and kv.car_entindex and EntIndexToHScript(tonumber(kv.car_entindex)) or nil
    if not IsValid(self.car) then
        self:Destroy()
        return
    end

    if not self:ApplyHorizontalMotionController() then
        self:Destroy()
        return
    end
end

function modifier_overvodka_car_hand_pull:CheckState()
    return {
        [MODIFIER_STATE_STUNNED]           = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
    }
end

function modifier_overvodka_car_hand_pull:UpdateHorizontalMotion(unit, dt)
    if not IsServer() then return end
    if not IsValid(self.car) or not IsValid(unit) then
        self:Destroy()
        return
    end

    local center = self.car:GetAbsOrigin()
    local pos = unit:GetAbsOrigin()
    local delta = center - pos
    delta.z = 0
    local dist = delta:Length2D()

    if dist <= HAND_PULL_STOP then
        unit:AddNewModifier(self.car, self:GetAbility(), "modifier_overvodka_car_captured", {
            car_entindex = self.car:entindex(),
        })
        self:Destroy()
        return
    end

    local dir = delta:Normalized()
    local step = HAND_PULL_SPEED * dt
    if step > dist then step = dist end
    local np = pos + dir * step
    unit:SetAbsOrigin(Vector(np.x, np.y, pos.z))
end

function modifier_overvodka_car_hand_pull:OnHorizontalMotionInterrupted()
    if not IsServer() then return end
    self:Destroy()
end

function modifier_overvodka_car_hand_pull:OnDestroy()
    if not IsServer() then return end
    local unit = self:GetParent()
    if IsValid(unit) and unit:IsAlive() and not unit:IsOutOfGame()
        and not unit:HasModifier("modifier_overvodka_car_captured")
    then
        FindClearSpaceForUnit(unit, unit:GetAbsOrigin(), true)
    end
end

modifier_overvodka_car_captured = class({})

function modifier_overvodka_car_captured:IsHidden() return false end
function modifier_overvodka_car_captured:IsDebuff() return true end
function modifier_overvodka_car_captured:IsPurgable() return false end
function modifier_overvodka_car_captured:RemoveOnDeath() return true end

function modifier_overvodka_car_captured:OnCreated(kv)
    if not IsServer() then return end

    self.car = kv and kv.car_entindex and EntIndexToHScript(tonumber(kv.car_entindex)) or nil
    if not IsValid(self.car) then
        self:Destroy()
        return
    end

    self:GetParent():AddNoDraw()

    local drive = self.car:FindModifierByName("modifier_overvodka_car_drive")
    if drive then
        drive.captured = drive.captured or {}
        drive.captured[self:GetParent():entindex()] = true
        if self:GetParent():IsRealHero() and not drive.has_captured then
            drive.has_captured = true
            drive.phase = "drive_center"
            if IsValid(self.car) then
                EmitSoundOn("tck_fasten", self.car)
                EmitSoundOn("ezda", self.car)
            end
            OvervodkaCar:dprint("first HERO capture -> phase drive_center")
        end
    end

    self:StartIntervalThink(FrameTime())
end

function modifier_overvodka_car_captured:OnIntervalThink()
    if not IsServer() then return end

    local hero = self:GetParent()
    if not IsValid(hero) or not hero:IsAlive() then
        self:Destroy()
        return
    end
    if not IsValid(self.car) then
        self:Destroy()
        return
    end

    hero:SetAbsOrigin(self.car:GetAbsOrigin())
end

function modifier_overvodka_car_captured:CheckState()
    return {
        [MODIFIER_STATE_STUNNED]           = true,
        [MODIFIER_STATE_OUT_OF_GAME]       = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR]     = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP]    = true,
        [MODIFIER_STATE_INVULNERABLE]      = true,
        [MODIFIER_STATE_MAGIC_IMMUNE]      = true,
        [MODIFIER_STATE_UNSELECTABLE]      = true,
    }
end

function modifier_overvodka_car_captured:OnDestroy()
    if not IsServer() then return end

    local hero = self:GetParent()
    if not IsValid(hero) then return end

    hero:RemoveNoDraw()

    if IsValid(self.car) then
        local drive = self.car:FindModifierByName("modifier_overvodka_car_drive")
        if drive and drive.captured then
            drive.captured[hero:entindex()] = nil
        end
    end

    if hero:IsAlive() and not hero:IsOutOfGame() and not hero:HasModifier("modifier_generic_arc_lua") then
        FindClearSpaceForUnit(hero, hero:GetAbsOrigin(), true)
    end
end

if not OvervodkaCar.initialized then
    OvervodkaCar:Init()
end
