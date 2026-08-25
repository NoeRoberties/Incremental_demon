# res://scripts/autoloads/game_state.gd
extends Node

# Signals
signal phase_changed(new_phase: String)
signal currency_changed(type: String, new_amount: float)
signal fingers_changed(count: int)
signal demon_phase_progressed(current_phase: int, progress: float)
signal buildings_loaded()
signal night_timer_updated(time_left: float, total_duration: float)

enum GamePhase { DAY, NIGHT }

# State variables
var current_phase: GamePhase = GamePhase.NIGHT:
	set(val):
		current_phase = val
		phase_changed.emit("NIGHT" if val == GamePhase.NIGHT else "DAY")

var demon_power: float = 0.0:
	set(val):
		demon_power = max(0.0, val)
		currency_changed.emit("demon_power", demon_power)

var demon_progress: float = 0.0:
	set(val):
		demon_progress = clamp(val, 0.0, demon_power_needed_for_next_phase)
		var progress_ratio = demon_progress / demon_power_needed_for_next_phase
		demon_phase_progressed.emit(demon_evolution_phase, progress_ratio)
		if demon_progress >= demon_power_needed_for_next_phase:
			evolve_demon()

var blood: float = 0.0:
	set(val):
		blood = max(0.0, val)
		currency_changed.emit("blood", blood)

var fingers_count: int = 5:
	set(val):
		fingers_count = clamp(val, 0, 5)
		fingers_changed.emit(fingers_count)

var is_menu_open: bool = false

# Night phase timer
var night_duration: float = 10.0
var night_time_left: float = night_duration

# Demon Progression
var demon_evolution_phase: int = 1
var demon_power_needed_for_next_phase: float = 1000.0

# Decay Configuration (Day Phase)
var base_day_decay_percentage: float = 0.05  # 5% of current power lost per second of day time
var decay_reduction_upgrade: float = 0.0     # 0.0 to 1.0 (from skill tree upgrades)

# Cached Buildings
var buildings: Array[BuildingData] = []

# Upgrade tiers
var upgrade_pentacles_income_tier: int = 0
var upgrade_sheep_income_tier: int = 0
var upgrade_special_sheep_spawn_tier: int = 0
var upgrade_pentacle_adepts_efficiency_tier: int = 0
var upgrade_sheep_adepts_efficiency_tier: int = 0

var is_tree_started: bool = false

func _ready() -> void:
	load_all_buildings()
	start_night()

func _process(delta: float) -> void:
	if current_phase == GamePhase.NIGHT:
		_process_passive_generation(delta)
		
		# Tick down the night timer
		night_time_left = max(0.0, night_time_left - delta)
		night_timer_updated.emit(night_time_left, night_duration)
		
		# Auto switch to Day phase when night ends
		if night_time_left <= 0.0:
			current_phase = GamePhase.DAY
			
	elif current_phase == GamePhase.DAY:
		_process_power_decay(delta)

func start_night() -> void:
	night_time_left = night_duration
	current_phase = GamePhase.NIGHT


func load_all_buildings() -> void:
	buildings.clear()
	var path = "res://data/buildings/"
	if not DirAccess.dir_exists_absolute(path):
		DirAccess.make_dir_recursive_absolute(path)
		
	var dir = DirAccess.open(path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(".tres"):
				var res = load(path + file_name)
				if res is BuildingData:
					buildings.append(res)
			file_name = dir.get_next()
	buildings_loaded.emit()

func _process_passive_generation(delta: float) -> void:
	var total_passive_power := 0.0
	for building in buildings:
		var income = building.get_passive_income()
		if building.id == "pentacles":
			income *= (1.0 + upgrade_pentacle_adepts_efficiency_tier * 0.20)
		elif building.id == "sheep_pasture":
			income *= (1.0 + upgrade_sheep_income_tier * 0.25)
			income *= (1.0 + upgrade_sheep_adepts_efficiency_tier * 0.20)
		total_passive_power += income
	
	var gained = total_passive_power * delta
	demon_power += gained
	demon_progress += gained

func _process_power_decay(delta: float) -> void:
	# Decay only affects freeing progress (demon_progress), not spendable currency
	var active_decay_rate = base_day_decay_percentage * (1.0 - decay_reduction_upgrade)
	var progress_loss = demon_progress * active_decay_rate * delta
	
	demon_progress -= progress_loss

func buy_building(building: BuildingData) -> bool:
	var cost = building.get_current_cost()
	if demon_power >= cost:
		demon_power -= cost
		building.count += 1
		return true
	return false

func buy_adept(building: BuildingData) -> bool:
	var cost = building.get_adept_cost()
	if blood >= cost:
		blood -= cost
		building.adept_count += 1
		return true
	return false

func get_upgrade_cost(upgrade_type: String) -> float:
	match upgrade_type:
		"pentacles_income":
			return 50.0 * pow(1.5, upgrade_pentacles_income_tier)
		"sheep_income":
			return 100.0 * pow(1.6, upgrade_sheep_income_tier)
		"special_sheep":
			return 120.0 * pow(1.5, upgrade_special_sheep_spawn_tier)
		"pentacle_adept_efficiency":
			return 80.0 * pow(1.7, upgrade_pentacle_adepts_efficiency_tier)
		"sheep_adept_efficiency":
			return 80.0 * pow(1.7, upgrade_sheep_adepts_efficiency_tier)
	return 0.0

func buy_upgrade(upgrade_type: String) -> bool:
	var cost = get_upgrade_cost(upgrade_type)
	if demon_power >= cost:
		demon_power -= cost
		match upgrade_type:
			"pentacles_income":
				upgrade_pentacles_income_tier += 1
			"sheep_income":
				upgrade_sheep_income_tier += 1
			"special_sheep":
				upgrade_special_sheep_spawn_tier += 1
			"pentacle_adept_efficiency":
				upgrade_pentacle_adepts_efficiency_tier += 1
			"sheep_adept_efficiency":
				upgrade_sheep_adepts_efficiency_tier += 1
		return true
	return false

func evolve_demon() -> void:
	demon_evolution_phase += 1
	demon_progress = 0.0 # Reset progress for the next phase
	demon_power_needed_for_next_phase *= 3.0 # Increase threshold for next phase
