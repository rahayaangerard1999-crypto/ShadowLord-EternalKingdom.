extends Node
## Persistent player progression ported from ShadowLordGameManager.
signal stats_changed
const SAVE_PATH := "user://shadowlord_save.cfg"
const MAX_LEVEL := 100
var level := 1
var xp := 0
var xp_to_next := 100
var hp := 120
var max_hp := 120
var mana := 100
var max_mana := 100
var gold := 0
var awakened := false
var specialization := ""
var inventory: Dictionary = {}
var weapon_damage_bonus := 0
var crafted_shadow_fang := false
var shadow_attack_bonus := 0
var shadow_armor_bonus := 0
var crafted_shadow_armor := false

func _ready() -> void:
	load_data()

func add_xp(amount: int) -> void:
	if amount <= 0:
		return
	xp += amount
	while level < MAX_LEVEL and xp >= xp_to_next:
		xp -= xp_to_next
		level += 1
		xp_to_next = int(100.0 * pow(float(level), 1.35))
		max_hp += 8
		max_mana += 5
		hp = max_hp
		mana = max_mana
	save_data()
	stats_changed.emit()

func awaken_necromancer() -> bool:
	if awakened or level < 10:
		return false
	awakened = true
	save_data()
	stats_changed.emit()
	return true

func choose_specialization(value: String) -> bool:
	var valid := ["Shadow Monarch", "Plague Necromancer"]
	if not awakened or level < 20 or not valid.has(value):
		return false
	specialization = value
	save_data()
	stats_changed.emit()
	return true

func add_item(item_id: String, amount: int = 1) -> void:
	if amount <= 0:
		return
	inventory[item_id] = int(inventory.get(item_id, 0)) + amount
	save_data()
	stats_changed.emit()

func add_gold(amount: int) -> void:
	gold = maxi(0, gold + amount)
	save_data()
	stats_changed.emit()

func spend_mana(amount: int) -> bool:
	if amount < 0 or mana < amount:
		return false
	mana -= amount
	save_data()
	stats_changed.emit()
	return true

func take_damage(amount: int) -> void:
	hp = maxi(0, hp - maxi(0, amount))
	if hp == 0:
		hp = max_hp
		save_data()
	stats_changed.emit()

func save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("player", "level", level)
	cfg.set_value("player", "xp", xp)
	cfg.set_value("player", "xp_to_next", xp_to_next)
	cfg.set_value("player", "hp", hp)
	cfg.set_value("player", "max_hp", max_hp)
	cfg.set_value("player", "mana", mana)
	cfg.set_value("player", "max_mana", max_mana)
	cfg.set_value("player", "gold", gold)
	cfg.set_value("player", "awakened", awakened)
	cfg.set_value("player", "specialization", specialization)
	cfg.set_value("player", "inventory", inventory)
	cfg.set_value("player", "weapon_damage_bonus", weapon_damage_bonus)
	cfg.set_value("player", "crafted_shadow_fang", crafted_shadow_fang)
	cfg.set_value("player", "shadow_attack_bonus", shadow_attack_bonus)
	cfg.set_value("player", "shadow_armor_bonus", shadow_armor_bonus)
	cfg.set_value("player", "crafted_shadow_armor", crafted_shadow_armor)
	cfg.save(SAVE_PATH)

func load_data() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	level = int(cfg.get_value("player", "level", 1))
	xp = int(cfg.get_value("player", "xp", 0))
	xp_to_next = int(cfg.get_value("player", "xp_to_next", 100))
	hp = int(cfg.get_value("player", "hp", 120))
	max_hp = int(cfg.get_value("player", "max_hp", 120))
	mana = int(cfg.get_value("player", "mana", 100))
	max_mana = int(cfg.get_value("player", "max_mana", 100))
	gold = int(cfg.get_value("player", "gold", 0))
	awakened = bool(cfg.get_value("player", "awakened", false))
	specialization = str(cfg.get_value("player", "specialization", ""))
	inventory = cfg.get_value("player", "inventory", {})
	weapon_damage_bonus = int(cfg.get_value("player", "weapon_damage_bonus", 0))
	crafted_shadow_fang = bool(cfg.get_value("player", "crafted_shadow_fang", false))
	shadow_attack_bonus = int(cfg.get_value("player", "shadow_attack_bonus", 0))
	shadow_armor_bonus = int(cfg.get_value("player", "shadow_armor_bonus", 0))
	crafted_shadow_armor = bool(cfg.get_value("player", "crafted_shadow_armor", false))
