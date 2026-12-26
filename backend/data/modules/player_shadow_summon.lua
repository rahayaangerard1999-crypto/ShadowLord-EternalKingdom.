-- Shadow Lord: Eternal Kingdom
-- Server-authoritative first Shadow Summon roster.
-- Unlock requirements, active summon, and combat stats are derived on the server.

local SUMMONS = {
    shadow_slime = { required_kills = 0, base_health = 90, base_damage = 12 },
    shadow_goblin = { required_kills = 25, base_health = 130, base_damage = 18 },
    shadow_wolf = { required_kills = 50, base_health = 110, base_damage = 24 }
}

local function read_summon_state(user_id)
    local rows, err = nk.storage_read({
        { collection = "player_progression", key = "main", user_id = user_id },
        { collection = "player_skill_tree", key = "necromancer", user_id = user_id },
        { collection = "player_shadow_summon", key = "main", user_id = user_id }
    })
    if err then error("Data summon tidak dapat dimuat.") end
    local progression = rows[1] and rows[1].value or {}
    local skills = rows[2] and rows[2].value or { unlocked = {} }
    local saved = rows[3] and rows[3].value or { active = "" }
    if type(skills) ~= "table" or type(skills.unlocked) ~= "table" then
        skills = { unlocked = {} }
    end
    if type(saved) ~= "table" then saved = { active = "" } end
    local level = math.max(1, math.min(999, math.floor(tonumber(progression.level) or 1)))
    local kills = math.max(0, math.floor(tonumber(progression.enemies_defeated) or 0))
    return level, kills, skills.unlocked, saved, rows[3]
end

local function build_roster(level, kills, unlocked, saved)
    local mastery = unlocked.summon_mastery == true
    local command = unlocked.dark_command == true
    local roster = {}
    for id, definition in pairs(SUMMONS) do
        local available = mastery and kills >= definition.required_kills
        local damage_bonus = (mastery and 10 or 0) + (command and 15 or 0)
        local health_bonus = command and 15 or 0
        roster[id] = {
            available = available,
            required_kills = definition.required_kills,
            health = math.floor((definition.base_health + level * 12) * (1 + health_bonus / 100)),
            damage = math.floor((definition.base_damage + level * 3) * (1 + damage_bonus / 100)),
            active = saved.active == id
        }
    end
    return roster
end

local function player_shadow_summon_get(context, payload)
    if not context.user_id or context.user_id == "" then error("Authentication required.") end
    local level, kills, unlocked, saved = read_summon_state(context.user_id)
    return nk.json_encode({
        success = true,
        unlocked = unlocked.summon_mastery == true,
        level = level,
        enemies_defeated = kills,
        active_summon = saved.active or "",
        roster = build_roster(level, kills, unlocked, saved)
    })
end

local function player_shadow_summon_activate(context, payload)
    if not context.user_id or context.user_id == "" then error("Authentication required.") end
    local ok, request = pcall(nk.json_decode, payload or "{}")
    if not ok or type(request) ~= "table" or type(request.summon_id) ~= "string" then
        error("Permintaan summon tidak valid.")
    end
    local definition = SUMMONS[request.summon_id]
    if not definition then error("Jenis shadow summon tidak dikenal.") end

    local level, kills, unlocked, saved, row = read_summon_state(context.user_id)
    if unlocked.summon_mastery ~= true then error("Summon Mastery harus dibuka terlebih dahulu.") end
    if kills < definition.required_kills then error("Jumlah monster yang dikalahkan belum mencukupi.") end
    if saved.active == request.summon_id then error("Summon tersebut sudah aktif.") end

    local value = { active = request.summon_id, updated_at = os.time() }
    local _, write_err = nk.storage_write({{
        collection = "player_shadow_summon",
        key = "main",
        user_id = context.user_id,
        value = value,
        version = row and row.version or "*",
        permission_read = 1,
        permission_write = 0
    }})
    if write_err then error("Shadow summon gagal disimpan.") end
    local roster = build_roster(level, kills, unlocked, value)
    return nk.json_encode({
        success = true,
        active_summon = request.summon_id,
        stats = roster[request.summon_id]
    })
end

local function player_shadow_summon_recall(context, payload)
    if not context.user_id or context.user_id == "" then error("Authentication required.") end
    local _, _, _, saved, row = read_summon_state(context.user_id)
    if not saved.active or saved.active == "" then error("Tidak ada summon yang sedang aktif.") end
    local _, write_err = nk.storage_write({{
        collection = "player_shadow_summon",
        key = "main",
        user_id = context.user_id,
        value = { active = "", updated_at = os.time() },
        version = row and row.version or "*",
        permission_read = 1,
        permission_write = 0
    }})
    if write_err then error("Shadow summon gagal dipanggil kembali.") end
    return nk.json_encode({ success = true, active_summon = "" })
end

nk.register_rpc(player_shadow_summon_get, "player_shadow_summon_get")
nk.register_rpc(player_shadow_summon_activate, "player_shadow_summon_activate")
nk.register_rpc(player_shadow_summon_recall, "player_shadow_summon_recall")
