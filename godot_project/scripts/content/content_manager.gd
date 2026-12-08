extends RefCounted
class_name ContentManager
## FANSTAR Content Production & Viral Algorithm (Phase 6 & 7)

const FORMATS: PackedStringArray = ["video", "short", "stream", "photo"]
const TOPICS: PackedStringArray = ["gaming", "tech", "lifestyle", "fashion", "sports", "education", "entertainment"]

static func publish_content(title: String, format: String, topic: String) -> Dictionary:
	var studio: Dictionary = SaveManager.current_payload.get("studio", {})
	var equip_avg: float = (
		float(studio.get("camera_level", 1))
		+ float(studio.get("mic_level", 1))
		+ float(studio.get("light_level", 1))
		+ float(studio.get("pc_level", 1))
	) / 4.0

	var level: int = int(GameManager.player_data.get("level", 1))
	var energy: int = int(GameManager.player_data.get("energy", 100))
	var followers: int = int(GameManager.player_data.get("followers", 0))
	var rep: int = int(GameManager.player_data.get("reputation", 10))
	var trending: String = str(SaveManager.current_payload.get("trending_topic", "gaming"))

	var format_mult: float = 1.15
	match format:
		"stream": format_mult = 1.25
		"short": format_mult = 0.95
		"photo": format_mult = 0.75

	var trend_bonus: float = 18.0 if topic == trending else 0.0
	var energy_bonus: float = 10.0 if energy >= 50 else 4.0
	var quality: int = clampi(
		roundi(28.0 + equip_avg * 14.0 + trend_bonus + float(level) * 6.0 + energy_bonus + randf_range(0.0, 12.0)),
		10,
		99
	)

	var viral_chance: float = minf(0.32, (float(quality) / 100.0) * 0.18 + (0.08 if topic == trending else 0.0))
	var is_viral: bool = randf() < viral_chance
	var viral_mult: float = randf_range(3.2, 4.8) if is_viral else 1.0

	var base_aud: float = maxf(45.0, float(followers) * 1.35 + float(rep) * 6.0)
	var views: int = roundi(base_aud * (float(quality) / 42.0) * format_mult * viral_mult * randf_range(0.85, 1.2))
	var likes: int = roundi(float(views) * (0.08 + float(quality) * 0.0012))
	var comments: int = maxi(1, roundi(float(likes) * randf_range(0.06, 0.11)))
	var new_followers: int = maxi(4, roundi((float(views) * 0.032 + (75.0 if is_viral else 6.0)) * randf_range(0.9, 1.15)))
	var revenue: int = maxi(18, roundi(float(views) * 0.18 * format_mult + (160.0 if is_viral else 0.0)))
	var rep_delta: int = 7 if is_viral else (3 if quality >= 65 else 1)

	GameManager.player_data["energy"] = maxi(0, energy - 25)
	GameManager.player_data["followers"] = followers + new_followers
	GameManager.player_data["reputation"] = rep + rep_delta
	GameManager.player_data["money"] = int(GameManager.player_data.get("money", 0)) + revenue
	GameManager.advance_minutes(120)

	var clean_title := title.strip_edges()
	if clean_title == "":
		clean_title = "Stüdyo Yayını" if LocalizationManager.current_language == "tr" else "Studio Release"

	var post: Dictionary = {
		"title": clean_title,
		"format": format,
		"topic": topic,
		"day": int(GameManager.player_data.get("day", 1)),
		"quality": quality,
		"views": views,
		"likes": likes,
		"comments": comments,
		"new_followers": new_followers,
		"revenue": revenue,
		"is_viral": is_viral
	}

	var posts: Array = SaveManager.current_payload.get("posts", [])
	posts.push_front(post)
	SaveManager.current_payload["posts"] = posts

	EconomyManager.record_entry("income", clean_title, revenue)
	MissionManager.grant_xp(75 if is_viral else 35)
	MissionManager.evaluate_all()
	GameManager.stats_updated.emit()
	SaveManager.save_game()
	return post
