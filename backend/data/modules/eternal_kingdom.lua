local M = {}

local MAX_PRESENCES = 24

local function match_init(context, params)
    return {
        presences = {},
        tick_rate = 10,
        label = "ShadowLord Eternal Kingdom"
    }
end

local function match_join_attempt(context, dispatcher, tick, state, presence, metadata)
    local count = 0
    for _ in pairs(state.presences) do
        count = count + 1
    end
    if count >= MAX_PRESENCES then
        return state, false, "Dunia sedang penuh."
    end
    return state, true
end

local function match_join(context, dispatcher, tick, state, presences)
    for _, presence in ipairs(presences) do
        state.presences[presence.session_id] = presence
        dispatcher.broadcast_message(1, "PLAYER_JOINED", nil, nil, true)
    end
    return state
end

local function match_leave(context, dispatcher, tick, state, presences)
    for _, presence in ipairs(presences) do
        state.presences[presence.session_id] = nil
        dispatcher.broadcast_message(1, "PLAYER_LEFT", nil, nil, true)
    end
    return state
end

local function match_loop(context, dispatcher, tick, state, messages)
    -- Relay Godot MultiplayerAPI packets through the Nakama match.
    -- Gameplay authority and packet validation will be moved server-side
    -- before public release.
    for _, message in ipairs(messages) do
        dispatcher.broadcast_message(message.op_code, message.data, nil, message.sender, true)
    end
    return state
end

local function match_terminate(context, dispatcher, tick, state, grace_seconds)
    return state
end

local function match_signal(context, dispatcher, tick, state, data)
    return state, data
end

nk.register_match("eternal_kingdom_global", {
    match_init = match_init,
    match_join_attempt = match_join_attempt,
    match_join = match_join,
    match_leave = match_leave,
    match_loop = match_loop,
    match_terminate = match_terminate,
    match_signal = match_signal
})


-- One server-validated guild raid attempt per player and UTC day.
-- Damage and coin reward are fixed on the server; clients cannot submit stats.
local BOSS_MAX_HP = 100000

