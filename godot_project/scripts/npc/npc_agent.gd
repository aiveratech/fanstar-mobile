extends Node3D
class_name NpcAgent
## FANSTAR NPC State Machine & Extensible Dialogue Bridge (Phase 10 & 12)
## Works 100% offline via state-machine lines; exposes optional external AI hook without embedded API keys.

enum NpcState {
	IDLE,
	GREETING,
	TALKING
}

@export var npc_id: String = "defne"
@export var display_name: String = "Defne"
@export var appearance_data: Dictionary = {}

var current_state: NpcState = NpcState.IDLE
var rig: ModularCharacter
var _elapsed: float = 0.0

func _ready() -> void:
	rig = ModularCharacter.new()
	add_child(rig)
	if not appearance_data.is_empty():
		rig.rebuild_from_appearance(appearance_data)

func _process(delta: float) -> void:
	_elapsed += delta
	if rig:
		rig.animate_pose(delta, 0.0, false, false)

func interact_with_player(player_pos: Vector3) -> String:
	current_state = NpcState.TALKING
	var dir := (player_pos - global_position)
	dir.y = 0.0
	if dir.length() > 0.1:
		rotation.y = atan2(-dir.x, -dir.z)
	return get_offline_dialogue()

func get_offline_dialogue() -> String:
	var is_tr := LocalizationManager.current_language == "tr"
	match npc_id:
		"defne":
			return "Defne (KofeBean): Günaydın! 150 takipçiyi geçince kafe sponsorluğu konuşabiliriz." if is_tr else "Defne (KofeBean): Morning! Once you hit 150 followers, let's talk sponsorship."
		"kerem":
			return "Kerem (VoltaGear): StarOS Mağaza'dan kamera ve ışık yükseltmesi almayı unutma!" if is_tr else "Kerem (VoltaGear): Remember to upgrade your camera and lighting in StarOS Shop!"
		"selin":
			return "Selin (Ajans Danışmanı): Seviye 2'de StarOS üzerinden kendi medya ajansını kurabilirsin." if is_tr else "Selin (Agency Advisor): At Level 2 you can establish your own media agency in StarOS."
	return display_name

## Optional future online AI dialogue adapter (no API keys stored in client)
func build_ai_context_payload() -> Dictionary:
	return {
		"npc_id": npc_id,
		"player_level": int(GameManager.player_data.get("level", 1)),
		"player_followers": int(GameManager.player_data.get("followers", 0)),
		"language": LocalizationManager.current_language
	}
