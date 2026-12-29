local M = {}

local MAX_PRESENCES = 24

local function match_init(context, params)
    return {
        presences = {},
        relay_budget = {},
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
        state.relay_budget[presence.session_id] = nil
        dispatcher.broadcast_message(1, "PLAYER_LEFT", nil, nil, true)
    end
    return state
end

local GLOBAL_RELAY_MAX_OPCODE = 64
local GLOBAL_RELAY_MAX_BYTES = 16384
local GLOBAL_RELAY_MAX_MESSAGES_PER_TICK = 20

local function match_loop(context, dispatcher, tick, state, messages)
    -- Keep the Godot transport relay, but reject malformed, oversized, or
    -- unauthenticated packets and cap each participant's per-tick traffic.
    state.relay_budget = state.relay_budget or {}
    for _, message in ipairs(messages) do
        local sender = message.sender
        local session_id = sender and sender.session_id
        local opcode = message.op_code
        local data = message.data
        if session_id and state.presences[session_id]
            and type(opcode) == "number" and opcode % 1 == 0
            and opcode >= 0 and opcode <= GLOBAL_RELAY_MAX_OPCODE
            and type(data) == "string" and #data <= GLOBAL_RELAY_MAX_BYTES then
            local budget = state.relay_budget[session_id]
            if not budget or budget.tick ~= tick then
                budget = { tick = tick, count = 0 }
                state.relay_budget[session_id] = budget
            end
            if budget.count < GLOBAL_RELAY_MAX_MESSAGES_PER_TICK then
                budget.count = budget.count + 1
                dispatcher.broadcast_message(opcode, data, nil, sender, true)
            end
        end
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
local BOSS_MAX_HP = 25000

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

-- Secure player bazaar prototype. Items must already exist in server-owned inventory.
-- Clients cannot create inventory through these RPCs; only server gameplay rewards may do so.
local MARKET_ITEMS = {
    iron_ore = true,
    slime_gel = true,
    healing_herb = true,
    wolf_fang = true
}
local MARKET_MAX_PRICE = 1000000
local MARKET_MAX_LISTINGS = 10

local function market_inventory(user_id)
    local rows, err = nk.storage_read({
        { collection = "player_inventory", key = "items", user_id = user_id }
    })
    if err then error("Inventory tidak dapat dibaca.") end
    local row = rows[1]
    local value = row and row.value or { items = {} }
    value.items = value.items or {}
    return value, row
end

local function market_inventory_status(context, payload)
    if not context.user_id or context.user_id == "" then
        error("Authentication required.")
    end
    local inventory = market_inventory(context.user_id)
    local items = {}
    for item, amount in pairs(inventory.items or {}) do
        if MARKET_ITEMS[item] then
            local quantity = tonumber(amount) or 0
            if quantity > 0 then items[item] = math.floor(quantity) end
        end
    end
    return nk.json_encode({ items = items })
end

local function market_list(context, payload)
    if not context.user_id or context.user_id == "" then error("Authentication required.") end
    local ok, request = pcall(nk.json_decode, payload or "{}")
    if not ok or type(request) ~= "table" then error("Permintaan tidak valid.") end
    local item = request.item
    local quantity = tonumber(request.quantity)
    local price = tonumber(request.price)
    if type(item) ~= "string" or not MARKET_ITEMS[item] then error("Item tidak didukung.") end
    if not quantity or quantity % 1 ~= 0 or quantity < 1 or quantity > 99 then error("Jumlah harus 1–99.") end
    if not price or price % 1 ~= 0 or price < 1 or price > MARKET_MAX_PRICE then error("Harga tidak valid.") end

    local inventory, inv_row = market_inventory(context.user_id)
    local owned = tonumber(inventory.items[item]) or 0
    if owned < quantity then error("Stok item tidak mencukupi di inventori server.") end

    local rows = nk.storage_list(context.user_id, "player_market_listings", 100)
    if #rows >= MARKET_MAX_LISTINGS then error("Maksimal 10 listing aktif.") end
    inventory.items[item] = owned - quantity
    local listing_id = nk.uuid_v4()
    local listing = {
        id = listing_id, seller_id = context.user_id, item = item,
        quantity = quantity, price = price, created_at = os.time()
    }
    local writes = {
        {
            collection = "player_inventory", key = "items", user_id = context.user_id,
            value = inventory, version = inv_row and inv_row.version or "*",
            permission_read = 1, permission_write = 0
        },
        {
            collection = "player_market_listings", key = listing_id,
            value = listing, version = "*", permission_read = 2, permission_write = 0
        }
    }
    local _, _, err = nk.multi_update({}, writes, {}, {}, true)
    if err then error("Listing gagal disimpan. Coba muat ulang inventori.") end
    return nk.json_encode({ success = true, listing = listing })
end

local function market_browse(context, payload)
    if not context.user_id or context.user_id == "" then error("Authentication required.") end
    local listings = {}
    local cursor = ""
    -- Browse up to 500 public listings in bounded pages.
    for page = 1, 5 do
        local rows, next_cursor, list_err = nk.storage_list("", "player_market_listings", 100, cursor)
        if list_err then error("Pasar tidak dapat dimuat.") end
        for _, row in ipairs(rows) do
            local listing = row.value
            if listing and listing.seller_id and MARKET_ITEMS[listing.item]
                and type(listing.quantity) == "number" and listing.quantity >= 1
                and listing.quantity <= 99 and listing.quantity % 1 == 0
                and type(listing.price) == "number" and listing.price >= 1
                and listing.price <= MARKET_MAX_PRICE then
                listing.version = row.version
                table.insert(listings, listing)
            end
        end
        if not next_cursor or next_cursor == "" then break end
        cursor = next_cursor
    end
    table.sort(listings, function(a, b) return (a.created_at or 0) > (b.created_at or 0) end)
    return nk.json_encode({ listings = listings })
end

local function market_buy(context, payload)
    if not context.user_id or context.user_id == "" then error("Authentication required.") end
    local ok, request = pcall(nk.json_decode, payload or "{}")
    if not ok or type(request) ~= "table" or type(request.listing_id) ~= "string" then
        error("ID listing tidak valid.")
    end
    local rows, read_err = nk.storage_read({
        { collection = "player_market_listings", key = request.listing_id }
    })
    if read_err then error("Listing tidak dapat dibaca.") end
    local row = rows[1]
    if not row then error("Listing sudah tidak tersedia.") end
    local listing = row.value
    if type(listing) ~= "table" or listing.id ~= request.listing_id
        or type(listing.seller_id) ~= "string" or listing.seller_id == ""
        or listing.seller_id == context.user_id
        or type(listing.item) ~= "string" or not MARKET_ITEMS[listing.item]
        or type(listing.quantity) ~= "number" or listing.quantity < 1
        or listing.quantity > 99 or listing.quantity % 1 ~= 0
        or type(listing.price) ~= "number" or listing.price < 1
        or listing.price > MARKET_MAX_PRICE or listing.price % 1 ~= 0 then
        error("Data listing rusak atau tidak valid.")
    end

    local buyer_inventory, buyer_row = market_inventory(context.user_id)
    local seller_inventory, seller_row = market_inventory(listing.seller_id)
    local buyer_amount = tonumber(buyer_inventory.items[listing.item]) or 0
    local seller_amount = tonumber(seller_inventory.items[listing.item]) or 0
    if buyer_amount < 0 or buyer_amount % 1 ~= 0 or buyer_amount + listing.quantity > 999999
        or seller_amount < 0 or seller_amount % 1 ~= 0 then
        error("Data inventori tidak valid; transaksi dibatalkan.")
    end
    buyer_inventory.items[listing.item] = buyer_amount + listing.quantity
    seller_inventory.items[listing.item] = (tonumber(seller_inventory.items[listing.item]) or 0)
    local writes = {
        {
            collection = "player_inventory", key = "items", user_id = context.user_id,
            value = buyer_inventory, version = buyer_row and buyer_row.version or "*",
            permission_read = 1, permission_write = 0
        },
        {
            collection = "player_inventory", key = "items", user_id = listing.seller_id,
            value = seller_inventory, version = seller_row and seller_row.version or "*",
            permission_read = 1, permission_write = 0
        }
    }
    local wallet_updates = {
        { user_id = context.user_id, changeset = { coins = -listing.price }, metadata = { source = "player_market_purchase", listing_id = listing.id } },
        { user_id = listing.seller_id, changeset = { coins = listing.price }, metadata = { source = "player_market_sale", listing_id = listing.id } }
    }
    local _, _, update_err = nk.multi_update({}, writes, {
        { collection = "player_market_listings", key = listing.id, version = row.version }
    }, wallet_updates, true)
    if update_err then error("Transaksi gagal atau saldo tidak cukup. Listing tetap aman; coba muat ulang.") end
    return nk.json_encode({ success = true, item = listing.item, quantity = listing.quantity, price = listing.price })
end

local function market_cancel(context, payload)
    if not context.user_id or context.user_id == "" then error("Authentication required.") end
    local ok, request = pcall(nk.json_decode, payload or "{}")
    if not ok or type(request) ~= "table" or type(request.listing_id) ~= "string" then error("ID listing tidak valid.") end
    local rows, read_err = nk.storage_read({
        { collection = "player_market_listings", key = request.listing_id }
    })
    if read_err then error("Listing tidak dapat dibaca.") end
    local row = rows[1]
    if not row then error("Listing sudah tidak tersedia.") end
    local listing = row.value
    -- Validate the persisted listing before refunding anything. Storage is
    -- server-owned, but stale or malformed records must never mint inventory.
    if type(listing) ~= "table"
        or listing.id ~= request.listing_id
        or type(listing.seller_id) ~= "string"
        or listing.seller_id ~= context.user_id
        or type(listing.item) ~= "string" or not MARKET_ITEMS[listing.item]
        or type(listing.quantity) ~= "number" or listing.quantity % 1 ~= 0
        or listing.quantity < 1 or listing.quantity > 99 then
        error("Data listing tidak valid atau bukan milikmu.")
    end
    local inventory, inv_row = market_inventory(context.user_id)
    local current_amount = tonumber(inventory.items[listing.item]) or 0
    if current_amount < 0 or current_amount % 1 ~= 0 or current_amount + listing.quantity > 999999 then
        error("Jumlah inventori tidak valid; pembatalan ditolak demi keamanan.")
    end
    inventory.items[listing.item] = current_amount + listing.quantity
    local writes = {{
        collection = "player_inventory", key = "items", user_id = context.user_id,
        value = inventory, version = inv_row and inv_row.version or "*",
        permission_read = 1, permission_write = 0
    }}
    local _, _, update_err = nk.multi_update({}, writes, {
        { collection = "player_market_listings", key = listing.id, version = row.version }
    }, {}, true)
    if update_err then error("Pembatalan gagal. Coba muat ulang.") end
    return nk.json_encode({ success = true, message = "Listing dibatalkan; item dikembalikan." })
end

nk.register_rpc(market_inventory_status, "market_inventory_status")
nk.register_rpc(market_list, "market_list")
nk.register_rpc(market_browse, "market_browse")
nk.register_rpc(market_buy, "market_buy")

nk.register_rpc(market_cancel, "market_cancel")

-- Persistent player identity profile.
-- Only the display name is client-editable; progression, currency and inventory
-- remain server-owned and are deliberately excluded from this RPC.
local PROFILE_COLLECTION = "player_profiles"
local PROFILE_KEY = "main"

local function load_player_profile(user_id)
    local rows, read_err = nk.storage_read({
        { collection = PROFILE_COLLECTION, key = PROFILE_KEY, user_id = user_id }
    })
    if read_err then error("Profil pemain tidak dapat dimuat.") end
    local row = rows[1]
    if row then
        return row.value, row
    end
    local profile = {
        display_name = "",
        created_at = os.time(),
        updated_at = os.time()
    }
    local written, write_err = nk.storage_write({
        {
            collection = PROFILE_COLLECTION,
            key = PROFILE_KEY,
            user_id = user_id,
            value = profile,
            version = "*",
            permission_read = 1,
            permission_write = 0
        }
    })
    if write_err then
        -- Another concurrent first login may have created the profile.
        local retry_rows = nk.storage_read({
            { collection = PROFILE_COLLECTION, key = PROFILE_KEY, user_id = user_id }
        })
        if retry_rows and retry_rows[1] then
            return retry_rows[1].value, retry_rows[1]
        end
        error("Profil pemain gagal dibuat.")
    end
    return profile, nil
end

local function player_profile_get(context, payload)
    if not context.user_id or context.user_id == "" then
        error("Authentication required.")
    end
    local profile = load_player_profile(context.user_id)
    return nk.json_encode({
        success = true,
        profile = {
            display_name = profile.display_name or "",
            created_at = profile.created_at,
            updated_at = profile.updated_at
        }
    })
end

local function player_profile_set_name(context, payload)
    if not context.user_id or context.user_id == "" then
        error("Authentication required.")
    end
    local ok, request = pcall(nk.json_decode, payload or "{}")
    if not ok or type(request) ~= "table" or type(request.display_name) ~= "string" then
        error("Nama karakter tidak valid.")
    end
    local display_name = request.display_name:match("^%s*(.-)%s*$")
    if #display_name < 3 or #display_name > 16
        or not display_name:match("^[A-Za-z0-9_]+$") then
        error("Nama harus 3–16 karakter: huruf, angka, atau garis bawah.")
    end

    local profile, row = load_player_profile(context.user_id)
    profile.display_name = display_name
    profile.updated_at = os.time()
    local _, write_err = nk.storage_write({
        {
            collection = PROFILE_COLLECTION,
            key = PROFILE_KEY,
            user_id = context.user_id,
            value = profile,
            version = row and row.version or "*",
            permission_read = 1,
            permission_write = 0
        }
    })
    if write_err then
        error("Profil berubah di perangkat lain. Muat ulang lalu coba lagi.")
    end
    return nk.json_encode({
        success = true,
        profile = {
            display_name = profile.display_name,
            created_at = profile.created_at,
            updated_at = profile.updated_at
        }
    })
end

nk.register_rpc(player_profile_get, "player_profile_get")
nk.register_rpc(player_profile_set_name, "player_profile_set_name")



-- Read-only character progression snapshot. XP and level are written only by
-- successful server-side dungeon reward transactions, never accepted from clients.
local function player_progression_get(context, payload)
    if not context.user_id or context.user_id == "" then
        error("Authentication required.")
    end
    local rows, read_err = nk.storage_read({
        { collection = "player_progression", key = "main", user_id = context.user_id }
    })
    if read_err then error("Progres karakter tidak dapat dimuat.") end
    local row = rows[1]
    local progress = row and row.value or {
        level = 1, xp = 0, total_xp = 0, enemies_defeated = 0
    }
    return nk.json_encode({
        success = true,
        level = math.max(1, math.min(999, math.floor(tonumber(progress.level) or 1))),
        xp = math.max(0, math.floor(tonumber(progress.xp) or 0)),
        total_xp = math.max(0, math.floor(tonumber(progress.total_xp) or 0)),
        enemies_defeated = math.max(0, math.floor(tonumber(progress.enemies_defeated) or 0))
    })
end

nk.register_rpc(player_progression_get, "player_progression_get")

-- Dedicated dungeon instance. Capacity is four players; clients may relay only
-- bounded movement/action messages. Rewards and enemy outcomes remain server-owned
-- and must be implemented here before this mode is considered production-ready.
local DUNGEON_MAX_PLAYERS = 4
local SUMMON_COMBAT = {
    shadow_slime = { damage = 12 },
    shadow_goblin = { damage = 18 },
    shadow_wolf = { damage = 24 }
}
local DUNGEON_ALLOWED_OPCODES = { [10] = true, [11] = true, [12] = true, [13] = true }

local function dungeon_match_init(context, dispatcher, tick, params)
    return {
        presences = {},
        players = {},
        attack_cooldowns = {},
        summons = {},
        enemies = {
            slime_1 = { id = "slime_1", kind = "slime", x = 14, y = 8, hp = 80, max_hp = 80 },
            goblin_1 = { id = "goblin_1", kind = "goblin", x = 17, y = 12, hp = 130, max_hp = 130 },
            wolf_1 = { id = "wolf_1", kind = "wolf", x = 7, y = 16, hp = 110, max_hp = 110 },
            slime_2 = { id = "slime_2", kind = "slime", x = 5, y = 7, hp = 80, max_hp = 80 },
            goblin_2 = { id = "goblin_2", kind = "goblin", x = 19, y = 18, hp = 130, max_hp = 130 }
        },
        tick_rate = 10,
        label = nk.json_encode({ mode = "dungeon", max_players = DUNGEON_MAX_PLAYERS })
    }
end

local function dungeon_match_join_attempt(context, dispatcher, tick, state, presence, metadata)
    local count = 0
    for _ in pairs(state.presences) do count = count + 1 end
    if count >= DUNGEON_MAX_PLAYERS then
        return state, false, "Dungeon sudah penuh (maksimal 4 pemain)."
    end
    return state, true
end

local function dungeon_match_join(context, dispatcher, tick, state, presences)
    for _, presence in ipairs(presences) do
        state.presences[presence.session_id] = presence
        state.players[presence.session_id] = {
            x = 11, y = 11, last_tick = tick,
            username = presence.username or "",
            user_id = presence.user_id or ""
        }
        state.attack_cooldowns[presence.session_id] = { attack = 0, skill = 0 }
        local user_id = presence.user_id or ""
        if user_id ~= "" then
            local rows, read_err = nk.storage_read({
                { collection = "player_shadow_summon", key = "main", user_id = user_id },
                { collection = "player_progression", key = "main", user_id = user_id },
                { collection = "player_skill_tree", key = "necromancer", user_id = user_id }
            })
            if not read_err then
                local saved = rows[1] and rows[1].value or {}
                local progression = rows[2] and rows[2].value or {}
                local skill_data = rows[3] and rows[3].value or {}
                local unlocked = type(skill_data.unlocked) == "table" and skill_data.unlocked or {}
                local active = tostring(saved.active or "")
                local definition = SUMMON_COMBAT[active]
                if definition and unlocked.summon_mastery == true then
                    local level = math.max(1, math.min(999, math.floor(tonumber(progression.level) or 1)))
                    local damage_bonus = 10 + (unlocked.dark_command == true and 15 or 0)
                    state.summons[presence.session_id] = {
                        id = active,
                        user_id = user_id,
                        damage = math.floor((definition.damage + level * 3) * (1 + damage_bonus / 100)),
                        x = state.players[presence.session_id].x,
                        y = state.players[presence.session_id].y,
                        next_attack_tick = tick + 10,
                        next_sync_tick = tick
                    }
                    dispatcher.broadcast_message(21, nk.json_encode({
                        summon_spawn = {
                            user_id = user_id, summon_id = active,
                            x = state.players[presence.session_id].x,
                            y = state.players[presence.session_id].y
                        }
                    }), nil, nil, true)
                end
            end
        end
    end
    dispatcher.broadcast_message(20, nk.json_encode({ enemies = state.enemies }), nil, nil, true)
    return state
end

local function dungeon_match_leave(context, dispatcher, tick, state, presences)
    for _, presence in ipairs(presences) do
        local session_id = presence.session_id
        state.presences[session_id] = nil
        state.players[session_id] = nil
        state.attack_cooldowns[session_id] = nil
        state.summons[session_id] = nil
    end
    return state
end

local function dungeon_match_loop(context, dispatcher, tick, state, messages)
    local now = os.time()
    local respawned = false
    for _, enemy in pairs(state.enemies) do
        if enemy.hp <= 0 and enemy.dead_at and now >= enemy.dead_at + 10 then
            enemy.hp = enemy.max_hp
            enemy.dead_at = nil
            enemy.rewarded = false
            respawned = true
        end
    end
    if respawned then
        dispatcher.broadcast_message(20, nk.json_encode({ enemies = state.enemies }), nil, nil, true)
    end
    -- Server-owned summon AI: attack the nearest living enemy close to its owner.
    -- Summons cannot deliver the final blow; player combat remains responsible for rewards.
    for session_id, summon in pairs(state.summons) do
        local owner = state.players[session_id]
        if owner then
            -- Keep the summon near its owner using server-owned movement.
            local owner_distance = math.sqrt((owner.x - summon.x)^2 + (owner.y - summon.y)^2)
            if owner_distance > 1.5 then
                local step = math.min(0.25, owner_distance - 1.5)
                summon.x = summon.x + (owner.x - summon.x) / owner_distance * step
                summon.y = summon.y + (owner.y - summon.y) / owner_distance * step
            end
            if tick >= (summon.next_sync_tick or 0) then
                summon.next_sync_tick = tick + 3
                dispatcher.broadcast_message(21, nk.json_encode({
                    summon_state = {
                        user_id = summon.user_id, summon_id = summon.id,
                        x = summon.x, y = summon.y
                    }
                }), nil, nil, true)
            end
        end
        if owner and tick >= (summon.next_attack_tick or 0) then
            local target, target_distance
            for _, candidate in pairs(state.enemies) do
                if candidate.hp > 1 then
                    local distance = math.sqrt((summon.x - candidate.x)^2 + (summon.y - candidate.y)^2)
                    if distance <= 4.5 and (not target_distance or distance < target_distance) then
                        target, target_distance = candidate, distance
                    end
                end
            end
            summon.next_attack_tick = tick + 15
            if target then
                local dealt = math.min(summon.damage, math.max(0, target.hp - 1))
                target.hp = target.hp - dealt
                dispatcher.broadcast_message(20, nk.json_encode({
                    enemies = state.enemies,
                    summon_hit = { user_id = summon.user_id, summon_id = summon.id,
                        enemy_id = target.id, damage = dealt }
                }), nil, nil, true)
            end
        end
    end
    for _, message in ipairs(messages) do
        local sender = message.sender
        local session_id = sender and sender.session_id
        if session_id and state.presences[session_id]
            and DUNGEON_ALLOWED_OPCODES[message.op_code] == true
            and type(message.data) == "string" and #message.data <= 1024 then
            if message.op_code == 10 then
                local ok, payload = pcall(nk.json_decode, message.data)
                if ok and type(payload) == "table" then
                    local x = tonumber(payload.x)
                    local y = tonumber(payload.y)
                    local previous = state.players[session_id]
                    if x and y and x >= 1 and x <= 22 and y >= 1 and y <= 22 and previous then
                        -- Enforce plausible movement server-side (4.8 map units/sec).
                        -- A small tolerance absorbs mobile frame and network jitter.
                        local elapsed_ticks = math.max(0, tick - (previous.last_tick or tick))
                        -- One accepted movement update per server tick prevents packet spam
                        -- from multiplying the movement allowance.
                        local allowed_distance = elapsed_ticks > 0 and (5.0 * elapsed_ticks / 10 + 0.12) or 0.0
                        local distance = math.sqrt((x - previous.x)^2 + (y - previous.y)^2)
                        if elapsed_ticks > 0 and distance <= allowed_distance then
                            state.players[session_id] = {
                                x = x, y = y, last_tick = tick,
                                username = previous.username or "",
                                user_id = previous.user_id or ""
                            }
                            dispatcher.broadcast_message(10, nk.json_encode({
                                x = x, y = y,
                                level = math.max(1, math.min(999, math.floor(tonumber(payload.level) or 1)))
                            }), nil, sender, true)
                        else
                            -- Correct a rejected client position instead of leaving it desynchronized.
                            dispatcher.broadcast_message(20, nk.json_encode({
                                player_correction = {
                                    username = previous.username or "",
                                    user_id = previous.user_id or "",
                                    x = previous.x, y = previous.y
                                }
                            }), { sender }, nil, true)
                        end
                    end
                end
            elseif message.op_code == 13 then
                local ok, payload = pcall(nk.json_decode, message.data)
                if ok and type(payload) == "table" then
                    local action = payload.action
                    local cooldowns = state.attack_cooldowns[session_id] or { attack = 0, skill = 0 }
                    local now = os.time()
                    local cooldown_key = action == "skill" and "skill" or "attack"
                    local cooldown_seconds = action == "skill" and 5 or 1
                    local player = state.players[session_id]
                    local enemy_id = tostring(payload.enemy_id or "")
                    local enemy = state.enemies[enemy_id]
                    if player and enemy and enemy.hp > 0
                        and (action == "attack" or action == "skill")
                        and now >= (cooldowns[cooldown_key] or 0)
                        and math.sqrt((player.x - enemy.x)^2 + (player.y - enemy.y)^2) <= (action == "skill" and 4.0 or 2.6) then
                        local combat_rows, combat_err = nk.storage_read({
                            { collection = "player_equipment", key = "main", user_id = sender.user_id },
                            { collection = "player_skill_tree", key = "necromancer", user_id = sender.user_id }
                        })
                        if combat_err then
                            -- Do not process combat if server-owned equipment or skills cannot be verified.
                        else
                            local equipment = combat_rows[1] and combat_rows[1].value or {}
                            local skill_state = combat_rows[2] and combat_rows[2].value or {}
                            local unlocked = type(skill_state.unlocked) == "table" and skill_state.unlocked or {}
                            local weapon_level = math.max(0, math.min(10, math.floor(tonumber(equipment.weapon_level) or 0)))
                            local base_damage = (action == "skill" and 65 or 42) + weapon_level * 5
                            local skill_bonus = 0
                            if action == "skill" and unlocked.shadow_bolt == true then
                                skill_bonus = skill_bonus + 8
                            end
                            local damage = math.floor(base_damage * (1 + skill_bonus / 100))
                            enemy.hp = math.max(0, enemy.hp - damage)
                        local reward = nil
                        if enemy.hp <= 0 then
                            enemy.dead_at = now
                            if not enemy.rewarded and sender.user_id and sender.user_id ~= "" then
                                local reward_items = {
                                    slime = { item = "slime_gel", quantity = 2, coins = 12 },
                                    goblin = { item = "iron_ore", quantity = 2, coins = 20 },
                                    wolf = { item = "wolf_fang", quantity = 1, coins = 18 }
                                }
                                local drop = reward_items[enemy.kind] or { item = "healing_herb", quantity = 1, coins = 10 }
                                local inventory_rows, inventory_err = nk.storage_read({
                                    { collection = "player_inventory", key = "items", user_id = sender.user_id },
                                    { collection = "player_progression", key = "main", user_id = sender.user_id }
                                })
                                if not inventory_err then
                                    local inventory_record = inventory_rows[1]
                                    local inventory = inventory_record and inventory_record.value or { items = {} }
                                    if type(inventory) == "table" and type(inventory.items) == "table" then
                                        local current = tonumber(inventory.items[drop.item]) or 0
                                        if current >= 0 and current + drop.quantity <= 999999 then
                                            inventory.items[drop.item] = current + drop.quantity
                                            local progression_record = inventory_rows[2]
                                            local progression = progression_record and progression_record.value or {
                                                level = 1, xp = 0, total_xp = 0, enemies_defeated = 0
                                            }
                                            progression.level = math.max(1, math.min(999, math.floor(tonumber(progression.level) or 1)))
                                            progression.xp = math.max(0, math.floor(tonumber(progression.xp) or 0))
                                            progression.total_xp = math.max(0, math.floor(tonumber(progression.total_xp) or 0))
                                            progression.enemies_defeated = math.max(0, math.floor(tonumber(progression.enemies_defeated) or 0))
                                            local xp_reward = enemy.kind == "goblin" and 35 or (enemy.kind == "wolf" and 30 or 20)
                                            progression.xp = progression.xp + xp_reward
                                            progression.total_xp = progression.total_xp + xp_reward
                                            progression.enemies_defeated = progression.enemies_defeated + 1
                                            local levels_gained = 0
                                            while progression.level < 999 do
                                                local required_xp = progression.level * 100
                                                if progression.xp < required_xp then break end
                                                progression.xp = progression.xp - required_xp
                                                progression.level = progression.level + 1
                                                levels_gained = levels_gained + 1
                                            end
                                            progression.updated_at = now
                                            local writes = {
                                                {
                                                    collection = "player_inventory", key = "items",
                                                    user_id = sender.user_id, value = inventory,
                                                    version = inventory_record and inventory_record.version or "*",
                                                    permission_read = 1, permission_write = 0
                                                },
                                                {
                                                    collection = "player_progression", key = "main",
                                                    user_id = sender.user_id, value = progression,
                                                    version = progression_record and progression_record.version or "*",
                                                    permission_read = 1, permission_write = 0
                                                }
                                            }
                                            local wallet_updates = {{
                                                user_id = sender.user_id,
                                                changeset = { coins = drop.coins },
                                                metadata = { source = "dungeon_enemy_reward", enemy_id = enemy_id },
                                                update_ledger = true
                                            }}
                                            local _, _, reward_err = nk.multi_update({}, writes, {}, wallet_updates, true)
                                            if not reward_err then
                                                enemy.rewarded = true
                                                reward = {
                                                    item = drop.item, quantity = drop.quantity, coins = drop.coins,
                                                    xp = xp_reward, level = progression.level,
                                                    current_xp = progression.xp, levels_gained = levels_gained,
                                                    enemies_defeated = progression.enemies_defeated
                                                }
                                            end
                                        end
                                    end
                                end
                            end
                        end
                        cooldowns[cooldown_key] = now + cooldown_seconds
                        state.attack_cooldowns[session_id] = cooldowns
                        dispatcher.broadcast_message(20, nk.json_encode({
                            enemies = state.enemies,
                            hit = {
                                enemy_id = enemy_id,
                                damage = damage,
                                defeated = enemy.hp <= 0,
                                user_id = sender.user_id or "",
                                username = sender.username or "",
                                reward = reward
                            }
                        }), nil, nil, true)
                        end
                    end
                end
            elseif message.op_code == 11 or message.op_code == 12 then
                -- Visual-only legacy cues; authoritative combat uses opcode 13.
                dispatcher.broadcast_message(message.op_code, message.data, nil, sender, true)
            end
        end
    end
    return state
end

local function dungeon_match_terminate(context, dispatcher, tick, state, grace_seconds)
    return state
end

local function dungeon_match_signal(context, dispatcher, tick, state, data)
    return state, data
end

nk.register_match("eternal_kingdom_dungeon", {
    match_init = dungeon_match_init,
    match_join_attempt = dungeon_match_join_attempt,
    match_join = dungeon_match_join,
    match_leave = dungeon_match_leave,
    match_loop = dungeon_match_loop,
    match_terminate = dungeon_match_terminate,
    match_signal = dungeon_match_signal
})



-- Server-authoritative, permanent Necromancer specialization.
local function player_specialization_choose(context, payload)
    if not context.user_id or context.user_id == "" then error("Authentication required.") end
    local choice = type(payload) == "table" and tostring(payload.choice or "") or ""
    if choice ~= "shadow_monarch" and choice ~= "plague_necromancer" then error("Specialization tidak valid.") end
    local rows, read_err = nk.storage_read({
        { collection = "player_progression", key = "main", user_id = context.user_id },
        { collection = "player_class", key = "main", user_id = context.user_id }
    })
    if read_err then error("Progres kelas tidak dapat dimuat.") end
    local progress_row, class_row = rows[1], rows[2]
    local progress = progress_row and progress_row.value or { level = 1 }
    local class_data = class_row and class_row.value or { path = "necromancer" }
    local level = math.max(1, math.min(999, math.floor(tonumber(progress.level) or 1)))
    if level < 20 then error("Specialization terbuka pada level 20.") end
    if class_data.path ~= "necromancer" then error("Specialization sudah dipilih dan permanen.") end
    local updated = { path = choice, chosen_at = os.time() }
    local _, write_err = nk.storage_write({{
        collection = "player_class", key = "main", user_id = context.user_id,
        value = updated, version = class_row and class_row.version or "*",
        permission_read = 1, permission_write = 0
    }})
    if write_err then error("Specialization gagal disimpan.") end
    return nk.json_encode({ success = true, path = choice, permanent = true })
end
nk.register_rpc(player_specialization_choose, "player_specialization_choose")

-- Server-owned equipment upgrades. Clients may request an upgrade, never set stats.
local EQUIPMENT_KEY = "main"
local EQUIPMENT_COST_BASE = 100
local EQUIPMENT_MAX_LEVEL = 10
local EQUIPMENT_RECIPES = {
    weapon = { material = "iron_ore", damage_per_level = 5 },
    armor = { material = "wolf_fang", defense_per_level = 3 }
}

local function equipment_read(user_id)
    local rows, err = nk.storage_read({
        { collection = "player_equipment", key = EQUIPMENT_KEY, user_id = user_id }
    })
    if err then error("Equipment tidak dapat dimuat.") end
    local row = rows[1]
    local value = row and row.value or { weapon_level = 0, armor_level = 0 }
    value.weapon_level = math.max(0, math.min(EQUIPMENT_MAX_LEVEL, math.floor(tonumber(value.weapon_level) or 0)))
    value.armor_level = math.max(0, math.min(EQUIPMENT_MAX_LEVEL, math.floor(tonumber(value.armor_level) or 0)))
    return value, row
end

local function player_equipment_get(context, payload)
    if not context.user_id or context.user_id == "" then error("Authentication required.") end
    local equipment = equipment_read(context.user_id)
    return nk.json_encode({
        success = true,
        weapon_level = equipment.weapon_level,
        armor_level = equipment.armor_level,
        damage_bonus = equipment.weapon_level * EQUIPMENT_RECIPES.weapon.damage_per_level,
        defense_bonus = equipment.armor_level * EQUIPMENT_RECIPES.armor.defense_per_level
    })
end

local function player_equipment_upgrade(context, payload)
    if not context.user_id or context.user_id == "" then error("Authentication required.") end
    local ok, request = pcall(nk.json_decode, payload or "{}")
    if not ok or type(request) ~= "table" then error("Permintaan upgrade tidak valid.") end
    local slot = request.slot
    local recipe = EQUIPMENT_RECIPES[slot]
    if not recipe then error("Slot equipment tidak dikenal.") end
    local equipment, equipment_row = equipment_read(context.user_id)
    local level_key = slot .. "_level"
    local current_level = equipment[level_key]
    if current_level >= EQUIPMENT_MAX_LEVEL then error("Equipment sudah mencapai level maksimal.") end

    local inventory_rows, inventory_err = nk.storage_read({
        { collection = "player_inventory", key = "items", user_id = context.user_id }
    })
    if inventory_err then error("Inventori tidak dapat dibaca.") end
    local inventory_row = inventory_rows[1]
    local inventory = inventory_row and inventory_row.value or { items = {} }
    if type(inventory) ~= "table" then inventory = { items = {} } end
    if type(inventory.items) ~= "table" then inventory.items = {} end
    local material_count = tonumber(inventory.items[recipe.material]) or 0
    if material_count < 1 then error("Material upgrade tidak mencukupi: " .. recipe.material) end

    local cost = EQUIPMENT_COST_BASE * (current_level + 1)
    inventory.items[recipe.material] = material_count - 1
    equipment[level_key] = current_level + 1
    local writes = {
        {
            collection = "player_equipment", key = EQUIPMENT_KEY, user_id = context.user_id,
            value = equipment, version = equipment_row and equipment_row.version or "*",
            permission_read = 1, permission_write = 0
        },
        {
            collection = "player_inventory", key = "items", user_id = context.user_id,
            value = inventory, version = inventory_row and inventory_row.version or "*",
            permission_read = 1, permission_write = 0
        }
    }
    local wallet_updates = {{
        user_id = context.user_id,
        changeset = { coins = -cost },
        metadata = { source = "equipment_upgrade", slot = slot, level = current_level + 1 },
        update_ledger = true
    }}
    local _, _, update_err = nk.multi_update({}, writes, {}, wallet_updates, true)
    if update_err then error("Upgrade gagal: gold kurang atau data berubah. Muat ulang lalu coba lagi.") end
    return nk.json_encode({
        success = true, slot = slot, level = current_level + 1, gold_spent = cost,
        material = recipe.material, damage_bonus = equipment.weapon_level * EQUIPMENT_RECIPES.weapon.damage_per_level,
        defense_bonus = equipment.armor_level * EQUIPMENT_RECIPES.armor.defense_per_level
    })
end

nk.register_rpc(player_equipment_get, "player_equipment_get")
nk.register_rpc(player_equipment_upgrade, "player_equipment_upgrade")


-- Server-authoritative milestone quests; progress comes from dungeon rewards.
local QUESTS = {
    { id = "first_hunt", kills = 10, coins = 100, item = "healing_herb", quantity = 3 },
    { id = "monster_slayer", kills = 50, coins = 500, item = "iron_ore", quantity = 5 },
    { id = "shadow_hunter", kills = 100, coins = 1500, item = "wolf_fang", quantity = 10 }
}
local function player_quests_status(context, payload)
    if not context.user_id or context.user_id == "" then error("Authentication required.") end
    local rows, err = nk.storage_read({
        { collection = "player_progression", key = "main", user_id = context.user_id },
        { collection = "player_quest_claims", key = "milestones", user_id = context.user_id }
    })
    if err then error("Quest status unavailable.") end
    local progression = rows[1] and rows[1].value or {}
    local claims = rows[2] and rows[2].value or { claimed = {} }
    if type(claims) ~= "table" or type(claims.claimed) ~= "table" then claims = { claimed = {} } end
    local kills = math.max(0, math.floor(tonumber(progression.enemies_defeated) or 0))
    local result = {}
    for _, quest in ipairs(QUESTS) do
        result[#result + 1] = { id = quest.id, required_kills = quest.kills, current_kills = kills,
            completed = kills >= quest.kills, claimed = claims.claimed[quest.id] == true,
            coins = quest.coins, item = quest.item, quantity = quest.quantity }
    end
    return nk.json_encode({ success = true, quests = result })
end
local function player_quest_claim(context, payload)
    if not context.user_id or context.user_id == "" then error("Authentication required.") end
    local ok, request = pcall(nk.json_decode, payload or "{}")
    if not ok or type(request) ~= "table" or type(request.quest_id) ~= "string" then error("Invalid quest request.") end
    local quest
    for _, candidate in ipairs(QUESTS) do
        if candidate.id == request.quest_id then quest = candidate break end
    end
    if not quest then error("Quest not found.") end
    local rows, read_err = nk.storage_read({
        { collection = "player_progression", key = "main", user_id = context.user_id },
        { collection = "player_quest_claims", key = "milestones", user_id = context.user_id },
        { collection = "player_inventory", key = "items", user_id = context.user_id }
    })
    if read_err then error("Quest data unavailable.") end
    local progression_record, claims_record, inventory_record = rows[1], rows[2], rows[3]
    local progression = progression_record and progression_record.value or {}
    local kills = math.max(0, math.floor(tonumber(progression.enemies_defeated) or 0))
    if kills < quest.kills then error("Quest belum selesai.") end
    local claims = claims_record and claims_record.value or { claimed = {} }
    if type(claims) ~= "table" or type(claims.claimed) ~= "table" then claims = { claimed = {} } end
    if claims.claimed[quest.id] == true then error("Hadiah quest sudah pernah diklaim.") end
    local inventory = inventory_record and inventory_record.value or { items = {} }
    if type(inventory) ~= "table" or type(inventory.items) ~= "table" then error("Data inventori tidak valid; hadiah dibatalkan.") end
    local amount = tonumber(inventory.items[quest.item]) or 0
    if amount < 0 or amount + quest.quantity > 999999 then error("Kapasitas item tidak mencukupi.") end
    inventory.items[quest.item] = amount + quest.quantity
    claims.claimed[quest.id] = true
    local writes = {
        { collection = "player_quest_claims", key = "milestones", user_id = context.user_id,
            value = claims, version = claims_record and claims_record.version or "*", permission_read = 1, permission_write = 0 },
        { collection = "player_inventory", key = "items", user_id = context.user_id,
            value = inventory, version = inventory_record and inventory_record.version or "*", permission_read = 1, permission_write = 0 }
    }
    local wallet_updates = {{
        user_id = context.user_id, changeset = { coins = quest.coins },
        metadata = { source = "quest_milestone", quest_id = quest.id }, update_ledger = true
    }}
    local _, _, update_err = nk.multi_update({}, writes, {}, wallet_updates, true)
    if update_err then error("Quest reward transaction failed; refresh and retry.") end
    return nk.json_encode({ success = true, quest_id = quest.id, coins = quest.coins,
        item = quest.item, quantity = quest.quantity, kills = kills })
end
nk.register_rpc(player_quests_status, "player_quests_status")
nk.register_rpc(player_quest_claim, "player_quest_claim")

return M