local function guild_raid_attack(context, payload)
    if not context.user_id or context.user_id == "" then
        error("Authentication required.")
    end
    local ok, request = pcall(nk.json_decode, payload or "{}")
    if not ok or type(request) ~= "table" then
        error("Invalid raid request.")
    end
    local group_id = request.group_id
    if type(group_id) ~= "string" or #group_id ~= 36 then
        error("Invalid guild ID.")
    end

    local members, list_err = nk.group_users_list(group_id, 100)
    if list_err then error("Guild not found or unavailable.") end
    local is_member = false
    for _, member in ipairs(members) do
        if member.user and member.user.id == context.user_id and member.state <= 2 then
            is_member = true
            break
        end
    end
    if not is_member then error("Only guild members can join this raid.") end

    local today = os.date("!%Y-%m-%d")
    local personal_key = "raid_" .. group_id
    local boss_key = "boss_" .. group_id
    local records, read_err = nk.storage_read({
        { collection = "guild_raid_daily", key = personal_key, user_id = context.user_id },
        { collection = "guild_raid_boss", key = boss_key }
    })
    if read_err then error("Could not load guild raid state.") end
    local personal = records[1]
    local boss_record = records[2]
    local saved = personal and personal.value or {}
    local boss = boss_record and boss_record.value or {
        day = today, hp = BOSS_MAX_HP, defeated = false, contributions = {}
    }
    if boss.day ~= today then
        boss = { day = today, hp = BOSS_MAX_HP, defeated = false, contributions = {} }
    end
    if saved.last_day == today then
        return nk.json_encode({
            success = false, message = "Kamu sudah menyerang raid hari ini.",
            damage = 0, boss_hp = boss.hp, boss_max_hp = BOSS_MAX_HP,
            defeated = boss.defeated, contributions = boss.contributions
        })
    end
    if boss.defeated then
        return nk.json_encode({
            success = false, message = "Boss guild hari ini sudah dikalahkan.",
            damage = 0, boss_hp = 0, boss_max_hp = BOSS_MAX_HP,
            defeated = true, contributions = boss.contributions
        })
    end

    local damage = 1000
    boss.hp = math.max(0, boss.hp - damage)
    boss.contributions[context.user_id] = (boss.contributions[context.user_id] or 0) + damage
    boss.defeated = boss.hp == 0
    local daily_write = {
        collection = "guild_raid_daily", key = personal_key, user_id = context.user_id,
        value = { last_day = today }, version = personal and personal.version or "*",
        permission_read = 1, permission_write = 0
    }
    local boss_write = {
        collection = "guild_raid_boss", key = boss_key, value = boss,
        version = boss_record and boss_record.version or "*",
        permission_read = 2, permission_write = 0
    }
    local wallet_updates = {}
    if boss.defeated then
        local ranking = {}
        for user_id, score in pairs(boss.contributions) do
            table.insert(ranking, { user_id = user_id, damage = score })
        end
        table.sort(ranking, function(a, b)
            if a.damage == b.damage then return a.user_id < b.user_id end
            return a.damage > b.damage
        end)
        for index, entry in ipairs(ranking) do
            local reward = index == 1 and 500 or (index == 2 and 300 or (index == 3 and 200 or 50))
            table.insert(wallet_updates, {
                user_id = entry.user_id,
                changeset = { coins = reward },
                metadata = { source = "guild_raid_rank_reward", group_id = group_id, rank = index, date = today }
            })
        end
        boss.ranking = ranking
        boss_write.value = boss
    end

    local _, _, update_err = nk.multi_update({}, { daily_write, boss_write }, {}, wallet_updates, true)
    if update_err then error("Raid transaction failed. Please retry.") end
    return nk.json_encode({
        success = true,
        message = boss.defeated and "Boss guild dikalahkan! Hadiah peringkat dibagikan." or "Serangan berhasil!",
        damage = damage, boss_hp = boss.hp, boss_max_hp = BOSS_MAX_HP,
        defeated = boss.defeated, contributions = boss.contributions,
        ranking = boss.ranking or {}
    })
end

local function guild_raid_status(context, payload)
    if not context.user_id or context.user_id == "" then error("Authentication required.") end
    local request = nk.json_decode(payload or "{}")
    local group_id = request.group_id
    if type(group_id) ~= "string" or #group_id ~= 36 then error("Invalid guild ID.") end
    local members, list_err = nk.group_users_list(group_id, 100)
    if list_err then error("Guild not found or unavailable.") end
    local is_member = false
    for _, member in ipairs(members) do
        if member.user and member.user.id == context.user_id and member.state <= 2 then
            is_member = true
            break
        end
    end
    if not is_member then error("Only guild members can view this raid.") end
    local today = os.date("!%Y-%m-%d")
    local records = nk.storage_read({
        { collection = "guild_raid_boss", key = "boss_" .. group_id }
    })
    local boss = records[1] and records[1].value or {
        day = today, hp = BOSS_MAX_HP, defeated = false, contributions = {}
    }
    if boss.day ~= today then
        boss = { day = today, hp = BOSS_MAX_HP, defeated = false, contributions = {} }
    end
    local ranking = {}
    for user_id, score in pairs(boss.contributions or {}) do
        table.insert(ranking, { user_id = user_id, damage = score })
    end
    table.sort(ranking, function(a, b)
        if a.damage == b.damage then return a.user_id < b.user_id end
        return a.damage > b.damage
    end)
    return nk.json_encode({
        boss_hp = boss.hp, boss_max_hp = BOSS_MAX_HP,
        defeated = boss.defeated or false, ranking = ranking
    })
end

nk.register_rpc(guild_raid_status, "guild_raid_status")

nk.register_rpc(guild_raid_attack, "guild_raid_attack")

return M
