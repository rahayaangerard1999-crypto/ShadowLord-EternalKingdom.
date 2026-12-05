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

return M
