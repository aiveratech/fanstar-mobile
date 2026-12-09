extends RefCounted
class_name MissionManager
## FANSTAR Mission & Level Progression Manager (Phase 11)

static func get_missions() -> Array[Dictionary]:
	return [
		{"id": "m1", "order": 1, "tr": "Karakterini oluştur", "en": "Create your character", "cash": 100, "xp": 40},
		{"id": "m2", "order": 2, "tr": "İlk stüdyonu incele", "en": "Inspect your first studio", "cash": 100, "xp": 40},
		{"id": "m3", "order": 3, "tr": "Bilgisayarını kullan", "en": "Use your computer", "cash": 120, "xp": 50},
		{"id": "m4", "order": 4, "tr": "İlk videonu çek", "en": "Film your first video", "cash": 150, "xp": 60},
		{"id": "m5", "order": 5, "tr": "İstikrarı yakala", "en": "Build a posting streak", "cash": 200, "xp": 70},
		{"id": "m6", "order": 6, "tr": "İlk 100 takipçiye ulaş", "en": "Reach 100 followers", "cash": 300, "xp": 100},
		{"id": "m7", "order": 7, "tr": "İlk gelirini kazan", "en": "Earn your first income", "cash": 250, "xp": 90},
		{"id": "m8", "order": 8, "tr": "İlk ekipmanını satın al", "en": "Buy your first equipment", "cash": 250, "xp": 100},
		{"id": "m9", "order": 9, "tr": "Yeni bir stüdyo aç", "en": "Upgrade your studio", "cash": 500, "xp": 140},
		{"id": "m10", "order": 10, "tr": "Ajansını kur", "en": "Found your agency", "cash": 600, "xp": 160},
		{"id": "m11", "order": 11, "tr": "İlk çalışanını işe al", "en": "Hire your first creator", "cash": 600, "xp": 180},
		{"id": "m12", "order": 12, "tr": "İlk marka anlaşmasını yap", "en": "Sign your first brand deal", "cash": 1200, "xp": 250},
	]

static func grant_xp(amount: int) -> void:
	var xp: int = int(GameManager.player_data.get("xp", 0)) + amount
	var lvl: int = int(GameManager.player_data.get("level", 1))
	while xp >= 100 + (lvl - 1) * 140:
		xp -= 100 + (lvl - 1) * 140
		lvl += 1
	GameManager.player_data["xp"] = xp
	GameManager.player_data["level"] = lvl

static func evaluate_all() -> void:
	var missions_data: Dictionary = SaveManager.current_payload.get("missions", {})
	var completed: Array = missions_data.get("completed_ids", [])
	var posts: Array = SaveManager.current_payload.get("posts", [])
	var inv: Array = SaveManager.current_payload.get("inventory", [])
	var studio: Dictionary = SaveManager.current_payload.get("studio", {})
	var agency: Dictionary = SaveManager.current_payload.get("agency", {})
	var ledger: Array = SaveManager.current_payload.get("economy_ledger", [])

	var has_earned_income := false
	for entry in ledger:
		if str(entry.get("type", "")) == "income" and int(entry.get("amount", 0)) > 0:
			has_earned_income = true
			break

	var has_hired := false
	for e in agency.get("employees", []):
		if bool(e.get("hired", false)):
			has_hired = true
			break

	var has_deal := false
	for d in agency.get("brand_deals", []):
		if bool(d.get("completed", false)):
			has_deal = true
			break

	var checks: Dictionary = {
		"m1": true,
		"m2": true,
		"m3": bool(SaveManager.current_payload.get("used_pc", false)),
		"m4": posts.size() >= 1,
		"m5": posts.size() >= 3,
		"m6": int(GameManager.player_data.get("followers", 0)) >= 100,
		"m7": has_earned_income,
		"m8": inv.size() >= 1,
		"m9": int(studio.get("tier", 1)) >= 2 or int(studio.get("pc_level", 1)) >= 2,
		"m10": bool(agency.get("founded", false)),
		"m11": has_hired,
		"m12": has_deal
	}

	for m in get_missions():
		var mid: String = str(m["id"])
		if not completed.has(mid) and bool(checks.get(mid, false)):
			completed.append(mid)
			GameManager.player_data["money"] = int(GameManager.player_data.get("money", 0)) + int(m["cash"])
			grant_xp(int(m["xp"]))

	missions_data["completed_ids"] = completed
	missions_data["active_id"] = ""
	for m2 in get_missions():
		if not completed.has(str(m2["id"])):
			missions_data["active_id"] = str(m2["id"])
			break
	SaveManager.current_payload["missions"] = missions_data
