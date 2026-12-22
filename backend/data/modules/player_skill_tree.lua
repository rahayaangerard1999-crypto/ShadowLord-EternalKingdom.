-- Shadow Lord: Eternal Kingdom
-- Server-authoritative Necromancer skill tree.
-- Skill points are derived from character level; clients never submit balances or effects.

local SKILLS = {
    shadow_bolt = {
        level = 5, cost = 1, requires = nil,
        effect = { skill_damage_percent = 8 }
    },
    summon_mastery = {
        level = 10, cost = 1, requires = "shadow_bolt",
        effect = { summon_damage_percent = 10 }
    },
    soul_drain = {
        level = 20, cost = 1, requires = "summon_mastery",
        effect = { life_steal_percent = 3 }
    },
    dark_command = {
        level = 30, cost = 1, requires = "soul_drain",
        effect = { summon_damage_percent = 15, summon_health_percent = 15 }
    }
}

local function read_skill_state(user_id)
    local rows, err = nk.storage_read({
        { collection = "player_progression", key = "main", user_id = user_id },
        { collection = "player_class", key = "main", user_id = user_id },
        { collection = "player_skill_tree", key = "necromancer", user_id = user_id }
    })
    if err then error("Skill data tidak dapat dimuat.") end
    local progression = rows[1] and rows[1].value or { level = 1 }
    local class_data = rows[2] and rows[2].value or { path = "necromancer" }
    local skill_data = rows[3] and rows[3].value or { unlocked = {} }
    if type(skill_data) ~= "table" or type(skill_data.unlocked) ~= "table" then
        skill_data = { unlocked = {} }
    end
    local level = math.max(1, math.min(999, math.floor(tonumber(progression.level) or 1)))
    local spent = 0
    for id, unlocked in pairs(skill_data.unlocked) do
        if unlocked == true and SKILLS[id] then
            spent = spent + SKILLS[id].cost
        end
    end
    return level, class_data, skill_data, rows[3], math.max(0, level - 1), spent
end

local function player_skill_tree_get(context, payload)
    if not context.user_id or context.user_id == "" then error("Authentication required.") end
    local level, class_data, skill_data, _, earned, spent = read_skill_state(context.user_id)
    local skills = {}
    for id, definition in pairs(SKILLS) do
        skills[id] = {
            required_level = definition.level,
            cost = definition.cost,
            requires = definition.requires,
            unlocked = skill_data.unlocked[id] == true
        }
    end
    return nk.json_encode({
        success = true,
        class_path = class_data.path or "necromancer",
        level = level,
        skill_points_earned = earned,
        skill_points_spent = spent,
        skill_points_available = math.max(0, earned - spent),
        skills = skills
    })
end

local function player_skill_tree_unlock(context, payload)
    if not context.user_id or context.user_id == "" then error("Authentication required.") end
    local ok, request = pcall(nk.json_decode, payload or "{}")
    if not ok or type(request) ~= "table" or type(request.skill_id) ~= "string" then
        error("Permintaan skill tidak valid.")
    end
    local definition = SKILLS[request.skill_id]
    if not definition then error("Skill tidak dikenal.") end

    local level, class_data, skill_data, skill_row, earned, spent = read_skill_state(context.user_id)
    local path = class_data.path or "necromancer"
    if path ~= "necromancer" and path ~= "shadow_monarch" and path ~= "plague_necromancer" then
        error("Class tidak dapat menggunakan skill ini.")
    end
    if level < definition.level then error("Level karakter belum mencukupi.") end
    if skill_data.unlocked[request.skill_id] == true then error("Skill sudah dibuka.") end
    if definition.requires and skill_data.unlocked[definition.requires] ~= true then
        error("Prasyarat skill belum dibuka.")
    end
    if earned - spent < definition.cost then error("Skill point tidak mencukupi.") end

    skill_data.unlocked[request.skill_id] = true
    skill_data.updated_at = os.time()
    local writes = {{
        collection = "player_skill_tree",
        key = "necromancer",
        user_id = context.user_id,
        value = skill_data,
        version = skill_row and skill_row.version or "*",
        permission_read = 1,
        permission_write = 0
    }}
    local _, update_err = nk.storage_write(writes)
    if update_err then error("Skill gagal disimpan. Muat ulang lalu coba lagi.") end
    return nk.json_encode({
        success = true,
        skill_id = request.skill_id,
        unlocked = true,
        skill_points_available = earned - spent - definition.cost,
        effect = definition.effect
    })
end

nk.register_rpc(player_skill_tree_get, "player_skill_tree_get")
nk.register_rpc(player_skill_tree_unlock, "player_skill_tree_unlock")
