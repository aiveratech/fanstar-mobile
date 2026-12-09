extends Control
class_name StarOSTablet
## FANSTAR In-Game StarOS Creator Tablet (Phases 5-11)
## Unified UI for Content Production, StarFeed, Shop, Economy, Agency, and Missions.

signal closed()

@onready var tab_container: TabContainer = $Panel/VBox/TabContainer
@onready var close_btn: Button = $Panel/VBox/HeaderRow/CloseButton
@onready var header_stats: Label = $Panel/VBox/HeaderRow/StatsLabel

# Tab 1: Content Creation
@onready var title_input: LineEdit = $Panel/VBox/TabContainer/Create/TitleInput
@onready var format_opt: OptionButton = $Panel/VBox/TabContainer/Create/FormatOption
@onready var topic_opt: OptionButton = $Panel/VBox/TabContainer/Create/TopicOption
@onready var publish_btn: Button = $Panel/VBox/TabContainer/Create/PublishButton
@onready var result_label: Label = $Panel/VBox/TabContainer/Create/ResultLabel

# Tab 2: StarFeed
@onready var feed_summary: Label = $Panel/VBox/TabContainer/StarFeed/SummaryLabel
@onready var feed_list: VBoxContainer = $Panel/VBox/TabContainer/StarFeed/Scroll/FeedList

# Tab 3: Shop
@onready var shop_list: VBoxContainer = $Panel/VBox/TabContainer/Shop/Scroll/ShopList

# Tab 4: Economy
@onready var econ_summary: Label = $Panel/VBox/TabContainer/Economy/SummaryLabel
@onready var econ_list: VBoxContainer = $Panel/VBox/TabContainer/Economy/Scroll/LedgerList

# Tab 5: Agency
@onready var agency_name_input: LineEdit = $Panel/VBox/TabContainer/Agency/FoundRow/AgencyNameInput
@onready var found_btn: Button = $Panel/VBox/TabContainer/Agency/FoundRow/FoundButton
@onready var agency_list: VBoxContainer = $Panel/VBox/TabContainer/Agency/Scroll/AgencyList

# Tab 6: Missions
@onready var mission_list: VBoxContainer = $Panel/VBox/TabContainer/Missions/Scroll/MissionList

func _ready() -> void:
	close_btn.pressed.connect(func():
		AudioManager.play_click()
		visible = false
		var scene_root := get_parent()
		var mobile_hud := scene_root.get_node_or_null("MobileControls") if scene_root else null
		if mobile_hud:
			mobile_hud.visible = true
		closed.emit()
	)
	publish_btn.pressed.connect(_on_publish_pressed)
	found_btn.pressed.connect(_on_found_agency)
	tab_container.tab_changed.connect(func(_idx):
		AudioManager.play_click()
		refresh_all()
	)
	_populate_dropdowns()
	refresh_all()

func open_tab(tab_idx: int = 0) -> void:
	var scene_root := get_parent()
	var mobile_hud := scene_root.get_node_or_null("MobileControls") if scene_root else null
	if mobile_hud:
		mobile_hud.visible = false
	visible = true
	tab_container.current_tab = tab_idx
	refresh_all()

func _populate_dropdowns() -> void:
	format_opt.clear()
	for f in ContentManager.FORMATS:
		format_opt.add_item(f.capitalize())
	topic_opt.clear()
	for tp in ContentManager.TOPICS:
		topic_opt.add_item(tp.capitalize())

func refresh_all() -> void:
	var p := GameManager.player_data
	header_stats.text = "StarOS · %d ₺ · %d %s · %s %d" % [
		int(p.get("money", 0)),
		int(p.get("followers", 0)),
		LocalizationManager.tr_key("hud_followers", "Takipçi"),
		LocalizationManager.tr_key("hud_day", "Gün"),
		int(p.get("day", 1))
	]
	publish_btn.disabled = int(p.get("energy", 100)) < 25
	_refresh_feed()
	_refresh_shop()
	_refresh_economy()
	_refresh_agency()
	_refresh_missions()

