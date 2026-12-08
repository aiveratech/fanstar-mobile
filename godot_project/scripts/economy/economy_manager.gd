extends RefCounted
class_name EconomyManager
## FANSTAR Economy, Shop Catalog & Daily Upkeep Manager (Phase 8 & 13)

static func get_shop_items() -> Array[Dictionary]:
	return [
		{"id": "cam_2", "cat": "camera", "name_tr": "4K Vlog Kamerası", "name_en": "4K Vlog Camera", "price": 450, "lvl": 2, "req": 1},
		{"id": "mic_2", "cat": "mic", "name_tr": "XLR Yayıncı Mikrofonu", "name_en": "XLR Broadcast Mic", "price": 320, "lvl": 2, "req": 1},
		{"id": "light_2", "cat": "light", "name_tr": "Çift Softbox Işık Seti", "name_en": "Dual Softbox Light Kit", "price": 380, "lvl": 2, "req": 1},
		{"id": "pc_2", "cat": "pc", "name_tr": "Çift 4K Kurgu PC", "name_en": "Dual 4K Editing PC", "price": 1100, "lvl": 2, "req": 1},
		{"id": "cam_3", "cat": "camera", "name_tr": "Sinema Stüdyo Kamerası", "name_en": "Cinema Studio Camera", "price": 1400, "lvl": 3, "req": 2},
		{"id": "furn_2", "cat": "furniture", "name_tr": "Akustik Stüdyo Paketi", "name_en": "Acoustic Studio Upgrade", "price": 1200, "lvl": 2, "req": 2},
	]

static func buy_item(item_id: String) -> bool:
	var item: Dictionary = {}
	for entry in get_shop_items():
		if entry["id"] == item_id:
			item = entry
			break
	if item.is_empty():
		return false

	var inv: Array = SaveManager.current_payload.get("inventory", [])
	if inv.has(item_id):
		return false

	var money: int = int(GameManager.player_data.get("money", 0))
	var player_lvl: int = int(GameManager.player_data.get("level", 1))
	if money < int(item["price"]) or player_lvl < int(item["req"]):
		return false

	GameManager.player_data["money"] = money - int(item["price"])
	inv.append(item_id)
	SaveManager.current_payload["inventory"] = inv

	var studio: Dictionary = SaveManager.current_payload.get("studio", {})
	var cat: String = str(item["cat"])
	if cat == "camera":
		studio["camera_level"] = maxi(int(studio.get("camera_level", 1)), int(item["lvl"]))
	elif cat == "mic":
		studio["mic_level"] = maxi(int(studio.get("mic_level", 1)), int(item["lvl"]))
	elif cat == "light":
		studio["light_level"] = maxi(int(studio.get("light_level", 1)), int(item["lvl"]))
	elif cat == "pc":
		studio["pc_level"] = maxi(int(studio.get("pc_level", 1)), int(item["lvl"]))
	elif cat == "furniture":
		studio["tier"] = maxi(int(studio.get("tier", 1)), int(item["lvl"]))
	SaveManager.current_payload["studio"] = studio

	var label: String = str(item["name_tr"]) if LocalizationManager.current_language == "tr" else str(item["name_en"])
	record_entry("expense", label, int(item["price"]))
	MissionManager.grant_xp(30)
	MissionManager.evaluate_all()
	GameManager.stats_updated.emit()
	SaveManager.save_game()
	return true

static func record_entry(entry_type: String, label: String, amount: int) -> void:
	var ledger: Array = SaveManager.current_payload.get("economy_ledger", [])
	ledger.push_front({
		"day": int(GameManager.player_data.get("day", 1)),
		"type": entry_type,
		"label": label,
		"amount": amount
	})
	SaveManager.current_payload["economy_ledger"] = ledger

static func process_daily_upkeep() -> Dictionary:
	var studio: Dictionary = SaveManager.current_payload.get("studio", {})
	var rent: int = 65 + (int(studio.get("tier", 1)) - 1) * 45
	var agency_income: int = 0
	var salaries: int = 0

	var agency: Dictionary = SaveManager.current_payload.get("agency", {})
	var emps: Array = agency.get("employees", [])
	for emp in emps:
		if bool(emp.get("hired", false)):
			salaries += int(emp.get("salary", 140))
			var gross := roundi(float(emp.get("skill", 50)) * 5.0 * randf_range(0.85, 1.2))
			agency_income += roundi(float(gross) * (float(emp.get("commission", 25)) / 100.0))
			emp["skill"] = mini(100, int(emp.get("skill", 50)) + 1)

	var money: int = int(GameManager.player_data.get("money", 0))
	GameManager.player_data["money"] = maxi(0, money - rent - salaries + agency_income)
	GameManager.player_data["energy"] = 100
	GameManager.player_data["day"] = int(GameManager.player_data.get("day", 1)) + 1
	GameManager.player_data["hour"] = 9
	GameManager.player_data["minute"] = 0

	record_entry("expense", "Günlük Kira" if LocalizationManager.current_language == "tr" else "Daily Rent", rent)
	if salaries > 0:
		record_entry("expense", "Çalışan Maaşları" if LocalizationManager.current_language == "tr" else "Salaries", salaries)
	if agency_income > 0:
		record_entry("income", "Ajans Komisyonu" if LocalizationManager.current_language == "tr" else "Agency Commission", agency_income)

	SaveManager.current_payload["trending_topic"] = ContentManager.TOPICS[randi() % ContentManager.TOPICS.size()]
	MissionManager.evaluate_all()
	GameManager.stats_updated.emit()
	SaveManager.save_game()
	return {"rent": rent, "salaries": salaries, "agency_income": agency_income}
