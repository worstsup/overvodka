LinkLuaModifier("modifier_gotham_r_scene", "heroes/gotham/gotham_r", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_gotham_r_caster", "heroes/gotham/gotham_r", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_gotham_r_target", "heroes/gotham/gotham_r", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_stunned_lua", "modifiers/generic/modifier_generic_stunned_lua", LUA_MODIFIER_MOTION_NONE)

local PUZZLES = require("heroes/gotham/gotham_puzzles")
local EXPLOSION = "particles/units/heroes/hero_marci/marci_unleash_pulse.vpcf"
local WAVE = "particles/units/heroes/hero_earthshaker/earthshaker_aftershock.vpcf"

local HIT_TIME = 16.9 -- the big hit of the edit; the damage lands at this moment
local EDIT_TIME = 19.0

gotham_r = class({})

-- the ultimate that waits for a move of this player
_G.GothamGames = _G.GothamGames or {}

if IsServer() and not _G.GothamListeners then
    _G.GothamListeners = true
    local function Find(event)
        local game = event.PlayerID and _G.GothamGames[event.PlayerID]
        if game and game.id == event.id and not game.ability:IsNull() then return game end
    end
    CustomGameEventManager:RegisterListener("gotham_board_move", function(_, event)
        local game = Find(event)
        if game then game.ability:OnMove(tostring(event.move)) end
    end)
    CustomGameEventManager:RegisterListener("gotham_board_give_up", function(_, event)
        local game = Find(event)
        if game then game.ability:Stop() end
    end)
end

function gotham_r:Precache(context)
    PrecacheResource("soundfile", "soundevents/heroes/gotham_sounds.vsndevts", context)
    PrecacheResource("particle", EXPLOSION, context)
    PrecacheResource("particle", WAVE, context)
end

function gotham_r:GetChannelTime()
    return self:GetSpecialValueFor("time")
end

-- every position comes once before any of them comes again
function gotham_r:NextPuzzle()
    if not self.bag or #self.bag == 0 then
        self.bag = {}
        for i = 1, #PUZZLES do self.bag[i] = i end
    end
    local index = table.remove(self.bag, RandomInt(1, #self.bag))
    return PUZZLES[index]
end

-- while the two are at the board or in the edit, the time of all their buffs and debuffs stands still.
-- buffs that heal or give mana would work for free all that time, so health and mana stand still too:
-- before the hit of the edit health does not change at all, after it health only does not grow
local FREEZE_STEP = 0.1

local function Freeze(units)
    local frozen = { units = {} }
    for _, unit in pairs(units) do
        local entry = { unit = unit, health = unit:GetHealth(), mana = unit:GetMana(), buffs = {} }
        for _, buff in pairs(unit:FindAllModifiers()) do
            local left = buff:GetRemainingTime()
            if buff:GetDuration() > 0 and left > 0 and not string.find(buff:GetName(), "modifier_gotham_r_", 1, true) then
                table.insert(entry.buffs, { buff = buff, left = left })
            end
        end
        table.insert(frozen.units, entry)
    end
    function frozen:Hold()
        for _, entry in pairs(self.units) do
            local unit = entry.unit
            if not entry.dead and (unit:IsNull() or not unit:IsAlive()) then entry.dead = true end
            if not entry.dead then
                for _, item in pairs(entry.buffs) do
                    if not item.buff:IsNull() then item.buff:SetDuration(math.max(item.left, 2 * FREEZE_STEP), true) end
                end
                if self.hit then entry.health = math.min(entry.health, unit:GetHealth()) end
                entry.mana = math.min(entry.mana, unit:GetMana())
                if unit:GetHealth() ~= entry.health then unit:SetHealth(entry.health) end
                if unit:GetMana() > entry.mana then unit:SetMana(entry.mana) end
            end
        end
    end
    function frozen:Release()
        if self.over then return end
        self:Hold()
        self.over = true
    end
    Timers:CreateTimer(0, function()
        if frozen.over then return end
        frozen:Hold()
        return FREEZE_STEP
    end)
    return frozen
end

function gotham_r:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    self.game = nil
    self.refund = true -- half of the cooldown comes back when there is no mate
    if not target or target:IsNull() or target:TriggerSpellAbsorb(self) then
        self:Stop()
        return
    end
    local player = caster:GetPlayerOwnerID()
    _G.GothamGameId = (_G.GothamGameId or 0) + 1
    local puzzle = self:NextPuzzle()
    self.game = {
        id = _G.GothamGameId,
        ability = self,
        player = player,
        viewer = target:GetPlayerOwnerID(), -- the enemy sees the board too, but can not move
        target = target,
        puzzle = puzzle,
    }
    _G.GothamGames[player] = self.game
    self.game.frozen = Freeze({ caster, target })
    target:AddNewModifier(caster, self, "modifier_gotham_r_target", { duration = self:GetChannelTime() + 0.1 })
    caster:AddNewModifier(caster, self, "modifier_gotham_r_caster", { duration = self:GetChannelTime() + 0.1 })
    EmitSoundOnLocationWithCaster(caster:GetAbsOrigin(), "gotham_mark", caster)
    local board = {
        id = self.game.id,
        fen = puzzle.fen,
        moves = puzzle.moves,
        time = self:GetChannelTime(),
        hero = target:GetUnitName(),
    }
    self:SendTo(player, "gotham_board_open", board)
    if self.game.viewer ~= player then
        board.moves = ""
        board.watch = 1
        self:SendTo(self.game.viewer, "gotham_board_open", board)
    end
end

function gotham_r:SendTo(id, name, data)
    local player = id >= 0 and PlayerResource:GetPlayer(id)
    if player then CustomGameEventManager:Send_ServerToPlayer(player, name, data) end
end

function gotham_r:Send(name, data)
    if not self.game then return end
    self:SendTo(self.game.player, name, data)
    if self.game.viewer ~= self.game.player then self:SendTo(self.game.viewer, name, data) end
end

-- the channel can not be ended from inside OnSpellStart, so wait for the next frame
function gotham_r:Stop()
    Timers:CreateTimer(0, function()
        if not self:IsNull() and self:IsChanneling() then self:GetCaster():InterruptChannel() end
    end)
end

function gotham_r:OnChannelThink()
    if not IsServer() or not self.game or self.game.over then return end
    local target = self.game.target
    if not target or target:IsNull() or not target:IsAlive() then
        self.game.over = true
        self:Stop()
        return
    end
    if (target:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Length2D() > self:GetSpecialValueFor("break_range") then
        self.game.over = true
        self:Stop()
    end
end

function gotham_r:OnMove(move)
    local game = self.game
    if not game or game.over or not self:IsChanneling() then return end
    if not string.find(" " .. game.puzzle.moves .. " ", " " .. move .. " ", 1, true) then return end
    if game.puzzle.mates[move] then
        game.over = true
        game.mate = true
        self:Send("gotham_board_result", { id = game.id, result = "mate", move = move })
        self:Stop()
        return
    end
    game.over = true
    game.shown = true
    self:Send("gotham_board_result", { id = game.id, result = "fail", move = move })
    self:Stop()
end

function gotham_r:OnChannelFinish(interrupted)
    if not IsServer() then return end
    local caster = self:GetCaster()
    local game = self.game
    caster:RemoveModifierByName("modifier_gotham_r_caster")
    if game then
        if game.mate then self.refund = false end
        if _G.GothamGames[game.player] == game then _G.GothamGames[game.player] = nil end
        if not game.target:IsNull() then game.target:RemoveModifierByNameAndCaster("modifier_gotham_r_target", caster) end
        if game.mate and caster:IsAlive() and not game.target:IsNull() and game.target:IsAlive() then
            self.game = nil
            self:Mate(game)
            return
        end
        game.frozen:Release()
        if not game.shown then self:Send(interrupted and "gotham_board_hide" or "gotham_board_result", { id = game.id, result = "fail" }) end
        self.game = nil
    end
    -- no mate: the ultimate is cancelled and comes back sooner.
    -- the stun of the edit can end the channel a second time, so this may happen only once for a cast and never after a mate
    if not self.refund then return end
    self.refund = false
    local left = self:GetCooldownTimeRemaining()
    self:EndCooldown()
    self:StartCooldown(left * self:GetSpecialValueFor("cancel_cooldown") / 100)
end

-- the edit covers the screens of both players, and the damage lands on its main hit
function gotham_r:Mate(game)
    local caster, target = self:GetCaster(), game.target
    caster:StartGesture(ACT_DOTA_CAST_ABILITY_4)
    caster:AddNewModifier(caster, self, "modifier_gotham_r_scene", { duration = EDIT_TIME })
    target:AddNewModifier(caster, self, "modifier_gotham_r_scene", { duration = HIT_TIME })
    local shown = {}
    for _, id in pairs({ game.player, target:GetPlayerOwnerID() }) do
        local player = id >= 0 and not shown[id] and PlayerResource:GetPlayer(id)
        if player then
            shown[id] = true
            CustomGameEventManager:Send_ServerToPlayer(player, "gotham_edit_show", {})
        end
    end
    Timers:CreateTimer(EDIT_TIME, function() game.frozen:Release() end)
    Timers:CreateTimer(HIT_TIME, function()
        if self:IsNull() or caster:IsNull() or target:IsNull() then return end
        target:RemoveModifierByNameAndCaster("modifier_gotham_r_scene", caster)
        if not target:IsAlive() then return end
        game.frozen.hit = true
        self:Hit(target)
        -- the hit is the only thing that reaches him: until the end of the edit nobody can touch him again
        if not target:IsNull() and target:IsAlive() then
            target:AddNewModifier(caster, self, "modifier_gotham_r_scene", { duration = EDIT_TIME - HIT_TIME })
        end
    end)
end

function gotham_r:Hit(target)
    local caster = self:GetCaster()
    local origin = target:GetAbsOrigin()
    for _, name in pairs({ EXPLOSION, WAVE }) do
        local particle = ParticleManager:CreateParticle(name, PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(particle, 0, origin)
        ParticleManager:SetParticleControl(particle, 1, Vector(300, 300, 300))
        ParticleManager:ReleaseParticleIndex(particle)
    end
    EmitSoundOnLocationWithCaster(origin, "gotham_rook_hit", caster)
    -- the end of the edit still covers his screen, so he stays stunned until it is over
    local stun = EDIT_TIME - HIT_TIME + self:GetSpecialValueFor("stun_duration") * (1 - target:GetStatusResistance())
    target:AddNewModifier(caster, self, "modifier_generic_stunned_lua", { duration = stun })
    local dealt = ApplyDamage({
        victim = target,
        attacker = caster,
        damage = self:GetSpecialValueFor("damage"),
        damage_type = self:GetAbilityDamageType(),
        ability = self,
    })
    SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, target, dealt, nil)
end

-- while Levy thinks, the enemy sits at the board: no walking, no teleports, no skills
modifier_gotham_r_target = class({})

function modifier_gotham_r_target:IsHidden() return false end
function modifier_gotham_r_target:IsDebuff() return true end
function modifier_gotham_r_target:IsPurgable() return false end
function modifier_gotham_r_target:GetEffectName() return "particles/heroes/gotham/gotham_promote_queen.vpcf" end
function modifier_gotham_r_target:GetEffectAttachType() return PATTACH_ABSORIGIN_FOLLOW end

function modifier_gotham_r_target:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_PROVIDES_VISION] = true,
        [MODIFIER_STATE_ATTACK_IMMUNE] = true,
        [MODIFIER_STATE_MAGIC_IMMUNE] = true,
    }
end

function modifier_gotham_r_target:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_MAGICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PURE,
    }
end

-- no attacks, no magic and no damage instead of the invulnerable state: the game ends a channel whose target becomes invulnerable
function modifier_gotham_r_target:GetAbsoluteNoDamagePhysical() return 1 end
function modifier_gotham_r_target:GetAbsoluteNoDamageMagical() return 1 end
function modifier_gotham_r_target:GetAbsoluteNoDamagePure() return 1 end

function modifier_gotham_r_target:GetOverrideAnimation() return ACT_DOTA_DISABLED end

-- Levy can not be hurt while he looks for the mate
modifier_gotham_r_caster = class({})

function modifier_gotham_r_caster:IsHidden() return true end
function modifier_gotham_r_caster:IsPurgable() return false end
function modifier_gotham_r_caster:CheckState() return { [MODIFIER_STATE_INVULNERABLE] = true } end

-- nobody can touch the two while they watch
modifier_gotham_r_scene = class({})

function modifier_gotham_r_scene:IsHidden() return true end
function modifier_gotham_r_scene:IsDebuff() return false end
function modifier_gotham_r_scene:IsPurgable() return false end

function modifier_gotham_r_scene:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
    }
end