func _on_publish_pressed() -> void:
	AudioManager.play_coin()
	var f: String = ContentManager.FORMATS[clampi(format_opt.selected, 0, ContentManager.FORMATS.size() - 1)]
	var tp: String = ContentManager.TOPICS[clampi(topic_opt.selected, 0, ContentManager.TOPICS.size() - 1)]
	var post := ContentManager.publish_content(title_input.text, f, tp)
	title_input.text = ""
	var viral_tag := " [VİRAL!]" if bool(post.get("is_viral", false)) else ""
	result_label.text = "%s%s\n%d izlenme · +%d takipçi · +%d ₺ · Kalite %d/100" % [
		str(post["title"]),
		viral_tag,
		int(post["views"]),
		int(post["new_followers"]),
		int(post["revenue"]),
		int(post["quality"])
	]
	refresh_all()

func _refresh_feed() -> void:
	_clear_children(feed_list)
	var posts: Array = SaveManager.current_payload.get("posts", [])
	feed_summary.text = "@%s · %d %s · %d %s" % [
		str(GameManager.player_data.get("character_name", "creator")).to_lower().replace(" ", "_"),
		int(GameManager.player_data.get("followers", 0)),
		LocalizationManager.tr_key("hud_followers", "Takipçi"),
		posts.size(),
		"Paylaşım" if LocalizationManager.current_language == "tr" else "Posts"
	]
	for post in posts:
		var lbl := Label.new()
		lbl.text = "[Gün %d] %s — %d izlenme, %d beğeni (+%d ₺)" % [
			int(post.get("day", 1)),
			str(post.get("title", "")),
			int(post.get("views", 0)),
			int(post.get("likes", 0)),
			int(post.get("revenue", 0))
		]
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		feed_list.add_child(lbl)

func _refresh_shop() -> void:
	_clear_children(shop_list)
	var inv: Array = SaveManager.current_payload.get("inventory", [])
	for item in EconomyManager.get_shop_items():
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var name_txt := str(item["name_tr"]) if LocalizationManager.current_language == "tr" else str(item["name_en"])
		lbl.text = "%s (%d ₺ · Sv.%d)" % [name_txt, int(item["price"]), int(item["req"])]
		row.add_child(lbl)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(120, 40)
		var owned := inv.has(item["id"])
		btn.text = "Alındı" if owned else "Satın Al"
		btn.disabled = owned or int(GameManager.player_data.get("money", 0)) < int(item["price"]) or int(GameManager.player_data.get("level", 1)) < int(item["req"])
		var item_id := str(item["id"])
		btn.pressed.connect(func():
			if EconomyManager.buy_item(item_id):
				AudioManager.play_coin()
				refresh_all()
		)
		row.add_child(btn)
		shop_list.add_child(row)

func _refresh_economy() -> void:
	_clear_children(econ_list)
	var ledger: Array = SaveManager.current_payload.get("economy_ledger", [])
	var inc := 0
	var exp := 0
	for entry in ledger:
		var amt := int(entry.get("amount", 0))
		if str(entry.get("type", "")) == "income":
			inc += amt
		else:
			exp += amt
		var lbl := Label.new()
		var sign_txt := "+" if str(entry.get("type", "")) == "income" else "-"
		lbl.text = "Gün %d · %s: %s%d ₺" % [int(entry.get("day", 1)), str(entry.get("label", "")), sign_txt, amt]
		econ_list.add_child(lbl)
	econ_summary.text = "Gelir: +%d ₺ · Gider: -%d ₺ · Net: %d ₺" % [inc, exp, inc - exp]

func _on_found_agency() -> void:
	if AgencyManager.found_agency(agency_name_input.text):
		AudioManager.play_coin()
		refresh_all()

