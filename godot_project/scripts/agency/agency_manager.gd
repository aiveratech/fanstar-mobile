extends RefCounted
class_name AgencyManager
## FANSTAR Agency, Employee & Brand Deal Manager (Phase 9)

static func ensure_defaults() -> void:
	var agency: Dictionary = SaveManager.current_payload.get("agency", {})
	if not agency.has("office_tier"):
		agency["office_tier"] = 1
	if not agency.has("employees") or agency["employees"].is_empty():
		agency["employees"] = [
			{"id": "emp_arda", "name": "Arda Kaya", "topic": "gaming", "skill": 48, "pop": 32, "salary": 140, "commission": 25, "hired": false},
			{"id": "emp_elif", "name": "Elif Demir", "topic": "fashion", "skill": 58, "pop": 54, "salary": 210, "commission": 30, "hired": false},
			{"id": "emp_can", "name": "Can Yılmaz", "topic": "tech", "skill": 70, "pop": 45, "salary": 260, "commission": 28, "hired": false},
		]
	if not agency.has("brand_deals") or agency["brand_deals"].is_empty():
		agency["brand_deals"] = [
			{"id": "deal_kofe", "brand": "KofeBean Roasters", "min_f": 150, "payout": 650, "completed": false},
			{"id": "deal_volta", "brand": "VoltaGear Audio", "min_f": 450, "payout": 1450, "completed": false},
			{"id": "deal_nova", "brand": "NovaFit Athletics", "min_f": 1000, "payout": 2800, "completed": false},
		]
	SaveManager.current_payload["agency"] = agency

static func found_agency(agency_name: String) -> bool:
	ensure_defaults()
	var money: int = int(GameManager.player_data.get("money", 0))
	var lvl: int = int(GameManager.player_data.get("level", 1))
	if lvl < 2 or money < 2500 or agency_name.strip_edges() == "":
		return false

	GameManager.player_data["money"] = money - 2500
	var agency: Dictionary = SaveManager.current_payload["agency"]
	agency["founded"] = true
	agency["name"] = agency_name.strip_edges()
	agency["office_tier"] = 1
	EconomyManager.record_entry("expense", agency["name"], 2500)
	MissionManager.evaluate_all()
	GameManager.stats_updated.emit()
	SaveManager.save_game()
	return true

static func hire_employee(emp_id: String) -> bool:
	ensure_defaults()
	var agency: Dictionary = SaveManager.current_payload["agency"]
	for emp in agency["employees"]:
		if emp["id"] == emp_id and not bool(emp["hired"]):
			var fee := int(emp["salary"]) * 2
			var money: int = int(GameManager.player_data.get("money", 0))
			if money < fee:
				return false
			GameManager.player_data["money"] = money - fee
			emp["hired"] = true
			EconomyManager.record_entry("expense", str(emp["name"]), fee)
			MissionManager.evaluate_all()
			GameManager.stats_updated.emit()
			SaveManager.save_game()
			return true
	return false

static func adjust_commission(emp_id: String, delta: int) -> bool:
	ensure_defaults()
	var agency: Dictionary = SaveManager.current_payload["agency"]
	for emp in agency["employees"]:
		if emp["id"] == emp_id and bool(emp["hired"]):
			emp["commission"] = clampi(int(emp.get("commission", 25)) + delta, 10, 50)
			GameManager.stats_updated.emit()
			SaveManager.save_game()
			return true
	return false

static func upgrade_office() -> bool:
	ensure_defaults()
	var agency: Dictionary = SaveManager.current_payload["agency"]
	var tier: int = int(agency.get("office_tier", 1))
	if not bool(agency.get("founded", false)) or tier >= 3:
		return false
	var cost := 1800 if tier == 1 else 3500
	var money: int = int(GameManager.player_data.get("money", 0))
	if money < cost:
		return false
	GameManager.player_data["money"] = money - cost
	GameManager.player_data["reputation"] = int(GameManager.player_data.get("reputation", 10)) + 8
	agency["office_tier"] = tier + 1
	EconomyManager.record_entry("expense", "Ofis Sv.%d" % (tier + 1), cost)
	MissionManager.grant_xp(60)
	MissionManager.evaluate_all()
	GameManager.stats_updated.emit()
	SaveManager.save_game()
	return true

static func sign_deal(deal_id: String) -> bool:
	ensure_defaults()
	var agency: Dictionary = SaveManager.current_payload["agency"]
	var followers: int = int(GameManager.player_data.get("followers", 0))
	for deal in agency["brand_deals"]:
		if deal["id"] == deal_id and not bool(deal["completed"]):
			if followers < int(deal["min_f"]):
				return false
			var payout := int(deal["payout"])
			GameManager.player_data["money"] = int(GameManager.player_data.get("money", 0)) + payout
			GameManager.player_data["reputation"] = int(GameManager.player_data.get("reputation", 10)) + 10
			deal["completed"] = true
			EconomyManager.record_entry("income", str(deal["brand"]), payout)
			MissionManager.grant_xp(90)
			MissionManager.evaluate_all()
			GameManager.stats_updated.emit()
			SaveManager.save_game()
			return true
	return false
