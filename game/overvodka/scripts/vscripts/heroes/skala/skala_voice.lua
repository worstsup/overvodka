-- phrases of Skala: skala_v_<group>_<number>
local PHRASES = {
    q = { "skala_v_q_1" },
    w = { "skala_v_w_1", "skala_v_w_2" },
    d = { "skala_v_d" },
    kill = { "skala_v_kill_1", "skala_v_kill_2" },
}
local LONGEST_WAIT = 5

-- a skill interrupts the phrase before it, a polite phrase is said when he finishes talking
function SkalaSay(unit, group, polite)
    if not IsServer() or not unit or unit:IsNull() or not unit:IsRealHero() then return end
    local now = GameRules:GetGameTime()
    local left = unit.skala_phrase and unit.skala_phrase_end - now or 0
    -- a newer phrase cancels the one that is still waiting
    unit.skala_queue = (unit.skala_queue or 0) + 1
    if left > 0 and polite then
        local ticket = unit.skala_queue
        if left > LONGEST_WAIT then return end
        Timers:CreateTimer(left + 0.2, function()
            if unit:IsNull() or not unit:IsAlive() or unit.skala_queue ~= ticket then return end
            SkalaSay(unit, group)
        end)
        return
    end
    if left > 0 then unit:StopSound(unit.skala_phrase) end

    local list = PHRASES[group]
    local index = RandomInt(1, #list)
    unit.skala_last = unit.skala_last or {}
    if #list > 1 and unit.skala_last[group] == index then index = index % #list + 1 end
    unit.skala_last[group] = index
    unit.skala_phrase = list[index]
    unit.skala_phrase_end = now + unit:GetSoundDuration(list[index], "")
    unit:EmitSound(list[index])
end