func _refresh_agency() -> void:
	_clear_children(agency_list)
	AgencyManager.ensure_defaults()
	var agency: Dictionary = SaveManager.current_payload.get("agency", {})
	var founded := bool(agency.get("founded", false))
	$Panel/VBox/TabContainer/Agency/FoundRow.visible = not founded
	found_btn.disabled = int(GameManager.player_data.get("level", 1)) < 2 or int(GameManager.player_data.get("money", 0)) < 2500

	if not founded:
		var info := Label.new()
		info.text = "Ajans kurmak için Seviye 2 ve 2.500 ₺ gerekir."
		agency_list.add_child(info)
		return

	var office_tier := int(agency.get("office_tier", 1))
	var header_row := HBoxContainer.new()
	var title_lbl := Label.new()
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.text = "Ajans: %s (Ofis Sv.%d)" % [str(agency.get("name", "FANSTAR Agency")), office_tier]
	header_row.add_child(title_lbl)
	if office_tier < 3:
		var upg_cost := 1800 if office_tier == 1 else 3500
		var upg_btn := Button.new()
		upg_btn.text = "Ofisi Büyüt (%d ₺)" % upg_cost
		upg_btn.disabled = int(GameManager.player_data.get("money", 0)) < upg_cost
		upg_btn.pressed.connect(func():
			if AgencyManager.upgrade_office():
				AudioManager.play_coin()
				refresh_all()
		)
		header_row.add_child(upg_btn)
	agency_list.add_child(header_row)

	for emp in agency.get("employees", []):
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var comm := int(emp.get("commission", 25))
		lbl.text = "%s (%s · Yetenek %d · %d ₺/gün · %%%d)" % [str(emp["name"]), str(emp["topic"]), int(emp["skill"]), int(emp["salary"]), comm]
		row.add_child(lbl)
		var eid := str(emp["id"])
		if bool(emp["hired"]):
			var minus_btn := Button.new()
			minus_btn.text = "-"
			minus_btn.pressed.connect(func():
				AudioManager.play_click()
				AgencyManager.adjust_commission(eid, -5)
				refresh_all()
			)
			row.add_child(minus_btn)
			var plus_btn := Button.new()
			plus_btn.text = "+"
			plus_btn.pressed.connect(func():
				AudioManager.play_click()
				AgencyManager.adjust_commission(eid, 5)
				refresh_all()
			)
			row.add_child(plus_btn)
		var btn := Button.new()
		btn.text = "Kadroda" if bool(emp["hired"]) else "İşe Al"
		btn.disabled = bool(emp["hired"])
		btn.pressed.connect(func():
			if AgencyManager.hire_employee(eid):
				AudioManager.play_coin()
				refresh_all()
		)
		row.add_child(btn)
		agency_list.add_child(row)

	for deal in agency.get("brand_deals", []):
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.text = "Sponsor: %s (+%d ₺ · Min %d takipçi)" % [str(deal["brand"]), int(deal["payout"]), int(deal["min_f"])]
		row.add_child(lbl)
		var btn := Button.new()
		btn.text = "Tamam" if bool(deal["completed"]) else "İmzala"
		btn.disabled = bool(deal["completed"]) or int(GameManager.player_data.get("followers", 0)) < int(deal["min_f"])
		var did := str(deal["id"])
		btn.pressed.connect(func():
			if AgencyManager.sign_deal(did):
				AudioManager.play_coin()
				refresh_all()
		)
		row.add_child(btn)
		agency_list.add_child(row)

func _refresh_missions() -> void:
	_clear_children(mission_list)
	var completed: Array = SaveManager.current_payload.get("missions", {}).get("completed_ids", [])
	for m in MissionManager.get_missions():
		var done := completed.has(m["id"])
		var lbl := Label.new()
		var txt := str(m["tr"]) if LocalizationManager.current_language == "tr" else str(m["en"])
		lbl.text = "%s %02d. %s (+%d ₺)" % ["[✓]" if done else "[ ]", int(m["order"]), txt, int(m["cash"])]
		mission_list.add_child(lbl)

func _clear_children(node: Node) -> void:
	for c in node.get_children():
		c.queue_free()
