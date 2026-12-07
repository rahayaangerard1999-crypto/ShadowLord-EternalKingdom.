extends Node
## Offline guild progression for the Godot prototype.
## No quest chains: guild XP comes from donations and future hunting integration.

signal guild_changed

const SAVE_PATH := "user://shadow_lord_guild.json"
const RECRUIT_NAMES := ["Alden", "Mira", "Thorne", "Selene", "Darius"]
const RECRUIT_ROLES := ["Knight", "Ranger", "Mage", "Cleric", "Berserker"]

var data: Dictionary = {
	"guild_name": "",
	"guild_level": 1,
	"guild_xp": 0,
	"contribution": 0,
	"boss_wins": 0,
	"members": [],
	"territory_name": "",
	"wars_won": 0,
	"wars_lost": 0,
	"war_medals": 0,
	"last_war_result": "No war fought"
}

func _ready() -> void:
	load_data()

func has_guild() -> bool:
	return not str(data.get("guild_name", "")).is_empty()

func xp_to_next() -> int:
	return int(data.get("guild_level", 1)) * 500

func member_limit() -> int:
	return mini(10, 3 + int(data.get("guild_level", 1)))

func create_guild(guild_name: String) -> bool:
	var clean_name := guild_name.strip_edges()
	if has_guild() or clean_name.length() < 3 or clean_name.length() > 20:
		return false
	data.guild_name = clean_name
	save_data()
	guild_changed.emit()
	return true

func add_guild_xp(amount: int) -> void:
	if not has_guild() or amount <= 0:
		return
	data.guild_xp = int(data.guild_xp) + amount
	while int(data.guild_xp) >= xp_to_next():
		data.guild_xp = int(data.guild_xp) - xp_to_next()
		data.guild_level = int(data.guild_level) + 1
	save_data()
	guild_changed.emit()

func donate(coins: int, player_wallet: Node) -> bool:
	if not has_guild() or coins < 50 or coins % 50 != 0:
		return false
	if player_wallet == null or not player_wallet.has_method("spend_coins"):
		return false
	if not player_wallet.spend_coins(coins):
		return false
	data.contribution = int(data.contribution) + coins
	add_guild_xp(coins / 2)
	save_data()
	guild_changed.emit()
	return true

func recruit_member(player_wallet: Node) -> bool:
	var members: Array = data.get("members", [])
	if not has_guild() or members.size() >= member_limit():
		return false
	if player_wallet == null or not player_wallet.has_method("spend_coins"):
		return false
	if not player_wallet.spend_coins(100):
		return false
	var index := members.size()
	members.append({
		"member_name": RECRUIT_NAMES[index % RECRUIT_NAMES.size()],
		"role": RECRUIT_ROLES[index % RECRUIT_ROLES.size()],
		"rank": "Member",
		"level": maxi(1, int(data.guild_level)),
		"contribution": 0
	})
	data.members = members
	save_data()
	guild_changed.emit()
	return true

func record_boss_win() -> void:
	if not has_guild():
		return
	data.boss_wins = int(data.boss_wins) + 1
	add_guild_xp(500)
	save_data()
	guild_changed.emit()

func start_guild_war() -> bool:
	var members: Array = data.get("members", [])
	if not has_guild() or int(data.guild_level) < 2 or members.size() < 2:
		return false
	var own_power := int(data.guild_level) * 100
	for member in members:
		own_power += int(member.get("level", 1)) * 35
		if member.get("rank", "Member") == "Veteran":
			own_power += 25
		elif member.get("rank", "Member") == "Officer":
			own_power += 50
	var enemy_power := randi_range(maxi(1, own_power - 100), own_power + 150)
	var won := own_power >= enemy_power
	if won:
		data.wars_won = int(data.wars_won) + 1
		data.war_medals = int(data.war_medals) + 1
		data.territory_name = "Ashen Frontier"
		data.last_war_result = "VICTORY - %d enemy power defeated" % enemy_power
		add_guild_xp(750)
	else:
		data.wars_lost = int(data.wars_lost) + 1
		data.last_war_result = "DEFEAT - rival power %d" % enemy_power
	save_data()
	guild_changed.emit()
	return won

func save_data() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Unable to save guild data: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(data))
	file.close()

func load_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		for key in data:
			if parsed.has(key):
				data[key] = parsed[key]
	if not data.get("members", []) is Array:
		data.members = []
